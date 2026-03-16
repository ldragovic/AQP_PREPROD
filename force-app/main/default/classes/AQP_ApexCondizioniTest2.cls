@IsTest
private class AQP_ApexCondizioniTest2 {
    @TestSetup
    static void makeData() {
        AQP_Tassonomia__c taxNuovoContratto = AQP_TestSetupClass.createTassonomiaNuovoContratto();
        AQP_Tassonomia__c taxNuovoAllaccio = AQP_TestSetupClass.createTassonomiaNuovoAllaccio();
        AQP_Tassonomia__c taxNuovoAllaccioMigrato = AQP_TestSetupClass.createTassonomiaNuovoAllaccioMigrato();
        Case caseNuovoAllaccio = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(taxNuovoAllaccio.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), taxNuovoAllaccio.Id).withMacroCategoria('Contrattualistica').withCategoria('Nuova Somministrazione').withSottoCategoria('Nuovo Allaccio').withProcesso('NuovoAllaccio').build();
        AQP_Reparti__c abi = new AQP_Reparti__c(AQP_Regione__c = 'Campania', AQP_Comune__c = 'MARANO', AQP_Conto_Terzi_Idrico__c = false);
        insert abi;
        caseNuovoAllaccio.AQP_Abitato__c = abi.Id;
        caseNuovoAllaccio.Esito__c = AQP_Constants.CASE_ESITO_NEGATIVO;
        vlocity_cmt__ServicePoint__c s = AQP_TestSetupClass.creaServicePoint();
        Account acc = new AQP_TestDataFactory.AccountBuilder().withContoContrattuale('1234s56789').buildAndSave();
        caseNuovoAllaccio.AQP_Service_Point__c = s.Id;
        caseNuovoAllaccio.AccountId = acc.Id;
        caseNuovoAllaccio.AQP_Nuovo_Allaccio_Figlio__c = true;
        caseNuovoAllaccio.Status = AQP_Constants.CASE_STATO_CHIUSO;
        insert caseNuovoAllaccio;
        Case caseNuovoContratto = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(taxNuovoContratto.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), taxNuovoContratto.Id).withMacroCategoria('Contrattualistica').withCategoria('Nuova Somministrazione').withSottoCategoria('Nuovo Contratto').withProcesso('Nuovo Contratto').withAbitato().build();
        caseNuovoContratto.ParentId = caseNuovoAllaccio.Id;
        caseNuovoContratto.AQP_Case_creato_automaticamente__c = false;
        insert caseNuovoContratto;
        Case caseNuovoAllaccio2 = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(taxNuovoAllaccio.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), taxNuovoAllaccio.Id).withMacroCategoria('Contrattualistica').withCategoria('Nuova Somministrazione').withSottoCategoria('Nuovo Allaccio').withProcesso('NuovoAllaccio').build();
        AQP_Reparti__c abi2 = new AQP_Reparti__c(AQP_Regione__c = 'Campania', AQP_Comune__c = 'SOMMA', AQP_Conto_Terzi_Idrico__c = true);
        insert abi2;
        caseNuovoAllaccio2.AQP_Abitato__c = abi2.Id;
        insert caseNuovoAllaccio2;
        AQP_Appuntamento__c appInn = AQP_TestSetupClass.creaAppuntamento(caseNuovoAllaccio.Id, 'ATTIVITA CONCLUSA');
        appInn.AQP_Id_Appuntamento__c = '1777777';
        appInn.AQP_STATO_APPUNTAMENTO__c = 'ATTIVITA CONCLUSA';
        appInn.AQP_TIPO_SERVIZIO__c = 'P';
        appInn.AQP_TIPO_IMPIANTO__c = 'IIMA';
        appInn.AQP_Concordato__c = '1';
        appInn.AQP_FirmaPreventivo__c = 'SI';
        appInn.AQP_CausaleEsitoAppuntamento__c = '1';
        appInn.AQP_DocVincolante__c = 'NO';
        appInn.AQP_Non_accatastabile__c = 'S';
        appInn.AQP_NON_ACCATASTATO__c = 'S';
        appInn.AQP_SETTORE_INDUSTRIALE__c = 'test';
        appInn.AQP_COMUNE_CATASTALE__c = 'Napoli';
        appInn.AQP_TIPO_ALLACCIO_DA_REALIZZARE__c = 'I';
        AQP_EsitoGeoCallWrapper wrp = new AQP_EsitoGeoCallWrapper();
        wrp.CaseNumber = caseNuovoAllaccio.CaseNumber;
        wrp.IdAppuntamentoAgenda = '12412';
        AQP_EsitoGeoCallWrapper.Appuntamento app = new AQP_EsitoGeoCallWrapper.Appuntamento();
        app.VIA4_EDIFICIO = 'presso Piazzetta';
        app.VIA4_ACQUA = 'presso Piazzetta';
        app.VIA_EDIFICIO = '0710050576700000000001    0000099999    0';
        app.VIA_ACQUA = '0710050576700000000001    0000099999    0';
        app.TRASFORMAZIONE = 'N';
        app.TOTALE_PREVENTIVO = '1315.57';
        app.TITOLO_DI_POSSESSO = '1';
        app.TIPOLOGIA_CONTRATTO = 'A';
        app.TIPO_USO = '011_DOMESTICO_NR';
        app.TIPO_SERVIZIO = 'P';
        app.TIPO_IMPIANTO = 'IIMP';
        app.TIPO_EDIFICIO = 'A3';
        app.TIPO_CONCESSIONE_EDILIZIA = '3';
        app.TIPO_ALLACCIO_DA_REALIZZARE = 'I';
        app.TIPO_ALLACCIAMENTO_FOGNA = '1';
        app.TEL_RICHIEDENTE = '3336565987';
        app.TEL_INT = '3334455623';
        app.TASSONOMIA = 'A';
        app.SUB = '7';
        app.STATO_APPUNTAMENTO = 'ATTIVITA CONCLUSA';
        app.STAMPA_CONSEGNACONTRATTO = 'N';
        app.SOTTOCIVICO_EDIFICIO = 'A';
        app.SOTTOCIVICO_ACQUA = 'A';
        app.SOCIETA_TERZE = 'S';
        app.SEZIONE_URBANA = 'U';
        app.SESSO = 'M';
        app.RITARDO_CAUSA_CLIENTE = '0';
        app.QUALITA = 'S';
        app.PROVINCIA_RECAPITO_BOLLETTA = 'BA';
        app.PROPRIETA_DEL_MURO = '1';
        app.PROIEZIONE_MT_IDRICO = '9.0';
        app.PRIVATO_ORGANIZZAZIONE = '1';
        app.PRIMA_DATA_PROPOSTA = '20240225';
        app.PIANO_TUTELA_DELLE_ACQUE = 'N';
        app.PERTINENZA_REALIZZ_IMPIANTI = '1';
        app.PAVIMENTAZIONE_STRADALE = '02';
        app.PARTICELLA = '1';
        app.ORA_SBLOCCO_PRESTAZIONE = '1304';
        app.ORA_RICEZIONE_RICHIESTA = '1249';
        app.ORA_INIZIO_PRESTAZIONE = '1304';
        app.ORA_ESITO = '1307';
        app.NON_FATTIBILITA_ALLACCIAMENTO = 'N';
        app.NON_DISALIMENTABILE = 'NO';
        app.NON_ACCATASTATO = 'N';
        app.NON_ACCATASTABILE = 'N';
        app.NOME_SQUADRA = 'AMBITO 22';
        app.NOME_RICHIEDENTE = 'LUIGI';
        app.NOME_OPERATORE_ESITO = 'STACU';
        app.NOME_OPERATORE_ASSEGNATARIO = 'STACU';
        app.NOME_INT = 'LUIGI';
        app.NOLO_CONTATORE = 'ND';
        app.NECESSITA_BON_SOSTITUZIONE = 'N';
        app.NAZIONE_INT = 'IT';
        app.N_MODULI_CONTRATTUALI = '1';
        app.MODIFICATI_DATI_IN_CAMPO = 'S';
        app.MODALITA_DI_PAGAMENTO = 'R';
        app.MAT = 'CO_P_Lecce';
        app.MANOMISSIONE_SEDE_STRADALE = 'Se allaccio sito in centro storico, necessita Nomina Archeologo; mediamente, ogni ripristino, presenta una larghezza di 5.00 metri ed una lunghezza variabile a seconda della larghezza della carreggiata interessata dai lavori. Pertanto, in fase di sopralluogo dovranno essere computati oneri aggiuntivi per la viabilità pari a 5.63 €/mq, oltre IVA. Le dimensioni dei ripristini dovranno essere: - Larghezza ripristino: 5.00 m (in asse allo scavo); - Lunghezza Ripristino: pari alla larghezza della strada.';
        app.LUOGO_NASCITA = 'ROMA';
        app.LONGITUDINEBOOKING = '18.05533';
        app.LONGITUDINE_INIZIO_PRESTAZIONE = '16.84328263';
        app.LONGITUDINE_ACQUA = '18.05533';
        app.LONGITUDINE = '16,8431682';
        app.LOCALITA_RECAPITO_BOLLETTA = 'MODUGNO';
        app.LIVELLO_DI_SERVIZIO = '7';
        app.LIVELLO_APPLICATO = '2';
        app.LATITUDINEBOOKING = '40.2772';
        app.LATITUDINE_INIZIO_PRESTAZIONE = '41.1333975';
        app.LATITUDINE_ACQUA = '40.2772';
        app.LATITUDINE = '41,13339438';
        app.INDIRIZZO_RECAPITO_BOLLETTA = 'VIA ROMA';
        app.INDIRIZZO_INT = 'VIA ROMA';
        app.IMPMULTIPLO_ESISTENTE = 'false';
        app.IMPMULTIPLO_DA_REALIZZARE = 'false';
        app.ID_TICKET_ACS = 'OC0000023058343';
        app.ID_APPUNTAMENTO = '797653';
        app.FUORI_DA_CONVENZIONE_ATO = '0';
        app.FONTI_IDRICHE_ALTERNATIVE = '5';
        app.FOGLIO = '9';
        app.FLAG_PERSONALIZZATO = 'false';
        app.FASCIA_DA = '0800';
        app.FASCIA_A = '1700';
        app.ESITO_SOPRALLUOGO = '1';
        app.ESITO_SAP = 'S';
        app.ESITO_GEOCALL = 'S';
        app.EMAIL = 'l.severino@almaviva.it';
        app.EFFETTUA_SOPRALLUOGO = 'S';
        app.DOCUMENTI_SAP = 'Certificato di conformità imp.';
        app.DOCUMENTI_ACS = 'Fotocopia Codice Fiscale / PI * NV * R\nDich. Sostit atto di notorietà * NV * R\nCop. doc. riconosc. con validi * NV * R\ncertificaz. Idoneita fossa biologica  * NV * R\nConcessione edilizia  * NV * R\nDati Identificativi Catastali dell\'Immobile  * NV * R\nCertificato di conformità imp. * V * R\nTitolo di proprieta\' o contratto di locazione  * NV * R\nplico pdf automatico * NV * R\nCop. doc. riconosc. con validi pag.2 * NV * R\nModulo Esecuzione Appuntamento * NV * R\nFoto Targhetta * NV * R\nRichiesta sottoscrizione Contratto * NV * R';
        app.DOC_VINCOLANTE_X_ALLACCIO = 'N';
        app.DOC_NON_VINCOLANTE_X_ALLACCIO = 'N';
        app.DETTAGLIO_TICKET_ACS = 'TEST TD 22.02';
        app.DENOM_RECAPITO_BOLLETTA = 'LUIGI BIANCHI';
        app.DATASTAMP = '20240222';
        app.DATA_TITOLO_POSSESSO = '20240221';
        app.DATA_TICKET_ACS = '20240222';
        app.DATA_SBLOCCO_PRESTAZIONE = '20240222';
        app.DATA_RICEZIONE_RICHIESTA = '20240222';
        app.DATA_INSERIMENTO_APP = '20240222';
        app.DATA_INIZIO_PRESTAZIONE = '20240222';
        app.DATA_ESITO_SOPRALLUOGO = '20240222';
        app.DATA_ESECUZIONE_APPUNTAMENTO = '20240222';
        app.DATA_DI_NASCITA_PERSONA_FISICA = '19800518';
        app.DATA_CONSEGNA = '20240222';
        app.DATA_APPUNTAMENTO = '20240225';
        app.DA_UBICARE_ACQUA = '1';
        app.CONTATORE_AGGIUNTIVO = 'N';
        app.CONSENSO_ANTICIPO_PRESTAZIONE = '1';
        app.CON_SOPRALLUOGO = 'S';
        app.CON_PRESENZA_CLIENTE = 'N';
        app.COMUNICAZIONE = 'S';
        app.COMUNE_RECAPITO_BOLLETTA = 'MODUGNO';
        app.COMUNE_INT = 'MODUGNO';
        app.COMUNE_CATASTALE = 'COPERTINO';
        app.COMUNE_AMMINISTRATIVO = 'COPERTINO';
        app.COLLOCAZIONE_CONTATORE = 'B';
        app.COGNOME_RICHIEDENTE = 'BIANCHI';
        app.COGNOME_OPERATORE_ESITO = 'PREVENTIVI';
        app.COGNOME_OPERATORE_ASSEGNATARIO = 'PREVENTIVI';
        app.COGNOME_INT = 'BIANCHI';
        app.CODICE_MAGAZZINO = '0008';
        app.CODICE_DIVISIONE = '1022';
        app.CODICE_COMUNE_CATASTALE = 'C978';
        app.CODICE_CA = '200001087950';
        app.CODICE_BP = '1002741106';
        app.COD_FISCALE_RICH = 'BNCLGU80E18H501C';
        app.COD_FISCALE = 'BNCLGU80E18H501C';
        app.CLIENTE_STAGIONALE = 'N';
        app.CLIENTE_PRESENTE = 'S';
        app.CLIENTE_ACCETTA_PREVENTIVO = 'N';
        app.CIVICO_RECAPITO_BOLLETTA = '3';
        app.CIVICO_INT = '3';
        app.CIVICO_EDIFICIO = '1';
        app.CIVICO_ACQUA = '1';
        app.CAUSALE_ESITO_SOPRALLUOGO = '1';
        app.CAP_RECAPITO_BOLLETTA = '70026';
        app.CAP_INT = '70026';
        app.AUTORIZZAZIONE_SCARICO = 'N';
        app.ANALISI_DI_LABORATORIO = 'N';
        app.ADEGUAMENTO_CALIBRO = 'N';
        app.ACQUISISCE_FIRMA = 'S';
        app.TIPO_LAVORO_IDRICO = 'COMPLESSO';
        app.TIPO_LAVORO_FOGNA = 'COMPLESSO';
        app.TICKET_IMPIANTO_PADRE = '0C000338852';
        app.CONTATORE_PADRE = '3333';
        wrp.CausaleEsitoAppuntamento = '1';
        AQP_EsitoGeoCallWrapper.Changes changes = new AQP_EsitoGeoCallWrapper.Changes();
        changes.CAMPOMODIFICATO = 'CAMPOMODIFICATO;LIVELLO_APPLICATO';
        wrp.Changes = changes;
        wrp.PredisposizioniAggiuntiveNicchiaMultiplo = '';
        wrp.ImpiantoFiglio = '';
        List<AQP_WFSap_AttivitaPreventivazione.Ubicazione_fogna> ubiList = new List<AQP_WFSap_AttivitaPreventivazione.Ubicazione_fogna>();
        AQP_WFSap_AttivitaPreventivazione.Ubicazione_fogna ubi1 = new AQP_WFSap_AttivitaPreventivazione.Ubicazione_fogna();
        ubi1.VIA_FOGNA = '0710050576700000000001    0000099999    0';
        ubi1.PROIEZIONE_MT_FOGNA = '6.0';
        ubi1.LONGITUDINE = '0710050576700000000001    0000099999    0';
        ubi1.LONGITUDINE = '18.049675';
        ubi1.LATITUDINE = '40.274118';
        ubi1.ID_UBICAZIONE = '9938';
        ubi1.FOGNA_CONSORTILE = 'N';
        ubi1.DA_UBICARE_FOGNA = 'S';
        ubi1.fogna_consortile = 'S';
        ubi1.CIVICO_FOGNA = '1';
        ubiList.add(ubi1);
        wrp.UbicazioniFogna = ubiList;
        wrp.IdDocumentiConsegnati = 'DocConsegnati:03;04;05;18;30;24_DocDaConsegnare:10';
        wrp.PredisposizioniAggiuntiveTesto = '';
        wrp.EsitoSAP = 'S';
        wrp.AttiAutorizzativi = '';
        wrp.EffettuaSopralluogo = 'S';
        wrp.Esito = 'S';
        wrp.DataEsecuzioneAppuntamento = '2024-02-22T12:07:58.000Z';
        wrp.FirmaPreventivo = 'S';
        wrp.LongitudineBooking = '18.05533';
        wrp.EsitoAppuntamento = 'S';
        wrp.FirmaContratto = 'S';
        wrp.ContrattoObbligatorio = 'S';
        wrp.ClientePresente = 'S';
        wrp.IdTicketOriginario = '0000C3232';
        wrp.LatitudineBooking = '40.2772';
        wrp.Appuntamento = app;
        String jsonRequest = JSON.serialize(wrp);
        appInn.AQP_Request__c = jsonRequest;
        insert appInn;
        AQP_Completamento_Dati__c complDati = new AQP_Completamento_Dati__c(AQP_Case__c = caseNuovoAllaccio.Id, AQP_Stato__c = AQP_Constants.COMPLETAMENTODATI_STATO_CHIUSO, AQP_Modalit_Pagamento__c = 'U', AQP_Di_essere__c = '1', AQP_Titolare__c = 'Tit', AQP_Essere_dal__c = Date.today(), AQP_Immobile__c = '1', AQP_Numero_Concessione__c = '1', AQP_Data_concessione__c = Date.today(), AQP_Fonti_alternative__c = 'Fonti', AQP_Numero_componenti__c = 2, AQP_Propriet_del_muro__c = 'Prop', AQP_Allaccio_Fogna__c = '1', AQP_Numero_alla_fogna__c = String.valueOf(11), AQP_Data_alla_fogna__c = Date.today(), AQP_Sezione_Urbana__c = 'Sez', AQP_Foglio__c = '0000', AQP_Particella__c = '00000', AQP_Subalterno__c = '0000', AQP_No_Accatastato__c = false, AQP_Non_accatastabile__c = false, AQP_Rilascio_Info__c = 'Ril', AQP_Contratto_firmato__c = true);
        insert complDati;
        AQP_Checklist_Item__c itemCheck = new AQP_Checklist_Item__c();
        itemCheck.AQP_Codice_Documento__c = '10';
        itemCheck.AQP_Case__c = caseNuovoAllaccio.Id;
        insert itemCheck;
        AQP_Verbale_Verifica_Contatore__c vvc = new AQP_Verbale_Verifica_Contatore__c(AQP_Ditta__c = 'Ditta02', AQP_tipo__c = '1', ULM_Report__c = '00001', AQP_Partita_IVA__c = '07411460723', AQP_Case__c = caseNuovoAllaccio.Id);
        insert vvc;
        AQP_Ubicazione_Impianto__c ub = new AQP_Ubicazione_Impianto__c();
        ub.AQP_Tipo_Impianto__c = 'Idrico';
        ub.AQP_Appuntamento__c = appInn.Id;
        ub.AQP_Fogna_Consortile_Ubicazione__c = 'S';
        insert ub;
        AQP_Ubicazione_Impianto__c ub2 = new AQP_Ubicazione_Impianto__c();
        ub2.AQP_Tipo_Impianto__c = 'Idrico';
        ub2.AQP_Appuntamento__c = appInn.Id;
        ub2.AQP_Fogna_Consortile_Ubicazione__c = 'N';
        insert ub2;
        AQP_Tassonomia__c tassonomia = new AQP_TestDataFactory.TassonomiaBuilder().withAttivo(true).withProcesso('AutorizzazioneScaricoI07').withSommarioRichiesta('Rinnovo').withSottoclasse('Autorizzazione allo scarico').withTipoRichiesta('Servizi').withName('Servizi - Autorizzazione allo scarico - Rinnovo').buildAndSave();
        Case caseAut = new AQP_TestDataFactory.CaseBuilder(AQP_Constants.autorizzazioneAlloScarico_ConIndicatore_RecordTypeID, tassonomia.Id).withMacroCategoria('Servizi').withCategoria('Autorizzazione allo scarico').withSottoCategoria('Rinnovo').withProcesso('AutorizzazioneScaricoI07').build();
        caseAut.AQP_Fase__c = '1';
        caseAut.AQP_OrdineOperazione__c = '1';
        caseAut.AQP_Abitato__c = abi.Id;
        insert caseAut;
        AQP_Indicatore_Arera__c indicatore = new AQP_Indicatore_Arera__c(Name = 'I07', Durata__c = 5, AQP_Business_Hours__c = [SELECT Id FROM BusinessHours WHERE IsDefault = TRUE].Id, Unita_di_tempo__c = 'Giorni');
        insert indicatore;
        AQP_Codici_Ateco__c ateco1 = new AQP_Codici_Ateco__c(Name = 'testAteco1', AQP_Descrizione__c = 'testDescrizione1', AQP_Documenti_Aggiuntivi__c = 'testDoc1', AQP_Valori_Causali_non_Disalimentabilita__c = 'testCausali1', AQP_Lettera_Categoria_Attivit_AB__c = 'a', AQP_Lettera_Categoria_Attivita_AT__c = 'a', AQP_Scarico_da_Autorizzare__c = true, AQP_Uso_del_servizio__c = '030_INDUSTRIALE', AQP_Codici_Documenti_Aggiuntivi__c = '1', AQP_Codice_Ateco__c = 'test');
        AQP_Comune_Catastale__c cc = new AQP_Comune_Catastale__c(Name = 'Napoli');
        insert cc;
        AQP_Stradario__c stradario = new AQP_TestDataFactory.StradarioBuilder('0000000001', '0000099999', 'VIA XI FEBBRAIO', 'ASCOLI SATRIANO').build();
        insert stradario;
        /*Case caseNuovoAllaccioMigrato = new AQP_TestDataFactory.CaseBuilder(Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get(taxNuovoAllaccioMigrato.AQP_Record_Type_DeveloperName__c).getRecordTypeId(), taxNuovoAllaccioMigrato.Id).withMacroCategoria('Contrattualistica').withCategoria('Nuova Somministrazione').withSottoCategoria('Nuovo Allaccio Migrato').withProcesso('NuovoAllaccioMigrato').build();
        caseNuovoAllaccioMigrato.AQP_Migrato__c = true;
        caseNuovoAllaccioMigrato.AQP_Numero_Ricontatto__c = '333355589';
        caseNuovoAllaccioMigrato.ParentId = caseNuovoAllaccio.Id;
        insert caseNuovoAllaccioMigrato;
        */ vlocity_cmt__Premises__c prem = new vlocity_cmt__Premises__c();
        prem.vlocity_cmt__UnitNumber__c = '12';
        prem.vlocity_cmt__City__c = 'VOLLA';
        prem.AQP_Frazione__c = 'VOLLA';
        prem.vlocity_cmt__StreetAddress__c = 'PARCO VERDE';
        insert prem;
        vlocity_cmt__ServicePoint__c s2 = new vlocity_cmt__ServicePoint__c();
        s2.vlocity_cmt__PremisesId__c = prem.Id;
        s2.vlocity_cmt__ServicePointNumber__c = '80033';
        s2.AQP_Codice_Impianto__c = '80033';
        s2.AQP_Stato__c = 'Libero';
        s2.vlocity_cmt__InstallationType__c = 'IDMA';
        s2.AQP_Impianto_Padre__c = s.Id;
        insert s2;
    }

    @isTest
    static void testCheckIA66Esito() {
        List<Case> caseList = [SELECT Id, CaseNumber FROM Case WHERE AQP_Processo__c = 'Nuovo Contratto' LIMIT 1];
        if (!caseList.isEmpty()) {
            Test.startTest();
            AQP_ApexCondizioni.RitornoCond risultato = AQP_ApexCondizioni.checkIA66(caseList[0].Id);
            Test.stopTest();
        }
    }
    @isTest
    static void testCheckIA66EsitoFalse() {
        List<Case> caseList = [SELECT Id, CaseNumber FROM Case WHERE AQP_Processo__c = 'AutorizzazioneScaricoI07' LIMIT 1];
        if (!caseList.isEmpty()) {
            Test.startTest();
            AQP_ApexCondizioni.RitornoCond risultato = AQP_ApexCondizioni.checkIA66(caseList[0].Id);
            Test.stopTest();
        }
    }
    @isTest
    static void testCheckIA66ContoIdrico() {
        List<Case> caseList = [SELECT Id, CaseNumber, AQP_Abitato__r.AQP_Conto_Terzi_Idrico__c FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' AND AQP_Abitato__r.AQP_Conto_Terzi_Idrico__c = TRUE LIMIT 1];
        if (!caseList.isEmpty()) {
            Test.startTest();
            AQP_ApexCondizioni.RitornoCond risultato = AQP_ApexCondizioni.checkIA66(caseList[0].Id);
            Test.stopTest();
        }
    }
    @isTest
    static void testCheckIA66() {
        List<Case> caseList = [SELECT Id, CaseNumber, AQP_Abitato__r.AQP_Conto_Terzi_Idrico__c FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' AND AQP_Abitato__r.AQP_Conto_Terzi_Idrico__c = FALSE LIMIT 1];
        if (!caseList.isEmpty()) {
            Test.startTest();
            AQP_ApexCondizioni.RitornoCond risultato = AQP_ApexCondizioni.checkIA66(caseList[0].Id);
            Test.stopTest();
        }
    }
    @isTest
    static void testCreaUlterioriDettagli() {
        List<Case> caseList = [SELECT Id, CaseNumber FROM Case WHERE AQP_Processo__c = 'Nuovo Contratto' LIMIT 1];
        if (!caseList.isEmpty()) {
            Test.startTest();
            AQP_ApexCondizioni.RitornoCond risultato = AQP_ApexCondizioni.CreaUlterioriDettagliDaNuovoAllaccio(caseList[0].Id);
            Test.stopTest();
        }
    }
    @isTest
    static void testCreaUlterioriDettagliEsito15() {
        List<Case> caseList = [SELECT Id, CaseNumber, ParentId FROM Case WHERE AQP_Processo__c = 'Nuovo Contratto' LIMIT 1];
        if (!caseList.isEmpty()) {
            caseList[0].AQP_Ticket_Esito_15__c = true;
            caseList[0].AQP_Case_Nuovo_Allaccio__c = caseList[0].ParentId;
            caseList[0].AQP_SkipTrigger__c = true;
            update caseList[0];
            List<AQP_Ulteriori_Dettagli__c> lstUdRecords = [SELECT id FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c = :caseList[0].Id LIMIT 1];
            delete lstUdRecords[0];
            Test.startTest();
            AQP_ApexCondizioni.RitornoCond risultato = AQP_ApexCondizioni.CreaUlterioriDettagliDaNuovoAllaccio(caseList[0].Id);
            Test.stopTest();
        }
    }
    @isTest
    static void testCreaUlterioriDettagliNonPresente() {
        List<Case> caseList = [SELECT Id, CaseNumber FROM Case WHERE AQP_Processo__c = 'Nuovo Contratto' LIMIT 1];
        if (!caseList.isEmpty()) {
            Test.startTest();
            List<AQP_Ulteriori_Dettagli__c> lstUdRecords = [SELECT id FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c = :caseList[0].Id LIMIT 1];
            delete lstUdRecords[0];
            AQP_ApexCondizioni.RitornoCond risultato2 = AQP_ApexCondizioni.CreaUlterioriDettagliDaNuovoAllaccio(caseList[0].Id);
            AQP_ApexCondizioni.RitornoCond risultato = AQP_ApexCondizioni.CreaUlterioriDettagliVuoto(caseList[0].Id);
            Test.stopTest();
        }
    }
    @isTest
    static void testCreaUlterioriDettagliPresente() {
        List<Case> caseList = [SELECT Id, CaseNumber FROM Case WHERE AQP_Processo__c = 'Nuovo Contratto' LIMIT 1];
        if (!caseList.isEmpty()) {
            Test.startTest();
            List<AQP_Ulteriori_Dettagli__c> lstUdRecords = [SELECT id FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c = :caseList[0].Id LIMIT 1];
            AQP_ApexCondizioni.RitornoCond risultato = AQP_ApexCondizioni.CreaUlterioriDettagliVuoto(caseList[0].Id);
            Test.stopTest();
        }
    }
    @isTest
    static void testCheckEsitoChiusuraAnticpataMAV() {
        List<Case> caseList = [SELECT Id, CaseNumber, AQP_Abitato__r.AQP_Conto_Terzi_Idrico__c FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        if (!caseList.isEmpty()) {
            caseList[0].AQP_MAV_Scaduto__c = true;
            caseList[0].AQP_SkipTrigger__c = true;
            update caseList[0];
            Test.startTest();
            AQP_ApexCondizioni.RitornoCond risultato = AQP_ApexCondizioni.checkEsitoChiusuraAnticpata(caseList[0].Id);
            Test.stopTest();
        }
    }
    @isTest
    static void testCheckEsitoChiusuraAnticpataPrev() {
        List<Case> caseList = [SELECT Id, CaseNumber, AQP_Abitato__r.AQP_Conto_Terzi_Idrico__c FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        if (!caseList.isEmpty()) {
            caseList[0].AQP_Preventivo_Scaduto__c = true;
            caseList[0].AQP_SkipTrigger__c = true;
            update caseList[0];
            Test.startTest();
            AQP_ApexCondizioni.RitornoCond risultato = AQP_ApexCondizioni.checkEsitoChiusuraAnticpata(caseList[0].Id);
            Test.stopTest();
        }
    }
    @isTest
    static void testCheckEsitoChiusuraAnticpataKO() {
        List<Case> caseList = [SELECT Id, CaseNumber, AQP_Abitato__r.AQP_Conto_Terzi_Idrico__c FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        if (!caseList.isEmpty()) {
            Test.startTest();
            AQP_ApexCondizioni.RitornoCond risultato = AQP_ApexCondizioni.checkEsitoChiusuraAnticpata(caseList[0].Id);
            Test.stopTest();
        }
    }
    @isTest
    static void testCheckCaseCongiunto() {
        List<Case> caseList = [SELECT Id, CaseNumber FROM Case WHERE AQP_Processo__c = 'Nuovo Contratto' LIMIT 1];
        if (!caseList.isEmpty()) {
            Test.startTest();
            AQP_ApexCondizioni.RitornoCond risultato2 = AQP_ApexCondizioni.checkCaseCongiunto(caseList[0].Id);
            Test.stopTest();
        }
    }
    @isTest
    static void testCheckCaseCongiuntoKO() {
        List<Case> caseList = [SELECT Id, CaseNumber FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        if (!caseList.isEmpty()) {
            Test.startTest();
            AQP_ApexCondizioni.RitornoCond risultato2 = AQP_ApexCondizioni.checkCaseCongiunto(caseList[0].Id);
            Test.stopTest();
        }
    }

    @isTest
    static void testGetUbicazioniImpiantoDaEsitoAppuntamento() {
        List<Case> caseList = [SELECT Id, CaseNumber FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        if (!caseList.isEmpty()) {
            Test.startTest();
            AQP_EsitoGeoCallWrapper wrp = new AQP_EsitoGeoCallWrapper();
            wrp.CaseNumber = caseList[0].CaseNumber;
            wrp.IdAppuntamentoAgenda = '12412';
            AQP_EsitoGeoCallWrapper.Appuntamento app = new AQP_EsitoGeoCallWrapper.Appuntamento();
            app.VIA4_EDIFICIO = 'presso Piazzetta';
            app.VIA4_ACQUA = 'presso Piazzetta';
            app.VIA_EDIFICIO = '0710050576700000000001    0000099999    0';
            app.VIA_ACQUA = '0710050576700000000001    0000099999    0';
            app.TRASFORMAZIONE = 'N';
            app.TOTALE_PREVENTIVO = '1315.57';
            app.TITOLO_DI_POSSESSO = '1';
            app.TIPOLOGIA_CONTRATTO = 'A';
            app.TIPO_USO = '011_DOMESTICO_NR';
            app.TIPO_SERVIZIO = 'P';
            app.TIPO_IMPIANTO = 'IIMP';
            app.TIPO_EDIFICIO = 'A3';
            app.TIPO_CONCESSIONE_EDILIZIA = '3';
            app.TIPO_ALLACCIO_DA_REALIZZARE = 'I';
            app.TIPO_ALLACCIAMENTO_FOGNA = '1';
            app.TEL_RICHIEDENTE = '3336565987';
            app.TEL_INT = '3334455623';
            app.TASSONOMIA = 'A';
            app.SUB = '7';
            app.STATO_APPUNTAMENTO = 'ATTIVITA CONCLUSA';
            app.STAMPA_CONSEGNACONTRATTO = 'N';
            app.SOTTOCIVICO_EDIFICIO = 'A';
            app.SOTTOCIVICO_ACQUA = 'A';
            app.SOCIETA_TERZE = 'S';
            app.SEZIONE_URBANA = 'U';
            app.SESSO = 'M';
            app.RITARDO_CAUSA_CLIENTE = '0';
            app.QUALITA = 'S';
            app.PROVINCIA_RECAPITO_BOLLETTA = 'BA';
            app.PROPRIETA_DEL_MURO = '1';
            app.PROIEZIONE_MT_IDRICO = '9.0';
            app.PRIVATO_ORGANIZZAZIONE = '1';
            app.PRIMA_DATA_PROPOSTA = '20240225';
            app.PIANO_TUTELA_DELLE_ACQUE = 'N';
            app.PERTINENZA_REALIZZ_IMPIANTI = '1';
            app.PAVIMENTAZIONE_STRADALE = '02';
            app.PARTICELLA = '1';
            app.ORA_SBLOCCO_PRESTAZIONE = '1304';
            app.ORA_RICEZIONE_RICHIESTA = '1249';
            app.ORA_INIZIO_PRESTAZIONE = '1304';
            app.ORA_ESITO = '1307';
            app.NON_FATTIBILITA_ALLACCIAMENTO = 'N';
            app.NON_DISALIMENTABILE = 'NO';
            app.NON_ACCATASTATO = 'N';
            app.NON_ACCATASTABILE = 'N';
            app.NOME_SQUADRA = 'AMBITO 22';
            app.NOME_RICHIEDENTE = 'LUIGI';
            app.NOME_OPERATORE_ESITO = 'STACU';
            app.NOME_OPERATORE_ASSEGNATARIO = 'STACU';
            app.NOME_INT = 'LUIGI';
            app.NOLO_CONTATORE = 'ND';
            app.NECESSITA_BON_SOSTITUZIONE = 'N';
            app.NAZIONE_INT = 'IT';
            app.N_MODULI_CONTRATTUALI = '1';
            app.MODIFICATI_DATI_IN_CAMPO = 'S';
            app.MODALITA_DI_PAGAMENTO = 'R';
            app.MAT = 'CO_P_Lecce';
            app.MANOMISSIONE_SEDE_STRADALE = 'Se allaccio sito in centro storico, necessita Nomina Archeologo; mediamente, ogni ripristino, presenta una larghezza di 5.00 metri ed una lunghezza variabile a seconda della larghezza della carreggiata interessata dai lavori. Pertanto, in fase di sopralluogo dovranno essere computati oneri aggiuntivi per la viabilità pari a 5.63 €/mq, oltre IVA. Le dimensioni dei ripristini dovranno essere: - Larghezza ripristino: 5.00 m (in asse allo scavo); - Lunghezza Ripristino: pari alla larghezza della strada.';
            app.LUOGO_NASCITA = 'ROMA';
            app.LONGITUDINEBOOKING = '18.05533';
            app.LONGITUDINE_INIZIO_PRESTAZIONE = '16.84328263';
            app.LONGITUDINE_ACQUA = '18.05533';
            app.LONGITUDINE = '16,8431682';
            app.LOCALITA_RECAPITO_BOLLETTA = 'MODUGNO';
            app.LIVELLO_DI_SERVIZIO = '7';
            app.LIVELLO_APPLICATO = '2';
            app.LATITUDINEBOOKING = '40.2772';
            app.LATITUDINE_INIZIO_PRESTAZIONE = '41.1333975';
            app.LATITUDINE_ACQUA = '40.2772';
            app.LATITUDINE = '41,13339438';
            app.INDIRIZZO_RECAPITO_BOLLETTA = 'VIA ROMA';
            app.INDIRIZZO_INT = 'VIA ROMA';
            app.IMPMULTIPLO_ESISTENTE = 'false';
            app.IMPMULTIPLO_DA_REALIZZARE = 'false';
            app.ID_TICKET_ACS = 'OC0000023058343';
            app.ID_APPUNTAMENTO = '797653';
            app.FUORI_DA_CONVENZIONE_ATO = '0';
            app.FONTI_IDRICHE_ALTERNATIVE = '5';
            app.FOGLIO = '9';
            app.FLAG_PERSONALIZZATO = 'false';
            app.FASCIA_DA = '0800';
            app.FASCIA_A = '1700';
            app.ESITO_SOPRALLUOGO = '1';
            app.ESITO_SAP = 'S';
            app.ESITO_GEOCALL = 'S';
            app.EMAIL = 'l.severino@almaviva.it';
            app.EFFETTUA_SOPRALLUOGO = 'S';
            app.DOCUMENTI_SAP = 'Certificato di conformità imp.';
            app.DOCUMENTI_ACS = 'Fotocopia Codice Fiscale / PI * NV * R\nDich. Sostit atto di notorietà * NV * R\nCop. doc. riconosc. con validi * NV * R\ncertificaz. Idoneita fossa biologica  * NV * R\nConcessione edilizia  * NV * R\nDati Identificativi Catastali dell\'Immobile  * NV * R\nCertificato di conformità imp. * V * R\nTitolo di proprieta\' o contratto di locazione  * NV * R\nplico pdf automatico * NV * R\nCop. doc. riconosc. con validi pag.2 * NV * R\nModulo Esecuzione Appuntamento * NV * R\nFoto Targhetta * NV * R\nRichiesta sottoscrizione Contratto * NV * R';
            app.DOC_VINCOLANTE_X_ALLACCIO = 'N';
            app.DOC_NON_VINCOLANTE_X_ALLACCIO = 'N';
            app.DETTAGLIO_TICKET_ACS = 'TEST TD 22.02';
            app.DENOM_RECAPITO_BOLLETTA = 'LUIGI BIANCHI';
            app.DATASTAMP = '20240222';
            app.DATA_TITOLO_POSSESSO = '20240221';
            app.DATA_TICKET_ACS = '20240222';
            app.DATA_SBLOCCO_PRESTAZIONE = '20240222';
            app.DATA_RICEZIONE_RICHIESTA = '20240222';
            app.DATA_INSERIMENTO_APP = '20240222';
            app.DATA_INIZIO_PRESTAZIONE = '20240222';
            app.DATA_ESITO_SOPRALLUOGO = '20240222';
            app.DATA_ESECUZIONE_APPUNTAMENTO = '20240222';
            app.DATA_DI_NASCITA_PERSONA_FISICA = '19800518';
            app.DATA_CONSEGNA = '20240222';
            app.DATA_APPUNTAMENTO = '20240225';
            app.DA_UBICARE_ACQUA = '1';
            app.CONTATORE_AGGIUNTIVO = 'N';
            app.CONSENSO_ANTICIPO_PRESTAZIONE = '1';
            app.CON_SOPRALLUOGO = 'S';
            app.CON_PRESENZA_CLIENTE = 'N';
            app.COMUNICAZIONE = 'S';
            app.COMUNE_RECAPITO_BOLLETTA = 'MODUGNO';
            app.COMUNE_INT = 'MODUGNO';
            app.COMUNE_CATASTALE = 'COPERTINO';
            app.COMUNE_AMMINISTRATIVO = 'COPERTINO';
            app.COLLOCAZIONE_CONTATORE = 'B';
            app.COGNOME_RICHIEDENTE = 'BIANCHI';
            app.COGNOME_OPERATORE_ESITO = 'PREVENTIVI';
            app.COGNOME_OPERATORE_ASSEGNATARIO = 'PREVENTIVI';
            app.COGNOME_INT = 'BIANCHI';
            app.CODICE_MAGAZZINO = '0008';
            app.CODICE_DIVISIONE = '1022';
            app.CODICE_COMUNE_CATASTALE = 'C978';
            app.CODICE_CA = '200001087950';
            app.CODICE_BP = '1002741106';
            app.COD_FISCALE_RICH = 'BNCLGU80E18H501C';
            app.COD_FISCALE = 'BNCLGU80E18H501C';
            app.CLIENTE_STAGIONALE = 'N';
            app.CLIENTE_PRESENTE = 'S';
            app.CLIENTE_ACCETTA_PREVENTIVO = 'N';
            app.CIVICO_RECAPITO_BOLLETTA = '3';
            app.CIVICO_INT = '3';
            app.CIVICO_EDIFICIO = '1';
            app.CIVICO_ACQUA = '1';
            app.CAUSALE_ESITO_SOPRALLUOGO = '1';
            app.CAP_RECAPITO_BOLLETTA = '70026';
            app.CAP_INT = '70026';
            app.AUTORIZZAZIONE_SCARICO = 'N';
            app.ANALISI_DI_LABORATORIO = 'N';
            app.ADEGUAMENTO_CALIBRO = 'N';
            app.ACQUISISCE_FIRMA = 'S';
            app.TIPO_LAVORO_IDRICO = 'COMPLESSO';
            app.TIPO_LAVORO_FOGNA = 'COMPLESSO';
            app.TICKET_IMPIANTO_PADRE = '0C000338852';
            app.CONTATORE_PADRE = '3333';
            wrp.CausaleEsitoAppuntamento = '1';
            AQP_EsitoGeoCallWrapper.Changes changes = new AQP_EsitoGeoCallWrapper.Changes();
            changes.CAMPOMODIFICATO = 'CAMPOMODIFICATO;LIVELLO_APPLICATO';
            wrp.Changes = changes;
            wrp.PredisposizioniAggiuntiveNicchiaMultiplo = '';
            wrp.ImpiantoFiglio = '';
            List<AQP_WFSap_AttivitaPreventivazione.Ubicazione_fogna> ubiList = new List<AQP_WFSap_AttivitaPreventivazione.Ubicazione_fogna>();
            AQP_WFSap_AttivitaPreventivazione.Ubicazione_fogna ubi1 = new AQP_WFSap_AttivitaPreventivazione.Ubicazione_fogna();
            ubi1.VIA_FOGNA = '0710050576700000000001    0000099999    0';
            ubi1.PROIEZIONE_MT_FOGNA = '6.0';
            ubi1.LONGITUDINE = '0710050576700000000001    0000099999    0';
            ubi1.LONGITUDINE = '18.049675';
            ubi1.LATITUDINE = '40.274118';
            ubi1.ID_UBICAZIONE = '9938';
            ubi1.FOGNA_CONSORTILE = 'N';
            ubi1.DA_UBICARE_FOGNA = 'S';
            ubi1.fogna_consortile = 'S';
            ubi1.CIVICO_FOGNA = '1';
            ubiList.add(ubi1);
            wrp.UbicazioniFogna = ubiList;
            wrp.IdDocumentiConsegnati = 'DocConsegnati:03;04;05;18;30;24_DocDaConsegnare:10';
            wrp.PredisposizioniAggiuntiveTesto = '';
            wrp.EsitoSAP = 'S';
            wrp.AttiAutorizzativi = '';
            wrp.EffettuaSopralluogo = 'S';
            wrp.Esito = 'S';
            wrp.DataEsecuzioneAppuntamento = '2024-02-22T12:07:58.000Z';
            wrp.FirmaPreventivo = 'S';
            wrp.LongitudineBooking = '18.05533';
            wrp.EsitoAppuntamento = 'S';
            wrp.FirmaContratto = 'S';
            wrp.ContrattoObbligatorio = 'S';
            wrp.ClientePresente = 'S';
            wrp.IdTicketOriginario = '0000C3232';
            wrp.LatitudineBooking = '40.2772';
            wrp.Appuntamento = app;
            String jsonRequest = JSON.serialize(wrp);
            List<AQP_Ubicazione_Impianto__c> ubiListRet = AQP_ApexCondizioni.getUbicazioniImpiantoDaEsitoAppuntamento(jsonRequest);
            Test.stopTest();
        }
    }
    @isTest
    static void testEsitoLivelloPressionePositivo() {
        List<Case> caseList = [SELECT Id, CaseNumber, AQP_EsitoLivelloPressione__c FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        if (!caseList.isEmpty()) {
            caseList[0].AQP_EsitoLivelloPressione__c = true;
            caseList[0].AQP_SkipTrigger__c = true;
            update caseList[0];
            Test.startTest();
            AQP_ApexCondizioni.RitornoCond risultato2 = AQP_ApexCondizioni.esitoLivelloPressionePositivo(caseList[0].Id);
            Test.stopTest();
        }
    }
    @isTest
    static void testEsitoLivelloPressioneNegativo() {
        List<Case> caseList = [SELECT Id, CaseNumber, AQP_EsitoLivelloPressione__c FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        if (!caseList.isEmpty()) {
            Test.startTest();
            AQP_ApexCondizioni.RitornoCond risultato2 = AQP_ApexCondizioni.esitoLivelloPressioneNegativo(caseList[0].Id);
            Test.stopTest();
        }
    }
    @isTest
    static void testipoVerbaleContatoreAnomalieInLoco() {
        List<Case> caseList = [SELECT Id, CaseNumber, AQP_EsitoLivelloPressione__c FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        if (!caseList.isEmpty()) {
            caseList[0].AQP_Tipo_Verbale_Contatore__c = 'LettereAnomalieInLoco';
            Test.startTest();
            AQP_ApexCondizioni.RitornoCond risultato = AQP_ApexCondizioni.VerbaleLettereAnomalieInLoco(caseList[0].Id);
            Test.stopTest();
        }
    }
    @isTest
    static void testipoVerbaleContatoreAnomalieBancoProva() {
        List<Case> caseList = [SELECT Id, CaseNumber, AQP_EsitoLivelloPressione__c FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        if (!caseList.isEmpty()) {
            caseList[0].AQP_Tipo_Verbale_Contatore__c = 'LettereAnomalieBancoProva';
            Test.startTest();
            AQP_ApexCondizioni.RitornoCond risultato = AQP_ApexCondizioni.VerbaleLettereAnomalieBancoProva(caseList[0].Id);
            Test.stopTest();
        }
    }
    @isTest
    static void testipoVerbaleContatoreLettereReg() {
        List<Case> caseList = [SELECT Id, CaseNumber, AQP_EsitoLivelloPressione__c FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        if (!caseList.isEmpty()) {
            caseList[0].AQP_Tipo_Verbale_Contatore__c = 'LettereRegolareF';
            Test.startTest();
            AQP_ApexCondizioni.RitornoCond risultato = AQP_ApexCondizioni.VerbaleLettereRegolareF(caseList[0].Id);
            Test.stopTest();
        }
    }
    @isTest
    static void testipoVerbaleContatoreLettereNonReg() {
        List<Case> caseList = [SELECT Id, CaseNumber, AQP_EsitoLivelloPressione__c FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        if (!caseList.isEmpty()) {
            caseList[0].AQP_Tipo_Verbale_Contatore__c = 'LettereNonRegolareF';
            Test.startTest();
            AQP_ApexCondizioni.RitornoCond risultato = AQP_ApexCondizioni.VerbaleLettereNonRegolareF(caseList[0].Id);
            Test.stopTest();
        }
    }
    @isTest
    static void testCheckNuovoAllaccioFiglio() {
        List<Case> caseList = [SELECT Id, CaseNumber, AQP_Abitato__r.AQP_Conto_Terzi_Idrico__c FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        if (!caseList.isEmpty()) {
            List<AQP_Ulteriori_Dettagli__c> lstUdRecords = [SELECT id, AQP_Desc_Tipo_Impianto__c FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c = :caseList[0].Id LIMIT 1];
            lstUdRecords[0].AQP_Desc_Tipo_Impianto__c = 'IDMA';
            update lstUdRecords[0];
            Test.startTest();
            AQP_ApexCondizioni.RitornoCond risultato = AQP_ApexCondizioni.checkNuovoAllaccioFiglio(caseList[0].Id);
            Test.stopTest();
        }
    }
    @isTest
    static void testCheckNuovoAllaccioFiglioNO() {
        List<Case> caseList = [SELECT Id, CaseNumber, AQP_Abitato__r.AQP_Conto_Terzi_Idrico__c FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        if (!caseList.isEmpty()) {
            List<AQP_Ulteriori_Dettagli__c> lstUdRecords = [SELECT id, AQP_Desc_Tipo_Impianto__c FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c = :caseList[0].Id LIMIT 1];
            lstUdRecords[0].AQP_Desc_Tipo_Impianto__c = 'IISE';
            update lstUdRecords[0];
            Test.startTest();
            AQP_ApexCondizioni.RitornoCond risultato = AQP_ApexCondizioni.checkNuovoAllaccioFiglio(caseList[0].Id);
            Test.stopTest();
        }
    }
    @isTest
    static void testControlloInfoEsitoWF() {
        List<Case> caseList = [SELECT Id, CaseNumber FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        if (!caseList.isEmpty()) {
            Test.startTest();
            AQP_ApexCondizioni.RitornoCond risultato = AQP_ApexCondizioni.controlloInfoEsitoWF(caseList[0].Id);
            Test.stopTest();
        }
    }
    @isTest
    static void testCheckAppuntamentoConcordato() {
        List<Case> caseList = [SELECT Id, CaseNumber FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        if (!caseList.isEmpty()) {
            Test.startTest();
            AQP_ApexCondizioni.RitornoCond risultato = AQP_ApexCondizioni.checkAppuntamentoConcordato(caseList[0].Id);
            Test.stopTest();
        }
    }
    @isTest
    static void testEseguitaVerificaAlBanco() {
        List<Case> caseList = [SELECT Id, CaseNumber FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        if (!caseList.isEmpty()) {
            Test.startTest();
            AQP_ApexCondizioni.RitornoCond risultato = AQP_ApexCondizioni.checkEseguitaVerificaAlBanco(caseList[0].Id);
            AQP_ApexCondizioni.RitornoCond risultato2 = AQP_ApexCondizioni.checkEsitoInterventoInLoco(caseList[0].Id);
            Test.stopTest();
        }
    }
    @isTest
    static void testCheckInvioEmailAttesaDocumentazione() {
        List<Case> caseList = [SELECT Id, CaseNumber FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        if (!caseList.isEmpty()) {
            Test.startTest();
            AQP_ApexCondizioni.RitornoCond risultato = AQP_ApexCondizioni.checkInvioEmailAttesaDocumentazione(caseList[0].Id);
            AQP_ApexCondizioni.checkInvioEmailAttesaDocumentazione(null);
            AQP_Appuntamento__c app = [SELECT id FROM AQP_Appuntamento__c WHERE AQP_Case__c = :caseList[0].Id];
            app.AQP_FirmaPreventivo__c = 'NO';
            update app;
            AQP_ApexCondizioni.checkInvioEmailAttesaDocumentazione(caseList[0].Id);
            app.AQP_DocVincolante__c = null;
            update app;
            AQP_ApexCondizioni.checkInvioEmailAttesaDocumentazione(caseList[0].Id);
            Test.stopTest();
        }
    }
    @isTest
    static void testGenerazioneVerbaleUltimazioneLavori() {
        List<Case> caseList = [SELECT Id, CaseNumber FROM Case WHERE AQP_Processo__c = 'Nuovo Contratto' LIMIT 1];
        if (!caseList.isEmpty()) {
            Test.startTest();
            AQP_ApexCondizioni.RitornoCond risultato = AQP_ApexCondizioni.checkGenerazioneVerbaleUltimazioneLavori(caseList[0].Id);
            Test.stopTest();
        }
    }
    @isTest
    static void testGeneraMilestone() {
        List<Case> caseList = [SELECT Id, CaseNumber FROM Case WHERE AQP_Processo__c = 'AutorizzazioneScaricoI07' LIMIT 1];
        if (!caseList.isEmpty()) {
            Test.startTest();
            AQP_ApexCondizioni.generaMilestone(caseList[0], 'IA07', 'AutorizzazioneScaricoI07', '1', '1');
            Test.stopTest();
        }
    }
    @isTest
    static void testCheckDom() {
        // Preparazione dei dati di test
        List<Case> casoList = [SELECT Id FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' LIMIT 1];
        List<AQP_Ulteriori_Dettagli__c> lstUdRecord = [SELECT id FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c = :casoList[0].Id LIMIT 1];
        lstUdRecord[0].AQP_Domiciliazione_bancaria__c = 'test';
        update lstUdRecord[0];
        // Chiamata al metodo da testare
        Test.startTest();
        AQP_ApexCondizioni.RitornoCond risultato = AQP_ApexCondizioni.checkDomiciliazione(casoList[0].Id);
        Test.stopTest();
    }
    @isTest
    static void testCheckComunicazioneRastrellieraMigrata() {
        List<Case> caseList = [SELECT Id, CaseNumber FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' AND AQP_Nuovo_Allaccio_Figlio__c = TRUE LIMIT 1];
        if (!caseList.isEmpty()) {
            Test.startTest();
            AQP_ApexCondizioni.RitornoCond risultato = AQP_ApexCondizioni.checkComunicazioneRastrellieraMigrata(caseList[0].Id);
            Test.stopTest();
        }
    }

    @isTest
    static void testCheckComunicazioneRastrellieraMigrataFiglioFalse() {
        List<Case> caseList = [SELECT Id, CaseNumber FROM Case WHERE AQP_Processo__c = 'NuovoAllaccio' AND AQP_Nuovo_Allaccio_Figlio__c = FALSE LIMIT 1];
        if (!caseList.isEmpty()) {
            Test.startTest();
            AQP_ApexCondizioni.RitornoCond risultato = AQP_ApexCondizioni.checkComunicazioneRastrellieraMigrata(caseList[0].Id);
            Test.stopTest();
        }
    }

    @isTest
    static void testAggiornaUbicazioneImpiantoFiglio() {
        List<Case> caseList = [SELECT Id, CaseNumber, ParentId FROM Case WHERE AQP_Processo__c = 'Nuovo Contratto' LIMIT 1];
        if (!caseList.isEmpty()) {
            Test.startTest();
            AQP_Reparti__c reparto = new AQP_Reparti__c(AQP_Comune__c = 'BARI');
            AQP_Reparti__c reparto2 = new AQP_Reparti__c(AQP_Comune__c = 'ROMA');
            insert reparto;
            insert reparto2;
            List<AQP_Ulteriori_Dettagli__c> lstUdRecords = [SELECT id FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c = :caseList[0].ParentId LIMIT 1];
            List<AQP_Ulteriori_Dettagli__c> lstUdRecordsFiglio = [SELECT id FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c = :caseList[0].Id LIMIT 1];
            AQP_Ubicazione_Impianto__c ub = new AQP_Ubicazione_Impianto__c();
            ub.AQP_Tipo_Impianto__c = 'Idrico';
            ub.AQP_Ulteriori_Dettagli__c = lstUdRecords[0].Id;
            ub.AQP_Reparto__c = reparto2.Id;
            insert ub;
            AQP_Ubicazione_Impianto__c ub2 = new AQP_Ubicazione_Impianto__c();
            ub2.AQP_Tipo_Impianto__c = 'Idrico';
            ub2.AQP_Ulteriori_Dettagli__c = lstUdRecordsFiglio[0].Id;
            ub2.AQP_Reparto__c = reparto.Id;
            insert ub2;
            AQP_Ubicazione_Impianto__c ub3 = new AQP_Ubicazione_Impianto__c();
            ub3.AQP_Tipo_Impianto__c = 'Idrico';
            ub3.RecordTypeId = AQP_Constants.UBICAZIONE_FOGNA_RECORDTYPEID;
            ub3.AQP_Ulteriori_Dettagli__c = lstUdRecordsFiglio[0].Id;
            ub3.AQP_Reparto__c = reparto2.Id;
            insert ub3;
            AQP_ApexCondizioni.RitornoCond risultato = AQP_ApexCondizioni.aggiornaUbicazioneImpiantoFiglio(caseList[0].Id);
            Test.stopTest();
        }
    }
}