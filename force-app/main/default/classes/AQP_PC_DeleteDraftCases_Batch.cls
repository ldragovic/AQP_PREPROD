// Data Richiesta: 20260413 - 20260413_Dettaglio_ISSUE_13042026.md - Item 77
// Batch schedulabile per eliminazione bozze case oltre 30 giorni.
// Per schedulare da Anonymous Apex:
//   System.schedule('AQP_PC_DeleteDraftCases_Batch_Daily', '0 0 2 * * ?', new AQP_PC_DeleteDraftCases_Batch());
public class AQP_PC_DeleteDraftCases_Batch implements Database.Batchable<SObject>, Schedulable {

    public Database.QueryLocator start(Database.BatchableContext bc) {
        String recordTypeBozza = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName()
            .get('AQP_PC_Bozza').getRecordTypeId();
        Datetime cutoff = Datetime.now().addDays(-30);
        return Database.getQueryLocator([
            SELECT Id
            FROM Case
            WHERE RecordTypeId = :recordTypeBozza
              AND CreatedDate <= :cutoff
        ]);
    }

    public void execute(Database.BatchableContext bc, List<Case> scope) {
        Set<Id> caseIds = new Map<Id, Case>(scope).keySet();
        AQP_PC_ProcessiController.deleteDraftCases(caseIds);
    }

    public void finish(Database.BatchableContext bc) {}

    public void execute(SchedulableContext sc) {
        Database.executeBatch(new AQP_PC_DeleteDraftCases_Batch(), 200);
    }
}