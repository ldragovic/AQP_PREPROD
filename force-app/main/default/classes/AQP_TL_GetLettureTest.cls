@IsTest
private class AQP_TL_GetLettureTest {
    private class GetLettureMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            String mockJson = '{'+
                    '"Status":"OK",'+
                    '"isNowInAlarm":true,'+
                    '"readings":[{'+
                    '"Reading":"12345",'+
                    '"meterSerialNumber":"MTR001",'+
                    '"Ciu":"CIU1",'+
                    '"waterSystemCode":"WS1",'+
                    '"contractCode":"C123",'+
                    '"clientCode":"CL001",'+
                    '"clientName":"Mario Rossi",'+
                    '"readingDate":"2024-09-01",'+
                    '"readingType":"AUT",'+
                    '"readingTypeDesc":"Automatico",'+
                    '"readingTypeSAP":"R1",'+
                    '"categoryTypeSAP":"CAT1",'+
                    '"acquisitionMode":"Remote",'+
                    '"isInAlarm":false,'+
                    '"photos":[{'+
                    '"Name":"foto1.jpg",'+
                    '"Photo":"YmFzZTY0X2RhdGE="' + // fake base64
                    '}]'+
                    '}]'+
                    '}';

            res.setBody(mockJson);
            return res;
        }
    }
    @IsTest
    static void testCallGetLetture_Success() {
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').buildAndSave();
        Contract ctr = new AQP_TestDataFactory.ContractBuilder(acc.Id).buildAndSave();
        AQP_Integrazioni__c integ = new AQP_Integrazioni__c(
                Name = 'AQP_TL_GetLettura',
                AQP_Path__c = 'https://mock.endpoint',
                AQP_Timeout__c = '5000',
                AQP_Method__c = 'POST',
                isMock__c = true,
                MockEndpoint__c = 'https://mock.endpoint',
                mockResponseName__c = 'default'
        );
        insert integ;
        Test.setMock(HttpCalloutMock.class, new GetLettureMock());
        Test.startTest();
        AQP_TL_GetLetture.getLettureOutput result =
                AQP_TL_GetLetture.callGetLetture(ctr.Id, '01-09-2024', '02-09-2024', 'R1');
        Test.stopTest();
        System.assertEquals('OK', result.Status);
        System.assertEquals(true, result.isNowInAlarm);
        System.assertNotEquals(null, result.readings);
        System.assertEquals(1, result.readings.size());
        AQP_TL_GetLetture.getLettureReadingsOutput r = result.readings[0];
        System.assertEquals('12345', r.Reading);
        System.assertEquals('MTR001', r.meterSerialNumber);
        System.assertEquals('CIU1', r.Ciu);
        System.assertEquals('WS1', r.waterSystemCode);
        System.assertEquals('C123', r.contractCode);
        System.assertEquals('CL001', r.clientCode);
        System.assertEquals('Mario Rossi', r.clientName);
        System.assertEquals('2024-09-01', r.readingDate);
        System.assertEquals('AUT', r.readingType);
        System.assertEquals('Automatico', r.readingTypeDesc);
        System.assertEquals('R1', r.readingTypeSAP);
        System.assertEquals('CAT1', r.categoryTypeSAP);
        System.assertEquals('Remote', r.acquisitionMode);
        System.assertEquals(false, r.isInAlarm);
        System.assertEquals(1, r.photos.size());
        System.assertEquals('foto1.jpg', r.photos[0].Name);
        System.assertEquals('YmFzZTY0X2RhdGE=', r.photos[0].Photo);
    }

    @IsTest
    static void testCallGetLetture_Exception() {
        Test.startTest();
        AQP_TL_GetLetture.getLettureOutput result =
                AQP_TL_GetLetture.callGetLetture('fakeId', null, null, null);
        Test.stopTest();
        System.assertEquals('KO', result.error.code);
        System.assert(result.error.message.contains('List has no rows'), 'Errore atteso su contract mancante');
        System.assertEquals('Si è verificato un errore con i sistemi richiamati.', result.error.details);
    }
}