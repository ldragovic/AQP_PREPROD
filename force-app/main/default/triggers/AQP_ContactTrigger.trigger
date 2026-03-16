trigger AQP_ContactTrigger on Contact (before insert, before update) {
    if (Trigger.isBefore) {
        if (Trigger.isInsert) {
            AQP_ContactTriggerHandler.beforeInsert(Trigger.new);
        }

        if (Trigger.isUpdate) {
            AQP_ContactTriggerHandler.beforeUpdate(Trigger.new, Trigger.oldMap);
        }
    }
}
