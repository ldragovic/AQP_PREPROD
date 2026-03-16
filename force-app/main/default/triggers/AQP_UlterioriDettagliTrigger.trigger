/**
 * Created by F.Irrissuto on 10/07/2023.
 */

trigger AQP_UlterioriDettagliTrigger on AQP_Ulteriori_Dettagli__c(before insert, before update, after update) {
    if (Trigger.isBefore && Trigger.isInsert) {
        AQP_UlterioriDettagliTriggerHandler.beforeInsert(Trigger.new);
    }
    /*if (Trigger.isBefore && Trigger.isUpdate) {
        AQP_UlterioriDettagliTriggerHandler.beforeUpdate(Trigger.new); //Deprecato
    }*/
    if (Trigger.isAfter && Trigger.isUpdate) {
        AQP_UlterioriDettagliTriggerHandler.afterUpdate(Trigger.newMap, Trigger.oldMap);
    }
}