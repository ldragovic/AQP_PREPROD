/**
 * @description Test class for AQP_PC_AllaccioAbusivoController
 *              Mocks the callout to AQP_PC_AdminOperationsClient
 *              and covers success + failure branches of createCaseDocument.
 */
@IsTest
private class AQP_PC_AllaccioAbusivoController_Test {

    // ─── Mock: configurable HTTP response for AdminOperationsClient ─

    private class AdminClientMock implements HttpCalloutMock {
        private Integer statusCode;
        private String body;

        AdminClientMock(Integer statusCode, String body) {
            this.statusCode = statusCode;
            this.body = body;
        }

        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(statusCode);
            res.setStatus(statusCode == 200 ? 'OK' : 'Error');
            res.setBody(body);
            return res;
        }
    }

    // Double-JSON body: AdminOperationsClient deserializes twice
    private static String buildSuccessBody(String caseId) {
        String innerJson = JSON.serialize(new Map<String, Object>{
            'success' => true,
            'message' => 'OK',
            'data' => new Map<String, Object>{
                'operationSuccess' => true,
                'caseId' => caseId
            }
        });
        return JSON.serialize(innerJson);
    }

    private static String buildFailureBody() {
        String innerJson = JSON.serialize(new Map<String, Object>{
            'success' => true,
            'message' => 'OK',
            'data' => new Map<String, Object>{
                'operationSuccess' => false,
                'caseId' => null
            }
        });
        return JSON.serialize(innerJson);
    }

    // ─── helpers ────────────────────────────────────────────────────

    private static Case createMinimalCase() {
        AQP_Tassonomia__c t = new AQP_Tassonomia__c();
        t.Name = 'Test - Allaccio - Abusivo';
        t.Processo__c = 'Verifica - Livello - Pressione';
        t.AQP_Macrocategoria__c = 'Verifica';
        t.AQP_Categoria__c = 'Livello';
        t.AQP_Sottocategoria__c = 'Pressione';
        t.AQP_Attivo__c = true;
        t.AQP_Record_Type_DeveloperName__c = 'AQP_Nuovo_Allaccio';
        insert t;

        Case c = new Case(AQP_Tassonomia__c = t.Id);
        insert c;
        return c;
    }

    // ─── createCaseDocument: operationSuccess = true → returns Case ─

    @IsTest
    static void createCaseDocumentSuccess() {
        // We need a real Case Id in Salesforce that the SOQL inside the controller
        // can find after the mock returns it. So we pre-create one.
        Case preExisting = createMinimalCase();

        Test.setMock(HttpCalloutMock.class,
            new AdminClientMock(200, buildSuccessBody(preExisting.Id)));

        String allFieldJson = '{"Description":"Test allaccio abusivo"}';

        Test.startTest();
        Case result = AQP_PC_AllaccioAbusivoController.createCaseDocument(
            allFieldJson, 'Test - Allaccio - Abusivo', 'doc.pdf', 'base64content'
        );
        Test.stopTest();

        System.assertNotEquals(null, result, 'Should return a Case');
        System.assertEquals(preExisting.Id, result.Id);
        System.assertNotEquals(null, result.CaseNumber);
    }

    // ─── createCaseDocument: operationSuccess = false → returns null ─

    @IsTest
    static void createCaseDocumentFailure() {
        Test.setMock(HttpCalloutMock.class,
            new AdminClientMock(200, buildFailureBody()));

        Test.startTest();
        Case result = AQP_PC_AllaccioAbusivoController.createCaseDocument(
            '{"Description":"Test"}', 'Tassonomia_X', 'file.pdf', 'abc'
        );
        Test.stopTest();

        System.assertEquals(null, result, 'Should return null on operationSuccess=false');
    }

    // ─── createCaseDocument: HTTP error → CalloutException ──────────

    @IsTest
    static void createCaseDocumentCalloutError() {
        Test.setMock(HttpCalloutMock.class,
            new AdminClientMock(500, 'Internal Server Error'));

        Boolean exceptionThrown = false;
        Test.startTest();
        try {
            AQP_PC_AllaccioAbusivoController.createCaseDocument(
                '{"Description":"Test"}', 'Tass', 'f.pdf', 'x'
            );
        } catch (Exception e) {
            exceptionThrown = true;
        }
        Test.stopTest();

        System.assert(exceptionThrown, 'Should throw on HTTP 500');
    }
}