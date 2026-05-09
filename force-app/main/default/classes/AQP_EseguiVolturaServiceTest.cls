@isTest
private class AQP_EseguiVolturaServiceTest {
     @TestSetup
    static void setupTestData() {
         Account b = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('1234s56789').build();
         b.AQP_Business_Partner__c='33333';
         insert b;
         Account a = new AQP_TestDataFactory.AccountBuilder()
                 .withName('Test Account')
                 .withBusinessPartner('100666037599')
                 .withContoContrattuale('200001108657')
                 .build();
         a.ParentId=b.Id;
         insert a;
         AQP_Tassonomia__c tax = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Voltura').withSommarioRichiesta('Servizio').withSottoclasse('Voltura').withTipoRichiesta('Contrattualistica').withName('Contrattualistica - Voltura - Servizio').build();
         tax.AQP_Record_Type_DeveloperName__c = 'Voltura';
         insert tax;
         Case c = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.VOLTURA_RECORDTYPEID, tax.Id).withMacroCategoria('Contrattualistica').withCategoria('Voltura').withSottoCategoria('Servizio').build();
         c.AQP_Matricola_Contatore_Volt__c='XXY';
         c.AQP_Lettura_Volt__c='123';
          vlocity_cmt__Premises__c prem = new vlocity_cmt__Premises__c();
            prem.vlocity_cmt__UnitNumber__c = '12';
            prem.vlocity_cmt__City__c = 'CAIVANO';
            prem.AQP_Frazione__c = 'CAIVANO';
            prem.vlocity_cmt__StreetAddress__c = 'PARCO VERDE';
            insert prem;
            vlocity_cmt__ServicePoint__c s = new vlocity_cmt__ServicePoint__c();
            s.vlocity_cmt__PremisesId__c = prem.Id;
            s.vlocity_cmt__ServicePointNumber__c = '80023';
            s.AQP_Codice_Impianto__c = '80023';
            s.AQP_Stato__c = 'Libero';
            s.vlocity_cmt__InstallationType__c = 'IDMA';
            insert s;
         Asset ass = new Asset();
         ass.Name = 'Asset test';
         ass.vlocity_cmt__ServicePointId__c = s.Id;
         ass.AccountId = a.Id;
         insert ass;
         Contract testContratto = new Contract(Name = 'Test Contratto',AccountId = a.Id,AQP_Asset__c=ass.Id,AQP_Operando_AQ_CONSANN__c='123');
         testContratto.AQP_Numero_Contratto__c='3333';
         insert testContratto;
        List<AQP_Integrazioni__c> settingsList = [SELECT Id FROM AQP_Integrazioni__c WHERE Name = 'AQP_EseguiLettura' LIMIT 1];
        if (settingsList.isEmpty()) {
            AQP_Integrazioni__c setting = new AQP_Integrazioni__c();
            setting.Name = 'AQP_EseguiLettura';
            setting.AQP_Path__c = 'https://dummy-endpoint.example.com/api';  
            setting.AQP_Timeout__c = '6000';
            setting.AQP_Method__c = 'POST';
            setting.AQP_Client_Id__c = 'dummyClientId';
            setting.AQP_Client_Secret__c = 'dummyClientSecret';
            setting.isMock__c = true;  
            insert setting;
        }else{
               settingsList[0].AQP_Path__c = 'https://dummy-endpoint.example.com/api'; 
               update settingsList[0];
        }
        vlocity_cmt__InventoryItem__c inv = new vlocity_cmt__InventoryItem__c();
        inv.vlocity_cmt__Status__c = AQP_Constants.CONTATORE_STATO_ATTIVO;
        inv.vlocity_cmt__ServicePointId__c = s.Id;
        inv.AQP_Matricola_Contatore__c = 'MAT123';
        inv.RecordTypeId = AQP_Constants.CONTATORE_RT;
        insert inv;
        Contract contratto = new AQP_TestDataFactory.ContractBuilder()
            .withAccount(a.Id)
            .withNumeroContratto('200001108657') 
            .buildAndSave();
         c.AQP_Service_Point__c=s.Id;
        c.AQP_contract__c = testContratto.Id;
        c.AQP_Nuovo_Contratto__c = contratto.Id;
        c.AQP_Lettura_Contatore__c = 12;
        c.AQP_Ticket_ID__c = '13513';
        c.AQP_Tassonomia__c = tax.Id;
        c.AQP_Data_Ultima_Lettura_Contatore__c = Date.today();
        c.AQP_Lettura_contatore_SAP__c = 12345;
        c.AQP_Data_Ultima_lettura_SAP__c = Date.today();
        c.AQP_AccolloDebitoria__c = 'NO';
         c.AQP_BP_Uscente__c = a.Id;
         c.AQP_CA_Uscente__c = b.Id;
         System.debug('RecordTypeId Case prima dell insert: ' + c.RecordTypeId);
         System.debug('Picklist disponibili: ' + Case.AQP_AccolloDebitoria__c.getDescribe().getPicklistValues());
         insert c;
         System.debug('RecordTypeId Case Dopo dell insert: ' + c.RecordTypeId);
        AQP_Ulteriori_Dettagli__c dettaglio = new AQP_Ulteriori_Dettagli__c(
        AQP_Case__c = c.Id,
        AQP_Stato__c = 'Chiuso',
        AQP_Di_essere__c = 'TestDiEssere',
        AQP_Titolare__c = 'TestTitolare',
        AQP_Essere_dal__c = Date.today(),
        AQP_Immobile__c = String.valueOf(1),
        AQP_Nr_Concessione_edilizia__c = 'NC123',
        AQP_Qualita__c = true,
        AQP_Data_rilascio_concessione__c = Date.today(),
        AQP_Tipo_fonte_idrica__c = '5',
        AQP_Nr_Componenti_familiari__c = 2,
        AQP_Dichiarazione_muro_del_contatore__c = 'Muro',
        AQP_Tipo_Allaccio_fogna__c = '3',
        AQP_Nr_Autorizzazione_AUA__c = 'AUA123',
        AQP_Il__c = Date.today(),
        AQP_Dal__c = 'ComuneXYZ',
        AQP_Sezione_urbana__c = '2',
        AQP_Foglio_di_mappa__c = 'F1',
        AQP_Particella__c = 'P1',
        AQP_Subalterno_particella__c = 'S1',
        AQP_Non_Accatastato__c = true,
        AQP_Non_Accatastabile__c = true,    
        AQP_Non_Disalimentabile__c = 'SI',
        AQP_Uso_Servizio__c = '050_PUBBLICO_ANNUO',
        AQP_Skip_Validation__c = true,
        AQP_Causale_Non_disalimentabilita__c = 'd',
        AQP_Tipo_di_scarico__c = 'ScaricoTipo',
        AQP_Moduli_Impegnativi_Contr_Nr__c = 3,
        AQP_Tipo_Edificio__c = 'EdificioTest',
        AQP_Promo__c = 'SI',
        AQP_Dati_Sensibili__c = 'SI'
        );
        insert dettaglio;
    }

     @isTest
    static void testEseguiLetturaDati_Success() {
        Case testCase = [SELECT Id,AQP_Processo__c, CaseNumber, AQP_Service_Point__c, AQP_Service_Point__r.AQP_Codice_Impianto__c,AQP_Contract__r.AQP_Asset__r.vlocity_cmt__ServicePointId__r.AQP_Codice_Impianto__c FROM Case LIMIT 1];
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.AQP_EseguiLetturaMockOK());
        AQP_EseguiVolturaService.EseguiVolturaResponse response = AQP_EseguiVolturaService.sendEseguiVolturaRequest(testCase.Id);
        Test.stopTest();
    }

    @isTest
    static void testEseguiLetturaDatiko() {
        AQP_Integrazioni__c setting = [SELECT Id FROM AQP_Integrazioni__c WHERE Name = 'AQP_EseguiLettura' LIMIT 1];
        vlocity_cmt__ServicePoint__c srv = [SELECT Id from vlocity_cmt__ServicePoint__c LIMIT 1];
        Case testCase = [SELECT Id,CaseNumber,AQP_Service_Point__r.AQP_Codice_Impianto__c FROM Case LIMIT 1];
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.AQP_EseguiLetturaMockKO());
        AQP_EseguiVolturaService.EseguiVolturaResponse response = AQP_EseguiVolturaService.sendEseguiVolturaRequest(testCase.Id);
        Test.stopTest();
    }

}