@isTest
private with sharing class AQP_VerificaIncassiControllerTest {
    @TestSetup
    public static void makeData() {
        AQP_Config_Menu_Canale_Pagamenti__c conf1 = new AQP_Config_Menu_Canale_Pagamenti__c(Name = 'conf1', AQP_Canale_Pagamento__c = 'Assegno', AQP_Tipologia_Pagamento__c = 'Assegno Bancario/Circolare', AQP_Lotto_Pagamento__c = 'IP*');
        insert conf1;

        AQP_Config_Menu_Canale_Pagamenti__c conf2 = new AQP_Config_Menu_Canale_Pagamenti__c(Name = 'conf1', AQP_Canale_Pagamento__c = 'Bollettino Postale', AQP_Tipologia_Pagamento__c = 'CC Postale 16240731', AQP_Lotto_Pagamento__c = 'BP*');
        insert conf2;

        AQP_Config_Menu_Canale_Pagamenti__c conf3 = new AQP_Config_Menu_Canale_Pagamenti__c(Name = 'conf1', AQP_Canale_Pagamento__c = 'MAV', AQP_Tipologia_Pagamento__c = 'Lottomatica', AQP_Lotto_Pagamento__c = 'ML*');
        insert conf3;
    }

    @isTest
    static void checkDataBeforeRequestTestDifferentOwner() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Letturazione')
            .withSommarioRichiesta('Lettura')
            .withSottoclasse('Servizi Rilevazione')
            .withTipoRichiesta('Letturazione')
            .withVerbale('Verbale Installazione Lettura Contatore')
            .withName('Letturazione - Servizi Rilevazione - Lettura')
            .buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withStep(2).withIsAllowAssignCase(false).buildAndSave();
        new AQP_TestDataFactory.ChecklistItemBuilder(caseLetturazione.Id).withAcquisito(true).withNomeDocumento('Ricevuta di pagamento effettuato dal cliente').buildAndSave();
        AQP_Verifica_Incassi__c verifIncassi = new AQP_TestDataFactory.VerificaIncassiBuilder(caseLetturazione.Id)
            .withVerificaIncasso('Negativo')
            .withDataPagamento(Date.today().addDays(-16))
            .withCanalePagamento('Assegno')
            .withImportoPagato(23.0)
            .withSportello('12345')
            .withNumeroMAV('123')
            .withTipologiaPagamento('Assegno Bancario/Circolare')
            /*.withConfigMenuCanalePagamenti()*/
            .buildAndSave();
        Test.startTest();
        AQP_VerificaIncassiController.checkDataBeforeRequest(verifIncassi.Id);
        Test.stopTest();
    }

    @isTest
    static void checkDataBeforeRequestTestStatusChiuso() {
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
            .withStep(2)
            .withIsAllowAssignCase(false)
            .withOwner(UserInfo.getUserId())
            .withStatus(AQP_Constants.CASE_STATO_CHIUSO)
            .buildAndSave();
        new AQP_TestDataFactory.ChecklistItemBuilder(caseLetturazione.Id).withAcquisito(true).withNomeDocumento('Ricevuta di pagamento effettuato dal cliente').buildAndSave();
        AQP_Verifica_Incassi__c verifIncassi = new AQP_TestDataFactory.VerificaIncassiBuilder(caseLetturazione.Id)
            .withVerificaIncasso('Negativo')
            .withDataPagamento(Date.today().addDays(-16))
            .withCanalePagamento('Assegno')
            .withImportoPagato(23.0)
            .withNumeroMAV('123')
            .withSportello('12345')
            .withTipologiaPagamento('Assegno Bancario/Circolare')
            /*.withConfigMenuCanalePagamenti()*/
            .buildAndSave();
        Test.startTest();
        AQP_VerificaIncassiController.checkDataBeforeRequest(verifIncassi.Id);
        Test.stopTest();
    }

    @isTest
    static void checkDataBeforeRequestTestStatusVerificaIncassoChiuso() {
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
            .withStep(2)
            .withIsAllowAssignCase(false)
            .withOwner(UserInfo.getUserId())
            .withStatus(AQP_Constants.VERIFICA_INCASSO_STATO_CHIUSO)
            .buildAndSave();
        new AQP_TestDataFactory.ChecklistItemBuilder(caseLetturazione.Id).withAcquisito(true).withNomeDocumento('Ricevuta di pagamento effettuato dal cliente').buildAndSave();
        AQP_Verifica_Incassi__c verifIncassi = new AQP_TestDataFactory.VerificaIncassiBuilder(caseLetturazione.Id)
            .withVerificaIncasso('Negativo')
            .withDataPagamento(Date.today().addDays(-16))
            .withCanalePagamento('Assegno')
            .withImportoPagato(23.0)
            .withNumeroMAV('123')
            .withSportello('12345')
            .withTipologiaPagamento('Assegno Bancario/Circolare')
            .withConfigMenuCanalePagamenti()
            .buildAndSave();
        Test.startTest();
        AQP_VerificaIncassiController.checkDataBeforeRequest(verifIncassi.Id);
        Test.stopTest();
    }

    @isTest
    static void checkDataBeforeRequestTestCanalePagamentoBollettinoPostale() {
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
            .withStep(2)
            .withIsAllowAssignCase(false)
            .withOwner(UserInfo.getUserId())
            .buildAndSave();
        new AQP_TestDataFactory.ChecklistItemBuilder(caseLetturazione.Id).withAcquisito(true).withNomeDocumento('Ricevuta di pagamento effettuato dal cliente').buildAndSave();
        AQP_Verifica_Incassi__c verifIncassi = new AQP_TestDataFactory.VerificaIncassiBuilder(caseLetturazione.Id)
            .withVerificaIncasso('Negativo')
            .withDataPagamento(Date.today().addDays(-16))
            .withCanalePagamento('Bollettino Postale')
            .withImportoPagato(23.0)
            .withNumeroMAV('123')
            .withTipologiaPagamento('CC Postale 16240731')
            .withSportello('12345')
            .buildAndSave();
        Test.startTest();
        AQP_VerificaIncassiController.checkDataBeforeRequest(verifIncassi.Id);
        Test.stopTest();
    }

    @isTest
    static void checkDataBeforeRequestTestCanalePagamentoMAVWithSezione() {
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
            .withStep(2)
            .withIsAllowAssignCase(false)
            .withOwner(UserInfo.getUserId())
            .buildAndSave();
        new AQP_TestDataFactory.ChecklistItemBuilder(caseLetturazione.Id).withAcquisito(true).withNomeDocumento('Ricevuta di pagamento effettuato dal cliente').buildAndSave();
        AQP_Verifica_Incassi__c verifIncassi = new AQP_TestDataFactory.VerificaIncassiBuilder(caseLetturazione.Id)
            .withVerificaIncasso('Negativo')
            .withDataPagamento(Date.today().addDays(-16))
            .withCanalePagamento('MAV')
            .withImportoPagato(23.0)
            .withNumeroMAV('123')
            .withTipologiaPagamento('Lottomatica')
            .withSportello('12345')
            .withSezione(1)
            .buildAndSave();
        Test.startTest();
        AQP_VerificaIncassiController.checkDataBeforeRequest(verifIncassi.Id);
        Test.stopTest();
    }

    @isTest
    static void checkDataBeforeRequestTestNoFattura() {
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
            .withStep(2)
            .withIsAllowAssignCase(false)
            .withOwner(UserInfo.getUserId())
            .buildAndSave();
        new AQP_TestDataFactory.ChecklistItemBuilder(caseLetturazione.Id).withAcquisito(true).withNomeDocumento('Ricevuta di pagamento effettuato dal cliente').buildAndSave();
        AQP_Verifica_Incassi__c verifIncassi = new AQP_TestDataFactory.VerificaIncassiBuilder(caseLetturazione.Id)
            .withVerificaIncasso('Negativo')
            .withDataPagamento(Date.today().addDays(-16))
            .withImportoPagato(23.0)
            .withNumeroMAV('123')
            /*.withConfigMenuCanalePagamenti()*/
            .withCanalePagamento('Assegno')
            .withSportello('12345')
            .withTipologiaPagamento('Assegno Bancario/Circolare')
            .buildAndSave();
        Test.startTest();
        AQP_VerificaIncassiController.checkDataBeforeRequest(verifIncassi.Id);
        Test.stopTest();
    }

    @isTest
    static void checkDataBeforeRequestTestOk() {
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
            .withStep(2)
            .withIsAllowAssignCase(false)
            .withOwner(UserInfo.getUserId())
            .buildAndSave();
        new AQP_TestDataFactory.ChecklistItemBuilder(caseLetturazione.Id).withAcquisito(true).withNomeDocumento('Ricevuta di pagamento effettuato dal cliente').buildAndSave();
        AQP_Verifica_Incassi__c verifIncassi = new AQP_TestDataFactory.VerificaIncassiBuilder(caseLetturazione.Id)
            .withVerificaIncasso('Negativo')
            .withDataPagamento(Date.today().addDays(-16))
            .withImportoPagato(23.0)
            .withNumeroMAV('123')
            .withSportello('12345')
            /*.withConfigMenuCanalePagamenti()*/
            .withCanalePagamento('Assegno')
            .withTipologiaPagamento('Assegno Bancario/Circolare')
            .buildAndSave();
        new AQP_TestDataFactory.FatturaBuilder(caseLetturazione.Id).buildAndSave();
        Test.startTest();
        AQP_VerificaIncassiController.checkDataBeforeRequest(verifIncassi.Id);
        Test.stopTest();
    }

    @isTest
    static void calcoloCodicePagamentoTest() {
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
            .withStep(2)
            .withIsAllowAssignCase(false)
            .withOwner(UserInfo.getUserId())
            .buildAndSave();
        new AQP_TestDataFactory.ChecklistItemBuilder(caseLetturazione.Id).withAcquisito(true).withNomeDocumento('Ricevuta di pagamento effettuato dal cliente').buildAndSave();
        AQP_Verifica_Incassi__c verifIncassi = new AQP_TestDataFactory.VerificaIncassiBuilder(caseLetturazione.Id)
            .withVerificaIncasso('Negativo')
            .withDataPagamento(Date.newInstance(2023, 1, 1))
            .withImportoPagato(23.0)
            .withNumeroMAV('123')
            /*.withConfigMenuCanalePagamenti()*/
            .withCanalePagamento('Assegno')
            .withSportello('12345')
            .withTipologiaPagamento('Assegno Bancario/Circolare')
            .buildAndSave();
        new AQP_TestDataFactory.FatturaBuilder(caseLetturazione.Id).buildAndSave();
        Test.startTest();
        AQP_VerificaIncassiController.calcoloCodicePagamento([SELECT Id, AQP_Data_Pagamento__c, AQP_Sportello__c, AQP_Sezione__c, AQP_Progressivo__c FROM AQP_Verifica_Incassi__c WHERE Id = :verifIncassi.Id LIMIT 1]);
        Test.stopTest();
    }

    @isTest
    static void updateRecordVeriTest() {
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
            .withStep(2)
            .withIsAllowAssignCase(false)
            .withOwner(UserInfo.getUserId())
            .buildAndSave();
        new AQP_TestDataFactory.ChecklistItemBuilder(caseLetturazione.Id).withAcquisito(true).withNomeDocumento('Ricevuta di pagamento effettuato dal cliente').buildAndSave();
        AQP_Verifica_Incassi__c verifIncassi = new AQP_TestDataFactory.VerificaIncassiBuilder(caseLetturazione.Id)
            .withVerificaIncasso('Negativo')
            .withDataPagamento(Date.newInstance(2023, 1, 1))
            .withImportoPagato(23.0)
            .withNumeroMAV('123')
            /*.withConfigMenuCanalePagamenti()*/
            .withCanalePagamento('Assegno')
            .withTipologiaPagamento('Assegno Bancario/Circolare')
            .withSportello('12345')
            .buildAndSave();
        new AQP_TestDataFactory.FatturaBuilder(caseLetturazione.Id).withNumeroFattura('123456789').buildAndSave();
        AQP_VerificaIncassiController.responseStructure respStru = new AQP_VerificaIncassiController.responseStructure();
        respStru.AUGBL = '';
        respStru.GPART = '';
        respStru.KEYZ1 = '';
        respStru.POSZA = null;
        respStru.VKONT = '';
        respStru.XBLNR = '123456789';
        AQP_VerificaIncassiController.verificaIncassoResponse resp = new AQP_VerificaIncassiController.verificaIncassoResponse();
        resp.codicePagamento = '';
        resp.MESSAGE = '';
        resp.T_OUTPUT = new List<AQP_VerificaIncassiController.responseStructure>{ respStru };
        Test.startTest();
        AQP_VerificaIncassiController.updateRecordVeri(verifIncassi.Id, resp, 'verReqTest');
        Test.stopTest();
    }

    @isTest
    static void sendEmailTest() {
        Skill cobamSkill = [SELECT Id, MasterLabel FROM Skill WHERE MasterLabel = 'GRUPPO_AQP_BILCO' LIMIT 1];
        ServiceResource servRes = new ServiceResource(IsActive = true, Name = 'GRUPPO_AQP_BILCO', RelatedRecordId = UserInfo.getUserId());
        insert servRes;
        ServiceResourceSkill serResSkill = new ServiceResourceSkill(ServiceResourceId = servRes.Id, SkillId = cobamSkill.Id, EffectiveStartDate = DateTime.now());
        insert serResSkill;
        Test.startTest();
        AQP_VerificaIncassiController.sendEmailKO('0123456789');
        AQP_VerificaIncassiController.sendEmailOK('0123456789');
        AQP_VerificaIncassiController.sendEmail15days('0123456789');
        Test.stopTest();
    }

    // Mock per le chiamate HTTP
    private class MockHttpResponseGenerator_verInc_ok implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody(
                '{\n' +
                    '  "MESSAGE": "Incasso verificato con successo",\n' +
                    '  "T_OUTPUT": [\n' +
                    '    {\n' +
                    '      "GPART": "123456789",\n' +
                    '      "VKONT": "987654321",\n' +
                    '      "KEYZ1": "ABCD1234",\n' +
                    '      "POSZA": 1,\n' +
                    '      "XBLNR": "X12345",\n' +
                    '      "AUGBL": "AUG98765"\n' +
                    '    },\n' +
                    '    {\n' +
                    '      "GPART": "123456780",\n' +
                    '      "VKONT": "987654322",\n' +
                    '      "KEYZ1": "EFGH5678",\n' +
                    '      "POSZA": 2,\n' +
                    '      "XBLNR": "X12346",\n' +
                    '      "AUGBL": "AUG98766"\n' +
                    '    }\n' +
                    '  ],\n' +
                    '  "codicePagamento": "PAG123456"\n' +
                    '}'
            );
            res.setStatusCode(200);
            return res;
        }
    }

    private class MockHttpResponseGenerator_verInc_ko implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody(
                '{\n' +
                    '  "MESSAGE": "Incasso verificato con successo",\n' +
                    '  "T_OUTPUT": [\n' +
                    '    {\n' +
                    '      "GPART": "123456789",\n' +
                    '      "VKONT": "987654321",\n' +
                    '      "KEYZ1": "ABCD1234",\n' +
                    '      "POSZA": 1,\n' +
                    '      "XBLNR": "X12345",\n' +
                    '      "AUGBL": "AUG98765"\n' +
                    '    },\n' +
                    '    {\n' +
                    '      "GPART": "123456780",\n' +
                    '      "VKONT": "987654322",\n' +
                    '      "KEYZ1": "EFGH5678",\n' +
                    '      "POSZA": 2,\n' +
                    '      "XBLNR": "X12346",\n' +
                    '      "AUGBL": "AUG98766"\n' +
                    '    }\n' +
                    '  ],\n' +
                    '  "codicePagamento": "PAG123456"\n' +
                    '}'
            );
            res.setStatusCode(300);
            return res;
        }
    }

    @isTest
    static void sendVerificaIncassi() {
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
            .withStep(2)
            .withIsAllowAssignCase(false)
            .withOwner(UserInfo.getUserId())
            .buildAndSave();
        new AQP_TestDataFactory.ChecklistItemBuilder(caseLetturazione.Id).withAcquisito(true).withNomeDocumento('Ricevuta di pagamento effettuato dal cliente').buildAndSave();
        AQP_Verifica_Incassi__c verifIncassi = new AQP_TestDataFactory.VerificaIncassiBuilder(caseLetturazione.Id)
            .withVerificaIncasso('Negativo')
            .withDataPagamento(Date.today().addDays(-16))
            .withCanalePagamento('MAV')
            .withImportoPagato(23.0)
            .withNumeroMAV('123123123')
            .withTipologiaPagamento('Lottomatica')
            .withSportello('12345')
            .withSezione(1)
            .buildAndSave();

        AQP_Integrazioni__c cs = new AQP_Integrazioni__c(
            Name = 'AQP_verificaIncassi',
            AQP_Client_Id__c = '473032ba0fad468796299af8332d568e',
            AQP_Client_Secret__c = 'F6D2dB0d2794479f8D85C508176EFa7A',
            AQP_Path__c = 'https://4d147013-49ac-442a-8028-885408900592.mock.pstmn.io/verificaIncassi',
            AQP_Method__c = 'POST',
            AQP_Timeout__c = '60000'
        );
        insert cs;

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator_verInc_ok());
        AQP_VerificaIncassiController.sendVerificaIncassi(verifIncassi.Id, true);
        Test.stopTest();
    }

    @isTest
    static void sendVerificaIncassi_ko() {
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
            .withStep(2)
            .withIsAllowAssignCase(false)
            .withOwner(UserInfo.getUserId())
            .buildAndSave();
        new AQP_TestDataFactory.ChecklistItemBuilder(caseLetturazione.Id).withAcquisito(true).withNomeDocumento('Ricevuta di pagamento effettuato dal cliente').buildAndSave();
        AQP_Verifica_Incassi__c verifIncassi = new AQP_TestDataFactory.VerificaIncassiBuilder(caseLetturazione.Id)
            .withVerificaIncasso('Negativo')
            .withDataPagamento(Date.today().addDays(-16))
            .withCanalePagamento('MAV')
            .withImportoPagato(23.0)
            .withNumeroMAV('123123123')
            .withTipologiaPagamento('Lottomatica')
            .withSportello('12345')
            .buildAndSave();

        AQP_Integrazioni__c cs = new AQP_Integrazioni__c(
            Name = 'AQP_verificaIncassi',
            AQP_Client_Id__c = '473032ba0fad468796299af8332d568e',
            AQP_Client_Secret__c = 'F6D2dB0d2794479f8D85C508176EFa7A',
            AQP_Path__c = 'https://4d147013-49ac-442a-8028-885408900592.mock.pstmn.io/verificaIncassi',
            AQP_Method__c = 'POST',
            AQP_Timeout__c = '60000'
        );
        insert cs;

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator_verInc_ko());
        AQP_VerificaIncassiController.sendVerificaIncassi(verifIncassi.Id, true);
        Test.stopTest();
    }
}