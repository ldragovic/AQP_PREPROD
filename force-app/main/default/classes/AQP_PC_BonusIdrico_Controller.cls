public with sharing class AQP_PC_BonusIdrico_Controller {

    @TestVisible
    public class ResponseWrapper {
        @AuraEnabled public String Esito   { get; set; } // 1,2,3,4,5,99
        @AuraEnabled public String Message { get; set; }
    }

    @AuraEnabled
    public static Object callBonus(String codiceFiscale, String anno) {
        String Endpnt;
        HttpResponse res;
        Integer statusCode;
        String statusText;
        String resBody;

        try {
            Map<String, Object> reqParams = new Map<String, Object>();
            reqParams.put('CodiceFiscale', 
                String.isBlank(codiceFiscale) ? null : codiceFiscale.trim().toUpperCase()
            );
            reqParams.put('Anno', 
                String.isBlank(anno) ? null : anno.trim()
            );

            HttpRequest req = new HttpRequest();
            req.setEndpoint(
                'callout:AQP_MuleSoft/api/BonusSocialeIdrico' +
                AQP_SAPUtility.buildQueryString(reqParams)
            );
            req.setMethod('GET');
            req.setHeader('Content-Type', 'application/json');
            req.setTimeout(60000);

            Http http = new Http();
            res = http.send(req);

            statusCode = res.getStatusCode();
            statusText = res.getStatus();
            resBody    = res.getBody();
            Endpnt     = req.getEndpoint();

            if (statusCode >= 200 && statusCode < 300) {
                try {
                    ResponseWrapper parsed = (ResponseWrapper) JSON.deserialize(resBody, ResponseWrapper.class);

                    /*AQP_ErrorLogUtility.createErrorLog(
                        'AQP_PC_BonusIdrico_Controller',
                        'callBonus [RESPONSE_OK ' + String.valueOf(statusCode) + ' ' + statusText + ']',
                        req.getEndpoint(),
                        'OK',
                        '0',
                        'AQP_Log_RT',
                        resBody
                    );*/
                    return parsed;

                } catch (Exception ex) {
                    /*AQP_ErrorLogUtility.createErrorLog(
                        'AQP_PC_BonusIdrico_Controller',
                        'callBonus [DESERIALIZE_ERR ' + String.valueOf(statusCode) + ' ' + statusText + ']',
                        req.getEndpoint(),
                        ex.getMessage(),
                        String.valueOf(ex.getLineNumber()),
                        'AQP_Log_RT',
                        resBody
                    );*/
                    return resBody;
                }
            } else {
                String errMsg = 'HTTP ' + String.valueOf(statusCode) + ' - ' + statusText;
                /*AQP_ErrorLogUtility.createErrorLog(
                    'AQP_PC_BonusIdrico_Controller',
                    'callBonus [RESPONSE_KO]',
                    req.getEndpoint(),
                    errMsg,
                    '0',
                    'AQP_Log_RT',
                    resBody
                );*/
                return errMsg + ' | Body: ' + resBody;
            }
        } catch (Exception e) {
            /*AQP_ErrorLogUtility.createErrorLog(
                'AQP_PC_BonusIdrico_Controller',
                'callBonus [REQUEST_ERROR]',
                Endpnt,
                e.getMessage(),
                String.valueOf(e.getLineNumber()),
                'AQP_Log_RT',
                null
            );*/
            throw new AuraHandledException(e.getMessage());
        }
    }
}