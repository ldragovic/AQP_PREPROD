/**************
 *
 *
 *    *Authors: Raffaele Mauriello
 *    *Description: Data Factory per generare la struttura dati piu comune per le classi di test.
 *    *Data: 05/02/2024
 *    *TestClass
 *
 *
 *************/
@isTest
public with sharing class AQP_TestSetupClass {
    public static AQP_Tassonomia__c createTassonomiaRichiestaInfo() {
        AQP_Tassonomia__c tax = new AQP_Tassonomia__c();
        tax.AQP_Codice__c = '12';
        tax.AQP_Attivo__c = true;
        tax.Processo_picklist__c = 'RichiestaInformazioneMulticanale';
        tax.AQP_Steps__c = '1';
        tax.AQP_Territorialita__c = 'Ambito';
        tax.AQP_Record_Type_DeveloperName__c = 'AQP_Richiesta_Informazioni';
        tax.AQP_Macrocategoria__c = 'Informazione';
        tax.AQP_Sottocategoria__c = 'Autolettura';
        tax.AQP_Categoria__c = 'Autolettura';
        tax.Processo__c = 'RichiestaInformazioneMulticanale';
        tax.AQP_Invia_PEC_SMS_Chiusura__c = true;
        tax.AQP_Web__c = true;
        tax.AQP_APP__c = true;

        insert tax;
        return tax;
    }

    public static AQP_Tassonomia__c createTassonomiaVariazDatiRecapito() {
        AQP_Tassonomia__c tax = new AQP_Tassonomia__c();
        tax.AQP_Codice__c = '000000000000159';
        tax.AQP_Attivo__c = true;
        tax.Processo_picklist__c = 'Variazione Anagrafica e Recapiti';
        tax.AQP_Steps__c = '2';
        tax.AQP_Territorialita__c = '';
        tax.AQP_Record_Type_DeveloperName__c = 'Componenti_Nucleo_Familiare_Numero';
        tax.AQP_Macrocategoria__c = 'VARIAZIONE';
        tax.AQP_Sottocategoria__c = 'RECAPITO';
        tax.AQP_Categoria__c = 'RECAPITO';
        tax.Processo__c = 'Variazione Anagrafica e Recapiti';
        tax.AQP_Invia_PEC_SMS_Chiusura__c = true;
        tax.AQP_Web__c = true;
        tax.AQP_APP__c = true;

        insert tax;
        return tax;
    }
    public static AQP_Tassonomia__c createTassonomiaVariazDatiFiscali() {
        AQP_Tassonomia__c tax = new AQP_Tassonomia__c();
        tax.AQP_Codice__c = '000000000000160';
        tax.AQP_Attivo__c = true;
        tax.Processo_picklist__c = 'Variazione Anagrafica e Recapiti';
        tax.AQP_Steps__c = '2';
        tax.AQP_Territorialita__c = '';
        tax.AQP_Record_Type_DeveloperName__c = 'Componenti_Nucleo_Familiare_Numero';
        tax.AQP_Macrocategoria__c = 'VARIAZIONE';
        tax.AQP_Sottocategoria__c = 'C.F./P.IVA';
        tax.AQP_Categoria__c = 'DATI FISCALI';
        tax.Processo__c = 'Variazione Anagrafica e Recapiti';
        tax.AQP_Invia_PEC_SMS_Chiusura__c = true;
        tax.AQP_Web__c = true;
        tax.AQP_APP__c = true;

        insert tax;
        return tax;
    }

    public static AQP_Tassonomia__c createTassonomiaDomiciliazione() {
        AQP_Tassonomia__c tax = new AQP_Tassonomia__c();
        tax.AQP_Codice__c = '000000000000421';
        tax.AQP_Attivo__c = true;
        tax.Processo_picklist__c = 'DomiciliazioneRevoca';
        tax.AQP_Steps__c = '3';
        tax.AQP_Territorialita__c = 'Ambito';
        tax.AQP_Record_Type_DeveloperName__c = 'AQP_Domiciliazione';
        tax.AQP_Record_Type_Ulteriori_Dettagli__c = 'AQP_Ulteriori_Dettagli_Rec_Type';
        tax.AQP_Macrocategoria__c = 'Domiciliazione';
        tax.AQP_Sottocategoria__c = 'Revoca';
        tax.AQP_Categoria__c = 'Servizi';
        tax.Processo__c = 'DomiciliazioneRevoca';
        tax.AQP_Invia_PEC_SMS_Chiusura__c = true;

        insert tax;
        return tax;
    }

    public static AQP_Tassonomia__c createTassonomiaNuovoAllaccio() {
        AQP_Tassonomia__c tass = new AQP_Tassonomia__c();
        tass.AQP_Codice__c = '100000030';
        tass.AQP_Attivo__c = true;
        tass.Processo_picklist__c = 'NuovoAllaccio';
        tass.AQP_Steps__c = '6';
        tass.AQP_Record_Type_DeveloperName__c = 'AQP_Nuovo_Allaccio';
        tass.AQP_Record_Type_Ulteriori_Dettagli__c = 'Ulteriori_Dettagli_Nuovo_Allaccio';
        tass.AQP_Macrocategoria__c = 'Contrattualistica';
        tass.AQP_Categoria__c = 'Nuova Somministrazione';
        tass.AQP_Sottocategoria__c = 'Nuovo Allaccio';
        tass.Name = 'Contrattualistica - Nuova Somministrazione - Nuovo Allaccio';
        tass.Processo__c = 'NuovoAllaccio';
        tass.AQP_Invia_PEC_SMS_Chiusura__c = true;
        tass.AQP_Tipo_Servizio__c = 'P';
        tass.AQP_Tipo_Allaccio__c = '';
        tass.AQP_Tipo_Lavoro__c = 'A';
        tass.AQP_Web__c = true;
        tass.AQP_APP__c = true;

        insert tass;
        return tass;
    }

    public static AQP_Tassonomia__c createTassonomiaInnovazione() {
        AQP_Tassonomia__c tass = new AQP_Tassonomia__c();
        tass.AQP_Codice__c = '2341115112';
        tass.AQP_Attivo__c = true;
        tass.Processo_picklist__c = 'InnovazionePreventivo';
        tass.AQP_Steps__c = '8';
        tass.AQP_Record_Type_DeveloperName__c = 'AQP_Innovazione_Con_Preventivo';
        tass.AQP_Record_Type_Ulteriori_Dettagli__c = 'AQP_Ulteriori_Dettagli_Innovazione_Preventivo';
        tass.AQP_Macrocategoria__c = 'Contrattualistica';
        tass.AQP_Categoria__c = 'Innovazione';
        tass.AQP_Sottocategoria__c = 'Con preventivo';
        tass.Processo__c = 'InnovazionePreventivo';
        tass.AQP_Invia_PEC_SMS_Chiusura__c = true;
        tass.AQP_Tipo_Servizio__c = 'P';
        tass.AQP_Tipo_Allaccio__c = '';
        tass.AQP_Tipo_Lavoro__c = 'I';
        vlocity_cmt__DocumentTemplate__c dt = new vlocity_cmt__DocumentTemplate__c();
        dt.Name = 'Lettera CA';
        dt.vlocity_cmt__Type__c = 'Type Example';
        dt.vlocity_cmt__IsActive__c = true;
        insert dt;
        tass.AQP_Template_Chiusura__c = dt.Id;

        insert tass;
        return tass;
    }

    public static AQP_Tassonomia__c createTassonomiaSingolarizzazione() {
        AQP_Tassonomia__c tass = new AQP_Tassonomia__c();
        tass.AQP_Codice__c = '23415112';
        tass.AQP_Attivo__c = true;
        tass.Processo_picklist__c = 'Singolarizzazione';
        tass.AQP_Steps__c = '3';
        tass.AQP_Record_Type_DeveloperName__c = 'AQP_Singolarizzazione';
        tass.AQP_Record_Type_Ulteriori_Dettagli__c = 'AQP_Ulteriori_Dettagli_Singolarizzazione';
        tass.AQP_Macrocategoria__c = 'Contrattualistica';
        tass.AQP_Categoria__c = 'Singolarizzazione';
        tass.AQP_Sottocategoria__c = 'Sopralluogo Preliminare';
        tass.Processo__c = 'Singolarizzazione';
        tass.AQP_Invia_PEC_SMS_Chiusura__c = true;
        tass.AQP_Tipo_Servizio__c = 'P';
        tass.AQP_Tipo_Allaccio__c = 'p';
        tass.AQP_Tipo_Lavoro__c = 'C';
        insert tass;
        return tass;
    }
    public static AQP_Tassonomia__c createTassonomiaNuovoContratto() {
        AQP_Tassonomia__c tass = new AQP_Tassonomia__c();
        tass.AQP_Codice__c = '100000999';
        tass.AQP_Attivo__c = true;
        tass.Processo_picklist__c = 'Nuovo Contratto';
        tass.AQP_Steps__c = '3';
        tass.AQP_Record_Type_DeveloperName__c = 'AQP_Nuovo_Contratto';
        tass.AQP_Record_Type_Ulteriori_Dettagli__c = 'Ulteriori_Dettagli_Nuovo_Contratto';
        tass.AQP_Macrocategoria__c = 'Contrattualistica';
        tass.AQP_Categoria__c = 'Nuova Somministrazione';
        tass.AQP_Sottocategoria__c = 'Nuovo Contratto';
        tass.Processo__c = 'Nuovo Contratto';
        tass.AQP_Invia_PEC_SMS_Chiusura__c = true;
        tass.AQP_Tipo_Servizio__c = 'I';
        tass.AQP_Tipo_Lavoro__c = 'K';
        tass.AQP_Web__c = true;
        tass.AQP_APP__c = true;
        insert tass;
        return tass;
    }

    public static AQP_Tassonomia__c createTassonomiaNuovoAllaccioMigrato() {
        AQP_Tassonomia__c tass = new AQP_Tassonomia__c();
        tass.AQP_Codice__c = '100001000';
        tass.AQP_Attivo__c = true;
        tass.Processo_picklist__c = 'NuovoAllaccioMigrato';
        tass.AQP_Steps__c = '6';
        tass.AQP_Record_Type_DeveloperName__c = 'AQP_Nuovo_Allaccio_Migrato';
        tass.AQP_Record_Type_Ulteriori_Dettagli__c = 'Ulteriori_Dettagli_Nuovo_Allaccio';
        tass.AQP_Macrocategoria__c = 'Contrattualistica';
        tass.AQP_Categoria__c = 'Nuova Somministrazione';
        tass.AQP_Sottocategoria__c = 'Nuovo Allaccio Migrato';
        tass.Processo__c = 'NuovoAllaccioMigrato';
        tass.AQP_Invia_PEC_SMS_Chiusura__c = true;
        insert tass;
        return tass;
    }

    public static Case creaCaseConTassonomia(AQP_Tassonomia__c tax) {
        Case c = new Case();
        c.AQP_Tassonomia__c = tax.Id;
        insert c;
        return c;
    }

    public static Case buildCaseConTassonomia(AQP_Tassonomia__c tax) {
        Case c = new Case();
        c.AQP_Tassonomia__c = tax.Id;
        return c;
    }

    public static AQP_Ulteriori_Dettagli__c creaUlterioriDettagli(Case c) {
        AQP_Ulteriori_Dettagli__c ultDett = new AQP_Ulteriori_Dettagli__c();
        ultDett.AQP_Case__c = c.Id;
        ultDett.AQP_Stato__c = 'Chiuso';
        insert ultDett;
        return ultDett;
    }

    public static AQP_Ulteriori_Dettagli__c creaUbicazioneImpianto(AQP_Ulteriori_Dettagli__c ultDett) {
        AQP_Ubicazione_Impianto__c ubImp = new AQP_Ubicazione_Impianto__c();
        ubImp.AQP_Ulteriori_Dettagli__c = ultDett.Id;
        ubImp.AQP_Tipo_Impianto__c = 'Idrico';
        insert ubImp;
        return ultDett;
    }

    public static AQP_Ulteriori_Dettagli__c creaUbicazioneFognante(AQP_Ulteriori_Dettagli__c ultDett) {
        AQP_Ubicazione_Impianto__c ubImp = new AQP_Ubicazione_Impianto__c();
        ubImp.AQP_Ulteriori_Dettagli__c = ultDett.Id;
        ubImp.AQP_Tipo_Impianto__c = 'Fognante';
        insert ubImp;
        return ultDett;
    }

    public static AQP_Ulteriori_Dettagli__c creaUbicazioneFognanteWithStradario(AQP_Ulteriori_Dettagli__c ultDett, string idStradario) {
        AQP_Ubicazione_Impianto__c ubImp = new AQP_Ubicazione_Impianto__c();
        ubImp.AQP_Ulteriori_Dettagli__c = ultDett.Id;
        ubImp.AQP_Tipo_Impianto__c = 'Fognante';
        ubImp.AQP_Stradario__c = idStradario;
        insert ubImp;
        return ultDett;
    }

    public static AQP_Appuntamento__c creaAppuntamento(Id caseId) {
        AQP_Appuntamento__c app = new AQP_Appuntamento__c();
        app.AQP_Case__c = caseId;
        return app;
    }

    public static AQP_Appuntamento__c creaAppuntamento(Id caseId, string stato) {
        AQP_Appuntamento__c app = new AQP_Appuntamento__c();
        app.AQP_Data_A__c = System.today();
        app.AQP_Data_Da__c = System.today();
        app.AQP_Case__c = caseId;
        app.AQP_Stato__c = stato;
        return app;
    }

    public static AQP_Completamento_Dati__c creaCompletamentoDati(Id caseId) {
        AQP_Completamento_Dati__c compl = new AQP_Completamento_Dati__c();
        compl.AQP_Case__c = caseId;
        return compl;
    }

    public static Info_Non_Migrata__c creaInfoNonMigrata(String ticketId) {
        Info_Non_Migrata__c info = new Info_Non_Migrata__c();
        info.AQP_CaseNumber__c = ticketId;
        info.AQP_Pending_on__c = 'REALIZZAZIONE IMPIANTO PADRE';
        insert info;
        return info;
    }

    public static vlocity_cmt__ServicePoint__c creaServicePoint() {
        vlocity_cmt__ServicePoint__c s = new vlocity_cmt__ServicePoint__c();
        vlocity_cmt__Premises__c prem = new vlocity_cmt__Premises__c();
        prem.vlocity_cmt__UnitNumber__c = '12';
        prem.vlocity_cmt__City__c = 'CAIVANO';
        prem.AQP_Frazione__c = 'CAIVANO';
        prem.vlocity_cmt__StreetAddress__c = 'PARCO VERDE';
        insert prem;
        s.vlocity_cmt__PremisesId__c = prem.Id;
        s.vlocity_cmt__ServicePointNumber__c = '80023';
        s.AQP_Codice_Impianto__c = '80023';
        s.AQP_Stato__c = 'Libero';
        s.vlocity_cmt__InstallationType__c = 'IDMA';
        insert s;
        AQP_Stradario__c str = new AQP_Stradario__c();
        str.AQP_HOUSENUM_H__c = '999';
        str.AQP_HOUSENUM_L__c = '0';
        str.AQP_CITY_PART__c = 'CAIVANO';
        str.AQP_CITYP_PART__c = 'CAIVANO';
        str.AQP_STREET__c = 'PARCO VERDE';
        insert str;
        return s;
    }

    public static vlocity_cmt__ServicePoint__c creaServicePointWithInventoryItem() {
        vlocity_cmt__ServicePoint__c s = new vlocity_cmt__ServicePoint__c();
        vlocity_cmt__Premises__c prem = new vlocity_cmt__Premises__c();
        prem.vlocity_cmt__UnitNumber__c = '12';
        prem.vlocity_cmt__City__c = 'CAIVANO';
        prem.vlocity_cmt__StreetAddress__c = 'PARCO VERDE';
        insert prem;
        s.vlocity_cmt__PremisesId__c = prem.Id;
        s.vlocity_cmt__ServicePointNumber__c = '800223';
        insert s;
        AQP_Stradario__c str = new AQP_Stradario__c();
        str.AQP_HOUSENUM_H__c = '999';
        str.AQP_HOUSENUM_L__c = '0';
        str.AQP_CITY_PART__c = 'CAIVANO';
        str.AQP_CITYP_PART__c = 'CAIVANO';
        str.AQP_STREET__c = 'PARCO VERDE';
        insert str;
        vlocity_cmt__InventoryItem__c inv = new vlocity_cmt__InventoryItem__c();
        inv.vlocity_cmt__Status__c = AQP_Constants.CONTATORE_STATO_ATTIVO;
        inv.vlocity_cmt__ServicePointId__c = s.Id;
        inv.AQP_Matricola_Contatore_Cliente__c = '123';
        insert inv;
        return s;
    }
}