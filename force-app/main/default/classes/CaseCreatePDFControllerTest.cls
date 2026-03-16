@isTest
private class CaseCreatePDFControllerTest {
    @TestSetup
    public static void makeData() {
        vlocity_cmt__DocumentTemplate__c dt = new AQP_TestDataFactory.VlocityDocumentTemplate().withName('docTemplLettereManutenzioneContatoreV4').buildAndSave();

        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Verifica Contatore Montato')
            .withTipoRichiesta('Verifica')
            .withSottoclasse('Contatore')
            .withSommarioRichiesta('Montato')
            .withVerbale('Verbale Verifica Contatore')
            .withName('Verifica - Contatore - Montato')
            .buildAndSave();
        Case caseVCM01 = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.VERIFICA_CONTATORE_RECORDTYPEID, tassonomia.Id).withMacroCategoria('Verifica').withCategoria('Contatore').withSottoCategoria('Montato').withStep(1).withIsAllowAssignCase(false).buildAndSave();
    }
    @isTest
    static void testCreatePDFCase() {
        Case c = [SELECT id FROM Case LIMIT 1];

        Test.startTest();
        CaseCreatePDFController.createPDFCase(c.Id);
        Test.stopTest();
    }

    @isTest
    static void testGetPDF() {
        Case c = [SELECT id, Consumi_non_in_linea_case__c FROM Case LIMIT 1];
        Test.startTest();
        String pdfId = CaseCreatePDFController.getPDF(c.Id);
        Test.stopTest();
    }
}