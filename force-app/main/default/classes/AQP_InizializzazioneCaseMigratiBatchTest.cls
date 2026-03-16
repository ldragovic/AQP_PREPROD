@IsTest
private class AQP_InizializzazioneCaseMigratiBatchTest {
    @testSetup
    static void setupTestData() {
        AQP_Tassonomia__c taxNuovoAllaccio = AQP_TestSetupClass.createTassonomiaNuovoAllaccio();
        Case caseNuovoAllaccio = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(taxNuovoAllaccio.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), null).withMacroCategoria('Contrattualistica').withCategoria('Nuova Somministrazione').withSottoCategoria('Nuovo Allaccio').withProcesso('NuovoAllaccio').buildAndSave();

    }
    @isTest
    static void shouldRunBatch() {
        Case caseNuovoAllaccio = [SELECT Id,AQP_Tassonomia__c,Tassonomia__c,Status FROM Case WHERE AQP_Processo__c='NuovoAllaccio'];
        System.debug('***1_ '+JSON.serializePretty(caseNuovoAllaccio));
        Test.startTest();
        caseNuovoAllaccio.AQP_Tassonomia__c=null;
        update caseNuovoAllaccio;
        System.debug('***2_ '+JSON.serializePretty(caseNuovoAllaccio));
        Database.executeBatch(new AQP_InizializzazioneCaseMigratiBatch());
        Test.stopTest();
    }
}