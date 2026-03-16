public class DeleteAllServicePoint implements Database.Batchable<SObject>, Database.Stateful {
    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator('SELECT Id FROM vlocity_cmt__ServicePoint__c');
    }

    public void execute(Database.BatchableContext bc, List<SObject> scope) {
        List<vlocity_cmt__ServicePoint__c > sPToDelete = (List<vlocity_cmt__ServicePoint__c >) scope;
        delete sPToDelete;
    }

    public void finish(Database.BatchableContext bc) {
        // Esegui il batch per eliminare i case una volta che gli account sono stati eliminati
        Database.executeBatch(new DeleteAllCA(), 200);
    }
}