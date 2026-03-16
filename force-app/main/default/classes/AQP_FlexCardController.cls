public without sharing class AQP_FlexCardController {
    @AuraEnabled
    public static Case getEngineInfo(String recordId) {
        try {
            List<Case> engineObjectList = [
                    SELECT Id, AQP_Fase__c, AQP_OrdineOperazione__c, AQP_Processo__c, AQP_Step__c, AQP_Canale_di_ingresso__c, AQP_Tassonomia__r.Name, AQP_Tassonomia__r.AQP_Steps__c,isCurrentUserOwner__c,Status,AQP_Azione_corrente__c
                    FROM Case
                    WHERE Id = :recordId
            ];
            if (!engineObjectList.isEmpty()) {
                return engineObjectList[0];
            }
            return null;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static Map<String, Object> getMatrixInfo(String recordId) {
        Map<String, Object> ipInput = new Map<String, Object>();
        Map<String, Object> ritorno = new Map<String, Object>();
        ipInput.put(AQP_EngineConstants.ABPM_OMNI_CONTEXT_ID_KEY, recordId);

        system.debug('Ip_Input: ' + JSON.serializePretty(ipInput));
        Map<String, Object> ipOptions = new Map<String, Object>();
        Map<String, Object> ipOutput = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(AQP_EngineConstants.ABPM_INTEGRATION_PROCEDURE_ENGINEIPMATRIX, ipInput, ipOptions);
        system.debug(JSON.serializePretty(ipOutput));
        //Map<String, Object> ipOutputPross = (Map<String, Object>) ipOutput.get('ProssimaOperazione');

        return ipOutput;
    }
}