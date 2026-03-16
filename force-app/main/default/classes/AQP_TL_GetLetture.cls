public with sharing class AQP_TL_GetLetture {

    public class getLetture{
        @AuraEnabled
        public getLettureInput requestData{get;set;}
    }

    public class getLettureInput {
        @AuraEnabled
        public string contractCode { get; set; }
        @AuraEnabled
        public string startingDate { get; set; } //DATA FORMATO GG-MM-AAAA
        @AuraEnabled
        public string endingDate { get; set; } //DATA FORMATO GG-MM-AAAA
        @AuraEnabled
        public string readingTypeSAP { get; set; }
    }

    public class getLettureOutput {
        @AuraEnabled
        public string Status { get; set; }
        @AuraEnabled
        public Boolean isNowInAlarm { get; set; }
        @AuraEnabled
        public getLettureErrorOutput error { get; set; }
        @AuraEnabled
        public List<getLettureReadingsOutput> readings { get; set; }
    }

    public class getLettureErrorOutput {
        @AuraEnabled
        public string Code { get; set; }
        @AuraEnabled
        public string Message { get; set; }
        @AuraEnabled
        public string Details { get; set; }
    }

    public class getLettureReadingsOutput {
        @AuraEnabled
        public string Reading { get; set; }
        @AuraEnabled
        public string meterSerialNumber { get; set; }
        @AuraEnabled
        public string Ciu { get; set; }
        @AuraEnabled
        public string waterSystemCode { get; set; }
        @AuraEnabled
        public string contractCode { get; set; }
        @AuraEnabled
        public string clientCode { get; set; }
        @AuraEnabled
        public string clientName { get; set; }
        @AuraEnabled
        public string readingDate { get; set; }
        @AuraEnabled
        public string readingType { get; set; }
        @AuraEnabled
        public string readingTypeDesc { get; set; }
        @AuraEnabled
        public string readingTypeSAP { get; set; }
        @AuraEnabled
        public string categoryTypeSAP { get; set; }
        @AuraEnabled
        public string acquisitionMode { get; set; }
        @AuraEnabled
        public boolean isInAlarm { get; set; }
        @AuraEnabled
        public List<getLetturePhotosOutput> photos { get; set; }
    }

    public class getLetturePhotosOutput {
        @AuraEnabled
        public string Name { get; set; }
        @AuraEnabled
        public string Photo { get; set; }
    }

    @auraEnabled
    public static getLettureOutput callGetLetture(string contractCode, string startingDate, string endingDate, string readingTypeSAP) {
        HttpResponse response = new HttpResponse();
        try {
            Contract ctr = [Select id,AQP_Numero_Contratto__c from Contract where id=:contractCode];
            getLettureInput request = new getLettureInput();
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
            request.readingTypeSAP = readingTypeSAP!=null?readingTypeSAP : '';
            getLetture inp = new getLetture();
            inp.requestData = request;
            HttpRequest req = new HttpRequest();
            AQP_Integrazioni__c settings = AQP_Integrazioni__c.getInstance('AQP_TL_GetLettura');
            req.setTimeout(Integer.valueOf(settings.AQP_Timeout__c));
            req.setMethod(settings.AQP_Method__c);
            if (settings.isMock__c) {
                req.setEndpoint(settings.MockEndpoint__c);
                req.setHeader('x-mock-response-name', settings.mockResponseName__c);
            } else {
                req.setEndpoint(settings.AQP_Path__c);
                req.setHeader('Content-Type', 'application/json');
                req.setHeader('client_id', settings.AQP_Client_Id__c);
                req.setHeader('client_secret', settings.AQP_Client_Secret__c);
            }

            req.setBody(JSON.serialize(inp));
            System.debug(JSON.serialize(inp));

            Http http = new Http();
            //Invoco il primaData
            response = http.send(req);
            System.debug('RES : ' + response.getBody());

            getLettureOutput resp = (getLettureOutput) JSON.deserialize(response.getBody(), getLettureOutput.class);
            return resp;
        } catch (Exception e) {
            getLettureOutput resp = new getLettureOutput();
            resp.error = new getLettureErrorOutput();
            resp.error.code = 'KO';
            resp.error.message = e.getMessage();
            resp.error.details = 'Si è verificato un errore con i sistemi richiamati.';
            return resp;
        }
    }
}