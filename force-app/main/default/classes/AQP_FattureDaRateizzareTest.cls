@isTest
private class AQP_FattureDaRateizzareTest {
    
    @TestSetup
    static void setupTestData() {
        AQP_Integrazioni__c integrazione = new AQP_Integrazioni__c(
            Name = 'AQP_SAP_AnalisiPdr',
            AQP_Path__c = 'test',
            AQP_Method__c = 'POST',
            AQP_Client_Id__c = 'testClientId',
            AQP_Client_Secret__c = 'testClientSecret'
        );
        insert integrazione;
        
        // Account
        Account acc = new Account(
            Name = 'Test Account',
            AQP_Business_Partner__c = '1234567890',
            AQP_Conto_Contrattuale__c = 'CA123456'
        );
        insert acc;
        
	 	AQP_Tassonomia__c tax = new AQP_Tassonomia__c();
        tax.Name = 'Fatturazione - Fattura- Rateizzazione';
        tax.AQP_Codice__c = '402';
        tax.AQP_Attivo__c = true;
        tax.Processo_picklist__c = 'Fattura Rateizzazione';
        tax.AQP_Steps__c = '3';
        tax.AQP_Territorialita__c = '';
        tax.AQP_Record_Type_DeveloperName__c = 'AQP_Fattura_Rateizzazione';
        tax.AQP_Macrocategoria__c = 'Fatturazione';
        tax.AQP_Sottocategoria__c = 'Rateizzazione';
        tax.AQP_Categoria__c = 'Fattura';
        tax.Processo__c = 'Fattura Rateizzazione';
        tax.AQP_Invia_PEC_SMS_Chiusura__c = true;
        tax.AQP_Web__c = true;
        tax.AQP_APP__c = false;

        insert tax; 
        
        // Case
        Case testCase = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(tax.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), tax.Id).withMacroCategoria('Fatturazione').withCategoria('Fattura').withSottoCategoria('Rateizzazione').build();
        testCase.Origin = 'Telefono';
        testCase.AccountId = acc.Id;
        testCase.AQP_AnalisiPDR_IdCallout__c = 'idCalloutTest';
        testCase.AQP_Email_Ricontatto__c = 'emailtest@testemailtest.it';
        testCase.AQP_Data_richiesta__c = Date.today();
        insert testCase;
        
        // Checklist Items
        List<AQP_Checklist_Item__c> checklistItems = new List<AQP_Checklist_Item__c>();
        checklistItems.add(new AQP_Checklist_Item__c(
            AQP_Case__c = testCase.Id,
            AQP_Codice_Documento__c = 'A',
            AQP_Acquisito__c = true
        ));
        checklistItems.add(new AQP_Checklist_Item__c(
            AQP_Case__c = testCase.Id,
            AQP_Codice_Documento__c = 'B',
            AQP_Acquisito__c = false
        ));
        insert checklistItems;
        
        // Fatture per test
        Id fattureRateizzazioneRT = Schema.SObjectType.Fattura__c.getRecordTypeInfosByDeveloperName().get('AQP_Fatture_Rateizzazione').getRecordTypeId();
        
