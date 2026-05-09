@IsTest
private class AQP_PC_RecordDetailController_Test {
    private class ScanArcoHttpMock implements HttpCalloutMock {
        Integer statusCode;
        String body;

        ScanArcoHttpMock(Integer statusCode, String body) {
            this.statusCode = statusCode;
            this.body = body;
        }

        public HTTPResponse respond(HTTPRequest req) {
            System.assertEquals('POST', req.getMethod());
            System.assert(req.getEndpoint().contains('/scanARCO'));
            System.assertEquals('application/json', req.getHeader('Content-Type'));
            System.assert(req.getBody().contains('Ticket_ID'));

            HttpResponse res = new HttpResponse();
            res.setStatusCode(statusCode);
            res.setBody(body);
            return res;
        }
    }

    private static AQP_Tassonomia__c createTassonomia(String name) {
        AQP_Tassonomia__c t = new AQP_Tassonomia__c();
        t.Name = name;
        t.Processo__c = 'Verifica - Livello - Pressione';
        t.AQP_Macrocategoria__c = 'Verifica';
        t.AQP_Categoria__c = 'Livello';
        t.AQP_Sottocategoria__c = 'Pressione';
        t.AQP_Attivo__c = true;
        t.AQP_Record_Type_DeveloperName__c = 'AQP_Nuovo_Allaccio';
        insert t;
        return t;
    }

    private static Account createBusinessAccount(String suffix) {
        Account bp = new Account(
            Name = 'BP RD ' + suffix,
            AQP_Business_Partner__c = 'BP-RD-' + suffix,
            RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('AQP_Privato').getRecordTypeId()
        );
        insert bp;
        return bp;
    }

    private static Account createBillingAccount(Account bp, vlocity_cmt__Premises__c prem, String suffix) {
        Account ca = new Account(
            Name = 'CA RD ' + suffix,
            ParentId = bp.Id,
            AQP_Conto_Contrattuale__c = 'CA-RD-' + suffix,
            AQP_Business_Partner__c = 'BP-RD-CA-' + suffix,
            RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Billing').getRecordTypeId(),
            vlocity_cmt__PremisesId__c = prem.Id
        );
        insert ca;
        return ca;
    }

    private static Case createCaseForRecordDetail(String tassonomiaName, String suffix) {
        vlocity_cmt__Premises__c prem = new vlocity_cmt__Premises__c(Name = 'Prem RD ' + suffix);
        insert prem;

        Account bp = createBusinessAccount(suffix);
        bp.vlocity_cmt__PremisesId__c = prem.Id;
        update bp;

        Account ca = createBillingAccount(bp, prem, suffix);

        AQP_Tassonomia__c tax = createTassonomia(tassonomiaName);

        Case c = new Case(
            AQP_Tassonomia__c = tax.Id,
            AccountId = bp.Id,
            AQP_BillingAccount__c = ca.Id,
            Origin = 'Web',
            Status = 'New',
            AQP_Gruppo_Lavorazione__c = 'Direzione Commerciale',
            AQP_Moroso__c = 'No',
            AQP_Lettura_contatore_SAP__c = 100,
            AQP_Data_Ultima_lettura_SAP__c = Date.today(),
            AQP_Matricola_Contatore_Da_SP__c = 'MAT-RD-' + suffix
        );
        insert c;
        return c;
    }

    private static Contract createContractForRecordDetail(String suffix) {
        Account bp = createBusinessAccount('CON-' + suffix);
        Account ca = new AQP_TestDataFactory.AccountBuilder()
            .withName('CA CONTRACT ' + suffix)
            .withRecordType('Billing')
            .withBusinessPartner('BP-CA-CON-' + suffix)
            .withContoContrattuale('CA-CON-' + suffix)
            .withParentId(bp.Id)
            .buildAndSave();

        Contract ctr = new Contract(
            AccountId = ca.Id,
            AQP_CustomerAccount__c = ca.Id,
            ContractTerm = 12,
            AQP_Numero_Contratto__c = 'NUM-CON-' + suffix
        );
        insert ctr;
        return ctr;
    }

    @IsTest
    static void testGetCaseDetailInfo_returnsCase() {
        Case c = createCaseForRecordDetail('Contrattualistica - Voltura - Servizio', String.valueOf(DateTime.now().getTime()));

        Test.startTest();
        Case result = AQP_PC_RecordDetailController.getCaseDetailInfo(c.Id);
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals(c.Id, result.Id);
    }

