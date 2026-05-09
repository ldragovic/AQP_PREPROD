@IsTest
private class AQP_PC_AdminOperationsClient_Test {
    private static final String ENDPOINT = 'callout:AQP_DevNamedCredential/services/apexrest/PCAdminOperations';

    private class AdminOpsMock implements HttpCalloutMock {
        private Integer statusCode;
        private String status;
        private String body;
        private String expectedMethodName;
        private Map<String, Object> expectedParams;

        AdminOpsMock(
            Integer statusCode,
            String status,
            String body,
            String expectedMethodName,
            Map<String, Object> expectedParams
        ) {
            this.statusCode = statusCode;
            this.status = status;
            this.body = body;
            this.expectedMethodName = expectedMethodName;
            this.expectedParams = expectedParams;
        }

        public HTTPResponse respond(HTTPRequest req) {
            System.assertEquals(ENDPOINT, req.getEndpoint(), 'Unexpected endpoint');
            System.assertEquals('POST', req.getMethod(), 'Unexpected HTTP method');
            System.assertEquals('application/json', req.getHeader('Content-Type'), 'Unexpected content type');

            Map<String, Object> parsedBody = (Map<String, Object>) JSON.deserializeUntyped(req.getBody());
            System.assertEquals(expectedMethodName, (String) parsedBody.get('methodName'), 'Unexpected methodName in body');
            Map<String, Object> parsedParams = (Map<String, Object>) parsedBody.get('params');
            System.assertEquals(expectedParams, parsedParams, 'Unexpected params in body');

            HttpResponse res = new HttpResponse();
            res.setStatusCode(statusCode);
            res.setStatus(status);
            res.setBody(body);
            return res;
        }
    }

    private static String buildDoubleJsonSuccessBody() {
        String innerJson = JSON.serialize(new Map<String, Object>{
            'success' => true,
            'message' => 'OK',
            'data' => new Map<String, Object>{
                'operationSuccess' => true,
                'foo' => 'bar'
            }
        });
        return JSON.serialize(innerJson);
    }

    @IsTest
    static void testCall_success_200_returnsMap() {
        Map<String, Object> params = new Map<String, Object>{
            'account' => new Map<String, Object>{
                'Name' => 'Test Acc',
                'AQP_Business_Partner__c' => 'BP-001'
            }
        };
        Test.setMock(
            HttpCalloutMock.class,
            new AdminOpsMock(200, 'OK', buildDoubleJsonSuccessBody(), 'insert_account', params)
        );

        Test.startTest();
        Map<String, Object> res = AQP_PC_AdminOperationsClient.call('insert_account', params);
        Test.stopTest();

        System.assertNotEquals(null, res);
        System.assert(res.containsKey('success'));
        System.assert(res.containsKey('message'));
        System.assert(res.containsKey('data'));
        System.assertEquals(true, (Boolean) res.get('success'));
        System.assertEquals('OK', (String) res.get('message'));

        Map<String, Object> data = (Map<String, Object>) res.get('data');
        System.assertNotEquals(null, data);
        System.assert(data.containsKey('operationSuccess'));
        System.assertEquals(true, (Boolean) data.get('operationSuccess'));
    }

    @IsTest
    static void testCall_success_201_returnsMap() {
        Map<String, Object> params = new Map<String, Object>{
            'caseId' => '500000000000001AAA',
            'queueName' => 'Queue_X'
        };
        Test.setMock(
            HttpCalloutMock.class,
            new AdminOpsMock(201, 'Created', buildDoubleJsonSuccessBody(), 'assign_case_to_queue', params)
        );

        Test.startTest();
        Map<String, Object> res = AQP_PC_AdminOperationsClient.call('assign_case_to_queue', params);
        Test.stopTest();

        System.assertEquals(true, (Boolean) res.get('success'));
        System.assertEquals('OK', (String) res.get('message'));
        Map<String, Object> data = (Map<String, Object>) res.get('data');
        System.assertNotEquals(null, data);
        System.assert(data.containsKey('foo'));
    }

    @IsTest
    static void testCall_error_500_throwsCalloutException() {
        Map<String, Object> params = new Map<String, Object>{ 'x' => 'y' };
        Test.setMock(
            HttpCalloutMock.class,
            new AdminOpsMock(500, 'Internal Server Error', 'boom', 'insert_account', params)
        );

        Test.startTest();
        try {
            AQP_PC_AdminOperationsClient.call('insert_account', params);
            System.assert(false, 'Expected CalloutException');
        } catch (CalloutException e) {
            String msg = e.getMessage();
            System.assert(msg.contains('PCAdminOperations call failed'));
            System.assert(msg.contains('Internal Server Error'));
            System.assert(msg.contains('boom'));
        }
        Test.stopTest();
    }
}