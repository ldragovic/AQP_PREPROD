@RestResource(urlMapping='/CambioStatoPreventivoInga')
global with sharing class AQP_CambioStatoPreventivoWS {
    global class PreventivoRequest {
        public String CaseNumber { get; set; }
        public String StatoPrev { get; set; }
        public String NumPreventivo { get; set; }
    }

    global class PreventivoResponse {
        public String ESITO { get; set; }
        public String CODESITO { get; set; }
        public String MESSAGGIO { get; set; }
    }

    @HttpPost
    global static PreventivoResponse post() {
        RestRequest RestCtxRequest = RestContext.request;
        PreventivoRequest request = (PreventivoRequest) JSON.deserialize(RestCtxRequest.requestBody.toString(), PreventivoRequest.class);

        PreventivoResponse resp = new PreventivoResponse();
        System.debug('Request: ' + request);
        try {
            resp.ESITO = 'KO';
            resp.CODESITO = '401';

            List<Case> caseList = [SELECT Id, AQP_Numero_Preventivo__c, AQP_Stato_Preventivo__c FROM Case WHERE AQP_TICKET_ID__c = :request.CaseNumber];

            if (!caseList.isEmpty()) {
                List<AQP_Appuntamento__c> geoPopTaskList = [SELECT Id, AQP_TIPO_IMPIANTO__c, AQP_Case__c, AQP_TipoLavoro__c, AQP_TIPO_LAVORO_IDRICO__c FROM AQP_Appuntamento__c WHERE AQP_Case__c = :caseList[0].Id AND AQP_Stato__c = 'ATTIVITA CONCLUSA'
                ORDER BY CreatedDate DESC
                LIMIT 1];
                caseList[0].AQP_Numero_Preventivo__c = request.NumPreventivo;
                caseList[0].AQP_Stato_Preventivo__c = request.StatoPrev;
                update caseList;

                //TIPO IMPIANTO AutorizzazioneLavori-IdricoSemplice#AutorizzazioneLavori-idricoComplesso
                String tipoImpianto = AQP_Constants.AUTORIZZAZIONE_LAVORI_IMPIANTO_SEMPLICE;
                if (!geoPopTaskList.isEmpty() && geoPopTaskList[0].AQP_TIPO_LAVORO_IDRICO__c != null && geoPopTaskList[0].AQP_TIPO_LAVORO_IDRICO__c.equalsIgnoreCase('Complesso')) {
                    tipoImpianto = AQP_Constants.AUTORIZZAZIONE_LAVORI_IMPIANTO_COMPLESSO;
                }
                //RICHIAMO INTEGRATION PROCEDURE PER RIATTIVARE MOTORE

                /* Map<String, Object> ipOptions = new Map<String, Object>();
                Map<String, Object> ipInput = new Map<String, Object>();
                ipInput.put('caseId', caseList[0].Id);
                ipInput.put('ritorno', tipoImpianto);
                Map<String, Object> ipOutput = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService('AQP_Motore_Ritorno_Integrazione', ipInput, ipOptions);*/
                riattivaMotoreCambioStato(caseList[0].Id, tipoImpianto, AQP_Constants.AUTORIZZAZIONE_LAVORI);

                resp.ESITO = 'OK';
                resp.CODESITO = '200';
                resp.MESSAGGIO = 'Il ticket è stato aggiornato correttamente con stato Preventivo: ' + request.StatoPrev;
                AQP_ErrorLogUtility.createErrorLog('AQP_CambioStatoPreventivoWS', 'post', JSON.serialize(request),'Cambio Stato Preventivo', '0', 'AQP_Log_RT',JSON.serialize(resp));
            } else {
                resp.MESSAGGIO = 'Errore: Nessun ticket trovato con CaseNumber: ' + request.CaseNumber;
                AQP_ErrorLogUtility.createErrorLog('AQP_CambioStatoPreventivoWS', 'post', JSON.serialize(request),'case non trovato', '0', 'AQP_Log_RT',JSON.serialize(resp));
            }
        } catch (Exception e) {
            resp.Esito = 'KO';
            resp.MESSAGGIO = 'Errore durante l\'elaborazione della richiesta: ' + e.getMessage();
            AQP_ErrorLogUtility.createErrorLog('AQP_CambioStatoPreventivoWS', 'post', JSON.serialize(request),'Cambio Stato Preventivo', '0', 'AQP_Log_RT',JSON.serialize(resp));
        }
        return resp;
    }

    @future(callout=true)
    public static void riattivaMotoreCambioStato(String caseId, String esito, String nomeInt) {
        Map<String, Object> ipOutput = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(AQP_Constants.AQP_RIATTIVA_MOTORE_IP, new Map<String, Object>{ 'caseId' => caseId, 'ritorno' => esito, 'nomeIntegrazione' => nomeInt }, new Map<String, Object>());
    }
}