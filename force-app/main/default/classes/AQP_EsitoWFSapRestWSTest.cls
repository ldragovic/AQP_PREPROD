@IsTest
private class AQP_EsitoWFSapRestWSTest {
    @testSetup
    static void setupTestData() {
        AQP_Tassonomia__c taxNuovoAllaccio = AQP_TestSetupClass.createTassonomiaNuovoAllaccio();
        AQP_Tassonomia__c taxNuovoContratto = AQP_TestSetupClass.createTassonomiaNuovoContratto();
        AQP_Tassonomia__c taxNuovoAllaccioMigrato = AQP_TestSetupClass.createTassonomiaNuovoAllaccioMigrato();
        Case caseNuovoAllaccio = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(taxNuovoAllaccio.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), taxNuovoAllaccio.Id).withMacroCategoria('Contrattualistica').withCategoria('Nuova Somministrazione').withSottoCategoria('Nuovo Allaccio').withProcesso('NuovoAllaccio').build();
        vlocity_cmt__ServicePoint__c s = AQP_TestSetupClass.creaServicePoint();
        insert caseNuovoAllaccio;
        Case caseNuovoAllaccioMigrato = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(taxNuovoAllaccioMigrato.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), taxNuovoAllaccioMigrato.Id).withMacroCategoria('Contrattualistica').withCategoria('Nuova Somministrazione').withSottoCategoria('Nuovo Allaccio Migrato').withProcesso('NuovoAllaccioMigrato').build();
        caseNuovoAllaccioMigrato.Status=AQP_Constants.CASE_STATO_CHIUSO;
        caseNuovoAllaccioMigrato.AQP_Migrato__c=true;
        insert caseNuovoAllaccioMigrato;
        Case caseNuovoContratto = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(taxNuovoContratto.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), taxNuovoContratto.Id).withMacroCategoria('Contrattualistica').withCategoria('Nuova Somministrazione').withSottoCategoria('Nuovo Contratto').withProcesso('Nuovo Contratto').withAbitato().build();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('123456789').buildAndSave();
        caseNuovoContratto.AQP_BillingAccount__c=acc.Id;
        caseNuovoContratto.AQP_Service_Point__c=s.Id;
        caseNuovoContratto.AQP_Migrato__c=true;

        insert caseNuovoContratto;
        Task_WFSAP__c taskWF = new Task_WFSAP__c();
        taskWF.AQP_Case__c=caseNuovoContratto.Id;
        taskWF.AQP_idCallout__c='12345678910';
        taskWF.AQP_Nome_WFSAP__c='AQP_InstalloEseguito';
        insert taskWF;
        AQP_Motivo_Attesa__c mot = new AQP_Motivo_Attesa__c();
        mot.AQP_Causale__c='In attesa Esito WF SAP';
        mot.AQP_Responsabilit__c='AQP';
        mot.AQP_Stato__c='Attivo';
        mot.AQP_Tassonomia__c=caseNuovoContratto.AQP_Tassonomia__r.Id;
        insert mot;
        AQP_Causale_d_attesa__c causaleTest = new AQP_Causale_d_attesa__c(
                AQP_Motivo_Attesa__c =mot.Id,
                AQP_Case__c = caseNuovoContratto.Id,
                AQP_Stato_Causale__c = AQP_Constants.CAUSALE_ATTESA_STATO_APERTA,
                AQP_Blocca_Milestone__c = true
        );
        insert causaleTest;
    }
    @isTest
    static void testPostSuccessNuovoAllaccioGruppo1() {
        List<Case> caseList = [SELECT Id,CaseNumber FROM Case WHERE AQP_Processo__c='NuovoAllaccio' LIMIT 1];
        If(!caseList.isEmpty()){
            AQP_EsitoWFSapRestWS.EsitoRequest request = new AQP_EsitoWFSapRestWS.EsitoRequest();
            request.CaseNumber = caseList[0].CaseNumber;
            request.IdCallout = 'IdCalloutTest';
            request.Numero_Preventivo = '001;002';
            request.Numero_OdV = '001';
            request.Numero_Fattura = '001';
            request.Numero_Fattura_Unica = '001';
            request.Codice_Impianto = '001';
            request.ADRNUMBER = '001';
            request.GruppoSAP = '1';
            request.DataRegistrazioneFattura = date.today();
            request.ContrattoAttivato = 'SI';
            request.ESITO = 'KO';
            request.CODESITO = '200';
            request.MESSAGGIO = 'messText';
            request.Codice_ZCOC = '005';
            AQP_EsitoWFSapRestWS.UbicazioneApparecchiatura ubi = new AQP_EsitoWFSapRestWS.UbicazioneApparecchiatura();
            ubi.ID_Apparecchiatura='001';
            ubi.ID_Ubicazione='002';
            List<AQP_EsitoWFSapRestWS.UbicazioneApparecchiatura> ubiList = new List<AQP_EsitoWFSapRestWS.UbicazioneApparecchiatura>();
            ubiList.add(ubi);
            request.Ubicazioni_Apparecchiature=ubiList;
            RestRequest req = new RestRequest();
            req.requestBody = Blob.valueOf(JSON.serialize(request));
            RestContext.request = req;
            AQP_EsitoWFSapRestWS.EsitoResponse response = AQP_EsitoWFSapRestWS.post();
            System.assertEquals('OK', response.ESITO);
            System.assertEquals('IdCalloutTest', response.CODESITO);
            System.assertEquals('Operazione eseguita correttamente', response.MESSAGGIO);
        }
    }
    @isTest
    static void testPostSuccessNuovoAllaccioGruppo2() {
        List<Case> caseList = [SELECT Id,CaseNumber FROM Case WHERE AQP_Processo__c='NuovoAllaccio' LIMIT 1];
        If(!caseList.isEmpty()){
            AQP_EsitoWFSapRestWS.EsitoRequest request = new AQP_EsitoWFSapRestWS.EsitoRequest();
            request.CaseNumber = caseList[0].CaseNumber;
            request.IdCallout = 'IdCalloutTest';
            request.Numero_Preventivo = '001;002';
            request.Numero_OdV = '001';
            request.Numero_Fattura = '001';
            request.Numero_Fattura_Unica = '001';
            request.Codice_Impianto = '001';
            request.ADRNUMBER = '001';
            request.GruppoSAP = '2';
            request.DataRegistrazioneFattura = date.today();
            request.ContrattoAttivato = 'SI';
            request.ESITO = 'KO';
            request.CODESITO = '200';
            request.MESSAGGIO = 'messText';
            request.Codice_ZCOC = '005';
            AQP_EsitoWFSapRestWS.UbicazioneApparecchiatura ubi = new AQP_EsitoWFSapRestWS.UbicazioneApparecchiatura();
            ubi.ID_Apparecchiatura='001';
            ubi.ID_Ubicazione='002';
            List<AQP_EsitoWFSapRestWS.UbicazioneApparecchiatura> ubiList = new List<AQP_EsitoWFSapRestWS.UbicazioneApparecchiatura>();
            ubiList.add(ubi);
            request.Ubicazioni_Apparecchiature=ubiList;
            RestRequest req = new RestRequest();
            req.requestBody = Blob.valueOf(JSON.serialize(request));
            RestContext.request = req;
            AQP_EsitoWFSapRestWS.EsitoResponse response = AQP_EsitoWFSapRestWS.post();
            System.assertEquals('OK', response.ESITO);
            System.assertEquals('IdCalloutTest', response.CODESITO);
            System.assertEquals('Operazione eseguita correttamente', response.MESSAGGIO);
        }
    }
    @isTest
    static void testPostSuccessNuovoContratto() {
        List<Case> caseList = [SELECT Id,CaseNumber FROM Case WHERE AQP_Processo__c='Nuovo Contratto' LIMIT 1];
        If(!caseList.isEmpty()){
            AQP_EsitoWFSapRestWS.EsitoRequest request = new AQP_EsitoWFSapRestWS.EsitoRequest();
            request.CaseNumber = caseList[0].CaseNumber;
            request.IdCallout = '12345678910';
            request.Numero_Preventivo = '001;002';
            request.Numero_OdV = '001';
            request.Numero_Fattura = '001';
            request.Numero_Fattura_Unica = '001';
            request.Codice_Impianto = '001';
            request.ADRNUMBER = '001';
            request.GruppoSAP = '1';
            request.DataRegistrazioneFattura = date.today();
            request.ContrattoAttivato = 'SI';
            request.ESITO = 'OK';
            request.CODESITO = '200';
            request.MESSAGGIO = 'messText';
            request.Codice_ZCOC = '005';
            AQP_EsitoWFSapRestWS.UbicazioneApparecchiatura ubi = new AQP_EsitoWFSapRestWS.UbicazioneApparecchiatura();
            ubi.ID_Apparecchiatura='001';
            ubi.ID_Ubicazione='002';
            List<AQP_EsitoWFSapRestWS.UbicazioneApparecchiatura> ubiList = new List<AQP_EsitoWFSapRestWS.UbicazioneApparecchiatura>();
            ubiList.add(ubi);
            request.Ubicazioni_Apparecchiature=ubiList;
            RestRequest req = new RestRequest();
            req.requestBody = Blob.valueOf(JSON.serialize(request));
            RestContext.request = req;
            AQP_EsitoWFSapRestWS.EsitoResponse response = AQP_EsitoWFSapRestWS.post();
            System.assertEquals('OK', response.ESITO);
            System.assertEquals('12345678910', response.CODESITO);
            System.assertEquals('Operazione eseguita correttamente', response.MESSAGGIO);
        }
    }
    @isTest
    static void testPostKONuovoAllaccioMigrato() {
        List<Case> caseList = [SELECT Id,CaseNumber FROM Case WHERE AQP_Processo__c='NuovoAllaccioMigrato' LIMIT 1];
        If(!caseList.isEmpty()){
            AQP_EsitoWFSapRestWS.EsitoRequest request = new AQP_EsitoWFSapRestWS.EsitoRequest();
            request.CaseNumber = caseList[0].CaseNumber;
            request.IdCallout = 'IdCalloutTest';
            request.Numero_Preventivo = ';';
            request.Numero_OdV = '001';
            request.Numero_Fattura = '001';
            request.Numero_Fattura_Unica = '001';
            request.Codice_Impianto = '001';
            request.ADRNUMBER = '001';
            request.GruppoSAP = '1';
            request.DataRegistrazioneFattura = date.today();
            request.ContrattoAttivato = 'SI';
            request.ESITO = 'OK';
            request.CODESITO = '200';
            request.MESSAGGIO = 'messText';
            request.Codice_ZCOC = '005';
            AQP_EsitoWFSapRestWS.UbicazioneApparecchiatura ubi = new AQP_EsitoWFSapRestWS.UbicazioneApparecchiatura();
            ubi.ID_Apparecchiatura='001';
            ubi.ID_Ubicazione='002';
            List<AQP_EsitoWFSapRestWS.UbicazioneApparecchiatura> ubiList = new List<AQP_EsitoWFSapRestWS.UbicazioneApparecchiatura>();
            ubiList.add(ubi);
            request.Ubicazioni_Apparecchiature=ubiList;
            RestRequest req = new RestRequest();
            req.requestBody = Blob.valueOf(JSON.serialize(request));
            RestContext.request = req;
            AQP_EsitoWFSapRestWS.EsitoResponse response = AQP_EsitoWFSapRestWS.post();
            System.assertEquals('KO', response.ESITO);
            System.assertEquals('IdCalloutTest', response.CODESITO);
            System.assertEquals('Il sistema non è riuscito a recuperare nessun ticket di Nuovo Contratto associato al ticket: '+request.CaseNumber, response.MESSAGGIO);
        }
    }
}