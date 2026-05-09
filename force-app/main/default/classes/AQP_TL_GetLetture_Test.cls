@IsTest
private class AQP_TL_GetLetture_Test {
    private class AssertingMockOk implements HttpCalloutMock {
        private String expectedContractCode;
        private String expectedStart;
        private String expectedEnd;
        private String expectedReadingType;
        private Boolean mockMode;
        private String expectedEndpoint;
        private String expectedMockResponseName;
        private String expectedClientId;
        private String expectedClientSecret;

        AssertingMockOk(
            String expectedContractCode,
            String expectedStart,
            String expectedEnd,
            String expectedReadingType,
            Boolean mockMode,
            String expectedEndpoint,
            String expectedMockResponseName,
            String expectedClientId,
            String expectedClientSecret
        ) {
            this.expectedContractCode = expectedContractCode;
            this.expectedStart = expectedStart;
            this.expectedEnd = expectedEnd;
            this.expectedReadingType = expectedReadingType;
            this.mockMode = mockMode;
            this.expectedEndpoint = expectedEndpoint;
            this.expectedMockResponseName = expectedMockResponseName;
            this.expectedClientId = expectedClientId;
            this.expectedClientSecret = expectedClientSecret;
        }

        public HttpResponse respond(HttpRequest req) {
            assertRequest(req);
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setStatus('200 OK');
            res.setBody('{"Status":"OK","isNowInAlarm":false,"error":{"Code":"0","Message":"OK","Details":""},"readings":[]}');
            return res;
        }

        private void assertRequest(HttpRequest req) {
            System.assertEquals(expectedEndpoint, req.getEndpoint(), 'Endpoint inatteso');
            if (mockMode) {
                System.assertEquals(expectedMockResponseName, req.getHeader('x-mock-response-name'), 'Header mock mancante');
                System.assertEquals(null, req.getHeader('client_id'), 'client_id non atteso in mock mode');
                System.assertEquals(null, req.getHeader('client_secret'), 'client_secret non atteso in mock mode');
            } else {
                System.assertEquals('application/json', req.getHeader('Content-Type'), 'Content-Type inatteso');
                System.assertEquals(expectedClientId, req.getHeader('client_id'), 'client_id inatteso');
                System.assertEquals(expectedClientSecret, req.getHeader('client_secret'), 'client_secret inatteso');
                System.assertEquals(null, req.getHeader('x-mock-response-name'), 'Header mock non atteso');
            }

            Map<String, Object> root = (Map<String, Object>) JSON.deserializeUntyped(req.getBody());
            Map<String, Object> requestData = (Map<String, Object>) root.get('requestData');
            System.assertNotEquals(null, requestData, 'requestData mancante');
            System.assertEquals(expectedContractCode, (String) requestData.get('contractCode'), 'contractCode inatteso');
            System.assertEquals(expectedStart, (String) requestData.get('startingDate'), 'startingDate inattesa');
            System.assertEquals(expectedEnd, (String) requestData.get('endingDate'), 'endingDate inattesa');
            System.assertEquals(expectedReadingType, (String) requestData.get('readingTypeSAP'), 'readingTypeSAP inatteso');
        }
    }

    private class AssertingMockKo implements HttpCalloutMock {
        private String expectedContractCode;
        private String expectedStart;
        private String expectedEnd;
        private String expectedReadingType;
        private String expectedEndpoint;
        private String expectedClientId;
        private String expectedClientSecret;

        AssertingMockKo(
            String expectedContractCode,
            String expectedStart,
            String expectedEnd,
            String expectedReadingType,
            String expectedEndpoint,
            String expectedClientId,
            String expectedClientSecret
        ) {
            this.expectedContractCode = expectedContractCode;
            this.expectedStart = expectedStart;
            this.expectedEnd = expectedEnd;
            this.expectedReadingType = expectedReadingType;
            this.expectedEndpoint = expectedEndpoint;
            this.expectedClientId = expectedClientId;
            this.expectedClientSecret = expectedClientSecret;
        }

