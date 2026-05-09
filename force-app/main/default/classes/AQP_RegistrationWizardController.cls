public without sharing class AQP_RegistrationWizardController {
    
    
    @AuraEnabled
    public static List<AQP_Regioni_Estere__mdt> getNazionalita(){
        try {
            return [SELECT Id,Sigla_Paese__c, Sigla_Regione__c, Nome_Regione__c, Nome_Paese__c FROM AQP_Regioni_Estere__mdt Order by Nome_Paese__c];
        } catch (Exception e) {
            return new List<AQP_Regioni_Estere__mdt>();
        }
    }
    
    @AuraEnabled
    public static void createUserFromRegistration(Map<String, Object> registrationData) {
        Savepoint sp;
        try {
            // Parsing campi
            String accountType = (String) registrationData.get('accountType');
            String firstName = (String) registrationData.get('firstName');
            String lastName = (String) registrationData.get('lastName');
            String nazionalita = (String) registrationData.get('nationality');
            String codiceFiscale = (String) registrationData.get('codiceFiscale');
            String ragioneSociale = (String) registrationData.get('ragioneSociale');
            String codiceFiscaleBusiness = (String) registrationData.get('codiceFiscaleBusiness');
            String partitaIVA = (String) registrationData.get('partitaIVA');
            //String rappresentanteLegale = (String) registrationData.get('rappresentanteLegale');
            //String rappresentanteLegale = 'Rappresentante Legale';
            String nationalityBusiness = (String) registrationData.get('nationalityBusiness');
            String iscrizioneRegistro = (String) registrationData.get('iscrizioneRegistro');
            String numeroREA = (String) registrationData.get('numeroREA');
            String dataVisura = (String) registrationData.get('dataVisura');
            String formaGiuridica = (String) registrationData.get('formaGiuridica');
            String cameraCommercio = (String) registrationData.get('cameraCommercio');
            String email = (String) registrationData.get('email');
            String phone = (String) registrationData.get('phone');
            String password = (String) registrationData.get('password');
            //Boolean dataVerify = (Boolean) registrationData.get('dataVerify');
            String consenso1 = (String) registrationData.get('consenso1');
            String consenso2 = (String) registrationData.get('consenso2');
            String consenso3 = (String) registrationData.get('consenso3');
            Boolean dataVerify = true;
            Boolean presaVisione = true;
            
            /*
            firstName = capitalizeFirstLetter(firstName);
            lastName = capitalizeFirstLetter(lastName);
            
            if (String.isNotBlank(codiceFiscale)) {
                codiceFiscale = codiceFiscale.trim().toUpperCase();
            }
            if (String.isNotBlank(codiceFiscaleBusiness)) {
                codiceFiscaleBusiness = codiceFiscaleBusiness.trim().toUpperCase();
            }
            if (String.isNotBlank(ragioneSociale)) {
                ragioneSociale = ragioneSociale.trim().toUpperCase();
            }
             */
            
            if (String.isNotBlank(email)) {
                email = email.trim().toLowerCase();
            }
            
            
            System.debug('Object List: ' + registrationData);
            System.debug('accountType: ' + accountType);
            System.debug('codiceFiscale: ' + codiceFiscale);
            System.debug('partitaIVA: ' + partitaIVA);
            System.debug('email: ' + email);
            
            System.debug('firstName: ' + firstName);
            System.debug('lastName: ' + lastName);
            System.debug('nationality: ' + nazionalita);
            System.debug('ragioneSociale: ' + ragioneSociale);
            System.debug('codiceFiscaleBusiness: ' + codiceFiscaleBusiness);
            
            //System.debug('rappresentanteLegale: ' + rappresentanteLegale);
            System.debug('nationalityBusiness: ' + nationalityBusiness);
            System.debug('iscrizioneRegistro: ' + iscrizioneRegistro);
            System.debug('numeroREA: ' + numeroREA);
            System.debug('dataVisura: ' + dataVisura);
            
            System.debug('formaGiuridica: ' + formaGiuridica);
            System.debug('cameraCommercio: ' + cameraCommercio);
            System.debug('phone: ' + phone);
            System.debug('dataVerify: ' + dataVerify);
            System.debug('consenso1: ' + consenso1);
            System.debug('consenso2: ' + consenso2);
            System.debug('consenso3: ' + consenso3);
            
            // Validazione password
            if (!isValidPassword(password)) {
                throw new AuraHandledException('Password non conforme ai requisiti di sicurezza.');
            }
            
            // Controllo univocità Contact
            /*
            List<Contact> existingContacts = [SELECT Id FROM Contact WHERE AQP_Codice_Fiscale__c = :codiceFiscale OR email = :email LIMIT 1];
            
            if (!existingContacts.isEmpty()) {
                throw new AuraHandledException('Esiste già un contatto con questo Codice Fiscale.');
            }
             */
            
            // Controllo univocità Account
            /*
            List<Account> existingAccounts;
            if (accountType == 'Persona Fisica' || accountType == 'Condominio') {
                existingAccounts = [SELECT Id FROM Account WHERE AQP_Codice_Fiscale__c = :codiceFiscale LIMIT 1];
            } else {
                existingAccounts = [SELECT Id FROM Account WHERE AQP_Codice_Fiscale_P_iva__c = :codiceFiscaleBusiness OR AQP_Partita_IVA__c = :partitaIVA LIMIT 1];
            }
            
            if (!existingAccounts.isEmpty()) {
                throw new AuraHandledException('Esiste già un account con questi dati fiscali.');
            }
             */
            
            //Controllo univocità User per email o codice fiscale
            //List<User> existingUsers = [SELECT Id FROM User WHERE Profile.Name = 'AQP Portale Cliente Profile' AND isActive = true AND (Email = :email OR Contact.AQP_Codice_Fiscale__c = :codiceFiscale) LIMIT 1];
            
            //Controllo univocità User solo per email
            List<User> existingUsers = [SELECT Id FROM User WHERE Profile.Name = 'AQP Portale Cliente Profile' AND isActive = true AND Email = :email LIMIT 1];
            
            if (!existingUsers.isEmpty()) {
                throw new AuraHandledException('Esiste già una utenza con questi dati (email o codice fiscale) a sistema.');
            }
            
            // Creazione Account
            Account acc = new Account();
            acc.RecordTypeId = getRecordTypeId('Account', getAccountRecordTypeDeveloperName(accountType));
            //String keyWEBAccount = getAccountRecordTypeDeveloperName(accountType) + codiceFiscaleBusiness; //valutare utilizzo di un separatore (per esempio -)
            if (accountType == 'Persona Fisica' || accountType == 'Amm. di Condominio') {
                acc.Name = lastName + ' ' + firstName;
                acc.AQP_Email__c = email;
                acc.AQP_Nome__c = firstName;
                acc.AQP_Cognome__c = lastName;
                acc.AQP_Nazionalita__c = nationalityBusiness;
                acc.AQP_Codice_Fiscale__c = codiceFiscale;
            } else {
                acc.Name = ragioneSociale;
                acc.AQP_Email__c = email;
                acc.AQP_Nome__c = firstName;
                acc.AQP_Cognome__c = lastName;
                acc.AQP_Nazionalita__c = nationalityBusiness;
                acc.AQP_Codice_Fiscale__c = codiceFiscaleBusiness; //da valutare se usare cod. fiscale o cod. fiscale business
                
                acc.AQP_Ragione_Sociale__c = ragioneSociale;
                acc.AQP_Codice_Fiscale_P_iva__c = codiceFiscaleBusiness;
                acc.AQP_Partita_IVA__c = partitaIva;
                //acc.AQP_Data__Verify__s = dataVerify;
                if (accountType == 'Impresa') {
                    acc.AQP_Forma_Giuridica__c = formaGiuridica;
                }
            }
            String keyWEBAccount = getAccountRecordTypeDeveloperName(accountType) + acc.AQP_Codice_Fiscale__c; //valutare utilizzo di un separatore (per esempio -)
            if (String.isNotBlank(acc.AQP_Partita_IVA__c)) {
                keyWEBAccount = keyWEBAccount + acc.AQP_Partita_IVA__c;
            }
            acc.AQP_Key_WEB__c = keyWEBAccount;
            
            // Controllo univocità Account per AQP_Key_WEB__c
            List<Account> existingAccountsByKey = [SELECT Id FROM Account WHERE AQP_Key_WEB__c = :keyWEBAccount LIMIT 1];
            if (!existingAccountsByKey.isEmpty()) {
                throw new AuraHandledException('Esiste già una registrazione con questi dati fiscali (codice fiscale / partita IVA).');
            }
            
            sp = Database.setSavepoint();

            insert acc; //commentare per test
            System.debug('Inserimento Account: ' + acc);
            
            // Creazione Contact
            Contact c = new Contact();
            String keyWEBContact = acc.Id + getAccountRecordTypeDeveloperName(accountType) + codiceFiscale;
            c.FirstName = firstName;
            c.LastName = lastName;
            c.AQP_Nazionalita__c = nazionalita;
            c.AQP_Codice_Fiscale__c = codiceFiscale;
            c.Email = email;
            c.Phone = phone;
            c.AccountId = acc.Id; //aggiungere lookup diretta nonostante AccountContactRelation?
            c.RecordTypeId = getRecordTypeId('Contact', 'AQP_Persona_WEB');
            c.AQP_Consenso_Privacy_1__c = (consenso1 != null && consenso1.toLowerCase() == 'true') ? true : false;
            c.AQP_Consenso_Privacy_2__c = (consenso2 != null && consenso2.toLowerCase() == 'true') ? true : false;
            c.AQP_Consenso_Privacy_3__c = (consenso3 != null && consenso3.toLowerCase() == 'true') ? true : false;
            if (accountType == 'Impresa' || accountType == 'P.A.') {
                c.AQP_Ragione_Sociale__c = ragioneSociale;
                c.AQP_Partita_IVA__c = partitaIva;
                c.AQP_CF_dell_account__c = codiceFiscaleBusiness; //LDRAGO ribalto sul contact tutti i dati dell'account compreso il CF numerico
                c.AQP_Nazionalita_account__c = nationalityBusiness;
                if (accountType == 'Impresa') {
                    //c.AQP_InQualitaDi__c = rappresentanteLegale;
                    //c.AQP_Nazionalita_account__c = nationalityBusiness;
                    c.AQP_Iscr_Registro_Imprese__c = iscrizioneRegistro;
                    c.AQP_Numero_REA__c = numeroREA;
                    c.AQP_Data_Visura__c = Date.valueOf(dataVisura);
                    c.AQP_Forma_Giuridica__c = formaGiuridica;
                    c.AQP_Camera_Commercio__c = cameraCommercio;
                }
            }
            c.AQP_Key_WEB__c = keyWEBContact;
            //20251028 LDRAGO gestione data e versione privacy e consensi START
            Set<String> articleUrls = new Set<String>{
                System.Label.AQP_PC_InformativaPrivacy_ArticleName,
                System.Label.AQP_PC_consensoA_ArticleName,
                System.Label.AQP_PC_consensoB_ArticleName,
                System.Label.AQP_PC_consensoC_ArticleName
            };
            
            //system.debug('Nomi articoli --> '+articleUrls);
            List<Knowledge__kav> articles = [
                SELECT Id, Title, UrlName, VersionNumber, LastPublishedDate
                FROM Knowledge__kav
                WHERE PublishStatus = 'Online'
                AND UrlName IN :articleUrls
                AND Language = 'it'
            ];
            
            for (Knowledge__kav art : articles) {
                //system.debug('Nome articolo ciclato --> '+art.UrlName);
                if (art.UrlName == System.Label.AQP_PC_InformativaPrivacy_ArticleName) {
                    c.AQP_Versione_Privacy__c = String.valueOf(art.VersionNumber);
                    c.AQP_Data_Privacy__c = art.LastPublishedDate.date();
                } else if (art.UrlName == System.Label.AQP_PC_consensoA_ArticleName && c.AQP_Consenso_Privacy_1__c) {
                    c.AQP_Versione_Consenso_1__c = String.valueOf(art.VersionNumber);
                    c.AQP_Data_Consenso_1__c = art.LastPublishedDate.date();
                } else if (art.UrlName == System.Label.AQP_PC_consensoB_ArticleName && c.AQP_Consenso_Privacy_2__c) {
                    c.AQP_Versione_Consenso_2__c = String.valueOf(art.VersionNumber);
                    c.AQP_Data_Consenso_2__c = art.LastPublishedDate.date();
                } else if (art.UrlName == System.Label.AQP_PC_consensoC_ArticleName && c.AQP_Consenso_Privacy_3__c) {
                    c.AQP_Versione_Consenso_3__c = String.valueOf(art.VersionNumber);
                    c.AQP_Data_Consenso_3__c = art.LastPublishedDate.date();
                }
            }
            //20251028 LDRAGO gestione data e versione privacy e consensi END
            
            insert c;  //commentare per test
            System.debug('Inserimento Contact: ' + c);
            
            
            
            
            
            //commento la logica di AccountContactRelation
            /*
            // Capire i criteri di recupero dei matchinhAccounts per vedere se c'è condizione univoca
            //commentare le query dentro if se serve query unica riportata in seguito
            List<Account> matchingAccounts = new List<Account>();
            Set<String> allowedClasses = new Set<String>();
            if (accountType == 'Persona Fisica') {
                allowedClasses.add('Z010');
                //da commentare
                matchingAccounts = [
                    SELECT Id, AQP_Codice_Fiscale__c, AQP_Categoria__c
                    FROM Account
                    WHERE AQP_Categoria__c IN :allowedClasses
                    AND AQP_Codice_Fiscale__c = :codiceFiscale
                ];
                
            } else if (accountType == 'Impresa') {
                allowedClasses.addAll(new List<String>{'Z022', 'Z012', 'Z014'});
                //da commentare
                matchingAccounts = [
                    SELECT Id, AQP_Codice_Fiscale__c, AQP_Partita_IVA__c, AQP_Categoria__c
                    FROM Account
                    WHERE AQP_Categoria__c IN :allowedClasses
                    AND AQP_Codice_Fiscale__c = :codiceFiscale
                    AND AQP_Partita_IVA__c = :partitaIVA
                ];
                
                
            } else if (accountType == 'Condominio') {
                allowedClasses.addAll(new List<String>{'Z006', 'Z007', 'Z008', 'Z009'});
                //da commentare
                matchingAccounts = [
                    SELECT Id, AQP_Categoria__c
                    FROM Account
                    WHERE AQP_Categoria__c IN :allowedClasses
                ];
                
            } else if (accountType == 'PA') {
                allowedClasses.addAll(new List<String>{'Z001', 'Z002', 'Z003', 'Z004', 'Z005', 'Z013'});
                //da commentare
                matchingAccounts = [
                    SELECT Id, AQP_Categoria__c
                    FROM Account
                    WHERE AQP_Categoria__c IN :allowedClasses
                ];
                
            }
            
            //mantenere questa query o commentare se servono query con logiche specifiche
            matchingAccounts = [SELECT Id, AQP_Codice_Fiscale__c, AQP_Partita_IVA__c, AQP_Categoria__c
                    FROM Account
                    WHERE AQP_Categoria__c IN :allowedClasses
                    AND (AQP_Codice_Fiscale__c = :codiceFiscale OR AQP_Partita_IVA__c = :partitaIVA)];
            
            // Escludo Account già associati ad altri Contact Utente Web
            Set<Id> accountIds = new Set<Id>();
            for (Account acc : matchingAccounts) accountIds.add(acc.Id);
            
            // Cerco relazioni già esistenti
            Map<Id, List<AccountContactRelation>> existingRelationsMap = new Map<Id, List<AccountContactRelation>>();
            for (AccountContactRelation acr : [
                SELECT Id, AccountId, ContactId
                FROM AccountContactRelation
                WHERE AccountId IN :accountIds
            ]) {
                if (!existingRelationsMap.containsKey(acr.AccountId)) {
                    existingRelationsMap.put(acr.AccountId, new List<AccountContactRelation>());
                }
                existingRelationsMap.get(acr.AccountId).add(acr);
            }
            
            // Aggiungo record AccountContactRelation solo se l’Account non è già legato a un altro Contact
            List<AccountContactRelation> relationsToInsert = new List<AccountContactRelation>();
            for (Account acc : matchingAccounts) {
                if (!existingRelationsMap.containsKey(acc.Id)) {
                    AccountContactRelation newRel = new AccountContactRelation(
                        AccountId = acc.Id,
                    ContactId = c.Id,
                    IsActive = true,
                    Roles = 'Utente WEB'
                        );
                    relationsToInsert.add(newRel);
                }
            }
            
            if (!relationsToInsert.isEmpty()) {
                insert relationsToInsert;
            }
             */
            
            //questa relazione viene generata automaticamente con la lookup diretta sul Contact verso l'Account
            /*
            AccountContactRelation newRel = new AccountContactRelation();
            newRel.AccountId = acc.Id;
            newRel.ContactId = c.Id;
            newRel.IsActive = true;
            //newRel.Roles = 'Utente WEB';
            newRel.AQP_As__c = 'Titolare del contratto domestico'; //da valorizzare probabilmente in base al tipo di profilo utente
            insert newRel;
            System.debug('Inserimento AccountContactRelation: ' + newRel);
             */
            
            //commentare per test
            
            AccountContactRelation newRel = [SELECT Id, AQP_As__c FROM AccountContactRelation WHERE AccountId = :acc.Id AND ContactId = :c.Id LIMIT 1];
            if (accountType == 'Impresa') {
                newRel.AQP_As__c = 'Rappresentante Legale';
            } else if (accountType == 'Persona Fisica') {
                newRel.AQP_As__c = 'Titolare del contratto domestico';
            } else if (accountType == 'Amm. di Condominio') {
                newRel.AQP_As__c = 'Amm. di condominio';
            } else {
                newRel.AQP_As__c = 'Altro';
            }
            
            update newRel;
            
            
            // Creazione User
            User u = new User();
            u.Username = email + '.PCAQP';
            u.Email = email;
            u.Phone = phone;
            u.LastName = lastName;
            u.FirstName = firstName;
            u.Alias = (firstName != null ? firstName : 'user').substring(0,1) + lastName.substring(0, Math.min(4, lastName.length()));
            u.CommunityNickname = email.replace('@', '_');
            u.TimeZoneSidKey = 'Europe/Rome';
            u.LocaleSidKey = 'it_IT';
            u.EmailEncodingKey = 'UTF-8';
            u.LanguageLocaleKey = 'it';
            u.ProfileId = getProfileId();
            u.ContactId = c.Id;
            //insert u;
            //System.setPassword(u.Id, password);
            Id userId = Site.createExternalUser(u, acc.Id, password); //commentare per test
            System.debug('Inserimento User: ' + u);
            User userReg = [Select id, ContactId from User where Id=:userId];
            callSendEmail(userId, userReg.ContactId);
            
            
        } catch (Exception e) {
            if (sp != null) {
                Database.rollback(sp);
            }
            System.debug('Errore durante la creazione utente: ' + e.getMessage() + ' - Line: ' + e.getLineNumber());
            throw new AuraHandledException('Errore durante la creazione dell\'anagrafica: ' + e.getMessage());
        }
    }
    
    @Future(Callout=true)
    public static void callSendEmail(string userId, string contactId) {
        AQP_PC_ProcessiController.Comunicazione comunicazione = AQP_PC_ProcessiController.mergeFieldEmailTemplate('AQP_PC_New_Member_Email',null,contactId);
        Map<String, Object> parMap = new Map<String, Object>();
        parMap.put('isAlert', false);
        parMap.put('recordId', userId);
        parMap.put('subject', comunicazione.subject);
        parMap.put('bodyEmail', comunicazione.body);
        parMap.put('emailApi', 'Email');
        AQP_PC_AdminOperationsClient.call('send_email', parMap);
    }
    
    /*
    private static String capitalizeFirstLetter(String input) {
        if (String.isBlank(input)) return input;
        input = input.trim().toLowerCase();
        return input.substring(0,1).toUpperCase() + input.substring(1);
    }
     */
    
    private static Boolean isValidPassword(String password) {
        Pattern p = Pattern.compile('^(?=.*[a-z])(?=.*[A-Z])(?=.*\\d)(?=.*[\\W_]).{8,}$');
        Matcher m = p.matcher(password);
        return m.matches();
    }
    
    private static Id getRecordTypeId(String sObjectName, String recordTypeDeveloperName) {
        Map<String, Schema.RecordTypeInfo> rtMap = Schema.getGlobalDescribe().get(sObjectName).getDescribe().getRecordTypeInfosByDeveloperName();
        if (rtMap.containsKey(recordTypeDeveloperName)) {
            return rtMap.get(recordTypeDeveloperName).getRecordTypeId();
        }
        throw new AuraHandledException('RecordType non trovato: ' + recordTypeDeveloperName);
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
    
    private static Id getProfileId() {
        Profile p = [SELECT Id FROM Profile WHERE Name = 'AQP Portale Cliente Profile' LIMIT 1];
        return p.Id;
    }
    
    @AuraEnabled
    public static String checkCF(String cf, String firstName, String lastName) {
        String esito = '';
        try {
            esito = AQP_Codice_Fiscale_check.CheckFiscalCode(cf, firstName, lastName);
        } catch (Exception e) {
            system.debug('AQP_RegistrationWizardController.checkCF Exception ==> ' + e.getMessage());
            esito = e.getMessage();
        }
        return esito;
    }
    
    @AuraEnabled(cacheable=true)
    public static List<String> getLegalFormValues() {
        List<String> options = new List<String>();
        Schema.DescribeFieldResult fieldResult = Contact.AQP_Forma_Giuridica__c.getDescribe();
        List<Schema.PicklistEntry> picklistEntries = fieldResult.getPicklistValues();
        
        for (Schema.PicklistEntry entry : picklistEntries) {
            options.add(entry.getLabel());
        }
        return options;
    }
    
    @AuraEnabled(cacheable=false)
    public static Boolean checkExistingEmail(String email) {
        if (String.isBlank(email)) {
            throw new AuraHandledException('Email non specificata');
        }
        
        String usernameToCheck = email + '.PCAQP';
        
        List<User> existingUsers = [
            SELECT Id 
            FROM User 
            WHERE Username = :usernameToCheck 
            LIMIT 1
        ];
        
        return !existingUsers.isEmpty();
    }
    
    @AuraEnabled(cacheable=false)
    public static Boolean checkExistingFiscalData(String cf, String cfBusiness, String piva, String profilo) {
        //LDRAGO 20251103 aggiunto filtro sul RT dell'account START
        Map<String, String> PROFILO_TO_RT_WEB = new Map<String, String>{ 'Amm. di Condominio' => 'AQP_Condominio_WEB', 'Impresa' => 'AQP_Impresa_WEB', 'P.A.' => 'AQP_PA_WEB', 'Persona Fisica' => 'AQP_Persona_Fisica_WEB' };
        Map<String, String> PROFILO_TO_RT = new Map<String, String>{ 'Amm. di Condominio' => 'AQP_Condominio', 'Impresa' => 'AQP_Impresa', 'P.A.' => 'AQP_PA', 'Persona Fisica' => 'AQP_Persona_Fisica' };
        String accRTweb = PROFILO_TO_RT_WEB.get(profilo);
        String accRT = PROFILO_TO_RT.get(profilo);
        //LDRAGO 20251103 aggiunto filtro sul RT dell'account END

        // Data Richiesta: 20260409 - 20260409_Dettaglio_ISSUE_09042026.md - Item 58
        // Per P.A. con solo CF (senza P.IVA), non includere il filtro sulla Partita IVA
        List<Contact> existingContact;
        if (profilo == 'P.A.' && String.isBlank(piva)) {
            existingContact = [
                SELECT Id
                FROM Contact
                WHERE AQP_Codice_Fiscale__c = :cf AND AQP_CF_dell_account__c = :cfBusiness AND (Account.RecordType.DeveloperName = :accRTweb OR Account.RecordType.DeveloperName = :accRT)
                LIMIT 1
            ];
        } else {
            existingContact = [
                SELECT Id
                FROM Contact
                WHERE AQP_Codice_Fiscale__c = :cf AND AQP_CF_dell_account__c = :cfBusiness AND AQP_Partita_IVA__c = :piva AND (Account.RecordType.DeveloperName = :accRTweb OR Account.RecordType.DeveloperName = :accRT)
                LIMIT 1
            ];
        }

        return !existingContact.isEmpty();
    }
    
    /*
    @AuraEnabled
    public static String executeSendOTP(List<String> inputsFromFE) {
        String returnValue = 'false';
        System.debug('inputs from FE: ' + inputsFromFE);
        
        //if (inputsFromFE.size() == 3) {
            if (inputsFromFE.size() == 2) {
                try {
                    String sendEmailOrSMS = inputsFromFE.get(0); // "isEmail" o "isSMS"
                    //String otpNumber = inputsFromFE.get(1);      // codice OTP
                    String otpNumber = generaOTP();
                    String recipientAddress = inputsFromFE.get(1); // email o numero di telefono
                    //String recipientAddress = inputsFromFE.get(2); // email o numero di telefono
                    
                    System.debug('Tipo invio: ' + sendEmailOrSMS);
                    System.debug('OTP: ' + otpNumber);
                    System.debug('Destinatario: ' + recipientAddress);
                    
                    //INVIO DIRETTO
                    
                    if (sendEmailOrSMS.equalsIgnoreCase('isEmail')) {
                        // Esempio invio Email OTP
                        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                        mail.setToAddresses(new String[] { recipientAddress });
                        mail.setSubject('Il tuo codice OTP');
                        mail.setPlainTextBody('Il tuo codice di verifica è: ' + otpNumber);
                        //Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail }); //per test commento invio email
                        // Salvataggio OTP nel custom object
                        storeOTPInfo(recipientAddress, otpNumber);
                        returnValue = 'true';
                    }
                    else if (sendEmailOrSMS.equalsIgnoreCase('isSMS')) {
                        // Esempio invio SMS OTP
                        Boolean smsInviato = inviaSMS(recipientAddress, 'Il tuo codice OTP è: ' + otpNumber);
                        //returnValue = smsInviato ? 'true' : 'false';
                        if (smsInviato) {
                            storeOTPInfo(recipientAddress, otpNumber);
                            returnValue = 'true';
                        } else {
                            returnValue = 'false';
                        }
                    }
                    
                } catch (Exception e) {
                    returnValue = 'false';
                    System.debug('##Errore RegistrationWizardController.executeSendOTP => ' + e);
                    throw new AuraHandledException('Errore durante l\'invio OTP: ' + e.getMessage());
                }
            }
            return returnValue;
        }
        
        
        // Esempio metodo fittizio per invio SMS
        private static Boolean inviaSMS(String numero, String messaggio) {
            System.debug('Invio SMS a ' + numero + ' con testo: ' + messaggio);
            
            // Devo aggiungere logica per integrazione reale e invio sms
            
            return true; // Simulo invio riuscito
        }
        
        
        @AuraEnabled
        public static String storeOTPInfo(String riferimento, String otp) {
            try {
                // Cerco record già esistente
                List<AQP_OTP_GuestUserInfo__c> guestInfoList = [
                SELECT Id, Name, AQP_OTP__c, AQP_OTP_GenerationTime__c
                FROM AQP_OTP_GuestUserInfo__c
                WHERE Name = :riferimento
                LIMIT 1
            ];
                
                if (guestInfoList.size() > 0) {
                    guestInfoList[0].AQP_OTP__c = otp;
                    guestInfoList[0].AQP_OTP_GenerationTime__c = System.now();
                    update guestInfoList;
                    return 'updated';
                } else {
                    // Nessun record trovato → creazione nuovo
                    AQP_OTP_GuestUserInfo__c newGuestInfo = new AQP_OTP_GuestUserInfo__c();
                    newGuestInfo.Name = riferimento;
                    newGuestInfo.AQP_OTP__c = otp;
                    newGuestInfo.AQP_OTP_GenerationTime__c = System.now();
                    insert newGuestInfo;
                    return 'created';
                }
                
            } catch (Exception ex) {
                System.debug('Errore in storeOTPInfo: ' + ex.getMessage());
                return 'error';
            }
        }
         */
        
        @AuraEnabled
        public static List<Knowledge__kav> retrievePrivacyKnowledge() {
            Set<String> articleUrls = new Set<String>{
                System.Label.AQP_PC_InformativaPrivacy_ArticleName,
                System.Label.AQP_PC_consensoA_ArticleName,
                System.Label.AQP_PC_consensoB_ArticleName,
                System.Label.AQP_PC_consensoC_ArticleName
            };
            
            //system.debug('Nomi articoli --> '+articleUrls);
            List<Knowledge__kav> articles = [
            SELECT Id, Title, UrlName, VersionNumber, LastPublishedDate, AQP_Content__c
            FROM Knowledge__kav
            WHERE PublishStatus = 'Online'
            AND UrlName IN :articleUrls
            AND Language = 'it'
            ORDER BY UrlName ASC //da capire criteri per differenziare i consensi (chiave univoca?)
        ];
            
            return articles;
        }

        @AuraEnabled(cacheable=false)
        public static Boolean isUserLoggedIn() {
            // decommentare per experience builder - START
            /*
            String profileName = [SELECT Name FROM Profile WHERE Id = :UserInfo.getProfileId()].Name;
            System.debug('*ProfileName: ' + profileName);
            if (profileName == 'System Administrator' || profileName == 'Amministratore del sistema') {
                return false;
            }
            */
            // decommentare per experience builder - END
            return UserInfo.getUserType() != 'Guest';
        }

        @AuraEnabled(cacheable=true)
        public static Contact getContactRequiredInfo() {
            Id userId = UserInfo.getUserId();
            System.debug('userId: ' + userId);
            
            User u = [SELECT ContactId FROM User WHERE Id = :userId LIMIT 1];
            if (u.ContactId == null) {
                // Nessun contact associato
                return null;
            }
            Contact c = [
                SELECT Id,
                    AQP_Iscr_Registro_Imprese__c, 
                    AQP_Numero_REA__c,
                    AQP_Data_Visura__c,
                    AQP_Forma_Giuridica__c,
                    AQP_Camera_Commercio__c,
                    Account.RecordType.DeveloperName
                FROM Contact WHERE Id = :u.ContactId
                LIMIT 1
            ];
            System.debug('Contact c: ' + c);
            return c;
        }

        @AuraEnabled
        public static void updateContactRequiredInfo(Map<String, Object> registrationData) {
            
            String iscrizioneRegistro = (String) registrationData.get('iscrizioneRegistro');
            String numeroREA = (String) registrationData.get('numeroREA');
            String dataVisura = (String) registrationData.get('dataVisura');
            String formaGiuridica = (String) registrationData.get('formaGiuridica');
            String cameraCommercio = (String) registrationData.get('cameraCommercio');

            System.debug('iscrizioneRegistro: ' + iscrizioneRegistro);
            System.debug('numeroREA: ' + numeroREA);
            System.debug('dataVisura: ' + dataVisura);
            System.debug('formaGiuridica: ' + formaGiuridica);
            System.debug('cameraCommercio: ' + cameraCommercio);

            Id userId = UserInfo.getUserId();
            System.debug('userId: ' + userId);
            
            User u = [SELECT ContactId FROM User WHERE Id = :userId LIMIT 1];
            if (u.ContactId != null) {
                Contact c = new Contact();
                c.Id = u.ContactId;
                c.AQP_Iscr_Registro_Imprese__c = iscrizioneRegistro;
                c.AQP_Numero_REA__c = numeroREA;
                c.AQP_Data_Visura__c = Date.valueOf(dataVisura);
                c.AQP_Forma_Giuridica__c = formaGiuridica;
                c.AQP_Camera_Commercio__c = cameraCommercio;
                update c;
            }
        }
    }