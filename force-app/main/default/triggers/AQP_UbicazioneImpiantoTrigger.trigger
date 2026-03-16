/**************
 *
 *
 *    *Authors: Raffaele Mauriello
 *    *Description: Classe trigger per la gestione dei record di ubicazione impianto
 *    *Data: 08/08/2023
 *    *TestClass
 *
 *
 *************/
trigger AQP_UbicazioneImpiantoTrigger on AQP_Ubicazione_Impianto__c(before insert, after update, after insert,before update, before delete) {
    if (Trigger.isBefore && Trigger.isInsert) {
        AQP_UbicazioneImpiantoTriggerHandler.beforeInsert(Trigger.new);
    }
    if (Trigger.isAfter && Trigger.isUpdate) {
        AQP_UbicazioneImpiantoTriggerHandler.afterUpdate(Trigger.newMap);
    }
    if (Trigger.isAfter && Trigger.isInsert) {
        AQP_UbicazioneImpiantoTriggerHandler.afterInsert(Trigger.newMap);
    }
    if (Trigger.isBefore && Trigger.isUpdate) {
        AQP_UbicazioneImpiantoTriggerHandler.beforeUpdate(Trigger.newMap);
    }
    if (Trigger.isBefore && Trigger.isDelete) {
        AQP_UbicazioneImpiantoTriggerHandler.beforeDelete(Trigger.oldMap);
    }
}