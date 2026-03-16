@isTest
private class AQP_GetParamLettereVerificaContatoreT {
    @TestSetup
    static void setupTestData() {
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaInnovazione();
        AQP_Tassonomia__c tax2 = AQP_TestSetupClass.createTassonomiaNuovoAllaccio();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').buildAndSave();
        vlocity_cmt__ServicePoint__c s = AQP_TestSetupClass.creaServicePointWithInventoryItem();
        Case c = AQP_TestSetupClass.buildCaseConTassonomia(tax);
        c.AQP_Service_Point__c = s.Id;
        c.AQP_BillingAccount__c = acc.Id;
        c.AccountId = acc.Id;
        c.AQP_Data_richiesta__c = Date.today();
        insert c;
        AQP_Ulteriori_Dettagli__c ultDett = [SELECT id FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c = :c.Id];
        ultDett.AQP_Stato__c = 'Chiuso';
        ultDett.AQP_Tipo_allaccio_da_realizzare__c = 'P';
        update ultDett;
        AQP_Appuntamento__c app = AQP_TestSetupClass.creaAppuntamento(c.Id, 'RISERVATO');
        app.AQP_Id_Appuntamento__c = '12412';
        insert app;
        AQP_TestSetupClass.creaUbicazioneImpianto(ultDett);
        AQP_Integrazioni__c integrazioneTest = new AQP_Integrazioni__c(Name = 'AQP_SAP_Fatture', AQP_Path__c = 'https://example.com/api', AQP_Method__c = 'POST', AQP_Client_Id__c = 'your_client_id', AQP_Client_Secret__c = 'your_client_secret');
        AQP_Integrazioni__c integrazioneTest2 = new AQP_Integrazioni__c(Name = 'AQP_SAP_Letture', AQP_Path__c = 'https://example.com/api', AQP_Method__c = 'POST', AQP_Client_Id__c = 'your_client_id', AQP_Client_Secret__c = 'your_client_secret');
        AQP_Integrazioni__c integrazioneTest3 = new AQP_Integrazioni__c(Name = 'AQP_SAP_Preventivo', AQP_Path__c = 'https://example.com/api', AQP_Method__c = 'POST', AQP_Client_Id__c = 'your_client_id', AQP_Client_Secret__c = 'your_client_secret');
        AQP_Integrazioni__c integrazioneTest4 = new AQP_Integrazioni__c(Name = 'AQP_SAP_EC', AQP_Path__c = 'https://example.com/api', AQP_Method__c = 'POST', AQP_Client_Id__c = 'your_client_id', AQP_Client_Secret__c = 'your_client_secret');
        AQP_Integrazioni__c integrazioneTest5 = new AQP_Integrazioni__c(Name = 'AQP_SAP_Addebito', AQP_Path__c = 'https://example.com/apiAdb', AQP_Method__c = 'POST', AQP_Client_Id__c = 'your_client_id', AQP_Client_Secret__c = 'your_client_secret');
        insert (new List<AQP_Integrazioni__c>{ integrazioneTest, integrazioneTest2, integrazioneTest3, integrazioneTest4, integrazioneTest5 });
    }

