@isTest
private with sharing class AQP_ScadenzaPreventivoBatchTest {
    @isTest
    static void runBatchTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Nuovo Allaccio')
            .withSommarioRichiesta('Nuovo Allaccio')
            .withSottoclasse('Nuova Somministrazione')
            .withTipoRichiesta('Contrattualistica')
            //.withVerbale('Verbale Installazione Lettura Contatore')
            .withName('Contrattualistica - Nuova Somministrazione - Nuovo Allaccio')
            .buildAndSave();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').withRecordType('Condominio').withBusinessPartner('123456789').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.NUOVO_ALLACCIO_RECORDTYPEID, tassonomia.Id)
            .withBillingAccount(acc.Id)
            .withMacroCategoria('Contrattualistica')
            .withCategoria('Nuova Somministrazione')
            .withSottoCategoria('Nuovo Allaccio')
            .withProcesso('Nuovo Allaccio')
            .withCheckScadenzaPreventivo(true)
            .withDataScadenzaPreventivo(Date.today())
            .withTicketId('XXX')
            .withChiusuraSAP(true)
            .withPreventivoScaduto(false)
            .withChiusuraSapAvvenuta(false)
            .build();
        caseLetturazione.AQP_Data_Invio_Preventivo__c=Date.today().addDays(-93);
        insert caseLetturazione;
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseChiusuraAnticipata());
        AQP_ScadenzaPreventivoScheduler.SchedulerMethod(null);
        Test.stopTest();
    }

    @isTest
    static void runBatchTest2() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Nuovo Allaccio')
            .withSommarioRichiesta('Nuovo Allaccio')
            .withSottoclasse('Nuova Somministrazione')
            .withTipoRichiesta('Contrattualistica')
            //.withVerbale('Verbale Installazione Lettura Contatore')
            .withName('Contrattualistica - Nuova Somministrazione - Nuovo Allaccio')
            .buildAndSave();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').withRecordType('Condominio').withBusinessPartner('123456789').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.NUOVO_ALLACCIO_RECORDTYPEID, tassonomia.Id)
            .withBillingAccount(acc.Id)
            .withMacroCategoria('Contrattualistica')
            .withCategoria('Nuova Somministrazione')
            .withSottoCategoria('Nuovo Allaccio')
            .withProcesso('Nuovo Allaccio')
            .withCheckScadenzaPreventivo(true)
            .withDataScadenzaPreventivo(Date.today())
            //.withTicketId('XXX')
            .withChiusuraSAP(true)
            .withPreventivoScaduto(false)
            .withChiusuraSapAvvenuta(false)
            .buildAndSave();
        String caseNumber = [SELECT CaseNumber FROM Case WHERE Id = :caseLetturazione.Id LIMIT 1].Casenumber;
        Case c = new Case();
        c.Id = caseLetturazione.Id;
        c.AQP_TICKET_ID__c = caseNumber;
        update c;
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseChiusuraAnticipataKO(caseNumber));
        //AQP_ScadenzaPreventivoScheduler.SchedulerMethod(null);
        Database.executeBatch(new AQP_ChiusuraSapBatch('P'));
        Test.stopTest();
    }

    @isTest
    static void creaCausaliAttesaWFTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Nuovo Allaccio')
            .withSommarioRichiesta('Nuovo Allaccio')
            .withSottoclasse('Nuova Somministrazione')
            .withTipoRichiesta('Contrattualistica')
            //.withVerbale('Verbale Installazione Lettura Contatore')
            .withName('Contrattualistica - Nuova Somministrazione - Nuovo Allaccio')
            .buildAndSave();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').withRecordType('Condominio').withBusinessPartner('123456789').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.NUOVO_ALLACCIO_RECORDTYPEID, tassonomia.Id)
            .withBillingAccount(acc.Id)
            .withMacroCategoria('Contrattualistica')
            .withCategoria('Nuova Somministrazione')
            .withSottoCategoria('Nuovo Allaccio')
            .withProcesso('Nuovo Allaccio')
            .withCheckScadenzaPreventivo(true)
            .withDataScadenzaPreventivo(Date.today())
            //.withTicketId('XXX')
            .withChiusuraSAP(true)
            .withPreventivoScaduto(true)
            .withChiusuraSapAvvenuta(false)
            .buildAndSave();
        new AQP_TestDataFactory.MotivoAttesaBuilder(tassonomia.Id, AQP_Constants.MOTIVO_ATTESA_STATO_ATTIVO, 'In attesa Esito WF SAP', 'AQP').buildAndSave();
        Test.startTest();
        AQP_ChiusuraSapBatch.creaCausaliAttesaWF(new List<Case>{ caseLetturazione }, new Set<Id>{ tassonomia.Id });
        Test.stopTest();
    }

    @isTest
    static void instradaMotoreTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Nuovo Allaccio')
            .withSommarioRichiesta('Nuovo Allaccio')
            .withSottoclasse('Nuova Somministrazione')
            .withTipoRichiesta('Contrattualistica')
            //.withVerbale('Verbale Installazione Lettura Contatore')
            .withName('Contrattualistica - Nuova Somministrazione - Nuovo Allaccio')
            .buildAndSave();
        AQP_Tassonomia__c tassonomia2 = AQP_TestSetupClass.createTassonomiaInnovazione();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').withRecordType('Condominio').withBusinessPartner('123456789').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.NUOVO_ALLACCIO_RECORDTYPEID, tassonomia.Id)
            .withBillingAccount(acc.Id)
            .withMacroCategoria('Contrattualistica')
            .withCategoria('Nuova Somministrazione')
            .withSottoCategoria('Nuovo Allaccio')
            .withProcesso('Nuovo Allaccio')
            .withCheckScadenzaPreventivo(true)
            .withDataScadenzaPreventivo(Date.today())
            //.withTicketId('XXX')
            .withChiusuraSAP(true)
            .withPreventivoScaduto(true)
            .withChiusuraSapAvvenuta(false)
            .buildAndSave();
        Case caseLetturazione2 = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.INNOVAZIONE_CON_PREVENTIVO_RECORDTYPEID, tassonomia2.Id)
            .withBillingAccount(acc.Id)
            .withMacroCategoria('Contrattualistica')
            .withCategoria('Nuova Somministrazione')
            .withSottoCategoria('Nuovo Allaccio')
            .withProcesso('Nuovo Allaccio')
            .withCheckScadenzaPreventivo(true)
            .withDataScadenzaPreventivo(Date.today())
            //.withTicketId('XXX')
            .withChiusuraSAP(true)
            .withPreventivoScaduto(true)
            .withChiusuraSapAvvenuta(false)
            .buildAndSave();
        Test.startTest();
        AQP_ChiusuraSapBatch.instradaMotore(new List<Case>{ caseLetturazione }, 'OK');
        AQP_ChiusuraSapBatch.instradaMotore(new List<Case>{ caseLetturazione2 }, 'OK');
        AQP_ChiusuraSapBatch.instradaMotore(new List<Case>{ caseLetturazione }, 'KO');
        AQP_ChiusuraSapBatch.instradaMotore(new List<Case>{ caseLetturazione2 }, 'KO');
        Test.stopTest();
    }
    @isTest
    static void runBatchTestAlert() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
                .withAttivo(true)
                .withProcesso('Nuovo Allaccio')
                .withSommarioRichiesta('Nuovo Allaccio')
                .withSottoclasse('Nuova Somministrazione')
                .withTipoRichiesta('Contrattualistica')
                //.withVerbale('Verbale Installazione Lettura Contatore')
                .withName('Contrattualistica - Nuova Somministrazione - Nuovo Allaccio')
                .buildAndSave();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').withRecordType('Condominio').withBusinessPartner('123456789').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.NUOVO_ALLACCIO_RECORDTYPEID, tassonomia.Id)
                .withBillingAccount(acc.Id)
                .withMacroCategoria('Contrattualistica')
                .withCategoria('Nuova Somministrazione')
                .withSottoCategoria('Nuovo Allaccio')
                .withProcesso('Nuovo Allaccio')
                .withCheckScadenzaPreventivo(true)
                .withDataScadenzaPreventivo(Date.today().addDays(90))
                .withTicketId('XXX')
                .withChiusuraSAP(true)
                .withPreventivoScaduto(false)
                .withChiusuraSapAvvenuta(false)
                .build();
        caseLetturazione.AQP_Data_Invio_Preventivo__c=Date.today().addDays(-88);
        caseLetturazione.AQP_Email_Ricontatto__c='pippo@gmail.com';
        insert caseLetturazione;
        AQP_Appuntamento__c app = AQP_TestSetupClass.creaAppuntamento(caseLetturazione.Id);
        app.AQP_TIPO_LAVORO_IDRICO__c = 'SEMPLICE';
        app.AQP_Via_edificio__c = '0720060325230000000007    0000000007    1';
        app.AQP_TIPO_ALLACCIO_DA_REALIZZARE__c = 'A';
        app.AQP_TIPO_USO__c = '010_DOMESTICO';
        app.AQP_Id_Appuntamento__c = '796001';
        app.AQP_Stato__c = 'ATTIVITA CONCLUSA';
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
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseChiusuraAnticipata());
        AQP_ScadenzaPreventivoScheduler.SchedulerMethod(null);
        Test.stopTest();
    }
}