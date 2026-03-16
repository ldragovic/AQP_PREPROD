/**
 * Created by F.Irrissuto on 19/06/2023.
 */

trigger AQP_ParereAETTrigger on AQP_Parere_AET__c (after update) {
    if (Trigger.isAfter && Trigger.isUpdate) {
        AQP_ParereAETTriggerHandler.afterUpdate(Trigger.new);
    }
}