@isTest
private class AQP_IndicatoriAreraControllerTest {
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
        case c3 = AQP_TestSetupClass.buildCaseConTassonomia(tax2);
        c3.AQP_Service_Point__c = s.Id;
        c3.AQP_BillingAccount__c = acc.Id;
        c3.AQP_Data_richiesta__c = Date.today();
        insert c3;
        case c2 = AQP_TestSetupClass.buildCaseConTassonomia(tax2);
        c2.AQP_Service_Point__c = s.Id;
        c2.AQP_BillingAccount__c = acc.Id;
        c2.AQP_Data_richiesta__c = Date.today();
        c2.ParentId = c3.Id;
        insert c2;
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
    static void testGetIndicatoriAreraFromCase() {
        Case caseRecord = [SELECT Id FROM Case LIMIT 1];
        Test.startTest();
        List<AQP_AreraMilestoneItem__c> areraItemList = AQP_IndicatoriAreraController.getIndicatoriAreraFromCase(caseRecord.Id);
        Test.stopTest();
    }
    @isTest
    static void testCloseIndicatoreArera() {
        List<AQP_AreraMilestoneItem__c> areraItemList = [SELECT Id, Active__c FROM AQP_AreraMilestoneItem__c];
        Test.startTest();
        AQP_IndicatoriAreraController.closeIndicatoreArera(areraItemList);
        Test.stopTest();
    }

    @isTest
    static void testcalcolaTempoRimanente() {
        BusinessHours bh = [SELECT Id, Name FROM BusinessHours LIMIT 1];

        AQP_Indicatore_Arera__c x = new AQP_Indicatore_Arera__c();
        x.AQP_Business_Hours__c = bh.Id;
        x.AQP_Data_Apertura__c = 'Data Richiesta Cliente';
        x.Descrizione__c = 'Data Richiesta Cliente';
        x.Durata__c = 7;
        X.Unita_di_tempo__c = 'Giorni';
        x.Tempo_Notifica_Scadenza__c = 4;
        insert x;
        Id csId = [SELECT id FROM Case LIMIT 1].Id;
        AQP_AreraMilestoneItem__c areraItem = new AQP_AreraMilestoneItem__c();
        areraItem.Data_Partenza__c = Date.today();
        areraItem.Data_Scadenza__c = Date.today().addDays(10);
        areraItem.Active__c = true;
        areraItem.Case__c = csId;
        areraItem.Indicatore_Arera__c = x.Id;
        insert areraItem;
        Test.startTest();
        //TimerCountdown = areraItem.Indicatore_Arera__r.Unita_di_tempo__c.intValue();
        //oreLavorate = areraItem.Indicatore_Arera__r.Unita_di_tempo__c.intValue();
        List<AQP_AreraMilestoneItem__c> areraItemList = AQP_IndicatoriAreraController.getIndicatoriAreraFromCase(csId);
        AQP_IndicatoriAreraController.calcolaTempoRimanente(areraItemList[0]);
        Test.stopTest();
    }

    @isTest
    static void testcalcolaTempoRimanente1() {
        BusinessHours bh = [SELECT Id, Name FROM BusinessHours LIMIT 1];

        AQP_Indicatore_Arera__c x = new AQP_Indicatore_Arera__c();
        x.AQP_Business_Hours__c = bh.Id;
        x.AQP_Data_Apertura__c = 'Data Richiesta Cliente';
        x.Descrizione__c = 'Data Richiesta Cliente';
        x.Durata__c = 7;
        X.Unita_di_tempo__c = 'Giorni solari';
        x.Tempo_Notifica_Scadenza__c = 4;
        insert x;
        Id csId = [SELECT id FROM Case LIMIT 1].Id;
        AQP_AreraMilestoneItem__c areraItem = new AQP_AreraMilestoneItem__c();
        areraItem.Data_Partenza__c = Date.today();
        areraItem.Data_Scadenza__c = Date.today().addDays(10);
        areraItem.Active__c = true;
        areraItem.Case__c = csId;
        areraItem.Indicatore_Arera__c = x.Id;
        insert areraItem;
        Test.startTest();
        //TimerCountdown = areraItem.Indicatore_Arera__r.Unita_di_tempo__c.intValue();
        //oreLavorate = areraItem.Indicatore_Arera__r.Unita_di_tempo__c.intValue();
        List<AQP_AreraMilestoneItem__c> areraItemList = AQP_IndicatoriAreraController.getIndicatoriAreraFromCase(csId);
        AQP_IndicatoriAreraController.calcolaTempoRimanente(areraItemList[0]);
        Test.stopTest();
    }

