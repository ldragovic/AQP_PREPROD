@isTest
private class AQP_WFSap_AttivitaPreventivazioneTest {
    @TestSetup
    static void makeData() {
        AQP_Integrazioni__c integrazioneTest1 = new AQP_Integrazioni__c(Name = 'AQP_InstalloEseguito', AQP_Path__c = 'https://example.com/api', AQP_Method__c = 'POST', AQP_Client_Id__c = 'your_client_id', AQP_Client_Secret__c = 'your_client_secret');
        AQP_Integrazioni__c integrazioneTest2 = new AQP_Integrazioni__c(Name = 'AQP_AttivitaPreventivazione', AQP_Path__c = 'https://example.com/api', AQP_Method__c = 'POST', AQP_Client_Id__c = 'your_client_id', AQP_Client_Secret__c = 'your_client_secret');
        AQP_Integrazioni__c integrazioneTest3 = new AQP_Integrazioni__c(Name = 'AQP_PredisposizioneInstallo', AQP_Path__c = 'https://example.com/api', AQP_Method__c = 'POST', AQP_Client_Id__c = 'your_client_id', AQP_Client_Secret__c = 'your_client_secret');
        insert (new List<AQP_Integrazioni__c>{ integrazioneTest1, integrazioneTest2, integrazioneTest3 });
    }

