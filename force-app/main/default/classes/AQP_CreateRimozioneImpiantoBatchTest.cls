@isTest
private with sharing class AQP_CreateRimozioneImpiantoBatchTest {
    @isTest
    static void runBatchTest() {
        AQP_Rimozione_Impianto_Custom_Batch__mdt configBatch = AQP_Rimozione_Impianto_Custom_Batch__mdt.getInstance('Configurazione_Rimozione_Impianto');
        Decimal mesiRimozione = configBatch.AQP_Numero_Mesi__c != null ? configBatch.AQP_Numero_Mesi__c : 6;
        vlocity_cmt__Premises__c premises = new vlocity_cmt__Premises__c();
        insert premises;
        vlocity_cmt__ServicePoint__c serv = new vlocity_cmt__ServicePoint__c();
        serv.vlocity_cmt__PremisesId__c = premises.Id;
        serv.AQP_Stato__c = AQP_Constants.IMPIANTO_STATO_RECEDUTO;
        insert serv;
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('RimozioneImpianto')
            .withSommarioRichiesta('Solo impianto')
            .withSottoclasse('Rimozione')
            .withTipoRichiesta('Contrattualistica')
            .withName('Contrattualistica - Rimozione - Solo impianto')
            .withRecordType('AQP_Rimozione_Impianto')
            .buildAndSave();
        Case caseContrattualistica = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('AQP_Rimozione_Impianto').getRecordTypeId(), tassonomia.Id)
            .withMacroCategoria('Contrattualistica')
            .withCategoria('Rimozione')
            .withSottoCategoria('Solo impianto')
            .withStatus('Chiuso')
            .withServicePoint(serv.Id)
            .buildAndSave();
        Test.startTest();
        AQP_RimozioneImpiantoScheduler.SchedulerMethod(null);
        Test.stopTest();
    }
}