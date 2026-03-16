@istest
private with sharing class AQP_InvocableSyncSap_Test {
    @isTest
    static void shouldTest() {
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_GetSynch', 'https://aqp-sf-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io/api/elencoFascicoli?caseNumber=', '30000', 'GET', '6e23fca2c27a4415a78271d466094c06', 'E4e2B321A0FC4e65a1B033c9010901Be').buildAndSave();
        AQP_InvocableSyncSap.syncInput syncInput = new AQP_InvocableSyncSap.syncInput();
        syncInput.CA = '';
        syncInput.IMPIANTO = '';
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.AQP_GetSynch_SAP());
        AQP_InvocableSyncSap.invokeSync(new List<AQP_InvocableSyncSap.syncInput>{ syncInput });
        Test.stopTest();
    }

    @isTest
    static void shouldTest2() {
        Account acc = new AQP_TestDataFactory.AccountBuilder()
            .withContoContrattuale('TBD_123456789')
            .withBusinessPartner('TBD_987654321')
            .buildAndSave();
        vlocity_cmt__ServicePoint__c s = AQP_TestSetupClass.creaServicePoint();
        Test.startTest();
        AQP_GetSynch_SAP.getInfoSync(acc.Id);
        AQP_GetSynch_SAP.getInfoSync(s.Id);
        AQP_GetSynch_SAP.testcallGetSynchSAP(new List<String>());
        Test.stopTest();
    }

    @isTest
    static void async_createRequestGetSynchACS() {
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_GetSynch', 'https://aqp-sf-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io/api/elencoFascicoli?caseNumber=', '30000', 'GET', '6e23fca2c27a4415a78271d466094c06', 'E4e2B321A0FC4e65a1B033c9010901Be').buildAndSave();
        Test.startTest();
        Continuation continuationTest = (Continuation) AQP_GetSynch_SAP.async_createRequestGetSynchACS('', '');
        String continuationLabel = 'processResponseSynch';
        HttpRequest req = new HTTPRequest();
        req.setEndpoint('AQPTech_SAP');
        Test.setContinuationResponse(continuationLabel, new MockHttpResponseGenerator.AQP_GetSynch_SAP().respond(req));
        Map<String, Object> stateObj = new Map<String, Object> {
            'req' => ''
        };
        AQP_GetSynch_SAP.processResponseSynch(new List<String>{ continuationLabel }, stateObj);
        Test.stopTest();
    }
}