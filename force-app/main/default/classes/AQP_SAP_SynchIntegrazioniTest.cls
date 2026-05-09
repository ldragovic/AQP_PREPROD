/**
 * Created by Do.Migliaccio on 03/10/2024.
 */
@IsTest
public with sharing class AQP_SAP_SynchIntegrazioniTest {
    // Mock per le chiamate HTTP
    public class Mock_UnfreezeBp_01 implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody(
                '{\n' +
                    '  "Status_Code": "OK",\n' +
                    '  "Status_Message": "Operazione completata con successo",\n' +
                    '  "BUT000_BUSINESS_PARTNER": "BP1234567890",\n' +
                    '  "BUT000_NAME_LAST": "Rossi",\n' +
                    '  "BUT000_NAME_FIRST": "Mario",\n' +
                    '  "BUT000_NAME_ORG1": "Organizzazione S.p.A.",\n' +
                    '  "BUT000_NAME_ORG2": "Divisione Vendite",\n' +
                    '  "DFKKBPTAXNUM_COD_FISCALE": "RSSMRA85M01H501Z",\n' +
                    '  "DFKKBPTAXNUM_PARTITA_IVA": "12345678901",\n' +
                    '  "DFKKBPTAXNUM_TAXTYPE": "VAT",\n' +
                    '  "DFKKBPTAXNUM_TAXKD": "01",\n' +
                    '  "EKUN_KTOKLASSE": "C",\n' +
                    '  "BUT000_NAME_GRP1": "Gruppo A",\n' +
                    '  "BUT000_NAME_GRP2": "Sottogruppo B",\n' +
                    '  "BUT000_BIRTHDATE": "1985-03-01",\n' +
                    '  "BUT000_BIRTH_PLACE": "Roma",\n' +
                    '  "BUT000_NATIO": "IT",\n' +
                    '  "BUT000_DESCR_MARR_ST": "Sposato",\n' +
                    '  "BUT000_MARST": "M",\n' +
                    '  "BUT000_XSEXU": "X",\n' +
                    '  "BUT000_XSEXM": "1",\n' +
                    '  "BUT000_XSEXF": "0",\n' +
                    '  "BUT000_BPKIND": "Z010",\n' +
                    '  "BUT000_DESCR_BPKIND": "Persona Fisica",\n' +
                    '  "TB004_BPKINDT": "Tipologia A",\n' +
                    '  "EKUN_VIP": "S",\n' +
                    '  "EKUN_BUPINFOREL": "Relazione speciale",\n' +
                    '  "EKUN_KTOTX": "TX",\n' +
                    '  "BUT050_RELTYP": "Relazione 1",\n' +
                    '  "BUT0ID_TYPE": "CI",\n' +
                    '  "BUT0ID_INSTITUTE": "Ministero degli Interni",\n' +
                    '  "BUT0ID_IDNUMBER": "XYZ123456",\n' +
                    '  "TB039B_DESCR_TIPO_ID": "Carta d\'Identità",\n' +
                    '  "FLAG_MOROSITA": "N",\n' +
                    '  "FLAG_FORNITORE": "S",\n' +
                    '  "EKUND_MASTER_KUN": "123456",\n' +
                    '  "TIBAN_IBAN": "IT60X0542811101000000123456",\n' +
                    '  "BUT000_LEGAL_ENTY": "LE",\n' +
                    '  "LEGAL_ENTY_DESC": "Società Legale S.p.A.",\n' +
                    '  "BUT021_FS_ADDRNUMBER": "12345",\n' +
                    '  "KNVI_TAXKD": "TX01",\n' +
                    '   "Conti_Contrattuali": [\n' +
                    '    {\n' +
                    '      "FKKVKP_VKONT": "VK1234567890",\n' +
                    '      "FKKVKP_EZAWE": "EZ12345",\n' +
                    '      "FKKVKP_ZZCOMPONENTI": "Componenti A",\n' +
                    '      "FKKVKP_ZZFINE_AGEV": "2024-12-31",\n' +
                    '      "FKKVKP_ZZINIZIO_AGEV": "2021-01-01",\n' +
                    '      "MANSP": "M001",\n' +
                    '      "TFK047S_MANSP": "TF001",\n' +
                    '      "TFK047ST_MANSP_STEXT": "Testo Mansione",\n' +
                    '      "FKKVKP_ABVTY": "A001",\n' +
                    '      "FKKVKP_AZAWE": "AZ123",\n' +
                    '      "FKKVKP_ABWRA": "AB001",\n' +
                    '      "FKKVKP_ABWRE": "AB002",\n' +
                    '      "FKKVKP_AUSGRUP_IN": "Gruppo In A",\n' +
                    '      "FKKVKP_EBVTY": "EB001",\n' +
                    '      "FKKVKP_IKEY": "IK001",\n' +
                    '      "FKKVKP_KOFIZ_SD": "SD001",\n' +
                    '      "FKKVKP_KTOKL": "KT01",\n' +
                    '      "FKKVKP_MAHNV": "M001",\n' +
                    '      "FKKVKP_MANDT": "MANDT001",\n' +
                    '      "FKKVKP_MGRUP": "Gruppo A",\n' +
                    '      "FKKVKP_SENDCONTROL_RH": "SC001",\n' +
                    '      "FKKVKP_VERTYP": "VT001",\n' +
                    '      "FKKVKP_ZAHLKOND": "ZC001",\n' +
                    '      "FKKVKP_ZZCODRID": "COD001",\n' +
                    '      "FKKVKP_ZZCIG": "CIG001",\n' +
                    '      "FKKVKP_ZZCUP": "CUP001",\n' +
                    '      "FKKVKP_IPA_BEGDA": "2023-01-01",\n' +
                    '      "FKKVKP_IPA_CODE": "IPA001",\n' +
                    '      "FKKVKP_IPA_CODE_LONG": "Codice IPA lungo",\n' +
                    '      "FKKVKP_VKBEZ": "VKBEZ001",\n' +
                    '      "FKKVKP_ADRNB": "ADRNB001",\n' +
                    '      "FKKVKP_ADRRH": "ADRRH001",\n' +
                    '      "FKKVKP_ADRMA": "ADRMA001",\n' +
                    '      "FKKVKP_GPART": "GPART001"\n' +
                    '    }\n' +
                    '  ],\n' +
                    '"ADDRESSES": [\n' +
                    '    {\n' +
                    '      "ADRC_ADDRNUMBER": "12345",\n' +
                    '      "ADRC_STREET": "Via Roma",\n' +
                    '      "ADRC_NAME_CO": "Mario Rossi",\n' +
                    '      "ADRC_STR_SUPPL1": "Scala A",\n' +
                    '      "ADRC_STR_SUPPL2": "Interno 2",\n' +
                    '      "ADRC_STR_SUPPL3": "Piano 3",\n' +
                    '      "ADRC_COUNTRY": "IT",\n' +
                    '      "ADRC_CITY1": "Roma",\n' +
                    '      "ADRC_CITY2": "Provincia di Roma",\n' +
                    '      "ADRC_POST_CODE1": "00100",\n' +
                    '      "ADRC_REGION": "Lazio",\n' +
                    '      "ADRC_HOUSE_NUM1": "10",\n' +
                    '      "ADRC_HOUSE_NUM2": "A",\n' +
                    '      "ADRC_PO_BOX": "456",\n' +
                    '      "ADR6_SMTP_ADDR": "mario.rossi@example.com",\n' +
                    '      "ADR2_TEL_NUMBER": "+390612345678",\n' +
                    '      "ADR2_CELL_NUMBER": "+393471234567",\n' +
                    '      "ADR2_FAX_NUMBER": "+390612345679",\n' +
                    '      "ADRC_DEFLT_COMM": "email",\n' +
                    '      "ADRC_REMARK": "Indirizzo principale",\n' +
                    '      "BUT021_FS_IND_STANDARD": "S",\n' +
                    '      "BUT021_FS_IND_POSTALE": "N",\n' +
                    '      "BUT021_FS_IND_DI_CONS": "N",\n' +
                    '      "BUT021_FS_IND_ASSEGNI": "N"\n' +
                    '    }\n' +
                    '  ]' +
                    '}'
            );
            res.setStatusCode(200); //una con 400 o  500
            return res;
        }
        /*Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator_verInc_ok());
        AQP_VerificaIncassiController.sendVerificaIncassi(verifIncassi.Id, true);
        Test.stopTest();*/
    }

    @TestSetup
    public static void makeData() {
        AQP_Integrazioni__c serviceInfo = new AQP_Integrazioni__c(Name = 'AQP_GetUnfreezeBP', AQP_Client_Id__c = '6e23fca2c27a4415a78271d466094c06', AQP_Client_Secret__c = 'E4e2B321A0FC4e65a1B033c9010900Xx', AQP_Path__c = 'https://aqp-sf-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io/api/GetUnfreezeBusinessPartner', AQP_Method__c = 'GET', AQP_Timeout__c = '10000');
        insert serviceInfo;
    }

    @IsTest
    public static void test_getUnfreezeBp_01() {
        //Caso 01:
        //tipo Bp = Privato
        //Response Status Code = 200
        //XSEXU != ''
        string cf = 'RSSMRA85M01H501Z';
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock_UnfreezeBp_01());
        AQP_SAP_SynchIntegrazioni.getUnfreezeBusinessPartner(cf);
        Test.stopTest();
    }

    @IsTest
    public static void test_callFromFlow() {
        //Caso 01:
        //tipo Bp = Privato
        //Response Status Code = 200
        //XSEXU != ''
        string cf = 'RSSMRA85M01H501Z';
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock_UnfreezeBp_01());
        AQP_SAP_SynchIntegrazioni.callGetUnfreezeBP(cf);
        Test.stopTest();
    }

    @IsTest
    public static void test_getUnfreezeBusinessPartnerRaw() {
        String cf = 'RSSMRA85M01H501Z';
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new Mock_UnfreezeBp_01());
        AQP_SAP_SynchIntegrazioni.getUnfreezeBPResponse resp = AQP_SAP_SynchIntegrazioni.getUnfreezeBusinessPartnerRaw(cf);
        Test.stopTest();
        System.assertNotEquals(null, resp);
        System.assertEquals('OK', resp.Status_Code);
        System.assertEquals('BP1234567890', resp.BUT000_BUSINESS_PARTNER);
    }

    @IsTest
    public static void test_applyUnfreezeBusinessPartnerResponse_notOk_returnsNull() {
        AQP_SAP_SynchIntegrazioni.getUnfreezeBPResponse resp = new AQP_SAP_SynchIntegrazioni.getUnfreezeBPResponse();
        resp.Status_Code = 'KO';
        Id bpId = AQP_SAP_SynchIntegrazioni.applyUnfreezeBusinessPartnerResponse(resp, 'test');
        System.assertEquals(null, bpId);
    }

    @IsTest
    public static void test_applyUnfreezeBusinessPartnerResponse_null_returnsNull() {
        Id bpId = AQP_SAP_SynchIntegrazioni.applyUnfreezeBusinessPartnerResponse(null, 'test');
        System.assertEquals(null, bpId);
    }

    @IsTest
    public static void test_sistemaResponse_replacements() {
        String body =
            '{"BUT000_BIRTHDATE":"0000-00-00","FKKVKP_ AZAWE":"X","BUT021_FS_ IND_STANDARD":"S","FKKVKP_ZZFINE_AGEV": "","x":"--"}';
        String out = AQP_SAP_SynchIntegrazioni.sistemaResponse(body);
        System.assert(out.contains('"BUT000_BIRTHDATE":null'));
        System.assert(out.contains('FKKVKP_AZAWE'));
        System.assert(out.contains('BUT021_FS_IND_STANDARD'));
        System.assert(out.contains('"FKKVKP_ZZFINE_AGEV": null'));
    }

    @IsTest
    public static void test_inserisciIndirizzi_and_inserisciConti_Contrattuali() {
        AQP_SAP_SynchIntegrazioni.ADDRESSES a = new AQP_SAP_SynchIntegrazioni.ADDRESSES();
        a.ADRC_ADDRNUMBER = 'ADDR-UNIT-001';
        a.ADRC_STREET = 'Via Roma';
        a.ADRC_HOUSE_NUM1 = '10';
        a.ADRC_CITY1 = 'Bari';
        a.ADRC_REGION = 'BA';
        a.ADRC_POST_CODE1 = '70121';
        a.ADRC_COUNTRY = 'IT';

        Map<String, Id> premiseMap = AQP_SAP_SynchIntegrazioni.inserisciIndirizzi(new List<AQP_SAP_SynchIntegrazioni.ADDRESSES>{ a });
        System.assertEquals(true, premiseMap.containsKey('ADDR-UNIT-001'));
        AQP_SAP_SynchIntegrazioni.inserisciConti_Contrattuali(
            new List<AQP_SAP_SynchIntegrazioni.Conti_Contrattuali>(),
            null,
            premiseMap
        );
    }

    @IsTest
    public static void test_applyUnfreezeBusinessPartnerResponse_success() {
        AQP_SAP_SynchIntegrazioni.getUnfreezeBPResponse resp = new AQP_SAP_SynchIntegrazioni.getUnfreezeBPResponse();
        resp.Status_Code = 'OK';
        resp.Status_Message = 'OK';
        resp.BUT000_BUSINESS_PARTNER = 'BP-UNIT-002';
        resp.BUT000_BPKIND = 'Z011';
        resp.BUT000_NAME_ORG1 = 'SPS';
        resp.BUT000_NAME_FIRST = '';
        resp.BUT000_NAME_LAST = '';
        resp.BUT021_FS_ADDRNUMBER = 'ADDR-UNIT-002';
        resp.ADDRESSES = new List<AQP_SAP_SynchIntegrazioni.ADDRESSES>();
        resp.Conti_Contrattuali = new List<AQP_SAP_SynchIntegrazioni.Conti_Contrattuali>();

        AQP_SAP_SynchIntegrazioni.ADDRESSES addr = new AQP_SAP_SynchIntegrazioni.ADDRESSES();
        addr.ADRC_ADDRNUMBER = 'ADDR-UNIT-002';
        addr.ADRC_STREET = 'Via Test';
        addr.ADRC_HOUSE_NUM1 = '1';
        addr.ADRC_CITY1 = 'Bari';
        addr.ADRC_REGION = 'BA';
        addr.ADRC_POST_CODE1 = '70100';
        addr.ADRC_COUNTRY = 'IT';
        resp.ADDRESSES.add(addr);

        Id bpId = AQP_SAP_SynchIntegrazioni.applyUnfreezeBusinessPartnerResponse(resp, 'test-success');
        System.assertNotEquals(null, bpId);

        Account bp = [SELECT Id, AQP_Business_Partner__c FROM Account WHERE Id = :bpId LIMIT 1];
        System.assertEquals('BP-UNIT-002', bp.AQP_Business_Partner__c);
    }
}