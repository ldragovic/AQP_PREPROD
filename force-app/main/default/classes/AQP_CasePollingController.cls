public with sharing class AQP_CasePollingController {
    public class caseInfoWrapper {
        @AuraEnabled
        public String faseCase;
        @AuraEnabled
        public String operazioneCase;
        @AuraEnabled
        public String tipoAzione;
        @AuraEnabled
        public String statoCase;
    }
    @AuraEnabled
    public static CaseInfoWrapper getCaseInfo(String caseId) {
        try {
            List<Case> caseList = [SELECT id, AQP_Fase__c, AQP_OrdineOperazione__c,Status FROM Case WHERE Id = :caseId];
            CaseInfoWrapper cInfo = new CaseInfoWrapper();
            if (!caseList.isEmpty()) {
                cInfo.faseCase = String.isNotBlank(caseList[0].AQP_Fase__c) ? caseList[0].AQP_Fase__c : null;
                cInfo.operazioneCase = String.isNotBlank(caseList[0].AQP_OrdineOperazione__c) ? caseList[0].AQP_OrdineOperazione__c : null;
                cInfo.statoCase = String.isNotBlank(caseList[0].Status) ? caseList[0].Status : null;
            }
            return cInfo;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
}