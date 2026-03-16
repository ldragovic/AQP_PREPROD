@isTest
public class testIFMAQPCaseManager {
    @TestSetup
    public static void makeData() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Verifica Contatore Montato')
            .withTipoRichiesta('Verifica')
            .withSottoclasse('Contatore')
            .withSommarioRichiesta('Montato')
            .withVerbale('Verbale Verifica Contatore')
            .withName('Verifica - Contatore - Montato')
            .withRecordType('AQP_Verifica_Contatore_Montato')
            .buildAndSave();
    }

    @isTest
    static void createCaseTest() {
        String CallGUID = 'TEST-GUID';
        String ownerId = userinfo.getuserid();
        String numTel = '1111';

        Integer totOrigCases = [SELECT COUNT() FROM Case];

        // As Per Best Practice it is important to instantiate the Rest Context
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestURI = '/services/apexrest/AQPCases'; //Request URL
        req.httpMethod = 'POST';

        RestContext.request = req;
        RestContext.response = res;

        Test.startTest();
        ID actualCaseId = IFMAQPCaseManager.createCase(CallGUID, numTel, '0', '0', '0', 'Verifica', 'Contatore', 'Montato', 'IVRTest');
        Test.stopTest();
    }

    @isTest
    static void updateCaseTest() {
        // prepare test-data: add Case
        String CallGUID = 'TEST-GUID2';
        String ownerId = userinfo.getuserid();
        String numTel = '1111';
        // prepare test-data: insert Contact
        String phoneNum = '333';
        Contact c1 = new Contact();
        c1.FirstName = 'Test';
        c1.LastName = 'IFMContact';
        c1.Phone = phoneNum;
        insert c1;

        Test.startTest();

        ID actualCaseId = IFMAQPCaseManager.createCase(CallGUID, numTel, '0', '0', '0', 'Verifica', 'Contatore', 'Montato', 'IVRTest');
        Contact con = [SELECT Id FROM Contact WHERE Phone = :phoneNum];
        String contactId = con.Id;
        ID updatedCaseId = IFMAQPCaseManager.updateCase(actualCaseId, '', '', contactId, '0', '0', 'Verifica', 'Contatore', 'Montato', '');

        Test.stopTest();
    }

    @isTest
    static void getCaseTest() {
        // prepare test-data: add Case
        String CallGUID = 'TEST-GUID3';
        String ownerId = IFMAQPCaseManager.getContactByCaseGuid(CallGUID);
        String numTel = '1111';
    }
}