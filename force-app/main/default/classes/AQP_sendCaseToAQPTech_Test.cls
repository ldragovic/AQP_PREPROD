@isTest
private with sharing class AQP_sendCaseToAQPTech_Test {
    @isTest
    static void retriveWrapperInformationTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
                .withAttivo(true)
                .withProcesso('Letturazione')
                .withSommarioRichiesta('Lettura')
                .withSottoclasse('Servizi Rilevazione')
                .withTipoRichiesta('Letturazione')
                .withVerbale('Verbale Installazione Lettura Contatore')
                .withName('Letturazione - Servizi Rilevazione - Lettura')
                .buildAndSave();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').buildAndSave();
        vlocity_cmt__Premises__c premises = new vlocity_cmt__Premises__c();
        insert premises;
        vlocity_cmt__ServicePoint__c serv = new vlocity_cmt__ServicePoint__c();
        serv.vlocity_cmt__PremisesId__c = premises.Id;
        insert serv;
        vlocity_cmt__InventoryItem__c testItem = new vlocity_cmt__InventoryItem__c(
                AQP_Calibro__c = 'MC. 3',
                RecordTypeId = AQP_Constants.CONTATORE_RT,
                vlocity_cmt__Status__c = AQP_Constants.CONTATORE_STATO_ATTIVO,
                vlocity_cmt__SerialNumber__c = '1234567890'
        );
        insert testItem;
        AQP_Materiale_SAP__c materiale = new AQP_Materiale_SAP__c();
        materiale.Name = 'materiale';
        materiale.AQP_ATO__c = 'ato';
        materiale.AQP_Descrizione__c = 'materiale test';
        materiale.AQP_VTWEG__c = '09';
        materiale.AQP_Tipo__c = testItem.vlocity_cmt__SerialNumber__c.mid(2, 1);
        materiale.AQP_Materiale_SAP__c = 'MaterialeSAP';
        insert materiale;
        AQP_Reparti__c rep = new AQP_TestDataFactory.RepartiBuilder('Campania', 'NAPOLI').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
                .withBillingAccount(acc.Id)
                .withMacroCategoria('Letturazione')
                .withCategoria('Servizi Rilevazione')
                .withSottoCategoria('Lettura')
                .withStatus(AQP_Constants.CASE_STATO_CHIUSO)
                .withAbitato(rep.Id)
                .withServicePoint(serv.Id)
                .buildAndSave();
        AQP_Appuntamento__c app = AQP_TestSetupClass.creaAppuntamento(caseLetturazione.Id);
        insert app;
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_Domiciliazione', 'domiciliazione-bancaria', '2000', 'PATCH', '473032ba0fad468796299af8332d568e', 'F6D2dB0d2794479f8D85C508176EFa7A').buildAndSave();
        new AQP_TestDataFactory.AuthKeysAQPTechBuilder('a6x7a0000004esF', '06324204d4f64c44ad271ddfbd3cd835', '022BAEDc34504E669c54E3e2a680a6Dc').buildAndSave();
        Test.startTest();
        AQP_sendCaseToAQPTech.makePostRequest(null);
        AQP_sendCaseToAQPTech.makePostRequest(caseLetturazione.Id);
        Test.stopTest();
    }

    @isTest
    static void retriveWrapperInformationTest2() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
                .withAttivo(true)
                .withProcesso('Letturazione')
                .withSommarioRichiesta('Lettura')
                .withSottoclasse('Servizi Rilevazione')
                .withTipoRichiesta('Letturazione')
                .withVerbale('Verbale Installazione Lettura Contatore')
                .withName('Letturazione - Servizi Rilevazione - Lettura')
                .buildAndSave();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').buildAndSave();
        vlocity_cmt__Premises__c premises = new vlocity_cmt__Premises__c();
        insert premises;
        vlocity_cmt__ServicePoint__c serv = new vlocity_cmt__ServicePoint__c();
        serv.vlocity_cmt__PremisesId__c = premises.Id;
        insert serv;
        vlocity_cmt__InventoryItem__c testItem = new vlocity_cmt__InventoryItem__c(
                AQP_Calibro__c = 'MC. 3',
                RecordTypeId = AQP_Constants.CONTATORE_RT,
                vlocity_cmt__Status__c = AQP_Constants.CONTATORE_STATO_ATTIVO,
                vlocity_cmt__SerialNumber__c = '1234567890',
                vlocity_cmt__ServicePointId__c = serv.Id
        );
        insert testItem;
        AQP_Materiale_SAP__c materiale = new AQP_Materiale_SAP__c();
        materiale.Name = 'materiale';
        materiale.AQP_ATO__c = 'ato';
        materiale.AQP_Descrizione__c = 'materiale test';
        materiale.AQP_VTWEG__c = '09';
        materiale.AQP_Tipo__c = testItem.vlocity_cmt__SerialNumber__c.mid(2, 1);
        materiale.AQP_Materiale_SAP__c = 'MaterialeSAP';
        insert materiale;
        AQP_Reparti__c rep = new AQP_TestDataFactory.RepartiBuilder('Campania', 'NAPOLI').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
                .withBillingAccount(acc.Id)
                .withMacroCategoria('Letturazione')
                .withCategoria('Servizi Rilevazione')
                .withSottoCategoria('Lettura')
                .withStatus(AQP_Constants.CASE_STATO_CHIUSO)
                .withAbitato(rep.Id)
                .withServicePoint(serv.Id)
                .buildAndSave();
        AQP_Appuntamento__c app = AQP_TestSetupClass.creaAppuntamento(caseLetturazione.Id);
        insert app;
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_Domiciliazione', 'domiciliazione-bancaria', '2000', 'PATCH', '473032ba0fad468796299af8332d568e', 'F6D2dB0d2794479f8D85C508176EFa7A').buildAndSave();
        new AQP_TestDataFactory.AuthKeysAQPTechBuilder('a6x7a0000004esF', '06324204d4f64c44ad271ddfbd3cd835', '022BAEDc34504E669c54E3e2a680a6Dc').buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseCreazioneLavoro());
        AQP_sendCaseToAQPTech.makePostRequest(caseLetturazione.Id);
        Test.stopTest();
    }
    @isTest
    static void retriveWrapperInformationTest3() {
        Account a = new AQP_TestDataFactory.AccountBuilder()
                .withName('Test Account')
                .withBusinessPartner('1000037599')
                .withContoContrattuale('200001108657')
                .buildAndSave();
        vlocity_cmt__Premises__c premises = new vlocity_cmt__Premises__c();
        insert premises;
        vlocity_cmt__ServicePoint__c s = new vlocity_cmt__ServicePoint__c();
        s.vlocity_cmt__ServicePointNumber__c = '80023';
        s.AQP_Codice_Impianto__c = '80023';
        s.AQP_Stato__c = 'Libero';
        s.vlocity_cmt__InstallationType__c = 'IDMA';
        s.vlocity_cmt__PremisesId__c = premises.Id;
        insert s;
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Voltura').withSommarioRichiesta('Servizio').withSottoclasse('Voltura').withTipoRichiesta('Contrattualistica').withName('Contrattualistica - Voltura - Servizio').buildAndSave();
        vlocity_cmt__InventoryItem__c testItem = new vlocity_cmt__InventoryItem__c(
                AQP_Calibro__c = 'MC. 3',
                RecordTypeId = AQP_Constants.CONTATORE_RT,
                vlocity_cmt__Status__c = AQP_Constants.CONTATORE_STATO_ATTIVO,
                vlocity_cmt__SerialNumber__c = '1234567890',
                vlocity_cmt__ServicePointId__c = s.Id
        );
        insert testItem;
        AQP_Materiale_SAP__c materiale = new AQP_Materiale_SAP__c();
        materiale.Name = 'materiale';
        materiale.AQP_ATO__c = 'ato';
        materiale.AQP_Descrizione__c = 'materiale test';
        materiale.AQP_VTWEG__c = '09';
        materiale.AQP_Tipo__c = testItem.vlocity_cmt__SerialNumber__c.mid(2, 1);
        materiale.AQP_Materiale_SAP__c = 'MaterialeSAP';
        insert materiale;
        AQP_Reparti__c rep = new AQP_TestDataFactory.RepartiBuilder('Campania', 'NAPOLI').buildAndSave();
        Case c = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.VOLTURA_RECORDTYPEID, tassonomia.Id).withMacroCategoria('Contrattualistica').withCategoria('Voltura').withSottoCategoria('Servizio').withProcesso('Voltura').build();
        c.AQP_Service_Point__c = s.Id;
        c.AccountId=a.Id;
        insert c;
        AQP_Appuntamento__c app = AQP_TestSetupClass.creaAppuntamento(c.Id,'CONFERMATO');
        app.AQP_Id_Appuntamento__c ='123456';
        insert app;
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
                AQP_Dati_Sensibili__c = 'SI',
                AQP_Desc_Tipo_Impianto__c = 'IDMA',
                AQP_Uso_Servizio_Dipendente__c = '050_PUBBLICO_ANNUO'
        );
        insert dettaglio;
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_Domiciliazione', 'domiciliazione-bancaria', '2000', 'PATCH', '473032ba0fad468796299af8332d568e', 'F6D2dB0d2794479f8D85C508176EFa7A').buildAndSave();
        new AQP_TestDataFactory.AuthKeysAQPTechBuilder('a6x7a0000004esF', '06324204d4f64c44ad271ddfbd3cd835', '022BAEDc34504E669c54E3e2a680a6Dc').buildAndSave();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseCreazioneLavoro());
        Test.startTest();
        AQP_sendCaseToAQPTech.makePostRequest(c.Id);
        Test.stopTest();
    }
}