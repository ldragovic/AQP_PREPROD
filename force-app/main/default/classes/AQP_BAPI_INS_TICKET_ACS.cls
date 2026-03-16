public class AQP_BAPI_INS_TICKET_ACS { 
    //LDRAGO per inviare il ticket a SAP
    //La BAPI andrà invocata quando un case è tipizzato con una tassonomia con flag (ipotetico) AQP_Ins_ticket_SAP__c = true, nel momento in cui passa dallo step 1 allo step 2
    public class RequestInsTicket{
        public String BP;
        public String DATA_RIC;
        public String TICKET;
        public String STATO_RIC;
        public String IND_ODA;
        public String ABITATO;
    }
    
    public class ResponseInsTicket{
        public String ESITO;
        public String MESSAGE;
    }
    
    public static ResponseInsTicket createRequestInsTicketACS(String idCase) {
        ResponseInsTicket res = new ResponseInsTicket();
        try {
            AQP_Integrazioni__c settings = AQP_Integrazioni__c.getInstance('AQP_BAPI_INS_TICKET_ACS');
            String endpoint = 'callout:AQPTech_SAP/' + settings.AQP_Path__c;
            HttpRequest request = new HttpRequest();
            request.setEndpoint(endpoint);
            request.setTimeout(Integer.valueOf(settings.AQP_Timeout__c));
            request.setMethod(settings.AQP_Method__c);
            request.setHeader('Content-Type', 'application/json');   
            request.setHeader('client_id', settings.AQP_Client_Id__c);
            request.setHeader('client_secret', settings.AQP_Client_Secret__c);
            System.debug('endpoint: ' + request.getEndpoint());
            List<RequestInsTicket> caseList = retrieveData(idCase);
            if (!caseList.isEmpty()) {
                String requestBody = JSON.serialize(caseList.get(0));
                System.debug('Body: ' + requestBody);
                request.setBody(requestBody);
                HttpResponse response = new Http().send(request);
                res = (ResponseInsTicket) JSON.deserialize(response.getBody(), ResponseInsTicket.class);
                if (response.getStatusCode() == 200) {
                    System.debug('INS_TICKET_ACS Resp OK --> ' + response.getBody());
                    res.Esito = 'OK';
                    return res;
                } else {
                    System.debug('INS_TICKET_ACS Resp KO --> ' + response.getBody());
                    System.debug('Codice di stato: ' + response.getStatusCode());
                    System.debug('Messaggio di errore: ' + response.getStatus());
                    res.Esito = 'KO';
                    return res;
                }
            } else {
                res.Esito = 'KO';
                res.Message = 'Error';
                return res;
            }
        } catch (Exception ex) {
            System.debug('Exception: ' + ex.getMessage());
            System.debug('Exception: ' + ex.getStackTraceString());
            AQP_ErrorLogUtility.createErrorLog(
                'AQP_BAPI_INS_TICKET_ACS',
                'createRequestInsTicketACS',
                JSON.serialize(idCase),
                ex.getMessage(),
                String.valueOf(ex.getLineNumber()),
                'AQP_Log_RT'
            );
            res.Esito = 'KO';
            res.Message = 'Error';
            return res;
        }
    }
    
    static List<RequestInsTicket> retrieveData(String idCase) {
        List<Case> listCase = [SELECT Id, AQP_Status_Numerico__c, AQP_Ticket_ID__c, AQP_Data_richiesta__c, Account.AQP_Business_Partner__c, AQP_Abitato__r.AQP_Comune__c FROM Case WHERE Id = :idCase];
        if (listCase.isEmpty()) return new List<RequestInsTicket>();
        return new List<RequestInsTicket>{ buildInsTicketWrapper(listCase.get(0)) };
            }
    
    static RequestInsTicket buildInsTicketWrapper(Case caseInsTicket) {
        RequestInsTicket wrp = new RequestInsTicket();
        wrp.BP = caseInsTicket.Account?.AQP_Business_Partner__c;
        wrp.DATA_RIC = caseInsTicket.AQP_Data_richiesta__c.format('yyyyMMdd');
        wrp.TICKET = caseInsTicket.AQP_Ticket_ID__c;
        wrp.STATO_RIC = caseInsTicket.AQP_Status_Numerico__c;
        wrp.IND_ODA = ''; //da capire cosa mandare
        wrp.ABITATO = caseInsTicket.AQP_Abitato__r?.AQP_Comune__c;
        return wrp;
    }
}