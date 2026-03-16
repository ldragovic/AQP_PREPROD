/**
 * Created by Do.Migliaccio on 04/10/2024.
 */

@IsTest
public with sharing class AQP_ManutenzioneConsumiBatchTest {
    @TestSetup
    public static void makeData(){
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
                .withAttivo(true)
                .withProcesso('Manutenzione-Contatore-Consumi Non In Linea')
                .withTipoRichiesta('Manutenzione')
                .withSottoclasse('Contatore')
                .withSommarioRichiesta('Consumi non in linea')
                .withName('Manutenzione-Contatore-Consumi Non In Linea')
                .buildAndSave();


        Consumi_non_in_linea_case__c cnl = new Consumi_non_in_linea_case__c(
                Name = 'cnl01',
                AQP_Counter_Tecnico__c = 2
        );
        insert cnl;

        Skip_DocumentGenerationProcess_Trigger__c sdgp = new Skip_DocumentGenerationProcess_Trigger__c(
                AQP_SkipTriggerBoolean__c = false
        );
        insert sdgp;

        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').buildAndSave();

        vlocity_cmt__Premises__c pr = new vlocity_cmt__Premises__c(
                Name = 'pr01'
        );
        insert pr;

        vlocity_cmt__ServicePoint__c sp = new vlocity_cmt__ServicePoint__c(
                vlocity_cmt__PremisesId__c = pr.Id,
                Name = 'sp01'
        );
        insert sp;

        Asset ass = new Asset(
                Name = 'asset',
                vlocity_cmt__ServicePointId__c = sp.Id,
                AccountId = acc.Id
        );
        insert ass;

        Contract co = new AQP_TestDataFactory.ContractBuilder(acc.Id)
                .build();
        co.AQP_Asset__c = ass.Id;
        insert co;

        Case c01 = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.manutenzioneContatore_RecordTypeId, tassonomia.Id)
                .withMacroCategoria('Manutenzione')
                .withCategoria('Contatore')
                .withSottoCategoria('Consumi non in linea')
                .withStep(1)
                .withContract(co.Id)
                .build();
        c01.AQP_Multi_PDF__c = false;
        c01.AQP_SkipTrigger__c = true;
        insert c01;

        Case c02 = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.manutenzioneContatore_RecordTypeId, tassonomia.Id)
                .withMacroCategoria('Manutenzione')
                .withCategoria('Contatore')
                .withSottoCategoria('Consumi non in linea')
                .withStep(1)
                .withContract(co.Id)
                .build();
        c02.AQP_PDFReadyToMulti__c = true;
        c02.AQP_SkipTrigger__c = true;
        insert c02;
    }

    @IsTest
    public static void test_batch(){
        List<Case> caseList = new List<Case>([SELECT Id, AQP_Multi_PDF__c, AQP_Macrocategoria__c,AQP_Categoria__c,AQP_Sottocategoria__c,CaseNumber, RecordTypeId,AQP_Contract__r.AQP_Asset__r.vlocity_cmt__ServicePointId__c, AQP_Abitato__c FROM CASE]);
        Consumi_non_in_linea_case__c cnl = [SELECT Id, AQP_Counter_Tecnico__c FROM Consumi_non_in_linea_case__c LIMIT 1];
        Test.startTest();
        Id batchId = Database.executeBatch(new AQP_ManutenzioneConsumiBatch('test',caselist,0,200,'testMulti',cnl), 200);
        Test.stopTest();
    }
}