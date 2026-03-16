@isTest
private with sharing class AQP_schedaClienteContainerControllerTest {
    @isTest
    static void getContestoTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Letturazione')
            .withSommarioRichiesta('Lettura')
            .withSottoclasse('Servizi Rilevazione')
            .withTipoRichiesta('Letturazione')
            .withVerbale('Verbale Installazione Lettura Contatore')
            .withName('Letturazione - Servizi Rilevazione - Lettura')
            .buildAndSave();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').withRecordType('Condominio').withBusinessPartner('123456789').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
            .withBillingAccount(acc.Id)
            .withMacroCategoria('Letturazione')
            .withCategoria('Servizi Rilevazione')
            .withSottoCategoria('Lettura')
            .withProcesso('Letturazione')
            .buildAndSave();
        Test.startTest();
        //AQP_schedaClienteContainerController.getContesto(acc.Id);
        AQP_schedaClienteContainerController.getContesto(caseLetturazione.Id);
        AQP_schedaClienteContainerController.getConfig(AQP_schedaClienteContainerController.getContesto(acc.Id));
        Test.stopTest();
    }
}