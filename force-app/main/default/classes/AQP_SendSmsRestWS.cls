/**************
 *
 *    *Authors: Raffaele Mauriello
 *    *Description: INVIA_SMS
 *    *Data: 12/03/2024
 *    *TestClass
 *
 *************/

public with sharing class AQP_SendSmsRestWS {
    public class smsInput {
        public String Numero { get; set; }
        public String Testo { get; set; }
    }

    public class smsOutput {
        public String Esito { get; set; } //1 = OK 2 = KO
        public String Descrizione { get; set; }
    }

    @AuraEnabled
    public static smsOutput sendSms(String Numero, String Testo) {
        try {
            Http h = new Http();
            HttpRequest req = new HttpRequest();

            AQP_Integrazioni__c smsConfig = AQP_Integrazioni__c.getInstance('AQP_SMS');
            if (smsConfig != null && String.isNotBlank(smsConfig.AQP_Path__c) && smsConfig.AQP_Timeout__c != null && smsConfig.AQP_Client_Id__c != null && smsConfig.AQP_Client_Secret__c != null) {
                smsInput inp = new smsInput();
                inp.Numero = Numero;
                inp.Testo = Testo;

                //*Creiamo le request
                req.setEndpoint(smsConfig.AQP_Path__c);
                req.setHeader('client_id', smsConfig.AQP_Client_Id__c);
                req.setHeader('client_secret', smsConfig.AQP_Client_Secret__c);
                req.setHeader('Content-Type', 'application/json');
                req.setMethod('POST');
                req.setTimeout(Integer.valueOf(smsConfig.AQP_Timeout__c));
                req.setBody(JSON.serialize(inp));

                HttpResponse res = h.send(req);
                smsOutput respSMS = new smsOutput();

                if (res.getStatusCode().equals('400') || res.getStatusCode().equals('500')) {
                    AQP_ErrorLogUtility.createErrorLog('AQP_SendSmsRestWS', 'sendSms', 'Numero: ' + Numero + ' Testo ' + Testo, 'Errore: ' + res.getStatusCode(), '46', AQP_Constants.AQP_LOG_EXCEPTION_RT);
                    respSMS.Esito = 'KO';
                    respSMS.Descrizione = res.getBody();
                    return respSMS;
                } else {
                    respSMS = (smsOutput) System.JSON.deserialize(res.getBody(), smsOutput.class);
                    System.debug('Response: ' + JSON.serialize(respSMS));
                    return respSMS;
                }
            } else {
                AQP_ErrorLogUtility.createErrorLog('AQP_SendSmsRestWS', 'sendSms', '', 'Custom Setting per Invio SMS non configurato', '', AQP_Constants.AQP_LOG_EXCEPTION_RT);
                return null;
            }
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_SendSmsRestWS', 'sendSms', '', e.getMessage(), String.valueOf(e.getLineNumber()), AQP_Constants.AQP_LOG_EXCEPTION_RT);
            return null;
        }
    }
}