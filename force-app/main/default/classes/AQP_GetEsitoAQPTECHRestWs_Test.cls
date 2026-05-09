@IsTest
public class AQP_GetEsitoAQPTECHRestWs_Test {

    @IsTest
    static void testPost_OK() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Voltura').withSommarioRichiesta('Servizio').withSottoclasse('Voltura').withTipoRichiesta('Contrattualistica').withName('Contrattualistica - Voltura - Servizio').buildAndSave();
        Case c = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.VOLTURA_RECORDTYPEID, tassonomia.Id).withMacroCategoria('Contrattualistica').withCategoria('Voltura').withSottoCategoria('Servizio').buildAndSave();
        AQP_GetEsitoAQPTECHRestWs.GetEsitoRequest reqObj =
                new AQP_GetEsitoAQPTECHRestWs.GetEsitoRequest();
        Case cVolt = [SELECT Id,CaseNumber FROM Case LIMIT 1];
        reqObj.CaseNumber = cVolt.CaseNumber;
        reqObj.ESITO = 'OK';
        reqObj.LetturaRilevata = '456';
        reqObj.Messaggio = 'Messaggio test';
        reqObj.MatricolaContatore = 'MAT123';
        reqObj.DataEsecuzioneAttivita = Date.today();
        reqObj.CodiceCausale = '02';
        reqObj.CodiceSottoCausale = '10';
        reqObj.CodiceCausaleSecTent = '02';
        reqObj.CodiceSottoCausaleSecTent = '10';
        reqObj.DataSecondoTentativo = String.valueOf(Date.today());
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/GetEsitoAQPTECH';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(JSON.serialize(reqObj));
        RestResponse res = new RestResponse();
        RestContext.request = req;
        RestContext.response = res;
        Test.startTest();
        AQP_GetEsitoAQPTECHRestWs.post();
        Test.stopTest();
    }

    @IsTest
    static void testPost_KO_CaseNotFound() {
        AQP_GetEsitoAQPTECHRestWs.GetEsitoRequest reqObj =
                new AQP_GetEsitoAQPTECHRestWs.GetEsitoRequest();
        reqObj.CaseNumber = 'TICKET_NOT_FOUND';
        reqObj.ESITO = 'KO';
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/GetEsitoAQPTECH';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(JSON.serialize(reqObj));
        RestResponse res = new RestResponse();
        RestContext.request = req;
        RestContext.response = res;
        Test.startTest();
        AQP_GetEsitoAQPTECHRestWs.post();
        Test.stopTest();
    }
}