    //Nuovo Contratto
    @isTest
    static void wfSapCreaZCOCRequestPreparationTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withProcesso(AQP_Constants.NOME_PROCESSO_NUOVO_CONTRATTO).buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseWorkflowSapZOC());
        AQP_WFSap_AttivitaPreventivazione.createAllRequest(caseLetturazione.Id, 'wfSapCreaZCOC');
        Test.stopTest();
    }

    @isTest
    static void wfSapContrattoRequestPreparationTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withProcesso(AQP_Constants.NOME_PROCESSO_NUOVO_CONTRATTO).buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseWorkflowSapZOC());
        AQP_WFSap_AttivitaPreventivazione.createAllRequest(caseLetturazione.Id, 'wfSapContratto');
        Test.stopTest();
    }

    //Nuovo Allaccio
    @isTest
    static void wfSAPOffPrevRequestPreparationTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withProcesso(AQP_Constants.NOME_PROCESSO_NUOVO_ALLACCIO).buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseWorkflowSapZOC());
        AQP_WFSap_AttivitaPreventivazione.createAllRequest(caseLetturazione.Id, 'wfSAPOffPrev');
        Test.stopTest();
    }

    @isTest
    static void wfSAPPrevOdvMavRequestPreparationTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withProcesso(AQP_Constants.NOME_PROCESSO_NUOVO_ALLACCIO).buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseWorkflowSapZOC());
        AQP_WFSap_AttivitaPreventivazione.createAllRequest(caseLetturazione.Id, 'wfSAPPrevOdvMav');
        Test.stopTest();
    }

    //Innovazione Voltura
    @isTest
    static void wfSapCreaZCOCRequestPreparationTest_InnovazioneVoltura() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withProcesso(AQP_Constants.NOME_PROCESSO_INNOVAZIONE_VOLTURA).buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseWorkflowSapZOC());
        AQP_WFSap_AttivitaPreventivazione.createAllRequest(caseLetturazione.Id, 'wfSapCreaZCOC');
        Test.stopTest();
    }

    @isTest
    static void wfSapContrattoRequestPreparationTest_InnovazioneVoltura() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withProcesso(AQP_Constants.NOME_PROCESSO_INNOVAZIONE_VOLTURA).buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseWorkflowSapZOC());
        AQP_WFSap_AttivitaPreventivazione.createAllRequest(caseLetturazione.Id, 'wfSapContratto');
        Test.stopTest();
    }

    @isTest
    static void wfSAPOffPrevRequestPreparationTest_InnovazioneVoltura() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withProcesso(AQP_Constants.NOME_PROCESSO_INNOVAZIONE_VOLTURA).buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseWorkflowSapZOC());
        AQP_WFSap_AttivitaPreventivazione.createAllRequest(caseLetturazione.Id, 'wfSAPOffPrev');
        Test.stopTest();
    }

    @isTest
    static void wfSAPPrevOdvMavRequestPreparationTest_InnovazioneVoltura() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withProcesso(AQP_Constants.NOME_PROCESSO_INNOVAZIONE_VOLTURA).buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseWorkflowSapZOC());
        AQP_WFSap_AttivitaPreventivazione.createAllRequest(caseLetturazione.Id, 'wfSAPPrevOdvMav');
        Test.stopTest();
    }

    //Innovazione Preventivo
    @isTest
    static void wfSapCreaZCOCRequestPreparationTest_InnovazionePreventivo() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withProcesso(AQP_Constants.NOME_PROCESSO_INNOVAZIONE_PREVENTIVO).buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseWorkflowSapZOC());
        AQP_WFSap_AttivitaPreventivazione.createAllRequest(caseLetturazione.Id, 'wfSapCreaZCOC');
        Test.stopTest();
    }

    @isTest
    static void wfSapContrattoRequestPreparationTest_InnovazionePreventivo() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withProcesso(AQP_Constants.NOME_PROCESSO_INNOVAZIONE_PREVENTIVO).buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseWorkflowSapZOC());
        AQP_WFSap_AttivitaPreventivazione.createAllRequest(caseLetturazione.Id, 'wfSapContratto');
        Test.stopTest();
    }

    @isTest
    static void wfSAPOffPrevRequestPreparationTest_InnovazionePreventivo() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withProcesso(AQP_Constants.NOME_PROCESSO_INNOVAZIONE_PREVENTIVO).buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseWorkflowSapZOC());
        AQP_WFSap_AttivitaPreventivazione.createAllRequest(caseLetturazione.Id, 'wfSAPOffPrev');
        Test.stopTest();
    }

    @isTest
    static void wfSAPPrevOdvMavRequestPreparationTest_InnovazionePreventivo() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withProcesso(AQP_Constants.NOME_PROCESSO_INNOVAZIONE_PREVENTIVO).buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseWorkflowSapZOC());
        AQP_WFSap_AttivitaPreventivazione.createAllRequest(caseLetturazione.Id, 'wfSAPPrevOdvMav');
        Test.stopTest();
    }

    //Innovazione Senza Preventivo
    @isTest
    static void wfSapCreaZCOCRequestPreparationTest_InnovazioneSenzaPreventivo() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withProcesso(AQP_Constants.NOME_PROCESSO_INNOVAZIONE_SENZA_PREVENTIVO).buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseWorkflowSapZOC());
        AQP_WFSap_AttivitaPreventivazione.createAllRequest(caseLetturazione.Id, 'wfSapCreaZCOC');
        Test.stopTest();
    }

    @isTest
    static void wfSapContrattoRequestPreparationTest_InnovazioneSenzaPreventivo() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withProcesso(AQP_Constants.NOME_PROCESSO_INNOVAZIONE_SENZA_PREVENTIVO).buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseWorkflowSapZOC());
        AQP_WFSap_AttivitaPreventivazione.createAllRequest(caseLetturazione.Id, 'wfSapContratto');
        Test.stopTest();
    }

    @isTest
    static void wfSAPOffPrevRequestPreparationTest_InnovazioneSenzaPreventivo() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withProcesso(AQP_Constants.NOME_PROCESSO_INNOVAZIONE_SENZA_PREVENTIVO).buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseWorkflowSapZOC());
        AQP_WFSap_AttivitaPreventivazione.createAllRequest(caseLetturazione.Id, 'wfSAPOffPrev');
        Test.stopTest();
    }

    @isTest
    static void wfSAPPrevOdvMavRequestPreparationTest_InnovazioneSenzaPreventivo() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withProcesso(AQP_Constants.NOME_PROCESSO_INNOVAZIONE_SENZA_PREVENTIVO).buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseWorkflowSapZOC());
        AQP_WFSap_AttivitaPreventivazione.createAllRequest(caseLetturazione.Id, 'wfSAPPrevOdvMav');
        Test.stopTest();
    }
}