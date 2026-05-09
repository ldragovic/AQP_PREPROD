public class AQP_PC_IdRifCreditore {
    @TestVisible
    public class FatturaItem {
        @AuraEnabled
        public String numeroFattura { get; set; } // XBLNR
        @AuraEnabled
        public String importo { get; set; } // BETRW
    }
    
    @TestVisible
    public class ResponseFatturaItem {
        @AuraEnabled
        public String numeroFattura { get; set; }
        @AuraEnabled
        public String importo { get; set; }
    }
    
    @TestVisible
    public class ResponseWrapper {
        @AuraEnabled
        public String Esito { get; set; }
        @AuraEnabled
        public String Message { get; set; }
        @AuraEnabled
        public String IdRifCreditore { get; set; } // MAV
        @AuraEnabled
        public String Doc { get; set; } // base64
        @AuraEnabled
        public String NomeDoc { get; set; }
        @AuraEnabled
        public String TipoDoc { get; set; }
        @AuraEnabled
        public String ImportoTotale { get; set; }
        @AuraEnabled
        public List<ResponseFatturaItem> Array_Fatture { get; set; }
    }
    
    @AuraEnabled
    public static Object postIdRifCreditore(Boolean IncludeDocumento, List<FatturaItem> Array_Fatture) {
        String requestJson = null;
        String respJson = null;
        HttpResponse res;
        Integer statusCode;
        String statusText;
        String resBody;
        
        try {
            Boolean NotIncludeDocumento = !IncludeDocumento;
            Map<String, Object> payload = new Map<String, Object>{ 'IncludeDocumento' => NotIncludeDocumento };
            
            List<Object> fatture = new List<Object>();
            if (Array_Fatture != null) {
                for (FatturaItem f : Array_Fatture) {
                    fatture.add(new Map<String, Object>{ 'numeroFattura' => f != null ? f.numeroFattura : null, 'importo' => f != null ? f.importo : null });
                }
            }
            payload.put('Array_Fatture', fatture);
            
            requestJson = JSON.serialize(payload);
            
            HttpRequest req = new HttpRequest();
            req.setEndpoint('callout:AQP_MuleSoft/api/ID_Riferimento_Creditore_Documento_pagamento'); //confermare con MF l'endpoint
            req.setMethod('POST');
            req.setHeader('Content-Type', 'application/json');
            req.setBody(requestJson);
            req.setTimeout(60000);
            
            Http http = new Http();
            res = http.send(req);
            
            statusCode = res.getStatusCode();
            statusText = res.getStatus();
            resBody = res.getBody();
            respJson = JSON.serialize(JSON.deserializeUntyped(res.getBody())
                );
            
            if (statusCode >= 200 && statusCode < 300) {
                try {
                    ResponseWrapper parsed = (ResponseWrapper) JSON.deserialize(resBody, ResponseWrapper.class);
                    AQP_ErrorLogUtility.createErrorLog('AQP_PC_IdRifCreditore', 'postIdRifCreditore [RESPONSE_OK ' + String.valueOf(statusCode) + ' ' + statusText + ']', requestJson, 'OK', '0', 'AQP_Log_RT', cutDocParametr(respJson));
                    return parsed;
                } catch (Exception ex) {
                    AQP_ErrorLogUtility.createErrorLog('AQP_PC_IdRifCreditore', 'postIdRifCreditore [DESERIALIZE_ERR ' + String.valueOf(statusCode) + ' ' + statusText + ']', requestJson, ex.getMessage(), String.valueOf(ex.getLineNumber()), 'AQP_Log_RT', cutDocParametr(respJson));
                    return resBody;
                }
            } else {
                ResponseWrapper wrp = new ResponseWrapper();
                wrp.Esito = 'KO-Ex';
                wrp.Message = resBody;
                String errMsg = 'HTTP ' + String.valueOf(statusCode) + ' - ' + statusText;
                AQP_ErrorLogUtility.createErrorLog('AQP_PC_IdRifCreditore', 'postIdRifCreditore [RESPONSE_KO]', requestJson, errMsg, '0', 'AQP_Log_RT', cutDocParametr(respJson));
                return wrp;
            }
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_PC_IdRifCreditore', 'postIdRifCreditore [REQUEST_ERROR]', requestJson, e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT', null);
            throw new AuraHandledException(e.getMessage());
        }
    }

    private static String cutDocParametr(String jsonStr) {
        if (String.isBlank(jsonStr)) {
            return jsonStr;
        }
        try {
            Map<String, Object> respMap = (Map<String, Object>) JSON.deserializeUntyped(jsonStr);
            if (respMap != null && respMap.containsKey('Doc') && respMap.get('Doc') instanceof String) {
                String docStr = (String) respMap.get('Doc');
                if (docStr != null && docStr.length() > 100) {
                    respMap.put('Doc', docStr.substring(0, 100));
                }
                return JSON.serialize(respMap);
            }
        } catch (Exception ex) {
            return jsonStr;
        }
        return jsonStr;
    }
}