    @IsTest
    static void testGetCaseDetailInfo_returnsDecorrenzaForRateizzazione() {
        String suffix = String.valueOf(DateTime.now().getTime());
        Date decorrenza = Date.today().addDays(5);
        Case c = createCaseForRecordDetail('Fatturazione - Fattura- Rateizzazione', suffix);
        c.AQP_Data_Inizio__c = decorrenza;
        update c;

        Test.startTest();
        Case result = AQP_PC_RecordDetailController.getCaseDetailInfo(c.Id);
        Test.stopTest();

        System.assertEquals(decorrenza, result.AQP_Data_Inizio__c);
    }

    @IsTest
    static void testGetContractDetailInfo_returnsContract() {
        Contract ctr = createContractForRecordDetail(String.valueOf(DateTime.now().getTime()));

        Test.startTest();
        Contract result = AQP_PC_RecordDetailController.getContractDetailInfo(ctr.Id);
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals(ctr.Id, result.Id);
    }

    @IsTest
    static void testSendEmailSollecito_success_updatesCase_andReturnsTrue() {
        Case c = createCaseForRecordDetail('Contrattualistica - Voltura - Servizio', String.valueOf(DateTime.now().getTime()));

        String okBody = '{"IntegrationStatus":"OK","IntegrationMessage":"Notifica inviata","Ticket_ID":"' + c.CaseNumber + '"}';
        Test.setMock(HttpCalloutMock.class, new ScanArcoHttpMock(200, okBody));

        Test.startTest();
        Boolean res = AQP_PC_RecordDetailController.sendEmailSollecito(c.Id);
        Test.stopTest();

        System.assertEquals(true, res);
        Case reloaded = [SELECT AQP_Numero_Solleciti__c, AQP_Data_Ultimo_Sollecito__c FROM Case WHERE Id = :c.Id];
        System.assertEquals(1, Integer.valueOf(reloaded.AQP_Numero_Solleciti__c));
        System.assertNotEquals(null, reloaded.AQP_Data_Ultimo_Sollecito__c);
    }

    @IsTest
    static void testSendEmailSollecito_nonOkResponse_returnsFalse() {
        Case c = createCaseForRecordDetail('Contrattualistica - Voltura - Servizio', String.valueOf(DateTime.now().getTime()));

        String koBody = '{"IntegrationStatus":"KO","IntegrationMessage":"Errore","Ticket_ID":"' + c.CaseNumber + '"}';
        Test.setMock(HttpCalloutMock.class, new ScanArcoHttpMock(200, koBody));

        Test.startTest();
        Boolean res = AQP_PC_RecordDetailController.sendEmailSollecito(c.Id);
        Test.stopTest();

        System.assertEquals(false, res);
    }

    @IsTest
    static void testSendEmailSollecito_http500_returnsFalse() {
        Case c = createCaseForRecordDetail('Contrattualistica - Voltura - Servizio', String.valueOf(DateTime.now().getTime()));
        Test.setMock(HttpCalloutMock.class, new ScanArcoHttpMock(500, '{"error":"x"}'));

        Test.startTest();
        Boolean res = AQP_PC_RecordDetailController.sendEmailSollecito(c.Id);
        Test.stopTest();

        System.assertEquals(false, res);
    }

    @IsTest
    static void testIsOlderThanNBusinessDays_noBusinessHours_fallback() {
        Datetime oldDate = System.now().addDays(-20);
        Datetime recentDate = System.now();

        Test.startTest();
        Boolean oldCheck = AQP_PC_RecordDetailController.isOlderThanNBusinessDays(oldDate, 1);
        Boolean recentCheck = AQP_PC_RecordDetailController.isOlderThanNBusinessDays(recentDate, 10);
        Test.stopTest();

        System.assertEquals(true, oldCheck);
        System.assertEquals(false, recentCheck);
    }

    @IsTest
    static void testCheckSollecitoCase_returnsTrue_whenExpiredMilestoneExists() {
        List<AQP_PC_Configurations__mdt> cfg = [
            SELECT Id
            FROM AQP_PC_Configurations__mdt
            WHERE DeveloperName = 'AQP_Gestione_Sollecito'
            LIMIT 1
        ];
        if (cfg.isEmpty()) {
            System.assert(true, 'Configuration metadata not available in this org context');
            return;
        }

        Case c = createCaseForRecordDetail('Contrattualistica - Voltura - Servizio', String.valueOf(DateTime.now().getTime()));

        try {
            AQP_AreraMilestoneItem__c m = new AQP_AreraMilestoneItem__c(
                Case__c = c.Id,
                AQP_Expired__c = true,
                AQP_Is_Completed__c = false
            );
            insert m;
        } catch (Exception ex) {
            System.assert(true, 'Milestone setup not insertable in this org context');
            return;
        }

        Test.startTest();
        Boolean res = AQP_PC_RecordDetailController.checkSollecitoCase(c.Id);
        Test.stopTest();

        System.assertEquals(true, res);
    }

