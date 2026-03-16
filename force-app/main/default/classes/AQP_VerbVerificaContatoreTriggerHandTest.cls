/**
 * Created by Do.Migliaccio on 01/10/2024.
 */
@IsTest
public with sharing class AQP_VerbVerificaContatoreTriggerHandTest {
    @TestSetup
    public static void makeData(){
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
                .withAttivo(true)
                .withProcesso('Verifica Contatore Montato')
                .withTipoRichiesta('Verifica')
                .withSottoclasse('Contatore')
                .withSommarioRichiesta('Montato')
                .withVerbale('Verbale Verifica Contatore')
                .withName('Verifica - Contatore - Montato')
                .buildAndSave();
        Case caseVCM01 = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.VERIFICA_CONTATORE_RECORDTYPEID, tassonomia.Id)
                .withMacroCategoria('Verifica')
                .withCategoria('Contatore')
                .withSottoCategoria('Montato')
                .withStep(1)
                .withIsAllowAssignCase(false)
                .buildAndSave();

        Case caseVCM02 = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.VERIFICA_CONTATORE_RECORDTYPEID, tassonomia.Id)
                .withMacroCategoria('Verifica')
                .withCategoria('Contatore')
                .withSottoCategoria('Montato')
                .withStep(1)
                .withIsAllowAssignCase(false)
                .buildAndSave();
    }

    @IsTest
    public static void beforeInsertVerbVerifica(){
        List<Case> caseList = new List<Case>([SELECT Id FROM Case]);
        List<AQP_Verbale_Verifica_Contatore__c> listInsert = new List<AQP_Verbale_Verifica_Contatore__c>();
        AQP_Verbale_Verifica_Contatore__c vvc = new AQP_Verbale_Verifica_Contatore__c(
                AQP_Ditta__c = 'Ditta02',
                AQP_tipo__c='1',
                ULM_Report__c = '00001',
                AQP_Partita_IVA__c='07411460723',
                AQP_Case__c = caseList[0].Id);
        listInsert.add(vvc);
        Test.startTest();
        insert listInsert;
        Test.stopTest();
    }

    @IsTest
    public static void doppioVerbaleInsert(){
        List<Case> caseList = new List<Case>([SELECT Id FROM Case]);
        AQP_Verbale_Verifica_Contatore__c dbVerb = new AQP_Verbale_Verifica_Contatore__c(
                AQP_Ditta__c = 'Ditta01',
                AQP_tipo__c='1',
                ULM_Report__c = '00001',
                AQP_Partita_IVA__c='07411460723',
                AQP_Case__c = caseList[0].Id);
        insert dbVerb;

        AQP_Verbale_Verifica_Contatore__c vvc = new AQP_Verbale_Verifica_Contatore__c(
                AQP_Ditta__c = 'Ditta02',
                AQP_tipo__c='1',
                ULM_Report__c = '00001',
                AQP_Partita_IVA__c='07411460723',
                AQP_Case__c = caseList[0].Id);

        Test.startTest();
        insert vvc;
        Test.stopTest();
    }


}