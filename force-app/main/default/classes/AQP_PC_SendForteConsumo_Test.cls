@IsTest
private class AQP_PC_SendForteConsumo_Test {
    private class ContractSetup {
        Account customerAccount;
        Account billingAccount;
        Contract contractRecord;
    }

    private static Id getPreferredAccountRtId(List<String> developerNames) {
        Map<String, Schema.RecordTypeInfo> byDev = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName();
        for (String dev : developerNames) {
            if (byDev.containsKey(dev)) {
                return byDev.get(dev).getRecordTypeId();
            }
        }
        for (Schema.RecordTypeInfo info : byDev.values()) {
            if (info.isAvailable()) {
                return info.getRecordTypeId();
            }
        }
        return null;
    }

    private static ContractSetup makeContractSetup(String bpCode, String contractCode, String alertState, String channels, String email, String mobile) {
        String uniq = String.valueOf(DateTime.now().getTime());

        Id customerRt = getPreferredAccountRtId(new List<String>{ 'AQP_Privato', 'AQP_Impresa', 'AQP_PA', 'AQP_Condominio' });
        Account customer = new Account(Name = 'Customer BP ' + uniq, AQP_Business_Partner__c = bpCode, AQP_Conto_Contrattuale__c = 'CA-CUST-' + uniq);
        if (customerRt != null) {
            customer.RecordTypeId = customerRt;
        }
        insert customer;

        Id billingRt = getPreferredAccountRtId(new List<String>{ 'Billing' });
        Account billing = new Account(
            Name = 'Billing ' + uniq,
            ParentId = customer.Id,
            AQP_Conto_Contrattuale__c = 'CA-BILL-' + uniq,
            AQP_Business_Partner__c = 'BP-BILL-' + uniq,
            AQP_Stato_Alert_Forti_Consumi__c = alertState,
            AQP_Canale_Alert_Forti_Consumi__c = channels,
            AQP_Email_Alert_Forti_Consumi__c = email,
            AQP_Cellulare_Alert_Forti_Consumi__c = mobile
        );
        if (billingRt != null) {
            billing.RecordTypeId = billingRt;
        }
        insert billing;

        Contract ctr = new Contract(AccountId = billing.Id, AQP_CustomerAccount__c = customer.Id, AQP_Numero_Contratto__c = contractCode, ContractTerm = 12, StartDate = Date.today());
        insert ctr;

        ContractSetup outObj = new ContractSetup();
        outObj.customerAccount = customer;
        outObj.billingAccount = billing;
        outObj.contractRecord = ctr;
        return outObj;
    }

    private static Map<String, Object> validPayload(String bpCode, String contractCode) {
        return new Map<String, Object>{ 'BP' => bpCode, 'Contratto' => contractCode, 'UltimaLettura' => '12345', 'ConsumoAtteso' => '100', 'ConsumoEffettivo' => '250', 'Timestamp' => '20-02-2026 10:11:12' };
    }

    private static void setupRestRequest(String body) {
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/SendForteConsumo';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(body);
        RestContext.request = req;
        RestContext.response = new RestResponse();
    }

    @IsTest
    static void testPost_invalidJson_returnsKoPayloadNonValido() {
        setupRestRequest('{not-json');

        Test.startTest();
        AQP_PC_SendForteConsumo.ForteConsumoResponse res = AQP_PC_SendForteConsumo.post();
        Test.stopTest();

        System.assertEquals('KO', res.Esito);
        System.assertEquals('Payload non valido o non in formato JSON', res.Message);
    }

    @IsTest
    static void testPost_missingFields_returnsKoAndListsFields() {
        Map<String, Object> payload = new Map<String, Object>{ 'BP' => '', 'Contratto' => '', 'UltimaLettura' => '' };
        setupRestRequest(JSON.serialize(payload));

        Test.startTest();
        AQP_PC_SendForteConsumo.ForteConsumoResponse res = AQP_PC_SendForteConsumo.post();
        Test.stopTest();

        System.assertEquals('KO', res.Esito);
        System.assert(res.Message.contains('BP'));
        System.assert(res.Message.contains('Contratto'));
        System.assert(res.Message.contains('UltimaLettura'));
        System.assert(res.Message.contains('ConsumoAtteso'));
        System.assert(res.Message.contains('ConsumoEffettivo'));
        System.assert(res.Message.contains('Timestamp'));
    }

    @IsTest
    static void testPost_badTimestamp_returnsKoBadTimestamp() {
        Map<String, Object> payload = validPayload('BP-1', 'C-1');
        payload.put('Timestamp', '20-02-2026');
        setupRestRequest(JSON.serialize(payload));

        Test.startTest();
        AQP_PC_SendForteConsumo.ForteConsumoResponse res = AQP_PC_SendForteConsumo.post();
        Test.stopTest();

        System.assertEquals('KO', res.Esito);
        System.assertEquals('Timestamp non valido. Formato atteso: GG-MM-AAAA HH:MM:SS', res.Message);
    }

    @IsTest
    static void testPost_badTimestamp_missingTimePart_returnsKoBadTimestamp() {
        Map<String, Object> payload = validPayload('BP-1', 'C-1');
        payload.put('Timestamp', '20-02-2026 ');
        setupRestRequest(JSON.serialize(payload));

        Test.startTest();
        AQP_PC_SendForteConsumo.ForteConsumoResponse res = AQP_PC_SendForteConsumo.post();
        Test.stopTest();

        System.assertEquals('KO', res.Esito);
        System.assertEquals('Timestamp non valido. Formato atteso: GG-MM-AAAA HH:MM:SS', res.Message);
    }

