@IsTest
private class AQP_RegistrazionePdRWSTest {
    @TestSetup
    static void setupData() {
        Account b = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('1234s56789').build();
        b.AQP_Business_Partner__c='33333';
        insert b;
        Account a = new AQP_TestDataFactory.AccountBuilder()
                .withName('Test Account')
                .withBusinessPartner('100666037599')
                .withContoContrattuale('200001108657')
                .build();
        a.ParentId=b.Id;
        insert a;
        AQP_Tassonomia__c tax = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Fattura Rateizzazione').withSommarioRichiesta('Rateizzazione').withSottoclasse('Fattura').withTipoRichiesta('Fatturazione').withName('Fatturazione - Fattura- Rateizzazione').buildAndSave();
        Case c = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.VOLTURA_RECORDTYPEID, tax.Id).withMacroCategoria('Fatturazione').withCategoria('Fattura').withSottoCategoria('Rateizzazione').build();
        c.AccountId=a.Id;
        c.AQP_BillingAccount__c=b.Id;
        c.AQP_Email_Ricontatto__c='pippo@gmail.com';
        Insert c;
        Fattura__c fattura1 = new Fattura__c(
                Case__c = c.Id,
                RecordTypeId = AQP_Constants.FATTURE_RATEIZZAZIONE_RECORDTYPEID,
                AQP_Numero_Fattura__c = 'FAT123',
                AQP_CheckedPDR__c = true
        );
        insert fattura1;
        Fattura__c fattura2 = new Fattura__c(
                Case__c = c.Id,
                RecordTypeId = AQP_Constants.PDR_RATEIZZAZIONE_RECORDTYPEID,
                AQP_Modello_PDR__c = 'PDR123',
                AQP_Numero_Rate__c = 5
        );
        insert fattura2;
        List<AQP_Integrazioni__c> settingsList = [SELECT Id FROM AQP_Integrazioni__c WHERE Name = 'AQP_RegistrazionePdR' LIMIT 1];
        if (settingsList.isEmpty()) {
            AQP_Integrazioni__c setting = new AQP_Integrazioni__c();
            setting.Name = 'AQP_RegistrazionePdR';
            setting.AQP_Path__c = 'https://dummy-endpoint.example.com/api';
            setting.AQP_Timeout__c = '6000';
            setting.AQP_Method__c = 'POST';
            setting.AQP_Client_Id__c = 'dummyClientId';
            setting.AQP_Client_Secret__c = 'dummyClientSecret';
            setting.isMock__c = true;
            insert setting;
        }else{
            settingsList[0].AQP_Path__c = 'https://dummy-endpoint.example.com/api';
            update settingsList[0];
        }
    }

    @IsTest
    static void testSendRegistrazionePdR_OK() {
        Case c = [SELECT Id FROM Case LIMIT 1];
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.AQP_RegistrazionePdRMockOK());
        Test.startTest();
        AQP_RegistrazionePdRWS.sendRegistrazionePdR(c.Id);
        Test.stopTest();
    }

    @IsTest
    static void testSendRegistrazionePdR_KO() {
        Case c = [SELECT Id FROM Case LIMIT 1];
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.AQP_RegistrazionePdRMockKO());
        Test.startTest();
        AQP_RegistrazionePdRWS.sendRegistrazionePdR(c.Id);
        Test.stopTest();
    }

    @IsTest
    static void testMissingRequiredFields() {
        Case c = [SELECT Id FROM Case LIMIT 1];
        delete [SELECT Id FROM Fattura__c];
        Test.startTest();
        AQP_RegistrazionePdRWS.sendRegistrazionePdR(c.Id);
        Test.stopTest();
    }
}