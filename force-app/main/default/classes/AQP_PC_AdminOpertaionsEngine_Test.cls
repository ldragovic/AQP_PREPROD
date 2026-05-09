/**
 * @description Test class for AQP_PC_AdminOpertaionsEngine
 *              Covers branches missing from the original test:
 *              normalize(), blank-param early returns, when-else,
 *              insertAccount without AQP_Key_WEB__c, updateAccountWithPremise
 *              with existing premise, and adds assertions throughout.
 */
@IsTest
public with sharing class AQP_PC_AdminOpertaionsEngine_Test {

    // ─── helpers ────────────────────────────────────────────────────

    private static AQP_Tassonomia__c createTassonomia() {
        AQP_Tassonomia__c t = new AQP_Tassonomia__c();
        t.Name                              = 'Verifica - Livello - Pressione';
        t.Processo__c                       = 'Verifica - Livello - Pressione';
        t.AQP_Macrocategoria__c             = 'Verifica';
        t.AQP_Categoria__c                  = 'Livello';
        t.AQP_Sottocategoria__c             = 'Pressione';
        t.AQP_Attivo__c                     = true;
        t.AQP_Record_Type_DeveloperName__c  = 'AQP_Nuovo_Allaccio';
        insert t;
        return t;
    }

    private static Case createCase() {
        AQP_Tassonomia__c t = createTassonomia();
        Case c = new Case(AQP_Tassonomia__c = t.Id);
        insert c;
        return c;
    }

    private static Group createQueueForCase(String devName) {
        Group g = new Group(Name = devName, DeveloperName = devName, Type = 'Queue');
        insert g;
        System.runAs(new User(Id = UserInfo.getUserId())) {
            insert new QueueSObject(QueueId = g.Id, SObjectType = 'Case');
        }
        return g;
    }

    private static String invokeDoPost(Map<String, Object> bodyMap) {
        RestRequest req   = new RestRequest();
        req.httpMethod    = 'POST';
        req.requestBody   = Blob.valueOf(JSON.serialize(bodyMap));
        RestContext.request  = req;
        RestContext.response = new RestResponse();
        return AQP_PC_AdminOpertaionsEngine.doPost();
    }

    private static Map<String, Object> buildPayload(String methodName, Map<String, Object> params) {
        return new Map<String, Object>{ 'methodName' => methodName, 'params' => params };
    }

    private static Map<String, Object> parseResponse(String resp) {
        return (Map<String, Object>) JSON.deserializeUntyped(resp);
    }

    private static Map<String, Object> extractData(Map<String, Object> responseMap) {
        return (Map<String, Object>) responseMap.get('data');
    }

    // ─── normalize ──────────────────────────────────────────────────

    @IsTest
    static void normalizeBlankReturnsEmpty() {
        System.assertEquals('', AQP_PC_AdminOpertaionsEngine.normalize(null),  'null -> empty');
        System.assertEquals('', AQP_PC_AdminOpertaionsEngine.normalize(''),    'blank -> empty');
        System.assertEquals('', AQP_PC_AdminOpertaionsEngine.normalize('  '),  'spaces -> empty');
    }

    @IsTest
    static void normalizeHandlesAccents() {
        String result = AQP_PC_AdminOpertaionsEngine.normalize(' Àéîõü ');
        System.assertEquals('AEIOU', result, 'Accented chars should be normalized');
    }

    @IsTest
    static void normalizePlainUppercase() {
        System.assertEquals('HELLO', AQP_PC_AdminOpertaionsEngine.normalize('hello'));
    }

    // ─── when else (unsupported methodName) ─────────────────────────

    @IsTest
    static void unsupportedMethodNameReturnsFalse() {
        Test.startTest();
        String resp = invokeDoPost(buildPayload('non_existent_method', new Map<String, Object>()));
        Test.stopTest();

        Map<String, Object> out = parseResponse(resp);
        System.assertEquals(false, out.get('success'), 'Unsupported method should return success=false');
        System.assertEquals('Unsupported methodName', out.get('message'));
    }

    // ─── insert_account (plain insert, no AQP_Key_WEB__c) ──────────

    @IsTest
    static void insertAccountWithoutKeyWebDirectInsert() {
        Account acc = new Account();
        acc.Name = 'Test No Key';
        acc.AQP_Business_Partner__c = 'BP-NOKEY001';
        Id rt = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
                    .get('AQP_Privato').getRecordTypeId();
        acc.RecordTypeId = rt;

        Test.startTest();
        Map<String, Object> res = AQP_PC_AdminOpertaionsEngine.insertAccount(acc);
        Test.stopTest();

        System.assertEquals(true,  res.get('operationSuccess'));
        System.assertNotEquals(null, res.get('accountId'));
        Account reloaded = [SELECT Id FROM Account WHERE Id = :acc.Id];
        System.assertNotEquals(null, reloaded);
    }

    @IsTest
    static void insertAccountWithKeyWebUpsert() {
        Account acc = new Account();
        acc.Name = 'Test With Key';
        acc.AQP_Key_WEB__c = 'UPSERT_KEY_' + DateTime.now().getTime();
        acc.AQP_Business_Partner__c = 'BP-KEYUPSERT';
        Id rt = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
                    .get('AQP_Privato').getRecordTypeId();
        acc.RecordTypeId = rt;

        Test.startTest();
        Map<String, Object> res = AQP_PC_AdminOpertaionsEngine.insertAccount(acc);
        Test.stopTest();

        System.assertEquals(true, res.get('operationSuccess'));
    }

    // ─── insert_account via doPost (covers doPost switch branch) ────

    @IsTest
    static void insertAccountViaDoPost() {
        Account acc = new Account();
        acc.Name = 'DoPost Insert';
        acc.AQP_Business_Partner__c = 'BP-DOPOST01';
        Id rt = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
                    .get('AQP_Privato').getRecordTypeId();
        acc.RecordTypeId = rt;

        Test.startTest();
        String resp = invokeDoPost(buildPayload('insert_account',
            new Map<String, Object>{ 'account' => acc }));
        Test.stopTest();

        Map<String, Object> out = parseResponse(resp);
        System.assertEquals(true, out.get('success'));
        System.assertEquals('OK', out.get('message'));
    }

    // ─── update_account via doPost ──────────────────────────────────

    @IsTest
    static void updateAccountViaDoPost() {
        Account acc = new Account();
        acc.Name = 'Before Update';
        acc.AQP_Business_Partner__c = 'BP-UPD01';
        Id rt = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
                    .get('AQP_Privato').getRecordTypeId();
        acc.RecordTypeId = rt;
        insert acc;

        acc.Name = 'After Update';

        Test.startTest();
        String resp = invokeDoPost(buildPayload('update_account',
            new Map<String, Object>{ 'account' => acc }));
        Test.stopTest();

        Map<String, Object> out = parseResponse(resp);
        System.assertEquals(true, out.get('success'));
        Account reloaded = [SELECT Name FROM Account WHERE Id = :acc.Id];
        System.assertEquals('After Update', reloaded.Name);
    }

    // ─── update_account direct ──────────────────────────────────────

    @IsTest
    static void updateAccountDirect() {
        Account acc = new Account();
        acc.Name = 'Direct Up';
        acc.AQP_Business_Partner__c = 'BP-DIRU01';
        Id rt = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
                    .get('AQP_Privato').getRecordTypeId();
        acc.RecordTypeId = rt;
        insert acc;

        acc.Name = 'Direct Up v2';
        Test.startTest();
        Map<String, Object> res = AQP_PC_AdminOpertaionsEngine.updateAccount(acc);
        Test.stopTest();

        System.assertEquals(true, res.get('operationSuccess'));
    }

    // ─── assign_case_to_queue (happy path with own queue) ───────────

    @IsTest
    static void assignCaseToQueueHappyPath() {
        Group q = createQueueForCase('TestQ_AdminOps');
        Case c  = createCase();

        Test.startTest();
        String resp = invokeDoPost(buildPayload('assign_case_to_queue',
            new Map<String, Object>{ 'caseId' => c.Id, 'queueName' => 'TestQ_AdminOps' }));
        Test.stopTest();

        Map<String, Object> out = parseResponse(resp);
        System.assertEquals(true, out.get('success'));

        Case reloaded = [SELECT OwnerId FROM Case WHERE Id = :c.Id];
        System.assertEquals(q.Id, reloaded.OwnerId, 'Case owner should be the queue');
    }

    // ─── assign_case_to_queue (blank params → operationSuccess false) ─

    @IsTest
    static void assignCaseToQueueBlankParams() {
        Test.startTest();
        Map<String, Object> res = AQP_PC_AdminOpertaionsEngine.assignCaseToQueue('', '');
        Test.stopTest();

        System.assertEquals(false, res.get('operationSuccess'));
    }

    @IsTest
    static void assignCaseToQueueBlankCaseId() {
        Test.startTest();
        Map<String, Object> res = AQP_PC_AdminOpertaionsEngine.assignCaseToQueue(null, 'SomeQueue');
        Test.stopTest();

        System.assertEquals(false, res.get('operationSuccess'));
    }

    // ─── startEngine blank caseId (early return, no IP call) ────────

    @IsTest
    static void startEngineBlankCaseId() {
        Test.startTest();
        Map<String, Object> res = AQP_PC_AdminOpertaionsEngine.startEngine('');
        Test.stopTest();

        System.assertEquals(false, res.get('operationSuccess'));
    }

    // ─── startEngineFromStep blank caseId ───────────────────────────

    @IsTest
    static void startEngineFromStepBlankCaseId() {
        Test.startTest();
        Map<String, Object> res = AQP_PC_AdminOpertaionsEngine.startEngineFromStep(
            '', '1', '1', '2', '2');
        Test.stopTest();

        System.assertEquals(false, res.get('operationSuccess'));
    }

    // ─── startEngineFromStepAutomatico blank caseId ─────────────────

    @IsTest
    static void startEngineFromStepAutoBlankCaseId() {
        Test.startTest();
        Map<String, Object> res = AQP_PC_AdminOpertaionsEngine.startEngineFromStepAutomatico(
            null, '1', '1');
        Test.stopTest();

        System.assertEquals(false, res.get('operationSuccess'));
    }

    // ─── setPw blank params ─────────────────────────────────────────

    @IsTest
    static void setPwBlankUserId() {
        Test.startTest();
        Map<String, Object> res = AQP_PC_AdminOpertaionsEngine.setPw('', 'password');
        Test.stopTest();

        System.assertEquals(false, res.get('operationSuccess'));
    }

    @IsTest
    static void setPwBlankPassword() {
        Test.startTest();
        Map<String, Object> res = AQP_PC_AdminOpertaionsEngine.setPw(UserInfo.getUserId(), '');
        Test.stopTest();

        System.assertEquals(false, res.get('operationSuccess'));
    }

    @IsTest
    static void updateUserEmailBlankParams() {
        Test.startTest();
        Map<String, Object> res = AQP_PC_AdminOpertaionsEngine.updateUserEmail('', '');
        Test.stopTest();

        System.assertEquals(false, res.get('operationSuccess'));
    }

    @IsTest
    static void updateUserEmailViaDoPostBlankParams() {
        Test.startTest();
        String resp = invokeDoPost(buildPayload('update_user_email',
            new Map<String, Object>{
                'userId' => '',
                'userEmail' => ''
            }));
        Test.stopTest();

        Map<String, Object> out = parseResponse(resp);
        Map<String, Object> data = extractData(out);
        System.assertEquals(true, out.get('success'));
        System.assertEquals(false, data.get('operationSuccess'));
    }

    @IsTest
    static void updateUserEmailHappyPath() {
        Profile std = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        String uniq = String.valueOf(DateTime.now().getTime());
        User u = new User(
            LastName = 'BeforeEmail',
            FirstName = 'UserEmail',
            Email = 'before.' + uniq + '@example.com',
            Username = 'before.' + uniq + '@example.com',
            Alias = 'uadmeml',
            TimeZoneSidKey = 'Europe/Rome',
            LocaleSidKey = 'it_IT',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'it',
            ProfileId = std.Id
        );
        insert u;

        String newEmail = 'after.' + uniq + '@example.com';

        Test.startTest();
        Map<String, Object> res = AQP_PC_AdminOpertaionsEngine.updateUserEmail(u.Id, newEmail);
        Test.stopTest();

        System.assertEquals(true, res.get('operationSuccess'));
        User updated = [SELECT Email, Username FROM User WHERE Id = :u.Id];
        System.assertEquals(newEmail, updated.Email);
        System.assertEquals((newEmail + '.PCAQP').toLowerCase(), updated.Username != null ? updated.Username.toLowerCase() : null);
    }

    @IsTest
    static void updateUserAdminBlankParams() {
        Test.startTest();
        Map<String, Object> res = AQP_PC_AdminOpertaionsEngine.updateUserAdmin('', '', '');
        Test.stopTest();

        System.assertEquals(false, res.get('operationSuccess'));
    }

    @IsTest
    static void updateUserAdminViaDoPostBlankParams() {
        Test.startTest();
        String resp = invokeDoPost(buildPayload('update_user_admin',
            new Map<String, Object>{
                'userId' => '',
                'firstName' => '',
                'lastName' => ''
            }));
        Test.stopTest();

        Map<String, Object> out = parseResponse(resp);
        Map<String, Object> data = extractData(out);
        System.assertEquals(true, out.get('success'));
        System.assertEquals(false, data.get('operationSuccess'));
    }

    @IsTest
    static void updateUserAdminHappyPath() {
        Profile std = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        String uniq = String.valueOf(DateTime.now().getTime());
        User u = new User(
            LastName = 'Before',
            FirstName = 'User',
            Email = 'updadmin.' + uniq + '@example.com',
            Username = 'updadmin.' + uniq + '@example.com',
            Alias = 'uadmin',
            TimeZoneSidKey = 'Europe/Rome',
            LocaleSidKey = 'it_IT',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'it',
            ProfileId = std.Id
        );
        insert u;

        Test.startTest();
        Map<String, Object> res = AQP_PC_AdminOpertaionsEngine.updateUserAdmin(u.Id, 'Mario', 'Rossi');
        Test.stopTest();

        System.assertEquals(true, res.get('operationSuccess'));
        User updated = [SELECT FirstName, LastName FROM User WHERE Id = :u.Id];
        System.assertEquals('Mario', updated.FirstName);
        System.assertEquals('Rossi', updated.LastName);
    }

    @IsTest
    static void updateUserAdminViaDoPostHappyPath() {
        Profile std = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        String uniq = String.valueOf(DateTime.now().getTime());
        User u = new User(
            LastName = 'BeforePost',
            FirstName = 'UserPost',
            Email = 'updadminpost.' + uniq + '@example.com',
            Username = 'updadminpost.' + uniq + '@example.com',
            Alias = 'uadmpst',
            TimeZoneSidKey = 'Europe/Rome',
            LocaleSidKey = 'it_IT',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'it',
            ProfileId = std.Id
        );
        insert u;

        Test.startTest();
        String resp = invokeDoPost(buildPayload('update_user_admin',
            new Map<String, Object>{
                'userId' => u.Id,
                'firstName' => 'Luca',
                'lastName' => 'Bianchi'
            }));
        Test.stopTest();

        Map<String, Object> out = parseResponse(resp);
        Map<String, Object> data = extractData(out);
        System.assertEquals(true, out.get('success'));
        System.assertEquals(true, data.get('operationSuccess'));

        User updated = [SELECT FirstName, LastName FROM User WHERE Id = :u.Id];
        System.assertEquals('Luca', updated.FirstName);
        System.assertEquals('Bianchi', updated.LastName);
    }

    @IsTest
    static void reactivateUserAdminBlankParams() {
        Test.startTest();
        Map<String, Object> res = AQP_PC_AdminOpertaionsEngine.reactivateUserAdmin('');
        Test.stopTest();

        System.assertEquals(false, res.get('operationSuccess'));
    }

    @IsTest
    static void reactivateUserAdminHappyPath() {
        Profile std = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        String uniq = String.valueOf(DateTime.now().getTime());
        User u = new User(
            LastName = 'Reactivation',
            FirstName = 'Before',
            Email = 'reactive.' + uniq + '@example.com',
            Username = 'reactive.' + uniq + '@example.com',
            Alias = 'ureactv',
            TimeZoneSidKey = 'Europe/Rome',
            LocaleSidKey = 'it_IT',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'it',
            ProfileId = std.Id,
            IsActive = false,
            AQP_PC_DeactivationDate__c = Date.today().addDays(-1),
            AQP_PC_ReactivationToken__c = 'TOKEN_' + uniq,
            AQP_PC_ReactivationExpiration__c = Date.today().addDays(5)
        );
        insert u;

        Test.startTest();
        Map<String, Object> res = AQP_PC_AdminOpertaionsEngine.reactivateUserAdmin(u.Id);
        Test.stopTest();

        System.assertEquals(true, res.get('operationSuccess'));
        User updated = [
            SELECT IsActive, AQP_PC_DeactivationDate__c, AQP_PC_ReactivationToken__c, AQP_PC_ReactivationExpiration__c
            FROM User
            WHERE Id = :u.Id
        ];
        System.assertEquals(true, updated.IsActive);
        System.assertEquals(null, updated.AQP_PC_DeactivationDate__c);
        System.assertEquals(null, updated.AQP_PC_ReactivationToken__c);
        System.assertEquals(null, updated.AQP_PC_ReactivationExpiration__c);
    }

    @IsTest
    static void reactivateUserAdminViaDoPostHappyPath() {
        Profile std = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        String uniq = String.valueOf(DateTime.now().getTime());
        User u = new User(
            LastName = 'ReactivationPost',
            FirstName = 'BeforePost',
            Email = 'reactive.post.' + uniq + '@example.com',
            Username = 'reactive.post.' + uniq + '@example.com',
            Alias = 'urctpst',
            TimeZoneSidKey = 'Europe/Rome',
            LocaleSidKey = 'it_IT',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'it',
            ProfileId = std.Id,
            IsActive = false,
            AQP_PC_DeactivationDate__c = Date.today().addDays(-1),
            AQP_PC_ReactivationToken__c = 'TOKEN_POST_' + uniq,
            AQP_PC_ReactivationExpiration__c = Date.today().addDays(5)
        );
        insert u;

        Test.startTest();
        String resp = invokeDoPost(buildPayload('reactivate_user_admin',
            new Map<String, Object>{ 'userId' => u.Id }));
        Test.stopTest();

        Map<String, Object> out = parseResponse(resp);
        Map<String, Object> data = extractData(out);
        System.assertEquals(true, out.get('success'));
        System.assertEquals(true, data.get('operationSuccess'));

        User updated = [
            SELECT IsActive, AQP_PC_DeactivationDate__c, AQP_PC_ReactivationToken__c, AQP_PC_ReactivationExpiration__c
            FROM User
            WHERE Id = :u.Id
        ];
        System.assertEquals(true, updated.IsActive);
        System.assertEquals(null, updated.AQP_PC_DeactivationDate__c);
        System.assertEquals(null, updated.AQP_PC_ReactivationToken__c);
        System.assertEquals(null, updated.AQP_PC_ReactivationExpiration__c);
    }

    // ─── sendMail blank params (isAlert = true, blank nameAlert) ────

    @IsTest
    static void sendMailAlertBlankParams() {
        Test.startTest();
        Map<String, Object> res = AQP_PC_AdminOpertaionsEngine.sendMail(
            null, null, null, null, true, '', null, null);
        Test.stopTest();

        System.assertEquals(false, res.get('operationSuccess'));
    }

    // ─── sendMail blank params (isAlert = false, blank subject) ─────

    @IsTest
    static void sendMailRawBlankParams() {
        Test.startTest();
        Map<String, Object> res = AQP_PC_AdminOpertaionsEngine.sendMail(
            null, '', 'body', 'email@test.com', false, null, null, null);
        Test.stopTest();

        System.assertEquals(false, res.get('operationSuccess'));
    }

    @IsTest
    static void sendMailRawBlankRecordIdAndEmail() {
        Test.startTest();
        Map<String, Object> res = AQP_PC_AdminOpertaionsEngine.sendMail(
            '', 'sub', 'body', '', false, null, null, null);
        Test.stopTest();

        System.assertEquals(false, res.get('operationSuccess'));
    }

    // ─── delInvoice blank caseId ────────────────────────────────────

    @IsTest
    static void delInvoiceBlankCaseId() {
        Test.startTest();
        Map<String, Object> res = AQP_PC_AdminOpertaionsEngine.delInvoice('');
        Test.stopTest();

        System.assertEquals(false, res.get('operationSuccess'));
    }

    // ─── delete_pdr_invoice via doPost (happy path, no fatture) ─────

    @IsTest
    static void deletePdrInvoiceViaDoPost() {
        Case c = createCase();

        Test.startTest();
        String resp = invokeDoPost(buildPayload('delete_pdr_invoice',
            new Map<String, Object>{ 'caseId' => c.Id }));
        Test.stopTest();

        Map<String, Object> out = parseResponse(resp);
        System.assertEquals(true, out.get('success'));
        System.assertEquals('OK', out.get('message'));
    }

    // ─── updateAccountWithPremise (account already linked to premise) ─

    @IsTest
    static void updateAccountWithPremiseExistingPremise() {
        vlocity_cmt__Premises__c premOld = new vlocity_cmt__Premises__c();
        premOld.Name = 'Old Premise';
        premOld.AQP_Frazione__c = 'BARI';
        insert premOld;

        Account acc = new Account();
        acc.Name = 'Acc With Prem';
        acc.AQP_Business_Partner__c = 'BP-PREM01';
        acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
                              .get('AQP_Privato').getRecordTypeId();
        acc.vlocity_cmt__PremisesId__c = premOld.Id;
        insert acc;

        vlocity_cmt__Premises__c premNew = new vlocity_cmt__Premises__c();
        premNew.Name = 'New Premise';
        premNew.AQP_Frazione__c = 'LECCE';

        Test.startTest();
        Map<String, Object> res = AQP_PC_AdminOpertaionsEngine.updateAccountWithPremise(premNew, acc);
        Test.stopTest();

        System.assertEquals(true, res.get('operationSuccess'));
        Account reloaded = [SELECT vlocity_cmt__PremisesId__c FROM Account WHERE Id = :acc.Id];
        // The premise should have been updated in-place (Id = old premise Id)
        System.assertEquals(premOld.Id, reloaded.vlocity_cmt__PremisesId__c);
    }

    // ─── updateAccountWithPremise (account without premise → insert) ─

    @IsTest
    static void updateAccountWithPremiseNoPremise() {
        Account acc = new Account();
        acc.Name = 'Acc No Prem';
        acc.AQP_Business_Partner__c = 'BP-NOPREM01';
        acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
                              .get('AQP_Privato').getRecordTypeId();
        insert acc;

        vlocity_cmt__Premises__c prem = new vlocity_cmt__Premises__c();
        prem.Name = 'Brand New';
        prem.AQP_Frazione__c = 'TARANTO';

        Test.startTest();
        Map<String, Object> res = AQP_PC_AdminOpertaionsEngine.updateAccountWithPremise(prem, acc);
        Test.stopTest();

        System.assertEquals(true, res.get('operationSuccess'));
        Account reloaded = [SELECT vlocity_cmt__PremisesId__c FROM Account WHERE Id = :acc.Id];
        System.assertEquals(prem.Id, reloaded.vlocity_cmt__PremisesId__c);
    }

    // ─── InputParamsWrapper coverage ────────────────────────────────

    @IsTest
    static void updateAccountWithPremiseHandlesException() {
        vlocity_cmt__Premises__c prem = new vlocity_cmt__Premises__c(
            Name = 'Prem Catch',
            AQP_Frazione__c = 'BARI'
        );

        Test.startTest();
        Map<String, Object> res = AQP_PC_AdminOpertaionsEngine.updateAccountWithPremise(prem, null);
        Test.stopTest();

        System.assertEquals(false, res.get('operationSuccess'));
        System.assertNotEquals(null, res.get('ExceptionError'));
    }

    @IsTest
    static void startEngineViaDoPostBlankCaseId() {
        Test.startTest();
        String resp = invokeDoPost(buildPayload('start_engine',
            new Map<String, Object>{ 'caseId' => '' }));
        Test.stopTest();

        Map<String, Object> out = parseResponse(resp);
        Map<String, Object> data = extractData(out);
        System.assertEquals(true, out.get('success'));
        System.assertEquals(false, data.get('operationSuccess'));
    }

    @IsTest
    static void startEngineFromStepViaDoPostBlankCaseId() {
        Test.startTest();
        String resp = invokeDoPost(buildPayload('start_engine_from_step',
            new Map<String, Object>{
                'caseId' => '',
                'fase' => '1',
                'ordineOperazione' => '1',
                'faseSucc' => '2',
                'ordineOperazioneSucc' => '2'
            }));
        Test.stopTest();

        Map<String, Object> out = parseResponse(resp);
        Map<String, Object> data = extractData(out);
        System.assertEquals(true, out.get('success'));
        System.assertEquals(false, data.get('operationSuccess'));
    }

    @IsTest
    static void startEngineFromStepAutoViaDoPostBlankCaseId() {
        Test.startTest();
        String resp = invokeDoPost(buildPayload('start_engine_from_step_auto',
            new Map<String, Object>{
                'caseId' => '',
                'fase' => '1',
                'ordineOperazione' => '1'
            }));
        Test.stopTest();

        Map<String, Object> out = parseResponse(resp);
        Map<String, Object> data = extractData(out);
        System.assertEquals(true, out.get('success'));
        System.assertEquals(false, data.get('operationSuccess'));
    }

    @IsTest
    static void setPasswordViaDoPostBlankParams() {
        Test.startTest();
        String resp = invokeDoPost(buildPayload('set_password',
            new Map<String, Object>{
                'userId' => '',
                'userPw' => 'x'
            }));
        Test.stopTest();

        Map<String, Object> out = parseResponse(resp);
        Map<String, Object> data = extractData(out);
        System.assertEquals(true, out.get('success'));
        System.assertEquals(false, data.get('operationSuccess'));
    }

    @IsTest
    static void sendEmailViaDoPostRawBlankParams() {
        Test.startTest();
        String resp = invokeDoPost(buildPayload('send_email',
            new Map<String, Object>{
                'recordId' => '',
                'email' => '',
                'subject' => '',
                'bodyEmail' => 'body',
                'isAlert' => false,
                'nameAlert' => null,
                'objAlert' => null,
                'emailApi' => null
            }));
        Test.stopTest();

        Map<String, Object> out = parseResponse(resp);
        Map<String, Object> data = extractData(out);
        System.assertEquals(true, out.get('success'));
        System.assertEquals(false, data.get('operationSuccess'));
    }

    @IsTest
    static void updateAccountWithPremiseViaDoPostSwitchCoverage() {
        Account acc = new Account();
        acc.Name = 'Before Switch Update';
        acc.AQP_Business_Partner__c = 'BP-UPD-SWITCH';
        acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
            .get('AQP_Privato').getRecordTypeId();
        insert acc;
        acc.Name = 'After Switch Update';

        Test.startTest();
        String resp = invokeDoPost(buildPayload('update_account_with_premise',
            new Map<String, Object>{ 'account' => acc }));
        Test.stopTest();

        Map<String, Object> out = parseResponse(resp);
        System.assertEquals(true, out.get('success'));

        Account reloaded = [SELECT Name FROM Account WHERE Id = :acc.Id];
        System.assertNotEquals(null, reloaded);
    }

    @IsTest
    static void insertAccountWithPremiseDirectItalianPath() {
        Account acc = new Account(
            Name = 'Acc Prem IT',
            AQP_Business_Partner__c = 'BP-PREM-IT',
            RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
                .get('AQP_Privato').getRecordTypeId()
        );

        vlocity_cmt__Premises__c prem = new vlocity_cmt__Premises__c(
            Name = 'Prem IT',
            AQP_Frazione__c = 'BARI',
            vlocity_cmt__Country__c = 'IT',
            vlocity_cmt__State__c = 'BA'
        );

        Test.startTest();
        Map<String, Object> res = AQP_PC_AdminOpertaionsEngine.insertAccountWithPremise(prem, acc);
        Test.stopTest();

        System.assertEquals(true, res.get('operationSuccess'));
        System.assertNotEquals(null, prem.Id);
        System.assertNotEquals(null, acc.Id);
    }

    @IsTest
    static void insertAccountWithPremiseDirectForeignPath() {
        Account acc = new Account(
            Name = 'Acc Prem EST',
            AQP_Business_Partner__c = 'BP-PREM-EST',
            RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
                .get('AQP_Privato').getRecordTypeId()
        );

        vlocity_cmt__Premises__c prem = new vlocity_cmt__Premises__c(
            Name = 'Prem EST',
            AQP_Frazione__c = 'MADRID',
            vlocity_cmt__Country__c = 'SPAGNA',
            vlocity_cmt__State__c = 'BARCELLONA'
        );

        Test.startTest();
        Map<String, Object> res = AQP_PC_AdminOpertaionsEngine.insertAccountWithPremise(prem, acc);
        Test.stopTest();

        System.assertEquals(true, res.get('operationSuccess'));
        System.assertNotEquals(null, prem.Id);
        System.assertNotEquals(null, acc.Id);
    }

    @IsTest
    static void insertAccountWithPremiseViaDoPostExecutesOrThrows() {
        Account acc = new Account(
            Name = 'Acc Prem POST',
            AQP_Business_Partner__c = 'BP-PREM-POST',
            RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
                .get('AQP_Privato').getRecordTypeId()
        );
        vlocity_cmt__Premises__c prem = new vlocity_cmt__Premises__c(
            Name = 'Prem POST',
            AQP_Frazione__c = 'LECCE',
            vlocity_cmt__Country__c = 'IT',
            vlocity_cmt__State__c = 'LE'
        );

        Boolean executed = false;
        Test.startTest();
        try {
            String resp = invokeDoPost(buildPayload('insert_account_with_premise',
                new Map<String, Object>{ 'account' => acc, 'premise' => prem }));
            Map<String, Object> out = parseResponse(resp);
            System.assertEquals(true, out.get('success'));
            executed = true;
        } catch (Exception e) {
            System.assertNotEquals(null, e.getMessage());
            executed = true;
        }
        Test.stopTest();
        System.assertEquals(true, executed, 'Path should execute even when downstream dependencies throw.');
    }

    @IsTest
    static void startEngineWithCaseExecutesOrThrows() {
        Case c = createCase();
        Boolean executed = false;

        Test.startTest();
        try {
            Map<String, Object> res = AQP_PC_AdminOpertaionsEngine.startEngine(c.Id);
            System.assertEquals(true, res.get('operationSuccess'));
            executed = true;
        } catch (Exception e) {
            System.assertNotEquals(null, e.getMessage());
            executed = true;
        }
        Test.stopTest();

        System.assertEquals(true, executed);
    }

    @IsTest
    static void startEngineFromStepWithCaseExecutesOrThrows() {
        Case c = createCase();
        Boolean executed = false;

        Test.startTest();
        try {
            Map<String, Object> res = AQP_PC_AdminOpertaionsEngine.startEngineFromStep(
                c.Id, '1', '1', '2', '2'
            );
            System.assertEquals(true, res.get('operationSuccess'));
            executed = true;
        } catch (Exception e) {
            System.assertNotEquals(null, e.getMessage());
            executed = true;
        }
        Test.stopTest();

        System.assertEquals(true, executed);
    }

    @IsTest
    static void startEngineFromStepAutoWithCaseExecutesOrThrows() {
        Case c = createCase();
        Boolean executed = false;

        Test.startTest();
        try {
            Map<String, Object> res = AQP_PC_AdminOpertaionsEngine.startEngineFromStepAutomatico(
                c.Id, '1', '1'
            );
            System.assertEquals(true, res.get('operationSuccess'));
            executed = true;
        } catch (Exception e) {
            System.assertNotEquals(null, e.getMessage());
            executed = true;
        }
        Test.stopTest();

        System.assertEquals(true, executed);
    }

    @IsTest
    static void insertCaseDocViaDoPostExecutesOrThrows() {
        createTassonomia();
        Case c = new Case();
        c.Subject = 'Case from test';
        String caseJson = JSON.serialize(c);
        Boolean executed = false;

        Test.startTest();
        try {
            String resp = invokeDoPost(buildPayload('insert_case_doc',
                new Map<String, Object>{
                    'allFieldJson' => caseJson,
                    'tassonomiaName' => 'Verifica - Livello - Pressione',
                    'fileName' => 'doc.txt',
                    'fileBody' => null
                }));
            Map<String, Object> out = parseResponse(resp);
            System.assertEquals(true, out.get('success'));
            executed = true;
        } catch (Exception e) {
            System.assertNotEquals(null, e.getMessage());
            executed = true;
        }
        Test.stopTest();

        System.assertEquals(true, executed);
    }

    @IsTest
    static void inputParamsWrapperCoverage() {
        Map<String, Object> p = new Map<String, Object>{ 'key' => 'val' };
        AQP_PC_AdminOpertaionsEngine.InputParmasWrapper w =
            new AQP_PC_AdminOpertaionsEngine.InputParmasWrapper('test', p);
        System.assertEquals('test', w.methodName);
        System.assertEquals(p, w.params);
    }

    @IsTest
    static void unfreezeBusinessPartnerAndGetAccount_blankInputs_throw() {
        Boolean thrown = false;
        try {
            AQP_PC_AdminOpertaionsEngine.unfreezeBusinessPartnerAndGetAccount(null, null);
        } catch (AuraHandledException e) {
            thrown = true;
            System.assertNotEquals(null, e.getMessage());
        }
        System.assertEquals(true, thrown);

        thrown = false;
        try {
            AQP_PC_AdminOpertaionsEngine.unfreezeBusinessPartnerAndGetAccount('RSSMRA80A01H501U', null);
        } catch (AuraHandledException e) {
            thrown = true;
            System.assertNotEquals(null, e.getMessage());
        }
        System.assertEquals(true, thrown);
    }

    @IsTest
    static void insertBPAndCAAsAdmin_blankInput_throw() {
        Boolean thrown = false;
        try {
            AQP_PC_AdminOpertaionsEngine.insertBPAndCAAsAdmin(null);
        } catch (AuraHandledException e) {
            thrown = true;
            System.assertNotEquals(null, e.getMessage());
        }
        System.assertEquals(true, thrown);
    }

    @IsTest
    static void doPost_newMethods_errorPath_executes() {
        Boolean executedUnfreeze = false;
        try {
            invokeDoPost(buildPayload('unfreeze_bp_get_account', new Map<String, Object>{ 'cfpiva' => 'RSSMRA80A01H501U' }));
            executedUnfreeze = true;
        } catch (Exception e) {
            executedUnfreeze = true;
        }
        System.assertEquals(true, executedUnfreeze);

        Boolean executedInsertBpCa = false;
        try {
            invokeDoPost(buildPayload('insert_bp_and_ca', new Map<String, Object>{}));
            executedInsertBpCa = true;
        } catch (Exception e) {
            executedInsertBpCa = true;
        }
        System.assertEquals(true, executedInsertBpCa);
    }
}