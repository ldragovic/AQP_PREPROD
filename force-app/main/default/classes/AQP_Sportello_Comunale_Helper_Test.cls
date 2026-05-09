@IsTest
public with sharing class AQP_Sportello_Comunale_Helper_Test {
    @TestSetup
    public static void makeData() {
        // Recupero del profilo "Sportello Comunale"
        Profile partnerProfile = [SELECT Id FROM Profile WHERE Name = 'Sportello Comunale' LIMIT 1];

        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Verifica Contatore Montato').withTipoRichiesta('Verifica').withSottoclasse('Contatore').withSommarioRichiesta('Montato').withVerbale('Verbale Verifica Contatore').withName('Verifica - Contatore - Montato').buildAndSave();
        Case caseVCM01 = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.VERIFICA_CONTATORE_RECORDTYPEID, tassonomia.Id).withMacroCategoria('Verifica').withCategoria('Contatore').withSottoCategoria('Montato').withStep(1).withIsAllowAssignCase(false).buildAndSave();
        Contact c1 = new Contact();
        c1.FirstName = 'Test';
        c1.LastName = 'IFMContact';
        c1.Phone = '13123421';
        insert c1;
        // Creazione dell'utente partner

        User us = [SELECT id FROM User WHERE id = :UserInfo.getUserId() LIMIT 1];
        System.runAs(us) {
            Account partnerAccount = new Account(Name = 'Comune di Test');
            partnerAccount.Owner = [SELECT id FROM User WHERE id = :UserInfo.getUserId() LIMIT 1];
            partnerAccount.RecordTypeId = [SELECT id, DeveloperName, name FROM RecordType WHERE DeveloperName = 'AQP_Sportello_Comunale' AND SobjectType = 'Account'].Id;
            insert partnerAccount;

            // Creazione del Contact associato all'Account
            Contact partnerContact = new Contact(FirstName = 'Mario', LastName = 'Rossi', Email = 'mario.rossi@example.com', AccountId = partnerAccount.Id);
            insert partnerContact;

            User partnerUser = new User(
                FirstName = 'Mario',
                LastName = 'Rossi',
                Email = 'mario.rossi@example.com',
                Username = 'mario.rossi+' + DateTime.now().getTime() + '@test.com', // username univoco
                Alias = 'mrossi',
                TimeZoneSidKey = 'Europe/Rome',
                LocaleSidKey = 'it_IT',
                EmailEncodingKey = 'UTF-8',
                LanguageLocaleKey = 'it',
                ProfileId = partnerProfile.Id,
                ContactId = partnerContact.Id
            );
            insert partnerUser;
        }
    }

    @IsTest
    public static void test_method1() {
        Case c = [SELECT Id FROM Case LIMIT 1];
        Test.startTest();
        AQP_Sportello_Comnuale_Controller.searchTassonomie('Verifica');
        Test.stopTest();
    }

    @IsTest
    public static void test_method2() {
        AQP_Tassonomia__c t = [SELECT Id FROM AQP_Tassonomia__c LIMIT 1];
        Test.startTest();
        Datetime d = Datetime.now();
        try {
            AQP_Sportello_Comnuale_Controller.createCase(d, 'ciao', t.Id);
        } catch (Exception e) {
        }

        Test.stopTest();
    }

    @IsTest
    public static void test_method3() {
        Test.startTest();
        Datetime d = Datetime.now();
        User u = [SELECT id FROM User WHERE email = 'mario.rossi@example.com' LIMIT 1];
        System.runAs(u) {
            AQP_Sportello_Comnuale_Controller.getMioProfilo();
        }
        Test.stopTest();
    }

    @IsTest
    public static void test_method5() {
        Contact t = [SELECT Id FROM Contact LIMIT 1];
        Test.startTest();
        Datetime d = Datetime.now();
        AQP_Sportello_Comnuale_Controller.updateContact(t.Id, '214421', '421421', '124412', '2123');
        Test.stopTest();
    }

    @IsTest
    public static void test_method6() {
        Case c = [SELECT Id FROM Case LIMIT 1];
        Test.startTest();
        Datetime d = Datetime.now();
        AQP_Sportello_Comnuale_Controller.stampaRicevuta(c.Id);
        Test.stopTest();
    }
}