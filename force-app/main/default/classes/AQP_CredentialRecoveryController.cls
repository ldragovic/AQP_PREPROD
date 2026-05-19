public without sharing class AQP_CredentialRecoveryController {
    @AuraEnabled
    public static String getPhoneByEmail(String email) {
        String phone;
        if (String.isBlank(email)) {
            throw new AuraHandledException('Email non valida.');
        }

        List<User> users = [SELECT Id, Phone FROM User WHERE Email = :email AND isActive = TRUE AND Profile.Name = 'AQP Portale Cliente Profile' LIMIT 1];

        /*
        if (users.isEmpty()) {
            throw new AuraHandledException('Nessun utente trovato con questo indirizzo email.');
        }
        
        User u = users[0];
        
        if (String.isBlank(u.Phone)) {
            throw new AuraHandledException('Nessun numero di telefono associato a questo utente.');
        }
         */

        if (users.size() > 0 && String.isNotBlank(users[0].Phone)) {
            phone = users[0].Phone;
        }

        return phone;
    }

    @AuraEnabled
    public static void updatePw(Map<String, Object> userInfo) {
        System.debug('In updatePW - credential recovery controller');
        try {
            String email = (String) userInfo.get('email');
            String password = (String) userInfo.get('password');

            if (String.isBlank(email) || String.isBlank(password)) {
                throw new AuraHandledException('Email o password mancanti.');
            }

            // Recupero l’utente attivo con quell’email e profilo
            User u = [
                SELECT Id, Email, IsActive
                FROM User
                WHERE Email = :email AND Profile.Name = 'AQP Portale Cliente Profile' AND IsActive = TRUE
                LIMIT 1
            ];

            Boolean result = aqpAdminSetPassword(u.Id, password);

            // Aggiorno la password
            //System.setPassword(u.Id, password); //commentare per test

            // Invio email di conferma reset password
            if (result) {
                sendEmailNotification(u.Id, 'AQP_RecoveryPasswordConfirmation');
                System.debug('Password aggiornata correttamente per utente: ' + u.Email);
            } else {
                System.debug('Aggiornamento della password non riuscito per: ' + u.Email);
                throw new AuraHandledException('Aggiornamento della password non riuscito');
            }
        } catch (QueryException qe) {
            System.debug('Nessun utente trovato: ' + qe.getMessage());
            throw new AuraHandledException('Nessun utente trovato con l\'email specificata.');
        } catch (Exception e) {
            System.debug('Errore durante la modifica della password utente: ' + e.getMessage() + ' - Line: ' + e.getLineNumber());

            String msg = e.getMessage();
            String userMsg;

            // Mapping errori
            if (msg.containsIgnoreCase('Your password cannot be reset at this time')) {
                userMsg = 'Non è possibile reimpostare la password prima di 24h dall\'ultima modifica. Riprova più tardi.';
            } else if (msg.containsIgnoreCase('invalid repeated password')) {
                userMsg = 'La nuova password non può essere uguale a una delle ultime utilizzate. Scegli una password diversa.';
            } else {
                userMsg = 'Errore durante la modifica della password utente. ' + msg;
            }

            throw new AuraHandledException(userMsg);

            //System.debug('Errore durante la modifica della password utente: ' + e.getMessage() + ' - Line: ' + e.getLineNumber());
            //throw new AuraHandledException('Errore durante la modifica della password utente: ' + e.getMessage());
        }
    }

    @AuraEnabled
    public static void retrieveEmail(Map<String, Object> userInfo) {
        System.debug('In retrieveEmail - START, dati ricevuti: ' + JSON.serialize(userInfo));

        if (userInfo == null) {
            throw new AuraHandledException('Dati insufficienti per il recupero email.');
        }

        String taxId = (String) userInfo.get('taxId');
        String taxIdBusiness = (String) userInfo.get('taxIdBusiness');
        String iva = (String) userInfo.get('iva');
        String profileType = (String) userInfo.get('profileType');

        String profileName = 'AQP Portale Cliente Profile';
        List<User> foundUser = new List<User>();

        //String accountRecType = getAccountRecordTypeDeveloperName(profileType);
        //String keyWeb = String.isNotBlank(iva) ? accountRecType + taxId + iva : accountRecType + taxId;
        Set<String> accountRecTypeSet = getAccountRecordTypeDeveloperName(profileType);

        //capire se ci possono essere più acRel con stessi dati, nel caso riportare la lista senza limit e verificare con IN per user
        //List<AccountContactRelation> acRel = [SELECT Id, ContactId, AccountId FROM AccountContactRelation WHERE Account.RecordType.DeveloperName IN :accountRecTypeSet AND (Contact.AQP_Codice_Fiscale__c = :taxId OR Contact.AQP_CF_numerico__c = :taxId) AND Contact.RecordType.DeveloperName = 'AQP_Persona_WEB' LIMIT 1];
        List<AccountContactRelation> acRel = [
            SELECT Id, ContactId, AccountId
            FROM AccountContactRelation
            WHERE Account.RecordType.DeveloperName IN :accountRecTypeSet AND Contact.AQP_Codice_Fiscale__c = :taxId AND Contact.AQP_CF_dell_account__c = :taxIdBusiness AND Contact.AQP_Partita_IVA__c = :iva AND Contact.RecordType.DeveloperName = 'AQP_Persona_WEB'
            LIMIT 1
        ];

        //<List> existingAccount = [SELECT Id FROM Account WHERE AQP_Key_WEB__c = :keyWeb AND RecordType.DeveloperName IN :accountRecTypeSet LIMIT 1];

        if (acRel.size() > 0) {
            foundUser = [
                SELECT Id, Email, Phone, ContactId, Contact.Account.AQP_Partita_IVA__c, Contact.Account.RecordType.DeveloperName
                FROM User
                WHERE IsActive = TRUE AND Profile.Name = :profileName AND ContactId = :acRel[0].ContactId
                LIMIT 1
            ];
        }
        /*
        if (acRel.size() > 0) {
            // CASO PERSONA FISICA o CONDOMINIO
            if (profileType == 'Persona Fisica' || profileType == 'Amm. di Condominio') {
                foundUser = [
                    SELECT Id, Email, Phone, ContactId
                    FROM User
                    WHERE IsActive = true
                    AND Profile.Name = :profileName
                    AND ContactId = :acRel[0].ContactId
                    LIMIT 1
                    ];
            }
            // CASO IMPRESA o P.A.
            else if (profileType == 'Impresa' || profileType == 'P.A.') {
                foundUser = [
                    SELECT Id, Email, Phone, ContactId,
                        Contact.Account.AQP_Partita_IVA__c,
                        Contact.Account.RecordType.DeveloperName
                    FROM User
                    WHERE IsActive = true
                    AND Profile.Name = :profileName
                    AND ContactId = :acRel[0].ContactId
                    AND Contact.AQP_Partita_IVA__c = :iva
                    LIMIT 1
                    ];
            }
        }
         */

        /*
        // CASO PERSONA FISICA o CONDOMINIO
        if (profileType == 'Persona Fisica' || profileType == 'Amm. di Condominio') {
            foundUser = [
                SELECT Id, Email, Phone, ContactId
                FROM User
                WHERE IsActive = true
                AND Profile.Name = :profileName
                AND Contact.AQP_Codice_Fiscale__c = :taxId
                AND Contact.RecordType.DeveloperName = 'AQP_Persona_WEB'
                AND Contact.Account.RecordType.DeveloperName = :accountRecType
                LIMIT 1
            ];
        }
        else if (profileType == 'Impresa' || profileType == 'P.A.') {
            foundUser = [
                SELECT Id, Email, Phone, ContactId,
                       Contact.Account.AQP_Partita_IVA__c,
                       Contact.Account.RecordType.DeveloperName
                FROM User
                WHERE IsActive = true
                AND Profile.Name = :profileName
                AND Contact.Account.AQP_Codice_Fiscale__c = :taxId
                AND Contact.RecordType.DeveloperName = 'AQP_Persona_WEB'
                AND Contact.Account.AQP_Partita_IVA__c = :iva
                AND Contact.Account.RecordType.DeveloperName = :accountRecType
                LIMIT 1
            ];
        }
         */

        if (foundUser.size() == 0) {
            throw new AuraHandledException('Nessun utente trovato con i dati forniti.\nAssicurati di aver inserito gli stessi dati fiscali che hai utilizzato in fase di registrazione');
        }

        // Invio SMS con l’email (esempio, da adattare al tuo servizio)
        if (String.isBlank(foundUser[0].Phone)) {
            throw new AuraHandledException('Numero di telefono non presente sull\'utente trovato.');
        }

        String message = 'L\'indirizzo email associato al tuo account è: ' + foundUser[0].Email;

        //logica invio SMS START
        Map<String, Object> inputs = buildSmsInputsForEmailRecovery(foundUser[0].Phone, message);
        String flowName = 'AQP_sendOTP_Email_SMS';
        Flow.Interview myFlow = Flow.Interview.createInterview(flowName, inputs);
        myFlow.start();
        String returnValue = String.valueOf(myFlow.getVariableValue('checkFlowExecution'));
        //logica invio SMS END
        

        //BACKUP INVIO COMUNICAZIONI SE WS NON FUNZIONA
       /* AQP_Comunicazioni__c com = new AQP_Comunicazioni__c();
        com.AQP_Body__c = message;
        com.AQP_Stato__c = 'Da Inviare';
        com.RecordTypeId = AQP_Constants.COMUNICAZIONI_SMS_RECORDTYPEID;
        com.AQP_EmailTo__c = foundUser[0].Phone;
        insert com;*/

        System.debug('SMS inviato a ' + foundUser[0].Phone + ' con messaggio: ' + message);

        // Invio email di conferma recupero credenziali
        //RM 18/02/2026 RIMOSSO METODO INUTILE
        //sendEmailNotification(foundUser[0].Id, 'AQP_CredentialRecoveryNotification');

        //System.debug('Email inviata all\'utente per conferma recupero credenziali.');
    }

    /*
    public class InfoDataWrapper {
        @AuraEnabled public String taxId;       // codice fiscale
        @AuraEnabled public String iva;         // partita IVA
        @AuraEnabled public String profileType; // Persona Fisica, Impresa, Condominio, PA
    }
    
    private static String getAccountRecordTypeDeveloperName(String accountType) {
        switch on accountType {
            when 'Persona Fisica' { return 'AQP_Persona_Fisica_WEB'; }
            when 'Impresa'        { return 'AQP_Impresa_WEB'; }
            when 'Amm. di Condominio'     { return 'AQP_Condominio_WEB'; }
            when 'P.A.'             { return 'AQP_PA_WEB'; }
            when else {
                throw new AuraHandledException('Tipo account non gestito: ' + accountType);
            }
        }
    }
     */

    private static void sendEmailNotification(Id userId, String templateDeveloperName) {
        try {
            User u = [SELECT Id, ContactId FROM User WHERE Id = :userId LIMIT 1];
            AQP_PC_ProcessiController.Comunicazione comunicazione = AQP_PC_ProcessiController.mergeFieldEmailTemplate(templateDeveloperName, null, u.ContactId);

            Map<String, Object> parMap = new Map<String, Object>();
            parMap.put('isAlert', false);
            parMap.put('recordId', userId);
            parMap.put('subject', comunicazione.subject);
            parMap.put('bodyEmail', comunicazione.body);
            parMap.put('emailApi', 'Email');
            AQP_PC_AdminOperationsClient.call('send_email', parMap);

            //   System.debug('Email inviata con template: ' + templateDeveloperName + ' a: ' + u.Email);
        } catch (Exception e) {
            System.debug('Errore invio email (' + templateDeveloperName + '): ' + e.getMessage());
            throw new AuraHandledException('Errore di invio email: ' + e.getMessage());
        }
    }

    @TestVisible
    private static Set<String> getAccountRecordTypeDeveloperName(String accountType) {
        switch on accountType {
            when 'Persona Fisica' {
                return new Set<String>{ 'AQP_Persona_Fisica_WEB', 'AQP_Privato' };
            }
            when 'Impresa' {
                return new Set<String>{ 'AQP_Impresa_WEB', 'AQP_Impresa' };
            }
            when 'Amm. di Condominio' {
                return new Set<String>{ 'AQP_Condominio_WEB', 'AQP_Condominio' };
            }
            when 'P.A.' {
                return new Set<String>{ 'AQP_PA_WEB', 'AQP_PA' };
            }
            when else {
                throw new AuraHandledException('Tipo account non gestito: ' + accountType);
            }
        }
    }

    public static Boolean aqpAdminSetPassword(String userId, String userPw) {
        String methodName = 'set_password';
        AQP_PC_AdminOperationsClient.InputPayload inputPay = new AQP_PC_AdminOperationsClient.InputPayload();
        inputPay.methodName = methodName;
        Map<String, Object> parMap = new Map<String, Object>();
        parMap.put('userId', userId);
        parMap.put('userPw', userPw);
        inputPay.params = parMap;

        Map<String, Object> returnMap = (Map<String, Object>) AQP_PC_AdminOperationsClient.call(methodName, parMap);
        system.debug('MAPPINA: ' + returnMap);
        Map<String, Object> dataMap = (Map<String, Object>) returnMap.get('data');
        Boolean result = (Boolean) dataMap.get('operationSuccess');
        return result;
    }

    @TestVisible
    private static Map<String, Object> buildSmsInputsForEmailRecovery(String phone, String message) {
        Map<String, Object> inputs = new Map<String, Object>();
        List<String> inputsFromFE = new List<String>{ 'isSMS', phone };
        String sendEmailOrSMS = inputsFromFE.get(0);
        if (sendEmailOrSMS.equalsIgnoreCase('isEmail')) {
            inputs.put('isEmailFromApex', true);
            inputs.put('isSMSFromApex', false);
        } else if (sendEmailOrSMS.equalsIgnoreCase('isSMS')) {
            inputs.put('isEmailFromApex', false);
            inputs.put('isSMSFromApex', true);
        }
        inputs.put('recipientAddressFromApex', inputsFromFE.get(1));
        inputs.put('testoDaInviareInput', message);
        return inputs;
    }
}