public class DeleteAllCA implements Database.Batchable<SObject>, Database.Stateful {
    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator('SELECT Id FROM Account WHERE RecordTypeId= \'01268000000PwFhAAK\' ');
    }

    public void execute(Database.BatchableContext bc, List<SObject> scope) {
        List<Account> caToDelete = (List<Account>) scope;
        delete caToDelete;
    }

    public void finish(Database.BatchableContext bc) {
        // Esegui il batch per eliminare i case una volta che gli account sono stati eliminati
        Database.executeBatch(new DeleteAllAccount(), 200);
    }
}