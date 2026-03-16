@IsTest
private class AQP_ParereSascuTriggerHandlerTest {
    @testSetup
    static void setupTestData() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('AutorizzazioneScaricoI07').withSommarioRichiesta('Rinnovo').withSottoclasse('Autorizzazione allo scarico').withTipoRichiesta('Servizi').withName('Servizi - Autorizzazione allo scarico - Rinnovo').buildAndSave();
        Case caseAut = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.autorizzazioneAlloScarico_ConIndicatore_RecordTypeID, tassonomia.Id).withMacroCategoria('Servizi').withCategoria('Autorizzazione allo scarico').withSottoCategoria('Rinnovo').buildAndSave();
        AQP_Parere_SASCU__c parereS = new AQP_Parere_SASCU__c();
        parereS.AQP_Case__c=caseAut.Id;
        parereS.AQP_Stato__c=AQP_Constants.PARERE_STATO_CREATO;
        insert parereS;
    }
    @isTest
    static void beforeUpdateTestParereChiuso() {
        Test.startTest();
        List<AQP_Parere_SASCU__c> parereSASCUList = [SELECT Id FROM AQP_Parere_SASCU__c];
        if(parereSASCUList.size()>0){
            parereSASCUList[0].AQP_Stato__c=AQP_Constants.PARERE_STATO_CHIUSO;
            update parereSASCUList[0];
            delete parereSASCUList[0];
        }
        Test.stopTest();
    }
}