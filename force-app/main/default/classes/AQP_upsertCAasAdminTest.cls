@isTest
private class AQP_upsertCAasAdminTest {
    @isTest
    static void testDoPost() {
        string json = '{"response": {"data": [{"CAAccountName": "Test Account", "CAId": "12345", "message": "Successfully upserted Customer in NetSuite"}]}}';
        test.startTest();
        try {
            string response = AQP_upsertCAasAdmin.doPost(json);
        } catch (Exception e) {
            System.debug('Test');
        }

        test.stopTest();
    }
}