@IsTest
private class AQP_PC_NexiPaymentController_Test {
    private class NexiPaymentMock implements HttpCalloutMock {
        private Boolean throwOnCall;

        NexiPaymentMock(Boolean throwOnCall) {
            this.throwOnCall = throwOnCall;
        }

        public HTTPResponse respond(HTTPRequest req) {
            if (throwOnCall) {
                throw new CalloutException('Mocked Nexi payment error');
            }

            System.assertEquals('POST', req.getMethod());
            System.assertEquals('application/json', req.getHeader('Content-Type'));
            System.assert(req.getEndpoint().contains('/orders/hpp'));

            Map<String, Object> payload = (Map<String, Object>) JSON.deserializeUntyped(req.getBody());
            Map<String, Object> orderMap = (Map<String, Object>) payload.get('order');
            Map<String, Object> sessionMap = (Map<String, Object>) payload.get('paymentSession');

            System.assertEquals('ORD-123', (String) orderMap.get('orderId'));
            System.assertEquals(12345, (Integer) orderMap.get('amount'));
            System.assertEquals('EUR', (String) orderMap.get('currency'));
            System.assertEquals('https://myaqp-testenv.aqp.it/esitoPayment', (String) sessionMap.get('resultUrl'));
            System.assertEquals('https://myaqp-testenv.aqp.it/cancelPayment', (String) sessionMap.get('cancelUrl'));

            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setStatus('OK');
            res.setBody('{"status":"ok"}');
            return res;
        }
    }

    @IsTest
    static void testProcessNexiPayment_success_buildsPayload_andReturnsBody() {
        Test.setMock(HttpCalloutMock.class, new NexiPaymentMock(false));

        Test.startTest();
        String outBody = AQP_PC_NexiPaymentController.processNexiPayment(
            '123.45',
            'ORD-123',
            'https://myaqp-testenv.aqp.it/esitoPayment',
            'https://myaqp-testenv.aqp.it/cancelPayment'
        );
        Test.stopTest();

        System.assertEquals('{"status":"ok"}', outBody);
    }

    @IsTest
    static void testProcessNexiPayment_invalidAmount_throws() {
        Test.startTest();
        try {
            AQP_PC_NexiPaymentController.processNexiPayment('abc', 'ORD-123', null, null);
            System.assert(false, 'Expected exception');
        } catch (Exception ex) {
            System.assert(ex.getMessage() != null);
        }
        Test.stopTest();
    }

    @IsTest
    static void testProcessNexiPayment_calloutException_wrapsAuraHandledException() {
        Test.setMock(HttpCalloutMock.class, new NexiPaymentMock(true));

        Test.startTest();
        Boolean thrown = false;
        try {
            AQP_PC_NexiPaymentController.processNexiPayment('123.45', 'ORD-123', null, null);
            System.assert(false, 'Expected AuraHandledException');
        } catch (AuraHandledException ex) {
            thrown = true;
        }
        Test.stopTest();
        System.assertEquals(true, thrown);
    }
}