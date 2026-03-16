@isTest
private class AQP_CasePollingControllerTest {
    @TestSetup
    static void makeData(){
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaDomiciliazione();
        Case testCase = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(tax.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), tax.Id).withMacroCategoria('Domiciliazione').withCategoria('Servizi').withSottoCategoria('Revoca').build();
        insert testCase;
    }
    @isTest
    static void getCaseInfoTest() {
            Case caseData = [SELECT Id FROM Case LIMIT 1];
            Test.startTest();
            AQP_CasePollingController.CaseInfoWrapper caseInfo = AQP_CasePollingController.getCaseInfo(caseData.Id);
            Test.stopTest();
        
    }
}