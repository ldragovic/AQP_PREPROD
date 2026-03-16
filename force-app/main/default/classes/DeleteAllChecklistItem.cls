public class DeleteAllChecklistItem implements Database.Batchable<SObject>, Database.Stateful {
    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator('Select Id,AQP_Case__r.AQP_Migrato__c from AQP_Checklist_Item__c where AQP_Case__r.AQP_Migrato__c =true ');
    }

    public void execute(Database.BatchableContext bc, List<SObject> scope) {
        List<AQP_Checklist_Item__c> itemToDelete = (List<AQP_Checklist_Item__c>) scope;
        delete itemToDelete;
    }

    public void finish(Database.BatchableContext bc) {
        // Esegui il batch per eliminare i case una volta che gli account sono stati eliminati
    }
}