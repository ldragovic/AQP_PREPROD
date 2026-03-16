@isTest
private class AQP_deleteUbicazioniAsAdminTest {

@isTest
    private static void testDoPost() {
        // Get User
        List<String> ubIds = new List<String>();
        
        // Create AQP_Ubicazione_Impianto__c records
        for(Integer i = 0; i < 3; i++){
            AQP_Ubicazione_Impianto__c ub = new AQP_Ubicazione_Impianto__c();
            insert ub;
            ubIds.add(ub.Id);
        }
        
        String jsonString = JSON.serialize(ubIds);
        
        test.startTest();
        String result = AQP_deleteUbicazioniAsAdmin.doPost(ubIds);
        test.stopTest();
            
    }
}