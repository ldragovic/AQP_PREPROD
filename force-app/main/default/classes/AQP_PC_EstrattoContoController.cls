public with sharing class AQP_PC_EstrattoContoController {
    public class wrapperEstrattoConto {
        @AuraEnabled
        public List<Map<String, Object>> response { get; set; }
        @AuraEnabled
        public string esito { get; set; }
        @AuraEnabled
        public string messaggio { get; set; }
    }
    
    @AuraEnabled
    public static wrapperEstrattoConto getEstrattoConto(string codiceBP, string codiceCA, string numeroContratto) {
        wrapperEstrattoConto response = new wrapperEstrattoConto();
        try {
            HttpRequest req = new HttpRequest();
            Http h = new Http();
            string faden = '9999-12-31';
            AQP_Integrazioni__c infoIntegrazione = AQP_Integrazioni__c.getInstance('AQP_SAP_EC');
            req.setMethod(infoIntegrazione.AQP_Method__c);
            req.setHeader('Content-Type', 'application/json');
            req.setHeader('client_id', infoIntegrazione.AQP_Client_Id__c);
            req.setHeader('client_secret', infoIntegrazione.AQP_Client_Secret__c);
            Map<String, String> reqBody = new Map<String, String>();
            reqBody.put('I_GPART', codiceBP);
            reqBody.put('I_VKONT', codiceCA);
            reqBody.put('I_VERTRAG', numeroContratto);
            reqBody.put('I_FAEDN', faden);
            reqBody.put('I_PARTITE', 'T');
            reqBody.put('I_TIPOPART', 'T');
            reqBody.put('I_SOLL', 'T');
            reqBody.put('I_RATE', 'T');
            System.debug('PARAMETRI ESTRATTO CONTO : ' + JSON.serialize(reqBody));
            req.setBody(JSON.serializePretty(reqBody));
            req.setEndpoint('callout:schedaClientiMS' + infoIntegrazione.AQP_Path__c);
            req.setBody(JSON.serialize(reqBody, true));
            HttpResponse res = h.send(req);
            List<Map<String, Object>> responseMap = new List<Map<string, Object>>();
            if (res.getStatusCode() == 201) {
                responseMap = AQP_SAPUtility.prepareResult(res);
                response.esito = 'OK';
                response.response = responseMap;
            } else {
                response.esito = 'KO';
                response.messaggio = 'Si è verificato un errore';
            }
        } catch (Exception e) {
            response.esito = 'KO';
            response.messaggio = e.getMessage();
        }
        
        return response;
    }
    
    @AuraEnabled
    public static Object callNexiHandler(String id_carrello, String importo, String resultUrl, String cancelUrl){
        try {
            return AQP_PC_NexiPaymentController.processNexiPayment(importo, id_carrello, resultUrl, cancelUrl);
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    @AuraEnabled
    public static Object callPagoPAHandler(string id_carrello, string importo, string bpId){
        try {
            return AQP_PC_PagoPaPaymentController.processPagoPaPayment(importo,id_carrello,bpId);
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
}