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
}