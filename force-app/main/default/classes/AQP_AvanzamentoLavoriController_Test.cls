@isTest
private with sharing class AQP_AvanzamentoLavoriController_Test {
    @isTest
    static void shouldTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').withRecordType('AQP_Letturazione').buildAndSave();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').buildAndSave();
        Contract contr = new AQP_TestDataFactory.ContractBuilder(acc.Id).buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withBillingAccount(acc.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withContract(contr.Id).buildAndSave();
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_GetAvanzamentoLavori', 'https://aqp-sf-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io/api/elencoFascicoli?caseNumber=', '30000', 'GET', '6e23fca2c27a4415a78271d466094c06', 'E4e2B321A0FC4e65a1B033c9010901Be').buildAndSave();
        Test.startTest();
        Continuation continuationTest = (Continuation) AQP_AvanzamentoLavoriController.getAvanzamentoLavori(caseLetturazione.Id);
        String continuationLabel = 'asyncGetLavorazione';
        Test.setContinuationResponse(continuationLabel, new MockHttpResponseGenerator.AQP_AvanzamentoLavoriController().respond(new HTTPRequest()));
        AQP_AvanzamentoLavoriController.asyncGetLavorazione(new List<String>{ continuationLabel }, '');
        Test.stopTest();
    }
}