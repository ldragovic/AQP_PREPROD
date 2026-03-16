@isTest
private class AQP_GestioneMigrazioneBatchTest {
    @TestSetup
    public static void makeData() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Verifica Contatore Montato').withTipoRichiesta('Verifica').withSottoclasse('Contatore').withSommarioRichiesta('Montato').withVerbale('Verbale Verifica Contatore').withName('Verifica - Contatore - Montato').buildAndSave();
        Case caseVCM01 = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.VERIFICA_CONTATORE_RECORDTYPEID, tassonomia.Id).withMacroCategoria('Verifica').withCategoria('Contatore').withSottoCategoria('Montato').withStep(1).isMigrato().withIsAllowAssignCase(false).buildAndSave();
        Task t = new Task(AQP_Tipo_Azione__c = 'Automatico', Status = 'Open', WhatId = caseVCM01.Id, Subject = 'Task to be deleted');
        insert t;
        Test.setCreatedDate(t.Id, DateTime.now().addDays(-1));
    }

    @isTest
    static void testStartBatchRamoAutomatico() {
        Test.startTest();
        // Run the batch
        Database.executeBatch(new AQP_GestioneMigrazioneBatch());
        Test.stopTest();
    }

    @isTest
    static void testStartBatchRamoAutomatico2() {
        List<string> recordIds = new List<string>();
        recordIds.add('Verifica Contatore Montato');
        Test.startTest();
        // Run the batch
        Database.executeBatch(new AQP_GestioneMigrazioneBatch(recordIds));
        Test.stopTest();
    }

    @isTest
    static void testStartBatchRamoAutomatico3() {
        List<string> recordIds = new List<string>();
        recordIds.add('NuovoAllaccio');
        Test.startTest();
        // Run the batch
        Database.executeBatch(new AQP_GestioneMigrazioneBatch(true, recordIds));
        Test.stopTest();
    }
}