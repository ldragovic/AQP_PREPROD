@isTest
private class AQP_AreraMilestoneBusinessUtilityTest {
    @testSetup
    static void setup() {
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaDomiciliazione();
        Case testCase = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(tax.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), tax.Id).withMacroCategoria('Domiciliazione').withCategoria('Servizi').withSottoCategoria('Revoca').build();
        insert testCase;

        AQP_AreraMilestoneItem__c amil = new AQP_AreraMilestoneItem__c();
        amil.Case__c = testCase.Id;
        amil.Data_Scadenza__c = System.now().addDays(3);
        amil.AQP_Data_Sospensione__c = System.now().addDays(2);
        insert amil;
    }

    @isTest
    public static void testCalcolaTempoRimanente() {
        Id busHourId = [SELECT Id FROM BusinessHours WHERE IsDefault = TRUE AND IsActive = TRUE].Id;
        Datetime dataScadenza = Datetime.now().addDays(1);

        AQP_AreraMilestoneItem__c amil = [SELECT Id, Data_Partenza__c FROM AQP_AreraMilestoneItem__c LIMIT 1];

        // Test con durata in giorni
        String tempoRimanente1 = AQP_AreraMilestoneBusinessUtility.calcolaTempoRimanente(amil, busHourId, dataScadenza, 'Giorni');

        // Test con durata in ore
        String tempoRimanente2 = AQP_AreraMilestoneBusinessUtility.calcolaTempoRimanente(amil, busHourId, dataScadenza, 'Ore');

        // Test con durata in giorni solari
        String tempoRimanente3 = AQP_AreraMilestoneBusinessUtility.calcolaTempoRimanente(amil, busHourId, dataScadenza, 'Giorni solari');

        // Test con datascadenza null
        String tempoRimanente4 = AQP_AreraMilestoneBusinessUtility.calcolaTempoRimanente(amil, busHourId, null, 'Giorni');

        // Test con businesshour non configurata
        String tempoRimanente5 = AQP_AreraMilestoneBusinessUtility.calcolaTempoRimanente(amil, null, dataScadenza, 'Giorni');
    }
    @isTest
    public static void testCalcolaDataScadenza() {
        Test.startTest();
        Id busHourId = [SELECT Id FROM BusinessHours WHERE IsDefault = TRUE LIMIT 1].Id;
        AQP_AreraMilestoneItem__c amil = [SELECT Id, Data_Partenza__c FROM AQP_AreraMilestoneItem__c LIMIT 1];
        Decimal dayToAdd = 3;
        String unitaTempo = 'Giorni';
        DateTime expectedDate = BusinessHours.add(busHourId, amil.Data_Partenza__c, (Long) dayToAdd * (Long) 24 * 60 * 60 * 1000);
        DateTime actualDate = AQP_AreraMilestoneBusinessUtility.calcolaDataScadenza(amil, busHourId, dayToAdd, unitaTempo);
        Test.stopTest();
    }
    @isTest
    private static void calculateResumeDateTest() {
        Id busHourId = [SELECT Id FROM BusinessHours WHERE IsDefault = TRUE].Id;
        AQP_AreraMilestoneItem__c amil = [SELECT Id, AQP_Data_Sospensione__c, Data_Scadenza__c FROM AQP_AreraMilestoneItem__c LIMIT 1];
        Test.startTest();
        DateTime calculatedDateTime = AQP_AreraMilestoneBusinessUtility.calcolaTempoSospensione(amil, busHourId);
        Test.stopTest();
    }
}