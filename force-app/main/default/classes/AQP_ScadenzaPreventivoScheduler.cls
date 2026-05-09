/**************
 *
 *
 *    *Authors: Raffaele Mauriello
 *    *Description:
 *    *Data: 22/09/2023
 *    *TestClass
 *
 *
 *************/
global with sharing class AQP_ScadenzaPreventivoScheduler implements Schedulable {
    global void execute(SchedulableContext SC) {
        Map<String, List<AsyncApexJob>> classNameAsyncJobList = new Map<String, List<AsyncApexJob>>();
        classNameAsyncJobList.put(AQP_Constants.BATCH_SCADENZA_PREVENTIVO, new List<AsyncApexJob>());

        List<AsyncApexJob> jobs = [
                SELECT Id, Status, ApexClass.name
                FROM AsyncApexJob
                WHERE ApexClass.name = :classNameAsyncJobList.keySet() AND status NOT IN ('Completed', 'Aborted', 'Failed')
        ];

        if (jobs.size() > 0) {
            for (AsyncApexJob j : jobs) {
                classNameAsyncJobList.get(j.ApexClass.name).add(j);
            }
        }

        try {
            if (classNameAsyncJobList.get(AQP_Constants.BATCH_SCADENZA_PREVENTIVO).size() == 0) {
                System.debug('AQP_ScadenzaPreventivoScheduler - Eseguo ' + AQP_Constants.BATCH_SCADENZA_PREVENTIVO);
                Id BatchId = Database.executeBatch(new AQP_ScadenzaPreventivoBatch(), 1);
            }
        } catch (Exception ex) {
            system.debug('AQP_ScadenzaPreventivoScheduler - execute - Exception: ' + ex.getMessage());
        }

        AQP_ScadenzaPreventivoScheduler.SchedulerMethod(sc.getTriggerId());
    }

    public static boolean SchedulerMethod(String trigId) {
        Integer minutes = 1440;
        DateTime now = DateTime.now();
        DateTime minutiAft = now.addMinutes(minutes);
        List<CronTrigger> detailIds = [SELECT Id, state FROM CronTrigger WHERE CronJobDetail.Name = :AQP_Constants.SCHEDULER_SCADENZA_PREVENTIVO];
        for (CronTrigger job : detailIds) {
            if (job.state == AQP_Constants.JOB_STATUS_WAITING || (!String.isBlank(trigId) && job.Id == trigId)) {
                System.abortJob(job.id);
            } else {
                return false;
            }
        }

        string formato = 0 + ' ' + minutiAft.minute() + ' ' + minutiAft.Hour() + ' ' + minutiAft.day() + ' ' + minutiAft.month() + ' ?';

        System.schedule(AQP_Constants.SCHEDULER_SCADENZA_PREVENTIVO, formato, new AQP_ScadenzaPreventivoScheduler());

        return true;
    }
}