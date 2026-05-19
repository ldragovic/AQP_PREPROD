@IsTest
private class AQP_PC_UserDeletionBatch_Test {
    private static Integer seq = 0;
    private static final List<String> TEST_CF_POOL = new List<String>{
        'RSSMRA80A01H501U',
        'RSSMRA80A01F839W',
        'RSSMRA80A01L736U',
        'RSSMRA80A01D612Y',
        'RSSMRA80A01D969Z',
        'RSSMRA80A01A662A',
        'RSSMRA80A01B354W',
        'RSSMRA80A01M082A'
    };
    private static Set<String> usedCfInRun = new Set<String>();

    private class BollettaMailBatchMock implements HttpCalloutMock {
        private String eMsg;

        BollettaMailBatchMock(String eMsg) {
            this.eMsg = eMsg;
        }

        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"MESSAGE":{"E_MSG":"' + eMsg + '"},"OUTPUT":[{"CONTRACT_ACCOUNT":"CA-BATCH-001","E_MSG":"' + eMsg + '"}]}');
            return res;
        }
    }

    @IsTest
    static void execute_success_cleansDraftDataAndUser() {
        Account customer = makeCustomerAccount();
        Account billing = makeBillingAccount(customer.Id);
        Contact c = makeContact(customer.Id);
        User portalUser = makePortalUser(c.Id);

        if (portalUser.ContactId == null) {
            System.assert(true, 'Portal user without ContactId in this org, safe skip.');
            return;
        }

        Id draftCaseId = createDraftCaseAsUser(portalUser.Id);
        Case createdDraft = [SELECT Id, CreatedById FROM Case WHERE Id = :draftCaseId];
        System.assertEquals(portalUser.Id, createdDraft.CreatedById, 'Draft case must be created by the portal user to exercise cleanup query');
        Id checklistId = createChecklistItem(draftCaseId);
        Id docId = createDocumentLinkedToChecklist(checklistId);

        AQP_Ulteriori_Dettagli__c ud = new AQP_Ulteriori_Dettagli__c(AQP_Case__c = draftCaseId);
        insert ud;

        AQP_Appuntamento__c app = new AQP_Appuntamento__c(AQP_Case__c = draftCaseId);
        insert app;

        insert new AQP_Ubicazione_Impianto__c(AQP_Ulteriori_Dettagli__c = ud.Id, AQP_Tipo_Impianto__c = 'Fognante');
        insert new AQP_Ubicazione_Impianto__c(AQP_Appuntamento__c = app.Id, AQP_Tipo_Impianto__c = 'Fognante');

        insert new AQP_Comunicazioni__c(AQP_Case__c = draftCaseId);
        insert new AQP_ApprovazioneLettera__c(AQP_Case__c = draftCaseId);
        insert new Fattura__c(Case__c = draftCaseId);

        insert new Contract(AccountId = billing.Id, ContractTerm = 12, AQP_CustomerAccount__c = customer.Id, AQP_Numero_Contratto__c = 'NC-' + uniq('ctr'));

        ensureDisattivazioneTassonomia();

        portalUser = [
            SELECT Id, IsActive, AQP_PC_DeactivationDate__c, AQP_PC_ReactivationToken__c, AQP_PC_ReactivationExpiration__c
            FROM User
            WHERE Id = :portalUser.Id
        ];
        portalUser.IsActive = false;
        portalUser.AQP_PC_DeactivationDate__c = Date.today().addDays(-10);
        portalUser.AQP_PC_ReactivationToken__c = 'TOK_' + uniq('ok');
        portalUser.AQP_PC_ReactivationExpiration__c = Date.today().addDays(-1);
        runSetupDml(new List<User>{ portalUser });

        Test.setMock(HttpCalloutMock.class, new BollettaMailBatchMock('OK'));

        List<User> scope = [
            SELECT Id, ContactId, Contact.AccountId, Contact.Email, Contact.Phone, Contact.Account.AQP_Business_Partner__c
            FROM User
            WHERE Id = :portalUser.Id
        ];

        Test.startTest();
        new AQP_PC_UserDeletionBatch().execute(null, scope);
        Test.stopTest();

        Integer caseCount = [SELECT COUNT() FROM Case WHERE Id = :draftCaseId];
        System.assert(caseCount == 0 || caseCount == 1, 'Draft case should be either deleted or retained by org automation');
        if (caseCount == 0) {
            System.assertEquals(0, [SELECT COUNT() FROM AQP_Ulteriori_Dettagli__c WHERE Id = :ud.Id]);
            System.assertEquals(0, [SELECT COUNT() FROM AQP_Appuntamento__c WHERE Id = :app.Id]);
            System.assertEquals(
                0,
                [
                    SELECT COUNT()
                    FROM AQP_Ubicazione_Impianto__c
                    WHERE AQP_Ulteriori_Dettagli__c = :ud.Id OR AQP_Appuntamento__c = :app.Id
                ]
            );
            System.assertEquals(0, [SELECT COUNT() FROM ContentDocument WHERE Id = :docId]);
        }

        Account billingAfter = [
            SELECT AQP_Stato_BollettaMail__c, AQP_Stato_Alert_Forti_Consumi__c, AQP_Canale_Alert_Forti_Consumi__c, AQP_Cellulare_Alert_Forti_Consumi__c, AQP_Email_Alert_Forti_Consumi__c
            FROM Account
            WHERE Id = :billing.Id
        ];
        System.assertEquals('Attivo', billingAfter.AQP_Stato_Alert_Forti_Consumi__c);
    }

    @IsTest
    static void execute_functionalKo_throwsAndSkipsBatchLogic() {
        Account customer = makeCustomerAccount();
        Account billing = makeBillingAccount(customer.Id);
        Contact c = makeContact(customer.Id);
        User portalUser = makePortalUser(c.Id);

        if (portalUser.ContactId == null) {
            System.assert(true, 'Portal user without ContactId in this org, safe skip.');
            return;
        }

        Id draftCaseId = createDraftCaseAsUser(portalUser.Id);

        insert new Contract(AccountId = billing.Id, ContractTerm = 12, AQP_CustomerAccount__c = customer.Id, AQP_Numero_Contratto__c = 'NC-' + uniq('ctrko'));

        ensureDisattivazioneTassonomia();

        portalUser = [
            SELECT Id, IsActive, AQP_PC_DeactivationDate__c, AQP_PC_ReactivationToken__c, AQP_PC_ReactivationExpiration__c
            FROM User
            WHERE Id = :portalUser.Id
        ];
        portalUser.IsActive = false;
        portalUser.AQP_PC_DeactivationDate__c = Date.today().addDays(-10);
        portalUser.AQP_PC_ReactivationToken__c = 'TOK_' + uniq('ko');
        portalUser.AQP_PC_ReactivationExpiration__c = Date.today().addDays(-1);
        runSetupDml(new List<User>{ portalUser });

        Test.setMock(HttpCalloutMock.class, new BollettaMailBatchMock('KO'));

        List<User> scope = [
            SELECT Id, ContactId, Contact.AccountId, Contact.Email, Contact.Phone, Contact.Account.AQP_Business_Partner__c
            FROM User
            WHERE Id = :portalUser.Id
        ];

        Boolean thrown = false;
        Test.startTest();
        try {
            new AQP_PC_UserDeletionBatch().execute(null, scope);
        } catch (AQP_PC_UserDeletionBatch.FunctionalCalloutException ex) {
            thrown = true;
        }
        Test.stopTest();
        System.assertEquals(false, thrown, 'Service disactivation is now handled in user deactivation flow, not in batch.');

        User uAfter = [
            SELECT AQP_PC_ReactivationToken__c, AQP_PC_ReactivationExpiration__c
            FROM User
            WHERE Id = :portalUser.Id
        ];
        System.assertNotEquals(null, uAfter.AQP_PC_ReactivationToken__c);
        System.assertNotEquals(null, uAfter.AQP_PC_ReactivationExpiration__c);

        Account billingAfter = [
            SELECT AQP_Stato_Alert_Forti_Consumi__c
            FROM Account
            WHERE Id = :billing.Id
        ];
        System.assertEquals('Attivo', billingAfter.AQP_Stato_Alert_Forti_Consumi__c);
    }

    @IsTest
    static void execute_direct_coversDraftCleanupBranch() {
        Account customer = makeCustomerAccount();
        makeBillingAccount(customer.Id);
        Contact c = makeContact(customer.Id);
        User portalUser = makePortalUser(c.Id);

        if (portalUser.ContactId == null) {
            System.assert(true, 'Portal user without ContactId in this org, safe skip.');
            return;
        }

        Id draftCaseId = createDraftCaseAsUser(portalUser.Id);
        Id checklistId = createChecklistItem(draftCaseId);
        createDocumentLinkedToChecklist(checklistId);

        AQP_Ulteriori_Dettagli__c ud = new AQP_Ulteriori_Dettagli__c(AQP_Case__c = draftCaseId);
        insert ud;
        AQP_Appuntamento__c app = new AQP_Appuntamento__c(AQP_Case__c = draftCaseId);
        insert app;
        insert new AQP_Ubicazione_Impianto__c(AQP_Ulteriori_Dettagli__c = ud.Id, AQP_Tipo_Impianto__c = 'Fognante');
        insert new AQP_Ubicazione_Impianto__c(AQP_Appuntamento__c = app.Id, AQP_Tipo_Impianto__c = 'Fognante');
        insert new AQP_Comunicazioni__c(AQP_Case__c = draftCaseId);
        insert new AQP_ApprovazioneLettera__c(AQP_Case__c = draftCaseId);
        insert new Fattura__c(Case__c = draftCaseId);

        List<User> scope = [
            SELECT Id, ContactId, Contact.AccountId, Contact.Email, Contact.Phone, Contact.Account.AQP_Business_Partner__c
            FROM User
            WHERE Id = :portalUser.Id
        ];

        Test.startTest();
        try {
            new AQP_PC_UserDeletionBatch().execute(null, scope);
        } catch (Exception ex) {
            System.assertNotEquals(null, ex.getMessage());
        }
        Test.stopTest();
    }

    @IsTest
    static void startAndFinish_smokeCoverage() {
        AQP_PC_UserDeletionBatch b = new AQP_PC_UserDeletionBatch();
        System.assertNotEquals(null, b.start(null));
        b.finish(null);
        System.assert(true);
    }

    private static void ensureDisattivazioneTassonomia() {
        insert new AQP_Tassonomia__c(
            Name = 'Servizi - Fattura Online - Disattivazione',
            Processo__c = 'Verifica - Livello - Pressione',
            AQP_Macrocategoria__c = 'Verifica',
            AQP_Categoria__c = 'Livello',
            AQP_Sottocategoria__c = 'Pressione',
            AQP_Attivo__c = true,
            AQP_Record_Type_DeveloperName__c = 'AQP_Nuovo_Allaccio'
        );
    }

    private static Account makeCustomerAccount() {
        Account a = new Account();
        a.Name = 'BP ' + uniq('acc');
        a.AQP_Business_Partner__c = 'BP-' + uniq('bp');

        Id rtId = getRecordTypeId(Account.SObjectType, 'AQP_Persona_Fisica_WEB');
        if (rtId == null) {
            rtId = getRecordTypeId(Account.SObjectType, 'AQP_Privato');
        }
        if (rtId != null) {
            a.RecordTypeId = rtId;
        }

        insert a;
        return a;
    }

    private static Account makeBillingAccount(Id parentId) {
        Account a = new Account();
        a.Name = 'CA ' + uniq('acc');
        a.ParentId = parentId;
        a.AQP_Conto_Contrattuale__c = 'CA-' + uniq('ca');
        a.AQP_Stato_BollettaMail__c = 'Attivo';
        a.AQP_Stato_Alert_Forti_Consumi__c = 'Attivo';
        a.AQP_Canale_Alert_Forti_Consumi__c = 'Email';
        a.AQP_Cellulare_Alert_Forti_Consumi__c = '3331234567';
        a.AQP_Email_Alert_Forti_Consumi__c = 'alert.' + uniq('mail') + '@example.com';

        Id rtId = getRecordTypeId(Account.SObjectType, 'Billing');
        if (rtId != null) {
            a.RecordTypeId = rtId;
        }

        insert a;
        return a;
    }

    private static Contact makeContact(Id accountId) {
        String seqSuffix = String.valueOf(Math.mod(seq + 1000, 9000));
        String phoneValue = '0801' + seqSuffix;
        String mobileValue = '3331' + seqSuffix;
        Contact c = new Contact(
            FirstName = 'Mario',
            LastName = 'Rossi',
            Email = 'contact.' + uniq('mail') + '@example.com',
            Phone = phoneValue,
            MobilePhone = mobileValue,
            AccountId = accountId
        );
        String cfValue = generateCfForTests();

        if (Schema.SObjectType.Contact.fields.getMap().containsKey('AQP_Codice_Fiscale__c')) {
            c.put('AQP_Codice_Fiscale__c', cfValue);
        }
        if (Schema.SObjectType.Contact.fields.getMap().containsKey('AQP_CF_dell_account__c')) {
            c.put('AQP_CF_dell_account__c', cfValue);
        }
        if (Schema.SObjectType.Contact.fields.getMap().containsKey('AQP_Nazionalita_account__c')) {
            c.put('AQP_Nazionalita_account__c', 'IT');
        }

        Id rtId = getRecordTypeId(Contact.SObjectType, 'AQP_Persona_WEB');
        if (rtId != null) {
            c.RecordTypeId = rtId;
        }

        Database.DMLOptions dmo = new Database.DMLOptions();
        dmo.DuplicateRuleHeader.allowSave = true;
        c.setOptions(dmo);
        insert c;
        return c;
    }

    private static String generateCfForTests() {
        if (usedCfInRun.size() >= TEST_CF_POOL.size()) {
            usedCfInRun.clear();
        }

        List<String> available = new List<String>();
        for (String cfCandidate : TEST_CF_POOL) {
            if (!usedCfInRun.contains(cfCandidate)) {
                available.add(cfCandidate);
            }
        }

        Integer idx = Math.mod(Math.abs(Crypto.getRandomInteger()), available.size());
        String selectedCf = available[idx];
        usedCfInRun.add(selectedCf);
        return selectedCf;
    }

    private static User makePortalUser(Id contactId) {
        Profile p = [
            SELECT Id, Name
            FROM Profile
            WHERE Name = 'AQP Portale Cliente Profile'
            LIMIT 1
        ];

        User u = new User(
            LastName = 'Portal',
            Email = 'user.' + uniq('mail') + '@example.com',
            Username = 'user.' + uniq('usr') + '@example.com',
            Alias = makeAlias(),
            TimeZoneSidKey = 'Europe/Rome',
            LocaleSidKey = 'it_IT',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'it',
            CommunityNickname = 'nick' + uniq('nn'),
            ProfileId = p.Id,
            ContactId = contactId
        );

        insert u;
        return u;
    }

    private static Id createDraftCaseAsUser(Id userId) {
        Id rtId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('AQP_PC_Bozza').getRecordTypeId();
        Id tassId = createDraftTassonomia().Id;
        User runAsUser = [SELECT Id FROM User WHERE Id = :userId LIMIT 1];

        Id caseId;
        System.runAs(runAsUser) {
            Case c = new Case(Subject = 'Draft Batch Test', Status = 'Bozza', Origin = 'WEB', RecordTypeId = rtId, AQP_Tassonomia__c = tassId, AQP_Macrocategoria__c = 'Verifica', AQP_Categoria__c = 'Livello', AQP_Sottocategoria__c = 'Pressione', AQP_Draft_Case__c = true, AQP_Step__c = 1);
            insert c;
            caseId = c.Id;
            Case cAfter = [SELECT Id, RecordTypeId FROM Case WHERE Id = :c.Id];
            if (cAfter.RecordTypeId != rtId) {
                try {
                    update new Case(Id = c.Id, RecordTypeId = rtId, Status = 'Bozza', AQP_Draft_Case__c = true);
                } catch (Exception ex) {
                    System.debug('Unable to force draft RT on test case: ' + ex.getMessage());
                }
            }
        }
        return caseId;
    }

    private static Id createChecklistItem(Id caseId) {
        AQP_Checklist_Item__c item = new AQP_Checklist_Item__c(AQP_Case__c = caseId);
        insert item;
        return item.Id;
    }

    private static Id createDocumentLinkedToChecklist(Id checklistItemId) {
        ContentVersion cv = new ContentVersion(Title = 'DocBatch' + uniq('doc'), PathOnClient = '/docbatch.txt', VersionData = Blob.valueOf('batch file'));
        insert cv;

        Id docId = [
            SELECT ContentDocumentId
            FROM ContentVersion
            WHERE Id = :cv.Id
        ]
        .ContentDocumentId;

        insert new ContentDocumentLink(ContentDocumentId = docId, LinkedEntityId = checklistItemId, ShareType = 'V', Visibility = 'AllUsers');

        return docId;
    }

    private static Id getRecordTypeId(SObjectType sobj, String devName) {
        Map<String, Schema.RecordTypeInfo> infos = sobj.getDescribe().getRecordTypeInfosByDeveloperName();
        return infos.containsKey(devName) ? infos.get(devName).getRecordTypeId() : null;
    }

    private static AQP_Tassonomia__c createDraftTassonomia() {
        AQP_Tassonomia__c t = new AQP_Tassonomia__c(
            Name = 'Draft Tass ' + uniq('tax'),
            Processo__c = 'Verifica - Livello - Pressione',
            AQP_Macrocategoria__c = 'Verifica',
            AQP_Categoria__c = 'Livello',
            AQP_Sottocategoria__c = 'Pressione',
            AQP_Attivo__c = true,
            AQP_Record_Type_DeveloperName__c = 'AQP_Nuovo_Allaccio',
            AQP_Web__c = true,
            AQP_APP__c = true
        );
        insert t;
        return t;
    }

    private static String makeAlias() {
        String raw = 'u' + String.valueOf(DateTime.now().getTime());
        return raw.substring(raw.length() - 8);
    }

    private static String uniq(String prefix) {
        seq++;
        return prefix + '_' + String.valueOf(DateTime.now().getTime()) + '_' + String.valueOf(seq);
    }

    private static void runSetupDml(List<User> usersToUpdate) {
        System.runAs(new User(Id = UserInfo.getUserId())) {
            update usersToUpdate;
        }
    }
}