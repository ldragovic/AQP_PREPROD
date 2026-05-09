public with sharing class AQP_ContactTriggerHandler {
    private static final String CONTACT_RT_DEV_NAME = 'AQP_Persona_WEB';
    private static final String EMAIL_DUPLICATE_MESSAGE = 'Esiste gia un Contact MyAQP con la stessa Email.';

    public static void beforeInsert(List<Contact> triggerNew) {
        Id targetRtId = getTargetRecordTypeId();
        if (targetRtId == null) {
            return;
        }

        validateEmailUniqueness(triggerNew, null, targetRtId);
        validateFiscalCode(triggerNew, null, targetRtId);
        validateVatNumber(triggerNew, null, targetRtId);
    }

    public static void beforeUpdate(List<Contact> triggerNew, Map<Id, Contact> oldMap) {
        Id targetRtId = getTargetRecordTypeId();
        if (targetRtId == null) {
            return;
        }

        validateEmailUniqueness(triggerNew, oldMap, targetRtId);
        validateFiscalCode(triggerNew, oldMap, targetRtId);
        validateVatNumber(triggerNew, oldMap, targetRtId);
    }

    private static void validateFiscalCode(List<Contact> contacts, Map<Id, Contact> oldMap, Id targetRtId) {
        for (Contact contactRecord : contacts) {
            if (contactRecord.RecordTypeId != targetRtId) {
                continue;
            }

            if (oldMap != null && !hasRelevantChanges(contactRecord, oldMap.get(contactRecord.Id))) {
                continue;
            }

            if (!validateRequiredFields(contactRecord)) {
                continue;
            }

            String esito = AQP_Codice_Fiscale_check.CheckFiscalCode(
                contactRecord.AQP_Codice_Fiscale__c,
                contactRecord.FirstName,
                contactRecord.LastName
            );

            if (esito != AQP_Codice_Fiscale_check.CONSTANT_OK) {
                contactRecord.AQP_Codice_Fiscale__c.addError(esito);
            }
        }
    }

    private static void validateEmailUniqueness(List<Contact> contacts, Map<Id, Contact> oldMap, Id targetRtId) {
        Map<String, List<Contact>> contactsByNormalizedEmail = new Map<String, List<Contact>>();
        Set<String> emailCandidates = new Set<String>();
        Set<Id> currentContactIds = new Set<Id>();

        for (Contact contactRecord : contacts) {
            if (contactRecord.Id != null) {
                currentContactIds.add(contactRecord.Id);
            }

            if (contactRecord.RecordTypeId != targetRtId || String.isBlank(contactRecord.Email)) {
                continue;
            }

            Contact oldRecord = oldMap == null ? null : oldMap.get(contactRecord.Id);
            if (!hasRelevantEmailChanges(contactRecord, oldRecord)) {
                continue;
            }

            String normalizedEmail = normalizeEmail(contactRecord.Email);
            emailCandidates.add(contactRecord.Email.trim());

            if (!contactsByNormalizedEmail.containsKey(normalizedEmail)) {
                contactsByNormalizedEmail.put(normalizedEmail, new List<Contact>());
            }
            contactsByNormalizedEmail.get(normalizedEmail).add(contactRecord);
        }

        if (contactsByNormalizedEmail.isEmpty()) {
            return;
        }

        for (String normalizedEmail : contactsByNormalizedEmail.keySet()) {
            List<Contact> sameEmailContacts = contactsByNormalizedEmail.get(normalizedEmail);
            if (sameEmailContacts.size() > 1) {
                for (Contact duplicateContact : sameEmailContacts) {
                    duplicateContact.Email.addError(EMAIL_DUPLICATE_MESSAGE);
                }
            }
        }

        List<Contact> existingContacts = [
            SELECT Id, Email
            FROM Contact
            WHERE RecordTypeId = :targetRtId
                AND Email IN :emailCandidates
                AND Id NOT IN :currentContactIds
        ];

        Set<String> existingNormalizedEmails = new Set<String>();
        for (Contact existingContact : existingContacts) {
            existingNormalizedEmails.add(normalizeEmail(existingContact.Email));
        }

        for (String normalizedEmail : contactsByNormalizedEmail.keySet()) {
            if (!existingNormalizedEmails.contains(normalizedEmail)) {
                continue;
            }

            for (Contact duplicateContact : contactsByNormalizedEmail.get(normalizedEmail)) {
                duplicateContact.Email.addError(EMAIL_DUPLICATE_MESSAGE);
            }
        }
    }

    private static void validateVatNumber(List<Contact> contacts, Map<Id, Contact> oldMap, Id targetRtId) {
        for (Contact contactRecord : contacts) {
            if (contactRecord.RecordTypeId != targetRtId) {
                continue;
            }

            if (oldMap != null && !hasRelevantChanges(contactRecord, oldMap.get(contactRecord.Id))) {
                continue;
            }

            if (!validateRequiredFields(contactRecord)) {
                continue;
            }

            if (String.isBlank(contactRecord.AQP_Partita_IVA__c)) {
                continue;
            }

            String esito = AQP_Partita_IVA_check.chechPIVA(contactRecord.AQP_Partita_IVA__c, true);

            if (esito != AQP_Partita_IVA_check.CONSTANT_OK) {
                contactRecord.AQP_Partita_IVA__c.addError(esito);
            }
        }
    }

    private static Boolean hasRelevantChanges(Contact newRecord, Contact oldRecord) {
        if (oldRecord == null) {
            return true;
        }

        return newRecord.RecordTypeId != oldRecord.RecordTypeId ||
            newRecord.AQP_Codice_Fiscale__c != oldRecord.AQP_Codice_Fiscale__c ||
            newRecord.AQP_Partita_IVA__c != oldRecord.AQP_Partita_IVA__c ||
            newRecord.FirstName != oldRecord.FirstName ||
            newRecord.LastName != oldRecord.LastName;
    }

    private static Boolean hasRelevantEmailChanges(Contact newRecord, Contact oldRecord) {
        if (oldRecord == null) {
            return true;
        }

        return newRecord.RecordTypeId != oldRecord.RecordTypeId ||
            normalizeEmail(newRecord.Email) != normalizeEmail(oldRecord.Email);
    }

    private static Boolean validateRequiredFields(Contact contactRecord) {
        Boolean isValid = true;

        if (String.isBlank(contactRecord.AQP_Codice_Fiscale__c)) {
            contactRecord.AQP_Codice_Fiscale__c.addError('Il Codice Fiscale è obbligatorio.');
            isValid = false;
        }

        if (String.isBlank(contactRecord.FirstName)) {
            contactRecord.FirstName.addError('Il Nome è obbligatorio.');
            isValid = false;
        }

        if (String.isBlank(contactRecord.LastName)) {
            contactRecord.LastName.addError('Il Cognome è obbligatorio.');
            isValid = false;
        }

        if (String.isBlank(contactRecord.Phone)) {
            contactRecord.Phone.addError('Il Telefono è obbligatorio.');
            isValid = false;
        }

        if (String.isBlank(contactRecord.Email)) {
            contactRecord.Email.addError('La Email è obbligatoria.');
            isValid = false;
        }

        return isValid;
    }

    private static String normalizeEmail(String email) {
        return String.isBlank(email) ? null : email.trim().toLowerCase();
    }

    @TestVisible
    private static Id getTargetRecordTypeId() {
        Schema.RecordTypeInfo rtInfo = Schema.SObjectType.Contact
            .getRecordTypeInfosByDeveloperName()
            .get(CONTACT_RT_DEV_NAME);

        return rtInfo == null ? null : rtInfo.getRecordTypeId();
    }
}
