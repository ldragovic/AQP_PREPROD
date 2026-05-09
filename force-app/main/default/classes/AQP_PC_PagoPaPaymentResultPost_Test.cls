@IsTest
private class AQP_PC_PagoPaPaymentResultPost_Test {
    @IsTest
    static void testDoPost_sets302_andLocationHeader() {
        RestRequest req = new RestRequest();
        req.httpMethod = 'POST';
        req.addHeader('Host', 'example.my.site.com');
        req.requestBody = Blob.valueOf('{"idTransazione":"T1","esito":"OK","faultCode":"","modelloPagamento":"M1"}');

        RestResponse res = new RestResponse();
        RestContext.request = req;
        RestContext.response = res;

        Test.startTest();
        AQP_PC_PagoPaPaymentResultPost.doPost();
        Test.stopTest();

        String location = RestContext.response.headers.get('Location');
        System.assertEquals(303, RestContext.response.statusCode);
        System.assertNotEquals(null, location);
        System.assert(location.contains('https://example.my.site.com'));
        System.assert(location.contains('/esitoPayment'));
        System.assert(location.contains('idTransazione=T1'));
        System.assert(location.contains('esito=OK'));
        System.assert(location.contains('faultCode='));
        System.assert(location.contains('modelloPagamento=M1'));
    }
}