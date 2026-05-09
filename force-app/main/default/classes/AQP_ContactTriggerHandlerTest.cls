@IsTest
private class AQP_ContactTriggerHandlerTest {
    @IsTest
    static void blocksInvalidFiscalCodeForPersonaWeb() {
        Id contactRtId = AQP_ContactTriggerHandler.getTargetRecordTypeId();
        if (contactRtId == null) {
            return;
        }

        Contact contactRecord = new Contact(
            RecordTypeId = contactRtId,
            FirstName = 'MARTA LUISA',
            LastName = 'ROSSI',
            Email = 'invalid@example.com',
            Phone = '3331234567',
            AQP_Codice_Fiscale__c = 'CSCMTL17D41C154V'
        );

        Test.startTest();
        Database.SaveResult result = Database.insert(contactRecord, false);
        Test.stopTest();

        System.assertEquals(false, result.isSuccess());
        System.assert(result.getErrors()[0].getMessage().contains('prime 6 lettere') || result.getErrors()[0].getMessage().contains('Codice Fiscale'));
    }

    @IsTest
    static void allowsValidFiscalCodeForPersonaWeb() {
        Id contactRtId = AQP_ContactTriggerHandler.getTargetRecordTypeId();
        if (contactRtId == null) {
            return;
        }

        Contact contactRecord = new Contact(
            RecordTypeId = contactRtId,
            FirstName = 'MARTA LUISA',
            LastName = 'CASCIANINI',
            Email = 'valid@example.com',
            Phone = '3331234567',
            AQP_Codice_Fiscale__c = 'CSCMTL17D41C154V'
        );

        Test.startTest();
        Database.SaveResult result = Database.insert(contactRecord, false);
        Test.stopTest();

        System.assertEquals(true, result.isSuccess());
    }

    @IsTest
    static void blocksBlankRequiredFieldsForPersonaWeb() {
        Id contactRtId = AQP_ContactTriggerHandler.getTargetRecordTypeId();
        if (contactRtId == null) {
            return;
        }

        Contact contactRecord = new Contact(
            RecordTypeId = contactRtId,
            LastName = ''
        );

        Test.startTest();
        Database.SaveResult result = Database.insert(contactRecord, false);
        Test.stopTest();

        System.assertEquals(false, result.isSuccess());

        List<String> messages = new List<String>();
        for (Database.Error errorItem : result.getErrors()) {
            messages.add(errorItem.getMessage());
        }

        System.assert(String.join(messages, ' | ').contains('Codice Fiscale è obbligatorio'));
        System.assert(String.join(messages, ' | ').contains('Nome è obbligatorio'));
        System.assert(String.join(messages, ' | ').contains('Cognome è obbligatorio'));
        System.assert(String.join(messages, ' | ').contains('Telefono è obbligatorio'));
        System.assert(String.join(messages, ' | ').contains('Email è obbligatoria'));
    }

    @IsTest
    static void blocksDuplicateEmailAgainstExistingContact() {
        Id contactRtId = AQP_ContactTriggerHandler.getTargetRecordTypeId();
        if (contactRtId == null) {
            return;
        }

        insert new Contact(
            RecordTypeId = contactRtId,
            FirstName = 'MARTA LUISA',
            LastName = 'CASCIANINI',
            Email = 'dup@example.com',
            Phone = '3331234567',
            AQP_Codice_Fiscale__c = 'CSCMTL17D41C154V'
        );

        Contact duplicateContact = new Contact(
            RecordTypeId = contactRtId,
            FirstName = 'MARTA LUISA',
            LastName = 'CASCIANINI',
            Email = 'dup@example.com',
            Phone = '3331234568',
            AQP_Codice_Fiscale__c = 'CSCMTL17D41C154V'
        );

        Test.startTest();
        Database.SaveResult result = Database.insert(duplicateContact, false);
        Test.stopTest();

        System.assertEquals(false, result.isSuccess());
        System.assert(result.getErrors()[0].getMessage().contains('stessa Email'));
    }

    @IsTest
    static void blocksDuplicateEmailInsideSameBatch() {
        Id contactRtId = AQP_ContactTriggerHandler.getTargetRecordTypeId();
        if (contactRtId == null) {
            return;
        }

        List<Contact> contacts = new List<Contact>{
            new Contact(
                RecordTypeId = contactRtId,
                FirstName = 'MARTA LUISA',
                LastName = 'CASCIANINI',
                Email = 'batchdup@example.com',
                Phone = '3331234567',
                AQP_Codice_Fiscale__c = 'CSCMTL17D41C154V'
            ),
            new Contact(
                RecordTypeId = contactRtId,
                FirstName = 'MARTA LUISA',
                LastName = 'CASCIANINI',
                Email = 'batchdup@example.com',
                Phone = '3331234568',
                AQP_Codice_Fiscale__c = 'CSCMTL17D41C154V'
            )
        };

        Test.startTest();
        Database.SaveResult[] results = Database.insert(contacts, false);
        Test.stopTest();

        System.assertEquals(false, results[0].isSuccess());
        System.assertEquals(false, results[1].isSuccess());
        System.assert(results[0].getErrors()[0].getMessage().contains('stessa Email'));
        System.assert(results[1].getErrors()[0].getMessage().contains('stessa Email'));
    }

    @IsTest
    static void blocksInvalidVatNumberForPersonaWeb() {
        Id contactRtId = AQP_ContactTriggerHandler.getTargetRecordTypeId();
        if (contactRtId == null) {
            return;
        }

        Contact contactRecord = new Contact(
            RecordTypeId = contactRtId,
            FirstName = 'MARTA LUISA',
            LastName = 'CASCIANINI',
            Email = 'invalid-vat@example.com',
            Phone = '3331234570',
            AQP_Codice_Fiscale__c = 'CSCMTL17D41C154V',
            AQP_Partita_IVA__c = '12345678901'
        );

        Test.startTest();
        Database.SaveResult result = Database.insert(contactRecord, false);
        Test.stopTest();

        System.assertEquals(false, result.isSuccess());
        System.assert(result.getErrors()[0].getMessage().contains('Partita IVA'));
    }

    @IsTest
    static void allowsValidVatNumberForPersonaWebOnUpdate() {
        Id contactRtId = AQP_ContactTriggerHandler.getTargetRecordTypeId();
        if (contactRtId == null) {
            return;
        }

        Contact contactRecord = new Contact(
            RecordTypeId = contactRtId,
            FirstName = 'MARTA LUISA',
            LastName = 'CASCIANINI',
            Email = 'valid-vat@example.com',
            Phone = '3331234571',
            AQP_Codice_Fiscale__c = 'CSCMTL17D41C154V'
        );
        insert contactRecord;

        contactRecord.AQP_Partita_IVA__c = '55816680882';

        Test.startTest();
        Database.SaveResult result = Database.update(contactRecord, false);
        Test.stopTest();

        System.assertEquals(true, result.isSuccess());
    }
}