        public HttpResponse respond(HttpRequest req) {
            System.assertEquals(expectedEndpoint, req.getEndpoint(), 'Endpoint inatteso');
            System.assertEquals('application/json', req.getHeader('Content-Type'), 'Content-Type inatteso');
            System.assertEquals(expectedClientId, req.getHeader('client_id'), 'client_id inatteso');
            System.assertEquals(expectedClientSecret, req.getHeader('client_secret'), 'client_secret inatteso');

            Map<String, Object> root = (Map<String, Object>) JSON.deserializeUntyped(req.getBody());
            Map<String, Object> requestData = (Map<String, Object>) root.get('requestData');
            System.assertEquals(expectedContractCode, (String) requestData.get('contractCode'));
            System.assertEquals(expectedStart, (String) requestData.get('startingDate'));
            System.assertEquals(expectedEnd, (String) requestData.get('endingDate'));
            System.assertEquals(expectedReadingType, (String) requestData.get('readingTypeSAP'));

            HttpResponse res = new HttpResponse();
            res.setStatusCode(500);
            res.setStatus('500 ERROR');
            res.setBody('{"Status":"KO","isNowInAlarm":true,"error":{"Code":"500","Message":"KO","Details":"ERR"},"readings":[]}');
            return res;
        }
    }

    private static AQP_Integrazioni__c createSettingsReal() {
        AQP_Integrazioni__c settings = new AQP_Integrazioni__c(
            Name = 'AQP_TL_GetLettura',
            AQP_Timeout__c = '20000',
            AQP_Method__c = 'POST',
            AQP_Path__c = 'https://test.example.com/real',
            AQP_Client_Id__c = 'cid-real',
            AQP_Client_Secret__c = 'csec-real',
            isMock__c = false
        );
        insert settings;
        return settings;
    }

    private static AQP_Integrazioni__c createSettingsMock() {
        AQP_Integrazioni__c settings = new AQP_Integrazioni__c(
            Name = 'AQP_TL_GetLettura',
            AQP_Timeout__c = '20000',
            AQP_Method__c = 'POST',
            MockEndpoint__c = 'https://test.example.com/mock',
            mockResponseName__c = 'MOCK_OK',
            isMock__c = true
        );
        insert settings;
        return settings;
    }

    private static Contract createContract(String numeroContratto) {
        Account acc = new Account(
            Name = 'TL Letture - ' + numeroContratto,
            AQP_SkipTech__c = true,
            AQP_Conto_Contrattuale__c = 'CA-' + String.valueOf(Crypto.getRandomInteger()).replace('-', '')
        );
        insert acc;
        Contract ctr = new Contract(
            AccountId = acc.Id,
            StartDate = Date.today(),
            Status = 'Draft',
            AQP_Numero_Contratto__c = numeroContratto
        );
        insert ctr;
        return ctr;
    }

    @IsTest
    static void test_realSettings_ok_transformsDates_andHeaders() {
        AQP_Integrazioni__c settingsReal = createSettingsReal();
        Contract ctr = createContract('NC-TL-001');
        Test.setMock(
            HttpCalloutMock.class,
            new AssertingMockOk(
                ctr.AQP_Numero_Contratto__c,
                '2025-01-01',
                '2025-01-31',
                'AUTO',
                false,
                settingsReal.AQP_Path__c,
                null,
                settingsReal.AQP_Client_Id__c,
                settingsReal.AQP_Client_Secret__c
            )
        );

        Test.startTest();
        AQP_TL_GetLetture.getLettureOutput outp = AQP_TL_GetLetture.callGetLetture(ctr.Id, '01-01-2025', '31-01-2025', 'AUTO');
        Test.stopTest();

        System.assertNotEquals(null, outp, 'Output atteso');
        System.assertEquals('OK', outp.Status, 'Status inatteso');
    }

    @IsTest
    static void test_realSettings_ok_emptyDates_andNullReadingType_defaults() {
        AQP_Integrazioni__c settingsReal = createSettingsReal();
        Contract ctr = createContract('NC-TL-002');
        Test.setMock(
            HttpCalloutMock.class,
            new AssertingMockOk(
                ctr.AQP_Numero_Contratto__c,
                '',
                '',
                '',
                false,
                settingsReal.AQP_Path__c,
                null,
                settingsReal.AQP_Client_Id__c,
                settingsReal.AQP_Client_Secret__c
            )
        );

        Test.startTest();
        AQP_TL_GetLetture.getLettureOutput outp = AQP_TL_GetLetture.callGetLetture(ctr.Id, '', null, null);
        Test.stopTest();

        System.assertNotEquals(null, outp, 'Output atteso');
        System.assertEquals('OK', outp.Status, 'Status inatteso');
    }

