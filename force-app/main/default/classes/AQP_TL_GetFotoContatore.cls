public with sharing class AQP_TL_GetFotoContatore {

    public class getFotoContatore{
        @AuraEnabled
        public getFotoContatoreInput requestData { get; set; }
    }

    public class getFotoContatoreInput {
        @AuraEnabled
        public String photoName { get; set; }
    }

    public class getFotoContatoreOutput {
        @AuraEnabled
        public String Status { get; set; }
        @AuraEnabled
        public getFotoContatoreErrorOutput error { get; set; }
        @AuraEnabled
        public String photoName { get; set; }
        @AuraEnabled
        public String Photo { get; set; } // Base64 encoded file
    }

    public class getFotoContatoreErrorOutput {
        @AuraEnabled
        public String Code { get; set; }
        @AuraEnabled
        public String Message { get; set; }
        @AuraEnabled
        public String Details { get; set; }
    }

    @AuraEnabled
    public static getFotoContatoreOutput callGetFotoContatore(String photoName) {
        HttpResponse response = new HttpResponse();

        try {
            getFotoContatoreInput request = new getFotoContatoreInput();
            request.photoName = photoName;
            getFotoContatore inp = new getFotoContatore();
            inp.requestData = request;

            HttpRequest req = new HttpRequest();
            AQP_Integrazioni__c settings = AQP_Integrazioni__c.getInstance('AQP_TL_GetFotoContatore');
            req.setEndpoint(settings.AQP_Path__c);
            req.setTimeout(Integer.valueOf(settings.AQP_Timeout__c));
            req.setMethod(settings.AQP_Method__c);
            if (settings.isMock__c) {
                req.setEndpoint(settings.MockEndpoint__c);
                req.setHeader('x-mock-response-name', settings.mockResponseName__c);
            } else {
                req.setHeader('Content-Type', 'application/json');
                req.setHeader('client_id', settings.AQP_Client_Id__c);
                req.setHeader('client_secret', settings.AQP_Client_Secret__c);
            }

            req.setBody(JSON.serialize(inp));

            Http http = new Http();
            response = http.send(req);
            System.debug('RES : ' + response.getBody());

            getFotoContatoreOutput resp = (getFotoContatoreOutput) JSON.deserialize(response.getBody(), getFotoContatoreOutput.class);
            return resp;
        } catch (Exception e) {
            getFotoContatoreOutput resp = new getFotoContatoreOutput();
            resp.error = new getFotoContatoreErrorOutput();
            resp.error.code = 'KO';
            resp.error.message = e.getMessage();
            resp.error.details = 'Si è verificato un errore con i sistemi richiamati.';
            return resp;
        }
    }
}