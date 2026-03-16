@IsTest
private class AQP_CompletamentoDatiWS_Test {
    @testSetup
    static void setupTestData() {
        AQP_Tassonomia__c taxNuovoAllaccio = AQP_TestSetupClass.createTassonomiaNuovoAllaccio();
        Case caseNuovoAllaccio = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(taxNuovoAllaccio.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), taxNuovoAllaccio.Id).withMacroCategoria('Contrattualistica').withCategoria('Nuova Somministrazione').withSottoCategoria('Nuovo Allaccio').withProcesso('NuovoAllaccio').buildAndSave();
        AQP_Completamento_Dati__c complDati = new AQP_Completamento_Dati__c(AQP_Case__c = caseNuovoAllaccio.Id, AQP_Stato__c = AQP_Constants.COMPLETAMENTODATI_STATO_CHIUSO, AQP_Modalit_Pagamento__c = 'U', AQP_Di_essere__c = '1', AQP_Titolare__c = 'Tit', AQP_Essere_dal__c = Date.today(), AQP_Immobile__c = '1', AQP_Numero_Concessione__c = '1', AQP_Data_concessione__c = Date.today(), AQP_Fonti_alternative__c = 'Fonti', AQP_Numero_componenti__c = 2, AQP_Propriet_del_muro__c = 'Prop', AQP_Allaccio_Fogna__c = '1', AQP_Numero_alla_fogna__c = String.valueOf(11), AQP_Data_alla_fogna__c = Date.today(), AQP_Sezione_Urbana__c = 'Sez', AQP_Foglio__c = '0000', AQP_Particella__c = '00000', AQP_Subalterno__c = '0000', AQP_No_Accatastato__c = false, AQP_Non_accatastabile__c = false, AQP_Rilascio_Info__c = 'Ril');
        insert complDati;
    }

    @isTest
    static void testSendCompletamentoDatiOK() {
        Case testCase = [SELECT Id FROM Case LIMIT 1];
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.AQP_CompletamentoDatiWSOK());
        AQP_CompletamentoDatiWS.completamentoDatiResponse response = AQP_CompletamentoDatiWS.sendCompletamentoDati(testCase.Id);
        Test.stopTest();
    }
    @isTest
    static void testSendCompletamentoDatiKO() {
        Case testCase = [SELECT Id FROM Case LIMIT 1];
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.AQP_CompletamentoDatiWSKO());
        AQP_CompletamentoDatiWS.completamentoDatiResponse response = AQP_CompletamentoDatiWS.sendCompletamentoDati(testCase.Id);
        Test.stopTest();
    }

    @isTest
    static void testSendCompletamentoDati400KO() {
        Case testCase = [SELECT Id FROM Case LIMIT 1];
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.AQP_CompletamentoDatiWS400KO());
        AQP_CompletamentoDatiWS.completamentoDatiResponse response = AQP_CompletamentoDatiWS.sendCompletamentoDati(testCase.Id);
        Test.stopTest();
    }
}