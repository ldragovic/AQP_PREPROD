public class AQP_BatchInsTicket implements Schedulable, Database.Batchable<sObject>, Database.AllowsCallouts {
    public void execute(SchedulableContext scon) {
        Database.executeBatch(new AQP_BatchInsTicket(), 1);
    }

    public Database.QueryLocator start(Database.BatchableContext BC) {
        String query = 'SELECT id,Account.AQP_Business_Partner__c, AQP_Data_richiesta__c,AQP_TICKET_ID__c, AQP_Status_Numerico__c, AQP_Abitato__r.AQP_Comune__c,AQP_Service_Point__c, AQP_Service_Point__r.vlocity_cmt__PremisesId__r.name FROM Case  WHERE AQP_Step__c>=2 AND AQP_Flag_Ins_Ticket__c=FALSE AND AQP_Tassonomia__r.AQP_Invio_Case_SAP__c=TRUE AND Status!=\'Chiuso\' AND AQP_Migrato__c=false';
        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext BC, List<Case> scope) {
        HttpRequest req = new HttpRequest();
        requestBapiInsTicket request = new requestBapiInsTicket();
        List<Case> cToUpdate = new List<Case>();
        for (case c : scope) {
            try {
                AQP_Integrazioni__c infoIntegrazione = AQP_Integrazioni__c.getInstance('AQP_SAP_BAPI_INS_TICKET');
                req.setMethod(infoIntegrazione.AQP_Method__c);
                req.setHeader('client_id', infoIntegrazione.AQP_Client_Id__c);
                req.setHeader('client_secret', infoIntegrazione.AQP_Client_Secret__c);
                request.bp = c.Account?.AQP_Business_Partner__c;
                request.DATA_RIC = String.valueOf(c.AQP_Data_richiesta__c);
                request.TICKET = c.AQP_TICKET_ID__c;
                request.ABITATO = c.AQP_Abitato__r?.AQP_Comune__c;
                request.STATO_RIC = c.AQP_Status_Numerico__c;
                request.IND_ODA = c.AQP_Service_Point__r?.vlocity_cmt__PremisesId__r?.name;
                req.setEndpoint('callout:schedaClientiMS/' + infoIntegrazione.AQP_Path__c);
                req.setBody(JSON.serialize(request));
                Http http = new Http();
                HttpResponse response = http.send(req);
                responseBapiInsTicket resp = (responseBapiInsTicket) JSON.deserialize(response.getBody(), responseBapiInsTicket.class);
                if (resp.ESITO == 'S') {
                    c.AQP_Flag_Ins_Ticket__c = true;
                    cToUpdate.add(c);
                } else {
                    throw new esitoKOBAPIException(resp.MESSAGE);
                }
            } catch (Exception e) {
                AQP_ErrorLogUtility.createErrorLog('AQP_BatchInsTicket', 'execute', JSON.serialize(request), e.getMessage(), String.valueOf(e.getLineNumber()), null);
            }
        }
        update cToUpdate;
    }

    public void finish(Database.BatchableContext BC) {
    }

    public class esitoKOBAPIException extends Exception {
    }

    public class requestBapiInsTicket {
        public string BP { get; set; }
        public string DATA_RIC { get; set; }
        public string TICKET { get; set; }
        public string STATO_RIC { get; set; }
        public string IND_ODA { get; set; }
        public string ABITATO { get; set; }
    }

    public class responseBapiInsTicket {
        public string ESITO { get; set; }
        public string MESSAGE { get; set; }
    }
}