@IsTest
private class AQP_MatricolaDispatcherQueueableTest {

    private class AQP_RecuperaMatricolaQueueable implements Queueable {
        private Id caseId;
        public AQP_RecuperaMatricolaQueueable(Id idCase) {
            this.caseId = idCase;
        }
        public void execute(QueueableContext context) {
            System.debug('Esecuzione mock per Case Id: ' + caseId);
        }
    }

    @IsTest
    static void testExecuteWithIds() {
            AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaInnovazione();
            Case testCase = new Case();
            testCase =AQP_TestSetupClass.buildCaseConTassonomia(tax);
        insert testCase;
        List<Id> caseIds = new List<Id>();
        caseIds.add(testCase.Id);
        Test.startTest();
        System.enqueueJob(new AQP_MatricolaDispatcherQueueable(caseIds));
        Test.stopTest();
    }

    @IsTest
    static void testEmptyListDoesNothing() {
        List<Id> emptyList = new List<Id>();
        Test.startTest();
        System.enqueueJob(new AQP_MatricolaDispatcherQueueable(emptyList));
        Test.stopTest();
    }

    @IsTest
    static void testConstructorWithSet() {
        Set<Id> caseSet = new Set<Id>();
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaInnovazione();
        Case testCase = new Case();
        testCase =AQP_TestSetupClass.buildCaseConTassonomia(tax);
        insert testCase;
            caseSet.add(testCase.Id);
        Test.startTest();
        System.enqueueJob(new AQP_MatricolaDispatcherQueueable(caseSet));
        Test.stopTest();
    }
}