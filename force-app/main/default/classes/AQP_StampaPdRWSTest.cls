@IsTest
private class AQP_StampaPdRWSTest {
    @TestSetup
    static void setupData() {
        Account b = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('1234s56789').build();
        b.AQP_Business_Partner__c = '33333';
        insert b;
        Account a = new AQP_TestDataFactory.AccountBuilder()
                .withName('Test Account')
                .withBusinessPartner('100666037599')
                .withContoContrattuale('200001108657')
                .build();
        a.ParentId = b.Id;
        insert a;
        AQP_Tassonomia__c tax = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Fattura Rateizzazione').withSommarioRichiesta('Rateizzazione').withSottoclasse('Fattura').withTipoRichiesta('Fatturazione').withName('Fatturazione - Fattura- Rateizzazione').buildAndSave();
        Case c = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.VOLTURA_RECORDTYPEID, tax.Id).withMacroCategoria('Fatturazione').withCategoria('Fattura').withSottoCategoria('Rateizzazione').build();
        c.AccountId = a.Id;
        c.AQP_BillingAccount__c = b.Id;
        c.AQP_Email_Ricontatto__c = 'pippo@gmail.com';
        c.AQP_Numero_Piano_Rata_Testo__c='1223';
        insert c;
        List<AQP_Integrazioni__c> settingsList = [SELECT Id FROM AQP_Integrazioni__c WHERE Name = 'AQP_StampaPdR' LIMIT 1];
        if (settingsList.isEmpty()) {
            AQP_Integrazioni__c setting = new AQP_Integrazioni__c();
            setting.Name = 'AQP_StampaPdR';
            setting.AQP_Path__c = 'https://dummy-endpoint.example.com/api';
            setting.AQP_Timeout__c = '6000';
            setting.AQP_Method__c = 'POST';
            setting.AQP_Client_Id__c = 'dummyClientId';
            setting.AQP_Client_Secret__c = 'dummyClientSecret';
            setting.isMock__c = true;
            insert setting;
        } else {
            settingsList[0].AQP_Path__c = 'https://dummy-endpoint.example.com/api';
            update settingsList[0];
        }
    }

    @IsTest
    static void testSendStampaPdR_OK() {
        Case c = [SELECT Id FROM Case LIMIT 1];
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.AQP_StampaPdRMockOK());
        Test.startTest();
        AQP_StampaPdRWS.sendStampaPdR(c.Id);
        Test.stopTest();
    }

    @IsTest
    static void testSendStampaPdR_KO() {
        Case c = [SELECT Id FROM Case LIMIT 1];
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.AQP_StampaPdRMockKO());
        Test.startTest();
        AQP_StampaPdRWS.sendStampaPdR(c.Id);
        Test.stopTest();
    }

    @IsTest
    static void testMissingRequiredFields() {
        Case c = [SELECT Id FROM Case LIMIT 1];
        c.AQP_Numero_Piano_Rate__c=null;
        update c;
        Test.startTest();
        AQP_StampaPdRWS.sendStampaPdR(c.Id);
        Test.stopTest();
    }


}