@isTest
private with sharing class AQP_ScadenzaFatturaMAVBatchTest {
    @isTest
    static void runBatchTest() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('NuovoAllaccio').withSommarioRichiesta('Nuovo Allaccio').withSottoclasse('Nuova Somministrazione').withTipoRichiesta('Contrattualistica').withName('Contrattualistica - Nuova Somministrazione - Nuovo Allaccio').buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.NUOVO_ALLACCIO_RECORDTYPEID, tassonomia.Id).withMacroCategoria('Contrattualistica').withCategoria('Nuova Somministrazione').withSottoCategoria('Nuovo Allaccio').withStatus('In Attesa').withProcesso('NuovoAllaccio').build();
        caseLetturazione.AQP_Data_Scadenza_MAV__c = Date.today().addDays(-1);
        caseLetturazione.AQP_MAV_Scaduto__c = false;
        caseLetturazione.AQP_Pagamento_avvenuto__c = false;
        insert caseLetturazione;
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_AnnullaLavori', 'https://aqp-aqptech-xapi-lk4oto.d7apug.deu-c1.eu1.cloudhub.io/api/lavori', '60000', 'POST', '06324204d4f64c44ad271ddfbd3cd835', '022BAEDc34504E669c54E3e2a680a6Dc').buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseScadenzaFatturaMAVBatch());
        System.schedule('Test', '0 0 2 * * ?', new AQP_ScadenzaFatturaMAVBatch());
        Test.stopTest();
    }
    @isTest
    static void runBatchTest2() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('InnovazioneVoltura').withSommarioRichiesta('Senza denuncia e con preventivo').withSottoclasse('Subentro e Innovazione').withTipoRichiesta('Contrattualistica').withName('Contrattualistica - Subentro e Innovazione - Senza denuncia e con preventivo').buildAndSave();
        Case caseInn = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.INNOVAZIONE_CON_VOLTURA_RECORDTYPEID, tassonomia.Id).withMacroCategoria('Contrattualistica').withCategoria('Subentro e Innovazione').withSottoCategoria('Senza denuncia e con preventivo').withStatus('In Attesa').withProcesso('InnovazioneVoltura').build();
        vlocity_cmt__ServicePoint__c s = AQP_TestSetupClass.creaServicePoint();
        s.vlocity_cmt__InstallationType__c='IDSE';
        update s;
        caseInn.AQP_Service_Point__c=s.Id;
        caseInn.AQP_Data_Scadenza_MAV__c = Date.today().addDays(-1);
        caseInn.AQP_MAV_Scaduto__c = false;
        caseInn.AQP_Pagamento_avvenuto__c = false;
        caseInn.RecordTypeId=AQP_Constants.INNOVAZIONE_CON_VOLTURA_RECORDTYPEID;
        insert caseInn;
        AQP_Appuntamento__c appNC = AQP_TestSetupClass.creaAppuntamento(caseInn.Id,'ATTIVITA CONCLUSA');
        appNC.AQP_Id_Appuntamento__c = '124124';
        appNC.AQP_STATO_APPUNTAMENTO__c = 'ATTIVITA CONCLUSA';
        appNC.AQP_TIPO_IMPIANTO__c = 'IIDV';
        insert appNC;
        AQP_Mappa__c c= new AQP_Mappa__c();
        c.AQP_Chiave__c='IIDV';
        c.AQP_Valore__c='INTEGRATO';
        c.Name='IIDV';
        insert c;
        AQP_Mappa__c c2= new AQP_Mappa__c();
        c2.AQP_Chiave__c='IDSE';
        c2.AQP_Valore__c='IDRICO';
        c2.Name='IDSE';
        insert c2;
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseScadenzaFatturaMAVBatch());
        System.schedule('Test', '0 0 2 * * ?', new AQP_ScadenzaFatturaMAVBatch());
        Test.stopTest();
    }
}