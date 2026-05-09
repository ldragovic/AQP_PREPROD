@isTest
private with sharing class AQP_SchedaClienteWrapperControllerTest {
    @TestSetup
    static void makeData() {
        AQP_Integrazioni__c config1 = new AQP_Integrazioni__c();
        config1.AQP_Path__c = 'test';
        config1.Name = 'AQP_SAP_Fatture';
        config1.AQP_Timeout__c = '2000';
        config1.AQP_Client_Id__c = 'CDC';
        config1.AQP_Client_Secret__c = 'CDC';
        config1.AQP_Method__c = 'POST';
        AQP_Integrazioni__c config2 = new AQP_Integrazioni__c();
        config2.AQP_Path__c = 'test';
        config2.Name = 'AQP_SAP_Letture';
        config2.AQP_Timeout__c = '2000';
        config2.AQP_Client_Id__c = 'CDC';
        config2.AQP_Client_Secret__c = 'CDC';
        config2.AQP_Method__c = 'POST';
        AQP_Integrazioni__c config3 = new AQP_Integrazioni__c();
        config3.AQP_Path__c = 'test';
        config3.Name = 'AQP_SAP_Preventivo';
        config3.AQP_Timeout__c = '2000';
        config3.AQP_Client_Id__c = 'CDC';
        config3.AQP_Client_Secret__c = 'CDC';
        config3.AQP_Method__c = 'POST';
        AQP_Integrazioni__c config4 = new AQP_Integrazioni__c();
        config4.AQP_Path__c = 'test';
        config4.Name = 'AQP_SAP_EC';
        config4.AQP_Timeout__c = '2000';
        config4.AQP_Client_Id__c = 'CDC';
        config4.AQP_Client_Secret__c = 'CDC';
        config4.AQP_Method__c = 'POST';
        AQP_Integrazioni__c config5 = new AQP_Integrazioni__c();
        config5.AQP_Path__c = 'test';
        config5.Name = 'AQP_SAP_Addebito';
        config5.AQP_Timeout__c = '2000';
        config5.AQP_Client_Id__c = 'CDC';
        config5.AQP_Client_Secret__c = 'CDC';
        config5.AQP_Method__c = 'POST';
        insert (new List<AQP_Integrazioni__c>{ config1, config2, config3, config4, config5 });
    }

    @isTest
    static void getMashupDataTest_asyncGetDataFattureKO() {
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
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withBillingAccount(acc.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withContract(contr.Id).buildAndSave();
        Test.startTest();
        //Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseSchedaClienti());
        Continuation continuationTest = (Continuation) AQP_SchedaClienteWrapperController.getMashupData(AQP_Constants.FATTURE, caseLetturazione.Id, '', acc.Id, contr.Id, '123', '2023', null, null, null, false);
        HttpRequest req = new HTTPRequest();
        req.setEndpoint('Fatture');
        AQP_SchedaClienteWrapperController.continuationLabel = 'asyncGetDataFatture';
        Test.setContinuationResponse(AQP_SchedaClienteWrapperController.continuationLabel, new MockHttpResponseGenerator.MockResponseSchedaClienti().respond(req));
        //Test.invokeContinuationMethod(new AQP_SchedaClienteWrapperController(), continuationTest);
        AQP_SchedaClienteWrapperController.argsWrapper args = new AQP_SchedaClienteWrapperController.argsWrapper();
        args.nomeScheda = 'Fatture di Rettifica Case';
        args.contesto = 'Fatture Reclamo';
        args.annoFattura = '2023';
        AQP_SchedaClienteWrapperController.asyncGetDataFatture(new List<String>{ AQP_SchedaClienteWrapperController.continuationLabel }, args);
        Test.stopTest();
    }
    @isTest
    static void getMashupDataTest_asyncGetDataFatture() {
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
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withBillingAccount(acc.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withContract(contr.Id).buildAndSave();
        Test.startTest();
        //Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseSchedaClienti());
        Continuation continuationTest = (Continuation) AQP_SchedaClienteWrapperController.getMashupData(AQP_Constants.FATTURE, caseLetturazione.Id, '', acc.Id, contr.Id, '123', '2023', null, null, null, false);
        HttpRequest req = new HTTPRequest();
        req.setEndpoint('Fatture');
        AQP_SchedaClienteWrapperController.continuationLabel = 'asyncGetDataFatture';
        Test.setContinuationResponse(AQP_SchedaClienteWrapperController.continuationLabel, new MockHttpResponseGenerator.MockResponseSchedaClienti().respond(req));
        //Test.invokeContinuationMethod(new AQP_SchedaClienteWrapperController(), continuationTest);
        AQP_SchedaClienteWrapperController.argsWrapper args = new AQP_SchedaClienteWrapperController.argsWrapper();
        args.nomeScheda = 'Fatture di Rettifica Case';
        args.contesto = 'Fatture Reclamo';
        args.annoFattura = '2023';
        args.req = '?I_CONTRACTACCOUNT=1234567890';
        AQP_SchedaClienteWrapperController.asyncGetDataFatture(new List<String>{ AQP_SchedaClienteWrapperController.continuationLabel }, args);
        Test.stopTest();
    }

    @isTest
    static void getMashupDataTest_asyncGetDataNumeratori() {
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
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withBillingAccount(acc.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withContract(contr.Id).buildAndSave();
        Test.startTest();
        //Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseSchedaClienti());
        Continuation continuationTest = (Continuation) AQP_SchedaClienteWrapperController.getMashupData(AQP_Constants.NUMERATORI, caseLetturazione.Id, '', acc.Id, contr.Id, '123', '2023', null, null, null, false);
        HttpRequest req = new HTTPRequest();
        req.setEndpoint('Numeratori');
        AQP_SchedaClienteWrapperController.continuationLabel = 'asyncGetDataNumeratori';
        Test.setContinuationResponse(AQP_SchedaClienteWrapperController.continuationLabel, new MockHttpResponseGenerator.MockResponseSchedaClienti().respond(req));
        //Test.invokeContinuationMethod(new AQP_SchedaClienteWrapperController(), continuationTest);
        AQP_SchedaClienteWrapperController.argsWrapper args = new AQP_SchedaClienteWrapperController.argsWrapper();
        args.nomeScheda = AQP_Constants.NUMERATORI;
        args.contesto = '';
        AQP_SchedaClienteWrapperController.asyncGetDataNumeratori(new List<String>{ AQP_SchedaClienteWrapperController.continuationLabel }, args);
        Test.stopTest();
    }


    @isTest
    static void getMashupDataTest_asyncGetDataRimborsi() {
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
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withBillingAccount(acc.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withContract(contr.Id).buildAndSave();
        Test.startTest();
        //Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseSchedaClienti());
        Continuation continuationTest = (Continuation) AQP_SchedaClienteWrapperController.getMashupData(AQP_Constants.RIMBORSI, caseLetturazione.Id, '', acc.Id, contr.Id, '123', '2023', null, null, null, false);
        HttpRequest req = new HTTPRequest();
        req.setEndpoint('Rimborsi');
        AQP_SchedaClienteWrapperController.continuationLabel = 'asyncGetDataRimborsi';
        Test.setContinuationResponse(AQP_SchedaClienteWrapperController.continuationLabel, new MockHttpResponseGenerator.MockResponseSchedaClienti().respond(req));
        //Test.invokeContinuationMethod(new AQP_SchedaClienteWrapperController(), continuationTest);
        AQP_SchedaClienteWrapperController.argsWrapper args = new AQP_SchedaClienteWrapperController.argsWrapper();
        args.nomeScheda = AQP_Constants.RIMBORSI;
        args.contesto = '';
        AQP_SchedaClienteWrapperController.asyncGetDataRimborsi(new List<String>{ AQP_SchedaClienteWrapperController.continuationLabel }, args);
        Test.stopTest();
    }
    @isTest
    static void getMashupDataTest_asyncGetDataRimborsiCatch() {
        Test.startTest();
        AQP_SchedaClienteWrapperController.asyncGetDataRimborsi(null,null);
        Test.stopTest();
    }

    @isTest
    static void getMashupDataTest_asyncGetDataContatori() {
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
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withBillingAccount(acc.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withContract(contr.Id).buildAndSave();
        Test.startTest();
        //Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseSchedaClienti());
        Continuation continuationTest = (Continuation) AQP_SchedaClienteWrapperController.getMashupData(AQP_Constants.CONTATORI, caseLetturazione.Id, '', acc.Id, contr.Id, '123', '2023', null, null, null, false);
        HttpRequest req = new HTTPRequest();
        req.setEndpoint('Letture');
        AQP_SchedaClienteWrapperController.continuationLabel = 'asyncGetDataContatori';
        Test.setContinuationResponse(AQP_SchedaClienteWrapperController.continuationLabel, new MockHttpResponseGenerator.MockResponseSchedaClienti().respond(req));
        //Test.invokeContinuationMethod(new AQP_SchedaClienteWrapperController(), continuationTest);
        AQP_SchedaClienteWrapperController.argsWrapper args = new AQP_SchedaClienteWrapperController.argsWrapper();
        args.nomeScheda = AQP_Constants.CONTATORI;
        args.contesto = '';
        args.dataPartenzaLetture = null;
        AQP_SchedaClienteWrapperController.asyncGetDataContatori(new List<String>{ AQP_SchedaClienteWrapperController.continuationLabel }, args);
        Test.stopTest();
    }

    @isTest
    static void getMashupDataTest_asyncGetDataDomiciliazionePagamenti() {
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
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withBillingAccount(acc.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withContract(contr.Id).buildAndSave();
        Test.startTest();
        //Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseSchedaClienti());
        Continuation continuationTest = (Continuation) AQP_SchedaClienteWrapperController.getMashupData(AQP_Constants.DOMPAG, caseLetturazione.Id, '', acc.Id, contr.Id, '123', '2023', null, null, null, false);
        HttpRequest req = new HTTPRequest();
        req.setEndpoint('Domiciliazione');
        AQP_SchedaClienteWrapperController.continuationLabel = 'asyncGetDataDomiciliazionePagamenti';
        Test.setContinuationResponse(AQP_SchedaClienteWrapperController.continuationLabel, new MockHttpResponseGenerator.MockResponseSchedaClienti().respond(req));
        //Test.invokeContinuationMethod(new AQP_SchedaClienteWrapperController(), continuationTest);
        AQP_SchedaClienteWrapperController.argsWrapper args = new AQP_SchedaClienteWrapperController.argsWrapper();
        args.nomeScheda = AQP_Constants.DOMPAG;
        args.contesto = '';
        AQP_SchedaClienteWrapperController.asyncGetDataDomiciliazionePagamenti(new List<String>{ AQP_SchedaClienteWrapperController.continuationLabel }, args);
        Test.stopTest();
    }

    @isTest
    static void getMashupDataTest_asyncGetDataPreventivi() {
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
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withBillingAccount(acc.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withContract(contr.Id).buildAndSave();
        Test.startTest();
        //Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseSchedaClienti());
        Continuation continuationTest = (Continuation) AQP_SchedaClienteWrapperController.getMashupData(AQP_Constants.PREVENTIVI, caseLetturazione.Id, '', acc.Id, contr.Id, '123', '2023', null, null, null, false);
        HttpRequest req = new HTTPRequest();
        req.setEndpoint('Fatture');
        AQP_SchedaClienteWrapperController.continuationLabel = 'asyncGetDataPreventivi';
        Test.setContinuationResponse(AQP_SchedaClienteWrapperController.continuationLabel, new MockHttpResponseGenerator.MockResponseSchedaClienti().respond(req));
        //Test.invokeContinuationMethod(new AQP_SchedaClienteWrapperController(), continuationTest);
        AQP_SchedaClienteWrapperController.argsWrapper args = new AQP_SchedaClienteWrapperController.argsWrapper();
        args.nomeScheda = AQP_Constants.PREVENTIVI;
        args.contesto = '';
        AQP_SchedaClienteWrapperController.asyncGetDataPreventivi(new List<String>{ AQP_SchedaClienteWrapperController.continuationLabel }, args);
        Test.stopTest();
    }

    @isTest
    static void getMashupDataTest_asyncGetDataEstrattoConto() {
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
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withBillingAccount(acc.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withContract(contr.Id).buildAndSave();
        Test.startTest();
        //Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseSchedaClienti());
        Continuation continuationTest = (Continuation) AQP_SchedaClienteWrapperController.getMashupData(AQP_Constants.ESTRATTOCONTO, caseLetturazione.Id, '', acc.Id, contr.Id, '123', '2023', null, null, null, false);
        HttpRequest req = new HTTPRequest();
        req.setEndpoint('Z_BAPI_ESTRATTO_CONTO');
        AQP_SchedaClienteWrapperController.continuationLabel = 'asyncGetDataEstrattoConto';
        Test.setContinuationResponse(AQP_SchedaClienteWrapperController.continuationLabel, new MockHttpResponseGenerator.MockResponseSchedaClienti().respond(req));
        //Test.invokeContinuationMethod(new AQP_SchedaClienteWrapperController(), continuationTest);
        AQP_SchedaClienteWrapperController.argsWrapper args = new AQP_SchedaClienteWrapperController.argsWrapper();
        args.nomeScheda = AQP_Constants.ESTRATTOCONTO;
        args.contesto = '';
        AQP_SchedaClienteWrapperController.asyncGetDataEstrattoConto(new List<String>{ AQP_SchedaClienteWrapperController.continuationLabel }, args);
        Test.stopTest();
    }

    @isTest
    static void asyncDefaultContinuationMethodTest() {
        Test.startTest();
        AQP_SchedaClienteWrapperController.getMashupData(null, null, null, null, null, null, null, null, null, null, false);
        HttpRequest req = new HTTPRequest();
        req.setEndpoint('Fatture');
        AQP_SchedaClienteWrapperController.continuationLabel = 'asyncDefaultContinuationMethod';
        Test.setContinuationResponse(AQP_SchedaClienteWrapperController.continuationLabel, new MockHttpResponseGenerator.MockResponseSchedaClienti().respond(req));
        AQP_SchedaClienteWrapperController.argsWrapper args = new AQP_SchedaClienteWrapperController.argsWrapper();
        args.nomeScheda = AQP_Constants.ESTRATTOCONTO;
        args.contesto = '';
        AQP_SchedaClienteWrapperController.asyncDefaultContinuationMethod();
        Test.stopTest();
    }

    @isTest
    static void scaricaFatturaTest_caricaFattura() {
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
            .withProcesso('Letturazione')
            .withFase('1')
            .withOperazione('1')
            .buildAndSave();
        Validazione__c val = new Validazione__c();
        val.AQP_Processo__c = 'Letturazione';
        val.Validazione__c = 'maxNumFattureRelatedToCase';
        val.Fase__c = '1';
        val.Operazione__c = '1';
        val.Parametri__c = '10';
        insert val;
        Test.startTest();
        //Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseSchedaClienti());
        Continuation continuationTest = (Continuation) AQP_SchedaClienteWrapperController.scaricaFattura(caseLetturazione.Id, '123', '', contr.Id, System.Label.dropdownCodeScaricaFattura);
        HttpRequest req = new HTTPRequest();
        req.setEndpoint('Fatture');
        AQP_SchedaClienteWrapperController.continuationLabel = 'caricaFattura';
        //Test.setContinuationResponse(AQP_SchedaClienteWrapperController.continuationLabel, new MockHttpResponseGenerator.MockResponseSchedaClienti().respond(req));
        //Test.invokeContinuationMethod(new AQP_SchedaClienteWrapperController(), continuationTest);
        AQP_SchedaClienteWrapperController.argsWrapper args = new AQP_SchedaClienteWrapperController.argsWrapper();
        args.nomeScheda = AQP_Constants.FATTURE;
        args.contesto = '';
        args.recordId = caseLetturazione.Id;
        args.annoFattura = '2023';
        Map<String, Object> mapreturn = new Map<String, Object>{ 'TYPE' => '' };
        Map<String, Object> mapfatture = new Map<String, Object>{
            'GJAHR' => 0,
            'EXBEL' => '',
            'ERDAT' => '2023-10-13',
            'FAEDN' => '2023-10-13',
            'TOTAL_AMNT' => '11.0',
            'REC_INDIRIZZO' => '',
            'REC_LOCALITA' => '',
            'REC_PROVINCIA' => '',
            'TIPO_BOLLETTA' => '1',
            'STOKZ' => '',
            'SALDO_FINALE' => '',
            'OPBEL' => '',
            'PORTION' => '',
            'BILLING_PERIOD' => '2023-10-13',
            'ZZIBOLL' => '1.0',
            'FATTURA_DI_SALDO' => '',
            'FATTURA_DI_ACCONTO' => '',
            'ZZIMORO' => '1.0',
            'STO_BUDAT' => '2023-10-13',
            'FATTURA_SALDO_FINALE' => '',
            'TRIMESTRE_FATTURAZIONE' => '',
            'INFO_TIPO_BOLLETTA' => '',
            'INTOPBEL' => '',
            'STO_OPBEL' => '',
            'ZZNRZAS' => '',
            'ZZRACC' => '',
            'SALDATA' => ''
        };
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody(JSON.serialize(new Map<String, Object>{ 'ES_RETURN' => mapreturn, 'ET_LINES_FATTURE' => mapfatture }));
        res.setStatusCode(200);
        //AQP_SchedaClienteWrapperController.caricaFattura(new List<String>{ JSON.serialize(new Map<String, Object>{ 'ES_RETURN' => mapreturn, 'ET_LINES_FATTURE' => mapfatture}) }, args);
        Test.setContinuationResponse(AQP_SchedaClienteWrapperController.continuationLabel, res);
        AQP_SchedaClienteWrapperController.caricaFattura(new List<String>{ AQP_SchedaClienteWrapperController.continuationLabel }, args);
        Test.stopTest();
    }

    @isTest
    static void scaricaFatturaTest_caricaFatturaDiRettifica() {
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
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withBillingAccount(acc.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withContract(contr.Id).buildAndSave();
        Test.startTest();
        //Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseSchedaClienti());
        Continuation continuationTest = (Continuation) AQP_SchedaClienteWrapperController.scaricaFattura(caseLetturazione.Id, '123', '', contr.Id, System.Label.dropdownCodeScaricaFatturaDiRettifica);
        HttpRequest req = new HTTPRequest();
        req.setEndpoint('Fatture');
        AQP_SchedaClienteWrapperController.continuationLabel = 'caricaFatturaDiRettifica';
        //Test.setContinuationResponse(AQP_SchedaClienteWrapperController.continuationLabel, new MockHttpResponseGenerator.MockResponseSchedaClienti().respond(req));
        //Test.invokeContinuationMethod(new AQP_SchedaClienteWrapperController(), continuationTest);
        AQP_SchedaClienteWrapperController.argsWrapper args = new AQP_SchedaClienteWrapperController.argsWrapper();
        args.nomeScheda = AQP_Constants.FATTURE;
        args.contesto = '';
        args.annoFattura = '2023';
        args.recordId = caseLetturazione.Id;
        Map<String, Object> mapfatture = new Map<String, Object>{ 'BUDAT' => '2023-10-12', 'FAEDN' => '2023-10-12', 'FL_RATA' => '1', 'FL_SOLL' => '1', 'OPBEL' => '1', 'XBLNR' => '1', 'BLART' => '1', 'ZBETRH' => 1.0, 'BETRH' => 1.0 };
        /*Map<String, Object> mapreturn = new Map<String, Object>{
            'E_ESITO' => '',
            'T_EC_ITEMS' => mapfatture
        };*/
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody(JSON.serialize(new Map<String, Object>{ 'E_ESITO' => '', 'T_EC_ITEMS' => mapfatture }));
        res.setStatusCode(200);
        Test.setContinuationResponse(AQP_SchedaClienteWrapperController.continuationLabel, res);
        AQP_SchedaClienteWrapperController.caricaFatturaDiRettifica(new List<String>{ AQP_SchedaClienteWrapperController.continuationLabel }, args);
        AQP_SchedaClienteWrapperController.getFatturaDiRettificaFromList(new List<Object>{ mapfatture }, '2');
        AQP_SchedaClienteWrapperController.getFatturaDiRettificaFromList(new List<Object>{ mapfatture }, '1');
        Test.stopTest();
    }
    @isTest
    static void scaricaFatturaTest_caricaFatturaDiRettificaEsitoKO() {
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
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withBillingAccount(acc.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withContract(contr.Id).buildAndSave();
        Test.startTest();
        //Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseSchedaClienti());
        Continuation continuationTest = (Continuation) AQP_SchedaClienteWrapperController.scaricaFattura(caseLetturazione.Id, '123', '', contr.Id, System.Label.dropdownCodeScaricaFatturaDiRettifica);
        HttpRequest req = new HTTPRequest();
        req.setEndpoint('Fatture');
        AQP_SchedaClienteWrapperController.continuationLabel = 'caricaFatturaDiRettifica';
        //Test.setContinuationResponse(AQP_SchedaClienteWrapperController.continuationLabel, new MockHttpResponseGenerator.MockResponseSchedaClienti().respond(req));
        //Test.invokeContinuationMethod(new AQP_SchedaClienteWrapperController(), continuationTest);
        AQP_SchedaClienteWrapperController.argsWrapper args = new AQP_SchedaClienteWrapperController.argsWrapper();
        args.nomeScheda = AQP_Constants.FATTURE;
        args.contesto = '';
        args.annoFattura = '2023';
        args.recordId = caseLetturazione.Id;
        Map<String, Object> mapfatture = new Map<String, Object>{ 'BUDAT' => '2023-10-12', 'FAEDN' => '2023-10-12', 'FL_RATA' => '1', 'FL_SOLL' => '1', 'OPBEL' => '1', 'XBLNR' => '1', 'BLART' => '1', 'ZBETRH' => 1.0, 'BETRH' => 1.0 };
        /*Map<String, Object> mapreturn = new Map<String, Object>{
            'E_ESITO' => '',
            'T_EC_ITEMS' => mapfatture
        };*/
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody(JSON.serialize(new Map<String, Object>{ 'E_ESITO' => 'KO','E_MSG' =>'Nessun dato estratto', 'T_EC_ITEMS' => mapfatture }));
        res.setStatusCode(200);
        Test.setContinuationResponse(AQP_SchedaClienteWrapperController.continuationLabel, res);
        AQP_SchedaClienteWrapperController.caricaFatturaDiRettifica(new List<String>{ AQP_SchedaClienteWrapperController.continuationLabel }, args);
        AQP_SchedaClienteWrapperController.getFatturaDiRettificaFromList(new List<Object>{ mapfatture }, '2');
        AQP_SchedaClienteWrapperController.getFatturaDiRettificaFromList(new List<Object>{ mapfatture }, '1');
        Test.stopTest();
    }

    @isTest
    static void scaricaFatturaTest_caricaFatturaDiRettifica2() {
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
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withBillingAccount(acc.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withContract(contr.Id).buildAndSave();
        Test.startTest();
        //Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseSchedaClienti());
        Continuation continuationTest = (Continuation) AQP_SchedaClienteWrapperController.scaricaFattura(caseLetturazione.Id, '123', '', contr.Id, System.Label.dropdownCodeScaricaFatturaDiRettifica);
        HttpRequest req = new HTTPRequest();
        req.setEndpoint('Fatture');
        AQP_SchedaClienteWrapperController.continuationLabel = 'caricaFatturaDiRettifica';
        //Test.setContinuationResponse(AQP_SchedaClienteWrapperController.continuationLabel, new MockHttpResponseGenerator.MockResponseSchedaClienti().respond(req));
        //Test.invokeContinuationMethod(new AQP_SchedaClienteWrapperController(), continuationTest);
        AQP_SchedaClienteWrapperController.argsWrapper args = new AQP_SchedaClienteWrapperController.argsWrapper();
        args.nomeScheda = AQP_Constants.FATTURE;
        args.contesto = '';
        args.annoFattura = '2023';
        args.recordId = caseLetturazione.Id;
        Map<String, Object> mapfatture = new Map<String, Object>{ 'BUDAT' => '2023-10-12', 'FAEDN' => '2023-10-12', 'FL_RATA' => '1', 'FL_SOLL' => '1', 'OPBEL' => '1', 'XBLNR' => '1', 'BLART' => '1', 'ZBETRH' => 1.0, 'BETRH' => 1.0 };
        /*Map<String, Object> mapreturn = new Map<String, Object>{
            'E_ESITO' => '',
            'T_EC_ITEMS' => mapfatture
        };*/
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        Map<String, Object> bodyMap = new Map<String, Object>{
                'ES_RETURN' => new Map<String, Object>{
                        'TYPE' => 'E'
                },
                'ET_LINES_FATTURE' => null,
                'E_ESITO' => '',
                'T_EC_ITEMS' => mapfatture
        };
        res.setBody(JSON.serialize(bodyMap));
        res.setStatusCode(200);
        Test.setContinuationResponse(AQP_SchedaClienteWrapperController.continuationLabel, res);
        AQP_SchedaClienteWrapperController.caricaFatturaDiRettifica2_0(new List<String>{ AQP_SchedaClienteWrapperController.continuationLabel }, args);
        AQP_SchedaClienteWrapperController.getFatturaDiRettificaFromList(new List<Object>{ mapfatture }, '2');
        AQP_SchedaClienteWrapperController.getFatturaDiRettificaFromList(new List<Object>{ mapfatture }, '1');
        Test.stopTest();
    }
    @isTest
    static void getObjectTypeTest() {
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
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withBillingAccount(acc.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withContract(contr.Id).buildAndSave();
        Test.startTest();
        AQP_SchedaClienteWrapperController.getObjectType(caseLetturazione.Id);
        Test.stopTest();
    }

    @isTest
    static void creaFatturaDiRettificaTest() {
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
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withBillingAccount(acc.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withContract(contr.Id).buildAndSave();
        Map<String, Object> mapOb = new Map<String, Object>{ 'BUDAT' => '2023-10-12', 'FAEDN' => '2023-10-12', 'FL_RATA' => '1', 'FL_SOLL' => '1', 'OPBEL' => '1', 'XBLNR' => '1', 'BLART' => '1', 'ZBETRH' => 1.0, 'BETRH' => 1.0 };
        Test.startTest();
        AQP_SchedaClienteWrapperController.creaFatturaDiRettifica(mapOb, caseLetturazione.Id, '', contr.Id);
        Test.stopTest();
    }

    @isTest
    static void getCAComboboxListTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Letturazione')
            .withSommarioRichiesta('Lettura')
            .withSottoclasse('Servizi Rilevazione')
            .withTipoRichiesta('Letturazione')
            .withVerbale('Verbale Installazione Lettura Contatore')
            .withName('Letturazione - Servizi Rilevazione - Lettura')
            .buildAndSave();
        Account accPar = new AQP_TestDataFactory.AccountBuilder().withName('AccPar').withContoContrattuale('123456789').buildAndSave();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('1234567890').build();
        acc.ParentId = accPar.Id;
        insert acc;
        Contract contr = new AQP_TestDataFactory.ContractBuilder(acc.Id).buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withBillingAccount(acc.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withContract(contr.Id).buildAndSave();
        Map<String, Object> mapOb = new Map<String, Object>{ 'BUDAT' => '2023-10-12', 'FAEDN' => '2023-10-12', 'FL_RATA' => '1', 'FL_SOLL' => '1', 'OPBEL' => '1', 'XBLNR' => '1', 'BLART' => '1', 'ZBETRH' => 1.0, 'BETRH' => 1.0 };
        Test.startTest();
        AQP_SchedaClienteWrapperController.getCAComboboxList(accPar.Id, '', 'Account', '');
        AQP_SchedaClienteWrapperController.getCAComboboxList(caseLetturazione.Id, '', '', 'Case');
        Test.stopTest();
    }

    @isTest
    static void getContractComboboxListTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Letturazione')
            .withSommarioRichiesta('Lettura')
            .withSottoclasse('Servizi Rilevazione')
            .withTipoRichiesta('Letturazione')
            .withVerbale('Verbale Installazione Lettura Contatore')
            .withName('Letturazione - Servizi Rilevazione - Lettura')
            .buildAndSave();
        Account accPar = new AQP_TestDataFactory.AccountBuilder().withName('AccPar').withContoContrattuale('123456789').buildAndSave();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('1234567890').build();
        acc.ParentId = accPar.Id;
        insert acc;
        Contract contr = new AQP_TestDataFactory.ContractBuilder(acc.Id).buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withBillingAccount(acc.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withContract(contr.Id).buildAndSave();
        Map<String, Object> mapOb = new Map<String, Object>{ 'BUDAT' => '2023-10-12', 'FAEDN' => '2023-10-12', 'FL_RATA' => '1', 'FL_SOLL' => '1', 'OPBEL' => '1', 'XBLNR' => '1', 'BLART' => '1', 'ZBETRH' => 1.0, 'BETRH' => 1.0 };
        Test.startTest();
        AQP_SchedaClienteWrapperController.getContractComboboxList(caseLetturazione.Id, acc.Id, '', '', 'Case');
        AQP_SchedaClienteWrapperController.getNumFattureRettificaAllegate(caseLetturazione.Id);
        AQP_Fattura_di_Rettifica__c fatt = new AQP_Fattura_di_Rettifica__c();
        fatt.Name = 'Fattura Test';
        fatt.AQP_Case__c = caseLetturazione.Id;
        insert fatt;
        AQP_SchedaClienteWrapperController.getNumFattureRettificaAllegate(caseLetturazione.Id);
        Test.stopTest();
    }

    @isTest
    static void creaFatturaTest() {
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
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withBillingAccount(acc.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withContract(contr.Id).buildAndSave();
        Map<String, Object> mapOb = new Map<String, Object>{
            'GJAHR' => 0,
            'EXBEL' => '',
            'ERDAT' => '2023-10-13',
            'FAEDN' => '2023-10-13',
            'TOTAL_AMNT' => '11.0',
            'REC_INDIRIZZO' => '',
            'REC_LOCALITA' => '',
            'REC_PROVINCIA' => '',
            'TIPO_BOLLETTA' => '1',
            'STOKZ' => '',
            'SALDO_FINALE' => '',
            'OPBEL' => '',
            'PORTION' => '',
            'BILLING_PERIOD' => '2023-10-13',
            'ZZIBOLL' => '1.0',
            'FATTURA_DI_SALDO' => '',
            'FATTURA_DI_ACCONTO' => '',
            'ZZIMORO' => '1.0',
            'STO_BUDAT' => '2023-10-13',
            'FATTURA_SALDO_FINALE' => '',
            'TRIMESTRE_FATTURAZIONE' => '',
            'INFO_TIPO_BOLLETTA' => '',
            'INTOPBEL' => '',
            'STO_OPBEL' => '',
            'ZZNRZAS' => '',
            'ZZRACC' => '',
            'SALDATA' => ''
        };
        Test.startTest();
        AQP_SchedaClienteWrapperController.creaFattura(mapOb, caseLetturazione.Id, '', contr.Id);
        Test.stopTest();
    }

    @isTest
    static void otherTest() {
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
            .withStatus(AQP_Constants.CASE_STATO_CHIUSO)
            .buildAndSave();
        AQP_SchedaClienteWrapperController.argsWrapper args = new AQP_SchedaClienteWrapperController.argsWrapper();
        args.nomeScheda = AQP_Constants.FATTURE;
        args.contesto = '';
        args.annoFattura = '2023';
        args.recordId = caseLetturazione.Id;
        Test.startTest();
        AQP_SchedaClienteWrapperController.creaFatturaDiRettifica(new Map<String, Object>(), null, '', contr.Id);
        AQP_SchedaClienteWrapperController.creaFattura(new Map<String, Object>(), null, '', contr.Id);
        AQP_SchedaClienteWrapperController.creaFatturaDiRettifica(new Map<String, Object>(), caseLetturazione.Id, '', contr.Id);
        AQP_SchedaClienteWrapperController.creaFattura(new Map<String, Object>(), caseLetturazione.Id, '', contr.Id);
        AQP_SchedaClienteWrapperController.getContractComboboxList(null, acc.Id, '', '', 'Case');
        AQP_SchedaClienteWrapperController.getCAComboboxList(null, '', '', 'Case');
        AQP_SchedaClienteWrapperController.getNumFattureRettificaAllegate(null);
        AQP_SchedaClienteWrapperController.getNumFattureAllegate(null);
        AQP_SchedaClienteWrapperController.continuationLabel = 'continuationLabel';
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody(JSON.serialize(new Map<String, Object>()));
        res.setStatusCode(400);
        Test.setContinuationResponse(AQP_SchedaClienteWrapperController.continuationLabel, res);
        AQP_SchedaClienteWrapperController.asyncGetTicketACS(new List<String>{ AQP_SchedaClienteWrapperController.continuationLabel }, args);
        Test.stopTest();
    }

    @isTest
    static void caricaFattureException() {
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
            .withStatus(AQP_Constants.CASE_STATO_CHIUSO)
            .buildAndSave();
        Validazione__c val = new Validazione__c();
        val.AQP_Processo__c = 'Letturazione';
        val.Validazione__c = 'maxNumFattureRelatedToCase';
        val.Fase__c = '1';
        val.Operazione__c = '1';
        val.Parametri__c = '10';
        insert val;
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody(JSON.serialize(new Map<String, Object>{ 'ES_RETURN' => null, 'ET_LINES_FATTURE' => null }));
        res.setStatusCode(200);
        AQP_SchedaClienteWrapperController.argsWrapper args = new AQP_SchedaClienteWrapperController.argsWrapper();
        args.nomeScheda = AQP_Constants.FATTURE;
        args.contesto = '';
        args.annoFattura = '2023';
        args.recordId = caseLetturazione.Id;
        AQP_SchedaClienteWrapperController.continuationLabel = 'caricaFattura';
        Test.startTest();
        //Exception
        Test.setContinuationResponse(AQP_SchedaClienteWrapperController.continuationLabel, res);
        AQP_SchedaClienteWrapperController.caricaFattura(new List<String>{ AQP_SchedaClienteWrapperController.continuationLabel }, args);
        Test.stopTest();
    }

    @isTest
    static void caricaFattureAnomalie() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Letturazione')
            .withSommarioRichiesta('Lettura')
            .withSottoclasse('Servizi Rilevazione')
            .withTipoRichiesta('Letturazione')
            .withVerbale('Verbale Installazione Lettura Contatore')
            .withName('Letturazione - Servizi Rilevazione - Lettura')
            .build();
        tassonomia.Processo_picklist__c = 'Reclamo - Anomalie';
        insert tassonomia;
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').buildAndSave();
        Contract contr = new AQP_TestDataFactory.ContractBuilder(acc.Id).buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
            .withBillingAccount(acc.Id)
            .withMacroCategoria('Letturazione')
            .withCategoria('Servizi Rilevazione')
            .withSottoCategoria('Lettura')
            .withProcesso('Letturazione')
            .withContract(contr.Id)
            .withStatus(AQP_Constants.CASE_STATO_CHIUSO)
            .buildAndSave();
        Validazione__c val = new Validazione__c();
        val.AQP_Processo__c = 'Letturazione';
        val.Validazione__c = 'maxNumFattureRelatedToCase';
        val.Fase__c = '1';
        val.Operazione__c = '1';
        val.Parametri__c = '10';
        insert val;
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody(JSON.serialize(new Map<String, Object>{ 'ES_RETURN' => null, 'ET_LINES_FATTURE' => null }));
        res.setStatusCode(200);
        AQP_SchedaClienteWrapperController.argsWrapper args = new AQP_SchedaClienteWrapperController.argsWrapper();
        args.nomeScheda = AQP_Constants.FATTURE;
        args.contesto = '';
        args.annoFattura = '2023';
        args.recordId = caseLetturazione.Id;
        AQP_SchedaClienteWrapperController.continuationLabel = 'caricaFattura';
        Test.startTest();
        //Exception
        Test.setContinuationResponse(AQP_SchedaClienteWrapperController.continuationLabel, res);
        AQP_SchedaClienteWrapperController.caricaFattura(new List<String>{ AQP_SchedaClienteWrapperController.continuationLabel }, args);
        Test.stopTest();
    }

    @isTest
    static void caricaFattureNoEs_Return() {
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
            .withStatus(AQP_Constants.CASE_STATO_CHIUSO)
            .buildAndSave();
        Validazione__c val = new Validazione__c();
        val.AQP_Processo__c = 'Letturazione';
        val.Validazione__c = 'maxNumFattureRelatedToCase';
        val.Fase__c = '1';
        val.Operazione__c = '1';
        val.Parametri__c = '10';
        insert val;
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody(JSON.serialize(new Map<String, Object>{ '' => null, 'ET_LINES_FATTURE' => null }));
        res.setStatusCode(200);
        AQP_SchedaClienteWrapperController.argsWrapper args = new AQP_SchedaClienteWrapperController.argsWrapper();
        args.nomeScheda = AQP_Constants.FATTURE;
        args.contesto = '';
        args.annoFattura = '2023';
        args.recordId = caseLetturazione.Id;
        AQP_SchedaClienteWrapperController.continuationLabel = 'caricaFattura';
        Test.startTest();
        //Exception
        Test.setContinuationResponse(AQP_SchedaClienteWrapperController.continuationLabel, res);
        AQP_SchedaClienteWrapperController.caricaFattura(new List<String>{ AQP_SchedaClienteWrapperController.continuationLabel }, args);
        Test.stopTest();
    }

    @isTest
    static void caricaFattureNoType() {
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
            .withStatus(AQP_Constants.CASE_STATO_CHIUSO)
            .buildAndSave();
        Validazione__c val = new Validazione__c();
        val.AQP_Processo__c = 'Letturazione';
        val.Validazione__c = 'maxNumFattureRelatedToCase';
        val.Fase__c = '1';
        val.Operazione__c = '1';
        val.Parametri__c = '10';
        insert val;
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody(JSON.serialize(new Map<String, Object>{ 'ES_RETURN' => new Map<String, Object>(), 'ET_LINES_FATTURE' => null }));
        res.setStatusCode(200);
        AQP_SchedaClienteWrapperController.argsWrapper args = new AQP_SchedaClienteWrapperController.argsWrapper();
        args.nomeScheda = AQP_Constants.FATTURE;
        args.contesto = '';
        args.annoFattura = '2023';
        args.recordId = caseLetturazione.Id;
        AQP_SchedaClienteWrapperController.continuationLabel = 'caricaFattura';
        Test.startTest();
        //Exception
        Test.setContinuationResponse(AQP_SchedaClienteWrapperController.continuationLabel, res);
        AQP_SchedaClienteWrapperController.caricaFattura(new List<String>{ AQP_SchedaClienteWrapperController.continuationLabel }, args);
        Test.stopTest();
    }

    @isTest
    static void caricaFattureWithTypeWithE() {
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
            .withStatus(AQP_Constants.CASE_STATO_CHIUSO)
            .buildAndSave();
        Validazione__c val = new Validazione__c();
        val.AQP_Processo__c = 'Letturazione';
        val.Validazione__c = 'maxNumFattureRelatedToCase';
        val.Fase__c = '1';
        val.Operazione__c = '1';
        val.Parametri__c = '10';
        insert val;
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody(JSON.serialize(new Map<String, Object>{ 'ES_RETURN' => new Map<String, Object>{ 'TYPE' => 'E' }, 'ET_LINES_FATTURE' => null }));
        res.setStatusCode(200);
        AQP_SchedaClienteWrapperController.argsWrapper args = new AQP_SchedaClienteWrapperController.argsWrapper();
        args.nomeScheda = AQP_Constants.FATTURE;
        args.contesto = '';
        args.annoFattura = '2023';
        args.recordId = caseLetturazione.Id;
        AQP_SchedaClienteWrapperController.continuationLabel = 'caricaFattura';
        Test.startTest();
        //Exception
        Test.setContinuationResponse(AQP_SchedaClienteWrapperController.continuationLabel, res);
        AQP_SchedaClienteWrapperController.caricaFattura(new List<String>{ AQP_SchedaClienteWrapperController.continuationLabel }, args);
        Test.stopTest();
    }

    @isTest
    static void caricaFattureNoET_LINES_FATTURE() {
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
            .withStatus(AQP_Constants.CASE_STATO_CHIUSO)
            .buildAndSave();
        Validazione__c val = new Validazione__c();
        val.AQP_Processo__c = 'Letturazione';
        val.Validazione__c = 'maxNumFattureRelatedToCase';
        val.Fase__c = '1';
        val.Operazione__c = '1';
        val.Parametri__c = '10';
        insert val;
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody(JSON.serialize(new Map<String, Object>{ 'ES_RETURN' => new Map<String, Object>{ 'TYPE' => 'O' }, '' => null }));
        res.setStatusCode(200);
        AQP_SchedaClienteWrapperController.argsWrapper args = new AQP_SchedaClienteWrapperController.argsWrapper();
        args.nomeScheda = AQP_Constants.FATTURE;
        args.contesto = '';
        args.annoFattura = '2023';
        args.recordId = caseLetturazione.Id;
        AQP_SchedaClienteWrapperController.continuationLabel = 'caricaFattura';
        Test.startTest();
        //Exception
        Test.setContinuationResponse(AQP_SchedaClienteWrapperController.continuationLabel, res);
        AQP_SchedaClienteWrapperController.caricaFattura(new List<String>{ AQP_SchedaClienteWrapperController.continuationLabel }, args);
        Test.stopTest();
    }

    @isTest
    static void fattureMappingTest() {
        Test.startTest();
        AQP_schedeClienteMapping.fattureMapping(new List<Map<String, Object>>(), 300, AQP_Constants.FATTURE, '', '', '');
        AQP_schedeClienteMapping.fattureMapping(null, 200, AQP_Constants.FATTURE, '', '', '');
        AQP_schedeClienteMapping.fattureMapping(new List<Map<String, Object>>{ new Map<String, Object>{ 'ES_RETURN' => new Map<String, Object>() } }, 200, AQP_Constants.FATTURE, '', '', '');
        AQP_schedeClienteMapping.fattureMapping(new List<Map<String, Object>>{ new Map<String, Object>{ 'ES_RETURN' => new Map<String, Object>{ 'TYPE' => 'E' } } }, 200, AQP_Constants.FATTURE, '', '', '');
        AQP_schedeClienteMapping.fattureMapping(new List<Map<String, Object>>{ new Map<String, Object>{ 'ES_RETURN' => new Map<String, Object>{ 'TYPE' => 'O' } } }, 200, AQP_Constants.FATTURE, '', '', '');
        AQP_schedeClienteMapping.fattureMapping(new List<Map<String, Object>>{ new Map<String, Object>{ 'ES_RETURN' => new Map<String, Object>{ 'TYPE' => 'O' }, 'ET_LINES_FATTURE' => new Map<String, Object>{ 'GJAHR' => '' } } }, 200, AQP_Constants.FATTURE, '', '', '');
        AQP_schedeClienteMapping.fattureMapping(new List<Map<String, Object>>{ new Map<String, Object>{ 'ES_RETURN' => new Map<String, Object>{ 'TYPE' => 'O' }, 'ET_LINES_FATTURE' => new Map<String, Object>{ 'GJAHR' => '' } } }, 200, AQP_Constants.FATTURE, '', null, '');
        AQP_schedeClienteMapping.fattureMapping(new List<Map<String, Object>>{ new Map<String, Object>{ 'ES_RETURN' => new Map<String, Object>{ 'TYPE' => 'O' }, 'ET_LINES_FATTURE' => new List<Object>{ new Map<String, Object>{ 'GJAHR' => '' } } } }, 200, AQP_Constants.FATTURE, '', '', '');
        AQP_schedeClienteMapping.fattureMapping(new List<Map<String, Object>>{ new Map<String, Object>{ 'ES_RETURN' => new Map<String, Object>{ 'TYPE' => 'O' }, 'ET_LINES_FATTURE' => new List<Object>{ new Map<String, Object>{ 'GJAHR' => '' } } } }, 200, AQP_Constants.FATTURE, '', null, '');
        Test.stopTest();
    }

    @isTest
    static void numeratoriMappingTest() {
        Test.startTest();
        AQP_schedeClienteMapping.numeratoriMapping(null, null, AQP_Constants.FATTURE, '', '');
        AQP_schedeClienteMapping.numeratoriMapping(new List<Map<String, Object>>(), 300, AQP_Constants.FATTURE, '', '');
        Test.stopTest();
    }

    @isTest
    static void rimborsiMappingTest() {
        Test.startTest();
        AQP_schedeClienteMapping.rimborsiMapping(null, null, AQP_Constants.FATTURE, '', '');
        AQP_schedeClienteMapping.rimborsiMapping(new List<Map<String, Object>>(), 300, AQP_Constants.FATTURE, '', '');
        Test.stopTest();
    }

    @isTest
    static void contatoriMappingTest() {
        Test.startTest();
        AQP_schedeClienteMapping.contatoriMapping(null, null, AQP_Constants.FATTURE, '', null, '');
        AQP_schedeClienteMapping.contatoriMapping(new List<Map<String, Object>>(), 300, AQP_Constants.FATTURE, '', null, '');
        AQP_schedeClienteMapping.contatoriMapping(new List<Map<String, Object>>{ new Map<String, Object>() }, 200, AQP_Constants.FATTURE, '', null, '');
        AQP_schedeClienteMapping.contatoriMapping(new List<Map<String, Object>>{ new Map<String, Object>() }, 200, AQP_Constants.FATTURE, '', Date.today(), '');
        AQP_schedeClienteMapping.contatoriMapping(new List<Map<String, Object>>{ new Map<String, Object>{ 'ESITO' => 'OK', 'adat' => String.valueOf(Date.today().addDays(1)) } }, 200, AQP_Constants.FATTURE, '', Date.today(), '');
        AQP_schedeClienteMapping.contatoriMapping(new List<Map<String, Object>>{ new Map<String, Object>{ 'ESITO' => 'OK', 'adat' => String.valueOf(Date.today().addDays(1)) } }, 200, AQP_Constants.FATTURE, '', null, '');
        Test.stopTest();
    }

    @isTest
    static void domiciliazionePagamentiMappingTest() {
        Test.startTest();
        AQP_schedeClienteMapping.domiciliazionePagamentiMapping(null, null, null, null, null);
        AQP_schedeClienteMapping.domiciliazionePagamentiMapping(new List<Map<String, Object>>(), 300, AQP_Constants.FATTURE, '', '');
        AQP_schedeClienteMapping.domiciliazionePagamentiMapping(new List<Map<String, Object>>{ new Map<String, Object>{ 'ESITO' => 'OK' } }, 200, AQP_Constants.FATTURE, '', '');
        Test.stopTest();
    }

    @isTest
    static void preventiviMappingTest() {
        Test.startTest();
        AQP_schedeClienteMapping.preventiviMapping(null, 300, AQP_Constants.FATTURE, null, null);
        AQP_schedeClienteMapping.preventiviMapping(null, 200, AQP_Constants.FATTURE, null, null);
        AQP_schedeClienteMapping.preventiviMapping(new List<Map<String, Object>>{ new Map<String, Object>{ 'ESITO' => 'KO' } }, 200, AQP_Constants.FATTURE, null, null);
        AQP_schedeClienteMapping.preventiviMapping(new List<Map<String, Object>>{ new Map<String, Object>{ 'ESITO' => 'OK' } }, 200, AQP_Constants.FATTURE, null, null);
        Test.stopTest();
    }

    @isTest
    static void requestGeneratorTest() {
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
        vlocity_cmt__InventoryItem__c testItem = new vlocity_cmt__InventoryItem__c(AQP_Calibro__c = 'MC. 3', RecordTypeId = AQP_Constants.CONTATORE_RT, vlocity_cmt__Status__c = AQP_Constants.CONTATORE_STATO_ATTIVO, vlocity_cmt__SerialNumber__c = '1234567890');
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
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_Ticket_ACS', 'https://aqp-sf-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io/api/elencoFascicoli?caseNumber=', '30000', 'GET', '6e23fca2c27a4415a78271d466094c06', 'E4e2B321A0FC4e65a1B033c9010901Be').buildAndSave();
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_SAP_Addebito', 'https://aqp-sf-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io/api/elencoFascicoli?caseNumber=', '30000', 'GET', '6e23fca2c27a4415a78271d466094c06', 'E4e2B321A0FC4e65a1B033c9010901Be').buildAndSave();
        Test.startTest();
        AQP_SchedaClienteRequestGenerator.ticketACSRequest(caseLetturazione.Id, '');
        AQP_SchedaClienteRequestGenerator.addebbitoLettereRequest(caseLetturazione.Id);
        AQP_SchedaClienteRequestGenerator.getAQP_Utente();
        Test.stopTest();
    }
}