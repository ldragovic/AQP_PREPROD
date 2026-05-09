@isTest
private with sharing class AQP_ApprovazioneLettereControllerTest {
    @TestSetup
    static void createUserTest() {
        new AQP_TestDataFactory.UserBuilder().buildAndSave();
    }
    @isTest
    static void managerControllerTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').buildAndSave();
        Task t = new Task(AQP_Azione__c = 'ApprovazioneLettera', WhatId = caseLetturazione.Id);
        insert t;
        AQP_ApprovazioneLettera__c approvazioneLettera = new AQP_TestDataFactory.ApprovazioneLetteraBuilder(caseLetturazione.Id).withStatoRichiesta('Aperto').buildAndSave();
        new AQP_TestDataFactory.AllegatiLetteraBuilder(approvazioneLettera.Id).buildAndSave();
        ContentVersion cv = new AQP_TestDataFactory.ContentVersionBuilder().buildAndSave();
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.LinkedEntityId = caseLetturazione.Id;
        cdl.Visibility = 'AllUsers';
        cdl.ShareType = 'V';
        cdl.ContentDocumentId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id LIMIT 1].ContentDocumentId;
        insert cdl;
        aQP_DocumentiArcoController.Documento doc = new aQP_DocumentiArcoController.Documento();
        doc.cartaceoConservato = '';
        doc.classeDocumento = '';
        doc.codiceCliente = '';
        doc.documentoAllegato = '';
        doc.idDocumento = '';
        doc.idFascicolo = '';
        doc.titoloDocumento = '';
        Test.startTest();
        AQP_ApprovazioneLettereController.managerController(JSON.serialize(approvazioneLettera), caseLetturazione.Id, null, JSON.serialize(new List<aQP_DocumentiArcoController.Documento>{ doc }));
        AQP_ApprovazioneLettereController.deleteRichiesta(caseLetturazione.Id, approvazioneLettera.Id, JSON.serialize(new List<aQP_DocumentiArcoController.Documento>{ doc }));
        Test.stopTest();
    }

    @isTest
    static void creaNuovaRichiestaTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withAbitato().withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withGruppoLavorazione('Direzione_Commerciale').buildAndSave();
        Task t = new Task(AQP_Azione__c = 'ApprovazioneLettera', WhatId = caseLetturazione.Id);
        insert t;
        AQP_ApprovazioneLettera__c approvazioneLettera = new AQP_TestDataFactory.ApprovazioneLetteraBuilder(caseLetturazione.Id).withStatoRichiesta('Annullata').buildAndSave();
        AQP_ApprovazioneLettera__c approvazioneLetteraToDelete = new AQP_TestDataFactory.ApprovazioneLetteraBuilder(caseLetturazione.Id).withStatoRichiesta('Aperto').buildAndSave();
        AQP_Allegati_Lettera__c allegatiLettera = new AQP_TestDataFactory.AllegatiLetteraBuilder(approvazioneLettera.Id).buildAndSave();
        AQP_Allegati_Lettera__c allegatiLetteraToDelete = new AQP_TestDataFactory.AllegatiLetteraBuilder(approvazioneLetteraToDelete.Id).buildAndSave();
        ContentVersion cv = new AQP_TestDataFactory.ContentVersionBuilder().buildAndSave();
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.LinkedEntityId = caseLetturazione.Id;
        cdl.Visibility = 'AllUsers';
        cdl.ShareType = 'V';
        cdl.ContentDocumentId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id LIMIT 1].ContentDocumentId;
        insert cdl;
        aQP_DocumentiArcoController.Documento doc = new aQP_DocumentiArcoController.Documento();
        doc.cartaceoConservato = '';
        doc.classeDocumento = '';
        doc.codiceCliente = '';
        doc.documentoAllegato = '';
        doc.idDocumento = '';
        doc.idFascicolo = '';
        doc.titoloDocumento = '';
        allegatiLettera.Id = null;
        AQP_Approvatori__c x = new AQP_Approvatori__c();
        x.Name = '1';
        x.AQP_Gruppo__c = 'Direzione Commerciale';
        x.AQP_Primario__c = UserInfo.getUserId();
        x.AQP_Provincia__c = 'Foggia';
        insert x;

        x = new AQP_Approvatori__c();
        x.Name = '2';
        x.AQP_Gruppo__c = 'Direzione_Commerciale';
        x.AQP_Primario__c = UserInfo.getUserId();
        x.AQP_Provincia__c = 'Foggia';
        insert x;
        AQP_ApprovazioneLettereController.creaNuovaRichiesta(caseLetturazione.Id, JSON.serialize(new List<aQP_DocumentiArcoController.Documento>{ doc }));
        AQP_ApprovazioneLettereController.save(JSON.serialize(approvazioneLettera), JSON.serialize(new List<AQP_Allegati_Lettera__c>{ allegatiLetteraToDelete }), JSON.serialize(new List<AQP_Allegati_Lettera__c>{ allegatiLettera }), null);
    }

    @isTest
    static void mandaInApprovazioneTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withGruppoLavorazione('Direzione_Commerciale').withOwner(UserInfo.getUserId()).buildAndSave();
        Task t = new Task(AQP_Azione__c = 'ApprovazioneLettera', WhatId = caseLetturazione.Id);
        insert t;
        AQP_ApprovazioneLettera__c approvazioneLettera = new AQP_TestDataFactory.ApprovazioneLetteraBuilder(caseLetturazione.Id).withStatoRichiesta('Annullata').withModalitaInvioAllegati('Postalizzatore').withApprovatore(UserInfo.getUserId()).buildAndSave();
        AQP_ApprovazioneLettera__c approvazioneLetteraToDelete = new AQP_TestDataFactory.ApprovazioneLetteraBuilder(caseLetturazione.Id).withStatoRichiesta('Aperto').buildAndSave();
        AQP_Allegati_Lettera__c allegatiLettera = new AQP_TestDataFactory.AllegatiLetteraBuilder(approvazioneLettera.Id).buildAndSave();
        AQP_Allegati_Lettera__c allegatiLetteraToDelete = new AQP_TestDataFactory.AllegatiLetteraBuilder(approvazioneLetteraToDelete.Id).buildAndSave();
        ContentVersion cv = new AQP_TestDataFactory.ContentVersionBuilder().buildAndSave();
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.LinkedEntityId = caseLetturazione.Id;
        cdl.Visibility = 'AllUsers';
        cdl.ShareType = 'V';
        cdl.ContentDocumentId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id LIMIT 1].ContentDocumentId;
        insert cdl;
        aQP_DocumentiArcoController.Documento doc = new aQP_DocumentiArcoController.Documento();
        doc.cartaceoConservato = '';
        doc.classeDocumento = '';
        doc.codiceCliente = '';
        doc.documentoAllegato = '';
        doc.idDocumento = '';
        doc.idFascicolo = '';
        doc.titoloDocumento = '';
        allegatiLettera.Id = null;
        System.runAs(new User(Id = [SELECT Id FROM User WHERE Username = 'pippo_pluto@test.com' LIMIT 1].Id)) {
            Test.startTest();
            Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.AQP_DeleteFile());
            AQP_ApprovazioneLettereController.mandaInApprovazione(caseLetturazione.Id, JSON.serialize(approvazioneLettera), JSON.serialize(new List<aQP_DocumentiArcoController.Documento>{ doc }));
            test.stopTest();
            //AQP_ApprovazioneLettereController.signDocumentGeneration(caseLetturazione.Id, approvazioneLettera.Id, JSON.serialize(new List<aQP_DocumentiArcoController.Documento>{ doc }));
        }
    }

    @isTest
    static void getDocumentsTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withGruppoLavorazione('Direzione_Commerciale').withOwner(UserInfo.getUserId()).buildAndSave();
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_Arco', 'https://aqp-sf-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io/api/elencoFascicoli?caseNumber=', '30000', 'GET', '6e23fca2c27a4415a78271d466094c06', 'E4e2B321A0FC4e65a1B033c9010901Be').buildAndSave();
        Test.startTest();
        Continuation continuationTest = (Continuation) aQP_DocumentiArcoController.getDocuments(caseLetturazione.Id);
        HttpRequest req = new HTTPRequest();
        req.setEndpoint('elencoFascicoli');
        //aQP_DocumentiArcoController.continuationLabel = 'asyncGetDocument';
        Test.setContinuationResponse('asyncGetDocument', new MockHttpResponseGenerator.MockResponseDocumentiArco().respond(req));
        aQP_DocumentiArcoController.asyncGetDocument(new List<String>{ 'asyncGetDocument' }, null);
        aQP_DocumentiArcoController.getInfo(caseLetturazione.Id);
        Test.stopTest();
    }

    @isTest
    static void signDocumentGenerationTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withGruppoLavorazione('Direzione_Commerciale').withOwner(UserInfo.getUserId()).buildAndSave();
        Task t = new Task(AQP_Azione__c = 'ApprovazioneLettera', WhatId = caseLetturazione.Id);
        insert t;
        AQP_ApprovazioneLettera__c approvazioneLettera = new AQP_TestDataFactory.ApprovazioneLetteraBuilder(caseLetturazione.Id).withStatoRichiesta('Annullata').withModalitaInvioAllegati('Postalizzatore').withApprovatore(UserInfo.getUserId()).buildAndSave();
        AQP_ApprovazioneLettera__c approvazioneLetteraToDelete = new AQP_TestDataFactory.ApprovazioneLetteraBuilder(caseLetturazione.Id).withStatoRichiesta('Aperto').buildAndSave();
        AQP_Allegati_Lettera__c allegatiLettera = new AQP_TestDataFactory.AllegatiLetteraBuilder(approvazioneLettera.Id).buildAndSave();
        AQP_Allegati_Lettera__c allegatiLetteraToDelete = new AQP_TestDataFactory.AllegatiLetteraBuilder(approvazioneLetteraToDelete.Id).buildAndSave();
        ContentVersion cv = new AQP_TestDataFactory.ContentVersionBuilder().buildAndSave();
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.LinkedEntityId = caseLetturazione.Id;
        cdl.Visibility = 'AllUsers';
        cdl.ShareType = 'V';
        cdl.ContentDocumentId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id LIMIT 1].ContentDocumentId;
        insert cdl;
        aQP_DocumentiArcoController.Documento doc = new aQP_DocumentiArcoController.Documento();
        doc.cartaceoConservato = '';
        doc.classeDocumento = '';
        doc.codiceCliente = '';
        doc.documentoAllegato = '';
        doc.idDocumento = '';
        doc.idFascicolo = '';
        doc.titoloDocumento = '';
        allegatiLettera.Id = null;
        AQP_Approvatori__c approv = new AQP_Approvatori__c();
        approv.Name = 'Approvatore Test';
        approv.AQP_Primario__c = [SELECT Id FROM User WHERE Username = 'pippo_pluto@test.com' LIMIT 1].Id;
        approv.AQP_Gruppo__c = 'Direzione_Commerciale';
        approv.AQP_Provincia__c = 'Napoli';
        insert approv;
        Test.startTest();
        AQP_ApprovazioneLettereController.signDocumentGeneration(caseLetturazione.Id, approvazioneLettera.Id, JSON.serialize(new List<aQP_DocumentiArcoController.Documento>{ doc }), approv.AQP_Primario__c);
        AQP_ApprovazioneLettereController.GetDataWRP wrp = new AQP_ApprovazioneLettereController.GetDataWRP();
        wrp.allegatiARCO = null;
        wrp.customer = null;
        AQP_ApprovazioneLettereController.responseSave save = new AQP_ApprovazioneLettereController.responseSave();
        save.esito = null;
        save.resultSaveFile = null;
        save.resultSaveAll = null;
        Test.stopTest();
    }

    @isTest
    static void testDocumentiArco() {
        Test.startTest();
        AQP_Integrazioni__c integrazioneTest = new AQP_Integrazioni__c(Name = 'AQP_GetDocumento_Arco', AQP_Path__c = 'https://example.com/api', AQP_Method__c = 'POST', AQP_Client_Id__c = 'your_client_id', AQP_Client_Secret__c = 'your_client_secret');
        insert integrazioneTest;
        try {
            aQP_DocumentiArcoController.isCommunityUser('System Admin');
            aQP_DocumentiArcoController.getDocumentoArco('123', '123');
        } catch (Exception e) {
        }
        Test.stopTest();
    }
}