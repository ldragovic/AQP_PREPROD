@IsTest
private class AQP_RecuperaMatricolaQueueableTest {
    @TestSetup
    private static void createCase() {
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').buildAndSave();
        Contract ctr = new AQP_TestDataFactory.ContractBuilder(acc.Id).withNumeroContratto('4444').buildAndSave();
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaRichiestaInfo();
        Case testCase = new Case();
        testCase =AQP_TestSetupClass.buildCaseConTassonomia(tax);
        testCase.AQP_Contract__c = ctr.Id;
        testCase.AQP_Data_richiesta__c = Date.newInstance(2023, 6, 15);
        testCase.AQP_Matricola_Precedente__c = '33333';
        insert testCase;
    }

    @IsTest
    static void test_VerificaMontato() {
        List<Case> cList = [SELECT Id,AQP_Processo__c FROM Case LIMIT 1];
        if(!cList.isEmpty()){
            cList[0].AQP_Processo__c = AQP_Constants.NOME_PROCESSO_VERIFICA_MONTATO;
            update cList[0];
            Test.startTest();
            System.enqueueJob(new AQP_RecuperaMatricolaQueueable(cList[0].Id));
            Test.stopTest();
        }
    }

    @IsTest
    static void test_VerificaSostituito() {
        List<Case> cList = [SELECT Id,AQP_Processo__c FROM Case LIMIT 1];
        if(!cList.isEmpty()){
            cList[0].AQP_Processo__c = AQP_Constants.NOME_PROCESSO_VERIFICA_SOSTITUITO;
            update cList[0];
            Test.startTest();
            System.enqueueJob(new AQP_RecuperaMatricolaQueueable(cList[0].Id));
            Test.stopTest();
        }

    }


    @IsTest
    static void test_Exception() {
        Test.startTest();
        new AQP_RecuperaMatricolaQueueable(null).execute(null);
        Test.stopTest();
    }
}