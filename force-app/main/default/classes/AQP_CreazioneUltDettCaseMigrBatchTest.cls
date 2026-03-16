@isTest
private class AQP_CreazioneUltDettCaseMigrBatchTest {
    @TestSetup
    static void setupTestData() {
        AQP_Tassonomia__c tax2 = AQP_TestSetupClass.createTassonomiaNuovoAllaccio();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').buildAndSave();
        vlocity_cmt__ServicePoint__c s = AQP_TestSetupClass.creaServicePoint();
        Case c = AQP_TestSetupClass.buildCaseConTassonomia(tax2);
        c.AQP_Service_Point__c = s.Id;
        c.AQP_BillingAccount__c = acc.Id;
        c.AQP_Data_richiesta__c = Date.today();
        c.AQP_Migrato__c = true;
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

    @isTest
    private static void testExecute2() {
        List<Case> caseList = [SELECT Id, CaseNumber, AQP_Tassonomia__c FROM Case];
        List<AQP_Tassonomia__c> tassonomiaList = [SELECT Id, Name, AQP_Record_Type_Ulteriori_Dettagli__c FROM AQP_Tassonomia__c];
        List<RecordType> recordTypeList = [SELECT Id, DeveloperName FROM RecordType];
        System.debug('caseList: ' + caseList);
        System.debug('tassonomiaList: ' + tassonomiaList);
        System.debug('recordTypeList: ' + recordTypeList);
        Test.startTest();
        try {
            AQP_CreazioneUltDettagliCaseMigratiBatch ultDettagliBatch = new AQP_CreazioneUltDettagliCaseMigratiBatch();
            Id idBatch = Database.executeBatch(new AQP_CreazioneUltDettagliCaseMigratiBatch(), 1);
            ultDettagliBatch.execute(null, caseList);
        } catch (Exception e) {
            System.debug('Error: ' + e.getMessage());
        }
        Test.stopTest();
    }
}