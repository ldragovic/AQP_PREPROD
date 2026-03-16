@isTest
private class AQP_BatchInsTicketTest {
    @TestSetup
    static void makeData() {
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_SAP_BAPI_INS_TICKET', 'https://aqp-sf-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io/api/elencoFascicoli?caseNumber=', '30000', 'GET', '6e23fca2c27a4415a78271d466094c06', 'E4e2B321A0FC4e65a1B033c9010901Be').buildAndSave();
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').withinvioCaseSAP(true).buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withAbitato().withDataRichiesta(System.now()).withStep(2).buildAndSave();
    }

    @isTest
    public static void testAQP_BatchInsTicket_OK() {
        Test.startTest();
        DateTime now = DateTime.now();
        DateTime minutiAft = now.addMinutes(2);
        string formato = 0 + ' ' + minutiAft.minute() + ' ' + minutiAft.Hour() + ' ' + minutiAft.day() + ' ' + minutiAft.month() + ' ? ' + minutiAft.year();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.AQP_BatchInsTicket_OK());
        System.schedule('Sblocco Scheduled: ' + String.valueOf(Datetime.now()), formato, new AQP_BatchInsTicket());
        Test.stopTest();
    }

    @isTest
    public static void testAQP_BatchInsTicket_KO() {
        Test.startTest();
        DateTime now = DateTime.now();
        DateTime minutiAft = now.addMinutes(2);
        string formato = 0 + ' ' + minutiAft.minute() + ' ' + minutiAft.Hour() + ' ' + minutiAft.day() + ' ' + minutiAft.month() + ' ? ' + minutiAft.year();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.AQP_BatchInsTicket_KO());
        System.schedule('Sblocco Scheduled: ' + String.valueOf(Datetime.now()), formato, new AQP_BatchInsTicket());
        Test.stopTest();
    }
}