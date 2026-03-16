@isTest
private with sharing class AQP_ValidateMigrationCaseBatch_Test {
    @isTest
    static void runBatch() {
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaRichiestaInfo();
        Case c = AQP_TestSetupClass.buildCaseConTassonomia(tax);
        c.AQP_Migrato__c = true;
        c.AQP_Processo__c = 'RichiestaInformazioneMulticanale';
        c.AQP_Fase__c = '2';
        insert c;
        Validazione__c val = new Validazione__c();
        val.AQP_Processo__c = 'RichiestaInformazioneMulticanale';
        val.Validazione__c = 'maxNumFattureRelatedToCase';
        val.Fase__c = '2';
        val.Operazione__c = '1';
        val.Parametri__c = '10';
        insert val;
        Test.startTest();
        Database.executeBatch(new AQP_ValidateMigrationCaseBatch(true));
        Test.stopTest();
    }
}