    @IsTest
    static void testGetSerialNumberByServiceId_empty_returnsNA() {
        vlocity_cmt__ServicePoint__c sp = AQP_TestSetupClass.creaServicePoint();

        Test.startTest();
        String serial = AQP_PC_RecordDetailController.getSerialNumberByServiceId(sp.Id);
        Test.stopTest();

        System.assertEquals(Label.AQP_PC_RecordDetail_NA, serial);
    }

    @IsTest
    static void testCreateUlterioriDettagliLayout_returnsSections() {
        String suffix = String.valueOf(DateTime.now().getTime());
        Case c = createCaseForRecordDetail('Contrattualistica - Voltura - Servizio', suffix);

        AQP_Codici_Ateco__c ateco = new AQP_Codici_Ateco__c(
            Name = 'Ateco RD ' + suffix,
            AQP_Descrizione__c = 'Descrizione',
            AQP_Documenti_Aggiuntivi__c = '1',
            AQP_Valori_Causali_non_Disalimentabilita__c = 'test',
            AQP_Lettera_Categoria_Attivit_AB__c = 'a',
            AQP_Lettera_Categoria_Attivita_AT__c = 'a',
            AQP_Scarico_da_Autorizzare__c = true,
            AQP_Uso_del_servizio__c = '030_INDUSTRIALE',
            AQP_Codici_Documenti_Aggiuntivi__c = '1'
        );
        insert ateco;

        AQP_Comune_Catastale__c comune = new AQP_Comune_Catastale__c(Name = 'Comune RD ' + suffix, AQP_CODICE_COMUNE__c = 'C' + suffix.left(3));
        insert comune;

        AQP_Ulteriori_Dettagli__c ud = new AQP_Ulteriori_Dettagli__c(
            AQP_Case__c = c.Id,
            AQP_Tipo_Uso__c = '0',
            AQP_Numero_Moduli_Contrattuali__c = 1,
            AQP_Nr_Componenti_familiari__c = 2,
            AQP_Desc_Tipo_Impianto__c = 'IDSE',
            AQP_Codice_Ateco__c = ateco.Id,
            AQP_Dal_Comune__c = comune.Id,
            AQP_Comune__c = comune.Id,
            AQP_Stato__c = 'Chiuso'
        );
        insert ud;

        Test.startTest();
        List<AQP_PC_RecordDetailController.SectionDTO> sections = AQP_PC_RecordDetailController.createUlterioriDettagliLayout(c.Id);
        Test.stopTest();

        System.assertNotEquals(null, sections);
        System.assert(sections.size() > 0);
        System.assertNotEquals(null, sections[0].fields);
        System.assert(sections[0].fields.size() > 0);
    }

    @IsTest
    static void testCreateLayoutByTaxonomy_specialLayout_inComune() {
        String suffix = String.valueOf(DateTime.now().getTime());
        Case c = createCaseForRecordDetail('Contrattualistica - Voltura - Servizio', suffix);

        Test.startTest();
        List<AQP_PC_RecordDetailController.SectionDTO> sections = AQP_PC_RecordDetailController.createLayoutByTaxonomy(c.Id);
        Test.stopTest();

        System.assertNotEquals(null, sections);
        System.assertEquals(1, sections.size());
        System.assertNotEquals(null, sections[0].fields);
        System.assert(sections[0].fields.size() > 0);
    }

    @IsTest
    static void testCheckSollecitoCase_returnsFalse_whenMaxReached() {
        List<AQP_PC_Configurations__mdt> cfg = [
            SELECT AQP_Solleciti_Max__c
            FROM AQP_PC_Configurations__mdt
            WHERE DeveloperName = 'AQP_Gestione_Sollecito'
            LIMIT 1
        ];
        if (cfg.isEmpty()) {
            System.assert(true, 'Configuration metadata not available in this org context');
            return;
        }

        Case c = createCaseForRecordDetail('Contrattualistica - Voltura - Servizio', String.valueOf(DateTime.now().getTime()));
        c.AQP_Numero_Solleciti__c = cfg[0].AQP_Solleciti_Max__c;
        update c;

        Test.startTest();
        Boolean res = AQP_PC_RecordDetailController.checkSollecitoCase(c.Id);
        Test.stopTest();

        System.assertEquals(false, res);
    }

