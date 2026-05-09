public without sharing class AQP_PC_BollettaMailController {

    private static final String TASS_COD_ATTIVAZIONE    = '502';
    private static final String TASS_COD_DISATTIVAZIONE = '503';

    @TestVisible
    public class CaAction {
        @AuraEnabled public String CA { get; set; }           // obbligatorio
        @AuraEnabled public String Azione { get; set; }       // "A" / "D" - obbligatorio
        @AuraEnabled public String CanaleAzione { get; set; } // "Email" / "SMS" / "Email_SMS" - obbligatorio
    }

    @TestVisible
    public class BpResult {
        @AuraEnabled public String BP { get; set; }
        @AuraEnabled public String Azione { get; set; }
        @AuraEnabled public String Email { get; set; }
        @AuraEnabled public String Cellulare { get; set; }
        @AuraEnabled public Boolean Success { get; set; }
        @AuraEnabled public String Message { get; set; }
    }

    @TestVisible
    public class CaResult {
        @AuraEnabled public String CA { get; set; }
        @AuraEnabled public String Azione { get; set; }
        @AuraEnabled public String CanaleAzione { get; set; }
        @AuraEnabled public Boolean Success { get; set; }
        @AuraEnabled public String Message { get; set; }
    }

    @TestVisible
    public class ResponseWrapper {
        @AuraEnabled public Boolean Esito { get; set; }
        @AuraEnabled public BpResult Object_BpResult { get; set; }
        @AuraEnabled public List<CaResult> Array_CaResults { get; set; }
    }
    
    public static Boolean aggiornaBP = false;
    
    @AuraEnabled
    public static ResponseWrapper attivazioneBollettaMail(List<Id> numContratti, String phone, String email) {
        if (numContratti == null || numContratti.isEmpty()) {
            throw new AuraHandledException('Selezionare almeno un contratto.');
        }
        System.debug('***CONTRATTI***' + numContratti);
        System.debug('***PHONE***' + phone);
        System.debug('***EMAIL***' + email);

        // Recupero contratti e dati necessari per BP e CA
        List<Contract> ctrs = [
            SELECT Id,
                   AccountId,
                   Account.Name,
                   Account.AQP_Conto_Contrattuale__c,
                   Account.AQP_Stato_BollettaMail__c,
                   Account.AQP_Cellulare_BollettaMail__c,
                   Account.AQP_Email_BollettaMail__c,
                   AQP_CustomerAccount__c,
                   AQP_CustomerAccount__r.AQP_Business_Partner__c
            FROM Contract
            WHERE Id IN :numContratti
        ];

        if (ctrs.isEmpty()) {
            throw new AuraHandledException('Selezionare almeno un contratto.');
        }

        // BP: lo recupero dal Customer Account del primo contratto
        String bpCode = ctrs[0].AQP_CustomerAccount__r != null
            ? ctrs[0].AQP_CustomerAccount__r.AQP_Business_Partner__c
            : null;

        if (String.isBlank(bpCode)) {
            throw new AuraHandledException('Impossibile recuperare il Business Partner associato ai contratti selezionati.');
        }

        Boolean hasEmail = String.isNotBlank(email);
        Boolean hasPhone = String.isNotBlank(phone);
        if (!hasEmail && !hasPhone) {
            throw new AuraHandledException('E\' obbligatorio valorizzare almeno uno tra Email e Cellulare.');
        }

        String canale;
        if (hasEmail && hasPhone) {
            canale = 'Email_SMS';
        } else if (hasEmail) {
            canale = 'Email';
        } else {
            canale = 'SMS';
        }

        // Costruzione lista CA da passare al servizio
        List<CaAction> caList = new List<CaAction>();
        for (Contract c : ctrs) {
            CaAction ca = new CaAction();
            // Se il codice CA “vero” è il Name, sostituisci con c.Account.Name
            ca.CA           = c.Account.AQP_Conto_Contrattuale__c;
            ca.Azione       = 'A';
            ca.CanaleAzione = canale;
            caList.add(ca);
        }

        // Callout a Mule
        ResponseWrapper resp = callBollettaMail(
            aggiornaBP,
            bpCode,
            email,
            phone,
            'A',
            caList
        );

        // Aggiornamento locale SOLO per i CA con Success = true
        if (resp != null && resp.Array_CaResults != null) {
            Map<String, Boolean> successByCa = new Map<String, Boolean>();
            for (CaResult r : resp.Array_CaResults) {
                if (r != null && String.isNotBlank(r.CA)) {
                    successByCa.put(r.CA.trim(), r.Success == true);
                }
            }

            if (!successByCa.isEmpty()) {
                List<Account> billingToUpdate = new List<Account>();
                for (Contract c : ctrs) {
                    String caCode = c.Account.AQP_Conto_Contrattuale__c;
                    if (String.isNotBlank(caCode) && successByCa.get(caCode) == true) {
                        Account a = new Account();
                        a.Id = c.AccountId;
                        a.AQP_Stato_BollettaMail__c    = 'Attivo';
                        a.AQP_Cellulare_BollettaMail__c = phone;
                        a.AQP_Email_BollettaMail__c     = email;
                        if (hasEmail && hasPhone) {
                            a.AQP_Canale_BollettaMail__c = 'Email;SMS';
                        } else if (hasEmail) {
                            a.AQP_Canale_BollettaMail__c = 'Email';
                        } else {
                            a.AQP_Canale_BollettaMail__c = 'SMS';
                        }
                        billingToUpdate.add(a);
                    }
                }
                if (!billingToUpdate.isEmpty()) {
                    update billingToUpdate;
                }
            }

            createMonitoringCasesFromResponse(resp);
        }

        return resp;
    }

    /**
     * Disattivazione BollettaMail
     * @param numContratti lista di Id Contract selezionati nel LWC
     */
    @AuraEnabled
    public static ResponseWrapper disattivazioneBollettaMail(List<Id> numContratti) {
        if (numContratti == null || numContratti.isEmpty()) {
            throw new AuraHandledException('Selezionare almeno un contratto.');
        }

        List<Contract> ctrs = [
            SELECT Id,
                   AccountId,
                   Account.Name,
                   Account.AQP_Conto_Contrattuale__c,
                   AQP_CustomerAccount__c,
                   AQP_CustomerAccount__r.AQP_Business_Partner__c
            FROM Contract
            WHERE Id IN :numContratti
        ];

        if (ctrs.isEmpty()) {
            throw new AuraHandledException('Selezionare almeno un contratto.');
        }

        String bpCode = ctrs[0].AQP_CustomerAccount__r != null
            ? ctrs[0].AQP_CustomerAccount__r.AQP_Business_Partner__c
            : null;

        if (String.isBlank(bpCode)) {
            throw new AuraHandledException('Impossibile recuperare il Business Partner associato ai contratti selezionati.');
        }

        // Per disattivazione non interessa Email/Cellulare a livello di callout
        List<CaAction> caList = new List<CaAction>();
        for (Contract c : ctrs) {
            CaAction ca = new CaAction();
            ca.CA           = c.Account.AQP_Conto_Contrattuale__c;
            ca.Azione       = 'D';
            ca.CanaleAzione = 'Email_SMS'; // o un valore concordato col servizio per "disattiva tutto"
            caList.add(ca);
        }

        // Di solito su disattivazione non serve AggiornaBP
        Boolean aggiornaBP = false;

        ResponseWrapper resp = callBollettaMail(
            aggiornaBP,
            bpCode,
            null,
            null,
            'D',
            caList
        );

        if (resp != null && resp.Array_CaResults != null) {
            Map<String, Boolean> successByCa = new Map<String, Boolean>();
            for (CaResult r : resp.Array_CaResults) {
                if (r != null && String.isNotBlank(r.CA)) {
                    successByCa.put(r.CA.trim(), r.Success == true);
                }
            }

            if (!successByCa.isEmpty()) {
                List<Account> billingToUpdate = new List<Account>();
                for (Contract c : ctrs) {
                    String caCode = c.Account.AQP_Conto_Contrattuale__c;
                    if (String.isNotBlank(caCode) && successByCa.get(caCode) == true) {
                        Account a = new Account();
                        a.Id = c.AccountId;
                        a.AQP_Stato_BollettaMail__c    = 'Disattivo';
                        a.AQP_Cellulare_BollettaMail__c = '';
                        a.AQP_Email_BollettaMail__c     = '';
                        a.AQP_Canale_BollettaMail__c    = '';
                        billingToUpdate.add(a);
                    }
                }
                if (!billingToUpdate.isEmpty()) {
                    update billingToUpdate;
                }
            }

            createMonitoringCasesFromResponse(resp);
        }

        return resp;
    }

    // -----------------------------
    // CALL OUT VERSO MULE
    // -----------------------------
    @TestVisible
    private static ResponseWrapper callBollettaMail(
        Boolean AggiornaBP,
        String BP,
        String Email,
        String Cellulare,
        String Azione,
        List<CaAction> Array_CA
    ) {
        String requestJson = null;
        HttpResponse res;
        Integer statusCode;
        String statusText;
        String resBody;

        try {
            Map<String, Object> payload = new Map<String, Object>{
                'AggiornaBP' => AggiornaBP,
                'BP'         => BP,
                'Email'      => Email,
                'Cellulare'  => Cellulare,
                'Azione'     => Azione
            };

            List<Object> caList = new List<Object>();
            if (Array_CA != null) {
                for (CaAction ca : Array_CA) {
                    caList.add(new Map<String, Object>{
                        'CA'           => ca.CA,
                        'Azione'       => ca.Azione,
                        'CanaleAzione' => ca.CanaleAzione
                    });
                }
            }
            payload.put('Array_CA', caList);

            requestJson = JSON.serialize(payload);

            HttpRequest req = new HttpRequest();
            req.setEndpoint('callout:AQP_MuleSoft/api/BollettaMail');
            req.setMethod('POST');
            req.setHeader('Content-Type', 'application/json');
            req.setBody(requestJson);
            req.setTimeout(60000);

            Http http = new Http();
            res = http.send(req);

            statusCode = res.getStatusCode();
            statusText = res.getStatus();
            resBody    = res.getBody();

            System.debug('REQUEST --> ' + requestJson);

            if (statusCode >= 200 && statusCode < 300) {
                ResponseWrapper parsed;
                try {
                    parsed = (ResponseWrapper) JSON.deserialize(resBody, ResponseWrapper.class);
                } catch (Exception ex) {
                    AQP_ErrorLogUtility.createErrorLog(
                        'AQP_PC_BollettaMailController',
                        'callBollettaMail - DESERIALIZE_ERR',
                        requestJson,
                        ex.getMessage(),
                        String.valueOf(ex.getLineNumber()),
                        'AQP_Log_RT',
                        resBody
                    );
                    // Questo sarà il messaggio che vedi nel toast
                    throw new AuraHandledException('Errore nella lettura della risposta del servizio BollettaMail.');
                }

                Boolean hasBpResult  = (parsed != null && parsed.Object_BpResult != null);
                Boolean hasCaResults = (parsed != null && parsed.Array_CaResults != null && !parsed.Array_CaResults.isEmpty());

                if (parsed == null || (!hasBpResult && !hasCaResults)) {
                    AQP_ErrorLogUtility.createErrorLog(
                        'AQP_PC_BollettaMailController',
                        'callBollettaMail',
                        requestJson,
                        'Struttura risposta non valida o vuota (parsed/Object_BpResult/Array_CaResults mancanti)',
                        '0',
                        'AQP_Log_RT',
                        resBody
                    );
                    throw new AuraHandledException('Risposta non valida dal servizio BollettaMail.');
                }

                if (parsed.Esito == true) {
                    // Tutto ok lato servizio
                    AQP_ErrorLogUtility.createErrorLog(
                        'AQP_PC_BollettaMailController',
                        'callBollettaMail',
                        requestJson,
                        '[RESPONSE_2XX_BUSINESS_OK ' + String.valueOf(statusCode) + ' ' + statusText + ']',
                        '0',
                        'AQP_Log_RT',
                        resBody
                    );
                } else {
                    // Esito false → parziale/KO lato servizio
                    String businessMsg = 'Business KO (Esito = false)';
                    if (parsed.Object_BpResult != null && String.isNotBlank(parsed.Object_BpResult.Message)) {
                        businessMsg += ' - BP Message: ' + parsed.Object_BpResult.Message;
                    }

                    AQP_ErrorLogUtility.createErrorLog(
                        'AQP_PC_BollettaMailController',
                        'callBollettaMail',
                        requestJson,
                        '[RESPONSE_2XX_BUSINESS_KO ' + String.valueOf(statusCode) + ' ' + statusText + '] ' + businessMsg,
                        '0',
                        'AQP_Log_RT',
                        resBody
                    );
                }
                return parsed;
            }

            String errMsg = 'HTTP ' + String.valueOf(statusCode) + ' - ' + statusText;
            AQP_ErrorLogUtility.createErrorLog(
                'AQP_PC_BollettaMailController',
                'callBollettaMail - RESPONSE_KO',
                requestJson,
                errMsg,
                '0',
                'AQP_Log_RT',
                resBody
            );
            throw new AuraHandledException(errMsg + ' | Body: ' + resBody);

        } catch (Exception e) {
            // Se è già un AuraHandledException, NON la spacchiamo:
            // la rilanciamo così com'è per non perdere il messaggio
            if (e instanceof AuraHandledException) {
                AuraHandledException ahe = (AuraHandledException) e;
                throw ahe;
            }

            AQP_ErrorLogUtility.createErrorLog(
                'AQP_PC_BollettaMailController',
                'callBollettaMail - REQUEST_ERROR',
                requestJson,
                e.getMessage(),
                String.valueOf(e.getLineNumber()),
                'AQP_Log_RT',
                null
            );
            throw new AuraHandledException('Errore tecnico nella chiamata al servizio BollettaMail.');
        }
    }

    // -----------------------------
    // CASE DI MONITORAGGIO
    // -----------------------------
    @TestVisible
    private static void createMonitoringCasesFromResponse(ResponseWrapper resp) {
        if (resp == null || resp.Array_CaResults == null || resp.Array_CaResults.isEmpty()) return;

        Set<String> caCodes = new Set<String>();
        for (CaResult r : resp.Array_CaResults) {
            if (r != null && r.Success == true && String.isNotBlank(r.CA)) {
                caCodes.add(r.CA.trim());
            }
        }
        if (caCodes.isEmpty()) return;

        // Recupero i contratti a partire dal codice CA
        List<Contract> contracts = [
            SELECT Id,
                   AQP_CustomerAccount__c,          // BP
                   AccountId,                        // Billing Account (CA)
                   Account.AQP_Conto_Contrattuale__c // Codice CA
            FROM Contract
            WHERE Account.AQP_Conto_Contrattuale__c IN :caCodes
        ];

        Map<String, Id> tassByCode = new Map<String, Id>();
        for (AQP_Tassonomia__c t : [
            SELECT Id, AQP_Codice__c
            FROM AQP_Tassonomia__c
            WHERE AQP_Codice__c IN :new Set<String>{ TASS_COD_ATTIVAZIONE, TASS_COD_DISATTIVAZIONE }
        ]) {
            tassByCode.put(t.AQP_Codice__c, t.Id);
        }
        Id tassAttBM    = tassByCode.get(TASS_COD_ATTIVAZIONE);
        Id tassDisattBM = tassByCode.get(TASS_COD_DISATTIVAZIONE);

        List<Case> toInsert = new List<Case>();

        for (Contract c : contracts) {
            CaResult matched = null;
            for (CaResult r : resp.Array_CaResults) {
                if (r != null && r.Success == true && r.CA == c.Account.AQP_Conto_Contrattuale__c) {
                    matched = r;
                    break;
                }
            }
            if (matched == null) continue;

            Boolean isAtt = (matched.Azione == 'A');

            Case cs = new Case();
            cs.Description = (isAtt
                ? 'Attivazione del servizio di BollettaMail per il CA ' + c.Account.AQP_Conto_Contrattuale__c
                : 'Disattivazione del servizio di BollettaMail per il CA ' + c.Account.AQP_Conto_Contrattuale__c);

            cs.AQP_Tassonomia__c     = isAtt ? tassAttBM : tassDisattBM;
            cs.Status                = 'Chiuso';
            cs.Origin                = 'WEB';
            cs.AQP_Contract__c       = c.Id;
            cs.AccountId             = c.AQP_CustomerAccount__c; // BP
            cs.AQP_BillingAccount__c = c.AccountId;              // CA
            cs.AQP_Step__c           = 1;

            toInsert.add(cs);
        }

        if (!toInsert.isEmpty()) {
            try {
                insert toInsert;
            } catch (DmlException dmle) {
                AQP_ErrorLogUtility.createErrorLog(
                    'AQP_PC_BollettaMailController',
                    'createMonitoringCasesFromResponse - DML_ERROR',
                    JSON.serialize(resp),
                    dmle.getMessage(),
                    String.valueOf(dmle.getLineNumber()),
                    'AQP_Log_RT',
                    null
                );
            }
        }
    }
}