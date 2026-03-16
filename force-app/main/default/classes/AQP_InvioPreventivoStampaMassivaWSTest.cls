@IsTest
private class AQP_InvioPreventivoStampaMassivaWSTest {
    @testSetup
    static void setupTestData() {
        AQP_Tassonomia__c taxNuovoAllaccio = AQP_TestSetupClass.createTassonomiaNuovoAllaccio();
        Case caseNuovoAllaccio = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(taxNuovoAllaccio.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), taxNuovoAllaccio.Id).withMacroCategoria('Contrattualistica').withCategoria('Nuova Somministrazione').withSottoCategoria('Nuovo Allaccio').withProcesso('NuovoAllaccio').build();
        insert caseNuovoAllaccio;
        AQP_Motivo_Attesa__c mot = new AQP_Motivo_Attesa__c();
        mot.AQP_Causale__c='Attesa Stampa Preventivo';
        mot.AQP_Responsabilit__c='AQP';
        mot.AQP_Stato__c='Attivo';
        mot.AQP_Tassonomia__c=caseNuovoAllaccio.AQP_Tassonomia__r.Id;
        insert mot;
        AQP_Causale_d_attesa__c causaleTest = new AQP_Causale_d_attesa__c(
                AQP_Motivo_Attesa__c =mot.Id,
                AQP_Case__c = caseNuovoAllaccio.Id,
                AQP_Stato_Causale__c = AQP_Constants.CAUSALE_ATTESA_STATO_APERTA,
                AQP_Blocca_Milestone__c = true
        );
        insert causaleTest;
    }
    @isTest
    static void testPost() {
        List<Case> caseList = [SELECT Id,CaseNumber FROM cASE WHERE AQP_Processo__c='NuovoAllaccio'];
        if(!caseList.isEmpty()){
            String jsonRequest = '{"CaseNumber":"'+caseList[0].CaseNumber+'","Numero_Preventivo":"PREV-001","Data_Stampa":"2023-10-08"}';
            RestRequest req = new RestRequest();
            req.requestBody = Blob.valueOf(jsonRequest);
            req.requestUri = '/InvioPreventivoStampaMassiva';
            RestContext.request = req;
            AQP_InvioPreventivoStampaMassivaWS.InvioPreventivoResponse response = AQP_InvioPreventivoStampaMassivaWS.post();
            System.assertEquals('OK', response.ESITO);
            System.assertEquals('200', response.CODESITO);
            System.assertEquals('Dati stampa preventivo salvati correttamente', response.MESSAGGIO);
            Case updatedCase = [SELECT AQP_Numero_Preventivo__c, AQP_Data_Invio_Preventivo__c, AQP_Data_Scadenza_Preventivo__c, AQP_Check_Scadenza_Preventivo__c FROM Case WHERE Id = :caseList[0].Id];
            System.assertEquals('PREV-001', updatedCase.AQP_Numero_Preventivo__c);
            System.assertEquals(Date.valueOf('2023-10-08'), updatedCase.AQP_Data_Invio_Preventivo__c);
            System.assert(updatedCase.AQP_Check_Scadenza_Preventivo__c);
        }
    }
    @isTest
    static void testPost_CaseNotFound() {
        String jsonRequest = '{"CaseNumber":"999999","Numero_Preventivo":"PREV-002","Data_Stampa":"2023-10-08"}';
        RestRequest req = new RestRequest();
        req.requestBody = Blob.valueOf(jsonRequest);
        req.requestUri = '/InvioPreventivoStampaMassiva';
        RestContext.request = req;
        AQP_InvioPreventivoStampaMassivaWS.InvioPreventivoResponse response = AQP_InvioPreventivoStampaMassivaWS.post();
        System.assertEquals('KO', response.ESITO);
        System.assertEquals('Ticket non presente a sistema.', response.MESSAGGIO);
    }
}