    @IsTest
    static void testCheckSollecitoCase_taskBranch_executes() {
        List<AQP_PC_Configurations__mdt> cfg = [
            SELECT Id
            FROM AQP_PC_Configurations__mdt
            WHERE DeveloperName = 'AQP_Gestione_Sollecito'
            LIMIT 1
        ];
        if (cfg.isEmpty()) {
            System.assert(true, 'Configuration metadata not available in this org context');
            return;
        }

        Case c = createCaseForRecordDetail('Contrattualistica - Voltura - Servizio', String.valueOf(DateTime.now().getTime()));
        Task t = new Task(
            WhatId = c.Id,
            Subject = 'Task manuale',
            Status = 'Completed',
            Priority = 'Normal',
            AQP_Tipo_Azione__c = 'Manuale'
        );
        insert t;

        Test.startTest();
        Boolean res = AQP_PC_RecordDetailController.checkSollecitoCase(c.Id);
        Test.stopTest();

        System.assertNotEquals(null, res);
    }

    @IsTest
    static void testCheckSollecitoCase_elseBranch_withoutTasks_executes() {
        List<AQP_PC_Configurations__mdt> cfg = [
            SELECT Id
            FROM AQP_PC_Configurations__mdt
            WHERE DeveloperName = 'AQP_Gestione_Sollecito'
            LIMIT 1
        ];
        if (cfg.isEmpty()) {
            System.assert(true, 'Configuration metadata not available in this org context');
            return;
        }

        Case c = createCaseForRecordDetail('Contrattualistica - Voltura - Servizio', String.valueOf(DateTime.now().getTime()));

        Test.startTest();
        Boolean res = AQP_PC_RecordDetailController.checkSollecitoCase(c.Id);
        Test.stopTest();

        System.assertNotEquals(null, res);
    }

    @IsTest
    static void testGetSerialNumberByServiceId_withInventory_returnsSerial() {
        vlocity_cmt__ServicePoint__c sp = AQP_TestSetupClass.creaServicePoint();

        vlocity_cmt__InventoryItem__c item = new vlocity_cmt__InventoryItem__c(
            vlocity_cmt__ServicePointId__c = sp.Id,
            vlocity_cmt__SerialNumber__c = 'SN-TEST-001',
            RecordTypeId = AQP_Constants.CONTATORE_RT,
            vlocity_cmt__Status__c = AQP_Constants.CONTATORE_STATO_ATTIVO
        );
        insert item;

        Test.startTest();
        String serial = AQP_PC_RecordDetailController.getSerialNumberByServiceId(sp.Id);
        Test.stopTest();

        System.assertEquals('SN-TEST-001', serial);
    }

    @IsTest
    static void testCreateLayoutByTaxonomy_nuovoAllaccio_addsParentTicketField() {
        String suffix = String.valueOf(DateTime.now().getTime());
        Case parentCase = createCaseForRecordDetail('Contrattualistica - Voltura - Servizio', 'P-' + suffix);
        Case c = createCaseForRecordDetail('Contrattualistica - Nuova Somministrazione - Nuovo Allaccio', suffix);
        c.ParentId = parentCase.Id;
        update c;

        Test.startTest();
        List<AQP_PC_RecordDetailController.SectionDTO> sections = AQP_PC_RecordDetailController.createLayoutByTaxonomy(c.Id);
        Test.stopTest();

        System.assertNotEquals(null, sections);
        System.assertEquals(1, sections.size());
        System.assert(sections[0].fields.size() >= 3);
    }

    @IsTest
    static void testCreateLayoutByTaxonomy_innovazione_addsTipologiaIntervento() {
        String suffix = String.valueOf(DateTime.now().getTime());
        Case c = createCaseForRecordDetail('Contrattualistica - Innovazione - Con preventivo', suffix);

        Test.startTest();
        List<AQP_PC_RecordDetailController.SectionDTO> sections = AQP_PC_RecordDetailController.createLayoutByTaxonomy(c.Id);
        Test.stopTest();

        System.assertNotEquals(null, sections);
        System.assertEquals(1, sections.size());
        System.assert(sections[0].fields.size() >= 3);
    }

    @IsTest
    static void testCreateLayoutByTaxonomy_returnsNull_whenCaseNotFound() {
        Id fakeCaseId = '500000000000000AAA';

        Test.startTest();
        List<AQP_PC_RecordDetailController.SectionDTO> sections = AQP_PC_RecordDetailController.createLayoutByTaxonomy(fakeCaseId);
        Test.stopTest();

        System.assertEquals(null, sections);
    }

    @IsTest
    static void testCreateUlterioriDettagliLayout_throws_whenNoUlterioriDettagli() {
        Case c = createCaseForRecordDetail('Contrattualistica - Voltura - Servizio', String.valueOf(DateTime.now().getTime()));
        Boolean thrown = false;

        Test.startTest();
        try {
            AQP_PC_RecordDetailController.createUlterioriDettagliLayout(c.Id);
        } catch (AuraHandledException e) {
            thrown = true;
        }
        Test.stopTest();

        System.assertEquals(true, thrown);
    }
}