@isTest
private class AQP_ComunicazioneChiusuraHelperTest {
    @TestSetup
    static void setupTestData() {
        AQP_Tassonomia__c tax2 = AQP_TestSetupClass.createTassonomiaNuovoAllaccio();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').buildAndSave();
        vlocity_cmt__ServicePoint__c s = AQP_TestSetupClass.creaServicePoint();
        Case c = AQP_TestSetupClass.buildCaseConTassonomia(tax2);
        c.AQP_Service_Point__c = s.Id;
        c.AQP_BillingAccount__c = acc.Id;
        c.AQP_Data_richiesta__c = Date.today();
        insert c;
        System.runAs(new User(Id = UserInfo.getUserId())) {
            EmailTemplate et = new EmailTemplate();
            et.isActive = true;
            et.Name = 'Test Template';
            et.DeveloperName = 'Test_Template';
            et.TemplateType = 'text';
            et.Subject = '{!Case.CaseNumber} + {%%AQP_Tassonomia__r.Name%%}';
            et.FolderId = UserInfo.getUserId();
            et.Body = '{!Case.CaseNumber} + {%%AQP_Tassonomia__r.Name%%}';
            et.HtmlValue = '{!Case.CaseNumber} + {%%AQP_Tassonomia__r.Name%%}';

            insert et; //error in this line
        }
    }

    @isTest
    static void testReplaceAdditionalFields() {
        // setup
        Test.startTest();
        Case c = [SELECT id FROM Case LIMIT 1];
        c.Subject = 'Test Case Updated';
        update c;

        // execution
        String textToProcess = 'This is an {%%Description%%} email.';
        String replacedText = AQP_ComunicazioneChiusuraHelper.replaceAdditionalFields(textToProcess, c.Id);
        Test.stopTest();
    }

    @isTest
    static void testmergeTemplateFields() {
        // setup
        Test.startTest();
        Case c = [SELECT id FROM Case LIMIT 1];

        EmailTemplate template = [SELECT id FROM EmailTemplate LIMIT 1];

        string x = template.Id + '##' + 1 + '##' + c.Id;
        // execution
        List<string> listIds = new List<string>();
        listIds.add(x);
        AQP_ComunicazioneChiusuraHelper.mergeTemplateFields(listIds);
        Test.stopTest();
    }
}