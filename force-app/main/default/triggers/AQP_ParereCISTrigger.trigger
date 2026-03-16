/**
 * Created by F.Irrissuto on 19/06/2023.
 */

trigger AQP_ParereCISTrigger on AQP_Parere_CIS__c (after update) {
    if (Trigger.isAfter && Trigger.isUpdate) {
        AQP_ParereCISTriggerHandler.afterUpdate(Trigger.new);
    }
}