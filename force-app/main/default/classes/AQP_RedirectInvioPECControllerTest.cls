@isTest
private with sharing class AQP_RedirectInvioPECControllerTest {
    @TestSetup
    static void createUserTest() {
        new AQP_TestDataFactory.UserBuilder().buildAndSave();
    }

    @isTest
    static void getPECRedirectUrlTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('RichiestaInformazioneScrittaIA65')
            .withSommarioRichiesta('Da Comune Ad Utente')
            .withSottoclasse('IA65')
            .withTipoRichiesta('Richiesta Scritta')
            .withName('Richiesta Scritta - IA65 - Da Comune Ad Utente')
            .buildAndSave();
        Case caseRichiestaInformazioneScrittaIA65 = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.richiestaInformazioniScrittaIA65_RecordTypeId, tassonomia.Id).withMacroCategoria('Richiesta Scritta').withCategoria('IA65').withSottoCategoria('Da Comune Ad Utente').buildAndSave();
        AQP_Indicatore_Arera__c indicatore = new AQP_TestDataFactory.IndicatoreAreraBuilder('IA65').withDurata(5).withTempoNotificaScadenza(2).withBusinessHours(AQP_TestDataFactory.getBusinessHours('AQP Calendar')).withUnitaDiTempo('Giorni').buildAndSave();
        AQP_AreraMilestoneItem__c milestone = new AQP_AreraMilestoneItem__c();
        milestone.Case__c = caseRichiestaInformazioneScrittaIA65.Id;
        milestone.Indicatore_Arera__c = indicatore.Id;
        insert milestone;
        Test.startTest();
        //AQP_RedirectInvioPECController.getPECRedirectUrl(caseRichiestaInformazioneScrittaIA65.Id);
        caseRichiestaInformazioneScrittaIA65.AQP_Data_Ricezione_PEC_Da_Comune_IA65__c = Datetime.now();
        update caseRichiestaInformazioneScrittaIA65;
        User userTest = [SELECT Id FROM User WHERE Username = 'pippo_pluto@test.com' LIMIT 1];
        System.runAs(userTest) {
            //     AQP_RedirectInvioPECController.getPECRedirectUrl(caseRichiestaInformazioneScrittaIA65.Id);
        }
        System.runAs(new User(Id = userInfo.getUserId())) {
            //     AQP_RedirectInvioPECController.getPECRedirectUrl(caseRichiestaInformazioneScrittaIA65.Id);
        }
        Test.stopTest();
    }
}