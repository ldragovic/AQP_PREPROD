trigger AQP_AreraMilestoneTrigger on AQP_AreraMilestoneItem__c (before insert) {

    if(Trigger.isBefore && Trigger.isInsert){
        AQP_AreraMilestoneTriggerHandler.beforeInsert(Trigger.new);
    }

    if(Trigger.isAfter && Trigger.isInsert){
        System.debug('##Milestone inserita correttamente');
        System.debug(Trigger.new);
    }
}