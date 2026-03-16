@isTest
private class AQP_ApexEngineMilestoneInvocableTest {
    @testSetup
    static void setup() {
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaDomiciliazione();
        Case testCase = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(tax.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), tax.Id).withMacroCategoria('Domiciliazione').withCategoria('Servizi').withSottoCategoria('Revoca').build();
        insert testCase;
    }

    @isTest
    static void testAQP_ApexEngineMilestoneInvocable() {
        Case c = [SELECT Id FROM Case LIMIT 1];
        List<AQP_ApexEngineMilestoneInvocable.milestoneInputs> inputList = new List<AQP_ApexEngineMilestoneInvocable.milestoneInputs>();
        AQP_ApexEngineMilestoneInvocable.milestoneInputs input = new AQP_ApexEngineMilestoneInvocable.milestoneInputs();
        input.caseId = c.Id;
        inputList.add(input);

        Test.startTest();
        AQP_ApexEngineMilestoneInvocable.runEngine(inputList);
        Test.stopTest();
    }
}