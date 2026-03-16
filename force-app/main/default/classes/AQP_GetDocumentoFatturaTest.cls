@isTest
private class AQP_GetDocumentoFatturaTest {

@TestSetup
    static void setupTestData() {
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaInnovazione();        
        AQP_Tassonomia__c tax2 = AQP_TestSetupClass.createTassonomiaNuovoAllaccio();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').buildAndSave();
        vlocity_cmt__ServicePoint__c s = AQP_TestSetupClass.creaServicePoint(); 
        Case c = AQP_TestSetupClass.buildCaseConTassonomia(tax);  
        c.AQP_Service_Point__c = s.Id;
        c.AQP_BillingAccount__c  = acc.Id;
        c.AQP_Data_richiesta__c = Date.today();
        c.AccountId = acc.Id;
        insert c;
    } 

@isTest
    static void testCreateRequestGetDocumentoFattura() {
        Account acc = [SELECT Id, AQP_Business_Partner__c FROM Account LIMIT 1];
        Case c = [SELECT Id FROM Case WHERE AccountId = :acc.Id];
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_GetDocumentoFattura', 'https://aqp-sf-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io/api/elencoFascicoli?caseNumber=', '30000', 'GET', '6e23fca2c27a4415a78271d466094c06', 'E4e2B321A0FC4e65a1B033c9010901Be').buildAndSave();
        Test.startTest();
        Object res = AQP_GetDocumentoFattura.createRequestGetDocumentoFattura(c.Id, 'fattura1', 'contratto1');
        Test.setContinuationResponse('asynccreateRequestGetDocumentoFattura', new MockHttpResponseGenerator.MockResponseGetDocumentoFattura().respond(new HttpRequest()));
        try { AQP_GetDocumentoFattura.asynccreateRequestGetDocumentoFattura(new List<String>{ 'asynccreateRequestGetDocumentoFattura' }, null); } catch(Exception ex) {}
        Test.stopTest();
        System.assertNotEquals(res, null);
    }
}