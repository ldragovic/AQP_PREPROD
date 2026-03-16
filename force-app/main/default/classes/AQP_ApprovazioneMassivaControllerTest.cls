@isTest
private with sharing class AQP_ApprovazioneMassivaControllerTest {
    @TestSetup
    static void makeData(){
        AQP_Approvatori__c appr = new AQP_Approvatori__c();
        appr.Name = 'Direzione Commerciale';
        appr.AQP_Primario__c = UserInfo.getUserId();
        appr.AQP_Provincia__c = 'Lecce';
        appr.AQP_Gruppo__c = 'Direzione Commerciale';
        insert appr;
    }

    @isTest
    static void construcotrTestWithStatoApprovataAndApprovaInvia() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').withRecordTypeUlterioriDettagli('AQP_Ulteriori_Dettagli_Rec_Type').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withContract(new AQP_TestDataFactory.ContractBuilder().buildAndSave().Id).buildAndSave();
        List<AQP_ApprovazioneLettera__c> listApprovazioneLettera = new List<AQP_ApprovazioneLettera__c>{ new AQP_TestDataFactory.ApprovazioneLetteraBuilder(caseLetturazione.Id).withApprovatoreAlternativo(UserInfo.getUserId()).withStatoRichiesta('Approvata').withModalitaInvioAllegati('PEC').buildAndSave(), new AQP_TestDataFactory.ApprovazioneLetteraBuilder(caseLetturazione.Id).withApprovatore(UserInfo.getUserId()).withStatoRichiesta('Approvata').withModalitaInvioAllegati('Postalizzatore').buildAndSave() };
        Id template = new AQP_TestDataFactory.VlocityDocumentTemplate(AQP_Constants.TEMPLATE_VERBALE_INST_LETT_CONTA).buildAndSave().Id;
        ContentVersion cvApprovatoreAltrnativo = new AQP_TestDataFactory.ContentVersionBuilder().buildAndSave();
        String contentIdApprovatoreAlternativo = [SELECT ContentId__c FROM ContentVersion WHERE Id = :cvApprovatoreAltrnativo.Id LIMIT 1].ContentId__c;
        new AQP_TestDataFactory.DettagliDocumentGenerationBuilder().withReferenceObject(caseLetturazione.Id).withContentId(contentIdApprovatoreAlternativo).withTemplateId(template).withTitle('Test').withContextId(listApprovazioneLettera.get(0).Id).buildAndSave();
        new AQP_TestDataFactory.AllegatiLetteraBuilder(listApprovazioneLettera.get(0).Id).withContentId(contentIdApprovatoreAlternativo).withIdContentVersion(contentIdApprovatoreAlternativo).buildAndSave();

        ContentVersion cvApprovatore = new AQP_TestDataFactory.ContentVersionBuilder().buildAndSave();
        String contentIdApprovatore = [SELECT ContentId__c FROM ContentVersion WHERE Id = :cvApprovatore.Id LIMIT 1].ContentId__c;
        new AQP_TestDataFactory.DettagliDocumentGenerationBuilder().withReferenceObject(caseLetturazione.Id).withContentId(contentIdApprovatore).withTemplateId(template).withTitle('Test').withContextId(listApprovazioneLettera.get(1).Id).buildAndSave();
        new AQP_TestDataFactory.AllegatiLetteraBuilder(listApprovazioneLettera.get(1).Id).withContentId(contentIdApprovatore).withIdContentVersion(contentIdApprovatore).buildAndSave();
        Test.startTest();
        Test.setCurrentPage(Page.AQP_ApprovazioneMassiva);
        ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(listApprovazioneLettera);
        stdSetController.setSelected(listApprovazioneLettera);
        AQP_ApprovazioneMassivaController ext = new AQP_ApprovazioneMassivaController(stdSetController);
        ext.approvaInvia();
        Test.stopTest();
        System.assertEquals(true, ext.isApprovatore, 'Test Ok');
    }

    @isTest
    static void construcotrTestWithStatoApprovataAndInvia() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').withRecordTypeUlterioriDettagli('AQP_Ulteriori_Dettagli_Rec_Type').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withContract(new AQP_TestDataFactory.ContractBuilder().buildAndSave().Id).buildAndSave();
        List<AQP_ApprovazioneLettera__c> listApprovazioneLettera = new List<AQP_ApprovazioneLettera__c>{ new AQP_TestDataFactory.ApprovazioneLetteraBuilder(caseLetturazione.Id).withApprovatoreAlternativo(UserInfo.getUserId()).withStatoRichiesta('Approvata').withModalitaInvioAllegati('PEC').buildAndSave(), new AQP_TestDataFactory.ApprovazioneLetteraBuilder(caseLetturazione.Id).withApprovatore(UserInfo.getUserId()).withStatoRichiesta('Approvata').withModalitaInvioAllegati('Postalizzatore').buildAndSave() };
        ContentVersion cvApprovatoreAltrnativo = new AQP_TestDataFactory.ContentVersionBuilder().buildAndSave();
        String contentIdApprovatoreAlternativo = [SELECT ContentId__c FROM ContentVersion WHERE Id = :cvApprovatoreAltrnativo.Id LIMIT 1].ContentId__c;
        new AQP_TestDataFactory.DettagliDocumentGenerationBuilder().withReferenceObject(caseLetturazione.Id).buildAndSave();
        new AQP_TestDataFactory.AllegatiLetteraBuilder(listApprovazioneLettera.get(0).Id).withContentId(contentIdApprovatoreAlternativo).withIdContentVersion(contentIdApprovatoreAlternativo).buildAndSave();

        ContentVersion cvApprovatore = new AQP_TestDataFactory.ContentVersionBuilder().buildAndSave();
        String contentIdApprovatore = [SELECT ContentId__c FROM ContentVersion WHERE Id = :cvApprovatore.Id LIMIT 1].ContentId__c;
        new AQP_TestDataFactory.DettagliDocumentGenerationBuilder().withReferenceObject(caseLetturazione.Id).buildAndSave();
        new AQP_TestDataFactory.AllegatiLetteraBuilder(listApprovazioneLettera.get(1).Id).withContentId(contentIdApprovatore).withIdContentVersion(contentIdApprovatore).buildAndSave();
        Test.startTest();
        Test.setCurrentPage(Page.AQP_ApprovazioneMassiva);
        ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(listApprovazioneLettera);
        stdSetController.setSelected(listApprovazioneLettera);
        AQP_ApprovazioneMassivaController ext = new AQP_ApprovazioneMassivaController(stdSetController);
        ext.invia();
        Test.stopTest();
        System.assertEquals(true, ext.isApprovatore, 'Test Ok');
    }

    @isTest
    static void construcotrTestWithStatoApprovataAndApprova() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').withRecordTypeUlterioriDettagli('AQP_Ulteriori_Dettagli_Rec_Type').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withContract(new AQP_TestDataFactory.ContractBuilder().buildAndSave().Id).buildAndSave();
        List<AQP_ApprovazioneLettera__c> listApprovazioneLettera = new List<AQP_ApprovazioneLettera__c>{ new AQP_TestDataFactory.ApprovazioneLetteraBuilder(caseLetturazione.Id).withApprovatoreAlternativo(UserInfo.getUserId()).withStatoRichiesta('Approvata').withModalitaInvioAllegati('PEC').buildAndSave(), new AQP_TestDataFactory.ApprovazioneLetteraBuilder(caseLetturazione.Id).withApprovatore(UserInfo.getUserId()).withStatoRichiesta('Approvata').withModalitaInvioAllegati('Postalizzatore').buildAndSave() };
        ContentVersion cvApprovatoreAltrnativo = new AQP_TestDataFactory.ContentVersionBuilder().buildAndSave();
        String contentIdApprovatoreAlternativo = [SELECT ContentId__c FROM ContentVersion WHERE Id = :cvApprovatoreAltrnativo.Id LIMIT 1].ContentId__c;
        new AQP_TestDataFactory.DettagliDocumentGenerationBuilder().withReferenceObject(caseLetturazione.Id).buildAndSave();
        new AQP_TestDataFactory.AllegatiLetteraBuilder(listApprovazioneLettera.get(0).Id).withContentId(contentIdApprovatoreAlternativo).withIdContentVersion(contentIdApprovatoreAlternativo).buildAndSave();

        ContentVersion cvApprovatore = new AQP_TestDataFactory.ContentVersionBuilder().buildAndSave();
        String contentIdApprovatore = [SELECT ContentId__c FROM ContentVersion WHERE Id = :cvApprovatore.Id LIMIT 1].ContentId__c;
        new AQP_TestDataFactory.DettagliDocumentGenerationBuilder().withReferenceObject(caseLetturazione.Id).buildAndSave();
        new AQP_TestDataFactory.AllegatiLetteraBuilder(listApprovazioneLettera.get(1).Id).withContentId(contentIdApprovatore).withIdContentVersion(contentIdApprovatore).buildAndSave();
        Test.startTest();
        Test.setCurrentPage(Page.AQP_ApprovazioneMassiva);
        ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(listApprovazioneLettera);
        stdSetController.setSelected(listApprovazioneLettera);
        AQP_ApprovazioneMassivaController ext = new AQP_ApprovazioneMassivaController(stdSetController);
        ext.approva();
        Test.stopTest();
        System.assertEquals(true, ext.isApprovatore, 'Test Ok');
    }

    @isTest
    static void construcotrTestNoStatoApprovata() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').withRecordTypeUlterioriDettagli('AQP_Ulteriori_Dettagli_Rec_Type').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withContract(new AQP_TestDataFactory.ContractBuilder().buildAndSave().Id).buildAndSave();
        List<AQP_ApprovazioneLettera__c> listApprovazioneLettera = new List<AQP_ApprovazioneLettera__c>{ new AQP_TestDataFactory.ApprovazioneLetteraBuilder(caseLetturazione.Id).buildAndSave() };
        Test.startTest();
        Test.setCurrentPage(Page.AQP_ApprovazioneMassiva);
        ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(listApprovazioneLettera);
        stdSetController.setSelected(listApprovazioneLettera);
        AQP_ApprovazioneMassivaController ext = new AQP_ApprovazioneMassivaController(stdSetController);
        ext.invia();
        ext.closePopup();
        Test.stopTest();
        System.assertEquals('Non sei un approvatore', ext.errorModalMessagge, 'Test Ok');
    }

    @isTest
    static void constructorNoData() {
        Test.startTest();
        Test.setCurrentPage(Page.AQP_ApprovazioneMassiva);
        ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(new List<AQP_ApprovazioneLettera__c>());
        stdSetController.setSelected(new List<AQP_ApprovazioneLettera__c>());
        AQP_ApprovazioneMassivaController ext = new AQP_ApprovazioneMassivaController(stdSetController);
        Test.stopTest();
        System.assertEquals('Errore Selezionare almeno una lettera da approvare per poter proseguire', ext.errorModalMessagge, 'Test Ok');
    }

    @isTest
    static void beforeUpdateUlterioriDettagliTriggerHandler() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').withRecordTypeUlterioriDettagli('AQP_Ulteriori_Dettagli_Rec_Type').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withContract(new AQP_TestDataFactory.ContractBuilder().buildAndSave().Id).buildAndSave();
        //AQP_Ulteriori_Dettagli__c ultDett = new AQP_TestDataFactory.UlterioriDettagliBuilder(caseLetturazione.Id).buildAndSave();
        Test.startTest();
        AQP_Ulteriori_Dettagli__c ultDett = [SELECT Id FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c = :caseLetturazione.Id];
        ultDett.AQP_Stato__c = 'Chiuso';
        //ultDett.AQP_Comune__c = 'Napoli';
        update ultDett;
        Test.stopTest();
    }

    @isTest
    static void executeBatchFirmaDocument() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').withRecordTypeUlterioriDettagli('AQP_Ulteriori_Dettagli_Rec_Type').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withContract(new AQP_TestDataFactory.ContractBuilder().buildAndSave().Id).buildAndSave();
        List<AQP_ApprovazioneLettera__c> listApprovazioneLettera = new List<AQP_ApprovazioneLettera__c>{ new AQP_TestDataFactory.ApprovazioneLetteraBuilder(caseLetturazione.Id).withApprovatoreAlternativo(UserInfo.getUserId()).withStatoRichiesta('Firma Documenti In Corso').withModalitaInvioAllegati('PEC').buildAndSave(), new AQP_TestDataFactory.ApprovazioneLetteraBuilder(caseLetturazione.Id).withApprovatore(UserInfo.getUserId()).withStatoRichiesta('Firma Documenti In Corso').withModalitaInvioAllegati('Postalizzatore').buildAndSave() };
        Id template = new AQP_TestDataFactory.VlocityDocumentTemplate(AQP_Constants.TEMPLATE_VERBALE_INST_LETT_CONTA).buildAndSave().Id;
        ContentVersion cvApprovatoreAltrnativo = new AQP_TestDataFactory.ContentVersionBuilder().buildAndSave();
        String contentIdApprovatoreAlternativo = [SELECT ContentId__c FROM ContentVersion WHERE Id = :cvApprovatoreAltrnativo.Id LIMIT 1].ContentId__c;
        new AQP_TestDataFactory.DettagliDocumentGenerationBuilder().withReferenceObject(caseLetturazione.Id).withContentId(contentIdApprovatoreAlternativo).withTemplateId(template).withTitle('Test').withContextId(listApprovazioneLettera.get(0).Id).buildAndSave();
        new AQP_TestDataFactory.AllegatiLetteraBuilder(listApprovazioneLettera.get(0).Id).withContentId(contentIdApprovatoreAlternativo).withIdContentVersion(contentIdApprovatoreAlternativo).buildAndSave();

        ContentVersion cvApprovatore = new AQP_TestDataFactory.ContentVersionBuilder().buildAndSave();
        String contentIdApprovatore = [SELECT ContentId__c FROM ContentVersion WHERE Id = :cvApprovatore.Id LIMIT 1].ContentId__c;
        new AQP_TestDataFactory.DettagliDocumentGenerationBuilder().withReferenceObject(caseLetturazione.Id).withContentId(contentIdApprovatore).withTemplateId(template).withTitle('Test').withContextId(listApprovazioneLettera.get(1).Id).buildAndSave();
        new AQP_TestDataFactory.AllegatiLetteraBuilder(listApprovazioneLettera.get(1).Id).withContentId(contentIdApprovatore).withIdContentVersion(contentIdApprovatore).buildAndSave();
        new AQP_TestDataFactory.ComunicazioniBuilder(caseLetturazione.Id).withStato('Bozza').buildAndSave();
        Test.startTest();
        /*Test.setCurrentPage(Page.AQP_ApprovazioneMassiva);
        ApexPages.StandardSetController stdSetController = new ApexPages.StandardSetController(listApprovazioneLettera);
        stdSetController.setSelected(listApprovazioneLettera);
        AQP_ApprovazioneMassivaController ext = new AQP_ApprovazioneMassivaController(stdSetController);
        ext.approvaInvia();*/
        Database.executeBatch(new AQP_ApprovazioneFirmaDocument_Batch(new List<String>{ caseLetturazione.Id }));
        Test.stopTest();        
        //System.assertEquals(true, ext.isApprovatore, 'Test Ok');
    }
}