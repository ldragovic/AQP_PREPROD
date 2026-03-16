/**************
 *
 *
 *    *Authors: Raffaele Mauriello
 *    *Description: Classe Invocable per inviare gli sms nel flow AQP_Subflow_InvioSMS
 *    *Data: 14/03/2024
 *    *TestClass
 *
 *
 *************/
global with sharing class AQP_SendSmsFlowInvocable {
    global class smsInput {
        @InvocableVariable(Required=true)
        public String NumeroSMS;
        @InvocableVariable(Required=true)
        public String testoSMS;
    }

    global class smsOutputs {
        @InvocableVariable
        public Boolean success;

        @InvocableVariable
        public String errorMessage;
    }

    @InvocableMethod(Label='AQP_SendSmsFlowInvocable' Description='Richiama il nuovo servizio di invio SMS')
    public static List<smsOutputs> sendSMS(List<smsInput> input) {
        List<smsOutputs> outputList = new List<smsOutputs>();
        String numero = input[0].NumeroSMS;
        String messaggio = input[0].testoSMS;

        AQP_SendSmsRestWS.smsOutput wsResp = AQP_SendSmsRestWS.sendSms(numero, messaggio);
        smsOutputs resp = new smsOutputs();
        Boolean esitoWS = false;
        if(wsResp.Esito!=null && wsResp.Esito.equals('1')){
            esitoWS=true;
        }
        resp.success = esitoWS;
        resp.errorMessage = wsResp.Descrizione;
        outputList.add(resp);

        return outputList;
    }
}