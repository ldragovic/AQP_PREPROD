public class DeleteAllContract implements Database.Batchable<SObject>, Database.Stateful {
    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator('SELECT Id FROM Contract');
    }

    public void execute(Database.BatchableContext bc, List<SObject> scope) {
        List<Contract> contractsToDelete = (List<Contract>) scope;
        delete contractsToDelete;
    }

    public void finish(Database.BatchableContext bc) {
        // Esegui il batch per eliminare i case una volta che gli account sono stati eliminati
        Database.executeBatch(new DeleteAllAsset(), 200);
    }
}