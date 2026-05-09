@IsTest
private class AQP_TL_GetAllarmiTest {
    private class GetAllarmiMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            String mockJson = '{'+
                    '"status":"OK",'+
                    '"allarms":[{'+
                    '"alarmId":"A1",'+
                    '"alarmTypeId":"T1",'+
                    '"alarmTypeDesc":"Descrizione allarme",'+
                    '"measureGroupId":"MG1",'+
                    '"alarmStatus":"Open",'+
                    '"severity":"High",'+
                    '"sourceTypeId":"SRC1",'+
                    '"note":"Nota test",'+
                    '"ciu":"CIU1",'+
                    '"waterSystemCode":"WS1",'+
                    '"openDate":"2024-09-01",'+
                    '"closeDate":"2024-09-02"'+
                    '}]'+
                    '}';

            res.setBody(mockJson);
            return res;
        }
    }
    @IsTest
    static void testCallGetAllarmi_Success() {
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').buildAndSave();
        Contract ctr = new AQP_TestDataFactory.ContractBuilder(acc.Id).buildAndSave();
        AQP_Integrazioni__c integ = new AQP_Integrazioni__c(
                Name = 'AQP_TL_GetAllarmi',
                AQP_Path__c = 'https://mock.endpoint',
                AQP_Timeout__c = '5000',
                AQP_Method__c = 'POST',
                isMock__c = true,
                MockEndpoint__c = 'https://mock.endpoint',
                mockResponseName__c = 'default'
        );
        insert integ;
        Test.setMock(HttpCalloutMock.class, new GetAllarmiMock());
        Test.startTest();
        AQP_TL_GetAllarmi.getAllarmiOutput result =
                AQP_TL_GetAllarmi.callGetAllarmi(ctr.Id, '01-09-2024', '02-09-2024');
        Test.stopTest();
        System.assertEquals('OK', result.status);
        System.assertNotEquals(null, result.allarms);
        System.assertEquals(1, result.allarms.size());
        AQP_TL_GetAllarmi.getAllarmiAlarmOutput a = result.allarms[0];
        System.assertEquals('A1', a.alarmId);
        System.assertEquals('T1', a.alarmTypeId);
        System.assertEquals('Descrizione allarme', a.alarmTypeDesc);
        System.assertEquals('MG1', a.measureGroupId);
        System.assertEquals('Open', a.alarmStatus);
        System.assertEquals('High', a.severity);
        System.assertEquals('SRC1', a.sourceTypeId);
        System.assertEquals('Nota test', a.note);
        System.assertEquals('CIU1', a.ciu);
        System.assertEquals('WS1', a.waterSystemCode);
        System.assertEquals('2024-09-01', a.openDate);
        System.assertEquals('2024-09-02', a.closeDate);
    }

    @IsTest
    static void testCallGetAllarmi_Exception() {
        Test.startTest();
        AQP_TL_GetAllarmi.getAllarmiOutput result =
                AQP_TL_GetAllarmi.callGetAllarmi('fakeId', null, null);
        Test.stopTest();
        System.assertEquals('KO', result.error.code);
        System.assert(result.error.message.contains('List has no rows'), 'Errore atteso su contract mancante');
        System.assertEquals('Si è verificato un errore con i sistemi richiamati.', result.error.details);
    }
}