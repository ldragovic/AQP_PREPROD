@RestResource(urlMapping='/InvioPreventivoStampaMassiva')
global with sharing class AQP_InvioPreventivoStampaMassivaWS {
    global class InvioPreventivoRequest {
        public String CaseNumber { get; set; }
        public String Numero_Preventivo { get; set; }
        public Date Data_Stampa { get; set; }
    }

    global class InvioPreventivoResponse {
        public String ESITO { get; set; }
        public String CODESITO { get; set; }
        public String MESSAGGIO { get; set; }
    }

    @HttpPost
    global static InvioPreventivoResponse post() {
        RestRequest RestCtxRequest = RestContext.request;
        InvioPreventivoRequest request = (InvioPreventivoRequest) JSON.deserialize(RestCtxRequest.requestBody.toString(), InvioPreventivoRequest.class);

        InvioPreventivoResponse resp = new InvioPreventivoResponse();
        System.debug('Request: ' + request);
        try {
            List<Case> caseList = [SELECT Id, AQP_Numero_Preventivo__c, AQP_Data_Invio_Preventivo__c, AQP_Data_Scadenza_Preventivo__c FROM Case WHERE AQP_TICKET_ID__c = :request.CaseNumber];
            if (!caseList.isEmpty()) {
                Date dataInvioPreventivo = request.Data_Stampa;
                caseList[0].AQP_Numero_Preventivo__c = request.Numero_Preventivo;
                caseList[0].AQP_Data_Invio_Preventivo__c = request.Data_Stampa;
                caseList[0].AQP_Check_Scadenza_Preventivo__c = true;

                AQP_Scadenza_Preventivo__mdt configBatch = AQP_Scadenza_Preventivo__mdt.getInstance('ScadenzaPreventivo');
                if (configBatch != null && configBatch.Giorni_Scadenza_Preventivo__c != null) {
                    caseList[0].AQP_Data_Scadenza_Preventivo__c = dataInvioPreventivo.addDays(Integer.valueOf(configBatch.Giorni_Scadenza_Preventivo__c));
                }
                update caseList;
                //RICHIAMO INTEGRATION PROCEDURE PER RIATTIVARE MOTORE
                Map<String, Object> ipOptions = new Map<String, Object>();
                /*Map<String, Object> ipInput = new Map<String, Object>();
                ipInput.put('caseId', caseList[0].Id);
                ipInput.put('ritorno', 'OK');*/
                chiusuraCausaleAttesa(caseList[0].Id);
                //Map<String, Object> ipOutput = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService('AQP_Motore_Ritorno_Integrazione', ipInput, ipOptions);
                Map<String, Object> ipOutput = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(AQP_Constants.AQP_RIATTIVA_MOTORE_IP, new Map<String, Object>{ 'caseId' => caseList[0].Id, 'ritorno' => 'OK', 'nomeIntegrazione' => 'DataInvioPreventivo' }, new Map<String, Object>());
                resp.ESITO = 'OK';
                resp.CODESITO = '200';
                resp.MESSAGGIO = 'Dati stampa preventivo salvati correttamente';
                AQP_ErrorLogUtility.createErrorLog('AQP_InvioPreventivoStampaMassivaWS', 'post', JSON.serialize(request),'Invio Preventivo Stampa Massiva', '0', 'AQP_Log_RT',JSON.serialize(resp));
            } else {
                resp.ESITO = 'KO';
                resp.MESSAGGIO = 'Ticket non presente a sistema.';
                AQP_ErrorLogUtility.createErrorLog('AQP_InvioPreventivoStampaMassivaWS', 'post', JSON.serialize(request),'case non trovato', '0', 'AQP_Log_RT',JSON.serialize(resp));
            }
        } catch (Exception e) {
            resp.Esito = 'KO';
            resp.MESSAGGIO = 'Errore durante l\'elaborazione della richiesta: ' + e.getMessage();
            AQP_ErrorLogUtility.createErrorLog('AQP_InvioPreventivoStampaMassivaWS', 'post', JSON.serialize(request),'Invio Preventivo Stampa Massiva', '0', 'AQP_Log_RT',JSON.serialize(resp));
        }
        return resp;
    }
    public static void chiusuraCausaleAttesa(Id caseId) {
        List<AQP_Causale_d_attesa__c> causAttList = [SELECT Id, AQP_Causale__c, AQP_Data_Chiusura__c, AQP_Case__c, CreatedDate, AQP_Stato_Causale__c FROM AQP_Causale_d_attesa__c WHERE AQP_Case__c = :caseId AND AQP_Causale__c = 'Attesa Stampa Preventivo' AND AQP_Stato_Causale__c = :AQP_Constants.CAUSALE_ATTESA_STATO_APERTA ORDER BY CreatedDate DESC LIMIT 1];
        if (!causAttList.isEmpty()) {
            causAttList[0].AQP_Data_Chiusura__c = Datetime.now();
            causAttList[0].AQP_chiusura_automatica__c = true;
            causAttList[0].AQP_Stato_Causale__c = AQP_Constants.CAUSALE_ATTESA_STATO_CHIUSA;
            try {
                update causAttList[0];
            } catch (Exception e) {
                AQP_ErrorLogUtility.createErrorLog('AQP_InvioPreventivoStampaMassivaWS', 'chiusuraCausaleAttesa', 'caseId: ' + caseId, e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            }
        }
    }
}