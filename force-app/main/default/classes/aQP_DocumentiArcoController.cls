public with sharing class aQP_DocumentiArcoController {
    private static String continuationLabel;

    public class Documents {
        @AuraEnabled
        public List<Documento> listaDocumenti { get; set; }
        @AuraEnabled
        public Esito result { get; set; }
    }

    public class Documento {
        @AuraEnabled
        public string titoloDocumento { get; set; }
        @AuraEnabled
        public string classeDocumento { get; set; }
        @AuraEnabled
        public string idFascicolo { get; set; }
        @AuraEnabled
        public string idDocumento { get; set; }
        @AuraEnabled
        public string documentoAllegato { get; set; }
        @AuraEnabled
        public string cartaceoConservato { get; set; }
        @AuraEnabled
        public string codiceCliente { get; set; }
    }

    public class Esito {
        @AuraEnabled
        public string code { get; set; }
        @AuraEnabled
        public string message { get; set; }
    }

    public class InfoWrp {
        @AuraEnabled
        public string nomeUtente { get; set; }
        @AuraEnabled
        public string ticketId { get; set; }
    }

    @AuraEnabled(continuation=true)
    public static Object getDocuments(string caseId) {
        try {
            Integer requestTimeout = 10;
            Continuation con = new Continuation(requestTimeout);
            con.continuationMethod = 'asyncGetDocument';
            Case c = [SELECT AQP_TICKET_ID__c FROM Case WHERE Id = :caseId LIMIT 1];
            AQP_Integrazioni__c arcoEndPoint = AQP_Integrazioni__c.getValues('AQP_Arco');
            HttpRequest req = new HttpRequest();
            string endpoint = arcoEndPoint.AQP_Path__c + c.AQP_TICKET_ID__c;
            System.debug('Endpoint : ' + endpoint);
            req.setEndpoint(endpoint);
            req.setMethod(arcoEndPoint.AQP_Method__c);
            req.setHeader('client_id', arcoEndPoint.AQP_Client_Id__c);
            req.setHeader('client_secret', arcoEndPoint.AQP_Client_Secret__c);
            con.addHttpRequest(req);
            con.state = 'test';
            //For ApexTesting
            continuationLabel = con.addHttpRequest(req);
            return con;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    //Metodo per gestire la response del servizio
    @AuraEnabled
    public static Object asyncGetDocument(List<String> labels, Object state) {
        HttpResponse res = Continuation.getResponse(labels[0]);
        Documents result = (Documents) JSON.deserialize(res.getBody(), Documents.class);
        system.debug('***** RESPONSE : ' + result);
        return result;
    }

    @AuraEnabled
    public static InfoWrp getInfo(string caseId) {
        InfoWrp wrp = new InfoWrp();
        wrp.ticketId = [SELECT AQP_TICKET_ID__c FROM case WHERE Id = :caseId LIMIT 1].AQP_TICKET_ID__c;
        wrp.nomeUtente = [SELECT id, AQP_Utente__c FROM User WHERE id = :UserInfo.getUserId() LIMIT 1].AQP_Utente__c;
        return wrp;
    }

    @AuraEnabled(cacheable=true)
    public static Boolean isCommunityUser(String communityProfileName) {
        String userProfileName = [SELECT Profile.Name FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1].Profile.Name;
        return userProfileName == communityProfileName;
    }

    @AuraEnabled(cacheable=true)
    public static String getDocumentoArco(String IdFascicolo, String IdDocumento) {
        if (String.isEmpty(IdFascicolo) || String.isEmpty(IdDocumento)) {
            throw new CalloutException('Errore: IdFascicolo e IdDocumento sono obbligatori');
        }

        AQP_Integrazioni__c integrazione = AQP_Integrazioni__c.getValues('AQP_GetDocumento_Arco');
        String endpoint = integrazione.AQP_Path__c;
        String clientId = integrazione.AQP_Client_Id__c;
        String clientSecret = integrazione.AQP_Client_Secret__c;
        String methodReq = integrazione.AQP_Method__c;

        //String endpoint = integrazione.MockEndpoint__c;

        HttpRequest req = new HttpRequest();
        String fullUrl = endpoint + '?idFascicolo=' + EncodingUtil.urlEncode(IdFascicolo, 'UTF-8') + '&idDocumento=' + EncodingUtil.urlEncode(IdDocumento, 'UTF-8');
        req.setEndpoint(fullUrl);
        //req.setMethod('GET');
        req.setHeader('Content-Type', 'application/json');
        req.setHeader('client_id', clientId);
        req.setHeader('client_secret', clientSecret);
        req.setMethod(methodReq);

        System.debug('Endpoint: ' + req.getEndpoint());
        System.debug('Body: ' + req.getBody());

        Http http = new Http();
        try {
            HttpResponse res = http.send(req);
            if (res.getStatusCode() == 200) {
                //TODO Gestire logica custom
                return res.getBody();
            } else {
                throw new CalloutException('Errore API: ' + res.getBody());
                /*AQP_ErrorLogUtility.createErrorLog('aQP_DocumentiArcoController', 'getDocumentoArco', endpoint, JSON.serialize(res), '', 'AQP_Log_RT');
                 return null;*/
            }
        } catch (Exception e) {
            throw new CalloutException('Errore durante la chiamata API: ' + e.getMessage());
            /*AQP_ErrorLogUtility.createErrorLog('aQP_DocumentiArcoController', 'getDocumentoArco', endpoint, JSON.serialize(res), '', 'AQP_Log_RT');
             return null;*/
        }
    }
}