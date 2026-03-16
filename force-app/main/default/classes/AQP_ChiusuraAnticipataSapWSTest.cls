@isTest
private class AQP_ChiusuraAnticipataSapWSTest {
    @TestSetup
    static void setupTestData() {
        AQP_Tassonomia__c taxNuovoAllaccio = AQP_TestSetupClass.createTassonomiaNuovoAllaccio();
        AQP_Tassonomia__c taxNuovoContratto = AQP_TestSetupClass.createTassonomiaNuovoContratto();
        AQP_Tassonomia__c taxNuovoAllaccioMigrato = AQP_TestSetupClass.createTassonomiaNuovoAllaccioMigrato();
        Case caseNuovoAllaccio = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(taxNuovoAllaccio.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), taxNuovoAllaccio.Id)
            .withMacroCategoria('Contrattualistica')
            .withCategoria('Nuova Somministrazione')
            .withSottoCategoria('Nuovo Allaccio')
            .withProcesso('NuovoAllaccio')
            .buildAndSave();
        Case caseNuovoAllaccioMigrato = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(taxNuovoAllaccioMigrato.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), taxNuovoAllaccioMigrato.Id)
            .withMacroCategoria('Contrattualistica')
            .withCategoria('Nuova Somministrazione')
            .withSottoCategoria('Nuovo Allaccio Migrato')
            .withProcesso('NuovoAllaccioMigrato')
            .build();
        caseNuovoAllaccioMigrato.AQP_Migrato__c = true;
        caseNuovoAllaccioMigrato.Status = AQP_Constants.CASE_STATO_CHIUSO;
        insert caseNuovoAllaccioMigrato;
        Case caseNuovoContratto = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(taxNuovoContratto.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), taxNuovoContratto.Id)
            .withMacroCategoria('Contrattualistica')
            .withCategoria('Nuova Somministrazione')
            .withSottoCategoria('Nuovo Contratto')
            .withProcesso('Nuovo Contratto')
            .withAbitato()
            .build();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').buildAndSave();
        vlocity_cmt__ServicePoint__c s = AQP_TestSetupClass.creaServicePoint();
        caseNuovoContratto.AQP_BillingAccount__c = acc.Id;
        caseNuovoContratto.AQP_Service_Point__c = s.Id;
        caseNuovoContratto.AQP_Migrato__c = true;
        caseNuovoContratto.ParentId = caseNuovoAllaccio.Id;
        insert caseNuovoContratto;
        AQP_Appuntamento__c app = AQP_TestSetupClass.creaAppuntamento(caseNuovoAllaccio.Id, 'CONFERMATO');
        app.AQP_Id_Appuntamento__c = '12412';
        app.AQP_STATO_APPUNTAMENTO__c = 'CONFERMATO';
        insert app;
    }

    @isTest
    static void testchiusuraAnticipataSapNuovoContratto() {
        List<Case> caseList = [SELECT Id, AQP_TICKET_ID__c, AQP_BillingAccount__c, AQP_Service_Point__c, ParentId, AQP_Migrato__c, Status, ContactId, AccountId FROM Case];
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseChiusuraAnticipata());
        Test.startTest();
        AQP_ChiusuraAnticipataSapWS.chiusuraAnticipataSapNuovoContratto(caseList, 'TipoDocumento');
        Test.stopTest();
    }
}