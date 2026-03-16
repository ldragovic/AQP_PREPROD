@isTest 
private with sharing class AQP_CreazioneChecklistCaseMigratiBatch_T {
    @isTest
    static void shouldRunBatch() {
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaRichiestaInfo();
        Case c = AQP_TestSetupClass.buildCaseConTassonomia(tax);
        c.AQP_Migrato__c = true;
        insert c;
        AQP_Checklist_Template__c check = new AQP_Checklist_Template__c();
        check.AQP_Tassonomia__c = tax.Id;
        check.AQP_Attivo__c = true;
        insert check;
        Test.startTest();
        Database.executeBatch(new AQP_CreazioneChecklistCaseMigratiBatch());
        Test.stopTest();
    }
}