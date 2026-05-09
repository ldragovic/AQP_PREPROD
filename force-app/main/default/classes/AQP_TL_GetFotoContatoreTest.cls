@IsTest
private class AQP_TL_GetFotoContatoreTest {
    private class GetFotoContatoreMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);

            // Risposta JSON fittizia
            String mockJson = '{'+
                    '"Status":"OK",'+
                    '"photoName":"foto_test.jpg",'+
                    '"Photo":"YmFzZTY0X2Zha2VfZGF0YQ=="}'; // "base64_fake_data"

            res.setBody(mockJson);
            return res;
        }
    }
    @IsTest
    static void testCallGetFotoContatore_Success() {
        AQP_Integrazioni__c integ = new AQP_Integrazioni__c(
                Name = 'AQP_TL_GetFotoContatore',
                AQP_Path__c = 'https://mock.endpoint',
                AQP_Timeout__c = '5000',
                AQP_Method__c = 'POST',
                isMock__c = true,
                MockEndpoint__c = 'https://mock.endpoint',
                mockResponseName__c = 'default'
        );
        insert integ;
        Test.setMock(HttpCalloutMock.class, new GetFotoContatoreMock());
        Test.startTest();
        AQP_TL_GetFotoContatore.getFotoContatoreOutput result =
                AQP_TL_GetFotoContatore.callGetFotoContatore('foto_test.jpg');
        Test.stopTest();
        System.assertEquals('OK', result.Status);
        System.assertEquals('foto_test.jpg', result.photoName);
        System.assertEquals('YmFzZTY0X2Zha2VfZGF0YQ==', result.Photo);
    }

    @IsTest
    static void testCallGetFotoContatore_Exception() {
        Test.startTest();
        AQP_TL_GetFotoContatore.getFotoContatoreOutput result =
                AQP_TL_GetFotoContatore.callGetFotoContatore('foto_inesistente.jpg');
        Test.stopTest();
        System.assertEquals('KO', result.error.code);
        System.assert(result.error.message != null, 'Messaggio di errore atteso');
    }
}