        List<Fattura__c> fatture = new List<Fattura__c>();
        fatture.add(new Fattura__c(
            Case__c = testCase.Id,
            RecordTypeId = fattureRateizzazioneRT,
            AQP_CheckedPDR__c = false,
            AQP_Numero_Fattura__c = 'FAT123',
            Name = 'Fattura Test 1',
            AQP_PdrAttivo__c = 'testpdrAttivo'
        ));
        insert fatture;
    }
    
    
    @isTest
    static void testGetAnalisiPdr_Success() {
        Case testCase = [SELECT Id FROM Case WHERE AQP_AnalisiPDR_IdCallout__c = 'idCalloutTest' LIMIT 1];
        Account testAccount = [SELECT Id FROM Account WHERE AQP_Conto_Contrattuale__c = 'CA123456' LIMIT 1];
        Account caAccount = new Account(Name = 'CA Test', AQP_Conto_Contrattuale__c = 'CA999999');
        insert caAccount;
        
        Test.setMock(HttpCalloutMock.class, new MockSAPResponse(true));
        
        Test.startTest();
        String result = AQP_FattureDaRateizzare.getAnalisiPdr(testCase.Id, caAccount.Id, 'idCalloutTest');
        Test.stopTest();
        
        System.assertNotEquals(null, result);
        System.assert(result.contains('"ESITO":"OK"'));
    }
    
    @isTest
    static void testGetAnalisiPdr_KO() {
        Case testCase = [SELECT Id FROM Case WHERE AQP_AnalisiPDR_IdCallout__c = 'idCalloutTest' LIMIT 1];
        Account testAccount = [SELECT Id FROM Account WHERE AQP_Conto_Contrattuale__c = 'CA123456' LIMIT 1];
        Account caAccount = new Account(Name = 'CA Test', AQP_Conto_Contrattuale__c = 'CA999999');
        insert caAccount;
        
        Test.setMock(HttpCalloutMock.class, new MockSAPResponse(false));
        
        Test.startTest();
        String result = AQP_FattureDaRateizzare.getAnalisiPdr(testCase.Id, caAccount.Id, 'idCalloutTest');
        Test.stopTest();
        
        System.assertNotEquals(null, result);
        System.assert(result.contains('"ESITO":"KO"'));
    }
    
    /*
    @isTest
    static void testGetAnalisiPdr_NoEmail() {
        Case testCaseNoEmail = new Case(
            Subject = 'Test No Email',
            Origin = 'Telefono',
            AQP_AnalisiPDR_IdCallout__c = 'idCalloutTest2'
        );
        Account testAccount = [SELECT Id FROM Account WHERE AQP_Conto_Contrattuale__c = 'CA123456' LIMIT 1];
        testCaseNoEmail.AccountId = testAccount.Id;
        insert testCaseNoEmail;
        
        Test.startTest();
        String result = AQP_FattureDaRateizzare.getAnalisiPdr(testCaseNoEmail.Id, null, 'idCalloutTest2');
        Test.stopTest();
        
        System.assert(result.contains('"ShowMessage"'));
        System.assert(result.contains('indirizzo email associato'));
    }
	*/
    
    @isTest
    static void testAnnullaPianoRateizzazione() {
        Case testCase = [SELECT Id FROM Case WHERE AQP_AnalisiPDR_IdCallout__c = 'idCalloutTest' LIMIT 1];
        Id pdrRateizzazioneRT = Schema.SObjectType.Fattura__c.getRecordTypeInfosByDeveloperName().get('AQP_PdR_Rateizzazione').getRecordTypeId();
        Id fattureRateizzazioneRT = Schema.SObjectType.Fattura__c.getRecordTypeInfosByDeveloperName().get('AQP_Fatture_Rateizzazione').getRecordTypeId();
        
        List<Fattura__c> fatture = new List<Fattura__c>();
        fatture.add(new Fattura__c(
            Case__c = testCase.Id,
            RecordTypeId = pdrRateizzazioneRT,
            AQP_Modello_PDR__c = 'MOD1',
            AQP_Numero_Rate__c = 12,
            AQP_Data_Inizio_PDR__c = Date.today()
        ));
        
        fatture.add(new Fattura__c(
            Case__c = testCase.Id,
            RecordTypeId = fattureRateizzazioneRT,
            AQP_CheckedPDR__c = true,
            AQP_Numero_Fattura__c = 'FAT234',
            Name = 'Fattura Test 2'
        ));
        insert fatture;
        
        Test.startTest();
        AQP_FattureDaRateizzare.annullaPianoRateizzazione(testCase.Id);
        Test.stopTest();
        
        List<Fattura__c> remainingPdr = [SELECT Id FROM Fattura__c WHERE Case__c = :testCase.Id AND RecordType.DeveloperName = 'AQP_PdR_Rateizzazione'];
        List<Fattura__c> remainingCheckedF = [SELECT Id FROM Fattura__c WHERE Case__c = :testCase.Id AND RecordType.DeveloperName = 'AQP_Fatture_Rateizzazione' AND AQP_CheckedPDR__c = true];
        System.assertEquals(0, remainingPdr.size());
        System.assertEquals(0, remainingCheckedF.size());
    }
    
    @isTest
    static void testGetFattureData() {
        Case testCase = [SELECT Id FROM Case WHERE AQP_AnalisiPDR_IdCallout__c = 'idCalloutTest' LIMIT 1];
        
        Test.startTest();
        Map<String, Object> result = AQP_FattureDaRateizzare.getFattureData(testCase.Id, false);
        Test.stopTest();
        
        List<Object> fatture = (List<Object>) result.get('fatture');
        System.assertNotEquals(0, fatture.size());
    }
    
    @isTest
    static void testGetFattureAttiveData() {
        Case testCase = [SELECT Id FROM Case WHERE AQP_AnalisiPDR_IdCallout__c = 'idCalloutTest' LIMIT 1];
        
        Test.startTest();
        Map<String, Object> result = AQP_FattureDaRateizzare.getFattureAttiveData(testCase.Id);
        Test.stopTest();
        
        List<Object> fatture = (List<Object>) result.get('fatture');
        System.assertNotEquals(0, fatture.size());
    }
    
    /*
    @isTest
    static void testCreateIdCallout() {
        Case testCase = [SELECT Id FROM Case WHERE AQP_AnalisiPDR_IdCallout__c = 'idCalloutTest' LIMIT 1];
        
        Test.startTest();
        String idCallout = AQP_FattureDaRateizzare.createIdCallout('test1');
        Test.stopTest();
        
        System.assertNotEquals(null, idCallout);
    }
	*/
    
    @isTest
    static void testDeleteFatturePdr() {
        Case testCase = [SELECT Id FROM Case WHERE AQP_AnalisiPDR_IdCallout__c = 'idCalloutTest' LIMIT 1];
        
        Test.startTest();
        AQP_FattureDaRateizzare.deleteFatturePdr(testCase.Id);
        Test.stopTest();
        
        List<Fattura__c> remaining = [SELECT Id FROM Fattura__c WHERE Case__c = :testCase.Id AND RecordType.DeveloperName = 'AQP_Fatture_Rateizzazione'];
        System.assertEquals(0, remaining.size());
    }
    
    /*
    @isTest
    static void testCreateAndSaveIdCallout() {
        Case testCase = [SELECT Id FROM Case WHERE AQP_AnalisiPDR_IdCallout__c = 'idCalloutTest' LIMIT 1];
        
        Test.startTest();
        String idCallout = AQP_FattureDaRateizzare.createAndSaveIdCallout(testCase.Id);
        Test.stopTest();
        
        System.assertNotEquals(null, idCallout);
        Case updatedCase = [SELECT Id, AQP_AnalisiPDR_IdCallout__c FROM Case WHERE Id = :testCase.Id LIMIT 1];
        System.assertEquals(idCallout, updatedCase.AQP_AnalisiPDR_IdCallout__c);
    }
    
    
    @isTest
    static void testGetCodiceCAFromId() {
        Account caAccount = new Account(Name = 'CA Test', AQP_Conto_Contrattuale__c = 'TESTCA123');
        insert caAccount;
        
        Test.startTest();
        String codiceCA = AQP_FattureDaRateizzare.getCodiceCAFromId(caAccount.Id);
        Test.stopTest();
        
        System.assertEquals('TESTCA123', codiceCA);
    }
    */
    
    /*@isTest
    static void testGetErrorMessagesMap() {
        Test.startTest();
        Map<String, String> errorMap = AQP_FattureDaRateizzare.getErrorMessagesMap('Telefono');
        Test.stopTest();
        
        // Verifica che non crashi anche se non trova metadata
        System.assertNotEquals(null, errorMap);
    }*/
    
    @isTest
    static void testAggiornaFattureSelezionate() {
        Case testCase = [SELECT Id FROM Case WHERE AQP_AnalisiPDR_IdCallout__c = 'idCalloutTest' LIMIT 1];
        List<Fattura__c> fatture = [SELECT Id FROM Fattura__c WHERE Case__c = :testCase.Id AND RecordType.DeveloperName = 'AQP_Fatture_Rateizzazione'];
        List<Id> fattureIds = new List<Id>{fatture[0].Id};
        
        Test.startTest();
        AQP_FattureDaRateizzare.aggiornaFattureSelezionate(fattureIds, 'MOD_TEST', 6, testCase.Id,true);
        Test.stopTest();
        
        Fattura__c pdrFattura = [SELECT AQP_Modello_PDR__c, AQP_Numero_Rate__c FROM Fattura__c WHERE Case__c = :testCase.Id AND RecordType.DeveloperName = 'AQP_PdR_Rateizzazione' LIMIT 1];
        List<Fattura__c> pdrFattureChecked = [SELECT AQP_Modello_PDR__c, AQP_Numero_Rate__c FROM Fattura__c WHERE Case__c = :testCase.Id AND RecordType.DeveloperName = 'AQP_Fatture_Rateizzazione' AND AQP_CheckedPDR__c = true LIMIT 1];
        System.assertEquals('MOD_TEST', pdrFattura.AQP_Modello_PDR__c);
        System.assertEquals(6, pdrFattura.AQP_Numero_Rate__c);
        System.assertNotEquals(0, pdrFattureChecked.size());
    }
    
    @isTest
    static void testGetPianoPDR() {
        Case testCase = [SELECT Id FROM Case WHERE AQP_AnalisiPDR_IdCallout__c = 'idCalloutTest' LIMIT 1];
        
        Test.startTest();
        List<Fattura__c> pianoPDR = AQP_FattureDaRateizzare.getPianoPDR(testCase.Id);
        Test.stopTest();
        
        System.assertNotEquals(null, pianoPDR);
    }
    
    /*
    @isTest
    static void testGetAllMaxRateModelli() {
        Test.startTest();
        List<AQP_MaxRate_ModelloPDR__mdt> modelli = AQP_FattureDaRateizzare.getAllMaxRateModelli();
        Test.stopTest();
        
        System.assertNotEquals(null, modelli);
    }
    */
    
    @isTest
    static void testInitPdrData() {
        Case testCase = [SELECT Id FROM Case WHERE AQP_AnalisiPDR_IdCallout__c = 'idCalloutTest' LIMIT 1];
        
        Test.startTest();
        AQP_FattureDaRateizzare.PdrInitWrapper result = AQP_FattureDaRateizzare.initPdrData(testCase.Id);
        Test.stopTest();
        
        System.assertNotEquals(null, result);
        System.assertNotEquals(null, result.emailContact);
    }
    
    
    @isTest
    static void testGetAnalisiPdr_Exception() {
        Case testCase = [SELECT Id FROM Case WHERE AQP_AnalisiPDR_IdCallout__c = 'idCalloutTest' LIMIT 1];
        Account caAccount = new Account(Name = 'CA Test', AQP_Conto_Contrattuale__c = 'CA999999');
        insert caAccount;
        
        Test.setMock(HttpCalloutMock.class, new MockHttpFailure());
        
        Test.startTest();
        String result = AQP_FattureDaRateizzare.getAnalisiPdr(testCase.Id, caAccount.Id, 'idCalloutTest');
        Test.stopTest();
        
        System.assert(result.contains('"ESITO":"KO"'));
    }
    
    @isTest
    static void testCreateAndSaveIdCallout_success() {
        Case testCase = [SELECT Id, AQP_Ticket_ID__c FROM Case WHERE AQP_AnalisiPDR_IdCallout__c = 'idCalloutTest' LIMIT 1];
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new AdminOperationsMock());
        String idCallout = AQP_FattureDaRateizzare.createAndSaveIdCallout(testCase.Id);
        Test.stopTest();
    
        System.assertNotEquals(null, idCallout);
    
        Case updatedCase = [SELECT 
            AQP_AnalisiPDR_IdCallout__c, 
            AQP_EsitoPDR__c, 
            AQP_SchedaSintesiPDR__c,
            AQP_PDR_E_MSG__c, 
            AQP_EsitoAnalisiPDR_CodErr__c
            FROM Case WHERE Id = :testCase.Id];
            
        System.assertEquals(idCallout, updatedCase.AQP_AnalisiPDR_IdCallout__c);
        System.assertEquals(null, updatedCase.AQP_EsitoPDR__c);
        System.assertEquals(null, updatedCase.AQP_SchedaSintesiPDR__c);
        System.assertEquals(null, updatedCase.AQP_PDR_E_MSG__c);
        System.assertEquals(null, updatedCase.AQP_EsitoAnalisiPDR_CodErr__c);
    }

    
    
    // Mock per HTTP Callout
    
    private class MockSAPResponse implements HttpCalloutMock {
        private Boolean success;
        
        public MockSAPResponse(Boolean success) {
            this.success = success;
        }
        
        public HTTPResponse respond(HTTPRequest req) {
            HTTPResponse res = new HTTPResponse();
            res.setHeader('Content-Type', 'application/json');
            
            if (success) {
                res.setBody('{"ESITO":"OK","ID_CALLOUT":"idCalloutTest","ID_OGGETTO":"Test123"}');
                res.setStatusCode(200);
            } else {
                res.setBody('{"ESITO":"KO","T_MSG":[{"CODESITO":"001","TEXT":"Errore SAP"}]}');
                res.setStatusCode(200);
            }
            return res;
        }
    }
    
    private class MockHttpFailure implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HTTPResponse res = new HTTPResponse();
            res.setStatusCode(500);
            res.setBody('Server Error');
            return res;
        }
    }
    
    private class AdminOperationsMock implements HttpCalloutMock {
    public HTTPResponse respond(HTTPRequest req) {
        HTTPResponse res = new HTTPResponse();
        res.setHeader('Content-Type', 'application/json');
        
        // Esattamente quello che il client si aspetta dopo il double deserialize
        String innerResponse = '{"data": {"operationSuccess": true}}';
        String outerResponse = JSON.serialize(innerResponse);  // " {\"data\": {\"operationSuccess\": true} } "
        res.setBody(outerResponse);
        res.setStatusCode(200);
        
        return res;
    }
}

}