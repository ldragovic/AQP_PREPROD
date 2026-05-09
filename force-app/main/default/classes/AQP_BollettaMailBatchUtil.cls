public class AQP_BollettaMailBatchUtil {

    public class CaAction {
        @AuraEnabled public String CA { get; set; }
        @AuraEnabled public String Azione { get; set; }       // "A" o "D"
        @AuraEnabled public String CanaleAzione { get; set; } // Email / SMS / Email_SMS
    }

    public class ResponseWrapper {
        @AuraEnabled public Message MESSAGE { get; set; }
        @AuraEnabled public List<OutputItem> OUTPUT { get; set; }
    }

    public class Message {
        @AuraEnabled public String E_MSG { get; set; }
    }

    public class OutputItem {
        @AuraEnabled public String CONTRACT_ACCOUNT { get; set; }
        @AuraEnabled public String E_MSG { get; set; }
    }

    public static ResponseWrapper postBollettaMailSync(
        Boolean AggiornaBP,
        String BP,
        String Email,
        String Cellulare,
        String Azione,
        List<CaAction> Array_CA
    ) {
        String requestJson;
        String respJson;
        try {
            List<Object> caList = new List<Object>();
            if (Array_CA != null) {
                for (CaAction ca : Array_CA) {
                    caList.add(new Map<String, Object>{
                        'CA'           => ca.CA,
                        'AZIONE'       => ca.Azione,
                        'CANALEAZIONE' => ca.CanaleAzione
                    });
                }
            }

            Map<String, Object> input = new Map<String, Object>{
                'BP'        => BP,
                'EMAIL'     => Email,
                'AZIONE'    => Azione,
                'CELLULARE' => Cellulare,
                'FLAG_SMS'  => String.isNotBlank(Cellulare) ? 'X' : null
            };

            Map<String, Object> payload = new Map<String, Object>{
                'input'            => input,
                'contract_account' => caList
            };

            requestJson = JSON.serialize(payload);
            System.debug('AQP_BollettaMailBatchUtil request: ' + requestJson);

            HttpRequest req = new HttpRequest();
            req.setEndpoint('callout:AQP_MuleSoft/api/BollettaMail');
            req.setMethod('POST');
            req.setHeader('Content-Type', 'application/json');
            req.setBody(requestJson);

            Http http = new Http();
            HttpResponse res = http.send(req);

            if (res.getStatusCode() >= 200 && res.getStatusCode() < 300) {
                String resBody = res.getBody();
                String statusLabel = String.valueOf(res.getStatusCode()) + ' ' + res.getStatus();
                try {
                    respJson = JSON.serialize(JSON.deserializeUntyped(resBody));
                } catch (Exception ex) {
                    respJson = resBody;
                }
                try {
                    ResponseWrapper parsed = (ResponseWrapper) JSON.deserialize(resBody, ResponseWrapper.class);
                    AQP_ErrorLogUtility.createErrorLog('AQP_BollettaMailBatchUtil', 'postBollettaMailSync [RESPONSE_OK ' + statusLabel + ']', requestJson, 'OK', '0', 'AQP_Log_RT', respJson);
                    if (parsed == null || parsed.MESSAGE == null || String.isBlank(parsed.MESSAGE.E_MSG)) {
                        AQP_ErrorLogUtility.createErrorLog('AQP_BollettaMailBatchUtil', 'postBollettaMailSync [RESPONSE_KO ' + statusLabel + ']', requestJson, 'Risposta non valida', '0', 'AQP_Log_RT', respJson);
                    } else if (!'OK'.equalsIgnoreCase(parsed.MESSAGE.E_MSG)) {
                        AQP_ErrorLogUtility.createErrorLog('AQP_BollettaMailBatchUtil', 'postBollettaMailSync [RESPONSE_KO ' + statusLabel + ']', requestJson, 'E_MSG=' + parsed.MESSAGE.E_MSG, '0', 'AQP_Log_RT', respJson);
                    }
                    return parsed;
                } catch (Exception ex) {
                    AQP_ErrorLogUtility.createErrorLog('AQP_BollettaMailBatchUtil', 'postBollettaMailSync [DESERIALIZE_ERR ' + statusLabel + ']', requestJson, ex.getMessage(), String.valueOf(ex.getLineNumber()), 'AQP_Log_RT', respJson);
                    throw ex;
                }
            } else {
                String errMsg = 'HTTP ' + res.getStatusCode() + ' - ' + res.getStatus();
                String resBody = res.getBody();
                try {
                    respJson = JSON.serialize(JSON.deserializeUntyped(resBody));
                } catch (Exception ex) {
                    respJson = resBody;
                }
                AQP_ErrorLogUtility.createErrorLog('AQP_BollettaMailBatchUtil', 'postBollettaMailSync [RESPONSE_KO]', requestJson, errMsg, '0', 'AQP_Log_RT', respJson);
                throw new CalloutException(errMsg + ': ' + resBody);
            }

        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_BollettaMailBatchUtil', 'postBollettaMailSync [REQUEST_ERROR]', requestJson, e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT', respJson);
            throw e;
        }
    }
}