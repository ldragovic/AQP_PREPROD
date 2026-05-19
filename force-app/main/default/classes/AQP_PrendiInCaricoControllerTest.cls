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
        Contract contractLetturazione = new AQP_TestDataFactory.ContractBuilder().build();
        contractLetturazione.AQP_Categoria_tariffa__c = 'APD2';
        insert contractLetturazione;

        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
            .withMacroCategoria('Letturazione')
            .withCategoria('Servizi Rilevazione')
            .withSottoCategoria('Lettura')
            .withContract(contractLetturazione.Id)
            .withProcesso('Test')
            .withStep(2)
            .buildAndSave();
        Test.startTest();
        AQP_SAPUtility.retWrapper result = AQP_PrendiInCaricoController.prendiInCarico(caseLetturazione.Id);
        System.assertEquals('OK', result.esito, 'Il caso deve essere preso in carico');

        caseLetturazione.AQP_Processo__c = 'VerificaIncassi';
        update caseLetturazione;
        result = AQP_PrendiInCaricoController.prendiInCarico(caseLetturazione.Id);
        System.assertEquals('KOF', result.esito, 'La verifica incassi in attesa deve bloccare la presa in carico');

        caseLetturazione.Status = AQP_Constants.CASE_STATO_CHIUSO;
        update caseLetturazione;
        result = AQP_PrendiInCaricoController.prendiInCarico(caseLetturazione.Id);
        System.assertEquals('KOF', result.esito, 'Il caso chiuso deve restituire errore controllato');

        result = AQP_PrendiInCaricoController.prendiInCarico(null);
        System.assertEquals('KOF', result.esito, 'Un Id nullo deve restituire caso non trovato');
        Test.stopTest();
    }
}