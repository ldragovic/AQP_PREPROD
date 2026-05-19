// Data Richiesta: 20260413 - 20260413_Dettaglio_ISSUE_13042026.md - Item 77
@isTest
public class AQP_PC_DeleteDraftCases_Batch_Test {
    @TestSetup
    static void makeData() {
        Id recordTypeBozza = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('AQP_PC_Bozza').getRecordTypeId();

        // Crea una tassonomia valida per soddisfare la VR "Inserire una tassonomia valida"
        List<AQP_Tassonomia__c> existingTass = [
            SELECT Id, AQP_Macrocategoria__c, AQP_Categoria__c, AQP_Sottocategoria__c
            FROM AQP_Tassonomia__c
            WHERE AQP_Record_Type_DeveloperName__c = 'AQP_PC_Bozza' AND AQP_Attivo__c = TRUE
            LIMIT 1
        ];
        AQP_Tassonomia__c tass;
        if (existingTass.isEmpty()) {
            // Non impostiamo AQP_Macrocategoria__c/AQP_Categoria__c/AQP_Sottocategoria__c
            // perché sono restricted picklist anche su AQP_Tassonomia__c e 'Bozza'/'Test' non sono valori accettati.
            tass = new AQP_Tassonomia__c(Name = 'Test - Bozza - Delete', Processo__c = 'Test - Bozza - Delete', AQP_Attivo__c = true, AQP_Record_Type_DeveloperName__c = 'AQP_PC_Bozza');
            insert tass;
        } else {
            tass = existingTass[0];
        }

        List<Case> draftCases = new List<Case>();
        for (Integer i = 0; i < 5; i++) {
            // Non copiamo AQP_Macrocategoria__c/AQP_Categoria__c/AQP_Sottocategoria__c dal tassonomia
            // perché i valori della tassonomia di test non sono presenti nel picklist ristretto del Case.
            // La VR "Inserire una tassonomia valida" è soddisfatta dalla sola lookup AQP_Tassonomia__c.
            draftCases.add(new Case(Subject = 'Test Bozza ' + i, RecordTypeId = recordTypeBozza, AQP_Draft_Case__c = true, AQP_Tassonomia__c = tass.Id));
        }
        insert draftCases;

        // Retro-date the CreatedDate via Test.setCreatedDate
        Datetime oldDate = Datetime.now().addDays(-35);
        for (Case c : draftCases) {
            Test.setCreatedDate(c.Id, oldDate);
        }
    }

    @isTest
    static void testBatchExecution() {
        Test.startTest();
        Database.executeBatch(new AQP_PC_DeleteDraftCases_Batch(), 200);
        Test.stopTest();

        Id recordTypeBozza = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('AQP_PC_Bozza').getRecordTypeId();
        List<Case> remaining = [SELECT Id FROM Case WHERE RecordTypeId = :recordTypeBozza];
        System.assertEquals(0, remaining.size(), 'Tutte le bozze scadute devono essere eliminate');
    }

    @isTest
    static void testSchedulableExecution() {
        Test.startTest();
        String jobId = System.schedule('Test_AQP_PC_DeleteDraftCases_Batch', '0 0 2 * * ?', new AQP_PC_DeleteDraftCases_Batch());
        Test.stopTest();

        System.assertNotEquals(null, jobId, 'Il job schedulato deve essere creato');
    }
}