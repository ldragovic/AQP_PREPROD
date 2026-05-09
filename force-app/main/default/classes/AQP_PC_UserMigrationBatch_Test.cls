@IsTest
private class AQP_PC_UserMigrationBatch_Test {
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
}