@isTest
private with sharing class AQP_SITRestIntegrationWSTest {
    @isTest
    static void GetGPSCoordinateBySP() {
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseGetGPSCoordinate());
        AQP_SITRestIntegrationWS.GetGPSCoordinateBySP('Napoli', 'Via Caracciolo');
        Test.stopTest();
    }

    @isTest
    static void GetGPSCoordinateTest() {
        Test.startTest();
        Continuation continuationTest = (Continuation) AQP_SITRestIntegrationWS.GetGPSCoordinate('Napoli', 'Via Caracciolo');
        Test.setContinuationResponse('AsyncGetGPSCoordinate', new MockHttpResponseGenerator.MockResponseGetGPSCoordinate().respond(new HTTPRequest()));
        try {
            AQP_SITRestIntegrationWS.AsyncGetGPSCoordinate(new List<String>{ 'AsyncGetGPSCoordinate' }, '');
        } catch (Exception ex) {
        }
        Test.stopTest();
    }
}