@IsTest
public class AQP_CloseCaseControllerTest {

    @IsTest
    static void testAssociateContractToCase_Success() {
        Account accParent = new AQP_TestDataFactory.AccountBuilder()
                .withName('BP_OK')
                .withBusinessPartner('BP1')
                .withContoContrattuale('1234s56789').build();
        accParent.AQP_Conto_Contrattuale__c='12341';
        insert accParent;
        Account acc = new AQP_TestDataFactory.AccountBuilder()
                .withName('BP_OK2')
                .withBusinessPartner('BP2')
                .withContoContrattuale('1234456789').buildAndSave();
        vlocity_cmt__Premises__c premises = new vlocity_cmt__Premises__c();
        insert premises;
        vlocity_cmt__ServicePoint__c s = new vlocity_cmt__ServicePoint__c();
        s.vlocity_cmt__ServicePointNumber__c = '80023';
        s.AQP_Codice_Impianto__c = '80023';
        s.AQP_Stato__c = 'Libero';
        s.vlocity_cmt__InstallationType__c = 'IDMA';
        s.vlocity_cmt__PremisesId__c = premises.Id;
        insert s;
        Asset a = new Asset();
        a.Name = 'Asset test';
        a.vlocity_cmt__ServicePointId__c = s.Id;
        a.AccountId = acc.Id;
        insert a;
        Contract newContract = new AQP_TestDataFactory.ContractBuilder(acc.Id)
                .withNumeroContratto('200041108657')
                .build();
        newContract.AQP_Asset__c=a.Id;
        insert newContract;
        Contract oldC = new AQP_TestDataFactory.ContractBuilder(accParent.Id)
                .withNumeroContratto('333')
                .build();
        oldC.AQP_Asset__c=a.Id;
        insert oldC;
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Voltura').withSommarioRichiesta('Servizio').withSottoclasse('Voltura').withTipoRichiesta('Contrattualistica').withName('Contrattualistica - Voltura - Servizio').buildAndSave();
        Case c = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.VOLTURA_RECORDTYPEID, tassonomia.Id).withMacroCategoria('Contrattualistica').withCategoria('Voltura').withSottoCategoria('Servizio').withServicePoint(s.Id).withContract(oldC.Id).buildAndSave();

        AQP_Ulteriori_Dettagli__c ud = new AQP_TestDataFactory.UlterioriDettagliBuilder(c.Id).build();
        ud.AQP_Stato__c='Chiuso';
        ud.AQP_Domiciliazione_bancaria__c='1';
        insert ud;
        AQP_Checklist_Item__c ck = new AQP_Checklist_Item__c(
                AQP_Case__c = c.Id,
                AQP_Obbligatorio_per_l_accettazione__c = 'Y',
                AQP_Acquisito__c = true
        );
        insert ck;
        Task t = new Task(
                WhatId = c.Id,
                Status = 'Open',
                Subject = 'Test Task'
        );
        insert t;

        Test.startTest();
        AQP_CloseCaseController.associateContractToCase(c.Id, newContract.Id);
        Test.stopTest();
    }

    @IsTest
    static void testAssociateContractToCase_KO() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Voltura').withSommarioRichiesta('Servizio').withSottoclasse('Voltura').withTipoRichiesta('Contrattualistica').withName('Contrattualistica - Voltura - Servizio').buildAndSave();
        Case c = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.VOLTURA_RECORDTYPEID, tassonomia.Id).withMacroCategoria('Contrattualistica').withCategoria('Voltura').withSottoCategoria('Servizio').buildAndSave();
        Test.startTest();
        AQP_CloseCaseController.associateContractToCase(c.Id, null);
        Test.stopTest();
    }
    @IsTest
    static void testSearchContracts() {
        Account acct = new AQP_TestDataFactory.AccountBuilder()
                .withName('BP_OK3')
                .withBusinessPartner('BP6')
                .withContoContrattuale('4234s56789').buildAndSave();

        Contract con = new AQP_TestDataFactory.ContractBuilder()
                .withAccount(acct.Id)
                .withNumeroContratto('444')
                .buildAndSave();
        Test.startTest();
        AQP_CloseCaseController.searchContracts('CON1');
        Test.stopTest();
    }
}