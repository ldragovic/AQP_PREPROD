/**
 * Created by Do.Migliaccio on 03/10/2024.
 */

@IsTest
public class AQP_RiattivaMotoreAdminTest {

    // Test class setup, viene eseguito prima di ogni test
    @TestSetup
    static void setup() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
                .withAttivo(true)
                .withProcesso('Verifica Contatore Montato')
                .withTipoRichiesta('Verifica')
                .withSottoclasse('Contatore')
                .withSommarioRichiesta('Montato')
                .withVerbale('Verbale Verifica Contatore')
                .withName('Verifica - Contatore - Montato')
                .buildAndSave();
        Case c01 = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.VERIFICA_CONTATORE_RECORDTYPEID, tassonomia.Id)
                .withMacroCategoria('Verifica')
                .withCategoria('Contatore')
                .withSottoCategoria('Montato')
                .withStep(1)
                .buildAndSave();
    }

    // Test per il metodo doPost
    @IsTest
    static void testDoPost() {
        Case testCase = [SELECT Id FROM Case LIMIT 1];
        // Simulazione di una risposta del metodo runIntegrationService di vlocity_cmt
        Test.startTest();

        Map<String, Object> mockResponse = new Map<String, Object>{
                'success' => true
        };

        AQP_RiattivaMotoreAdmin.riattivaMotore(testCase.Id, 'Successo', 'TestIntegrazione');

        try {
            AQP_RiattivaMotoreAdmin.doPost(testCase.Id, 'Successo', 'TestIntegrazione');
        } catch (Exception e) {
            System.assert(false, 'Non dovrebbe esserci un\'eccezione');
        }

        Test.stopTest();
    }

    /*// Test per il metodo riattivaMotore separatamente
    @IsTest
    static void testRiattivaMotore() {
        // Creazione di un case di esempio
        Case testCase = [SELECT Id FROM Case LIMIT 1];

        Test.startTest();

        // Verifica che il metodo riattivaMotore non lanci eccezioni
        try {
            AQP_RiattivaMotoreAdmin.riattivaMotore(testCase.Id, 'Successo', 'TestIntegrazione');
        } catch (Exception e) {
            System.assert(false, 'Non dovrebbe esserci un\'eccezione nel metodo riattivaMotore');
        }

        Test.stopTest();
    }*/

    /*@IsTest
    static void testRiattivaMotoreException() {
        // Creazione di un case di esempio
        Case testCase = [SELECT Id FROM Case LIMIT 1];
        String caseId = testCase.Id;
        String caseFakeId = caseId.substring(0,caseId.length()-3)+'AAA';
        Test.startTest();

        AQP_RiattivaMotoreAdmin.doPost(null,null,null);

        Test.stopTest();
    }*/
}