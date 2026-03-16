/**
 * Created by Do.Migliaccio on 09/10/2023.
 */

trigger AQP_VerificaIncassiTrigger on AQP_Verifica_Incassi__c (before insert, before update) {
    if (Trigger.isBefore && Trigger.isInsert) {
        AQP_VerificaIncassiTriggerHandler.beforeInsert(Trigger.new);
    }

    if (Trigger.isBefore && Trigger.isUpdate) {
        AQP_VerificaIncassiTriggerHandler.beforeUpdate(Trigger.old, Trigger.new);
    }
}