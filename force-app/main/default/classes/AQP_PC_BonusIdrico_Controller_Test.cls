@IsTest
private class AQP_PC_BonusIdrico_Controller_Test {
    private class BonusIdricoMock implements HttpCalloutMock {
        private Integer statusCode;
        private String statusText;
        private String body;
        private Boolean throwOnCall;
        private String expectedCodiceFiscale;
        private String expectedAnno;

        BonusIdricoMock(
            Integer statusCode,
            String statusText,
            String body,
            Boolean throwOnCall,
            String expectedCodiceFiscale,
            String expectedAnno
        ) {
            this.statusCode = statusCode;
            this.statusText = statusText;
            this.body = body;
            this.throwOnCall = throwOnCall;
            this.expectedCodiceFiscale = expectedCodiceFiscale;
            this.expectedAnno = expectedAnno;
        }

        public HttpResponse respond(HttpRequest req) {
            if (throwOnCall) {
                throw new CalloutException('Mocked callout error');
            }

            System.assertEquals('GET', req.getMethod());
            System.assertEquals('application/json', req.getHeader('Content-Type'));

            String endpoint = req.getEndpoint();
            System.assert(endpoint.startsWith('callout:AQP_MuleSoft/api/BonusSocialeIdrico'));

            if (expectedCodiceFiscale != null) {
                System.assert(endpoint.contains('CodiceFiscale=' + expectedCodiceFiscale));
            }
            if (expectedAnno != null) {
                System.assert(endpoint.contains('Anno=' + expectedAnno));
            }

            HttpResponse res = new HttpResponse();
            res.setStatusCode(statusCode);
            res.setStatus(statusText);
            res.setBody(body);
            return res;
        }
    }

    @IsTest
    static void testCallBonus_successReturnsWrapper() {
        String body = '{"Esito":"1","Message":"Trovato"}';
        Test.setMock(
            HttpCalloutMock.class,
            new BonusIdricoMock(200, 'OK', body, false, 'ABCDEF12G34H567I', '2024')
        );

        Test.startTest();
        Object outObj = AQP_PC_BonusIdrico_Controller.callBonus('  abcdef12g34h567i ', ' 2024 ');
        Test.stopTest();

        System.assert(outObj instanceof AQP_PC_BonusIdrico_Controller.ResponseWrapper);
        AQP_PC_BonusIdrico_Controller.ResponseWrapper wrp =
            (AQP_PC_BonusIdrico_Controller.ResponseWrapper) outObj;
        System.assertEquals('1', wrp.Esito);
        System.assertEquals('Trovato', wrp.Message);
    }

    @IsTest
    static void testCallBonus_successDeserializeErrorReturnsBody() {
        String body = '[1,2,3]';
        Test.setMock(
            HttpCalloutMock.class,
            new BonusIdricoMock(200, 'OK', body, false, 'ABCDEF12G34H567I', '2024')
        );

        Test.startTest();
        Object outObj = AQP_PC_BonusIdrico_Controller.callBonus('abcdef12g34h567i', '2024');
        Test.stopTest();

        System.assert(outObj instanceof String);
        System.assertEquals(body, (String) outObj);
    }

    @IsTest
    static void testCallBonus_httpErrorReturnsMessageWithBody() {
        String body = '{"error":"downstream"}';
        Test.setMock(
            HttpCalloutMock.class,
            new BonusIdricoMock(500, 'Internal Server Error', body, false, null, null)
        );

        Test.startTest();
        Object outObj = AQP_PC_BonusIdrico_Controller.callBonus('   ', '   ');
        Test.stopTest();

        System.assert(outObj instanceof String);
        String outMsg = (String) outObj;
        System.assert(outMsg.startsWith('HTTP 500 - Internal Server Error | Body: '));
        System.assert(outMsg.contains(body));
    }

    @IsTest
    static void testCallBonus_calloutExceptionThrowsAuraHandledException() {
        Test.setMock(
            HttpCalloutMock.class,
            new BonusIdricoMock(500, 'Internal Server Error', '', true, null, null)
        );

        Test.startTest();
        try {
            AQP_PC_BonusIdrico_Controller.callBonus('ABCDEF12G34H567I', '2024');
            System.assert(false, 'Expected AuraHandledException');
        } catch (AuraHandledException ex) {
            System.assert(ex.getMessage() != null);
        }
        Test.stopTest();
    }
}