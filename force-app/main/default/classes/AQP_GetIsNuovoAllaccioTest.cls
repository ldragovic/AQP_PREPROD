@isTest
private class AQP_GetIsNuovoAllaccioTest {
    @TestSetup
    static void setupTestData() {
        AQP_Tassonomia__c tax2 = AQP_TestSetupClass.createTassonomiaNuovoAllaccio();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').buildAndSave();
        vlocity_cmt__ServicePoint__c s = AQP_TestSetupClass.creaServicePoint();
        case c3 = AQP_TestSetupClass.buildCaseConTassonomia(tax2);
        c3.AQP_Service_Point__c = s.Id;
        c3.AQP_BillingAccount__c = acc.Id;
        c3.AQP_Data_richiesta__c = Date.today();
        c3.AQP_Ticket_ID__c = '123';
        c3.status = 'Chiuso';
        c3.Esito__c = 'Positivo';
        AQP_Reparti__c ab = new AQP_TestDataFactory.RepartiBuilder().buildAndSave();
        c3.AQP_Abitato__c = ab.Id;
        insert c3;
        case c2 = AQP_TestSetupClass.buildCaseConTassonomia(tax2);
        c2.AQP_Service_Point__c = s.Id;
        c2.AQP_BillingAccount__c = acc.Id;
        c2.AQP_Data_richiesta__c = Date.today();
        c2.ParentId = c3.Id;
        c2.status = 'Chiuso';
        c2.Esito__c = 'Positivo';
        c2.AQP_Abitato__c = ab.Id;
        c2.AQP_Ticket_ID__c = '2132';
        insert c2;
    }

    @isTest
    static void testGetIsNuovoAllaccio() {
        Case c = [SELECT id FROM Case LIMIT 1];
        Test.startTest();
        map<string, object> params = new Map<string, object>();
        params.put('Ticket_ID', 'UEUE');
        params.put('Comune', 'CAIVANO');
        RestRequest req = new RestRequest();
        req.httpMethod = 'GET';
        // Simula i parametri di richiesta
        req.params.put('params', JSON.serialize(params));
        RestContext.request = req;
        AQP_GetIsNuovoAllaccio.get();
        Test.stopTest();
    }

    @isTest
    static void testGetIsNuovoAllaccio2() {
        Case c = [SELECT id FROM Case LIMIT 1];
        Test.startTest();
        RestRequest req = new RestRequest();
        req.httpMethod = 'GET';
        // Simula i parametri di richiesta
        req.params.put('Ticket_ID', 'UEUE');
        req.params.put('Comune', 'CAIVANO');
        RestContext.request = req;
        AQP_GetIsNuovoAllaccio.get();
        Test.stopTest();
    }

    @isTest
    static void testGetIsNuovoAllaccio3() {
        Case c = [SELECT id, AQP_Ticket_ID__c FROM Case LIMIT 1];
        Test.startTest();
        RestRequest req = new RestRequest();
        req.httpMethod = 'GET';
        // Simula i parametri di richiesta
        req.params.put('Ticket_ID', c.AQP_Ticket_ID__c);
        req.params.put('Comune', 'CAIVANO');
        RestContext.request = req;
        AQP_GetIsNuovoAllaccio.get();
        Test.stopTest();
    }

    @isTest
    static void testGetIsNuovoAllaccio4() {
        Case c = [SELECT id, AQP_Ticket_ID__c, AQP_Service_Point__c FROM Case LIMIT 1];
        vlocity_cmt__ServicePoint__c s = AQP_TestSetupClass.creaServicePointWithInventoryItem();
        s.AQP_Impianto_Padre__c = c.AQP_Service_Point__c;
        update s;
        c.AQP_Service_Point__c = s.Id;
        update c;
        Test.startTest();
        RestRequest req = new RestRequest();
        req.httpMethod = 'GET';
        // Simula i parametri di richiesta
        req.params.put('Ticket_ID', c.AQP_Ticket_ID__c);
        req.params.put('Comune', 'CAIVANO');
        RestContext.request = req;
        AQP_GetIsNuovoAllaccio.get();
        Test.stopTest();
    }

    @isTest
    static void testGetIsNuovoAllaccio5() {
        Case c = [SELECT id, AQP_Ticket_ID__c, AQP_Service_Point__c FROM Case LIMIT 1];
        vlocity_cmt__ServicePoint__c sp = new vlocity_cmt__ServicePoint__c();
        sp.Id = c.AQP_Service_Point__c;
        sp.AQP_Stato__c = AQP_Constants.IMPIANTO_STATO_NUOVO_CONTRATTO_IN_CORSO;
        update sp;
        Test.startTest();
        RestRequest req = new RestRequest();
        req.httpMethod = 'GET';
        // Simula i parametri di richiesta
        req.params.put('Ticket_ID', c.AQP_Ticket_ID__c);
        req.params.put('Comune', 'CAIVANO');
        RestContext.request = req;
        AQP_GetIsNuovoAllaccio.get();
        Test.stopTest();
    }

    @isTest
    static void testGetIsNuovoAllaccio6() {
        Case c = [SELECT id, AQP_Ticket_ID__c, AQP_Service_Point__c FROM Case LIMIT 1];
        vlocity_cmt__ServicePoint__c s = AQP_TestSetupClass.creaServicePointWithInventoryItem();
        s.AQP_Impianto_Padre__c = c.AQP_Service_Point__c;
        s.AQP_Stato__c = AQP_Constants.IMPIANTO_STATO_NUOVO_CONTRATTO_IN_CORSO;
        update s;
        c.AQP_Service_Point__c = s.Id;
        update c;
        Test.startTest();
        RestRequest req = new RestRequest();
        req.httpMethod = 'GET';
        // Simula i parametri di richiesta
        req.params.put('Ticket_ID', c.AQP_Ticket_ID__c);
        req.params.put('Comune', 'CAIVANO');
        RestContext.request = req;
        AQP_GetIsNuovoAllaccio.get();
        Test.stopTest();
    }
}