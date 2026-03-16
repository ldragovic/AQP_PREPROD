@isTest
private with sharing class AQP_sendCaseToAQPTech_Test {
    @isTest
    static void retriveWrapperInformationTest() {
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
        vlocity_cmt__Premises__c premises = new vlocity_cmt__Premises__c();
        insert premises;
        vlocity_cmt__ServicePoint__c serv = new vlocity_cmt__ServicePoint__c();
        serv.vlocity_cmt__PremisesId__c = premises.Id;
        insert serv;
        vlocity_cmt__InventoryItem__c testItem = new vlocity_cmt__InventoryItem__c(
            AQP_Calibro__c = 'MC. 3',
            RecordTypeId = AQP_Constants.CONTATORE_RT,
            vlocity_cmt__Status__c = AQP_Constants.CONTATORE_STATO_ATTIVO,
            vlocity_cmt__SerialNumber__c = '1234567890'
        );
        insert testItem;
        AQP_Materiale_SAP__c materiale = new AQP_Materiale_SAP__c();
        materiale.Name = 'materiale';
        materiale.AQP_ATO__c = 'ato';
        materiale.AQP_Descrizione__c = 'materiale test';
        materiale.AQP_VTWEG__c = '09';
        materiale.AQP_Tipo__c = testItem.vlocity_cmt__SerialNumber__c.mid(2, 1);
        materiale.AQP_Materiale_SAP__c = 'MaterialeSAP';
        insert materiale;
        AQP_Reparti__c rep = new AQP_TestDataFactory.RepartiBuilder('Campania', 'NAPOLI').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
            .withBillingAccount(acc.Id)
            .withMacroCategoria('Letturazione')
            .withCategoria('Servizi Rilevazione')
            .withSottoCategoria('Lettura')
            .withStatus(AQP_Constants.CASE_STATO_CHIUSO)
            .withAbitato(rep.Id)
            .withServicePoint(serv.Id)
            .buildAndSave();
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_Domiciliazione', 'domiciliazione-bancaria', '2000', 'PATCH', '473032ba0fad468796299af8332d568e', 'F6D2dB0d2794479f8D85C508176EFa7A').buildAndSave();
        new AQP_TestDataFactory.AuthKeysAQPTechBuilder('a6x7a0000004esF', '06324204d4f64c44ad271ddfbd3cd835', '022BAEDc34504E669c54E3e2a680a6Dc').buildAndSave();
        Test.startTest();
        AQP_sendCaseToAQPTech.makePostRequest(null);
        AQP_sendCaseToAQPTech.makePostRequest(caseLetturazione.Id);
        Test.stopTest();
    }

    @isTest
    static void retriveWrapperInformationTest2() {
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
        vlocity_cmt__Premises__c premises = new vlocity_cmt__Premises__c();
        insert premises;
        vlocity_cmt__ServicePoint__c serv = new vlocity_cmt__ServicePoint__c();
        serv.vlocity_cmt__PremisesId__c = premises.Id;
        insert serv;
        vlocity_cmt__InventoryItem__c testItem = new vlocity_cmt__InventoryItem__c(
            AQP_Calibro__c = 'MC. 3',
            RecordTypeId = AQP_Constants.CONTATORE_RT,
            vlocity_cmt__Status__c = AQP_Constants.CONTATORE_STATO_ATTIVO,
            vlocity_cmt__SerialNumber__c = '1234567890',
            vlocity_cmt__ServicePointId__c = serv.Id
        );
        insert testItem;
        AQP_Materiale_SAP__c materiale = new AQP_Materiale_SAP__c();
        materiale.Name = 'materiale';
        materiale.AQP_ATO__c = 'ato';
        materiale.AQP_Descrizione__c = 'materiale test';
        materiale.AQP_VTWEG__c = '09';
        materiale.AQP_Tipo__c = testItem.vlocity_cmt__SerialNumber__c.mid(2, 1);
        materiale.AQP_Materiale_SAP__c = 'MaterialeSAP';
        insert materiale;
        AQP_Reparti__c rep = new AQP_TestDataFactory.RepartiBuilder('Campania', 'NAPOLI').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
            .withBillingAccount(acc.Id)
            .withMacroCategoria('Letturazione')
            .withCategoria('Servizi Rilevazione')
            .withSottoCategoria('Lettura')
            .withStatus(AQP_Constants.CASE_STATO_CHIUSO)
            .withAbitato(rep.Id)
            .withServicePoint(serv.Id)
            .buildAndSave();
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_Domiciliazione', 'domiciliazione-bancaria', '2000', 'PATCH', '473032ba0fad468796299af8332d568e', 'F6D2dB0d2794479f8D85C508176EFa7A').buildAndSave();
        new AQP_TestDataFactory.AuthKeysAQPTechBuilder('a6x7a0000004esF', '06324204d4f64c44ad271ddfbd3cd835', '022BAEDc34504E669c54E3e2a680a6Dc').buildAndSave();
        Test.startTest();
        AQP_sendCaseToAQPTech.makePostRequest(caseLetturazione.Id);
        Test.stopTest();
    }
}