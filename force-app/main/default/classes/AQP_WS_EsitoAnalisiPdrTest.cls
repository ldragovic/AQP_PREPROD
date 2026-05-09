@isTest
private class AQP_WS_EsitoAnalisiPdrTest {
    
    @TestSetup
    static void setupTestData() {
        
        // Account per test
        Account acc1 = new Account(
            Name = 'Test Account 1',
            AQP_Business_Partner__c = '1234567890',
            AQP_Conto_Contrattuale__c = 'CA123456'
        );
        Account acc2 = new Account(
            Name = 'Test Account 2',
            AQP_Business_Partner__c = '0987654321',
            AQP_Conto_Contrattuale__c = 'CA999999'
        );
        insert new List<Account>{acc1, acc2};
        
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
        testCase.AccountId = acc1.Id;
        testCase.AQP_AnalisiPDR_IdCallout__c = 'TEST_ID_CALLOUT_123';
        testCase.AQP_Email_Ricontatto__c = 'emailtest@testemailtest.it';
        testCase.AQP_Data_richiesta__c = Date.today();
        insert testCase;

        Id fattureRateizzazioneRT = Schema.SObjectType.Fattura__c.getRecordTypeInfosByDeveloperName().get('AQP_Fatture_Rateizzazione').getRecordTypeId();
        List<Fattura__c> fatture = new List<Fattura__c>();
        fatture.add(new Fattura__c(
            Case__c = testCase.Id,
            RecordTypeId = fattureRateizzazioneRT,
            AQP_CheckedPDR__c = false,
            AQP_Numero_Fattura__c = 'FAT_EXISTING',
            Name = 'Fattura Da Cancellare'
        ));
        insert fatture;
    }
    
    @isTest
    static void testReceiveEsito_Success() {
        Case testCase = [SELECT Id, AQP_AnalisiPDR_IdCallout__c FROM Case WHERE AQP_AnalisiPDR_IdCallout__c = 'TEST_ID_CALLOUT_123' LIMIT 1];
        
        String jsonBody = '{' +
            '"IdCallout": "' + testCase.AQP_AnalisiPDR_IdCallout__c + '",' +
            '"COD_ERR": "0",' +
            '"E_ESITO": "OK",' +
            '"FATTURE": [{' +
                '"ContoContrattuale": "CA123456",' +
                '"Contratto": "CONTR001",' +
                '"RaccCost": "RACCCOST1",' +
                '"TipoPdR": "TIPO1",' +
                '"ModelloPdR": "MOD1",' +
                '"ModelloPdRUnico": "MOD1U",' +
                '"Condizione": "COND1",' +
                '"FtPdR": "FTPDR1",' +
                '"Blocsoll": "BLOC1",' +
                '"Fattura": "FAT001",' +
                '"DtScad": "2025-12-31",' +
                '"ImpOriginario": "1000.00",' +
                '"ImpResiduo": "900.00"' +
            '}],' +
            '"MessaggiControlli": [{' +
                '"MSG_CONTROLLI_TXT": "messaggio di controllo test",' +
                '"CodMsg": "01"' +
            '}]' +
        '}';
        
        RestRequest req = new RestRequest();
        req.requestURI = '/services/apexrest/esitoAnalisiPdr/';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(jsonBody);
        RestContext.request = req;
        
        Test.startTest();
        AQP_WS_EsitoAnalisiPdr.EsitoPdrResponse response = AQP_WS_EsitoAnalisiPdr.receiveEsito();
        Test.stopTest();
        
        System.assertEquals('OK', response.ESITO);
        System.assertEquals('Fatture ricevute', response.MESSAGGIO);
        
        // Verifico creazione Fattura__c
        List<Fattura__c> newFatture = [SELECT Id, AQP_Numero_Fattura__c, AQP_Numero_Contratto_Sap__c FROM Fattura__c WHERE Case__c = :testCase.Id];
        System.assertEquals(1, newFatture.size(), 'Deve creare una nuova fattura');
        System.assertEquals('FAT001', newFatture[0].AQP_Numero_Fattura__c);
        
        // Verifico update Case
        Case updatedCase = [SELECT AQP_EsitoAnalisiPDR_CodErr__c FROM Case WHERE Id = :testCase.Id];
        System.assertEquals('01;', updatedCase.AQP_EsitoAnalisiPDR_CodErr__c);
    }
    
    @isTest
    static void testReceiveEsito_NoCaseFound() {
        String jsonBody = '{"IdCallout": "NON_EXISTENT_ID", "COD_ERR": "0", "FATTURE": []}';
        
        RestRequest req = new RestRequest();
        req.requestURI = '/services/apexrest/esitoAnalisiPdr/';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(jsonBody);
        RestContext.request = req;
        
        Test.startTest();
        AQP_WS_EsitoAnalisiPdr.EsitoPdrResponse response = AQP_WS_EsitoAnalisiPdr.receiveEsito();
        Test.stopTest();
        
        System.assertEquals('KO', response.ESITO);
        System.assertEquals('401', response.CODESITO);
        System.assert(response.MESSAGGIO.contains('Non è stato individuato il Case'));
    }
    
