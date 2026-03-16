@isTest
private with sharing class AQP_MilestoneHandlerBatchTest {
    @isTest
    static void runBatchTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').buildAndSave();
        AQP_Motivo_Attesa__c motivoAttesa = new AQP_TestDataFactory.MotivoAttesaBuilder(tassonomia.Id, AQP_Constants.MOTIVO_ATTESA_STATO_ATTIVO, 'Attesa AQP', 'AQP').buildAndSave();
        AQP_Indicatore_Arera__c indicatore = new AQP_TestDataFactory.IndicatoreAreraBuilder('Tipizzazione').withDurata(5).withTempoNotificaScadenza(20).withBusinessHours(AQP_TestDataFactory.getBusinessHours('AQP Calendar')).withUnitaDiTempo('Giorni').buildAndSave();
        AQP_AreraMilestoneItem__c milestone = new AQP_AreraMilestoneItem__c();
        milestone.Case__c = caseLetturazione.Id;
        milestone.Indicatore_Arera__c = indicatore.Id;
        milestone.Active__c = true;
        milestone.Data_Scadenza__c = System.now();
        insert milestone;
        Test.startTest();
        Database.executeBatch(new AQP_MilestoneHandlerBatch());
        Test.stopTest();
    }

    @isTest
    static void runBatchTest2() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').buildAndSave();
        AQP_Motivo_Attesa__c motivoAttesa = new AQP_TestDataFactory.MotivoAttesaBuilder(tassonomia.Id, AQP_Constants.MOTIVO_ATTESA_STATO_ATTIVO, 'Attesa AQP', 'AQP').buildAndSave();
        AQP_Indicatore_Arera__c indicatore = new AQP_TestDataFactory.IndicatoreAreraBuilder('Tipizzazione').withDurata(5).withTempoNotificaScadenza(2).withBusinessHours(AQP_TestDataFactory.getBusinessHours('AQP Calendar')).withUnitaDiTempo('Giorni').buildAndSave();
        AQP_AreraMilestoneItem__c milestone = new AQP_AreraMilestoneItem__c();
        milestone.Case__c = caseLetturazione.Id;
        milestone.Indicatore_Arera__c = indicatore.Id;
        milestone.Active__c = true;
        insert milestone;
        Test.startTest();
        Database.executeBatch(new AQP_MilestoneHandlerBatch());
        Test.stopTest();
    }

    @isTest
    static void runBatchTest3() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('Letturazione').withSommarioRichiesta('Lettura').withSottoclasse('Servizi Rilevazione').withTipoRichiesta('Letturazione').withVerbale('Verbale Installazione Lettura Contatore').withName('Letturazione - Servizi Rilevazione - Lettura').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id).withMacroCategoria('Letturazione').withCategoria('Servizi Rilevazione').withSottoCategoria('Lettura').buildAndSave();
        AQP_Motivo_Attesa__c motivoAttesa = new AQP_TestDataFactory.MotivoAttesaBuilder(tassonomia.Id, AQP_Constants.MOTIVO_ATTESA_STATO_ATTIVO, 'Attesa AQP', 'AQP').buildAndSave();
        AQP_Indicatore_Arera__c indicatore = new AQP_TestDataFactory.IndicatoreAreraBuilder('Tipizzazione').withDurata(5).withTempoNotificaScadenza(2).withBusinessHours(AQP_TestDataFactory.getBusinessHours('AQP Calendar')).withUnitaDiTempo('Giorni').buildAndSave();
        AQP_AreraMilestoneItem__c milestone = new AQP_AreraMilestoneItem__c();
        milestone.Case__c = caseLetturazione.Id;
        milestone.Indicatore_Arera__c = indicatore.Id;
        milestone.Active__c = true;
        insert milestone;
        Test.startTest();
        //Database.executeBatch(new AQP_MilestoneHandlerBatch());
        System.schedule('AQP_GestioneMilestoneScheduler', '0 0 23 * * ?', new AQP_GestioneMilestoneScheduler());
        Test.stopTest();
    }
}