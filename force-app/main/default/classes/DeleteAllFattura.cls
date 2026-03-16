public class DeleteAllFattura implements Database.Batchable<SObject>, Database.Stateful {
    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator('SELECT Id,CreatedDate,CreatedBy.Name from Fattura__c where CreatedBy.Name=\'Integration Mulesoft\'');
    }

    public void execute(Database.BatchableContext bc, List<SObject> scope) {
        List<Fattura__c> uTToDelete = (List<Fattura__c>) scope;
        delete uTToDelete;
    }

    public void finish(Database.BatchableContext bc) {
        // Esegui il batch per eliminare i case una volta che gli account sono stati eliminati
        Database.executeBatch(new DeleteAllFatturaRettifica(), 2000);
    }
}