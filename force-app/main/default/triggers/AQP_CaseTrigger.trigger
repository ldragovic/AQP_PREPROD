trigger AQP_CaseTrigger on Case(before insert, after insert, before update, after update) {
    //RM START MOD 05-09-2025 - DESCRIPTION: SKIP TOTALE PER I CASE BOZZA
    if (Trigger.new[0].AQP_Draft_Case__c == true) {
        return;
    }

    if (Trigger.new.size() > 1 || !Trigger.new[0].AQP_SkipTrigger__c) {
        if (Trigger.isBefore && Trigger.isUpdate) {
            AQP_CaseTriggerHandler.beforeUpdate(Trigger.new, Trigger.old);
        }
        if (Trigger.isBefore && Trigger.isInsert) {
            AQP_CaseTriggerHandler.beforeInsert(Trigger.new);
        }
        if (Trigger.isAfter && Trigger.isInsert) {
            AQP_CaseTriggerHandler.afterInsert(Trigger.new, Trigger.newMap, Trigger.oldMap);
        }
        if (Trigger.isAfter && Trigger.isUpdate) {
            AQP_CaseTriggerHandler.afterUpdate(Trigger.new, Trigger.oldMap);
        }
    } else if (Trigger.new[0].AQP_SkipTrigger__c) {
        if (Trigger.isAfter && Trigger.isUpdate) {
            AQP_CaseTriggerHandler.checkUnlockBapiBSRecord(Trigger.new, Trigger.old);
        }
    }
    if (Trigger.isBefore && Trigger.new.size() == 1) {
        if (!(Trigger.new[0].AQP_Macrocategoria__c == 'Manutenzione' && Trigger.new[0].AQP_Categoria__c == 'Contatore' && Trigger.new[0].AQP_Sottocategoria__c == 'Consumi non in linea')) {
            Trigger.new[0].AQP_SkipTrigger__c = false;
            Trigger.new[0].AQP_TechSkip__c = false;
        }
    }

}