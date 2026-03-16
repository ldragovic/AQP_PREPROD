@isTest
private class AQP_ApexEngineContatoreInvocableTest {
    @isTest
    static void testRunEngine() {
        // Create test data for Case and Contratto__c
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaDomiciliazione();
        //AQP_TestSetupClass.creaCaseConTassonomia(tax);
        Case testCase = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(tax.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), tax.Id).withMacroCategoria('Domiciliazione').withCategoria('Servizi').withSottoCategoria('Revoca').build();
        insert testCase;

        Contract testContratto = new Contract(Name = 'Test Contratto');
        //insert testContratto;

        // Set up input data for the engine
        List<AQP_ApexEngineContatoreInvocable.contWrInputs> inputList = new List<AQP_ApexEngineContatoreInvocable.contWrInputs>();
        AQP_ApexEngineContatoreInvocable.contWrInputs input1 = new AQP_ApexEngineContatoreInvocable.contWrInputs();
        input1.caseId = testCase.Id;
        input1.index = 0;
        input1.faseSuccessiva = 'TestFase1#TestFase2#TestFase3';
        input1.operazioneSuccessiva = 'TestOperazione1#TestOperazione2#TestOperazione3';
        inputList.add(input1);

        // Call the engine
        Test.startTest();
        List<AQP_ApexEngineContatoreInvocable.contWrOutputs> outputList = AQP_ApexEngineContatoreInvocable.runEngine(inputList);
        Test.stopTest();

        // Add your assertions here to validate the engine's output
        System.assertEquals(1, outputList.size());
    }
}