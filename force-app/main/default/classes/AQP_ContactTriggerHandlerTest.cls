@IsTest
private class AQP_ContactTriggerHandlerTest {
    private static final String VALID_CF = 'CSCMTL17D41C154V';
    private static final String VALID_VAT = '55816680882';

    private static Id getPersonaWebRecordTypeId() {
        return AQP_ContactTriggerHandler.getTargetRecordTypeId();
    }

    private static Contact buildValidPersonaWebContact(String emailValue, String phoneValue) {
        return new Contact(
            RecordTypeId = getPersonaWebRecordTypeId(),
            FirstName = 'MARTA LUISA',
            LastName = 'CASCIANINI',
            Email = emailValue,
            Phone = phoneValue,
            AQP_Codice_Fiscale__c = VALID_CF
        );
    }

    private static void assertRecordHasErrors(Contact contactRecord) {
        System.assertEquals(true, contactRecord.hasErrors());
        System.assert(contactRecord.getErrors().size() > 0);
    }

    private static void assertRecordHasNoErrors(Contact contactRecord) {
        System.assertEquals(false, contactRecord.hasErrors());
        System.assertEquals(0, contactRecord.getErrors().size());
    }

    @IsTest
    static void beforeInsertBlocksInvalidFiscalCodeForPersonaWeb() {
        if (getPersonaWebRecordTypeId() == null) {
            return;
        }

        Contact contactRecord = buildValidPersonaWebContact('invalid-cf@example.com', '3331234567');
        contactRecord.LastName = 'ROSSI';

        Test.startTest();
        AQP_ContactTriggerHandler.beforeInsert(new List<Contact>{ contactRecord });
        Test.stopTest();

        assertRecordHasErrors(contactRecord);
    }

    @IsTest
    static void beforeInsertAllowsValidFiscalCodeForPersonaWeb() {
        if (getPersonaWebRecordTypeId() == null) {
            return;
        }

        Contact contactRecord = buildValidPersonaWebContact('valid@example.com', '3331234567');

        Test.startTest();
        AQP_ContactTriggerHandler.beforeInsert(new List<Contact>{ contactRecord });
        Test.stopTest();

        assertRecordHasNoErrors(contactRecord);
    }

    @IsTest
    static void beforeInsertBlocksBlankRequiredFieldsForPersonaWeb() {
        if (getPersonaWebRecordTypeId() == null) {
            return;
        }

        Contact contactRecord = new Contact(RecordTypeId = getPersonaWebRecordTypeId());

        Test.startTest();
        AQP_ContactTriggerHandler.beforeInsert(new List<Contact>{ contactRecord });
        Test.stopTest();

        assertRecordHasErrors(contactRecord);
    }

    @IsTest
    static void beforeInsertBlocksDuplicateEmailAgainstExistingContact() {
        if (getPersonaWebRecordTypeId() == null) {
            return;
        }

        insert buildValidPersonaWebContact('dup@example.com', '3331234567');

        Contact duplicateContact = buildValidPersonaWebContact('dup@example.com', '3331234568');

        Test.startTest();
        AQP_ContactTriggerHandler.beforeInsert(new List<Contact>{ duplicateContact });
        Test.stopTest();

        assertRecordHasErrors(duplicateContact);
    }

    @IsTest
    static void beforeInsertBlocksDuplicateEmailInsideSameBatch() {
        if (getPersonaWebRecordTypeId() == null) {
            return;
        }

        Contact firstContact = buildValidPersonaWebContact('batchdup@example.com', '3331234567');
        Contact secondContact = buildValidPersonaWebContact('batchdup@example.com', '3331234568');

        Test.startTest();
        AQP_ContactTriggerHandler.beforeInsert(new List<Contact>{ firstContact, secondContact });
        Test.stopTest();

        assertRecordHasErrors(firstContact);
        assertRecordHasErrors(secondContact);
    }

    @IsTest
    static void beforeInsertBlocksInvalidVatNumberForPersonaWeb() {
        if (getPersonaWebRecordTypeId() == null) {
            return;
        }

        Contact contactRecord = buildValidPersonaWebContact('invalid-vat@example.com', '3331234570');
        contactRecord.AQP_Partita_IVA__c = '12345678901';

        Test.startTest();
        AQP_ContactTriggerHandler.beforeInsert(new List<Contact>{ contactRecord });
        Test.stopTest();

        assertRecordHasErrors(contactRecord);
    }

    @IsTest
    static void beforeUpdateAllowsValidVatNumberForPersonaWeb() {
        if (getPersonaWebRecordTypeId() == null) {
            return;
        }

        Contact oldContact = buildValidPersonaWebContact('valid-vat@example.com', '3331234571');
        insert oldContact;

        Contact updatedContact = oldContact.clone(false, true, false, false);
        updatedContact.Id = oldContact.Id;
        updatedContact.AQP_Partita_IVA__c = VALID_VAT;

        Test.startTest();
        AQP_ContactTriggerHandler.beforeUpdate(
            new List<Contact>{ updatedContact },
            new Map<Id, Contact>{ oldContact.Id => oldContact }
        );
        Test.stopTest();

        assertRecordHasNoErrors(updatedContact);
    }

    @IsTest
    static void beforeUpdateSkipsValidationWhenOnlyPhoneChanges() {
        if (getPersonaWebRecordTypeId() == null) {
            return;
        }

        Contact oldContact = buildValidPersonaWebContact('phone-update@example.com', '3331234572');
        insert oldContact;

        Contact updatedContact = oldContact.clone(false, true, false, false);
        updatedContact.Id = oldContact.Id;
        updatedContact.Phone = '3339999999';

        Test.startTest();
        AQP_ContactTriggerHandler.beforeUpdate(
            new List<Contact>{ updatedContact },
            new Map<Id, Contact>{ oldContact.Id => oldContact }
        );
        Test.stopTest();

        assertRecordHasNoErrors(updatedContact);
    }
}