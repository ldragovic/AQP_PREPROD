/**
 * Created by Do.Migliaccio on 18/09/2024.
 */
@IsTest
public with sharing class AQP_RedirectInvioPECController_Test {
    @TestSetup
    public static void testSetup() {
        User u = new User(
            FirstName = 'first' + System.now(),
            LastName = 'last' + System.now(),
            Username = 'username' + System.now().hour() + System.now().second() + '@aqptest.it',
            AQP_Utente__c = 'ABC123',
            Email = 'aqpemail' + System.now().hour() + System.now().second() + '@aqptest.it',
            Alias = 'piplut',
            CommunityNickname = 'pippo_pluto',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'it_IT',
            ProfileId = AQP_TestDataFactory.getProfileId('System Administrator'),
            TimeZoneSidKey = 'America/Los_Angeles',
            IsActive = true
        );
        insert u;
        AQP_Tassonomia__c t64 = new AQP_Tassonomia__c(
            name = 'Richiesta Scritta - IA64 - Da Utente A Comune',
            AQP_Attivo__c = true,
            AQP_Macrocategoria__c = 'Richiesta Scritta',
            AQP_Categoria__c = 'IA64',
            AQP_Sottocategoria__c = 'Da Utente A Comune',
            AQP_Record_Type_DeveloperName__c = 'AQP_Richiesta_Informazioni_ScrittaIA64',
            Processo__c = 'RichiestaInformazioneScrittaIA64'
        );
        insert t64;

        AQP_Tassonomia__c t65 = new AQP_Tassonomia__c(
            name = 'Richiesta Scritta - IA64 - Da Utente A Comune',
            AQP_Attivo__c = true,
            AQP_Macrocategoria__c = 'Richiesta Scritta',
            AQP_Categoria__c = 'IA65',
            AQP_Sottocategoria__c = 'Da Comune Ad Utente',
            AQP_Record_Type_DeveloperName__c = 'AQP_Richiesta_Informazioni_ScrittaIA64',
            Processo__c = 'RichiestaInformazioneScrittaIA64'
        );
        insert t65;
    }

    @IsTest
    public static void test_getProcesso() {
        User u = [SELECT Id, IsActive, Name FROM User WHERE IsActive = TRUE LIMIT 1];
        System.debug('IsActive: ' + u.IsActive);
        System.debug('Name: ' + u.Name);
        System.runAs(u) {
            AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
                .withAttivo(true)
                .withProcesso('RichiestaInformazioneScrittaIA65')
                .withSommarioRichiesta('Da Comune Ad Utente')
                .withSottoclasse('IA65')
                .withTipoRichiesta('Richiesta Scritta')
                .withName('Richiesta Scritta - IA65 - Da Comune Ad Utente')
                .withRecordType('AQP_Richiesta_Informazioni_ScrittaIA65')
                .buildAndSave();
            Case caseRIIA65 = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.richiestaInformazioniScrittaIA65_RecordTypeId, tassonomia.Id).withMacroCategoria('Richiesta Scritta').withCategoria('IA65').withSottoCategoria('Da Comune Ad Utente').buildAndSave();
            Test.startTest();
            AQP_RedirectInvioPECController.getProcesso(caseRIIA65.Id);
            Test.stopTest();
        }
    }

    @IsTest
    public static void test_getRedirectUrl_true() {
        User u = [SELECT Id, IsActive, Name, AQP_Utente__c FROM User WHERE AQP_Utente__c = 'ABC123' LIMIT 1];
        System.debug('IsActive: ' + u.IsActive);
        System.debug('Name: ' + u.Name);
        System.runAs(u) {
            Case c64 = new Case(RecordTypeId = AQP_Constants.richiestaInformazioniScrittaIA64_RecordTypeId, AQP_Tassonomia__c = [SELECT Id FROM AQP_Tassonomia__c WHERE AQP_Categoria__c = 'IA64' LIMIT 1].Id);
            insert c64;
            system.debug('ownId: ' + c64.OwnerId);
            system.debug('UserId: ' + u.Id);
            Test.startTest();
            AQP_RedirectInvioPECController.getPECRedirectUrl(c64.Id, false);
            Test.stopTest();
        }
    }

    @IsTest
    public static void test_getRedirectUrl_False() {
        User u = [SELECT Id, IsActive, Name, AQP_Utente__c FROM User WHERE AQP_Utente__c = 'ABC123' LIMIT 1];
        System.debug('IsActive: ' + u.IsActive);
        System.debug('Name: ' + u.Name);
        System.runAs(u) {
            Case c65 = new Case(RecordTypeId = AQP_Constants.richiestaInformazioniScrittaIA65_RecordTypeId, AQP_Tassonomia__c = [SELECT Id FROM AQP_Tassonomia__c WHERE AQP_Categoria__c = 'IA65' LIMIT 1].Id, AQP_Data_Ricezione_PEC_Da_Comune_IA65__c = null);
            insert c65;
            system.debug('ownId: ' + c65.OwnerId);
            system.debug('UserId: ' + u.Id);
            Test.startTest();
            AQP_RedirectInvioPECController.getPECRedirectUrl(c65.Id, false);
            Test.stopTest();
        }
    }
}