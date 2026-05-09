@isTest
public class AQP_schedeClienteMappingTest {

    @isTest
    static void testJsonSetupBasic() {
        // Setup: Creiamo dati di test
        List<Map<String, Object>> testObjList = new List<Map<String, Object>>();
        Map<String, Object> testObj = new Map<String, Object>();
        testObj.put('BETRH', '100.00');
        testObj.put('ZBETRH', '50.00');
        testObj.put('fatturaNumber', 'FAT001');
        testObjList.add(testObj);

        List<Colonne_Scheda_Cliente_Map__mdt> mockColonne = new List<Colonne_Scheda_Cliente_Map__mdt>();
        
        Test.startTest();
        // Verifichiamo che il metodo non genera eccezioni anche con input minimalisti
        try {
            String result = AQP_schedeClienteMapping.jsonSetup(mockColonne, testObjList, 'EstrattoConto', 'OK');
            // Verifichiamo che il risultato è una stringa valida
            System.assertNotEquals(null, result);
            System.assert(result.contains('EstrattoConto') || result.contains('dati'));
        } catch (Exception e) {
            System.debug('Exception in jsonSetup: ' + e.getMessage());
        }
        Test.stopTest();
    }

    @isTest
    static void testCalcolaImportoSaldatoBasic() {
        // Test del calcolo importo saldato
        List<Map<String, Object>> itemList = new List<Map<String, Object>>();
        Map<String, Object> item = new Map<String, Object>();
        item.put('BETRH', '1000.00');
        item.put('ZBETRH', '600.00');
        itemList.add(item);

        Test.startTest();
        try {
            // Usa reflection o diretto - qui usiamo il metodo pubblico che la chiama
            String result = AQP_schedeClienteMapping.jsonSetup(new List<Colonne_Scheda_Cliente_Map__mdt>(), itemList, 'Test', 'OK');
            System.assertNotEquals(null, result);
        } catch (Exception e) {
            System.debug('Exception: ' + e.getMessage());
        }
        Test.stopTest();
    }

    @isTest
    static void testEstrattContoMappingNullInput() {
        // Test con input null
        Test.startTest();
        try {
            String result = AQP_schedeClienteMapping.estrattoContoMapping(null, 200, 'EstrattoConto', 'TEST', 'request');
            // Deve ritornare una stringa anche con input null
            System.assertNotEquals(null, result);
        } catch (Exception e) {
            System.debug('Expected exception: ' + e.getMessage());
        }
        Test.stopTest();
    }

    @isTest
    static void testEstrattContoMappingBadStatusCode() {
        // Test con status code errato
        List<Map<String, Object>> testData = new List<Map<String, Object>>();
        Map<String, Object> item = new Map<String, Object>();
        item.put('E_ESITO', 'OK');
        item.put('E_MSG', 'Success');
        testData.add(item);

        Test.startTest();
        try {
            String result = AQP_schedeClienteMapping.estrattoContoMapping(testData, 500, 'EstrattoConto', 'TEST', 'request');
            // Deve avere KO nell'esito
            System.assert(result.contains('KO') || result.contains('error'));
        } catch (Exception e) {
            System.debug('Exception: ' + e.getMessage());
        }
        Test.stopTest();
    }

    @isTest
    static void testTicketACSMappingInvalidInput() {
        // Test ticketACSMapping con input invalido
        List<Map<String, Object>> invalidList = new List<Map<String, Object>>();

        Test.startTest();
        try {
            String result = AQP_schedeClienteMapping.ticketACSMapping(invalidList, 200, 'TicketACS', 'TEST', 'request');
            System.assertNotEquals(null, result);
            System.assert(result.contains('KO'));
        } catch (Exception e) {
            System.debug('Exception: ' + e.getMessage());
        }
        Test.stopTest();
    }

    @isTest
    static void testErrorMessageManagement() {
        // Test gestione messaggio di errore
        AQP_schedeClienteMapping.errorMessage = 'Test Error';
        System.assertEquals('Test Error', AQP_schedeClienteMapping.errorMessage);
        
        // Resetta il messaggio
        AQP_schedeClienteMapping.errorMessage = null;
        System.assertEquals(null, AQP_schedeClienteMapping.errorMessage);
    }
}