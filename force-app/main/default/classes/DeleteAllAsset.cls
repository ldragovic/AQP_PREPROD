public class DeleteAllAsset implements Database.Batchable<SObject>, Database.Stateful {
    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator('SELECT Id FROM Asset');
    }

    public void execute(Database.BatchableContext bc, List<SObject> scope) {
        List<Asset> assetToDelete = (List<Asset>) scope;
        delete assetToDelete;
    }

    public void finish(Database.BatchableContext bc) {
        // Esegui il batch per eliminare i case una volta che gli account sono stati eliminati
        Database.executeBatch(new DeleteAllInventoryItem(), 200);
    }
}