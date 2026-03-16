global with sharing class AQP_SendSmsBatchScheduler implements Schedulable {
    global void execute(SchedulableContext SC) {
        Map<String, List<AsyncApexJob>> classNameAsyncJobList = new Map<String, List<AsyncApexJob>>();
        classNameAsyncJobList.put(AQP_Constants.BATCH_SEND_SMS, new List<AsyncApexJob>());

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
            if (classNameAsyncJobList.get(AQP_Constants.BATCH_SEND_SMS).size() == 0) {
                System.debug('AQP_SendSmsBatchScheduler - Eseguo ' + AQP_Constants.BATCH_SEND_SMS);
                Id BatchId = Database.executeBatch(new AQP_SendSMSBatch(), 200);
            }
        } catch (Exception ex) {
            system.debug('AQP_SendSmsBatchScheduler - execute - Exception: ' + ex.getMessage());
        }

        AQP_SendSmsBatchScheduler.SchedulerMethod(sc.getTriggerId());
    }

    public static boolean SchedulerMethod(String trigId) {
        Integer minutes = 5;
        DateTime now = DateTime.now();
        DateTime minutiAft = now.addMinutes(minutes);
        List<CronTrigger> detailIds = [SELECT Id, state FROM CronTrigger WHERE CronJobDetail.Name = :AQP_Constants.SCHEDULER_SEND_SMS];
        for (CronTrigger job : detailIds) {
            if (job.state == AQP_Constants.JOB_STATUS_WAITING || (!String.isBlank(trigId) && job.Id == trigId)) {
                System.abortJob(job.id);
            } else {
                return false;
            }
        }

        string formato = 0 + ' ' + minutiAft.minute() + ' ' + minutiAft.Hour() + ' ' + minutiAft.day() + ' ' + minutiAft.month() + ' ?';

        System.schedule(AQP_Constants.SCHEDULER_SEND_SMS, formato, new AQP_SendSmsBatchScheduler());

        return true;
    }
}