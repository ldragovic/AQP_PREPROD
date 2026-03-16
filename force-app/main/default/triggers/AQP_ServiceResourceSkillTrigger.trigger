trigger AQP_ServiceResourceSkillTrigger on ServiceResourceSkill (before insert, before update, before delete) {
    if (Trigger.isBefore && Trigger.isUpdate) {
        AQP_ServiceResourceSkillTriggerHandler.beforeUpdate(Trigger.new);
    }
    else if (Trigger.isBefore && Trigger.isInsert) {
        AQP_ServiceResourceSkillTriggerHandler.beforeInsert(Trigger.new);
    }
    else if (Trigger.isBefore && Trigger.isDelete) {
        AQP_ServiceResourceSkillTriggerHandler.beforeDelete(Trigger.old);
    }
}