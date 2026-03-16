/**
 * Created by F.Irrissuto on 08/10/2024.
 */

@IsTest
private class AQP_IncassoMavPagamentoWSTest {
    @testSetup
    static void setupTestData() {
        AQP_Tassonomia__c taxNuovoAllaccio = AQP_TestSetupClass.createTassonomiaNuovoAllaccio();
        Case caseNuovoAllaccio = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(taxNuovoAllaccio.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), taxNuovoAllaccio.Id).withMacroCategoria('Contrattualistica').withCategoria('Nuova Somministrazione').withSottoCategoria('Nuovo Allaccio').withProcesso('NuovoAllaccio').build();
        insert caseNuovoAllaccio;
    }
    @isTest
    static void testPostSuccess() {
        List<Case> caseList = [SELECT Id,CaseNumber FROM cASE WHERE AQP_Processo__c='NuovoAllaccio'];
        if(!caseList.isEmpty()){
            String jsonRequest = '{"CaseNumber":"'+caseList[0].CaseNumber+'","NumDocumento":"DOC-001","Doc_Incasso":"INC-001","DataRegistrazione":"2023-10-08"}';
            RestRequest req = new RestRequest();
            req.requestBody = Blob.valueOf(jsonRequest);
            req.requestUri = '/IncassoMavAvvenuto';
            RestContext.request = req;
            AQP_IncassoMavPagamentoWS.InvoiceResponse response = AQP_IncassoMavPagamentoWS.post();
            System.assertEquals('OK', response.ESITO);
            System.assertEquals('200', response.CODESITO);
            System.assertEquals('L\'avvenuto pagamento è stato registrato sul ticket', response.MESSAGGIO);
            Case updatedCase = [SELECT AQP_Pagamento_avvenuto__c, AQP_Data_Registrazione_Pagamento__c, AQP_Numero_Documento_Pagamento__c, AQP_Documento_Incasso__c FROM Case WHERE Id = :caseList[0].Id];
            System.assert(updatedCase.AQP_Pagamento_avvenuto__c);
            System.assertEquals(Date.valueOf('2023-10-08'), updatedCase.AQP_Data_Registrazione_Pagamento__c);
            System.assertEquals('DOC-001', updatedCase.AQP_Numero_Documento_Pagamento__c);
            System.assertEquals('INC-001', updatedCase.AQP_Documento_Incasso__c);
        }
    }
    @isTest
    static void testPost_CaseNotFound() {
        String jsonRequest = '{"CaseNumber":"999999","NumDocumento":"DOC-002","Doc_Incasso":"INC-002","DataRegistrazione":"2023-10-08"}';
        RestRequest req = new RestRequest();
        req.requestBody = Blob.valueOf(jsonRequest);
        req.requestUri = '/IncassoMavAvvenuto';
        RestContext.request = req;
        AQP_IncassoMavPagamentoWS.InvoiceResponse response = AQP_IncassoMavPagamentoWS.post();
        System.assertEquals('KO', response.ESITO);
        System.assertEquals('401', response.CODESITO);
        System.assertEquals('Non è stato trovato nessun ticket con numero 999999', response.MESSAGGIO);
    }
}