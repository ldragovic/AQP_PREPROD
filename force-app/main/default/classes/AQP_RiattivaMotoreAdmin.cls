@RestResource(urlMapping='/riattivaMotoreAdmin')
global class AQP_RiattivaMotoreAdmin {
    @HttpPost
    global static void doPost(String cId,String esito, String nomeIntegrazione) {
        try {
            riattivaMotore(cId,esito,nomeIntegrazione);
        } catch (Exception e) { AQP_ErrorLogUtility.createErrorLog('AQP_RiattivaMotoreAdmin', 'doPost', 'Id: '+cId+' esito: '+esito+' nomeIntegrazione: '+nomeIntegrazione, e.getMessage(), String.valueOf(e.getLineNumber()), AQP_Constants.AQP_LOG_EXCEPTION_RT);
        }
    }
    public static void riattivaMotore(String caseId, String esito, String nomeInt) {
        Map<String, Object> ipOutput = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService('AQP_Riattiva_Motore', new Map<String, Object>{ 'caseId' => caseId, 'ritorno' => esito, 'nomeIntegrazione' => nomeInt }, new Map<String, Object>());
    }
}