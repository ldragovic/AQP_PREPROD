@IsTest
private class AQP_PC_UserMigrationBatch_Test {
    private static Integer seq = 0;

    @IsTest
    static void testPasswordGenerationPolicy() {
        for (Integer i = 0; i < 25; i++) {
            String pwd = AQP_PC_UserMigrationBatch.generateCompliantPassword();
            System.assertEquals(8, pwd.length(), 'La password deve avere lunghezza 8.');
            System.assertEquals(true, AQP_PC_UserMigrationBatch.isPasswordCompliant(pwd), 'La password generata deve rispettare la policy.');
        }

        System.assertEquals(false, AQP_PC_UserMigrationBatch.isPasswordCompliant('Ab1!'), 'Password troppo corta.');
        System.assertEquals(false, AQP_PC_UserMigrationBatch.isPasswordCompliant('abcdefgh'), 'Manca maiuscola/numero/speciale.');
        System.assertEquals(false, AQP_PC_UserMigrationBatch.isPasswordCompliant('ABCDEFGH'), 'Manca minuscola/numero/speciale.');
        System.assertEquals(false, AQP_PC_UserMigrationBatch.isPasswordCompliant('Abcdefgh'), 'Manca numero/speciale.');
        System.assertEquals(false, AQP_PC_UserMigrationBatch.isPasswordCompliant('Abcdefg1'), 'Manca speciale.');
        System.assertEquals(true, AQP_PC_UserMigrationBatch.isPasswordCompliant('Abcde1!x'), 'Password valida di controllo.');
    }

    @IsTest
    static void testBatchSmokeExecution() {
        Test.startTest();
        Id jobId = Database.executeBatch(new AQP_PC_UserMigrationBatch(3, null, false), 100);
        Test.stopTest();

        AsyncApexJob job = [
            SELECT Id, Status, NumberOfErrors
            FROM AsyncApexJob
            WHERE Id = :jobId
            LIMIT 1
        ];

        System.assertEquals('Completed', job.Status, 'Il batch deve completare senza eccezioni.');
        System.assertEquals(0, job.NumberOfErrors, 'Il batch non deve avere errori runtime.');
    }

    @IsTest
    static void testUtilityMethods() {
        String longMessage = '';
        for (Integer i = 0; i < 3505; i++) {
            longMessage += 'x';
        }

        String truncated = AQP_PC_UserMigrationBatch.truncateError(longMessage);
        System.assertEquals(3000, truncated.length(), 'Il messaggio errore deve essere troncato a 3000.');
        System.assertEquals('Unknown error', AQP_PC_UserMigrationBatch.flattenEmailErrors(null), 'Fallback error message atteso.');
    }

    @IsTest
    static void testBatchExecute_withEligibleUsers_coversSuccessAndFailure() {
        Profile p = [SELECT Id, Name FROM Profile WHERE Id = :UserInfo.getProfileId() LIMIT 1];
        AQP_PC_UserMigrationBatch.testProfileNameOverride = p.Name;

        User uOk = makeMigrationUser(p.Id, 'ok', true);
        User uSkipped = makeMigrationUser(p.Id, 'skipped', true);
        uSkipped.AQP_Migrazione_Retry_Count__c = 3;
        update uSkipped;

        Test.startTest();
        Id jobId = Database.executeBatch(new AQP_PC_UserMigrationBatch(3, null, false), 50);
        Test.stopTest();

        AsyncApexJob job = [SELECT Id, Status, NumberOfErrors FROM AsyncApexJob WHERE Id = :jobId LIMIT 1];
        System.assertEquals('Completed', job.Status);
        System.assertEquals(0, job.NumberOfErrors);

        User uOkAfter = [
            SELECT AQP_Migrazione_completa__c, AQP_Migrazione_Password_Errata__c, AQP_Migrazione_Email_Inviata__c, AQP_Migrazione_Retry_Count__c
            FROM User
            WHERE Id = :uOk.Id
        ];
        System.assertEquals(true, uOkAfter.AQP_Migrazione_completa__c);
        System.assertEquals(false, uOkAfter.AQP_Migrazione_Password_Errata__c);
        System.assertEquals(true, uOkAfter.AQP_Migrazione_Email_Inviata__c);

        User uSkippedAfter = [
            SELECT AQP_Migrazione_completa__c, AQP_Migrazione_Password_Errata__c, AQP_Migrazione_Email_Inviata__c, AQP_Migrazione_Retry_Count__c
            FROM User
            WHERE Id = :uSkipped.Id
        ];
        System.assertEquals(false, uSkippedAfter.AQP_Migrazione_completa__c);
        System.assertEquals(false, uSkippedAfter.AQP_Migrazione_Password_Errata__c);
        System.assertEquals(false, uSkippedAfter.AQP_Migrazione_Email_Inviata__c);
        System.assertEquals(3, Integer.valueOf(uSkippedAfter.AQP_Migrazione_Retry_Count__c));

        AQP_PC_UserMigrationBatch.testProfileNameOverride = null;
    }

