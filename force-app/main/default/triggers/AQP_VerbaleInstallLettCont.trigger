trigger AQP_VerbaleInstallLettCont on AQP_VerbaleInstallLettCont__c(after update, before insert, after insert) {
    AQP_VerbaleInstallLettContTriggerHandler.instance.handleTrigger();
}