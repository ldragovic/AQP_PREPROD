public class DeleteAllFatturaRettifica implements Database.Batchable<SObject>, Database.Stateful {
    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator('SELECT Id,CreatedDate,CreatedBy.Name from AQP_Fattura_di_Rettifica__c where CreatedBy.Name=\'Integration Mulesoft\'');
    }

    public void execute(Database.BatchableContext bc, List<SObject> scope) {
        List<AQP_Fattura_di_Rettifica__c> uTToDelete = (List<AQP_Fattura_di_Rettifica__c>) scope;
        delete uTToDelete;
    }

    public void finish(Database.BatchableContext bc) {
        // Esegui il batch per eliminare i case una volta che gli account sono stati eliminati
        Database.executeBatch(new DeleteAllVerificaIncassi(), 2000);
    }
}