    @IsTest
    static void testBatchExecute_onlyFailedUsersFilter() {
        Profile p = [SELECT Id, Name FROM Profile WHERE Id = :UserInfo.getProfileId() LIMIT 1];
        AQP_PC_UserMigrationBatch.testProfileNameOverride = p.Name;

        User uFailed = makeMigrationUser(p.Id, 'failed', true);
        uFailed.AQP_Migrazione_Password_Errata__c = true;
        update uFailed;

        User uNotFailed = makeMigrationUser(p.Id, 'notfailed', true);
        uNotFailed.AQP_Migrazione_Password_Errata__c = false;
        update uNotFailed;

        Test.startTest();
        Id jobId = Database.executeBatch(new AQP_PC_UserMigrationBatch(3, null, true), 50);
        Test.stopTest();

        AsyncApexJob job = [SELECT Id, Status, NumberOfErrors FROM AsyncApexJob WHERE Id = :jobId LIMIT 1];
        System.assertEquals('Completed', job.Status);
        System.assertEquals(0, job.NumberOfErrors);

        User uFailedAfter = [SELECT AQP_Migrazione_completa__c FROM User WHERE Id = :uFailed.Id];
        User uNotFailedAfter = [SELECT AQP_Migrazione_completa__c FROM User WHERE Id = :uNotFailed.Id];
        System.assertEquals(true, uFailedAfter.AQP_Migrazione_completa__c);
        System.assertEquals(false, uNotFailedAfter.AQP_Migrazione_completa__c);

        AQP_PC_UserMigrationBatch.testProfileNameOverride = null;
    }

    @IsTest
    static void testConstructorsStartAndFinishCoverage() {
        Profile p = [SELECT Id, Name FROM Profile WHERE Id = :UserInfo.getProfileId() LIMIT 1];
        AQP_PC_UserMigrationBatch.testProfileNameOverride = p.Name;

        AQP_PC_UserMigrationBatch b0 = new AQP_PC_UserMigrationBatch();
        AQP_PC_UserMigrationBatch b1 = new AQP_PC_UserMigrationBatch(2);
        AQP_PC_UserMigrationBatch b2 = new AQP_PC_UserMigrationBatch(2, null);
        AQP_PC_UserMigrationBatch b3 = new AQP_PC_UserMigrationBatch(2, null, true);

        System.assertNotEquals(null, b0.start(null));
        System.assertNotEquals(null, b1.start(null));
        System.assertNotEquals(null, b2.start(null));
        System.assertNotEquals(null, b3.start(null));

        b0.finish(null);
        b1.finish(null);
        b2.finish(null);
        b3.finish(null);

        AQP_PC_UserMigrationBatch.testProfileNameOverride = null;
    }

