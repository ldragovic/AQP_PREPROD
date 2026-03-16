@isTest
private class AQP_OpCreate_Test {
    @testSetup
    private static void prepareTestData() {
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
        Case caseNuovoAllaccioPadre = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(taxNuovoAllaccio.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), taxNuovoAllaccio.Id)
            .withMacroCategoria('Contrattualistica')
            .withCategoria('Nuova Somministrazione')
            .withSottoCategoria('Nuovo Allaccio')
            .withProcesso('NuovoAllaccio')
            .withTicketId('OC0000023018785')
            .withStatus('Chiuso')
            .withEsito('Positivo')
            .withServicePoint(s.Id)
            .buildAndSave();
        Case tktPadre = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.NUOVO_ALLACCIO_RECORDTYPEID, taxNuovoAllaccio.Id)
            .withAccount(testAccount.Id)
            .withMacroCategoria('CONTRATTUALISTICA')
            .withCategoria('NUOVA SOMMINISTRAZIONE')
            .withSottoCategoria('NUOVO ALLACCIO')
            .withServicePoint(s.Id)
            .withTicketId('OC0000023018113') 
            .withStatus('Chiuso')
            .withEsito('Positivo')
            .buildAndSave();
        Contract contratto = new AQP_TestDataFactory.ContractBuilder()
            .withAccount(testAccount.Id)
            .withNumeroContratto('200001108657') 
            .buildAndSave();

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

        Task task = new Task(Subject = 'Task Test', WhatId = tktPadre.Id, Status = 'Open');
        insert task;

        Group codaAssegnataria = new Group(Type = 'Queue', Name = 'gruppo front office', DeveloperName = 'gruppo_front_office');
        insert codaAssegnataria;

        AQP_Stradario__c stradario = new AQP_TestDataFactory.StradarioBuilder('1', '10', 'VIA XI FEBBRAIO', 'ASCOLI SATRIANO').buildAndSave(); // Usa i valori appropriati
        AQP_Stradario__c stradarioB = new AQP_TestDataFactory.StradarioBuilder('1', '10', 'Strada da denominarsi', 'BARI').buildAndSave(); // Usa i valori appropriati

        AQP_Indicatore_Arera__c indicatore10 = new AQP_TestDataFactory.IndicatoreAreraBuilder('IA10').withDurata(5).withTempoNotificaScadenza(20).withBusinessHours(AQP_TestDataFactory.getBusinessHours('AQP Calendar')).withUnitaDiTempo('Giorni').buildAndSave();
        AQP_Indicatore_Arera__c indicatore05 = new AQP_TestDataFactory.IndicatoreAreraBuilder('IA05CS-IA06CS').withDurata(5).withTempoNotificaScadenza(20).withBusinessHours(AQP_TestDataFactory.getBusinessHours('AQP Calendar')).withUnitaDiTempo('Giorni').buildAndSave();
    }

    @isTest
    static void testOpCreateWithNuovoAllaccio() {
        String tkPadre = [SELECT AQP_Ticket_ID__c FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1].AQP_Ticket_ID__c;
        String jsonInput =
            '{' +
            +'"Via_Variazione":null,' +
            +'"Via_RecBolletta":"VIA XI FEBBRAIO",' +
            +'"Utente_Proteus":null,' +
            +'"Utente_ACS":null,' +
            +'"Titolare":"LUIGI GRECO",' +
            +'"Tipo_Somministrazione":"Idrica",' +
            +'"Tipo_edificio":null,' +
            +'"Tipo_di_Scarico":null,' +
            +'"Tipo_Contratto":null,' +
            // + '"TicketPadre":"' + tkPadre + '",'
            +'"TicketPadre":"",' +
            '"TelefonoVarRec_Variazione":null,' +
            +'"Telefono_Verifica":null,' +
            +'"Telefono_Chiamante":"360368598",' +
            +'"SottoTipoUsoDom":"010_DOMESTICO",' +
            +'"Sottocivico_Variazione":null,' +
            +'"SOL_Transaction_ID":"SOLID_00000001175434",' +
            +'"Sesso_Verifica":null,' +
            +'"Sesso":"Maschio",' +
            +'"Rilasciata_Dal":null,' +
            +'"Rid":null,' +
            +'"Richiede_FatturaSi":null,' +
            +'"Richiede_FatturaNo":null,' +
            +'"Ric_Pag_Domanda_Sanatoria":null,' +
            +'"Registro_Imprese":null,' +
            +'"RealizImmobileAnte01011977":"Si",' +
            +'"RagSociale_Nominativo_Variazio":null,' +
            +'"RagSociale":null,' +
            +'"Ragione_Sociale":null,' +
            +'"Qualita":null,' +
            +'"Pubblico":null,' +
            +'"Provvisorio":null,' +
            +'"ProvResidenza":null,' +
            +'"ProvNascita_Verifica":null,' +
            +'"ProvNascita":null,' +
            +'"Provincia_Variazione":null,' +
            +'"Provincia_RecBolletta":"FG",' +
            +'"Provincia_Fiscale":null,' +
            +'"Provincia2":"FG",' +
            +'"Provenienza":null,' +
            +'"Protocollo_Proteus":null,' +
            +'"Promo":null,' +
            +'"Problem_Type":"CONTRATTUALISTICA",' +
            +'"Problem_Summary":"NUOVO ALLACCIO",' +
            +'"Problem_Description":"NUOVO ALLACCIO - SOMMINISTRAZIONE - CA 200001108657",' +
            +'"Problem_Category":"NUOVA SOMMINISTRAZIONE",' +
            +'"Presenze_Stabili":null,' +
            +'"Potabile":"010_DOMESTICO",' +
            +'"Phone_NumberRecBoll":"3336987456",' +
            +'"Phone_Number2":"3336987456",' +
            +'"Phone_Number":"3336987456",' +
            +'"Persona_Verifica":"Fisica",' +
            +'"Partita_IVACF_SEC2":null,' +
            +'"Partita_IVACF_SEC":null,' +
            +'"Partita_IVA_Verifica":null,' +
            +'"Partita_IVA3":null,' +
            +'"Partita_IVA2":null,' +
            +'"Numero_Fattura":null,' +
            +'"Numero_Contratto":null,' +
            +'"Num_Contratto_Contrattualisti":null,' +
            +'"Nr_Concessione_Edilizia":null,' +
            +'"Nr_Autorizzazione":null,' +
            +'"Nr":null,' +
            +'"Non_Potabile":null,' +
            +'"Non_disalimentabile":"NO",' +
            +'"Nome_Verifica":null,' +
            +'"Nome2":"GERARDO",' +
            +'"Nome":"gerardo ",' +
            +'"No_accatastato":"N",' +
            +'"No_accatastabile":"N",' +
            +'"N_iscrizione_Camera_Commercio":null,' +
            +'"Motivo_Richiesta_Variazione":null,' +
            +'"Moduli_Impegnativi_Contrattual":4,' +
            +'"Mese_Verifica":null,' +
            +'"Mese":null,' +
            +'"Luogo_di_Nascita_Verifica":null,' +
            +'"Luogo_di_Nascita":null,' +
            +'"LocalitaChiamante":null,' +
            +'"Localita_Variazione":null,' +
            +'"Localita_Residenza":null,' +
            +'"Localita_RecBolletta":"ASCOLI SATRIANO",' +
            +'"Localita_Fiscale":null,' +
            +'"Localita2":"ASCOLI SATRIANO",' +
            +'"Indirizzo_Guasto":"IdFascia:_FasciaDA:0900_FasciaA:1200_DataAppuntamento:20240913_Latitudine:41.1608719_Longitudine:16.7531619_concordato:true",' +
            +'"Indirizzo_E_Mail_Chiamante":"f.loseto@aqp.it",' +
            +'"Indirizzo_E_Mail2":"A.COTRONA@AQP.IT",' +
            +'"Indirizzo_E_Mail":"A.COTRONA@AQP.IT",' +
            +'"Indirizzo_Chiamante":null,' +
            +'"Indirizzo2":"VIA XI FEBBRAIO 3",' +
            +'"In_qualita_di":"Inquilino",' +
            +'"Importo_SA":null,' +
            +'"Importo_OS":null,' +
            +'"Importance":"Web",' +
            +'"Immobile_Realizzato":"3",' +
            +'"ID_fascicolo_ARCO":"9905918",' +
            +'"ID_Appuntamento_Geocall":329,' +
            +'"Iban":null,' +
            +'"Gruppo_ACS":null,' +
            +'"Giorno_Verifica":null,' +
            +'"Giorno":null,' +
            +'"Gestore":null,' +
            +'"Fonti_alternative":"Pozzi",' +
            +'"Fontanine_Idranti":null,' +
            +'"Fognante_Depurativa":"Domestico",' +
            +'"Essere_dal":"2024-01-04T00:00:00.000Z",' +
            +'"EmployeeID":1000037599,' +
            +'"Domicilio_Fiscale":null,' +
            +'"Domanda_di_sanatoria_pres_a":null,' +
            +'"Disponibilita_servizi_AQP":null,' +
            +'"Disponibilita_Fonti_Idriche":null,' +
            +'"Dichiarazione_Muro_Contatore":"di Proprietà",' +
            +'"Di_essere":"2",' +
            +'"Deposito_Cauzionale":null,' +
            +'"Dati_sensibili":null,' +
            +'"Dati_Catastali_SubParticella":"2",' +
            +'"Dati_Catastali_SezioneUrbana":"U",' +
            +'"Dati_Catastali_Particella":"2",' +
            +'"Dati_Catastali_FoglioDiMappa":"2",' +
            +'"Dati_Catastali_Comune":"BARI",' +
            +'"Dati_Catastali_CodiceComune":"A662",' +
            +'"Data_Versamento_OS":null,' +
            +'"Data_Ticket_SOL":null,' +
            +'"Data_Protocollo":null,' +
            +'"Data_Iscriz_Camera_Commercio":null,' +
            +'"Data_Concessione_Edilizia":null,' +
            +'"Data_Autoriz_Scarico":null,' +
            +'"Danni_a_Terzi":null,' +
            +'"Dalle_Ore":null,' +
            +'"Dal_Giorno":null,' +
            +'"Contratto_Affitto_reg_il":null,' +
            +'"Contratto_Affitto_N":null,' +
            +'"CONTO_CONTRATTUALE":"200001108657",' +
            +'"Contatore5":null,' +
            +'"Contatore3":null,' +
            +'"Contatore":null,' +
            +'"ComuneConcessione":"BARI",' +
            +'"Comune_Abitato":null,' +
            +'"CompNucleoFamiglia":null,' +
            +'"Compartimento_ACS":null,' +
            +'"Commerciale_Nr":null,' +
            +'"Cognome_Verifica":null,' +
            +'"Cognome_Nome_RecBolletta":"CICCHETTI GERARDO",' +
            +'"Cognome":"CICCHETTI",' +
            +'"CodiceUtenteInternet":null,' +
            +'"Codice_Fiscale_Verifica":null,' +
            +'"Codice_Fiscale3":"CCCGRD29R17L589S",' +
            +'"Codice_Fiscale2":null,' +
            +'"Classificazione_Giuridica":null,' +
            +'"Civico_Variazione":null,' +
            +'"Chiamante":"cicchetti",' +
            +'"Cauzione_In_Richiesta":null,' +
            +'"Causali_non_disalimentabilita":null,' +
            +'"CAP_Variazione":null,' +
            +'"CAP_RecBolletta":"71022",' +
            +'"CAP_Fiscale":null,' +
            +'"CAP_Chiamante":null,' +
            +'"CAP2":"71022",' +
            +'"Bic_Swift":null,' +
            +'"ASSIGNED_TO_ACS":null,' +
            +'"Artig_Agric_Ind_Nr":null,' +
            +'"Appo_Verifica_Incassi":null,' +
            +'"Appo_Ubicazione_Impianti":"VIA ROMA, 5_BARI_BA_70100_1_1________________________",' +
            +'"Appo_Contratti_Insediamento":null,' +
            +'"Anno_Verifica":null,' +
            +'"Anno_Fattura":null,' +
            +'"Anno_Contratto_Contrattualisti":null,' +
            +'"Anno_Contratto":null,' +
            +'"Anno":null,' +
            +'"Altro":1,' +
            +'"Alle_Ore":null,' +
            +'"Al_Giorno":null,' +
            +'"Abitativo_Nr":4' +
            +'}';

        RestRequest req = new RestRequest();
        req.requestBody = Blob.valueOf(jsonInput);
        RestContext.request = req;

        Test.startTest();
        AQP_OpCreate.OpCreateResponse resp = AQP_OpCreate.post();
        Test.stopTest();
    }

    @isTest
    static void testOpCreateWithNuovoContratto() {
        String tkPadre = [SELECT AQP_Ticket_ID__c FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1].AQP_Ticket_ID__c;
        String jsonInput =
            '{' +
            +'"Via_Variazione":null,' +
            +'"Via_RecBolletta":"VIA CANNE",' +
            +'"Utente_Proteus":null,' +
            +'"Utente_ACS":null,' +
            +'"Titolare":null,' +
            +'"Tipo_Somministrazione":"Integrata",' +
            +'"Tipo_edificio":"A10",' +
            +'"Tipo_di_Scarico":"AT_RFDOM",' +
            +'"Tipo_Contratto":null,' +
            +'"TicketPadre":"' +
            tkPadre +
            '",' +
            '"TelefonoVarRec_Variazione":null,' +
            +'"Telefono_Verifica":null,' +
            +'"Telefono_Chiamante":"360368598",' +
            +'"SottoTipoUsoDom":"012_DOMESTICO_COND",' +
            +'"Sottocivico_Variazione":null,' +
            +'"SOL_Transaction_ID":"SOLID_00000001175654",' +
            +'"Sesso_Verifica":null,' +
            +'"Sesso":"Maschio",' +
            +'"Rilasciata_Dal":null,' +
            +'"Rid":null,' +
            +'"Richiede_FatturaSi":null,' +
            +'"Richiede_FatturaNo":null,' +
            +'"Ric_Pag_Domanda_Sanatoria":null,' +
            +'"Registro_Imprese":null,' +
            +'"RealizImmobileAnte01011977":"Si",' +
            +'"RagSociale_Nominativo_Variazio":null,' +
            +'"RagSociale":null,' +
            +'"Ragione_Sociale":null,' +
            +'"Qualita":null,' +
            +'"Pubblico":null,' +
            +'"Provvisorio":null,' +
            +'"ProvResidenza":null,' +
            +'"ProvNascita_Verifica":null,' +
            +'"ProvNascita":null,' +
            +'"Provincia_Variazione":null,' +
            +'"Provincia_RecBolletta":"TA",' +
            +'"Provincia_Fiscale":null,' +
            +'"Provincia2":"TA",' +
            +'"Provenienza":null,' +
            +'"Protocollo_Proteus":null,' +
            +'"Promo":"S",' +
            +'"Problem_Type":"CONTRATTUALISTICA",' +
            +'"Problem_Summary":"NUOVO CONTRATTO",' +
            +'"Problem_Description":"NUOVO CONTRATTO - SOMMINISTRAZIONE - CA 200001108817 Autoclave: NO",' +
            +'"Problem_Category":"NUOVA SOMMINISTRAZIONE",' +
            +'"Presenze_Stabili":null,' +
            +'"Potabile":"012_DOMESTICO_COND",' +
            +'"Phone_NumberRecBoll":"360368598",' +
            +'"Phone_Number2":"360368598",' +
            +'"Phone_Number":"360368598",' +
            +'"Persona_Verifica":"Fisica",' +
            +'"Partita_IVACF_SEC2":null,' +
            +'"Partita_IVACF_SEC":null,' +
            +'"Partita_IVA_Verifica":null,' +
            +'"Partita_IVA3":null,' +
            +'"Partita_IVA2":null,' +
            +'"Numero_Fattura":null,' +
            +'"Numero_Contratto":null,' +
            +'"Num_Contratto_Contrattualisti":null,' +
            +'"Nr_Concessione_Edilizia":null,' +
            +'"Nr_Autorizzazione":null,' +
            +'"Nr":null,' +
            +'"Non_Potabile":null,' +
            +'"Non_disalimentabile":"NO",' +
            +'"Nome_Verifica":null,' +
            +'"Nome2":"ANTONIO",' +
            +'"Nome":"antonio",' +
            +'"No_accatastato":"N",' +
            +'"No_accatastabile":"N",' +
            +'"N_iscrizione_Camera_Commercio":null,' +
            +'"Motivo_Richiesta_Variazione":null,' +
            +'"Moduli_Impegnativi_Contrattual":10,' +
            +'"Mese_Verifica":null,' +
            +'"Mese":8,' +
            +'"Luogo_di_Nascita_Verifica":null,' +
            +'"Luogo_di_Nascita":"Pulsano",' +
            +'"LocalitaChiamante":null,' +
            +'"Localita_Variazione":null,' +
            +'"Localita_Residenza":null,' +
            +'"Localita_RecBolletta":"PULSANO",' +
            +'"Localita_Fiscale":null,' +
            +'"Localita2":"PULSANO",' +
            +'"Indirizzo_Guasto":null,' +
            +'"Indirizzo_E_Mail_Chiamante":"f.loseto@aqp.it",' +
            +'"Indirizzo_E_Mail2":"F.LOSETO@AQP.IT",' +
            +'"Indirizzo_E_Mail":"F.LOSETO@AQP.IT",' +
            +'"Indirizzo_Chiamante":null,' +
            +'"Indirizzo2":"VIA CANNE 48",' +
            +'"In_qualita_di":"Erede",' +
            +'"Importo_SA":null,' +
            +'"Importo_OS":null,' +
            +'"Importance":"Web",' +
            +'"Immobile_Realizzato":"3",' +
            +'"ID_fascicolo_ARCO":"9906224",' +
            +'"ID_Appuntamento_Geocall":null,' +
            +'"Iban":"IT83H0300203280312282347995",' +
            +'"Gruppo_ACS":null,' +
            +'"Giorno_Verifica":null,' +
            +'"Giorno":8,' +
            +'"Gestore":null,' +
            +'"Fonti_alternative":null,' +
            +'"Fontanine_Idranti":null,' +
            +'"Fognante_Depurativa":"Domestico",' +
            +'"Essere_dal":"2024-09-26T00:00:00.000Z",' +
            +'"EmployeeID":1001397847,' +
            +'"Domicilio_Fiscale":null,' +
            +'"Domanda_di_sanatoria_pres_a":null,' +
            +'"Disponibilita_servizi_AQP":null,' +
            +'"Disponibilita_Fonti_Idriche":null,' +
            +'"Dichiarazione_Muro_Contatore":null,' +
            +'"Di_essere":"1",' +
            +'"Deposito_Cauzionale":null,' +
            +'"Dati_sensibili":"S",' +
            +'"Dati_Catastali_SubParticella":"1",' +
            +'"Dati_Catastali_SezioneUrbana":"U",' +
            +'"Dati_Catastali_Particella":"12",' +
            +'"Dati_Catastali_FoglioDiMappa":"1",' +
            +'"Dati_Catastali_Comune":"BARI",' +
            +'"Dati_Catastali_CodiceComune":"A662",' +
            +'"Data_Versamento_OS":null,' +
            +'"Data_Ticket_SOL":null,' +
            +'"Data_Protocollo":null,' +
            +'"Data_Iscriz_Camera_Commercio":null,' +
            +'"Data_Concessione_Edilizia":null,' +
            +'"Data_Autoriz_Scarico":null,' +
            +'"Danni_a_Terzi":null,' +
            +'"Dalle_Ore":null,' +
            +'"Dal_Giorno":null,' +
            +'"Contratto_Affitto_reg_il":null,' +
            +'"Contratto_Affitto_N":null,' +
            +'"CONTO_CONTRATTUALE":"200001108817",' +
            +'"Contatore5":null,' +
            +'"Contatore3":null,' +
            +'"Contatore":null,' +
            +'"ComuneConcessione":"BARI",' +
            +'"Comune_Abitato":null,' +
            +'"CompNucleoFamiglia":"20",' +
            +'"Compartimento_ACS":null,' +
            +'"Commerciale_Nr":null,' +
            +'"Cognome_Verifica":null,' +
            +'"Cognome_Nome_RecBolletta":"LATERZA ANTONIO",' +
            +'"Cognome":"LATERZA",' +
            +'"CodiceUtenteInternet":null,' +
            +'"Codice_Fiscale_Verifica":null,' +
            +'"Codice_Fiscale3":"LTRNTN42M08H090H",' +
            +'"Codice_Fiscale2":null,' +
            +'"Classificazione_Giuridica":null,' +
            +'"Civico_Variazione":null,' +
            +'"Chiamante":"laterza",' +
            +'"Cauzione_In_Richiesta":null,' +
            +'"Causali_non_disalimentabilita":null,' +
            +'"CAP_Variazione":null,' +
            +'"CAP_RecBolletta":"74026",' +
            +'"CAP_Fiscale":null,' +
            +'"CAP_Chiamante":null,' +
            +'"CAP2":"74026",' +
            +'"Bic_Swift":null,' +
            +'"ASSIGNED_TO_ACS":null,' +
            +'"Artig_Agric_Ind_Nr":null,' +
            +'"Appo_Verifica_Incassi":null,' +
            +'"Appo_Ubicazione_Impianti":"VIA SPARANO, 112_BARI_BA_70100_1_1_VIA SPARANO, 112_BARI_BA_70100_2_1___________________",' +
            +'"Appo_Contratti_Insediamento":null,' +
            +'"Anno_Verifica":null,' +
            +'"Anno_Fattura":null,' +
            +'"Anno_Contratto_Contrattualisti":null,' +
            +'"Anno_Contratto":null,' +
            +'"Anno":1942,' +
            +'"Altro":1,' +
            +'"Alle_Ore":null,' +
            +'"Al_Giorno":null,' +
            +'"Abitativo_Nr":10' +
            +'}';

        RestRequest req = new RestRequest();
        req.requestBody = Blob.valueOf(jsonInput);
        RestContext.request = req;

        Test.startTest();
        AQP_OpCreate.OpCreateResponse resp = AQP_OpCreate.post();
        Test.stopTest();
    }

    @isTest
    static void testPostMethodWithInnovazione() {
        // Full payload as provided
        String jsonPayload =
            '{' +
            '"Via_Variazione":null,' +
            '"Via_RecBolletta":"C/TE DE MARINIS",' +
            '"Utente_Proteus":null,' +
            '"Utente_ACS":null,' +
            '"Titolare":null,' +
            '"Tipo_Somministrazione":"Integrata",' +
            '"Tipo_edificio":null,' +
            '"Tipo_di_Scarico":"AT_RFDOM",' +
            '"Tipo_Contratto":null,' +
            '"TicketPadre":null,' +
            '"TelefonoVarRec_Variazione":null,' +
            '"Telefono_Verifica":null,' +
            '"Telefono_Chiamante":"3288012675",' +
            '"SottoTipoUsoDom":null,' +
            '"Sottocivico_Variazione":null,' +
            '"SOL_Transaction_ID":"SOLID_00000001185101",' +
            '"Sesso_Verifica":null,' +
            '"Sesso":"Maschio",' +
            '"Rilasciata_Dal":null,' +
            '"Rid":null,' +
            '"Richiede_FatturaSi":null,' +
            '"Richiede_FatturaNo":null,' +
            '"Ric_Pag_Domanda_Sanatoria":"11111111111112",' +
            '"Registro_Imprese":null,' +
            '"RealizImmobileAnte01011977":null,' +
            '"RagSociale_Nominativo_Variazio":null,' +
            '"RagSociale":null,' +
            '"Ragione_Sociale":null,' +
            '"Qualita":null,' +
            '"Pubblico":null,' +
            '"Provvisorio":null,' +
            '"ProvResidenza":null,' +
            '"ProvNascita_Verifica":null,' +
            '"ProvNascita":null,' +
            '"Provincia_Variazione":null,' +
            '"Provincia_RecBolletta":"BA",' +
            '"Provincia_Fiscale":null,' +
            '"Provincia2":"BA",' +
            '"Provenienza":null,' +
            '"Protocollo_Proteus":null,' +
            '"Promo":null,' +
            '"Problem_Type":"CONTRATTUALISTICA",' +
            '"Problem_Summary":"CON PREVENTIVO",' +
            '"Problem_Description":"INNOVAZIONE LETTURA 3",' +
            '"Problem_Category":"INNOVAZIONE",' +
            '"Presenze_Stabili":null,' +
            '"Potabile":"010_DOMESTICO",' +
            '"Phone_NumberRecBoll":"3423120483",' +
            '"Phone_Number2":"3423120483",' +
            '"Phone_Number":"3423120483",' +
            '"Persona_Verifica":"Fisica",' +
            '"Partita_IVACF_SEC2":null,' +
            '"Partita_IVACF_SEC":null,' +
            '"Partita_IVA_Verifica":null,' +
            '"Partita_IVA3":null,' +
            '"Partita_IVA2":null,' +
            '"Numero_Fattura":null,' +
            '"Numero_Contratto":null,' +
            '"Num_Contratto_Contrattualisti":"****",' +
            '"Nr_Concessione_Edilizia":null,' +
            '"Nr_Autorizzazione":null,' +
            '"Nr":null,' +
            '"Non_Potabile":null,' +
            '"Non_disalimentabile":null,' +
            '"Nome_Verifica":null,' +
            '"Nome2":"COSIMO",' +
            '"Nome":"Imprese",' +
            '"No_accatastato":null,' +
            '"No_accatastabile":null,' +
            '"N_iscrizione_Camera_Commercio":null,' +
            '"Motivo_Richiesta_Variazione":null,' +
            '"Moduli_Impegnativi_Contrattual":null,' +
            '"Mese_Verifica":null,' +
            '"Mese":null,' +
            '"Luogo_di_Nascita_Verifica":null,' +
            '"Luogo_di_Nascita":null,' +
            '"LocalitaChiamante":null,' +
            '"Localita_Variazione":null,' +
            '"Localita_Residenza":null,' +
            '"Localita_RecBolletta":"BITONTO",' +
            '"Localita_Fiscale":null,' +
            '"Localita2":"BITONTO",' +
            '"Indirizzo_Guasto":"IdFascia:_FasciaDA:0800_FasciaA:1700_DataAppuntamento:20240607_Latitudine:40.2654240_Longitudine:18.0737078_concordato:true",' +
            '"Indirizzo_E_Mail_Chiamante":"a.alberini@almaviva.it",' +
            '"Indirizzo_E_Mail2":null,' +
            '"Indirizzo_E_Mail":null,' +
            '"Indirizzo_Chiamante":null,' +
            '"Indirizzo2":"C/TE DE MARINIS 1",' +
            '"In_qualita_di":null,' +
            '"Importo_SA":null,' +
            '"Importo_OS":null,' +
            '"Importance":"Web",' +
            '"Immobile_Realizzato":"4",' +
            '"ID_fascicolo_ARCO":"9512533",' +
            '"ID_Appuntamento_Geocall":null,' +
            '"Iban":null,' +
            '"Gruppo_ACS":null,' +
            '"Giorno_Verifica":null,' +
            '"Giorno":null,' +
            '"Gestore":null,' +
            '"Fonti_alternative":null,' +
            '"Fontanine_Idranti":null,' +
            '"Fognante_Depurativa":"Domestico",' +
            '"Essere_dal":null,' +
            '"EmployeeID":1000002242,' +
            '"Domicilio_Fiscale":null,' +
            '"Domanda_di_sanatoria_pres_a":"copertino;2024-06-12",' +
            '"Disponibilita_servizi_AQP":null,' +
            '"Disponibilita_Fonti_Idriche":null,' +
            '"Dichiarazione_Muro_Contatore":null,' +
            '"Di_essere":null,' +
            '"Deposito_Cauzionale":null,' +
            '"Dati_sensibili":null,' +
            '"Dati_Catastali_SubParticella":"6",' +
            '"Dati_Catastali_SezioneUrbana":"U",' +
            '"Dati_Catastali_Particella":"115",' +
            '"Dati_Catastali_FoglioDiMappa":"3",' +
            '"Dati_Catastali_Comune":"COPERTINO",' +
            '"Dati_Catastali_CodiceComune":"C978",' +
            '"Data_Versamento_OS":null,' +
            '"Data_Ticket_SOL":null,' +
            '"Data_Protocollo":null,' +
            '"Data_Iscriz_Camera_Commercio":null,' +
            '"Data_Concessione_Edilizia":null,' +
            '"Data_Autoriz_Scarico":null,' +
            '"Danni_a_Terzi":null,' +
            '"Dalle_Ore":null,' +
            '"Dal_Giorno":null,' +
            '"Contratto_Affitto_reg_il":null,' +
            '"Contratto_Affitto_N":null,' +
            '"CONTO_CONTRATTUALE":"200001090261",' +
            '"Contatore5":1,' +
            '"Contatore3":null,' +
            '"Contatore":null,' +
            '"ComuneConcessione":"BARI",' +
            '"Comune_Abitato":null,' +
            '"CompNucleoFamiglia":null,' +
            '"Compartimento_ACS":null,' +
            '"Commerciale_Nr":null,' +
            '"Cognome_Verifica":null,' +
            '"Cognome_Nome_RecBolletta":null,' +
            '"Cognome":"BUCCOLIER",' +
            '"CodiceUtenteInternet":null,' +
            '"Codice_Fiscale_Verifica":null,' +
            '"Codice_Fiscale3":"BCCCSM17L05I467T",' +
            '"Codice_Fiscale2":null,' +
            '"Classificazione_Giuridica":null,' +
            '"Civico_Variazione":null,' +
            '"Chiamante":"La Forgia",' +
            '"Cauzione_In_Richiesta":null,' +
            '"Causali_non_disalimentabilita":null,' +
            '"CAP_Variazione":null,' +
            '"CAP_RecBolletta":"70032",' +
            '"CAP_Fiscale":null,' +
            '"CAP_Chiamante":null,' +
            '"CAP2":"70032",' +
            '"Bic_Swift":null,' +
            '"ASSIGNED_TO_ACS":null,' +
            '"Artig_Agric_Ind_Nr":null,' +
            '"Appo_Verifica_Incassi":null,' +
            '"Appo_Ubicazione_Impianti":"VIA BOVIO, 4_COPERTINO_LE_73043_1_0_VIA BOVIO, 4_COPERTINO_LE_73043_2_1___________________",' +
            '"Appo_Contratti_Insediamento":null,' +
            '"Anno_Verifica":null,' +
            '"Anno_Fattura":null,' +
            '"Anno_Contratto_Contrattualisti":"200001108657",' +
            '"Anno_Contratto":null,' +
            '"Anno":null,' +
            '"Altro":null,' +
            '"Alle_Ore":null,' +
            '"Al_Giorno":null,' +
            '"Abitativo_Nr":null' +
            '}';

        RestRequest req = new RestRequest();
        req.requestBody = Blob.valueOf(jsonPayload);
        RestContext.request = req;

        Test.startTest();
        AQP_OpCreate.OpCreateResponse resp = AQP_OpCreate.post();
        Test.stopTest();
    }

    @isTest
    static void testPostMethodWithoutProblemType() {
        AQP_OPCreateWrapper wrp = new AQP_OPCreateWrapper();
        wrp.Via_RecBolletta = 'V SILVESTRI C N';
        wrp.Tipo_Somministrazione = 'Idrica';
        wrp.Telefono_Chiamante = '3288012675';
        wrp.SOL_Transaction_ID = 'SOLID_00000001177608';
        wrp.Sesso = 'Femmina';
        wrp.RealizImmobileAnte01011977 = 'Si';
        wrp.Ragione_Sociale = 'COOPERATIVA INTREPID S R L PRE';
        wrp.Provincia_RecBolletta = 'FG';
        wrp.Provincia_Fiscale = 'FG';
        wrp.Provincia2 = 'FG';
        wrp.Problem_Summary = 'NUOVO ALLACCIO';
        wrp.Problem_Description = 'NUOVO CONTRATTO - SOMMINISTRAZIONE - CA 200001088082';
        wrp.Problem_Category = 'NUOVA SOMMINISTRAZIONE';
        wrp.Potabile = 'Commerciale';
        wrp.Phone_NumberRecBoll = '3669047153';
        wrp.Phone_Number2 = '3669047153';
        wrp.Phone_Number = '3669047153';
        wrp.Persona_Verifica = 'Giuridica';
        wrp.Nome2 = 'Imprese ';
        wrp.Nome = 'Imprese ';
        wrp.No_accatastato = 'S';
        wrp.No_accatastabile = 'N';
        wrp.N_iscrizione_Camera_Commercio = '3';
        wrp.Moduli_Impegnativi_Contrattual = 1;
        wrp.Mese = 11;
        wrp.Luogo_di_Nascita = 'Ttty';
        wrp.Localita_RecBolletta = 'FOGGIA';
        wrp.Localita_Fiscale = 'FOGGIA';
        wrp.Localita2 = 'FOGGIA';
        wrp.Indirizzo_Guasto = 'IdFascia:_FasciaDA:_FasciaA:_DataAppuntamento:20240317_Latitudine:40.2750999_Longitudine:18.0534299_concordato:false';
        wrp.Indirizzo_E_Mail_Chiamante = 'G_lavarra@hotmail.com';
        wrp.Indirizzo_E_Mail2 = 'TIZIANA.SGARRO@EXPRIVIA.IT';
        wrp.Indirizzo_E_Mail = 'TIZIANA.SGARRO@EXPRIVIA.IT';
        wrp.Indirizzo2 = 'V SILVESTRI C N ';
        wrp.In_qualita_di = 'Inquilino';
        wrp.Importance = 'Web';
        wrp.ID_fascicolo_ARCO = '9440915';
        wrp.ID_Appuntamento_Geocall = 11244;
        wrp.Giorno = 23;
        wrp.Fognante_Depurativa = 'domestico';
        wrp.Essere_dal = Datetime.newInstance(2024, 3, 15);
        wrp.EmployeeID = 1000779339;
        wrp.Domicilio_Fiscale = 'V SILVESTRI C N ';
        wrp.Dichiarazione_Muro_Contatore = 'di Proprietà';
        wrp.Di_essere = 'Proprietario';
        wrp.Dati_Catastali_SezioneUrbana = 'U';
        wrp.Data_Iscriz_Camera_Commercio = Datetime.newInstance(2024, 3, 31);
        wrp.CONTO_CONTRATTUALE = '200001088082';
        wrp.Commerciale_Nr = 6;
        wrp.Cognome_Nome_RecBolletta = 'COOPERATIVA INTREPID S R L PRE';
        wrp.Cognome = 'La Forgia';
        wrp.Codice_Fiscale3 = 'Tyriuy55t78g123s';
        wrp.Classificazione_Giuridica = 'Societa\'';
        wrp.Chiamante = 'La Forgia';
        wrp.CAP_RecBolletta = '71100';
        wrp.CAP_Fiscale = '71100';
        wrp.CAP2 = '71100';
        wrp.Appo_Ubicazione_Impianti = 'VIA PRINCIPE DI PIEMONTE, 8_COPERTINO_LE_73043_1_1________________________';
        wrp.Problem_Type = 'VARIAZIONE';
        wrp.Anno = 2008;

        RestRequest req = new RestRequest();
        req.requestBody = Blob.valueOf(JSON.serialize(wrp));
        RestContext.request = req;

        Test.startTest();
        AQP_OpCreate.OpCreateResponse resp = AQP_OpCreate.post();
        Test.stopTest();
    }

    @isTest
    static void testPostMethodWithVariazioneDatiFiscali() {
        // Full payload as provided
        String jsonPayload =
            '{' +
            '"Telefono_Chiamante":"3288012675",' +
            '"SOL_Transaction_ID":"SOLID_00000001177904",' +
            '"Sesso_Verifica":"Maschio",' +
            '"Problem_Type":"VARIAZIONE",' +
            '"Problem_Summary":"C.F./P.IVA",' +
            '"Problem_Description":"VARIAZIONE DATI FISCALI",' +
            '"Problem_Category":"DATI FISCALI",' +
            '"Phone_Number":"3288012675",' +
            '"Persona_Verifica":"FISICA",' +
            '"Nome_Verifica":"ANGELA",' +
            '"Mese_Verifica":7,' +
            '"Luogo_di_Nascita_Verifica":"TARANDO",' +
            '"Indirizzo_E_Mail_Chiamante":"g_lavarra@hotmail.com",' +
            '"Indirizzo_E_Mail2":"g_lavarra@hotmail.com",' +
            '"Indirizzo_E_Mail":"g_lavarra@hotmail.com",' +
            '"Importance":"Web",' +
            '"ID_fascicolo_ARCO":"9444511",' +
            '"Giorno_Verifica":5,' +
            '"EmployeeID":1000471130,' +
            '"Disponibilita_servizi_AQP":"1",' +
            '"Disponibilita_Fonti_Idriche":"1",' +
            '"Contatore3":0,' +
            '"Contatore":0,' +
            '"Cognome_Verifica":"PERRONE",' +
            '"CodiceUtenteInternet":437201,' +
            '"Codice_Fiscale_Verifica":"PRRNGL89C43B506K",' +
            '"Chiamante":"TER IMPRESE ",' +
            '"Appo_Ubicazione_Impianti":"_____________________________",' +
            '"Anno_Verifica":1917,' +
            '"Anno_Contratto":"200001108657",' +
            '"Abitativo_Nr":null' +
            '}';

        RestRequest req = new RestRequest();
        req.requestBody = Blob.valueOf(jsonPayload);
        RestContext.request = req;

        Test.startTest();
        AQP_OpCreate.OpCreateResponse resp = AQP_OpCreate.post();
        Test.stopTest();
    }

    @isTest
    static void testPostMethodWithVariazioneDatiRecapito() {
        // Full payload as provided
        String jsonPayload =
            '{' +
            '"Via_Variazione":"VIA MOLFETTA",' +
            '"TelefonoVarRec_Variazione":"3669047153",' +
            '"Telefono_Chiamante":"3288012675",' +
            '"SOL_Transaction_ID":"SOLID_00000001177903",' +
            '"RagSociale_Nominativo_Variazio":"PERRONE ANGELA",' +
            '"Provincia_Variazione":"BA",' +
            '"Problem_Type":"VARIAZIONE",' +
            '"Problem_Summary":"RECAPITO",' +
            '"Problem_Description":"PROSSIMO AL SUBENTRO",' +
            '"Problem_Category":"RECAPITO",' +
            '"Phone_Number":"3288012675",' +
            '"Motivo_Richiesta_Variazione":"PROSSIMO AL SUBENTRO",' +
            '"Localita_Variazione":"MOLFETTA",' +
            '"Indirizzo_E_Mail_Chiamante":"g_lavarra@hotmail.com",' +
            '"Indirizzo_E_Mail2":"g_lavarra@hotmail.com",' +
            '"Indirizzo_E_Mail":"g_lavarra@hotmail.com",' +
            '"Importance":"Web",' +
            '"EmployeeID":1000471130,' +
            '"Disponibilita_servizi_AQP":"1",' +
            '"Disponibilita_Fonti_Idriche":"1",' +
            '"Contatore3":0,' +
            '"Contatore":0,' +
            '"CodiceUtenteInternet":437201,' +
            '"Civico_Variazione":"8",' +
            '"Chiamante":"TER IMPRESE ",' +
            '"CAP_Variazione":"70056",' +
            '"Appo_Ubicazione_Impianti":"_____________________________",' +
            '"Anno_Contratto":"200001108657",' +
            '"Abitativo_Nr":null' +
            '}';

        RestRequest req = new RestRequest();
        req.requestBody = Blob.valueOf(jsonPayload);
        RestContext.request = req;

        Test.startTest();
        AQP_OpCreate.OpCreateResponse resp = AQP_OpCreate.post();
        Test.stopTest();
    }

    @isTest
    static void testPostMethodWithSpaccaVariazione() {
        // Full payload as provided
        String jsonPayload =
        '{' +
        '"Telefono_Chiamante":"3288012675",' +
        '"SOL_Transaction_ID":"SOLID_00000001177904",' +
        '"Sesso_Verifica":"Non binario",' +
        '"Problem_Type":"VARIAZIONE",' +
        '"Problem_Summary":"C.F./P.IVA",' +
        '"Problem_Description":"VARIAZIONE DATI FISCALI",' +
        '"Problem_Category":"DATI FISCALI",' +
        '"Phone_Number":"3288012675",' +
        '"Persona_Verifica":"FISICA",' +
        '"Nome_Verifica":"ANGELA",' +
        '"Mese_Verifica":7,' +
        '"Luogo_di_Nascita_Verifica":"TARANDO",' +
        '"Indirizzo_E_Mail_Chiamante":"g_lavarra@hotmail.com",' +
        '"Indirizzo_E_Mail2":"g_lavarra@hotmail.com",' +
        '"Indirizzo_E_Mail":"g_lavarra@hotmail.com",' +
        '"Importance":"Web",' +
        '"ID_fascicolo_ARCO":"9444511",' +
        '"Giorno_Verifica":5,' +
        '"EmployeeID":1000471130,' +
        '"Disponibilita_servizi_AQP":"1",' +
        '"Disponibilita_Fonti_Idriche":"1",' +
        '"Contatore3":0,' +
        '"Contatore":0,' +
        '"Cognome_Verifica":"PERRONE",' +
        '"CodiceUtenteInternet":437201,' +
        '"Codice_Fiscale_Verifica":"PRRNGL89C43B506K",' +
        '"Chiamante":"TER IMPRESE ",' +
        '"Appo_Ubicazione_Impianti":"_____________________________",' +
        '"Anno_Verifica":1917,' +
        '"Anno_Contratto":"200001108657",' +
        '"Abitativo_Nr":null' +
        '}';

        RestRequest req = new RestRequest();
        req.requestBody = Blob.valueOf(jsonPayload);
        RestContext.request = req;

        Test.startTest();
        AQP_OpCreate.OpCreateResponse resp = AQP_OpCreate.post();
        Test.stopTest();
    }

    @isTest
    static void testPostMethodWithVerificaPressione() {
        // Full payload as provided
        String jsonPayload =
            '{' +
            '"Telefono_Chiamante":"0809990099",' +
            '"SOL_Transaction_ID":"SOLID_00000001177906",' +
            '"Problem_Type":"VERIFICA",' +
            '"Problem_Summary":"PRESSIONE",' +
            '"Problem_Description":"PROSSIMO AL SUBENTRO",' +
            '"Problem_Category":"LIVELLO",' +
            '"LocalitaChiamante":"Bsceglie",' +
            '"Indirizzo_E_Mail_Chiamante":"G_lavarra@hotmail.com",' +
            '"Indirizzo_E_Mail2":"G_lavarra@hotmail.com",' +
            '"Indirizzo_E_Mail":"G_lavarra@hotmail.com",' +
            '"Importance":"Web",' +
            '"ID_fascicolo_ARCO":"9444528",' +
            '"EmployeeID":1000471130,' +
            '"Disponibilita_servizi_AQP":"1",' +
            '"Disponibilita_Fonti_Idriche":"1",' +
            '"Contatore3":1,' +
            '"Contatore":1,' +
            '"CodiceUtenteInternet":437201,' +
            '"Chiamante":"Ter Imprese ",' +
            '"Appo_Ubicazione_Impianti":"_____________________________",' +
            '"Anno_Contratto":"200001108657",' +
            '"Abitativo_Nr":null' +
            '}';
        RestRequest req = new RestRequest();
        req.requestBody = Blob.valueOf(jsonPayload);
        RestContext.request = req;

        Test.startTest();
        AQP_OpCreate.OpCreateResponse resp = AQP_OpCreate.post();
        Test.stopTest();
    }

    @isTest
    static void testPostMethodWithPROTEUS() {
        // Full payload as provided
        String jsonPayload =
            '{' +
            '"Gruppo_ACS": "gruppo front office",' +
            '"Compartimento_ACS": "",' +
            '"ASSIGNED_TO_ACS": "operatore 4",' +
            '"Problem_Type": "Informazione",' +
            '"Problem_Category": "autolettura",' +
            '"Problem_Summary": "autolettura",' +
            '"Problem_Description": "corallocooking@pec.it - POSTA CERTIFICATA: Sollecito voltura aziendale corallo cooking",' +
            '"Provenienza": "MAIL2ACS",' +
            '"Data_Protocollo": "2023-11-17T00:00:00Z",' +
            '"Protocollo_Proteus": "20230214112317",' +
            '"Utente_Proteus": "PEC-CC",' +
            '"Utente_ACS": "Responsabile CC",' +
            '"ID_fascicolo_ARCO": ""' +
            '}';

        RestRequest req = new RestRequest();
        req.requestBody = Blob.valueOf(jsonPayload);
        RestContext.request = req;

        Test.startTest();
        AQP_OpCreate.OpCreateResponse resp = AQP_OpCreate.post();
        Test.stopTest();
    }

    @isTest
    static void testPostMethodWithPROTEUSCoda() {
        // Full payload as provided
        String jsonPayload =
            '{' +
            '"Gruppo_ACS": "gruppo_front_office",' +
            '"Compartimento_ACS": "BARI",' +
            '"ASSIGNED_TO_ACS": "",' +
            '"Problem_Type": "Informazione",' +
            '"Problem_Category": "autolettura",' +
            '"Problem_Summary": "autolettura",' +
            '"Problem_Description": "corallocooking@pec.it - POSTA CERTIFICATA: Sollecito voltura aziendale corallo cooking",' +
            '"Provenienza": "MAIL2ACS",' +
            '"Data_Protocollo": "2023-11-17T00:00:00Z",' +
            '"Protocollo_Proteus": "20230214112317",' +
            '"Utente_Proteus": "PEC-CC",' +
            '"Utente_ACS": "Responsabile CC",' +
            '"ID_fascicolo_ARCO": ""' +
            '}';

        RestRequest req = new RestRequest();
        req.requestBody = Blob.valueOf(jsonPayload);
        RestContext.request = req;

        Test.startTest();
        AQP_OpCreate.OpCreateResponse resp = AQP_OpCreate.post();
        Test.stopTest();
    }

    @isTest
    static void testPostMethodWithMiscError() {
        // Full payload as provided
        String jsonPayloadType =
            '{' +
            '"Telefono_Chiamante":"",' +
            '"SOL_Transaction_ID":"",' +
            '"Problem_Type":"",' +
            '"Problem_Summary":"",' +
            '"Problem_Description":"",' +
            '"Problem_Category":"",' +
            '"LocalitaChiamante":"",' +
            '"Indirizzo_E_Mail_Chiamante":"",' +
            '"Indirizzo_E_Mail2":"",' +
            '"Indirizzo_E_Mail":"",' +
            '"Importance":"Web"' +
            '}';
        RestRequest req = new RestRequest();
        req.requestBody = Blob.valueOf(jsonPayloadType);
        RestContext.request = req;

        Test.startTest();
        AQP_OpCreate.OpCreateResponse resp = AQP_OpCreate.post();
        Test.stopTest();
    }

    @isTest
    static void testPostMethodWithMiscErrora() {
        String jsonPayload =
            '{' +
            '"Telefono_Chiamante":"",' +
            '"SOL_Transaction_ID":"",' +
            '"Problem_Type":"xxx",' +
            '"Problem_Summary":"",' +
            '"Problem_Description":"",' +
            '"Problem_Category":"",' +
            '"LocalitaChiamante":"",' +
            '"Indirizzo_E_Mail_Chiamante":"",' +
            '"Indirizzo_E_Mail2":"",' +
            '"Indirizzo_E_Mail":"",' +
            '"Importance":"Web"' +
            '}';
        RestRequest req = new RestRequest();
        req.requestBody = Blob.valueOf(jsonPayload);
        RestContext.request = req;

        Test.startTest();
        AQP_OpCreate.OpCreateResponse resp = AQP_OpCreate.post();
        Test.stopTest();
    }

    @isTest
    static void testPostMethodWithMiscErrorb() {
        String jsonPayload =
            '{' +
            '"Telefono_Chiamante":"",' +
            '"SOL_Transaction_ID":"",' +
            '"Problem_Type":"sss",' +
            '"Problem_Summary":"",' +
            '"Problem_Description":"",' +
            '"Problem_Category":"ssss",' +
            '"LocalitaChiamante":"",' +
            '"Indirizzo_E_Mail_Chiamante":"",' +
            '"Indirizzo_E_Mail2":"",' +
            '"Indirizzo_E_Mail":"",' +
            '"Importance":"Web"' +
            '}';
        RestRequest req = new RestRequest();
        req.requestBody = Blob.valueOf(jsonPayload);
        RestContext.request = req;

        Test.startTest();
        AQP_OpCreate.OpCreateResponse resp = AQP_OpCreate.post();
        Test.stopTest();
    }

    @isTest
    static void testPostMethodWithMiscErrorc() {
        String jsonPayload =
            '{' +
            '"Telefono_Chiamante":"",' +
            '"SOL_Transaction_ID":"",' +
            '"Problem_Type":"xxx",' +
            '"Problem_Summary":"xxx",' +
            '"Problem_Description":"",' +
            '"Problem_Category":"xxx",' +
            '"LocalitaChiamante":"",' +
            '"Indirizzo_E_Mail_Chiamante":"",' +
            '"Indirizzo_E_Mail2":"",' +
            '"Indirizzo_E_Mail":"",' +
            '"Importance":"Web",' +
            '"Appo_Ubicazione_Impianti":"",' +
            '"Anno_Contratto":"",' +
            '"Abitativo_Nr":null' +
            '}';
        RestRequest req = new RestRequest();
        req.requestBody = Blob.valueOf(jsonPayload);
        RestContext.request = req;

        Test.startTest();
        AQP_OpCreate.OpCreateResponse resp = AQP_OpCreate.post();
        Test.stopTest();
    }

    @isTest
    static void testPostMethodWithInsertOrigin() {
        String jsonPayload =
            '{' +
            '"Telefono_Chiamante":"",' +
            '"SOL_Transaction_ID":"",' +
            '"Problem_Type":"xxx",' +
            '"Problem_Summary":"xxx",' +
            '"Problem_Description":"",' +
            '"Problem_Category":"xxx",' +
            '"LocalitaChiamante":"",' +
            '"Indirizzo_E_Mail_Chiamante":"",' +
            '"Indirizzo_E_Mail2":"",' +
            '"Protocollo_Proteus": "",' +
            '"Indirizzo_E_Mail":"",' +
            '"Importance":""' +
            '}';
        RestRequest req = new RestRequest();
        req.requestBody = Blob.valueOf(jsonPayload);
        RestContext.request = req;

        Test.startTest();
        AQP_OpCreate.OpCreateResponse resp = AQP_OpCreate.post();
        Test.stopTest();
    }

    @isTest
    static void testPostMethodWithInsertBPCA() {
        String jsonPayload =
            '{' +
            '"Telefono_Chiamante":"3423120485",' +
            '"SOL_Transaction_ID":"SOLID_00000001177902",' +
            '"ProvResidenza":"BA",' +
            '"Problem_Type":"INFORMAZIONE",' +
            '"Problem_Summary":"Autolettura",' +
            '"Problem_Description":"PROVA Allaccio Abusivo",' +
            '"Problem_Category":"Autolettura",' +
            '"Nome":"TIZIANA",' +
            '"LocalitaChiamante":"BARI",' +
            '"Importance":"Web",' +
            '"Chiamante":"SGARRO",' +
            '"Abitativo_Nr":null,' +
            '"EmployeeID":1000000000,' +
            '"CONTO_CONTRATTUALE":"2000000000000"' +
            '}';
        RestRequest req = new RestRequest();
        req.requestBody = Blob.valueOf(jsonPayload);
        RestContext.request = req;

        Test.startTest();
        AQP_OpCreate.OpCreateResponse resp = AQP_OpCreate.post();
        Test.stopTest();
    }

    @isTest
    static void testPostMethodWithInsertCAfail() {
        String jsonPayload =
            '{' +
            '"Telefono_Chiamante":"3423120485",' +
            '"SOL_Transaction_ID":"SOLID_00000001177902",' +
            '"ProvResidenza":"BA",' +
            '"Problem_Type":"INFORMAZIONE",' +
            '"Problem_Summary":"Autolettura",' +
            '"Problem_Description":"PROVA Allaccio Abusivo",' +
            '"Problem_Category":"Autolettura",' +
            '"Nome":"TIZIANA",' +
            '"LocalitaChiamante":"BARI",' +
            '"Importance":"Web",' +
            '"Chiamante":"SGARRO",' +
            '"Abitativo_Nr":null,' +
            '"EmployeeID":1000000000,' +
            '"CONTO_CONTRATTUALE":"abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"' +
            '}';
        RestRequest req = new RestRequest();
        req.requestBody = Blob.valueOf(jsonPayload);
        RestContext.request = req;

        Test.startTest();
        AQP_OpCreate.OpCreateResponse resp = AQP_OpCreate.post();
        Test.stopTest();
    }


    @isTest
    static void testPostMethodWithTassonomiaNotWeb() {
        String jsonPayload =
            '{' +
            '"Telefono_Chiamante":"3470834261",' +
            '"SOL_Transaction_ID":"SOLID_00000001167903",' +
            '"ProvResidenza":"TA",' +
            '"Problem_Type":"DOMICILIAZIONE",' +
            '"Problem_Summary":"Revoca",' +
            '"Problem_Description":"Richiesta adesione/variazione domiciliazione bancaria su IBAN IT70P0306941564100000007999",' +
            '"Problem_Category":"SERVIZI",' +
            '"Phone_Number":"3470834261",' +
            '"Nome":"COSIMO",' +
            '"Localita_Residenza":"SAVA",' +
            '"Indirizzo_E_Mail_Chiamante":"savycaputo.sc@gmail.com",' +
            '"Indirizzo_E_Mail":"savycaputo.sc@gmail.com",' +
            '"Indirizzo_Chiamante":"VIA MAZZINI 7O ",' +
            '"Importance":"Web",' +
            '"ID_fascicolo_ARCO":"9434616",' +
            '"EmployeeID":1000002242,' +
            '"CONTO_CONTRATTUALE":"220991020102",' +
            '"Codice_Fiscale2":"BCCCSM17L05I467T",' +
            '"Chiamante":"BUCCOLIER",' +
            '"CAP_Chiamante":"74028",' +
            '"Anno_Contratto":"200001108657"' +
            '}';
        RestRequest req = new RestRequest();
        req.requestBody = Blob.valueOf(jsonPayload);
        RestContext.request = req;

        Test.startTest();
        AQP_OpCreate.OpCreateResponse resp = AQP_OpCreate.post();
        Test.stopTest();
    }

    @IsTest
    static void testIdRichiesta() {
        // Creiamo un'istanza di OpCreateResponse
        AQP_OpCreate.OpCreateResponse response = new AQP_OpCreate.OpCreateResponse();
        
        response.ID_richiesta = '001';
    }
}