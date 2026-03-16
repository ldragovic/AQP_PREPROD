@isTest
private class AQP_BatchAssegnazioneServicePointTest {
    @TestSetup
    public static void makeData() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Manutenzione-Contatore-Consumi Non In Linea')
            .withTipoRichiesta('Manutenzione')
            .withSottoclasse('Contatore')
            .withSommarioRichiesta('Consumi non in linea')
            .withName('Manutenzione-Contatore-Consumi Non In Linea')
            .buildAndSave();

        Consumi_non_in_linea_case__c cnl = new Consumi_non_in_linea_case__c(Name = 'cnl01', AQP_Counter_Tecnico__c = 2);
        insert cnl;

        AQP_Reparti__c ab = new AQP_TestDataFactory.RepartiBuilder().buildAndSave();

        Skip_DocumentGenerationProcess_Trigger__c sdgp = new Skip_DocumentGenerationProcess_Trigger__c(AQP_SkipTriggerBoolean__c = false);
        insert sdgp;

        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').buildAndSave();

        vlocity_cmt__Premises__c pr = new vlocity_cmt__Premises__c(Name = 'pr01', AQP_Frazione__c = 'CAIVANO');
        insert pr;

        vlocity_cmt__ServicePoint__c sp = new vlocity_cmt__ServicePoint__c(vlocity_cmt__PremisesId__c = pr.Id, Name = 'sp01');
        insert sp;

        Asset ass = new Asset(Name = 'asset', vlocity_cmt__ServicePointId__c = sp.Id, AccountId = acc.Id);
        insert ass;

        Contract co = new AQP_TestDataFactory.ContractBuilder(acc.Id).build();
        co.AQP_Asset__c = ass.Id;
        insert co;

        Case c01 = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.manutenzioneContatore_RecordTypeId, tassonomia.Id).withMacroCategoria('Manutenzione').withCategoria('Contatore').withSottoCategoria('Consumi non in linea').withStep(1).withContract(co.Id).build();
        c01.AQP_Multi_PDF__c = false;
        c01.AQP_SkipTrigger__c = true;
        insert c01;

        Case c02 = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.manutenzioneContatore_RecordTypeId, tassonomia.Id).withMacroCategoria('Manutenzione').withCategoria('Contatore').withSottoCategoria('Consumi non in linea').withStep(1).withContract(co.Id).build();
        c02.AQP_PDFReadyToMulti__c = true;
        c02.AQP_SkipTrigger__c = true;
        insert c02;
    }

    @IsTest
    public static void test_batch() {
        Test.startTest();
        Id batchId = Database.executeBatch(new AQP_BatchAssegnazioneServicePoint(), 200);
        Test.stopTest();
    }
}