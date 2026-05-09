/**
 * @description       : 
 * @author            : s.piccinelli@almaviva.it
 * @group             : 
 * @last modified on  : 11-07-2025
 * @last modified by  : s.piccinelli@almaviva.it
**/
public without sharing class AQP_PC_ReclamoBP_Controller {
    @AuraEnabled(cacheable=true)
    public static Account getBusinessPartnerByAccountId(Id accountId) {
        if (accountId == null) return null;
        // Adatta la query ai tuoi campi BP
        return [
            SELECT Id, Name,
                   AQP_Business_Partner__c,
                   AQP_Ragione_Sociale__c,
                   AQP_Codice_Fiscale__c,
                   AQP_Partita_Iva__c,
                   vlocity_cmt__PremisesId__r.Name
            FROM Account
            WHERE Id = :accountId
            LIMIT 1
        ];
    }

    @AuraEnabled(cacheable=true)
    public static Id getCurrentUserContactId() {
        return [SELECT ContactId FROM User WHERE Id = :UserInfo.getUserId()].ContactId;
    }

    @AuraEnabled(cacheable=true)
    public static Case findExistingCase(Id accountId, Id contactId, String tassonomiaName) {
        if (accountId == null || contactId == null || String.isBlank(tassonomiaName)) return null;

        List<Case> rows = [
            SELECT Id, CaseNumber
            FROM Case
            WHERE IsClosed = false
              AND AccountId = :accountId
              AND ContactId = :contactId
              AND AQP_Testo_Tassonomia__c = :tassonomiaName
            ORDER BY CreatedDate DESC
            LIMIT 1
        ];
        return rows.isEmpty() ? null : rows[0];
    }
}