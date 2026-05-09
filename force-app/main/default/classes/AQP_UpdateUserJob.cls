public class AQP_UpdateUserJob implements Queueable {
    private Id userId;
    private String email;

    public AQP_UpdateUserJob(Id userId, String email) {
        this.userId = userId;
        this.email = email;
    }

    public void execute(QueueableContext context) {
        try {
            User u = [SELECT Id, Email, Username FROM User WHERE Id = :userId LIMIT 1];
            u.Email = email;
            u.Username = email + '.PCAQP';
            update u;

            //eventualmente inserisco log di success

        } catch (Exception ex) {
            System.debug('Errore in UpdateUserJob: ' + ex.getMessage());

            AQP_ErrorLogUtility.createErrorLog('AQP_UpdateUserJob', 'execute', '', ex.getMessage(), String.valueOf(ex.getLineNumber()), AQP_Constants.AQP_LOG_EXCEPTION_RT);
        }
    }
}