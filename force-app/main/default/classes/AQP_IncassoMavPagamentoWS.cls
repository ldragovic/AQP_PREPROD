@RestResource(urlMapping='/IncassoMavAvvenuto')
global with sharing class AQP_IncassoMavPagamentoWS {
    global class InvoiceRequest {
        public String CaseNumber { get; set; }
        public String NumDocumento { get; set; }
        public String Doc_Incasso { get; set; }
        public Date DataRegistrazione { get; set; }
    }

    global class InvoiceResponse {
        public String ESITO { get; set; }
        public String CODESITO { get; set; }
        public String MESSAGGIO { get; set; }
    }

    @HttpPost
    global static InvoiceResponse post() {
        RestRequest RestCtxRequest = RestContext.request;
        InvoiceRequest request = (InvoiceRequest) JSON.deserialize(RestCtxRequest.requestBody.toString(), InvoiceRequest.class);

        InvoiceResponse resp = new InvoiceResponse();
        System.debug('Request: ' + request);
        try {
            resp.ESITO = 'KO';
            resp.CODESITO = '401';

            List<Case> caseList = [SELECT Id, AQP_Pagamento_avvenuto__c, AQP_Data_Registrazione_Pagamento__c, AQP_Numero_Documento_Pagamento__c, AQP_Documento_Incasso__c FROM Case WHERE AQP_TICKET_ID__c = :request.CaseNumber];
            if (!caseList.isEmpty()) {
                caseList[0].AQP_Pagamento_avvenuto__c = true;
                caseList[0].AQP_Data_Registrazione_Pagamento__c = request.DataRegistrazione;
                caseList[0].AQP_Numero_Documento_Pagamento__c = request.NumDocumento;
                caseList[0].AQP_Documento_Incasso__c = request.Doc_Incasso;

                update caseList;
                resp.ESITO = 'OK';
                resp.CODESITO = '200';
                resp.MESSAGGIO = 'L\'avvenuto pagamento è stato registrato sul ticket';
                AQP_ErrorLogUtility.createErrorLog('AQP_IncassoMavPagamentoWS', 'post', JSON.serialize(request),'Log di chiamata Incasso Mav Avvenuto ', '0', 'AQP_Log_RT',JSON.serialize(resp));
                //TODOINNESCO MOTORE
                /* Map<String, Object> ipOptions = new Map<String, Object>();
                Map<String, Object> ipInput = new Map<String, Object>();
                ipInput.put('caseId', caseList[0].Id);
                ipInput.put('ritorno', 'OK');
                Map<String, Object> ipOutput = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService('AQP_Motore_Ritorno_Integrazione', ipInput, ipOptions); */
                String ritornoIp = 'OK';
                Map<String, Object> ipOutput = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(AQP_Constants.AQP_RIATTIVA_MOTORE_IP, new Map<String, Object>{ 'caseId' => caseList[0].Id, 'ritorno' => ritornoIp, 'nomeIntegrazione' => AQP_Constants.AVVENUTO_PAGAMENTO }, new Map<String, Object>());
            } else {
                resp.MESSAGGIO = 'Non è stato trovato nessun ticket con numero ' + request.CaseNumber;
                AQP_ErrorLogUtility.createErrorLog('AQP_IncassoMavPagamentoWS', 'post', JSON.serialize(request),'Case non trovato', '0', 'AQP_Log_RT',JSON.serialize(resp));
            }
        } catch (Exception e) {
            resp.Esito = 'KO';
            resp.MESSAGGIO = 'Errore: ' + e.getMessage();
            AQP_ErrorLogUtility.createErrorLog('AQP_IncassoMavPagamentoWS', 'post', JSON.serialize(request),'Incasso Mav Avvenuto', '0', 'AQP_Log_RT',JSON.serialize(resp));
        }
        return resp;
    }
}