/**************
 *
 *
 *    *Authors: Raffaele Mauriello
 *    *Description: Classe per l'invio delle notifiche custom
 *    *Data: 05/07/2023
 *    *TestClass
 *
 *
 *************/

public with sharing class AQP_SendCustomNotificationUtility {
    public static void notifyUsers(Set<String> recipientsIds, String targetId, String title, String messageBody, String notificationTypeId) {
        try {
            if (!recipientsIds.isEmpty() && String.isNotBlank(targetId) && String.isNotBlank(title) && String.isNotBlank(messageBody)) {
                Messaging.CustomNotification notification = new Messaging.CustomNotification();

                notification.setTitle(title);
                notification.setBody(messageBody);

                notification.setNotificationTypeId(notificationTypeId);
                notification.setTargetId(targetId);
                notification.send(recipientsIds);
            }
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_SendCustomNotificationUtility', 'notifyUsers', JSON.serialize(recipientsIds), e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            System.debug('Problem sending notification: ' + e.getMessage());
        }
    }
}