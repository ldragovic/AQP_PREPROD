@isTest
private class CaseCreatePDFControllerTest {
    @TestSetup
    public static void makeData() {
        vlocity_cmt__DocumentTemplate__c dt = new AQP_TestDataFactory.VlocityDocumentTemplate().withName('docTemplLettereManutenzioneContatoreV4').buildAndSave();
        vlocity_cmt__DocumentTemplate__c dt2 = new AQP_TestDataFactory.VlocityDocumentTemplate().withName('docTemplLettereManutenzioneContatoreMultiV3').buildAndSave();

        Skip_DocumentGenerationProcess_Trigger__c sdgp = new Skip_DocumentGenerationProcess_Trigger__c(
                AQP_SkipTriggerBoolean__c = false 
        );
        insert sdgp;
         AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
                .withAttivo(true)
                .withProcesso('Manutenzione-Contatore-Consumi Non In Linea')
                .withTipoRichiesta('Manutenzione')
                .withSottoclasse('Contatore')
                .withSommarioRichiesta('Consumi non in linea')
                .withName('Manutenzione-Contatore-Consumi Non In Linea')
                .buildAndSave();
        tassonomia.AQP_PDF_Automatico__c = dt.Id;
        tassonomia.AQP_Generazione_Automatica_PDF__c = true; 
        update tassonomia;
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
    static void testCreatePDFCase2() {
        Consumi_non_in_linea_case__c cnl = new Consumi_non_in_linea_case__c(
                Name = 'cnl01',
                AQP_Counter_Tecnico__c = 2
        );
        insert cnl;
        Test.startTest();
        CaseCreatePDFController.createPDFCase(cnl.Id);
        Test.stopTest();
    }

    @isTest
    static void testGetPDF() {
        Case c = [SELECT id, Consumi_non_in_linea_case__c FROM Case LIMIT 1];
        Test.startTest();
        String pdfId = CaseCreatePDFController.getPDF(c.Id);
        Test.stopTest();
    }
    
    @isTest
    static void testGetPDF2() {
        Consumi_non_in_linea_case__c cnl = new Consumi_non_in_linea_case__c(
                Name = 'cnl01',
                AQP_Counter_Tecnico__c = 2
        );
        insert cnl;
        Test.startTest();
        String pdfId = CaseCreatePDFController.getPDF(cnl.Id);
        Test.stopTest();
    }
}