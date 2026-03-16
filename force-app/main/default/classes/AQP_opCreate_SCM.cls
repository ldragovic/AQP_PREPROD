@RestResource(urlMapping='/OPCreate_SCM') //LDRAGO 20241125
global with sharing class AQP_opCreate_SCM {
    @HttpPost
    global static OPCreate_SCMResponse post() {
        RestRequest request = RestContext.request;
        OPCreate_SCMResponse response = new OPCreate_SCMResponse();
        OPCreate_SCMRequest op = new OPCreate_SCMRequest();
        op = (OPCreate_SCMRequest) JSON.deserialize(request.requestBody.toString(),OPCreate_SCMRequest.class);     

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

        try{
            //MOCK per far funzionare il servizio START
            Case testCase = new Case(
                AQP_Tassonomia__c = 'a6p9Q0000004wgoQAA',
                Description = 'CREAZIONE CASE DA MOCK OPCREATE_SCM --> ****** ' + op.descrizione + ' ****** ' + op.cod_tassonomia + ' ' + op.cod_BP + ' ' + op.cod_contratto + ' ;)',
                AQP_Abitato__c = 'a6R1q0000009nSMEAY'
                );
    
            //MOCK per far funzionare il servizio END
            insert testCase;
            Case c = [SELECT AQP_Ticket_id__c FROM case WHERE Id =: testCase.id Limit 1];

            response.status = 'OK';
            response.ticket_id = c.AQP_Ticket_id__c;
            response.error = null;

            AQP_ErrorLogUtility.createErrorLog('AQP_opCreate_SCM', ' OK case SCM', JSON.serialize(op), JSON.serialize(response), '', 'AQP_Log_RT');
            return response;
            
        }catch (Exception e){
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
        global OPCreate_SCM_Error error { get; set; }
    }
    
    global class OPCreate_SCM_Error {
        global String code { get; set; }
        global String message { get; set; }
        global String details { get; set; }
    }
}