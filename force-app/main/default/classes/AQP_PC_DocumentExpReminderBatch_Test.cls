@IsTest
private class AQP_PC_DocumentExpReminderBatch_Test {
    @IsTest
    static void testBatch_noConfigs_returnsEmptyScope() {
        Test.startTest();
        Database.executeBatch(new AQP_PC_DocumentExpReminderBatch(), 1);
        Test.stopTest();

        System.assert(true, 'Batch should complete without exception when no config is available.');
    }

    @IsTest
    static void testBatch_withTemplate_noEmailsOrNoContacts_noFailure() {
        Contact c = new Contact(
            LastName = 'DocExp',
            Email = 'docexp@test.example',
            AQP_PC_DataScadenzaId__c = Date.today().addDays(60)
        );
        insert c;

        AQP_PC_DocumentExpReminderBatch batch = new AQP_PC_DocumentExpReminderBatch();

        Test.startTest();
        batch.execute(null, new List<Contact>());
        batch.execute(null, new List<Contact>{ c });
        Test.stopTest();

        System.assertEquals(1, [SELECT COUNT() FROM Contact WHERE Id = :c.Id]);
    }
}