@RestResource(urlMapping='/createCaseShare')
global with sharing class AQP_CreateCaseShareAsAdmin {
    @HttpPost
    global static string doPost(String caseId) {
        try {
            List<AQP_ApprovazioneLettera__c> reqList = [SELECT AQP_Approvatore_Alternativo__c FROM AQP_ApprovazioneLettera__c WHERE AQP_Case__c = :caseId AND AQP_Stato_Richiesta__c = 'In Approvazione' ORDER BY Name];
            if (reqList.size() > 0) {
                CaseShare caseShare = new CaseShare();
                caseShare.CaseId = caseId;
                caseShare.UserOrGroupId = reqList[0].AQP_Approvatore_Alternativo__c;
                caseShare.CaseAccessLevel = 'Edit';
                caseShare.RowCause = Schema.CaseShare.RowCause.Manual;
                insert caseShare;
            }
        } catch (Exception e) {
            return 'KO';
        }
        return 'OK';
    }
}