@isTest
private class AQP_VerbaleInstallLettContTriggHdlrTest {
    @isTest
    static void handleAfterUpdateTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').buildAndSave();
        vlocity_cmt__DocumentTemplate__c template = new vlocity_cmt__DocumentTemplate__c();
        template.Name = AQP_Constants.TEMPLATE_VERBALE_INST_LETT_CONTA;
        insert template;
        ContentVersion cv = new ContentVersion(Title = 'test.csv', VersionData = Blob.valueOf('TEST'), PathOnClient = '/test.cv');
        insert cv;
        Id idContentDocument = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id LIMIT 1].ContentDocumentId;
        insert new ContentDocumentLink(LinkedEntityId = caseLetturazione.Id, ContentDocumentId = idContentDocument, ShareType = 'V', Visibility = 'AllUsers');
        AQP_VerbaleInstallLettCont__c verbale = new AQP_TestDataFactory.VerbaleInstallLettContBuilder(caseLetturazione.Id).buildAndSave();
        Test.startTest();
        verbale.AQP_Status__c = 'Chiuso';
        update verbale;
        Test.stopTest();
        System.assertEquals('Chiuso', [SELECT AQP_Status__c FROM AQP_VerbaleInstallLettCont__c WHERE Id = :verbale.Id LIMIT 1].AQP_Status__c);
    }

    @isTest
    static void handleBeforeInsertTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').buildAndSave();
        Test.startTest();
        try {
            new AQP_TestDataFactory.VerbaleInstallLettContBuilder(caseLetturazione.Id).buildAndSave();
            new AQP_TestDataFactory.VerbaleInstallLettContBuilder(caseLetturazione.Id).buildAndSave();
        } catch (Exception ex) {
            System.assert(ex.getMessage().containsIgnoreCase('Non è possibile creare un nuovo verbale. Ci sono verbali ancora in stato Aperto.'));
            System.Assert.isTrue(ex.getMessage().containsIgnoreCase('Non è possibile creare un nuovo verbale. Ci sono verbali ancora in stato Aperto.'));
        }
        Test.stopTest();
    }

    @isTest
    static void handleAfterInsertTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').buildAndSave();
        vlocity_cmt__DocumentTemplate__c template = new vlocity_cmt__DocumentTemplate__c();
        template.Name = AQP_Constants.TEMPLATE_VERBALE_INST_LETT_CONTA;
        insert template;
        ContentVersion cv = new ContentVersion(Title = 'test.csv', VersionData = Blob.valueOf('TEST'), PathOnClient = '/test.cv');
        insert cv;
        Id idContentDocument = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id LIMIT 1].ContentDocumentId;
        insert new ContentDocumentLink(LinkedEntityId = caseLetturazione.Id, ContentDocumentId = idContentDocument, ShareType = 'V', Visibility = 'AllUsers');
        Test.startTest();
        AQP_VerbaleInstallLettCont__c verbale = new AQP_TestDataFactory.VerbaleInstallLettContBuilder(caseLetturazione.Id).withStatus('Chiuso').buildAndSave();
        Test.stopTest();
        System.assertEquals('Chiuso', [SELECT AQP_Status__c FROM AQP_VerbaleInstallLettCont__c WHERE Id = :verbale.Id LIMIT 1].AQP_Status__c);
    }

    @isTest
    static void testBehavior() {
       // AQP_TriggerHandlerBase.forTestCoverage = true;
        //new AQP_TriggerHandler().handleTrigger();
    }

    private class AQP_TriggerHandler extends AQP_TriggerHandlerBase {
    }
}