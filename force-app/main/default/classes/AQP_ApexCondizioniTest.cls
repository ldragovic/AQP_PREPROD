@isTest
public with sharing class AQP_ApexCondizioniTest {
    @TestSetup
    static void makeData() {
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaDomiciliazione();
        AQP_Tassonomia__c taxNuovoAllaccio = AQP_TestSetupClass.createTassonomiaNuovoAllaccio();
        AQP_Tassonomia__c taxNuovoContratto = AQP_TestSetupClass.createTassonomiaNuovoContratto();

        Case c = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(tax.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), tax.Id).withMacroCategoria('Domiciliazione').withCategoria('Servizi').withSottoCategoria('Revoca').build();
        c.AQP_Note__c = 'Test 1';
        insert c;

        Case c1 = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(tax.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), tax.Id).withMacroCategoria('Domiciliazione').withCategoria('Servizi').withSottoCategoria('Revoca').buildAndSave();

        Case c2 = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(tax.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), tax.Id).withMacroCategoria('Domiciliazione').withCategoria('Servizi').withSottoCategoria('Revoca').build();
        c2.ParentId = c1.Id;
        insert c2;

        Case caseNuovoAllaccio = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(taxNuovoAllaccio.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), taxNuovoAllaccio.Id).withMacroCategoria('Contrattualistica').withCategoria('Nuova Somministrazione').withSottoCategoria('Nuovo Allaccio').withProcesso('NuovoAllaccio').buildAndSave();

    }

    @isTest
    static void testCheckDomiciliazione_ScenarioVuoto() {
        Test.startTest();
        // Preparazione dei dati di test
        Case caso = [SELECT Id FROM Case WHERE AQP_Note__c = 'Test 1' LIMIT 1];
        String fakeCaseId = caso.Id;
        fakeCaseId = fakeCaseId.substring(0, 15) + 'XxX';
        System.debug('##Test Caso');
        System.debug(caso);
        // Chiamata al metodo da testare
        AQP_ApexCondizioni.RitornoCond risultato = AQP_ApexCondizioni.checkDomiciliazione(caso.Id);
        AQP_ApexCondizioni.RitornoCond risultato2 = AQP_ApexCondizioni.checkDomiciliazione(fakeCaseId);
        Test.stopTest();
    }
    @isTest
    static void testCheckDomiciliazioneMigrato() {
        Test.startTest();
        // Preparazione dei dati di test
        Case caso = [SELECT Id FROM Case WHERE AQP_Note__c = 'Test 1' LIMIT 1];
        caso.AQP_Migrato__c = true;
        update caso;
        // Chiamata al metodo da testare
        AQP_ApexCondizioni.RitornoCond risultato = AQP_ApexCondizioni.checkDomiciliazione(caso.Id);
        Test.stopTest();
    }

    @isTest
    static void testCreaUlterioriDettagliDaNuovoAllaccio() {
        Test.startTest();
        // Preparazione dei dati di test
        Case caso = [SELECT Id FROM Case WHERE ParentId != '' LIMIT 1];
        String fakeCaseId = caso.Id;
        fakeCaseId = fakeCaseId.substring(0, 15) + 'XxX';
        // Chiamata al metodo da testare
        AQP_ApexCondizioni.RitornoCond risultato = AQP_ApexCondizioni.CreaUlterioriDettagliDaNuovoAllaccio(caso.Id);
        Test.stopTest();
    }

    @isTest
    static void testContrattoRastrelliera() {
        Test.startTest();
        // Creare un record di test per Case
        Case caseTest = [SELECT Id FROM Case WHERE ParentId != '' LIMIT 1];
        // Chiamare il metodo da testare
        AQP_ApexCondizioni.RitornoCond result = AQP_ApexCondizioni.ContrattoRastrelliera(caseTest.Id);
        Test.stopTest();
    }

    @isTest
    static void testPostiLiberiRastrelliera() {
        // Creare un record di test per Case
        Test.startTest();
        Case caseTest = [SELECT Id FROM Case WHERE ParentId != '' LIMIT 1];
        // Chiamare il metodo da testare
        AQP_ApexCondizioni.RitornoCond result = AQP_ApexCondizioni.PostiLiberiRastrelliera(caseTest.Id);
        Test.stopTest();
    }

    @isTest
    static void testGestioneRastrelliera() {
        // Creare un record di test per Case
        Test.startTest();
        Case caseTest = [SELECT Id FROM Case WHERE ParentId != '' LIMIT 1];
        // Chiamare il metodo da testare
        AQP_ApexCondizioni.RitornoCond result = AQP_ApexCondizioni.gestioneRastrelliera(caseTest.Id);
        Test.stopTest();
    }

    @isTest
    static void testCheckAccessibilita() {
        // Creare un record di test per Case
        Test.startTest();
        Case caseTest = [SELECT Id FROM Case WHERE ParentId != '' LIMIT 1];
        // Chiamare il metodo da testare
        AQP_ApexCondizioni.RitornoCond result = AQP_ApexCondizioni.checkAccessibilita(caseTest.Id);
        Test.stopTest();
    }

    @isTest
    static void testCheckNonAccessibilita() {
        // Creare un record di test per Case
        Test.startTest();
        Case caseTest = [SELECT Id FROM Case WHERE ParentId != '' LIMIT 1];
        caseTest.AQP_Contatore_Accessibile__c = 'Si';
        caseTest.AQP_SkipTrigger__c = true;
        update caseTest;
        // Chiamare il metodo da testare
        AQP_ApexCondizioni.RitornoCond result = AQP_ApexCondizioni.checkAccessibilita(caseTest.Id);
        Test.stopTest();
    }

    @isTest
    static void testcheckNuovoAllaccio() {
        Test.startTest();
        List<Case> caseTestList = [SELECT Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        if (!caseTestList.isEmpty()) {
            AQP_Appuntamento__c app = AQP_TestSetupClass.creaAppuntamento(caseTestList[0].Id);
            insert app;
            AQP_ApexCondizioni.RitornoCond resultNuovoAllaccio = AQP_ApexCondizioni.checkNuovoAllaccio(caseTestList[0].Id);
            Test.stopTest();
            System.assertEquals(resultNuovoAllaccio.valore, 'NuovoAllaccio');
        }
    }
    @isTest
    static void testcheckNuovoAllaccioFiglio() {
        Test.startTest();
        List<Case> caseTestList = [SELECT Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        if (!caseTestList.isEmpty()) {
            AQP_Appuntamento__c app = AQP_TestSetupClass.creaAppuntamento(caseTestList[0].Id);
            app.AQP_ImpiantoFiglio__c = true;
            insert app;
            AQP_ApexCondizioni.RitornoCond result = AQP_ApexCondizioni.checkNuovoAllaccio(caseTestList[0].Id);
            Test.stopTest();
            System.assertEquals(result.valore, 'NuovoAllaccioFiglio');
        }
    }

    @isTest
    static void testcheckContrattoFirmatoOK() {
        Test.startTest();
        List<Case> caseList = [SELECT Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        if (!caseList.isEmpty()) {
            AQP_Appuntamento__c app = AQP_TestSetupClass.creaAppuntamento(caseList[0].Id);
            app.AQP_FirmaContratto__c = 'SI';
            insert app;
            AQP_Completamento_Dati__c complDati = AQP_TestSetupClass.creaCompletamentoDati(caseList[0].Id);
            complDati.AQP_Contratto_firmato__c = true;
            complDati.AQP_Stato__c = AQP_Constants.COMPLETAMENTODATI_STATO_CHIUSO;
            insert complDati;
            AQP_ApexCondizioni.RitornoCond result = AQP_ApexCondizioni.checkContrattoFirmato(caseList[0].Id);
            System.assertEquals(result.valore, 'OK');
            Test.stopTest();
        }
    }

    @isTest
    static void testcheckContrattoFirmatoKO() {
        Test.startTest();
        List<Case> caseList = [SELECT Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        if (!caseList.isEmpty()) {
            AQP_Appuntamento__c app = AQP_TestSetupClass.creaAppuntamento(caseList[0].Id);
            app.AQP_FirmaContratto__c = 'NO';
            insert app;
            AQP_ApexCondizioni.RitornoCond result = AQP_ApexCondizioni.checkContrattoFirmato(caseList[0].Id);
            System.assertEquals(result.valore, 'KO');
            Test.stopTest();
        }
    }
    @isTest
    static void testNecessariaBonifica() {
        Test.startTest();
        List<Case> caseList = [SELECT Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        if (!caseList.isEmpty()) {
            caseList[0].AQP_Necessaria_Bonifica_SAP__c = true;
            caseList[0].AQP_SkipTrigger__c = true;
            update caseList[0];
            AQP_ApexCondizioni.RitornoCond result = AQP_ApexCondizioni.necessariaBonifica(caseList[0].Id);
            System.assertEquals(result.valore, 'SI');
        }
        Test.stopTest();
    }
    @isTest
    static void testNecessariaBonificaKO() {
        Test.startTest();
        List<Case> caseList = [SELECT Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        if (!caseList.isEmpty()) {
            caseList[0].AQP_Necessaria_Bonifica_SAP__c = false;
            caseList[0].AQP_SkipTrigger__c = true;
            update caseList[0];
            AQP_ApexCondizioni.RitornoCond result = AQP_ApexCondizioni.necessariaBonifica(caseList[0].Id);
        }
        Test.stopTest();
    }

    @isTest
    static void testcheckStatoPreventivoESTR() {
        List<Case> caseList = [SELECT Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        if (!caseList.isEmpty()) {
            caseList[0].AQP_Stato_Preventivo__c = 'ESTR';
            caseList[0].AQP_SkipTrigger__c = true;
            update caseList[0];
            Test.startTest();
            AQP_ApexCondizioni.RitornoCond result = AQP_ApexCondizioni.checkStatoPreventivo(caseList[0].Id);
            Test.stopTest();
            System.assertEquals(result.valore, 'ESTR');
        }
    }
    @isTest
    static void testcheckStatoPreventivoINGA() {
        List<Case> caseList = [SELECT Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        if (!caseList.isEmpty()) {
            caseList[0].AQP_Stato_Preventivo__c = 'INGA';
            caseList[0].AQP_SkipTrigger__c = true;
            update caseList[0];
            Test.startTest();
            AQP_ApexCondizioni.RitornoCond result = AQP_ApexCondizioni.checkStatoPreventivo(caseList[0].Id);
            Test.stopTest();
            System.assertEquals(result.valore, 'INGA');
        }
    }
    @isTest
    static void testcheckImpiantoPadreInRealizzazione() {
        List<Case> caseList = [SELECT Id, CaseNumber FROM Case LIMIT 1];
        if (!caseList.isEmpty()) {
            caseList[0].AQP_TICKET_ID__c = caseList[0].CaseNumber;
            caseList[0].AQP_SkipTrigger__c = true;
            update caseList[0];
            AQP_TestSetupClass.creaInfoNonMigrata(caseList[0].AQP_TICKET_ID__c);
            Test.startTest();
            AQP_ApexCondizioni.RitornoCond result = AQP_ApexCondizioni.checkStatoPreventivo(caseList[0].Id);
            Test.stopTest();
            System.assertEquals(result.valore, 'PADRE');
        }
    }

    @isTest
    static void testCreaUlterioriDettagliNonPresente1() {
        List<Case> caseList = [SELECT Id, CaseNumber, Parent.AQP_Tassonomia__c FROM Case WHERE AQP_Processo__c = 'Nuovo Contratto' LIMIT 1];
        if (!caseList.isEmpty()) {
            Test.startTest();
            AQP_Tassonomia__c tas = new AQP_Tassonomia__c();
            tas.Id = caseList[0].Parent.AQP_Tassonomia__c;
            tas.AQP_Record_Type_Ulteriori_Dettagli__c = '';
            AQP_ApexCondizioni.RitornoCond risultato = AQP_ApexCondizioni.CreaUlterioriDettagliVuoto(caseList[0].Id);
            Test.stopTest();
        }
    }

    @isTest
    static void testCreaUlterioriDettagliNonPresente2() {
        List<Case> caseList = [SELECT Id, CaseNumber, Parent.AQP_Tassonomia__c FROM Case WHERE AQP_Processo__c = 'Nuovo Contratto' LIMIT 1];
        if (!caseList.isEmpty()) {
            Test.startTest();
            AQP_Tassonomia__c tas = new AQP_Tassonomia__c();
            tas.Id = caseList[0].Parent.AQP_Tassonomia__c;
            tas.AQP_Record_Type_Ulteriori_Dettagli__c = 'ciao';
            AQP_Appuntamento__c app = AQP_TestSetupClass.creaAppuntamento(caseList[0].Id);
            app.AQP_TIPO_ALLACCIO_DA_REALIZZARE__c='P';
            insert app;
            AQP_ApexCondizioni.RitornoCond risultato = AQP_ApexCondizioni.CreaUlterioriDettagliVuoto(caseList[0].Id);
            Test.stopTest();
        }
    }

    @isTest
    static void testCheckIA66Esito1() {
        List<Case> caseList = [SELECT Id, CaseNumber, AQP_Abitato__c FROM Case WHERE AQP_Processo__c = 'Nuovo Contratto' LIMIT 1];
        if (!caseList.isEmpty()) {
            AQP_Reparti__c ab = new AQP_Reparti__c();
            ab.Id = caseList[0].AQP_Abitato__c;
            ab.AQP_Conto_Terzi_Idrico__c = false;
            update ab;
            Test.startTest();
            AQP_ApexCondizioni.RitornoCond risultato = AQP_ApexCondizioni.checkIA66(caseList[0].Id);
            Test.stopTest();
        }
    }

    @isTest
    static void testCheckIA66Esito2() {
        Test.startTest();
        AQP_ApexCondizioni.checkIA66(null);
        AQP_ApexCondizioni.checkAccessibilita(null);
        AQP_ApexCondizioni.checkEsitoChiusuraAnticpata(null);
        AQP_ApexCondizioni.necessariaBonifica(null);
        AQP_ApexCondizioni.esitoLivelloPressione(null, true);
        AQP_ApexCondizioni.salvaTipoVerbaleContatore(null, 'tipoVerbale');
        Test.stopTest();
    }
}