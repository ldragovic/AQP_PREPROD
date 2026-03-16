@isTest
public class DeleteRecordsBatchable_Test {
    
    @testSetup
    static void setup() {
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('1234s56789').buildAndSave();
    }
    
    @isTest
    static void testBatchable() {
        List<Account> accountsBefore = [SELECT Id FROM Account];

        String query = 'SELECT Id FROM Account';

        Test.startTest();
        DeleteRecordsBatchable batch = new DeleteRecordsBatchable(query);
        Database.executeBatch(batch, 10); 
        Test.stopTest();
    }
}