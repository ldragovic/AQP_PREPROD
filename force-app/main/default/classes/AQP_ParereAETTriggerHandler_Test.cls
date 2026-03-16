@IsTest
private class AQP_ParereAETTriggerHandler_Test {
    @testSetup
    static void setupTestData() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('AutorizzazioneScaricoI07').withSommarioRichiesta('Rinnovo').withSottoclasse('Autorizzazione allo scarico').withTipoRichiesta('Servizi').withName('Servizi - Autorizzazione allo scarico - Rinnovo').buildAndSave();
        Case caseAut = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.autorizzazioneAlloScarico_ConIndicatore_RecordTypeID, tassonomia.Id).withMacroCategoria('Servizi').withCategoria('Autorizzazione allo scarico').withSottoCategoria('Rinnovo').buildAndSave();
        AQP_Parere_AET__c parereAET = new AQP_Parere_AET__c();
        parereAET.AQP_Case__c=caseAut.Id;
        parereAET.AQP_Stato__c=AQP_Constants.PARERE_STATO_CREATO;
        insert parereAET;
    }
    @isTest
    static void afterUpdateTestParereChiuso() {
        Test.startTest();
        List<AQP_Parere_AET__c> parereAETList = [SELECT Id FROM AQP_Parere_AET__c];
        if(parereAETList.size()>0){
            parereAETList[0].AQP_Stato__c=AQP_Constants.PARERE_STATO_CHIUSO;
            update parereAETList[0];
        }
        Test.stopTest();
    }
    @isTest
    static void afterUpdateTestParereAttesa() {
        Test.startTest();
        List<AQP_Parere_AET__c> parereAETList = [SELECT Id FROM AQP_Parere_AET__c];
        if(parereAETList.size()>0){
            parereAETList[0].AQP_Stato__c=AQP_Constants.PARERE_STATO_IN_ATTESA;
            update parereAETList[0];
        }
        Test.stopTest();
    }
}