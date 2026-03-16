public class AQP_AnnullamentoLavoriAqpTech {
    class Request {
        public String Ticket_ID { get; set; }
        public String Motivo_Annullamento { get; set; }
    }

    public class Response {
        public String IntegrationStatus { get; set; }
        public String IntegrationMessage { get; set; }
    }

    public static Response setAnnullamentoLavori(String ticketId, String motivoAnnullamento) {
        Response rsp = new Response();
        Request reqWrp = new Request();
        try {
            reqWrp.Ticket_ID = ticketId;
            reqWrp.Motivo_Annullamento = motivoAnnullamento;
            String reqBodyString = JSON.serialize(reqWrp);
            Http h = new Http();
            HttpRequest req = new HttpRequest();
            AQP_Integrazioni__c integrazione = AQP_Integrazioni__c.getValues('AQP_AnnullaLavori');
            req.setEndpoint(integrazione.AQP_Path__c);
            req.setHeader('Content-Type', 'application/json');
            req.setMethod(integrazione.AQP_Method__c);
            req.setHeader('client_id', integrazione.AQP_Client_Id__c);
            req.setHeader('client_secret', integrazione.AQP_Client_Secret__c);
            req.setBody(reqBodyString);
            HttpResponse res = h.send(req);

            if (res.getStatusCode() == 200) {
                rsp = (Response) JSON.deserialize(res.getBody(), Response.class);
            } else {
                rsp.IntegrationStatus = 'KO';
                rsp.IntegrationMessage = 'Errore ' + res.getStatusCode();
            }
            System.debug('Http status code --> ' + res.getStatusCode());
            System.debug('Annulla lavori response --> ' + rsp);
            System.debug('Input JSON --> ' + reqBodyString);
            System.debug('Input --> ' + reqWrp);
            System.debug('Output JSON --> ' + JSON.serialize(rsp));
            return rsp;
        } catch (Exception e) {
            rsp.IntegrationMessage = String.valueOf(e.getCause());
            rsp.IntegrationStatus = 'KO';
            return rsp;
        }
    }
}