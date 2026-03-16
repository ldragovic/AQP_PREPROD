/**
 * Created by fabriziocitro on 04/02/25.
 */

public without sharing class AQP_HeaderCommunityController {

    @AuraEnabled
    public static AQP_Ulteriori_Dettagli__c getUlterioriDettagli(Id recordId) {
        return [
                SELECT Id, Name, AQP_Stato__c, RecordType.DeveloperName
                FROM AQP_Ulteriori_Dettagli__c
                WHERE Id = :recordId
        ];
    }

    @AuraEnabled
    public static Case getCase(Id recordId) {
        return [
                SELECT Id, CaseNumber, RecordType.DeveloperName, Account.Name, AQP_Ticket_id__c, AQP_Codice_BP__c, AQP_BillingAccount__r.AQP_Conto_Contrattuale__c, AQP_Abitato__r.Name, Numero_contratto_SAP__c, Codice_Fiscale_BP__c, P_iva_Account__c
                FROM Case
                WHERE Id = :recordId
        ];
    }
}