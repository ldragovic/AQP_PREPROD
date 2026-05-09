@RestResource(urlMapping='/GetEsitoAQPTECH')
global with sharing class AQP_GetEsitoAQPTECHRestWs {
   
global class GetEsitoRequest {
        public String CaseNumber { get; set; }
        public String Esito { get; set; }
        public String IdCallout { get; set; }
        public String LetturaRilevata { get; set; }
        public Date  DataEsecuzioneAttivita { get; set; }
        public String MatricolaContatore { get; set; }
        public String Impianto { get; set; }
        public String Messaggio { get; set; }
        public String CodiceCausale { get; set; }
        public String CodiceSottoCausale { get; set; }
        public String DataSecondoTentativo { get; set; }
        public String CodiceCausaleSecTent { get; set; }
        public String CodiceSottoCausaleSecTent { get; set; }
    }

    global class GetEsitoResponse {
        public String ESITO { get; set; }
        public String CODESITO { get; set; }
        public String MESSAGGIO { get; set; }
    }


    @HttpPost
    global static GetEsitoResponse post() {
        RestRequest RestCtxRequest = RestContext.request;
        GetEsitoRequest  request = (GetEsitoRequest) JSON.deserialize(RestCtxRequest.requestBody.toString(), GetEsitoRequest.class);
        RestContext.response.addHeader('Content-Type', 'application/json');
        GetEsitoResponse resp = new GetEsitoResponse();
        String esitoEngRet ='Default';
        try {
            List<Case> caseList = [
                SELECT Id, AQP_Lettura_Rilevata__c, AQP_Data_Lettura_Rilevata__c, AQP_TICKET_ID__c, CaseNumber,	AQP_MessaggioTech__c,AQP_MatricolaTech__c,AQP_Sotto_causale_AQPTech__c,AQP_Causale_AQPTech__c,AQP_AccolloDebitoria__c
                FROM Case
                WHERE AQP_TICKET_ID__c = :request.CaseNumber LIMIT 1
            ];
            if(!caseList.isEmpty()){
                Case c = caseList[0];
                if(String.isNotEmpty(request.LetturaRilevata)){
                    c.AQP_Lettura_Rilevata__c = request.LetturaRilevata;
                }
                if(String.isNotEmpty(request.Messaggio)){
                    c.AQP_MessaggioTech__c = request.Messaggio;
                }
                if(String.isNotEmpty(request.MatricolaContatore)){
                    c.AQP_MatricolaTech__c = request.MatricolaContatore;
                }
                if(request.DataEsecuzioneAttivita!=null){
                    c.AQP_Data_Lettura_Rilevata__c = request.DataEsecuzioneAttivita;
                }
                if(String.isNotEmpty(request.CodiceCausale)){
                    c.AQP_Causale_AQPTech__c = request.CodiceCausale;
                }
                if(String.isNotEmpty(request.CodiceSottoCausale)){
                    c.AQP_Sotto_causale_AQPTech__c = request.CodiceSottoCausale;
                }
                if(String.isNotEmpty(request.CodiceCausaleSecTent)){
                    c.AQP_Causale_AQPTech_sectent__c = request.CodiceCausaleSecTent;
                }
                if(String.isNotEmpty(request.CodiceSottoCausaleSecTent)){
                    c.AQP_Sotto_causale_AQPTech_sectent__c = request.CodiceSottoCausaleSecTent;
                }
                if(String.isNotEmpty(request.DataSecondoTentativo)){
                    c.AQP_Data_Secondo_Tentativo_AQPTech__c = Date.valueOf(request.DataSecondoTentativo);
                }
                update c;
                if (request.ESITO == 'OK') {
                    if (c.AQP_AccolloDebitoria__c != null &&(c.AQP_AccolloDebitoria__c == 'Totale' || c.AQP_AccolloDebitoria__c == 'Parziale')) {
                        esitoEngRet='EsitoOKCreaCase';
                    }else{
                        esitoEngRet='EsitoOK';
                    }
                }else if(request.ESITO == 'KO'){
                    esitoEngRet='EsitoKO';
                }else{
                    esitoEngRet='KO';
                }
                resp.ESITO = 'OK';
                resp.CODESITO = '200';
                resp.MESSAGGIO = 'Operazione effettuata correttamente.';
                riattivaMotoreEsitoAQPTech(c.Id,esitoEngRet);
                AQP_ErrorLogUtility.createErrorLogForCase('AQP_GetEsitoAQPTECHRestWs', 'post',JSON.serialize(request), JSON.serialize(resp), null, c.Id, 'AQP_Log_RT');
            }else{
                resp.ESITO = 'KO';
                resp.CODESITO = '404';
                resp.MESSAGGIO = 'Errore: non è stato trovato alcun case con numero ticket: '+request.CaseNumber;
                System.debug('Errore: non è stato trovato alcun case con numero ticket:'+request.CaseNumber);
                AQP_ErrorLogUtility.createErrorLog('AQP_GetEsitoAQPTECHRestWs', 'post', JSON.serialize(request), 'Errore: non è stato trovato alcun case con numero ticket: '+request.CaseNumber, null, 'AQP_Log_RT');
            }
        } catch (Exception e) {
            resp.ESITO = 'KO';
            resp.CODESITO = '500';
            resp.MESSAGGIO = 'KO: ' + e.getMessage();
            AQP_ErrorLogUtility.createErrorLog('AQP_GetEsitoAQPTECHRestWs', 'post', JSON.serialize(request), e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
        }
        return resp;
    }
    
      @future(callout=true)
    public static void riattivaMotoreEsitoAQPTech(String caseId,String esito) {
        Map<String, Object> ipOutput = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(AQP_Constants.AQP_RIATTIVA_MOTORE_IP, new Map<String, Object>{ 'caseId' => caseId, 'ritorno' => esito, 'nomeIntegrazione' => AQP_Constants.ESITO_AQP_TECH }, new Map<String, Object>());
          if (ipOutput.containsKey('false') && ipOutput.get('false') == true) {
              system.debug('ERROR IN AQP_GetEsitoAQPTECHRestWs - AQP_Riattiva_Motore:' + ipOutput.get('result'));
              AQP_ErrorLogUtility.createErrorLogForCase('AQP_GetEsitoAQPTECHRestWs', 'riattivaMotoreEsitoWF', 'Case id: '+ caseId +' *** nomeInt: '+AQP_Constants.ESITO_AQP_TECH, JSON.serialize(ipOutput), null, caseId, 'AQP_Log_RT');
          }
    }
}