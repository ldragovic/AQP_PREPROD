@isTest
private with sharing class AQP_BAPI_INS_TICKET_ACS_Test {
    @isTest
    static void shouldTestOK() {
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
            .withAbitato()
            .withDataRichiesta(System.now())
            .buildAndSave();
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_BAPI_INS_TICKET_ACS', 'https://aqp-sf-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io/api/elencoFascicoli?caseNumber=', '30000', 'GET', '6e23fca2c27a4415a78271d466094c06', 'E4e2B321A0FC4e65a1B033c9010901Be').buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.AQP_BAPI_INS_TICKET_ACS_OK());
        AQP_BAPI_INS_TICKET_ACS.createRequestInsTicketACS(caseLetturazione.Id);
        Test.stopTest();
    }

    @isTest
    static void shouldTestKO() {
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
            .withAbitato()
            .withDataRichiesta(System.now())
            .buildAndSave();
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_BAPI_INS_TICKET_ACS', 'https://aqp-sf-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io/api/elencoFascicoli?caseNumber=', '30000', 'GET', '6e23fca2c27a4415a78271d466094c06', 'E4e2B321A0FC4e65a1B033c9010901Be').buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.AQP_BAPI_INS_TICKET_ACS_KO());
        AQP_BAPI_INS_TICKET_ACS.createRequestInsTicketACS(caseLetturazione.Id);
        Test.stopTest();
    }

    @isTest
    static void shouldTestEmpty() {
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.AQP_BAPI_INS_TICKET_ACS_OK());
        AQP_BAPI_INS_TICKET_ACS.createRequestInsTicketACS(null);
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_BAPI_INS_TICKET_ACS', 'https://aqp-sf-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io/api/elencoFascicoli?caseNumber=', '30000', 'GET', '6e23fca2c27a4415a78271d466094c06', 'E4e2B321A0FC4e65a1B033c9010901Be').buildAndSave();
        AQP_BAPI_INS_TICKET_ACS.createRequestInsTicketACS(null);
        Test.stopTest();
    }
}