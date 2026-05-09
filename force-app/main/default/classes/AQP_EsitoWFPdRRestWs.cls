@RestResource(urlMapping='/EsitoWFPdr')
global with sharing class AQP_EsitoWFPdRRestWs {
    global class EsitoWFPdrRequest {
        //Obbligatori
        public String CaseNumber;
        public String IdCallout;
        public String ESITO;
        //Facoltativi
        public String GruppoSAP;
        public String CODESITO;
        public String MESSAGGIO;
        public String BP;
        public String CA;
        public String NUMEROPDR;
        public String DOCINTERESSI;
        public String BLOCCOCA;
        public String CHECKSTAMPA;
        public String CHECKPEC;
        public String DATAPEC;
        public String ORAPEC;
    }
    global class EsitoWFPdrResponse {
        public String ESITO;
        public String CODESITO;
        public String MESSAGGIO;
    }
    @HttpPost
    global static EsitoWFPdrResponse post() {
        RestRequest RestCtxRequest = RestContext.request;
        EsitoWFPdrRequest request = (EsitoWFPdrRequest) JSON.deserialize(RestCtxRequest.requestBody.toString(), EsitoWFPdrRequest.class);
        EsitoWFPdrResponse resp = new EsitoWFPdrResponse();
        try {
            if (request != null) {
                List<String> missing = new List<String>();
                if (String.isBlank(request.CaseNumber)) missing.add('CaseNumber');
                if (String.isBlank(request.IdCallout)) missing.add('IdCallout');
                if (String.isBlank(request.ESITO)) missing.add('ESITO');
                if (!missing.isEmpty()) {
                    resp.ESITO = 'KO';
                    resp.CODESITO = '400';
                    resp.MESSAGGIO = 'Campi mancanti: ' + String.join(missing, ', ');
                    AQP_ErrorLogUtility.createErrorLog('AQP_EsitoWFPdRRestWs', 'post', JSON.serialize(request), ' KO - Campi mancanti: ' + String.join(missing, ', '), null, 'AQP_Log_RT');
                    return resp;
                }
                List<Case> caseList = [SELECT Id,AQP_BillingAccount__r.AQP_Conto_Contrattuale__c FROM Case WHERE AQP_TICKET_ID__c=:request.CaseNumber LIMIT 1];
                if(!caseList.isEmpty()){
                    caseList[0].AQP_Messaggio_WF_SAP__c = request.MESSAGGIO;
                    if(String.isNotEmpty(request.NUMEROPDR)){
                        caseList[0].AQP_Numero_Piano_Rata_Testo__c = request.NUMEROPDR;
                    }else{
                        caseList[0].AQP_Numero_Piano_Rata_Testo__c = null;
                    }
                    if(String.isNotEmpty(request.DOCINTERESSI)){
                        caseList[0].AQP_Doc_Interessi__c = request.DOCINTERESSI;
                    }else{
                        caseList[0].AQP_Doc_Interessi__c = null;
                    }
                    if(String.isNotEmpty(request.CHECKSTAMPA)){
                        caseList[0].AQP_Check_Stampa__c = request.CHECKSTAMPA;
                    }else{
                        caseList[0].AQP_Check_Stampa__c = null;
                    }
                    if(String.isNotEmpty(request.CHECKPEC)){
                        caseList[0].AQP_Check_PEC__c = request.CHECKPEC;
                    }else{
                        caseList[0].AQP_Check_PEC__c = null;
                    }
                    if(String.isNotEmpty(request.BLOCCOCA)){
                        if(request.BLOCCOCA.equalsIgnoreCase('OK') && String.isNotEmpty(caseList[0].AQP_BillingAccount__r.AQP_Conto_Contrattuale__c)){
                            caseList[0].AQP_Blocco_CA__c ='Blocco inserito sul CA: '+caseList[0].AQP_BillingAccount__r.AQP_Conto_Contrattuale__c;
                        }else if(request.BLOCCOCA.equalsIgnoreCase('KO') && String.isNotEmpty(caseList[0].AQP_BillingAccount__r.AQP_Conto_Contrattuale__c)){
                            caseList[0].AQP_Blocco_CA__c ='Blocco non inserito sul CA: '+caseList[0].AQP_BillingAccount__r.AQP_Conto_Contrattuale__c;
                        }else{
                            caseList[0].AQP_Blocco_CA__c = request.BLOCCOCA;
                        }
                    }else{
                        caseList[0].AQP_Blocco_CA__c = null;
                    }
                    if(request.ESITO.equalsIgnoreCase('KO')){
                        caseList[0].AQP_Errore_Motore__c ='Controllare la sezione: “Esito WF Pdr”';
                    }
                    update caseList[0];
                    resp.ESITO = 'OK';
                    resp.CODESITO = '200';
                    resp.MESSAGGIO = 'Chiamata EsitoWFPdr effettuata correttamente';
                    riattivaMotoreEsitoWFPdR(caseList[0].Id,request.ESITO, AQP_Constants.ESITO_WFPdR_ATTESA);
                    createTaskEsitoWF(request, resp, caseList[0].Id);
                    chiusuraCausaleAttesa(caseList[0].Id);
                    AQP_ErrorLogUtility.createErrorLog('AQP_EsitoWFPdRRestWs', 'post', JSON.serialize(request), JSON.serialize(resp), null, 'AQP_Log_RT');
                }else{
                    resp.ESITO = 'KO';
                    resp.CODESITO = '404';
                    resp.MESSAGGIO = 'Errore: Case non trovato in IDRO';
                    AQP_ErrorLogUtility.createErrorLog('AQP_EsitoWFPdRRestWs', 'post', JSON.serialize(request), 'KO: Case non trovato in IDRO', null, 'AQP_Log_RT');
                }
            } else {
                resp.ESITO = 'KO';
                resp.CODESITO = '400';
                resp.MESSAGGIO = 'Errore: Request null';
                AQP_ErrorLogUtility.createErrorLog('AQP_EsitoWFPdRRestWs', 'post', JSON.serialize(request), 'Errore: Request null', null, 'AQP_Log_RT');
                return resp;
            }
        } catch (Exception ex) {
            resp.ESITO = 'KO';
            resp.CODESITO = '500';
            resp.MESSAGGIO = 'KO: ' + ex.getMessage();
            AQP_ErrorLogUtility.createErrorLog('AQP_EsitoWFPdRRestWs', 'post', JSON.serialize(request), ex.getMessage(), String.valueOf(ex.getLineNumber()), 'AQP_Log_RT');
        }
        return resp;
    }
    @future(callout=true)
    public static void riattivaMotoreEsitoWFPdR(String caseId, String esito, String nomeInt) {
        Map<String, Object> ipOutput = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(AQP_Constants.AQP_RIATTIVA_MOTORE_IP, new Map<String, Object>{ 'caseId' => caseId, 'ritorno' => esito, 'nomeIntegrazione' => nomeInt }, new Map<String, Object>());
        if (ipOutput.containsKey('false') && ipOutput.get('false') == true) {
            system.debug('ERROR IN AQP_EsitoWFPdRRestWs - AQP_Riattiva_Motore:' + ipOutput.get('result'));
            AQP_ErrorLogUtility.createErrorLogForCase('AQP_EsitoWFPdRRestWs', 'riattivaMotoreEsitoWF', 'Case id: '+ caseId + ' *** Esito: '+esito+' *** nomeInt: '+nomeInt, JSON.serialize(ipOutput), null, caseId, 'AQP_Log_RT');
        }
    }
    public static void createTaskEsitoWF(EsitoWFPdrRequest request, EsitoWFPdrResponse response, String caseId) {
        Task_WFSAP__c tskEsito = new Task_WFSAP__c();
        tskEsito.AQP_Nome_WFSAP__c = 'Esito PdR WfSap';
        tskEsito.AQP_Request__c = JSON.serialize(request);
        tskEsito.AQP_Response__c = JSON.serialize(response);
        tskEsito.AQP_idCallout__c = request.IdCallout;
        tskEsito.AQP_Case__c = caseId;
        tskEsito.AQP_Esito__c = response.ESITO;
        insert tskEsito;
    }
    public static void chiusuraCausaleAttesa(Id caseId) {
        List<AQP_Causale_d_attesa__c> causAttList = [SELECT Id, AQP_Causale__c, AQP_Stato_Causale__c, AQP_Data_Chiusura__c, AQP_Case__c, CreatedDate FROM AQP_Causale_d_attesa__c WHERE AQP_Case__c = :caseId AND AQP_Stato_Causale__c = :AQP_Constants.CAUSALE_ATTESA_STATO_APERTA AND AQP_Causale__c LIKE '%WF SAP%' ORDER BY CreatedDate DESC];
        if (!causAttList.isEmpty()) {
            for (AQP_Causale_d_attesa__c c : causAttList) {
                c.AQP_Data_Chiusura__c = Datetime.now();
                c.AQP_Stato_Causale__c = AQP_Constants.CAUSALE_ATTESA_STATO_CHIUSA;
            }
            try {
                update causAttList;
            } catch (Exception e) {
                AQP_ErrorLogUtility.createErrorLog('AQP_EsitoWFPdRRestWs', 'chiusuraCausaleAttesa', 'caseId: ' + caseId, e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            }
        }
    }
}