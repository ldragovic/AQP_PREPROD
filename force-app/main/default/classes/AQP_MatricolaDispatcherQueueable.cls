public class AQP_MatricolaDispatcherQueueable implements Queueable {

    private List<Id> recordIds;

    public AQP_MatricolaDispatcherQueueable(Set<Id> ids) {
        this.recordIds = new List<Id>(ids);
    }
    public AQP_MatricolaDispatcherQueueable(List<Id> ids) {
        this.recordIds = ids;
    }

    public void execute(QueueableContext context) {
        Integer maxQueueable = 50;
        List<Id> toProcess = new List<Id>();
        List<Id> rest = new List<Id>();
        if(!recordIds.isEmpty()){
            for (Integer i = 0; i < recordIds.size(); i++) {
                if (i < maxQueueable) {
                    toProcess.add(recordIds[i]);
                } else {
                    rest.add(recordIds[i]);
                }
            }
            for (Id idCase : toProcess) {
                try {
                    System.enqueueJob(new AQP_RecuperaMatricolaQueueable(idCase));
                } catch (Exception e) {
                    System.debug('Errore AQP_RecuperaMatricolaQueueable per Case Id: ' + idCase + ' - ' + e.getMessage());
                    AQP_ErrorLogUtility.createErrorLog('AQP_MatricolaDispatcherQueueable', 'execute', JSON.serialize(idCase), e.getMessage(), String.valueOf(e.getLineNumber()), null);
                }
            }
            if (!rest.isEmpty()) {
                try {
                    System.enqueueJob(new AQP_MatricolaDispatcherQueueable(rest));
                } catch (Exception e) {
                    System.debug('Errore AQP_MatricolaDispatcherQueueable chaining dispatcher - ' + e.getMessage());
                    AQP_ErrorLogUtility.createErrorLog('AQP_MatricolaDispatcherQueueable', 'execute', JSON.serialize(rest), e.getMessage(), String.valueOf(e.getLineNumber()), null);
                }
            }
        }
    }
}