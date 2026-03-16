@isTest
private class AQP_ApexEngineValidationTest {
    @testSetup
    private static void prepareTestData() {
  
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder()
        .withAttivo(true)
        .withProcesso('Letturazione')
        .withSommarioRichiesta('Lettura')
        .withSottoclasse('Servizi Rilevazione')
        .withTipoRichiesta('Letturazione')
        .withVerbale('Verbale Installazione Lettura Contatore')
        .withName('Letturazione - Servizi Rilevazione - Lettura')
        .withinvioCaseSAP(true)
        .buildAndSave();
        Case caseLetturazione = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.letturazione_RecordTypeId, tassonomia.Id)
        .withMacroCategoria('Letturazione')
        .withCategoria('Servizi Rilevazione')
        .withSottoCategoria('Lettura')
        .withAbitato()
        .withDataRichiesta(System.now())
        .withStep(2)
        .buildAndSave();

        Account testAccount = new AQP_TestDataFactory.AccountBuilder()
            .withName('Test Account')
            .withBusinessPartner('1000037599')
            .withContoContrattuale('200001108657')
            .buildAndSave();
        vlocity_cmt__ServicePoint__c serpo = AQP_TestSetupClass.creaServicePoint();

        vlocity_cmt__ServicePoint__c s = new vlocity_cmt__ServicePoint__c();
        vlocity_cmt__Premises__c prem = new vlocity_cmt__Premises__c();
        prem.vlocity_cmt__UnitNumber__c = '12';
        prem.vlocity_cmt__City__c = 'CAIVANO';
        prem.vlocity_cmt__StreetAddress__c = 'PARCO VERDE';
        insert prem;
        s.vlocity_cmt__PremisesId__c = prem.Id;
        s.vlocity_cmt__ServicePointNumber__c = '2121180023';
        s.AQP_Codice_Impianto__c = '2121180023';
        s.AQP_Stato__c = 'Libero';
        s.AQP_Impianto_Padre__c = serpo.Id;
        insert s;
        AQP_Stradario__c str = new AQP_Stradario__c();
        str.AQP_HOUSENUM_H__c = '999';
        str.AQP_HOUSENUM_L__c = '0';
        str.AQP_CITY_PART__c = 'CAIVANO';
        str.AQP_CITYP_PART__c = 'CAIVANO';
        str.AQP_STREET__c = 'PARCO VERDE';
        insert str;

        AQP_Tassonomia__c taxInformazioni = AQP_TestSetupClass.createTassonomiaRichiestaInfo();
        AQP_Tassonomia__c taxNuovoAllaccio = AQP_TestSetupClass.createTassonomiaNuovoAllaccio();
        AQP_Tassonomia__c taxInnovazione = AQP_TestSetupClass.createTassonomiaInnovazione();
        AQP_Tassonomia__c taxNuovoContratto = AQP_TestSetupClass.createTassonomiaNuovoContratto();
        AQP_Tassonomia__c taxVariaz = AQP_TestSetupClass.createTassonomiaVariazDatiFiscali();
        AQP_Tassonomia__c taxVariazRec = AQP_TestSetupClass.createTassonomiaVariazDatiRecapito();
        AQP_Tassonomia__c taxNoWeb = AQP_TestSetupClass.createTassonomiaDomiciliazione();
        Contract contratto = new AQP_TestDataFactory.ContractBuilder()
            .withAccount(testAccount.Id)
            .withNumeroContratto('200001108657') 
            .buildAndSave();
        contratto.AQP_Categoria_tariffa__c = 'APD2';
        contratto.AQP_Operando_AF_NUMCO__c = '1';
        update contratto;
        Group backOfficeGroup = new Group(Name = 'Compartimento_BackOffice', DeveloperName = 'Compartimento_BackOffice');
        insert backOfficeGroup;

        AQP_Reparti__c reparto = new AQP_Reparti__c(AQP_Comune__c = 'BARI');
        insert reparto;

        AQP_Comune_Catastale__c comuneCatastale = new AQP_Comune_Catastale__c(AQP_CODICE_COMUNE__c = 'A662', Name = 'BARI');
        insert comuneCatastale;
        
        AQP_Codici_Ateco__c codiceAteco = new AQP_TestDataFactory.CodiciAtecoBuilder().build();
        codiceAteco.Name = 'A-01.11.20';
        codiceAteco.AQP_Descrizione__c = 'Codice Ateco';
        insert codiceAteco;


        Group codaAssegnataria = new Group(Type = 'Queue', Name = 'gruppo front office', DeveloperName = 'gruppo_front_office');
        insert codaAssegnataria;

