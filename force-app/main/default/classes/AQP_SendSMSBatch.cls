public with sharing class AQP_SendSMSBatch implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts {
    public String smsGatewayDomain = '@smsgateway.aqp.it';

    public Database.QueryLocator start(Database.BatchableContext BC) {
        String smsRtId = AQP_Constants.COMUNICAZIONE_SMS_RECORDTYPEID;
        String fields = 'Id,AQP_Oggetto_PEC__c,AQP_Body__c,AQP_Stato__c,AQP_Case__c,AQP_EmailTo__c';
        String filtersFatturazione = 'FROM AQP_Comunicazioni__c WHERE RecordTypeId=:smsRtId AND AQP_Stato__c=\'Da Inviare\'';
        String queryFatturazione = 'Select' + ' ' + fields + ' ' + filtersFatturazione;
        return Database.getQueryLocator(queryFatturazione);
    }

    public void execute(Database.BatchableContext BC, List<AQP_Comunicazioni__c> comunicazioniSmsList) {
        List<Messaging.SingleEmailMessage> emailMessageList = new List<Messaging.SingleEmailMessage>();
        for (AQP_Comunicazioni__c com : comunicazioniSmsList) {
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            //email.setSubject(com.AQP_Oggetto_PEC__c);
            email.setSubject(com.AQP_Body__c); //----> Il servizio di SMS legge il subject dell email che viene inviata , per questo mettiamo il body nel subject
            email.setPlainTextBody(com.AQP_Body__c);
            List<String> addressesTo = new List<String>();
            addressesTo.add(com.AQP_EmailTo__c + smsGatewayDomain);
            email.setToAddresses(addressesTo); //numeroTelefono@smsgateway.aqp.it
            emailMessageList.add(email);
            com.AQP_Stato__c = 'Inviato';
        }

        List<Messaging.SendEmailResult> results = new List<Messaging.SendEmailResult>();
        if(!Test.isRunningTest()){
            results = Messaging.sendEmail(emailMessageList, true);
        }

        Boolean allSuccess = true;
        for (Messaging.SendEmailResult res : results) {
            allSuccess = res.success;
        }

        //Solo se tutte le mail sono state consegnate faccio l'update dello stato per escludere dai prossimi batch
        if (allSuccess == true) {
            update comunicazioniSmsList;
        }
    }

    public void finish(Database.BatchableContext BC) {
    }
}