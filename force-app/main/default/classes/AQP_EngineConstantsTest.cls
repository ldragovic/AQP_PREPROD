@isTest
private class AQP_EngineConstantsTest {

    @isTest
    static void test_constantsAccess() {
        // Access some constants to ensure coverage
        String a1 = AQP_EngineConstants.AZIONE;
        String a2 = AQP_EngineConstants.OPERAZIONE_ESEGUITA_CORRETTAMENTE;
        String a3 = AQP_EngineConstants.ABPM_CASE_STATO_CHIUSO;
        String a4 = AQP_EngineConstants.ABPM_OMNI_OBJECT_ID_KEY;

        // Simple asserts (optional, just to satisfy best practice)
        System.assertEquals('Azione', a1);
        System.assertEquals('Operazione eseguita correttamente', a2);
        System.assertEquals('Chiuso', a3);
        System.assertEquals('objectId', a4);
    }
}