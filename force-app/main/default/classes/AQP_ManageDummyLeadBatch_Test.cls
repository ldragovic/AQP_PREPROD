@isTest
private without sharing class AQP_ManageDummyLeadBatch_Test {
    @TestSetup
    static void buildData() {
        AQP_TestDataFactory.createDummyLeadCapacity('MaxCapacity', 3);
        new AQP_TestDataFactory.IndicatoreAreraBuilder('Tipizzazione')
            .withDurata(5)
            .withTempoNotificaScadenza(2)
            .withBusinessHours(AQP_TestDataFactory.getBusinessHours('AQP Calendar'))
            .withUnitaDiTempo('Giorni')
            .buildAndSave();
        Id idLead = new AQP_TestDataFactory.LeadBuilder().buildAndSave().Id;
        new AQP_TestDataFactory.CaseBuilder().withMacroCategoria('Multicanale').withCategoria('Richiesta').withSottoCategoria('Multicanale').withOrigin('PEC').withStatus('Chiuso').withLead(idLead).buildAndSave();
        new AQP_TestDataFactory.CaseBuilder().withMacroCategoria('Multicanale').withCategoria('Richiesta').withSottoCategoria('Multicanale').withOrigin('PEC').withStatus('Chiuso').withLead(idLead).buildAndSave();
        new AQP_TestDataFactory.CaseBuilder().withMacroCategoria('Multicanale').withCategoria('Richiesta').withSottoCategoria('Multicanale').withOrigin('PEC').withStatus('Chiuso').withLead(idLead).buildAndSave();
        new AQP_TestDataFactory.CaseBuilder()
            .withMacroCategoria('Multicanale')
            .withCategoria('Richiesta')
            .withSottoCategoria('Multicanale')
            .withOrigin('PEC')
            .withStatus('Chiuso')
            .withLead(new AQP_TestDataFactory.LeadBuilder().withFirstName('Pippo').withLastName('Pluto').withCompany('ACME').buildAndSave().Id)
            .buildAndSave();
    }

    @isTest
    static void runSchedulerAndBatch() {
        Test.startTest();
        AQP_ManageDummyLeadBatch.schedulerMethod();
        Test.stoptest();
        System.assertEquals(0, [SELECT COUNT() FROM AQP_Log__c WHERE className__c = 'AQP_ManageDummyLeadBatch'], 'Test Ok');
    }
}