trigger AQP_ParereSascuTrigger on AQP_Parere_SASCU__c (before update, before delete) {
    if (Trigger.isBefore && Trigger.isUpdate) {
        AQP_ParereSascuTriggerHandler.beforeUpdate(Trigger.newMap);
    }
    if (Trigger.isBefore && Trigger.isDelete) {
        AQP_ParereSascuTriggerHandler.beforeDelete(Trigger.oldMap);
    }
}