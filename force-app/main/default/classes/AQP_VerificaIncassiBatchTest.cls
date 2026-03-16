@isTest
private with sharing class AQP_VerificaIncassiBatchTest {
    @TestSetup
    static void makeData() {
        AQP_Config_Menu_Canale_Pagamenti__c conf = new AQP_Config_Menu_Canale_Pagamenti__c();
        conf.Name = 'Conf Test';
        conf.AQP_Canale_Pagamento__c = 'Assegno';
        conf.AQP_Tipologia_Pagamento__c = 'Assegno Bancario/Circolare';
        insert conf;
    }

    @isTest
    static void runBatchTestDataPagamentoBefore15Days() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Letturazione')
            .withSommarioRichiesta('Lettura')
            .withSottoclasse('Servizi Rilevazione')
            .withTipoRichiesta('Letturazione')
            .withVerbale('Verbale Installazione Lettura Contatore')
            .withName('Letturazione - Servizi Rilevazione - Lettura')
            .buildAndSave();
        //Group testGroupForCase = new Group(DeveloperName = 'BO_COBAM', Name = 'BO_COBAM', Type = 'Queue');
        //insert testGroupForCase;
        //Group testGroup = new Group(DeveloperName = 'BO_COBAM', Name = 'BO_COBAM', Type = 'Queue');
        //insert testGroup;
        Id idGroup = [SELECT Id FROM Group WHERE DeveloperName = 'BO_COBAM' LIMIT 1].Id;
        GroupMember testGroupMember = new GroupMember();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            //QueuesObject testQueue = new QueueSObject(QueueID = testGroupForCase.Id, SObjectType = 'Case');
            //insert testQueue;
            QueuesObject testQueue2 = new QueueSObject(QueueID = idGroup, SObjectType = 'Case');
            insert testQueue2;
            testGroupMember.UserOrGroupId = UserInfo.getUserId();
            testGroupMember.GroupId = testQueue2.QueueId;
            insert testGroupMember;
        }
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withStep(2).withIsAllowAssignCase(false).buildAndSave();
        new AQP_TestDataFactory.ChecklistItemBuilder(caseLetturazione.Id).withAcquisito(true).withNomeDocumento('Ricevuta di pagamento effettuato dal cliente').buildAndSave();
        AQP_Verifica_Incassi__c verifIncassi = new AQP_TestDataFactory.VerificaIncassiBuilder(caseLetturazione.Id)
            .withVerificaIncasso('Negativo')
            .withDataPagamento(Date.today().addDays(-16))
            .withCanalePagamento('Assegno')
            .withImportoPagato(23.0)
            .withNumeroMAV('123')
            .withSportello('12345')
            .withTipologiaPagamento('Assegno Bancario/Circolare')
            .withConfigMenuCanalePagamenti()
            .buildAndSave();
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_verificaIncassi', 'https://aqp-sap-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io', '60000', 'POST', '473032ba0fad468796299af8332d568e', 'F6D2dB0d2794479f8D85C508176EFa7A').buildAndSave();
        Test.startTest();
        String cron = '0 0 2 * * ?';
        System.schedule('AQP_VerificaIncassiScheduler Schedule Job', cron, new AQP_VerificaIncassiScheduler());
        Test.stopTest();
    }

    @isTest
    static void runBatchTestDataPagamentoOk() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Letturazione')
            .withSommarioRichiesta('Lettura')
            .withSottoclasse('Servizi Rilevazione')
            .withTipoRichiesta('Letturazione')
            .withVerbale('Verbale Installazione Lettura Contatore')
            .withName('Letturazione - Servizi Rilevazione - Lettura')
            .buildAndSave();
        //Group testGroupForCase = new Group(DeveloperName = 'BO_COBAM', Name = 'BO_COBAM', Type = 'Queue');
        //insert testGroupForCase;
        //Group testGroup = new Group(DeveloperName = 'BO_COBAM', Name = 'BO_COBAM', Type = 'Queue');
        //insert testGroup;
        Id idGroup = [SELECT Id FROM Group WHERE DeveloperName = 'BO_COBAM' LIMIT 1].Id;
        GroupMember testGroupMember = new GroupMember();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            //QueuesObject testQueue = new QueueSObject(QueueID = testGroupForCase.Id, SObjectType = 'Case');
            //insert testQueue;
            QueuesObject testQueue2 = new QueueSObject(QueueID = idGroup, SObjectType = 'Case');
            insert testQueue2;
            testGroupMember.UserOrGroupId = UserInfo.getUserId();
            testGroupMember.GroupId = testQueue2.QueueId;
            insert testGroupMember;
        }
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withStep(2).withIsAllowAssignCase(false).buildAndSave();
        new AQP_TestDataFactory.FatturaBuilder(caseLetturazione.Id).withNumeroFattura('123456789').buildAndSave();
        new AQP_TestDataFactory.ChecklistItemBuilder(caseLetturazione.Id).withAcquisito(true).withNomeDocumento('Ricevuta di pagamento effettuato dal cliente').buildAndSave();
        AQP_Verifica_Incassi__c verifIncassi = new AQP_TestDataFactory.VerificaIncassiBuilder(caseLetturazione.Id)
            .withVerificaIncasso('Negativo')
            .withDataPagamento(Date.today().addDays(-10))
            .withCanalePagamento('Assegno')
            .withImportoPagato(23.0)
            .withNumeroMAV('123')
            .withSportello('12345')
            .withTipologiaPagamento('Assegno Bancario/Circolare')
            .withConfigMenuCanalePagamenti()
            .buildAndSave();
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_verificaIncassi', 'https://aqp-sap-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io', '60000', 'POST', '473032ba0fad468796299af8332d568e', 'F6D2dB0d2794479f8D85C508176EFa7A').buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseVerificaIncassi());
        String cron = '0 0 2 * * ?';
        System.schedule('AQP_VerificaIncassiScheduler Schedule Job', cron, new AQP_VerificaIncassiScheduler());
        Test.stopTest();
    }
}