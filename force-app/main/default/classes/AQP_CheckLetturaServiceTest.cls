@IsTest
public class AQP_CheckLetturaServiceTest {
    @IsTest
    static void testSendLetturaDati_OK() {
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
        Case c = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.VOLTURA_RECORDTYPEID, tassonomia.Id).withMacroCategoria('Contrattualistica').withCategoria('Voltura').withSottoCategoria('Servizio').build();
        c.AQP_Matricola_Contatore_Volt__c='XXY';
        c.AQP_Lettura_Volt__c='123';
        c.AQP_Service_Point__c=s.Id;
        insert c;
        AQP_Integrazioni__c cs = new AQP_Integrazioni__c(
                Name = 'AQP_CheckLettura',
                AQP_Path__c = 'https://example.com/api',
                AQP_Timeout__c = '60000',
                AQP_Method__c = 'GET',
                AQP_Client_Id__c = 'dummyId',
                AQP_Client_Secret__c = 'dummySecret',
                isMock__c = true
        );
        insert cs;
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseCheckLettura());
        AQP_CheckLetturaService.SendLetturaDati(c.Id);
        Test.stopTest();
    }

    @IsTest
    static void testSendLetturaDati_KO() {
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
        Case c = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.VOLTURA_RECORDTYPEID, tassonomia.Id).withMacroCategoria('Contrattualistica').withCategoria('Voltura').withSottoCategoria('Servizio').build();
        c.AQP_Matricola_Contatore_Volt__c='XXY';
        c.AQP_Lettura_Volt__c='123';
        c.AQP_Service_Point__c=s.Id;
        insert c;
        AQP_Integrazioni__c cs = new AQP_Integrazioni__c(
                Name = 'AQP_CheckLettura',
                AQP_Path__c = 'https://example.com/api',
                AQP_Timeout__c = '60000',
                AQP_Method__c = 'GET',
                AQP_Client_Id__c = 'dummyId',
                AQP_Client_Secret__c = 'dummySecret',
                isMock__c = true
        );
        insert cs;
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseCheckLetturaKO());
        AQP_CheckLetturaService.SendLetturaDati(c.Id);
        Test.stopTest();
    }

    @IsTest
    static void testSendLetturaDati_KO_NoServicePoint() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Voltura').withSommarioRichiesta('Servizio').withSottoclasse('Voltura').withTipoRichiesta('Contrattualistica').withName('Contrattualistica - Voltura - Servizio').buildAndSave();
        Case c = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.VOLTURA_RECORDTYPEID, tassonomia.Id).withMacroCategoria('Contrattualistica').withCategoria('Voltura').withSottoCategoria('Servizio').withContract(new AQP_TestDataFactory.ContractBuilder().buildAndSave().Id).buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseCheckLetturaKO());
        AQP_CheckLetturaService.SendLetturaDati(c.Id);
        Test.stopTest();
    }
}