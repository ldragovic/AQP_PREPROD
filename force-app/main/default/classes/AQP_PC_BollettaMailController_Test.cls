@IsTest
private class AQP_PC_BollettaMailController_Test {
    private class BollettaMailMock implements HttpCalloutMock {
        private Integer statusCode;
        private String statusText;
        private String body;
        private Boolean throwOnCall;
        private String expectedAction;

        BollettaMailMock(Integer statusCode, String statusText, String body, Boolean throwOnCall, String expectedAction) {
            this.statusCode = statusCode;
            this.statusText = statusText;
            this.body = body;
            this.throwOnCall = throwOnCall;
            this.expectedAction = expectedAction;
        }

        public HttpResponse respond(HttpRequest req) {
            if (throwOnCall) {
                throw new CalloutException('Mocked callout error');
            }

            System.assertEquals('POST', req.getMethod());
            System.assertEquals('application/json', req.getHeader('Content-Type'));
            System.assertEquals('callout:AQP_MuleSoft/api/BollettaMail', req.getEndpoint());

            Map<String, Object> payload = (Map<String, Object>) JSON.deserializeUntyped(req.getBody());
            System.assertEquals(expectedAction, (String) payload.get('Azione'));

            HttpResponse res = new HttpResponse();
            res.setStatusCode(statusCode);
            res.setStatus(statusText);
            res.setBody(body);
            return res;
        }
    }

    private static String buildSuccessBody(String caCode, String action, String canale, Boolean esito) {
        return '{"Esito":' +
            String.valueOf(esito).toLowerCase() +
            ',' +
            '"Object_BpResult":{"BP":"BP-001","Azione":"' +
            action +
            '","Email":"a@test.it","Cellulare":"333","Success":true,"Message":"OK"},' +
            '"Array_CaResults":[{"CA":"' +
            caCode +
            '","Azione":"' +
            action +
            '","CanaleAzione":"' +
            canale +
            '","Success":true,"Message":"OK"}]}';
    }

    private static Account createBp(Boolean withBusinessPartner) {
        Account bp = new Account();
        bp.Name = 'BP Test';
        if (withBusinessPartner) {
            bp.AQP_Business_Partner__c = 'BP-001';
        }
        Map<String, Schema.RecordTypeInfo> rtMap = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName();
        if (rtMap.containsKey('AQP_Privato')) {
            bp.RecordTypeId = rtMap.get('AQP_Privato').getRecordTypeId();
        }
        insert bp;
        return bp;
    }

    private static Account createCa(Id parentId, String caCode) {
        Account ca = new Account();
        ca.Name = 'CA Test ' + caCode;
        ca.AQP_Conto_Contrattuale__c = caCode;
        ca.ParentId = parentId;
        Map<String, Schema.RecordTypeInfo> rtMap = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName();
        if (rtMap.containsKey('Billing')) {
            ca.RecordTypeId = rtMap.get('Billing').getRecordTypeId();
        }
        insert ca;
        return ca;
    }

    private static Contract createContract(Id caId, Id bpId) {
        Contract ctr = new Contract();
        ctr.AccountId = caId;
        ctr.ContractTerm = 12;
        ctr.AQP_CustomerAccount__c = bpId;
        ctr.AQP_Numero_Contratto__c = 'NC-' + String.valueOf(DateTime.now().getTime());
        insert ctr;
        return ctr;
    }

