public class AQP_CheckOdVRFISUBatch implements Schedulable, Database.Batchable<sObject>, Database.AllowsCallouts {
    // public List<Case> caseSendToSAP {get;set;}

    public Database.QueryLocator start(Database.BatchableContext BC) {
        String query = 'SELECT id, AQP_TICKET_ID__c, Status, AQP_Causale_Attesa__c, AQP_Processo__c FROM Case WHERE Status = \'In Attesa\' AND AQP_Processo__c = \'Singolarizzazione\' AND AQP_check_ODV_RF_ISU_completed__c = false AND (AQP_Last_check_ODV_RF_ISU__c = null OR AQP_Last_check_ODV_RF_ISU__c = YESTERDAY)';
        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext BC, List<Case> scope) {
        RequestWrapper reqBody = new RequestWrapper();
        ResponseWrapper resp = new ResponseWrapper();
        resp.T_RISULTATI = new List<Risultati>();
        List<String> idCases = new List<String>();
        for (Case c : scope) {
            idCases.add(c.Id);
        }
        Case caseToSend = new Case();
        // caseSendToSAP = scope;
        // caseSendToSAP.remove(0);
        List<AQP_Appuntamento__c> taskGeoCall = [
            SELECT id, CreatedDate, AQP_Configurazione_Esito_GeoCall__r.AQP_Fase_Successiva_Positivo__c, AQP_Configurazione_Esito_GeoCall__r.AQP_Fase_Successiva_Negativo__c, AQP_Configurazione_Esito_GeoCall__r.AQP_Operazione_Successiva_Positivo__c, AQP_Configurazione_Esito_GeoCall__r.AQP_Operazione_Successiva_Negativo__c, AQP_Case__c
            FROM AQP_Appuntamento__c
            WHERE AQP_Case__c = :idCases AND AQP_Configurazione_Esito_GeoCall__r.AQP_Processo__c = 'Singolarizzazione'
        ];
        if (taskGeoCall.size() > 0) {
            Map<String, String> mapTaskEsito = new Map<String, String>();
            for (AQP_Appuntamento__c t : taskGeoCall) {
                mapTaskEsito.put(t.AQP_Case__c, t.Id);
            }

            for (Case c : scope) {
                if (mapTaskEsito.containsKey(c.Id)) {
                    caseToSend = c;
                }
            }

            List<AQP_Causale_d_attesa__c> causaAttesaList = [
                SELECT id, AQP_Case__c
                FROM AQP_Causale_d_attesa__c
                WHERE AQP_Case__c = :caseToSend.id AND AQP_Causale__c = 'Attesa Esito Sopralluogo' AND AQP_Responsabilit__c = 'AQP' AND AQP_Data_Chiusura__c = NULL
            ];

            AQP_Appuntamento__c mostRecentTask = new AQP_Appuntamento__c();
            if (taskGeoCall.size() > 1) {
                Datetime appoDate;
                for (AQP_Appuntamento__c t : taskGeoCall) {
                    if (appoDate == null || appoDate <= t.CreatedDate) {
                        appoDate = t.CreatedDate;
                        mostRecentTask = t;
                    }
                }
            } else {
                mostRecentTask = taskGeoCall.get(0);
            }

            Map<String, Object> ipInput = new Map<String, Object>();
            Map<String, Object> ipOptions = new Map<String, Object>();
            Map<String, Object> ipOutput = new Map<String, Object>();
            ipInput.put('caseId', caseToSend.Id);

            reqBody.TICKET_ACS = caseToSend.AQP_TICKET_ID__c;
            //reqBody.I_STATO_ACS = '1';
            reqBody.I_STATO_ACS = 'X';
            String reqBodyString = JSON.serialize(reqBody);
            Http h = new Http();
            HttpRequest req = new HttpRequest();
            AQP_Integrazioni__c integrazione = AQP_Integrazioni__c.getValues('AQP_SINGOLARIZZAZIONI');
            String endopoint = integrazione.AQP_Path__c;
            req.setEndpoint(endopoint);
            req.setHeader('Content-Type', 'application/json');
            req.setMethod(integrazione.AQP_Method__c);
            req.setHeader('client_id', integrazione.AQP_Client_Id__c);
            req.setHeader('client_secret', integrazione.AQP_Client_Secret__c);
            req.setBody(reqBodyString);
            HttpResponse res = h.send(req);
            System.debug('Response => '+res.getBody());
            if (res.getStatusCode() == 201) {
                resp = (ResponseWrapper) JSON.deserialize(res.getBody(), ResponseWrapper.class);
                // resp.ESITO = 'KO';
                if (resp.ESITO == 'OK') {
                    /*caseToSend.Status = AQP_Constants.CASE_STATO_CHIUSO;
                    caseToSend.AQP_Fase__c = '0';
                    caseToSend.AQP_OrdineOperazione__c = '0';*/
                    caseToSend.Esito__c = 'Positivo';
                    caseToSend.AQP_Last_check_ODV_RF_ISU__c = System.today();
                    caseToSend.AQP_check_ODV_RF_ISU_completed__c = true;
                    caseToSend.AQP_Causale_Attesa__c=null;
                    update caseToSend;
                    Map<String, Object> newOut = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService('AQP_Riattiva_Motore', new Map<String, Object>{ 'caseId' => caseToSend.Id, 'ritorno' => resp.ESITO, 'nomeIntegrazione' => 'esito appuntamento WF SAP OdV e RF ISU' }, new Map<String, Object>());
                } else {
                    caseToSend.AQP_Causale_Attesa__c = 'WF SAP OdV e RF ISU - KO';
                    caseToSend.Status = 'In Lavorazione';
                    caseToSend.AQP_Last_check_ODV_RF_ISU__c = System.today();
                    caseToSend.AQP_check_ODV_RF_ISU_completed__c = false;
                    update caseToSend;
                    Map<String, Object> newOut = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService('AQP_Riattiva_Motore', new Map<String, Object>{ 'caseId' => caseToSend.Id, 'ritorno' => resp.ESITO, 'nomeIntegrazione' => 'esito appuntamento WF SAP OdV e RF ISU' }, new Map<String, Object>());
                }
            }
        }
    }

