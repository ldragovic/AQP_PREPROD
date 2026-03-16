@isTest
private class AQP_InizializzazioneStatoSPBatchTest {
    @TestSetup
    public static void makeData() {
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').buildAndSave();
        vlocity_cmt__Premises__c pr = new vlocity_cmt__Premises__c(Name = 'pr01', AQP_Frazione__c = 'MARANO');
        insert pr;
        vlocity_cmt__ServicePoint__c sp = new vlocity_cmt__ServicePoint__c(vlocity_cmt__PremisesId__c = pr.Id, Name = 'sp01',vlocity_cmt__Status__c = '00');
        insert sp;
        Asset ass = new Asset(Name = 'asset', vlocity_cmt__ServicePointId__c = sp.Id, AccountId = acc.Id);
        insert ass;
        Contract co = new AQP_TestDataFactory.ContractBuilder(acc.Id).build();
        co.AQP_Asset__c = ass.Id;
        insert co;
    }

    @IsTest
    public static void test_batch() {
        Test.startTest();
        Id batchId = Database.executeBatch(new AQP_InizializzazioneStatoSPBatch(), 200);
        Test.stopTest();
    }
}