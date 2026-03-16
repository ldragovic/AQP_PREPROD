@isTest
private class AQP_SendSmsFlowInvocableTest {
    @TestSetup
    static void makeData() {
        AQP_Integrazioni__c smsConfig = new AQP_Integrazioni__c();
        smsConfig.AQP_Path__c = 'test';
        smsConfig.Name = 'AQP_SMS';
        smsConfig.AQP_Timeout__c = '2000';
        smsConfig.AQP_Client_Id__c = 'CDC';
        smsConfig.AQP_Client_Secret__c = 'CDC';
        smsConfig.AQP_Method__c = 'POST';
        insert smsConfig;
    }

    @isTest
    public static void testSendSMS() {
        List<AQP_SendSmsFlowInvocable.smsInput> inputList = new List<AQP_SendSmsFlowInvocable.smsInput>();
        AQP_SendSmsFlowInvocable.smsInput input = new AQP_SendSmsFlowInvocable.smsInput();
        input.NumeroSMS = '1234567890';
        input.testoSMS = 'Test message';
        inputList.add(input);


        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.AQP_SendSmsRestWSMock());
        try {
            List<AQP_SendSmsFlowInvocable.smsOutputs> outputList = AQP_SendSmsFlowInvocable.sendSMS(inputList);
        } catch (Exception e) {
            System.debug('Exception : ' + e.getMessage() + ' at line : ' + e.getLineNumber());
        }
        Test.stopTest();
    }
}