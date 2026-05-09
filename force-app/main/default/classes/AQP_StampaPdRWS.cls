public with sharing class AQP_StampaPdRWS {
    public class StampaPDRRequest {
        public String CaseNumber;
        public String IdCallout;
        public String NPianoRata;
        public String BP;
        public String CA;
        public String Email;
    }

    public class StampaPDRResponse {
        public String ESITO;
        public String CODESITO;
        public String MESSAGGIO;
        public Boolean success { get; set; }
        public String message { get; set; }
    }
    public static List<String> missingFieldList;

    public static StampaPDRResponse sendStampaPdR(Id caseId) {
        StampaPDRResponse response = new StampaPDRResponse();
        StampaPDRRequest request = createReqStampaPdR(caseId);
        try {
            if (hasMissingRequiredFields(request)) {
                response.ESITO = 'KO';
                response.success = false;
                response.message = 'Informazioni per la chiamata Stampa PdR incomplete o non disponibili '+missingFieldList;
                return response;
            }
            HttpRequest httpRequest = new HttpRequest();
            Http http = new Http();
            AQP_Integrazioni__c settings = AQP_Integrazioni__c.getInstance('AQP_StampaPdR');
            httpRequest.setEndpoint(settings.AQP_Path__c);
            httpRequest.setTimeout(Integer.valueOf(settings.AQP_Timeout__c));
            httpRequest.setMethod(settings.AQP_Method__c);
            if (settings.isMock__c) {
                httpRequest.setHeader('x-mock-response-name', settings.AQP_Client_Id__c);
            } else {
                httpRequest.setHeader('Content-Type', 'application/json');
                httpRequest.setHeader('client_id', settings.AQP_Client_Id__c);
                httpRequest.setHeader('client_secret', settings.AQP_Client_Secret__c);
            }
            httpRequest.setBody(JSON.serialize(request));
            HttpResponse res = http.send(httpRequest);
            if (res.getStatusCode() >= 200 && res.getStatusCode() <= 299) {
                String responseBody = res.getBody();
                StampaPDRResponse responseApi = (StampaPDRResponse) JSON.deserialize(responseBody, StampaPDRResponse.class);
                if (responseApi.ESITO == 'OK') {
                    responseApi.success = true;
                    responseApi.message= createTaskWFSAP(caseId,JSON.serialize(request),JSON.serialize(responseApi),responseApi);
                    AQP_ErrorLogUtility.createErrorLog('AQP_StampaPdRWS', 'sendStampaPdR', JSON.serialize(request), JSON.serialize(responseApi), '0', 'AQP_Log_RT');
                    return responseApi;
                } else {
                    responseApi.success = false;
                    responseApi.message= createTaskWFSAP(caseId,JSON.serialize(request),JSON.serialize(responseApi),responseApi);
                    AQP_ErrorLogUtility.createErrorLog('AQP_StampaPdRWS', 'sendStampaPdR', JSON.serialize(request), JSON.serialize(responseApi), '0', 'AQP_Log_RT');
                    return responseApi;
                }
            }else{
                AQP_ErrorLogUtility.createErrorLog('AQP_StampaPdRWS', 'sendStampaPdR', JSON.serialize(request), res.getBody(), '', AQP_Constants.AQP_LOG_EXCEPTION_RT);
                StampaPDRResponse responseError = new StampaPDRResponse();
                responseError.ESITO = 'KO';
                responseError.success = false;
                responseError.message= createTaskWFSAP(caseId,JSON.serialize(request),res.getBody(),responseError);
                return responseError;
            }

        }catch (Exception e){
            AQP_ErrorLogUtility.createErrorLog('AQP_StampaPdRWS', 'sendStampaPdR', '', e.getMessage(), String.valueOf(e.getLineNumber()), AQP_Constants.AQP_LOG_EXCEPTION_RT);
            response.ESITO = 'KO';
            response.success = false;
            response.message = createTaskWFSAP(caseId,JSON.serialize(request),JSON.serialize(response),response);
            return response;
        }

    }

    private static StampaPDRRequest createReqStampaPdR(Id caseId) {
        StampaPDRRequest req = new StampaPDRRequest();
        List<Case> caseList = [SELECT Id,AQP_TICKET_ID__c,Account.AQP_Business_Partner__c,AQP_BillingAccount__r.AQP_Conto_Contrattuale__c,AQP_Email_Ricontatto__c,AQP_Indirizzo_Email__c,AQP_Numero_Piano_Rata_Testo__c FROM Case WHERE Id=:caseId];
        if(!caseList.isEmpty()){
            req.CaseNumber = caseList[0].AQP_TICKET_ID__c;
            req.IdCallout = createIdCallout(caseId);
            req.BP = caseList[0].Account.AQP_Business_Partner__c != null ? caseList[0].Account.AQP_Business_Partner__c : null;
            req.CA = caseList[0].AQP_BillingAccount__r.AQP_Conto_Contrattuale__c != null ? caseList[0].AQP_BillingAccount__r.AQP_Conto_Contrattuale__c : null;
            req.Email = caseList[0].AQP_Indirizzo_Email__c!= null ? caseList[0].AQP_Indirizzo_Email__c:null;
            req.NPianoRata = caseList[0].AQP_Numero_Piano_Rata_Testo__c != null ? caseList[0].AQP_Numero_Piano_Rata_Testo__c : null;
        }
        return req;
    }

    public static Boolean hasMissingRequiredFields(StampaPDRRequest req) {
        Map<String, Object> fieldsToCheck = new Map<String, Object>{
                'CaseNumber'   => req.CaseNumber,
                'IdCallout'    => req.IdCallout,
                'NPianoRata'   => req.NPianoRata,
                'BP'           => req.BP,
                'CA'           => req.CA
        };
        List<String> missingFields = new List<String>();
        for (String fieldName : fieldsToCheck.keySet()) {
            Object val = fieldsToCheck.get(fieldName);
            if (val == null || (val instanceof String && String.isBlank((String) val))) {
                missingFields.add(fieldName);
            }
        }
        if (!missingFields.isEmpty()) {
            System.debug('Missing required fields: ' + missingFields);
            missingFieldList = missingFields;
            return true;
        } else {
            return false;
        }
    }
    public static String createIdCallout(String ticketId) {
        String idCallout;
        Blob b = Crypto.GenerateAESKey(128);
        String h = EncodingUtil.ConvertTohex(b);
        idCallout = ticketId + h.substring(0, 10);
        return idCallout;
    }
    public static String createTaskWFSAP(Id caseId,String req,String resp,StampaPDRResponse respStPdr){
        String messageRet= respStPdr.MESSAGGIO;
        Task_WFSAP__c ts = new Task_WFSAP__c();
        ts.AQP_Request__c = req;
        ts.AQP_Response__c = resp;
        ts.AQP_Case__c = caseId;
        ts.AQP_Esito__c = respStPdr.ESITO;
        ts.AQP_Nome_WFSAP__c = 'Stampa PdR';
        insert ts;
        return messageRet;
    }
}