@IsTest
private class AQP_PC_IdRifCreditore_Test {
    private class IdRifCreditoreMock implements HttpCalloutMock {
        private Integer statusCode;
        private String statusText;
        private String body;
        private Boolean throwOnCall;
        private Boolean expectedIncludeDocumento;
        private Integer expectedFattureSize;

        IdRifCreditoreMock(Integer statusCode, String statusText, String body, Boolean throwOnCall, Boolean expectedIncludeDocumento, Integer expectedFattureSize) {
            this.statusCode = statusCode;
            this.statusText = statusText;
            this.body = body;
            this.throwOnCall = throwOnCall;
            this.expectedIncludeDocumento = expectedIncludeDocumento;
            this.expectedFattureSize = expectedFattureSize;
        }

        public HTTPResponse respond(HTTPRequest req) {
            if (throwOnCall) {
                throw new CalloutException('Mocked error');
            }

            System.assertEquals('callout:AQP_MuleSoft/api/ID_Riferimento_Creditore_Documento_pagamento', req.getEndpoint());
            System.assertEquals('POST', req.getMethod());
            System.assertEquals('application/json', req.getHeader('Content-Type'));

            Map<String, Object> payload = (Map<String, Object>) JSON.deserializeUntyped(req.getBody());
            System.assertEquals(expectedIncludeDocumento, (Boolean) payload.get('IncludeDocumento'));
            List<Object> fatture = (List<Object>) payload.get('Array_Fatture');
            System.assertEquals(expectedFattureSize, fatture.size());

            HttpResponse res = new HttpResponse();
            res.setStatusCode(statusCode);
            res.setStatus(statusText);
            res.setBody(body);
            return res;
        }
    }

    private static List<AQP_PC_IdRifCreditore.FatturaItem> buildFatture() {
        AQP_PC_IdRifCreditore.FatturaItem item = new AQP_PC_IdRifCreditore.FatturaItem();
        item.numeroFattura = 'FAT-1';
        item.importo = '10.50';
        return new List<AQP_PC_IdRifCreditore.FatturaItem>{ item };
    }

    @IsTest
    static void testPostIdRifCreditore_success_parsesWrapper() {
        String longDoc = '1234567890';
        for (Integer i = 0; i < 20; i++) {
            longDoc += '1234567890';
        }
        String body = '{"Esito":"OK","Message":"Done","IdRifCreditore":"MAV123","Doc":"' + longDoc + '","NomeDoc":"file.pdf","TipoDoc":"pdf","ImportoTotale":"10.50","Array_Fatture":[{"numeroFattura":"FAT-1","importo":"10.50"}]}';
        Test.setMock(HttpCalloutMock.class, new IdRifCreditoreMock(200, 'OK', body, false, false, 1));

        Test.startTest();
        Object outObj = AQP_PC_IdRifCreditore.postIdRifCreditore(true, buildFatture());
        Test.stopTest();

        System.assert(outObj instanceof AQP_PC_IdRifCreditore.ResponseWrapper);
        AQP_PC_IdRifCreditore.ResponseWrapper wrp = (AQP_PC_IdRifCreditore.ResponseWrapper) outObj;
        System.assertEquals('OK', wrp.Esito);
        System.assertEquals('MAV123', wrp.IdRifCreditore);
        System.assertNotEquals(null, wrp.Doc);
    }

    @IsTest
    static void testPostIdRifCreditore_success_deserializeFails_returnsRawBody() {
        String body = '[1,2,3]';
        Test.setMock(HttpCalloutMock.class, new IdRifCreditoreMock(200, 'OK', body, false, false, 1));

        Test.startTest();
        Object outObj = AQP_PC_IdRifCreditore.postIdRifCreditore(true, buildFatture());
        Test.stopTest();

        System.assert(outObj instanceof String);
        System.assertEquals(body, (String) outObj);
    }

    @IsTest
    static void testPostIdRifCreditore_http500_returnsKoWrapper() {
        Test.setMock(HttpCalloutMock.class, new IdRifCreditoreMock(500, 'Internal Server Error', '{"msg":"error"}', false, true, 1));

        Test.startTest();
        Object outObj = AQP_PC_IdRifCreditore.postIdRifCreditore(false, buildFatture());
        Test.stopTest();

        System.assert(outObj instanceof AQP_PC_IdRifCreditore.ResponseWrapper);
        AQP_PC_IdRifCreditore.ResponseWrapper wrp = (AQP_PC_IdRifCreditore.ResponseWrapper) outObj;
        System.assertEquals('KO-Ex', wrp.Esito);
        System.assertEquals('{"msg":"error"}', wrp.Message);
    }

