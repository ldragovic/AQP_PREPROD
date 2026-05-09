@RestResource(urlMapping='/OPCreate_SCM') //LDRAGO 20241125
global with sharing class AQP_opCreate_SCM {
    @HttpPost
    global static OPCreate_SCMResponse post() {
        RestRequest request = RestContext.request;
        OPCreate_SCMResponse response = new OPCreate_SCMResponse();
        OPCreate_SCMRequest op = new OPCreate_SCMRequest();
        op = (OPCreate_SCMRequest) JSON.deserialize(request.requestBody.toString(), OPCreate_SCMRequest.class);

        if (String.isBlank(op.cod_tassonomia)) {
            response.status = 'KO';
            response.error = new OPCreate_SCM_Error();
            response.error.code = '400';
            response.error.message = 'Il parametro cod_tassonomia è obbligatorio.';
            response.error.details = 'Verifica che il parametro cod_tassonomia sia valorizzato.';
            return response;
        }

        if (String.isBlank(op.cod_BP)) {
            response.status = 'KO';
            response.error = new OPCreate_SCM_Error();
            response.error.code = '400';
            response.error.message = 'Il parametro cod_BP è obbligatorio.';
            response.error.details = 'Verifica che il parametro cod_BP sia valorizzato.';
            return response;
        }

        if (String.isBlank(op.cod_contratto)) {
            response.status = 'KO';
            response.error = new OPCreate_SCM_Error();
            response.error.code = '400';
            response.error.message = 'Il parametro cod_contratto è obbligatorio.';
            response.error.details = 'Verifica che il parametro cod_contratto sia valorizzato.';
            return response;
        }

        try {
            List<AQP_Tassonomia__c> tassonomia = [SELECT id, AQP_Generazione_Automatica_PDF__c, AQP_PDF_Automatico__c FROM AQP_Tassonomia__c WHERE AQP_Codice__c = :op.cod_tassonomia AND Processo__c = 'SCM' LIMIT 1];
            if (tassonomia.size() == 0) {
                response.status = 'KO';
                response.error = new OPCreate_SCM_Error();
                response.error.code = '400';
                response.error.message = 'Il parametro cod_tassonomia è errato.';
                response.error.details = 'Il parametro cod_tassonomia non ha trovato nessuna Tassonomia corrispondente.';
                return response;
            }
            List<Account> acc = [SELECT id FROM Account WHERE AQP_Business_Partner__c = :op.cod_BP LIMIT 1];
            if (acc.size() == 0) {
                response.status = 'KO';
                response.error = new OPCreate_SCM_Error();
                response.error.code = '400';
                response.error.message = 'Il parametro cod_BP è errato.';
                response.error.details = 'Il parametro cod_BP non ha trovato nessun BP corrispondente.';
                return response;
            }
            List<Contract> ctr = [SELECT id, AccountId, AQP_CustomerAccount__c FROM Contract WHERE AQP_Numero_Contratto__c = :op.cod_contratto LIMIT 1];
            if (ctr.size() == 0) {
                response.status = 'KO';
                response.error = new OPCreate_SCM_Error();
                response.error.code = '400';
                response.error.message = 'Il parametro cod_contratto è errato.';
                response.error.details = 'Il parametro cod_contratto non ha trovato nessun Contratto corrispondente.';
                return response;
            }

            if (ctr[0].AQP_CustomerAccount__c != acc[0].Id) {
                response.status = 'KO';
                response.error = new OPCreate_SCM_Error();
                response.error.code = '400';
                response.error.message = 'Il contratto non è coerente con il BP.';
                response.error.details = 'Il contratto non è coerente con il BP.';
                return response;
            }
            List<Group> metcm = [SELECT Id FROM Group WHERE name = 'METCM'];
            Case c = new Case(Status = 'Chiuso', Origin = 'SCM', AQP_Tassonomia__c = tassonomia[0].Id, Description = op.descrizione, AccountId = acc[0].Id, AQP_Contract__c = ctr[0].Id, AQP_BillingAccount__c = ctr[0].AccountId);
            if (metcm.size() > 0) {
                c.OwnerId = metcm[0].Id;
            }
            if (!tassonomia[0].AQP_Generazione_Automatica_PDF__c && tassonomia[0].AQP_PDF_Automatico__c != null) {
                c.Status = 'Creato';
            }
            insert c;
            Case caseCreated = [SELECT AQP_Ticket_id__c, Id FROM case WHERE Id = :c.id LIMIT 1];
            response.status = 'OK';
            response.case_id = c.id;
            response.ticket_id = caseCreated.AQP_Ticket_id__c;
            response.error = null;

            AQP_ErrorLogUtility.createErrorLog('AQP_opCreate_SCM', ' OK case SCM', JSON.serialize(op), JSON.serialize(response), '', 'AQP_Log_RT');
            return response;
        } catch (Exception e) {
            response.status = 'error';
            response.error = new OPCreate_SCM_Error();
            response.error.code = '401';
            response.error.message = 'Si è verificato un errore nel processamento della richiesta';
            response.error.details = e.getMessage();
            AQP_ErrorLogUtility.createErrorLog('AQP_opCreate_SCM', 'post() - KO APEX', JSON.serialize(op), e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            return response;
        }
    }

    global class OPCreate_SCMRequest {
        public String cod_tassonomia;
        public String cod_BP;
        public String cod_contratto;
        public String descrizione;
    }

    global class OPCreate_SCMResponse {
        global String status { get; set; }
        global String ticket_id { get; set; }
        global String case_id { get; set; }
        global OPCreate_SCM_Error error { get; set; }
    }

    global class OPCreate_SCM_Error {
        global String code { get; set; }
        global String message { get; set; }
        global String details { get; set; }
    }
}