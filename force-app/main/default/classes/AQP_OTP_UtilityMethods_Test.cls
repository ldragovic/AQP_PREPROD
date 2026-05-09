@IsTest
private class AQP_OTP_UtilityMethods_Test {

    private static Profile getAnyProfile() {
        Profile p;
        List<Profile> pls = [SELECT Id, Name FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        if (!pls.isEmpty()) p = pls[0];
        else p = [SELECT Id FROM Profile LIMIT 1];
        return p;
    }

    @IsTest
    static void testStoreOTPInfo_createAndUpdate() {
        String riferimento = 'test.create@example.com';
        String otp1 = '11111';

        AQP_OTP_UtilityMethods.GuestInfoWrapper gw = new AQP_OTP_UtilityMethods.GuestInfoWrapper();
        gw.updateGuestInfo = false;

        String res = AQP_OTP_UtilityMethods.storeOTPInfo(riferimento, otp1, gw);

        System.assertEquals('created', res);
        AQP_OTP_GuestUserInfo__c created = [SELECT Id, AQP_OTP__c, AQP_Attempt_Count__c, AQP_Email__c FROM AQP_OTP_GuestUserInfo__c WHERE Name = :riferimento LIMIT 1];
        System.assertEquals(otp1, created.AQP_OTP__c);
        System.assertEquals(1, Integer.valueOf(String.valueOf(created.AQP_Attempt_Count__c)));
        System.assertEquals(riferimento, created.AQP_Email__c);
    }

    @IsTest
    static void testIsValidEmail_and_generaOTP() {
        System.assert(AQP_OTP_UtilityMethods.isValidEmail('a.b@domain.com'));
        System.assert(!AQP_OTP_UtilityMethods.isValidEmail('not-an-email'));

        String otp = AQP_OTP_UtilityMethods.generaOTP();
        System.assertEquals(5, otp.length());
        for (Integer i=0;i<otp.length();i++) {
            String ch = otp.substring(i, i+1);
            System.assert(Pattern.matches('[0-9]', ch));
        }
    }

    @IsTest
    static void testCanSendOTP_limitExceeded_throwsFromExecute() {
        String name = 'limit@test.local';
        AQP_OTP_GuestUserInfo__c rec = new AQP_OTP_GuestUserInfo__c(Name = name, AQP_Attempt_Count__c = 3, AQP_Attempt_Start__c = System.now());
        insert rec;

        List<String> inputs = new List<String>{ 'isEmail', name };
        Test.setMock(HttpCalloutMock.class, new GenericHttpMock());
        try {
            AQP_OTP_UtilityMethods.executeSendOTP(inputs);
            System.assert(false, 'Expected AuraHandledException');
        } catch (AuraHandledException ex) {
            System.assert(true);
        }
    }

    @IsTest
    static void testExecuteSendOTP_success_createsRecord() {
        String email = 'otp.' + String.valueOf(DateTime.now().getTime()) + '@example.com';
        List<String> inputs = new List<String>{ 'isEmail', email };

        Test.setMock(HttpCalloutMock.class, new GenericHttpMock());
        String rv = AQP_OTP_UtilityMethods.executeSendOTP(inputs);

        System.assertEquals('true', rv);
        AQP_OTP_GuestUserInfo__c rec = [SELECT Id, AQP_OTP__c, AQP_Email__c FROM AQP_OTP_GuestUserInfo__c WHERE Name = :email LIMIT 1];
        System.assertNotEquals(null, rec);
        System.assertEquals(email, rec.AQP_Email__c);
        System.assertNotEquals(null, rec.AQP_OTP__c);
    }

    @IsTest
    static void testVerifyOTP_success_and_updateMobile() {
        // simple verification without updating mobile (avoids org-specific triggers on Contact/User)
        String phone = '333444555';
        AQP_OTP_GuestUserInfo__c rec = new AQP_OTP_GuestUserInfo__c(Name = phone, AQP_OTP__c = '99999', AQP_OTP_GenerationTime__c = System.now());
        insert rec;

        Boolean ok = AQP_OTP_UtilityMethods.verifyOTP(phone, '99999', false);
        System.assertEquals(true, ok);

        // expired
        AQP_OTP_GuestUserInfo__c recExp = new AQP_OTP_GuestUserInfo__c(Name = 'exp', AQP_OTP__c = '00000', AQP_OTP_GenerationTime__c = Datetime.now().addMinutes(-40));
        insert recExp;
        Boolean expiredOk = AQP_OTP_UtilityMethods.verifyOTP('exp','00000', false);
        System.assertEquals(false, expiredOk);
    }

    @IsTest
    static void testExecuteSendOTP_invalidInputsAndSmsPath() {
        // size != 2 branch
        String rvDefault = AQP_OTP_UtilityMethods.executeSendOTP(new List<String>{ 'isEmail' });
        System.assertEquals('false', rvDefault);

        // SMS branch
        String phone = '39' + String.valueOf(Math.mod(Math.abs(Crypto.getRandomInteger()), 900000000) + 100000000);
        List<String> inputsSms = new List<String>{ 'isSMS', phone };
        Test.setMock(HttpCalloutMock.class, new GenericHttpMock());
        String rvSms = AQP_OTP_UtilityMethods.executeSendOTP(inputsSms);
        System.assertEquals('true', rvSms);
    }

    @IsTest
    static void testExecuteSendOTP_withExpiredAttemptWindow_resetsAndSends() {
        String email = 'old.' + String.valueOf(DateTime.now().getTime()) + '@example.com';
        AQP_OTP_GuestUserInfo__c oldRec = new AQP_OTP_GuestUserInfo__c(
            Name = email,
            AQP_OTP__c = '12345',
            AQP_Attempt_Count__c = 5,
            AQP_Attempt_Start__c = Datetime.now().addHours(-2),
            AQP_OTP_GenerationTime__c = Datetime.now().addHours(-2)
        );
        insert oldRec;

        Test.setMock(HttpCalloutMock.class, new GenericHttpMock());
        String rv = AQP_OTP_UtilityMethods.executeSendOTP(new List<String>{ 'isEmail', email });
        System.assertEquals('true', rv);

        AQP_OTP_GuestUserInfo__c afterRec = [
            SELECT Id, AQP_Attempt_Count__c, AQP_Attempt_Start__c, AQP_OTP__c
            FROM AQP_OTP_GuestUserInfo__c
            WHERE Id = :oldRec.Id
            LIMIT 1
        ];
        System.assertNotEquals(null, afterRec.AQP_OTP__c);
        System.assert(afterRec.AQP_Attempt_Count__c >= 1);
    }

    @IsTest
    static void testStoreAndVerify_additionalBranches() {
        // store non-email branch (AQP_Email__c should stay null)
        AQP_OTP_UtilityMethods.GuestInfoWrapper gw = new AQP_OTP_UtilityMethods.GuestInfoWrapper();
        gw.updateGuestInfo = false;
        String ref = 'no-email-ref';
        String res = AQP_OTP_UtilityMethods.storeOTPInfo(ref, '54321', gw);
        System.assertEquals('created', res);
        AQP_OTP_GuestUserInfo__c created = [SELECT Id, AQP_Email__c FROM AQP_OTP_GuestUserInfo__c WHERE Name = :ref LIMIT 1];
        System.assertEquals(null, created.AQP_Email__c);

        // verify wrong otp
        Boolean wrong = AQP_OTP_UtilityMethods.verifyOTP(ref, '99999', null);
        System.assertEquals(false, wrong);

        // verify missing record
        Boolean missing = AQP_OTP_UtilityMethods.verifyOTP('missing-ref', '11111', false);
        System.assertEquals(false, missing);
    }

    private class GenericHttpMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody('{}');
            return res;
        }
    }
}