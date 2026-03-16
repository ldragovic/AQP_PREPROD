/**
 * Created by A.Musto on 06/09/2023.
 */

public with sharing class AQP_sendBPandCASAPWSSchedulable implements Schedulable{

    public void execute(SchedulableContext context) {
        AQP_sendBPandCASAPWSBatch b = new AQP_sendBPandCASAPWSBatch();
        Database.executeBatch(b,1);
    }

}