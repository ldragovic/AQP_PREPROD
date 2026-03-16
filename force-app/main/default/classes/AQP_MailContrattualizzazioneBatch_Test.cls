@isTest
private with sharing class AQP_MailContrattualizzazioneBatch_Test {
    @isTest
    static void runBatch() {
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaRichiestaInfo();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').buildAndSave();
        vlocity_cmt__ServicePoint__c s = AQP_TestSetupClass.creaServicePoint(); 
        Case cEmailRicontatto = AQP_TestSetupClass.buildCaseConTassonomia(tax);
        cEmailRicontatto.AQP_Email_Ricontatto__c = 'pippo@yopmail.com';
        cEmailRicontatto.AQP_Service_Point__c = s.Id;
        cEmailRicontatto.AQP_BillingAccount__c  = acc.Id;
        cEmailRicontatto.AQP_Data_richiesta__c = Date.today();
        Case cNumeroRicontatto = AQP_TestSetupClass.buildCaseConTassonomia(tax);
        cNumeroRicontatto.AQP_Numero_Ricontatto__c = '3333506320';
        cNumeroRicontatto.AQP_Service_Point__c = s.Id;
        cNumeroRicontatto.AQP_BillingAccount__c  = acc.Id;
        cNumeroRicontatto.AQP_Data_richiesta__c = Date.today();
        Case c = AQP_TestSetupClass.buildCaseConTassonomia(tax);
        c.AQP_Service_Point__c = s.Id;
        c.AQP_BillingAccount__c  = acc.Id;
        c.AQP_Data_richiesta__c = Date.today();
        insert cEmailRicontatto;
        insert cNumeroRicontatto;
        insert c;
        AQP_Appuntamento__c app = AQP_TestSetupClass.creaAppuntamento(cEmailRicontatto.Id);
        app.AQP_TIPO_LAVORO_IDRICO__c = 'SEMPLICE';
        insert app;
        AQP_Appuntamento__c app2 = AQP_TestSetupClass.creaAppuntamento(cNumeroRicontatto.Id);
        app2.AQP_TIPO_LAVORO_IDRICO__c = 'COMPLESSO';
        insert app2;
        AQP_Appuntamento__c app3 = AQP_TestSetupClass.creaAppuntamento(c.Id);
        app3.AQP_TIPO_LAVORO_FOGNA__c = 'COMPLESSO';
        insert app3;
        Test.startTest();
        Database.executeBatch(new AQP_MailContrattualizzazioneBatch());
        Test.stopTest();
    }

    @isTest
    static void retriveInfoTickets() {
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaRichiestaInfo();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').buildAndSave();
        vlocity_cmt__ServicePoint__c s = AQP_TestSetupClass.creaServicePoint(); 
        Case cEmailRicontatto = AQP_TestSetupClass.buildCaseConTassonomia(tax);
        cEmailRicontatto.AQP_Email_Ricontatto__c = 'pippo@yopmail.com';
        cEmailRicontatto.AQP_Service_Point__c = s.Id;
        cEmailRicontatto.AQP_BillingAccount__c  = acc.Id;
        cEmailRicontatto.AQP_Data_richiesta__c = Date.today();
        insert cEmailRicontatto;
        AQP_Appuntamento__c app = AQP_TestSetupClass.creaAppuntamento(cEmailRicontatto.Id);
        app.AQP_TIPO_LAVORO_IDRICO__c = 'SEMPLICE';
        app.AQP_Via_edificio__c = '0720060325230000000007    0000000007    1';
        app.AQP_TIPO_ALLACCIO_DA_REALIZZARE__c = 'A';
        app.AQP_TIPO_USO__c = '010_DOMESTICO';
        app.AQP_Id_Appuntamento__c = '796001';
        insert app;
        AQP_Stradario__c record = new AQP_TestDataFactory.StradarioBuilder('1', '10', 'Via Leonardo', 'Cardito').build();
        record.AQP_key_MS__c = '07200603252300000000070000000007';
        record.AQP_STRT_CODE__c = '072006032523';
        record.AQP_HOUSENUM_L__c = '0000000007';
        record.AQP_HOUSENUM_H__c = '0000000007';
        record.AQP_HSN_IND__c = '1';
        //record.AQP_ID_Codice_Tratto_Via__c = '0720060325230000000007    0000000007    1';
        insert record;
        new AQP_TestDataFactory.RepartiBuilder('Campania', 'Cardito').buildAndSave();
        Test.startTest();
        //AQP_MailContrattualizzazioneBatch.retriveInfoTickets(new List<Case>{ cEmailRicontatto });
        Database.executeBatch(new AQP_MailContrattualizzazioneBatch());
        Test.stopTest();
    }
}