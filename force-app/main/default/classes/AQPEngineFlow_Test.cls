@isTest
private with sharing class AQPEngineFlow_Test {
    @isTest 
    static void runEngineNoOperationTest() {
        AQPEngineFlow.EngineInputs input = new AQPEngineFlow.EngineInputs();
        input.Azione = '';
        input.ContextId = '';
        input.Fase = '';
        input.FaseSuccessiva = '';
        input.OperazioneSuccessiva = '';
        input.OrdineOperazione = '';
        input.Parametri = '';
        input.TipoAzione = '';        
        Test.startTest();
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.TipoAzione = 'Automatico';
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        Test.stopTest();
    }

    @isTest 
    static void runEngineAssignToQueueTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').buildAndSave();
        /*Group g = new Group(Name = 'SER', DeveloperName = 'SER', Type = 'Queue');
        insert g;*/
        AQPEngineFlow.EngineInputs input = new AQPEngineFlow.EngineInputs();
        input.Azione = 'ASSEGNACODA';
        input.ContextId = caseLetturazione.Id;
        input.Fase = '';
        input.FaseSuccessiva = '';
        input.OperazioneSuccessiva = '';
        input.OrdineOperazione = '';
        input.Parametri = 'SER';
        input.TipoAzione = '';        
        Test.startTest();
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.TipoAzione = 'Automatico';
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        Test.stopTest();
    }

    @isTest 
    static void runEngineChiudiCaseTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').buildAndSave();
        AQPEngineFlow.EngineInputs input = new AQPEngineFlow.EngineInputs();
        input.Azione = 'CHIUDICASE';
        input.ContextId = caseLetturazione.Id;
        input.Fase = '';
        input.FaseSuccessiva = '';
        input.OperazioneSuccessiva = '';
        input.OrdineOperazione = '';
        input.Parametri = '';
        input.TipoAzione = '';        
        Test.startTest();
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.TipoAzione = 'Automatico';
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        Test.stopTest();
    }

    @isTest 
    static void runEngineSceltaAzioneTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').buildAndSave();
        AQPEngineFlow.EngineInputs input = new AQPEngineFlow.EngineInputs();
        input.Azione = 'SCELTAAZIONE';
        input.ContextId = caseLetturazione.Id;
        input.Fase = '';
        input.FaseSuccessiva = '';
        input.OperazioneSuccessiva = '';
        input.OrdineOperazione = '';
        input.Parametri = '';
        input.TipoAzione = '';        
        Test.startTest();
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        Test.stopTest();
    }

    @isTest 
    static void runEngineAttesaCaseTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').buildAndSave();
        AQP_Motivo_Attesa__c motivoAttesa = new AQP_TestDataFactory.MotivoAttesaBuilder(tassonomia.Id, AQP_Constants.MOTIVO_ATTESA_STATO_ATTIVO, 'Attesa AQP', 'AQP').buildAndSave();
        AQPEngineFlow.EngineInputs input = new AQPEngineFlow.EngineInputs();
        input.Azione = 'ATTESACASE';
        input.ContextId = caseLetturazione.Id;
        input.Fase = '';
        input.FaseSuccessiva = '';
        input.OperazioneSuccessiva = '';
        input.OrdineOperazione = '';
        input.Parametri = motivoAttesa.AQP_Causale__c + '#' + motivoAttesa.AQP_Responsabilit__c;
        input.TipoAzione = '';        
        Test.startTest();
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.TipoAzione = 'Automatico';
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.Parametri = '';
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.ContextId = null;
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        Test.stopTest();
    }

    @isTest 
    static void runEngineRiattivaCaseTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').buildAndSave();
        AQPEngineFlow.EngineInputs input = new AQPEngineFlow.EngineInputs();
        input.Azione = 'RIATTIVACASE';
        input.ContextId = caseLetturazione.Id;
        input.Fase = '';
        input.FaseSuccessiva = '';
        input.OperazioneSuccessiva = '';
        input.OrdineOperazione = '';
        input.Parametri = '';
        input.TipoAzione = '';        
        Test.startTest();
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.TipoAzione = 'Automatico';
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        Test.stopTest();
    }

    @isTest 
    static void runEngineAssegnaParereTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').buildAndSave();
        AQPEngineFlow.EngineInputs input = new AQPEngineFlow.EngineInputs();
        input.Azione = 'ASSEGNAPARERE';
        input.ContextId = caseLetturazione.Id;
        input.Fase = '';
        input.FaseSuccessiva = '';
        input.OperazioneSuccessiva = '';
        input.OrdineOperazione = '';
        input.Parametri = 'SASCU_Parere';
        input.TipoAzione = '';        
        Test.startTest();
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        AQP_Parere_SASCU__c parere = new AQP_Parere_SASCU__c();
        parere.AQP_Case__c = caseLetturazione.Id;
        insert parere;
        input.TipoAzione = 'Automatico';
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        Test.stopTest();
    }

    @isTest 
    static void runEngineAsyncChiamaIntegrazioneTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').buildAndSave();
        AQPEngineFlow.EngineInputs input = new AQPEngineFlow.EngineInputs();
        input.Azione = 'ASYNCCHIAMAINTEGRAZIONE';
        input.ContextId = caseLetturazione.Id;
        input.Fase = '';
        input.FaseSuccessiva = '';
        input.OperazioneSuccessiva = '';
        input.OrdineOperazione = '';
        input.Parametri = '1';
        input.TipoAzione = '';        
        Test.startTest();
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.Parametri = '10';
        input.TipoAzione = 'Automatico';
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        Test.stopTest();
    }

    @isTest 
    static void runEngineCondizioneTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').buildAndSave();
        AQPEngineFlow.EngineInputs input = new AQPEngineFlow.EngineInputs();
        input.Azione = 'CONDIZIONE';
        input.ContextId = caseLetturazione.Id;
        input.Fase = '';
        input.FaseSuccessiva = '';
        input.OperazioneSuccessiva = '';
        input.OrdineOperazione = '';
        input.Parametri = 'ProvinciaDaContratto';
        input.TipoAzione = 'Automatico';        
        Test.startTest();
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.Parametri = 'condizione2';
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.Parametri = 'checkAcc';
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.Parametri = 'RecuperaEsito';
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.Parametri = 'checkCaseCongiunto';
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.Parametri = 'checkNuovoAllaccio';
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.Parametri = 'checkContrattoFirmato';
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.Parametri = 'CreaUlterioriDettagliVuoto';
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.Parametri = 'CreaUlterioriDettagliDaNuovoAllaccio';
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.Parametri = 'PostiLiberiRastrelliera';
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.Parametri = 'ContrattoRastrelliera';
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.Parametri = '';
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        Test.stopTest();
    }

    @isTest 
    static void runEngineChiusuraCausaleAttesaTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').buildAndSave();
        AQPEngineFlow.EngineInputs input = new AQPEngineFlow.EngineInputs();
        input.Azione = 'CHIUSURACAUSALEATTESA';
        input.ContextId = null;
        input.Fase = '';
        input.FaseSuccessiva = '';
        input.OperazioneSuccessiva = '';
        input.OrdineOperazione = '';
        input.Parametri = '';
        input.TipoAzione = 'Automatico';        
        Test.startTest();
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.ContextId = caseLetturazione.Id;
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.Parametri = 'Attesa AQP#AQP';
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        AQP_Motivo_Attesa__c motivoAttesa = new AQP_TestDataFactory.MotivoAttesaBuilder(tassonomia.Id, AQP_Constants.MOTIVO_ATTESA_STATO_ATTIVO, 'Attesa AQP', 'AQP').buildAndSave();
        new AQP_TestDataFactory.CausaleDiAttesaBuilder(motivoAttesa.Id, caseLetturazione.Id).buildAndSave();
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        Test.stopTest();
    }

    @isTest 
    static void runEngineAvanzaAttesaTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').buildAndSave();
        AQPEngineFlow.EngineInputs input = new AQPEngineFlow.EngineInputs();
        input.Azione = 'AVANZAATTESA';
        input.ContextId = caseLetturazione.Id;
        input.Fase = '';
        input.FaseSuccessiva = '';
        input.OperazioneSuccessiva = '';
        input.OrdineOperazione = '';
        input.Parametri = '';
        input.TipoAzione = 'Automatico';        
        Test.startTest();
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        Test.stopTest();
    }

    @isTest 
    static void runEngineBloccoContrattoTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withContract(new AQP_TestDataFactory.ContractBuilder().buildAndSave().Id).buildAndSave();
        AQPEngineFlow.EngineInputs input = new AQPEngineFlow.EngineInputs();
        input.Azione = 'BLOCCOCONTRATTO';
        input.ContextId = null;
        input.Fase = '';
        input.FaseSuccessiva = '';
        input.OperazioneSuccessiva = '';
        input.OrdineOperazione = '';
        input.Parametri = 'bloccoContratto#Case#123';
        input.TipoAzione = 'Automatico'; 
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_bloccoSbloccoContratto', 'https://aqp-sap-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io', '60000', 'PATCH', '473032ba0fad468796299af8332d568e', 'F6D2dB0d2794479f8D85C508176EFa7A').buildAndSave();             
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseBloccoContratto());
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.ContextId = caseLetturazione.Id;        
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        Test.stopTest();
    }

    @isTest 
    static void runEngineSbloccoContrattoTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withContract(new AQP_TestDataFactory.ContractBuilder().buildAndSave().Id).buildAndSave();
        AQPEngineFlow.EngineInputs input = new AQPEngineFlow.EngineInputs();
        input.Azione = 'SBLOCCOCONTRATTO';
        input.ContextId = null;
        input.Fase = '';
        input.FaseSuccessiva = '';
        input.OperazioneSuccessiva = '';
        input.OrdineOperazione = '';
        input.Parametri = 'sbloccoContratto#Case#123';
        input.TipoAzione = 'Automatico';  
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_bloccoSbloccoContratto', 'https://aqp-sap-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io', '60000', 'PATCH', '473032ba0fad468796299af8332d568e', 'F6D2dB0d2794479f8D85C508176EFa7A').buildAndSave();      
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseSbloccoContratto());
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.ContextId = caseLetturazione.Id;        
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        Test.stopTest();
    }

    @isTest 
    static void runEngineBloccoFatturaBloccoContoContrattualeTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withContract(new AQP_TestDataFactory.ContractBuilder().buildAndSave().Id).buildAndSave();
        AQPEngineFlow.EngineInputs input = new AQPEngineFlow.EngineInputs();
        input.Azione = 'BLOCCOFATTURA';
        input.ContextId = null;
        input.Fase = '';
        input.FaseSuccessiva = '';
        input.OperazioneSuccessiva = '';
        input.OrdineOperazione = '';
        input.Parametri = 'sbloccoContratto#Case#123#1';
        input.TipoAzione = 'Automatico';    
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_bloccoSbloccoFatt', 'https://aqp-sap-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io', '60000', 'POST', '473032ba0fad468796299af8332d568e', 'F6D2dB0d2794479f8D85C508176EFa7A').buildAndSave();            
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseBloccoContoContrattuale());
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.ContextId = caseLetturazione.Id;        
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        caseLetturazione.AQP_Tipologia__c = 'Dilazione';
        update caseLetturazione;
        input.Parametri = 'sbloccoContratto#Case#123#2';
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        Test.stopTest();
    }

    @isTest 
    static void runEngineBloccoFatturaBloccoFatturazioneTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withContract(new AQP_TestDataFactory.ContractBuilder().buildAndSave().Id).buildAndSave();
        new AQP_TestDataFactory.FatturaBuilder(caseLetturazione.Id).buildAndSave();
        AQPEngineFlow.EngineInputs input = new AQPEngineFlow.EngineInputs();
        input.Azione = 'BLOCCOFATTURA';
        input.ContextId = null;
        input.Fase = '';
        input.FaseSuccessiva = '';
        input.OperazioneSuccessiva = '';
        input.OrdineOperazione = '';
        input.Parametri = 'sbloccoContratto#Case#123#0';
        input.TipoAzione = 'Automatico'; 
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_bloccoSbloccoFatt', 'https://aqp-sap-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io', '60000', 'POST', '473032ba0fad468796299af8332d568e', 'F6D2dB0d2794479f8D85C508176EFa7A').buildAndSave();               
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseBloccoFatturazione());
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.ContextId = caseLetturazione.Id;        
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        caseLetturazione.AQP_Tipologia__c = 'Rateizzazione';
        update caseLetturazione;
        input.Parametri = 'sbloccoContratto#Case#123#2';
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        caseLetturazione.AQP_Tipologia__c = 'Dilazione';
        update caseLetturazione;
        input.Parametri = 'sbloccoContratto#Case#123#2';
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        Test.stopTest();
    }

    @isTest 
    static void runEngineSbloccoFatturaSbloccoContoContrattualeTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withContract(new AQP_TestDataFactory.ContractBuilder().buildAndSave().Id).buildAndSave();
        AQPEngineFlow.EngineInputs input = new AQPEngineFlow.EngineInputs();
        input.Azione = 'SBLOCCOFATTURA';
        input.ContextId = null;
        input.Fase = '';
        input.FaseSuccessiva = '';
        input.OperazioneSuccessiva = '';
        input.OrdineOperazione = '';
        input.Parametri = 'sbloccoContratto#Case#123#1';
        input.TipoAzione = 'Automatico';
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_bloccoSbloccoFatt', 'https://aqp-sap-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io', '60000', 'POST', '473032ba0fad468796299af8332d568e', 'F6D2dB0d2794479f8D85C508176EFa7A').buildAndSave();        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseBloccoContoContrattuale());
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.ContextId = caseLetturazione.Id;        
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        caseLetturazione.AQP_Tipologia__c = 'Dilazione';
        update caseLetturazione;
        input.Parametri = 'sbloccoContratto#Case#123#2';
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        Test.stopTest();
    }

    @isTest 
    static void runEngineSbloccoFatturaSbloccoFatturazioneTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withContract(new AQP_TestDataFactory.ContractBuilder().buildAndSave().Id).buildAndSave();
        new AQP_TestDataFactory.FatturaBuilder(caseLetturazione.Id).buildAndSave();
        AQPEngineFlow.EngineInputs input = new AQPEngineFlow.EngineInputs();
        input.Azione = 'SBLOCCOFATTURA';
        input.ContextId = null;
        input.Fase = '';
        input.FaseSuccessiva = '';
        input.OperazioneSuccessiva = '';
        input.OrdineOperazione = '';
        input.Parametri = 'sbloccoContratto#Case#123#0';
        input.TipoAzione = 'Automatico'; 
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_bloccoSbloccoFatt', 'https://aqp-sap-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io', '60000', 'POST', '473032ba0fad468796299af8332d568e', 'F6D2dB0d2794479f8D85C508176EFa7A').buildAndSave();       
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseBloccoFatturazione());
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.ContextId = caseLetturazione.Id;        
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        caseLetturazione.AQP_Tipologia__c = 'Rateizzazione';
        update caseLetturazione;
        input.Parametri = 'sbloccoContratto#Case#123#2';
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        caseLetturazione.AQP_Tipologia__c = 'Dilazione';
        update caseLetturazione;
        input.Parametri = 'sbloccoContratto#Case#123#2';
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        Test.stopTest();
    }

    @isTest 
    static void runEngineSospendiMilestoneTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').buildAndSave();
        AQP_Motivo_Attesa__c motivoAttesa = new AQP_TestDataFactory.MotivoAttesaBuilder(tassonomia.Id, AQP_Constants.MOTIVO_ATTESA_STATO_ATTIVO, 'Attesa AQP', 'AQP').buildAndSave();
        AQP_Indicatore_Arera__c indicatore = new AQP_TestDataFactory.IndicatoreAreraBuilder('Tipizzazione').withDurata(5).withTempoNotificaScadenza(2).withBusinessHours(AQP_TestDataFactory.getBusinessHours('AQP Calendar')).withUnitaDiTempo('Giorni').buildAndSave();
        AQP_AreraMilestoneItem__c milestone = new AQP_AreraMilestoneItem__c();
        milestone.Case__c = caseLetturazione.Id;
        milestone.Indicatore_Arera__c = indicatore.Id;
        insert milestone;
        AQPEngineFlow.EngineInputs input = new AQPEngineFlow.EngineInputs();
        input.Azione = 'SOSPENDIMILESTONE';
        input.ContextId = caseLetturazione.Id;
        input.Fase = '';
        input.FaseSuccessiva = '';
        input.OperazioneSuccessiva = '';
        input.OrdineOperazione = '';
        input.Parametri = 'Tipizzazione#' + motivoAttesa.AQP_Causale__c;
        input.TipoAzione = 'Automatico';
        Test.startTest();
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.TipoAzione = 'Automatico';
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.Parametri = '';
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.ContextId = null;
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        Test.stopTest();
    }

    @isTest 
    static void runEngineSbloccaMilestoneTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').buildAndSave();
        AQP_Motivo_Attesa__c motivoAttesa = new AQP_TestDataFactory.MotivoAttesaBuilder(tassonomia.Id, AQP_Constants.MOTIVO_ATTESA_STATO_ATTIVO, 'Attesa AQP', 'AQP').buildAndSave();
        AQP_Indicatore_Arera__c indicatore = new AQP_TestDataFactory.IndicatoreAreraBuilder('Tipizzazione').withDurata(5).withTempoNotificaScadenza(2).withBusinessHours(AQP_TestDataFactory.getBusinessHours('AQP Calendar')).withUnitaDiTempo('Giorni').buildAndSave();
        AQP_AreraMilestoneItem__c milestone = new AQP_AreraMilestoneItem__c();
        milestone.Case__c = caseLetturazione.Id;
        milestone.Indicatore_Arera__c = indicatore.Id;
        milestone.AQP_Data_Sospensione__c = System.now();
        milestone.Data_Scadenza__c = System.now();
        insert milestone;
        AQPEngineFlow.EngineInputs input = new AQPEngineFlow.EngineInputs();
        input.Azione = 'SBLOCCAMILESTONE';
        input.ContextId = caseLetturazione.Id;
        input.Fase = '';
        input.FaseSuccessiva = '';
        input.OperazioneSuccessiva = '';
        input.OrdineOperazione = '';
        input.Parametri = 'Tipizzazione';
        input.TipoAzione = 'Automatico';        
        Test.startTest();
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.TipoAzione = 'Automatico';
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.Parametri = '';
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.ContextId = null;
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        Test.stopTest();
    }

    @isTest 
    static void runEngineCompletaMilestoneTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').buildAndSave();
        AQP_Motivo_Attesa__c motivoAttesa = new AQP_TestDataFactory.MotivoAttesaBuilder(tassonomia.Id, AQP_Constants.MOTIVO_ATTESA_STATO_ATTIVO, 'Attesa AQP', 'AQP').buildAndSave();
        AQP_Indicatore_Arera__c indicatore = new AQP_TestDataFactory.IndicatoreAreraBuilder('Tipizzazione').withDurata(5).withTempoNotificaScadenza(2).withBusinessHours(AQP_TestDataFactory.getBusinessHours('AQP Calendar')).withUnitaDiTempo('Giorni').buildAndSave();
        AQP_AreraMilestoneItem__c milestone = new AQP_AreraMilestoneItem__c();
        milestone.Case__c = caseLetturazione.Id;
        milestone.Indicatore_Arera__c = indicatore.Id;
        insert milestone;
        AQPEngineFlow.EngineInputs input = new AQPEngineFlow.EngineInputs();
        input.Azione = 'COMPLETAMILESTONE';
        input.ContextId = caseLetturazione.Id;
        input.Fase = '';
        input.FaseSuccessiva = '';
        input.OperazioneSuccessiva = '';
        input.OrdineOperazione = '';
        input.Parametri = 'Tipizzazione';
        input.TipoAzione = '';        
        Test.startTest();
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.TipoAzione = 'Automatico';
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.Parametri = '';
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.ContextId = null;
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        Test.stopTest();
    }

    @isTest 
    static void runEngineEstensioneMilestoneTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').buildAndSave();
        AQP_Motivo_Attesa__c motivoAttesa = new AQP_TestDataFactory.MotivoAttesaBuilder(tassonomia.Id, AQP_Constants.MOTIVO_ATTESA_STATO_ATTIVO, 'Attesa AQP', 'AQP').buildAndSave();
        AQP_Indicatore_Arera__c indicatore = new AQP_TestDataFactory.IndicatoreAreraBuilder('Tipizzazione').withDurata(5).withTempoNotificaScadenza(2).withBusinessHours(AQP_TestDataFactory.getBusinessHours('AQP Calendar')).withUnitaDiTempo('Giorni').buildAndSave();
        AQP_AreraMilestoneItem__c milestone = new AQP_AreraMilestoneItem__c();
        milestone.Case__c = caseLetturazione.Id;
        milestone.Indicatore_Arera__c = indicatore.Id;
        milestone.Data_Scadenza__c = System.now();
        insert milestone;
        AQPEngineFlow.EngineInputs input = new AQPEngineFlow.EngineInputs();
        input.Azione = 'ESTENSIONEMILESTONE';
        input.ContextId = caseLetturazione.Id;
        input.Fase = '';
        input.FaseSuccessiva = '';
        input.OperazioneSuccessiva = '';
        input.OrdineOperazione = '';
        input.Parametri = '';
        input.TipoAzione = 'Automatico';        
        Test.startTest();
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.Parametri = 'Tipizzazione#1';
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        Test.stopTest();
    }

    @isTest 
    static void runEngineCreaDocumentoTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').buildAndSave();
        AQP_Motivo_Attesa__c motivoAttesa = new AQP_TestDataFactory.MotivoAttesaBuilder(tassonomia.Id, AQP_Constants.MOTIVO_ATTESA_STATO_ATTIVO, 'Attesa AQP', 'AQP').buildAndSave();
        AQP_Indicatore_Arera__c indicatore = new AQP_TestDataFactory.IndicatoreAreraBuilder('Tipizzazione').withDurata(5).withTempoNotificaScadenza(2).withBusinessHours(AQP_TestDataFactory.getBusinessHours('AQP Calendar')).withUnitaDiTempo('Giorni').buildAndSave();
        AQP_AreraMilestoneItem__c milestone = new AQP_AreraMilestoneItem__c();
        milestone.Case__c = caseLetturazione.Id;
        milestone.Indicatore_Arera__c = indicatore.Id;
        insert milestone;
        AQPEngineFlow.EngineInputs input = new AQPEngineFlow.EngineInputs();
        input.Azione = 'CREADOCUMENTO';
        input.ContextId = caseLetturazione.Id;
        input.Fase = '';
        input.FaseSuccessiva = '';
        input.OperazioneSuccessiva = '';
        input.OrdineOperazione = '';
        input.Parametri = '';
        input.TipoAzione = 'Automatico';        
        Test.startTest();
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.Parametri = AQP_Constants.TEMPLATE_VERBALE_INST_LETT_CONTA;
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        Test.stopTest();
    }

    @isTest 
    static void runEngineChiusuraVolturaContrattoAttivoTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withContract(new AQP_TestDataFactory.ContractBuilder().buildAndSave().Id).build();
        vlocity_cmt__Premises__c premises = new vlocity_cmt__Premises__c();
        insert premises;
        vlocity_cmt__ServicePoint__c serv = new vlocity_cmt__ServicePoint__c();
        serv.vlocity_cmt__PremisesId__c = premises.Id;
        insert serv;
        caseLetturazione.AQP_Service_Point__c = serv.Id;
        insert caseLetturazione;
        /*AQP_Motivo_Attesa__c motivoAttesa = new AQP_TestDataFactory.MotivoAttesaBuilder(tassonomia.Id, AQP_Constants.MOTIVO_ATTESA_STATO_ATTIVO, 'Attesa AQP', 'AQP').buildAndSave();
        AQP_Indicatore_Arera__c indicatore = new AQP_TestDataFactory.IndicatoreAreraBuilder('Tipizzazione').withDurata(5).withTempoNotificaScadenza(2).withBusinessHours(AQP_TestDataFactory.getBusinessHours('AQP Calendar')).withUnitaDiTempo('Giorni').buildAndSave();
        AQP_AreraMilestoneItem__c milestone = new AQP_AreraMilestoneItem__c();
        milestone.Case__c = caseLetturazione.Id;
        milestone.Indicatore_Arera__c = indicatore.Id;
        insert milestone;*/
        AQPEngineFlow.EngineInputs input = new AQPEngineFlow.EngineInputs();
        input.Azione = 'CHIUSURAVOLTURA';
        input.ContextId = null;
        input.Fase = '';
        input.FaseSuccessiva = '';
        input.OperazioneSuccessiva = '';
        input.OrdineOperazione = '';
        input.Parametri = '';
        input.TipoAzione = 'Automatico';        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseCallContrattoAttivo());
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.ContextId = caseLetturazione.Id;
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        /*caseLetturazione.AQP_Iban__c = 'CH9789144829733648596';
        update caseLetturazione;
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        caseLetturazione.AQP_AccolloDebitoria__c = 'SI';
        update caseLetturazione;
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        caseLetturazione.AQP_Contract__c = null;
        update caseLetturazione;
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });*/
        Test.stopTest();
    }

    @isTest 
    static void runEngineChiusuraVolturaDomiciliazioneTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura')/*.withContract(new AQP_TestDataFactory.ContractBuilder().buildAndSave().Id)*/.build();
        vlocity_cmt__Premises__c premises = new vlocity_cmt__Premises__c();
        insert premises;
        vlocity_cmt__ServicePoint__c serv = new vlocity_cmt__ServicePoint__c();
        serv.vlocity_cmt__PremisesId__c = premises.Id;
        insert serv;
        caseLetturazione.AQP_Service_Point__c = serv.Id;
        caseLetturazione.AQP_Iban__c = 'CH9789144829733648596';
        insert caseLetturazione;
        /*AQP_Motivo_Attesa__c motivoAttesa = new AQP_TestDataFactory.MotivoAttesaBuilder(tassonomia.Id, AQP_Constants.MOTIVO_ATTESA_STATO_ATTIVO, 'Attesa AQP', 'AQP').buildAndSave();
        AQP_Indicatore_Arera__c indicatore = new AQP_TestDataFactory.IndicatoreAreraBuilder('Tipizzazione').withDurata(5).withTempoNotificaScadenza(2).withBusinessHours(AQP_TestDataFactory.getBusinessHours('AQP Calendar')).withUnitaDiTempo('Giorni').buildAndSave();
        AQP_AreraMilestoneItem__c milestone = new AQP_AreraMilestoneItem__c();
        milestone.Case__c = caseLetturazione.Id;
        milestone.Indicatore_Arera__c = indicatore.Id;
        insert milestone;*/
        AQPEngineFlow.EngineInputs input = new AQPEngineFlow.EngineInputs();
        input.Azione = 'CHIUSURAVOLTURA';
        input.ContextId = caseLetturazione.Id;
        input.Fase = '';
        input.FaseSuccessiva = '';
        input.OperazioneSuccessiva = '';
        input.OrdineOperazione = '';
        input.Parametri = '';
        input.TipoAzione = 'Automatico';        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseCallContrattoAttivo());
        //Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseDomiciliazioneEsitoOK());
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        /*caseLetturazione.AQP_Iban__c = 'CH9789144829733648596';
        update caseLetturazione;
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        caseLetturazione.AQP_AccolloDebitoria__c = 'SI';
        update caseLetturazione;
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        caseLetturazione.AQP_Contract__c = null;
        update caseLetturazione;
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });*/
        Test.stopTest();
    }

    @isTest 
    static void runEngineChiusuraVolturaAccolloDebitoriaTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').build();
        tassonomia.AQP_Record_Type_DeveloperName__c = 'Voltura';
        insert tassonomia;
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura')/*.withContract(new AQP_TestDataFactory.ContractBuilder().buildAndSave().Id)*/.build();
        vlocity_cmt__Premises__c premises = new vlocity_cmt__Premises__c();
        insert premises;
        vlocity_cmt__ServicePoint__c serv = new vlocity_cmt__ServicePoint__c();
        serv.vlocity_cmt__PremisesId__c = premises.Id;
        insert serv;
        caseLetturazione.AQP_Service_Point__c = serv.Id;
        caseLetturazione.AQP_AccolloDebitoria__c = 'NO';
        insert caseLetturazione;
        /*AQP_Motivo_Attesa__c motivoAttesa = new AQP_TestDataFactory.MotivoAttesaBuilder(tassonomia.Id, AQP_Constants.MOTIVO_ATTESA_STATO_ATTIVO, 'Attesa AQP', 'AQP').buildAndSave();
        AQP_Indicatore_Arera__c indicatore = new AQP_TestDataFactory.IndicatoreAreraBuilder('Tipizzazione').withDurata(5).withTempoNotificaScadenza(2).withBusinessHours(AQP_TestDataFactory.getBusinessHours('AQP Calendar')).withUnitaDiTempo('Giorni').buildAndSave();
        AQP_AreraMilestoneItem__c milestone = new AQP_AreraMilestoneItem__c();
        milestone.Case__c = caseLetturazione.Id;
        milestone.Indicatore_Arera__c = indicatore.Id;
        insert milestone;*/
        AQPEngineFlow.EngineInputs input = new AQPEngineFlow.EngineInputs();
        input.Azione = 'CHIUSURAVOLTURA';
        input.ContextId = caseLetturazione.Id;
        input.Fase = '';
        input.FaseSuccessiva = '';
        input.OperazioneSuccessiva = '';
        input.OrdineOperazione = '';
        input.Parametri = '';
        input.TipoAzione = 'Automatico';        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseCallContrattoAttivo());
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        /*caseLetturazione.AQP_Iban__c = 'CH9789144829733648596';
        update caseLetturazione;
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        caseLetturazione.AQP_AccolloDebitoria__c = 'SI';
        update caseLetturazione;
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        caseLetturazione.AQP_Contract__c = null;
        update caseLetturazione;
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });*/
        Test.stopTest();
    }

    @isTest 
    static void runEngineAssegnaCodaPrecedenteTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura')/*.withContract(new AQP_TestDataFactory.ContractBuilder().buildAndSave().Id)*/.build();
        caseLetturazione.AQP_OwnerId_Precedente__c = UserInfo.getUserId();
        insert caseLetturazione;
        AQPEngineFlow.EngineInputs input = new AQPEngineFlow.EngineInputs();
        input.Azione = 'ASSEGNACODAPRECEDENTE';
        input.ContextId = null;
        input.Fase = '';
        input.FaseSuccessiva = '';
        input.OperazioneSuccessiva = '';
        input.OrdineOperazione = '';
        input.Parametri = '';
        input.TipoAzione = 'Automatico';        
        Test.startTest();
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.ContextId = caseLetturazione.Id;
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        Test.stopTest();
    }

    @isTest 
    static void runEngineCreaCompletamentoDatiTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').buildAndSave();
        AQPEngineFlow.EngineInputs input = new AQPEngineFlow.EngineInputs();
        input.Azione = 'CREACOMPLETAMENTODATI';
        input.ContextId = caseLetturazione.Id;
        input.Fase = '';
        input.FaseSuccessiva = '';
        input.OperazioneSuccessiva = '';
        input.OrdineOperazione = '';
        input.Parametri = '';
        input.TipoAzione = 'Automatico';        
        Test.startTest();
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        Test.stopTest();
    }

    @isTest 
    static void runEngineRiclassificaCaseTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').buildAndSave();
        AQPEngineFlow.EngineInputs input = new AQPEngineFlow.EngineInputs();
        input.Azione = 'RICLASSIFICACASE';
        input.ContextId = caseLetturazione.Id;
        input.Fase = '';
        input.FaseSuccessiva = '';
        input.OperazioneSuccessiva = '';
        input.OrdineOperazione = '';
        input.Parametri = '';
        input.TipoAzione = 'Automatico';        
        Test.startTest();
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.Parametri = 'Letturazione#Servizi Rilevazione#Lettura#1#1';
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.Azione = 'RICLASSIFICACASECONGIUNTO';
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        Test.stopTest();
    }

    @isTest 
    static void runEngineChiudiCaseEsitoPositivoTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').buildAndSave();
        AQPEngineFlow.EngineInputs input = new AQPEngineFlow.EngineInputs();
        input.Azione = 'CHIUDICASEESITOPOSITIVO';
        input.ContextId = null;
        input.Fase = '';
        input.FaseSuccessiva = '';
        input.OperazioneSuccessiva = '';
        input.OrdineOperazione = '';
        input.Parametri = '';
        input.TipoAzione = 'Automatico';        
        Test.startTest();
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.ContextId = caseLetturazione.Id;
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.Parametri = 'Positivo';
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.Parametri = 'Positivo#Processo terminato';
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.Parametri = 'Positivo#Processo terminato#Errore';
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        Test.stopTest();
    }

    @isTest 
    static void runEngineCreaCaseTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').buildAndSave();
        AQPEngineFlow.EngineInputs input = new AQPEngineFlow.EngineInputs();
        input.Azione = 'CREACASE';
        input.ContextId = caseLetturazione.Id;
        input.Fase = '';
        input.FaseSuccessiva = '';
        input.OperazioneSuccessiva = '';
        input.OrdineOperazione = '';
        input.Parametri = '';
        input.TipoAzione = 'Automatico';        
        Test.startTest();
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.Parametri = '1#2#3#4#5';
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.Parametri = 'Letturazione#Servizi Rilevazione#Lettura#1#1';
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.Parametri = 'Letturazione#Servizi Rilevazione#Lettura#1#1#CASEFIGLIO';
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        Test.stopTest();
    }

    @isTest
    static void runEngineChiamaIntegrazioneDomiciliazioneEsitoOkTest() {
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_Domiciliazione', 'domiciliazione-bancaria', '2000', 'PATCH', '473032ba0fad468796299af8332d568e', 'F6D2dB0d2794479f8D85C508176EFa7A').buildAndSave();
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('DomiciliazioneRevoca')
            .withSommarioRichiesta('Revoca')
            .withSottoclasse('Servizi')
            .withTipoRichiesta('Domiciliazione')
            .withName('Domiciliazione - Servizi - Revoca')
            .withRecordType('AQP_Domiciliazione')
            .withDaDisattivare(true)
            .buildAndSave();
        Case caseDomiciliazione = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(tassonomia.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), tassonomia.Id)
            .withMacroCategoria('Domiciliazione')
            .withCategoria('Servizi')
            .withSottoCategoria('Revoca')
            .buildAndSave();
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
    static void runEngineChiamaIntegrazioneDomiciliazioneEsitoKoTest() {
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_Domiciliazione', 'domiciliazione-bancaria', '2000', 'PATCH', '473032ba0fad468796299af8332d568e', 'F6D2dB0d2794479f8D85C508176EFa7A').buildAndSave();
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('DomiciliazioneRevoca')
            .withSommarioRichiesta('Revoca')
            .withSottoclasse('Servizi')
            .withTipoRichiesta('Domiciliazione')
            .withName('Domiciliazione - Servizi - Revoca')
            .withRecordType('AQP_Domiciliazione')
            .withDaDisattivare(true)
            .buildAndSave();
        Case caseDomiciliazione = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(tassonomia.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), tassonomia.Id)
            .withMacroCategoria('Domiciliazione')
            .withCategoria('Servizi')
            .withSottoCategoria('Revoca')
            .buildAndSave();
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
    static void runEngineChiudiCaseConEsitoTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').buildAndSave();
        AQPEngineFlow.EngineInputs input = new AQPEngineFlow.EngineInputs();
        input.Azione = 'CHIUDICASECONEESITO';
        input.ContextId = null;
        input.Fase = '';
        input.FaseSuccessiva = '';
        input.OperazioneSuccessiva = '';
        input.OrdineOperazione = '';
        input.Parametri = '';
        input.TipoAzione = 'Automatico';        
        Test.startTest();
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.ContextId = caseLetturazione.Id;
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        input.Parametri = 'Positivo#Processo terminato';
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        Test.stopTest();
    }

    @isTest 
    static void runEngineCreaCaseEsitoGeocallTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').buildAndSave();
        AQPEngineFlow.EngineInputs input = new AQPEngineFlow.EngineInputs();
        input.Azione = 'CREACASEESITOGEOCALL';
        input.ContextId = caseLetturazione.Id;
        input.Fase = '';
        input.FaseSuccessiva = '';
        input.OperazioneSuccessiva = '';
        input.OrdineOperazione = '';
        input.Parametri = 'Letturazione#Servizi Rilevazione#Lettura#1#1';
        input.TipoAzione = 'Automatico';        
        Test.startTest();
        AQPEngineFlow.runEngine(new List<AQPEngineFlow.EngineInputs>{ input });
        Test.stopTest();
    }

    @isTest
    static void runEngineChiamaIntegrazioneCreaLavoroAQPTechTest() {
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_Domiciliazione', 'domiciliazione-bancaria', '2000', 'PATCH', '473032ba0fad468796299af8332d568e', 'F6D2dB0d2794479f8D85C508176EFa7A').buildAndSave();
        new AQP_TestDataFactory.AuthKeysAQPTechBuilder('a6x7a0000004esF', '06324204d4f64c44ad271ddfbd3cd835', '022BAEDc34504E669c54E3e2a680a6Dc').buildAndSave();
        vlocity_cmt__Premises__c premises = new vlocity_cmt__Premises__c();
        insert premises;
        vlocity_cmt__ServicePoint__c serv = new vlocity_cmt__ServicePoint__c();
        serv.vlocity_cmt__PremisesId__c = premises.Id;
        insert serv;
        vlocity_cmt__InventoryItem__c invItem = new vlocity_cmt__InventoryItem__c();
        invItem.RecordTypeId = AQP_Constants.CONTATORE_RT;
        invItem.vlocity_cmt__Status__c = AQP_Constants.CONTATORE_STATO_ATTIVO;
        invItem.vlocity_cmt__ServicePointId__c = serv.Id;
        insert invItem;
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Manutenzione Tronchi')
            .withSommarioRichiesta('Tronchi')
            .withSottoclasse('Manutenzione')
            .withTipoRichiesta('Contrattualistica')
            .withName('Contrattualistica - Manutenzione - Tronchi')
            .buildAndSave();
        Case caseDomiciliazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
            .withMacroCategoria('Contrattualistica')
            .withCategoria('Manutenzione')
            .withSottoCategoria('Tronchi')
            .withContract(new AQP_TestDataFactory.ContractBuilder().buildAndSave().Id)
            .withServicePoint(serv.Id)
            .withTipoLavorazione('Sostituzione dei misuratori degli impianti di allacciamento di utenza')
            .buildAndSave();        
        AQP_Appuntamento__c app = new AQP_Appuntamento__c();
        app.AQP_Case__c = caseDomiciliazione.Id;
        app.AQP_Stato__c = 'APERTO';
        insert app;
        Map<String, Object> args = new Map<String, Object>();
        args.put('TipoAzione', 'Automatico');
        args.put('Parametri', 'creaLavoroAQPTech#OK');
        args.put('ContextId', caseDomiciliazione.Id);
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseCreazioneLavoro());
        AQP_ApexEngineCallable engine = new AQP_ApexEngineCallable();
        engine.call('chiamaIntegrazione', args);
        Test.stopTest();
    }
}