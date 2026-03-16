trigger AQP_VerbaleVerificaContatoreTrigger on AQP_Verbale_Verifica_Contatore__c (before insert) {
    AQP_VerbVerificaContatoreTriggerHandler.beforeInsert(trigger.new);
}