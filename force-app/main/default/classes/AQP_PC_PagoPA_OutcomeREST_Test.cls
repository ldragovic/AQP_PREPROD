@IsTest
private class AQP_PC_PagoPA_OutcomeREST_Test {
    @IsTest
    static void testReceiveOutcome_missingIdTransazione_returns400() {
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/pagopa/outcome';
        req.httpMethod = 'POST';
        req.addParameter('esito', 'OK');

        RestResponse res = new RestResponse();
        RestContext.request = req;
        RestContext.response = res;

        Test.startTest();
        AQP_PC_PagoPA_OutcomeREST.receiveOutcome();
        Test.stopTest();

        System.assertEquals(400, RestContext.response.statusCode);
        System.assertEquals('Missing required parameter: idTransazione', RestContext.response.responseBody.toString());
    }

    @IsTest
    static void testReceiveOutcome_redirect303_withMergedAndEncodedParams() {
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/pagopa/outcome';
        req.httpMethod = 'POST';
        req.addParameter('idTransazione', 'PARAM_ID');
        req.addParameter('esito', 'PARAM_ESITO');

        req.requestBody = Blob.valueOf(
            'idTransazione=TRX+123' +
            '&esito=KO' +
            '&faultCode=ERR%2F01' +
            '&modelloPagamento=MP+2' +
            '&flagOnly' +
            '&bad=%ZZ' +
            '&=skip'
        );

        RestResponse res = new RestResponse();
        RestContext.request = req;
        RestContext.response = res;

        Test.startTest();
        AQP_PC_PagoPA_OutcomeREST.receiveOutcome();
        Test.stopTest();

        System.assertEquals(303, RestContext.response.statusCode);

        String location = RestContext.response.headers.get('Location');
        System.assertNotEquals(null, location);
        System.assert(location.contains('/esitoPayment?'));
        System.assert(location.contains('idTransazione=TRX+123') || location.contains('idTransazione=TRX%20123'));
        System.assert(location.contains('esito=KO'));
        System.assert(location.contains('faultCode=ERR%2F01'));
        System.assert(location.contains('modelloPagamento=MP+2') || location.contains('modelloPagamento=MP%202'));
    }
}