    public void finish(Database.BatchableContext BC) {
        List<Case> caseLitToWork = [SELECT id, AQP_TICKET_ID__c, Status, AQP_Causale_Attesa__c, AQP_Processo__c FROM Case WHERE Status = 'In Attesa' AND AQP_Processo__c = 'Singolarizzazione' AND AQP_check_ODV_RF_ISU_completed__c = FALSE AND (AQP_Last_check_ODV_RF_ISU__c = NULL OR AQP_Last_check_ODV_RF_ISU__c = YESTERDAY)];
        List<String> idCases = new List<String>();
        for (Case c : caseLitToWork) {
            idCases.add(c.Id);
        }
        List<AQP_Appuntamento__c> taskGeoCall = [
            SELECT id, CreatedDate, AQP_Configurazione_Esito_GeoCall__r.AQP_Fase_Successiva_Positivo__c, AQP_Configurazione_Esito_GeoCall__r.AQP_Fase_Successiva_Negativo__c, AQP_Configurazione_Esito_GeoCall__r.AQP_Operazione_Successiva_Positivo__c, AQP_Configurazione_Esito_GeoCall__r.AQP_Operazione_Successiva_Negativo__c, AQP_Case__c
            FROM AQP_Appuntamento__c
            WHERE AQP_Case__c = :idCases AND AQP_Configurazione_Esito_GeoCall__r.AQP_Processo__c = 'Singolarizzazione'
        ];
        if (caseLitToWork.size() > 0) {
            if (taskGeoCall.size() > 0) {
                //Database.executeBatch(new AQP_CheckOdVRFISUBatch(), 1);
            }
        }
    }

    public void execute(SchedulableContext scon) {
        Database.executeBatch(new AQP_CheckOdVRFISUBatch(), 1);
    }

    public class RequestWrapper {
        public String TICKET_ACS { get; set; }
        public String I_STATO_ACS { get; set; }
    }

    public class ResponseWrapper {
        public String ESITO { get; set; }
        public List<Risultati> T_RISULTATI { get; set; }
    }

    public class Risultati {
        public String ID_TICKET_ACS;
        public String ID_APPUNTAMENTO;
        public String DATA_TICKET_ACS;
        public String DATA_CREAZIONE;
        public String DATA_MODIFICA;
        public String CODICE_BP;
        public String VKONT;
        public String VERTRAG;
        public String STREET;
        public String HOUSE_NUM1;
        public String CITY2;
        public String ANLAGE;
        public String VBELN;
        public String VBELN_F;
        public String CAUSALE_ESITO;
        public String OPERATORE;
        public String MESSAGGIO;
        public String ERRORE;
        public String STATO_ACS;
    }
}