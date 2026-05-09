public class AQP_GetDocumentoFattura {
    public static final String TEMP_DOWNLOAD_MARKER = 'AQP_ESTRATTO_TMP_DOWNLOAD';
    //LDRAGO per recuperare il doc di una fattura
    public class RequestGetFattura {
        public String cliente;
        public String contratto;
        public String fattura;
        public String etichetta;
    }

    public class ResponseGetFattura {
        @AuraEnabled
        public String descrizione;
        @AuraEnabled
        public Blob doc;
        @AuraEnabled
        public string doc64;
        @AuraEnabled
        public String nomefisico;
        @AuraEnabled
        public String tipofile;
    }
    public static String continuationLabel;

    @AuraEnabled(continuation=true)
    public static Object createRequestGetDocumentoFattura(String recordId, string fattura, string contratto) {
        System.debug('createRequestGetDocumentoFattura - INIT');
        ResponseGetFattura res = new ResponseGetFattura();
        string codCliente;
        string nContratto;
        try {
            Id rec = recordId;
            Account acc = new Account();
            if (rec.getSobjectType() == Schema.Case.SObjectType) {
                Case c = [SELECT Id, Account.AQP_Business_Partner__c, AccountId FROM Case WHERE Id = :rec LIMIT 1];
                acc.Id = c.AccountId;
                acc.AQP_Business_Partner__c = c.Account.AQP_Business_Partner__c;
            } else if (rec.getSobjectType() == Schema.Account.SObjectType) {
                acc = [SELECT Id, AQP_Business_Partner__c FROM Account WHERE Id = :rec LIMIT 1];
            }
            codCliente = acc.AQP_Business_Partner__c;
            nContratto = contratto;
            Integer requestTimeout = 10;
            Continuation con = new Continuation(requestTimeout);
            con.continuationMethod = 'asynccreateRequestGetDocumentoFattura';
            AQP_Integrazioni__c settings = AQP_Integrazioni__c.getInstance('AQP_GetDocumentoFattura');
            String endpoint = settings.AQP_Path__c;
            HttpRequest req = new HttpRequest();
            req.setTimeout(Integer.valueOf(settings.AQP_Timeout__c));
            req.setMethod(settings.AQP_Method__c);
            req.setHeader('client_id', settings.AQP_Client_Id__c);
            req.setHeader('client_secret', settings.AQP_Client_Secret__c);
            map<string, string> requestData = buildGetFattura(fattura, codCliente, nContratto);
            endpoint = endpoint + AQP_SAPUtility.buildQueryString(requestData);
            System.debug(endpoint);
            req.setEndpoint(endpoint);
            map<String, Object> stateFatture = new Map<String, Object>();
            stateFatture.put('request', endpoint);
            con.state = stateFatture;
            continuationLabel = con.addHttpRequest(req);
            return con;
        } catch (Exception ex) {
            System.debug('Exception: ' + ex.getMessage());
            System.debug('Exception: ' + ex.getStackTraceString());
            AQP_ErrorLogUtility.createErrorLog('AQP_GetDocumentoFattura', 'createRequestGetDocumentoFattura', JSON.serialize(fattura + ' ' + codCliente + ' ' + nContratto), ex.getMessage(), String.valueOf(ex.getLineNumber()), 'AQP_Log_RT');
            res.descrizione = 'KO';
            return res;
        }
    }

    @AuraEnabled
    public static Object asynccreateRequestGetDocumentoFattura(List<String> labels, Object state) {
        ResponseGetFattura res = new ResponseGetFattura();
        map<string, Object> stateObj = new Map<string, Object>();
        try {
            HttpResponse resp = Continuation.getResponse(labels[0]);
            stateObj = (map<string, Object>) state;
            res = (ResponseGetFattura) JSON.deserialize(resp.getBody(), ResponseGetFattura.class);
            if (resp.getStatusCode() == 200) {
                System.debug('GetDocumentoFattura Resp OK --> ' + resp.getBody());

                //Inserire il codice per scaricare la fattura
                res.doc64 = EncodingUtil.base64Encode(res.doc);
                res.doc = null;
                //res.descrizione = 'OK';
                return res;
            } else {
                System.debug('GetDocumentoFattura Resp KO --> ' + resp.getBody());
                System.debug('Codice di stato: ' + resp.getStatusCode());
                System.debug('Messaggio di errore: ' + resp.getStatus());
                //res.descrizione = 'KO';
                return res;
            }
        } catch (Exception ex) {
            System.debug('Exception: ' + ex.getMessage());
            System.debug('Exception: ' + ex.getStackTraceString());
            AQP_ErrorLogUtility.createErrorLog('AQP_GetDocumentoFattura', 'createRequestGetDocumentoFattura', JSON.serialize((string) stateObj.get('request')), ex.getMessage(), String.valueOf(ex.getLineNumber()), 'AQP_Log_RT');
            //res.descrizione = 'KO';
            return res;
        }
    }

    @AuraEnabled
    public static String createTemporaryDownloadDocument(String fileName, String base64Data) {
        if (String.isBlank(base64Data)) {
            throw new AuraHandledException('Contenuto documento mancante');
        }

        Blob fileBlob;
        try {
            fileBlob = EncodingUtil.base64Decode(base64Data);
        } catch (Exception ex) {
            throw new AuraHandledException('Contenuto documento non valido');
        }

        String normalizedName = normalizeFileName(fileName);
        String title = normalizedName;
        Integer dotIndex = normalizedName.lastIndexOf('.');
        if (dotIndex > 0) {
            title = normalizedName.substring(0, dotIndex);
        }

        if (title.length() > 255) {
            title = title.substring(0, 255);
        }

        ContentVersion contentVersion = new ContentVersion(
            Title = title,
            PathOnClient = '/' + normalizedName,
            Description = TEMP_DOWNLOAD_MARKER,
            VersionData = fileBlob
        );
        insert contentVersion;

        ContentVersion insertedVersion = [
            SELECT ContentDocumentId
            FROM ContentVersion
            WHERE Id = :contentVersion.Id
            LIMIT 1
        ];

        return insertedVersion.ContentDocumentId;
    }

    private static String normalizeFileName(String fileName) {
        String result = String.isBlank(fileName) ? 'Documento.pdf' : fileName.trim();
        result = result.replaceAll('[\\\\/:*?"<>|]+', '_');
        if (!result.toLowerCase().endsWith('.pdf')) {
            result += '.pdf';
        }
        if (result.length() > 255) {
            String ext = '.pdf';
            result = result.substring(0, 255 - ext.length()) + ext;
        }
        return result;
    }

    /*public static ResponseGetFattura createRequestGetDocumentoFattura(String fattura, String codCliente, String nContratto) {
        ResponseGetFattura res = new ResponseGetFattura();
        try {
            AQP_Integrazioni__c settings = AQP_Integrazioni__c.getInstance('AQP_GetDocumentoFattura');
            String endpoint = 'callout:AQPTech_SAP/' + settings.AQP_Path__c;
            HttpRequest request = new HttpRequest();
            request.setEndpoint(endpoint);
            request.setTimeout(Integer.valueOf(settings.AQP_Timeout__c));
            request.setMethod(settings.AQP_Method__c);
            request.setHeader('Content-Type', 'application/json');
            request.setHeader('client_id', settings.AQP_Client_Id__c);
            request.setHeader('client_secret', settings.AQP_Client_Secret__c);
            System.debug('endpoint: ' + request.getEndpoint());
            List<RequestGetFattura> requestData = buildGetFattura(fattura, codCliente, nContratto);
            if (!requestData.isEmpty()) {
                String requestBody = JSON.serialize(requestData.get(0));
                System.debug('Body: ' + requestBody);
                request.setBody(requestBody);
                HttpResponse response = new Http().send(request);
                res = (ResponseGetFattura) JSON.deserialize(response.getBody(), ResponseGetFattura.class);
                if (response.getStatusCode() == 200) {
                    System.debug('GetDocumentoFattura Resp OK --> ' + response.getBody());

                    //Inserire il codice per scaricare la fattura

                    res.descrizione = 'OK';
                    return res;
                } else {
                    System.debug('GetDocumentoFattura Resp KO --> ' + response.getBody());
                    System.debug('Codice di stato: ' + response.getStatusCode());
                    System.debug('Messaggio di errore: ' + response.getStatus());
                    res.descrizione = 'KO';
                    return res;
                }
            } else {
                res.descrizione = 'KO';
                return res;
            }
        } catch (Exception ex) {
            System.debug('Exception: ' + ex.getMessage());
            System.debug('Exception: ' + ex.getStackTraceString());
            AQP_ErrorLogUtility.createErrorLog('AQP_GetDocumentoFattura', 'createRequestGetDocumentoFattura', JSON.serialize(fattura + ' ' + codCliente + ' ' + nContratto), ex.getMessage(), String.valueOf(ex.getLineNumber()), 'AQP_Log_RT');
            res.descrizione = 'KO';
            return res;
        }
    }*/

    @TestVisible
    private static Map<String, String> buildGetFattura(String fattura, String codCliente, String nContratto) {
        map<string, string> requestList = new Map<string, string>();
        requestList.put('cliente', codCliente);
        requestList.put('contratto', nContratto);
        requestList.put('fattura', fattura);
        requestList.put('etichetta', 'FATTU');
        return requestList;
    }
}