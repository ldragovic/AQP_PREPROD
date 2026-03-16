/**
 * Created by F.Irrissuto on 23/02/2024.
 */

trigger AQP_CompletamentoDatiTrigger on AQP_Completamento_Dati__c (before update) {
    if (Trigger.isBefore && Trigger.isUpdate) {
        AQP_CompletamentoDatiTriggerHandler.beforeUpdate(Trigger.new,Trigger.oldMap);
    }
}