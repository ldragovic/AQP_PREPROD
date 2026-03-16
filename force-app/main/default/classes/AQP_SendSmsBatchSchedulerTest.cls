/**
 * Created by Do.Migliaccio on 02/10/2024.
 */
@IsTest
public with sharing class AQP_SendSmsBatchSchedulerTest {

    @IsTest
    public static void test_schedulerCT(){
        String chron = '0 0 23 * * ?';
        
        AQP_SendSmsBatchScheduler myClass01 = new AQP_SendSmsBatchScheduler ();
        System.schedule(AQP_Constants.SCHEDULER_SEND_SMS, chron, myClass01);

        Test.startTest();
        AQP_SendSmsBatchScheduler myClass = new AQP_SendSmsBatchScheduler ();
        System.schedule('testSchedule', chron, myClass);
        Test.stopTest();
    }
}