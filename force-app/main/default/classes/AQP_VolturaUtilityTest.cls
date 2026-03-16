@isTest
private with sharing class AQP_VolturaUtilityTest {
    @isTest
    static void callDomiciliazioneTestEsitoOK() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('InnovazioneConVoltura')
            .withSommarioRichiesta('Con preventivo')
            .withSottoclasse('Voltura con Innovazione')
            .withTipoRichiesta('Contrattualistica')
            .withName('Innovazione Con Voltura')
            .withRecordType('AQP_Innovazione_Con_Voltura')
            .buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_TestDataFactory.getRecordTypeIdForObject(Case.SObjectType, 'Innovazione Con Voltura'), tassonomia.Id)
            .withMacroCategoria('Contrattualistica')
            .withCategoria('Voltura con Innovazione')
            .withSottoCategoria('Con preventivo')
            .build();
        caseLetturazione.ParentId = new AQP_TestDataFactory.CaseBuilder(AQP_TestDataFactory.getRecordTypeIdForObject(Case.SObjectType, 'Innovazione Con Voltura'), tassonomia.Id)
            .withMacroCategoria('Contrattualistica')
            .withCategoria('Voltura con Innovazione')
            .withSottoCategoria('Con preventivo')
            .buildAndSave()
            .Id;
        insert caseLetturazione;
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_Domiciliazione', 'https://example.com/api', '60000', 'POST', '473032ba0fad468796299af8332d568e', 'F6D2dB0d2794479f8D85C508176EFa7A').buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseDomiciliazioneEsitoOK());
        AQP_VolturaUtility.callDomiciliazione(caseLetturazione);
        AQP_VolturaUtility.createTicketRecuperoCrediti(caseLetturazione);
        Test.stopTest();
    }

    @isTest
    static void callDomiciliazioneTestEsitoKO() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('InnovazioneConVoltura')
            .withSommarioRichiesta('Con preventivo')
            .withSottoclasse('Voltura con Innovazione')
            .withTipoRichiesta('Contrattualistica')
            .withName('Innovazione Con Voltura')
            .withRecordType('AQP_Innovazione_Con_Voltura')
            .buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_TestDataFactory.getRecordTypeIdForObject(Case.SObjectType, 'Innovazione Con Voltura'), tassonomia.Id)
            .withMacroCategoria('Contrattualistica')
            .withCategoria('Voltura con Innovazione')
            .withSottoCategoria('Con preventivo')
            .build();
        caseLetturazione.ParentId = new AQP_TestDataFactory.CaseBuilder(AQP_TestDataFactory.getRecordTypeIdForObject(Case.SObjectType, 'Innovazione Con Voltura'), tassonomia.Id)
            .withMacroCategoria('Contrattualistica')
            .withCategoria('Voltura con Innovazione')
            .withSottoCategoria('Con preventivo')
            .buildAndSave()
            .Id;
        insert caseLetturazione;
        new AQP_TestDataFactory.IntegrazioniBuilder('AQP_Domiciliazione', 'https://example.com/api', '60000', 'POST', '473032ba0fad468796299af8332d568e', 'F6D2dB0d2794479f8D85C508176EFa7A').buildAndSave();
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseDomiciliazioneEsitoKO());
        AQP_VolturaUtility.callDomiciliazione(caseLetturazione);
        AQP_VolturaUtility.createTicketRecuperoCrediti(caseLetturazione);
        Test.stopTest();
    }

    @isTest
    static void callContrattoAttivoTestEsitoNegativo() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Letturazione')
            .withSommarioRichiesta('Lettura')
            .withSottoclasse('Servizi Rilevazione')
            .withTipoRichiesta('Letturazione')
            .withVerbale('Verbale Installazione Lettura Contatore')
            .withName('Letturazione - Servizi Rilevazione - Lettura')
            .buildAndSave();
        AQP_Tassonomia__c tassonomiaInnovazione = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Contrattualistica')
            .withSommarioRichiesta('Con preventivo')
            .withSottoclasse('Voltura con Innovazione')
            .withTipoRichiesta('Contrattualistica')
            .withName('Contrattualistica - Voltura con Innovazione - Con preventivo')
            .buildAndSave();    
        Case caseInnovazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.INNOVAZIONE_CON_VOLTURA_RECORDTYPEID, tassonomiaInnovazione.Id)
            .withMacroCategoria('Contrattualistica')
            .withCategoria('Voltura con Innovazione')
            .withSottoCategoria('Con preventivo')
            .buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
            .withMacroCategoria('Letturazione')
            .withCategoria('Servizi Rilevazione')
            .withSottoCategoria('Lettura')
            .build();
        vlocity_cmt__Premises__c premises = new vlocity_cmt__Premises__c();
        insert premises;
        vlocity_cmt__ServicePoint__c serv = new vlocity_cmt__ServicePoint__c();
        serv.vlocity_cmt__PremisesId__c = premises.Id;
        insert serv;
        caseLetturazione.AQP_Service_Point__c = serv.Id;
        caseLetturazione.ParentId = caseInnovazione.Id;
        caseLetturazione.Esito__c = 'Positivo';
        insert caseLetturazione;
        AQP_Integrazioni__c integrazioneTest = new AQP_Integrazioni__c(
            Name = 'AQP_SAP_GetContattoByImpianto',
            AQP_Path__c = 'https://example.com/api',
            AQP_Method__c = 'POST',
            AQP_Client_Id__c = 'your_client_id',
            AQP_Client_Secret__c = 'your_client_secret'
        );
        insert integrazioneTest;
        Test.startTest();
        caseLetturazione = [SELECT Esito__c, AQP_Nuovo_Contratto__c, ParentId, Parent.RecordTypeId, Parent.RecordType.DeveloperName, AQP_Service_Point__r.AQP_Codice_Impianto__c, AQP_BillingAccount__c, AQP_Service_Point__r.Name FROM Case WHERE Id = :caseLetturazione.Id LIMIT 1];
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseCallContrattoAttivo());
        AQP_VolturaUtility.callContrattoAttivo(caseLetturazione);
        AQP_VolturaUtility.checkInnovazione(caseLetturazione);
        Test.stopTest();
    }

    @isTest
    static void callContrattoAttivoTestEsitoPositivo() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Letturazione')
            .withSommarioRichiesta('Lettura')
            .withSottoclasse('Servizi Rilevazione')
            .withTipoRichiesta('Letturazione')
            .withVerbale('Verbale Installazione Lettura Contatore')
            .withName('Letturazione - Servizi Rilevazione - Lettura')
            .buildAndSave();
        AQP_Tassonomia__c tassonomiaInnovazione = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Contrattualistica')
            .withSommarioRichiesta('Con preventivo')
            .withSottoclasse('Voltura con Innovazione')
            .withTipoRichiesta('Contrattualistica')
            .withName('Contrattualistica - Voltura con Innovazione - Con preventivo')
            .buildAndSave();    
        Case caseInnovazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.INNOVAZIONE_CON_VOLTURA_RECORDTYPEID, tassonomiaInnovazione.Id)
            .withMacroCategoria('Contrattualistica')
            .withCategoria('Voltura con Innovazione')
            .withSottoCategoria('Con preventivo')
            .buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
            .withMacroCategoria('Letturazione')
            .withCategoria('Servizi Rilevazione')
            .withSottoCategoria('Lettura')
            .build();
        vlocity_cmt__Premises__c premises = new vlocity_cmt__Premises__c();
        insert premises;
        vlocity_cmt__ServicePoint__c serv = new vlocity_cmt__ServicePoint__c();
        serv.vlocity_cmt__PremisesId__c = premises.Id;
        insert serv;
        caseLetturazione.AQP_Service_Point__c = serv.Id;
        caseLetturazione.ParentId = caseInnovazione.Id;
        caseLetturazione.Esito__c = 'Negativo';
        insert caseLetturazione;
        AQP_Integrazioni__c integrazioneTest = new AQP_Integrazioni__c(
            Name = 'AQP_SAP_GetContattoByImpianto',
            AQP_Path__c = 'https://example.com/api',
            AQP_Method__c = 'POST',
            AQP_Client_Id__c = 'your_client_id',
            AQP_Client_Secret__c = 'your_client_secret'
        );
        insert integrazioneTest;
        Test.startTest();
        caseLetturazione = [SELECT Esito__c, AQP_Nuovo_Contratto__c, ParentId, Parent.RecordTypeId, Parent.RecordType.DeveloperName, AQP_Service_Point__r.AQP_Codice_Impianto__c, AQP_BillingAccount__c, AQP_Service_Point__r.Name FROM Case WHERE Id = :caseLetturazione.Id LIMIT 1];
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseCallContrattoAttivo());
        AQP_VolturaUtility.callContrattoAttivo(caseLetturazione);
        AQP_VolturaUtility.checkInnovazione(caseLetturazione);
        Test.stopTest();
    }

    @isTest
    static void callContrattoAttivoTestEsitoEmpty() {
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Letturazione')
            .withSommarioRichiesta('Lettura')
            .withSottoclasse('Servizi Rilevazione')
            .withTipoRichiesta('Letturazione')
            .withVerbale('Verbale Installazione Lettura Contatore')
            .withName('Letturazione - Servizi Rilevazione - Lettura')
            .buildAndSave();
        AQP_Tassonomia__c tassonomiaInnovazione = new AQP_TestDataFactory.TassonomiaBuilder()
            .withAttivo(true)
            .withProcesso('Contrattualistica')
            .withSommarioRichiesta('Con preventivo')
            .withSottoclasse('Voltura con Innovazione')
            .withTipoRichiesta('Contrattualistica')
            .withName('Contrattualistica - Voltura con Innovazione - Con preventivo')
            .buildAndSave();    
        Case caseInnovazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.INNOVAZIONE_CON_VOLTURA_RECORDTYPEID, tassonomiaInnovazione.Id)
            .withMacroCategoria('Contrattualistica')
            .withCategoria('Voltura con Innovazione')
            .withSottoCategoria('Con preventivo')
            .buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
            .withMacroCategoria('Letturazione')
            .withCategoria('Servizi Rilevazione')
            .withSottoCategoria('Lettura')
            .build();
        vlocity_cmt__Premises__c premises = new vlocity_cmt__Premises__c();
        insert premises;
        vlocity_cmt__ServicePoint__c serv = new vlocity_cmt__ServicePoint__c();
        serv.vlocity_cmt__PremisesId__c = premises.Id;
        insert serv;
        caseLetturazione.AQP_Service_Point__c = serv.Id;
        caseLetturazione.ParentId = caseInnovazione.Id;
        insert caseLetturazione;
        AQP_Integrazioni__c integrazioneTest = new AQP_Integrazioni__c(
            Name = 'AQP_SAP_GetContattoByImpianto',
            AQP_Path__c = 'https://example.com/api',
            AQP_Method__c = 'POST',
            AQP_Client_Id__c = 'your_client_id',
            AQP_Client_Secret__c = 'your_client_secret'
        );
        insert integrazioneTest;
        Test.startTest();
        caseLetturazione = [SELECT Esito__c, AQP_Nuovo_Contratto__c, ParentId, Parent.RecordTypeId, Parent.RecordType.DeveloperName, AQP_Service_Point__r.AQP_Codice_Impianto__c, AQP_BillingAccount__c, AQP_Service_Point__r.Name FROM Case WHERE Id = :caseLetturazione.Id LIMIT 1];
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator.MockResponseCallContrattoAttivo());
        AQP_VolturaUtility.callContrattoAttivo(caseLetturazione);
        AQP_VolturaUtility.checkInnovazione(caseLetturazione);
        Test.stopTest();
    }
}