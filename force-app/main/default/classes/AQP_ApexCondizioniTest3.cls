/**
 * Created by F.Irrissuto on 11/10/2024.
 */

@IsTest
private class AQP_ApexCondizioniTest3 {
    @TestSetup
    static void setupTestData() {
        AQP_Tassonomia__c taxNuovoAllaccioMigrato = AQP_TestSetupClass.createTassonomiaNuovoAllaccioMigrato();
        AQP_Tassonomia__c taxNuovoAllaccio = AQP_TestSetupClass.createTassonomiaNuovoAllaccio();
        Case caseNuovoAllaccio = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(taxNuovoAllaccio.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), taxNuovoAllaccio.Id).withMacroCategoria('Contrattualistica').withCategoria('Nuova Somministrazione').withSottoCategoria('Nuovo Allaccio').withProcesso('NuovoAllaccio').build();
        AQP_Reparti__c abi = new AQP_Reparti__c(AQP_Regione__c = 'Campania',AQP_Comune__c = 'MARANO',AQP_Conto_Terzi_Idrico__c=false);
        insert abi;
        caseNuovoAllaccio.AQP_Abitato__c=abi.Id;
        caseNuovoAllaccio.Esito__c=AQP_Constants.CASE_ESITO_NEGATIVO;
        vlocity_cmt__ServicePoint__c s = AQP_TestSetupClass.creaServicePoint();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('1234s56789').buildAndSave();
        caseNuovoAllaccio.AQP_Service_Point__c=s.Id;
        caseNuovoAllaccio.AccountId=acc.Id;
        caseNuovoAllaccio.AQP_Nuovo_Allaccio_Figlio__c=true;
        caseNuovoAllaccio.Status=AQP_Constants.CASE_STATO_CHIUSO;
        insert caseNuovoAllaccio;
        Case caseNuovoAllaccioMigrato = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(taxNuovoAllaccioMigrato.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), taxNuovoAllaccioMigrato.Id).withMacroCategoria('Contrattualistica').withCategoria('Nuova Somministrazione').withSottoCategoria('Nuovo Allaccio Migrato').withProcesso('NuovoAllaccioMigrato').build();
        caseNuovoAllaccioMigrato.AQP_Migrato__c=true;
        caseNuovoAllaccioMigrato.AQP_Numero_Ricontatto__c='333355589';
        caseNuovoAllaccioMigrato.ParentId=caseNuovoAllaccio.Id;
        insert caseNuovoAllaccioMigrato;
    }
    @isTest
    static void testCheckComunicazioneRastrellieraMigrataFiglioFalse() {
        List<Case> caseList = [SELECT Id,CaseNumber FROM Case WHERE AQP_Processo__c='NuovoAllaccio' AND AQP_Nuovo_Allaccio_Figlio__c=FALSE LIMIT 1];
        if(!caseList.isEmpty()){
            Test.startTest();
            AQP_ApexCondizioni.RitornoCond risultato = AQP_ApexCondizioni.checkComunicazioneRastrellieraMigrata(caseList[0].Id);
            Test.stopTest();
        }
    }
    @isTest
    static void controlloInfoEsitoWFTest() {
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaRichiestaInfo();
        Case caseNuovoAllaccio = AQP_TestSetupClass.buildCaseConTassonomia(tax);
        insert caseNuovoAllaccio;
        AQP_Checklist_Item__c itemCheck = new AQP_Checklist_Item__c();
        itemCheck.AQP_Codice_Documento__c = '10';
        itemCheck.AQP_Case__c = caseNuovoAllaccio.Id;
        itemCheck.AQP_Obbligatorio_per_l_esecuzione__c = 'Y';
        insert itemCheck;
        Test.startTest();
        AQP_ApexCondizioni.controlloInfoEsitoWF(caseNuovoAllaccio.Id);
        Test.stopTest();
    }
}