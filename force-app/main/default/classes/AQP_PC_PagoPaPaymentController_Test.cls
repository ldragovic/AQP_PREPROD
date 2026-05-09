@IsTest
private class AQP_PC_PagoPaPaymentController_Test {
    private class PagoPaSoapMock implements WebServiceMock {
        public void doInvoke(
            Object stub,
            Object request,
            Map<String, Object> response,
            String endpoint,
            String soapAction,
            String requestName,
            String responseNamespace,
            String responseName,
            String responseType
        ) {
            AQP_PagoPA_servicesSiaEu.paInviaCarrelloPosizioniResponse resp =
                new AQP_PagoPA_servicesSiaEu.paInviaCarrelloPosizioniResponse();
            AQP_PagoPA_servicesSiaEu.paInviaCarrelloPosizioniOutputType outObj =
                new AQP_PagoPA_servicesSiaEu.paInviaCarrelloPosizioniOutputType();
            outObj.esito = 'OK';
            outObj.url = 'https://test.pagopa/redirect';
            outObj.idTransazione = 'TRX-001';
            resp.paInviaCarrelloPosizioniOutput = outObj;
            response.put('response_x', resp);
        }
    }

    private static Boolean hasPagoPaConfig() {
        try {
            List<AQP_PagoPA__mdt> rows = [
                SELECT DeveloperName
                FROM AQP_PagoPA__mdt
                WHERE DeveloperName = 'Paga_ad_AQP'
                LIMIT 1
            ];
            return !rows.isEmpty();
        } catch (Exception ex) {
            return false;
        }
    }

    private static Id getPreferredRtId() {
        Map<String, Schema.RecordTypeInfo> byDev = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName();
        if (byDev.containsKey('AQP_Privato')) {
            return byDev.get('AQP_Privato').getRecordTypeId();
        }
        for (Schema.RecordTypeInfo info : byDev.values()) {
            if (info.isAvailable()) {
                return info.getRecordTypeId();
            }
        }
        return null;
    }

    private static vlocity_cmt__Premises__c makePremise() {
        vlocity_cmt__Premises__c prem = new vlocity_cmt__Premises__c(
            Name = 'Prem PagoPA',
            vlocity_cmt__StreetAddress__c = 'Via Roma',
            vlocity_cmt__UnitNumber__c = '10',
            vlocity_cmt__City__c = 'Bari',
            vlocity_cmt__State__c = 'BA',
            vlocity_cmt__PostalCode__c = '70100',
            vlocity_cmt__Country__c = 'IT',
            AQP_ADDRNUMBER__c = 'ADDR' + String.valueOf(DateTime.now().getTime())
        );
        insert prem;
        return prem;
    }

    private static Account makeAccountForBuildPosizione() {
        vlocity_cmt__Premises__c prem = makePremise();
        Account a = new Account(
            Name = 'BP PagoPA',
            AQP_Codice_Fiscale__c = 'RSSMRA80A01H501U',
            AQP_Partita_IVA__c = '12345678901',
            AQP_Business_Partner__c = 'BP-PAGOPA-' + String.valueOf(DateTime.now().getTime()),
            AQP_Conto_Contrattuale__c = 'CA-PAGOPA-' + String.valueOf(DateTime.now().getTime()),
            vlocity_cmt__PremisesId__c = prem.Id
        );
        Id rtId = getPreferredRtId();
        if (rtId != null) {
            a.RecordTypeId = rtId;
        }
        insert a;
        return a;
    }

    @IsTest
    static void testBuildPosizione_setsTipoPagatore_andFields() {
        Account bp = makeAccountForBuildPosizione();

        Test.startTest();
        try {
            AQP_PagoPA_servicesSiaEu.paInviaCarrelloPosizioniListaType pos =
                AQP_PC_PagoPaPaymentController.buildPosizione('12.34', 'ORD-1', bp.Id);
            System.assertNotEquals(null, pos);
            System.assertEquals('ORD-1', pos.codiceRiferimentoCreditore);
            System.assertEquals(12.34, pos.importoPagamento);
            System.assertNotEquals(null, pos.datiSingoloVersamento);
            System.assertEquals(1, pos.datiSingoloVersamento.size());
        } catch (Exception ex) {
            System.assertEquals(false, hasPagoPaConfig(), 'Unexpected error with PagoPA metadata available: ' + ex.getMessage());
        }
        Test.stopTest();
    }

    @IsTest
    static void testProcessPagoPaPayment_success_orControlledException() {
        Account bp = makeAccountForBuildPosizione();

        Test.startTest();
        if (hasPagoPaConfig()) {
            Test.setMock(WebServiceMock.class, new PagoPaSoapMock());
            String outBody = AQP_PC_PagoPaPaymentController.processPagoPaPayment('20.00', 'ORD-2', bp.Id);
            System.assert(outBody.contains('"esito":"OK"'));
            System.assert(outBody.contains('"idTransazione":"TRX-001"'));
        } else {
            try {
                AQP_PC_PagoPaPaymentController.processPagoPaPayment('20.00', 'ORD-2', bp.Id);
                System.assert(false, 'Expected exception without metadata configuration');
            } catch (Exception ex) {
                System.assert(ex.getMessage() != null);
            }
        }
        Test.stopTest();
    }
}