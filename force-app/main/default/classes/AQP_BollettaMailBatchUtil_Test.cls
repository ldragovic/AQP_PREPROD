/**
 * @description Test class for AQP_BollettaMailBatchUtil.
 *              Covers postBollettaMailSync with HTTP 200 OK/KO, HTTP error,
 *              null Array_CA, cellulare present/absent, and inner class wrappers.
 */
@IsTest
private class AQP_BollettaMailBatchUtil_Test {

    // ──────────────────────────────────────────────────────────────
    // HTTP Mocks
    // ──────────────────────────────────────────────────────────────

    private class MockOK implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            System.assertEquals('POST', req.getMethod());
            System.assertEquals('callout:AQP_MuleSoft/api/BollettaMail', req.getEndpoint());
            System.assertEquals('application/json', req.getHeader('Content-Type'));
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setStatus('OK');
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"MESSAGE":{"E_MSG":"OK"},"OUTPUT":[{"CONTRACT_ACCOUNT":"CA001","E_MSG":"OK"}]}');
            return res;
        }
    }

    private class MockKO implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setStatus('OK');
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"MESSAGE":{"E_MSG":"KO"},"OUTPUT":[]}');
            return res;
        }
    }

    private class MockNullMessage implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setStatus('OK');
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"MESSAGE":null,"OUTPUT":[]}');
            return res;
        }
    }

    private class MockBlankEMsg implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setStatus('OK');
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"MESSAGE":{"E_MSG":""},"OUTPUT":[]}');
            return res;
        }
    }

    private class MockHttpError implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(500);
            res.setStatus('Internal Server Error');
            res.setBody('{"error":"Internal Server Error"}');
            return res;
        }
    }

    // ──────────────────────────────────────────────────────────────
    // Tests
    // ──────────────────────────────────────────────────────────────

    @IsTest
    static void testPostBollettaMailSync_OkWithCellulare() {
        List<AQP_BollettaMailBatchUtil.CaAction> caActions = new List<AQP_BollettaMailBatchUtil.CaAction>();
        AQP_BollettaMailBatchUtil.CaAction ca = new AQP_BollettaMailBatchUtil.CaAction();
        ca.CA = 'CA001';
        ca.Azione = 'A';
        ca.CanaleAzione = 'Email';
        caActions.add(ca);

        Test.setMock(HttpCalloutMock.class, new MockOK());
        Test.startTest();
        AQP_BollettaMailBatchUtil.ResponseWrapper result = AQP_BollettaMailBatchUtil.postBollettaMailSync(
            false, 'BP001', 'test@test.it', '+39333123456', 'A', caActions
        );
        Test.stopTest();

        System.assertNotEquals(null, result, 'Expected non-null response');
        System.assertEquals('OK', result.MESSAGE.E_MSG, 'Expected E_MSG OK');
        System.assertEquals(1, result.OUTPUT.size(), 'Expected 1 output item');
        System.assertEquals('CA001', result.OUTPUT[0].CONTRACT_ACCOUNT);
        System.assertEquals('OK', result.OUTPUT[0].E_MSG);
    }

    @IsTest
    static void testPostBollettaMailSync_OkNoCellulare() {
        Test.setMock(HttpCalloutMock.class, new MockOK());
        Test.startTest();
        AQP_BollettaMailBatchUtil.ResponseWrapper result = AQP_BollettaMailBatchUtil.postBollettaMailSync(
            true, 'BP002', 'test@test.it', '', 'A', new List<AQP_BollettaMailBatchUtil.CaAction>()
        );
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals('OK', result.MESSAGE.E_MSG);
    }

    @IsTest
    static void testPostBollettaMailSync_NullArrayCa() {
        Test.setMock(HttpCalloutMock.class, new MockOK());
        Test.startTest();
        AQP_BollettaMailBatchUtil.ResponseWrapper result = AQP_BollettaMailBatchUtil.postBollettaMailSync(
            false, 'BP003', 'test@test.it', null, 'D', null
        );
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals('OK', result.MESSAGE.E_MSG);
    }

    @IsTest
    static void testPostBollettaMailSync_KoResponse() {
        Test.setMock(HttpCalloutMock.class, new MockKO());
        Test.startTest();
        AQP_BollettaMailBatchUtil.ResponseWrapper result = AQP_BollettaMailBatchUtil.postBollettaMailSync(
            false, 'BP004', 'test@test.it', null, 'D', null
        );
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals('KO', result.MESSAGE.E_MSG, 'Expected E_MSG KO');
    }

    @IsTest
    static void testPostBollettaMailSync_NullMessage() {
        Test.setMock(HttpCalloutMock.class, new MockNullMessage());
        Test.startTest();
        AQP_BollettaMailBatchUtil.ResponseWrapper result = AQP_BollettaMailBatchUtil.postBollettaMailSync(
            false, 'BP005', 'test@test.it', null, 'D', null
        );
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals(null, result.MESSAGE, 'Expected null MESSAGE');
    }

    @IsTest
    static void testPostBollettaMailSync_BlankEMsg() {
        Test.setMock(HttpCalloutMock.class, new MockBlankEMsg());
        Test.startTest();
        AQP_BollettaMailBatchUtil.ResponseWrapper result = AQP_BollettaMailBatchUtil.postBollettaMailSync(
            false, 'BP006', 'test@test.it', null, 'D', null
        );
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assert(String.isBlank(result.MESSAGE.E_MSG), 'Expected blank E_MSG');
    }

    @IsTest
    static void testPostBollettaMailSync_HttpError() {
        Test.setMock(HttpCalloutMock.class, new MockHttpError());
        Test.startTest();
        Boolean exceptionThrown = false;
        try {
            AQP_BollettaMailBatchUtil.postBollettaMailSync(
                false, 'BP007', 'test@test.it', null, 'A', null
            );
        } catch (Exception e) {
            exceptionThrown = true;
            System.assert(e.getMessage().contains('500'), 'Expected 500 in exception message');
        }
        Test.stopTest();

        System.assert(exceptionThrown, 'Expected exception for HTTP 500');
    }

    @IsTest
    static void testInnerClassWrappers() {
        // Coverage for all inner class constructors and getters/setters
        AQP_BollettaMailBatchUtil.CaAction ca = new AQP_BollettaMailBatchUtil.CaAction();
        ca.CA = 'CA001';
        ca.Azione = 'A';
        ca.CanaleAzione = 'Email_SMS';
        System.assertEquals('CA001', ca.CA);
        System.assertEquals('A', ca.Azione);
        System.assertEquals('Email_SMS', ca.CanaleAzione);

        AQP_BollettaMailBatchUtil.Message msg = new AQP_BollettaMailBatchUtil.Message();
        msg.E_MSG = 'OK';
        System.assertEquals('OK', msg.E_MSG);

        AQP_BollettaMailBatchUtil.OutputItem oi = new AQP_BollettaMailBatchUtil.OutputItem();
        oi.CONTRACT_ACCOUNT = 'CA999';
        oi.E_MSG = 'OK';
        System.assertEquals('CA999', oi.CONTRACT_ACCOUNT);

        AQP_BollettaMailBatchUtil.ResponseWrapper rw = new AQP_BollettaMailBatchUtil.ResponseWrapper();
        rw.MESSAGE = msg;
        rw.OUTPUT = new List<AQP_BollettaMailBatchUtil.OutputItem>{ oi };
        System.assertEquals('OK', rw.MESSAGE.E_MSG);
        System.assertEquals(1, rw.OUTPUT.size());
    }
}