/**
 * @description       :
 * @author            : s.piccinelli@almaviva.it
 * @group             :
 * @last modified on  : 11-04-2025
 * @last modified by  : s.piccinelli@almaviva.it
 **/
@RestResource(urlMapping='/PCAdminOperations')
global without sharing class AQP_PC_AdminOpertaionsEngine {
    global class InputParmasWrapper {
        public String methodName { get; set; }
        public Map<String, Object> params { get; set; }

        public InputParmasWrapper(String methodName, Map<String, Object> params) {
            this.methodName = methodName;
            this.params = params;
        }
    }

    global class OutputWrapper {
        public Boolean success;
        public String message;
        public Object data;
        public OutputWrapper(Boolean s, String m, Object d) {
            success = s;
            message = m;
            data = d;
        }
    }

    @HttpPost
    global static String doPost() {
        RestRequest req = RestContext.request;
        String body = req.requestBody.toString();

        Map<String, Object> data = (Map<String, Object>) JSON.deserializeUntyped(body);

        Object result;
        String methodSent = (String) data.get('methodName');
        switch on methodSent {
            when 'assign_case_to_queue' {
                Map<String, Object> paramUnwrap = (Map<String, Object>) data.get('params');
                String caseId = (String) paramUnwrap.get('caseId');
                String queueDevName = (String) paramUnwrap.get('queueName');
                result = assignCaseToQueue(caseId, queueDevName);
            }
            when 'start_engine' {
                Map<String, Object> paramUnwrap = (Map<String, Object>) data.get('params');
                String caseId = (String) paramUnwrap.get('caseId');
                result = startEngine(caseId);
            }
            when 'start_engine_from_step' {
                Map<String, Object> paramUnwrap = (Map<String, Object>) data.get('params');
                String caseId = (String) paramUnwrap.get('caseId');
                String fase = (String) paramUnwrap.get('fase');
                String ordineOp = (String) paramUnwrap.get('ordineOperazione');
                String faseSucc = (String) paramUnwrap.get('faseSucc');
                String ordineOpSucc = (String) paramUnwrap.get('ordineOperazioneSucc');
                result = startEngineFromStep(caseId, fase, ordineOp, faseSucc, ordineOpSucc);
            }
            when 'start_engine_from_step_auto' {
                Map<String, Object> paramUnwrap = (Map<String, Object>) data.get('params');
                String caseId = (String) paramUnwrap.get('caseId');
                String fase = (String) paramUnwrap.get('fase');
                String ordineOp = (String) paramUnwrap.get('ordineOperazione');
                result = startEngineFromStepAutomatico(caseId, fase, ordineOp);
            }
            when 'set_password' {
                Map<String, Object> paramUnwrap = (Map<String, Object>) data.get('params');
                String userId = (String) paramUnwrap.get('userId');
                String userPw = (String) paramUnwrap.get('userPw');
                result = setPw(userId, userPw);
            }
            when 'update_user_email' {
                Map<String, Object> paramUnwrap = (Map<String, Object>) data.get('params');
                String userId = (String) paramUnwrap.get('userId');
                String userEmail = (String) paramUnwrap.get('userEmail');
                result = updateUserEmail(userId, userEmail);
            }
            when 'update_user_admin' {
                Map<String, Object> paramUnwrap = (Map<String, Object>) data.get('params');
                String userId = (String) paramUnwrap.get('userId');
                String firstName = (String) paramUnwrap.get('firstName');
                String lastName = (String) paramUnwrap.get('lastName');
                result = updateUserAdmin(userId, firstName, lastName);
            }
            when 'reactivate_user_admin' {
                Map<String, Object> paramUnwrap = (Map<String, Object>) data.get('params');
                String userId = (String) paramUnwrap.get('userId');
                result = reactivateUserAdmin(userId);
            }
            when 'deactivate_user_admin' {
                Map<String, Object> paramUnwrap = (Map<String, Object>) data.get('params');
                String userId = (String) paramUnwrap.get('userId');
                String token = (String) paramUnwrap.get('token');
                String deactivationDate = (String) paramUnwrap.get('deactivationDate');
                String reactivationExpiration = (String) paramUnwrap.get('reactivationExpiration');
                result = deactivateUserAdmin(userId, token, deactivationDate, reactivationExpiration);
            }
            when 'insert_account' {
                Map<String, Object> paramUnwrap = (Map<String, Object>) data.get('params');
                System.debug('paramUnwrap: ' + paramUnwrap);
                //result = insertAccount((Account) paramUnwrap.get('account'));
                result = insertAccount((Account) JSON.deserialize(JSON.serialize(paramUnwrap.get('account')), Account.class));
            }
            when 'insert_account_with_premise' {
                Map<String, Object> paramUnwrap = (Map<String, Object>) data.get('params');
                System.debug('PARAM_ ' + Json.serializePretty(paramUnwrap));
                Account acc = (Account) JSON.deserialize(JSON.serialize(paramUnwrap.get('account')), Account.class);
                vlocity_cmt__Premises__c prem = (vlocity_cmt__Premises__c) JSON.deserialize(JSON.serialize(paramUnwrap.get('premise')), vlocity_cmt__Premises__c.class);
                result = insertAccountWithPremise(prem, acc);
            }
            when 'update_account' {
                Map<String, Object> paramUnwrap = (Map<String, Object>) data.get('params');
                System.debug('PARAM_ ' + Json.serializePretty(paramUnwrap));
                Account acc = (Account) JSON.deserialize(JSON.serialize(paramUnwrap.get('account')), Account.class);
                result = updateAccount(acc);
            }
            when 'update_account_with_premise' {
                Map<String, Object> paramUnwrap = (Map<String, Object>) data.get('params');
                System.debug('PARAM_ ' + Json.serializePretty(paramUnwrap));
                Account acc = (Account) JSON.deserialize(JSON.serialize(paramUnwrap.get('account')), Account.class);
                vlocity_cmt__Premises__c prem = (vlocity_cmt__Premises__c) JSON.deserialize(JSON.serialize(paramUnwrap.get('premise')), vlocity_cmt__Premises__c.class);
                result = updateAccountWithPremise(prem, acc);
            }
            when 'send_email' {
                Map<String, Object> paramUnwrap = (Map<String, Object>) data.get('params');
                String recordId = (String) paramUnwrap.get('recordId');
                String email = (String) paramUnwrap.get('email');
                string subject = (string) paramUnwrap.get('subject');
                string bodyEmail = (string) paramUnwrap.get('bodyEmail');
                Boolean isAlert = (Boolean) paramUnwrap.get('isAlert');
                string nameAlert = (string) paramUnwrap.get('nameAlert');
                string objAlert = (string) paramUnwrap.get('objAlert');
                string emailApi = (string) paramUnwrap.get('emailApi');
                AQP_OTP_GuestUserInfo__c otp = new AQP_OTP_GuestUserInfo__c();
                if (isAlert) {
                    otp = [SELECT id FROM AQP_OTP_GuestUserInfo__c WHERE Name = :objAlert LIMIT 1];
                }
                result = sendMail(recordId, subject, bodyEmail, email, isAlert, nameAlert, otp.Id, emailApi);
            }
            when 'unfreeze_bp_get_account' {
                Map<String, Object> paramUnwrap = (Map<String, Object>) data.get('params');
                String cfpiva = (String) paramUnwrap.get('cfpiva');
                String payload = (String) paramUnwrap.get('payload');
                result = unfreezeBusinessPartnerAndGetAccount(cfpiva, payload);
            }
            when 'insert_bp_and_ca' {
                Map<String, Object> paramUnwrap = (Map<String, Object>) data.get('params');
                String accountInputJson = (String) paramUnwrap.get('accountInputJson');
                result = insertBPAndCAAsAdmin(accountInputJson);
            }
            when 'insert_case_doc' {
                Map<String, Object> paramUnwrap = (Map<String, Object>) data.get('params');
                System.debug('paramUnwrap: ' + paramUnwrap);
                result = insertCaseDoc((String) paramUnwrap.get('allFieldJson'), (String) paramUnwrap.get('tassonomiaName'), (String) paramUnwrap.get('fileName'), (String) paramUnwrap.get('fileBody'));
            }
            when 'delete_pdr_invoice' {
                Map<String, Object> paramUnwrap = (Map<String, Object>) data.get('params');
                String caseId = (String) paramUnwrap.get('caseId');
                result = delInvoice(caseId);
            }
            when else {
                return JSON.serialize(new OutputWrapper(false, 'Unsupported methodName', null));
            }
        }

        return JSON.serialize(new OutputWrapper(true, 'OK', result));
    }

    public static Map<String, Object> insertAccount(Account acc) {
        if (acc.AQP_Key_WEB__c != null) {
            upsert acc AQP_Key_WEB__c;
        } else {
            insert acc;
        }
        return new Map<String, Object>{ 'operationSuccess' => true, 'accountId' => acc.Id };
    }

    public static Map<String, Object> updateAccount(Account acc) {
        update acc;
        return new Map<String, Object>{ 'operationSuccess' => true, 'accountId' => acc.Id };
    }

    public static Map<String, Object> disassociateBPDirect(User u, AccountContactRelation sourceACR, String bpCode, String profilo) {
        if (u == null || sourceACR == null || String.isBlank(bpCode) || String.isBlank(profilo)) {
            throw new AuraHandledException('Parametri di disassociazione non validi.');
        }

        if (u.ContactId == null) {
            throw new AuraHandledException('Il contatto associato all\'utente non è valorizzato.');
        }

        Id newDirectId;
        if (sourceACR.IsDirect) {
            List<AccountContactRelation> contactPrecedenteBPRelationList = [
                SELECT Id, IsDirect, ContactId, AccountId
                FROM AccountContactRelation
                WHERE ContactId = :u.ContactId AND AccountId != :sourceACR.AccountId
                ORDER BY IsDirect DESC, CreatedDate ASC
                LIMIT 1
            ];

            if (!contactPrecedenteBPRelationList.isEmpty()) {
                newDirectId = contactPrecedenteBPRelationList[0].AccountId;
            } else {
                newDirectId = restoreAccountWEBDirect(u, profilo);
            }
        }

        if (sourceACR.IsDirect && newDirectId != null) {
            update new Contact(Id = u.ContactId, AccountId = newDirectId);
        }

        delete sourceACR;

        List<User> userList = [SELECT Id FROM User WHERE ContactId = :sourceACR.ContactId LIMIT 1];
        if (!userList.isEmpty()) {
            AQP_AssociaBPController.callSendEmail(userList[0].Id, sourceACR.ContactId, bpCode);
        }

        return new Map<String, Object>{ 'operationSuccess' => true, 'accountId' => newDirectId, 'deletedAcrId' => sourceACR.Id };
    }

    private static Id restoreAccountWEBDirect(User u, String profilo) {
        Account acc = new Account();
        acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get(AQP_AssociaBPController.PROFILO_TO_RT_WEB.get(profilo)).getRecordTypeId();
        String keyWEBAccount = AQP_AssociaBPController.PROFILO_TO_RT_WEB.get(profilo) + '-' + u.Contact.AQP_Codice_Fiscale__c;

        if (profilo == 'Persona Fisica' || profilo == 'Condominio') {
            acc.AQP_Codice_Fiscale__c = u.Contact.AQP_Codice_Fiscale__c;
            acc.Name = u.Name;
            acc.AQP_Nome__c = u.FirstName;
            acc.AQP_Cognome__c = u.LastName;
            acc.AQP_Nazionalita__c = u.Contact.AQP_Nazionalita_account__c;
        } else {
            acc.AQP_Ragione_Sociale__c = u.Contact.AQP_Ragione_Sociale__c;
            acc.AQP_Partita_IVA__c = u.Contact.AQP_Partita_IVA__c;
            acc.AQP_Codice_Fiscale_Numerico__c = u.Contact.AQP_CF_dell_account__c;
            acc.Name = u.Name;
            acc.AQP_Nome__c = u.FirstName;
            acc.AQP_Cognome__c = u.LastName;
            acc.AQP_Nazionalita__c = u.Contact.AQP_Nazionalita_account__c;
            if (profilo == 'Impresa') {
                acc.AQP_Forma_Giuridica__c = u.Contact.AQP_Forma_Giuridica__c;
            }
        }

        acc.AQP_Key_WEB__c = keyWEBAccount;
        if (acc.AQP_Key_WEB__c != null) {
            upsert acc AQP_Key_WEB__c;
        } else {
            insert acc;
        }
        return acc.Id;
    }

    public static Map<String, Object> updateAccountWithPremise(vlocity_cmt__Premises__c prem, Account acc) {
        try {
            List<Account> bpAccount = [SELECT Id, vlocity_cmt__PremisesId__r.Name, vlocity_cmt__PremisesId__c FROM Account WHERE Id = :acc.Id];
            if (!bpAccount.isEmpty() && bpAccount[0].vlocity_cmt__PremisesId__c != null) {
                prem.Id = bpAccount[0].vlocity_cmt__PremisesId__c;
                update prem;
            } else {
                insert prem;
            }

            acc.vlocity_cmt__PremisesId__c = prem.Id;
            update acc;
            return new Map<String, Object>{ 'operationSuccess' => true, 'accountId' => acc.Id };
        } catch (Exception e) {
            return new Map<String, Object>{ 'operationSuccess' => false, 'ExceptionError' => e.getMessage() };
        }
    }

    public static String normalize(String value) {
        if (String.isBlank(value)) {
            return '';
        }
        value = value.toUpperCase();
        value = value.replaceAll('[ÁÀÂÃÄÅĀĂĄ]', 'A').replaceAll('[ÉÈÊËĒĖĘ]', 'E').replaceAll('[ÍÌÎÏĪĮİ]', 'I').replaceAll('[ÓÒÔÕÖŌŎŐ]', 'O').replaceAll('[ÚÙÛÜŪŬŮŰŲ]', 'U').replaceAll('[ÇĆĈĊČ]', 'C').replaceAll('[ÑŃŅŇ]', 'N').replaceAll('[ÝŸ]', 'Y');
        return value.trim();
    }

    public static Map<String, Object> insertAccountWithPremise(vlocity_cmt__Premises__c prem, Account acc) {
        List<AQP_Regioni_Estere__mdt> regEster = AQP_EseguiVolturaService.getAllMetadata();
        Map<String, String> mapCountry = new Map<String, String>();
        Map<String, String> mapProvince = new Map<String, String>();
        for (AQP_Regioni_Estere__mdt r_e : regEster) {
            String nomePaese = normalize(r_e.Nome_Paese__c);
            String nomeRegione = normalize(r_e.Nome_Regione__c);

            if (!mapCountry.containsKey(nomePaese)) {
                mapCountry.put(nomePaese, r_e.Sigla_Paese__c); // es. SPAGNA, ES
            }
            String key = nomePaese + '|' + nomeRegione;
            if (!mapProvince.containsKey(key)) {
                mapProvince.put(key, r_e.Sigla_Regione__c); // es. SPAGNABARCELLONA, 08
            }
        }
        //START FIX VOLTURA ESTERA
        if (prem.vlocity_cmt__Country__c != 'IT') {
            String nomePaese = normalize(prem.vlocity_cmt__Country__c);
            String nomeRegione = normalize(prem.vlocity_cmt__State__c);
            String key = nomePaese + '|' + nomeRegione;
            prem.vlocity_cmt__Country__c = mapProvince.get(key);
            prem.vlocity_cmt__State__c = mapCountry.get(nomePaese);
        }
        insert prem;
        acc.vlocity_cmt__PremisesId__c = prem.Id;
        insert acc;
        return new Map<String, Object>{ 'operationSuccess' => true, 'accountId' => acc.Id };
    }

    public static Map<String, Object> assignCaseToQueue(String caseId, String queueDevName) {
        if (String.isBlank(caseId) || String.isBlank(queueDevName)) {
            return new Map<String, Object>{ 'operationSuccess' => false };
        }

        Group q = [
            SELECT Id, DeveloperName, Type
            FROM Group
            WHERE DeveloperName = :queueDevName AND Type = 'Queue'
            LIMIT 1
        ];

        Case c = [SELECT Id, OwnerId FROM Case WHERE Id = :caseId LIMIT 1];
        c.OwnerId = q.Id;
        c.AQP_SkipTrigger__c = true;
        c.AQP_TechSkip__c = true;
        update c;

        return new Map<String, Object>{ 'caseId' => c.Id, 'newOwnerId' => c.OwnerId, 'ownerType' => 'Queue', 'queueDeveloperName' => q.DeveloperName, 'operationSuccess' => true };
    }

    public static Map<String, Object> startEngine(String caseId) {
        if (String.isBlank(caseId)) {
            return new Map<String, Object>{ 'operationSuccess' => false };
        }

        Map<String, Object> ipOptions = new Map<String, Object>();
        Map<String, Object> ipInput = new Map<String, Object>();

        String faseMotore = '1';
        String operazioneMotore = '1';
        ipInput.put('caseId', caseId);
        ipInput.put('FaseNuova', faseMotore);
        ipInput.put('OperazioneNuova', operazioneMotore);
        ipInput.put('CanaleIngresso', 'Compartimento Front Office'); //MMMM DA CAPIRE
        System.debug('creaCase - AQP_Motore_CasePosizionato');
        Map<String, Object> ipOutput = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService('AQP_Motore_CasePosizionato', ipInput, ipOptions);

        return new Map<String, Object>{ 'caseId' => caseId, 'FaseMotore' => faseMotore, 'OperazioneMotore' => operazioneMotore, 'operationSuccess' => true };
    }

    public static Map<String, Object> startEngineFromStep(String caseId, String fase, String ordineOp, string faseSucc, string ordineOpSucc) {
        if (String.isBlank(caseId)) {
            return new Map<String, Object>{ 'operationSuccess' => false };
        }

        Map<String, Object> ipOptions = new Map<String, Object>();
        Map<String, Object> ipInput = new Map<String, Object>();

        //ALLINEO IL TICKET A FASE ED OP
        Case c = new Case();
        c.Id = caseId;
        c.AQP_Fase__c = fase;
        c.AQP_OrdineOperazione__c = ordineOp;
        c.AQP_Fase_Successiva__c = faseSucc;
        c.AQP_Operazione_Successiva__c = ordineOpSucc;
        update c;

        ipInput.put('caseId', caseId);
        ipInput.put('FaseNuova', fase);
        ipInput.put('OperazioneNuova', ordineOp);
        ipInput.put('CanaleIngresso', 'Compartimento Front Office'); //MMMM DA CAPIRE
        System.debug('creaCase - AQP_Motore_CasePosizionato');
        Map<String, Object> ipOutput = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService('AQP_Motore_CasePosizionato', ipInput, ipOptions);

        return new Map<String, Object>{ 'caseId' => caseId, 'FaseMotore' => fase, 'OperazioneMotore' => ordineOp, 'operationSuccess' => true };
    }

    public static Map<String, Object> startEngineFromStepAutomatico(String caseId, String fase, String ordineOp) {
        if (String.isBlank(caseId)) {
            return new Map<String, Object>{ 'operationSuccess' => false };
        }

        Map<String, Object> ipOptions = new Map<String, Object>();
        Map<String, Object> ipInput = new Map<String, Object>();

        //ALLINEO IL TICKET A FASE ED OP
        Case c = new Case();
        c.Id = caseId;
        c.AQP_Fase__c = fase;
        c.AQP_OrdineOperazione__c = ordineOp;
        update c;

        ipInput.put('caseId', caseId);
        ipInput.put('FaseNuova', fase);
        ipInput.put('OperazioneNuova', ordineOp);
        ipInput.put('CanaleIngresso', 'Compartimento Front Office'); //MMMM DA CAPIRE
        System.debug('creaCase - AQP_Motore_CasePosizionato');
        Map<String, Object> ipOutput = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService('AQP_Motore_CasePosizionato', ipInput, ipOptions);

        ipOptions = new Map<String, Object>();
        ipInput = new Map<String, Object>();
        ipInput.put('caseId', caseId);
        ipOutput = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService('AQP_Motore_Operazione', ipInput, ipOptions);
        return new Map<String, Object>{ 'caseId' => caseId, 'FaseMotore' => fase, 'OperazioneMotore' => ordineOp, 'operationSuccess' => true };
    }

    public static Map<String, Object> setPw(String userId, String userPw) {
        if (String.isBlank(userId) || String.isBlank(userPw)) {
            return new Map<String, Object>{ 'operationSuccess' => false };
        }

        System.setPassword(userId, userPw);
        /*User u = [Select ContactId from User where Id=:userId];
        AQP_PC_ProcessiController.Comunicazione comunicazione = AQP_PC_ProcessiController.mergeFieldEmailTemplate('AQP_RecoveryPasswordConfirmation',null,u.ContactId);
        AQP_PC_AdminOpertaionsEngine.sendMail(userId, comunicazione.subject, comunicazione.body, null, false, null, null, 'Email');*/

        return new Map<String, Object>{ 'userId' => userId, 'operationSuccess' => true };
    }

    public static Map<String, Object> updateUserEmail(String userId, String userEmail) {
        if (String.isBlank(userId) || String.isBlank(userEmail)) {
            return new Map<String, Object>{ 'operationSuccess' => false, 'errorMessage' => Label.AQP_PC_Email_Update_Missing_Input };
        }
        try {
            User u = [SELECT Id, Email, Username FROM User WHERE Id = :userId LIMIT 1];
            List<User> existingUsers = [SELECT Id FROM User WHERE Profile.Name = 'AQP Portale Cliente Profile' AND IsActive = TRUE AND Email = :userEmail AND Id != :userId LIMIT 1];
            if (!existingUsers.isEmpty()) {
                return new Map<String, Object>{ 'operationSuccess' => false, 'errorMessage' => Label.AQP_PC_Email_Already_Used };
            }

            u.Email = userEmail;
            u.Username = userEmail + '.PCAQP';
            update u;

            return new Map<String, Object>{ 'userId' => userId, 'operationSuccess' => true };
        } catch (Exception e) {
            return new Map<String, Object>{ 'operationSuccess' => false, 'errorMessage' => e.getMessage() };
        }
    }

    public static Map<String, Object> updateUserAdmin(String userId, String firstName, String lastName) {
        if (String.isBlank(userId) || String.isBlank(firstName) || String.isBlank(lastName)) {
            return new Map<String, Object>{ 'operationSuccess' => false, 'errorMessage' => 'Missing input.' };
        }

        try {
            User u = [SELECT Id, FirstName, LastName FROM User WHERE Id = :userId LIMIT 1];
            u.FirstName = firstName;
            u.LastName = lastName;
            update u;

            return new Map<String, Object>{ 'operationSuccess' => true, 'userId' => u.Id, 'firstName' => u.FirstName, 'lastName' => u.LastName };
        } catch (Exception e) {
            return new Map<String, Object>{ 'operationSuccess' => false, 'errorMessage' => e.getMessage() };
        }
    }

    public static Map<String, Object> reactivateUserAdmin(String userId) {
        if (String.isBlank(userId)) {
            return new Map<String, Object>{ 'operationSuccess' => false, 'errorMessage' => 'Missing input.' };
        }
        try {
            User u = [
                SELECT Id, IsActive, AQP_PC_DeactivationDate__c, AQP_PC_ReactivationToken__c, AQP_PC_ReactivationExpiration__c
                FROM User
                WHERE Id = :userId
                LIMIT 1
            ];
            u.IsActive = true;
            u.AQP_PC_DeactivationDate__c = null;
            u.AQP_PC_ReactivationToken__c = null;
            u.AQP_PC_ReactivationExpiration__c = null;
            update u;

            return new Map<String, Object>{ 'operationSuccess' => true, 'userId' => u.Id, 'isActive' => u.IsActive };
        } catch (Exception e) {
            return new Map<String, Object>{ 'operationSuccess' => false, 'errorMessage' => e.getMessage() };
        }
    }

    public static Map<String, Object> deactivateUserAdmin(String userId, String token, String deactivationDate, String reactivationExpiration) {
        if (String.isBlank(userId) || String.isBlank(token) || String.isBlank(deactivationDate) || String.isBlank(reactivationExpiration)) {
            return new Map<String, Object>{ 'operationSuccess' => false, 'errorMessage' => 'Missing input.' };
        }
        try {
            User u = [
                SELECT Id, IsActive, AQP_PC_DeactivationDate__c, AQP_PC_ReactivationToken__c, AQP_PC_ReactivationExpiration__c
                FROM User
                WHERE Id = :userId
                LIMIT 1
            ];
            u.IsActive = false;
            u.AQP_PC_DeactivationDate__c = Date.valueOf(deactivationDate);
            u.AQP_PC_ReactivationToken__c = token;
            u.AQP_PC_ReactivationExpiration__c = Date.valueOf(reactivationExpiration);
            update u;

            return new Map<String, Object>{ 'operationSuccess' => true, 'userId' => u.Id, 'isActive' => u.IsActive };
        } catch (Exception e) {
            return new Map<String, Object>{ 'operationSuccess' => false, 'errorMessage' => e.getMessage() };
        }
    }

    public static Map<String, Object> sendMail(String recordId, String subject, String bodyEmail, string emailTo, Boolean isAlert, String nameAlert, String objAlert, string emailApi) {
        try {
            if (isAlert) {
                if (String.isBlank(nameAlert) || String.isBlank(objAlert)) {
                    return new Map<String, Object>{ 'operationSuccess' => false };
                } else {
                    Map<String, Object> params = new Map<String, Object>{
                        'recordId' => objAlert, //USER ID IN RAW O OBJ ALERT IN ALERT
                        'sendMode' => 'ALERT', //RAW O ALERT
                        'emailAlertDeveloperName' => nameAlert //TEMPLATE ALERT EMAIL
                    };
                    System.debug('PARAMS ALERT' + params.toString());
                    Flow.Interview.AQP_PC_Email_Engine flowRun = new Flow.Interview.AQP_PC_Email_Engine(params);
                    flowRun.start();
                }
            } else {
                if ((String.isBlank(recordId) && String.isBlank(emailTo)) || String.isBlank(subject) || String.isBlank(bodyEmail)) {
                    return new Map<String, Object>{ 'operationSuccess' => false };
                } else {
                    Map<String, Object> params = new Map<String, Object>{ 'recordId' => recordId, 'toEmail' => emailTo, 'subject' => subject, 'sendMode' => 'RAW', 'bodyPlain' => bodyEmail, 'useRecordEmailFieldApiName' => emailApi };
                    Flow.Interview.AQP_PC_Email_Engine flowRun = new Flow.Interview.AQP_PC_Email_Engine(params);
                    flowRun.start();
                }
            }

            return new Map<String, Object>{ 'esito' => 'OK', 'operationSuccess' => true };
        } catch (Exception e) {
            return new Map<String, Object>{ 'esito' => 'KO', 'errorMessage' => e.getMessage(), 'operationSuccess' => false };
        }
    }

    public static Map<String, Object> insertCaseDoc(String allFieldJson, String tassonomiaName, String fileName, String fileBody) {
        Case webCase = (Case) JSON.deserialize(allFieldJson, Case.class);
        System.debug('LWCR CASE :' + JSON.serializePretty(allFieldJson));

        Id aqpCaseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('AQP_Case').getRecordTypeId();
        webCase.recordTypeId = aqpCaseRecordTypeId;
        List<AQP_Tassonomia__c> tassonomiaList = [SELECT id FROM AQP_Tassonomia__c WHERE Name = :tassonomiaName];
        if (!tassonomiaList.isEmpty()) {
            webCase.AQP_Tassonomia__c = tassonomiaList[0].id;
        }

        //INVIO AL BACKOFFICE
        List<Group> groupList = [SELECT Id FROM Group WHERE DeveloperName = 'Compartimento_BackOffice' AND Type = 'Queue'];
        if (!groupList.isEmpty()) {
            webCase.OwnerId = groupList[0].Id;
        }

        insert webCase;
        if (String.isNotBlank(fileBody)) {
            System.debug('fileName: ' + fileName);
            System.debug('fileBody: ' + fileBody);

            // Creo nuovo file
            ContentVersion cv = new ContentVersion(Title = fileName, PathOnClient = fileName, VersionData = EncodingUtil.base64Decode(fileBody));
            insert cv;

            ContentVersion cvRetrieved = [
                SELECT Id, ContentDocumentId, ContentSize, VersionData
                FROM ContentVersion
                WHERE Id = :cv.Id
                LIMIT 1
            ];

            String contentDocumentId = cvRetrieved.ContentDocumentId;

            AQP_PC_Document_Checklist__mdt documentMdt = AQP_PC_Document_Checklist__mdt.getInstance('DOC_03_12');
            System.debug('documentMdt: ' + documentMdt);

            List<AQP_Checklist_Item__c> checkListItemList = new List<AQP_Checklist_Item__c>();
            AQP_Checklist_Item__c cItem = new AQP_Checklist_Item__c();
            cItem.AQP_Case__c = webCase.Id;
            //cItem.AQP_Codice_Documento__c = documentMdt.;
            cItem.AQP_IdTitolo__c = documentMdt?.AQP_Id_Titolo__c;
            cItem.AQP_IdClasse__c = documentMdt?.AQP_Id_Classe__c;
            cItem.AQP_Acquisito__c = true;
            cItem.AQP_Portale_Clienti__c = true;
            Date todayDate = Date.today();
            cItem.AQP_Data_ricezione_documento__c = todayDate;
            cItem.AQP_Nome_Documento__c = documentMdt?.AQP_Nome_Documento__c;
            checkListItemList.add(cItem);
            insert checkListItemList;

            List<ContentDocumentLink> contentLinkList = new List<ContentDocumentLink>();
            ContentDocumentLink cdlinkCase = new ContentDocumentLink(ContentDocumentId = contentDocumentId, LinkedEntityId = webCase.Id, ShareType = 'V', Visibility = 'AllUsers');
            contentLinkList.add(cdlinkCase);

            ContentDocumentLink cdlinkChecklist = new ContentDocumentLink(ContentDocumentId = contentDocumentId, LinkedEntityId = checkListItemList[0].Id, ShareType = 'V', Visibility = 'AllUsers');
            contentLinkList.add(cdlinkChecklist);
            insert contentLinkList;
        }

        AQP_PC_ProcessiController.insertAllegatiArco(webCase.Id);
        //AQP_PC_ProcessiController.aqpAdminCaseChangeOwner(webCase.Id); //future method
        //AQP_PC_ProcessiController.startAqpEngine(webCase.Id); //future method
        System.debug('SERIALIZE CASE :' + JSON.serializePretty(webCase));
        return new Map<String, Object>{ 'operationSuccess' => true, 'caseId' => webCase.Id };
    }

    public static Map<String, Object> delInvoice(String caseId) {
        if (String.isBlank(caseId)) {
            return new Map<String, Object>{ 'operationSuccess' => false };
        }

        AQP_FattureDaRateizzare.deleteFatturePdr(caseId);

        return new Map<String, Object>{ 'caseId' => caseId, 'operationSuccess' => true };
    }

    public static Map<String, Object> unfreezeBusinessPartnerAndGetAccount(String cfpiva, String payload) {
        if (String.isBlank(cfpiva)) {
            throw new AuraHandledException('Codice fiscale/partita IVA non valorizzato.');
        }
        if (String.isBlank(payload)) {
            throw new AuraHandledException('Payload UnfreezeBP non valorizzato.');
        }

        AQP_SAP_SynchIntegrazioni.getUnfreezeBPResponse response = (AQP_SAP_SynchIntegrazioni.getUnfreezeBPResponse) JSON.deserialize(payload, AQP_SAP_SynchIntegrazioni.getUnfreezeBPResponse.class);
        if (response == null || response.Status_Code != 'OK' || String.isBlank(response.BUT000_BUSINESS_PARTNER)) {
            throw new AuraHandledException('Errore durante UnfreezeBP.');
        }

        Id bpAccountId = AQP_SAP_SynchIntegrazioni.applyUnfreezeBusinessPartnerResponse(response, 'AQP_PC_AdminOpertaionsEngine.unfreezeBusinessPartnerAndGetAccount');
        if (bpAccountId == null) {
            throw new AuraHandledException('Unfreeze completato ma BP non trovato su Salesforce.');
        }

        return new Map<String, Object>{ 'operationSuccess' => true, 'accountId' => bpAccountId, 'sapBusinessPartner' => response.BUT000_BUSINESS_PARTNER, 'statusMessage' => response.Status_Message };
    }

    public static Map<String, Object> insertBPAndCAAsAdmin(String accountInputJson) {
        if (String.isBlank(accountInputJson)) {
            throw new AuraHandledException('Input creazione BP non valorizzato.');
        }

        Map<String, String> result = AQP_PC_WizardAnagraficaController.insertBPandCA(accountInputJson, false);
        String bpId = result != null ? result.get('IdBusinessPartner') : null;
        if (String.isBlank(bpId)) {
            throw new AuraHandledException('Errore in creazione BP.');
        }

        return new Map<String, Object>{ 'operationSuccess' => true, 'accountId' => bpId, 'rawResult' => result };
    }
}