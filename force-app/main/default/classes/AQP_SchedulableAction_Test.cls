@isTest
private with sharing class AQP_SchedulableAction_Test {
    @isTest
    static void executeSchedule() {
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaInnovazione();  
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').buildAndSave();
        vlocity_cmt__ServicePoint__c s = AQP_TestSetupClass.creaServicePoint(); 
        Case c = AQP_TestSetupClass.buildCaseConTassonomia(tax);  
        c.AQP_Service_Point__c = s.Id;
        c.AQP_BillingAccount__c  = acc.Id;
        c.AQP_Data_richiesta__c = Date.today();
        insert c;
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_getSlot', 'https://aqp-sf-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io/api/elencoFascicoli?caseNumber=', '30000', 'GET', '6e23fca2c27a4415a78271d466094c06', 'E4e2B321A0FC4e65a1B033c9010901Be').buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseGetCalendario());
        System.schedule('AQP_SchedulableAction', '0 0 23 * * ?', new AQP_SchedulableAction(c.Id, 'appuntamentoManualeAutomatico', 'nomeIntegrazione'));
        Test.stopTest();
    }

    @isTest
    static void chiusuraVolturaTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Letturazione')
            .withSommarioRichiesta('Lettura')
            .withSottoclasse('Servizi Rilevazione')
            .withTipoRichiesta('Letturazione')
            .withVerbale('Verbale Installazione Lettura Contatore')
            .withName('Letturazione - Servizi Rilevazione - Lettura')
            .buildAndSave();
        AQP_Tassonomia__c tassonomiaInnovazione = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Contrattualistica')
            .withSommarioRichiesta('Con preventivo')
            .withSottoclasse('Voltura con Innovazione')
            .withTipoRichiesta('Contrattualistica')
            .withName('Contrattualistica - Voltura con Innovazione - Con preventivo')
            .buildAndSave();    
        Case caseInnovazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.INNOVAZIONE_CON_VOLTURA_RECORDTYPEID, tassonomiaInnovazione.Id)
            .withMacroCategoria('Contrattualistica')
            .withCategoria('Voltura con Innovazione')
            .withSottoCategoria('Con preventivo')
            .buildAndSave();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').buildAndSave();
        Contract contr = new AQP_TestDataFactory.ContractBuilder(acc.Id).withNumeroContratto('123').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
            .withMacroCategoria('Letturazione')
            .withCategoria('Servizi Rilevazione')
            .withSottoCategoria('Lettura')
            .withContract(contr.Id)
            .build();
        vlocity_cmt__Premises__c premises = new vlocity_cmt__Premises__c();
        insert premises;
        vlocity_cmt__ServicePoint__c serv = new vlocity_cmt__ServicePoint__c();
        serv.vlocity_cmt__PremisesId__c = premises.Id;
        insert serv;
        caseLetturazione.AQP_Service_Point__c = serv.Id;
        caseLetturazione.ParentId = caseInnovazione.Id;
        caseLetturazione.Esito__c = 'Positivo';
        insert caseLetturazione;
        AQP_Integrazioni__c integrazioneTest = new AQP_Integrazioni__c(
            Name = 'AQP_SAP_GetContattoByImpianto',
            AQP_Path__c = 'https://example.com/api',
            AQP_Method__c = 'POST',
            AQP_Client_Id__c = 'your_client_id',
            AQP_Client_Secret__c = 'your_client_secret'
        );
        insert integrazioneTest;
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseCallContrattoAttivoSchedulableAction());
        new AQP_SchedulableAction(caseLetturazione.Id, 'chiusuraVoltura', 'nomeIntegrazione').chiusuraVoltura(null);
        new AQP_SchedulableAction(caseLetturazione.Id, 'chiusuraVoltura', 'nomeIntegrazione').chiusuraVoltura(caseLetturazione.Id);
        Test.stopTest();
    }

    @isTest
    static void chiusuraVolturaTestWithCodiceCA() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Letturazione')
            .withSommarioRichiesta('Lettura')
            .withSottoclasse('Servizi Rilevazione')
            .withTipoRichiesta('Letturazione')
            .withVerbale('Verbale Installazione Lettura Contatore')
            .withName('Letturazione - Servizi Rilevazione - Lettura')
            .buildAndSave();
        AQP_Tassonomia__c tassonomiaInnovazione = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Contrattualistica')
            .withSommarioRichiesta('Con preventivo')
            .withSottoclasse('Voltura con Innovazione')
            .withTipoRichiesta('Contrattualistica')
            .withName('Contrattualistica - Voltura con Innovazione - Con preventivo')
            .buildAndSave();    
        Case caseInnovazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.INNOVAZIONE_CON_VOLTURA_RECORDTYPEID, tassonomiaInnovazione.Id)
            .withMacroCategoria('Contrattualistica')
            .withCategoria('Voltura con Innovazione')
            .withSottoCategoria('Con preventivo')
            .buildAndSave();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').buildAndSave();
        Contract contr = new AQP_TestDataFactory.ContractBuilder(acc.Id).withNumeroContratto('123').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
            .withMacroCategoria('Letturazione')
            .withCategoria('Servizi Rilevazione')
            .withSottoCategoria('Lettura')
            .withBillingAccount(acc.Id)
            .withContract(contr.Id)
            .build();
        vlocity_cmt__Premises__c premises = new vlocity_cmt__Premises__c();
        insert premises;
        vlocity_cmt__ServicePoint__c serv = new vlocity_cmt__ServicePoint__c();
        serv.vlocity_cmt__PremisesId__c = premises.Id;
        insert serv;
        caseLetturazione.AQP_Service_Point__c = serv.Id;
        caseLetturazione.ParentId = caseInnovazione.Id;
        caseLetturazione.Esito__c = 'Positivo';
        insert caseLetturazione;
        AQP_Integrazioni__c integrazioneTest = new AQP_Integrazioni__c(
            Name = 'AQP_SAP_GetContattoByImpianto',
            AQP_Path__c = 'https://example.com/api',
            AQP_Method__c = 'POST',
            AQP_Client_Id__c = 'your_client_id',
            AQP_Client_Secret__c = 'your_client_secret'
        );
        insert integrazioneTest;
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseCallContrattoAttivoSchedulableActionWithCodiceCA());
        //new AQP_SchedulableAction(caseLetturazione.Id, 'chiusuraVoltura', 'nomeIntegrazione').chiusuraVoltura(null);
        new AQP_SchedulableAction(caseLetturazione.Id, 'chiusuraVoltura', 'nomeIntegrazione').chiusuraVoltura(caseLetturazione.Id);
        Test.stopTest();
    }

    @isTest
    static void chiusuraVolturaTestWithCodiceCAAndContract() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Letturazione')
            .withSommarioRichiesta('Lettura')
            .withSottoclasse('Servizi Rilevazione')
            .withTipoRichiesta('Letturazione')
            .withVerbale('Verbale Installazione Lettura Contatore')
            .withName('Letturazione - Servizi Rilevazione - Lettura')
            .buildAndSave();
        AQP_Tassonomia__c tassonomiaInnovazione = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Contrattualistica')
            .withSommarioRichiesta('Con preventivo')
            .withSottoclasse('Voltura con Innovazione')
            .withTipoRichiesta('Contrattualistica')
            .withName('Contrattualistica - Voltura con Innovazione - Con preventivo')
            .buildAndSave();    
        Case caseInnovazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.INNOVAZIONE_CON_VOLTURA_RECORDTYPEID, tassonomiaInnovazione.Id)
            .withMacroCategoria('Contrattualistica')
            .withCategoria('Voltura con Innovazione')
            .withSottoCategoria('Con preventivo')
            .buildAndSave();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').buildAndSave();
        //Contract contr = new AQP_TestDataFactory.ContractBuilder(acc.Id).withNumeroContratto('123').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
            .withMacroCategoria('Letturazione')
            .withCategoria('Servizi Rilevazione')
            .withSottoCategoria('Lettura')
            .withBillingAccount(acc.Id)
            //.withContract(contr.Id)
            .build();
        vlocity_cmt__Premises__c premises = new vlocity_cmt__Premises__c();
        insert premises;
        vlocity_cmt__ServicePoint__c serv = new vlocity_cmt__ServicePoint__c();
        serv.vlocity_cmt__PremisesId__c = premises.Id;
        insert serv;
        caseLetturazione.AQP_Service_Point__c = serv.Id;
        caseLetturazione.ParentId = caseInnovazione.Id;
        caseLetturazione.Esito__c = 'Positivo';
        insert caseLetturazione;
        AQP_Integrazioni__c integrazioneTest = new AQP_Integrazioni__c(
            Name = 'AQP_SAP_GetContattoByImpianto',
            AQP_Path__c = 'https://example.com/api',
            AQP_Method__c = 'POST',
            AQP_Client_Id__c = 'your_client_id',
            AQP_Client_Secret__c = 'your_client_secret'
        );
        insert integrazioneTest;
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseCallContrattoAttivoSchedulableActionWithCodiceCAAndContract(acc.Id));
        //new AQP_SchedulableAction(caseLetturazione.Id, 'chiusuraVoltura', 'nomeIntegrazione').chiusuraVoltura(null);
        new AQP_SchedulableAction(caseLetturazione.Id, 'chiusuraVoltura', 'nomeIntegrazione').chiusuraVoltura(caseLetturazione.Id);
        Test.stopTest();
    }

    @isTest
    static void chiusuraVolturaTestProcessoInnovazione() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Letturazione')
            .withSommarioRichiesta('Lettura')
            .withSottoclasse('Servizi Rilevazione')
            .withTipoRichiesta('Letturazione')
            .withVerbale('Verbale Installazione Lettura Contatore')
            .withName('Letturazione - Servizi Rilevazione - Lettura')
            .buildAndSave();
        AQP_Tassonomia__c tassonomiaInnovazione = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Contrattualistica')
            .withSommarioRichiesta('Con preventivo')
            .withSottoclasse('Voltura con Innovazione')
            .withTipoRichiesta('Contrattualistica')
            .withName('Contrattualistica - Voltura con Innovazione - Con preventivo')
            .buildAndSave();    
        Case caseInnovazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.INNOVAZIONE_CON_VOLTURA_RECORDTYPEID, tassonomiaInnovazione.Id)
            .withMacroCategoria('Contrattualistica')
            .withCategoria('Voltura con Innovazione')
            .withSottoCategoria('Con preventivo')
            .buildAndSave();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').buildAndSave();
        Contract contr = new AQP_TestDataFactory.ContractBuilder(acc.Id).withNumeroContratto('123').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
            .withMacroCategoria('Letturazione')
            .withCategoria('Servizi Rilevazione')
            .withSottoCategoria('Lettura')
            .withContract(contr.Id)
            .withProcesso(AQP_Constants.NOME_PROCESSO_INNOVAZIONE_VOLTURA)
            .build();
        vlocity_cmt__Premises__c premises = new vlocity_cmt__Premises__c();
        insert premises;
        vlocity_cmt__ServicePoint__c serv = new vlocity_cmt__ServicePoint__c();
        serv.vlocity_cmt__PremisesId__c = premises.Id;
        insert serv;
        caseLetturazione.AQP_Service_Point__c = serv.Id;
        caseLetturazione.ParentId = caseInnovazione.Id;
        caseLetturazione.Esito__c = 'Positivo';
        insert caseLetturazione;
        AQP_Integrazioni__c integrazioneTest = new AQP_Integrazioni__c(
            Name = 'AQP_SAP_GetContattoByImpianto',
            AQP_Path__c = 'https://example.com/api',
            AQP_Method__c = 'POST',
            AQP_Client_Id__c = 'your_client_id',
            AQP_Client_Secret__c = 'your_client_secret'
        );
        insert integrazioneTest;
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseCallContrattoAttivoSchedulableAction());
        new AQP_SchedulableAction(caseLetturazione.Id, 'chiusuraVoltura', 'nomeIntegrazione').chiusuraVoltura(null);
        new AQP_SchedulableAction(caseLetturazione.Id, 'chiusuraVoltura', 'nomeIntegrazione').chiusuraVoltura(caseLetturazione.Id);
        Test.stopTest();
    }

    @isTest
    static void chiusuraVolturaTestNegativo() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Letturazione')
            .withSommarioRichiesta('Lettura')
            .withSottoclasse('Servizi Rilevazione')
            .withTipoRichiesta('Letturazione')
            .withVerbale('Verbale Installazione Lettura Contatore')
            .withName('Letturazione - Servizi Rilevazione - Lettura')
            .buildAndSave();
        AQP_Tassonomia__c tassonomiaInnovazione = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Contrattualistica')
            .withSommarioRichiesta('Con preventivo')
            .withSottoclasse('Voltura con Innovazione')
            .withTipoRichiesta('Contrattualistica')
            .withName('Contrattualistica - Voltura con Innovazione - Con preventivo')
            .buildAndSave();    
        Case caseInnovazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.INNOVAZIONE_CON_VOLTURA_RECORDTYPEID, tassonomiaInnovazione.Id)
            .withMacroCategoria('Contrattualistica')
            .withCategoria('Voltura con Innovazione')
            .withSottoCategoria('Con preventivo')
            .buildAndSave();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').buildAndSave();
        Contract contr = new AQP_TestDataFactory.ContractBuilder(acc.Id).withNumeroContratto('123').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
            .withMacroCategoria('Letturazione')
            .withCategoria('Servizi Rilevazione')
            .withSottoCategoria('Lettura')
            .withContract(contr.Id)
            .withProcesso(AQP_Constants.NOME_PROCESSO_INNOVAZIONE_VOLTURA)
            .build();
        vlocity_cmt__Premises__c premises = new vlocity_cmt__Premises__c();
        insert premises;
        vlocity_cmt__ServicePoint__c serv = new vlocity_cmt__ServicePoint__c();
        serv.vlocity_cmt__PremisesId__c = premises.Id;
        insert serv;
        caseLetturazione.AQP_Service_Point__c = serv.Id;
        caseLetturazione.ParentId = caseInnovazione.Id;
        caseLetturazione.Esito__c = 'Negativo';
        insert caseLetturazione;
        AQP_Integrazioni__c integrazioneTest = new AQP_Integrazioni__c(
            Name = 'AQP_SAP_GetContattoByImpianto',
            AQP_Path__c = 'https://example.com/api',
            AQP_Method__c = 'POST',
            AQP_Client_Id__c = 'your_client_id',
            AQP_Client_Secret__c = 'your_client_secret'
        );
        insert integrazioneTest;
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseCallContrattoAttivoSchedulableAction());
        new AQP_SchedulableAction(caseLetturazione.Id, 'chiusuraVoltura', 'nomeIntegrazione').chiusuraVoltura(caseLetturazione.Id);
        Test.stopTest();
    }

    @IsTest
    static void shouldChiusuraCaseDomiciliazioneInvokeTestOK() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('InnovazioneConVoltura')
            .withSommarioRichiesta('Con preventivo')
            .withSottoclasse('Voltura con Innovazione')
            .withTipoRichiesta('Contrattualistica')
            .withName('Innovazione Con Voltura')
            .withRecordType('AQP_Innovazione_Con_Voltura')
            .buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_TestDataFactory.getRecordTypeIdForObject(Case.SObjectType, 'Innovazione Con Voltura'), tassonomia.Id)
            .withMacroCategoria('Contrattualistica')
            .withCategoria('Voltura con Innovazione')
            .withSottoCategoria('Con preventivo')
            .build();
        caseLetturazione.ParentId = new AQP_TestDataFactory.CaseBuilder(AQP_TestDataFactory.getRecordTypeIdForObject(Case.SObjectType, 'Innovazione Con Voltura'), tassonomia.Id)
            .withMacroCategoria('Contrattualistica')
            .withCategoria('Voltura con Innovazione')
            .withSottoCategoria('Con preventivo')
            .buildAndSave()
            .Id;
        caseLetturazione.Esito__c = 'Positivo';
        insert caseLetturazione;
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_Domiciliazione', 'https://example.com/api', '60000', 'POST', '473032ba0fad468796299af8332d568e', 'F6D2dB0d2794479f8D85C508176EFa7A').buildAndSave();
        Test.startTest();
        Database.executeBatch(new AQP_SchedulableAction(caseLetturazione.Id, 'chiusuraCaseDomiciliazioneInvoke', 'nomeIntegrazione'));
        Test.stopTest();
    }

    @IsTest
    static void shouldChiusuraCaseDomiciliazioneInvokeTestKO() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('InnovazioneConVoltura')
            .withSommarioRichiesta('Con preventivo')
            .withSottoclasse('Voltura con Innovazione')
            .withTipoRichiesta('Contrattualistica')
            .withName('Innovazione Con Voltura')
            .withRecordType('AQP_Innovazione_Con_Voltura')
            .buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_TestDataFactory.getRecordTypeIdForObject(Case.SObjectType, 'Innovazione Con Voltura'), tassonomia.Id)
            .withMacroCategoria('Contrattualistica')
            .withCategoria('Voltura con Innovazione')
            .withSottoCategoria('Con preventivo')
            .build();
        caseLetturazione.ParentId = new AQP_TestDataFactory.CaseBuilder(AQP_TestDataFactory.getRecordTypeIdForObject(Case.SObjectType, 'Innovazione Con Voltura'), tassonomia.Id)
            .withMacroCategoria('Contrattualistica')
            .withCategoria('Voltura con Innovazione')
            .withSottoCategoria('Con preventivo')
            .buildAndSave()
            .Id;
        caseLetturazione.Esito__c = 'Negativo';
        insert caseLetturazione;
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_Domiciliazione', 'https://example.com/api', '60000', 'POST', '473032ba0fad468796299af8332d568e', 'F6D2dB0d2794479f8D85C508176EFa7A').buildAndSave();
        Test.startTest();
        Database.executeBatch(new AQP_SchedulableAction(caseLetturazione.Id, 'chiusuraCaseDomiciliazioneInvoke', 'nomeIntegrazione'));
        Test.stopTest();
    }

    @IsTest
    static void shouldAppuntamentoManualeAutomaticoTest() {
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaInnovazione();  
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').buildAndSave();
        vlocity_cmt__ServicePoint__c s = AQP_TestSetupClass.creaServicePoint(); 
        Case c = AQP_TestSetupClass.buildCaseConTassonomia(tax);  
        c.AQP_Service_Point__c = s.Id;
        c.AQP_BillingAccount__c  = acc.Id;
        c.AQP_Data_richiesta__c = Date.today();
        insert c;
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_getSlot', 'https://aqp-sf-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io/api/elencoFascicoli?caseNumber=', '30000', 'GET', '6e23fca2c27a4415a78271d466094c06', 'E4e2B321A0FC4e65a1B033c9010901Be').buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseGetCalendario());
        Database.executeBatch(new AQP_SchedulableAction(c.Id, 'appuntamentoManualeAutomatico', 'nomeIntegrazione'));
        Test.stopTest();
    }
}