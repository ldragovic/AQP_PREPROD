@IsTest
private class AQP_CambioStatoPreventivoWSTest {
    @testSetup
    static void setupTestData() {
        AQP_Tassonomia__c taxNuovoAllaccio = AQP_TestSetupClass.createTassonomiaNuovoAllaccio();
        Case caseNuovoAllaccio = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(taxNuovoAllaccio.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), taxNuovoAllaccio.Id).withMacroCategoria('Contrattualistica').withCategoria('Nuova Somministrazione').withSottoCategoria('Nuovo Allaccio').withProcesso('NuovoAllaccio').build();
        insert caseNuovoAllaccio;
    }

    @isTest
    static void testPost() {
        List<Case> caseList = [SELECT Id,CaseNumber FROM cASE WHERE AQP_Processo__c='NuovoAllaccio'];
        if(!caseList.isEmpty()){
            String jsonRequest = '{"CaseNumber":"'+caseList[0].CaseNumber+'","StatoPrev":"INGA","NumPreventivo":"001"}';
            RestRequest req = new RestRequest();
            req.requestBody = Blob.valueOf(jsonRequest);
            req.requestUri = '/CambioStatoPreventivoInga';
            RestContext.request = req;
            AQP_CambioStatoPreventivoWS.PreventivoResponse response = AQP_CambioStatoPreventivoWS.post();
            System.assertEquals('OK', response.ESITO);
            System.assertEquals('200', response.CODESITO);
            System.assertEquals('Il ticket è stato aggiornato correttamente con stato Preventivo: INGA', response.MESSAGGIO);

            // Verifica che il caso sia stato aggiornato
            Case updatedCase = [SELECT AQP_Numero_Preventivo__c, AQP_Stato_Preventivo__c FROM Case WHERE Id = :caseList[0].Id];
            System.assertEquals('001', updatedCase.AQP_Numero_Preventivo__c);
            System.assertEquals('INGA', updatedCase.AQP_Stato_Preventivo__c);
        }
    }
    @isTest
    static void testPost_CaseNotFound() {
        String jsonRequest = '{"CaseNumber":"999999","StatoPrev":"Nuovo Stato","NumPreventivo":"PN-002"}';
        RestRequest req = new RestRequest();
        req.requestBody = Blob.valueOf(jsonRequest);
        req.requestUri = '/CambioStatoPreventivoInga';
        RestContext.request = req;
        AQP_CambioStatoPreventivoWS.PreventivoResponse response = AQP_CambioStatoPreventivoWS.post();
        System.assertEquals('KO', response.ESITO);
        System.assertEquals('401', response.CODESITO);
        System.assertEquals('Errore: Nessun ticket trovato con CaseNumber: 999999', response.MESSAGGIO);
    }
}