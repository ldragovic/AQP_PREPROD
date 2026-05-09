@IsTest
private class AQP_EsitoWFPdRRestWsTest {
    @TestSetup
    static void setupData() {
        Account b = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('1234s56789').build();
        b.AQP_Business_Partner__c = '33333';
        insert b;
        Account a = new AQP_TestDataFactory.AccountBuilder()
                .withName('Test Account')
                .withBusinessPartner('100666037599')
                .withContoContrattuale('200001108657')
                .build();
        a.ParentId = b.Id;
        insert a;
        AQP_Tassonomia__c tax = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Fattura Rateizzazione').withSommarioRichiesta('Rateizzazione').withSottoclasse('Fattura').withTipoRichiesta('Fatturazione').withName('Fatturazione - Fattura- Rateizzazione').buildAndSave();
        Case c = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.VOLTURA_RECORDTYPEID, tax.Id).withMacroCategoria('Fatturazione').withCategoria('Fattura').withSottoCategoria('Rateizzazione').build();
        c.AccountId = a.Id;
        c.AQP_BillingAccount__c = b.Id;
        c.AQP_Email_Ricontatto__c = 'pippo@gmail.com';
        Insert c;
        AQP_Motivo_Attesa__c mot = new AQP_Motivo_Attesa__c();
        mot.AQP_Causale__c='In attesa Esito WF SAP';
        mot.AQP_Responsabilit__c='AQP';
        mot.AQP_Stato__c='Attivo';
        mot.AQP_Tassonomia__c=c.AQP_Tassonomia__r.Id;
        insert mot;
        AQP_Causale_d_attesa__c causaleTest = new AQP_Causale_d_attesa__c(
                AQP_Motivo_Attesa__c =mot.Id,
                AQP_Case__c = c.Id,
                AQP_Stato_Causale__c = AQP_Constants.CAUSALE_ATTESA_STATO_APERTA,
                AQP_Blocca_Milestone__c = true
        );
        insert causaleTest;
    }
    @isTest
    static void testPostSuccess() {
        List<Case> caseList = [SELECT Id,CaseNumber FROM Case LIMIT 1];
        if(!caseList.isEmpty()){
            AQP_EsitoWFPdRRestWs.EsitoWFPdrRequest request = new AQP_EsitoWFPdRRestWs.EsitoWFPdrRequest();
            request.CaseNumber = caseList[0].CaseNumber;
            request.IdCallout = 'IdCalloutTest';
            request.ESITO = 'OK';
            request.BLOCCOCA = 'X';
            request.CHECKPEC = 'OK';
            request.CHECKSTAMPA = 'OK';
            request.DOCINTERESSI = 'OK';
            request.NUMEROPDR = '1';
            RestRequest req = new RestRequest();
            req.requestBody = Blob.valueOf(JSON.serialize(request));
            RestContext.request = req;
            AQP_EsitoWFPdRRestWs.EsitoWFPdrResponse response = AQP_EsitoWFPdRRestWs.post();
            AQP_EsitoWFPdRRestWs.chiusuraCausaleAttesa(caseList[0].Id);
        }
    }
    @isTest
    static void testPostMissing() {
        List<Case> caseList = [SELECT Id,CaseNumber FROM Case LIMIT 1];
        if(!caseList.isEmpty()){
            AQP_EsitoWFPdRRestWs.EsitoWFPdrRequest request = new AQP_EsitoWFPdRRestWs.EsitoWFPdrRequest();
            request.CaseNumber = caseList[0].CaseNumber;
            request.ESITO = 'OK';
            RestRequest req = new RestRequest();
            req.requestBody = Blob.valueOf(JSON.serialize(request));
            RestContext.request = req;
            AQP_EsitoWFPdRRestWs.EsitoWFPdrResponse response = AQP_EsitoWFPdRRestWs.post();
            AQP_EsitoWFPdRRestWs.chiusuraCausaleAttesa(caseList[0].Id);
        }
    }
    @isTest
    static void testPostKO() {
        List<Case> caseList = [SELECT Id,CaseNumber FROM Case LIMIT 1];
        if(!caseList.isEmpty()){
            AQP_EsitoWFPdRRestWs.EsitoWFPdrRequest request = new AQP_EsitoWFPdRRestWs.EsitoWFPdrRequest();
            request.CaseNumber = caseList[0].CaseNumber;
            request.IdCallout = 'IdCalloutTest';
            request.ESITO = 'KO';
            request.BLOCCOCA = 'X';
            request.CHECKPEC = 'OK';
            request.CHECKSTAMPA = 'OK';
            request.DOCINTERESSI = 'OK';
            RestRequest req = new RestRequest();
            req.requestBody = Blob.valueOf(JSON.serialize(request));
            RestContext.request = req;
            AQP_EsitoWFPdRRestWs.EsitoWFPdrResponse response = AQP_EsitoWFPdRRestWs.post();
        }
    }
    @isTest
    static void testPostNoTicket() {
        AQP_EsitoWFPdRRestWs.EsitoWFPdrRequest request = new AQP_EsitoWFPdRRestWs.EsitoWFPdrRequest();
        request.CaseNumber = 'OC000000';
        request.IdCallout = 'IdCalloutTest';
        request.ESITO = 'KO';
        request.BLOCCOCA = 'X';
        request.CHECKPEC = 'OK';
        request.CHECKSTAMPA = 'OK';
        request.DOCINTERESSI = 'OK';
        RestRequest req = new RestRequest();
        req.requestBody = Blob.valueOf(JSON.serialize(request));
        RestContext.request = req;
        AQP_EsitoWFPdRRestWs.EsitoWFPdrResponse response = AQP_EsitoWFPdRRestWs.post();
    }
    @isTest
    static void testPostNoReq() {
        AQP_EsitoWFPdRRestWs.EsitoWFPdrRequest request =null;
        RestRequest req = new RestRequest();
        req.requestBody = Blob.valueOf(JSON.serialize(request));
        RestContext.request = req;
        AQP_EsitoWFPdRRestWs.EsitoWFPdrResponse response = AQP_EsitoWFPdRRestWs.post();
    }
}