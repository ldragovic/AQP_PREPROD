@isTest
public with sharing class AQP_PC_AdminOperationsClientTest {
    @isTest
    public static void call() {
        Test.setMock(HttpCalloutMock.class, new AQP_PC_AdminOperationsMock());
        Test.startTest();
        Map<String, Object> params = new Map<String, Object>{ 'userId' => 'ian', 'operationSuccess' => true };
        String methodName = 'setPw';

        try {
            AQP_PC_AdminOperationsClient.call(methodName, params);
        } catch (Exception e) {
            System.debug('METODO');
        }

        Test.stopTest();
    }
}