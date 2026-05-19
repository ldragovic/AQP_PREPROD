/**
 * @description Test class for AQP_callSAPWS.
 *              Covers createBPfromFlow, createCAFromFlow, invokeMethod,
 *              callCreateBPWSSapStatic/callCreateCAWSSapStatic paths,
 *              and all inner wrapper classes.
 */
@IsTest
private class AQP_callSAPWS_Test {

    // ──────────────────────────────────────────────────────────────
    // HTTP Mocks
    // ──────────────────────────────────────────────────────────────

    /** BP created successfully → RISPOSTA = 'BP123456' */
    private class MockBpOK implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"ESITO":"OK","DESCRIZIONE_ESITO":"BP creato con successo","RISPOSTA":"BP123456"}');
            return res;
        }
    }

    /** BP already exists → triggers UnfreezeBP flow */
    private class MockBpUnfreeze implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"ESITO":"KO","DESCRIZIONE_ESITO":"esiste già un business partner","RISPOSTA":null}');
            return res;
        }
    }

    /** BP creation failed with functional error (no 'error' word in desc → ERR- path → KO esito) */
    private class MockBpFunctionalKO implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"ESITO":"KO","DESCRIZIONE_ESITO":"Codice fiscale non valido","RISPOSTA":null}');
            return res;
        }
    }

    /** BP creation technical error (RISPOSTA null, desc contains 'error' → ERROR esito) */
    private class MockBpTechnicalError implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"ESITO":"KO","DESCRIZIONE_ESITO":"Connection error to SAP","RISPOSTA":null}');
            return res;
        }
    }

    /** CA created successfully → ID_OGGETTO = 'CA123456' */
    private class MockCaOK implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"ESITO":"OK","ID_CALLOUT":"CALL001","ID_OGGETTO":"CA123456","T_MSG":[]}');
            return res;
        }
    }

    /** CA functional error (T_MSG.TEXT has no 'error' → ERR- → KO esito) */
    private class MockCaFunctionalKO implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"ESITO":"KO","ID_CALLOUT":"CALL001","ID_OGGETTO":null,"T_MSG":[{"CODESITO":"E001","MSGNR":"001","TEXT":"ID Indirizzo non trovato"}]}');
            return res;
        }
    }

    /** CA technical error (ESITO=KO, T_MSG.TEXT contains 'error' → ERROR esito) */
    private class MockCaTechnicalError implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"ESITO":"KO","ID_CALLOUT":"CALL001","ID_OGGETTO":null,"T_MSG":[{"CODESITO":"E500","MSGNR":"500","TEXT":"Connection error to SAP"}]}');
            return res;
        }
    }

    // ──────────────────────────────────────────────────────────────
    // Test Setup
    // ──────────────────────────────────────────────────────────────

    @TestSetup
    static void setupData() {
        AQP_Integrazioni__c integrazione = new AQP_Integrazioni__c(
            Name = 'AQP_createBPCA',
            AQP_Path__c = 'callout:AQP_SAP_createBPCA',
            AQP_Method__c = 'POST',
            AQP_Client_Id__c = 'testClientId',
            AQP_Client_Secret__c = 'testClientSecret'
        );
        insert integrazione;

        // Tassonomia generica richiesta dalla validation rule del Case
        AQP_TestSetupClass.createTassonomiaNuovoContratto();
    }

    // Recupera la Tassonomia creata nel @TestSetup
    private static AQP_Tassonomia__c getTassonomia() {
        return [SELECT Id, AQP_Record_Type_DeveloperName__c FROM AQP_Tassonomia__c LIMIT 1];
    }

    // Crea un Case valido (con Tassonomia) impostando il Processo
    private static Case buildCaseWithProcesso(String processo) {
        AQP_Tassonomia__c tax = getTassonomia();
        Id rtId = AQP_TestDataFactory.getRecordTypeIdForObject(
            Case.SObjectType, tax.AQP_Record_Type_DeveloperName__c
        );
        Case c = new AQP_TestDataFactory.CaseBuilder(rtId, tax.Id).buildAndSave();
        // A before-insert flow may overwrite AQP_Processo__c from the tassonomia;
        // force the desired value via a separate update.
        update new Case(Id = c.Id, AQP_Processo__c = processo);
        c.AQP_Processo__c = processo;
        return c;
    }

    // ──────────────────────────────────────────────────────────────
    // Helpers
    // ──────────────────────────────────────────────────────────────

    private static Map<String, Object> buildSampleInput() {
        return new Map<String, Object>{
            'newAccFirstName'                   => 'Mario',
            'newAccLastName'                    => 'Rossi',
            'newAccSesso'                       => 'M',
            'newAccIvaInUso'                    => 'ZPERS',
            'otp_newRefEmail'                   => 'mario.rossi@test.it',
            'otp_newRefMobilePhone'             => '+39333123456',
            'newAccPhone'                       => '+39333123456',
            'newAccNumIdIscrizione'             => null,
            'newAccTipoRegistro'                => null,
            'newAccCF_PIVA'                     => 'RSSMRA80A01H703Z',
            'newAccCategoria'                   => 'ZPERS',
            'newAccRagSoc'                      => null,
            'newAccLuogoNascita'                => 'Roma',
            'newAccDataNascita'                 => '1980-01-01',
            'newAccResidenzaStreet'             => 'Via Roma',
            'newAccresidenzaNcivico'            => '1',
            'newAccResidenzaCity'               => 'Bari',
            'newAccResidenzaPostalCode'         => '70100',
            'newAccresidenzaLocalita'           => null,
            'newAccResidenzaCountry'            => 'IT',
            'newAccResidenzaProvince'           => 'BA',
            'newAccFatturazioneStreet'          => 'Via Roma',
            'newAccfatturazioneNcivico'         => '1',
            'newAccFatturazioneCity'            => 'Bari',
            'newAccFatturazionePostalCode'      => '70100',
            'newAccfatturazioneLocalita'        => null,
            'newAccFatturazioneCountry'         => 'IT',
            'newAccFatturazioneProvince'        => 'BA',
            'newAccFatturazionePresso'          => null,
            'newAccTipoCFPI'                    => 'CF',
            'isResidenzaDifferentFatturazione'  => 'N',
            'newAccProvImpianto'                => 'BA',
            'newAccCUP'                         => null,
            'newAccCIG'                         => null,
            'newAccIPA_B2B'                     => null,
            'newAccIPA_B2G'                     => null,
            'newAcc_dataDetermina'              => null,
            'newAcc_numeroDetermina'            => null
        };
    }

    // ──────────────────────────────────────────────────────────────
    // Tests — createBPfromFlow
    // ──────────────────────────────────────────────────────────────

    @IsTest
    static void testCreateBPfromFlow_Voltura_SkipsCallout() {
        Case c = buildCaseWithProcesso('Voltura');

        Test.startTest();
        AQP_callSAPWS.wrapperChiamateSAP result = AQP_callSAPWS.createBPfromFlow(
            JSON.serialize(buildSampleInput()), c.Id
        );
        Test.stopTest();

        System.assertEquals('Voltura', result.esito, 'Expected esito=Voltura, callout skipped');
    }

    @IsTest
    static void testCreateBPfromFlow_InnovazioneVoltura_SkipsCallout() {
        Case c = buildCaseWithProcesso('InnovazioneVoltura');

        Test.startTest();
        AQP_callSAPWS.wrapperChiamateSAP result = AQP_callSAPWS.createBPfromFlow(
            JSON.serialize(buildSampleInput()), c.Id
        );
        Test.stopTest();

        System.assertEquals('InnovazioneVoltura', result.esito);
    }

    @IsTest
    static void testCreateBPfromFlow_OK() {
        Case c = buildCaseWithProcesso('NuovoContratto');

        Test.setMock(HttpCalloutMock.class, new MockBpOK());
        Test.startTest();
        AQP_callSAPWS.wrapperChiamateSAP result = AQP_callSAPWS.createBPfromFlow(
            JSON.serialize(buildSampleInput()), c.Id
        );
        Test.stopTest();

        System.assertEquals('OK', result.esito, 'Expected esito=OK');
        System.assertEquals('BP123456', result.bp, 'Expected bp=BP123456');
    }

    @IsTest
    static void testCreateBPfromFlow_UnfreezeBP() {
        Case c = buildCaseWithProcesso('NuovoContratto');

        Test.setMock(HttpCalloutMock.class, new MockBpUnfreeze());
        Test.startTest();
        AQP_callSAPWS.wrapperChiamateSAP result = AQP_callSAPWS.createBPfromFlow(
            JSON.serialize(buildSampleInput()), c.Id
        );
        Test.stopTest();

        System.assertEquals('UnfreezeBP', result.esito, 'Expected esito=UnfreezeBP');
    }

    @IsTest
    static void testCreateBPfromFlow_FunctionalKO() {
        Case c = buildCaseWithProcesso('NuovoContratto');

        Test.setMock(HttpCalloutMock.class, new MockBpFunctionalKO());
        Test.startTest();
        AQP_callSAPWS.wrapperChiamateSAP result = AQP_callSAPWS.createBPfromFlow(
            JSON.serialize(buildSampleInput()), c.Id
        );
        Test.stopTest();

        System.assertEquals('KO', result.esito, 'Expected esito=KO for functional error');
        System.assertNotEquals(null, result.errore, 'Expected errore to be populated');
    }

    @IsTest
    static void testCreateBPfromFlow_TechnicalError() {
        Case c = buildCaseWithProcesso('NuovoContratto');

        Test.setMock(HttpCalloutMock.class, new MockBpTechnicalError());
        Test.startTest();
        AQP_callSAPWS.wrapperChiamateSAP result = AQP_callSAPWS.createBPfromFlow(
            JSON.serialize(buildSampleInput()), c.Id
        );
        Test.stopTest();

        System.assertEquals('ERROR', result.esito, 'Expected esito=ERROR for technical error');
    }

    // ──────────────────────────────────────────────────────────────
    // Tests — createCAFromFlow
    // ──────────────────────────────────────────────────────────────

    @IsTest
    static void testCreateCAFromFlow_Voltura_SkipsCallout() {
        Case c = buildCaseWithProcesso('Voltura');

        Test.startTest();
        AQP_callSAPWS.wrapperChiamateSAP result = AQP_callSAPWS.createCAFromFlow(
            JSON.serialize(buildSampleInput()), 'BP123456', c.Id
        );
        Test.stopTest();

        System.assertEquals('Voltura', result.esito);
    }

    @IsTest
    static void testCreateCAFromFlow_TBDBpCode_ReturnsError() {
        Case c = buildCaseWithProcesso('NuovoContratto');

        Test.startTest();
        AQP_callSAPWS.wrapperChiamateSAP result = AQP_callSAPWS.createCAFromFlow(
            JSON.serialize(buildSampleInput()), '"TBD_2024-01-01 00:00:00"', c.Id
        );
        Test.stopTest();

        System.assertEquals('ERROR', result.esito, 'Expected ERROR for TBD_ BPCode');
    }

    @IsTest
    static void testCreateCAFromFlow_OK() {
        Case c = buildCaseWithProcesso('NuovoContratto');

        Test.setMock(HttpCalloutMock.class, new MockCaOK());
        Test.startTest();
        AQP_callSAPWS.wrapperChiamateSAP result = AQP_callSAPWS.createCAFromFlow(
            JSON.serialize(buildSampleInput()), 'BP123456', c.Id
        );
        Test.stopTest();

        System.assertEquals('OK', result.esito, 'Expected esito=OK');
        System.assertEquals('CA123456', result.ca, 'Expected ca=CA123456');
    }

    @IsTest
    static void testCreateCAFromFlow_FunctionalKO() {
        Case c = buildCaseWithProcesso('NuovoContratto');

        Test.setMock(HttpCalloutMock.class, new MockCaFunctionalKO());
        Test.startTest();
        AQP_callSAPWS.wrapperChiamateSAP result = AQP_callSAPWS.createCAFromFlow(
            JSON.serialize(buildSampleInput()), 'BP123456', c.Id
        );
        Test.stopTest();

        System.assertEquals('KO', result.esito, 'Expected esito=KO for functional error');
        System.assertNotEquals(null, result.errore);
    }

    @IsTest
    static void testCreateCAFromFlow_TechnicalError() {
        Case c = buildCaseWithProcesso('NuovoContratto');

        Test.setMock(HttpCalloutMock.class, new MockCaTechnicalError());
        Test.startTest();
        AQP_callSAPWS.wrapperChiamateSAP result = AQP_callSAPWS.createCAFromFlow(
            JSON.serialize(buildSampleInput()), 'BP123456', c.Id
        );
        Test.stopTest();

        System.assertEquals('ERROR', result.esito, 'Expected esito=ERROR for technical CA error');
    }

    // ──────────────────────────────────────────────────────────────
    // Tests — invokeMethod (VlocityOpenInterface)
    // ──────────────────────────────────────────────────────────────

    @IsTest
    static void testInvokeMethod_CreateBP_OK() {
        Map<String, Object> input = buildSampleInput();
        Map<String, Object> outMap = new Map<String, Object>();
        Map<String, Object> options = new Map<String, Object>();

        Test.setMock(HttpCalloutMock.class, new MockBpOK());
        Test.startTest();
        AQP_callSAPWS instance = new AQP_callSAPWS();
        Boolean b = instance.invokeMethod('createBP', input, outMap, options);
        Test.stopTest();

        System.assertEquals(true, b, 'invokeMethod should always return true');
        System.assert(outMap.containsKey('"BPCode"'), 'Expected BPCode in outMap');
    }

    @IsTest
    static void testInvokeMethod_CreateBP_Error() {
        Map<String, Object> input = buildSampleInput();
        Map<String, Object> outMap = new Map<String, Object>();
        Map<String, Object> options = new Map<String, Object>();

        // Mock returns RISPOSTA = null and no 'error' word → returns 'ERR-...' → callCreateBPWSSap returns 'Error'
        Test.setMock(HttpCalloutMock.class, new MockBpFunctionalKO());
        Test.startTest();
        AQP_callSAPWS instance = new AQP_callSAPWS();
        Boolean b = instance.invokeMethod('createBP', input, outMap, options);
        Test.stopTest();

        System.assertEquals(true, b, 'invokeMethod should always return true');
    }

    @IsTest
    static void testInvokeMethod_UnknownMethod() {
        Map<String, Object> input = new Map<String, Object>();
        Map<String, Object> outMap = new Map<String, Object>();
        Map<String, Object> options = new Map<String, Object>();

        Test.startTest();
        AQP_callSAPWS instance = new AQP_callSAPWS();
        Boolean b = instance.invokeMethod('unknownMethod', input, outMap, options);
        Test.stopTest();

        System.assertEquals(true, b, 'invokeMethod should return true even for unknown method');
    }

    // ──────────────────────────────────────────────────────────────
    // Tests — Inner Classes
    // ──────────────────────────────────────────────────────────────

    @IsTest
    static void testInnerClassWrappers() {
        AQP_callSAPWS.wrapperChiamateSAP wrp = new AQP_callSAPWS.wrapperChiamateSAP();
        wrp.esito = 'OK';
        wrp.errore = null;
        wrp.bp = 'BP001';
        wrp.ca = 'CA001';
        System.assertEquals('OK', wrp.esito);
        System.assertEquals('BP001', wrp.bp);
        System.assertEquals('CA001', wrp.ca);
        System.assertEquals(null, wrp.errore);

        AQP_callSAPWS.SAPBPRequest bpReq = new AQP_callSAPWS.SAPBPRequest();
        bpReq.NOME = 'Mario';
        bpReq.COGNOME = 'Rossi';
        bpReq.SESSO = 'M';
        bpReq.CODICE_FISCALE_PIVA = 'RSSMRA80A01H703Z';
        System.assertEquals('Mario', bpReq.NOME);

        AQP_callSAPWS.SAPBPResponse bpResp = new AQP_callSAPWS.SAPBPResponse();
        bpResp.ESITO = 'OK';
        bpResp.RISPOSTA = 'BP123456';
        System.assertEquals('OK', bpResp.ESITO);

        AQP_callSAPWS.IndirizzoResidenza ire = new AQP_callSAPWS.IndirizzoResidenza();
        ire.VIA = 'Via Roma';
        ire.CAP = '70100';
        System.assertEquals('Via Roma', ire.VIA);

        AQP_callSAPWS.IndirizzoFatturazione ifa = new AQP_callSAPWS.IndirizzoFatturazione();
        ifa.VIA = 'Via Bari';
        ifa.PRESSO = 'c/o Test';
        System.assertEquals('Via Bari', ifa.VIA);
    }

    // ──────────────────────────────────────────────────────────────
    // Additional Coverage — createBPfromFlow exception catch + invokeMethod createCA/createSingleCA
    // ──────────────────────────────────────────────────────────────

    @IsTest
    static void testCreateBPfromFlow_InvalidJsonInput_CatchBlock() {
        // Passing non-JSON string as input causes Json.deserializeUntyped to throw,
        // which is caught by the outer catch in createBPfromFlow (covers lines ~81-86).
        Case c = buildCaseWithProcesso('NuovoContratto');

        Test.startTest();
        AQP_callSAPWS.wrapperChiamateSAP result = AQP_callSAPWS.createBPfromFlow(
            'INVALID_JSON_INPUT', c.Id
        );
        Test.stopTest();

        System.assertEquals('ERROR', result.esito, 'Expected ERROR from exception catch');
    }

    @IsTest
    static void testInvokeMethod_CreateCA_OK() {
        // Input in Vlocity format: '{ "BPCode":"BP123456", error: "none" }'
        // After split on ', error:' and appending '}' -> '{"BPCode":"BP123456"}'
        Map<String, Object> input = buildSampleInput();
        input.put('CallApexMethodCreateBPSapIntegration', '{"BPCode":"BP123456", error: "none"}');

        Test.setMock(HttpCalloutMock.class, new MockCaOK());
        Test.startTest();
        AQP_callSAPWS ws = new AQP_callSAPWS();
        Boolean result = ws.invokeMethod('createCA', input, new Map<String, Object>(), new Map<String, Object>());
        Test.stopTest();

        System.assertEquals(true, result, 'invokeMethod should always return true');
    }

    @IsTest
    static void testInvokeMethod_CreateSingleCA_OK() {
        // createSingleCA queries Account by accountIdSelection and uses its BP code
        Account acc = new AQP_TestDataFactory.AccountBuilder()
            .withRecordType('AQP_Privato')
            .withBusinessPartner('BP-SNGLCA-TST')
            .buildAndSave();

        Map<String, Object> input = buildSampleInput();
        input.put('accountIdSelection', acc.Id);

        Test.setMock(HttpCalloutMock.class, new MockCaOK());
        Test.startTest();
        AQP_callSAPWS ws = new AQP_callSAPWS();
        Boolean result = ws.invokeMethod('createSingleCA', input, new Map<String, Object>(), new Map<String, Object>());
        Test.stopTest();

        System.assertEquals(true, result, 'invokeMethod should always return true');
    }
}