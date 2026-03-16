public without sharing class AQP_VolturaUtility {
    public static string callDomiciliazione(Case c) {
        AQP_sendCaseToAQPTech.responseDomiciliazioneWrapper response = AQP_sendCaseToAQPTech.createRequestChiusuraDomiciliazione(c.Id);
        return response.Esito;
    }

    public static responseGetContrattoByImpianto callContrattoAttivo(Case c) {
        requestGetContrattoByImpianto request = new requestGetContrattoByImpianto();
        request.Codice_Impianto = c.AQP_Service_Point__r.Name;
        HttpRequest req = new HttpRequest();
        //req.setEndpoint('https://4a69aa80-f16e-4ba7-929e-e62c76587d05.mock.pstmn.io');
        //req.setMethod('POST');
        //req.setHeader('x-mock-response-name', 'getContrattoByImpianto');
        //req.setHeader('Content-Type', 'application/json');
        //Header Scelta Mock

        Map<String, String> reqParams = new Map<String, String>();
        reqParams.put('Codice_Impianto', c.AQP_Service_Point__r.Name);
        AQP_Integrazioni__c settings = AQP_Integrazioni__c.getInstance('AQP_SAP_GetContattoByImpianto');
        String endpoint = 'callout:AQPTech_SAP' + settings.AQP_Path__c + AQP_SAPUtility.buildQueryString(reqParams);
        req.setEndpoint(endpoint);
        req.setMethod(settings.AQP_Method__c);
        req.setHeader('client_id', settings.AQP_Client_Id__c);
        req.setHeader('client_secret', settings.AQP_Client_Secret__c);

        HttpResponse response = new Http().send(req);
        responseGetContrattoByImpianto res = (responseGetContrattoByImpianto) JSON.deserialize(response.getBody(), responseGetContrattoByImpianto.class);
        if (res.ESITO == 'OK') {
            Contract ctr = new Contract();
            ctr.Name = res.Numero_Contratto;
            ctr.AQP_Numero_Contratto__c = res.Numero_Contratto; 
            ctr.AccountId = c.AQP_BillingAccount__c;
            ctr.Status = 'Draft';
            ctr.StartDate = System.today();
            //insert ctr;
            res.ctr = ctr;
            return res;
        } else {
            //STAMPA LOG
            AQP_ErrorLogUtility.createErrorLog('AQP_VolturaUtility', 'GetContrattoByImpianto', endpoint, JSON.serialize(res), '', 'AQP_Log_RT');
            return null;
        }
    }

    public static string createTicketRecuperoCrediti(Case c) {
        try {
            Case caseRecCred = new Case();
            caseRecCred.AQP_Macrocategoria__c = 'Recupero Crediti';
            caseRecCred.AQP_Categoria__c = 'Compensazione';
            caseRecCred.AQP_Sottocategoria__c = 'Crediti/Debiti';
            caseRecCred.ParentId = c.Id;
            caseRecCred.AQP_DataAccolloDebitoria__c = c.AQP_DataAccolloDebitoria__c;
            caseRecCred.AccountId = c.AccountId;
            caseRecCred.AQP_BillingAccount__c = c.AQP_BillingAccount__c;
            caseRecCred.AQP_Service_Point__c = c.AQP_Service_Point__c;
            caseRecCred.AQP_Abitato__c = c.AQP_Abitato__c;
            caseRecCred.AQP_Skip_Engine__c = true;
            insert caseRecCred;

            caseRecCred.OwnerId = [SELECT Id, DeveloperName FROM Group WHERE type = 'Queue' AND DeveloperName = 'Compartimento_BackOffice' LIMIT 1].Id;
            caseRecCred.AQP_Skill_Territory__c = 'Compartimento';
            update caseRecCred;

            return caseRecCred.Id;
        } catch (Exception e) {
            return null;
        }
    }

    /**
     * [START MOD FI 07/11/2023-16:36]  @Author:f.irrissuto@almaviva.it @Descrition: Modifica dopo gli sviluppi del processo di Innovazione
     *
     * @param c
     *
     * @return
     *  0 -> case non coinvolto nella riattivazione
     *  1 - > case coinvolto nella riattivazione
     * -1 -> errore
     **/
    public static Integer checkInnovazione(Case c) {
        try {
            System.debug('***checkInnovazione');
            if (c.ParentId != null && c.Parent.RecordTypeId == AQP_Constants.INNOVAZIONE_CON_VOLTURA_RECORDTYPEID) {
                chiusuraCausaleAttesa(c.ParentId, c.AQP_Nuovo_Contratto__c);
                if (AQP_Constants.CASE_ESITO_POSITIVO.equalsIgnoreCase(c.Esito__c)) {
                    riattivaMotoreVoltura(c.ParentId, 'OK');
                    return 1;
                } else if (AQP_Constants.CASE_ESITO_NEGATIVO.equalsIgnoreCase(c.Esito__c)) {
                    riattivaMotoreVoltura(c.ParentId, 'KO');
                    return 1;
                } else {
                    return -1;
                }
            } else {
                return 0;
            }
        } catch (Exception e) {
            return -1;
        }
    }

    public static void chiusuraCausaleAttesa(Id caseId, string contractId) {
        Case c = [SELECT OwnerId FROM Case WHERE id = :caseId];
        c.Id = caseId;
        c.AQP_OwnerTemp__c = c.OwnerId;
        c.OwnerId = UserInfo.getUserId();
        c.AQP_SkipTrigger__c = true;
        c.AQP_Contract__c = contractId;
        update c;
        List<AQP_Causale_d_attesa__c> causAttList = [SELECT Id, AQP_Causale__c, AQP_Data_Chiusura__c, AQP_Case__c, CreatedDate, AQP_Stato_Causale__c FROM AQP_Causale_d_attesa__c WHERE AQP_Case__c = :caseId AND AQP_Causale__c = 'Attesa Voltura' AND AQP_Stato_Causale__c = :AQP_Constants.CAUSALE_ATTESA_STATO_APERTA ORDER BY CreatedDate DESC LIMIT 1];
        if (!causAttList.isEmpty()) {
            causAttList[0].AQP_Data_Chiusura__c = Datetime.now();
            causAttList[0].AQP_chiusura_automatica__c = true;
            causAttList[0].AQP_Stato_Causale__c = AQP_Constants.CAUSALE_ATTESA_STATO_CHIUSA;
            try {
                update causAttList[0];
            } catch (Exception e) {
                AQP_ErrorLogUtility.createErrorLog('AQP_VolturaUtility', 'chiusuraCausaleAttesa', 'caseId: ' + caseId, e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            }
        }
    }

    public static void riattivaMotoreVoltura(String caseId, String ritornoIp) {
        Map<String, Object> ipOutput = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(AQP_Constants.AQP_RIATTIVA_MOTORE_IP, new Map<String, Object>{ 'caseId' => caseId, 'ritorno' => ritornoIp, 'nomeIntegrazione' => AQP_Constants.ATTIVAZIONE_DA_VOLTURA }, new Map<String, Object>());
    }
    /** [END MOD FI]  @Author:f.irrissuto@almaviva.it @Description: Modifica dopo gli sviluppi del processo di Innovazione **/

    public class requestGetContrattoByImpianto {
        public string Codice_Impianto { get; set; }
    }

    public class responseGetContrattoByImpianto {
        public string ESITO { get; set; }
        public string ESITO_MESSAGE { get; set; }
        public string Numero_Contratto { get; set; }
        public string Codice_CA { get; set; }
        public string Codice_BP { get; set; }
        public Contract ctr { get; set; }

    }
}