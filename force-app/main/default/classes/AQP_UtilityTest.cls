@isTest
private with sharing class AQP_UtilityTest {
    @TestSetup
    static void makeData(){
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
                .withAttivo(true)
                .withProcesso('Letturazione')
                .withSommarioRichiesta('Lettura')
                .withSottoclasse('Servizi Rilevazione')
                .withTipoRichiesta('Letturazione')
                .withVerbale('Verbale Installazione Lettura Contatore')
                .withName('Letturazione - Servizi Rilevazione - Lettura')
                .buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
                .withMacroCategoria('Letturazione')
                .withCategoria('Servizi Rilevazione')
                .withSottoCategoria('Lettura')
                .build();
        caseLetturazione.AQP_Email_Ricontatto__c = 'emailRicontattoDummy@adummy.it';
        insert caseLetturazione;
    }



    @isTest
    static void sendCustomNotificationTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Letturazione')
            .withSommarioRichiesta('Lettura')
            .withSottoclasse('Servizi Rilevazione')
            .withTipoRichiesta('Letturazione')
            .withVerbale('Verbale Installazione Lettura Contatore')
            .withName('Letturazione - Servizi Rilevazione - Lettura')
            .buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
            .withMacroCategoria('Letturazione')
            .withCategoria('Servizi Rilevazione')
            .withSottoCategoria('Lettura')
            .build();
        caseLetturazione.Esito__c = 'Negativo';
        caseLetturazione.Causale_chiusura__c = 'Informazioni non sufficienti';
        insert caseLetturazione;
        Test.startTest();
        AQP_Utility.sendCustomNotification(null, null, null, null);
        AQP_Utility.chiudiCase(caseLetturazione.Id, '1', '1');
        AQP_Utility.isRastrelliera(caseLetturazione.Id);
        AQP_Utility.thereAreCanneDisponibili(caseLetturazione.Id);
        Test.stopTest();
    }

    @isTest
    static void executeLogQueueable() {
        Test.startTest();
        System.enqueueJob(new AQP_LogQueueable(null, null, null, null, null, 'AQP_Integration_Log'));
        Test.stopTest();
    }

    @IsTest
    static void test_creaRecordComunicazione(){
        Case c = [SELECT Id, AQP_Email_Ricontatto__c FROM Case WHERE AQP_Email_Ricontatto__c='emailRicontattoDummy@adummy.it' LIMIT 1];
        Test.startTest();
        AQP_Utility.creaRecordComunicazione(c,'subject','body',AQP_Constants.COMUNICAZIONE_SMS_RECORDTYPEID);
        Test.stopTest();
    }

    @IsTest
    static void test_daXaY_methods(){
        Test.startTest();
        AQP_Utility.da8a10('20240109');

        Date currentDate = Date.today();
        AQP_Utility.da10a8(currentDate);

        DateTime currentDateTime = System.now();
        AQP_Utility.da10a8(currentDateTime);
        Test.stopTest();
    }

    @IsTest
    static void test_dataConIPunti(){
        Test.startTest();
        AQP_Utility.dataConIPunti('2024-01-09');
        //e il caso in cui è blank
        AQP_Utility.dataConIPunti('');
        Test.stopTest();
    }

    @IsTest
    static void test_replaceWithUnderscore(){
        Test.startTest();
        AQP_Utility.replaceWithUnderscore('AAA__BBB');
        Test.stopTest();
    }

    @IsTest
    static void test_getTipoSomministrazioneFromDescImpianto(){
        Test.startTest();
        AQP_Utility.getTipoSomministrazioneFromDescImpianto('BACM');
        Test.stopTest();
    }

    @IsTest
    static void test_deleteUbicazioni(){
        AQP_Ubicazione_Impianto__c ui01 = new AQP_Ubicazione_Impianto__c(
                Impianto__c='0',
                RecordTypeId = AQP_Constants.UBICAZIONE_FOGNA_RECORDTYPEID
        );
        insert  ui01;

        AQP_Ubicazione_Impianto__c ui02 = new AQP_Ubicazione_Impianto__c(
                Impianto__c='1',
                RecordTypeId = AQP_Constants.UBICAZIONE_FOGNA_RECORDTYPEID
        );
        insert  ui02;

        List<String> listUi = new List<String>();
        listUi.add(ui01.Id);
        listUi.add(ui02.Id);

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator_success());
        AQP_Utility.deleteUbicazioni(listUi);
        Test.stopTest();
    }

    @IsTest
    static void test_riattivaMotoreAdminCallout(){
        Case c = [SELECT Id, AQP_Email_Ricontatto__c FROM Case WHERE AQP_Email_Ricontatto__c='emailRicontattoDummy@adummy.it' LIMIT 1];

        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator_success());
        AQP_Utility.riattivaMotoreAdminCallout(c.Id,'OK','AutorizzazioneScarico');
        Test.stopTest();
    }

    private class MockHttpResponseGenerator_success implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{\n' +
                    '  "MESSAGE": "Ok",\n' +
                    '}');
            res.setStatusCode(200);
            return res;
        }
    }


    @IsTest
    static void test_createCSV(){
        Case c = [SELECT Id, AQP_Nuovo_Contratto__r.AQP_CustomerAccount__r.AQP_Business_Partner__c, AQP_Email_Ricontatto__c,AQP_TICKET_ID__c,AQP_Sottocategoria__c,AQP_Processo__c,AQP_Abitato__r.AQP_Comune__c,AQP_Contract__r.AQP_CustomerAccount__r.AQP_Business_Partner__c,Contact.Name,AQP_Contract__r.AQP_Numero_Contratto__c,AQP_ContrattoOriginario__r.AQP_Numero_Contratto__c,AQP_Contract__r.AQP_Categoria_tariffa__c,AQP_Service_Point__r.vlocity_cmt__PremisesId__r.Name,AQP_Contract__r.StartDate,AQP_Contract__r.EndDate FROM Case WHERE AQP_Email_Ricontatto__c='emailRicontattoDummy@adummy.it' LIMIT 1];
        Test.startTest();
        AQP_Utility.createCSV(c);
        Test.stopTest();
    }

    @IsTest
    static void test_createFile(){
        Test.startTest();
        AQP_Utility.createFile('1','titolo');
        Test.stopTest();
    }

    @IsTest
    static void test_QueueableComunicazioneIA66(){
        Case c = [SELECT Id, AQP_Email_Ricontatto__c FROM Case WHERE AQP_Email_Ricontatto__c='emailRicontattoDummy@adummy.it' LIMIT 1];
        List<Id> caseList = new List<Id>();
        caseList.add(c.Id);
        Test.startTest();
        AQP_Utility.QueueableComunicazioneIA66 qcia66 = new AQP_Utility.QueueableComunicazioneIA66(caseList);
        system.enqueueJob(qcia66);
        Test.stopTest();
    }
}