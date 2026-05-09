/**
 * @description       : 
 * @author            : s.piccinelli@almaviva.it
 * @group             : 
 * @last modified on  : 10-21-2025
 * @last modified by  : s.piccinelli@almaviva.it
**/
public without sharing class AQP_TL_GetLetture {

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
        @AuraEnabled
        public Boolean billed { get; set; }
    }

    public class getLetturePhotosOutput {
        @AuraEnabled
        public string Name { get; set; }
        @AuraEnabled
        public string Photo { get; set; }
    }
    @AuraEnabled
    public static getLettureOutput callGetLetture(String contractCode, String startingDate, String endingDate, String readingTypeSAP) {
        HttpResponse response;
        String requestJson = null;
        String resBody = null;

        System.debug('contractCode: ' + contractCode);

        try {
            // Recupero contratto SF per ottenere il numero contratto AQP
            Contract ctr = [
                SELECT Id, AQP_Numero_Contratto__c 
                FROM Contract 
                WHERE Id = :contractCode
            ];

            // Costruzione request per Mule
            getLettureInput request = new getLettureInput();
            request.contractCode = ctr.AQP_Numero_Contratto__c;

            if (startingDate != null && startingDate != '') {
                String data = startingDate.split('-')[2] + '-' + startingDate.split('-')[1] + '-' + startingDate.split('-')[0];
                request.startingDate = data;
            } else {
                request.startingDate = '';
            }

            if (endingDate != null && endingDate != '') {
                String data = endingDate.split('-')[2] + '-' + endingDate.split('-')[1] + '-' + endingDate.split('-')[0];
                request.endingDate = data;
            } else {
                request.endingDate = '';
            }

            request.readingTypeSAP = (readingTypeSAP != null) ? readingTypeSAP : '';

            getLetture inp = new getLetture();
            inp.requestData = request;

            // Serializzo una sola volta così la uso sia per il body che per il log
            requestJson = JSON.serialize(inp);
            System.debug('REQUEST JSON AQP_TL_GetLetture: ' + requestJson);

            // Configurazione integrazione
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

            req.setBody(requestJson);

            Http http = new Http();
            response = http.send(req);

            Integer statusCode = response.getStatusCode();
            String statusText = response.getStatus();
            resBody = response.getBody();

            System.debug('RES STATUS AQP_TL_GetLetture: ' + statusCode + ' - ' + statusText);
            System.debug('RES BODY AQP_TL_GetLetture: ' + resBody);

            // Log di integrazione stile AQP_PC_AutoLettura_Controller
            if (statusCode >= 200 && statusCode < 300) {
                // RESPONSE_OK
                AQP_ErrorLogUtility.createErrorLog(
                    'AQP_TL_GetLetture',
                    'callGetLetture [RESPONSE_OK ' + String.valueOf(statusCode) + ' ' + statusText + ']',
                    requestJson,
                    'OK',
                    '0',
                    'AQP_Log_RT',
                    JSON.serialize(resBody)
                );
            } else {
                // RESPONSE_KO HTTP
                String errMsg = 'HTTP ' + String.valueOf(statusCode) + ' - ' + statusText;

                AQP_ErrorLogUtility.createErrorLog(
                    'AQP_TL_GetLetture',
                    'callGetLetture [RESPONSE_KO]',
                    requestJson,
                    errMsg,
                    '0',
                    'AQP_Log_RT',
                    JSON.serialize(resBody)
                );
            }

            // Deserializzo comunque il body come prima
            getLettureOutput resp = (getLettureOutput) JSON.deserialize(resBody, getLettureOutput.class);
            return resp;

        } catch (Exception e) {
            // Gestione errore log + output KO
            AQP_ErrorLogUtility.createErrorLog(
                'AQP_TL_GetLetture',
                'callGetLetture [REQUEST_ERROR]',
                requestJson,
                e.getMessage(),
                String.valueOf(e.getLineNumber()),
                'AQP_Log_RT',
                null
            );

            getLettureOutput resp = new getLettureOutput();
            resp.error = new getLettureErrorOutput();
            resp.error.code = 'KO';
            resp.error.message = e.getMessage();
            resp.error.details = 'Si è verificato un errore con i sistemi richiamati.';
            return resp;
        }
    }

}