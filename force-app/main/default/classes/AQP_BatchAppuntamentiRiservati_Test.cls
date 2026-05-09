@IsTest
private class AQP_BatchAppuntamentiRiservati_Test {
  @IsTest
  static void batchUpdatesOnlyReservedCreatedBeforeToday() {
    AQP_Appuntamento__c oldReserved = new AQP_Appuntamento__c(
      AQP_Stato__c = 'RISERVATO'
    );
    AQP_Appuntamento__c todayReserved = new AQP_Appuntamento__c(
      AQP_Stato__c = 'RISERVATO'
    );
    AQP_Appuntamento__c oldOpen = new AQP_Appuntamento__c(
      AQP_Stato__c = 'APERTO'
    );
    insert new List<AQP_Appuntamento__c>{ oldReserved, todayReserved, oldOpen };

    Test.setCreatedDate(oldReserved.Id, DateTime.now().addDays(-2));
    Test.setCreatedDate(oldOpen.Id, DateTime.now().addDays(-2));

    Test.startTest();
    Database.executeBatch(new AQP_BatchAppuntamentiRiservati(), 200);
    Test.stopTest();

    Map<Id, AQP_Appuntamento__c> updated = new Map<Id, AQP_Appuntamento__c>(
      [
        SELECT AQP_Stato__c
        FROM AQP_Appuntamento__c
        WHERE Id IN :new Set<Id>{ oldReserved.Id, todayReserved.Id, oldOpen.Id }
      ]
    );

    System.assertEquals('ANNULLATO', updated.get(oldReserved.Id).AQP_Stato__c);
    System.assertEquals(
      'RISERVATO',
      updated.get(todayReserved.Id).AQP_Stato__c
    );
    System.assertEquals('APERTO', updated.get(oldOpen.Id).AQP_Stato__c);
  }

  @IsTest
  static void directExecuteAndFinishAreCovered() {
    AQP_Appuntamento__c app = new AQP_Appuntamento__c(AQP_Stato__c = 'RISERVATO');
    insert app;

    AQP_BatchAppuntamentiRiservati batch = new AQP_BatchAppuntamentiRiservati();
    Test.startTest();
    batch.execute(null, new List<AQP_Appuntamento__c>{ app });
    batch.finish(null);
    Test.stopTest();

    app = [SELECT AQP_Stato__c FROM AQP_Appuntamento__c WHERE Id = :app.Id];
    System.assertEquals('ANNULLATO', app.AQP_Stato__c);
  }

  @IsTest
  static void schedulableExecuteLaunchesBatch() {
    Test.startTest();
    String cron = '0 0 0 15 3 ? 2030';
    String jobId = System.schedule(
      'AQP_BatchAppuntamentiRiservati_TestJob',
      cron,
      new AQP_BatchAppuntamentiRiservati()
    );
    Test.stopTest();

    CronTrigger ct = [SELECT Id FROM CronTrigger WHERE Id = :jobId LIMIT 1];
    System.assertNotEquals(null, ct.Id);
  }
}