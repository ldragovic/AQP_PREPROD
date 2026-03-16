public class DeleteAllStradario implements Database.Batchable<SObject>, Database.Stateful {
    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator('SELECT Id FROM AQP_Stradario__c');
    }

    public void execute(Database.BatchableContext bc, List<SObject> scope) {
        List<AQP_Stradario__c> stradarioToDelete = (List<AQP_Stradario__c>) scope;
        delete stradarioToDelete;
    }

    public void finish(Database.BatchableContext bc) {
        // Esegui il batch per eliminare i case una volta che gli account sono stati eliminati
        Database.executeBatch(new DeleteAllUlterioriDettagli(), 2000);
    }
}