    @IsTest
    static void testPostIdRifCreditore_success_withNullArray_handlesPayload() {
        String body = '{"Esito":"OK","Message":"Done","IdRifCreditore":"MAV999","Array_Fatture":[]}';
        Test.setMock(HttpCalloutMock.class, new IdRifCreditoreMock(200, 'OK', body, false, false, 0));

        Test.startTest();
        Object outObj = AQP_PC_IdRifCreditore.postIdRifCreditore(true, null);
        Test.stopTest();

        System.assert(outObj instanceof AQP_PC_IdRifCreditore.ResponseWrapper);
        AQP_PC_IdRifCreditore.ResponseWrapper wrp = (AQP_PC_IdRifCreditore.ResponseWrapper) outObj;
        System.assertEquals('OK', wrp.Esito);
        System.assertEquals('MAV999', wrp.IdRifCreditore);
    }

    @IsTest
    static void testPostIdRifCreditore_calloutException_throwsAuraHandledException() {
        Test.setMock(HttpCalloutMock.class, new IdRifCreditoreMock(500, 'Internal Server Error', '', true, false, 1));

        Test.startTest();
        try {
            AQP_PC_IdRifCreditore.postIdRifCreditore(true, buildFatture());
            System.assert(false, 'Expected AuraHandledException');
        } catch (AuraHandledException ex) {
            System.assert(ex.getMessage() != null);
        }
        Test.stopTest();
    }

    // ── cutDocParametr ──────────────────────────────────────────────────────

    @IsTest
    static void testCutDocParametr_blankInput_returnsBlank() {
        Test.startTest();
        System.assertEquals(null, AQP_PC_IdRifCreditore.cutDocParametr(null));
        System.assertEquals('', AQP_PC_IdRifCreditore.cutDocParametr(''));
        System.assertEquals('   ', AQP_PC_IdRifCreditore.cutDocParametr('   '));
        Test.stopTest();
    }

    @IsTest
    static void testCutDocParametr_docOver100_truncatesTo100() {
        String longDoc = 'A'.repeat(210);
        String inputJson = JSON.serialize(new Map<String, Object>{ 'Doc' => longDoc, 'Esito' => 'OK' });

        Test.startTest();
        String result = AQP_PC_IdRifCreditore.cutDocParametr(inputJson);
        Test.stopTest();

        Map<String, Object> parsed = (Map<String, Object>) JSON.deserializeUntyped(result);
        String docOut = (String) parsed.get('Doc');
        System.assertEquals(100, docOut.length(), 'Doc should be truncated to 100 chars');
        System.assertEquals('OK', (String) parsed.get('Esito'));
    }

    @IsTest
    static void testCutDocParametr_docAtOrUnder100_notTruncated() {
        String shortDoc = 'B'.repeat(100);
        String inputJson = JSON.serialize(new Map<String, Object>{ 'Doc' => shortDoc });

        Test.startTest();
        String result = AQP_PC_IdRifCreditore.cutDocParametr(inputJson);
        Test.stopTest();

        Map<String, Object> parsed = (Map<String, Object>) JSON.deserializeUntyped(result);
        System.assertEquals(100, ((String) parsed.get('Doc')).length());
    }

    @IsTest
    static void testCutDocParametr_noDocKey_returnsSerializedJson() {
        String inputJson = JSON.serialize(new Map<String, Object>{ 'Esito' => 'OK', 'Message' => 'test' });

        Test.startTest();
        String result = AQP_PC_IdRifCreditore.cutDocParametr(inputJson);
        Test.stopTest();

        System.assertEquals(inputJson, result);
    }

    @IsTest
    static void testCutDocParametr_invalidJson_returnsOriginal() {
        String badJson = 'not-valid-json{{{{';

        Test.startTest();
        String result = AQP_PC_IdRifCreditore.cutDocParametr(badJson);
        Test.stopTest();

        System.assertEquals(badJson, result);
    }
}