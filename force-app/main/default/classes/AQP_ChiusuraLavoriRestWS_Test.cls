@IsTest
private class AQP_ChiusuraLavoriRestWS_Test {
    @testSetup
    static void setupTestData() {
        AQP_Tassonomia__c taxNuovoAllaccio = AQP_TestSetupClass.createTassonomiaNuovoAllaccio();
        Case caseNuovoAllaccio = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(taxNuovoAllaccio.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), taxNuovoAllaccio.Id).withMacroCategoria('Contrattualistica').withCategoria('Nuova Somministrazione').withSottoCategoria('Nuovo Allaccio').withProcesso('NuovoAllaccio').build();
        vlocity_cmt__ServicePoint__c s = AQP_TestSetupClass.creaServicePoint();
        caseNuovoAllaccio.AQP_Service_Point__c=s.Id;
        insert caseNuovoAllaccio;
    }
    @isTest
    static void testPostSuccess() {
        List<Case> caseList = [SELECT Id,CaseNumber FROM Case WHERE AQP_Processo__c='NuovoAllaccio' LIMIT 1];
        If(!caseList.isEmpty()){
            AQP_ChiusuraLavoriRestWs.ChiusuraRequest request = new AQP_ChiusuraLavoriRestWs.ChiusuraRequest();
            request.TicketNumber = caseList[0].CaseNumber;
            request.NumeroPreventivo = 'PREV123';
            request.NumeroFatturaSALDO = 'FATT123;2024-10-08';
            AQP_ChiusuraLavoriRestWs.ImpiantoFiglio impFiglio = new AQP_ChiusuraLavoriRestWs.ImpiantoFiglio();
            impFiglio.Cod_Impianto='001';
            impFiglio.ID_UbicazioneOggAllac='Id1';
            List<AQP_ChiusuraLavoriRestWs.ImpiantoFiglio> impFigliList = new List<AQP_ChiusuraLavoriRestWs.ImpiantoFiglio>();
            impFigliList.add(impFiglio);
            request.Impianti_figli = impFigliList;
            RestRequest req = new RestRequest();
            req.requestBody = Blob.valueOf(JSON.serialize(request));
            RestContext.request = req;
            AQP_ChiusuraLavoriRestWs.ChiusuraResponse response = AQP_ChiusuraLavoriRestWs.post();
            System.assertEquals('OK', response.ESITO);
            System.assertEquals('200', response.CODESITO);
            System.assertEquals('Operazione effettuata correttamente.', response.MESSAGGIO);
        }
    }
}