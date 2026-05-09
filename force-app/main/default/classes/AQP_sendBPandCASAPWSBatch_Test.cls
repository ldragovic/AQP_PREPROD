@isTest
private with sharing class AQP_sendBPandCASAPWSBatch_Test {
    @isTest
    static void shouldBatchSchedule() {
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('TBD_123456789').withBusinessPartner('TBD_987654321').withParentId(new AQP_TestDataFactory.AccountBuilder().withName('Pippo Franco').withContoContrattuale('123456789').buildAndSave().Id).buildAndSave();
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_createBPCA', 'https://aqp-sf-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io/api/elencoFascicoli?caseNumber=', '30000', 'GET', '6e23fca2c27a4415a78271d466094c06', 'E4e2B321A0FC4e65a1B033c9010901Be').buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.AQP_sendBPandCASAPWSBatch());
        System.schedule('AQP_sendBPandCASAPWSSchedulable', '0 0 23 * * ?', new AQP_sendBPandCASAPWSSchedulable());
        Test.stopTest();
    }

    @isTest
    static void shouldBatchSchedule123() {
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('TBD_123456789').withBusinessPartner('chiamaUnfreezeBP').withParentId(new AQP_TestDataFactory.AccountBuilder().withName('Pippo Franco').withContoContrattuale('123456789').buildAndSave().Id).buildAndSave();
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_createBPCA', 'https://aqp-sf-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io/api/elencoFascicoli?caseNumber=', '30000', 'GET', '6e23fca2c27a4415a78271d466094c06', 'E4e2B321A0FC4e65a1B033c9010901Be').buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new AQP_SAP_SynchIntegrazioniTest.Mock_UnfreezeBp_01());
        Database.executeBatch(new AQP_UnfreezeBPWSBatch(), 200);
        Test.stopTest();
    }

    @isTest
    static void shouldBatch() {
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('TBD_123456789').withBusinessPartner('TBD_987654321').withParentId(new AQP_TestDataFactory.AccountBuilder().withName('Pippo Franco').withRecordType('Condominio').withBusinessPartner('TBD_123456789').buildAndSave().Id).buildAndSave();
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaInnovazione();
        Case c = AQP_TestSetupClass.buildCaseConTassonomia(tax);
        c.AQP_BillingAccount__c = acc.Id;
        c.AQP_Data_richiesta__c = Date.today();
        insert c;
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_createBPCA', 'https://aqp-sf-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io/api/elencoFascicoli?caseNumber=', '30000', 'GET', '6e23fca2c27a4415a78271d466094c06', 'E4e2B321A0FC4e65a1B033c9010901Be').buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.AQP_sendBPandCASAPWSBatch());
        Database.executeBatch(new AQP_sendBPandCASAPWSBatch());
        Test.stopTest();
    }

    @isTest
    static void shouldCreateBP() {
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_createBPCA', 'https://aqp-sf-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io/api/elencoFascicoli?caseNumber=', '30000', 'GET', '6e23fca2c27a4415a78271d466094c06', 'E4e2B321A0FC4e65a1B033c9010901Be').buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.AQP_sendBPandCASAPWSBatch());
        new AQP_callSAPWS().invokeMethod('createBP', new AQP_sendBPandCASAPWSBatch().getInputBP(new Account()), new Map<String, Object>(), new Map<String, Object>());
        Test.stopTest();
    }

    @isTest
    static void shouldCreateCA() {
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_createBPCA', 'https://aqp-sf-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io/api/elencoFascicoli?caseNumber=', '30000', 'GET', '6e23fca2c27a4415a78271d466094c06', 'E4e2B321A0FC4e65a1B033c9010901Be').buildAndSave();
        Map<String, Object> input = new AQP_sendBPandCASAPWSBatch().getInputCA(new Account());
        AQP_callSAPWS.CallApexMethodCreateBPSapIntegration integr = new AQP_callSAPWS.CallApexMethodCreateBPSapIntegration();
        integr.BPCode = 'TBD_';
        integr.CACode = 'TBD_';
        input.put('CallApexMethodCreateBPSapIntegration', JSON.serialize(integr));
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.AQP_sendBPandCASAPWSBatch());
        new AQP_callSAPWS().invokeMethod('createCA', input, new Map<String, Object>(), new Map<String, Object>());
        Test.stopTest();
    }

    @isTest
    static void shouldCreateSingleCA() {
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('TBD_123456789').withBusinessPartner('TBD_987654321').buildAndSave();
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_createBPCA', 'https://aqp-sf-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io/api/elencoFascicoli?caseNumber=', '30000', 'GET', '6e23fca2c27a4415a78271d466094c06', 'E4e2B321A0FC4e65a1B033c9010901Be').buildAndSave();
        Map<String, Object> input = new Map<String, Object>();
        input.put('accountIdSelection', acc.Id);
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.AQP_sendBPandCASAPWSBatch());
        new AQP_callSAPWS().invokeMethod('createSingleCA', input, new Map<String, Object>(), new Map<String, Object>());
        Test.stopTest();
    }

    @isTest
    static void shouldCreateBPFromFlow() {
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('TBD_123456789').withBusinessPartner('TBD_987654321').withParentId(new AQP_TestDataFactory.AccountBuilder().withName('Pippo Franco').withRecordType('Condominio').withBusinessPartner('TBD_123456789').buildAndSave().Id).buildAndSave();
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaInnovazione();
        Case c = AQP_TestSetupClass.buildCaseConTassonomia(tax);
        c.AQP_BillingAccount__c = acc.Id;
        c.AQP_Data_richiesta__c = Date.today();
        insert c;
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_createBPCA', 'https://aqp-sf-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io/api/elencoFascicoli?caseNumber=', '30000', 'GET', '6e23fca2c27a4415a78271d466094c06', 'E4e2B321A0FC4e65a1B033c9010901Be').buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.AQP_sendBPandCASAPWSBatch());
        Map<String, Object> input = new AQP_sendBPandCASAPWSBatch().getInputBP(new Account());
        input.put('isResidenzaDifferentFatturazione', 'N');
        AQP_callSAPWS.createBPfromFlow(JSON.serialize(input),c.Id);
        Test.stopTest();
    }

    @isTest
    static void shouldCreateCAFromFlow() {
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('TBD_123456789').withBusinessPartner('TBD_987654321').withParentId(new AQP_TestDataFactory.AccountBuilder().withName('Pippo Franco').withRecordType('Condominio').withBusinessPartner('TBD_123456789').buildAndSave().Id).buildAndSave();
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaInnovazione();
        Case c = AQP_TestSetupClass.buildCaseConTassonomia(tax);
        c.AQP_BillingAccount__c = acc.Id;
        c.AQP_Data_richiesta__c = Date.today();
        insert c;
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_createBPCA', 'https://aqp-sf-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io/api/elencoFascicoli?caseNumber=', '30000', 'GET', '6e23fca2c27a4415a78271d466094c06', 'E4e2B321A0FC4e65a1B033c9010901Be').buildAndSave();
        Map<String, Object> input = new AQP_sendBPandCASAPWSBatch().getInputCA(new Account());
        AQP_callSAPWS.CallApexMethodCreateBPSapIntegration integr = new AQP_callSAPWS.CallApexMethodCreateBPSapIntegration();
        integr.BPCode = 'TBD_';
        integr.CACode = 'TBD_';
        input.put('CallApexMethodCreateBPSapIntegration', JSON.serialize(integr));
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.AQP_sendBPandCASAPWSBatch());
        AQP_callSAPWS.createCAFromFlow(JSON.serialize(input), 'TBD_',c.Id);
        AQP_callSAPWS.createCAFromFlow(JSON.serialize(input), '',c.Id);
        Test.stopTest();
    }
}