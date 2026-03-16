@isTest
private class AQP_UbicazioneImpiantoTriggerHandlerTest {
    @TestSetup
    static void makeData() {
        AQP_Tassonomia__c tax = AQP_TestSetupClass.createTassonomiaDomiciliazione();
        Case testCase = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(tax.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), tax.Id).withMacroCategoria('Domiciliazione').withCategoria('Servizi').withSottoCategoria('Revoca').build();
        insert testCase;

        AQP_Ulteriori_Dettagli__c ud = new AQP_Ulteriori_Dettagli__c();
        ud.AQP_Case__c = testCase.Id;

        AQP_Ubicazione_Impianto__c ubi = new AQP_Ubicazione_Impianto__c();
        ubi.RecordTypeId=AQP_Constants.UBICAZIONE_IMPIANTO_RECORDTYPEID;
        insert ubi;
    }

    @isTest
    public static void testSetAbitato() {
        List<AQP_Ulteriori_Dettagli__c> dettagliList = [SELECT id, AQP_Case__c, AQP_Case__r.AQP_Contract__c, AQP_Case__r.Origin FROM AQP_Ulteriori_Dettagli__c];
        Test.startTest();
        AQP_UbicazioneImpiantoTriggerHandler.setAbitato(new Map<Id, AQP_Ubicazione_Impianto__c>());
        Test.stopTest();
        Case c = [SELECT Id, AQP_Abitato__c FROM Case WHERE Id = :dettagliList[0].AQP_Case__c];
    }
    @isTest
    public static void testCheckEsistenzaImpiantiIdrici() {
        List<AQP_Ulteriori_Dettagli__c> ulterioriDettagliList = [SELECT Id FROM AQP_Ulteriori_Dettagli__c];
        List<AQP_Ubicazione_Impianto__c> ubIdriciList = new List<AQP_Ubicazione_Impianto__c>();
        for (AQP_Ulteriori_Dettagli__c ulterioriDettagli : ulterioriDettagliList) {
            ubIdriciList.add(new AQP_Ubicazione_Impianto__c(AQP_Ulteriori_Dettagli__c = ulterioriDettagli.Id, AQP_Tipo_Impianto__c = 'Idrico'));
        }
        test.startTest();
        try {
            insert ubIdriciList;
        } catch (DmlException e) {
            System.assert(e.getMessage().contains('Errore: non è possibile inserire una nuova ubicazione di tipo Idrico/Integrato in quanto esiste già un record di tale tipologia legato agli Ulteriori Dettagli'));
        }
        test.stopTest();
    }
    @isTest
    private static void getTest() {
        Test.startTest();
        AQP_UbicazioneImpiantoTriggerHandler.afterInsert(new Map<Id, AQP_Ubicazione_Impianto__c>());
        Test.stopTest();
    }
    @isTest
    private static void setAbitatoTest() {
        Map<id, AQP_Ubicazione_Impianto__c> mapLoc = new Map<id, AQP_Ubicazione_Impianto__c>([SELECT id FROM AQP_Ubicazione_Impianto__c]);
        //AQP_UbicazioneImpiantoTriggerHandler.afterUpdate(mapLoc);
    }
    @isTest
    static void testBeforeInsert() {
        // Crea le record di test
        AQP_Ubicazione_Impianto__c testRecords = new AQP_Ubicazione_Impianto__c();

        Test.startTest();
        // Inserisci le record
        insert testRecords;
        Test.stopTest();
    }

    @isTest
    static void testBefore() {
        List<AQP_Ubicazione_Impianto__c> ubiList = [SELECT Id FROM AQP_Ubicazione_Impianto__c WHERE RecordTypeId=: AQP_Constants.UBICAZIONE_IMPIANTO_RECORDTYPEID LIMIT 1];
        if(!ubiList.isEmpty()) {
            Test.startTest();
            ubiList[0].AQP_Consortile__c='S';
            update ubiList[0];
            Test.stopTest();
        }
        
    }

}