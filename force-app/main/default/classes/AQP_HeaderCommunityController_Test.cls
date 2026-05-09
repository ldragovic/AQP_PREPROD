@IsTest
public with sharing class AQP_HeaderCommunityController_Test {
    @TestSetup
    static void setupTestData() {
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaInnovazione();
        AQP_Tassonomia__c tax2 = AQP_TestSetupClass.createTassonomiaNuovoAllaccio();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').buildAndSave();
        vlocity_cmt__ServicePoint__c s = AQP_TestSetupClass.creaServicePoint();
        Case c = AQP_TestSetupClass.buildCaseConTassonomia(tax);
        c.AQP_Service_Point__c = s.Id;
        c.AQP_BillingAccount__c = acc.Id;
        c.AQP_Data_richiesta__c = Date.today();
        insert c;
        AQP_Ulteriori_Dettagli__c ultDett = [SELECT id FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c = :c.Id];
        ultDett.AQP_Stato__c = 'Chiuso';
        ultDett.AQP_Tipo_allaccio_da_realizzare__c = 'P';
        update ultDett;
        AQP_Appuntamento__c app = AQP_TestSetupClass.creaAppuntamento(c.Id, 'RISERVATO');
        app.AQP_Id_Appuntamento__c = '12412';
        insert app;
        AQP_TestSetupClass.creaUbicazioneImpianto(ultDett);
    }

    @IsTest
    public static void test_method() {
        Case c = [SELECT Id FROM Case LIMIT 1];
        AQP_Ulteriori_Dettagli__c ultDett = [SELECT id FROM AQP_Ulteriori_Dettagli__c LIMIT 1];
        Test.startTest();
        AQP_HeaderCommunityController.getUlterioriDettagli(ultDett.Id);
        AQP_HeaderCommunityController.getCase(c.Id);
        Test.stopTest();
    }
}