    @IsTest
    static void test_mockSettings_ok_usesMockHeader() {
        AQP_Integrazioni__c settingsMock = createSettingsMock();
        Contract ctr = createContract('NC-TL-MOCK-001');
        Test.setMock(
            HttpCalloutMock.class,
            new AssertingMockOk(
                ctr.AQP_Numero_Contratto__c,
                '2025-02-01',
                '2025-02-28',
                'AUTO',
                true,
                settingsMock.MockEndpoint__c,
                settingsMock.mockResponseName__c,
                null,
                null
            )
        );

        Test.startTest();
        AQP_TL_GetLetture.getLettureOutput outp = AQP_TL_GetLetture.callGetLetture(ctr.Id, '01-02-2025', '28-02-2025', 'AUTO');
        Test.stopTest();

        System.assertNotEquals(null, outp, 'Output atteso');
        System.assertEquals('OK', outp.Status, 'Status inatteso');
    }

    @IsTest
    static void test_httpKo_stillDeserializesBody() {
        AQP_Integrazioni__c settingsReal = createSettingsReal();
        Contract ctr = createContract('NC-TL-003');
        Test.setMock(
            HttpCalloutMock.class,
            new AssertingMockKo(
                ctr.AQP_Numero_Contratto__c,
                '',
                '',
                '',
                settingsReal.AQP_Path__c,
                settingsReal.AQP_Client_Id__c,
                settingsReal.AQP_Client_Secret__c
            )
        );

        Test.startTest();
        AQP_TL_GetLetture.getLettureOutput outp = AQP_TL_GetLetture.callGetLetture(ctr.Id, '', '', null);
        Test.stopTest();

        System.assertNotEquals(null, outp, 'Output atteso');
        System.assertEquals('KO', outp.Status, 'Status inatteso');
        System.assertNotEquals(null, outp.error, 'Errore atteso');
        System.assertEquals('500', outp.error.Code, 'Codice errore inatteso');
    }

    @IsTest
    static void test_requestError_contractNotFound_goesToCatchAndReturnsKoObject() {
        createSettingsReal();

        Test.startTest();
        AQP_TL_GetLetture.getLettureOutput outp = AQP_TL_GetLetture.callGetLetture('800000000000000AAA', '01-01-2025', '31-01-2025', 'AUTO');
        Test.stopTest();

        System.assertNotEquals(null, outp, 'Output atteso');
        System.assertNotEquals(null, outp.error, 'Error atteso');
        System.assertEquals('KO', outp.error.Code, 'Codice KO atteso');
        System.assert(outp.error.Details != null && outp.error.Details.contains('errore'), 'Dettaglio errore inatteso');
    }

    @IsTest
    static void test_requestError_badDateFormat_hitsCatch() {
        createSettingsReal();
        Contract ctr = createContract('NC-TL-004');
        Test.setMock(
            HttpCalloutMock.class,
            new AssertingMockOk(
                ctr.AQP_Numero_Contratto__c,
                '2025-01-01',
                '2025-01-31',
                'AUTO',
                false,
                'https://test.example.com/real',
                null,
                'cid-real',
                'csec-real'
            )
        );

        Test.startTest();
        AQP_TL_GetLetture.getLettureOutput outp = AQP_TL_GetLetture.callGetLetture(ctr.Id, '2025/01/01', '31-01-2025', 'AUTO');
        Test.stopTest();

        System.assertNotEquals(null, outp, 'Output atteso');
        System.assertNotEquals(null, outp.error, 'Error atteso');
        System.assertEquals('KO', outp.error.Code, 'Codice KO atteso');
        System.assert(outp.error.Details != null && outp.error.Details.contains('errore'), 'Dettaglio errore inatteso');
    }
}