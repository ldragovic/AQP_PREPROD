@isTest
private class AQP_ApexIntegrazioniTest {
    @TestSetup
    static void setupTestData() {
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaInnovazione();
        AQP_Tassonomia__c tax2 = AQP_TestSetupClass.createTassonomiaNuovoAllaccio();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').buildAndSave();
        vlocity_cmt__ServicePoint__c s = AQP_TestSetupClass.creaServicePoint();

        vlocity_cmt__InventoryItem__c inv = new vlocity_cmt__InventoryItem__c();
        inv.vlocity_cmt__Status__c = AQP_Constants.CONTATORE_STATO_ATTIVO;
        inv.vlocity_cmt__ServicePointId__c = s.Id;
        inv.AQP_Matricola_Contatore_Cliente__c = '123';
        inv.RecordTypeId = AQP_Constants.CONTATORE_RT;
        insert inv;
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
    public static void testGetCreazioneLavoroReturn() {
        Test.startTest();
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_Domiciliazione', 'https://example.com/api', '60000', 'POST', '473032ba0fad468796299af8332d568e', 'F6D2dB0d2794479f8D85C508176EFa7A').buildAndSave();
        Case caseRec = [SELECT Id, CaseNumber FROM Case LIMIT 1];
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseDomiciliazioneEsitoOK());
        AQP_ApexIntegrazioni.getCreazioneLavoroReturn(caseRec.Id);
        Test.stopTest();
    }

