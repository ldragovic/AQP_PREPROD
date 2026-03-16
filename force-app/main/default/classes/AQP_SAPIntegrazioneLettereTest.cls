@isTest
private with sharing class AQP_SAPIntegrazioneLettereTest {
    @TestSetup
    static void makeData(){
        AQP_Integrazioni__c integrazioneTest = new AQP_Integrazioni__c(
                Name = 'AQP_SAP_Fatture',
                AQP_Path__c = 'https://example.com/api',
                AQP_Method__c = 'POST',
                AQP_Client_Id__c = 'your_client_id',
                AQP_Client_Secret__c = 'your_client_secret'
        );
        AQP_Integrazioni__c integrazioneTest2 = new AQP_Integrazioni__c(
                Name = 'AQP_SAP_Letture',
                AQP_Path__c = 'https://example.com/api',
                AQP_Method__c = 'POST',
                AQP_Client_Id__c = 'your_client_id',
                AQP_Client_Secret__c = 'your_client_secret'
        );
        AQP_Integrazioni__c integrazioneTest3 = new AQP_Integrazioni__c(
                Name = 'AQP_SAP_Preventivo',
                AQP_Path__c = 'https://example.com/api',
                AQP_Method__c = 'POST',
                AQP_Client_Id__c = 'your_client_id',
                AQP_Client_Secret__c = 'your_client_secret'
        );
        AQP_Integrazioni__c integrazioneTest4 = new AQP_Integrazioni__c(
                Name = 'AQP_SAP_EC',
                AQP_Path__c = 'https://example.com/api',
                AQP_Method__c = 'POST',
                AQP_Client_Id__c = 'your_client_id',
                AQP_Client_Secret__c = 'your_client_secret'
        );
        AQP_Integrazioni__c integrazioneTest5 = new AQP_Integrazioni__c(
                Name = 'AQP_SAP_Addebito',
                AQP_Path__c = 'https://example.com/api',
                AQP_Method__c = 'POST',
                AQP_Client_Id__c = 'your_client_id',
                AQP_Client_Secret__c = 'your_client_secret'
        );     
        insert (new List<AQP_Integrazioni__c>{ integrazioneTest, integrazioneTest2, integrazioneTest3, integrazioneTest4, integrazioneTest5 });
    }

    @isTest
    static void getAddebitoStartOK(){
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Letturazione')
            .withSommarioRichiesta('Lettura')
            .withSottoclasse('Servizi Rilevazione')
            .withTipoRichiesta('Letturazione')
            .withVerbale('Verbale Installazione Lettura Contatore')
            .withName('Letturazione - Servizi Rilevazione - Lettura')
            .buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
            .withMacroCategoria('Letturazione')
            .withCategoria('Servizi Rilevazione')
            .withSottoCategoria('Lettura')
            .withAbitato()
            .build();
        vlocity_cmt__Premises__c premises = new vlocity_cmt__Premises__c();
        insert premises;
        vlocity_cmt__ServicePoint__c serv = new vlocity_cmt__ServicePoint__c();
        serv.vlocity_cmt__PremisesId__c = premises.Id;
        insert serv;
        caseLetturazione.AQP_Service_Point__c = serv.Id;
        insert caseLetturazione;
        vlocity_cmt__InventoryItem__c invItem = new vlocity_cmt__InventoryItem__c();
        invItem.RecordTypeId = AQP_Constants.CONTATORE_RT;
        invItem.vlocity_cmt__Status__c = AQP_Constants.CONTATORE_STATO_ATTIVO;
        invItem.vlocity_cmt__ServicePointId__c = serv.Id;
        invItem.vlocity_cmt__SerialNumber__c = '1234567890';
        insert invItem;
        AQP_Materiale_SAP__c materiale = new AQP_Materiale_SAP__c();
        materiale.Name = 'materiale';
        materiale.AQP_ATO__c = 'ato';
        materiale.AQP_Descrizione__c = 'materiale test';
        materiale.AQP_VTWEG__c = '09';
        materiale.AQP_Tipo__c = invItem.vlocity_cmt__SerialNumber__c.mid(2, 1);
        materiale.AQP_Materiale_SAP__c = 'MaterialeSAP';
        insert materiale;
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseSchedaClientiAddebitoOK());
        AQP_SAPIntegrazioneLettere.getAddebitoStart(caseLetturazione.Id);
        Test.stopTest();
    }

    @isTest
    static void getAddebitoStartKO(){
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Letturazione')
            .withSommarioRichiesta('Lettura')
            .withSottoclasse('Servizi Rilevazione')
            .withTipoRichiesta('Letturazione')
            .withVerbale('Verbale Installazione Lettura Contatore')
            .withName('Letturazione - Servizi Rilevazione - Lettura')
            .buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
            .withMacroCategoria('Letturazione')
            .withCategoria('Servizi Rilevazione')
            .withSottoCategoria('Lettura')
            .withAbitato()
            .build();
        vlocity_cmt__Premises__c premises = new vlocity_cmt__Premises__c();
        insert premises;
        vlocity_cmt__ServicePoint__c serv = new vlocity_cmt__ServicePoint__c();
        serv.vlocity_cmt__PremisesId__c = premises.Id;
        insert serv;
        caseLetturazione.AQP_Service_Point__c = serv.Id;
        insert caseLetturazione;
        vlocity_cmt__InventoryItem__c invItem = new vlocity_cmt__InventoryItem__c();
        invItem.RecordTypeId = AQP_Constants.CONTATORE_RT;
        invItem.vlocity_cmt__Status__c = AQP_Constants.CONTATORE_STATO_ATTIVO;
        invItem.vlocity_cmt__ServicePointId__c = serv.Id;
        invItem.vlocity_cmt__SerialNumber__c = '1234567890';
        insert invItem;
        AQP_Materiale_SAP__c materiale = new AQP_Materiale_SAP__c();
        materiale.Name = 'materiale';
        materiale.AQP_ATO__c = 'ato';
        materiale.AQP_Descrizione__c = 'materiale test';
        materiale.AQP_VTWEG__c = '09';
        materiale.AQP_Tipo__c = invItem.vlocity_cmt__SerialNumber__c.mid(2, 1);
        materiale.AQP_Materiale_SAP__c = 'MaterialeSAP';
        insert materiale;
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseSchedaClientiAddebitoKO());
        AQP_SAPIntegrazioneLettere.getAddebitoStart(caseLetturazione.Id);
        Test.stopTest();
    }

    @isTest
    static void getAddebitoStartNoEsitoMessage(){
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Letturazione')
            .withSommarioRichiesta('Lettura')
            .withSottoclasse('Servizi Rilevazione')
            .withTipoRichiesta('Letturazione')
            .withVerbale('Verbale Installazione Lettura Contatore')
            .withName('Letturazione - Servizi Rilevazione - Lettura')
            .buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
            .withMacroCategoria('Letturazione')
            .withCategoria('Servizi Rilevazione')
            .withSottoCategoria('Lettura')
            .withAbitato()
            .build();
        vlocity_cmt__Premises__c premises = new vlocity_cmt__Premises__c();
        insert premises;
        vlocity_cmt__ServicePoint__c serv = new vlocity_cmt__ServicePoint__c();
        serv.vlocity_cmt__PremisesId__c = premises.Id;
        insert serv;
        caseLetturazione.AQP_Service_Point__c = serv.Id;
        insert caseLetturazione;
        vlocity_cmt__InventoryItem__c invItem = new vlocity_cmt__InventoryItem__c();
        invItem.RecordTypeId = AQP_Constants.CONTATORE_RT;
        invItem.vlocity_cmt__Status__c = AQP_Constants.CONTATORE_STATO_ATTIVO;
        invItem.vlocity_cmt__ServicePointId__c = serv.Id;
        invItem.vlocity_cmt__SerialNumber__c = '1234567890';
        insert invItem;
        AQP_Materiale_SAP__c materiale = new AQP_Materiale_SAP__c();
        materiale.Name = 'materiale';
        materiale.AQP_ATO__c = 'ato';
        materiale.AQP_Descrizione__c = 'materiale test';
        materiale.AQP_VTWEG__c = '09';
        materiale.AQP_Tipo__c = invItem.vlocity_cmt__SerialNumber__c.mid(2, 1);
        materiale.AQP_Materiale_SAP__c = 'MaterialeSAP';
        insert materiale;
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseSchedaClientiAddebitoNoEsitoMessage());
        AQP_SAPIntegrazioneLettere.getAddebitoStart(caseLetturazione.Id);
        Test.stopTest();
    }

    @isTest
    static void getAddebitoStartWrongStatusCode(){
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Letturazione')
            .withSommarioRichiesta('Lettura')
            .withSottoclasse('Servizi Rilevazione')
            .withTipoRichiesta('Letturazione')
            .withVerbale('Verbale Installazione Lettura Contatore')
            .withName('Letturazione - Servizi Rilevazione - Lettura')
            .buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
            .withMacroCategoria('Letturazione')
            .withCategoria('Servizi Rilevazione')
            .withSottoCategoria('Lettura')
            .withAbitato()
            .build();
        vlocity_cmt__Premises__c premises = new vlocity_cmt__Premises__c();
        insert premises;
        vlocity_cmt__ServicePoint__c serv = new vlocity_cmt__ServicePoint__c();
        serv.vlocity_cmt__PremisesId__c = premises.Id;
        insert serv;
        caseLetturazione.AQP_Service_Point__c = serv.Id;
        insert caseLetturazione;
        vlocity_cmt__InventoryItem__c invItem = new vlocity_cmt__InventoryItem__c();
        invItem.RecordTypeId = AQP_Constants.CONTATORE_RT;
        invItem.vlocity_cmt__Status__c = AQP_Constants.CONTATORE_STATO_ATTIVO;
        invItem.vlocity_cmt__ServicePointId__c = serv.Id;
        invItem.vlocity_cmt__SerialNumber__c = '1234567890';
        insert invItem;
        AQP_Materiale_SAP__c materiale = new AQP_Materiale_SAP__c();
        materiale.Name = 'materiale';
        materiale.AQP_ATO__c = 'ato';
        materiale.AQP_Descrizione__c = 'materiale test';
        materiale.AQP_VTWEG__c = '09';
        materiale.AQP_Tipo__c = invItem.vlocity_cmt__SerialNumber__c.mid(2, 1);
        materiale.AQP_Materiale_SAP__c = 'MaterialeSAP';
        insert materiale;
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseSchedaClientiAddebitoWrongStatusCode());
        AQP_SAPIntegrazioneLettere.getAddebitoStart(caseLetturazione.Id);
        Test.stopTest();
    }

    @isTest
    static void getNumeratoriStartOK(){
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
        Contract contr = new AQP_TestDataFactory.ContractBuilder(acc.Id).buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
            .withBillingAccount(acc.Id)
            .withMacroCategoria('Letturazione')
            .withCategoria('Servizi Rilevazione')
            .withSottoCategoria('Lettura')
            .withContract(contr.Id)
            .buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseSchedaClientiAddebitoOK());
        AQP_SAPIntegrazioneLettere.getNumeratoriStart(caseLetturazione.Id, null, Date.today());
        Test.stopTest();
    }

    @isTest
    static void getNumeratoriStartKO(){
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
        Contract contr = new AQP_TestDataFactory.ContractBuilder(acc.Id).buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
            .withBillingAccount(acc.Id)
            .withMacroCategoria('Letturazione')
            .withCategoria('Servizi Rilevazione')
            .withSottoCategoria('Lettura')
            .withContract(contr.Id)
            .buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseSchedaClientiAddebitoKO());
        AQP_SAPIntegrazioneLettere.getNumeratoriStart(caseLetturazione.Id, null, Date.today());
        Test.stopTest();
    }

    @isTest
    static void getNumeratoriStartNoEsitoMessage(){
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
        Contract contr = new AQP_TestDataFactory.ContractBuilder(acc.Id).buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
            .withBillingAccount(acc.Id)
            .withMacroCategoria('Letturazione')
            .withCategoria('Servizi Rilevazione')
            .withSottoCategoria('Lettura')
            .withContract(contr.Id)
            .buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseSchedaClientiAddebitoNoEsitoMessage());
        AQP_SAPIntegrazioneLettere.getNumeratoriStart(caseLetturazione.Id, null, Date.today());
        Test.stopTest();
    }

    @isTest
    static void getNumeratoriStartWrongStatusCode(){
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
        Contract contr = new AQP_TestDataFactory.ContractBuilder(acc.Id).buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
            .withBillingAccount(acc.Id)
            .withMacroCategoria('Letturazione')
            .withCategoria('Servizi Rilevazione')
            .withSottoCategoria('Lettura')
            .withContract(contr.Id)
            .buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseSchedaClientiAddebitoWrongStatusCode());
        AQP_SAPIntegrazioneLettere.getNumeratoriStart(caseLetturazione.Id, null, Date.today());
        Test.stopTest();
    }

    @isTest
    static void getLettureStarttOK(){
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
        Contract contr = new AQP_TestDataFactory.ContractBuilder(acc.Id).buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
            .withBillingAccount(acc.Id)
            .withMacroCategoria('Letturazione')
            .withCategoria('Servizi Rilevazione')
            .withSottoCategoria('Lettura')
            .withContract(contr.Id)
            .buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseSchedaClientiAddebitoOK());
        AQP_SAPIntegrazioneLettere.getLettureStart(caseLetturazione.Id, null, Date.today());
        Test.stopTest();
    }

    @isTest
    static void getLettureStartKO(){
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
        Contract contr = new AQP_TestDataFactory.ContractBuilder(acc.Id).buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
            .withBillingAccount(acc.Id)
            .withMacroCategoria('Letturazione')
            .withCategoria('Servizi Rilevazione')
            .withSottoCategoria('Lettura')
            .withContract(contr.Id)
            .buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseSchedaClientiAddebitoKO());
        AQP_SAPIntegrazioneLettere.getLettureStart(caseLetturazione.Id, null, Date.today());
        Test.stopTest();
    }

    @isTest
    static void getLettureStartNoEsitoMessage(){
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
        Contract contr = new AQP_TestDataFactory.ContractBuilder(acc.Id).buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
            .withBillingAccount(acc.Id)
            .withMacroCategoria('Letturazione')
            .withCategoria('Servizi Rilevazione')
            .withSottoCategoria('Lettura')
            .withContract(contr.Id)
            .buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseSchedaClientiAddebitoNoEsitoMessage());
        AQP_SAPIntegrazioneLettere.getLettureStart(caseLetturazione.Id, null, Date.today());
        Test.stopTest();
    }

    @isTest
    static void getLettureStartWrongStatusCode(){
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
        Contract contr = new AQP_TestDataFactory.ContractBuilder(acc.Id).buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
            .withBillingAccount(acc.Id)
            .withMacroCategoria('Letturazione')
            .withCategoria('Servizi Rilevazione')
            .withSottoCategoria('Lettura')
            .withContract(contr.Id)
            .buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseSchedaClientiAddebitoWrongStatusCode());
        AQP_SAPIntegrazioneLettere.getLettureStart(caseLetturazione.Id, null, Date.today());
        Test.stopTest();
    }

    @isTest
    static void getAddebitoStartException(){
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Letturazione')
            .withSommarioRichiesta('Lettura')
            .withSottoclasse('Servizi Rilevazione')
            .withTipoRichiesta('Letturazione')
            .withVerbale('Verbale Installazione Lettura Contatore')
            .withName('Letturazione - Servizi Rilevazione - Lettura')
            .buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
            .withMacroCategoria('Letturazione')
            .withCategoria('Servizi Rilevazione')
            .withSottoCategoria('Lettura')
            .withAbitato()
            .build();
        vlocity_cmt__Premises__c premises = new vlocity_cmt__Premises__c();
        insert premises;
        vlocity_cmt__ServicePoint__c serv = new vlocity_cmt__ServicePoint__c();
        serv.vlocity_cmt__PremisesId__c = premises.Id;
        insert serv;
        caseLetturazione.AQP_Service_Point__c = serv.Id;
        insert caseLetturazione;
        vlocity_cmt__InventoryItem__c invItem = new vlocity_cmt__InventoryItem__c();
        invItem.RecordTypeId = AQP_Constants.CONTATORE_RT;
        invItem.vlocity_cmt__Status__c = AQP_Constants.CONTATORE_STATO_ATTIVO;
        invItem.vlocity_cmt__ServicePointId__c = serv.Id;
        invItem.vlocity_cmt__SerialNumber__c = '1234567890';
        insert invItem;
        AQP_Materiale_SAP__c materiale = new AQP_Materiale_SAP__c();
        materiale.Name = 'materiale';
        materiale.AQP_ATO__c = 'ato';
        materiale.AQP_Descrizione__c = 'materiale test';
        materiale.AQP_VTWEG__c = '09';
        materiale.AQP_Tipo__c = invItem.vlocity_cmt__SerialNumber__c.mid(2, 1);
        materiale.AQP_Materiale_SAP__c = 'MaterialeSAP';
        insert materiale;
        Test.startTest();
        //Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseSchedaClientiAddebitoWrongStatusCode());
        try { AQP_SAPIntegrazioneLettere.getAddebitoStart(caseLetturazione.Id); } catch(Exception ex) { }
        Test.stopTest();
    }
}