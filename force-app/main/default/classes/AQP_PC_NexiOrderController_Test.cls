@IsTest
private class AQP_PC_NexiOrderController_Test {
    private class NexiOrderMock implements HttpCalloutMock {
        private Boolean throwOnCall;

        NexiOrderMock(Boolean throwOnCall) {
            this.throwOnCall = throwOnCall;
        }

        public HTTPResponse respond(HTTPRequest req) {
            if (throwOnCall) {
                throw new CalloutException('Mocked Nexi error');
            }

            System.assertEquals('GET', req.getMethod());
            System.assert(req.getEndpoint().contains('/operations/ORDER-123'));
            System.assertNotEquals(null, req.getHeader('X-Api-Key'));
            System.assertNotEquals(null, req.getHeader('Correlation-Id'));

            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setStatus('OK');
            res.setBody('OK');
            return res;
        }
    }

    @IsTest
    static void testFetchNexiOrder_success_returnsBody() {
        Test.setMock(HttpCalloutMock.class, new NexiOrderMock(false));

        Test.startTest();
        String outBody = AQP_PC_NexiOrderController.fetchNexiOrder('ORDER-123');
        Test.stopTest();

        System.assertEquals('OK', outBody);
    }

    @IsTest
    static void testFetchNexiOrder_exception_wrapsAuraHandledException() {
        Test.setMock(HttpCalloutMock.class, new NexiOrderMock(true));

        Test.startTest();
        Boolean thrown = false;
        try {
            AQP_PC_NexiOrderController.fetchNexiOrder('ORDER-123');
            System.assert(false, 'Expected AuraHandledException');
        } catch (AuraHandledException ex) {
            thrown = true;
        }
        Test.stopTest();
        System.assertEquals(true, thrown);
    }
}