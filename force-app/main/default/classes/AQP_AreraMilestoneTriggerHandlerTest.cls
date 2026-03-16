@isTest
private class AQP_AreraMilestoneTriggerHandlerTest {
    @isTest
    static void testBeforeInsert() {
        // Preparazione dati per test
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaDomiciliazione();
        Case c = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(tax.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), tax.Id).withMacroCategoria('Domiciliazione').withCategoria('Servizi').withSottoCategoria('Revoca').build();

        c.Status = 'Aperto';
        c.AQP_Data_richiesta__c = Datetime.now(); // Data richiesta
        c.AQP_DATA_RICEZIONE_PEC_DA_COMUNE_IA65__c = Datetime.now().addDays(1); // Data ricezione PEC (comune)
        c.AQP_Data_Avvio_Indicatore_IA66__c = Datetime.now().addDays(2); // Data avvio indicatore
        insert c;

        AQP_Indicatore_Arera__c indicatore = new AQP_Indicatore_Arera__c(Durata__c = 5, AQP_Business_Hours__c = [SELECT Id FROM BusinessHours WHERE IsDefault = TRUE].Id, Unita_di_tempo__c = 'Giorni');
        insert indicatore;

        // Test per il caso in cui Data Partenza è popolato dal campo su case
        AQP_AreraMilestoneItem__c amilCase = new AQP_AreraMilestoneItem__c(Indicatore_Arera__c = indicatore.Id, Case__c = c.Id);
        insert amilCase;
    }

    @isTest
    static void testBeforeInsert2() {
        // Preparazione dati per test
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaDomiciliazione();
        Case c = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(tax.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), tax.Id).withMacroCategoria('Domiciliazione').withCategoria('Servizi').withSottoCategoria('Revoca').build();

        c.Status = 'Aperto';
        c.AQP_Data_richiesta__c = Datetime.now(); // Data richiesta
        c.AQP_DATA_RICEZIONE_PEC_DA_COMUNE_IA65__c = Datetime.now().addDays(1); // Data ricezione PEC (comune)
        c.AQP_Data_Avvio_Indicatore_IA66__c = Datetime.now().addDays(2); // Data avvio indicatore
        insert c;

        AQP_Indicatore_Arera__c indicatore = new AQP_Indicatore_Arera__c(Durata__c = 5, AQP_Business_Hours__c = [SELECT Id FROM BusinessHours WHERE IsDefault = TRUE].Id, Unita_di_tempo__c = 'Giorni', AQP_Data_Apertura__c = AQP_Constants.INDICATORE_ARERA_DATA_RICEZIONE_PEC_COMUNE);
        insert indicatore;

        // Test per il caso in cui Data Partenza è popolato dal campo su case
        AQP_AreraMilestoneItem__c amilCase = new AQP_AreraMilestoneItem__c(Indicatore_Arera__c = indicatore.Id, Case__c = c.Id);
        insert amilCase;
    }

    @isTest
    static void testBeforeInsert3() {
        // Preparazione dati per test
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaDomiciliazione();
        Case c = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(tax.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), tax.Id).withMacroCategoria('Domiciliazione').withCategoria('Servizi').withSottoCategoria('Revoca').build();

        c.Status = 'Aperto';
        c.AQP_Data_richiesta__c = Datetime.now(); // Data richiesta
        c.AQP_DATA_RICEZIONE_PEC_DA_COMUNE_IA65__c = Datetime.now().addDays(1); // Data ricezione PEC (comune)
        c.AQP_Data_Avvio_Indicatore_IA66__c = Datetime.now().addDays(2); // Data avvio indicatore
        insert c;

        AQP_Indicatore_Arera__c indicatore = new AQP_Indicatore_Arera__c(Durata__c = 5, AQP_Business_Hours__c = [SELECT Id FROM BusinessHours WHERE IsDefault = TRUE].Id, Unita_di_tempo__c = 'Giorni', AQP_Data_Apertura__c = AQP_Constants.INDICATORE_ARERA_DATA_SOSTITUZIONE_CONTATORE);
        insert indicatore;

        // Test per il caso in cui Data Partenza è popolato dal campo su case
        AQP_AreraMilestoneItem__c amilCase = new AQP_AreraMilestoneItem__c(Indicatore_Arera__c = indicatore.Id, Case__c = c.Id);
        insert amilCase;
    }
}