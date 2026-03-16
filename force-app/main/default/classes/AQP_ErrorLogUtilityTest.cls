@isTest
private class AQP_ErrorLogUtilityTest {
    @TestSetup
    static void makeData() {
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaDomiciliazione();
        Case testCase = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(tax.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), tax.Id).withMacroCategoria('Domiciliazione').withCategoria('Servizi').withSottoCategoria('Revoca').build();
        insert testCase;
    }

    @isTest
    private static void getcreateErrorLog() {
        Test.startTest();
        try {
            AQP_ErrorLogUtility.createErrorLog('AQP_ErrorLogUtilityTest', 'getcreateErrorLog', 'variabiliIngresso', 'causaErrore', 'lineaErrore', 'Exception');
        } catch (Exception e) {
            System.assertEquals(true, e.getMessage().contains('causaErrore'));
        }
        Test.stopTest();
    }
    @isTest
    private static void getcreateErrorLog2() {
        Test.startTest();
        AQP_ErrorLogUtility.createErrorLog('cls', 'metodo', 'variabilie', 'errore', 'riga', 'DevName', 'respo');

        Test.stopTest();

        List<AQP_Log__c> lg = [SELECT id FROM AQP_Log__c];
        System.assertEquals(1, lg.size(), 'errore nel creazione log');
    }
    @isTest
    private static void createErrorLogForCaseTest() {
        Case caseRecord = [SELECT Id FROM Case];
        Test.startTest();
        AQP_ErrorLogUtility.createErrorLogForCase('AQP_ErrorLogUtilityTest', 'createErrorLogForCaseTest', 'TestVariabili', 'TestCausale', '123', caseRecord.Id, 'Exception');
        Test.stopTest();
        List<AQP_Log__c> lstAqpLog = [SELECT Id FROM AQP_Log__c];
        System.assertEquals(1, lstAqpLog.size(), 'AQP_ErrorLogUtility createErrorLogForCase Test not correct');
    }
}