@RestResource(urlMapping='/getIsNuovoAllaccio')
global with sharing class AQP_GetIsNuovoAllaccio {
    @HttpGet
    global static GetIsNuovoAllaccioResponse get() {
        Boolean mock = false; //serve per mockare la response LDRAGO
        
        RestRequest request = RestContext.request;
        Map<String, String> params = request.params;
        String ticketId = params.get('Ticket_ID');
        String comune = params.get('Comune');
        
        GetIsNuovoAllaccioResponse response = new GetIsNuovoAllaccioResponse();
        if (String.isBlank(ticketId)){response.IntegrationStatus = 'KO'; response.IntegrationMessage = 'Ticket_ID è obbligatorio'; return response;}
        if (String.isBlank(comune)){response.IntegrationStatus = 'KO'; response.IntegrationMessage = 'Comune è obbligatorio'; return response;}
        try{
            List<Case> caso = new List<Case>();   
            caso = [Select Id, AQP_Service_Point__c, AQP_Tassonomia__r.Name, AQP_Abitato__r.AQP_Comune__c, AQP_Ticket_ID__c, Account.AQP_Business_Partner__c, AQP_BillingAccount__r.AQP_Conto_Contrattuale__c, Status, Esito__c  from Case where AQP_Ticket_ID__c =: ticketId LIMIT 1];
            if(caso.size()<=0){response.IntegrationStatus = 'KO'; response.IntegrationMessage = 'Ticket_ID non presente a sistema'; return response;}
            if(!comune.equalsIgnoreCase(caso[0].AQP_Abitato__r.AQP_Comune__c)){response.IntegrationStatus = 'KO'; response.IntegrationMessage = 'Il case non è associato al comune passato in input'; return response;}
            if(caso[0].AQP_Tassonomia__r.Name != 'Contrattualistica - Nuova Somministrazione - Nuovo Allaccio'){response.IntegrationStatus = 'KO'; response.IntegrationMessage = 'Il case passato in input non è classificato come Nuovo Allaccio'; return response;}
            if(caso[0].Status != 'Chiuso' || caso[0].Esito__c != 'Positivo'){response.IntegrationStatus = 'KO'; response.IntegrationMessage = 'Il case di Nuovo Allaccio passato in input non è chiuso con esito positivo'; return response;}
            boolean rastrelliera = AQP_Utility.isRastrelliera(caso[0].id);
            
            List<vlocity_cmt__ServicePoint__c> cannaLibera = new List<vlocity_cmt__ServicePoint__c>();   
            cannaLibera = [Select AQP_Stato__c from vlocity_cmt__ServicePoint__c where id =: caso[0].AQP_Service_Point__c AND AQP_Stato__c =: AQP_Constants.IMPIANTO_STATO_LIBERO];
            
            //response Mockata LDRAGO END
            /*if(mock){
            response.IntegrationStatus = 'OK';
            response.IntegrationMessage = 'Mock ON';
            response.Ticket_ID = caso[0].AQP_Ticket_ID__c;
            response.IsNuovoAllaccio = 'True';
            response.Numero_CA = caso[0].AQP_BillingAccount__r.AQP_Conto_Contrattuale__c;
            response.Numero_BP = caso[0].Account.AQP_Business_Partner__c;
            response.Rastrelliera = 'NO';
            return response;
            }*/
            //response Mockata LDRAGO END
            
            if(!rastrelliera){
                if(cannaLibera.size()>0){
                    response.IntegrationStatus = 'OK';
                    response.IntegrationMessage = '';
                    response.Ticket_ID = caso[0].AQP_Ticket_ID__c;
                    response.IsNuovoAllaccio = 'true';
                    response.Numero_CA = caso[0].AQP_BillingAccount__r.AQP_Conto_Contrattuale__c;
                    response.Numero_BP = caso[0].Account.AQP_Business_Partner__c;
                    response.Rastrelliera = 'NO';
                }else{
                    response.IntegrationStatus = 'OK';
                    response.IntegrationMessage = '';
                    response.Ticket_ID = caso[0].AQP_Ticket_ID__c;
                    response.IsNuovoAllaccio = 'false';
                    response.Numero_CA = caso[0].AQP_BillingAccount__r.AQP_Conto_Contrattuale__c;
                    response.Numero_BP = caso[0].Account.AQP_Business_Partner__c;
                    response.Rastrelliera = 'NO';                    
                }
            }else{
                //verifico la presenza di canne non prenotate o disponibili
                if(AQP_Utility.thereAreCanneDisponibili(caso[0].id) /*E VERIFICO SE CI SONO CANNE DISPONIBILI*/){
                    response.IntegrationStatus = 'OK';
                    response.IntegrationMessage = '';
                    response.Ticket_ID = caso[0].AQP_Ticket_ID__c;
                    response.IsNuovoAllaccio = 'True';
                    response.Numero_CA = caso[0].AQP_BillingAccount__r.AQP_Conto_Contrattuale__c;
                    response.Numero_BP = caso[0].Account.AQP_Business_Partner__c;
                    response.Rastrelliera = 'SI'; 
                }else{
                    //Non ci sono canne disponibili
                    response.IntegrationStatus = 'OK';
                    response.IntegrationMessage = '';
                    response.Ticket_ID = caso[0].AQP_Ticket_ID__c;
                    response.IsNuovoAllaccio = 'False';
                    response.Numero_CA = caso[0].AQP_BillingAccount__r.AQP_Conto_Contrattuale__c;
                    response.Numero_BP = caso[0].Account.AQP_Business_Partner__c;
                    response.Rastrelliera = 'SI'; 
                }
                
            }            
            return response;
            
        }catch (Exception e){
            response.IntegrationStatus = 'KO'; 
            response.IntegrationMessage = 'Qualcosa è andato storto';
            System.debug('Errore è: ' + e.getStackTraceString());
            AQP_ErrorLogUtility.createErrorLog('AQP_GetIsNuovoAllaccio', 'get() - APEX ERROR', JSON.serialize(request), e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            return response; 
        }
    }
    
    
    global class GetIsNuovoAllaccioRequest {
        public String Ticket_ID;
        public String Comune;
    }
    
    global class GetIsNuovoAllaccioResponse {
        @AuraEnabled
        global String IntegrationStatus { get; set; }
        @AuraEnabled
        global String IntegrationMessage { get; set; }
        @AuraEnabled
        global String Ticket_ID { get; set; }
        @AuraEnabled
        public String IsNuovoAllaccio { get; set; }
        @AuraEnabled
        public String Numero_CA { get; set; }
        @AuraEnabled
        public String Numero_BP { get; set; }
        @AuraEnabled
        public String Rastrelliera { get; set; }
    }
}