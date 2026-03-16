@isTest
private with sharing class AQP_DettagliDocGenerationTriggerHdlTest {
    @isTest
    static void handleAfterUpdateTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Letturazione')
            .withSommarioRichiesta('Lettura')
            .withSottoclasse('Servizi Rilevazione')
            .withTipoRichiesta('Letturazione')
            .withVerbale('Verbale Installazione Lettura Contatore')
            .withName('Letturazione - Servizi Rilevazione - Lettura')
            .withRecordTypeUlterioriDettagli('AQP_Ulteriori_Dettagli_Rec_Type')
            .buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
            .withMacroCategoria('Letturazione')
            .withCategoria('Servizi Rilevazione')
            .withSottoCategoria('Lettura')
            .withContract(new AQP_TestDataFactory.ContractBuilder().buildAndSave().Id)
            .buildAndSave();
        ContentVersion cv = new AQP_TestDataFactory.ContentVersionBuilder().buildAndSave();
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.LinkedEntityId = caseLetturazione.Id;
        cdl.Visibility = 'AllUsers';
        cdl.ShareType = 'V';
        cdl.ContentDocumentId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id LIMIT 1].ContentDocumentId;
        insert cdl;
        String contentId = [SELECT ContentId__c FROM ContentVersion WHERE Id = :cv.Id LIMIT 1].ContentId__c;
        AQP_DettagliDocumentGeneration__c doc = new AQP_TestDataFactory.DettagliDocumentGenerationBuilder().withReferenceObject(caseLetturazione.Id).buildAndSave();
        AQP_ApprovazioneLettera__c approvazioneLettera = new AQP_TestDataFactory.ApprovazioneLetteraBuilder(caseLetturazione.Id).withStatoRIchiesta('Approvata').buildAndSave();
        AQP_Allegati_Lettera__c allegatiLettera = new AQP_TestDataFactory.AllegatiLetteraBuilder(approvazioneLettera.Id).withContentId(contentId).withIdContentVersion(contentId).buildAndSave();
        AQP_Comunicazioni__c comunicazioni = new AQP_TestDataFactory.ComunicazioniBuilder(caseLetturazione.Id).withStato('Da Inviare').buildAndSave();
        Test.startTest();
        doc.AQP_Stato__c = null;
        doc.ContentId_From_Allegati__c = contentId;
        doc.ContentId__c = contentId;
        update doc;
        Test.stopTest();
    }
}