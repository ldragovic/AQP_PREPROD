/**************
 *
 *
 *    *Authors: Raffaele Mauriello
 *    *Description: Scheduler per la generazione dei case correlati al recesso
 *    *Data: 07/08/2023
 *    *TestClass
 *
 *
 *************/
global with sharing class AQP_RimozioneImpiantoScheduler implements Schedulable {
    global void execute(SchedulableContext SC) {
        Map<String, List<AsyncApexJob>> classNameAsyncJobList = new Map<String, List<AsyncApexJob>>();
        classNameAsyncJobList.put(AQP_Constants.BATCH_RIMOZIONE_IMPIANTO, new List<AsyncApexJob>());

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
            if (classNameAsyncJobList.get(AQP_Constants.BATCH_RIMOZIONE_IMPIANTO).size() == 0) {
                Id BatchId = Database.executeBatch(new AQP_CreateRimozioneImpiantoBatch(), 200);
            }
        } catch (Exception ex) {
            system.debug('AQP_CreateRimozioneImpiantoBatch - execute - Exception: ' + ex.getMessage());
        }

        AQP_RimozioneImpiantoScheduler.SchedulerMethod(sc.getTriggerId());
    }

    public static boolean SchedulerMethod(String trigId) {
        Integer minutes = 30;
        AQP_Rimozione_Impianto_Custom_Batch__mdt configBatch = AQP_Rimozione_Impianto_Custom_Batch__mdt.getInstance('Configurazione_Rimozione_Impianto');
        if (configBatch != null && configBatch.Schedule_Time__c != null) {
            minutes = (Integer) configBatch.Schedule_Time__c;
        }
        DateTime now = DateTime.now();
        DateTime minutiAft = now.addMinutes(minutes);
        List<CronTrigger> detailIds = [SELECT Id, state FROM CronTrigger WHERE CronJobDetail.Name = :AQP_Constants.SCHEDULER_RIMOZIONE_IMPIANTO];
        for (CronTrigger job : detailIds) {
            if (job.state == AQP_Constants.JOB_STATUS_WAITING || (!String.isBlank(trigId) && job.Id == trigId)) {
                System.abortJob(job.id);
            } else {
                return false;
            }
        }

        string formato = 0 + ' ' + minutiAft.minute() + ' ' + minutiAft.Hour() + ' ' + minutiAft.day() + ' ' + minutiAft.month() + ' ?';

        System.schedule(AQP_Constants.SCHEDULER_RIMOZIONE_IMPIANTO, formato, new AQP_RimozioneImpiantoScheduler());

        return true;
    }
}