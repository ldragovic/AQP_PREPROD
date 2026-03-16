@isTest
private class AQP_CreateCaseShareAsAdminTest {
    @isTest
    static void testDoPost() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(acc.Id, AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').withGruppoLavorazione('Direzione_Commerciale').withOwner(UserInfo.getUserId()).buildAndSave();
        Task t = new Task(AQP_Azione__c = 'ApprovazioneLettera', WhatId = caseLetturazione.Id);
        insert t;
        // Create a test AQP_ApprovazioneLettera__c record
        AQP_ApprovazioneLettera__c testReq = new AQP_ApprovazioneLettera__c(AQP_Case__c = caseLetturazione.Id, AQP_Stato_Richiesta__c = 'In Approvazione', AQP_Approvatore_Alternativo__c = UserInfo.getUserId());
        insert testReq;

        Test.startTest();

        // Call the doPost method
        String result = AQP_CreateCaseShareAsAdmin.doPost(caseLetturazione.Id);

        Test.stopTest();
    }
}