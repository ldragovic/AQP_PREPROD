public class DeleteAllCausali implements Database.Batchable<SObject>, Database.Stateful {
    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator('SELECT Id,CreatedDate,CreatedBy.Name from AQP_Causale_d_attesa__c where CreatedBy.Name=\'Integration Mulesoft\'');
    }

    public void execute(Database.BatchableContext bc, List<SObject> scope) {
        List<AQP_Causale_d_attesa__c> uTToDelete = (List<AQP_Causale_d_attesa__c>) scope;
        delete uTToDelete;
    }

    public void finish(Database.BatchableContext bc) {
        // Esegui il batch per eliminare i case una volta che gli account sono stati eliminati
        Database.executeBatch(new DeleteAllTask(), 2000);
    }
}