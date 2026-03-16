@istest
private with sharing class AQP_CheckOdVRFISUBatch_Test {
    @isTest
    static void shouldBatch() {
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_SINGOLARIZZAZIONI', 'https://aqp-sf-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io/api/elencoFascicoli?caseNumber=', '30000', 'GET', '6e23fca2c27a4415a78271d466094c06', 'E4e2B321A0FC4e65a1B033c9010901Be').buildAndSave();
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
            .withProcesso('Singolarizzazione')
            .withStatus('In Attesa')
            .buildAndSave();
        AQP_Config_Esito_GeoCall__c geo = new AQP_Config_Esito_GeoCall__c();
        geo.AQP_Processo__c = 'Singolarizzazione';
        insert geo;
        AQP_Appuntamento__c app = new AQP_Appuntamento__c();
        app.AQP_Case__c = caseLetturazione.Id;
        app.AQP_Configurazione_Esito_GeoCall__c = geo.Id;
        insert app;
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.AQP_CheckOdVRFISUBatch());
        Database.executeBatch(new AQP_CheckOdVRFISUBatch());
        Test.stopTest();
    }
}