    @IsTest
    static void testAttivazioneAndDisattivazione_happyPath() {
        Account bp = createBp(true);
        Account ca = createCa(bp.Id, 'CA-BM-001');
        Contract ctr = createContract(ca.Id, bp.Id);

        Test.setMock(HttpCalloutMock.class, new BollettaMailMock(200, 'OK', buildSuccessBody('CA-BM-001', 'A', 'Email_SMS', true), false, 'A'));

        Test.startTest();
        AQP_PC_BollettaMailController.ResponseWrapper attResp = AQP_PC_BollettaMailController.attivazioneBollettaMail(new List<Id>{ ctr.Id }, '3331234567', 'mail@test.it');
        Test.stopTest();

        System.assertEquals(true, attResp.Esito);
        Account caAfterAtt = [
            SELECT AQP_Stato_BollettaMail__c, AQP_Canale_BollettaMail__c, AQP_Cellulare_BollettaMail__c, AQP_Email_BollettaMail__c
            FROM Account
            WHERE Id = :ca.Id
        ];
        System.assertEquals('Attivo', caAfterAtt.AQP_Stato_BollettaMail__c);
        System.assert(caAfterAtt.AQP_Canale_BollettaMail__c == 'Email;SMS' || caAfterAtt.AQP_Canale_BollettaMail__c == 'SMS;Email');
        System.assertEquals('3331234567', caAfterAtt.AQP_Cellulare_BollettaMail__c);
        System.assertEquals('mail@test.it', caAfterAtt.AQP_Email_BollettaMail__c);

        Test.setMock(HttpCalloutMock.class, new BollettaMailMock(200, 'OK', buildSuccessBody('CA-BM-001', 'D', 'Email_SMS', true), false, 'D'));

        AQP_PC_BollettaMailController.ResponseWrapper disResp = AQP_PC_BollettaMailController.disattivazioneBollettaMail(new List<Id>{ ctr.Id });

        System.assertEquals(true, disResp.Esito);
        Account caAfterDis = [
            SELECT AQP_Stato_BollettaMail__c, AQP_Canale_BollettaMail__c, AQP_Cellulare_BollettaMail__c, AQP_Email_BollettaMail__c
            FROM Account
            WHERE Id = :ca.Id
        ];
        System.assertEquals('Disattivo', caAfterDis.AQP_Stato_BollettaMail__c);
        System.assertEquals(true, String.isBlank(caAfterDis.AQP_Canale_BollettaMail__c));
        System.assertEquals(true, String.isBlank(caAfterDis.AQP_Cellulare_BollettaMail__c));
        System.assertEquals(true, String.isBlank(caAfterDis.AQP_Email_BollettaMail__c));
    }

    @IsTest
    static void testAttivazione_validationErrors() {
        Boolean gotEx = false;
        try {
            AQP_PC_BollettaMailController.attivazioneBollettaMail(new List<Id>(), '333', 'a@test.it');
        } catch (AuraHandledException ex) {
            gotEx = true;
        }
        System.assertEquals(true, gotEx);

        Account bp = createBp(true);
        Account ca = createCa(bp.Id, 'CA-BM-002');
        Contract ctr = createContract(ca.Id, bp.Id);

        gotEx = false;
        try {
            AQP_PC_BollettaMailController.attivazioneBollettaMail(new List<Id>{ ctr.Id }, null, null);
        } catch (AuraHandledException ex) {
            gotEx = true;
        }
        System.assertEquals(true, gotEx);
    }

    @IsTest
    static void testAttivazione_missingBpAndDisattivazioneValidation() {
        Account bp = createBp(true);
        Account ca = createCa(bp.Id, 'CA-BM-003');
        Contract ctr = createContract(ca.Id, null);

        Boolean gotEx = false;
        try {
            AQP_PC_BollettaMailController.attivazioneBollettaMail(new List<Id>{ ctr.Id }, '333', 'a@test.it');
        } catch (AuraHandledException ex) {
            gotEx = true;
        }
        System.assertEquals(true, gotEx);

        gotEx = false;
        try {
            AQP_PC_BollettaMailController.disattivazioneBollettaMail(new List<Id>());
        } catch (AuraHandledException ex) {
            gotEx = true;
        }
        System.assertEquals(true, gotEx);

        gotEx = false;
        try {
            AQP_PC_BollettaMailController.disattivazioneBollettaMail(new List<Id>{ ctr.Id });
        } catch (AuraHandledException ex) {
            gotEx = true;
        }
        System.assertEquals(true, gotEx);
    }

