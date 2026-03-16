public class AQP_AvanzamentoLavoriController {
    @TestVisible
    class Response {
        @AuraEnabled
        public String IntegrationStatus { get; set; }
        @AuraEnabled
        public String IntegrationMessage { get; set; }
        @AuraEnabled
        public String Stato { get; set; }
        @AuraEnabled
        public Informazioni Informazioni { get; set; }
    }

    @TestVisible
    class Informazioni {
        @AuraEnabled
        public String Data { get; set; }
        @AuraEnabled
        public String Descrizione { get; set; }
    }

    @AuraEnabled(continuation=true)
    public static Object getAvanzamentoLavori(String caseId) {
        Response rsp = new Response();
        try {
            Integer requestTimeout = 10;
            Continuation con = new Continuation(requestTimeout);
            con.continuationMethod = 'asyncGetLavorazione';
            List<Case> caseInfo = [SELECT id, AQP_TICKET_ID__c FROM Case WHERE Id = :caseId LIMIT 1];

            AQP_Integrazioni__c integrazione = AQP_Integrazioni__c.getValues('AQP_GetAvanzamentoLavori');
            String baseUrlEndpoint = integrazione.AQP_Path__c;
            String ticketId = caseInfo.get(0).AQP_TICKET_ID__c;

            Http http = new Http();
            HttpRequest request = new HttpRequest();
            String endpoint = baseUrlEndpoint + '?Ticket_ID=' + EncodingUtil.urlEncode(ticketId, 'UTF-8');
            request.setEndpoint(endpoint);
            System.debug('endPoint*****' + endpoint);
            request.setMethod(integrazione.AQP_Method__c);
            request.setHeader('client_id', integrazione.AQP_Client_Id__c);
            request.setHeader('client_secret', integrazione.AQP_Client_Secret__c);
            con.addHttpRequest(request);
            // continuationLabel = con.addHttpRequest(request);
            // HttpResponse response = http.send(request);
            // if(response.getStatusCode() == 200){
            //     rsp = (Response) JSON.deserialize(response.getBody(), Response.class);
            // }else{
            //     rsp.IntegrationStatus = 'KO';
            //     rsp.IntegrationMessage = 'Http Error ' + response.getStatusCode();
            // }

            return con;
        } catch (Exception e) {
            // rsp.IntegrationStatus = 'KO';
            // rsp.IntegrationMessage = String.valueOf(e.getCause());
            // return rsp;
            throw new AuraHandledException(e.getMessage());
        }
    }

    //Metodo per gestire la response del servizio
    @AuraEnabled
    public static Object asyncGetLavorazione(List<String> labels, Object state) {
        HttpResponse res = Continuation.getResponse(labels[0]);
        Response result = (Response) JSON.deserialize(res.getBody(), Response.class);
        System.debug('res.getBody*****' + res.getBody());
        System.debug('Result*****' + result);

        return result;
    }
}