@IsTest
private class AQP_PagoPA_servicesSiaEuTest {
    private class PaInviaCarrelloPosizioniMock implements WebServiceMock {
        public void doInvoke(
            Object stub,
            Object request,
            Map<String, Object> response,
            String endpoint,
            String soapAction,
            String requestName,
            String responseNamespace,
            String responseName,
            String responseType
        ) {
            System.assertNotEquals(null, stub);
            System.assertNotEquals(null, request);
            System.assertNotEquals(null, response);
            System.assert(endpoint != null && endpoint.contains('paInviaCarrelloPosizioni'));

            AQP_PagoPA_servicesSiaEu.paInviaCarrelloPosizioniOutputType output =
                new AQP_PagoPA_servicesSiaEu.paInviaCarrelloPosizioniOutputType();
            output.esito = 'OK';
            output.idTransazione = 'TRX-001';
            output.url = 'https://test.local/esito';
            output.iuvLista = new List<AQP_PagoPA_servicesSiaEu.iuvListaType>();

            AQP_PagoPA_servicesSiaEu.iuvListaType iuv = new AQP_PagoPA_servicesSiaEu.iuvListaType();
            iuv.identificativoUnivocoVersamento = 'IUV-001';
            output.iuvLista.add(iuv);

            AQP_PagoPA_servicesSiaEu.paInviaCarrelloPosizioniResponse wsResponse =
                new AQP_PagoPA_servicesSiaEu.paInviaCarrelloPosizioniResponse();
            wsResponse.paInviaCarrelloPosizioniOutput = output;

            response.put('response_x', wsResponse);
        }
    }

    @IsTest
    static void test_paInviaCarrelloPosizioni_success_withMock() {
        AQP_PagoPA_servicesSiaEu.PaInviaCarrelloPosizioniPort port =
            new AQP_PagoPA_servicesSiaEu.PaInviaCarrelloPosizioniPort();

        AQP_PagoPA_servicesSiaEuHead.paInviaCarrelloPosizioniHeader_element header =
            new AQP_PagoPA_servicesSiaEuHead.paInviaCarrelloPosizioniHeader_element();
        header.user_x = 'user';
        header.password = 'pwd';
        header.abiCode = '03069';
        port.header = header;

        AQP_PagoPA_servicesSiaEu.documentoMBDType documento =
            new AQP_PagoPA_servicesSiaEu.documentoMBDType();
        documento.base64 = EncodingUtil.base64Encode(Blob.valueOf('pdf'));
        documento.hash = 'HASH';

        AQP_PagoPA_servicesSiaEu.marcaBolloDigitaleType bollo =
            new AQP_PagoPA_servicesSiaEu.marcaBolloDigitaleType();
        bollo.documento = documento;

        AQP_PagoPA_servicesSiaEu.datiSingoloVersamentoListaType singolo =
            new AQP_PagoPA_servicesSiaEu.datiSingoloVersamentoListaType();
        singolo.marcaBolloDigitale = bollo;
        singolo.importoSingoloVersamento = 10;
        singolo.commissioniCaricoPa = 0;
        singolo.causaleVersamento = 'Test causale';

        AQP_PagoPA_servicesSiaEu.paInviaCarrelloPosizioniListaType posizione =
            new AQP_PagoPA_servicesSiaEu.paInviaCarrelloPosizioniListaType();
        posizione.spontaneo = 'N';
        posizione.identificativoBeneficiario = '01234567890';
        posizione.tipoIdPagatore = 'F';
        posizione.identificativoPagatore = 'RSSMRA80A01H501U';
        posizione.importoPagamento = 10;
        posizione.tipoFirmaRicevuta = '0';
        posizione.datiSingoloVersamento = new List<AQP_PagoPA_servicesSiaEu.datiSingoloVersamentoListaType>{ singolo };

        Test.setMock(WebServiceMock.class, new PaInviaCarrelloPosizioniMock());

        Test.startTest();
        AQP_PagoPA_servicesSiaEu.paInviaCarrelloPosizioniOutputType result =
            port.paInviaCarrelloPosizioni(
                new List<AQP_PagoPA_servicesSiaEu.paInviaCarrelloPosizioniListaType>{ posizione }
            );
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals('OK', result.esito);
        System.assertEquals('TRX-001', result.idTransazione);
        System.assertEquals('https://test.local/esito', result.url);
        System.assertEquals(1, result.iuvLista.size());
        System.assertEquals('IUV-001', result.iuvLista[0].identificativoUnivocoVersamento);
    }

    @IsTest
    static void test_innerTypes_basicAssignment() {
        AQP_PagoPA_servicesSiaEu.paInviaCarrelloPosizioniOutputType output =
            new AQP_PagoPA_servicesSiaEu.paInviaCarrelloPosizioniOutputType();
        output.esito = 'KO';
        output.codiceErrore = 'E001';
        output.descrizione = 'Errore tecnico';

        AQP_PagoPA_servicesSiaEu.paInviaCarrelloPosizioniResponse response =
            new AQP_PagoPA_servicesSiaEu.paInviaCarrelloPosizioniResponse();
        response.paInviaCarrelloPosizioniOutput = output;

        System.assertEquals('KO', response.paInviaCarrelloPosizioniOutput.esito);
        System.assertEquals('E001', response.paInviaCarrelloPosizioniOutput.codiceErrore);
        System.assertEquals('Errore tecnico', response.paInviaCarrelloPosizioniOutput.descrizione);
    }
}