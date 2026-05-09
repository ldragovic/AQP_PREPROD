@IsTest
private class AQP_PC_ReCaptchaController_Test {
    private class ReCaptchaHttpMock implements HttpCalloutMock {
        Integer statusCode;
        String body;
        String expectedToken;

        ReCaptchaHttpMock(Integer statusCode, String body, String expectedToken) {
            this.statusCode = statusCode;
            this.body = body;
            this.expectedToken = expectedToken;
        }

        public HTTPResponse respond(HTTPRequest req) {
            System.assertEquals('POST', req.getMethod());
            System.assertEquals('https://www.google.com/recaptcha/api/siteverify', req.getEndpoint());
            System.assertEquals('application/x-www-form-urlencoded', req.getHeader('Content-Type'));
            System.assert(req.getBody().contains('secret='));
            System.assert(req.getBody().contains('response=' + expectedToken));

            HttpResponse res = new HttpResponse();
            res.setStatusCode(statusCode);
            res.setBody(body);
            return res;
        }
    }

    private static User createUser(String username, String email) {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        User u = new User(
            LastName = 'Recaptcha',
            Email = email,
            Username = username,
            Alias = 'recap',
            TimeZoneSidKey = 'Europe/Rome',
            LocaleSidKey = 'it_IT',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'it',
            ProfileId = p.Id
        );
        insert u;
        return u;
    }

    @IsTest
    static void testVerifyRecaptcha_status200_returnsParsedMap() {
        String token = 'tok_test_200';
        String responseBody = '{"success":true,"score":0.9,"action":"login"}';
        Test.setMock(HttpCalloutMock.class, new ReCaptchaHttpMock(200, responseBody, token));

        Test.startTest();
        Map<String, Object> res = AQP_PC_ReCaptchaController.verifyRecaptcha(token);
        Test.stopTest();

        System.assertNotEquals(null, res);
        System.assertEquals(true, (Boolean) res.get('success'));
        System.assert(res.containsKey('score'));
        System.assert(res.containsKey('action'));
    }

    @IsTest
    static void testVerifyRecaptcha_non200_throwsAuraHandledException() {
        String token = 'tok_test_500';
        Test.setMock(HttpCalloutMock.class, new ReCaptchaHttpMock(500, '{"error":"x"}', token));

        Test.startTest();
        try {
            AQP_PC_ReCaptchaController.verifyRecaptcha(token);
            System.assert(false, 'Expected AuraHandledException');
        } catch (AuraHandledException ex) {
            System.assert(String.isNotBlank(ex.getMessage()));
        }
        Test.stopTest();
    }

    @IsTest
    static void testLoginUser_startUrlSanitization() {
        Test.startTest();
        Map<String, Object> res = AQP_PC_ReCaptchaController.loginUser(
            'nouser_' + DateTime.now().getTime() + '@example.com',
            'BadPass123!',
            'http://evil'
        );
        Test.stopTest();

        System.assertNotEquals(null, res);
        System.assertEquals(false, (Boolean) res.get('success'));
        System.assert(res.containsKey('error'));
    }

    @IsTest
    static void testLoginUser_emailMismatch_blocksLogin() {
        String unique = String.valueOf(DateTime.now().getTime());
        String emailInput = 'input.' + unique + '@example.com';
        String aqpUsername = emailInput + '.pcaqp';
        createUser(aqpUsername, 'other.' + unique + '@example.com');

        Test.startTest();
        Map<String, Object> res = AQP_PC_ReCaptchaController.loginUser(emailInput, 'AnyPass1!', '/home');
        Test.stopTest();

        System.assertEquals(false, (Boolean) res.get('success'));
        System.assertEquals('Conferma la modifica mediante il link ricevuto sulla nuova email e procedi al login.', (String) res.get('error'));
    }

    @IsTest
    static void testLoginUser_whenNoUserFound_returnsLoginFailedOrHandled() {
        String emailInput = 'nouser.' + DateTime.now().getTime() + '@example.com';

        Test.startTest();
        Map<String, Object> res = AQP_PC_ReCaptchaController.loginUser(emailInput, 'AnyPass1!', '/home');
        Test.stopTest();

        System.assertNotEquals(null, res);
        System.assertEquals(false, (Boolean) res.get('success'));
        System.assert(String.isNotBlank((String) res.get('error')));
    }
}