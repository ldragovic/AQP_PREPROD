public with sharing class AQP_PC_NexiPaymentController {
    @AuraEnabled
    public static String processNexiPayment(String amount, String orderId, String resultUrl, String cancelUrl) {
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint(Label.AQP_NexiPayment);
        request.setMethod('POST');
        request.setHeader('Content-Type', 'application/json');
        request.setHeader('X-Api-Key', '2e570a58-9914-477a-9ede-35baff23a376');
        request.setHeader('Correlation-Id', '4935e818-38e0-11ed-a261-0242ac120002');
        System.debug('Amount from frontend: ' + amount);
        System.debug('OrderId from frontend: ' + orderId);
        Integer amountFix = Integer.valueOf(amount.remove('.'));
        System.debug('AmountFix from frontend: ' + amountFix);
        Map<String, Object> payload = new Map<String, Object>();
        Map<String, Object> order = new Map<String, Object>();
        order.put('orderId', orderId);
        order.put('amount', amountFix);
        order.put('currency', 'EUR');
        order.put('description', 'Pagamento Fatture - AQP');

        Map<String, Object> session = new Map<String, Object>();
        session.put('actionType', 'PAY');
        session.put('amount', amountFix);
        session.put('language', 'ita');
        session.put('resultUrl', normalizeUrl(resultUrl, '/esitoPayment'));
        session.put('cancelUrl', normalizeUrl(cancelUrl, '/cancelPayment'));

        payload.put('order', order);
        payload.put('paymentSession', session);

        request.setBody(JSON.serialize(payload));
        String body = JSON.serialize(payload);
        system.debug('CHIAMO NEXI --> ' + body);

        try {
            HttpResponse response = http.send(request);
            return response.getBody();
        } catch (Exception ex) {
            throw new AuraHandledException('Errore durante la richiesta Nexi: ' + ex.getMessage());
        }
    }

    private static String normalizeUrl(String candidateUrl, String fallbackPath) {
        if (!String.isBlank(candidateUrl) && candidateUrl.startsWith('http')) {
            return candidateUrl;
        }

        String baseUrl = Site.getDomain();
        String sitePrefix = getSitePrefix();
        return baseUrl + sitePrefix + fallbackPath;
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
}