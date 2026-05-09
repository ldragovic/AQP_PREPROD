public with sharing class AQP_PC_NexiOrderController {
    @AuraEnabled
    public static String fetchNexiOrder(String orderId) {
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint('https://xpaysandbox.nexigroup.com/api/phoenix-0.0/psp/api/v1/operations/' + orderId);
        request.setMethod('GET');
        request.setHeader('X-Api-Key', '2e570a58-9914-477a-9ede-35baff23a376');
        request.setHeader('Correlation-Id', '4935e818-38e0-11ed-a261-0242ac120002');

        try {
            HttpResponse response = http.send(request);
            System.debug(response.getBody());
            return response.getBody();
        } catch (Exception e) {
            throw new AuraHandledException('Errore durante la chiamata Nexi: ' + e.getMessage());
        }
    }
}