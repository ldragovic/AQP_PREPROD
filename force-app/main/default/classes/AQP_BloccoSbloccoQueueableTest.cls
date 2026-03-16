/**
 * Created by A.Musto on 30/10/2023.
 */

@isTest
public class AQP_BloccoSbloccoQueueableTest {

    @isTest
    static void testQueueableForFattureUpdate() {
        // Preparazione dei dati di prova
        Fattura__c fattura = new Fattura__c(/* Campi necessari */);
        insert fattura;

        // Creazione di un oggetto JSON rappresentante una lista di Fattura__c da aggiornare
        String jsonString = '[{"Id":"' + fattura.Id + '","AQP_bloccato__c":true}]';

        // Creazione dell'istanza della coda di test
        Test.startTest();
        AQP_BloccoSbloccoQueueable queueable = new AQP_BloccoSbloccoQueueable(jsonString, List<Fattura__c>.class, true);
        Id jobId = System.enqueueJob(queueable);
        Test.stopTest();

        // Verifica che la coda sia stata eseguita correttamente
        System.assertNotEquals(null, jobId);

        // Verifica che i dati siano stati aggiornati correttamente
        Fattura__c updatedFattura = [SELECT AQP_bloccato__c FROM Fattura__c WHERE Id = :fattura.Id LIMIT 1];
        System.assertEquals(true, updatedFattura.AQP_bloccato__c, 'Campo non aggiornato correttamente');
    }

    @isTest
    static void testQueueableForOtherObjects() {
        // Preparazione dei dati di prova
        Account account = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('CA-0055110254054dd').buildAndSave();

        // Creazione di un oggetto JSON rappresentante un Account da bloccare/sbloccare
        String jsonString = '{"Id":"' + account.Id + '","AQP_bloccato__c":true}';

        // Creazione dell'istanza della coda di test
        Test.startTest();
        AQP_BloccoSbloccoQueueable queueable = new AQP_BloccoSbloccoQueueable(jsonString, Account.class, false);
        Id jobId = System.enqueueJob(queueable);
        Test.stopTest();

        // Verifica che la coda sia stata eseguita correttamente
        System.assertNotEquals(null, jobId);

        // Verifica che i dati siano stati bloccati/sbloccati correttamente
        Account updatedAccount = [SELECT AQP_bloccato__c FROM Account WHERE Id = :account.Id LIMIT 1];
        System.assertEquals(true, updatedAccount.AQP_bloccato__c, 'Campo non bloccato/sbloccato correttamente');
    }
}