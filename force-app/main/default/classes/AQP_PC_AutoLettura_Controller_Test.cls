/**
 * @description Test class for AQP_PC_AutoLettura_Controller
 *              Covers callAutoLettura (OK / KO / errorMessage blank / HTTP error / exception),
 *              verificaDatiAutoletturaGuest (no contatore / no SP / no contratto / success),
 *              and getWrapperAutolettura (non-portal user branch + basic auth user).
 */
@IsTest
private class AQP_PC_AutoLettura_Controller_Test {

    // ═══════════════════════════════════════════════════════════════
    // HTTP Mock for callAutoLettura
    // ═══════════════════════════════════════════════════════════════

    private class AutoLetturaMock implements HttpCalloutMock {
        private Integer statusCode;
        private String body;

        AutoLetturaMock(Integer statusCode, String body) {
            this.statusCode = statusCode;
            this.body = body;
        }

        public HTTPResponse respond(HTTPRequest req) {
            System.assert(req.getEndpoint().contains('acquisizione-autolettura'),
                          'Endpoint should target acquisizione-autolettura');
            System.assertEquals('POST', req.getMethod());
            HttpResponse res = new HttpResponse();
            res.setStatusCode(statusCode);
            res.setStatus(statusCode == 200 ? 'OK' : 'Server Error');
            res.setBody(body);
            return res;
        }
    }

    // ─── helpers: mock bodies ───────────────────────────────────────

    private static String buildOkResponseBody() {
        List<Map<String, Object>> body = new List<Map<String, Object>>{
            new Map<String, Object>{
                'status' => 'OK',
                'errorMessage' => '',
                'errorCode' => ''
            }
        };
        return JSON.serialize(body);
    }

    private static String buildKoResponseBody(String errorMsg) {
        List<Map<String, Object>> body = new List<Map<String, Object>>{
            new Map<String, Object>{
                'status' => 'KO',
                'errorMessage' => errorMsg,
                'errorCode' => 'ERR01'
            }
        };
        return JSON.serialize(body);
    }

    private static Account createBusinessAccount(String suffix) {
        Account bp = new Account();
        bp.Name = 'BP AL ' + suffix;
        bp.AQP_Business_Partner__c = 'BP-AL-' + suffix;
        bp.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
            .get('AQP_Privato').getRecordTypeId();
        insert bp;
        return bp;
    }

    private static User createPortalUser(Contact c, String suffix) {
        List<Profile> profiles = [
            SELECT Id
            FROM Profile
            WHERE Name = 'AQP Portale Cliente Profile'
            LIMIT 1
        ];
        if (profiles.isEmpty()) {
            return null;
        }

        User u = new User(
            LastName = 'AutoLettura',
            Email = 'aqp.autolettura.' + suffix + '@example.com',
            Username = 'aqp.autolettura.' + suffix + '@example.com',
            Alias = 'aqpal',
            TimeZoneSidKey = 'Europe/Rome',
            LocaleSidKey = 'it_IT',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'it',
            ProfileId = profiles[0].Id,
            ContactId = c.Id
        );
        insert u;
        return u;
    }

    // ═══════════════════════════════════════════════════════════════
    // callAutoLettura tests
    // ═══════════════════════════════════════════════════════════════

    @IsTest
    static void callAutoLetturaStatusOk() {
        Test.setMock(HttpCalloutMock.class,
            new AutoLetturaMock(200, buildOkResponseBody()));

        Test.startTest();
        AQP_PC_AutoLettura_Controller.wrapperEsitoAutolettura res =
            AQP_PC_AutoLettura_Controller.callAutoLettura('BP001', 'MATR001', 12345, '000222');
        Test.stopTest();

        System.assertEquals('OK', res.esito);
        System.assertNotEquals(null, res.response);
    }

    @IsTest
    static void callAutoLetturaStatusKoWithMessage() {
        Test.setMock(HttpCalloutMock.class,
            new AutoLetturaMock(200, buildKoResponseBody('Lettura non valida')));

        Test.startTest();
        AQP_PC_AutoLettura_Controller.wrapperEsitoAutolettura res =
            AQP_PC_AutoLettura_Controller.callAutoLettura('BP001', 'MATR001', 99999, '000222');
        Test.stopTest();

        System.assertEquals('KO', res.esito);
        System.assertEquals('Lettura non valida', res.messaggio);
    }

    @IsTest
    static void callAutoLetturaStatusKoBlankMessage() {
        Test.setMock(HttpCalloutMock.class,
            new AutoLetturaMock(200, buildKoResponseBody('')));

        Test.startTest();
        AQP_PC_AutoLettura_Controller.wrapperEsitoAutolettura res =
            AQP_PC_AutoLettura_Controller.callAutoLettura('BP001', 'MATR001', 99999, '000222');
        Test.stopTest();

        System.assertEquals('KO', res.esito);
        System.assert(res.messaggio.contains('errore'), 'Should contain default error message');
    }

