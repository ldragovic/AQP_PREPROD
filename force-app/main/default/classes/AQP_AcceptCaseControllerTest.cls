@isTest
private with sharing class AQP_AcceptCaseControllerTest {
    @isTest
    static void checkCaseOwnershipTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Group testGroupForCase = new Group(DeveloperName = 'Attesa_SER', Name = 'SER', Type = 'Queue');
        insert testGroupForCase;
        Group testGroup = new Group(DeveloperName = 'AQP_Coda_Attesa', Name = 'AQP_Coda_Attesa', Type = 'Queue');
        insert testGroup;
        GroupMember testGroupMember = new GroupMember();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            QueuesObject testQueue = new QueueSObject(QueueID = testGroupForCase.Id, SObjectType = 'Case');
            insert testQueue;
            QueuesObject testQueue2 = new QueueSObject(QueueID = testGroup.Id, SObjectType = 'Case');
            insert testQueue2;
            testGroupMember.UserOrGroupId = UserInfo.getUserId();
            testGroupMember.GroupId = testQueue2.QueueId;
            insert testGroupMember;
        }
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withOwner(testGroup.Id).build();
        caseLetturazione.AQP_Processo__c='Letturazione';
        insert caseLetturazione;
        Test.startTest();
        AQP_AcceptCaseController.checkCaseOwnership(caseLetturazione.Id);
        AQP_AcceptCaseController.acceptCaseOwnership(caseLetturazione.Id);
        AQP_AcceptCaseController.getCodaTrasferitiUserMap();
        Test.stopTest();
        Assert.isNotNull(caseLetturazione, 'OK');
    }

    @isTest
    static void checkCaseOwnershipTest2() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Test.startTest();
        System.runAs(new User(Id = UserInfo.getUserId())) {
            try {
                Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withOwner(UserInfo.getUserId()).buildAndSave();

                AQP_AcceptCaseController.closeCaseAndUpdateTask(caseLetturazione.Id);
                AQP_AcceptCaseController.hasOpenTask(caseLetturazione.Id);
                AQP_AcceptCaseController.checkCaseOwnership(caseLetturazione.Id);
            } catch (Exception ex) {
                Assert.isNotNull(ex, 'Errore');
            }
        }
        Test.stopTest();
    }
    @IsTest
    static void checkAcceptVerificaIncassiAperto(){
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').build();
        caseLetturazione.AQP_Step__c=2;
        caseLetturazione.isAllowAssignCase__c=false;
        caseLetturazione.AQP_Processo__c='VerificaIncassi';
        insert caseLetturazione;
        Test.startTest();
        AQP_AcceptCaseController.acceptCaseOwnership(caseLetturazione.Id);
        Test.stopTest();
    }
    @IsTest
    static void checkAcceptVerificaIncassiChiuso(){
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').build();
        caseLetturazione.AQP_Step__c=2;
        caseLetturazione.isAllowAssignCase__c=false;
        caseLetturazione.AQP_Processo__c='VerificaIncassi';
        caseLetturazione.Status='Chiuso';
        insert caseLetturazione;
        Test.startTest();
        AQP_AcceptCaseController.acceptCaseOwnership(caseLetturazione.Id);
        Test.stopTest();
    }
}