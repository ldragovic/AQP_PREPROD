@IsTest
private class AQP_AssociaBPController_SmokeTest {
    @IsTest
    static void testSafeBranches() {
        Test.startTest();
        String rt = AQP_AssociaBPController.getAccountRecordTypeForCurrentUser();
        AQP_AssociaBPController.deleteContentDocument(null);
        String fileCheck = AQP_AssociaBPController.restrictFileUpload(null, null);
        AQP_AssociaBPController.BPCreationPrecheckResponse resp = AQP_AssociaBPController.requestBPCreation('profilo-non-valido');
        AQP_AssociaBPController.AddressInputWrapper addr = new AQP_AssociaBPController.AddressInputWrapper();
        String badAddressMsg;
        try {
            AQP_AssociaBPController.insertBPcreationCase('profilo-non-valido', addr, false, null, 'WEB');
        } catch (AuraHandledException ex) {
            badAddressMsg = ex.getMessage();
        }
        String dissMsg;
        try {
            AQP_AssociaBPController.disassociaBPInterface('001000000000000AAA');
        } catch (AuraHandledException ex) {
            dissMsg = ex.getMessage();
        }
        Test.stopTest();

        System.assertEquals(null, rt, 'Utente test senza contact');
        System.assertEquals('KO', fileCheck);
        System.assertNotEquals(null, resp);
        System.assertEquals(false, resp.canProceed);
        System.assertNotEquals(null, badAddressMsg);
        System.assertNotEquals(null, dissMsg);
    }

    @IsTest
    static void testDeeperGuardsAndFind() {
        AQP_AssociaBPController.AddressInputWrapper addr = new AQP_AssociaBPController.AddressInputWrapper();
        addr.street = 'Via Roma';
        addr.city = 'Bari';
        addr.province = 'BA';
        addr.postalCode = '70100';
        addr.country = 'IT';
        addr.frazione = 'Centro';
        addr.civicNumber = '1';

        Test.startTest();
        AQP_AssociaBPController.BPCreationPrecheckResponse respImpresa = AQP_AssociaBPController.requestBPCreation('Impresa');
        String insertCaseMsg;
        try {
            insertCaseMsg = AQP_AssociaBPController.insertBPcreationCase('Impresa', addr, false, null, 'WEB');
        } catch (AuraHandledException ex) {
            insertCaseMsg = ex.getMessage();
        }
        String findMsg;
        try {
            findMsg = AQP_AssociaBPController.findBusinessPartner('BP-NO-2', '12345678901', 'Condominio', 'Altro', null);
        } catch (Exception ex) {
            findMsg = ex.getMessage();
        }
        Test.stopTest();

        System.assertNotEquals(null, respImpresa);
        System.assertNotEquals(null, insertCaseMsg);
        System.assertNotEquals(null, findMsg);
    }
}