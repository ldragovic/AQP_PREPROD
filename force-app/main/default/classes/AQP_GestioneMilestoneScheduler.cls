global class AQP_GestioneMilestoneScheduler implements Schedulable {
    global void execute(SchedulableContext SC) {
        Map<String, List<AsyncApexJob>> classNameAsyncJobList = new Map<String, List<AsyncApexJob>>();
        classNameAsyncJobList.put(AQP_Constants.BATCH_MILESTONE_HANDLER, new List<AsyncApexJob>());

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
            if (classNameAsyncJobList.get(AQP_Constants.BATCH_MILESTONE_HANDLER).size() == 0) {
                System.debug('AQP_GestioneMilestoneScheduler - Eseguo ' + AQP_Constants.BATCH_MILESTONE_HANDLER);
                Id BatchId = Database.executeBatch(new AQP_MilestoneHandlerBatch(), 200);
            }
        } catch (Exception ex) {
            system.debug('AQP_GestioneMilestoneScheduler - execute - Exception: ' + ex.getMessage());
        }

        AQP_GestioneMilestoneScheduler.SchedulerMethod(sc.getTriggerId());
    }

    public static boolean SchedulerMethod(String trigId) {
        Integer minutes = 30;
        AQP_Gestione_Milestone__mdt mileSetting = AQP_Gestione_Milestone__mdt.getInstance('Gestione_Indicatori');
        if (mileSetting != null && mileSetting.Schedule_Time__c != null) {
            minutes = (Integer) mileSetting.Schedule_Time__c;
        }
        DateTime now = DateTime.now();
        DateTime minutiAft = now.addMinutes(minutes);
        List<CronTrigger> detailIds = [SELECT Id, state FROM CronTrigger WHERE CronJobDetail.Name = :AQP_Constants.SCHEDULER_MILESTONE_HANDLER];
        for (CronTrigger job : detailIds) {
            if (job.state == AQP_Constants.JOB_STATUS_WAITING || (!String.isBlank(trigId) && job.Id == trigId)) {
                System.abortJob(job.id);
            } else {
                return false;
            }
        }

        string formato = 0 + ' ' + minutiAft.minute() + ' ' + minutiAft.Hour() + ' ' + minutiAft.day() + ' ' + minutiAft.month() + ' ?';

        System.schedule(AQP_Constants.SCHEDULER_MILESTONE_HANDLER, formato, new AQP_GestioneMilestoneScheduler());

        return true;
    }
}