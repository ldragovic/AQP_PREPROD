public without sharing class AQP_PC_PagoPaBridgeController {
    public PageReference handleReturn() {
        Map<String, String> params = ApexPages.currentPage().getParameters();

        String host = ApexPages.currentPage().getHeaders().get('Host');
        String protocol = 'https://';
        String targetPath = protocol + host + '/esitoPayment';
        String query =
            'idTransazione=' + url(params.get('idTransazione')) +
            '&esito=' + url(params.get('esito')) +
            '&faultCode=' + url(params.get('faultCode')) +
            '&modelloPagamento=' + url(params.get('modelloPagamento'));

        PageReference destination = new PageReference(targetPath + '?' + query);
        destination.setRedirect(true);
        return destination;
    }

    private static String url(String value) {
        return EncodingUtil.urlEncode(value == null ? '' : value, 'UTF-8');
    }
}