    @IsTest
    static void testExecuteWithEmptyScopeAndNonEligibleUser() {
        Profile p = [SELECT Id, Name FROM Profile WHERE Id = :UserInfo.getProfileId() LIMIT 1];
        AQP_PC_UserMigrationBatch.testProfileNameOverride = p.Name;

        AQP_PC_UserMigrationBatch batch = new AQP_PC_UserMigrationBatch(3, null, false);
        batch.execute(null, new List<SObject>());

        User notEligible = makeMigrationUser(p.Id, 'noteligible', true);
        notEligible.AQP_Iniziali_Operatore__c = 'ALTRO';
        update notEligible;

        List<SObject> scope = new List<SObject>{
            [SELECT Id FROM User WHERE Id = :notEligible.Id LIMIT 1]
        };

        batch.execute(null, scope);

        User checkUser = [SELECT AQP_Migrazione_In_Corso__c, AQP_Migrazione_completa__c FROM User WHERE Id = :notEligible.Id];
        System.assertEquals(false, checkUser.AQP_Migrazione_In_Corso__c);
        System.assertEquals(false, checkUser.AQP_Migrazione_completa__c);

        AQP_PC_UserMigrationBatch.testProfileNameOverride = null;
    }

    @IsTest
    static void testExecute_forcedEmailMissingBranch() {
        Profile p = [SELECT Id, Name FROM Profile WHERE Id = :UserInfo.getProfileId() LIMIT 1];
        AQP_PC_UserMigrationBatch.testProfileNameOverride = p.Name;
        AQP_PC_UserMigrationBatch.testForceEmailMissing = true;

        User u = makeMigrationUser(p.Id, 'forcedmissing', true);

        Test.startTest();
        new AQP_PC_UserMigrationBatch(3, null, false).execute(null, new List<SObject>{ new User(Id = u.Id) });
        Test.stopTest();

        User afterUser = [
            SELECT AQP_Migrazione_completa__c, AQP_Migrazione_Password_Errata__c, AQP_Migrazione_Email_Inviata__c, AQP_Migrazione_Retry_Count__c, AQP_Migrazione_Last_Error__c
            FROM User
            WHERE Id = :u.Id
        ];
        System.assertEquals(false, afterUser.AQP_Migrazione_completa__c);
        System.assertEquals(true, afterUser.AQP_Migrazione_Password_Errata__c);
        System.assertEquals(false, afterUser.AQP_Migrazione_Email_Inviata__c);
        System.assertEquals(1, Integer.valueOf(afterUser.AQP_Migrazione_Retry_Count__c));
        System.assert(afterUser.AQP_Migrazione_Last_Error__c.contains('EMAIL_MISSING'));

        AQP_PC_UserMigrationBatch.testForceEmailMissing = null;
        AQP_PC_UserMigrationBatch.testProfileNameOverride = null;
    }

    private static User makeMigrationUser(Id profileId, String suffix, Boolean withEmail) {
        seq++;
        String stamp = String.valueOf(DateTime.now().getTime()) + '_' + String.valueOf(seq);
        User u = new User(
            LastName = 'Mig' + suffix,
            Email = withEmail ? 'mig.' + suffix + '.' + stamp + '@example.com' : 'mig.' + suffix + '.' + stamp + '@example.com',
            Username = 'mig.' + suffix + '.' + stamp + '@example.com',
            Alias = ('m' + suffix + stamp).substring(0, 8),
            TimeZoneSidKey = 'Europe/Rome',
            LocaleSidKey = 'it_IT',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'it',
            ProfileId = profileId,
            AQP_Iniziali_Operatore__c = 'Migrato da AQPFacile test',
            AQP_Migrazione_completa__c = false,
            AQP_Migrazione_Password_Errata__c = false,
            AQP_Migrazione_In_Corso__c = false,
            AQP_Migrazione_Email_Inviata__c = false,
            AQP_Migrazione_Retry_Count__c = 0
        );
        insert u;
        return u;
    }
}