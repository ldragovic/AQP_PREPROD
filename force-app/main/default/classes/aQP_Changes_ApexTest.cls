@isTest
private class aQP_Changes_ApexTest {

@TestSetup
    static void setupTestData() {
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaInnovazione();       
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').buildAndSave();
        vlocity_cmt__ServicePoint__c s = AQP_TestSetupClass.creaServicePoint(); 
        Case c = AQP_TestSetupClass.buildCaseConTassonomia(tax);  
        c.AQP_Service_Point__c = s.Id;
        c.AQP_BillingAccount__c  = acc.Id;
        c.AQP_Data_richiesta__c = Date.today();
        insert c;
        AQP_Appuntamento__c app = AQP_TestSetupClass.creaAppuntamento(c.Id,'RISERVATO');
        app.AQP_Id_Appuntamento__c = '12412';
        insert app; 
    } 

@isTest
    private static void testGetIndirizzi(){
        Map<String,String> indirizziMap;
        Case c = [Select id from Case limit 1];
        Test.startTest();
        indirizziMap = aQP_Changes_Apex.getIndirizzi(new List<String>{'VEC - 000553','VEC - 000554','VEC - 000668','VEC - 000746'});
        aQP_Changes_Apex.getEsitoGeoCall(c.Id);
        Test.stopTest();
    }
}