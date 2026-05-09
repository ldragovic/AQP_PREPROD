public class AQP_PC_UserDeletionBatch implements Database.Batchable<SObject>, Database.Stateful, Database.AllowsCallouts {
    public class FunctionalCalloutException extends Exception {
    }
    private Set<Id> userIdsToClean = new Set<Id>();

    public Database.QueryLocator start(Database.BatchableContext bc) {
        Date today = Date.today();

        // Seleziono tutti gli utenti disattivi con token scaduto
        return Database.getQueryLocator(
            [
                SELECT Id, IsActive, AQP_PC_ReactivationToken__c, AQP_PC_ReactivationExpiration__c, AQP_PC_DeactivationDate__c, Email, Phone, Contact.Email, Contact.Phone, ContactId, Contact.AccountId, Contact.Account.AQP_Business_Partner__c, Profile.Name
                FROM User
                WHERE IsActive = FALSE AND AQP_PC_DeactivationDate__c != NULL AND AQP_PC_ReactivationToken__c != NULL AND AQP_PC_ReactivationExpiration__c != NULL AND AQP_PC_ReactivationExpiration__c < :today AND Profile.Name = 'AQP Portale Cliente Profile'
            ]
        );
    }

    public void execute(Database.BatchableContext bc, List<User> scope) {
        // Recupero accountId legati agli user del batch
        Set<Id> accountIds = new Set<Id>();
        Set<Id> usersId = new Set<Id>();
        for (User u : scope) {
            if (u.ContactId != null && u.Contact.AccountId != null) {
                accountIds.add(u.Contact.AccountId);
                usersId.add(u.Id);
            }
        }

        /*
         * DISATTIVAZIONE SERVIZI SPOSTATA IN AQP_MyProfileController.userDeactivation().
         * Manteniamo qui il codice commentato per possibile riattivazione futura lato batch.
         *
         * // Recupero tutti i contratti collegati a quegli account
         * Map<Id, List<Contract>> accountToContracts = new Map<Id, List<Contract>>();
         * if (!accountIds.isEmpty()) {
         *     for (Contract c : [
         *         SELECT Id, AccountId, AQP_CustomerAccount__c, AQP_Numero_Contratto__c, Account.AQP_Stato_BollettaMail__c, Account.AQP_Stato_Alert_Forti_Consumi__c
         *         FROM Contract
         *         WHERE AQP_CustomerAccount__c IN :accountIds
         *     ]) {
         *         if (!accountToContracts.containsKey(c.AQP_CustomerAccount__c)) {
         *             accountToContracts.put(c.AQP_CustomerAccount__c, new List<Contract>());
         *         }
         *         accountToContracts.get(c.AQP_CustomerAccount__c).add(c);
         *     }
         * }
         */

        // Data Richiesta: 20260409 - 20260409_Dettaglio_ISSUE_09042026.md - Item 61
        // Eliminazione Case in bozza: delega la cascata completa a AQP_PC_ProcessiController
        Id draftCaseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('AQP_PC_Bozza').getRecordTypeId();
        List<Case> draftCases = [
            SELECT Id
            FROM Case
            WHERE CreatedById IN :usersId AND RecordTypeId = :draftCaseRecordTypeId
        ];
        Set<Id> draftCaseIds = new Map<Id, Case>(draftCases).keySet();

        if (!draftCaseIds.isEmpty()) {
            AQP_PC_ProcessiController.deleteDraftCases(draftCaseIds);
        }

        for (User u : scope) {
            userIdsToClean.add(u.Id);
        }
    }

    public void finish(Database.BatchableContext bc) {
        if (!userIdsToClean.isEmpty()) {
            List<User> usersToClean = [
                SELECT Id, AQP_PC_ReactivationToken__c, AQP_PC_ReactivationExpiration__c
                FROM User
                WHERE Id IN :userIdsToClean
            ];
            for (User u : usersToClean) {
                u.AQP_PC_ReactivationToken__c = null;
                u.AQP_PC_ReactivationExpiration__c = null;
            }
            update usersToClean;
        }
        System.debug('Batch AQP_PC_UserDeletionBatch completato.');
    }
}