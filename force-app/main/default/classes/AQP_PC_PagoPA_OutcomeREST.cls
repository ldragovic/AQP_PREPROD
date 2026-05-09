@RestResource(urlMapping='/pagopa/outcome')
global without sharing class AQP_PC_PagoPA_OutcomeREST {
    @HttpPost
    global static void receiveOutcome() {
        RestRequest request = RestContext.request;
        RestResponse response = RestContext.response;

        Map<String, String> formParams = getFormParams(request);
        String idTransazione = normalizeValue(formParams.get('idTransazione'));
        String esito = normalizeValue(formParams.get('esito'));
        String faultCode = normalizeValue(formParams.get('faultCode'));
        String modelloPagamento = normalizeValue(formParams.get('modelloPagamento'));

        if (String.isBlank(idTransazione)) {
            response.statusCode = 400;
            response.responseBody = Blob.valueOf('Missing required parameter: idTransazione');
            return;
        }

        String redirectPath = buildRedirectPath('/esitoPayment');
        String queryString =
            'idTransazione=' + url(idTransazione) +
            '&esito=' + url(esito) +
            '&faultCode=' + url(faultCode) +
            '&modelloPagamento=' + url(modelloPagamento);

        response.statusCode = 303;
        response.addHeader('Location', redirectPath + '?' + queryString);
    }

    private static Map<String, String> getFormParams(RestRequest request) {
        Map<String, String> result = new Map<String, String>();

        if (request != null && request.params != null) {
            for (String key : request.params.keySet()) {
                result.put(key, request.params.get(key));
            }
        }

        if (request != null && request.requestBody != null) {
            String rawBody = request.requestBody.toString();
            if (!String.isBlank(rawBody)) {
                result.putAll(parseFormUrlEncoded(rawBody));
            }
        }

        return result;
    }

    private static Map<String, String> parseFormUrlEncoded(String body) {
        Map<String, String> result = new Map<String, String>();
        for (String pair : body.split('&')) {
            if (String.isBlank(pair)) {
                continue;
            }

            Integer separatorIndex = pair.indexOf('=');
            String rawKey = separatorIndex >= 0 ? pair.substring(0, separatorIndex) : pair;
            String rawValue = separatorIndex >= 0 ? pair.substring(separatorIndex + 1) : '';
            String key = decodeFormComponent(rawKey);

            if (String.isBlank(key)) {
                continue;
            }

            result.put(key, decodeFormComponent(rawValue));
        }
        return result;
    }

    private static String decodeFormComponent(String value) {
        String normalizedValue = value == null ? '' : value.replace('+', '%20');
        try {
            return EncodingUtil.urlDecode(normalizedValue, 'UTF-8');
        } catch (Exception ex) {
            return value == null ? '' : value;
        }
    }

    private static String buildRedirectPath(String relativePath) {
        String sitePrefix = Site.getPathPrefix();
        if (String.isBlank(sitePrefix) || sitePrefix == '/') {
            sitePrefix = '';
        } else {
            if (!sitePrefix.startsWith('/')) {
                sitePrefix = '/' + sitePrefix;
            }
            if (sitePrefix.endsWith('/')) {
                sitePrefix = sitePrefix.substring(0, sitePrefix.length() - 1);
            }
        }

        String normalizedRelativePath = String.isBlank(relativePath) ? '/' : relativePath;
        if (!normalizedRelativePath.startsWith('/')) {
            normalizedRelativePath = '/' + normalizedRelativePath;
        }

        return sitePrefix + normalizedRelativePath;
    }

    private static String normalizeValue(String value) {
        return value == null ? '' : value;
    }

    private static String url(String value) {
        return EncodingUtil.urlEncode(value == null ? '' : value, 'UTF-8');
    }
}