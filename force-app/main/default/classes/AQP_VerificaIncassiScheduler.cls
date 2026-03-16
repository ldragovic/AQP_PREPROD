/**
 * Created by A.Musto on 12/10/2023.
 */

public with sharing class AQP_VerificaIncassiScheduler implements Schedulable {

    public void execute(SchedulableContext context) {
        AQP_VerificaIncassiBatch b = new AQP_VerificaIncassiBatch();
        Database.executeBatch(b,1);
    }
}