@IsTest
private class AQP_CausaliAttesaTriggerHandler_Test {

    @testSetup
    static void setupTestData() {
        AQP_Tassonomia__c taxNuovoAllaccio = AQP_TestSetupClass.createTassonomiaNuovoAllaccio();
        Case caseNuovoAllaccio = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(taxNuovoAllaccio.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), taxNuovoAllaccio.Id).withMacroCategoria('Contrattualistica').withCategoria('Nuova Somministrazione').withSottoCategoria('Nuovo Allaccio').withProcesso('NuovoAllaccio').buildAndSave();
        AQP_Motivo_Attesa__c mot = new AQP_Motivo_Attesa__c();
        mot.AQP_Causale__c='Indisponibilità appuntamento';
        mot.AQP_Responsabilit__c='AQP';
        mot.AQP_Stato__c='Attivo';
        mot.AQP_Tassonomia__c=caseNuovoAllaccio.AQP_Tassonomia__r.Id;
        insert mot;
        AQP_Causale_d_attesa__c causaleTest = new AQP_Causale_d_attesa__c(
                AQP_Motivo_Attesa__c =mot.Id,
                AQP_Case__c = caseNuovoAllaccio.Id,
                AQP_Stato_Causale__c = AQP_Constants.CAUSALE_ATTESA_STATO_APERTA,
                AQP_Blocca_Milestone__c = true
        );
        insert causaleTest;
        AQP_Indicatore_Arera__c indi =new AQP_TestDataFactory.IndicatoreAreraBuilder('IA65')
                .withDurata(5)
                .withTempoNotificaScadenza(2)
                .withBusinessHours(AQP_TestDataFactory.getBusinessHours('AQP Calendar'))
                .withUnitaDiTempo('Giorni')
                .buildAndSave();
        AQP_AreraMilestoneItem__c temp = new AQP_AreraMilestoneItem__c();
        temp.Indicatore_Arera__c = indi.Id;
        temp.Case__c = caseNuovoAllaccio.Id;
        temp.Data_Partenza__c = System.now();
        temp.Active__c = true;
        insert temp;
    }


    @isTest
    static void afterUpdateTest() {
        Test.startTest();
        List<Case> caseAllaccioList = [SELECT Id FROM Case WHERE AQP_Processo__c='NuovoAllaccio' LIMIT 1];
        if(!caseAllaccioList.isEmpty()){
            List<AQP_Causale_d_attesa__c> causAttList = [SELECT Id FROM AQP_Causale_d_attesa__c WHERE AQP_Case__c=:caseAllaccioList[0].Id];
            if(!causAttList.isEmpty()){
                causAttList[0].AQP_Stato_Causale__c = AQP_Constants.CAUSALE_ATTESA_STATO_CHIUSA;
                causAttList[0].AQP_Data_Chiusura__c = Datetime.now();
                update causAttList[0];
            }
        }
        Test.stopTest();
    }
}