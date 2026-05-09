@isTest
public with sharing class AQP_PC_AlertForteControllerTest {
    @TestSetup
    static void makeData() {
        Account businessAccount = new Account();
        businessAccount.AQP_Business_Partner__c = 'BP-TEST020202';
        Id recordTypePrivato = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('AQP_Privato').getRecordTypeId();
        businessAccount.RecordTypeId = recordTypePrivato;
        businessAccount.Name = 'Mario Testi';
        insert businessAccount;

        Account customerAccount = new Account();
        Id recordTypeBilling = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Billing').getRecordTypeId();
        customerAccount.RecordTypeId = recordTypeBilling;
        customerAccount.Name = 'CA00000777';
        customerAccount.AQP_Conto_Contrattuale__c = 'CA00000777';
        customerAccount.ParentId = businessAccount.Id;
        insert customerAccount;

        Contract contractBilling = new Contract();
        contractBilling.AccountId = customerAccount.Id;
        contractBilling.ContractTerm = 12;
        contractBilling.AQP_CustomerAccount__c = customerAccount.Id;
        contractBilling.AQP_Numero_Contratto__c = '000222';
        insert contractBilling;

        Contact contactAccount = new Contact();
        contactAccount.FirstName = 'Mario';
        contactAccount.LastName = 'Testi';
        contactAccount.AccountId = businessAccount.Id;
        insert contactAccount;

        AQP_Tassonomia__c tassonomiaProva = new AQP_Tassonomia__c();
        tassonomiaProva.Name = 'Servizi - Alert Forti Consumi - Attivazione';
        tassonomiaProva.Processo__c = 'Servizi - Alert Forti Consumi - Attivazione';
        tassonomiaProva.AQP_Macrocategoria__c = 'Servizi';
        tassonomiaProva.AQP_Categoria__c = 'Alert Forti Consumi';
        tassonomiaProva.AQP_Sottocategoria__c = 'Attivazione';
        tassonomiaProva.AQP_Attivo__c = true;
        tassonomiaProva.AQP_Record_Type_DeveloperName__c = 'FortiConsumi';
        insert tassonomiaProva;

        User portalUser = new User();

        Profile p = [SELECT Id FROM Profile WHERE Name = 'AQP Portale Cliente Profile' LIMIT 1];
        String uniqueValue = String.valueOf(DateTime.now().getTime());
        User u = new User(
            LastName = 'TestPrivato',
            Email = 'aqp.internal.' + uniqueValue + '@example.com',
            Username = 'aqp.internal.' + uniqueValue + '@example.com',
            Alias = 'aqpit',
            TimeZoneSidKey = 'Europe/Rome',
            LocaleSidKey = 'it_IT',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'it',
            ProfileId = p.Id,
            contactId = contactAccount.Id
        );
        insert u;

        AQP_Indicatore_Arera__c idArera = new AQP_Indicatore_Arera__c();
        idArera.Name = 'IA19';
        idArera.Durata__c = 30;
        insert idArera;

        Configurazione_Milestone__c configMilestone = new Configurazione_Milestone__c();
        configMilestone.Indicatore_Arera__c = idArera.Id;
        configMilestone.Processo__c = 'NuovoAllaccio';
        configMilestone.Fase__c = '1';
        configMilestone.Operazione__c = '1';
        insert configMilestone;

        AQP_Checklist_Template__c checkTemp = new AQP_Checklist_Template__c();
        checkTemp.AQP_IdClasse__c = '10';
        checkTemp.AQP_IdTitolo__c = '1';
        checkTemp.AQP_Nome_Documento__c = 'Fas simile';
        checkTemp.AQP_Tassonomia__c = tassonomiaProva.Id;
        checkTemp.AQP_Codice_Documento__c = '10';
        insert checkTemp;

        Case draftCase = new Case();
        Id draftCaseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('AQP_PC_Bozza').getRecordTypeId();
        draftCase.Description = 'Test';
        draftCase.OwnerId = u.Id;
        draftCase.AQP_Tassonomia__c = tassonomiaProva.Id;
        draftCase.AQP_Macrocategoria__c = 'Verifica';
        draftCase.AQP_Categoria__c = 'Livello';
        draftCase.AQP_Sottocategoria__c = 'Pressione';

        Map<String, Object> m = new Map<String, Object>{ 'AccolloDebitoria' => 'PARZIALE', 'Inaccessibile' => 'SI' };
        draftCase.AQP_PC_Input_Parameters__c = JSON.serialize(m);

        draftCase.RecordTypeId = draftCaseRecordTypeId;
        insert draftCase;

        AQP_Ulteriori_Dettagli__c ud = new AQP_Ulteriori_Dettagli__c();
        ud.AQP_Moduli_Impegnativi_Contr_Nr__c = 2;
        ud.AQP_Case__c = draftCase.Id;
        insert ud;
    }

    @isTest
    static void attivazioneAlertForteTest() {
        List<String> numeroContratti = new List<String>{ '000222' };
        String phoneNumber = '3383338441111';
        String email = 'p.provato@mail.test.it';
        User u = [SELECT id FROM user WHERE LastName = 'TestPrivato'];
        Test.startTest();
        System.runAs(u) {
            AQP_PC_AlertForteConsumi_Ctrl.attivazioneAlertForteConsumi(numeroContratti, phoneNumber, email, 'WEB');
        }

        Test.stopTest();
    }

    @isTest
    static void attivazioneAlertForteDueTest() {
        String phoneNumber = '3383338441111';
        String email = 'p.provato@mail.test.it';
        User u = [SELECT id FROM user WHERE LastName = 'TestPrivato'];
        Contract contract = [SELECT id FROM Contract LIMIT 1];
        List<String> numeroContratti = new List<String>{ contract.Id };
        Test.startTest();
        System.runAs(u) {
            AQP_PC_AlertForteConsumi_Ctrl.attivazioneAlertForteConsumi(numeroContratti, phoneNumber, email, 'WEB');
        }

        Test.stopTest();
    }

    @isTest
    static void disattivazioneAlertForteTest() {
        List<String> numeroContratti = new List<String>{ '000222' };
        String phoneNumber = '3383338441111';
        String email = 'p.provato@mail.test.it';
        User u = [SELECT id FROM user WHERE LastName = 'TestPrivato'];
        Test.startTest();
        System.runAs(u) {
            AQP_PC_AlertForteConsumi_Ctrl.disattivazioneAlertForteConsumi(numeroContratti, 'WEB');
        }

        Test.stopTest();
    }

    @isTest
    static void disattivazioneAlertForteDueTest() {
        String phoneNumber = '3383338441111';
        String email = 'p.provato@mail.test.it';
        User u = [SELECT id FROM user WHERE LastName = 'TestPrivato'];
        Contract contract = [SELECT id FROM Contract LIMIT 1];
        List<String> numeroContratti = new List<String>{ contract.Id };
        Test.startTest();
        System.runAs(u) {
            AQP_PC_AlertForteConsumi_Ctrl.disattivazioneAlertForteConsumi(numeroContratti, 'WEB');
        }

        Test.stopTest();
    }
}