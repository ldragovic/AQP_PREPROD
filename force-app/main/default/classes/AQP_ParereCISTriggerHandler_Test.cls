@IsTest
private class AQP_ParereCISTriggerHandler_Test {
    @testSetup
    static void setupTestData() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('AutorizzazioneScaricoI07').withSommarioRichiesta('Rinnovo').withSottoclasse('Autorizzazione allo scarico').withTipoRichiesta('Servizi').withName('Servizi - Autorizzazione allo scarico - Rinnovo').buildAndSave();
        Case caseAut = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.autorizzazioneAlloScarico_ConIndicatore_RecordTypeID, tassonomia.Id).withMacroCategoria('Servizi').withCategoria('Autorizzazione allo scarico').withSottoCategoria('Rinnovo').buildAndSave();
        AQP_Parere_CIS__c parereCIS = new AQP_Parere_CIS__c();
        parereCIS.AQP_Case__c=caseAut.Id;
        parereCIS.AQP_Stato__c=AQP_Constants.PARERE_STATO_CREATO;
        insert parereCIS;
    }
    @isTest
    static void afterUpdateTestParereChiuso() {
        Test.startTest();
        List<AQP_Parere_CIS__c> parereCISList = [SELECT Id FROM AQP_Parere_CIS__c];
        if(parereCISList.size()>0){
            parereCISList[0].AQP_Stato__c=AQP_Constants.PARERE_STATO_CHIUSO;
            update parereCISList[0];
        }
        Test.stopTest();
    }
    @isTest
    static void afterUpdateTestParereAttesa() {
        Test.startTest();
        List<AQP_Parere_CIS__c> parereCISList = [SELECT Id FROM AQP_Parere_CIS__c];
        if(parereCISList.size()>0){
            parereCISList[0].AQP_Stato__c=AQP_Constants.PARERE_STATO_IN_ATTESA;
            update parereCISList[0];
        }
        Test.stopTest();
    }
}