public class DeleteAllAccount implements Database.Batchable<SObject>, Database.Stateful {
    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator('SELECT Id FROM Account WHERE RecordTypeID IN (\'0121q0000006u9JAAQ\' ,\'0121q0000006u9KAAQ\' , \'0121q0000006u9LAAQ\', \'0121q0000006u9IAAQ\')');
    }

    public void execute(Database.BatchableContext bc, List<SObject> scope) {
        List<Account> accToDelete = (List<Account>) scope;
        delete accToDelete;
    }

    public void finish(Database.BatchableContext bc) {
        // Esegui il batch per eliminare i case una volta che gli account sono stati eliminati
        Database.executeBatch(new DeleteAllPremises(), 200);
    }
}