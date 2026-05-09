@isTest
private class AQPCommunityHeaderControllerTest {

    @isTest
    static void test_getCurrentUserInfo() {
        
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];

        User u = new User(
                Username = 'testuser@example.com.test',
                Alias = 'testusr',
                Email = 'testuser@example.com',
                EmailEncodingKey = 'UTF-8',
                LastName = 'Tester',
                FirstName = 'Unit',
                LanguageLocaleKey = 'en_US',
                LocaleSidKey = 'en_US',
                TimeZoneSidKey = 'America/New_York',
                ProfileId = p.Id
        );
        insert u;


        System.runAs(u) {
            Test.startTest();
            AQPCommunityHeaderController.UserData ud = AQPCommunityHeaderController.getCurrentUserInfo();
            Test.stopTest();

            System.assertEquals('Unit', ud.userFirstName);
            System.assertEquals('Tester', ud.userLastName);
            System.assertEquals('testuser@example.com.test', ud.username);
        }
    }
}