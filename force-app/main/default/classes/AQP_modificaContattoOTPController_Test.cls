@isTest
private with sharing class AQP_modificaContattoOTPController_Test {
    @isTest
    static void shouldTest(){
        Account a = new Account();
        a.Name = 'Test Account';
        a.AQP_Business_Partner__c = 'BP-TEST020202';
        a.RecordTypeId = AQP_Constants.privatoAccountRecordTypeId;
        a.AQP_Codice_Fiscale__c = 'tsttst88r52f965g';
        insert a;
        Contact c  = new Contact();
        c.FirstName = 'Test';
        c.LastName = 'Test';
        c.AccountId = a.Id;
        c.AQP_Codice_Fiscale__c = 'tsttst88r52f965g';
        insert c;
        Test.startTest();
        AQP_modificaContattoOTPController.executeFlow(new List<String>{ 'isEmail', '3333506321', 'pippo@yopmail.com' });
        AQP_modificaContattoOTPController.executeFlow(new List<String>{ 'isSMS', '3333506321', 'pippo@yopmail.com' });
        AQP_modificaContattoOTPController.retriveInfo(c.Id);
        AQP_modificaContattoOTPController.updateContact(JSON.serialize(c));
        Test.stopTest();
    }
}