public with sharing class AQP_PC_AdminOperationsClient {
    public class InputPayload {
        public String methodName;
        public Map<String, Object> params;
    }
    public class OutputPayload {
        public Boolean success;
        public String message;
        public Object data;
    }
    
    // Esegue la callout verso l'endpoint REST dell'org
    public static Map<String, Object> call(String methodName, Map<String, Object> params) {
        HttpRequest req = new HttpRequest();
        // Named Credential + path dell’endpoint REST
        req.setEndpoint('callout:AQP_DevNamedCredential/services/apexrest/PCAdminOperations');
        req.setMethod('POST');
        //START 01/12/2025 AM - U110
        /*req.setTimeout(20000);*/
        req.setTimeout(60000);
        //END 01/12/2025 AM - U110
        req.setHeader('Content-Type', 'application/json');
        
        InputPayload p = new InputPayload();
        p.methodName = methodName;
        p.params = params;
        req.setBody(JSON.serialize(p));
        
        System.debug('BODYRAF: ' + req.getBody());
        Http http = new Http();
        HTTPResponse res = http.send(req);
        
        Integer sc = res.getStatusCode();
        if (sc >= 200 && sc < 300) {
            Object rootParsed = JSON.deserializeUntyped(res.getBody());
            rootParsed = JSON.deserializeUntyped((String) rootParsed);
            Map<String, Object> respReturn = (Map<String, Object>) rootParsed;
            System.debug('RESPRAF: ' + res.getBody());
            System.debug('RESPRAFPARSED: ' + respReturn);
            return respReturn;
        }
        throw new CalloutException('PCAdminOperations call failed: ' + res.getStatus() + ' | body=' + res.getBody());
    }
}