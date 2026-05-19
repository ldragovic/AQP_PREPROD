/**
 * @description Test class for AQP_ContactPortalBadgeController.
 *              Covers getPortalUser with null contactId, non-existent portal user,
 *              and (where testable) a portal user linked via ContactId.
 */
@IsTest
private class AQP_ContactPortalBadgeController_Test {

    @IsTest
    static void testGetPortalUser_NullContactId() {
        Test.startTest();
        User result = AQP_ContactPortalBadgeController.getPortalUser(null);
        Test.stopTest();

        System.assertEquals(null, result, 'Expected null for null contactId');
    }

    @IsTest
    static void testGetPortalUser_NoPortalUser() {
        Account acc = new AQP_TestDataFactory.AccountBuilder()
            .withRecordType('AQP_Privato')
            .withName('Test BP Badge')
            .withBusinessPartner('BP-BADGE-001')
            .buildAndSave();

        Contact c = new Contact(
            LastName = 'BadgeTestContact',
            AccountId = acc.Id
        );
        insert c;

        Test.startTest();
        User result = AQP_ContactPortalBadgeController.getPortalUser(c.Id);
        Test.stopTest();

        // No User linked with '.PCAQP' username to this Contact → expect null
        System.assertEquals(null, result, 'Expected null when no portal user is linked to the Contact');
    }

    @IsTest
    static void testGetPortalUser_CurrentUserIsNotPortalUser() {
        // The running test user will not have a username ending in '.PCAQP',
        // so querying for it should return null.
        User runningUser = [SELECT Id, ContactId FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];

        if (runningUser.ContactId != null) {
            Test.startTest();
            User result = AQP_ContactPortalBadgeController.getPortalUser(runningUser.ContactId);
            Test.stopTest();
            // Running user username doesn't end with .PCAQP → result is null
            System.assertEquals(null, result, 'Running user is not a portal PCAQP user');
        } else {
            // Running user has no ContactId — use AccountBuilder with AQP_Privato RecordType
            // to bypass the wizard-only validation rule on Account
            Account acc = new AQP_TestDataFactory.AccountBuilder()
                .withRecordType('AQP_Privato')
                .withName('Test BP Badge NoContact')
                .withBusinessPartner('BP-BADGE-002')
                .buildAndSave();
            Contact c = new Contact(LastName = 'NoContactUser', AccountId = acc.Id);
            insert c;

            Test.startTest();
            User result = AQP_ContactPortalBadgeController.getPortalUser(c.Id);
            Test.stopTest();

            System.assertEquals(null, result, 'Expected null when contact has no portal user');
        }
    }
}