@IsTest
private class AQP_PC_EstrattoContoController_Test {
    private class EstrattoContoHttpMock implements HttpCalloutMock {
        private Integer statusCode;
        private String statusText;
        private String body;
        private Boolean throwOnCall;

        EstrattoContoHttpMock(Integer statusCode, String statusText, String body, Boolean throwOnCall) {
            this.statusCode = statusCode;
            this.statusText = statusText;
            this.body = body;
            this.throwOnCall = throwOnCall;
        }

        public HTTPResponse respond(HTTPRequest req) {
            if (throwOnCall) {
                throw new CalloutException('Mocked callout error');
            }

            HttpResponse res = new HttpResponse();
            res.setStatusCode(statusCode);
            res.setStatus(statusText);
            res.setBody(body);

            if (req.getEndpoint() != null && req.getEndpoint().startsWith('callout:schedaClientiMS')) {
                System.assertEquals('application/json', req.getHeader('Content-Type'));
            }

            return res;
        }
    }

    private static void upsertIntegrazioneSapEc() {
        AQP_Integrazioni__c cfg = AQP_Integrazioni__c.getInstance('AQP_SAP_EC');
        if (cfg == null) {
            cfg = new AQP_Integrazioni__c(Name = 'AQP_SAP_EC');
        }
        cfg.AQP_Method__c = 'POST';
        cfg.AQP_Path__c = '/SAP_WS_EC';
        cfg.AQP_Client_Id__c = 'client';
        cfg.AQP_Client_Secret__c = 'secret';
        upsert cfg;
    }

    @IsTest
    static void testGetEstrattoConto_status201_returnsOK() {
        upsertIntegrazioneSapEc();
        Test.setMock(
            HttpCalloutMock.class,
            new EstrattoContoHttpMock(201, 'Created', '[{"ESITO":"OK","ID":"1"}]', false)
        );

        Test.startTest();
        AQP_PC_EstrattoContoController.wrapperEstrattoConto response =
            AQP_PC_EstrattoContoController.getEstrattoConto('BP1', 'CA1', 'CTR1');
        Test.stopTest();

        System.assertEquals('OK', response.esito);
        System.assertNotEquals(null, response.response);
        System.assert(response.response.size() > 0);
    }

    @IsTest
    static void testGetEstrattoConto_status500_returnsKO() {
        upsertIntegrazioneSapEc();
        Test.setMock(
            HttpCalloutMock.class,
            new EstrattoContoHttpMock(500, 'Internal Server Error', '{"error":"boom"}', false)
        );

        Test.startTest();
        AQP_PC_EstrattoContoController.wrapperEstrattoConto response =
            AQP_PC_EstrattoContoController.getEstrattoConto('BP1', 'CA1', 'CTR1');
        Test.stopTest();

        System.assertEquals('KO', response.esito);
        System.assertNotEquals(null, response.messaggio);
    }

    @IsTest
    static void testCallNexiHandler_wrapsException() {
        Test.setMock(
            HttpCalloutMock.class,
            new EstrattoContoHttpMock(500, 'ERR', '', true)
        );

        Test.startTest();
        try {
            AQP_PC_EstrattoContoController.callNexiHandler(
                'ORD-1',
                '123.45',
                'https://myaqp-testenv.aqp.it/esitoPayment',
                'https://myaqp-testenv.aqp.it/cancelPayment'
            );
            System.assert(false, 'Expected AuraHandledException');
        } catch (AuraHandledException ex) {
            System.assert(ex.getMessage() != null);
        }
        Test.stopTest();
    }

    @IsTest
    static void testCallPagoPAHandler_wrapsException() {
        Test.startTest();
        try {
            AQP_PC_EstrattoContoController.callPagoPAHandler('ORD-1', '100.00', '001000000000000AAA');
            System.assert(false, 'Expected AuraHandledException');
        } catch (AuraHandledException ex) {
            System.assert(ex.getMessage() != null);
        }
        Test.stopTest();
    }
}