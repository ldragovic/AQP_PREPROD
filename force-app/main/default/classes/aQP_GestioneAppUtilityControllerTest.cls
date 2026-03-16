@isTest
private class aQP_GestioneAppUtilityControllerTest {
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
    public static void testGetAppuntamenti() {
        Case c = [SELECT id FROM Case LIMIT 1];
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.AQP_SITRestIntegrationWSMock());
        aQP_GestioneAppUtilityController.wrapperGestioneApp result = aQP_GestioneAppUtilityController.getAppuntamenti(c.Id, false);
        Test.stopTest();
    }

    @isTest
    public static void testGetAppuntamentiInnovazione() {
        Case c = [SELECT id FROM Case LIMIT 1];
        aQP_GestioneAppUtilityController.wrapperGestioneApp result = aQP_GestioneAppUtilityController.getAppuntamenti(c.Id, true);
    }

    @isTest
    public static void testGetCalendarioDate() {
        Case cases = [
            SELECT
                id,
                RecordTypeId,
                AQP_Appuntamento_Concordato__c,
                Parent.AQP_Tassonomia__r.AQP_Tipo_Lavoro__c,
                AQP_Categoria__c,
                AQP_Service_Point__r.AQP_Longitudine__c,
                AQP_Service_Point__r.AQP_Latitiudine__c,
                AQP_Macrocategoria__c,
                Status,
                AQP_Migrato__c,
                Parent.RecordTypeId,
                Parent.Status,
                Parent.AQP_Migrato__c,
                AQP_BillingAccount__r.AQP_Conto_Contrattuale__c,
                AQP_Service_Point__c,
                AQP_Service_Point__r.vlocity_cmt__PremisesId__c,
                AQP_Processo__c,
                CaseNumber,
                AQP_TICKET_ID__c,
                Account.AQP_Business_Partner__c,
                AQP_Contract__c,
                AQP_Contract__r.AQP_CA__c,
                ParentId,
                Parent.AQP_TICKET_ID__c,
                AQP_Data_richiesta__c,
                AQP_Tassonomia__c,
                AQP_Tassonomia__r.AQP_Tipo_Allaccio__c,
                AQP_Tassonomia__r.AQP_Tipo_Lavoro__c,
                AQP_Tassonomia__r.AQP_Tipo_Servizio__c,
                Account.AQP_Ragione_Sociale__c,
                Account.AQP_Indirizzo_Residenza__c,
                Contact.FirstName,
                Contact.LastName,
                Account.RecordType.DeveloperName,
                Account.Name,
                Account.AQP_Sesso__c,
                Account.AQP_Luogo_di_nascita__c,
                Account.AQP_Data_di_nascita__c,
                Account.AQP_Numero_Identificativo_Iscrizione__c,
                Account.AQP_Codice_Fiscale__c,
                Account.AQP_Codice_Fiscale_Numerico__c,
                Contact.Phone,
                Contact.AQP_Codice_Fiscale__c,
                AQP_Service_Point__r.vlocity_cmt__ServicePointNumber__c,
                Account.AQP_Indirizzo_Residenza__StateCode__s,
                Account.AQP_Email__c,
                Account.Fax,
                Account.AQP_Indirizzo_Residenza__PostalCode__s,
                Account.AQP_Cellulare__c,
                Account.AQP_Telefono__c,
                Account.AQP_Indirizzo_Residenza__CountryCode__s,
                Account.AQP_Indirizzo_Residenza__Street__s,
                Account.AQP_Indirizzo_Residenza__City__s
            FROM Case
            WHERE AQP_Categoria__c = 'Innovazione'
            LIMIT 1
        ];
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_calendarioDate', 'https://aqp-sf-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io/api/elencoFascicoli?caseNumber=', '30000', 'GET', '6e23fca2c27a4415a78271d466094c06', 'E4e2B321A0FC4e65a1B033c9010901Be').buildAndSave();

        Test.startTest();
        Continuation con = (Continuation) aQP_GestioneAppUtilityController.getCalendarioDate(cases, Date.today());
        Test.setContinuationResponse('asyncGetCalendarioDate', new MockHttpResponseGenerator.MockResponseGetCalendario().respond(new HttpRequest()));
        map<string, object> req = new Map<string, object>();
        req.put('request', 'req');
        req.put('caso', cases);
        aQP_GestioneAppUtilityController.asyncGetCalendarioDate(new List<String>{ 'asyncGetCalendarioDate' }, req);
        Test.stopTest();
    }

    @isTest
    public static void testGetSlot() {
        Case cases = [
            SELECT
                id,
                RecordTypeId,
                AQP_Appuntamento_Concordato__c,
                Parent.AQP_Tassonomia__r.AQP_Tipo_Lavoro__c,
                AQP_Categoria__c,
                AQP_Service_Point__r.AQP_Longitudine__c,
                AQP_Service_Point__r.AQP_Latitiudine__c,
                AQP_Macrocategoria__c,
                Status,
                AQP_Migrato__c,
                Parent.RecordTypeId,
                Parent.Status,
                Parent.AQP_Migrato__c,
                AQP_BillingAccount__r.AQP_Conto_Contrattuale__c,
                AQP_Service_Point__c,
                AQP_Service_Point__r.vlocity_cmt__PremisesId__c,
                AQP_Processo__c,
                CaseNumber,
                AQP_TICKET_ID__c,
                Account.AQP_Business_Partner__c,
                AQP_Contract__c,
                AQP_Contract__r.AQP_CA__c,
                ParentId,
                Parent.AQP_TICKET_ID__c,
                AQP_Data_richiesta__c,
                AQP_Tassonomia__c,
                AQP_Tassonomia__r.AQP_Tipo_Allaccio__c,
                AQP_Tassonomia__r.AQP_Tipo_Lavoro__c,
                AQP_Tassonomia__r.AQP_Tipo_Servizio__c,
                Account.AQP_Ragione_Sociale__c,
                Account.AQP_Indirizzo_Residenza__c,
                Contact.FirstName,
                Contact.LastName,
                Account.RecordType.DeveloperName,
                Account.Name,
                Account.AQP_Sesso__c,
                Account.AQP_Luogo_di_nascita__c,
                Account.AQP_Data_di_nascita__c,
                Account.AQP_Numero_Identificativo_Iscrizione__c,
                Account.AQP_Codice_Fiscale__c,
                Account.AQP_Codice_Fiscale_Numerico__c,
                Contact.Phone,
                Contact.AQP_Codice_Fiscale__c,
                AQP_Service_Point__r.vlocity_cmt__ServicePointNumber__c,
                Account.AQP_Indirizzo_Residenza__StateCode__s,
                Account.AQP_Email__c,
                Account.Fax,
                Account.AQP_Indirizzo_Residenza__PostalCode__s,
                Account.AQP_Cellulare__c,
                Account.AQP_Telefono__c,
                Account.AQP_Indirizzo_Residenza__CountryCode__s,
                Account.AQP_Indirizzo_Residenza__Street__s,
                Account.AQP_Indirizzo_Residenza__City__s
            FROM Case
            WHERE AQP_Categoria__c = 'Innovazione'
            LIMIT 1
        ];
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_getSlot', 'https://aqp-sf-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io/api/elencoFascicoli?caseNumber=', '30000', 'GET', '6e23fca2c27a4415a78271d466094c06', 'E4e2B321A0FC4e65a1B033c9010901Be').buildAndSave();
        Test.startTest();
        Continuation con = (Continuation) aQP_GestioneAppUtilityController.getSlotAppuntamento(cases, Date.today());
        Test.setContinuationResponse('asyncGetSlots', new MockHttpResponseGenerator.MockResponseGetCalendario().respond(new HttpRequest()));
        map<string, object> req = new Map<string, object>();
        req.put('request', 'req');
        req.put('caso', cases);
        aQP_GestioneAppUtilityController.asyncGetSlots(new List<String>{ 'asyncGetSlots' }, req);
        Test.stopTest();
    }

    @isTest
    public static void testGetAppuntamentoAutomatico() {
        Case cases = [
            SELECT
                id,
                RecordTypeId,
                AQP_Appuntamento_Concordato__c,
                Parent.AQP_Tassonomia__r.AQP_Tipo_Lavoro__c,
                AQP_Categoria__c,
                AQP_Service_Point__r.AQP_Longitudine__c,
                AQP_Service_Point__r.AQP_Latitiudine__c,
                AQP_Macrocategoria__c,
                Status,
                AQP_Migrato__c,
                Parent.RecordTypeId,
                Parent.Status,
                Parent.AQP_Migrato__c,
                AQP_BillingAccount__r.AQP_Conto_Contrattuale__c,
                AQP_Service_Point__c,
                AQP_Service_Point__r.vlocity_cmt__PremisesId__c,
                AQP_Processo__c,
                CaseNumber,
                AQP_TICKET_ID__c,
                Account.AQP_Business_Partner__c,
                AQP_Contract__c,
                AQP_Contract__r.AQP_CA__c,
                ParentId,
                Parent.AQP_TICKET_ID__c,
                AQP_Data_richiesta__c,
                AQP_Tassonomia__c,
                AQP_Tassonomia__r.AQP_Tipo_Allaccio__c,
                AQP_Tassonomia__r.AQP_Tipo_Lavoro__c,
                AQP_Tassonomia__r.AQP_Tipo_Servizio__c,
                Account.AQP_Ragione_Sociale__c,
                Account.AQP_Indirizzo_Residenza__c,
                Contact.FirstName,
                Contact.LastName,
                Account.RecordType.DeveloperName,
                Account.Name,
                Account.AQP_Sesso__c,
                Account.AQP_Luogo_di_nascita__c,
                Account.AQP_Data_di_nascita__c,
                Account.AQP_Numero_Identificativo_Iscrizione__c,
                Account.AQP_Codice_Fiscale__c,
                Account.AQP_Codice_Fiscale_Numerico__c,
                Contact.Phone,
                Contact.AQP_Codice_Fiscale__c,
                AQP_Service_Point__r.vlocity_cmt__ServicePointNumber__c,
                Account.AQP_Indirizzo_Residenza__StateCode__s,
                Account.AQP_Email__c,
                Account.Fax,
                Account.AQP_Indirizzo_Residenza__PostalCode__s,
                Account.AQP_Cellulare__c,
                Account.AQP_Telefono__c,
                Account.AQP_Indirizzo_Residenza__CountryCode__s,
                Account.AQP_Indirizzo_Residenza__Street__s,
                Account.AQP_Indirizzo_Residenza__City__s
            FROM Case
            WHERE AQP_Categoria__c = 'Innovazione'
            LIMIT 1
        ];
        AQP_Ulteriori_Dettagli__c ultDett = [SELECT id FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c = :cases.Id];
        ultDett.AQP_Stato__c = 'Chiuso';
        ultDett.AQP_Tipo_allaccio_da_realizzare__c = 'P';
        update ultDett;
        AQP_Appuntamento__c app = AQP_TestSetupClass.creaAppuntamento(cases.Id, 'ATTIVITA CONCLUSA');
        app.AQP_Id_Appuntamento__c = '112412';
        app.AQP_TIPO_SERVIZIO__c = 'P';
        insert app;
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_primaData', 'primaData', '30000', 'GET', '6e23fca2c27a4415a78271d466094c06', 'E4e2B321A0FC4e65a1B033c9010901Be').buildAndSave();
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_confermaData', 'https://aqp-sf-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io/api/elencoFascicoli?caseNumber=', '30000', 'GET', '6e23fca2c27a4415a78271d466094c06', 'E4e2B321A0FC4e65a1B033c9010901Be').buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseGetAppAuto());
        aQP_GestioneAppUtilityController.getAppuntamentoAutomatico(cases);
        Test.stopTest();
    }

    @isTest
    public static void testGetFirstDateAppAuto() {
        Case cases = [
            SELECT
                id,
                RecordTypeId,
                AQP_Appuntamento_Concordato__c,
                Parent.AQP_Tassonomia__r.AQP_Tipo_Lavoro__c,
                AQP_Categoria__c,
                AQP_Service_Point__r.AQP_Longitudine__c,
                AQP_Service_Point__r.AQP_Latitiudine__c,
                AQP_Macrocategoria__c,
                Status,
                AQP_Migrato__c,
                Parent.RecordTypeId,
                Parent.Status,
                Parent.AQP_Migrato__c,
                AQP_BillingAccount__r.AQP_Conto_Contrattuale__c,
                AQP_Service_Point__c,
                AQP_Service_Point__r.vlocity_cmt__PremisesId__c,
                AQP_Processo__c,
                CaseNumber,
                AQP_TICKET_ID__c,
                Account.AQP_Business_Partner__c,
                AQP_Contract__c,
                AQP_Contract__r.AQP_CA__c,
                ParentId,
                Parent.AQP_TICKET_ID__c,
                AQP_Data_richiesta__c,
                AQP_Tassonomia__c,
                AQP_Tassonomia__r.AQP_Tipo_Allaccio__c,
                AQP_Tassonomia__r.AQP_Tipo_Lavoro__c,
                AQP_Tassonomia__r.AQP_Tipo_Servizio__c,
                Account.AQP_Ragione_Sociale__c,
                Account.AQP_Indirizzo_Residenza__c,
                Contact.FirstName,
                Contact.LastName,
                Account.RecordType.DeveloperName,
                Account.Name,
                Account.AQP_Sesso__c,
                Account.AQP_Luogo_di_nascita__c,
                Account.AQP_Data_di_nascita__c,
                Account.AQP_Numero_Identificativo_Iscrizione__c,
                Account.AQP_Codice_Fiscale__c,
                Account.AQP_Codice_Fiscale_Numerico__c,
                Contact.Phone,
                Contact.AQP_Codice_Fiscale__c,
                AQP_Service_Point__r.vlocity_cmt__ServicePointNumber__c,
                Account.AQP_Indirizzo_Residenza__StateCode__s,
                Account.AQP_Email__c,
                Account.Fax,
                Account.AQP_Indirizzo_Residenza__PostalCode__s,
                Account.AQP_Cellulare__c,
                Account.AQP_Telefono__c,
                Account.AQP_Indirizzo_Residenza__CountryCode__s,
                Account.AQP_Indirizzo_Residenza__Street__s,
                Account.AQP_Indirizzo_Residenza__City__s
            FROM Case
            WHERE AQP_Categoria__c = 'Innovazione'
            LIMIT 1
        ];
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_getSlot', 'https://aqp-sf-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io/api/elencoFascicoli?caseNumber=', '30000', 'GET', '6e23fca2c27a4415a78271d466094c06', 'E4e2B321A0FC4e65a1B033c9010901Be').buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseGetCalendario());
        aQP_GestioneAppUtilityController.getFirstDateAppAuto(cases);
        Test.stopTest();
    }

    @isTest
    public static void testGetAppuntamentoAutomaticoNA() {
        Case cases = [
            SELECT
                id,
                RecordTypeId,
                AQP_Appuntamento_Concordato__c,
                Parent.AQP_Tassonomia__r.AQP_Tipo_Lavoro__c,
                AQP_Categoria__c,
                AQP_Service_Point__r.AQP_Longitudine__c,
                AQP_Service_Point__r.AQP_Latitiudine__c,
                AQP_Macrocategoria__c,
                Status,
                AQP_Migrato__c,
                Parent.RecordTypeId,
                Parent.Status,
                Parent.AQP_Migrato__c,
                AQP_BillingAccount__r.AQP_Conto_Contrattuale__c,
                AQP_Service_Point__c,
                AQP_Service_Point__r.vlocity_cmt__PremisesId__c,
                AQP_Processo__c,
                CaseNumber,
                AQP_TICKET_ID__c,
                Account.AQP_Business_Partner__c,
                AQP_Contract__c,
                AQP_Contract__r.AQP_CA__c,
                ParentId,
                Parent.AQP_TICKET_ID__c,
                AQP_Data_richiesta__c,
                AQP_Tassonomia__c,
                AQP_Tassonomia__r.AQP_Tipo_Allaccio__c,
                AQP_Tassonomia__r.AQP_Tipo_Lavoro__c,
                AQP_Tassonomia__r.AQP_Tipo_Servizio__c,
                Account.AQP_Ragione_Sociale__c,
                Account.AQP_Indirizzo_Residenza__c,
                Contact.FirstName,
                Contact.LastName,
                Account.RecordType.DeveloperName,
                Account.Name,
                Account.AQP_Sesso__c,
                Account.AQP_Luogo_di_nascita__c,
                Account.AQP_Data_di_nascita__c,
                Account.AQP_Numero_Identificativo_Iscrizione__c,
                Account.AQP_Codice_Fiscale__c,
                Account.AQP_Codice_Fiscale_Numerico__c,
                Contact.Phone,
                Contact.AQP_Codice_Fiscale__c,
                AQP_Service_Point__r.vlocity_cmt__ServicePointNumber__c,
                Account.AQP_Indirizzo_Residenza__StateCode__s,
                Account.AQP_Email__c,
                Account.Fax,
                Account.AQP_Indirizzo_Residenza__PostalCode__s,
                Account.AQP_Cellulare__c,
                Account.AQP_Telefono__c,
                Account.AQP_Indirizzo_Residenza__CountryCode__s,
                Account.AQP_Indirizzo_Residenza__Street__s,
                Account.AQP_Indirizzo_Residenza__City__s
            FROM Case
            WHERE AQP_Categoria__c != 'Innovazione' AND ParentId != NULL
            LIMIT 1
        ];
        AQP_Ulteriori_Dettagli__c ultDett = [SELECT id FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c = :cases.Id];
        ultDett.AQP_Stato__c = 'Chiuso';
        ultDett.AQP_Tipo_allaccio_da_realizzare__c = 'P';
        update ultDett;
        AQP_Appuntamento__c app = AQP_TestSetupClass.creaAppuntamento(cases.ParentId, 'ATTIVITA CONCLUSA');
        app.AQP_Id_Appuntamento__c = '112412';
        app.AQP_TIPO_SERVIZIO__c = 'P';
        insert app;
        AQP_TestSetupClass.creaUbicazioneImpianto(ultDett);
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_primaData', 'primaData', '30000', 'GET', '6e23fca2c27a4415a78271d466094c06', 'E4e2B321A0FC4e65a1B033c9010901Be').buildAndSave();
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_confermaData', 'https://aqp-sf-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io/api/elencoFascicoli?caseNumber=', '30000', 'GET', '6e23fca2c27a4415a78271d466094c06', 'E4e2B321A0FC4e65a1B033c9010901Be').buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseGetAppAuto());
        aQP_GestioneAppUtilityController.getAppuntamentoAutomatico(cases);
        Test.stopTest();
    }

    @isTest
    public static void testConfermaAppuntamentoSync() {
        Case cases = [
            SELECT
                id,
                RecordTypeId,
                AQP_Appuntamento_Concordato__c,
                Parent.AQP_Tassonomia__r.AQP_Tipo_Lavoro__c,
                AQP_Categoria__c,
                AQP_Service_Point__r.AQP_Longitudine__c,
                AQP_Service_Point__r.AQP_Latitiudine__c,
                AQP_Macrocategoria__c,
                Status,
                AQP_Migrato__c,
                Parent.RecordTypeId,
                Parent.Status,
                Parent.AQP_Migrato__c,
                AQP_BillingAccount__r.AQP_Conto_Contrattuale__c,
                AQP_Service_Point__c,
                AQP_Service_Point__r.vlocity_cmt__PremisesId__c,
                AQP_Processo__c,
                CaseNumber,
                AQP_TICKET_ID__c,
                Account.AQP_Business_Partner__c,
                AQP_Contract__c,
                AQP_Contract__r.AQP_CA__c,
                ParentId,
                Parent.AQP_TICKET_ID__c,
                AQP_Data_richiesta__c,
                AQP_Tassonomia__c,
                AQP_Tassonomia__r.AQP_Tipo_Allaccio__c,
                AQP_Tassonomia__r.AQP_Tipo_Lavoro__c,
                AQP_Tassonomia__r.AQP_Tipo_Servizio__c,
                Account.AQP_Ragione_Sociale__c,
                Account.AQP_Indirizzo_Residenza__c,
                Contact.FirstName,
                Contact.LastName,
                Account.RecordType.DeveloperName,
                Account.Name,
                Account.AQP_Sesso__c,
                Account.AQP_Luogo_di_nascita__c,
                Account.AQP_Data_di_nascita__c,
                Account.AQP_Numero_Identificativo_Iscrizione__c,
                Account.AQP_Codice_Fiscale__c,
                Account.AQP_Codice_Fiscale_Numerico__c,
                Contact.Phone,
                Contact.AQP_Codice_Fiscale__c,
                AQP_Service_Point__r.vlocity_cmt__ServicePointNumber__c,
                Account.AQP_Indirizzo_Residenza__StateCode__s,
                Account.AQP_Email__c,
                Account.Fax,
                Account.AQP_Indirizzo_Residenza__PostalCode__s,
                Account.AQP_Cellulare__c,
                Account.AQP_Telefono__c,
                Account.AQP_Indirizzo_Residenza__CountryCode__s,
                Account.AQP_Indirizzo_Residenza__Street__s,
                Account.AQP_Indirizzo_Residenza__City__s
            FROM Case
            WHERE AQP_Categoria__c = 'Innovazione'
            LIMIT 1
        ];
        AQP_Ulteriori_Dettagli__c ultDett = [SELECT id FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c = :cases.Id];
        ultDett.AQP_Stato__c = 'Chiuso';
        ultDett.AQP_Desc_Tipo_Impianto__c = 'IISE';
        update ultDett;
        AQP_Appuntamento__c app = AQP_TestSetupClass.creaAppuntamento(cases.Id, 'APERTO');
        app.AQP_Id_Appuntamento__c = '112412';
        app.AQP_TIPO_SERVIZIO__c = 'P';
        insert app;
        AQP_Appuntamento__c app2 = AQP_TestSetupClass.creaAppuntamento(cases.Id, 'RISERVATO');
        app2.AQP_Id_Appuntamento__c = '1112412';
        app2.AQP_TIPO_SERVIZIO__c = 'P';
        insert app2;
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_confermaData', 'https://aqp-sf-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io/api/elencoFascicoli?caseNumber=', '30000', 'GET', '6e23fca2c27a4415a78271d466094c06', 'E4e2B321A0FC4e65a1B033c9010901Be').buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseGetAppAuto());
        aQP_GeoCallSchemaController.FasciaOraria fascia = new aQP_GeoCallSchemaController.FasciaOraria();
        fascia.idApp = '' + 21231;
        fascia.idFascia = '' + 1321231;
        fascia.flagMultiplo = 'test';
        fascia.dataAppuntamento = '20241212';
        fascia.fasciaAApp = '1800';
        fascia.fasciaDaApp = '0900';
        aQP_GestioneAppUtilityController.ConfermaAppuntamentoSync(cases, fascia, app, app2);
        Test.stopTest();
    }

    @isTest
    public static void testConfermaAppuntamentoSyncNA() {
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaSingolarizzazione();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('1233456789').buildAndSave();
        vlocity_cmt__ServicePoint__c s = [SELECT id FROM vlocity_cmt__ServicePoint__c LIMIT 1];
        Case c = AQP_TestSetupClass.buildCaseConTassonomia(tax);
        c.AQP_Service_Point__c = s.Id;
        c.AQP_BillingAccount__c = acc.Id;
        c.AQP_Data_richiesta__c = Date.today();
        insert c;

        vlocity_cmt__InventoryItem__c inv = new vlocity_cmt__InventoryItem__c();
        inv.vlocity_cmt__Status__c = AQP_Constants.CONTATORE_STATO_ATTIVO;
        inv.vlocity_cmt__ServicePointId__c = s.Id;
        inv.AQP_Matricola_Contatore_Cliente__c = '123';
        inv.RecordTypeId = AQP_Constants.CONTATORE_RT;
        insert inv;
        Case cases = [
            SELECT
                id,
                RecordTypeId,
                AQP_Appuntamento_Concordato__c,
                Parent.AQP_Tassonomia__r.AQP_Tipo_Lavoro__c,
                AQP_Categoria__c,
                AQP_Service_Point__r.AQP_Longitudine__c,
                AQP_Service_Point__r.AQP_Latitiudine__c,
                AQP_Macrocategoria__c,
                Status,
                AQP_Migrato__c,
                Parent.RecordTypeId,
                Parent.Status,
                Parent.AQP_Migrato__c,
                AQP_BillingAccount__r.AQP_Conto_Contrattuale__c,
                AQP_Service_Point__c,
                AQP_Service_Point__r.vlocity_cmt__PremisesId__c,
                AQP_Processo__c,
                CaseNumber,
                AQP_TICKET_ID__c,
                Account.AQP_Business_Partner__c,
                AQP_Contract__c,
                AQP_Contract__r.AQP_CA__c,
                ParentId,
                Parent.AQP_TICKET_ID__c,
                AQP_Data_richiesta__c,
                AQP_Tassonomia__c,
                AQP_Tassonomia__r.AQP_Tipo_Allaccio__c,
                AQP_Tassonomia__r.AQP_Tipo_Lavoro__c,
                AQP_Tassonomia__r.AQP_Tipo_Servizio__c,
                Account.AQP_Ragione_Sociale__c,
                Account.AQP_Indirizzo_Residenza__c,
                Contact.FirstName,
                Contact.LastName,
                Account.RecordType.DeveloperName,
                Account.Name,
                Account.AQP_Sesso__c,
                Account.AQP_Luogo_di_nascita__c,
                Account.AQP_Data_di_nascita__c,
                Account.AQP_Numero_Identificativo_Iscrizione__c,
                Account.AQP_Codice_Fiscale__c,
                Account.AQP_Codice_Fiscale_Numerico__c,
                Contact.Phone,
                Contact.AQP_Codice_Fiscale__c,
                AQP_Service_Point__r.vlocity_cmt__ServicePointNumber__c,
                Account.AQP_Indirizzo_Residenza__StateCode__s,
                Account.AQP_Email__c,
                Account.Fax,
                Account.AQP_Indirizzo_Residenza__PostalCode__s,
                Account.AQP_Cellulare__c,
                Account.AQP_Telefono__c,
                Account.AQP_Indirizzo_Residenza__CountryCode__s,
                Account.AQP_Indirizzo_Residenza__Street__s,
                Account.AQP_Indirizzo_Residenza__City__s
            FROM Case
            WHERE Id = :c.Id
            LIMIT 1
        ];
        AQP_Ulteriori_Dettagli__c ultDett = [SELECT id FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c = :cases.Id];
        ultDett.AQP_Stato__c = 'Chiuso';
        ultDett.AQP_Tipo_allaccio_da_realizzare__c = 'P';
        update ultDett;
        AQP_Appuntamento__c app = AQP_TestSetupClass.creaAppuntamento(cases.Id, 'APERTO');
        app.AQP_Id_Appuntamento__c = '112213412';
        app.AQP_TIPO_SERVIZIO__c = 'P';
        insert app;
        AQP_Appuntamento__c app2 = AQP_TestSetupClass.creaAppuntamento(cases.Id, 'RISERVATO');
        app2.AQP_Id_Appuntamento__c = '1112312412';
        app2.AQP_TIPO_SERVIZIO__c = 'P';
        insert app2;
        
        AQP_Stradario__c str = new AQP_Stradario__c();
        str.AQP_HOUSENUM_H__c = '999';
        str.AQP_HOUSENUM_L__c = '0';
        str.AQP_CITY_PART__c = 'CAIVANO';
        str.AQP_CITYP_PART__c = 'CAIVANO';
        str.AQP_STREET__c = 'PARCO VERDE';
        insert str; 
        AQP_TestSetupClass.creaUbicazioneFognanteWithStradario(ultDett,str.Id);
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_confermaData', 'https://aqp-sf-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io/api/elencoFascicoli?caseNumber=', '30000', 'GET', '6e23fca2c27a4415a78271d466094c06', 'E4e2B321A0FC4e65a1B033c9010901Be').buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseGetAppAuto());
        aQP_GeoCallSchemaController.FasciaOraria fascia = new aQP_GeoCallSchemaController.FasciaOraria();
        fascia.idApp = '' + 21231;
        fascia.idFascia = '' + 1321231;
        fascia.flagMultiplo = 'test';
        fascia.dataAppuntamento = '20241212';
        fascia.fasciaAApp = '1800';
        fascia.fasciaDaApp = '0900';
        aQP_GestioneAppUtilityController.ConfermaAppuntamentoSync(cases, fascia, app, app2);
        Test.stopTest();
    }

    @isTest
    public static void testAnnullaAppuntamento() {
        Case cases = [
            SELECT
                id,
                RecordTypeId,
                AQP_Appuntamento_Concordato__c,
                Parent.AQP_Tassonomia__r.AQP_Tipo_Lavoro__c,
                AQP_Categoria__c,
                AQP_Service_Point__r.AQP_Longitudine__c,
                AQP_Service_Point__r.AQP_Latitiudine__c,
                AQP_Macrocategoria__c,
                Status,
                AQP_Migrato__c,
                Parent.RecordTypeId,
                Parent.Status,
                Parent.AQP_Migrato__c,
                AQP_BillingAccount__r.AQP_Conto_Contrattuale__c,
                AQP_Service_Point__c,
                AQP_Service_Point__r.vlocity_cmt__PremisesId__c,
                AQP_Processo__c,
                CaseNumber,
                AQP_TICKET_ID__c,
                Account.AQP_Business_Partner__c,
                AQP_Contract__c,
                AQP_Contract__r.AQP_CA__c,
                ParentId,
                Parent.AQP_TICKET_ID__c,
                AQP_Data_richiesta__c,
                AQP_Tassonomia__c,
                AQP_Tassonomia__r.AQP_Tipo_Allaccio__c,
                AQP_Tassonomia__r.AQP_Tipo_Lavoro__c,
                AQP_Tassonomia__r.AQP_Tipo_Servizio__c,
                Account.AQP_Ragione_Sociale__c,
                Account.AQP_Indirizzo_Residenza__c,
                Contact.FirstName,
                Contact.LastName,
                Account.RecordType.DeveloperName,
                Account.Name,
                Account.AQP_Sesso__c,
                Account.AQP_Luogo_di_nascita__c,
                Account.AQP_Data_di_nascita__c,
                Account.AQP_Numero_Identificativo_Iscrizione__c,
                Account.AQP_Codice_Fiscale__c,
                Account.AQP_Codice_Fiscale_Numerico__c,
                Contact.Phone,
                Contact.AQP_Codice_Fiscale__c,
                AQP_Service_Point__r.vlocity_cmt__ServicePointNumber__c,
                Account.AQP_Indirizzo_Residenza__StateCode__s,
                Account.AQP_Email__c,
                Account.Fax,
                Account.AQP_Indirizzo_Residenza__PostalCode__s,
                Account.AQP_Cellulare__c,
                Account.AQP_Telefono__c,
                Account.AQP_Indirizzo_Residenza__CountryCode__s,
                Account.AQP_Indirizzo_Residenza__Street__s,
                Account.AQP_Indirizzo_Residenza__City__s
            FROM Case
            WHERE AQP_Categoria__c = 'Innovazione'
            LIMIT 1
        ];
        AQP_Appuntamento__c app = AQP_TestSetupClass.creaAppuntamento(cases.Id, 'APERTO');
        app.AQP_Id_Appuntamento__c = '112213412';
        app.AQP_TIPO_SERVIZIO__c = 'P';
        insert app;
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_annullaData', 'https://aqp-sf-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io/api/elencoFascicoli?caseNumber=', '30000', 'GET', '6e23fca2c27a4415a78271d466094c06', 'E4e2B321A0FC4e65a1B033c9010901Be').buildAndSave();
        Test.startTest();
        Continuation con = (Continuation) aQP_GestioneAppUtilityController.annullaAppuntamento(cases, '112213412', 'Indisponibilità AQP');
        Test.setContinuationResponse('asyncAnnullaApp', new MockHttpResponseGenerator.MockResponseAnnullaAppuntamento().respond(new HttpRequest()));
        aQP_GeoCallSchemaController.requestAnnullaAppuntamento req = new aQP_GeoCallSchemaController.requestAnnullaAppuntamento();
        req.causale = 'Indisponibilità AQP';
        req.idAppuntamento = '112213412';
        aQP_GestioneAppUtilityController.asyncAnnullaApp(new List<String>{ 'asyncAnnullaApp' }, req);
        Test.stopTest();
    }

    @isTest
    public static void testAnnullaAppuntamentoSync() {
        Case cases = [
            SELECT
                id,
                RecordTypeId,
                AQP_Appuntamento_Concordato__c,
                Parent.AQP_Tassonomia__r.AQP_Tipo_Lavoro__c,
                AQP_Categoria__c,
                AQP_Service_Point__r.AQP_Longitudine__c,
                AQP_Service_Point__r.AQP_Latitiudine__c,
                AQP_Macrocategoria__c,
                Status,
                AQP_Migrato__c,
                Parent.RecordTypeId,
                Parent.Status,
                Parent.AQP_Migrato__c,
                AQP_BillingAccount__r.AQP_Conto_Contrattuale__c,
                AQP_Service_Point__c,
                AQP_Service_Point__r.vlocity_cmt__PremisesId__c,
                AQP_Processo__c,
                CaseNumber,
                AQP_TICKET_ID__c,
                Account.AQP_Business_Partner__c,
                AQP_Contract__c,
                AQP_Contract__r.AQP_CA__c,
                ParentId,
                Parent.AQP_TICKET_ID__c,
                AQP_Data_richiesta__c,
                AQP_Tassonomia__c,
                AQP_Tassonomia__r.AQP_Tipo_Allaccio__c,
                AQP_Tassonomia__r.AQP_Tipo_Lavoro__c,
                AQP_Tassonomia__r.AQP_Tipo_Servizio__c,
                Account.AQP_Ragione_Sociale__c,
                Account.AQP_Indirizzo_Residenza__c,
                Contact.FirstName,
                Contact.LastName,
                Account.RecordType.DeveloperName,
                Account.Name,
                Account.AQP_Sesso__c,
                Account.AQP_Luogo_di_nascita__c,
                Account.AQP_Data_di_nascita__c,
                Account.AQP_Numero_Identificativo_Iscrizione__c,
                Account.AQP_Codice_Fiscale__c,
                Account.AQP_Codice_Fiscale_Numerico__c,
                Contact.Phone,
                Contact.AQP_Codice_Fiscale__c,
                AQP_Service_Point__r.vlocity_cmt__ServicePointNumber__c,
                Account.AQP_Indirizzo_Residenza__StateCode__s,
                Account.AQP_Email__c,
                Account.Fax,
                Account.AQP_Indirizzo_Residenza__PostalCode__s,
                Account.AQP_Cellulare__c,
                Account.AQP_Telefono__c,
                Account.AQP_Indirizzo_Residenza__CountryCode__s,
                Account.AQP_Indirizzo_Residenza__Street__s,
                Account.AQP_Indirizzo_Residenza__City__s
            FROM Case
            WHERE AQP_Categoria__c = 'Innovazione'
            LIMIT 1
        ];
        AQP_Appuntamento__c app = AQP_TestSetupClass.creaAppuntamento(cases.Id, 'APERTO');
        app.AQP_Id_Appuntamento__c = '112213412';
        app.AQP_TIPO_SERVIZIO__c = 'P';
        insert app;
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_annullaData', 'https://aqp-sf-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io/api/elencoFascicoli?caseNumber=', '30000', 'GET', '6e23fca2c27a4415a78271d466094c06', 'E4e2B321A0FC4e65a1B033c9010901Be').buildAndSave();
        Test.startTest();
        Continuation con = (Continuation) aQP_GestioneAppUtilityController.annullaAppuntamentoSync(cases, '112213412', 'Indisponibilità AQP');
        Test.setContinuationResponse('asyncAnnullaAppSync', new MockHttpResponseGenerator.MockResponseAnnullaAppuntamento().respond(new HttpRequest()));
        aQP_GeoCallSchemaController.requestAnnullaAppuntamento req = new aQP_GeoCallSchemaController.requestAnnullaAppuntamento();
        req.causale = 'Indisponibilità AQP';
        req.idAppuntamento = '112213412';
        aQP_GestioneAppUtilityController.asyncAnnullaAppSync(new List<String>{ 'asyncAnnullaAppSync' }, req);
        Test.stopTest();
    }

    @isTest
    public static void testConfermaAppuntamentoAQPFacile() {
        Case cases = [
            SELECT
                id,
                RecordTypeId,
                AQP_Appuntamento_Concordato__c,
                Parent.AQP_Tassonomia__r.AQP_Tipo_Lavoro__c,
                AQP_Categoria__c,
                AQP_Service_Point__r.AQP_Longitudine__c,
                AQP_Service_Point__r.AQP_Latitiudine__c,
                AQP_Macrocategoria__c,
                Status,
                AQP_Migrato__c,
                Parent.RecordTypeId,
                Parent.Status,
                Parent.AQP_Migrato__c,
                AQP_BillingAccount__r.AQP_Conto_Contrattuale__c,
                AQP_Service_Point__c,
                AQP_Service_Point__r.vlocity_cmt__PremisesId__c,
                AQP_Processo__c,
                CaseNumber,
                AQP_TICKET_ID__c,
                Account.AQP_Business_Partner__c,
                AQP_Contract__c,
                AQP_Contract__r.AQP_CA__c,
                ParentId,
                Parent.AQP_TICKET_ID__c,
                AQP_Data_richiesta__c,
                AQP_Tassonomia__c,
                AQP_Tassonomia__r.AQP_Tipo_Allaccio__c,
                AQP_Tassonomia__r.AQP_Tipo_Lavoro__c,
                AQP_Tassonomia__r.AQP_Tipo_Servizio__c,
                Account.AQP_Ragione_Sociale__c,
                Account.AQP_Indirizzo_Residenza__c,
                Contact.FirstName,
                Contact.LastName,
                Account.RecordType.DeveloperName,
                Account.Name,
                Account.AQP_Sesso__c,
                Account.AQP_Luogo_di_nascita__c,
                Account.AQP_Data_di_nascita__c,
                Account.AQP_Numero_Identificativo_Iscrizione__c,
                Account.AQP_Codice_Fiscale__c,
                Account.AQP_Codice_Fiscale_Numerico__c,
                Contact.Phone,
                Contact.AQP_Codice_Fiscale__c,
                AQP_Service_Point__r.vlocity_cmt__ServicePointNumber__c,
                Account.AQP_Indirizzo_Residenza__StateCode__s,
                Account.AQP_Email__c,
                Account.Fax,
                Account.AQP_Indirizzo_Residenza__PostalCode__s,
                Account.AQP_Cellulare__c,
                Account.AQP_Telefono__c,
                Account.AQP_Indirizzo_Residenza__CountryCode__s,
                Account.AQP_Indirizzo_Residenza__Street__s,
                Account.AQP_Indirizzo_Residenza__City__s
            FROM Case
            WHERE AQP_Categoria__c = 'Innovazione'
            LIMIT 1
        ];
        AQP_Ulteriori_Dettagli__c ultDett = [SELECT id FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c = :cases.Id];
        ultDett.AQP_Stato__c = 'Chiuso';
        ultDett.AQP_Tipo_allaccio_da_realizzare__c = 'P';
        update ultDett;
        AQP_Appuntamento__c app = AQP_TestSetupClass.creaAppuntamento(cases.Id, 'APERTO');
        app.AQP_Id_Appuntamento__c = '112412';
        app.AQP_TIPO_SERVIZIO__c = 'P';
        insert app;
        AQP_Appuntamento__c app2 = AQP_TestSetupClass.creaAppuntamento(cases.Id, 'RISERVATO');
        app2.AQP_Id_Appuntamento__c = '1112412';
        app2.AQP_TIPO_SERVIZIO__c = 'P';
        insert app2;
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_confermaData', 'https://aqp-sf-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io/api/elencoFascicoli?caseNumber=', '30000', 'GET', '6e23fca2c27a4415a78271d466094c06', 'E4e2B321A0FC4e65a1B033c9010901Be').buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseGetAppAuto());
        aQP_GeoCallSchemaController.FasciaOraria fascia = new aQP_GeoCallSchemaController.FasciaOraria();
        fascia.idApp = '' + 21231;
        fascia.idFascia = '' + 1321231;
        fascia.flagMultiplo = 'test';
        fascia.dataAppuntamento = '20241212';
        fascia.fasciaAApp = '1800';
        fascia.fasciaDaApp = '0900';
        aQP_GestioneAppUtilityController.ConfermaAppuntamentoAQPFacile(cases, app);
        Test.stopTest();
    }

    @isTest
    public static void testCheckVerbali() {
        Case cases = [
            SELECT
                id,
                RecordTypeId,
                AQP_Appuntamento_Concordato__c,
                Parent.AQP_Tassonomia__r.AQP_Tipo_Lavoro__c,
                AQP_Categoria__c,
                AQP_Service_Point__r.AQP_Longitudine__c,
                AQP_Service_Point__r.AQP_Latitiudine__c,
                AQP_Macrocategoria__c,
                Status,
                AQP_Migrato__c,
                Parent.RecordTypeId,
                Parent.Status,
                Parent.AQP_Migrato__c,
                AQP_BillingAccount__r.AQP_Conto_Contrattuale__c,
                AQP_Service_Point__c,
                AQP_Service_Point__r.vlocity_cmt__PremisesId__c,
                AQP_Processo__c,
                CaseNumber,
                AQP_TICKET_ID__c,
                Account.AQP_Business_Partner__c,
                AQP_Contract__c,
                AQP_Contract__r.AQP_CA__c,
                ParentId,
                Parent.AQP_TICKET_ID__c,
                AQP_Data_richiesta__c,
                AQP_Tassonomia__c,
                AQP_Tassonomia__r.AQP_Tipo_Allaccio__c,
                AQP_Tassonomia__r.AQP_Tipo_Lavoro__c,
                AQP_Tassonomia__r.AQP_Tipo_Servizio__c,
                Account.AQP_Ragione_Sociale__c,
                Account.AQP_Indirizzo_Residenza__c,
                Contact.FirstName,
                Contact.LastName,
                Account.RecordType.DeveloperName,
                Account.Name,
                Account.AQP_Sesso__c,
                Account.AQP_Luogo_di_nascita__c,
                Account.AQP_Data_di_nascita__c,
                Account.AQP_Numero_Identificativo_Iscrizione__c,
                Account.AQP_Codice_Fiscale__c,
                Account.AQP_Codice_Fiscale_Numerico__c,
                Contact.Phone,
                Contact.AQP_Codice_Fiscale__c,
                AQP_Service_Point__r.vlocity_cmt__ServicePointNumber__c,
                Account.AQP_Indirizzo_Residenza__StateCode__s,
                Account.AQP_Email__c,
                Account.Fax,
                Account.AQP_Indirizzo_Residenza__PostalCode__s,
                Account.AQP_Cellulare__c,
                Account.AQP_Telefono__c,
                Account.AQP_Indirizzo_Residenza__CountryCode__s,
                Account.AQP_Indirizzo_Residenza__Street__s,
                Account.AQP_Indirizzo_Residenza__City__s
            FROM Case
            WHERE AQP_Categoria__c = 'Innovazione'
            LIMIT 1
        ];
        Test.startTest();
        aQP_GestioneAppUtilityController.CheckVerbaleVerificaContatore(cases);
        aQP_GestioneAppUtilityController.CheckVerbaleInstallLettCont(cases);
        aQP_GestioneAppUtilityController.CheckVerbaleSRContatore(cases);
        aQP_GestioneAppUtilityController.CheckVerbaleLivelloPressione(cases);
        Test.stopTest();
    }

    @isTest
    public static void testChiudiCase() {
        Case c = [SELECT id FROM Case LIMIT 1];
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.AQP_SITRestIntegrationWSMock());
        aQP_GestioneAppUtilityController.chiudiCase(c);
        Test.stopTest();
    }
}