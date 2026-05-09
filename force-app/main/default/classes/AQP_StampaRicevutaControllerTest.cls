/**
 * Created by Do.Migliaccio on 02/10/2024.
 */
@IsTest
public with sharing class AQP_StampaRicevutaControllerTest {
    @TestSetup
    public static void makeData() {
        vlocity_cmt__DocumentTemplate__c dt = new AQP_TestDataFactory.VlocityDocumentTemplate().withName('TestDT01').buildAndSave();

        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Verifica Contatore Montato').withTipoRichiesta('Verifica').withSottoclasse('Contatore').withSommarioRichiesta('Montato').withVerbale('Verbale Verifica Contatore').withName('Verifica - Contatore - Montato').buildAndSave();
        Case caseVCM01 = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.VERIFICA_CONTATORE_RECORDTYPEID, tassonomia.Id).withMacroCategoria('Verifica').withCategoria('Contatore').withSottoCategoria('Montato').withStep(1).withIsAllowAssignCase(false).buildAndSave();
    }

    @IsTest
    public static void test_StampaRicevuta() {
        Case c = [SELECT Id FROM Case LIMIT 1];
        Test.startTest();
        AQP_StampaRicevutaController.stampaRicevuta(c.Id, 'TestDT01');
        Test.stopTest();
    }

    @IsTest
    public static void test_StampaRicevuta_noCases() {
        Test.startTest();
        AQP_StampaRicevutaController.stampaRicevuta('', 'TestDT01');
        Test.stopTest();
    }

    @IsTest
    public static void test_StampaRicevuta_noDocTemplate() {
        Case c = [SELECT Id FROM Case LIMIT 1];
        Test.startTest();
        AQP_StampaRicevutaController.stampaRicevuta(c.Id, '');
        Test.stopTest();
    }

    @IsTest
    public static void test_getRicevutaContentDocumentId_noContentDoc() {
        Case c = [SELECT Id FROM Case LIMIT 1];
        Test.startTest();
        AQP_StampaRicevutaController.getRicevutaContentDocumentId(c.Id);
        Test.stopTest();
    }

    @IsTest
    public static void test_StampaRicevutaSportello_noDocTemplate() {
        Case c = [SELECT Id FROM Case LIMIT 1];
        Test.startTest();
        String jsonRequest = '{"caseId":"' + c.Id + '"}';
        RestRequest req = new RestRequest();
        req.requestBody = Blob.valueOf(jsonRequest);
        RestContext.request = req;
        RestResponse res = new RestResponse();
        RestContext.response = res;
        AQP_StampaRicevutaSportello.doPost();
        Test.stopTest();
    }

    @IsTest
    public static void test_StampaRicevutaSportello_noDocTemplate1() {
        Case c = [SELECT Id FROM Case LIMIT 1];
        Test.startTest();
        String jsonRequest = '{"caseId":"' + c.Id + '"}';
        RestRequest req = new RestRequest();
        req.requestBody = Blob.valueOf(jsonRequest);
        RestContext.request = req;
        try {
            AQP_StampaRicevutaSportello.doPost();
        } catch (Exception e) {
        }
        Test.stopTest();
    }
}