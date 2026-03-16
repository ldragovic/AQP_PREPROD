@isTest
private class AQP_SendSmsRestWSTest {
    @isTest
    static void testSendSmsOk() {
        AQP_Integrazioni__c smsConfig = new AQP_Integrazioni__c();
        smsConfig.AQP_Path__c = 'test';
        smsConfig.Name = 'AQP_SMS';
        smsConfig.AQP_Timeout__c = '2000';
        smsConfig.AQP_Client_Id__c = 'CDC';
        smsConfig.AQP_Client_Secret__c = 'CDC';
        smsConfig.AQP_Method__c = 'POST';
        insert smsConfig;
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.AQP_SendSmsRestWSMock());
        Test.startTest();
        AQP_SendSmsRestWS.smsOutput respSMS = AQP_SendSmsRestWS.sendSms('33', 'Testo');
        Test.stopTest();
    }

    @isTest
    static void testSendSmsError() {
        AQP_Integrazioni__c smsConfig = new AQP_Integrazioni__c();
        smsConfig.AQP_Path__c = 'test';
        smsConfig.Name = 'AQP_SMS';
        smsConfig.AQP_Timeout__c = '2000';
        smsConfig.AQP_Client_Id__c = 'CDC';
        smsConfig.AQP_Client_Secret__c = 'CDC';
        smsConfig.AQP_Method__c = 'POST';
        insert smsConfig;
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.AQP_SendSmsRestWSMockWithStatus500());
        Test.startTest();
        AQP_SendSmsRestWS.smsOutput respSMS = AQP_SendSmsRestWS.sendSms('33', 'Testo');
        Test.stopTest();
    }

    @isTest
    static void testSendSmsWithoutIntegrazioniCS() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.AQP_SendSmsRestWSMockWithStatus500());
        Test.startTest();
        AQP_SendSmsRestWS.smsOutput respSMS = AQP_SendSmsRestWS.sendSms('33', 'Testo');
        Test.stopTest();
    }
}