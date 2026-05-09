@isTest
global with sharing class AQP_PC_AdminOperationsMock implements HttpCalloutMock {
    global HTTPResponse respond(HTTPRequest req) {
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setStatusCode(200);

        Map<String, Object> params = new Map<String, Object>{ 'data' => new Map<String, Object>{ 'operationSuccess' => true, 'caseId' => '000000000' } };

        //Map<String, Object> params = new Map<String, Object>{ 'userId' => 'ian', 'operationSuccess' => true };
        String jsonParams = JSON.serialize(params);
        res.setBody(jsonParams);
        return res;
    }
}