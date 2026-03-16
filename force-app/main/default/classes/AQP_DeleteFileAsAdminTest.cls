@isTest
private class AQP_DeleteFileAsAdminTest {

@isTest
    private static void testDeleteFileAsAdmin() {
        ContentVersion cv = new ContentVersion(
            Title = 'Test Document',
            VersionData = Blob.valueOf('Test Document Content'),
            PathOnClient = 'test.txt'
        );
        insert cv;

        cv = [SELECT Id, VersionData, ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id LIMIT 1];

        // Set up the mock request and response objects
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();

        // Set the request parameters
        req.requestURI = '/services/apexrest/AQP/deleteFile/';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf('{"fileId":"' + cv.ContentDocumentId + '"}'); 

        // Call the REST method
        RestContext.request = req;
        RestContext.response = res;
        String result = AQP_DeleteFileAsAdmin.doPost(cv.ContentDocumentId);
    }
    
@isTest
    private static void testDeleteFileAsAdmin2() {
        ContentVersion cv = new ContentVersion(
            Title = 'Test Document',
            VersionData = Blob.valueOf('Test Document Content'),
            PathOnClient = 'test.txt'
        );
        insert cv;

        cv = [SELECT Id, VersionData, ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id LIMIT 1];

        // Set up the mock request and response objects
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();

        // Set the request parameters
        req.requestURI = '/services/apexrest/AQP/deleteFile/';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf('{"fileId":"' + cv.Id + '"}'); 

        // Call the REST method
        RestContext.request = req;
        RestContext.response = res;
        String result = AQP_DeleteFileAsAdmin.doPost(cv.Id);
    }
}