public with sharing class AQP_TL_GetAllarmi {

    public class getAllarmi{
        @AuraEnabled
        public getAllarmiInput requestData{get;set;}
    }

    public class getAllarmiInput {
        @AuraEnabled
        public String contractCode { get; set; }
        @AuraEnabled
        public String startingDate { get; set; }
        @AuraEnabled
        public String endingDate { get; set; }
    }

    public class getAllarmiOutput {
        @AuraEnabled
        public String status { get; set; }
        @AuraEnabled
        public getAllarmiErrorOutput error { get; set; }
        @AuraEnabled
        public List<getAllarmiAlarmOutput> allarms { get; set; }
    }

    public class getAllarmiErrorOutput {
        @AuraEnabled
        public String code { get; set; }
        @AuraEnabled
        public String message { get; set; }
        @AuraEnabled
        public String details { get; set; }
    }

    public class getAllarmiAlarmOutput {
        @AuraEnabled
        public String alarmId { get; set; }
        @AuraEnabled
        public String alarmTypeId { get; set; }
        @AuraEnabled
        public String alarmTypeDesc { get; set; }
        @AuraEnabled
        public String measureGroupId { get; set; }
        @AuraEnabled
        public String alarmStatus { get; set; }
        @AuraEnabled
        public String severity { get; set; }
        @AuraEnabled
        public String sourceTypeId { get; set; }
        @AuraEnabled 
        public String note { get; set; }
        @AuraEnabled
        public String ciu { get; set; }
        @AuraEnabled
        public String waterSystemCode { get; set; }
        @AuraEnabled
        public string openDate { get; set; }
        @AuraEnabled
        public string closeDate { get; set; }
    }

    @AuraEnabled
    public static getAllarmiOutput callGetAllarmi(String contractCode, String startingDate, String endingDate) {
        HttpResponse response = new HttpResponse();

        try {
            Contract ctr = [Select id,AQP_Numero_Contratto__c from Contract where id=:contractCode];
            getAllarmiInput request = new getAllarmiInput();
            request.contractCode = ctr.AQP_Numero_Contratto__c;
            if(startingDate!=null && startingDate!='')
            {
                string data = startingDate.split('-')[2] + '-' + startingDate.split('-')[1] + '-' + startingDate.split('-')[0];
                request.startingDate = data;
            }else{
                request.startingDate = '';
            }
             if(endingDate!=null && endingDate!='') 
            {
                string data = endingDate.split('-')[2] + '-' + endingDate.split('-')[1] + '-' + endingDate.split('-')[0];
                request.endingDate = data;
            }else{
                request.endingDate = ''; 
            }
            getAllarmi input = new getAllarmi();
            input.requestData = request;


            HttpRequest req = new HttpRequest();
            AQP_Integrazioni__c settings = AQP_Integrazioni__c.getInstance('AQP_TL_GetAllarmi');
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

            req.setBody(JSON.serialize(input));

            Http http = new Http();
            //Invoco il primaData
            response = http.send(req);
            System.debug('RES : ' + response.getBody());

            getAllarmiOutput resp = (getAllarmiOutput) JSON.deserialize(response.getBody(), getAllarmiOutput.class);
            return resp;
        } catch (Exception e) {
            getAllarmiOutput resp = new getAllarmiOutput();
            resp.error = new getAllarmiErrorOutput();
            resp.error.code = 'KO';
            resp.error.message = e.getMessage();
            resp.error.details = 'Si è verificato un errore con i sistemi richiamati.';
            return resp;
        }
    }
}