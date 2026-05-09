public class AQP_UpdateContactJob implements Queueable {
    private Id contactId;
    private String email;

    public AQP_UpdateContactJob(Id contactId, String email) {
        this.contactId = contactId;
        this.email = email;
    }

    public void execute(QueueableContext context) {
        try {
            Contact c = [SELECT Id, Email, AccountId FROM Contact WHERE Id = :contactId LIMIT 1];
            Account acc = [SELECT Id, AQP_Ragione_Sociale__c, AQP_Email__c FROM Account WHERE Id = :c.AccountId LIMIT 1];
            c.Email = acc.AQP_Email__c = email;
            
            update c;
            update acc;

            //eventualmente inserisco log di success

        } catch (Exception ex) {
            System.debug('Errore in UpdateContactJob: ' + ex.getMessage());

            AQP_ErrorLogUtility.createErrorLog('UpdateContactJob', 'execute', '', ex.getMessage(), String.valueOf(ex.getLineNumber()), AQP_Constants.AQP_LOG_EXCEPTION_RT);
        }
    }
}