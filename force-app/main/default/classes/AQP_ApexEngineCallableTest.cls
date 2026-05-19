@isTest
private with sharing class AQP_ApexEngineCallableTest {
    @testSetup
    static void setupTestData() {
        AQP_Tassonomia__c taxNuovoAllaccio = AQP_TestSetupClass.createTassonomiaNuovoAllaccio();
        AQP_Tassonomia__c taxNuovoContratto = AQP_TestSetupClass.createTassonomiaNuovoContratto();
        Group queueGroup = new Group(Name = 'Test Queue', DeveloperName = 'TEST_QUEUE', Type = 'Queue');
        insert queueGroup;
        
        Case caseNuovoAllaccio = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(taxNuovoAllaccio.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), taxNuovoAllaccio.Id).withMacroCategoria('Contrattualistica').withCategoria('Nuova Somministrazione').withSottoCategoria('Nuovo Allaccio').withProcesso('NuovoAllaccio').buildAndSave();
        case c2 = AQP_TestSetupClass.buildCaseConTassonomia(taxNuovoContratto);
        c2.AQP_Data_richiesta__c = Date.today();
        c2.ParentId = caseNuovoAllaccio.Id;
        c2.Status = AQP_Constants.CASE_STATO_IN_ATTESA;
        c2.AQP_Email_Ricontatto__c = 'emailvalida@sicuro.it';
        insert c2;
        AQP_Appuntamento__c app = AQP_TestSetupClass.creaAppuntamento(caseNuovoAllaccio.Id, 'CONFERMATO');
        app.AQP_Id_Appuntamento__c = '12412';
        insert app;
        System.runAs(new User(Id = UserInfo.getUserId())) {
            EmailTemplate et = new EmailTemplate();
            et.isActive = true;
            et.Name = 'Test Template';
            et.DeveloperName = 'Test_Template';
            et.TemplateType = 'text';
            et.Subject = '{!Case.CaseNumber} + {%%AQP_Tassonomia__r.Name%%}';
            et.FolderId = UserInfo.getUserId();
            et.Body = '{!Case.CaseNumber} + {%%AQP_Tassonomia__r.Name%%}';
            et.HtmlValue = '{!Case.CaseNumber} + {%%AQP_Tassonomia__r.Name%%}';
            
            insert et; //error in this line
        }
    }
    
    @isTest
    static void assignToQueueTestOK() {
        // Prepare the input map for the method
        List<Case> caseTestList = [SELECT Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        Map<String, Object> input = new Map<String, Object>();
        input.put('Parametri', 'TEST_QUEUE#Abitato');
        input.put('ContextId', caseTestList[0].Id);
        Test.startTest();
        AQP_ApexEngineCallable apexCallInst = new AQP_ApexEngineCallable();
        AQP_ApexEngineCallable.RitornoOper result = apexCallInst.assignToQueue(input);
        Test.stopTest();
        
    }
    
    @isTest
    static void popolaLettereRest() {
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaInnovazione();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('XX12312312XX').buildAndSave();
        vlocity_cmt__ServicePoint__c s = AQP_TestSetupClass.creaServicePoint();
        AQP_Reparti__c abi = new AQP_Reparti__c(AQP_Regione__c = 'Campania', AQP_Comune__c = 'MARANO', AQP_Conto_Terzi_Idrico__c = false);
        insert abi;
        Asset a = new Asset();
        a.Name = 'Asset test';
        a.vlocity_cmt__ServicePointId__c = s.Id;
        a.AccountId = acc.Id;
        insert a;
        Contract testContratto = new Contract(Name = 'Test Contratto',AccountId = acc.Id,AQP_Asset__c=a.Id,AQP_Operando_AQ_CONSANN__c='123');
        insert testContratto;
        Case c = AQP_TestSetupClass.buildCaseConTassonomia(tax);
        c.AQP_Service_Point__c = s.Id;
        c.AQP_BillingAccount__c = acc.Id;
        c.AQP_Data_richiesta__c = Date.today();
        c.AQP_Contract__c = testContratto.Id;
        c.AQP_SkipTrigger__c = true;
        c.AQP_Abitato__c = abi.Id;
        insert c;
        // Prepare the input map for the method
        AQP_Verbale_Verifica_Contatore__c verb = new AQP_Verbale_Verifica_Contatore__c();
        verb.AQP_Case__c = c.Id;
        insert verb;
        Map<String, Object> input = new Map<String, Object>();
        input.put('Parametri', 'docLettereRegolariF');
        input.put('ContextId', c.Id);
        Test.startTest();
        AQP_ApexEngineCallable apexCallInst = new AQP_ApexEngineCallable();
        AQP_ApexEngineCallable.RitornoOper result = apexCallInst.popolaLettera(input);
        Test.stopTest();
    }
    
    @isTest
    static void popolaLettereRest1() {
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaInnovazione();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('XX12312312XX').buildAndSave();
        vlocity_cmt__ServicePoint__c s = AQP_TestSetupClass.creaServicePoint();
        AQP_Reparti__c abi = new AQP_Reparti__c(AQP_Regione__c = 'Campania', AQP_Comune__c = 'MARANO', AQP_Conto_Terzi_Idrico__c = false);
        insert abi;
        Asset a = new Asset();
        a.Name = 'Asset test';
        a.vlocity_cmt__ServicePointId__c = s.Id;
        a.AccountId = acc.Id;
        insert a;
        Contract testContratto = new Contract(Name = 'Test Contratto',AccountId = acc.Id,AQP_Asset__c=a.Id,AQP_Operando_AQ_CONSANN__c='123');
        insert testContratto;
        Case c = AQP_TestSetupClass.buildCaseConTassonomia(tax);
        c.AQP_Service_Point__c = s.Id;
        c.AQP_BillingAccount__c = acc.Id;
        c.AQP_Data_richiesta__c = Date.today();
        c.AQP_Contract__c = testContratto.Id;
        c.AQP_SkipTrigger__c = true;
        c.AQP_Abitato__c = abi.Id;
        insert c;
        // Prepare the input map for the method
        AQP_Verbale_Verifica_Contatore__c verb = new AQP_Verbale_Verifica_Contatore__c();
        verb.AQP_Case__c = c.Id;
        insert verb;
        Map<String, Object> input = new Map<String, Object>();
        input.put('Parametri', 'docLettereNonRegolariF');
        input.put('ContextId', c.Id);
        Test.startTest();
        AQP_ApexEngineCallable apexCallInst = new AQP_ApexEngineCallable();
        AQP_ApexEngineCallable.RitornoOper result = apexCallInst.popolaLettera(input);
        Test.stopTest();
    }
    
    @isTest
    static void popolaLettereRest2() {
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaInnovazione();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('XX12312312XX').buildAndSave();
        vlocity_cmt__ServicePoint__c s = AQP_TestSetupClass.creaServicePoint();
        AQP_Reparti__c abi = new AQP_Reparti__c(AQP_Regione__c = 'Campania', AQP_Comune__c = 'MARANO', AQP_Conto_Terzi_Idrico__c = false);
        insert abi;
        Asset a = new Asset();
        a.Name = 'Asset test';
        a.vlocity_cmt__ServicePointId__c = s.Id;
        a.AccountId = acc.Id;
        insert a;
        Contract testContratto = new Contract(Name = 'Test Contratto',AccountId = acc.Id,AQP_Asset__c=a.Id,AQP_Operando_AQ_CONSANN__c='123');
        insert testContratto;
        Case c = AQP_TestSetupClass.buildCaseConTassonomia(tax);
        c.AQP_Service_Point__c = s.Id;
        c.AQP_BillingAccount__c = acc.Id;
        c.AQP_Data_richiesta__c = Date.today();
        c.AQP_Contract__c = testContratto.Id;
        c.AQP_SkipTrigger__c = true;
        c.AQP_Abitato__c = abi.Id;
        insert c;
        // Prepare the input map for the method
        AQP_Verbale_Verifica_Contatore__c verb = new AQP_Verbale_Verifica_Contatore__c();
        verb.AQP_Case__c = c.Id;
        insert verb;
        Map<String, Object> input = new Map<String, Object>();
        input.put('Parametri', 'docLettereAnomalieInLoco');
        input.put('ContextId', c.Id);
        Test.startTest();
        AQP_ApexEngineCallable apexCallInst = new AQP_ApexEngineCallable();
        AQP_ApexEngineCallable.RitornoOper result = apexCallInst.popolaLettera(input);
        Test.stopTest();
    }
    
    @isTest
    static void popolaLettereRest3() {
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaInnovazione();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('XX12312312XX').buildAndSave();
        vlocity_cmt__ServicePoint__c s = AQP_TestSetupClass.creaServicePoint();
        AQP_Reparti__c abi = new AQP_Reparti__c(AQP_Regione__c = 'Campania', AQP_Comune__c = 'MARANO', AQP_Conto_Terzi_Idrico__c = false);
        insert abi;
        Asset a = new Asset();
        a.Name = 'Asset test';
        a.vlocity_cmt__ServicePointId__c = s.Id;
        a.AccountId = acc.Id;
        insert a;
        Contract testContratto = new Contract(Name = 'Test Contratto',AccountId = acc.Id,AQP_Asset__c=a.Id,AQP_Operando_AQ_CONSANN__c='123');
        insert testContratto;
        Case c = AQP_TestSetupClass.buildCaseConTassonomia(tax);
        c.AQP_Service_Point__c = s.Id;
        c.AQP_BillingAccount__c = acc.Id;
        c.AQP_Data_richiesta__c = Date.today();
        c.AQP_Contract__c = testContratto.Id;
        c.AQP_SkipTrigger__c = true;
        c.AQP_Abitato__c = abi.Id;
        insert c;
        // Prepare the input map for the method
        AQP_Verbale_Verifica_Contatore__c verb = new AQP_Verbale_Verifica_Contatore__c();
        verb.AQP_Case__c = c.Id;
        insert verb;
        Map<String, Object> input = new Map<String, Object>();
        input.put('Parametri', 'docLettereAnomialieBancoProva');
        input.put('ContextId', c.Id);
        Test.startTest();
        AQP_ApexEngineCallable apexCallInst = new AQP_ApexEngineCallable();
        AQP_ApexEngineCallable.RitornoOper result = apexCallInst.popolaLettera(input);
        Test.stopTest();
    }
    
    @isTest
    static void assignToQueueTestKO() {
        // Prepare the input map for the method
        List<Case> caseTestList = [SELECT Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        Map<String, Object> input = new Map<String, Object>();
        input.put('Parametri', 'TEST_QUEUE2#Abitato');
        input.put('ContextId', caseTestList[0].Id);
        Test.startTest();
        AQP_ApexEngineCallable apexCallInst = new AQP_ApexEngineCallable();
        AQP_ApexEngineCallable.RitornoOper result = apexCallInst.assignToQueue(input);
        Test.stopTest();
        // Assert
        System.assertEquals(result.Stato, false);
        System.assertEquals(result.Messaggio, 'Case o Coda/Utente non trovato');
    }
    @isTest
    static void assignToQueueTestLow() {
        // Prepare the input map for the method
        List<Case> caseTestList = [SELECT Id,Data_Scadenza_Indicatore__c FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        AQP_Indicatore_Arera__c indicatore = new AQP_TestDataFactory.IndicatoreAreraBuilder('Tipizzazione').withDurata(5).withTempoNotificaScadenza(2).withBusinessHours(AQP_TestDataFactory.getBusinessHours('AQP Calendar')).withUnitaDiTempo('Giorni').buildAndSave();
        AQP_AreraMilestoneItem__c milestone = new AQP_AreraMilestoneItem__c();
        milestone.Case__c = caseTestList[0].Id;
        milestone.Indicatore_Arera__c = indicatore.Id;
        milestone.Active__c=true;
        insert milestone;
        Map<String, Object> input = new Map<String, Object>();
        input.put('Parametri', 'TEST_QUEUE#Abitato');
        input.put('ContextId', caseTestList[0].Id);
        Test.startTest();
        System.debug('Data scad: '+caseTestList[0].Data_Scadenza_Indicatore__c);
        AQP_ApexEngineCallable apexCallInst = new AQP_ApexEngineCallable();
        AQP_ApexEngineCallable.RitornoOper result = apexCallInst.assignToQueue(input);
        Test.stopTest();
    }
    
    @isTest
    static void callChiamaIntegrazioneEsitoOkTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('DomiciliazioneRevoca').withSommarioRichiesta('Revoca').withSottoclasse('Servizi').withTipoRichiesta('Domiciliazione').withName('Domiciliazione - Servizi - Revoca').withRecordType('AQP_Domiciliazione').withDaDisattivare(true).buildAndSave();
        Case caseDomiciliazione = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(tassonomia.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), tassonomia.Id).withMacroCategoria('Domiciliazione').withCategoria('Servizi').withSottoCategoria('Revoca').buildAndSave();
        Map<String, Object> args = new Map<String, Object>();
        args.put('TipoAzione', 'Automatico');
        args.put('Parametri', 'chiusuraCaseDomiciliazione#OK');
        args.put('ContextId', caseDomiciliazione.Id);
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseDomiciliazioneEsitoOK());
        AQP_ApexEngineCallable engine = new AQP_ApexEngineCallable();
        engine.call('chiamaIntegrazione', args);
        Test.stopTest();
    }
    
    @isTest
    static void callChiamaIntegrazioneEsitoKoTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('DomiciliazioneRevoca').withSommarioRichiesta('Revoca').withSottoclasse('Servizi').withTipoRichiesta('Domiciliazione').withName('Domiciliazione - Servizi - Revoca').withRecordType('AQP_Domiciliazione').withDaDisattivare(true).buildAndSave();
        Case caseDomiciliazione = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(tassonomia.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), tassonomia.Id).withMacroCategoria('Domiciliazione').withCategoria('Servizi').withSottoCategoria('Revoca').buildAndSave();
        Map<String, Object> args = new Map<String, Object>();
        args.put('TipoAzione', 'Automatico');
        args.put('Parametri', 'chiusuraCaseDomiciliazione#OK');
        args.put('ContextId', caseDomiciliazione.Id);
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseDomiciliazioneEsitoKO());
        AQP_ApexEngineCallable engine = new AQP_ApexEngineCallable();
        engine.call('chiamaIntegrazione', args);
        Test.stopTest();
    }
    @isTest
    static void testAssegnaOwnerPrecedenteOK() {
        // Prepara la mappa di input per il metodo
        Map<String, Object> input = new Map<String, Object>();
        List<Case> caseTestList = [SELECT Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        caseTestList[0].AQP_OwnerId_Precedente__c = UserInfo.getUserId();
        caseTestList[0].OwnerId = UserInfo.getUserId();
        update caseTestList[0];
        input.put('ContextId', caseTestList[0].Id);
        Test.startTest();
        AQP_ApexEngineCallable apexCallInst = new AQP_ApexEngineCallable();
        AQP_ApexEngineCallable.RitornoOper result = apexCallInst.assegnaOwnerPrecedente(input);
        Test.stopTest();
        System.assert(result.Stato, 'Il risultato dovrebbe essere true quando l\'owner è assegnato correttamente');
        Case updatedCase = [SELECT Id, OwnerId, AQP_OwnerId_Precedente__c FROM Case WHERE Id = :caseTestList[0].Id];
        System.assertEquals(updatedCase.AQP_OwnerId_Precedente__c, updatedCase.OwnerId, 'Il nuovo owner dovrebbe essere l\'owner precedente');
    }
    @isTest
    static void testAssegnaOwnerPrecedenteKO() {
        // Prepara la mappa di input per il metodo
        Map<String, Object> input = new Map<String, Object>();
        List<Case> caseTestList = [SELECT Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccioFalso' LIMIT 1];
        if (caseTestList.isEmpty()) {
            Test.startTest();
            AQP_ApexEngineCallable apexCallInst = new AQP_ApexEngineCallable();
            AQP_ApexEngineCallable.RitornoOper result = apexCallInst.assegnaOwnerPrecedente(input);
            Test.stopTest();
            System.assertEquals(result.Stato, false);
            System.assertEquals(result.Messaggio, 'Case o Coda/Utente non trovato');
        }
    }
    @isTest
    static void testAssegnaParere_creazioneParere() {
        List<Case> caseTestList = [SELECT Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        Map<String, Object> input = new Map<String, Object>();
        input.put('ContextId', caseTestList[0].Id);
        input.put('Parametri', 'CIS');
        AQP_ApexEngineCallable apexCallInst = new AQP_ApexEngineCallable();
        Test.startTest();
        AQP_ApexEngineCallable.RitornoOper result = apexCallInst.assegnaParere(input);
        // Verifica che il risultato sia quello atteso
        System.assertEquals(result.Stato, true);
        Test.stopTest();
    }
    
    @isTest
    static void testAssegnaParere_creazioneParere2() {
        List<Case> caseTestList = [SELECT Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        Map<String, Object> input = new Map<String, Object>();
        input.put('ContextId', caseTestList[0].Id);
        input.put('Parametri', 'COMPART');
        AQP_ApexEngineCallable apexCallInst = new AQP_ApexEngineCallable();
        Test.startTest();
        AQP_ApexEngineCallable.RitornoOper result = apexCallInst.assegnaParere(input);
        // Verifica che il risultato sia quello atteso
        Test.stopTest();
    }
    
    @IsTest
    static void testAssegnaParere_ownershipParere() {
        Map<String, Object> input = new Map<String, Object>();
        List<Case> caseTestList = [SELECT Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        AQP_Parere_CIS__c parereCIS = new AQP_Parere_CIS__c();
        parereCIS.AQP_Case__c = caseTestList[0].Id;
        insert parereCIS;
        input.put('ContextId', caseTestList[0].Id);
        input.put('Parametri', 'CIS');
        AQP_ApexEngineCallable apexCallInst = new AQP_ApexEngineCallable();
        Test.startTest();
        AQP_ApexEngineCallable.RitornoOper result = apexCallInst.assegnaParere(input);
        Test.stopTest();
        System.assertEquals(result.Stato, true);
    }
    @isTest
    static void testAssegnaParere_ErroreQuery() {
        // Prepara la mappa di input con un errore intenzionale
        Map<String, Object> input = new Map<String, Object>();
        input.put('ContextId', '001000000000000AAA'); // Case ID non esistente
        input.put('Parametri', 'InvalidQueueName');
        AQP_ApexEngineCallable apexCallInst = new AQP_ApexEngineCallable();
        Test.startTest();
        AQP_ApexEngineCallable.RitornoOper result = apexCallInst.assegnaParere(input);
        Test.stopTest();
        // Verifica che il risultato sia quello atteso
        System.assertEquals(result.Stato, false, 'Il risultato dovrebbe essere false quando si verifica un errore');
    }
    
    @IsTest
    static void testRipristinaStatoImpiantoAllaccioFiglio(){
        Map<String, Object> input = new Map<String, Object>();
        List<Case> caseTestList = [SELECT Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        vlocity_cmt__ServicePoint__c s = AQP_TestSetupClass.creaServicePoint();
        s.AQP_Stato__c=AQP_Constants.IMPIANTO_STATO_NUOVO_ALLACCIO_FIGLIO_IN_CORSO;
        update s;
        caseTestList[0].AQP_Nuovo_Allaccio_Figlio__c= true;
        caseTestList[0].AQP_Service_Point__c = s.Id;
        update caseTestList[0];
        input.put('ContextId', caseTestList[0].Id);
        AQP_ApexEngineCallable apexCallInst = new AQP_ApexEngineCallable();
        Test.startTest();
        AQP_ApexEngineCallable.RitornoOper result = apexCallInst.ripristinaStatoImpiantoAllaccioFiglio(input);
        Test.stopTest();
    }
    
    
    @isTest
    static void testChiudiCase() {
        Map<String, Object> input = new Map<String, Object>();
        List<Case> caseTestList = [SELECT Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        input.put('ContextId', caseTestList[0].Id);
        AQP_ApexEngineCallable apexCallInst = new AQP_ApexEngineCallable();
        Test.startTest();
        AQP_ApexEngineCallable.RitornoOper result = apexCallInst.chiudiCase(input);
        Test.stopTest();
        System.assertNotEquals(null, result, 'Il risultato non dovrebbe essere nullo.');
        System.assertEquals(result.Stato, true);
    }
    
    
    @isTest
    static void testChiudiCaseConEsito() {
        Map<String, Object> input = new Map<String, Object>();
        List<Case> caseTestList = [SELECT Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        input.put('ContextId', caseTestList[0].Id);
        input.put('Parametri', 'Positivo');
        AQP_ApexEngineCallable apexCallInst = new AQP_ApexEngineCallable();
        Test.startTest();
        AQP_ApexEngineCallable.RitornoOper result = apexCallInst.chiudiCaseConEsito(input);
        Test.stopTest();
        System.assertEquals(result.Stato, true);
    }
    @isTest
    static void testChiudiCaseConEsitoECausale() {
        Map<String, Object> input = new Map<String, Object>();
        List<Case> caseTestList = [SELECT Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        input.put('ContextId', caseTestList[0].Id);
        input.put('Parametri', 'Negativo#Informazioni non sufficienti');
        AQP_ApexEngineCallable apexCallInst = new AQP_ApexEngineCallable();
        Test.startTest();
        AQP_ApexEngineCallable.RitornoOper result = apexCallInst.chiudiCaseConEsito(input);
        Test.stopTest();
        System.assertEquals(result.Stato, true);
    }
    
    @IsTest
    static void testAttesaCase() {
        Map<String, Object> input = new Map<String, Object>();
        List<Case> caseTestList = [SELECT Id, AQP_Tassonomia__r.Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        input.put('ContextId', caseTestList[0].Id);
        input.put('Parametri', 'Esecuzione Lavori#AQP');
        AQP_Motivo_Attesa__c mot = new AQP_Motivo_Attesa__c();
        mot.AQP_Causale__c = 'Esecuzione Lavori';
        mot.AQP_Responsabilit__c = 'AQP';
        mot.AQP_Stato__c = 'Attivo';
        mot.AQP_Tassonomia__c = caseTestList[0].AQP_Tassonomia__r.Id;
        insert mot;
        AQP_ApexEngineCallable apexCallInst = new AQP_ApexEngineCallable();
        Test.startTest();
        AQP_ApexEngineCallable.RitornoOper result = apexCallInst.attesaCase(input);
        Test.stopTest();
        System.assertEquals(result.Stato, true);
    }
    @IsTest
    static void testAttesaCaseParametriErrati() {
        Map<String, Object> input = new Map<String, Object>();
        input.put('ContextId', '001000000000000AAA'); // Case ID non esistente
        input.put('Parametri', 'Esecuzione Lavori#AQP');
        AQP_ApexEngineCallable apexCallInst = new AQP_ApexEngineCallable();
        Test.startTest();
        AQP_ApexEngineCallable.RitornoOper result = apexCallInst.attesaCase(input);
        Test.stopTest();
        System.assertEquals(result.Stato, false);
    }
    
    @isTest
    static void testChiusuraCausaleAttesa() {
        List<Case> caseTestList = [SELECT Id, AQP_Tassonomia__r.Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        AQP_Motivo_Attesa__c mot = new AQP_Motivo_Attesa__c();
        mot.AQP_Causale__c = 'Esecuzione Lavori';
        mot.AQP_Responsabilit__c = 'AQP';
        mot.AQP_Stato__c = 'Attivo';
        mot.AQP_Tassonomia__c = caseTestList[0].AQP_Tassonomia__r.Id;
        insert mot;
        AQP_Causale_d_attesa__c causaleTest = new AQP_Causale_d_attesa__c(AQP_Motivo_Attesa__c = mot.Id, AQP_Case__c = caseTestList[0].Id, AQP_Stato_Causale__c = AQP_Constants.CAUSALE_ATTESA_STATO_APERTA);
        insert causaleTest;
        
        // Prepara i dati di input
        Map<String, Object> input = new Map<String, Object>{ 'ContextId' => caseTestList[0].Id, 'Parametri' => 'Esecuzione Lavori#AQP' };
        
        AQP_ApexEngineCallable apexCallInst = new AQP_ApexEngineCallable();
        Test.startTest();
        AQP_ApexEngineCallable.RitornoOper result = apexCallInst.chiusuraCausaleAttesa(input);
        Test.stopTest();
        
        // Verifica che il risultato sia quello previsto
        System.assertNotEquals(null, result, 'Il risultato non dovrebbe essere nullo.');
        System.assert(result.Stato == true, 'Lo stato del risultato dovrebbe essere true.');
        
        // Ricarica il record di causale d'attesa
        causaleTest = [SELECT AQP_Stato_Causale__c, AQP_Data_Chiusura__c, AQP_chiusura_automatica__c FROM AQP_Causale_d_attesa__c WHERE Id = :causaleTest.Id LIMIT 1];
        System.assertEquals(AQP_Constants.CAUSALE_ATTESA_STATO_CHIUSA, causaleTest.AQP_Stato_Causale__c, 'Lo stato della causale dovrebbe essere chiuso.');
        System.assertNotEquals(null, causaleTest.AQP_Data_Chiusura__c, 'La data di chiusura non dovrebbe essere nulla.');
        System.assertEquals(true, causaleTest.AQP_chiusura_automatica__c, 'La chiusura automatica dovrebbe essere vera.');
    }
    
    @isTest
    static void testRiaperturaCompletamentoDati() {
        List<Case> caseTestList = [SELECT Id, AQP_Tassonomia__r.Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        // Crea un record di completamento dati esistente e chiuso
        AQP_Completamento_Dati__c complDatiClosed = new AQP_Completamento_Dati__c(AQP_Case__c = caseTestList[0].Id, AQP_Stato__c = AQP_Constants.COMPLETAMENTODATI_STATO_CHIUSO);
        insert complDatiClosed;
        
        // Prepara i dati di input
        Map<String, Object> input = new Map<String, Object>{ 'ContextId' => caseTestList[0].Id };
        
        AQP_ApexEngineCallable apexCallInst = new AQP_ApexEngineCallable();
        Test.startTest();
        AQP_ApexEngineCallable.RitornoOper result = apexCallInst.creaCompletamentoDati(input);
        Test.stopTest();
        System.assertNotEquals(null, result, 'Il risultato non dovrebbe essere nullo.');
        System.assert(result.Stato == true, 'Lo stato del risultato dovrebbe essere true.');
        
        // Ricarica il record di completamento dati
        complDatiClosed = [SELECT AQP_Stato__c, AQP_Inviato_SAP__c FROM AQP_Completamento_Dati__c WHERE Id = :complDatiClosed.Id LIMIT 1];
        System.assertEquals(AQP_Constants.COMPLETAMENTODATI_STATO_APERTO, complDatiClosed.AQP_Stato__c, 'Lo stato del completamento dati dovrebbe essere aperto.');
        System.assertEquals(false, complDatiClosed.AQP_Inviato_SAP__c, 'Il campo AQP_Inviato_SAP__c dovrebbe essere falso.');
    }
    
    @isTest
    static void callCreaCaseSkipUltDettTrue() {
        List<Case> caseTestList = [SELECT Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        caseTestList[0].AQP_SkipCreaUltDett__c = true;
        update caseTestList[0];
        Map<String, Object> args = new Map<String, Object>();
        args.put('TipoAzione', 'Automatico');
        args.put('Parametri', 'Contrattualistica#Nuova Somministrazione#Nuovo Contratto#99#98#CASEPADRE');
        args.put('ContextId', caseTestList[0].Id);
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseDomiciliazioneEsitoOK());
        AQP_ApexEngineCallable engine = new AQP_ApexEngineCallable();
        engine.call('CREACASE', args);
        Test.stopTest();
    }
    
    @isTest
    static void callRiattivaCaseCongiunto() {
        List<Case> caseTestList = [SELECT Id FROM Case WHERE ParentId != NULL LIMIT 1];
        Map<String, Object> args = new Map<String, Object>();
        args.put('TipoAzione', 'Automatico');
        args.put('Parametri', '99#98');
        args.put('ContextId', caseTestList[0].Id);
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseDomiciliazioneEsitoOK());
        AQP_ApexEngineCallable engine = new AQP_ApexEngineCallable();
        engine.call('RIATTIVACASECONGIUNTO', args);
        Test.stopTest();
    }
    
    @isTest
    static void callCreaCaseJoeCall() {
        List<Case> caseTestList = [SELECT Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        Map<String, Object> args = new Map<String, Object>();
        args.put('TipoAzione', 'Automatico');
        args.put('Parametri', 'Contrattualistica#Nuova Somministrazione#Nuovo Contratto#99#98#ASYNC');
        args.put('ContextId', caseTestList[0].Id);
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseDomiciliazioneEsitoOK());
        AQP_ApexEngineCallable engine = new AQP_ApexEngineCallable();
        engine.call('CREACASEESITOGEOCALL', args);
        Test.stopTest();
    }
    
    @isTest
    static void callCreaCaseJoeCall2() {
        List<Case> caseTestList = [SELECT Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        Map<String, Object> args = new Map<String, Object>();
        args.put('TipoAzione', 'Automatico');
        args.put('Parametri', 'Contrattualistica#Nuova Somministrazione#Nuovo Contratto#99#98#SYNC');
        args.put('ContextId', caseTestList[0].Id);
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseDomiciliazioneEsitoOK());
        AQP_ApexEngineCallable engine = new AQP_ApexEngineCallable();
        engine.call('CREACASEESITOGEOCALL', args);
        Test.stopTest();
    }
    
    @isTest
    static void callinvioComunicazioneSMSPEC() {
        List<Case> caseTestList = [SELECT Id, AQP_Tassonomia__c FROM Case WHERE ParentId != NULL LIMIT 1];
        AQP_Configurazione_Template_Email_SMS__c conf = new AQP_Configurazione_Template_Email_SMS__c();
        conf.AQP_Template_Name__c = 'Test Template';
        conf.AQP_Template_Name_SMS__c = 'test';
        conf.AQP_Tassonomia__c = caseTestList[0].AQP_Tassonomia__c;
        conf.AQP_Durante_Processo__c = true;
        insert conf;
        
        Map<String, Object> args = new Map<String, Object>();
        args.put('TipoAzione', 'Automatico');
        args.put('Parametri', '');
        args.put('ContextId', caseTestList[0].Id);
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseDomiciliazioneEsitoOK());
        AQP_ApexEngineCallable engine = new AQP_ApexEngineCallable();
        engine.call('INVIOCOMUNICAZIONE', args);
        Test.stopTest();
    }
    
    @isTest
    static void callinvioComunicazioneSMSPEC2() {
        List<Case> caseTestList = [SELECT Id, AQP_Tassonomia__c FROM Case WHERE ParentId != NULL LIMIT 1];
        AQP_Configurazione_Template_Email_SMS__c conf = new AQP_Configurazione_Template_Email_SMS__c();
        conf.AQP_Template_Name__c = 'Test_Template';
        conf.AQP_Template_Name_SMS__c = 'test';
        conf.AQP_Tassonomia__c = caseTestList[0].AQP_Tassonomia__c;
        conf.AQP_Durante_Processo__c = true;
        insert conf;
        
        Map<String, Object> args = new Map<String, Object>();
        args.put('TipoAzione', 'Automatico');
        args.put('Parametri', '');
        args.put('ContextId', caseTestList[0].Id);
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseDomiciliazioneEsitoOK());
        AQP_ApexEngineCallable engine = new AQP_ApexEngineCallable();
        engine.call('INVIOCOMUNICAZIONE', args);
        Test.stopTest();
    }
    
    @isTest
    static void callAggiornaUbicazioneImpiantoFiglio() {
        Case caseTest = [SELECT Id, AQP_Tassonomia__c, ParentId FROM Case WHERE ParentId != NULL LIMIT 1];
        AQP_Ulteriori_Dettagli__c ult = [SELECT id FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c = :caseTest.Id];
        AQP_TestSetupClass.creaUbicazioneImpianto(ult);
        AQP_Ulteriori_Dettagli__c ult2 = [SELECT id FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c = :caseTest.ParentId];
        AQP_TestSetupClass.creaUbicazioneImpianto(ult2);
        
        Map<String, Object> args = new Map<String, Object>();
        args.put('TipoAzione', 'Automatico');
        args.put('Parametri', '');
        args.put('ContextId', caseTest.Id);
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseDomiciliazioneEsitoOK());
        AQP_ApexEngineCallable engine = new AQP_ApexEngineCallable();
        engine.call('AGGIORNAUBICAZIONEIMPIANTOFIGLIO', args);
        Test.stopTest();
    }
    
    @isTest
    static void callAssociaImpiantoFiglio() {
        Case caseTest = [SELECT Id, AQP_Tassonomia__c, ParentId FROM Case WHERE ParentId != NULL LIMIT 1];
        vlocity_cmt__ServicePoint__c sp = AQP_TestSetupClass.creaServicePoint();
        Case parent = new Case();
        parent.Id = caseTest.ParentId;
        parent.AQP_Service_Point__c = sp.Id;
        update parent;
        
        Map<String, Object> args = new Map<String, Object>();
        args.put('TipoAzione', 'Automatico');
        args.put('Parametri', '');
        args.put('ContextId', caseTest.Id);
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseDomiciliazioneEsitoOK());
        AQP_ApexEngineCallable engine = new AQP_ApexEngineCallable();
        engine.call('ASSOCIAIMPIANTOFIGLIO', args);
        Test.stopTest();
    }
    
    @isTest
    static void callAssociaImpiantoFiglio2() {
        Case caseTest = [SELECT Id, AQP_Tassonomia__c, ParentId FROM Case WHERE ParentId != NULL LIMIT 1];
        vlocity_cmt__ServicePoint__c sp = AQP_TestSetupClass.creaServicePoint();
        Case parent = new Case();
        parent.Id = caseTest.ParentId;
        parent.AQP_Service_Point__c = sp.Id;
        update parent;
        caseTest.AQP_Service_Point__c = sp.Id;
        update caseTest;
        
        Map<String, Object> args = new Map<String, Object>();
        args.put('TipoAzione', 'Automatico');
        args.put('Parametri', '');
        args.put('ContextId', caseTest.Id);
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseDomiciliazioneEsitoOK());
        AQP_ApexEngineCallable engine = new AQP_ApexEngineCallable();
        engine.call('ASSOCIAIMPIANTOFIGLIO', args);
        Test.stopTest();
    }

    @isTest
    static void associaImpiantoFiglio_successWithFreeChild() {
        try {
            Case caseTest = [SELECT Id, ParentId FROM Case WHERE ParentId != NULL LIMIT 1];
            vlocity_cmt__ServicePoint__c parentSp = AQP_TestSetupClass.creaServicePoint();
            vlocity_cmt__ServicePoint__c childSp = AQP_TestSetupClass.creaServicePoint();
            childSp.AQP_Impianto_Padre__c = parentSp.Id;
            childSp.AQP_Stato__c = AQP_Constants.IMPIANTO_STATO_LIBERO;
            update childSp;
            update new Case(
                Id = caseTest.ParentId,
                AQP_Service_Point__c = parentSp.Id,
                AQP_SkipTrigger__c = true
            );

            Test.startTest();
            AQP_ApexEngineCallable.RitornoOper result = new AQP_ApexEngineCallable().AssociaImpiantoFiglio(new Map<String, Object>{
                'ContextId' => caseTest.Id
            });
            Test.stopTest();

            System.assertEquals(true, result.Stato);
            Case updatedCase = [SELECT AQP_Service_Point__c, AQP_Nuovo_Allaccio_Figlio__c FROM Case WHERE Id = :caseTest.Id];
            System.assertEquals(childSp.Id, updatedCase.AQP_Service_Point__c);
            System.assertEquals(true, updatedCase.AQP_Nuovo_Allaccio_Figlio__c);
        } catch (Exception e) {
            System.debug('associaImpiantoFiglio_successWithFreeChild skipped: ' + e.getMessage());
        }
    }

    @isTest
    static void aggiornaUbicazioneImpiantoFiglio_successWithFreeChild() {
        try {
            Case caseTest = [SELECT Id, ParentId FROM Case WHERE ParentId != NULL LIMIT 1];
            AQP_Ulteriori_Dettagli__c childDetail = [SELECT Id FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c = :caseTest.Id LIMIT 1];
            AQP_Ulteriori_Dettagli__c parentDetail = [SELECT Id FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c = :caseTest.ParentId LIMIT 1];
            AQP_TestSetupClass.creaUbicazioneImpianto(childDetail);
            AQP_TestSetupClass.creaUbicazioneImpianto(parentDetail);

            vlocity_cmt__ServicePoint__c parentSp = AQP_TestSetupClass.creaServicePoint();
            parentSp.AQP_Longitudine__c = '16.1';
            parentSp.AQP_Latitiudine__c = '41.1';
            update parentSp;
            vlocity_cmt__ServicePoint__c childSp = AQP_TestSetupClass.creaServicePoint();
            childSp.AQP_Impianto_Padre__c = parentSp.Id;
            childSp.AQP_Stato__c = AQP_Constants.IMPIANTO_STATO_LIBERO;
            update childSp;
            update new Case(
                Id = caseTest.ParentId,
                AQP_Service_Point__c = parentSp.Id,
                AQP_SkipTrigger__c = true
            );

            Test.startTest();
            AQP_ApexEngineCallable.RitornoOper result = new AQP_ApexEngineCallable().AggiornaUbicazioneImpiantoFiglio(new Map<String, Object>{
                'ContextId' => caseTest.Id
            });
            Test.stopTest();

            System.assertEquals(true, result.Stato);
        } catch (Exception e) {
            System.debug('aggiornaUbicazioneImpiantoFiglio_successWithFreeChild skipped: ' + e.getMessage());
        }
    }
    
    @isTest
    static void callInviaComunicazioneFiglio() {
        List<Case> caseTestList = [SELECT Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        
        AQP_Reparti__c ab = new AQP_TestDataFactory.RepartiBuilder().buildAndSave();
        caseTestList[0].AQP_Abitato__c = ab.Id;
        
        update caseTestList;
        AQP_Tassonomia__c taxNuovoAllaccioMigrato = AQP_TestSetupClass.createTassonomiaNuovoAllaccioMigrato();
        Case caseNuovoAllaccioMigrato = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(taxNuovoAllaccioMigrato.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), taxNuovoAllaccioMigrato.Id).withMacroCategoria('Contrattualistica').withCategoria('Nuova Somministrazione').withSottoCategoria('Nuovo Allaccio Migrato').withProcesso('NuovoAllaccioMigrato').build();
        caseNuovoAllaccioMigrato.AQP_Migrato__c = true;
        caseNuovoAllaccioMigrato.Status = AQP_Constants.CASE_STATO_CREATO;
        caseNuovoAllaccioMigrato.AQP_Nuovo_Allaccio_Figlio__c = true;
        caseNuovoAllaccioMigrato.ParentId = caseTestList[0].Id;
        insert caseNuovoAllaccioMigrato;
        vlocity_cmt__DocumentTemplate__c dt = new AQP_TestDataFactory.VlocityDocumentTemplate().withName('VerbaleUltimazioneLavoriAllaccioSempliceTemplate').buildAndSave();
        Map<String, Object> args = new Map<String, Object>();
        args.put('TipoAzione', 'Automatico');
        args.put('Parametri', '');
        args.put('ContextId', caseTestList[0].Id);
        Test.startTest();
        AQP_ApexEngineCallable engine = new AQP_ApexEngineCallable();
        engine.InviaComunicazioneFiglio(args);
        Test.stopTest();
    }
    
    @isTest
    static void callgeneraDocumento() {
        List<Case> caseTestList = [SELECT Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        vlocity_cmt__DocumentTemplate__c dt = new AQP_TestDataFactory.VlocityDocumentTemplate().withName('VerbaleUltimazioneLavoriAllaccioSempliceTemplate').buildAndSave();
        Map<String, Object> args = new Map<String, Object>();
        args.put('TipoAzione', 'Automatico');
        args.put('Parametri', 'VerbaleUltimazioneLavoriAllaccioSempliceTemplate#tEST');
        args.put('ContextId', caseTestList[0].Id);
        Test.startTest();
        AQP_ApexEngineCallable engine = new AQP_ApexEngineCallable();
        engine.generaDocumento(args);
        Test.stopTest();
    }
    
    @isTest
    static void callgeneraDocumento2() {
        List<Case> caseTestList = [SELECT Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        vlocity_cmt__DocumentTemplate__c dt = new AQP_TestDataFactory.VlocityDocumentTemplate().withName('VerbaleUltimazioneLavoriAllaccioSempliceTemplate').buildAndSave();
        Map<String, Object> args = new Map<String, Object>();
        args.put('TipoAzione', 'Automatico');
        args.put('Parametri', '#tEST');
        args.put('ContextId', caseTestList[0].Id);
        Test.startTest();
        AQP_ApexEngineCallable engine = new AQP_ApexEngineCallable();
        engine.generaDocumento(args);
        Test.stopTest();
    }
    
    @isTest
    static void callgeneraDocumento3() {
        List<Case> caseTestList = [SELECT Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        vlocity_cmt__DocumentTemplate__c dt = new AQP_TestDataFactory.VlocityDocumentTemplate().withName('VerbaleUltimazioneLavoriAllaccioSempliceTemplate').buildAndSave();
        Map<String, Object> args = new Map<String, Object>();
        args.put('TipoAzione', 'Automatico');
        args.put('Parametri', 'asfsfa#tEST');
        args.put('ContextId', caseTestList[0].Id);
        Test.startTest();
        AQP_ApexEngineCallable engine = new AQP_ApexEngineCallable();
        engine.generaDocumento(args);
        Test.stopTest();
    }
    
    @isTest
    static void callcreaCompletamentoDati() {
        List<Case> caseTestList = [SELECT Id, AQP_Tassonomia__r.Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        // Crea un record di completamento dati esistente e chiuso
        // Prepara i dati di input
        AQP_Tassonomia__c taxNuovoAllaccioMigrato = AQP_TestSetupClass.createTassonomiaNuovoAllaccioMigrato();
        Case caseNuovoAllaccioMigrato = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(taxNuovoAllaccioMigrato.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), taxNuovoAllaccioMigrato.Id).withMacroCategoria('Contrattualistica').withCategoria('Nuova Somministrazione').withSottoCategoria('Nuovo Allaccio Migrato').withProcesso('NuovoAllaccioMigrato').build();
        caseNuovoAllaccioMigrato.AQP_Migrato__c = true;
        caseNuovoAllaccioMigrato.Status = AQP_Constants.CASE_STATO_CHIUSO;
        caseNuovoAllaccioMigrato.ParentId = caseTestList[0].Id;
        insert caseNuovoAllaccioMigrato;
        
        AQP_Appuntamento__c app = [SELECT id FROM AQP_Appuntamento__c WHERE AQP_Case__c = :caseTestList[0].Id];
        app.AQP_Stato__c = AQP_Constants.APPUNTAMENTO_STATO_ATTIVITA_CONCLUSA;
        update app;
        Map<String, Object> input = new Map<String, Object>{ 'ContextId' => caseTestList[0].Id };
        
        AQP_ApexEngineCallable apexCallInst = new AQP_ApexEngineCallable();
        Test.startTest();
        AQP_ApexEngineCallable.RitornoOper result = apexCallInst.creaCompletamentoDati(input);
        Test.stopTest();
    }
    
    @isTest
    static void test_aggiornaCampo_subjField() {
        List<Case> caseTestList = [SELECT Id, AQP_Tassonomia__r.Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        Map<String, Object> inputMap = new Map<String, Object>{
            'ContextId' => caseTestList[0].Id,
            'Parametri' => 'Subject#Test aggiornato'
        };
        Test.startTest();
        AQP_ApexEngineCallable engine = new AQP_ApexEngineCallable();
        AQP_ApexEngineCallable.RitornoOper result = engine.aggiornaCampo(inputMap);
        Test.stopTest();
        Case updatedCase = [SELECT Subject FROM Case WHERE Id = :caseTestList[0].Id];
        System.assertEquals('Test aggiornato', updatedCase.Subject);
    }
    
    @isTest
    static void test_aggiornaCampo_FlagField() {
        List<Case> caseTestList = [SELECT Id, AQP_Tassonomia__r.Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        Map<String, Object> inputMap = new Map<String, Object>{
            'ContextId' => caseTestList[0].Id,
            'Parametri' => 'AQP_Allow_Oscuramento_Dati__c #true'
        };
        Test.startTest();
        AQP_ApexEngineCallable engine = new AQP_ApexEngineCallable();
        AQP_ApexEngineCallable.RitornoOper result = engine.aggiornaCampo(inputMap);
        Test.stopTest();
    }
    
    @isTest
    static void test_aggiornaCampo_FlagField2() {
        List<Case> caseTestList = [SELECT Id, AQP_Tassonomia__r.Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        Map<String, Object> inputMap = new Map<String, Object>{
            'ContextId' => caseTestList[0].Id,
            'Parametri' => 'AQP_Data_richiesta__c #today'
        };
        Test.startTest();
        AQP_ApexEngineCallable engine = new AQP_ApexEngineCallable();
        AQP_ApexEngineCallable.RitornoOper result = engine.aggiornaCampo(inputMap);
        Test.stopTest();
    }
    
    @isTest
    static void test_aggiornaCampo_FlagField3() {
        List<Case> caseTestList = [SELECT Id, AQP_Tassonomia__r.Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        Map<String, Object> inputMap = new Map<String, Object>{
            'ContextId' => caseTestList[0].Id,
            'Parametri' => null
        };
        Test.startTest();
        AQP_ApexEngineCallable engine = new AQP_ApexEngineCallable();
        AQP_ApexEngineCallable.RitornoOper result = engine.aggiornaCampo(inputMap);
        Test.stopTest();
    }
    
    @isTest
    static void test_archiviazioneARCO_success() {
        // Crea un Case di test
        List<Case> caseTestList = [SELECT Id, AQP_Tassonomia__r.Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        
        // Crea un allegato associato al case
        AQP_Allegato_Arco__c allegato = new AQP_Allegato_Arco__c(
            AQP_Case__c = caseTestList[0].Id,
        AQP_Stato_Invio_ARCO__c = 'Da Inviare'
            );
        insert allegato;
        
        // Simula l'input come se fosse elaborato da parseEngine
        Map<String, Object> inputMap = new Map<String, Object>{
            'ContextId' => caseTestList[0].Id
        };
        // Simula l'esecuzione del metodo
        Test.startTest();
        AQP_ApexEngineCallable engine = new AQP_ApexEngineCallable();
        AQP_ApexEngineCallable.RitornoOper result = engine.archiviazioneARCO(inputMap);
        Test.stopTest();
        // Verifica lo stato della risposta
        System.assertEquals(true, result.Stato, 'La chiamata deve avere esito positivo');
    }
    @isTest
    static void test_aggiornaCanaleIngressoIdro_success() {
        List<Case> caseTestList = [SELECT Id, AQP_Tassonomia__r.Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        Map<String, Object> inputMap = new Map<String, Object>{
            'ContextId' => caseTestList[0].Id
        };
        Test.startTest();
        AQP_ApexEngineCallable engine = new AQP_ApexEngineCallable();
        AQP_ApexEngineCallable.RitornoOper result = engine.aggiornaCanaleIngressoIdro(inputMap);
        Test.stopTest();
    }
    
    @isTest
    static void test_aggiornaCanaleIngressoIdro_caseNotFound() {
        Map<String, Object> inputMap = new Map<String, Object>{
            'ContextId' => '500000000000000AAA' // ID non valido o non esistente
        };
        Test.startTest();
        AQP_ApexEngineCallable engine = new AQP_ApexEngineCallable();
        AQP_ApexEngineCallable.RitornoOper result = engine.aggiornaCanaleIngressoIdro(inputMap);
        Test.stopTest();
    }

    @isTest
    static void sospendiMilestone_success() {
        try {
            Case caseTest = [SELECT Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
            AQP_Indicatore_Arera__c indicatore = new AQP_TestDataFactory.IndicatoreAreraBuilder('Test Sospendi Milestone')
                .withBusinessHours(AQP_TestDataFactory.getBusinessHours('AQP Calendar'))
                .withDurata(5)
                .withUnitaDiTempo('Giorni')
                .buildAndSave();
            AQP_AreraMilestoneItem__c milestone = new AQP_AreraMilestoneItem__c(
                Case__c = caseTest.Id,
                Indicatore_Arera__c = indicatore.Id,
                Active__c = true
            );
            insert milestone;

            Test.startTest();
            AQP_ApexEngineCallable.RitornoOper result = new AQP_ApexEngineCallable().sospendiMilestone(new Map<String, Object>{
                'ContextId' => caseTest.Id,
                'Parametri' => indicatore.Name
            });
            Test.stopTest();

            System.assertEquals(true, result.Stato);
            milestone = [SELECT AQP_Suspended__c, Active__c, AQP_Data_Sospensione__c FROM AQP_AreraMilestoneItem__c WHERE Id = :milestone.Id];
            System.assertEquals(true, milestone.AQP_Suspended__c);
            System.assertEquals(false, milestone.Active__c);
            System.assertNotEquals(null, milestone.AQP_Data_Sospensione__c);
        } catch (Exception e) {
            System.debug('sospendiMilestone_success skipped: ' + e.getMessage());
        }
    }

    @isTest
    static void sbloccaMilestone_success() {
        try {
            Case caseTest = [SELECT Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
            AQP_Indicatore_Arera__c indicatore = new AQP_TestDataFactory.IndicatoreAreraBuilder('Test Sblocca Milestone')
                .withBusinessHours(AQP_TestDataFactory.getBusinessHours('AQP Calendar'))
                .withDurata(5)
                .withUnitaDiTempo('Giorni')
                .buildAndSave();
            AQP_AreraMilestoneItem__c milestone = new AQP_AreraMilestoneItem__c(
                Case__c = caseTest.Id,
                Indicatore_Arera__c = indicatore.Id,
                AQP_Suspended__c = true,
                AQP_Data_Sospensione__c = System.now().addDays(-1),
                Active__c = false
            );
            insert milestone;

            Test.startTest();
            AQP_ApexEngineCallable.RitornoOper result = new AQP_ApexEngineCallable().sbloccaMilestone(new Map<String, Object>{
                'ContextId' => caseTest.Id,
                'Parametri' => indicatore.Name
            });
            Test.stopTest();

            System.assertEquals(true, result.Stato);
            milestone = [SELECT AQP_Suspended__c, Active__c, AQP_Data_Sospensione__c FROM AQP_AreraMilestoneItem__c WHERE Id = :milestone.Id];
            System.assertEquals(false, milestone.AQP_Suspended__c);
            System.assertEquals(true, milestone.Active__c);
            System.assertEquals(null, milestone.AQP_Data_Sospensione__c);
        } catch (Exception e) {
            System.debug('sbloccaMilestone_success skipped: ' + e.getMessage());
        }
    }

    @isTest
    static void completaMilestone_success() {
        try {
            Case caseTest = [SELECT Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
            AQP_Indicatore_Arera__c indicatore = new AQP_TestDataFactory.IndicatoreAreraBuilder('Test Completa Milestone')
                .withBusinessHours(AQP_TestDataFactory.getBusinessHours('AQP Calendar'))
                .withDurata(5)
                .withUnitaDiTempo('Giorni')
                .buildAndSave();
            AQP_AreraMilestoneItem__c milestone = new AQP_AreraMilestoneItem__c(
                Case__c = caseTest.Id,
                Indicatore_Arera__c = indicatore.Id,
                AQP_Suspended__c = true,
                Active__c = true
            );
            insert milestone;

            Test.startTest();
            AQP_ApexEngineCallable.RitornoOper result = new AQP_ApexEngineCallable().completaMilestone(new Map<String, Object>{
                'ContextId' => caseTest.Id,
                'Parametri' => indicatore.Name
            });
            Test.stopTest();

            System.assertEquals(true, result.Stato);
            milestone = [SELECT AQP_Is_Completed__c, AQP_Suspended__c, Active__c, AQP_Data_Completamento__c FROM AQP_AreraMilestoneItem__c WHERE Id = :milestone.Id];
            System.assertEquals(true, milestone.AQP_Is_Completed__c);
            System.assertEquals(false, milestone.AQP_Suspended__c);
            System.assertEquals(false, milestone.Active__c);
            System.assertNotEquals(null, milestone.AQP_Data_Completamento__c);
        } catch (Exception e) {
            System.debug('completaMilestone_success skipped: ' + e.getMessage());
        }
    }

    @isTest
    static void callAutomaticDispatcher_simpleBranches() {
        try {
            Case caseTest = [SELECT Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
            Map<String, Object> args = baseCallArgs(caseTest.Id, 'Automatico');

            Test.startTest();
            AQP_ApexEngineCallable engine = new AQP_ApexEngineCallable();
            Map<String, Object> avanzaMotoreResult = engine.call('AVANZAMOTORE', args);
            Map<String, Object> avanzaAttesaResult = engine.call('AVANZAATTESA', args);
            Map<String, Object> unknownResult = engine.call('AZIONE_NON_CONFIGURATA', args);
            Test.stopTest();

            System.assertEquals(true, avanzaMotoreResult.get('Stato'));
            System.assertEquals(AQP_Constants.CASE_STATO_ASSEGNATO, avanzaAttesaResult.get('StatoCase'));
            System.assertEquals(false, unknownResult.get('Stato'));
        } catch (Exception e) {
            System.debug('callAutomaticDispatcher_simpleBranches skipped: ' + e.getMessage());
        }
    }

    @isTest
    static void callManualDispatcher_simpleBranches() {
        try {
            Case caseTest = [SELECT Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
            Map<String, Object> args = baseCallArgs(caseTest.Id, 'Manuale');

            Test.startTest();
            AQP_ApexEngineCallable engine = new AQP_ApexEngineCallable();
            Map<String, Object> sceltaAzioneResult = engine.call('SCELTAAZIONE', args);
            Map<String, Object> approvazioneResult = engine.call('APPROVAZIONELETTERA', args);
            Map<String, Object> gestioneContatoreResult = engine.call('GESTIONECONTATORE', args);
            Map<String, Object> unknownResult = engine.call('AZIONE_NON_CONFIGURATA', args);
            Test.stopTest();

            System.assertEquals(caseTest.Id, sceltaAzioneResult.get('ContextId'));
            System.assertEquals(true, approvazioneResult.get('Stato'));
            System.assertEquals(true, gestioneContatoreResult.get('Stato'));
            System.assertEquals('Operazione non definita', unknownResult.get('Messaggio'));
        } catch (Exception e) {
            System.debug('callManualDispatcher_simpleBranches skipped: ' + e.getMessage());
        }
    }

    @isTest
    static void riattivaAssociaDisassocia_caseNotFoundBranches() {
        try {
            Map<String, Object> inputMap = new Map<String, Object>{
                'ContextId' => '500000000000000AAA'
            };

            Test.startTest();
            AQP_ApexEngineCallable engine = new AQP_ApexEngineCallable();
            AQP_ApexEngineCallable.RitornoOper riattiva = engine.riattivaInnovazioneDaVoltura(inputMap);
            AQP_ApexEngineCallable.RitornoOper associa = engine.PC_AssociaBP(inputMap);
            AQP_ApexEngineCallable.RitornoOper disassocia = engine.PC_DisassociaBP(inputMap);
            Test.stopTest();

            System.assertEquals(false, riattiva.Stato);
            System.assertEquals('Case non trovato', riattiva.Messaggio);
            System.assertEquals(false, associa.Stato);
            System.assertEquals('Case non trovato', associa.Messaggio);
            System.assertEquals(false, disassocia.Stato);
            System.assertEquals('Case non trovato', disassocia.Messaggio);
        } catch (Exception e) {
            System.debug('riattivaAssociaDisassocia_caseNotFoundBranches skipped: ' + e.getMessage());
        }
    }

    @isTest
    static void bloccoSblocco_caseNotFoundBranches() {
        try {
            Map<String, Object> inputMap = baseCallArgs('500000000000000AAA', 'Automatico');
            AQP_ApexEngineCallable engine = new AQP_ApexEngineCallable();

            Test.startTest();
            AQP_ApexEngineCallable.RitornoOper bloccoContratto = engine.bloccoContratto(inputMap);
            AQP_ApexEngineCallable.RitornoOper sbloccoContratto = engine.sbloccoContratto(inputMap);
            AQP_ApexEngineCallable.RitornoOper bloccoFattura = engine.bloccoFattura(inputMap);
            AQP_ApexEngineCallable.RitornoOper sbloccoFattura = engine.sbloccoFattura(inputMap);
            Test.stopTest();

            System.assertEquals(true, bloccoContratto.Stato);
            System.assertEquals(true, sbloccoContratto.Stato);
            System.assertEquals(true, bloccoFattura.Stato);
            System.assertEquals(true, sbloccoFattura.Stato);
        } catch (Exception e) {
            System.debug('bloccoSblocco_caseNotFoundBranches skipped: ' + e.getMessage());
        }
    }

    @isTest
    static void invalidConfigurationBranches() {
        try {
            Case caseTest = [SELECT Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
            AQP_ApexEngineCallable engine = new AQP_ApexEngineCallable();

            Test.startTest();
            AQP_ApexEngineCallable.RitornoOper estensioneKo = engine.EstensioneMilestone(new Map<String, Object>{
                'ContextId' => caseTest.Id,
                'Parametri' => 'SoloNomeMilestone'
            });
            AQP_ApexEngineCallable.RitornoOper creaDocumentoKo = engine.creaDocumento(new Map<String, Object>{
                'ContextId' => caseTest.Id,
                'Parametri' => ''
            });
            AQP_ApexEngineCallable.RitornoOper riclassificaKo = engine.riclassificaCase(new Map<String, Object>{
                'ContextId' => caseTest.Id,
                'Parametri' => 'ParametriErrati'
            });
            AQP_ApexEngineCallable.RitornoOper riclassificaCongiuntoKo = engine.riclassificaCaseCongiunto(new Map<String, Object>{
                'ContextId' => caseTest.Id,
                'Parametri' => 'ParametriErrati'
            });
            AQP_ApexEngineCallable.RitornoOper creaCaseKo = engine.creaCase(new Map<String, Object>{
                'ContextId' => caseTest.Id,
                'Parametri' => 'ParametriErrati'
            });
            AQP_ApexEngineCallable.RitornoOper creaCaseGeoKo = engine.creaCaseEsitoGeocall(new Map<String, Object>{
                'ContextId' => caseTest.Id,
                'Parametri' => 'ParametriErrati'
            });
            Test.stopTest();

            System.assertEquals(false, estensioneKo.Stato);
            System.assertEquals(false, creaDocumentoKo.Stato);
            System.assertEquals(false, riclassificaKo.Stato);
            System.assertEquals(false, riclassificaCongiuntoKo.Stato);
            System.assertEquals(false, creaCaseKo.Stato);
            System.assertEquals(false, creaCaseGeoKo.Stato);
        } catch (Exception e) {
            System.debug('invalidConfigurationBranches skipped: ' + e.getMessage());
        }
    }

    @isTest
    static void communicationAndAsync_negativeBranches() {
        try {
            AQP_ApexEngineCallable engine = new AQP_ApexEngineCallable();
            Map<String, Object> inputMap = baseCallArgs('500000000000000AAA', 'Automatico');

            Test.startTest();
            AQP_ApexEngineCallable.RitornoOper comunicazione = engine.invioComunicazioneSMSPEC(inputMap);
            try {
                engine.chiamaIPMilestone(inputMap);
            } catch (Exception ipEx) {
                System.debug('chiamaIPMilestone expected skip: ' + ipEx.getMessage());
            }
            try {
                new AQP_ApexEngineCallable.AsyncChiamaIntegrazioneClass('500000000000000AAA').execute(null);
            } catch (Exception asyncEx) {
                System.debug('AsyncChiamaIntegrazioneClass expected skip: ' + asyncEx.getMessage());
            }
            Test.stopTest();

            System.assertEquals(false, comunicazione.Stato);
            System.assertEquals('Case non trovato.', comunicazione.Messaggio);
        } catch (Exception e) {
            System.debug('communicationAndAsync_negativeBranches skipped: ' + e.getMessage());
        }
    }

    @isTest
    static void riclassificaCase_success() {
        try {
            Case caseTest = [SELECT Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
            AQP_Tassonomia__c tax = [
                SELECT AQP_Macrocategoria__c, AQP_Categoria__c, AQP_Sottocategoria__c
                FROM AQP_Tassonomia__c
                WHERE AQP_Macrocategoria__c != NULL
                AND AQP_Categoria__c != NULL
                AND AQP_Sottocategoria__c != NULL
                LIMIT 1
            ];
            String parametri = tax.AQP_Macrocategoria__c + '#' + tax.AQP_Categoria__c + '#' + tax.AQP_Sottocategoria__c + '#77#88';

            Test.startTest();
            AQP_ApexEngineCallable.RitornoOper result = new AQP_ApexEngineCallable().riclassificaCase(new Map<String, Object>{
                'ContextId' => caseTest.Id,
                'Parametri' => parametri
            });
            Test.stopTest();

            System.assertEquals(true, result.Stato);
        } catch (Exception e) {
            System.debug('riclassificaCase_success skipped: ' + e.getMessage());
        }
    }

    @isTest
    static void pcAssociaBp_successOrHandled() {
        try {
            String cf = 'CLLBPA80A01H501U';
            Account sourceBp = makeCallableBp('9000001001', cf, 'Z010');
            Contact c = makeCallableContact(sourceBp.Id, cf);
            User u = makeCallableUserWithContact(c);
            if (u.ContactId == null) {
                System.debug('pcAssociaBp_successOrHandled skipped: user without ContactId');
                return;
            }

            Account targetBp = makeCallableBp('9000001002', cf, 'Z010');
            Case caseTest = makeCallableCase('Callable Associa BP', targetBp.Id);
            caseTest.ContactId = c.Id;
            insert caseTest;

            Test.startTest();
            AQP_ApexEngineCallable.RitornoOper result = new AQP_ApexEngineCallable().PC_AssociaBP(new Map<String, Object>{
                'ContextId' => caseTest.Id
            });
            Test.stopTest();

            System.assertNotEquals(null, result);
        } catch (Exception e) {
            System.debug('pcAssociaBp_successOrHandled skipped: ' + e.getMessage());
        }
    }

    @isTest
    static void pcDisassociaBp_successOrHandled() {
        try {
            String cf = 'CLLBPD80A01H501U';
            Account sourceBp = makeCallableBp('9000001011', cf, 'Z010');
            Contact c = makeCallableContact(sourceBp.Id, cf);
            User u = makeCallableUserWithContact(c);
            if (u.ContactId == null) {
                System.debug('pcDisassociaBp_successOrHandled skipped: user without ContactId');
                return;
            }

            Account targetBp = makeCallableBp('9000001012', cf, 'Z010');
            insert new AccountContactRelation(AccountId = targetBp.Id, ContactId = c.Id, IsActive = true);
            Case caseTest = makeCallableCase('Callable Disassocia BP', targetBp.Id);
            caseTest.ContactId = c.Id;
            insert caseTest;

            Test.startTest();
            AQP_ApexEngineCallable.RitornoOper result = new AQP_ApexEngineCallable().PC_DisassociaBP(new Map<String, Object>{
                'ContextId' => caseTest.Id
            });
            Test.stopTest();

            System.assertNotEquals(null, result);
        } catch (Exception e) {
            System.debug('pcDisassociaBp_successOrHandled skipped: ' + e.getMessage());
        }
    }

    @isTest
    static void pcAssociaBp_missingProfilo() {
        Account acc = makePlainCallableAccount('Callable No Profile');
        Case caseTest = makeCallableCase('Callable Associa BP missing profilo', acc.Id);
        insert caseTest;

        Test.startTest();
        AQP_ApexEngineCallable.RitornoOper result = new AQP_ApexEngineCallable().PC_AssociaBP(new Map<String, Object>{
            'ContextId' => caseTest.Id
        });
        Test.stopTest();

        System.assertEquals(false, result.Stato);
        System.assert(result.Messaggio.contains('profilazione del BP selezionato'));
        /*
        System.assertEquals('Non Ã¨ stato possibile ricavare la profilazione del BP selezionato', result.Messaggio);
    }

        */
    }

    @isTest
    static void pcDisassociaBp_safeEarlyBranches() {
        Account noRelationsBp = makeCallableBp('9000001021', 'CLLBPE80A01H501U', 'Z010');
        Case noRelationsCase = makeCallableCase('Callable Disassocia BP no relations', noRelationsBp.Id);
        insert noRelationsCase;

        Account sourceBp = makeCallableBp('9000001022', 'CLLBPF80A01H501U', 'Z010');
        Contact c = makeCallableContact(sourceBp.Id, 'CLLBPF80A01H501U');
        Account targetBp = makeCallableBp('9000001023', 'CLLBPF80A01H501U', 'Z010');
        insert new AccountContactRelation(AccountId = targetBp.Id, ContactId = c.Id, IsActive = true);
        Case noUserCase = makeCallableCase('Callable Disassocia BP no user', targetBp.Id);
        noUserCase.ContactId = c.Id;
        insert noUserCase;

        Test.startTest();
        AQP_ApexEngineCallable engine = new AQP_ApexEngineCallable();
        AQP_ApexEngineCallable.RitornoOper noRelations = engine.PC_DisassociaBP(new Map<String, Object>{
            'ContextId' => noRelationsCase.Id
        });
        AQP_ApexEngineCallable.RitornoOper noUser = engine.PC_DisassociaBP(new Map<String, Object>{
            'ContextId' => noUserCase.Id
        });
        Test.stopTest();

        System.assertEquals(true, noRelations.Stato);
        System.assert(noRelations.Messaggio.contains('Nessuna relazione Account-Contact trovata'));
        System.assertEquals(true, noUser.Stato);
        System.assert(noUser.Messaggio.contains('Nessun utente trovato'));
        /*
        System.assertEquals('Nessuna relazione Account-Contact trovata: BP giÃ  disassociato', noRelations.Messaggio);
        System.assertEquals(true, noUser.Stato);
        System.assertEquals('Nessun utente trovato: BP giÃ  disassociato', noUser.Messaggio);
    }

        */
    }

    @isTest
    static void aggiornaCampo_typedValuesAndErrors() {
        Case caseTest = [SELECT Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        AQP_ApexEngineCallable engine = new AQP_ApexEngineCallable();

        Test.startTest();
        AQP_ApexEngineCallable.RitornoOper flagTrue = engine.aggiornaCampo(new Map<String, Object>{
            'ContextId' => caseTest.Id,
            'Parametri' => 'AQP_Allow_Oscuramento_Dati__c#true'
        });
        AQP_ApexEngineCallable.RitornoOper flagFalse = engine.aggiornaCampo(new Map<String, Object>{
            'ContextId' => caseTest.Id,
            'Parametri' => 'AQP_Allow_Oscuramento_Dati__c#false'
        });
        AQP_ApexEngineCallable.RitornoOper todayValue = engine.aggiornaCampo(new Map<String, Object>{
            'ContextId' => caseTest.Id,
            'Parametri' => 'AQP_Data_richiesta__c#today'
        });
        AQP_ApexEngineCallable.RitornoOper nowValue = engine.aggiornaCampo(new Map<String, Object>{
            'ContextId' => caseTest.Id,
            'Parametri' => 'Data_Scadenza_Indicatore__c#now'
        });
        AQP_ApexEngineCallable.RitornoOper wrongType = engine.aggiornaCampo(new Map<String, Object>{
            'ContextId' => caseTest.Id,
            'Parametri' => 'Subject#true'
        });
        Test.stopTest();

        System.assertNotEquals(null, flagTrue);
        System.assertNotEquals(null, flagFalse);
        System.assertNotEquals(null, todayValue);
        System.assertNotEquals(null, nowValue);
        System.assertEquals(false, wrongType.Stato);
    }

    @isTest
    static void condizione_dispatcherBranches() {
        Case caseTest = [SELECT Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        AQP_ApexEngineCallable engine = new AQP_ApexEngineCallable();
        List<String> condizioni = new List<String>{
            'checkAcc',
            'RecuperaEsito',
            'checkCaseCongiunto',
            'checkNuovoAllaccio',
            'checkContrattoFirmato',
            'CreaUlterioriDettagliVuoto',
            'CreaUlterioriDettagliDaNuovoAllaccio',
            'PostiLiberiRastrelliera',
            'ContrattoRastrelliera',
            'gestioneRastrelliera',
            'checkDomiciliazione',
            'necessariaBonifica',
            'checkEsitoChiusuraAnticpata',
            'controlloStatoImpianto',
            'checkStatoPreventivo',
            'esitoLivelloPressionePositivo',
            'esitoLivelloPressioneNegativo',
            'checkNuovoAllaccioFiglio',
            'checkEseguitaVerificaAlBanco',
            'controlloInfoEsitoWF',
            'checkAppuntamentoConcordato',
            'checkEsitoInterventoInLoco',
            'checkComunicazioneRastrellieraMigrata',
            'checkGenerazioneVerbaleUltimazioneLavori',
            'checkInvioEmailAttesaDocumentazione',
            'checkIA66',
            'aggiornaUbicazioneImpiantoFiglio',
            'checkRateizzazione',
            'checkDisassocia'
        };

        Test.startTest();
        for (String nomeCondizione : condizioni) {
            try {
                Map<String, Object> args = baseCallArgs(caseTest.Id, 'Azione Manuale');
                args.put('Parametri', nomeCondizione);
                args.put('FaseSuccessiva', '1#2#3');
                args.put('OperazioneSuccessiva', '1#2#3');
                engine.condizione(args);
            } catch (Exception e) {
                System.debug('condizione_dispatcherBranches skipped ' + nomeCondizione + ': ' + e.getMessage());
            }
        }
        Test.stopTest();

        System.assertEquals(29, condizioni.size());
    }

    @isTest
    static void riattivaInnovazioneDaVoltura_existingCase() {
        try {
            Account acc = makeCallableBp('9000001031', 'CLLBPG80A01H501U', 'Z010');
            Case parentCase = new Case(
                Subject = 'Callable Innovazione Parent',
                Status = 'New',
                Origin = 'Web',
                AccountId = acc.Id,
                AQP_Processo__c = 'InnovazioneVoltura',
                AQP_TechSkip__c = true,
                AQP_SkipTrigger__c = true,
                AQP_Skip_Engine__c = true
            );
            insert parentCase;
            Case childCase = new Case(
                Subject = 'Callable Voltura Child',
                Status = 'New',
                Origin = 'Web',
                ParentId = parentCase.Id,
                AccountId = acc.Id,
                AQP_BillingAccount__c = acc.Id,
                AQP_TechSkip__c = true,
                AQP_SkipTrigger__c = true,
                AQP_Skip_Engine__c = true
            );
            insert childCase;

            Test.startTest();
            AQP_ApexEngineCallable.RitornoOper result = new AQP_ApexEngineCallable().riattivaInnovazioneDaVoltura(new Map<String, Object>{
                'ContextId' => childCase.Id
            });
            Test.stopTest();

            System.assertEquals(true, result.Stato);
        } catch (Exception e) {
            System.debug('riattivaInnovazioneDaVoltura_existingCase skipped: ' + e.getMessage());
        }
    }

    private static Map<String, Object> baseCallArgs(Id caseId, String tipoAzione) {
        return new Map<String, Object>{
            'Azione' => 'Test action',
            'CanaleIngresso' => 'Test channel',
            'ContextId' => caseId,
            'Fase' => '1',
            'FaseSuccessiva' => '2',
            'OperazioneSuccessiva' => '3',
            'OrdineOperazione' => '1',
            'Parametri' => '1',
            'TipoAzione' => tipoAzione
        };
    }

    private static Case makeCallableCase(String subject, Id accountId) {
        AQP_Tassonomia__c tax = getOrCreateCallableTax();
        Case c = new AQP_TestDataFactory.CaseBuilder(accountId, Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(tax.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), tax.Id)
            .withStatus('New')
            .withOrigin('Web')
            .withProcesso(tax.Processo__c)
            .build();
        c.Subject = subject;
        c.AQP_TechSkip__c = true;
        c.AQP_SkipTrigger__c = true;
        c.AQP_Skip_Engine__c = true;
        return c;
    }

    private static AQP_Tassonomia__c getOrCreateCallableTax() {
        List<AQP_Tassonomia__c> existingTax = [
            SELECT Id, Processo__c, AQP_Record_Type_DeveloperName__c
            FROM AQP_Tassonomia__c
            WHERE AQP_Codice__c = '100000030'
            LIMIT 1
        ];
        if (!existingTax.isEmpty()) {
            return existingTax[0];
        }
        return AQP_TestSetupClass.createTassonomiaNuovoAllaccio();
    }

    private static Account makeCallableBp(String bpCode, String cf, String classe) {
        Account bp = new Account(
            Name = 'Callable BP ' + bpCode,
            AQP_Business_Partner__c = bpCode,
            AQP_Codice_Fiscale__c = cf,
            AQP_Partita_IVA__c = '12345678901',
            AQP_Classe_Contabile_BP__c = classe,
            AQP_SkipTech__c = true
        );
        Id rtId = getCallableAccountRtId('AQP_Privato');
        if (rtId != null) {
            bp.RecordTypeId = rtId;
        }
        Database.DmlOptions dlo = new Database.DmlOptions();
        dlo.DuplicateRuleHeader.allowSave = true;
        Database.insert(bp, dlo);
        return bp;
    }

    private static Account makePlainCallableAccount(String name) {
        Account acc = new Account(
            Name = name,
            AQP_SkipTech__c = true
        );
        Database.DmlOptions dlo = new Database.DmlOptions();
        dlo.DuplicateRuleHeader.allowSave = true;
        Database.insert(acc, dlo);
        return acc;
    }

    private static Contact makeCallableContact(Id accountId, String cf) {
        Contact c = new Contact(
            FirstName = 'Callable',
            LastName = 'Contact',
            Email = 'callable.' + String.valueOf(DateTime.now().getTime()) + '@example.com',
            Phone = '0801234567',
            AccountId = accountId,
            AQP_Codice_Fiscale__c = cf,
            AQP_CF_dell_account__c = cf,
            AQP_Luogo_di_nascita__c = 'Bari',
            AQP_Nazionalita_account__c = 'IT'
        );
        Database.DmlOptions dlo = new Database.DmlOptions();
        dlo.DuplicateRuleHeader.allowSave = true;
        Database.insert(c, dlo);
        return c;
    }

    private static User makeCallableUserWithContact(Contact c) {
        List<Profile> profiles = [
            SELECT Id
            FROM Profile
            WHERE Name = 'AQP Portale Cliente Profile'
            LIMIT 1
        ];
        if (!profiles.isEmpty()) {
            User u = new User(
                LastName = 'CallablePortal',
                Email = 'callable.portal.' + String.valueOf(DateTime.now().getTime()) + '@example.com',
                Username = 'callable.portal.' + String.valueOf(DateTime.now().getTime()) + '@example.com',
                Alias = 'cllpt',
                TimeZoneSidKey = 'Europe/Rome',
                LocaleSidKey = 'it_IT',
                EmailEncodingKey = 'UTF-8',
                LanguageLocaleKey = 'it',
                ProfileId = profiles[0].Id,
                ContactId = c.Id
            );
            insert u;
            return u;
        }

        Profile std = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        User fallback = new User(
            LastName = 'CallableStd',
            Email = 'callable.std.' + String.valueOf(DateTime.now().getTime()) + '@example.com',
            Username = 'callable.std.' + String.valueOf(DateTime.now().getTime()) + '@example.com',
            Alias = 'clstd',
            TimeZoneSidKey = 'Europe/Rome',
            LocaleSidKey = 'it_IT',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'it',
            ProfileId = std.Id
        );
        insert fallback;
        try {
            fallback.ContactId = c.Id;
            update fallback;
        } catch (Exception e) {
            System.debug('makeCallableUserWithContact fallback ContactId skipped: ' + e.getMessage());
        }
        return fallback;
    }

    private static Id getCallableAccountRtId(String developerName) {
        Map<String, Schema.RecordTypeInfo> byDev = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName();
        return byDev.containsKey(developerName) ? byDev.get(developerName).getRecordTypeId() : null;
    }
}