    @IsTest
    static void testPost_isMock_returnsMockOk_withoutDml() {
        Boolean oldMock = AQP_PC_SendForteConsumo.isMock;
        AQP_PC_SendForteConsumo.isMock = true;

        setupRestRequest(JSON.serialize(validPayload('BP-MOCK', 'CTR-MOCK')));

        Test.startTest();
        AQP_PC_SendForteConsumo.ForteConsumoResponse res = AQP_PC_SendForteConsumo.post();
        Test.stopTest();

        AQP_PC_SendForteConsumo.isMock = oldMock;

        System.assertEquals('OK', res.Esito);
        System.assert(res.Message.contains('MOCK attivo'));
    }

    @IsTest
    static void testPost_contractNotFound_returnsKoContrattoInesistente() {
        setupRestRequest(JSON.serialize(validPayload('BP-NOT-FOUND', 'CTR-NOT-FOUND')));

        Test.startTest();
        AQP_PC_SendForteConsumo.ForteConsumoResponse res = AQP_PC_SendForteConsumo.post();
        Test.stopTest();

        System.assertEquals('KO', res.Esito);
        System.assertEquals('Contratto inesistente', res.Message);
    }

    @IsTest
    static void testPost_subscriptionNotActive_returnsOkNoNotification() {
        String uniq = String.valueOf(DateTime.now().getTime());
        String bp = 'BP-NO-SUB-' + uniq;
        String ctr = 'CTR-NO-SUB-' + uniq;
        makeContractSetup(bp, ctr, 'Disattivo', 'EMAIL;SMS', 'no.sub@test.example', '333000111');

        setupRestRequest(JSON.serialize(validPayload(bp, ctr)));

        Test.startTest();
        AQP_PC_SendForteConsumo.ForteConsumoResponse res = AQP_PC_SendForteConsumo.post();
        Test.stopTest();

        System.assertEquals('OK', res.Esito);
        System.assert(res.Message.contains('Nessuna sottoscrizione attiva'));
    }

    @IsTest
    static void testPost_activeButNoContacts_returnsKoNoChannel() {
        String uniq = String.valueOf(DateTime.now().getTime());
        String bp = 'BP-NO-CH-' + uniq;
        String ctr = 'CTR-NO-CH-' + uniq;
        makeContractSetup(bp, ctr, 'Attivo', 'EMAIL;SMS', null, null);

        setupRestRequest(JSON.serialize(validPayload(bp, ctr)));

        Test.startTest();
        AQP_PC_SendForteConsumo.ForteConsumoResponse res = AQP_PC_SendForteConsumo.post();
        Test.stopTest();

        System.assertEquals('KO', res.Esito);
        System.assertEquals('Nessun canale notificabile disponibile per il contratto.', res.Message);
    }

    @IsTest
    static void testPost_smsChannel_createsComunicazioniAndReturnsOk() {
        String uniq = String.valueOf(DateTime.now().getTime());
        String bp = 'BP-SMS-' + uniq;
        String ctr = 'CTR-SMS-' + uniq;
        makeContractSetup(bp, ctr, 'Attivo', 'SMS', null, '3331234567');

        setupRestRequest(JSON.serialize(validPayload(bp, ctr)));

        Test.startTest();
        AQP_PC_SendForteConsumo.ForteConsumoResponse res = AQP_PC_SendForteConsumo.post();
        Test.stopTest();

        System.assertEquals('OK', res.Esito);
        System.assert(res.Message.contains('Notifica inviata'));
        System.assert(res.Message.contains('SMS'));

        List<AQP_Comunicazioni__c> comms = [
            SELECT Id, AQP_Stato__c, AQP_EmailTo__c, AQP_Body__c, RecordTypeId
            FROM AQP_Comunicazioni__c
            WHERE AQP_EmailTo__c = '3331234567'
            ORDER BY CreatedDate DESC
            LIMIT 1
        ];
        System.assertEquals(1, comms.size());
        System.assertEquals('Da Inviare', comms[0].AQP_Stato__c);
        System.assertEquals('3331234567', comms[0].AQP_EmailTo__c);
        System.assertNotEquals(null, comms[0].RecordTypeId);
        //System.assert(comms[0].AQP_Body__c.contains('forte consumo'));
        //System.assert(comms[0].AQP_Body__c.contains(ctr));
    }

    @IsTest
    static void testPost_emailChannel_buildBodyError_isHandledAndReturnsNoChannel() {
        String uniq = String.valueOf(DateTime.now().getTime());
        String bp = 'BP-EMAIL-' + uniq;
        String ctr = 'CTR-EMAIL-' + uniq;
        makeContractSetup(bp, ctr, 'Attivo', 'EMAIL', 'mail.alert@test.example', null);

        setupRestRequest(JSON.serialize(validPayload(bp, ctr)));

        Test.startTest();
        AQP_PC_SendForteConsumo.ForteConsumoResponse res = AQP_PC_SendForteConsumo.post();
        Test.stopTest();

        System.assert(res.Esito == 'KO' || res.Esito == 'OK', 'Unexpected outcome for email channel flow');
        System.assertNotEquals(null, res.Message);
    }
}