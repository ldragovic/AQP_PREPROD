public with sharing class AQP_ApprovazioneLetteraMassiva_Batch implements Database.Batchable<sObject> {
    public List<String> idCases { get; set; }
    public AQP_ApprovazioneLetteraMassiva_Batch(List<String> caseIdReference) {
        idCases = caseIdReference;
    }

    public Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator(
            [
                SELECT id
                FROM Case
                WHERE Id = :idCases
            ]
        );
    }

    public void execute(Database.BatchableContext BC, List<Case> scope) {
        try {
            List<AQP_ApprovazioneLettera__c> lettereToApprovare = [
                SELECT id, AQP_Userthatsign__c
                FROM AQP_ApprovazioneLettera__c
                WHERE AQP_Case__c = :scope[0].Id AND AQP_Stato_Richiesta__c = 'Firma Documenti In Corso'
            ];
            AQP_ApprovazioneLettereController.isMassiva = true;
            AQP_ApprovazioneLettereController.signDocumentGeneration(scope[0].Id, lettereToApprovare[0].Id, null, lettereToApprovare[0].AQP_Userthatsign__c);
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_ApprovazioneLetteraMassiva_Batch', 'signDocumentGeneration', JSON.serialize(scope), e.getMessage(), String.valueOf(e.getLineNumber()), null);
        }
    }

    public void finish(Database.BatchableContext BC) {
        for (string casesId : idCases) {
            Id batchInstanceId = Database.executeBatch(new AQP_ApprovazioneFirmaDocument_Batch(new List<String>{ casesId }), 200);
        }
    }
}