    @isTest
    static void testcalcolaTempoRimanente2() {
        BusinessHours bh = [SELECT Id, Name FROM BusinessHours LIMIT 1];

        AQP_Indicatore_Arera__c x = new AQP_Indicatore_Arera__c();
        x.AQP_Business_Hours__c = bh.Id;
        x.AQP_Data_Apertura__c = 'Data Richiesta Cliente';
        x.Descrizione__c = 'Data Richiesta Cliente';
        x.Durata__c = 7;
        X.Unita_di_tempo__c = 'Ore';
        x.Tempo_Notifica_Scadenza__c = 4;
        insert x;
        Id csId = [SELECT id FROM Case LIMIT 1].Id;
        AQP_AreraMilestoneItem__c areraItem = new AQP_AreraMilestoneItem__c();
        areraItem.Data_Partenza__c = Date.today();
        areraItem.Data_Scadenza__c = Date.today().addDays(10);
        areraItem.Active__c = true;
        areraItem.Case__c = csId;
        areraItem.Indicatore_Arera__c = x.Id;
        insert areraItem;
        Test.startTest();
        //TimerCountdown = areraItem.Indicatore_Arera__r.Unita_di_tempo__c.intValue();
        //oreLavorate = areraItem.Indicatore_Arera__r.Unita_di_tempo__c.intValue();
        List<AQP_AreraMilestoneItem__c> areraItemList = AQP_IndicatoriAreraController.getIndicatoriAreraFromCase(csId);
        AQP_IndicatoriAreraController.calcolaTempoRimanente(areraItemList[0]);
        Test.stopTest();
    }

    @isTest
    static void testcalcolaTempoRimanente3() {
        BusinessHours bh = [SELECT Id, Name FROM BusinessHours LIMIT 1];

        AQP_Indicatore_Arera__c x = new AQP_Indicatore_Arera__c();
        x.AQP_Business_Hours__c = bh.Id;
        x.AQP_Data_Apertura__c = 'Data Richiesta Cliente';
        x.Descrizione__c = 'Data Richiesta Cliente';
        x.Durata__c = 7;
        X.Unita_di_tempo__c = 'Ore';
        x.Tempo_Notifica_Scadenza__c = 4;
        insert x;
        Id csId = [SELECT id FROM Case LIMIT 1].Id;
        AQP_AreraMilestoneItem__c areraItem = new AQP_AreraMilestoneItem__c();
        areraItem.Data_Partenza__c = Date.today().addDays(-10);
        areraItem.Data_Scadenza__c = Date.today().addDays(-9);
        areraItem.Active__c = true;
        areraItem.Case__c = csId;
        areraItem.Indicatore_Arera__c = x.Id;
        insert areraItem;
        Test.startTest();
        //TimerCountdown = areraItem.Indicatore_Arera__r.Unita_di_tempo__c.intValue();
        //oreLavorate = areraItem.Indicatore_Arera__r.Unita_di_tempo__c.intValue();
        List<AQP_AreraMilestoneItem__c> areraItemList = AQP_IndicatoriAreraController.getIndicatoriAreraFromCase(csId);
        AQP_IndicatoriAreraController.calcolaTempoRimanente(areraItemList[0]);
        Test.stopTest();
    }

    @isTest
    static void testcalcolaTempoRimanente4() {
        BusinessHours bh = [SELECT Id, Name FROM BusinessHours LIMIT 1];

        AQP_Indicatore_Arera__c x = new AQP_Indicatore_Arera__c();
        x.AQP_Data_Apertura__c = 'Data Richiesta Cliente';
        x.Descrizione__c = 'Data Richiesta Cliente';
        x.Durata__c = 7;
        X.Unita_di_tempo__c = 'Ore';
        x.Tempo_Notifica_Scadenza__c = 4;
        insert x;
        Id csId = [SELECT id FROM Case LIMIT 1].Id;
        AQP_AreraMilestoneItem__c areraItem = new AQP_AreraMilestoneItem__c();
        areraItem.Data_Partenza__c = Date.today().addDays(-10);
        areraItem.Data_Scadenza__c = Date.today().addDays(-9);
        areraItem.Active__c = true;
        areraItem.Case__c = csId;
        areraItem.Indicatore_Arera__c = x.Id;
        insert areraItem;
        Test.startTest();
        //TimerCountdown = areraItem.Indicatore_Arera__r.Unita_di_tempo__c.intValue();
        //oreLavorate = areraItem.Indicatore_Arera__r.Unita_di_tempo__c.intValue();
        List<AQP_AreraMilestoneItem__c> areraItemList = AQP_IndicatoriAreraController.getIndicatoriAreraFromCase(csId);
        AQP_IndicatoriAreraController.calcolaTempoRimanente(areraItemList[0]);
        Test.stopTest();
    }
}