    @isTest
    static void testAggiornaVerbale() {
        //creo un case
        Case c = [SELECT id FROM Case LIMIT 1];
        //creo un verbale verifica contatore
        AQP_Verbale_Verifica_Contatore__c vvc = new AQP_Verbale_Verifica_Contatore__c();
        vvc.AQP_Case__c = c.Id;
        insert vvc;
        //faccio chiamata che inizia a livello di ws e poi a livello di query
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseSchedaClientiAddebitoOK());
        AQP_GetParametriLettereVerificaContatore.aggiornaVerbale(c.Id);
        Test.stopTest();
    }

    @isTest
    static void testGetMatricolaAndDataInizioValidita() {
        //creo un case
        Case c = [SELECT id FROM Case LIMIT 1];
        //creo un verbale verifica contatore
        AQP_Verbale_Verifica_Contatore__c vvc = new AQP_Verbale_Verifica_Contatore__c();
        vvc.AQP_Case__c = c.Id;
        insert vvc;
        //faccio chiamata che inizia a livello di ws e poi a livello di query
        Test.startTest();
        List<map<string, Object>> listmap = new List<Map<String, Object>>();
        map<string, Object> mapObj = new Map<string, Object>();
        mapObj.put('Anlage', '123');
        mapObj.put('Data_Inizio_Validit', '2024-12-12');
        listmap.add(mapObj);
        AQP_GetParametriLettereVerificaContatore.getMatricolaAndDataInizioValidita(c.Id, vvc, listmap, '123');
        Test.stopTest();
    }

    @isTest
    static void testGetMatricolaAndDataInizioValidita2() {
        //creo un case
        Case c = [SELECT id FROM Case LIMIT 1];
        //creo un verbale verifica contatore
        AQP_Verbale_Verifica_Contatore__c vvc = new AQP_Verbale_Verifica_Contatore__c();
        vvc.AQP_Case__c = c.Id;
        insert vvc;
        //faccio chiamata che inizia a livello di ws e poi a livello di query
        Test.startTest();
        List<map<string, Object>> listmap = new List<Map<String, Object>>();
        map<string, Object> mapObj = new Map<string, Object>();
        mapObj.put('Anlage', '123');
        listmap.add(mapObj);
        AQP_GetParametriLettereVerificaContatore.getMatricolaAndDataInizioValidita(c.Id, vvc, listmap, '123');
        AQP_GetParametriLettereVerificaContatore.ltrimZeros('0012300');
        Test.stopTest();
    }

    @isTest
    static void testGetAddebito() {
        List<map<string, Object>> listmap = new List<Map<String, Object>>();
        map<string, Object> mapObj = new Map<string, Object>();
        mapObj.put('Anlage', '123');
        listmap.add(mapObj);
        AQP_GetParametriLettereVerificaContatore.getAddebito(listmap);

        mapObj.put('Totale_IVA_Inclusa', '123');
        listmap.clear();
        listmap.add(mapObj);
        AQP_GetParametriLettereVerificaContatore.getAddebito(listmap);
    }

    @isTest
    static void testGetMatricolaAndDataInizioValidita3() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Verifica Contatore Montato').withTipoRichiesta('Verifica').withSottoclasse('Contatore').withSommarioRichiesta('Montato').withVerbale('Verbale Verifica Contatore').withName('Verifica - Contatore - Montato').buildAndSave();
        Case c01 = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.VERIFICA_CONTATORE_RECORDTYPEID, tassonomia.Id).withMacroCategoria('Verifica').withCategoria('Contatore').withSottoCategoria('Montato').withStep(1).buildAndSave();
        AQP_Verbale_Verifica_Contatore__c vvc = new AQP_Verbale_Verifica_Contatore__c();
        vvc.AQP_Case__c = c01.Id;
        insert vvc;
        //faccio chiamata che inizia a livello di ws e poi a livello di query
        Test.startTest();
        List<map<string, Object>> listmap = new List<Map<String, Object>>();
        map<string, Object> mapObj = new Map<string, Object>();
        mapObj.put('Anlage', '123');
        mapObj.put('Data_Inizio_Validit', '2024-12-12');
        listmap.add(mapObj);
        AQP_GetParametriLettereVerificaContatore.getMatricolaAndDataInizioValidita(c01.Id, vvc, listmap, '123');
        AQP_GetParametriLettereVerificaContatore.ltrimZeros('0012300');
        Test.stopTest();
    }

    @isTest
    static void testGetMatricolaAndDataInizioValidita4() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Verifica Contatore Montato').withTipoRichiesta('Verifica').withSottoclasse('Contatore').withSommarioRichiesta('Montato').withVerbale('Verbale Verifica Contatore').withName('Verifica - Contatore - Montato').buildAndSave();
        Case c01 = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.VERIFICA_CONTATORE_RECORDTYPEID, tassonomia.Id).withMacroCategoria('Verifica').withCategoria('Contatore').withSottoCategoria('Montato').withStep(1).buildAndSave();
        AQP_Verbale_Verifica_Contatore__c vvc = new AQP_Verbale_Verifica_Contatore__c();
        vvc.AQP_Case__c = c01.Id;
        vvc.AQP_tipo__c = '1';
        vvc.AQP_Ditta__c = '2';
        vvc.AQP_Matricola_Contatore__c = '3';
        insert vvc;
        //faccio chiamata che inizia a livello di ws e poi a livello di query
        Test.startTest();
        List<map<string, Object>> listmap = new List<Map<String, Object>>();
        map<string, Object> mapObj = new Map<string, Object>();
        mapObj.put('Anlage', '123');
        mapObj.put('Data_Inizio_Validit', '2024-12-12');
        listmap.add(mapObj);
        AQP_GetParametriLettereVerificaContatore.getMatricolaAndDataInizioValidita(c01.Id, vvc, listmap, '123');
        AQP_GetParametriLettereVerificaContatore.ltrimZeros('0012300');
        Test.stopTest();
    }

    @isTest
    static void testAggiornaVerbaleReal() {
        //creo un case
        Case c = [SELECT id FROM Case LIMIT 1];
        c.AQP_Contatore_in_verifica__c = [SELECT id FROM vlocity_cmt__InventoryItem__c LIMIT 1].Id;
        update c;
        //creo un verbale verifica contatore
        AQP_Verbale_Verifica_Contatore__c vvc = new AQP_Verbale_Verifica_Contatore__c();
        vvc.AQP_Case__c = c.Id;
        insert vvc;
        //faccio chiamata che inizia a livello di ws e poi a livello di query
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseAdbLettere());
        AQP_GetParametriLettereVerificaContatore.aggiornaVerbale(c.Id);
        Test.stopTest();
    }

    @isTest
    static void testAggiornaVerbaleNoVerbale() {
        //creo un case
        Case c = [SELECT id FROM Case LIMIT 1];
        //creo un verbale verifica contatore
        //faccio chiamata che inizia a livello di ws e poi a livello di query
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseAdbLettere());
        AQP_GetParametriLettereVerificaContatore.aggiornaVerbale(c.Id);
        Test.stopTest();
    }

    @isTest
    static void testGetMatricolaAndDataInizioValidita5() {
        //creo un case
        Case c = [SELECT id FROM Case LIMIT 1];
        //creo un verbale verifica contatore
        AQP_Verbale_Verifica_Contatore__c vvc = new AQP_Verbale_Verifica_Contatore__c();
        vvc.AQP_Case__c = c.Id;
        insert vvc;
        //faccio chiamata che inizia a livello di ws e poi a livello di query
        Test.startTest();
        List<map<string, Object>> listmap = new List<Map<String, Object>>();
        map<string, Object> mapObj = new Map<string, Object>();
        mapObj.put('Anlage', '123');
        mapObj.put('Data_Inizio_Validit', '2024-12-12');
        listmap.add(mapObj);
        AQP_GetParametriLettereVerificaContatore.getMatricolaAndDataInizioValidita(null, vvc, listmap, '123');
        Test.stopTest();
    }

    @isTest
    static void testGetMatricolaAndDataInizioValidita6() {
        //creo un case
        Case c = [SELECT id FROM Case LIMIT 1];
        //creo un verbale verifica contatore
        AQP_Verbale_Verifica_Contatore__c vvc = new AQP_Verbale_Verifica_Contatore__c();
        vvc.AQP_Case__c = c.Id;
        insert vvc;
        //faccio chiamata che inizia a livello di ws e poi a livello di query
        Test.startTest();
        List<map<string, Object>> listmap = new List<Map<String, Object>>();
        map<string, Object> mapObj = new Map<string, Object>();
        mapObj.put('Anlage', '123');
        mapObj.put('Data_Inizio_Validit', '2024-12-12');
        mapObj.put('matricola_cnt', '123');
        mapObj.put('tipo_cnt', '124');
        mapObj.put('ditta_cnt', '123');
        listmap.add(mapObj);
        AQP_GetParametriLettereVerificaContatore.getMatricolaAndDataInizioValidita(c.Id, vvc, listmap, '123');
        Test.stopTest();
    }
}