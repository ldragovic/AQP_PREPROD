public with sharing class AQP_Sportello_Comnuale_Controller {

   
    @AuraEnabled
    public static String searchTassonomie(String searchKey) {
        User u = [Select AccountId from User where id=:UserInfo.getUserId()];
        List<vlocity_cmt__Application__c> appComuni = [Select id,AQP_Tassonomia__c from vlocity_cmt__Application__c where vlocity_cmt__AccountId__c=:u.AccountId];
        List<Id> tassonomie = new List<Id>();
        for(vlocity_cmt__Application__c a : appComuni){
            tassonomie.add(a.AQP_Tassonomia__c);
        }
        String key = '%' + searchKey + '%';
        return JSON.serialize([
            SELECT Id, Name
            FROM AQP_Tassonomia__c
            WHERE Name LIKE :key AND Id IN :tassonomie
            ORDER BY Name
            LIMIT 50
        ]);
    }

     @AuraEnabled
    public static Id createCase(
        DateTime dataRichiesta,
        String description,
        Id tassonomiaId
    ) {
        // Creo il nuovo Case con i campi forniti
        Case c = new Case(
            AQP_Data_richiesta__c = dataRichiesta,
            Description = description,
            AQP_Tassonomia__c = tassonomiaId,
            Origin = 'Sportello Comunale',
            AQP_Canale_di_ingresso__c = 'Sportello Comunale'
        );
        try {
            insert c;
            return c.Id;
        } catch (DmlException e) {
            // Rilancio l'eccezione per la gestione in LWC
            throw new AuraHandledException('Errore salvataggio Case: ' + e.getMessage());
        }
    }


    @AuraEnabled(cacheable=true)
    public static MioProfiloWrapper getMioProfilo() {
        Id userId = UserInfo.getUserId();

        // Recupera il Contact associato all'utente (adattare la logica se diverso)
        String contactId = [SELECT ContactId FROM User WHERE Id = :userId].ContactId;
        Contact cont = [SELECT Id, FirstName, LastName, Email, AQP_Codice_Fiscale__c, MobilePhone, Phone, AccountId FROM Contact WHERE Id = :contactId LIMIT 1];

        Account comune = new Account();
        if (cont != null) {
            comune = [SELECT Id, Name FROM Account WHERE Id = :cont.AccountId LIMIT 1];
        }

        List<AQP_Convenzione__c> convenzione = new List<AQP_Convenzione__c>();
        if (comune != null) {
            convenzione = [SELECT Id, AQP_Comune__c, AQP_DataFine__c, AQP_DataInizio__c, AQP_Note__c, AQP_Referente_Comunale__c FROM AQP_Convenzione__c WHERE AQP_Comune__c = :comune.Id LIMIT 1];
        }

        MioProfiloWrapper result = new MioProfiloWrapper();
        result.nome = cont.FirstName;
        result.cognome = cont.LastName;
        result.email = cont.Email;
        result.codiceFiscale = cont.AQP_Codice_Fiscale__c;
        result.cellulare = cont.MobilePhone;
        result.telefonoUfficio = cont.Phone;
        result.comune = comune.Name;
        if (convenzione.size() > 0) {
            result.dataInizioConvenzione = convenzione[0].AQP_DataInizio__c;
            result.dataFineConvenzione = convenzione[0].AQP_DataFine__c;
            result.referenteComunale = convenzione[0].AQP_Referente_Comunale__c;
            result.note = convenzione[0].AQP_Note__c;
        }

        result.contactId = cont.Id;
        return result;
    }

    @AuraEnabled
    public static void updateContact(Id contactId, String nome, String cognome, String cellulare, String telefonoUfficio) {
        if (contactId == null) {
            throw new AuraHandledException('Contact Id non valido.');
        }
        Contact cont = [SELECT Id, FirstName, LastName, MobilePhone, Phone FROM Contact WHERE Id = :contactId LIMIT 1];
        cont.FirstName = nome;
        cont.LastName = cognome;
        cont.MobilePhone = cellulare;
        cont.Phone = telefonoUfficio;
        update cont;
    }

    public class MioProfiloWrapper {
        @AuraEnabled
        public String nome;
        @AuraEnabled
        public String cognome;
        @AuraEnabled
        public String email;
        @AuraEnabled
        public String codiceFiscale;
        @AuraEnabled
        public String cellulare;
        @AuraEnabled
        public String telefonoUfficio;
        @AuraEnabled
        public String comune;
        @AuraEnabled
        public Date dataInizioConvenzione;
        @AuraEnabled
        public Date dataFineConvenzione;
        @AuraEnabled
        public String referenteComunale;
        @AuraEnabled
        public String note;
        @AuraEnabled
        public String contactId;
    }

    
    @AuraEnabled
    public static Boolean stampaRicevuta(String caseId) {

        String endpoint = 'callout:AQP_DevNamedCredential/services/apexrest/stampaRicevutaSportello';

        Map<String, String> payload = new Map<String, String>{
            'caseId'          => caseId,
            'docTemplateName' => 'stampaRicevutaSportelloComunale'
        };

        HttpRequest req = new HttpRequest();
        req.setMethod('POST');
        req.setEndpoint(endpoint);
        req.setHeader('Content-Type', 'application/json;charset=UTF-8');
        req.setBody(JSON.serialize(payload));

        Http http = new Http();
        try {
            HttpResponse res = http.send(req);
            Integer status = res.getStatusCode();
            String body    = res.getBody();
            body = body != null ? body.replace('"','').trim() : '';

            if (status == 200 && body == 'OK') {
                System.debug('TORNO TRUE');
                return true;
            } else {
                return false;
            }

        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog(
                'AQP_StampaRicevutaController',
                'stampaRicevuta',
                'caseId=' + caseId,
                'Exception during HTTP callout: ' + e.getMessage(),
                '502',
                'AQP_Log_RT'
            );
            return false;
        }
    }
    
}