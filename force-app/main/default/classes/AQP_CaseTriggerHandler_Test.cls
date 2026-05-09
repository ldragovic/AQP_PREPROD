@isTest
private with sharing class AQP_CaseTriggerHandler_Test {
    @isTest
    static void beforeInsertTest() {
        Test.startTest();
        new AQP_TestDataFactory.IndicatoreAreraBuilder('Tipizzazione').withDurata(5).withTempoNotificaScadenza(2).withBusinessHours(AQP_TestDataFactory.getBusinessHours('AQP Calendar')).withUnitaDiTempo('Giorni').buildAndSave();
        new AQP_TestDataFactory.CaseBuilder().withMacroCategoria('Multicanale').withCategoria('Richiesta').withSottoCategoria('Multicanale').withOrigin('PEC').withStatus('Chiuso').buildAndSave();
        Test.stopTest();
    }

    @isTest
    static void beforeUpdateTest() {
        System.runAs(new AQP_TestDataFactory.UserBuilder().withProfile('AQP Operatore').build()) {
            AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').withRecordTypeUlterioriDettagli('AQP_Ulteriori_Dettagli_Rec_Type').buildAndSave();
            Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withContract(new AQP_TestDataFactory.ContractBuilder().buildAndSave().Id).buildAndSave();
            Test.startTest();
            caseLetturazione.AQP_IdOperatore__c = '123';
            update caseLetturazione;
            Test.stopTest();
        }
    }

    @isTest
    static void beforeInsertManutenzione() {
        new AQP_TestDataFactory.VlocityDocumentTemplate('docTemplLettereManutenzioneContatoreV4').buildAndSave();
        new AQP_TestDataFactory.VlocityDocumentTemplate('docTemplLettereManutenzioneContatoreMultiV3').buildAndSave();
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Manutenzione Tronchi').withSommarioRichiesta('Tronchi').withSottoclasse('Manutenzione').withTipoRichiesta('Contrattualistica').withName('Contrattualistica - Manutenzione - Tronchi').buildAndSave();
        Test.startTest();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Contrattualistica').withCategoria('Manutenzione').withSottoCategoria('Tronchi').withContract(new AQP_TestDataFactory.ContractBuilder().buildAndSave().Id).buildAndSave();
        Test.stopTest();
    }

    @isTest
    static void creaMilestoneTest() {
        AQP_Indicatore_Arera__c indicatore = new AQP_TestDataFactory.IndicatoreAreraBuilder('IA65').withDurata(5).withTempoNotificaScadenza(2).withBusinessHours(AQP_TestDataFactory.getBusinessHours('AQP Calendar')).withUnitaDiTempo('Giorni').buildAndSave();
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Manutenzione Tronchi').withSommarioRichiesta('Tronchi').withSottoclasse('Manutenzione').withTipoRichiesta('Contrattualistica').withName('Contrattualistica - Manutenzione - Tronchi').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.richiestaInformazioniScrittaIA65_RecordTypeId, tassonomia.Id).withMacroCategoria('Contrattualistica').withCategoria('Manutenzione').withSottoCategoria('Tronchi').withContract(new AQP_TestDataFactory.ContractBuilder().buildAndSave().Id).buildAndSave();
        AQP_AreraMilestoneItem__c milestone = new AQP_AreraMilestoneItem__c();
        milestone.Case__c = caseLetturazione.Id;
        milestone.Indicatore_Arera__c = indicatore.Id;
        milestone.Active__c = true;
        insert milestone;
        Test.startTest();
        caseLetturazione.AQP_Data_Ricezione_PEC_Da_Comune_IA65__c = DateTime.now();
        update caseLetturazione;
        caseLetturazione.AQP_Data_Invio_Pec_Cliente_IA65__c = DateTime.now();
        update caseLetturazione;
        Test.stopTest();
    }

    @isTest
    static void recuperaDatiDaParentTest() {
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaDomiciliazione();
        Case testCase = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(tax.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), tax.Id).withMacroCategoria('Domiciliazione').withCategoria('Servizi').withSottoCategoria('Revoca').build();
        insert testCase;
        testCase.ParentId = testCase.Id;
        //update testCase;
        AQP_Ulteriori_Dettagli__c ultdett = [SELECT Id FROM AQP_Ulteriori_Dettagli__c LIMIT 1];
        //ultdett.AQP_Case__c = c.Id;
        ultdett.AQP_Tipo_Somministrazione__c = '0';
        ultdett.AQP_Uso_Servizio__c = '030_INDUSTRIALE';
        ultdett.AQP_Tipo_di_scarico__c = 'AT_RFTDM';
        upsert ultdett;
        Test.startTest();
        AQP_CaseTriggerHandler.recuperaDatiDaParent(testCase, ultdett);
        Test.stopTest();
    }

    @isTest
    static void setStatoImpiantoRecessoTest() {
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaInnovazione();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('XX12312312XX').buildAndSave();
        vlocity_cmt__ServicePoint__c s = AQP_TestSetupClass.creaServicePoint();
        Case c = AQP_TestSetupClass.buildCaseConTassonomia(tax);
        c.AQP_Service_Point__c = s.Id;
        c.AQP_BillingAccount__c = acc.Id;
        c.AQP_Data_richiesta__c = Date.today();
        insert c;
        Test.startTest();
        AQP_CaseTriggerHandler.setStatoImpiantoRecesso(new List<Case>{ c });
        Test.stopTest();
    }

    @isTest
    static void setStatoImpiantoRecedutoNegativoTest() {
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaInnovazione();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('XX12312312XX').buildAndSave();
        vlocity_cmt__ServicePoint__c s = AQP_TestSetupClass.creaServicePoint();
        Case c = AQP_TestSetupClass.buildCaseConTassonomia(tax);
        c.AQP_Service_Point__c = s.Id;
        c.AQP_BillingAccount__c = acc.Id;
        c.AQP_Data_richiesta__c = Date.today();
        c.Esito__c = AQP_Constants.CASE_ESITO_NEGATIVO;
        insert c;
        Test.startTest();
        AQP_CaseTriggerHandler.setStatoImpiantoReceduto(new List<Case>{ c });
        Test.stopTest();
    }

    @isTest
    static void setStatoImpiantoRecedutoPositivoTest() {
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaInnovazione();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('XX12312312XX').buildAndSave();
        vlocity_cmt__ServicePoint__c s = AQP_TestSetupClass.creaServicePoint();
        Case c = AQP_TestSetupClass.buildCaseConTassonomia(tax);
        c.AQP_Service_Point__c = s.Id;
        c.AQP_BillingAccount__c = acc.Id;
        c.AQP_Data_richiesta__c = Date.today();
        c.Esito__c = AQP_Constants.CASE_ESITO_POSITIVO;
        insert c;
        Test.startTest();
        AQP_CaseTriggerHandler.setStatoImpiantoReceduto(new List<Case>{ c });
        Test.stopTest();
    }

    @isTest
    static void setStatoImpiantoLiberoTest() {
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaInnovazione();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('XX12312312XX').buildAndSave();
        vlocity_cmt__ServicePoint__c s = AQP_TestSetupClass.creaServicePoint();
        Case c = AQP_TestSetupClass.buildCaseConTassonomia(tax);
        c.AQP_Service_Point__c = s.Id;
        c.AQP_BillingAccount__c = acc.Id;
        c.AQP_Data_richiesta__c = Date.today();
        insert c;
        Test.startTest();
        AQP_CaseTriggerHandler.setStatoImpiantoLibero(new List<Case>{ c });
        Test.stopTest();
    }

    @isTest
    static void sendBSBatchAsynchModeTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withAbitato().withDataRichiesta(System.now()).withTipologia('Rateizzazione').buildAndSave();
        AQP_Blocco_Sblocco__c bloccoSblocco = new AQP_Blocco_Sblocco__c();
        bloccoSblocco.AQP_Tipologia__c = 'Rateizzazione';
        bloccoSblocco.AQP_Tipo_Sosp__c = 'Per Fattura';
        bloccoSblocco.AQP_Tassonomia__c = tassonomia.Id;
        insert bloccoSblocco;
        Fattura__c fatt = new AQP_TestDataFactory.FatturaBuilder(caseLetturazione.Id).withNumeroFattura('1234567890').buildAndSave();

        Map<String, List<AQP_Blocco_Sblocco__c>> bsMap = new Map<String, List<AQP_Blocco_Sblocco__c>>{ 'Letturazione - Servizi Rilevazione - Lettura' => new List<AQP_Blocco_Sblocco__c>{ bloccoSblocco } };
        List<Case> newCasesList = new List<Case>{ caseLetturazione };
        Map<String, List<Fattura__c>> mapFattCase = new Map<String, List<Fattura__c>>{ caseLetturazione.Id => new List<Fattura__c>{ fatt } };

        String chron = '0 0 23 * * ?';
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_bloccoSbloccoFatt', 'https://aqp-sf-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io/api/elencoFascicoli?caseNumber=', '30000', 'GET', '6e23fca2c27a4415a78271d466094c06', 'E4e2B321A0FC4e65a1B033c9010901Be').buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseBloccoFatturazione());
        AQP_CaseTriggerHandler.sendBSBatchAsynchMode(JSON.serialize(caseLetturazione), JSON.serialize(bsMap.get('Letturazione - Servizi Rilevazione - Lettura')), JSON.serialize(mapFattCase));
        Test.stopTest();
    }

    @isTest
    static void prepopolaUlterioriDettagliSPTestContatore() {
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaInnovazione();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('XX12312312XX').buildAndSave();
        vlocity_cmt__ServicePoint__c s = AQP_TestSetupClass.creaServicePoint();
        s.AQP_Codice_Catastale_Ubicazione__c = 'CAIVANO';
        update s;
        AQP_Comune_Catastale__c comuneCat = new AQP_Comune_Catastale__c();
        comuneCat.Name = 'CAIVANO';
        comuneCat.AQP_CODICE_COMUNE__c = s.AQP_Comune_Catastale__c;
        insert comuneCat;
        Case c = AQP_TestSetupClass.buildCaseConTassonomia(tax);
        c.AQP_Service_Point__c = s.Id;
        c.AQP_BillingAccount__c = acc.Id;
        c.AQP_Data_richiesta__c = Date.today();
        c.AQP_Processo__c = 'InnovazionePreventivo';
        insert c;
        vlocity_cmt__InventoryItem__c invItem = new vlocity_cmt__InventoryItem__c();
        invItem.RecordTypeId = AQP_Constants.CONTATORE_RT;
        invItem.vlocity_cmt__Status__c = AQP_Constants.CONTATORE_STATO_ATTIVO;
        invItem.vlocity_cmt__ServicePointId__c = s.Id;
        invItem.vlocity_cmt__SerialNumber__c = '1234567890';
        invItem.vlocity_cmt__PremiseId__c = s.vlocity_cmt__PremisesId__c;
        insert invItem;
        new AQP_TestDataFactory.RepartiBuilder().buildAndSave();
        AQP_Ulteriori_Dettagli__c ultdett = [SELECT Id FROM AQP_Ulteriori_Dettagli__c LIMIT 1];
        Test.startTest();
        AQP_CaseTriggerHandler.prepopolaUlterioriDettagliSP(c, ultdett);
        Test.stopTest();
    }

    @isTest
    static void prepopolaUlterioriDettagliSPTestPozzettoFogna() {
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaInnovazione();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('XX12312312XX').buildAndSave();
        vlocity_cmt__ServicePoint__c s = AQP_TestSetupClass.creaServicePoint();
        s.AQP_Codice_Catastale_Ubicazione__c = 'CAIVANO';
        update s;
        AQP_Comune_Catastale__c comuneCat = new AQP_Comune_Catastale__c();
        comuneCat.Name = 'CAIVANO';
        comuneCat.AQP_CODICE_COMUNE__c = s.AQP_Comune_Catastale__c;
        insert comuneCat;
        Case c = AQP_TestSetupClass.buildCaseConTassonomia(tax);
        c.AQP_Service_Point__c = s.Id;
        c.AQP_BillingAccount__c = acc.Id;
        c.AQP_Data_richiesta__c = Date.today();
        c.AQP_Processo__c = 'InnovazionePreventivo';
        insert c;
        vlocity_cmt__InventoryItem__c invItem = new vlocity_cmt__InventoryItem__c();
        invItem.RecordTypeId = Schema.SObjectType.vlocity_cmt__InventoryItem__c.getRecordTypeInfosByDeveloperName().get('AQP_Pozzetto_Fogna').getRecordTypeId();
        invItem.vlocity_cmt__Status__c = AQP_Constants.CONTATORE_STATO_ATTIVO;
        invItem.vlocity_cmt__ServicePointId__c = s.Id;
        invItem.vlocity_cmt__SerialNumber__c = '1234567890';
        invItem.vlocity_cmt__PremiseId__c = s.vlocity_cmt__PremisesId__c;
        insert invItem;
        new AQP_TestDataFactory.RepartiBuilder().buildAndSave();
        AQP_Ulteriori_Dettagli__c ultdett = [SELECT Id FROM AQP_Ulteriori_Dettagli__c LIMIT 1];
        Test.startTest();
        AQP_CaseTriggerHandler.prepopolaUlterioriDettagliSP(c, ultdett);
        Test.stopTest();
    }

    @isTest
    static void popolaUlterioriDettagliContractWithContractTest() {
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaInnovazione();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('XX12312312XX').buildAndSave();
        Contract contr = new AQP_TestDataFactory.ContractBuilder(acc.Id).withNumeroContratto('123').buildAndSave();
        vlocity_cmt__ServicePoint__c s = AQP_TestSetupClass.creaServicePoint();
        Case c = AQP_TestSetupClass.buildCaseConTassonomia(tax);
        c.AQP_Service_Point__c = s.Id;
        c.AQP_BillingAccount__c = acc.Id;
        c.AQP_Data_richiesta__c = Date.today();
        c.AQP_Processo__c = 'InnovazionePreventivo';
        c.AQP_Contract__c = contr.Id;
        insert c;
        vlocity_cmt__InventoryItem__c invItem = new vlocity_cmt__InventoryItem__c();
        invItem.RecordTypeId = Schema.SObjectType.vlocity_cmt__InventoryItem__c.getRecordTypeInfosByDeveloperName().get('AQP_Pozzetto_Fogna').getRecordTypeId();
        invItem.vlocity_cmt__Status__c = AQP_Constants.CONTATORE_STATO_ATTIVO;
        invItem.vlocity_cmt__ServicePointId__c = s.Id;
        invItem.vlocity_cmt__SerialNumber__c = '1234567890';
        insert invItem;
        AQP_Ulteriori_Dettagli__c ultdett = [SELECT Id FROM AQP_Ulteriori_Dettagli__c LIMIT 1];
        Test.startTest();
        AQP_CaseTriggerHandler.popolaUlterioriDettagliContract(c, ultdett);
        AQP_CaseTriggerHandler.resetDefaultParUlterioriDettagliVoltura(c, ultdett);
        AQP_CaseTriggerHandler.prepopolaDefaultParUlterioriDettagliVoltura(c, ultdett);
        Test.stopTest();
    }

    @isTest
    static void popolaUlterioriDettagliContractWithContrattoOriginarioTest() {
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaInnovazione();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('XX12312312XX').buildAndSave();
        Contract contr = new AQP_TestDataFactory.ContractBuilder(acc.Id).withNumeroContratto('123').buildAndSave();
        vlocity_cmt__ServicePoint__c s = AQP_TestSetupClass.creaServicePoint();
        Case c = AQP_TestSetupClass.buildCaseConTassonomia(tax);
        c.AQP_Service_Point__c = s.Id;
        c.AQP_BillingAccount__c = acc.Id;
        c.AQP_Data_richiesta__c = Date.today();
        c.AQP_Processo__c = 'InnovazionePreventivo';
        c.AQP_ContrattoOriginario__c = contr.Id;
        insert c;
        vlocity_cmt__InventoryItem__c invItem = new vlocity_cmt__InventoryItem__c();
        invItem.RecordTypeId = Schema.SObjectType.vlocity_cmt__InventoryItem__c.getRecordTypeInfosByDeveloperName().get('AQP_Pozzetto_Fogna').getRecordTypeId();
        invItem.vlocity_cmt__Status__c = AQP_Constants.CONTATORE_STATO_ATTIVO;
        invItem.vlocity_cmt__ServicePointId__c = s.Id;
        invItem.vlocity_cmt__SerialNumber__c = '1234567890';
        insert invItem;
        AQP_Ulteriori_Dettagli__c ultdett = [SELECT Id FROM AQP_Ulteriori_Dettagli__c LIMIT 1];
        Test.startTest();
        AQP_CaseTriggerHandler.popolaUlterioriDettagliContract(c, ultdett);
        Test.stopTest();
    }

    @isTest
    static void cambioTassonomiaUlterioriDettagliTest() {
        AQP_Tassonomia__c taxNuovoAllaccio = AQP_TestSetupClass.createTassonomiaNuovoAllaccio();
        Case caseNuovoAllaccio = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(taxNuovoAllaccio.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), taxNuovoAllaccio.Id).withMacroCategoria('Contrattualistica').withCategoria('Nuova Somministrazione').withSottoCategoria('Nuovo Allaccio').withProcesso('NuovoAllaccio').buildAndSave();
        AQP_Comune_Catastale__c cc = new AQP_Comune_Catastale__c(Name = 'COPERTINO');
        insert cc;
        AQP_Completamento_Dati__c complDatiInstance = new AQP_Completamento_Dati__c();
        complDatiInstance.AQP_Case__c = caseNuovoAllaccio.Id;
        complDatiInstance.AQP_Stato__c = AQP_Constants.COMPLETAMENTODATI_STATO_APERTO;
        complDatiInstance.AQP_Numero_Concessione__c = '3';
        complDatiInstance.AQP_Data_concessione__c = Date.today();
        complDatiInstance.AQP_Comune_concessione__c = cc.Id;
        complDatiInstance.AQP_Promo__c = 'N';
        complDatiInstance.AQP_Dati_Sensibili__c = 'N';
        complDatiInstance.AQP_Contratto_firmato__c = false;
        complDatiInstance.AQP_Modalit_Pagamento__c = 'U';
        insert complDatiInstance;
        AQP_Appuntamento__c app = AQP_TestSetupClass.creaAppuntamento(caseNuovoAllaccio.Id, 'ATTIVITA CONCLUSA');
        app.AQP_Id_Appuntamento__c = '12412';
        app.AQP_STATO_APPUNTAMENTO__c = 'ATTIVITA CONCLUSA';
        insert app;
        AQP_Ubicazione_Impianto__c ubImp = new AQP_Ubicazione_Impianto__c();
        ubImp.AQP_Appuntamento__c = app.Id;
        ubImp.AQP_Fogna_Consortile_Ubicazione__c = 'S';
        ubImp.AQP_Ulteriori_Dettagli__c = [SELECT Id FROM AQP_Ulteriori_Dettagli__c LIMIT 1].Id;
        insert ubImp;
        Test.startTest();
        AQP_CaseTriggerHandler.cambioTassonomiaUlterioriDettagli(caseNuovoAllaccio);
        Test.stopTest();
    }

    @isTest
    static void createUlterioriDettagliTest() {
        AQP_Tassonomia__c taxNuovoAllaccio = AQP_TestSetupClass.createTassonomiaNuovoAllaccio();
        Case caseNuovoAllaccio = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.VOLTURA_RECORDTYPEID, taxNuovoAllaccio.Id).withMacroCategoria('Contrattualistica').withCategoria('Nuova Somministrazione').withSottoCategoria('Nuovo Allaccio').withProcesso('NuovoAllaccio').buildAndSave();
        Case caseNuovoAllaccio2 = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.fornituraOccasionale_RecordTypeId, taxNuovoAllaccio.Id).withMacroCategoria('Contrattualistica').withCategoria('Nuova Somministrazione').withSottoCategoria('Nuovo Allaccio').withProcesso('NuovoAllaccio').buildAndSave();
        Case caseNuovoAllaccio3 = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.SINGOLARIZZAZIONE_RECORDTYPEID, taxNuovoAllaccio.Id).withMacroCategoria('Contrattualistica').withCategoria('Nuova Somministrazione').withSottoCategoria('Nuovo Allaccio').withProcesso('NuovoAllaccio').buildAndSave();
        Test.startTest();
        AQP_CaseTriggerHandler.createUlterioriDettagli(caseNuovoAllaccio,true);
        AQP_CaseTriggerHandler.createUlterioriDettagli(caseNuovoAllaccio2,true);
        AQP_CaseTriggerHandler.createUlterioriDettagli(caseNuovoAllaccio3,false);
        Test.stopTest();
    }

    @isTest
    static void checkContactTest() {
        AQP_Tassonomia__c taxNuovoAllaccio = AQP_TestSetupClass.createTassonomiaNuovoAllaccio();
        Account a = new Account();
        a.Name = 'Test Account';
        a.AQP_Business_Partner__c = 'BP-TEST020202';
        a.RecordTypeId = AQP_Constants.privatoAccountRecordTypeId;
        a.AQP_Codice_Fiscale__c = 'tsttst88r52f965g';
        insert a;
        Contact c = new Contact();
        c.FirstName = 'Test';
        c.LastName = 'Test';
        c.AccountId = a.Id;
        c.AQP_Codice_Fiscale__c = 'tsttst88r52f965g';
        c.Email = 'p@yopmail.com';
        c.MobilePhone = '3333506320';
        insert c;
        Case caseNuovoAllaccio = new AQP_TestDataFactory.CaseBuilder(a.Id, AQP_Constants.VOLTURA_RECORDTYPEID, taxNuovoAllaccio.Id).withMacroCategoria('Contrattualistica').withCategoria('Nuova Somministrazione').withSottoCategoria('Nuovo Allaccio').withProcesso('NuovoAllaccio').build();
        caseNuovoAllaccio.ContactId = c.Id;
        insert caseNuovoAllaccio;
        Test.startTest();
        AQP_CaseTriggerHandler.checkContact(new List<Case>{ caseNuovoAllaccio });
        c.MobilePhone = null;
        c.Phone = '3333506320';
        update c;
        AQP_CaseTriggerHandler.checkContact(new List<Case>{ caseNuovoAllaccio });
        Test.stopTest();
    }

    @isTest
    static void checkUnlockBapiBSRecordtest() {
        AQP_Tassonomia__c taxNuovoAllaccio = AQP_TestSetupClass.createTassonomiaNuovoAllaccio();
        Account a = new Account();
        a.Name = 'Test Account';
        a.AQP_Business_Partner__c = 'BP-TEST020202';
        a.RecordTypeId = AQP_Constants.privatoAccountRecordTypeId;
        a.AQP_Codice_Fiscale__c = 'tsttst88r52f965g';
        insert a;
        Case caseNuovoAllaccio = new AQP_TestDataFactory.CaseBuilder(a.Id, AQP_Constants.VOLTURA_RECORDTYPEID, taxNuovoAllaccio.Id).withMacroCategoria('Contrattualistica').withCategoria('Nuova Somministrazione').withSottoCategoria('Nuovo Allaccio').withProcesso('NuovoAllaccio').withStatus(AQP_Constants.CASE_STATO_CHIUSO).buildAndSave();
        Case caseNuovoAllaccioOld = caseNuovoAllaccio.clone(true, true, true, true);
        caseNuovoAllaccioOld.Status = AQP_Constants.CASE_STATO_CREATO;
        AQP_Blocco_Sblocco__c bloccoSblocco = new AQP_Blocco_Sblocco__c();
        bloccoSblocco.AQP_Tipologia__c = 'Rateizzazione';
        bloccoSblocco.AQP_Tipo_Sosp__c = 'Per Fattura';
        bloccoSblocco.AQP_Tassonomia__c = taxNuovoAllaccio.Id;
        bloccoSblocco.RecordTypeId = Schema.SObjectType.AQP_Blocco_Sblocco__c.getRecordTypeInfosByDeveloperName().get('AQP_Sblocco_RT').getRecordTypeId();
        insert bloccoSblocco;
        Fattura__c fatt = new AQP_TestDataFactory.FatturaBuilder(caseNuovoAllaccio.Id).withNumeroFattura('1234567890').buildAndSave();
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_bloccoSbloccoFatt', 'https://aqp-sf-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io/api/elencoFascicoli?caseNumber=', '30000', 'GET', '6e23fca2c27a4415a78271d466094c06', 'E4e2B321A0FC4e65a1B033c9010901Be').buildAndSave();

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseBloccoFatturazione());
        AQP_CaseTriggerHandler.checkUnlockBapiBSRecord(new List<Case>{ caseNuovoAllaccio }, new List<Case>{ caseNuovoAllaccioOld });
        Test.stopTest();
    }
}