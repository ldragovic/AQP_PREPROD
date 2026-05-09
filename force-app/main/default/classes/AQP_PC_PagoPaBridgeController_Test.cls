@IsTest
private class AQP_PC_PagoPaBridgeController_Test {
    @IsTest
    static void handleReturn_buildsRedirectWithParams() {
        PageReference pageRef = Page.AQP_PagoPaBridge;
        Test.setCurrentPage(pageRef);

        ApexPages.currentPage().getParameters().put('idTransazione', 'TX-001');
        ApexPages.currentPage().getParameters().put('esito', 'OK');
        ApexPages.currentPage().getParameters().put('faultCode', '');
        ApexPages.currentPage().getParameters().put('modelloPagamento', 'CARDS');

        Test.startTest();
        PageReference destination = new AQP_PC_PagoPaBridgeController().handleReturn();
        Test.stopTest();

        System.assertNotEquals(null, destination, 'Il redirect deve essere valorizzato');
        String url = destination.getUrl();
        System.assert(url.contains('/esitoPayment?'));
        System.assert(url.contains('idTransazione=TX-001'));
        System.assert(url.contains('esito=OK'));
        System.assert(url.contains('modelloPagamento=CARDS'));
    }
}