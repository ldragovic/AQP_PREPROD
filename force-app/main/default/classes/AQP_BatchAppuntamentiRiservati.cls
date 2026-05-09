public with sharing class AQP_BatchAppuntamentiRiservati implements Database.Batchable<SObject>, Schedulable {
    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator('SELECT Id, AQP_Stato__c FROM AQP_Appuntamento__c WHERE CreatedDate < TODAY AND AQP_Stato__c = \'RISERVATO\'');
    }

    public void execute(Database.BatchableContext bc, List<AQP_Appuntamento__c> scope) {
        for (AQP_Appuntamento__c app : scope) {
            app.AQP_Stato__c = 'ANNULLATO';
        }
        update scope;
    }

    public void finish(Database.BatchableContext bc) {
        // Log o email opzionali
    }

    public void execute(SchedulableContext sc) {
        AQP_BatchAppuntamentiRiservati batch = new AQP_BatchAppuntamentiRiservati();
        Database.executeBatch(batch, 200);
    }
}