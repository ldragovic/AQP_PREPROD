@isTest
private with sharing class AQP_PrendiInCaricoControllerTest {
    @isTest
    static void prendiInCaricoTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Letturazione')
            .withSommarioRichiesta('Lettura')
            .withSottoclasse('Servizi Rilevazione')
            .withTipoRichiesta('Letturazione')
            .withVerbale('Verbale Installazione Lettura Contatore')
            .withName('Letturazione - Servizi Rilevazione - Lettura')
            .withRecordTypeUlterioriDettagli('AQP_Ulteriori_Dettagli_Rec_Type')
            .buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
            .withMacroCategoria('Letturazione')
            .withCategoria('Servizi Rilevazione')
            .withSottoCategoria('Lettura')
            .withContract(new AQP_TestDataFactory.ContractBuilder().buildAndSave().Id)
            .withProcesso('Test')
            .withStep(2)
            .buildAndSave();
        Test.startTest();
        AQP_PrendiInCaricoController.prendiInCarico(caseLetturazione.Id);
        caseLetturazione.AQP_Processo__c = 'VerificaIncassi';
        update caseLetturazione;
        AQP_PrendiInCaricoController.prendiInCarico(caseLetturazione.Id);
        caseLetturazione.Status = AQP_Constants.CASE_STATO_CHIUSO;
        update caseLetturazione;
        AQP_PrendiInCaricoController.prendiInCarico(caseLetturazione.Id);
        AQP_PrendiInCaricoController.prendiInCarico(null);
        Test.stopTest();
    }
}