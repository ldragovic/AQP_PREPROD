@isTest
private with sharing class AQP_PulsantieraController_Test {
    @isTest
    static void runTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Letturazione')
            .withSommarioRichiesta('Lettura')
            .withSottoclasse('Servizi Rilevazione')
            .withTipoRichiesta('Letturazione')
            .withVerbale('Verbale Installazione Lettura Contatore')
            .withName('Letturazione - Servizi Rilevazione - Lettura')
            .buildAndSave();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').buildAndSave();
        Contract contr = new AQP_TestDataFactory.ContractBuilder(acc.Id).withNumeroContratto('123').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
            .withBillingAccount(acc.Id)
            .withMacroCategoria('Letturazione')
            .withCategoria('Servizi Rilevazione')
            .withSottoCategoria('Lettura')
            .withContract(contr.Id)
            .buildAndSave();
        Task currentTask = new Task();
        currentTask.Status = 'Aperto';
        insert currentTask;
        Task prevTask = new Task();
        prevTask.Status = 'Aperto';
        insert prevTask;
        Test.startTest();
        AQP_PulsantieraController.getAccountInfo(acc.Id);
        AQP_PulsantieraController.getButtonsByObjectPage(null, null);
        AQP_PulsantieraController.getButtonsByObjectPage(null, 'Billing');
        AQP_PulsantieraController.getTaskRelatedToCase(null);
        AQP_PulsantieraController.getCaseInfo(caseLetturazione.Id);
        AQP_PulsantieraController.goBackActionOnCaseSameStep(caseLetturazione.Id, '1', currentTask.Id, prevTask.Id);
        Test.stopTest();
    }

    @isTest
    static void getContractInfoTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Letturazione')
            .withSommarioRichiesta('Lettura')
            .withSottoclasse('Servizi Rilevazione')
            .withTipoRichiesta('Letturazione')
            .withVerbale('Verbale Installazione Lettura Contatore')
            .withName('Letturazione - Servizi Rilevazione - Lettura')
            .buildAndSave();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').buildAndSave();
        Contract contr = new AQP_TestDataFactory.ContractBuilder(acc.Id).withNumeroContratto('123').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
            .withBillingAccount(acc.Id)
            .withMacroCategoria('Letturazione')
            .withCategoria('Servizi Rilevazione')
            .withSottoCategoria('Lettura')
            .withContract(contr.Id)
            .buildAndSave();
        vlocity_cmt__Premises__c premises = new vlocity_cmt__Premises__c();
        insert premises;
        vlocity_cmt__ServicePoint__c serv = new vlocity_cmt__ServicePoint__c();
        serv.vlocity_cmt__PremisesId__c = premises.Id;
        serv.AQP_Stato__c = AQP_Constants.IMPIANTO_STATO_RECEDUTO;
        insert serv;
        Asset ass = new Asset();
        ass.AccountId = acc.Id;
        ass.Name = 'Asset Test';
        ass.vlocity_cmt__ServicePointId__c = serv.Id;
        ass.vlocity_cmt__ActivationDate__c = Date.today();
        insert ass;
        contr.AQP_Asset__c = ass.Id;
        update contr;
        Test.startTest();
        AQP_PulsantieraController.getContractInfo(contr.Id);
        Test.stopTest();
    }
}