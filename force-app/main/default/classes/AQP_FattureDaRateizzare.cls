public without sharing class AQP_FattureDaRateizzare {

    public class errorObj {
        public Map<String,String> errorMap { get; set; }
        public Map<String,String> alertMap { get; set; }
    }

    @AuraEnabled(cacheable=false)
    public static String getAnalisiPdr(Id recordId, Id selectedCA, String idCallout) {
        // Configurazione integrazione
        AQP_Integrazioni__c integrazione = AQP_Integrazioni__c.getInstance('AQP_SAP_AnalisiPdr');

        // Recupero dati dal Case
        Case c = [SELECT AQP_Email_Ricontatto__c, AQP_Data_richiesta__c, AQP_Ticket_ID__c, Account.AQP_Business_Partner__c, Account.AQP_Email__c, Origin FROM Case WHERE Id = :recordId LIMIT 1];

        //String idCallout = createIdCallout(c.AQP_Ticket_ID__c);
        //per update case valutare di dividere chiamate da JS per evitare pending DML
        //c.AQP_AnalisiPDR_IdCallout__c = idCallout;
        String codiceBP = c.Account != null ? c.Account.AQP_Business_Partner__c : null;
        //String contactEmail = c.Account != null ? c.Account.AQP_Email__c : null; //commento per test
        String contactEmail = c.AQP_Email_Ricontatto__c; //commento per test

        if (String.isBlank(contactEmail)) {
            Map<String, Object> emailError = new Map<String, Object>{ 'ESITO' => 'KO', 'ShowMessage' => 'Per proseguire il case deve avere un indirizzo email associato' };
            return JSON.serialize(emailError);
        }

        //String contactEmail = 'tmailtestmm@testmailmm.it';
        String origine = c.Origin;
        String dataRichiesta = c.AQP_Data_richiesta__c != null ? c.AQP_Data_richiesta__c.formatGmt('yyyy-MM-dd') : null;
        //String dataRichiesta = c.AQP_Data_richiesta__c != null ? c.AQP_Data_richiesta__c.formatGmt('dd-MM-yyyy') : null;
        //Date dataRichiesta = c.AQP_Data_richiesta__c != null ? c.AQP_Data_richiesta__c.date() : null;
        //Date dataRIchiesta = Date.today().format();

        //recupero check list item
        String autogestione;
        String disagioEconomico;
        List<AQP_Checklist_Item__c> cListItem = [SELECT AQP_Acquisito__c, AQP_Case__c, AQP_Codice_Documento__c FROM AQP_Checklist_Item__c WHERE AQP_Case__c = :recordId AND AQP_Codice_Documento__c IN ('A', 'B') LIMIT 2];
        for (AQP_Checklist_Item__c cList : cListItem) {
            if ('A'.equalsIgnoreCase(cList.AQP_Codice_Documento__c)) {
                autogestione = String.valueOf(cList.AQP_Acquisito__c);
            } else if ('B'.equalsIgnoreCase(cList.AQP_Codice_Documento__c)) {
                disagioEconomico = String.valueOf(cList.AQP_Acquisito__c);
            }
        }

        // Recupero codice conto contrattuale
        String codiceCA = getCodiceCAFromId(selectedCA);

        // Corpo della request verso SAP
        Map<String, String> body = new Map<String, String>{ //o eventualmente string object
            'IdCallout' => idCallout,
            'CodiceBP' => codiceBP,
            'CodiceCA' => codiceCA,
            'DataRichiesta' => dataRIchiesta,
            'Autogestione' => autogestione,
            'DisagioEconomico' => disagioEconomico,
            'Email' => contactEmail
        };

        HttpRequest req = new HttpRequest();
        req.setEndpoint(integrazione.AQP_Path__c);
        req.setMethod(integrazione.AQP_Method__c);
        req.setHeader('Content-Type', 'application/json');
        req.setHeader('client_id', integrazione.AQP_Client_Id__c);
        req.setHeader('client_secret', integrazione.AQP_Client_Secret__c);
        req.setBody(JSON.serialize(body));

        /*
        Map<String, Object> outerBody = new Map<String, Object>{
            'data' => body
        };
        */

        System.debug('AnalisiPDR Request Body: ' + JSON.serializePretty(body));
        try {
            Http http = new Http();
            HTTPResponse res = http.send(req);
            System.debug('AnalisiPDR Response: ' + res.getBody());
            Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());

            //aggiungo mock responseMap
            /*
            String mockResponse = '{'
                + '"ESITO":"OK",'
                + '"ID_CALLOUT":"' + idCallout + '",'
                + '"ID_OGGETTO":"' + recordId + '",'
                + '"T_MSG":['
                + '  {"CODESITO":"000","MSGNR":"001","TEXT":"Messaggio di success"}'
                + ']'
                + '}';
            
            String mockResponse = '{'
                + '"ESITO":"KO",'
                + '"ID_CALLOUT":"' + idCallout + '",'
                + '"ID_OGGETTO":"' + recordId + '",'
                + '"T_MSG":['
                + '  {"CODESITO":"01","MSGNR":"001","TEXT":"Messaggio di errore 1"},'
                + '  {"CODESITO":"02","MSGNR":"002","TEXT":"Messaggio di errore 2"}'
                + ']'
                + '}';
            
            Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(mockResponse);
            */

            /*
            if ('KO'.equalsIgnoreCase((String)responseMap.get('ESITO'))) {
                List<Object> tMsgList = (List<Object>) responseMap.get('T_MSG');
                if (tMsgList != null && !tMsgList.isEmpty()) {
                    Map<String, Object> firstMsg = (Map<String, Object>) tMsgList[0];
                    if (firstMsg.containsKey('CODESITO')) {
                        String codiceErrore = (String) firstMsg.get('CODESITO');
                        String messaggio = getMessaggio(codiceErrore, origine);
                        responseMap.put('ShowMessage', 'Errore in fase di recupero dei dati richiesti');
                        if (messaggio != null) {
                            responseMap.put('ShowMessage', messaggio);
                        }
                    }
                }
            }
            */

            if ('KO'.equalsIgnoreCase((String) responseMap.get('ESITO'))) {
                List<Object> tMsgList = (List<Object>) responseMap.get('T_MSG');
                String combinedMessage;
                if (tMsgList != null && !tMsgList.isEmpty()) {
                    //Map<String, String> errorMessages = getErrorMessagesMap(origine); //commento per spostamento logica metadata in chiamata successiva

                    List<String> displayMessages = new List<String>();
                    for (Object o : tMsgList) {
                        Map<String, Object> msgMap = (Map<String, Object>) o;
                        String text = (String) msgMap.get('TEXT');
                        displayMessages.add(text);
                        /*
                        String code = (String) msgMap.get('CODESITO');
                        
                        if (errorMessages.containsKey(code)) {
                            displayMessages.add(errorMessages.get(code));
                        } else {
                            displayMessages.add('Errore generico SAP'); //aggiungo questo per mostrare anche errore generico in caso di mancanza codice errore nel metadata ma da valutare
                        }
                        */
                    }

                    combinedMessage = 'Errore in fase di recupero dati:;';
                    if (!displayMessages.isEmpty()) {
                        combinedMessage += String.join(displayMessages, '; ');
                    } else {
                        combinedMessage += 'Errore generico SAP';
                    }
                    responseMap.put('ShowMessage', combinedMessage);
                }
            }

            AQP_ErrorLogUtility.createErrorLog('AQP_FattureDaRateizzare', 'getAnalisiPdr', JSON.serializePretty(body), res.getBody(), (String) responseMap.get('ESITO'), 'AQP_Log_RT');
            return JSON.serialize(responseMap);
        } catch (Exception e) {
            System.debug('Errore in getAnalisiPdr: ' + e.getMessage());
            AQP_ErrorLogUtility.createErrorLog('AQP_FattureDaRateizzare', 'getAnalisiPdr', JSON.serializePretty(body), e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            Map<String, Object> errorResult = new Map<String, Object>{ 'ESITO' => 'KO', 'ShowMessage' => e.getMessage() };
            return JSON.serialize(errorResult);
        }
    }

    @AuraEnabled(cacheable=false)
    public static Boolean annullaPianoRateizzazione(String caseId) {
        try {
            List<Fattura__c> fattureList = new List<Fattura__c>();
            List<Fattura__c> pianoToDel = new List<Fattura__c>();
            List<Fattura__c> fattureToUpdate = new List<Fattura__c>();
            Id pdrFattureRecordTypeId = Schema.SObjectType.Fattura__c.getRecordTypeInfosByDeveloperName().get('AQP_PdR_Rateizzazione').getRecordTypeId();
            fattureList = [SELECT Id, RecordType.DeveloperName, AQP_CheckedPDR__c FROM Fattura__c WHERE Case__c = :caseId AND (RecordTypeId = :pdrFattureRecordTypeId OR AQP_CheckedPDR__c = TRUE)];
            for (Fattura__c f : fattureList) {
                if ('AQP_PdR_Rateizzazione'.equalsIgnoreCase(f.RecordType.DeveloperName)) {
                    pianoToDel.add(f);
                } else {
                    f.AQP_CheckedPDR__c = false;
                    f.AQP_Piano_Rateizzo__c = null;
                    fattureToUpdate.add(f);
                }
            }

            if (fattureToUpdate.size() > 0) {
                update fattureToUpdate;
            }

            if (pianoToDel.size() > 0) {
                delete pianoToDel;
            }

            return true;
        } catch (Exception e) {
            return false;
        }
    }

    /*
    @AuraEnabled(cacheable=false)
    public static List<Fattura__c> getFattureData(String caseId, Boolean isPDR) {
        // Account__r.AQP_Condizioni_Pagamento__c è corretto? Da approfondire altri campi come Tipo_PdR__c, Modello_PdR__c, Modello_PdR_Unico__c, Fattura__c, Data_Scadenza__c, Importo_Originario__c, Importo_Residuo__c
        Id pdrFattureRecordTypeId = Schema.SObjectType.Fattura__c.getRecordTypeInfosByDeveloperName().get('AQP_Fatture_Rateizzazione').getRecordTypeId();
        return [SELECT Id, AQP_RaccCost__c, AQP_Numero_Contratto_Sap__c, AQP_Tipo_PDR__c, AQP_Modello_PDR__c, AQP_Modello_PDR_Unico__c, AQP_Data_Scadenza__c, AQP_Importo__c, Account__r.AQP_Conto_Contrattuale__c, Account__r.AQP_Condizioni_Pagamento__c, AQP_Numero_Fattura__c, Name FROM Fattura__c WHERE Case__c = :caseId AND RecordTypeId = :pdrFattureRecordTypeId AND AQP_CheckedPDR__c = :isPDR];
    }
    */

    @AuraEnabled(cacheable=false)
    public static Map<String, Object> getFattureData(Id caseId, Boolean isPDR) {
        Map<String, Object> result = new Map<String, Object>();
        Id pdrFattureRecordTypeId = Schema.SObjectType.Fattura__c.getRecordTypeInfosByDeveloperName().get('AQP_Fatture_Rateizzazione').getRecordTypeId();
        List<Fattura__c> fattureList = [
            SELECT
                Id,
                AQP_RaccCost__c,
                AQP_Numero_Contratto_Sap__c,
                AQP_Tipo_PDR__c,
                AQP_Modello_PDR__c,
                AQP_Modello_PDR_Unico__c,
                AQP_Data_Scadenza__c,
                AQP_Importo_Rateizzabile__c,
                Account__r.AQP_Conto_Contrattuale__c,
                Account__r.AQP_Condizioni_Pagamento__c,
                AQP_Numero_Fattura__c,
                Name,
                AQP_Condizione__c,
                AQP_IncNonRic__c,
                AQP_Data_Emissione__c,
                AQP_Importo_Originario__c,
                AQP_Importo_Residuo__c,
                AQP_PdrAttivo__c
            FROM Fattura__c
            WHERE Case__c = :caseId AND RecordTypeId = :pdrFattureRecordTypeId AND AQP_CheckedPDR__c = :isPDR
        ];

        Case c = [SELECT AQP_EsitoPDR__c, AQP_PDR_E_MSG__c, AQP_SchedaSintesiPDR__c, AQP_EsitoAnalisiPDR_CodErr__c, Origin FROM Case WHERE Id = :caseId LIMIT 1];


        errorObj eObj = getErrorMessagesMaps(c.Origin);
        String codErr = c.AQP_EsitoAnalisiPDR_CodErr__c;
        String displayErrorMessage = null;
        String displayAlertMessage = null;
        /*
        if (codErr != null && errorMessages.containsKey(codErr)) {
            displayMessage = errorMessages.get(codErr);
        }
        */

        if ('OK'.equalsIgnoreCase(c.AQP_EsitoPDR__c)) {
            if (String.isNotBlank(codErr)) {
                // Faccio Split per ; e evito eventuali duplicati
                Set<String> codiciUnici = new Set<String>();
                for (String cod : codErr.split(';')) {
                    String codTrimmed = cod?.trim();
                    if (String.isNotBlank(codTrimmed)) {
                        codiciUnici.add(codTrimmed);
                    }
                }

                List<String> messaggiError = new List<String>();
                List<String> messaggiAlert = new List<String>();
                for (String cod : codiciUnici) {
                    if (eObj != null && eObj.errorMap != null  && eObj.errorMap.containsKey(cod)) {
                        messaggiError.add(eObj.errorMap.get(cod));
                    }
                    if (eObj != null && eObj.alertMap != null  && eObj.alertMap.containsKey(cod)) {
                        messaggiAlert.add(eObj.alertMap.get(cod));
                    }
                }

                if (!messaggiError.isEmpty()) {
                    displayErrorMessage = String.join(messaggiError, ';');
                }
                if (!messaggiAlert.isEmpty()) {
                    displayAlertMessage = String.join(messaggiAlert, ';');
                }
            }
        } else {
            displayErrorMessage = c.AQP_PDR_E_MSG__c;
        }
        System.debug('errorMessage**'+displayErrorMessage);
        System.debug('alertMessage**'+displayAlertMessage);
        result.put('fatture', fattureList);
        result.put('errorMessage', displayErrorMessage);
        result.put('alertMessage', displayAlertMessage);
        result.put('schedaSintesi', c.AQP_SchedaSintesiPDR__c);
        result.put('esito', c.AQP_EsitoPDR__c);

        return result;
    }

    @AuraEnabled(cacheable=false)
    public static Map<String, Object> getFattureAttiveData(Id caseId) {
        Map<String, Object> result = new Map<String, Object>();
        Id pdrFattureRecordTypeId = Schema.SObjectType.Fattura__c.getRecordTypeInfosByDeveloperName().get('AQP_Fatture_Rateizzazione').getRecordTypeId();
        List<Fattura__c> fattureList = [
            SELECT
                Id,
                AQP_RaccCost__c,
                AQP_Numero_Contratto_Sap__c,
                AQP_Tipo_PDR__c,
                AQP_Modello_PDR__c,
                AQP_Modello_PDR_Unico__c,
                AQP_Data_Scadenza__c,
                AQP_Importo_Rateizzabile__c,
                Account__r.AQP_Conto_Contrattuale__c,
                Account__r.AQP_Condizioni_Pagamento__c,
                AQP_Numero_Fattura__c,
                Name,
                AQP_Condizione__c,
                AQP_IncNonRic__c,
                AQP_Data_Emissione__c,
                AQP_Importo_Originario__c,
                AQP_Importo_Residuo__c,
                AQP_PdrAttivo__c,
                AQP_Numero_Rate__c,
                AQP_Data_Inizio_PDR__c
            FROM Fattura__c
            WHERE Case__c = :caseId AND RecordTypeId = :pdrFattureRecordTypeId AND AQP_PdrAttivo__c != NULL
        ];

        Case c = [SELECT AQP_EsitoPDR__c, AQP_PDR_E_MSG__c, AQP_SchedaSintesiPDR__c, AQP_EsitoAnalisiPDR_CodErr__c, Origin FROM Case WHERE Id = :caseId LIMIT 1];
        String displayMessage = null;
        String schedaSintesi = null;
        /*
        if (fattureList.size() > 0) {
            
            Map<String, String> errorMessages = getErrorMessagesMap(c.Origin);
            String codErr = c.AQP_EsitoAnalisiPDR_CodErr__c;
            
            schedaSintesi = c.AQP_SchedaSintesiPDR__c;
            
            if ('OK'.equalsIgnoreCase(c.AQP_EsitoPDR__c)) {
                if (String.isNotBlank(codErr)) {
                    // Faccio Split per ; e evito eventuali duplicati
                    Set<String> codiciUnici = new Set<String>();
                    for (String cod : codErr.split(';')) {
                        String codTrimmed = cod?.trim();
                        if (String.isNotBlank(codTrimmed)) {
                            codiciUnici.add(codTrimmed);
                        }
                    }

                    List<String> messaggi = new List<String>();
                    for (String cod : codiciUnici) {
                        if (errorMessages.containsKey(cod)) {
                            messaggi.add(errorMessages.get(cod));
                        }
                    }

                    if (!messaggi.isEmpty()) {
                        displayMessage = String.join(messaggi, ';');
                    }
                }
            } else {
                displayMessage = c.AQP_PDR_E_MSG__c;
            }
        }
        */

        if ('KO'.equalsIgnoreCase(c.AQP_EsitoPDR__c)) {
            displayMessage = c.AQP_PDR_E_MSG__c;
        }

        result.put('fatture', fattureList);
        result.put('errorMessage', displayMessage);
        result.put('schedaSintesi', schedaSintesi);
        result.put('esito', c.AQP_EsitoPDR__c);

        return result;
    }

    @AuraEnabled(cacheable=false)
    public static void deleteFatturePdr(String caseId) {
        Id pdrRecordTypeId = Schema.SObjectType.Fattura__c.getRecordTypeInfosByDeveloperName().get('AQP_Fatture_Rateizzazione').getRecordTypeId();
        Id pdrFattureRecordTypeId = Schema.SObjectType.Fattura__c.getRecordTypeInfosByDeveloperName().get('AQP_PdR_Rateizzazione').getRecordTypeId();
        List<Fattura__c> fattureToDelete = [
            SELECT Id, AQP_Numero_Contratto_Sap__c, AQP_Tipo_PDR__c, AQP_Modello_PDR__c, AQP_Data_Scadenza__c, AQP_Importo__c, Account__r.AQP_Conto_Contrattuale__c, Account__r.AQP_Condizioni_Pagamento__c
            FROM Fattura__c
            WHERE Case__c = :caseId AND (RecordTypeId = :pdrFattureRecordTypeId OR RecordTypeId = :pdrRecordTypeId)
        ];
        if (!fattureToDelete.isEmpty()) {
            delete fattureToDelete;
        }
    }

    @AuraEnabled(cacheable=false)
    public static void deleteOnChangeCA(String caseId) {
        /*
        Id pdrRecordTypeId = Schema.SObjectType.Fattura__c.getRecordTypeInfosByDeveloperName().get('AQP_Fatture_Rateizzazione').getRecordTypeId();
        Id pdrFattureRecordTypeId = Schema.SObjectType.Fattura__c.getRecordTypeInfosByDeveloperName().get('AQP_PdR_Rateizzazione').getRecordTypeId();
        Case c = [SELECT Id, AQP_EsitoPDR__c, AQP_SchedaSintesiPDR__c, AQP_PDR_E_MSG__c, AQP_EsitoAnalisiPDR_CodErr__c, AQP_Ticket_ID__c FROM Case WHERE Id = :caseId LIMIT 1];
        c.AQP_EsitoAnalisiPDR_CodErr__c = '';
        c.AQP_PDR_E_MSG__c = '';
        c.AQP_EsitoPDR__c = '';
        c.AQP_SchedaSintesiPDR__c = '';
        System.debug('case to update: ' + c);
        update c;
        List<Fattura__c> fattureToDelete = [
            SELECT Id, AQP_Numero_Contratto_Sap__c, AQP_Tipo_PDR__c, AQP_Modello_PDR__c, AQP_Data_Scadenza__c, AQP_Importo__c, Account__r.AQP_Conto_Contrattuale__c, Account__r.AQP_Condizioni_Pagamento__c
            FROM Fattura__c
            WHERE Case__c = :caseId AND (RecordTypeId = :pdrFattureRecordTypeId OR RecordTypeId = :pdrRecordTypeId)
        ];
        if (!fattureToDelete.isEmpty()) {
            delete fattureToDelete;
        }
        */
        String idCallout = createAndSaveIdCallout(caseId);
        System.debug('deleteOnChangeCA - idCallout: ' + idCallout);
        if (String.isBlank(idCallout)) {
            throw new AuraHandledException('Errore in fase di cancellazione delle fatture');
        }
    }

    @AuraEnabled
    public static String createAndSaveIdCallout(Id recordId) {
        if (recordId == null) {
            throw new AuraHandledException('RecordId case non valorizzato');
        }

        List<Case> cases = [SELECT Id, AQP_EsitoPDR__c, AQP_SchedaSintesiPDR__c, AQP_PDR_E_MSG__c, AQP_EsitoAnalisiPDR_CodErr__c, AQP_Ticket_ID__c FROM Case WHERE Id = :recordId LIMIT 1];
        if (cases.isEmpty()) {
            throw new AuraHandledException('Bozza rateizzazione non trovata');
        }

        Case c = cases[0];
        String idCallout = createIdCallout(c.AQP_Ticket_ID__c);
        c.AQP_AnalisiPDR_IdCallout__c = idCallout;
        c.AQP_EsitoAnalisiPDR_CodErr__c = '';
        c.AQP_PDR_E_MSG__c = '';
        c.AQP_EsitoPDR__c = '';
        c.AQP_SchedaSintesiPDR__c = '';
        System.debug('**idCallout: ' + idCallout);
        //deleteFatturePdr(recordId); //da eseguire come admin

        String methodName = 'delete_pdr_invoice';
        AQP_PC_AdminOperationsClient.InputPayload inputPay = new AQP_PC_AdminOperationsClient.InputPayload();
        inputPay.methodName = methodName;
        Map<String, Object> parMap = new Map<String, Object>();
        parMap.put('caseId', recordId);
        inputPay.params = parMap;

        Map<String, Object> returnMap = (Map<String, Object>) AQP_PC_AdminOperationsClient.call(methodName, parMap);
        system.debug('returnMap createAndSaveIdCallout: ' + returnMap);
        Map<String, Object> dataMap = (Map<String, Object>) returnMap.get('data');
        Boolean result = (Boolean) dataMap.get('operationSuccess');
        if (result) {
            update c; //commento update per test
            return idCallout;
        } else {
            return null;
        }
    }

    private static String getCodiceCAFromId(Id caId) {
        if (caId == null)
            return null;
        Account acc = [
            SELECT AQP_Conto_Contrattuale__c
            FROM Account
            WHERE Id = :caId
            LIMIT 1
        ];
        return acc.AQP_Conto_Contrattuale__c;
    }

    /*
    private static String getMessaggio(String codiceErrore, String origine) {
        if (String.isBlank(codiceErrore)) return null;

        List<AQP_ErroriSAP_AnalisPDR__mdt> listMsg = [
            SELECT AQP_CodiceErrore__c, AQP_Origine__c, AQP_Messaggio__c
            FROM AQP_ErroriSAP_AnalisPDR__mdt
            WHERE AQP_CodiceErrore__c = :codiceErrore
              AND AQP_Origine__c = :origine
            LIMIT 1
        ];

        if (!listMsg.isEmpty()) {
            return listMsg[0].AQP_Messaggio__c;
        }

        return null;
    }
    */

    public static errorObj getErrorMessagesMaps(String origine) {
        errorObj errObj = new errorObj();
        Map<String, String> eMap = new Map<String, String>();
        Map<String, String> aMap = new Map<String, String>();

        List<AQP_ErroriSAP_AnalisPDR__mdt> listMsg = [
            SELECT AQP_CodiceErrore__c, AQP_Origine__c, AQP_Messaggio__c,AQP_Bloccante__c
            FROM AQP_ErroriSAP_AnalisPDR__mdt
            WHERE AQP_Origine__c = :origine
        ];

        for (AQP_ErroriSAP_AnalisPDR__mdt em : listMsg) {
            if(em.AQP_Bloccante__c){
                eMap.put(em.AQP_CodiceErrore__c, em.AQP_Messaggio__c);
            }else{
                aMap.put(em.AQP_CodiceErrore__c, em.AQP_Messaggio__c);
        }

        }
        errObj.errorMap=eMap;
        errObj.alertMap=aMap;
        return errObj;
    }

    @AuraEnabled
    public static void aggiornaFattureSelezionate(List<Id> fattureIds, String modelloPDR, Integer numeroRate, String caseId,Boolean showScSintesi) {
        if (fattureIds == null || fattureIds.isEmpty()) {
            throw new AuraHandledException('Nessuna fattura selezionata');
        }

        Id nuovoRecordTypeId = Schema.SObjectType.Fattura__c.getRecordTypeInfosByDeveloperName().get('AQP_PdR_Rateizzazione').getRecordTypeId();
        Fattura__c fPdr = new Fattura__c();
        fPdr.Name = 'Piano Rateizzo - ' + Date.today() + ' - ' + modelloPDR + ' Numero Rate - ' + numeroRate;
        fPdr.Case__c = caseId;
        fPdr.RecordTypeId = nuovoRecordTypeId;
        fPdr.AQP_Modello_PDR__c = modelloPDR;
        fPdr.AQP_Show_Scheda_Sintesi__c = (showScSintesi == true);
        //fPdr.AQP_Modello_PDR_Unico__c = modelloPDR;
        fPdr.AQP_Numero_Rate__c = numeroRate;
        fPdr.AQP_Data_Inizio_PDR__c = Date.today();
        // devo capire gli altri campi da popolare
        insert fPdr;

        List<Fattura__c> fattureDaAggiornare = [SELECT Id, Case__c, AQP_CheckedPDR__c, AQP_Modello_PDR__c, AQP_Modello_PDR_Unico__c, AQP_Numero_Rate__c FROM Fattura__c WHERE Id IN :fattureIds];
        if (fattureDaAggiornare.size() > 0) {
            for (Fattura__c f : fattureDaAggiornare) {
                f.AQP_CheckedPDR__c = true;
                //RM START MOD 19-12-2025 - DESCRIPTION:AGGIUNTA LOOKUP AL PIANO
                f.AQP_Piano_Rateizzo__c = fPdr.Id;
            }

            update fattureDaAggiornare;
        } else {
            throw new AuraHandledException('Non sono state trovate fatture da aggiornare');
        }
    }

    @AuraEnabled(cacheable=false)
    public static List<Fattura__c> getPianoPDR(String caseId) {
        Id pdrFattureRecordTypeId = Schema.SObjectType.Fattura__c.getRecordTypeInfosByDeveloperName().get('AQP_PdR_Rateizzazione').getRecordTypeId();
        return [SELECT Name, AQP_Modello_PDR__c, AQP_Numero_Rate__c, AQP_Data_Inizio_PDR__c FROM Fattura__c WHERE Case__c = :caseId AND RecordTypeId = :pdrFattureRecordTypeId];
    }

    //RM START MOD 19-12-2025 - DESCRIPTION:METODO PER RECUPERARE I PIANI DI RATEIZZO CON LE FATTURE COLLEGATE
    @AuraEnabled(cacheable=false)
    public static List<Fattura__c> getPianoConFatture(String caseId) {
        Id pdrFattureRecordTypeId = Schema.SObjectType.Fattura__c.getRecordTypeInfosByDeveloperName().get('AQP_PdR_Rateizzazione').getRecordTypeId();
        Id fatturaRecordTypeId = Schema.SObjectType.Fattura__c.getRecordTypeInfosByDeveloperName().get('AQP_Fatture_Rateizzazione').getRecordTypeId();
        return [
            SELECT
                Name,
                AQP_Modello_PDR__c,
                AQP_Numero_Rate__c,
                AQP_Data_Inizio_PDR__c,
                AQP_Tipo_PDR__c,
                (
                    SELECT Id, Name, RecordType.Name, AQP_Numero_Fattura__c, AQP_Importo__c, AQP_Importo_Fatture__c, AQP_Importo_Rateizzabile__c,AQP_Importo_Originario__c, AQP_Importo_Residuo__c
                    FROM Piano_Rateizzo__r
                    WHERE RecordTypeId = :fatturaRecordTypeId
                )
            FROM Fattura__c
            WHERE Case__c = :caseId AND RecordTypeId = :pdrFattureRecordTypeId
        ];
    }

    /*
    @AuraEnabled(cacheable=true)
    public static List<AQP_MaxRate_ModelloPDR__mdt> getAllMaxRateModelli() {
        return [SELECT DeveloperName, AQP_Numero_Rate__c, AQP_Tipo_Rate__c, AQP_Cal_Int__c FROM AQP_MaxRate_ModelloPDR__mdt];
    }

    
    @AuraEnabled(cacheable=true)
    public static AQP_PDR_Configuration__mdt getPdrConfiguration() {
        //per adesso imposto un'unica configurazione, eventualmente si potrà passare un parametro come developername per far scegliere il record di configurazione
        AQP_PDR_Configuration__mdt pdrConfig = [SELECT DeveloperName, AQP_AlertFatturePrioritarie__c FROM AQP_PDR_Configuration__mdt WHERE DeveloperName = 'AQP_ConfigurazioneDefaultPDR'];
        return pdrConfig;
    }
    */

    @AuraEnabled(cacheable=false)
    public static PdrInitWrapper initPdrData(String caseId) {
        PdrInitWrapper res = new PdrInitWrapper();

        Case c = [SELECT Id, AQP_Email_Ricontatto__c, Account.AQP_Email__c FROM Case WHERE Id = :caseId LIMIT 1];
        Id pdrFattureRecordTypeId = Schema.SObjectType.Fattura__c.getRecordTypeInfosByDeveloperName().get('AQP_PdR_Rateizzazione').getRecordTypeId();
        res.fatturePianoPdr = [SELECT Name, AQP_Modello_PDR__c, AQP_Numero_Rate__c, AQP_Data_Inizio_PDR__c,AQP_Show_Scheda_Sintesi__c FROM Fattura__c WHERE Case__c = :caseId AND RecordTypeId = :pdrFattureRecordTypeId];
        res.maxRateModelli = [SELECT DeveloperName, AQP_Numero_Rate__c, AQP_Tipo_Rate__c, AQP_Cal_Int__c FROM AQP_MaxRate_ModelloPDR__mdt];
        res.pdrConfig = [SELECT DeveloperName, AQP_AlertFatturePrioritarie__c FROM AQP_PDR_Configuration__mdt WHERE DeveloperName = 'AQP_ConfigurazioneDefaultPDR'];
        //res.emailContact = c.Account.AQP_Email__c;
        res.emailContact = c.AQP_Email_Ricontatto__c;

        return res;
    }

    public class PdrInitWrapper {
        @AuraEnabled
        public List<Fattura__c> fatturePianoPdr { get; set; }
        @AuraEnabled
        public List<AQP_MaxRate_ModelloPDR__mdt> maxRateModelli { get; set; }
        @AuraEnabled
        public AQP_PDR_Configuration__mdt pdrConfig { get; set; }
        @AuraEnabled
        public String emailContact { get; set; }
    }

    /*
    @AuraEnabled(cacheable=false)
    public static String getCaseAccountEmail(String caseId) {
        Case caseRecord = [SELECT Account.AQP_Email__c FROM Case WHERE Id = :caseId LIMIT 1];
        
        return String.isNotBlank(caseRecord.Account?.AQP_Email__c) ? caseRecord.Account.AQP_Email__c : null;
    }
    */

    public static String createIdCallout(String ticketId) {
        String idCallout;
        Blob b = Crypto.GenerateAESKey(128);
        String h = EncodingUtil.ConvertTohex(b);
        idCallout = ticketId + h.substring(0, 10);
        return idCallout;
    }
}