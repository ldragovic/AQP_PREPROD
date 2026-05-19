/**
 * @description Test class for AQP_RegistrazionePdRWS.
 *              Covers sendRegistrazionePdR (OK, KO, HTTP error, missing fields),
 *              hasMissingRequiredFields, and createIdCallout.
 */
@IsTest
private class AQP_RegistrazionePdRWS_Test {

    // ──────────────────────────────────────────────────────────────
    // HTTP Mocks
    // ──────────────────────────────────────────────────────────────

    private class MockOK implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"ESITO":"OK","ID_CALLOUT":"CALL001","ID_OGGETTO":"OBJ001","T_MSG":[]}');
            return res;
        }
    }

    private class MockKO implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"ESITO":"KO","ID_CALLOUT":"CALL002","ID_OGGETTO":null,"T_MSG":[{"CODESITO":"E001","MSGNR":"001","TEXT":"Piano rateizzazione non ammissibile"}]}');
            return res;
        }
    }

    private class MockHttpError implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(500);
            res.setStatus('Internal Server Error');
            res.setBody('{"error":"Internal Server Error"}');
            return res;
        }
    }

    // ──────────────────────────────────────────────────────────────
    // Test Setup
    // ──────────────────────────────────────────────────────────────

    @TestSetup
    static void setupData() {
        AQP_Integrazioni__c integrazione = new AQP_Integrazioni__c(
            Name = 'AQP_RegistrazionePdR',
            AQP_Path__c = 'callout:AQP_MuleSoft/api/RegistrazionePdR',
            AQP_Method__c = 'POST',
            AQP_Client_Id__c = 'testClientId',
            AQP_Client_Secret__c = 'testClientSecret',
            AQP_Timeout__c = '60000',
            isMock__c = false
        );
        insert integrazione;

        // BP Account — RecordType AQP_Privato bypasses the wizard-only validation rule
        Account bp = new Account(
            Name = 'Test BP RegistrazionePdR',
            AQP_Business_Partner__c = 'BP12345REG',
            RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
                .get('AQP_Privato').getRecordTypeId()
        );
        insert bp;

        // CA Account — RecordType Billing bypasses the wizard-only validation rule
        Account ca = new Account(
            Name = 'Test CA RegistrazionePdR',
            AQP_Conto_Contrattuale__c = 'CA67890REG',
            ParentId = bp.Id,
            RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName()
                .get('Billing').getRecordTypeId()
        );
        insert ca;

        // Tassonomia required by Case validation rule
        AQP_Tassonomia__c tax = new AQP_Tassonomia__c(
            Name = 'Fatturazione - Fattura- Rateizzazione',
            AQP_Codice__c = 'TST_REGPDR',
            AQP_Attivo__c = true,
            Processo_picklist__c = 'Fattura Rateizzazione',
            AQP_Steps__c = '5',
            AQP_Territorialita__c = '',
            AQP_Record_Type_DeveloperName__c = 'AQP_Fattura_Rateizzazione',
            AQP_Macrocategoria__c = 'Fatturazione',
            AQP_Sottocategoria__c = 'Rateizzazione',
            AQP_Categoria__c = 'Fattura',
            Processo__c = 'Fattura Rateizzazione',
            AQP_Web__c = true,
            AQP_APP__c = false
        );
        insert tax;

        Case c = new Case(
            AccountId = bp.Id,
            AQP_BillingAccount__c = ca.Id,
            AQP_TICKET_ID__c = 'TKT-REGPDR-001',
            AQP_Email_Ricontatto__c = 'test.regpdr@test.it',
            AQP_Data_richiesta__c = Date.today(),
            Origin = 'Telefono',
            AQP_Fatture_in_mora__c = false,
            AQP_Tassonomia__c = tax.Id,
            RecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName()
                .get('AQP_Fattura_Rateizzazione').getRecordTypeId()
        );
        insert c;

        // Fattura rateizzazione (checked → goes into FATTURE list)
        Fattura__c fRateizzazione = new Fattura__c(
            Case__c = c.Id,
            RecordTypeId = AQP_Constants.FATTURE_RATEIZZAZIONE_RECORDTYPEID,
            AQP_CheckedPDR__c = true,
            AQP_Numero_Fattura__c = 'FAT-REG-001',
            Name = 'Fattura Rateizzazione REG Test'
        );
        insert fRateizzazione;

        // PDR record → sets Pdr and NRate
        Fattura__c fPdr = new Fattura__c(
            Case__c = c.Id,
            RecordTypeId = AQP_Constants.PDR_RATEIZZAZIONE_RECORDTYPEID,
            AQP_Modello_PDR__c = 'MOD_REG_01',
            AQP_Numero_Rate__c = 6,
            Name = 'PDR Rateizzazione REG Test'
        );
        insert fPdr;
    }

    // ──────────────────────────────────────────────────────────────
    // Tests — hasMissingRequiredFields
    // ──────────────────────────────────────────────────────────────

    @IsTest
    static void testHasMissingRequiredFields_AllPresent() {
        AQP_RegistrazionePdRWS.RegistrazionePdRRequest req = new AQP_RegistrazionePdRWS.RegistrazionePdRRequest();
        req.CaseNumber = 'TKT-001';
        req.IdCallout = 'CALL001';
        req.FATTURE = new List<AQP_RegistrazionePdRWS.FatturaReq>();
        req.Pdr = 'MOD_01';
        req.BP = 'BP12345';
        req.CA = 'CA67890';
        req.DataRichiesta = Date.today();
        req.Email = 'test@test.it';

        Boolean result = AQP_RegistrazionePdRWS.hasMissingRequiredFields(req);

        System.assertEquals(false, result, 'Expected no missing fields when all required fields are set');
    }

    @IsTest
    static void testHasMissingRequiredFields_MissingAll() {
        AQP_RegistrazionePdRWS.RegistrazionePdRRequest req = new AQP_RegistrazionePdRWS.RegistrazionePdRRequest();
        // All null/blank

        Boolean result = AQP_RegistrazionePdRWS.hasMissingRequiredFields(req);

        System.assertEquals(true, result, 'Expected missing fields for empty request');
        System.assertNotEquals(null, AQP_RegistrazionePdRWS.missingFieldList);
        System.assert(AQP_RegistrazionePdRWS.missingFieldList.size() > 0, 'Expected non-empty missing fields list');
    }

    @IsTest
    static void testHasMissingRequiredFields_PartialMissing() {
        AQP_RegistrazionePdRWS.RegistrazionePdRRequest req = new AQP_RegistrazionePdRWS.RegistrazionePdRRequest();
        req.CaseNumber = 'TKT-001';
        req.IdCallout = 'CALL001';
        // Missing: FATTURE, Pdr, BP, CA, DataRichiesta, Email

        Boolean result = AQP_RegistrazionePdRWS.hasMissingRequiredFields(req);

        System.assertEquals(true, result, 'Expected missing fields for partial request');
        System.assert(AQP_RegistrazionePdRWS.missingFieldList.contains('Email'), 'Expected Email in missing list');
    }

    // ──────────────────────────────────────────────────────────────
    // Tests — createIdCallout
    // ──────────────────────────────────────────────────────────────

    @IsTest
    static void testCreateIdCallout() {
        String ticketId = 'TKT-CALLOUT-001';
        String result = AQP_RegistrazionePdRWS.createIdCallout(ticketId);

        System.assertNotEquals(null, result, 'Expected non-null idCallout');
        System.assert(result.startsWith(ticketId), 'Expected idCallout to start with ticketId');
        System.assert(result.length() > ticketId.length(), 'Expected idCallout to be longer than ticketId');
    }

    // ──────────────────────────────────────────────────────────────
    // Tests — sendRegistrazionePdR
    // ──────────────────────────────────────────────────────────────

    @IsTest
    static void testSendRegistrazionePdR_OK() {
        // AQP_TICKET_ID__c is auto-generated on insert; query by the unique email instead
        Case c = [SELECT Id FROM Case WHERE AQP_Email_Ricontatto__c = 'test.regpdr@test.it' LIMIT 1];

        Test.setMock(HttpCalloutMock.class, new MockOK());
        Test.startTest();
        AQP_RegistrazionePdRWS.RegistrazionePdRResponse result = AQP_RegistrazionePdRWS.sendRegistrazionePdR(c.Id);
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals('OK', result.ESITO, 'Expected ESITO = OK');
        System.assertEquals(true, result.success, 'Expected success = true');
    }

    @IsTest
    static void testSendRegistrazionePdR_KO() {
        Case c = [SELECT Id FROM Case WHERE AQP_Email_Ricontatto__c = 'test.regpdr@test.it' LIMIT 1];

        Test.setMock(HttpCalloutMock.class, new MockKO());
        Test.startTest();
        AQP_RegistrazionePdRWS.RegistrazionePdRResponse result = AQP_RegistrazionePdRWS.sendRegistrazionePdR(c.Id);
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals('KO', result.ESITO, 'Expected ESITO = KO');
        System.assertEquals(false, result.success, 'Expected success = false');
    }

    @IsTest
    static void testSendRegistrazionePdR_HttpError() {
        Case c = [SELECT Id FROM Case WHERE AQP_Email_Ricontatto__c = 'test.regpdr@test.it' LIMIT 1];

        Test.setMock(HttpCalloutMock.class, new MockHttpError());
        Test.startTest();
        AQP_RegistrazionePdRWS.RegistrazionePdRResponse result = AQP_RegistrazionePdRWS.sendRegistrazionePdR(c.Id);
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals('KO', result.ESITO, 'Expected ESITO = KO for HTTP error');
        System.assertEquals(false, result.success);
    }

    @IsTest
    static void testSendRegistrazionePdR_MissingFields() {
        // Case with no BP, CA, email → missing required fields → returns KO without callout
        AQP_Tassonomia__c tax = [SELECT Id, AQP_Record_Type_DeveloperName__c FROM AQP_Tassonomia__c LIMIT 1];
        Id rtId = AQP_TestDataFactory.getRecordTypeIdForObject(Case.SObjectType, tax.AQP_Record_Type_DeveloperName__c);
        Case emptyCase = new AQP_TestDataFactory.CaseBuilder(rtId, tax.Id)
            .withTicketId('TKT-REGPDR-EMPTY')
            .withOrigin('Telefono')
            .buildAndSave();

        Test.startTest();
        AQP_RegistrazionePdRWS.RegistrazionePdRResponse result = AQP_RegistrazionePdRWS.sendRegistrazionePdR(emptyCase.Id);
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals('KO', result.ESITO, 'Expected KO when required fields are missing');
        System.assertEquals(false, result.success);
        System.assert(result.message.contains('incomplete') || String.isNotBlank(result.message),
            'Expected error message about missing fields');
    }

    @IsTest
    static void testSendRegistrazionePdR_InvalidCaseId() {
        // Case exists but has no Account/CA/email → hasMissingRequiredFields = true → KO
        AQP_Tassonomia__c tax = [SELECT Id, AQP_Record_Type_DeveloperName__c FROM AQP_Tassonomia__c LIMIT 1];
        Id rtId = AQP_TestDataFactory.getRecordTypeIdForObject(Case.SObjectType, tax.AQP_Record_Type_DeveloperName__c);
        Case dummyCase = new AQP_TestDataFactory.CaseBuilder(rtId, tax.Id)
            .withOrigin('Telefono')
            .buildAndSave();

        Test.startTest();
        AQP_RegistrazionePdRWS.RegistrazionePdRResponse result = AQP_RegistrazionePdRWS.sendRegistrazionePdR(dummyCase.Id);
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals('KO', result.ESITO);
    }

    // ──────────────────────────────────────────────────────────────
    // Tests — Inner Classes
    // ──────────────────────────────────────────────────────────────

    @IsTest
    static void testInnerClasses() {
        AQP_RegistrazionePdRWS.FatturaReq f = new AQP_RegistrazionePdRWS.FatturaReq();
        f.Fattura = 'FAT-INNER-001';
        System.assertEquals('FAT-INNER-001', f.Fattura);

        AQP_RegistrazionePdRWS.T_MSG t = new AQP_RegistrazionePdRWS.T_MSG();
        t.CODESITO = 'E001';
        t.MSGNR = '001';
        t.TEXT = 'Errore di test';
        System.assertEquals('E001', t.CODESITO);
        System.assertEquals('001', t.MSGNR);
        System.assertEquals('Errore di test', t.TEXT);

        AQP_RegistrazionePdRWS.RegistrazionePdRRequest req = new AQP_RegistrazionePdRWS.RegistrazionePdRRequest();
        req.CaseNumber = 'TKT-INNER';
        req.BP = 'BP999';
        req.CA = 'CA999';
        req.Email = 'inner@test.it';
        req.NRate = '12';
        System.assertEquals('TKT-INNER', req.CaseNumber);

        AQP_RegistrazionePdRWS.RegistrazionePdRResponse resp = new AQP_RegistrazionePdRWS.RegistrazionePdRResponse();
        resp.ESITO = 'OK';
        resp.ID_CALLOUT = 'CALL-INNER';
        resp.ID_OGGETTO = 'OBJ-INNER';
        resp.success = true;
        resp.message = 'Success';
        System.assertEquals('OK', resp.ESITO);
        System.assertEquals(true, resp.success);
    }
}