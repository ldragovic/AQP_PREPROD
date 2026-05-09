@IsTest
private class AQP_PC_ReclamoBP_Controller_Test {
    private static Account createAccount(String suffix) {
        Account a = new Account(
            Name = 'BP Reclamo ' + suffix,
            AQP_Business_Partner__c = 'BP-RCL-' + suffix,
            RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('AQP_Privato').getRecordTypeId()
        );
        insert a;
        return a;
    }

    private static User createPortalLikeUser(Contact c, String suffix) {
        List<Profile> p = [SELECT Id, Name FROM Profile WHERE Name = 'AQP Portale Cliente Profile' LIMIT 1];
        if (p.isEmpty()) {
            return null;
        }
        User u = new User(
            LastName = 'Reclamo',
            Email = 'reclamo.' + suffix + '@example.com',
            Username = 'reclamo.' + suffix + '@example.com',
            Alias = 'reclm',
            TimeZoneSidKey = 'Europe/Rome',
            LocaleSidKey = 'it_IT',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'it',
            ProfileId = p[0].Id,
            ContactId = c.Id
        );
        insert u;
        return u;
    }

    @IsTest
    static void testGetBusinessPartnerByAccountId_nullReturnsNull() {
        Test.startTest();
        Account res = AQP_PC_ReclamoBP_Controller.getBusinessPartnerByAccountId(null);
        Test.stopTest();
        System.assertEquals(null, res);
    }

    @IsTest
    static void testGetBusinessPartnerByAccountId_returnsAccount() {
        Account a = createAccount(String.valueOf(DateTime.now().getTime()));

        Test.startTest();
        Account res = AQP_PC_ReclamoBP_Controller.getBusinessPartnerByAccountId(a.Id);
        Test.stopTest();

        System.assertNotEquals(null, res);
        System.assertEquals(a.Id, res.Id);
    }

    @IsTest
    static void testGetCurrentUserContactId_returnsContactId() {
        Test.startTest();
        Id contactId = AQP_PC_ReclamoBP_Controller.getCurrentUserContactId();
        Test.stopTest();
        System.assertEquals(UserInfo.getUserId(), [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()].Id);
        System.assertEquals([SELECT ContactId FROM User WHERE Id = :UserInfo.getUserId()].ContactId, contactId);
    }

    @IsTest
    static void testFindExistingCase_returnsNull_whenNoMatchingCaseButValidParams() {
        String suffix = String.valueOf(DateTime.now().getTime());
        String tassonomiaName = 'TASS-NOMATCH-' + suffix;
        Account a = createAccount(suffix);
        Contact c = new Contact(FirstName = 'Anna', LastName = 'Bianchi', AccountId = a.Id);
        insert c;

        Test.startTest();
        Case found = AQP_PC_ReclamoBP_Controller.findExistingCase(a.Id, c.Id, tassonomiaName);
        Test.stopTest();

        System.assertEquals(null, found);
    }

    @IsTest
    static void testFindExistingCase_invalidParams_returnsNull() {
        Account a = createAccount(String.valueOf(DateTime.now().getTime()));

        Test.startTest();
        Case r1 = AQP_PC_ReclamoBP_Controller.findExistingCase(null, null, null);
        Case r2 = AQP_PC_ReclamoBP_Controller.findExistingCase(a.Id, null, 'X');
        Case r3 = AQP_PC_ReclamoBP_Controller.findExistingCase(a.Id, UserInfo.getUserId(), '');
        Test.stopTest();

        System.assertEquals(null, r1);
        System.assertEquals(null, r2);
        System.assertEquals(null, r3);
    }
}