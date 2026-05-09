@isTest
private class AQP_UploadDocumentiArcoControllerTest {
    static testMethod void test_getChecklistItems() {
        // Create a Case
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaInnovazione();
        Case testCase = AQP_TestSetupClass.buildCaseConTassonomia(tax);
        insert testCase;

        // Create Checklist Item
        AQP_Checklist_Item__c checklistItem = new AQP_Checklist_Item__c(AQP_Case__c = testCase.Id, AQP_IdTitolo__c = 'Titolo1', AQP_IdClasse__c = 'Classe1', AQP_Acquisito__c = false);
        insert checklistItem;

        // Create ContentVersion (file)
        ContentVersion cv = new ContentVersion(Title = 'Test File', PathOnClient = 'TestFile.pdf', VersionData = Blob.valueOf('Test content'));
        insert cv;

        ContentVersion insertedCV = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id LIMIT 1];

        // Create Allegato
        AQP_Allegato_Arco__c allegato = new AQP_Allegato_Arco__c(AQP_Case__c = testCase.Id, AQP_IdTitolo__c = checklistItem.AQP_IdTitolo__c, AQP_IdClasse__c = checklistItem.AQP_IdClasse__c, AQP_ContentVersion__c = insertedCV.Id);
        insert allegato;

        Test.startTest();
        List<AQP_UploadDocumentiArcoController.WrapperChecklistItem> result = AQP_UploadDocumentiArcoController.getChecklistItems(testCase.Id);
        Test.stopTest();

        System.assert(!result.isEmpty(), 'Checklist items should not be empty');
    }

    static testMethod void test_handleFileUpload() {
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaInnovazione();
        Case testCase = AQP_TestSetupClass.buildCaseConTassonomia(tax);
        insert testCase;

        ContentVersion cv = new ContentVersion(Title = 'Upload File', PathOnClient = 'UploadFile.pdf', VersionData = Blob.valueOf('File Content'));
        insert cv;

        ContentVersion insertedCV = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id LIMIT 1];

        Test.startTest();
        AQP_UploadDocumentiArcoController.handleFileUpload(testCase.Id, insertedCV.ContentDocumentId, 'TitoloUpload', 'ClasseUpload', 'NomeDocumento');
        Test.stopTest();

        List<AQP_Allegato_Arco__c> uploaded = [SELECT Id FROM AQP_Allegato_Arco__c WHERE AQP_Case__c = :testCase.Id];
        System.assert(uploaded.size() > 0, 'Allegato should be uploaded');
    }

    static testMethod void test_deleteFile() {
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaInnovazione();
        Case testCase = AQP_TestSetupClass.buildCaseConTassonomia(tax);
        insert testCase;

        AQP_Checklist_Item__c checklistItem = new AQP_Checklist_Item__c(AQP_Case__c = testCase.Id, AQP_IdTitolo__c = 'TitoloDel', AQP_IdClasse__c = 'ClasseDel', AQP_Acquisito__c = true);
        insert checklistItem;

        ContentVersion cv = new ContentVersion(Title = 'ToDelete.pdf', PathOnClient = 'ToDelete.pdf', VersionData = Blob.valueOf('delete this'));
        insert cv;

        ContentVersion insertedCV = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id LIMIT 1];

        AQP_Allegato_Arco__c allegato = new AQP_Allegato_Arco__c(AQP_Case__c = testCase.Id, AQP_IdTitolo__c = 'TitoloDel', AQP_IdClasse__c = 'ClasseDel', AQP_ContentVersion__c = insertedCV.Id);
        insert allegato;

        Test.startTest();
        AQP_UploadDocumentiArcoController.deleteFile(insertedCV.Id);
        Test.stopTest();

        List<AQP_Allegato_Arco__c> remaining = [SELECT Id FROM AQP_Allegato_Arco__c WHERE AQP_Case__c = :testCase.Id];
        System.assertEquals(0, remaining.size(), 'Allegato should be deleted');
    }

    static testMethod void test_validateFileSize() {
        ContentVersion cv = new ContentVersion(
            Title = 'ValidFile',
            PathOnClient = 'ValidFile.pdf',
            VersionData = Blob.valueOf('12345') // < 5MB
        );
        insert cv;

        Test.startTest();
        Boolean result = AQP_UploadDocumentiArcoController.validateFileSize(cv.Id);
        Test.stopTest();

        System.assertEquals(true, result, 'File size should be valid');
    }
}