/**
 * Created by F.Irrissuto on 06/07/2023.
 */

trigger AQP_CausaliAttesaTrigger on AQP_Causale_d_attesa__c(after update, after insert) {
    if (Trigger.isAfter && Trigger.isUpdate) {
        AQP_CausaliAttesaTriggerHandler.afterUpdate(Trigger.new);
    } else if (Trigger.isAfter && Trigger.isInsert) {
        AQP_CausaliAttesaTriggerHandler.afterInsert(Trigger.new);
    } /*else if (Trigger.isBefore && Trigger.isUpdate) {
        AQP_CausaliAttesaTriggerHandler.beforeUpdate(Trigger.newMap);
    }*/
}