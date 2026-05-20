public with sharing class AQP_PC_UserMigrationBatch implements Database.Batchable<SObject>, Database.Stateful {
    //{01} Costanti funzionali del batch (retry, batch size, lunghezza password).
    public static final Integer DEFAULT_MAX_RETRIES = 3;
    public static final Integer DEFAULT_BATCH_SIZE = 100;
    public static final Integer PASSWORD_LENGTH = 8;

    private static final String PROFILE_NAME = 'AQP Portale Cliente Profile';
    private static final String OPERATORE_MIGRATO = 'Migrato da AQPFacile test';
    private static final String TEMPLATE_DEVELOPER_NAME = 'AQP_PC_Utente_Migrato test';
    private static final String PASSWORD_TOKEN = '{{XXX}}';
    private static final String DEFAULT_SUBJECT = 'AQPFacile - Abbiamo trasferito la tua utenza sul nuovo portale MyAQP';
    private static final String DEFAULT_BODY =
        'Ciao {!Receiving_User.FirstName},\n\n' +
        'abbiamo trasferito la tua utenza dal portale AQPFacile al nuovo portale MyAQP di Acquedotto Pugliese.\n\n' +
        'Il tuo nome utente corrisponde alla tua email.\n' +
        'la tua password è: ' + PASSWORD_TOKEN + '\n\n' +
        'Puoi accedere utilizzando questo link:\n\n' +
        'https://my.aqp.it\n\n' +
        'Ti suggeriamo di modificare la password al primo accesso con una tua personale.\n\n' +
        'Grazie per aver utilizzato i nostri servizi digitali.\n\n' +
        'MyAQP\n\n' +
        'Si prega di non rispondere a questo messaggio.';

    private static final String UPPERCASE = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    private static final String LOWERCASE = 'abcdefghijklmnopqrstuvwxyz';
    private static final String DIGITS = '0123456789';
    private static final String SPECIALS = '!@#$%^&*';
    private static final String ALL_CHARS = UPPERCASE + LOWERCASE + DIGITS + SPECIALS;

    private Integer maxRetries;
    private Boolean onlyFailedUsers;
    private String orgWideSenderAddress;
    private Id orgWideEmailAddressId;
    private Id templateId;

    private Integer totalRead = 0;
    private Integer totalEligible = 0;
    private Integer totalPasswordSet = 0;
    private Integer totalEmailSent = 0;
    private Integer totalFailed = 0;
    private Integer totalSkipped = 0;
    private Map<String, Integer> failureByReason = new Map<String, Integer>();
    @TestVisible
    private static String testProfileNameOverride;
    @TestVisible
    private static Boolean testForceEmailMissing;

    public AQP_PC_UserMigrationBatch() {
        this(DEFAULT_MAX_RETRIES, null, false);
    }

    public AQP_PC_UserMigrationBatch(Integer maxRetries) {
        this(maxRetries, null, false);
    }

    public AQP_PC_UserMigrationBatch(Integer maxRetries, String orgWideSenderAddress) {
        this(maxRetries, orgWideSenderAddress, false);
    }

    public AQP_PC_UserMigrationBatch(Integer maxRetries, String orgWideSenderAddress, Boolean onlyFailedUsers) {
    //{02} Inizializzazione parametri runtime + lookup di template e OWD.
        this.maxRetries = (maxRetries == null || maxRetries <= 0) ? DEFAULT_MAX_RETRIES : maxRetries;
        this.orgWideSenderAddress = orgWideSenderAddress;
        this.onlyFailedUsers = onlyFailedUsers == true;
        this.orgWideEmailAddressId = resolveOrgWideEmailAddressId(orgWideSenderAddress);
        this.templateId = resolveTemplateId();
    }

    public Database.QueryLocator start(Database.BatchableContext bc) {
    //{03} Costruzione query candidati: utenti migrati legacy, attivi, non completati, non in corso, retry < soglia.
        String soql =
            'SELECT Id, FirstName, Email, IsActive, Profile.Name, ' +
            'AQP_Iniziali_Operatore__c, AQP_Migrazione_completa__c, AQP_Migrazione_Password_Errata__c, ' +
            'AQP_Migrazione_In_Corso__c, AQP_Migrazione_Last_Error__c, AQP_Migrazione_Last_Attempt__c, ' +
            'AQP_Migrazione_Retry_Count__c, AQP_Migrazione_Email_Inviata__c, AQP_Migrazione_Data_Completamento__c ' +
            'FROM User ' +
            'WHERE IsActive = true ' +
            'AND Profile.Name = \'' + String.escapeSingleQuotes(getProfileName()) + '\' ' +
            'AND AQP_Iniziali_Operatore__c = \'' + String.escapeSingleQuotes(OPERATORE_MIGRATO) + '\' ' +
            'AND AQP_Migrazione_completa__c = false ' +
            'AND AQP_Migrazione_In_Corso__c = false ' +
            'AND (AQP_Migrazione_Retry_Count__c = NULL OR AQP_Migrazione_Retry_Count__c < ' + this.maxRetries + ')';

        if (this.onlyFailedUsers) {
    //{04} Modalita retry: include solo utenti marcati come falliti.
            soql += ' AND AQP_Migrazione_Password_Errata__c = true';
        }

        return Database.getQueryLocator(soql);
    }

    public void execute(Database.BatchableContext bc, List<SObject> scope) {
    //{05} Ingresso su chunk batch: se vuoto termina subito.
        if (scope.isEmpty()) {
            return;
        }

        this.totalRead += scope.size();

        Set<Id> userIds = new Set<Id>();
        for (SObject recordItem : scope) {
            userIds.add((Id)recordItem.get('Id'));
        }

    //{06} Ricarica utenti del chunk con tutti i campi necessari alla lavorazione.
        List<User> reloadedUsers = [
            SELECT Id, FirstName, Email, IsActive, Profile.Name,
                AQP_Iniziali_Operatore__c, AQP_Migrazione_completa__c, AQP_Migrazione_Password_Errata__c,
                AQP_Migrazione_In_Corso__c, AQP_Migrazione_Last_Error__c, AQP_Migrazione_Last_Attempt__c,
                AQP_Migrazione_Retry_Count__c, AQP_Migrazione_Email_Inviata__c, AQP_Migrazione_Data_Completamento__c
            FROM User
            WHERE Id IN :userIds
        ];

        Datetime attemptAt = System.now();
        List<User> toLock = new List<User>();
        for (User u : reloadedUsers) {
    //{07} Filtro di eleggibilita runtime (idempotenza e limiti retry).
            if (!isEligibleForExecution(u)) {
                this.totalSkipped++;
                continue;
            }

    //{08} Lock logico: marca "in corso" prima di fare password+email.
            u.AQP_Migrazione_In_Corso__c = true;
            u.AQP_Migrazione_Last_Attempt__c = attemptAt;
            toLock.add(u);
        }

        if (toLock.isEmpty()) {
            return;
        }

        update toLock;
        this.totalEligible += toLock.size();

    //{09} Strutture di lavoro: errori per utente + coda email outbound.
        Map<Id, String> failureMessageByUser = new Map<Id, String>();
        List<Messaging.SingleEmailMessage> outbound = new List<Messaging.SingleEmailMessage>();
        List<Id> outboundUserIds = new List<Id>();

        for (User u : toLock) {
    //{10} Validazione minima: email obbligatoria.
            if (String.isBlank(u.Email) || (Test.isRunningTest() && testForceEmailMissing == true)) {
                failureMessageByUser.put(u.Id, 'EMAIL_MISSING: campo Email vuoto.');
                bumpFailureReason('EMAIL_MISSING');
                continue;
            }

            String tempPassword;
            try {
    //{11} Genera password conforme e la imposta sull'utente.
                tempPassword = generateCompliantPassword();
                System.setPassword(u.Id, tempPassword);
                this.totalPasswordSet++;
            } catch (Exception ex) {
                failureMessageByUser.put(u.Id, truncateError('SET_PASSWORD_FAILED: ' + ex.getMessage()));
                bumpFailureReason('SET_PASSWORD_FAILED');
                continue;
            }

            try {
    //{12} Render template + sostituzione token password + build email singola.
                Messaging.SingleEmailMessage rendered = renderMessage(u, tempPassword);
                Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                email.setSaveAsActivity(false);
                email.setToAddresses(new String[] { u.Email });
                email.setSubject(rendered.getSubject());
                email.setPlainTextBody(rendered.getPlainTextBody());

                if (this.orgWideEmailAddressId != null) {
                    email.setOrgWideEmailAddressId(this.orgWideEmailAddressId);
                }

                outbound.add(email);
                outboundUserIds.add(u.Id);
            } catch (Exception ex) {
                failureMessageByUser.put(u.Id, truncateError('TEMPLATE_RENDER_FAILED: ' + ex.getMessage()));
                bumpFailureReason('TEMPLATE_RENDER_FAILED');
            }
        }

        if (!outbound.isEmpty()) {
    //{13} Invio bulk email e mapping esito->utente.
            Messaging.SendEmailResult[] results = Messaging.sendEmail(outbound, false);

            for (Integer i = 0; i < results.size(); i++) {
                Id userId = outboundUserIds[i];
                Messaging.SendEmailResult resultItem = results[i];
                if (resultItem.isSuccess()) {
                    this.totalEmailSent++;
                    continue;
                }

                failureMessageByUser.put(userId, truncateError('EMAIL_SEND_FAILED: ' + flattenEmailErrors(resultItem)));
                bumpFailureReason('EMAIL_SEND_FAILED');
            }
        }

        Datetime completedAt = System.now();
        List<User> toUpdate = new List<User>();
        for (User original : toLock) {
    //{14} Commit finale stato utente: successo completo o failure con retry incrementato.
            User updatedUser = new User(Id = original.Id);
            updatedUser.AQP_Migrazione_In_Corso__c = false;
            updatedUser.AQP_Migrazione_Last_Attempt__c = completedAt;

            if (!failureMessageByUser.containsKey(original.Id)) {
                updatedUser.AQP_Migrazione_completa__c = true;
                updatedUser.AQP_Migrazione_Password_Errata__c = false;
                updatedUser.AQP_Migrazione_Email_Inviata__c = true;
                updatedUser.AQP_Migrazione_Last_Error__c = null;
                updatedUser.AQP_Migrazione_Data_Completamento__c = completedAt;
            } else {
                this.totalFailed++;
                updatedUser.AQP_Migrazione_completa__c = false;
                updatedUser.AQP_Migrazione_Password_Errata__c = true;
                updatedUser.AQP_Migrazione_Email_Inviata__c = false;
                updatedUser.AQP_Migrazione_Last_Error__c = failureMessageByUser.get(original.Id);

                Integer retryCount = original.AQP_Migrazione_Retry_Count__c == null
                    ? 0
                    : Integer.valueOf(original.AQP_Migrazione_Retry_Count__c);
                updatedUser.AQP_Migrazione_Retry_Count__c = retryCount + 1;
            }

            toUpdate.add(updatedUser);
        }

        Database.SaveResult[] saveResults = Database.update(toUpdate, false);
        for (Integer i = 0; i < saveResults.size(); i++) {
    //{15} Gestione errori DML finali senza interrompere il batch.
            if (saveResults[i].isSuccess()) {
                continue;
            }
            bumpFailureReason('USER_UPDATE_FAILED');
            this.totalFailed++;
            System.debug(LoggingLevel.ERROR, 'AQP_PC_UserMigrationBatch - errore update User ' + toUpdate[i].Id + ': ' + saveResults[i].getErrors()[0].getMessage());
        }
    }

    public void finish(Database.BatchableContext bc) {
    //{16} Log riepilogo finale batch (volumi + motivi di fallimento).
        System.debug(LoggingLevel.INFO, 'AQP_PC_UserMigrationBatch completed. '
            + 'totalRead=' + this.totalRead
            + ', totalEligible=' + this.totalEligible
            + ', totalPasswordSet=' + this.totalPasswordSet
            + ', totalEmailSent=' + this.totalEmailSent
            + ', totalFailed=' + this.totalFailed
            + ', totalSkipped=' + this.totalSkipped
            + ', onlyFailedUsers=' + this.onlyFailedUsers
            + ', maxRetries=' + this.maxRetries
            + ', orgWideSenderAddress=' + this.orgWideSenderAddress);

        for (String reason : this.failureByReason.keySet()) {
            System.debug(LoggingLevel.WARN, 'AQP_PC_UserMigrationBatch failure reason: ' + reason + ' -> ' + this.failureByReason.get(reason));
        }
    }

    private Boolean isEligibleForExecution(User u) {
    //{17} Regole di idempotenza e coerenza prima della lavorazione.
        if (!u.IsActive) {
            return false;
        }
        if (u.AQP_Migrazione_completa__c == true) {
            return false;
        }
        if (u.AQP_Migrazione_In_Corso__c == true) {
            return false;
        }
        if (u.Profile == null || u.Profile.Name != getProfileName()) {
            return false;
        }
        if (u.AQP_Iniziali_Operatore__c != OPERATORE_MIGRATO) {
            return false;
        }
        if (this.onlyFailedUsers && u.AQP_Migrazione_Password_Errata__c != true) {
            return false;
        }

        Integer retryCount = u.AQP_Migrazione_Retry_Count__c == null
            ? 0
            : Integer.valueOf(u.AQP_Migrazione_Retry_Count__c);
        return retryCount < this.maxRetries;
    }

    private Messaging.SingleEmailMessage renderMessage(User u, String tempPassword) {
    //{18} Fonte body/subject: template custom se presente, fallback su default hardcoded.
        String subject = DEFAULT_SUBJECT;
        String plainBody = DEFAULT_BODY;

        if (this.templateId != null) {
            Messaging.SingleEmailMessage rendered = Messaging.renderStoredEmailTemplate(this.templateId, u.Id, null);
            if (!String.isBlank(rendered.getSubject())) {
                subject = rendered.getSubject();
            }
            if (!String.isBlank(rendered.getPlainTextBody())) {
                plainBody = rendered.getPlainTextBody();
            }
        }

        if (String.isBlank(plainBody)) {
            plainBody = DEFAULT_BODY;
        }

        if (plainBody.contains(PASSWORD_TOKEN)) {
    //{19} Sostituzione placeholder password richiesto nel template.
            plainBody = plainBody.replace(PASSWORD_TOKEN, tempPassword);
        } else {
            plainBody += '\n\nla tua password e ' + tempPassword;
        }

        if (plainBody.contains('{!Receiving_User.FirstName}')) {
            String firstName = String.isBlank(u.FirstName) ? '' : u.FirstName;
            plainBody = plainBody.replace('{!Receiving_User.FirstName}', firstName);
        }

        Messaging.SingleEmailMessage resultMessage = new Messaging.SingleEmailMessage();
        resultMessage.setSubject(subject);
        resultMessage.setPlainTextBody(plainBody);
        return resultMessage;
    }

    @TestVisible
    private static String generateCompliantPassword() {
    //{20} Generatore password: garantisce 1 upper, 1 lower, 1 digit, 1 special, poi shuffle.
        Integer attempts = 0;
        while (attempts < 30) {
            attempts++;
            List<String> chars = new List<String>();
            chars.add(randomCharFrom(UPPERCASE));
            chars.add(randomCharFrom(LOWERCASE));
            chars.add(randomCharFrom(DIGITS));
            chars.add(randomCharFrom(SPECIALS));

            while (chars.size() < PASSWORD_LENGTH) {
                chars.add(randomCharFrom(ALL_CHARS));
            }

            shuffle(chars);
            String pwd = '';
            for (String c : chars) {
                pwd += c;
            }

            if (isPasswordCompliant(pwd)) {
                return pwd;
            }
        }

        throw new PasswordGenerationException('Impossibile generare una password conforme dopo 30 tentativi.');
    }

    @TestVisible
    private static Boolean isPasswordCompliant(String value) {
    //{21} Validatore policy password usato sia a runtime sia nei test.
        if (String.isBlank(value) || value.length() != PASSWORD_LENGTH) {
            return false;
        }
        if (!Pattern.compile('[A-Z]').matcher(value).find()) {
            return false;
        }
        if (!Pattern.compile('[a-z]').matcher(value).find()) {
            return false;
        }
        if (!Pattern.compile('[0-9]').matcher(value).find()) {
            return false;
        }
        return Pattern.compile('[^A-Za-z0-9]').matcher(value).find();
    }

    private static String randomCharFrom(String alphabet) {
        Integer idx = secureIndex(alphabet.length());
        return alphabet.substring(idx, idx + 1);
    }

    private static Integer secureIndex(Integer length) {
        return Integer.valueOf(Math.floor(Math.random() * length));
    }

    private static void shuffle(List<String> items) {
    //{22} Shuffle Fisher-Yates per randomizzare la posizione dei caratteri obbligatori.
        for (Integer i = items.size() - 1; i > 0; i--) {
            Integer j = secureIndex(i + 1);
            String current = items[i];
            items[i] = items[j];
            items[j] = current;
        }
    }

    private Id resolveTemplateId() {
    //{23} Ricerca template per DeveloperName (deploy-safe tra org diversi).
        List<EmailTemplate> templates = [
            SELECT Id
            FROM EmailTemplate
            WHERE DeveloperName = :TEMPLATE_DEVELOPER_NAME
            LIMIT 1
        ];
        return templates.isEmpty() ? null : templates[0].Id;
    }

    private Id resolveOrgWideEmailAddressId(String senderAddress) {
    //{24} Risolve l'OWD solo se indirizzo mittente configurato.
        if (String.isBlank(senderAddress)) {
            return null;
        }

        List<OrgWideEmailAddress> rows = [
            SELECT Id
            FROM OrgWideEmailAddress
            WHERE Address = :senderAddress
            LIMIT 1
        ];

        return rows.isEmpty() ? null : rows[0].Id;
    }

    private void bumpFailureReason(String reason) {
    //{25} Contatore in-memory per report motivi errore a fine batch.
        Integer count = this.failureByReason.containsKey(reason) ? this.failureByReason.get(reason) : 0;
        this.failureByReason.put(reason, count + 1);
    }

    @TestVisible
    private static String flattenEmailErrors(Messaging.SendEmailResult resultItem) {
        if (resultItem == null || resultItem.getErrors() == null || resultItem.getErrors().isEmpty()) {
            return 'Unknown error';
        }

        List<String> messages = new List<String>();
        for (Messaging.SendEmailError item : resultItem.getErrors()) {
            messages.add(item.getStatusCode() + ': ' + item.getMessage());
        }
        return String.join(messages, ' | ');
    }

    @TestVisible
    private static String truncateError(String message) {
        if (String.isBlank(message)) {
            return null;
        }
        Integer maxLength = 3000;
        return message.length() > maxLength ? message.substring(0, maxLength) : message;
    }

    public class PasswordGenerationException extends Exception {}

    @TestVisible
    private static String getProfileName() {
        if (Test.isRunningTest() && String.isNotBlank(testProfileNameOverride)) {
            return testProfileNameOverride;
        }
        return PROFILE_NAME;
    }
}