    @isTest
    public static void testchiusuraCaseDomiciliazioneInvoke() {
        Test.startTest();
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_Domiciliazione', 'https://example.com/api', '60000', 'POST', '473032ba0fad468796299af8332d568e', 'F6D2dB0d2794479f8D85C508176EFa7A').buildAndSave();
        Case caseRec = [SELECT Id, CaseNumber FROM Case LIMIT 1];
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseDomiciliazioneEsitoOK());
        AQP_ApexIntegrazioni.chiusuraCaseDomiciliazioneInvoke(caseRec.Id);
        Test.stopTest();
    }

    @isTest
    public static void testConfermaAppuntamento() {
        Test.startTest();
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_confermaData', 'https://aqp-sf-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io/api/elencoFascicoli?caseNumber=', '30000', 'GET', '6e23fca2c27a4415a78271d466094c06', 'E4e2B321A0FC4e65a1B033c9010901Be').buildAndSave();
        Case caseRec = [SELECT Id, CaseNumber FROM Case LIMIT 1];
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseGetAppAuto());
        AQP_ApexIntegrazioni.ConfermaAppuntamento(caseRec.Id);
        Test.stopTest();
    }

    @isTest
    public static void testConfermaAppuntamento1() {
        Test.startTest();
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_confermaData', 'https://aqp-sf-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io/api/elencoFascicoli?caseNumber=', '30000', 'GET', '6e23fca2c27a4415a78271d466094c06', 'E4e2B321A0FC4e65a1B033c9010901Be').buildAndSave();
        Case caseRec = [SELECT Id, CaseNumber FROM Case LIMIT 1];
        AQP_Appuntamento__c app = [SELECT id FROM AQP_Appuntamento__c WHERE AQP_Case__c = :caseRec.Id LIMIT 1];
        app.AQP_Stato__c = 'DA CONFERMARE';
        update app;
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseGetAppAuto());
        AQP_ApexIntegrazioni.ConfermaAppuntamento(caseRec.Id);
        Test.stopTest();
    }

    @isTest
    public static void testConfermaAppuntamentoAuto() {
        Test.startTest();
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_confermaData', 'https://aqp-sf-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io/api/elencoFascicoli?caseNumber=', '30000', 'GET', '6e23fca2c27a4415a78271d466094c06', 'E4e2B321A0FC4e65a1B033c9010901Be').buildAndSave();
        Case caseRec = [SELECT Id, CaseNumber FROM Case LIMIT 1];
        AQP_Appuntamento__c app = [SELECT id FROM AQP_Appuntamento__c WHERE AQP_Case__c = :caseRec.Id LIMIT 1];
        app.AQP_Stato__c = 'DA CONFERMARE';
        update app;
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseGetAppAuto());
        AQP_ApexIntegrazioni.AppuntamentoAutomatico(caseRec.Id);
        Test.stopTest();
    }

    @isTest
    public static void testchiusuraAnticipataSAPMavScaduto() {
        List<Case> caseList = [SELECT Id, AQP_TICKET_ID__c, AQP_BillingAccount__c, AQP_Service_Point__c, ParentId, AQP_Migrato__c, Status, ContactId, AccountId,AQP_MAV_Scaduto__c FROM Case];
        caseList[0].AQP_MAV_Scaduto__c=true;
        update caseList[0];
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseChiusuraAnticipata());
        Test.startTest();
        AQP_ApexIntegrazioni.chiusuraAnticipataSAP(caseList[0].Id);
        Test.stopTest();
    }

    @isTest
    public static void testRegistrazionePdROK() {
        List<Case> caseList = [SELECT Id, AQP_TICKET_ID__c, AQP_BillingAccount__c, AQP_Service_Point__c, ParentId, AQP_Migrato__c, Status, ContactId, AccountId,AQP_MAV_Scaduto__c FROM Case];
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.AQP_RegistrazionePdRMockOK());
        Test.startTest();
        AQP_ApexIntegrazioni.registrazionePdRReturn(caseList[0].Id);
        Test.stopTest();
    }
    @isTest
    public static void testRegistrazionePdRKO() {
        List<Case> caseList = [SELECT Id, AQP_TICKET_ID__c, AQP_BillingAccount__c, AQP_Service_Point__c, ParentId, AQP_Migrato__c, Status, ContactId, AccountId,AQP_MAV_Scaduto__c FROM Case];
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.AQP_RegistrazionePdRMockKO());
        Test.startTest();
        AQP_ApexIntegrazioni.registrazionePdRReturn(caseList[0].Id);
        Test.stopTest();
    }
    @isTest
    public static void testStampaPdROK() {
        List<Case> caseList = [SELECT Id, AQP_TICKET_ID__c, AQP_BillingAccount__c, AQP_Service_Point__c, ParentId, AQP_Migrato__c, Status, ContactId, AccountId,AQP_MAV_Scaduto__c FROM Case];
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.AQP_StampaPdRMockOK());
        Test.startTest();
        AQP_ApexIntegrazioni.stampaPdRReturn(caseList[0].Id);
        Test.stopTest();
    }
    @isTest
    public static void testStampaPdRKO() {
        List<Case> caseList = [SELECT Id, AQP_TICKET_ID__c, AQP_BillingAccount__c, AQP_Service_Point__c, ParentId, AQP_Migrato__c, Status, ContactId, AccountId,AQP_MAV_Scaduto__c FROM Case];
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.AQP_StampaPdRMockKO());
        Test.startTest();
        AQP_ApexIntegrazioni.stampaPdRReturn(caseList[0].Id);
        Test.stopTest();
    }
    @isTest
    public static void testchiusuraAnticipataSAPPrevScaduto() {
        List<Case> caseList = [SELECT Id, AQP_TICKET_ID__c, AQP_BillingAccount__c, AQP_Service_Point__c, ParentId, AQP_Migrato__c, Status, ContactId, AccountId,AQP_MAV_Scaduto__c,AQP_Preventivo_Scaduto__c FROM Case];
        caseList[0].AQP_Preventivo_Scaduto__c=true;
        update caseList[0];
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseChiusuraAnticipata());
        Test.startTest();
        AQP_ApexIntegrazioni.chiusuraAnticipataSAP(caseList[0].Id);
        Test.stopTest();
    }
    @isTest
    public static void testchiusuraAnticipataSAP() {
        List<Case> caseList = [SELECT Id, AQP_TICKET_ID__c, AQP_BillingAccount__c, AQP_Service_Point__c, ParentId, AQP_Migrato__c, Status, ContactId, AccountId,AQP_MAV_Scaduto__c,AQP_Preventivo_Scaduto__c FROM Case];
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseChiusuraAnticipata());
        Test.startTest();
        AQP_ApexIntegrazioni.chiusuraAnticipataSAP(caseList[0].Id);
        Test.stopTest();
    }
    @isTest
    public static void testchiusuraAnticipataNuovoContratto() {
        List<Case> caseList = [SELECT Id, AQP_TICKET_ID__c, AQP_BillingAccount__c, AQP_Service_Point__c, ParentId, AQP_Migrato__c, Status, ContactId, AccountId,AQP_MAV_Scaduto__c,AQP_Preventivo_Scaduto__c FROM Case];
        caseList[0].AQP_Processo__c='Nuovo Contratto';
        update caseList[0];
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseChiusuraAnticipata());
        Test.startTest();
        AQP_ApexIntegrazioni.chiusuraAnticipataSAP(caseList[0].Id);
        Test.stopTest();
    }

    @isTest
    public static void testContrattoAttivo() {
        List<Case> caseList = [SELECT Id, CaseNumber, AQP_TICKET_ID__c, AQP_BillingAccount__c, AQP_Service_Point__c, ParentId, AQP_Migrato__c, Status, ContactId, AccountId FROM Case];
        AQP_EsitoWFSapRestWS.EsitoRequest request = new AQP_EsitoWFSapRestWS.EsitoRequest();
        request.CaseNumber = caseList[0].CaseNumber;
        request.IdCallout = 'IdCalloutTest';
        request.Numero_Preventivo = '001;002';
        request.Numero_OdV = '001';
        request.Numero_Fattura = '001';
        request.Numero_Fattura_Unica = '001';
        request.Codice_Impianto = '001';
        request.ADRNUMBER = '001';
        request.GruppoSAP = '1';
        request.DataRegistrazioneFattura = date.today();
        request.ContrattoAttivato = 'SI';
        request.ESITO = 'KO';
        request.CODESITO = '200';
        request.MESSAGGIO = 'messText';
        request.Codice_ZCOC = '005';
        AQP_EsitoWFSapRestWS.UbicazioneApparecchiatura ubi = new AQP_EsitoWFSapRestWS.UbicazioneApparecchiatura();
        ubi.ID_Apparecchiatura = '001';
        ubi.ID_Ubicazione = '002';
        List<AQP_EsitoWFSapRestWS.UbicazioneApparecchiatura> ubiList = new List<AQP_EsitoWFSapRestWS.UbicazioneApparecchiatura>();
        ubiList.add(ubi);
        request.Ubicazioni_Apparecchiature = ubiList;

        Task_WFSAP__c taskWF = new Task_WFSAP__c();
        taskWF.AQP_Case__c = caseList[0].Id;
        taskWF.AQP_idCallout__c = '12345678910';
        taskWF.AQP_Nome_WFSAP__c = 'AQP_InstalloEseguito';
        taskWF.AQP_Request__c = JSON.serialize(Request);
        insert taskWF;

        taskWF = new Task_WFSAP__c();
        taskWF.AQP_Case__c = caseList[0].Id;
        taskWF.AQP_idCallout__c = '12345678910';
        taskWF.AQP_Nome_WFSAP__c = 'EsitoWfSap';
        taskWF.AQP_Request__c = JSON.serialize(Request);
        insert taskWF;
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseDomiciliazioneEsitoOK());
        Test.startTest();
        AQP_ApexIntegrazioni.ContrattoAttivo(caseList[0].Id);
        Test.stopTest();
    }

    @isTest
    static void callcreaCaseNuovoAllaccioFiglioQueueable() {
        List<Case> caseTestList = [SELECT Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        Test.startTest();
        System.enqueueJob(new AQP_ApexIntegrazioni.QueueableConfermaAppuntamento(caseTestList[0].Id, 'creaCaseNuovoAllaccioFiglio'));
        Test.stopTest();
    }

    @isTest
    static void testSendCompletamentoDatiOK() {
        Case testCase = [SELECT Id FROM Case LIMIT 1];
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.AQP_CompletamentoDatiWSOK());
        AQP_ApexIntegrazioni.completamentoDatiReturn(testCase.Id);
        Test.stopTest();
    }
    @isTest
    static void testCheckLetturaOK() {
        Case testCase = [SELECT Id FROM Case LIMIT 1];
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.AQP_CheckLetturaMockOK());
        AQP_ApexIntegrazioni.checkLetturareturn(testCase.Id);
        Test.stopTest();
    }
    @isTest
    static void testEseguiVolturaOK() {
        Case testCase = [SELECT Id FROM Case LIMIT 1];
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.AQP_EseguiLetturaMockOK());
        AQP_ApexIntegrazioni.eseguiVolturareturn(testCase.Id);
        Test.stopTest();
    }
    @isTest
    static void testEseguiVolturaKO() {
        Case testCase = [SELECT Id FROM Case LIMIT 1];
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.AQP_EseguiLetturaMockKO());
        AQP_ApexIntegrazioni.eseguiVolturareturn(testCase.Id);
        Test.stopTest();
    }
    @isTest
    static void testAnnullamentoLavori() {
        Case testCase = [SELECT Id FROM Case LIMIT 1];
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockAnnullamentoLavoriAqpTech());
        AQP_ApexIntegrazioni.annullamentoLavoriAQPTechReturn(testCase.Id);
        Test.stopTest();
    }

    @isTest
    public static void testinvokeWfSAPCallout() {
        List<Case> caseList = [SELECT Id, AQP_TICKET_ID__c, AQP_BillingAccount__c, AQP_Service_Point__c, ParentId, AQP_Migrato__c, Status, ContactId, AccountId FROM Case];
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseWorkflowSapZOC());
        Test.startTest();
        AQP_ApexIntegrazioni.invokeWfSAPCallout(caseList[0].Id, 'wfSapContratto');

        AQP_ApexIntegrazioni.addZeroDate(9);
        Test.stopTest();
    }

    @isTest
    public static void testContrattoAttivo1() {
        List<Case> caseList = [SELECT Id, CaseNumber, AQP_TICKET_ID__c, AQP_BillingAccount__c, AQP_Service_Point__c, ParentId, AQP_Migrato__c, Status, ContactId, AccountId FROM Case];
        AQP_EsitoWFSapRestWS.EsitoRequest request = new AQP_EsitoWFSapRestWS.EsitoRequest();
        request.CaseNumber = caseList[0].CaseNumber;
        request.IdCallout = 'IdCalloutTest';
        request.Numero_Preventivo = '001;002';
        request.Numero_OdV = '001';
        request.Numero_Fattura = '001';
        request.Numero_Fattura_Unica = '001';
        request.Codice_Impianto = '001';
        request.ADRNUMBER = '001';
        request.GruppoSAP = '1';
        request.DataRegistrazioneFattura = date.today();
        request.ContrattoAttivato = 'SI';
        request.ESITO = 'KO';
        request.CODESITO = '200';
        request.MESSAGGIO = 'messText';
        request.Codice_ZCOC = '005';
        AQP_EsitoWFSapRestWS.UbicazioneApparecchiatura ubi = new AQP_EsitoWFSapRestWS.UbicazioneApparecchiatura();
        ubi.ID_Apparecchiatura = '001';
        ubi.ID_Ubicazione = '002';
        List<AQP_EsitoWFSapRestWS.UbicazioneApparecchiatura> ubiList = new List<AQP_EsitoWFSapRestWS.UbicazioneApparecchiatura>();
        ubiList.add(ubi);
        request.Ubicazioni_Apparecchiature = ubiList;

        Task_WFSAP__c taskWF = new Task_WFSAP__c();
        taskWF.AQP_Case__c = caseList[0].Id;
        taskWF.AQP_idCallout__c = '12345678910';
        taskWF.AQP_Nome_WFSAP__c = 'EsitoWfSap';
        taskWF.AQP_Request__c = JSON.serialize(Request);
        insert taskWF;
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseDomiciliazioneEsitoOK());
        Test.startTest();
        AQP_ApexIntegrazioni.ContrattoAttivo(caseList[0].Id);
        Test.stopTest();
    }

    @isTest
    public static void testContrattoAttivo2() {
        List<Case> caseList = [SELECT Id, CaseNumber, AQP_TICKET_ID__c, AQP_BillingAccount__c, AQP_Service_Point__c, ParentId, AQP_Migrato__c, Status, ContactId, AccountId FROM Case];
        AQP_EsitoWFSapRestWS.EsitoRequest request = new AQP_EsitoWFSapRestWS.EsitoRequest();
        request.CaseNumber = caseList[0].CaseNumber;
        request.IdCallout = 'IdCalloutTest';
        request.Numero_Preventivo = '001;002';
        request.Numero_OdV = '001';
        request.Numero_Fattura = '001';
        request.Numero_Fattura_Unica = '001';
        request.Codice_Impianto = '001';
        request.ADRNUMBER = '001';
        request.GruppoSAP = '1';
        request.DataRegistrazioneFattura = date.today();
        request.ContrattoAttivato = 'SI';
        request.ESITO = 'KO';
        request.CODESITO = '200';
        request.MESSAGGIO = 'messText';
        request.Codice_ZCOC = '005';
        AQP_EsitoWFSapRestWS.UbicazioneApparecchiatura ubi = new AQP_EsitoWFSapRestWS.UbicazioneApparecchiatura();
        ubi.ID_Apparecchiatura = '001';
        ubi.ID_Ubicazione = '002';
        List<AQP_EsitoWFSapRestWS.UbicazioneApparecchiatura> ubiList = new List<AQP_EsitoWFSapRestWS.UbicazioneApparecchiatura>();
        ubiList.add(ubi);
        request.Ubicazioni_Apparecchiature = ubiList;

        Task_WFSAP__c taskWF = new Task_WFSAP__c();
        taskWF.AQP_Case__c = caseList[0].Id;
        taskWF.AQP_idCallout__c = '12345678910';
        taskWF.AQP_Nome_WFSAP__c = 'AQP_InstalloEseguito';
        taskWF.AQP_Request__c = JSON.serialize(Request);
        insert taskWF;

        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseDomiciliazioneEsitoOK());
        Test.startTest();
        AQP_ApexIntegrazioni.ContrattoAttivo(caseList[0].Id);
        Test.stopTest();
    }
}