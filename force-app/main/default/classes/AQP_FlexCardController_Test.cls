@IsTest
public with sharing class AQP_FlexCardController_Test {
    @TestSetup
    public static void makeData() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Verifica Contatore Montato').withTipoRichiesta('Verifica').withSottoclasse('Contatore').withSommarioRichiesta('Montato').withVerbale('Verbale Verifica Contatore').withName('Verifica - Contatore - Montato').buildAndSave();
        Case caseVCM01 = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.VERIFICA_CONTATORE_RECORDTYPEID, tassonomia.Id).withMacroCategoria('Verifica').withCategoria('Contatore').withSottoCategoria('Montato').withStep(1).withIsAllowAssignCase(false).buildAndSave();
    }

    @IsTest
    public static void test_method() {
        Case c = [SELECT Id FROM Case LIMIT 1];
        Test.startTest();
        AQP_FlexCardController.getEngineInfo(c.Id);
        AQP_FlexCardController.getMatrixInfo(c.Id);
        Test.stopTest();
    }
}