        AQP_Stradario__c stradario = new AQP_TestDataFactory.StradarioBuilder('1', '10', 'VIA XI FEBBRAIO', 'ASCOLI SATRIANO').buildAndSave(); // Usa i valori appropriati
        AQP_Stradario__c stradarioB = new AQP_TestDataFactory.StradarioBuilder('1', '10', 'Strada da denominarsi', 'BARI').buildAndSave(); // Usa i valori appropriati

        AQP_Indicatore_Arera__c indicatore10 = new AQP_TestDataFactory.IndicatoreAreraBuilder('IA10').withDurata(5).withTempoNotificaScadenza(20).withBusinessHours(AQP_TestDataFactory.getBusinessHours('AQP Calendar')).withUnitaDiTempo('Giorni').buildAndSave();
        AQP_Indicatore_Arera__c indicatore05 = new AQP_TestDataFactory.IndicatoreAreraBuilder('IA05CS-IA06CS').withDurata(5).withTempoNotificaScadenza(20).withBusinessHours(AQP_TestDataFactory.getBusinessHours('AQP Calendar')).withUnitaDiTempo('Giorni').buildAndSave();
    
        
        Case tktPadre = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.NUOVO_ALLACCIO_RECORDTYPEID, taxNuovoAllaccio.Id)
            .withAccount(testAccount.Id)
            .withMacroCategoria('CONTRATTUALISTICA')
            .withCategoria('NUOVA SOMMINISTRAZIONE')
            .withSottoCategoria('NUOVO ALLACCIO')
            .withServicePoint(s.Id)
            .withTicketId('OC0000023018113') 
            .withContract(contratto.id)
            .withStatus('Assegnato')
            .withEsito('Positivo')
            .buildAndSave();
            tktPadre.AQP_Stato_Preventivo__c = 'ULTI';
            tktPadre.AQP_Contatore_Accessibile__c = 'No';
            update tktPadre;

        Case caseNuovoAllaccioPadre = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(taxNuovoAllaccio.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), taxNuovoAllaccio.Id)
            .withMacroCategoria('Contrattualistica')
            .withCategoria('Nuova Somministrazione')
            .withSottoCategoria('Nuovo Allaccio')
            .withProcesso('NuovoAllaccio')
            .withTicketId('OC0000023018785')
            .withStatus('Assegnato')
            .withEsito('Positivo')
            .withServicePoint(serpo.Id)
            .withParentCase(tktPadre.id)
            .buildAndSave();
            caseNuovoAllaccioPadre.AQP_Stato_Preventivo__c = 'ULTI';
            caseNuovoAllaccioPadre.AQP_Contatore_Accessibile__c = 'No';
            caseNuovoAllaccioPadre.AQP_Tipologia__c = 'Rateizzazione';
            caseNuovoAllaccioPadre.AQP_Impianto_Padre__c = s.id; 
            update caseNuovoAllaccioPadre;

            Task task = new Task(Subject = 'Task Test', WhatId = tktPadre.Id, Status = 'Open');
            insert task;

    }


    @isTest
    static void invokeMethodTestA() {

        String tkPadre = [SELECT AQP_Ticket_ID__c FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' AND ParentId != null LIMIT 1].id;    
        List<AQP_ApexEngineValidation.Validazione> lsValidazione = new List<AQP_ApexEngineValidation.Validazione>();
        List<String> ls = new List<String>{
            'warningVisureCatastali',
            'checkEsistenzaCaseApertoDiVolturaSulContratto',
            'checkEsistenzaCaseApertoDiRecessoSulContratto',
            'checkEsistenzaCaseApertoDiVerificaContatoreSulContratto',
            'checkEsistenzaServiceMeterContatoreSulCase',
            'checkParereSascuChiuso',
            'checkEsistenzaUlterioreCaseSuStessoBPeStessaUbiFornitura',
            'completamentoDatiPresenteEChiuso',
            'preventivofirmatoCompletamentoDati',
            'contrattoFirmatoCompletamentoDati',
            'checkVariazioniClienti',
            'checkUbicazioneImpianto',
            'dataEsecuzioneAppuntamentoPresenteSulCase',
            'nuovoAllaccioPresenteSulCase',
            'nuovoAllaccioPadreChiusoPositivo',
            'impiantoDelCasePadreSenzaContrattoAttivo',
            'checkViaUbicazioneImpianto',
            'checkImpiantoAttivo',
            'checkEsitoNuovoAllaccio',
            'checkCasePadreNuovoAllaccioFiglio',
            'checkDataRispostaScritta',
            'checkCasePadreNuovoAllaccioFiglioStepBackOffice',
            'checkLocalitaMancanzaContratto',
            'checkTicketNuovoContrattoManuale',
            'checkEsistenzaUbicazioneInsediamento',
            'checkStatoImpiantoLiberoNuovoContratto',
            'coerenzaAbitatoUbicazioneImpianto'
        };
        
        for (String t : ls) {
            AQP_ApexEngineValidation.Validazione val = new AQP_ApexEngineValidation.Validazione();
            val.Validazione = t;
            lsValidazione.add(val);
        }
        Map<String, Object> inputs = new Map<String, Object>{
            'caseId' => tkPadre,
            'ListaValidazioni' => lsValidazione,
            'arguments' => new List<Object>()
        };

        Test.startTest();
        new AQP_ApexEngineValidation().invokeMethod('Test', inputs, new Map<String, Object>(), new Map<String, Object>());
        Test.stopTest();
    }


    @isTest
    static void invokeMethodTestA1() {

        String tkPadre = [SELECT AQP_Ticket_ID__c FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' AND ParentId != null LIMIT 1].id;    
        List<AQP_ApexEngineValidation.Validazione> lsValidazione = new List<AQP_ApexEngineValidation.Validazione>();
        List<String> ls = new List<String>{'contrattoPresenteSulCase',
            'bpPresenteSulCase',
            'caPresenteSulCase',
            'contactPresenteSulCase',
            'chiusuraCase',
            'esistenzaAltroCaseSuBP',
            'esistenzaAltroCaseSuBPTipoRic',
            'esistenzaAltroCaseSuBPTipoRicSottoC',
            'esistenzaAltroCaseSuBPTipoRicSottoCSomm',
            'verificaAppuntamento',
            'segnalazioneSuContrattoTipoRich',
            'segnalazioneSuContrattoTipoRicSottoC',
            'segnalazioneSuContrattoTipoRicSottoCSomm',
            'contrattoPresenteSulCaseSeContrattualizzato',
            'indirizzoUbicazionePresenteSulCase',
            'dataRichiestaPresenteSulCase',
            'verificaVerbale',
            'dataInvioParerePresenteSulCase',
            'tipologiaAutorizzazionePresenteSulCase'
        };
        
        for (String t : ls) {
            AQP_ApexEngineValidation.Validazione val = new AQP_ApexEngineValidation.Validazione();
            val.Validazione = t;
            lsValidazione.add(val);
        }
        Map<String, Object> inputs = new Map<String, Object>{
            'caseId' => tkPadre,
            'ListaValidazioni' => lsValidazione,
            'arguments' => new List<Object>()
        };

        Test.startTest();
        new AQP_ApexEngineValidation().invokeMethod('Test', inputs, new Map<String, Object>(), new Map<String, Object>());
        Test.stopTest();
    }

    
    @isTest
    static void invokeMethodTestA2() {

        String tkPadre = [SELECT AQP_Ticket_ID__c FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' AND ParentId != null LIMIT 1].id;    
        List<AQP_ApexEngineValidation.Validazione> lsValidazione = new List<AQP_ApexEngineValidation.Validazione>();
        List<String> ls = new List<String>{
            'statoAutorizzazionePresenteSulCase',
            'numAutorizzazioneScaricoPresenteSulCase',
            'oneriDaAddebitarePresenteSulCase',
            'itemChecklistObbligatoriAccettazione',
            'itemChecklistObbligatoriEsecuzione',
            'statoCaseInLavorazione',
            'ulterioriDettagliPresenteEChiuso',
            'checkNumeroM3Richiesti',
            'checkDescrizione',
            'preventivoInviatoEFirmato',
            'preventivoInviato',
            'leadPresenteSuCase',
            'lavoriCompletatiValorizzato',
            'servicePointPresenteSulCase',
            'pagamentoAvvenutoCheck',
            'verificaDigitareFattureSD',
            'checkTipologiaCaseField',
            'checkCategoriaContrattoSingolarizzazione',
            'chiusuraFatturaRateizzazione',
            'chiusuraNegataEsitoPositivo',
            'statoPreventivoInUlti',
            'verificaMCubioIllegibile',
            'causaleChiusuraAttNonEseguibile',
            'checkLatitudineLongitudine',
            'checkEmailDiRicontattoNuovoAllaccio',
            'bpOrLeadPresenteSulCase',
            'emissioneFatturaRequired',
            'checkPECLetteraOnClousure',
            'checkComuniPerContoTerzi',
            'checkEsistenzaCaseApertoDiInnovazioneSulContratto',
            'checkContrattoNonCessato',
            'warningComune'
        };
        
        for (String t : ls) {
            AQP_ApexEngineValidation.Validazione val = new AQP_ApexEngineValidation.Validazione();
            val.Validazione = t;
            lsValidazione.add(val);
        }
        Map<String, Object> inputs = new Map<String, Object>{
            'caseId' => tkPadre,
            'ListaValidazioni' => lsValidazione,
            'arguments' => new List<Object>()
        };

        Test.startTest();
        new AQP_ApexEngineValidation().invokeMethod('Test', inputs, new Map<String, Object>(), new Map<String, Object>());
        Test.stopTest();
    }



    @isTest
    static void invokeMethodTestB() {

        String tkPadre = [SELECT AQP_Ticket_ID__c FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' AND ParentId = null LIMIT 1].id;    
        List<AQP_ApexEngineValidation.Validazione> lsValidazione = new List<AQP_ApexEngineValidation.Validazione>();
        List<String> ls = new List<String>{
            'warningVisureCatastali',
            'checkEsistenzaCaseApertoDiVolturaSulContratto',
            'checkEsistenzaCaseApertoDiRecessoSulContratto',
            'checkEsistenzaCaseApertoDiVerificaContatoreSulContratto',
            'checkEsistenzaServiceMeterContatoreSulCase',
            'checkParereSascuChiuso',
            'checkEsistenzaUlterioreCaseSuStessoBPeStessaUbiFornitura',
            'completamentoDatiPresenteEChiuso',
            'preventivofirmatoCompletamentoDati',
            'contrattoFirmatoCompletamentoDati',
            'checkVariazioniClienti',
            'checkUbicazioneImpianto',
            'dataEsecuzioneAppuntamentoPresenteSulCase',
            'nuovoAllaccioPresenteSulCase',
            'nuovoAllaccioPadreChiusoPositivo',
            'impiantoDelCasePadreSenzaContrattoAttivo',
            'checkViaUbicazioneImpianto',
            'checkImpiantoAttivo',
            'checkEsitoNuovoAllaccio',
            'checkCasePadreNuovoAllaccioFiglio',
            'checkDataRispostaScritta',
            'checkCasePadreNuovoAllaccioFiglioStepBackOffice',
            'checkLocalitaMancanzaContratto',
            'checkTicketNuovoContrattoManuale',
            'checkEsistenzaUbicazioneInsediamento',
            'checkStatoImpiantoLiberoNuovoContratto',
            'coerenzaAbitatoUbicazioneImpianto'
        };
        
        for (String t : ls) {
            AQP_ApexEngineValidation.Validazione val = new AQP_ApexEngineValidation.Validazione();
            val.Validazione = t;
            lsValidazione.add(val);
        }
        Map<String, Object> inputs = new Map<String, Object>{
            'caseId' => tkPadre,
            'ListaValidazioni' => lsValidazione,
            'arguments' => new List<Object>()
        };

        Test.startTest();
        new AQP_ApexEngineValidation().invokeMethod('Test', inputs, new Map<String, Object>(), new Map<String, Object>());
        Test.stopTest();
    }


    @isTest
    static void invokeMethodTestB1() {

        String tkPadre = [SELECT AQP_Ticket_ID__c FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' AND ParentId = null LIMIT 1].id;    
        List<AQP_ApexEngineValidation.Validazione> lsValidazione = new List<AQP_ApexEngineValidation.Validazione>();
        List<String> ls = new List<String>{'contrattoPresenteSulCase',
            'bpPresenteSulCase',
            'caPresenteSulCase',
            'contactPresenteSulCase',
            'chiusuraCase',
            'esistenzaAltroCaseSuBP',
            'esistenzaAltroCaseSuBPTipoRic',
            'esistenzaAltroCaseSuBPTipoRicSottoC',
            'esistenzaAltroCaseSuBPTipoRicSottoCSomm',
            'verificaAppuntamento',
            'segnalazioneSuContrattoTipoRich',
            'segnalazioneSuContrattoTipoRicSottoC',
            'segnalazioneSuContrattoTipoRicSottoCSomm',
            'contrattoPresenteSulCaseSeContrattualizzato',
            'indirizzoUbicazionePresenteSulCase',
            'dataRichiestaPresenteSulCase',
            'verificaVerbale',
            'dataInvioParerePresenteSulCase',
            'tipologiaAutorizzazionePresenteSulCase'
        };
        
        for (String t : ls) {
            AQP_ApexEngineValidation.Validazione val = new AQP_ApexEngineValidation.Validazione();
            val.Validazione = t;
            lsValidazione.add(val);
        }
        Map<String, Object> inputs = new Map<String, Object>{
            'caseId' => tkPadre,
            'ListaValidazioni' => lsValidazione,
            'arguments' => new List<Object>()
        };

        Test.startTest();
        new AQP_ApexEngineValidation().invokeMethod('Test', inputs, new Map<String, Object>(), new Map<String, Object>());
        Test.stopTest();
    }

    
    @isTest
    static void invokeMethodTestB2() {

        String tkPadre = [SELECT AQP_Ticket_ID__c FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' AND ParentId = null LIMIT 1].id;    
        List<AQP_ApexEngineValidation.Validazione> lsValidazione = new List<AQP_ApexEngineValidation.Validazione>();
        List<String> ls = new List<String>{
            'statoAutorizzazionePresenteSulCase',
            'numAutorizzazioneScaricoPresenteSulCase',
            'oneriDaAddebitarePresenteSulCase',
            'itemChecklistObbligatoriAccettazione',
            'itemChecklistObbligatoriEsecuzione',
            'statoCaseInLavorazione',
            'ulterioriDettagliPresenteEChiuso',
            'checkNumeroM3Richiesti',
            'checkDescrizione',
            'preventivoInviatoEFirmato',
            'preventivoInviato',
            'leadPresenteSuCase',
            'lavoriCompletatiValorizzato',
            'servicePointPresenteSulCase',
            'pagamentoAvvenutoCheck',
            'verificaDigitareFattureSD',
            'checkTipologiaCaseField',
            'checkCategoriaContrattoSingolarizzazione',
            'chiusuraFatturaRateizzazione',
            'chiusuraNegataEsitoPositivo',
            'statoPreventivoInUlti',
            'verificaMCubioIllegibile',
            'causaleChiusuraAttNonEseguibile',
            'checkLatitudineLongitudine',
            'checkEmailDiRicontattoNuovoAllaccio',
            'bpOrLeadPresenteSulCase',
            'emissioneFatturaRequired',
            'checkPECLetteraOnClousure',
            'checkComuniPerContoTerzi',
            'checkEsistenzaCaseApertoDiInnovazioneSulContratto',
            'checkContrattoNonCessato',
            'warningComune'
        };
        
        for (String t : ls) {
            AQP_ApexEngineValidation.Validazione val = new AQP_ApexEngineValidation.Validazione();
            val.Validazione = t;
            lsValidazione.add(val);
        }
        Map<String, Object> inputs = new Map<String, Object>{
            'caseId' => tkPadre,
            'ListaValidazioni' => lsValidazione,
            'arguments' => new List<Object>()
        };

        Test.startTest();
        new AQP_ApexEngineValidation().invokeMethod('Test', inputs, new Map<String, Object>(), new Map<String, Object>());
        Test.stopTest();
    }

@isTest
    static void invokeMethodTestC() {

        String tkPadre = [SELECT AQP_Ticket_ID__c FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' AND ParentId != null LIMIT 1].id;    
        List<AQP_ApexEngineValidation.Validazione> lsValidazione = new List<AQP_ApexEngineValidation.Validazione>();
        List<String> ls = new List<String>{
            'verificaCampoStringa',
            'verificaCampoStringaLookup',
            'verificaCampoCheckbox',
            'confrontoDate',
            'warningTextEleg',
           // 'maxNumFattureRelatedToCase',
            'checkCaseRecordRelazionati',
            'campiMutuaEsclusione'
        };

        for (String t : ls) {
            AQP_ApexEngineValidation.Validazione val = new AQP_ApexEngineValidation.Validazione();
            val.Validazione = t;
            val.Parametri = 'Id#Id#Id';
            lsValidazione.add(val);
        }
        Map<String, Object> inputs = new Map<String, Object>{
            'caseId' => tkPadre,
            'ListaValidazioni' => lsValidazione,
            'arguments' => new List<Object>()
        };

        Test.startTest();
        new AQP_ApexEngineValidation().invokeMethod('Test', inputs, new Map<String, Object>(), new Map<String, Object>());
        Test.stopTest();

    }
    
@isTest
static void invokeMethodTestD() {

    String tkPadre = [SELECT AQP_Ticket_ID__c FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' AND ParentId != null LIMIT 1].id;    
    List<AQP_ApexEngineValidation.Validazione> lsValidazione = new List<AQP_ApexEngineValidation.Validazione>();
    List<String> ls = new List<String>{
        'verificaCampoStringa',
        'verificaCampoStringaLookup',
        'verificaCampoCheckbox',
        'confrontoDate',
        'warningTextEleg',
       // 'maxNumFattureRelatedToCase',
        'checkCaseRecordRelazionati',
        'campiMutuaEsclusione'
    };

    for (String t : ls) {
        AQP_ApexEngineValidation.Validazione val = new AQP_ApexEngineValidation.Validazione();
        val.Validazione = t;
        val.Parametri = '';
        lsValidazione.add(val);
    }
    Map<String, Object> inputs = new Map<String, Object>{
        'caseId' => tkPadre,
        'ListaValidazioni' => lsValidazione,
        'arguments' => new List<Object>()
    };

    Test.startTest();
    new AQP_ApexEngineValidation().invokeMethod('Test', inputs, new Map<String, Object>(), new Map<String, Object>());
    Test.stopTest();

}

/*
(\(\ 
( -.-)
o_(")(")
*/

@isTest
static void invokeMethodTest() {
    
    Id idCase = [SELECT id FROM case WHERE AQP_Macrocategoria__c = 'Letturazione' LIMIT 1].Id;
    List<AQP_ApexEngineValidation.Validazione> lsValidazione = new List<AQP_ApexEngineValidation.Validazione>();
    List<String> ls = new List<String>{
        'contrattoPresenteSulCase', 'bpPresenteSulCase', 'caPresenteSulCase', 'contactPresenteSulCase', 'chiusuraCase'
    };
    for (String s : ls) {
        AQP_ApexEngineValidation.Validazione val = new AQP_ApexEngineValidation.Validazione();
        val.Validazione = s;
        lsValidazione.add(val);
    }
    Map<String, Object> inputs = new Map<String, Object>{
        'caseId' => idCase,
        'ListaValidazioni' => lsValidazione,
        'arguments' => new List<Object>()
    };
    Test.startTest();
    new AQP_ApexEngineValidation().invokeMethod('Test', inputs, new Map<String, Object>(), new Map<String, Object>());
    Test.stopTest();
}

@isTest
static void invokeMethodTest2() {
    
    Id idCase = [SELECT id FROM case WHERE AQP_Macrocategoria__c = 'Letturazione' LIMIT 1].Id;
    List<AQP_ApexEngineValidation.Validazione> lsValidazione = new List<AQP_ApexEngineValidation.Validazione>();
    List<String> ls = new List<String>{
        'esistenzaAltroCaseSuBP', 'esistenzaAltroCaseSuBPTipoRic', 'esistenzaAltroCaseSuBPTipoRicSottoC', 'esistenzaAltroCaseSuBPTipoRicSottoCSomm', 'verificaAppuntamento'
    };
    for (String s : ls) {
        AQP_ApexEngineValidation.Validazione val = new AQP_ApexEngineValidation.Validazione();
        val.Validazione = s;
        lsValidazione.add(val);
    }
    Map<String, Object> inputs = new Map<String, Object>{
        'caseId' => idCase,
        'ListaValidazioni' => lsValidazione,
        'arguments' => new List<Object>()
    };
    Test.startTest();
    new AQP_ApexEngineValidation().invokeMethod('Test', inputs, new Map<String, Object>(), new Map<String, Object>());
    Test.stopTest();
}

@isTest
static void invokeMethodTest3() {
    
    Id idCase = [SELECT id FROM case WHERE AQP_Macrocategoria__c = 'Letturazione' LIMIT 1].Id;
    List<AQP_ApexEngineValidation.Validazione> lsValidazione = new List<AQP_ApexEngineValidation.Validazione>();
    List<String> ls = new List<String>{
        'segnalazioneSuContrattoTipoRich', 'segnalazioneSuContrattoTipoRicSottoC', 'segnalazioneSuContrattoTipoRicSottoCSomm', 'contrattoPresenteSulCaseSeContrattualizzato', 'indirizzoUbicazionePresenteSulCase'
    };
    for (String s : ls) {
        AQP_ApexEngineValidation.Validazione val = new AQP_ApexEngineValidation.Validazione();
        val.Validazione = s;
        lsValidazione.add(val);
    }
    Map<String, Object> inputs = new Map<String, Object>{
        'caseId' => idCase,
        'ListaValidazioni' => lsValidazione,
        'arguments' => new List<Object>()
    };
    Test.startTest();
    new AQP_ApexEngineValidation().invokeMethod('Test', inputs, new Map<String, Object>(), new Map<String, Object>());
    Test.stopTest();
}

@isTest
static void invokeMethodTest4() {
    
    Id idCase = [SELECT id FROM case WHERE AQP_Macrocategoria__c = 'Letturazione' LIMIT 1].Id;
    List<AQP_ApexEngineValidation.Validazione> lsValidazione = new List<AQP_ApexEngineValidation.Validazione>();
    List<String> ls = new List<String>{
        'dataRichiestaPresenteSulCase', 'verificaVerbale', 'dataInvioParerePresenteSulCase', 'tipologiaAutorizzazionePresenteSulCase', 'statoAutorizzazionePresenteSulCase'
    };
    for (String s : ls) {
        AQP_ApexEngineValidation.Validazione val = new AQP_ApexEngineValidation.Validazione();
        val.Validazione = s;
        lsValidazione.add(val);
    }
    Map<String, Object> inputs = new Map<String, Object>{
        'caseId' => idCase,
        'ListaValidazioni' => lsValidazione,
        'arguments' => new List<Object>()
    };
    Test.startTest();
    new AQP_ApexEngineValidation().invokeMethod('Test', inputs, new Map<String, Object>(), new Map<String, Object>());
    Test.stopTest();
}

@isTest
static void invokeMethodTest5() {
    
    Id idCase = [SELECT id FROM case WHERE AQP_Macrocategoria__c = 'Letturazione' LIMIT 1].Id;
    List<AQP_ApexEngineValidation.Validazione> lsValidazione = new List<AQP_ApexEngineValidation.Validazione>();
    List<String> ls = new List<String>{
        'ulterioriDettagliPresenteEChiuso', 'checkNumeroM3Richiesti', 'checkDescrizione', 'preventivoInviatoEFirmato', 'preventivoInviato'
    };
    for (String s : ls) {
        AQP_ApexEngineValidation.Validazione val = new AQP_ApexEngineValidation.Validazione();
        val.Validazione = s;
        lsValidazione.add(val);
    }
    Map<String, Object> inputs = new Map<String, Object>{
        'caseId' => idCase,
        'ListaValidazioni' => lsValidazione,
        'arguments' => new List<Object>()
    };
    Test.startTest();
    new AQP_ApexEngineValidation().invokeMethod('Test', inputs, new Map<String, Object>(), new Map<String, Object>());
    Test.stopTest();
}

@isTest
static void invokeMethodTest6() {
    
    Id idCase = [SELECT id FROM case WHERE AQP_Macrocategoria__c = 'Letturazione' LIMIT 1].Id;
    List<AQP_ApexEngineValidation.Validazione> lsValidazione = new List<AQP_ApexEngineValidation.Validazione>();
    List<String> ls = new List<String>{
        'leadPresenteSuCase', 'lavoriCompletatiValorizzato', 'servicePointPresenteSulCase', 'pagamentoAvvenutoCheck', 'verificaCampoStringa'
    };
    for (String s : ls) {
        AQP_ApexEngineValidation.Validazione val = new AQP_ApexEngineValidation.Validazione();
        val.Validazione = s;
        val.Parametri = 'Id#Id#Id';
        lsValidazione.add(val);
    }
    Map<String, Object> inputs = new Map<String, Object>{
        'caseId' => idCase,
        'ListaValidazioni' => lsValidazione,
        'arguments' => new List<Object>()
    };
    Test.startTest();
    new AQP_ApexEngineValidation().invokeMethod('Test', inputs, new Map<String, Object>(), new Map<String, Object>());
    Test.stopTest();
}

@isTest
static void invokeMethodTest7() {
    
    Id idCase = [SELECT id FROM case WHERE AQP_Macrocategoria__c = 'Letturazione' LIMIT 1].Id;
    List<AQP_ApexEngineValidation.Validazione> lsValidazione = new List<AQP_ApexEngineValidation.Validazione>();
    List<String> ls = new List<String>{
        'verificaCampoStringaLookup', 'verificaMCubioIllegibile', 'causaleChiusuraAttNonEseguibile', 'checkLatitudineLongitudine'
    };
    for (String s : ls) {
        AQP_ApexEngineValidation.Validazione val = new AQP_ApexEngineValidation.Validazione();
        val.Validazione = s;
        val.Parametri = 'CaseNumber#null#null';
        lsValidazione.add(val);
    }
    Map<String, Object> inputs = new Map<String, Object>{
        'caseId' => idCase,
        'ListaValidazioni' => lsValidazione,
        'arguments' => new List<Object>()
    };
    Test.startTest();
    new AQP_ApexEngineValidation().invokeMethod('Test', inputs, new Map<String, Object>(), new Map<String, Object>());
    Test.stopTest();
}

@isTest
static void invokeMethodTestConfrontoDate() {
    
    Id idCase = [SELECT id FROM case WHERE AQP_Macrocategoria__c = 'Letturazione' LIMIT 1].Id;
    List<AQP_ApexEngineValidation.Validazione> lsValidazione = new List<AQP_ApexEngineValidation.Validazione>();
    List<String> ls = new List<String>{
        '<', '>', '<=', '>='
    };
    for (String s : ls) {
        AQP_ApexEngineValidation.Validazione val = new AQP_ApexEngineValidation.Validazione();
        val.Validazione = 'confrontoDate';
        val.Parametri = 'AQP_Data_Invio_Preventivo__c#TODAY#'+ s + '#null';
        lsValidazione.add(val);
    }
    Map<String, Object> inputs = new Map<String, Object>{
        'caseId' => idCase,
        'ListaValidazioni' => lsValidazione,
        'arguments' => new List<Object>()
    };
    Test.startTest();
    new AQP_ApexEngineValidation().invokeMethod('Test', inputs, new Map<String, Object>(), new Map<String, Object>());
    Test.stopTest();
}

@isTest
static void invokeMethodTest8() {
    
    Id idCase = [SELECT id FROM case WHERE AQP_Macrocategoria__c = 'Letturazione' LIMIT 1].Id;
    List<AQP_ApexEngineValidation.Validazione> lsValidazione = new List<AQP_ApexEngineValidation.Validazione>();
    List<String> ls = new List<String>{
        'maxNumFattureRelatedToCase', 'emissioneFatturaRequired', 'checkPECLetteraOnClousure', 'checkComuniPerContoTerzi', 'checkEsistenzaCaseApertoDiInnovazioneSulContratto'
    };
    for (String s : ls) {
        AQP_ApexEngineValidation.Validazione val = new AQP_ApexEngineValidation.Validazione();
        val.Validazione = s;
        val.Parametri = '1';
        lsValidazione.add(val);
    }
    Map<String, Object> inputs = new Map<String, Object>{
        'caseId' => idCase,
        'ListaValidazioni' => lsValidazione,
        'arguments' => new List<Object>()
    };
    Test.startTest();
    new AQP_ApexEngineValidation().invokeMethod('Test', inputs, new Map<String, Object>(), new Map<String, Object>());
    Test.stopTest();
}

@isTest
static void invokeMethodTest9() {
    
    Id idCase = [SELECT id FROM case WHERE AQP_Macrocategoria__c = 'Letturazione' LIMIT 1].Id;
    List<AQP_ApexEngineValidation.Validazione> lsValidazione = new List<AQP_ApexEngineValidation.Validazione>();
    List<String> ls = new List<String>{
        'checkEsistenzaCaseApertoDiVolturaSulContratto', 'checkEsistenzaCaseApertoDiRecessoSulContratto', 'checkEsistenzaCaseApertoDiVerificaContatoreSulContratto', 'checkEsistenzaServiceMeterContatoreSulCase', 'checkParereSascuChiuso'
    };
    for (String s : ls) {
        AQP_ApexEngineValidation.Validazione val = new AQP_ApexEngineValidation.Validazione();
        val.Validazione = s;
        lsValidazione.add(val);
    }
    Map<String, Object> inputs = new Map<String, Object>{
        'caseId' => idCase,
        'ListaValidazioni' => lsValidazione,
        'arguments' => new List<Object>()
    };
    Test.startTest();
    new AQP_ApexEngineValidation().invokeMethod('Test', inputs, new Map<String, Object>(), new Map<String, Object>());
    Test.stopTest();
}

@isTest
static void invokeMethodTest10() {
    
    Id idCase = [SELECT id FROM case WHERE AQP_Macrocategoria__c = 'Letturazione' LIMIT 1].Id;
    List<AQP_ApexEngineValidation.Validazione> lsValidazione = new List<AQP_ApexEngineValidation.Validazione>();
    List<String> ls = new List<String>{
        'checkEsistenzaUlterioreCaseSuStessoBPeStessaUbiFornitura', 'completamentoDatiPresenteEChiuso', 'checkVariazioniClienti', 'dataEsecuzioneAppuntamentoPresenteSulCase', 'nuovoAllaccioPresenteSulCase', 'validazioneErrata'
    };
    for (String s : ls) {
        AQP_ApexEngineValidation.Validazione val = new AQP_ApexEngineValidation.Validazione();
        val.Validazione = s;
        lsValidazione.add(val);
    }
    Map<String, Object> inputs = new Map<String, Object>{
        'caseId' => idCase,
        'ListaValidazioni' => lsValidazione,
        'arguments' => new List<Object>()
    };
    Test.startTest();
    new AQP_ApexEngineValidation().invokeMethod('Test', inputs, new Map<String, Object>(), new Map<String, Object>());
    Test.stopTest();
}

@isTest
static void invokeMethodTest11() {
    
    Id idCase = [SELECT id FROM case WHERE AQP_Macrocategoria__c = 'Letturazione' LIMIT 1].Id;
    List<AQP_ApexEngineValidation.Validazione> lsValidazione = new List<AQP_ApexEngineValidation.Validazione>();
    List<String> ls = new List<String>{
        'numAutorizzazioneScaricoPresenteSulCase', 'oneriDaAddebitarePresenteSulCase', 'itemChecklistObbligatoriAccettazione', 'itemChecklistObbligatoriEsecuzione', 'statoCaseInLavorazione'
    };
    for (String s : ls) {
        AQP_ApexEngineValidation.Validazione val = new AQP_ApexEngineValidation.Validazione();
        val.Validazione = s;
        lsValidazione.add(val);
    }
    Map<String, Object> inputs = new Map<String, Object>{
        'caseId' => idCase,
        'ListaValidazioni' => lsValidazione,
        'arguments' => new List<Object>()
    };
    Test.startTest();
    new AQP_ApexEngineValidation().invokeMethod('Test', inputs, new Map<String, Object>(), new Map<String, Object>());
    Test.stopTest();
}

}