    @isTest
    static void testReceiveEsito_DeserializationError() {
        String invalidJson = 'INVALID JSON {';
        
        RestRequest req = new RestRequest();
        req.requestURI = '/services/apexrest/esitoAnalisiPdr/';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(invalidJson);
        RestContext.request = req;
        
        Test.startTest();
        AQP_WS_EsitoAnalisiPdr.EsitoPdrResponse response = AQP_WS_EsitoAnalisiPdr.receiveEsito();
        Test.stopTest();
        
        System.assertEquals('KO', response.ESITO);
        System.assertEquals('500', response.CODESITO);
        System.assert(response.MESSAGGIO.contains('Errore durante l\'elaborazione'));
    }
    
    @isTest
    static void testReceiveEsito_DateParsingError() {
        Case testCase = [SELECT Id, AQP_AnalisiPDR_IdCallout__c FROM Case WHERE AQP_AnalisiPDR_IdCallout__c = 'TEST_ID_CALLOUT_123' LIMIT 1];
        
        String jsonBody = '{' +
            '"IdCallout": "' + testCase.AQP_AnalisiPDR_IdCallout__c + '",' +
            '"COD_ERR": "0",' +
            '"E_ESITO": "OK",' +
            '"FATTURE": [{' +
                '"ContoContrattuale": "CA123456",' +
                '"DtScad": "INVALID_DATE"' +  // Data invalida per testare parsing
            '}]' +
        '}';
        
        RestRequest req = new RestRequest();
        req.requestURI = '/services/apexrest/esitoAnalisiPdr/';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(jsonBody);
        RestContext.request = req;
        
        Test.startTest();
        AQP_WS_EsitoAnalisiPdr.EsitoPdrResponse response = AQP_WS_EsitoAnalisiPdr.receiveEsito();
        Test.stopTest();
        
        System.assertEquals('KO', response.ESITO);
        System.assertEquals('500', response.CODESITO);
    }
    
    @isTest
    static void testReceiveEsito_DeleteExistingFatture() {
        Case testCase = [SELECT Id, AQP_AnalisiPDR_IdCallout__c FROM Case WHERE AQP_AnalisiPDR_IdCallout__c = 'TEST_ID_CALLOUT_123' LIMIT 1];
        
        String jsonBody = '{' +
            '"IdCallout": "' + testCase.AQP_AnalisiPDR_IdCallout__c + '",' +
            '"COD_ERR": "0",' +
            '"FATTURE": []' +  
        '}';
        
        RestRequest req = new RestRequest();
        req.requestURI = '/services/apexrest/esitoAnalisiPdr/';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(jsonBody);
        RestContext.request = req;
        
        Test.startTest();
        AQP_WS_EsitoAnalisiPdr.EsitoPdrResponse response = AQP_WS_EsitoAnalisiPdr.receiveEsito();
        Test.stopTest();
        
        System.assertEquals('OK', response.ESITO);
        
        // Verifico che le fatture esistenti siano state cancellate
        List<Fattura__c> remainingFatture = [SELECT Id FROM Fattura__c WHERE Case__c = :testCase.Id AND RecordType.DeveloperName = 'AQP_Fatture_Rateizzazione'];
        System.assertEquals(0, remainingFatture.size());
    }
    
    @isTest
    static void testReceiveEsito_MultipleFatture() {
        Case testCase = [SELECT Id, AQP_AnalisiPDR_IdCallout__c FROM Case WHERE AQP_AnalisiPDR_IdCallout__c = 'TEST_ID_CALLOUT_123' LIMIT 1];
        
        String jsonBody = '{' +
            '"IdCallout": "' + testCase.AQP_AnalisiPDR_IdCallout__c + '",' +
            '"COD_ERR": "0",' +
            '"E_ESITO": "OK",' +
            '"FATTURE": [' +
                '{"ContoContrattuale": "CA123456", "Fattura": "FAT001"},' +
                '{"ContoContrattuale": "CA999999", "Fattura": "FAT002"}' +
            ']' +
        '}';
        
        RestRequest req = new RestRequest();
        req.requestURI = '/services/apexrest/esitoAnalisiPdr/';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(jsonBody);
        RestContext.request = req;
        
        Test.startTest();
        AQP_WS_EsitoAnalisiPdr.EsitoPdrResponse response = AQP_WS_EsitoAnalisiPdr.receiveEsito();
        Test.stopTest();
        
        System.assertEquals('OK', response.ESITO);
        List<Fattura__c> newFatture = [SELECT Id FROM Fattura__c WHERE Case__c = :testCase.Id];
        System.assertEquals(2, newFatture.size());
    }
}