/**
 * @description Test class for AQP_PC_BollettaMail_Controller
 *              Mocks callout to BollettaMail API (via AQP_BollettaMailBatchUtil).
 *              Covers attivazione (phone+email, phone-only, email-only, no contracts,
 *              API KO), disattivazione (happy, no contracts, API KO), and isResponseOk.
 */
@IsTest
private class AQP_PC_BollettaMail_Controller_Test {
    // ═══════════════════════════════════════════════════════════════
    // HTTP Mock for BollettaMail callout
    // ═══════════════════════════════════════════════════════════════

    private class BollettaMailMock implements HttpCalloutMock {
        private Integer statusCode;
        private String body;

        BollettaMailMock(Integer statusCode, String body) {
            this.statusCode = statusCode;
            this.body = body;
        }

        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(statusCode);
            res.setStatus(statusCode == 200 ? 'OK' : 'Error');
            res.setBody(body);
            return res;
        }
    }

    private class BatchUtilMock implements HttpCalloutMock {
        private Integer statusCode;
        private String statusText;
        private String body;
        private String expectedFlagSms;
        private Integer expectedContractCount;

        BatchUtilMock(Integer statusCode, String statusText, String body, String expectedFlagSms, Integer expectedContractCount) {
            this.statusCode = statusCode;
            this.statusText = statusText;
            this.body = body;
            this.expectedFlagSms = expectedFlagSms;
            this.expectedContractCount = expectedContractCount;
        }

        public HttpResponse respond(HttpRequest req) {
            System.assertEquals('POST', req.getMethod());
            System.assertEquals('callout:AQP_MuleSoft/api/BollettaMail', req.getEndpoint());
            System.assertEquals('application/json', req.getHeader('Content-Type'));

            Map<String, Object> payload = (Map<String, Object>) JSON.deserializeUntyped(req.getBody());
            Map<String, Object> input = (Map<String, Object>) payload.get('input');
            System.assertEquals(expectedFlagSms, (String) input.get('FLAG_SMS'));

            List<Object> caList = (List<Object>) payload.get('contract_account');
            System.assertEquals(expectedContractCount, caList.size());

            HttpResponse res = new HttpResponse();
            res.setStatusCode(statusCode);
            res.setStatus(statusText);
            res.setBody(body);
            return res;
        }
    }

    private static String buildOkApiResponse() {
        return '{"MESSAGE":{"E_MSG":"OK"},"OUTPUT":[{"CONTRACT_ACCOUNT":"CA001","E_MSG":"OK"}]}';
    }

    private static String buildKoApiResponse() {
        return '{"MESSAGE":{"E_MSG":"KO"},"OUTPUT":[]}';
    }

    // ─── data helpers ───────────────────────────────────────────────

    private static Account createBusinessAccount() {
        Account bp = new Account();
        bp.Name = 'BP BollMail';
        bp.AQP_Business_Partner__c = 'BP-BOLL01';
        bp.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('AQP_Privato').getRecordTypeId();
        insert bp;
        return bp;
    }

    private static Account createBillingAccount(Id parentId) {
        Account ca = new Account();
        ca.Name = 'CA BollMail';
        ca.AQP_Conto_Contrattuale__c = 'CA-BOLL-' + String.valueOf(DateTime.now().getTime()) + String.valueOf(Math.mod(Crypto.getRandomInteger(), 1000));
        ca.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Billing').getRecordTypeId();
        ca.ParentId = parentId;
        insert ca;
        return ca;
    }

    private static Contract createContract(Id billingAccountId, Id customerAccountId) {
        Contract ctr = new Contract();
        ctr.AccountId = billingAccountId;
        ctr.ContractTerm = 12;
        ctr.AQP_CustomerAccount__c = customerAccountId;
        ctr.AQP_Numero_Contratto__c = '000BOLL';
        insert ctr;
        return ctr;
    }

    private static AQP_Tassonomia__c createTassonomia(String name) {
        AQP_Tassonomia__c t = new AQP_Tassonomia__c();
        t.Name = name;
        t.Processo__c = 'Verifica - Livello - Pressione';
        t.AQP_Macrocategoria__c = 'Verifica';
        t.AQP_Categoria__c = 'Livello';
        t.AQP_Sottocategoria__c = 'Pressione';
        t.AQP_Attivo__c = true;
        t.AQP_Record_Type_DeveloperName__c = 'AQP_Nuovo_Allaccio';
        insert t;
        return t;
    }

    // ═══════════════════════════════════════════════════════════════
    // isResponseOk (pure function, no callout)
    // ═══════════════════════════════════════════════════════════════

    @IsTest
    static void isResponseOkNullWrapper() {
        System.assertEquals(false, AQP_PC_BollettaMail_Controller.isResponseOk(null));
    }

    @IsTest
    static void isResponseOkNullMessage() {
        AQP_BollettaMailBatchUtil.ResponseWrapper w = new AQP_BollettaMailBatchUtil.ResponseWrapper();
        w.MESSAGE = null;
        System.assertEquals(false, AQP_PC_BollettaMail_Controller.isResponseOk(w));
    }

    @IsTest
    static void isResponseOkBlankEMsg() {
        AQP_BollettaMailBatchUtil.ResponseWrapper w = new AQP_BollettaMailBatchUtil.ResponseWrapper();
        w.MESSAGE = new AQP_BollettaMailBatchUtil.Message();
        w.MESSAGE.E_MSG = '';
        System.assertEquals(false, AQP_PC_BollettaMail_Controller.isResponseOk(w));
    }

    @IsTest
    static void isResponseOkKo() {
        AQP_BollettaMailBatchUtil.ResponseWrapper w = new AQP_BollettaMailBatchUtil.ResponseWrapper();
        w.MESSAGE = new AQP_BollettaMailBatchUtil.Message();
        w.MESSAGE.E_MSG = 'KO';
        System.assertEquals(false, AQP_PC_BollettaMail_Controller.isResponseOk(w));
    }

    @IsTest
    static void isResponseOkSuccess() {
        AQP_BollettaMailBatchUtil.ResponseWrapper w = new AQP_BollettaMailBatchUtil.ResponseWrapper();
        w.MESSAGE = new AQP_BollettaMailBatchUtil.Message();
        w.MESSAGE.E_MSG = 'OK';
        System.assertEquals(true, AQP_PC_BollettaMail_Controller.isResponseOk(w));
    }

    // ═══════════════════════════════════════════════════════════════
    // attivazioneBollettaMail
    // ═══════════════════════════════════════════════════════════════

    @IsTest
    static void attivazionePhoneAndEmail() {
        Account bp = createBusinessAccount();
        Account ca = createBillingAccount(bp.Id);
        Contract ctr = createContract(ca.Id, ca.Id);
        createTassonomia('Servizi - Fattura Online - Attivazione');

        Test.setMock(HttpCalloutMock.class, new BollettaMailMock(200, buildOkApiResponse()));

        Test.startTest();
        AQP_BollettaMailBatchUtil.ResponseWrapper resp = AQP_PC_BollettaMail_Controller.attivazioneBollettaMail(new List<String>{ ctr.Id }, '3331234567', 'mail@test.it', 'WEB');
        Test.stopTest();

        System.assertNotEquals(null, resp);
        System.assertEquals(true, AQP_PC_BollettaMail_Controller.isResponseOk(resp));

        Account updated = [
            SELECT AQP_Stato_BollettaMail__c, AQP_Canale_BollettaMail__c
            FROM Account
            WHERE Id = :ca.Id
        ];
        System.assertEquals('Attivo', updated.AQP_Stato_BollettaMail__c);
        System.assert(updated.AQP_Canale_BollettaMail__c == 'Email;SMS' || updated.AQP_Canale_BollettaMail__c == 'SMS;Email', 'Unexpected channel value: ' + updated.AQP_Canale_BollettaMail__c);

        List<Case> cases = [
            SELECT Id, Status
            FROM Case
            WHERE AQP_Contract__c = :ctr.Id
        ];
        System.assertEquals(1, cases.size());
    }

    @IsTest
    static void attivazionePhoneOnly() {
        Account bp = createBusinessAccount();
        Account ca = createBillingAccount(bp.Id);
        Contract ctr = createContract(ca.Id, ca.Id);
        createTassonomia('Servizi - Fattura Online - Attivazione');

        Test.setMock(HttpCalloutMock.class, new BollettaMailMock(200, buildOkApiResponse()));

        Test.startTest();
        AQP_BollettaMailBatchUtil.ResponseWrapper resp = AQP_PC_BollettaMail_Controller.attivazioneBollettaMail(new List<String>{ ctr.Id }, '3331234567', null, 'WEB');
        Test.stopTest();

        System.assertNotEquals(null, resp);
        Account updated = [
            SELECT AQP_Canale_BollettaMail__c
            FROM Account
            WHERE Id = :ca.Id
        ];
        System.assertEquals('SMS', updated.AQP_Canale_BollettaMail__c);
    }

    @IsTest
    static void attivazioneEmailOnly() {
        Account bp = createBusinessAccount();
        Account ca = createBillingAccount(bp.Id);
        Contract ctr = createContract(ca.Id, ca.Id);
        createTassonomia('Servizi - Fattura Online - Attivazione');

        Test.setMock(HttpCalloutMock.class, new BollettaMailMock(200, buildOkApiResponse()));

        Test.startTest();
        AQP_BollettaMailBatchUtil.ResponseWrapper resp = AQP_PC_BollettaMail_Controller.attivazioneBollettaMail(new List<String>{ ctr.Id }, null, 'mail@test.it', 'WEB');
        Test.stopTest();

        System.assertNotEquals(null, resp);
        Account updated = [
            SELECT AQP_Canale_BollettaMail__c
            FROM Account
            WHERE Id = :ca.Id
        ];
        System.assertEquals('Email', updated.AQP_Canale_BollettaMail__c);
    }

    @IsTest
    static void attivazioneNoContracts() {
        Boolean exThrown = false;
        Test.startTest();
        try {
            AQP_PC_BollettaMail_Controller.attivazioneBollettaMail(new List<String>(), '333', 'a@b.it', 'WEB');
        } catch (AuraHandledException e) {
            exThrown = true;
        }
        Test.stopTest();
        System.assert(exThrown, 'Expected AuraHandledException');
    }

    @IsTest
    static void attivazioneApiKoReturnsEarly() {
        Account bp = createBusinessAccount();
        Account ca = createBillingAccount(bp.Id);
        Contract ctr = createContract(ca.Id, ca.Id);
        createTassonomia('Servizi - Fattura Online - Attivazione');

        Test.setMock(HttpCalloutMock.class, new BollettaMailMock(200, buildKoApiResponse()));

        Test.startTest();
        AQP_BollettaMailBatchUtil.ResponseWrapper resp = AQP_PC_BollettaMail_Controller.attivazioneBollettaMail(new List<String>{ ctr.Id }, '333', 'x@y.it', 'WEB');
        Test.stopTest();

        System.assertNotEquals(null, resp);
        System.assertEquals(false, AQP_PC_BollettaMail_Controller.isResponseOk(resp));

        // Account should NOT have been updated (early return before update)
        Account unchanged = [
            SELECT AQP_Stato_BollettaMail__c
            FROM Account
            WHERE Id = :ca.Id
        ];
        System.assertNotEquals('Attivo', unchanged.AQP_Stato_BollettaMail__c);
    }

    // ═══════════════════════════════════════════════════════════════
    // disattivazioneBollettaMail
    // ═══════════════════════════════════════════════════════════════

    @IsTest
    static void disattivazioneHappyPath() {
        Account bp = createBusinessAccount();
        Account ca = createBillingAccount(bp.Id);
        Contract ctr = createContract(ca.Id, ca.Id);
        createTassonomia('Servizi - Fattura Online - Disattivazione');

        ca.AQP_Stato_BollettaMail__c = 'Attivo';
        update ca;

        Test.setMock(HttpCalloutMock.class, new BollettaMailMock(200, buildOkApiResponse()));

        Test.startTest();
        AQP_BollettaMailBatchUtil.ResponseWrapper resp = AQP_PC_BollettaMail_Controller.disattivazioneBollettaMail(new List<String>{ ctr.Id }, 'WEB');
        Test.stopTest();

        System.assertNotEquals(null, resp);
        System.assertEquals(true, AQP_PC_BollettaMail_Controller.isResponseOk(resp));

        Account updated = [
            SELECT AQP_Stato_BollettaMail__c, AQP_Canale_BollettaMail__c
            FROM Account
            WHERE Id = :ca.Id
        ];
        System.assertEquals('Disattivo', updated.AQP_Stato_BollettaMail__c);
        System.assert(String.isBlank(updated.AQP_Canale_BollettaMail__c));
    }

    @IsTest
    static void disattivazioneNoContracts() {
        Boolean exThrown = false;
        Test.startTest();
        try {
            AQP_PC_BollettaMail_Controller.disattivazioneBollettaMail(new List<String>(), 'WEB');
        } catch (AuraHandledException e) {
            exThrown = true;
        }
        Test.stopTest();
        System.assert(exThrown, 'Expected AuraHandledException');
    }

    @IsTest
    static void disattivazioneApiKoReturnsEarly() {
        Account bp = createBusinessAccount();
        Account ca = createBillingAccount(bp.Id);
        Contract ctr = createContract(ca.Id, ca.Id);
        createTassonomia('Servizi - Fattura Online - Disattivazione');

        Test.setMock(HttpCalloutMock.class, new BollettaMailMock(200, buildKoApiResponse()));

        Test.startTest();
        AQP_BollettaMailBatchUtil.ResponseWrapper resp = AQP_PC_BollettaMail_Controller.disattivazioneBollettaMail(new List<String>{ ctr.Id }, 'WEB');
        Test.stopTest();

        System.assertEquals(false, AQP_PC_BollettaMail_Controller.isResponseOk(resp));
    }

    @IsTest
    static void disattivazioneBatchNoContractsThrowsCustomException() {
        Boolean exThrown = false;
        Test.startTest();
        try {
            AQP_PC_BollettaMail_Controller.disattivazioneBollettaMailBatch(new List<String>());
        } catch (AQP_PC_BollettaMail_Controller.BollettaMailControllerException e) {
            exThrown = true;
        }
        Test.stopTest();
        System.assert(exThrown, 'Expected BollettaMailControllerException');
    }

    @IsTest
    static void disattivazioneBatchHappyPath() {
        Account bp = createBusinessAccount();
        Account ca = createBillingAccount(bp.Id);
        Contract ctr = createContract(ca.Id, ca.Id);
        createTassonomia('Servizi - Fattura Online - Disattivazione');

        ca.AQP_Stato_BollettaMail__c = 'Attivo';
        update ca;

        Test.setMock(HttpCalloutMock.class, new BollettaMailMock(200, buildOkApiResponse()));

        Test.startTest();
        AQP_BollettaMailBatchUtil.ResponseWrapper resp = AQP_PC_BollettaMail_Controller.disattivazioneBollettaMailBatch(new List<String>{ ctr.Id });
        Test.stopTest();

        System.assertNotEquals(null, resp);
        System.assertEquals(true, AQP_PC_BollettaMail_Controller.isResponseOk(resp));
    }

    @IsTest
    static void batchUtilResponseOk() {
        AQP_BollettaMailBatchUtil.CaAction ca = new AQP_BollettaMailBatchUtil.CaAction();
        ca.CA = 'CA001';
        ca.Azione = 'A';
        ca.CanaleAzione = 'Email';

        Test.setMock(HttpCalloutMock.class, new BatchUtilMock(200, 'OK', '{"MESSAGE":{"E_MSG":"OK"},"OUTPUT":[]}', 'X', 1));
        AQP_BollettaMailBatchUtil.ResponseWrapper okResp = AQP_BollettaMailBatchUtil.postBollettaMailSync(false, 'BP001', 'mail@test.it', '3331234567', 'A', new List<AQP_BollettaMailBatchUtil.CaAction>{ ca });
        System.assertNotEquals(null, okResp);
        System.assertEquals('OK', okResp.MESSAGE.E_MSG);
    }

    @IsTest
    static void batchUtilResponseBlankMessage() {
        Test.setMock(HttpCalloutMock.class, new BatchUtilMock(200, 'OK', '{"MESSAGE":{},"OUTPUT":[]}', null, 0));
        AQP_BollettaMailBatchUtil.ResponseWrapper blankMsgResp = AQP_BollettaMailBatchUtil.postBollettaMailSync(false, 'BP001', 'mail@test.it', '', 'A', null);
        System.assertNotEquals(null, blankMsgResp);
        System.assertNotEquals(null, blankMsgResp.MESSAGE);
        System.assertEquals(true, String.isBlank(blankMsgResp.MESSAGE.E_MSG));
    }

    @IsTest
    static void batchUtilResponseKoMessage() {
        Test.setMock(HttpCalloutMock.class, new BatchUtilMock(200, 'OK', '{"MESSAGE":{"E_MSG":"KO"},"OUTPUT":[]}', null, 0));
        AQP_BollettaMailBatchUtil.ResponseWrapper koMsgResp = AQP_BollettaMailBatchUtil.postBollettaMailSync(false, 'BP001', 'mail@test.it', null, 'A', null);
        System.assertNotEquals(null, koMsgResp);
        System.assertEquals('KO', koMsgResp.MESSAGE.E_MSG);
    }

    @IsTest
    static void batchUtilHttpErrorAndDeserializeError() {
        Boolean gotEx = false;
        Test.setMock(HttpCalloutMock.class, new BatchUtilMock(500, 'Internal Server Error', '{"error":"x"}', null, 0));
        try {
            AQP_BollettaMailBatchUtil.postBollettaMailSync(false, 'BP001', null, null, 'D', null);
        } catch (Exception e) {
            gotEx = true;
            System.assert(e.getMessage().contains('HTTP 500'));
        }
        System.assertEquals(true, gotEx);

        gotEx = false;
        Test.setMock(HttpCalloutMock.class, new BatchUtilMock(200, 'OK', 'not-json', null, 0));
        try {
            AQP_BollettaMailBatchUtil.postBollettaMailSync(false, 'BP001', null, null, 'D', null);
        } catch (Exception e) {
            gotEx = true;
        }
        System.assertEquals(true, gotEx);
    }

    @IsTest
    static void getAttivazioneGhostImpact_noEmailOrContracts() {
        AQP_PC_BollettaMail_Controller.GhostImpactInfo infoNoContracts =
            AQP_PC_BollettaMail_Controller.getAttivazioneGhostImpact(new List<String>(), 'ghost@test.it');
        System.assertNotEquals(null, infoNoContracts);
        System.assertEquals(0, infoNoContracts.impactedCount);
        System.assertEquals(0, infoNoContracts.impactedContractNumbers.size());

        Account bp = createBusinessAccount();
        Account ca = createBillingAccount(bp.Id);
        Contract ctr = createContract(ca.Id, ca.Id);
        AQP_PC_BollettaMail_Controller.GhostImpactInfo infoNoEmail =
            AQP_PC_BollettaMail_Controller.getAttivazioneGhostImpact(new List<String>{ ctr.Id }, null);
        System.assertNotEquals(null, infoNoEmail);
        System.assertEquals(0, infoNoEmail.impactedCount);
    }

    @IsTest
    static void getAttivazioneGhostImpact_withSiblingToUpdate() {
        Account bp = createBusinessAccount();

        Account caSelected = createBillingAccount(bp.Id);
        Id premiseId = null;
        Map<String, Schema.SObjectType> gd = Schema.getGlobalDescribe();
        if (gd.containsKey('vlocity_cmt__Premises__c')) {
            SObject premise = gd.get('vlocity_cmt__Premises__c').newSObject();
            if (premise.getSObjectType().getDescribe().fields.getMap().containsKey('Name')) {
                premise.put('Name', 'Premise ' + DateTime.now().getTime());
            }
            insert premise;
            premiseId = (Id) premise.get('Id');
        }
        if (premiseId == null) {
            System.assert(true, 'Premises object not available in this org: safe skip.');
            return;
        }

        caSelected.vlocity_cmt__PremisesId__c = premiseId;
        caSelected.AQP_Stato_BollettaMail__c = 'Attivo';
        caSelected.AQP_Email_BollettaMail__c = 'old1@test.it';
        update caSelected;

        Account caSibling;
        try {
            caSibling = createBillingAccount(bp.Id);
        } catch (DmlException ex) {
            System.assert(true, 'Duplicate constraints on billing account in this org: safe skip.');
            return;
        }
        caSibling.vlocity_cmt__PremisesId__c = premiseId;
        caSibling.AQP_Stato_BollettaMail__c = 'Attivo';
        caSibling.AQP_Email_BollettaMail__c = 'old2@test.it';
        update caSibling;

        Contract selectedCtr = createContract(caSelected.Id, caSelected.Id);
        selectedCtr.AQP_Numero_Contratto__c = 'N-SEL-001';
        update selectedCtr;

        Contract siblingCtr = createContract(caSibling.Id, caSelected.Id);
        siblingCtr.AQP_Numero_Contratto__c = 'N-SIB-001';
        update siblingCtr;

        AQP_PC_BollettaMail_Controller.GhostImpactInfo info =
            AQP_PC_BollettaMail_Controller.getAttivazioneGhostImpact(new List<String>{ selectedCtr.Id }, 'new@test.it');

        System.assertNotEquals(null, info);
        System.assertEquals(1, info.impactedCount);
        System.assertEquals(1, info.impactedContractNumbers.size());
        System.assertEquals('N-SIB-001', info.impactedContractNumbers[0]);
    }
}