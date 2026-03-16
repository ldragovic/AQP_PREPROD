/**
 * Created by F.Irrissuto on 08/10/2024.
 */

@IsTest
private class AQP_CompletamentoDatiTriggerHandler_Test {
    @testSetup
    static void setupTestData() {
        AQP_Tassonomia__c taxNuovoAllaccio = AQP_TestSetupClass.createTassonomiaNuovoAllaccio();
        Case caseNuovoAllaccio = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(taxNuovoAllaccio.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), taxNuovoAllaccio.Id).withMacroCategoria('Contrattualistica').withCategoria('Nuova Somministrazione').withSottoCategoria('Nuovo Allaccio').withProcesso('NuovoAllaccio').buildAndSave();
        AQP_Comune_Catastale__c cc = new AQP_Comune_Catastale__c(Name = 'COPERTINO');
        insert cc;
        AQP_Completamento_Dati__c complDatiInstance = new AQP_Completamento_Dati__c();
        complDatiInstance.AQP_Case__c = caseNuovoAllaccio.Id;
        complDatiInstance.AQP_Stato__c = AQP_Constants.COMPLETAMENTODATI_STATO_APERTO;
        complDatiInstance.AQP_Numero_Concessione__c = '3';
        complDatiInstance.AQP_Data_concessione__c = Date.today();
        complDatiInstance.AQP_Comune_concessione__c = cc.Id;
        complDatiInstance.AQP_Promo__c = 'N';
        complDatiInstance.AQP_Dati_Sensibili__c = 'N';
        complDatiInstance.AQP_Contratto_firmato__c = false;
        complDatiInstance.AQP_Modalit_Pagamento__c = 'U';
        insert complDatiInstance;
        AQP_Appuntamento__c app = AQP_TestSetupClass.creaAppuntamento(caseNuovoAllaccio.Id, 'ATTIVITA CONCLUSA');
        app.AQP_Id_Appuntamento__c = '12412';
        app.AQP_STATO_APPUNTAMENTO__c = 'ATTIVITA CONCLUSA';
        insert app;
        AQP_Ubicazione_Impianto__c ubImp = new AQP_Ubicazione_Impianto__c();
        ubImp.AQP_Appuntamento__c = app.Id;
        ubImp.AQP_Fogna_Consortile_Ubicazione__c = 'S';
        insert ubImp;
    }
    @isTest
    static void methodTest() {
        Test.startTest();
        List<AQP_Completamento_Dati__c> complDatiList = [SELECT Id, AQP_Numero_Concessione__c, AQP_Data_concessione__c, AQP_Comune_concessione__c FROM AQP_Completamento_Dati__c];
        if (!complDatiList.isEmpty()) {
            complDatiList[0].AQP_Stato__c = AQP_Constants.COMPLETAMENTODATI_STATO_CHIUSO;
            complDatiList[0].AQP_Promo__c = 'S';
            complDatiList[0].AQP_Dati_Sensibili__c = 'S';
            complDatiList[0].AQP_Contratto_firmato__c = true;
            update complDatiList[0];
        }
        Test.stopTest();
    }
}