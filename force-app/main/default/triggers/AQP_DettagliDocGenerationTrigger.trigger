trigger AQP_DettagliDocGenerationTrigger on AQP_DettagliDocumentGeneration__c (after update) {
    AQP_DettagliDocGenerationTriggerHandler.instance.handleTrigger();
}