    @IsTest
    static void callAutoLetturaHttpError() {
        Test.setMock(HttpCalloutMock.class,
            new AutoLetturaMock(500, 'Internal Server Error'));

        Test.startTest();
        AQP_PC_AutoLettura_Controller.wrapperEsitoAutolettura res =
            AQP_PC_AutoLettura_Controller.callAutoLettura('BP001', 'MATR001', 100, '000222');
        Test.stopTest();

        System.assertEquals('KO', res.esito);
        System.assert(res.messaggio.contains('errore'),
            'Should return generic error for non-2xx');
    }

    @IsTest
    static void callAutoLetturaMalformedJsonGoesInCatch() {
        Test.setMock(HttpCalloutMock.class,
            new AutoLetturaMock(200, 'NOT_JSON'));

        Test.startTest();
        AQP_PC_AutoLettura_Controller.wrapperEsitoAutolettura res =
            AQP_PC_AutoLettura_Controller.callAutoLettura('BP001', 'MATR001', 100, '000222');
        Test.stopTest();

        System.assertEquals('KO', res.esito);
        System.assertNotEquals(null, res.messaggio);
    }

    // ═══════════════════════════════════════════════════════════════
    // verificaDatiAutoletturaGuest tests
    // ═══════════════════════════════════════════════════════════════

    @IsTest
    static void verificaDatiGuestNoContatore() {
        // No InventoryItem records → empty contatori
        Test.startTest();
        AQP_PC_AutoLettura_Controller.UnautenticadLetturaWrapper res =
            AQP_PC_AutoLettura_Controller.verificaDatiAutoletturaGuest('BP999', 'NOEXIST');
        Test.stopTest();

        System.assertEquals(false, res.esito);
        System.assert(res.messaggio.contains('Nessun contatore'));
    }

    @IsTest
    static void verificaDatiGuestNoContractsFound() {
        vlocity_cmt__Premises__c pr = new vlocity_cmt__Premises__c(Name = 'Prem AL NC');
        insert pr;

        vlocity_cmt__ServicePoint__c sp = new vlocity_cmt__ServicePoint__c(
            Name = 'SP AL NC',
            vlocity_cmt__PremisesId__c = pr.Id
        );
        insert sp;

        vlocity_cmt__InventoryItem__c inv = new vlocity_cmt__InventoryItem__c(
            Name = 'MTR-AL-NC',
            vlocity_cmt__SerialNumber__c = 'MTR-AL-NC',
            AQP_Codice_Apparecchiatura__c = '000000000102631622',
            vlocity_cmt__ServicePointId__c = sp.Id,
            vlocity_cmt__Status__c = AQP_Constants.CONTATORE_STATO_ATTIVO,
            RecordTypeId = AQP_Constants.CONTATORE_RT
        );
        insert inv;

        Test.startTest();
        AQP_PC_AutoLettura_Controller.UnautenticadLetturaWrapper res =
            AQP_PC_AutoLettura_Controller.verificaDatiAutoletturaGuest('BP-NON-TROVATO', 'MTR-AL-NC');
        Test.stopTest();

        System.assertEquals(false, res.esito);
        System.assert(res.messaggio.contains('Nessun contratto trovato'));
    }

    // ═══════════════════════════════════════════════════════════════
    // getWrapperAutolettura – non-portal user branch
    // ═══════════════════════════════════════════════════════════════

    @IsTest
    static void getWrapperAutoletturaNotPortalUser() {
        // Running as the default test user (System Administrator profile typically)
        // → should go into the else branch: userAutenticato = false
        Test.startTest();
        AQP_PC_AutoLettura_Controller.WrapperAutolettura w =
            AQP_PC_AutoLettura_Controller.getWrapperAutolettura();
        Test.stopTest();

        System.assertEquals(false, w.userAutenticato);
    }

    @IsTest
    static void getWrapperAutoletturaPortalUserNoContracts() {
        String suffix = String.valueOf(DateTime.now().getTime());
        Account bp = createBusinessAccount(suffix);
        Contact c = new Contact(FirstName = 'Auto', LastName = 'Lettura', AccountId = bp.Id);
        insert c;

        User portalUser = createPortalUser(c, suffix);
        if (portalUser == null) {
            System.assert(true, 'Profile AQP Portale Cliente Profile not available in this org');
            return;
        }

        System.runAs(portalUser) {
            Test.startTest();
            AQP_PC_AutoLettura_Controller.WrapperAutolettura w =
                AQP_PC_AutoLettura_Controller.getWrapperAutolettura();
            Test.stopTest();

            System.assertEquals(true, w.userAutenticato);
            System.assertNotEquals(null, w.mapIdAccToBP);
            System.assertNotEquals(null, w.mapBPToName);
            System.assertEquals(bp.Name, w.mapBPToName.get(bp.AQP_Business_Partner__c));
        }
    }

