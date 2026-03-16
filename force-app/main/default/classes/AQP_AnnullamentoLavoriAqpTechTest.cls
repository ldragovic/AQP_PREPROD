/**
 * Created by A.Musto on 07/02/2024.
 */

@IsTest
private class AQP_AnnullamentoLavoriAqpTechTest {
    public class Request {
        public String Ticket_ID { get; set; }
        public String Motivo_Annullamento { get; set; }
    }
    @TestSetup
    static void setup(){
        // Creare un record di AQP_Integrazioni__c da utilizzare nei test
        AQP_Integrazioni__c integrazioneTest = new AQP_Integrazioni__c(
                Name = 'AQP_AnnullaLavori',
                AQP_Path__c = 'https://example.com/api',
                AQP_Method__c = 'POST',
                AQP_Client_Id__c = 'your_client_id',
                AQP_Client_Secret__c = 'your_client_secret'
        );
        insert integrazioneTest;
    }

    @isTest
    static void testSetAnnullamentoLavori() {
        // Creare un record di test per AQP_AnnullamentoLavoriAqpTech.Request
        Request reqTest = new Request();
        reqTest.Ticket_ID = '123';
        reqTest.Motivo_Annullamento = 'Test motivo annullamento';
        Test.startTest();
        // Mockare la chiamata HTTP
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockAnnullamentoLavoriAqpTech());

        // Chiamare il metodo da testare
        AQP_AnnullamentoLavoriAqpTech.Response response = AQP_AnnullamentoLavoriAqpTech.setAnnullamentoLavori(
                reqTest.Ticket_ID, reqTest.Motivo_Annullamento
        );
        Test.stopTest();
    }
}