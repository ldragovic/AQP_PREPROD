@RestResource(urlMapping='/pagopapaymentresult/*')
global with sharing class AQP_PC_PagoPaPaymentResultPost {
    // wrapper per JSON
    global class CallbackRequest {
        public String idTransazione;
        public String esito;
        public String faultCode;
        public String modelloPagamento;
    }

    @HttpPost
    global static void doPost() {
        String body = RestContext.request.requestBody.toString();
        CallbackRequest req = (CallbackRequest) JSON.deserialize(body, CallbackRequest.class);

        String runtimeBase = 'https://' + RestContext.request.headers.get('Host');
        String pagePath = getSitePrefix() + '/esitoPayment';

        System.debug('idTransazione: ' + req.idTransazione + ' esito: ' + req.esito + ' faultCode: ' + req.faultCode + ' modelloPagamento: ' + req.modelloPagamento);
        String qs =
            'idTransazione=' + url(req.idTransazione) +
            '&esito=' + url(req.esito) +
            '&faultCode=' + url(req.faultCode) +
            '&modelloPagamento=' + url(req.modelloPagamento);
        String redirectUrl = runtimeBase + pagePath + '?' + qs;

        RestContext.response.statusCode = 303;
        RestContext.response.addHeader('Location', redirectUrl);
    }

    private static String getSitePrefix() {
        String prefix = Site.getPathPrefix();
        if (String.isBlank(prefix) || prefix == '/') {
            return '';
        }

        if (!prefix.startsWith('/')) {
            prefix = '/' + prefix;
        }
        return prefix.endsWith('/') ? prefix.substring(0, prefix.length() - 1) : prefix;
    }

    private static String url(String s) {
        return EncodingUtil.urlEncode(s == null ? '' : s, 'UTF-8');
    }
}