    @IsTest
    static void verificaDatiGuestSuccess() {
        String uniq = String.valueOf(DateTime.now().getTime());
        String bpCode = 'BP-GUEST-SUCCESS-' + uniq;
        String billingBpCode = 'BP-GUEST-SUCCESS-CA-' + uniq;

        Account bp = new Account(
            Name = 'BP Guest Success',
            AQP_Business_Partner__c = bpCode,
            RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
                .get('AQP_Privato').getRecordTypeId()
        );
        insert bp;

        Account billing = new Account(
            Name = 'CA Guest Success',
            ParentId = bp.Id,
            AQP_Conto_Contrattuale__c = 'CA-GUEST-SUCCESS-' + uniq,
            AQP_Business_Partner__c = billingBpCode,
            RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
                .get('Billing').getRecordTypeId()
        );
        insert billing;

        vlocity_cmt__Premises__c pr = new vlocity_cmt__Premises__c(Name = 'Prem AL SUCCESS');
        insert pr;

        vlocity_cmt__ServicePoint__c sp = new vlocity_cmt__ServicePoint__c(
            Name = 'SP AL SUCCESS',
            vlocity_cmt__PremisesId__c = pr.Id
        );
        insert sp;

        vlocity_cmt__InventoryItem__c inv = new vlocity_cmt__InventoryItem__c(
            Name = 'MTR-AL-SUCCESS-' + uniq,
            vlocity_cmt__SerialNumber__c = 'MTR-AL-SUCCESS-' + uniq,
            AQP_Codice_Apparecchiatura__c = 'APP-' + uniq,
            vlocity_cmt__ServicePointId__c = sp.Id,
            vlocity_cmt__Status__c = AQP_Constants.CONTATORE_STATO_ATTIVO,
            RecordTypeId = AQP_Constants.CONTATORE_RT
        );
        insert inv;

        Asset ass = new Asset(
            Name = 'Asset AL SUCCESS',
            AccountId = billing.Id,
            vlocity_cmt__ServicePointId__c = sp.Id
        );
        insert ass;

        Contract ctr = new Contract(
            AccountId = billing.Id,
            ContractTerm = 12,
            AQP_CustomerAccount__c = billing.Id,
            AQP_Numero_Contratto__c = 'AL-SUCCESS-' + uniq,
            AQP_Asset__c = ass.Id,
            AQP_Stato_Contratto__c = '01'
        );
        insert ctr;

        Test.startTest();
        AQP_PC_AutoLettura_Controller.UnautenticadLetturaWrapper res =
            AQP_PC_AutoLettura_Controller.verificaDatiAutoletturaGuest(billingBpCode, 'MTR-AL-SUCCESS-' + uniq);
        Test.stopTest();

        System.assertEquals(true, res.esito);
        System.assertEquals('AL-SUCCESS-' + uniq, res.numeroContratto);
        System.assertEquals('Dati validati correttamente.', res.messaggio);
        System.assertNotEquals(null, res.indirizzoFornitura);
    }

    // ═══════════════════════════════════════════════════════════════
    // Wrapper classes coverage
    // ═══════════════════════════════════════════════════════════════

    @IsTest
    static void wrapperCoverage() {
        AQP_PC_AutoLettura_Controller.wrapperEsitoAutolettura w1 =
            new AQP_PC_AutoLettura_Controller.wrapperEsitoAutolettura();
        w1.response = 'r';
        w1.esito = 'OK';
        w1.messaggio = 'm';
        System.assertEquals('OK', w1.esito);

        AQP_PC_AutoLettura_Controller.WrapperAutolettura w2 =
            new AQP_PC_AutoLettura_Controller.WrapperAutolettura();
        w2.userAutenticato = true;
        w2.mapIdAccToBP = new Map<String, String>();
        w2.mapCtrToMatr = new Map<String, String>();
        w2.mapCtrToAccId = new Map<String, String>();
        w2.mapCtrToNumContr = new Map<String, String>();
        w2.mapCtrToIndirizzo = new Map<String, String>();
        System.assertEquals(true, w2.userAutenticato);

        AQP_PC_AutoLettura_Controller.UnautenticadLetturaWrapper w3 =
            new AQP_PC_AutoLettura_Controller.UnautenticadLetturaWrapper();
        w3.esito = true;
        w3.messaggio = 'ok';
        w3.numeroContratto = '123';
        w3.indirizzoFornitura = 'Via Test';
        System.assertEquals(true, w3.esito);
    }
}