    @IsTest
    static void testCallBollettaMail_successBusinessKoAndInvalidStructure() {
        Test.setMock(HttpCalloutMock.class, new BollettaMailMock(200, 'OK', buildSuccessBody('CA-BM-004', 'A', 'Email', false), false, 'A'));

        AQP_PC_BollettaMailController.CaAction ca = new AQP_PC_BollettaMailController.CaAction();
        ca.CA = 'CA-BM-004';
        ca.Azione = 'A';
        ca.CanaleAzione = 'Email';

        Test.startTest();
        AQP_PC_BollettaMailController.ResponseWrapper koBusiness = AQP_PC_BollettaMailController.callBollettaMail(false, 'BP-001', 'a@test.it', null, 'A', new List<AQP_PC_BollettaMailController.CaAction>{ ca });
        Test.stopTest();
        System.assertEquals(false, koBusiness.Esito);

        Test.setMock(HttpCalloutMock.class, new BollettaMailMock(200, 'OK', '{"Esito":true}', false, 'A'));

        Boolean gotEx = false;
        try {
            AQP_PC_BollettaMailController.callBollettaMail(false, 'BP-001', 'a@test.it', null, 'A', new List<AQP_PC_BollettaMailController.CaAction>{ ca });
        } catch (AuraHandledException ex) {
            gotEx = true;
        }
        System.assertEquals(true, gotEx);
    }

    @IsTest
    static void testCallBollettaMail_errors() {
        AQP_PC_BollettaMailController.CaAction ca = new AQP_PC_BollettaMailController.CaAction();
        ca.CA = 'CA-BM-005';
        ca.Azione = 'D';
        ca.CanaleAzione = 'Email_SMS';

        Test.setMock(HttpCalloutMock.class, new BollettaMailMock(500, 'Internal Server Error', '{"error":"x"}', false, 'D'));

        Boolean gotEx = false;
        try {
            AQP_PC_BollettaMailController.callBollettaMail(false, 'BP-001', null, null, 'D', new List<AQP_PC_BollettaMailController.CaAction>{ ca });
        } catch (AuraHandledException ex) {
            gotEx = true;
        }
        System.assertEquals(true, gotEx);

        Test.setMock(HttpCalloutMock.class, new BollettaMailMock(200, 'OK', 'not-json', false, 'D'));
        gotEx = false;
        try {
            AQP_PC_BollettaMailController.callBollettaMail(false, 'BP-001', null, null, 'D', new List<AQP_PC_BollettaMailController.CaAction>{ ca });
        } catch (AuraHandledException ex) {
            gotEx = true;
        }
        System.assertEquals(true, gotEx);

        Test.setMock(HttpCalloutMock.class, new BollettaMailMock(500, 'Internal Server Error', '', true, 'D'));
        gotEx = false;
        try {
            AQP_PC_BollettaMailController.callBollettaMail(false, 'BP-001', null, null, 'D', new List<AQP_PC_BollettaMailController.CaAction>{ ca });
        } catch (AuraHandledException ex) {
            gotEx = true;
        }
        System.assertEquals(true, gotEx);
    }

    @IsTest
    static void testCreateMonitoringCasesFromResponse_noOpPaths() {
        Test.startTest();
        AQP_PC_BollettaMailController.createMonitoringCasesFromResponse(null);

        AQP_PC_BollettaMailController.ResponseWrapper emptyResp = new AQP_PC_BollettaMailController.ResponseWrapper();
        emptyResp.Array_CaResults = new List<AQP_PC_BollettaMailController.CaResult>();
        AQP_PC_BollettaMailController.createMonitoringCasesFromResponse(emptyResp);

        AQP_PC_BollettaMailController.ResponseWrapper notSuccessResp = new AQP_PC_BollettaMailController.ResponseWrapper();
        AQP_PC_BollettaMailController.CaResult cr = new AQP_PC_BollettaMailController.CaResult();
        cr.CA = 'CA-UNKNOWN';
        cr.Azione = 'A';
        cr.Success = false;
        notSuccessResp.Array_CaResults = new List<AQP_PC_BollettaMailController.CaResult>{ cr };
        AQP_PC_BollettaMailController.createMonitoringCasesFromResponse(notSuccessResp);
        Test.stopTest();

        System.assertEquals(0, [SELECT COUNT() FROM Case]);
    }
}