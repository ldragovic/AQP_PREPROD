@isTest
private class AQP_SendCustomNotificationUtilityTest {
    @isTest
    public static void testNotifyUsers() {
        Set<String> userIds = new Set<String>{ UserInfo.getUserId() };
        String title = 'TestTitle';
        String body = 'TestBody';

        String notificationTypeId = [SELECT Id FROM CustomNotificationType E LIMIT 1].Id;
        String targetId = UserInfo.getUserId();

        Test.startTest();
        AQP_SendCustomNotificationUtility.notifyUsers(userIds, targetId, title, body, notificationTypeId);
        Integer notificationsSent = Limits.getEmailInvocations();
        Test.stopTest();
    }
}