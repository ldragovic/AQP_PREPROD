/**
 * Created by F.Irrissuto on 20/06/2023.
 */

global class AQP_EscalationPareriBatch_Sched implements Schedulable{

    global void execute(SchedulableContext sc){
        AQP_EscalationPareriBatch b1 = new AQP_EscalationPareriBatch('AQP_Parere_AET__c');
        database.executeBatch(b1);
        AQP_EscalationPareriBatch b2 = new AQP_EscalationPareriBatch('AQP_Parere_CIS__c');
        database.executeBatch(b2);
    }

}