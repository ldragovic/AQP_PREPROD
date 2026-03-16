public class DeleteAllCase implements Database.Batchable<SObject>, Database.Stateful {
    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator('SELECT Id,CreatedDate,CreatedBy.Name from Case where CreatedBy.Name=\'Integration Mulesoft\'');
    }
    
    public void execute(Database.BatchableContext bc, List<SObject> scope) {
        List<Case> uTToDelete = (List<Case>) scope;
        delete uTToDelete;
    }
    
    public void finish(Database.BatchableContext bc) {
        // Esegui il batch per eliminare i case una volta che gli account sono stati eliminati
        //Database.executeBatch(new DeleteAllContract(), 200);
    }
}