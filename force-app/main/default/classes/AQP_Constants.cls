/**
 * Created by F.Irrissuto on 08/06/2023.
 */

public with sharing class AQP_Constants {
    //CASE RecordType
    public static final String eventNotify_RecordTypeId = Schema.SObjectType.Event.getRecordTypeInfosByDeveloperName().get('AQP_Notifica').getRecordTypeId();
    public static final String manutenzioneContatore_RecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('AQP_Manutenzione_Contatore').getRecordTypeId();

    //[START MOD RM 16/10/2023]  @Author:r.mauriello@almaviva.it @Description:
    public static final String INNOVAZIONE_SENZA_PREVENTIVO_RECORDTYPEID = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('AQP_Innovazione_Senza_Preventivo').getRecordTypeId();
    public static final String INNOVAZIONE_CON_PREVENTIVO_RECORDTYPEID = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('AQP_Innovazione_Con_Preventivo').getRecordTypeId();
    public static final String INNOVAZIONE_CON_VOLTURA_RECORDTYPEID = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('AQP_Innovazione_Con_Voltura').getRecordTypeId();
    //[END MOD RM 16/10/2023] @Author:r.mauriello@almaviva.it @Description:
    public static final String VOLTURA_RECORDTYPEID = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Voltura').getRecordTypeId();
    public static final String RECESSO_RECORDTYPEID = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('AQP_Recesso').getRecordTypeId();
    public static final String VERIFICA_CONTATORE_RECORDTYPEID = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('AQP_Verifica_Contatore_Montato').getRecordTypeId();
    public static final String autorizzazioneAlloScarico_ConIndicatore_RecordTypeID = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('AQP_Autorizzazione_allo_scarico_con_Indicatore').getRecordTypeId();
    public static final String autorizzazioneAlloScarico_SenzaIndicatore_RecordTypeID = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('AQP_Autorizzazione_allo_scarico_senza_Indicatore').getRecordTypeId();
    public static final Id letturazione_RecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('AQP_Letturazione').getRecordTypeId();
    public static final Id fornituraOccasionale_RecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('AQP_Fornitura_Occasionale').getRecordTypeId();
    public static final Id richiestaInformazioniScrittaIA65_RecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('AQP_Richiesta_Informazioni_ScrittaIA65').getRecordTypeId();
    public static final Id richiestaInformazioniScrittaIA64_RecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('AQP_Richiesta_Informazioni_ScrittaIA64').getRecordTypeId();
    public static final Id CostruzioneTronchi_RecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('AQP_Costruzione_Tronchi').getRecordTypeId();
    /* START MOD 03/08/2023 Author:a.musto@almaviva.it TSK: Reclamo - Anomalie*/
    public static final Id reclamoAnomalie_RecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('AQP_Reclamo_Anomalie').getRecordTypeId();
    /* END MOD 03/08/2023 Author:a.musto@almaviva.it TSK: Reclamo - Anomalie*/
    /* START MOD 07/08/2023 Author:a.musto@almaviva.it TSK: Reclamo - Standard*/
    public static final Id reclamoStandard_RecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('AQP_Reclamo_Standard').getRecordTypeId();
    /* END MOD 07/08/2023 Author:a.musto@almaviva.it TSK: Reclamo - Standard*/
    public static final Id NUOVO_ALLACCIO_RECORDTYPEID = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('AQP_Nuovo_Allaccio').getRecordTypeId();
    public static final Id NUOVO_CONTRATTO_RECORDTYPEID = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('AQP_Nuovo_Contratto').getRecordTypeId();
    public static final Id NUOVO_ALLACCIO_MIGRATO_RECORDTYPEID = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('AQP_Nuovo_Allaccio_Migrato').getRecordTypeId();
    //[START MOD 25/10/2023] @Author:do.migliaccio@almaviva.it
    public static final Id MANUTENZIONE_TRONCHI_IMPIANTI_RECORDTYPEID = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('Manutenzione_Tronchi_Impianti').getRecordTypeId();
    //[END MOD 25/10/2023] @Author:do.migliaccio@almaviva.it
    public static final Id COMUNICAZIONE_SMS_RECORDTYPEID = Schema.SObjectType.AQP_Comunicazioni__c.getRecordTypeInfosByDeveloperName().get('AQP_SMS').getRecordTypeId();
    // LOG RecordType
    public static final String logRecordTypeId = Schema.SObjectType.AQP_Log__c.getRecordTypeInfosByDeveloperName().get('AQP_Log_RT').getRecordTypeId();
    public static final String logBatchRecordTypeId = Schema.SObjectType.AQP_Log__c.getRecordTypeInfosByDeveloperName().get('AQP_Batch_Log').getRecordTypeId();
    /* START MOD 13/02/2024 Author:a.musto@almaviva.it */
    public static final String SINGOLARIZZAZIONE_RECORDTYPEID = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('AQP_Singolarizzazione').getRecordTypeId();
    /* END MOD 13/02/2024 Author:a.musto@almaviva.it */

    // Ulteriori dettagli RecordType
    public static final String NUOVO_CONTRATTO_ULTERIORI_DETTAGLI_RECORDTYPEID = Schema.SObjectType.AQP_Ulteriori_Dettagli__c.getRecordTypeInfosByDeveloperName().get('Ulteriori_Dettagli_Nuovo_Contratto').getRecordTypeId();
    public static final String VOLTURA_ULTERIORI_DETTAGLI_RECORDTYPEID = Schema.SObjectType.AQP_Ulteriori_Dettagli__c.getRecordTypeInfosByDeveloperName().get('Ulteriori_Dettagli_Voltura').getRecordTypeId();

    //[START MOD RM 27/03/2024]  @Author:r.mauriello@almaviva.it @Description:BG-1003
    // Ubicazione Impianto  RecordType
    public static final String UBICAZIONE_IMPIANTO_RECORDTYPEID = Schema.SObjectType.AQP_Ubicazione_Impianto__c.getRecordTypeInfosByDeveloperName().get('AQP_Ubicazione_Impianto').getRecordTypeId();
    public static final String UBICAZIONE_FOGNA_RECORDTYPEID = Schema.SObjectType.AQP_Ubicazione_Impianto__c.getRecordTypeInfosByDeveloperName().get('AQP_Ubicazione_Fogna').getRecordTypeId();
    public static final String UBICAZIONE_INSEDIAMENTO_RECORDTYPEID = Schema.SObjectType.AQP_Ubicazione_Impianto__c.getRecordTypeInfosByDeveloperName().get('AQP_Ubicazione_Insediamento').getRecordTypeId();
    //[END MOD RM 27/03/2024] @Author:r.mauriello@almaviva.it @Description: BG-1003
    public static final String FATTURE_RATEIZZAZIONE_RECORDTYPEID = Schema.SObjectType.Fattura__c.getRecordTypeInfosByDeveloperName().get('AQP_Fatture_Rateizzazione').getRecordTypeId();
    public static final String PDR_RATEIZZAZIONE_RECORDTYPEID = Schema.SObjectType.Fattura__c.getRecordTypeInfosByDeveloperName().get('AQP_PdR_Rateizzazione').getRecordTypeId();
    //ACCOUNT RecordType
    public static final String customerAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Consumer').getRecordTypeId();
    public static final String billingAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Billing').getRecordTypeId();
    public static final String serviceAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Service').getRecordTypeId();
    public static final String privatoAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('AQP_Privato').getRecordTypeId();
    public static final String paAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('AQP_PA').getRecordTypeId();
    public static final String condominioAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('AQP_Condominio').getRecordTypeId();
    public static final String impresaAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('AQP_Impresa').getRecordTypeId();

    public static final String bozzaAccountRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('AQP_Account_Bozza').getRecordTypeId();

    //TASSONOMIE
    public static final String TASSONOMIA_VCM = 'Verifica - Contatore - Montato';
    public static final String TASSONOMIA_VCS = 'Verifica - Contatore - Sostituito';
    public static final String TASSONOMIA_VLP = 'Verifica - Livello - Pressione';
    public static final String TASSONOMIA_LSRL = 'Letturazione - Servizi Rilevazione - Lettura';
    public static final String TASSONOMIA_FORN_OCC = 'Servizi - Fornitura - Occasionale';
    public static final String TASSONOMIA_MAN_IMP = 'Contrattualistica - Manutenzione - Impianto';
    public static final String TASSONOMIA_MAN_TRO = 'Contrattualistica - Manutenzione - Tronchi';

    // STATI Case
    public static final String CASE_STATO_CREATO = 'Creato';
    public static final String CASE_STATO_IN_ATTESA = 'In attesa';
    public static final String CASE_STATO_IN_LAVORAZIONE = 'In lavorazione';
    public static final String CASE_STATO_ASSEGNATO = 'Assegnato';
    public static final String CASE_STATO_PRESO_IN_CARICO = 'Preso in carico';
    public static final String CASE_STATO_CHIUSO = 'Chiuso';

    //NOME PROCESSI
    public static final String NOME_PROCESSO_NUOVO_ALLACCIO = 'NuovoAllaccio';
    public static final String NOME_PROCESSO_NUOVO_ALLACCIO_MIGRATO = 'NuovoAllaccioMigrato';
    public static final String NOME_PROCESSO_NUOVO_CONTRATTO = 'Nuovo Contratto';
    public static final String NOME_PROCESSO_VOLTURA = 'Voltura';
    public static final String NOME_PROCESSO_INNOVAZIONE_VOLTURA = 'InnovazioneVoltura';
    public static final String NOME_PROCESSO_INNOVAZIONE_PREVENTIVO = 'InnovazionePreventivo';
    public static final String NOME_PROCESSO_INNOVAZIONE_SENZA_PREVENTIVO = 'InnovazioneSenzaPreventivo';
    public static final String NOME_PROCESSO_VERIFICA_MONTATO = 'Verifica Contatore Montato';
    public static final String NOME_PROCESSO_VERIFICA_SOSTITUITO = 'Verifica Contatore Sostituito';
    public static final String NOME_PROCESSO_VERBALE_SOSTITUZIONE_CONTATORE = 'VerbaleSostituzioneContatore';
    public static final String NOME_PROCESSO_RECUPERO_CREDITI_ACCOLLO = 'RecuperoCreditiAccollo';
    public static final List<String> LISTA_PROCESSI_DIGITARE_FATTURE_SD = new List<String>{ 'VerificaIncassi', 'FatturazioneImpropri', 'FatturazioneLegittimi' };
    /* START MOD 14/02/2024 Author:a.musto@almaviva.it BG-000596*/
    public static final List<String> LISTA_PROCESSI_RECLAMO_ANOMALIE = new List<String>{ 'Reclamo - Anomalie', 'Reclamo - AnomalieAC', 'Richiesta - Prescrizione' };
    /* END MOD 14/02/2024 Author:a.musto@almaviva.it BG-000596*/
    /* START MOD 14/02/2024 Author:a.musto@almaviva.it BG-000925*/
    public static final List<String> LISTA_PROCESSI_FATT_RETT_3_STEP = new List<String>{ 'Richiesta - Prescrizione' };
    /* END MOD 14/02/2024 Author:a.musto@almaviva.it BG-000925*/

    // Esiti Case
    public static final String CASE_ESITO_POSITIVO = 'Positivo';
    public static final String CASE_ESITO_NEGATIVO = 'Negativo';

    //nomi schede schedaCliente
    public static final String FATTURE = 'Fatture';
    public static final String NUMERATORI = 'Numeratori';
    public static final String RIMBORSI = 'Rimborsi';
    public static final String CONTATORI = 'Letture Contatori';
    public static final String DOMPAG = 'Domiciliazione Pagamenti';
    public static final String PREVENTIVI = 'Preventivi';
    public static final String ESTRATTOCONTO = 'Fatture di Rettifica';
    public static final String ESTRATTOCONTO_MOR = 'Estratto Conto';
    public static final String FATTUREDARATEIZZARE = 'Fatture Da Rateizzare';
    public static final String TICKET_ACS = 'Ticket ACS';

    //STATI Pareri
    public static final String PARERE_STATO_CREATO = 'Creato';
    public static final String PARERE_STATO_ASSEGNATO = 'Assegnato';
    public static final String PARERE_STATO_IN_ATTESA = 'In Attesa';
    public static final String PARERE_STATO_CHIUSO = 'Chiuso';

    //STATI Completamento dati
    public static final String COMPLETAMENTODATI_STATO_APERTO = 'Aperto';
    public static final String COMPLETAMENTODATI_STATO_CHIUSO = 'Chiuso';
    public static final String COMPLETAMENTODATI_MOD_PAGAMENTO_UNICO = 'U';
    //MOTIVO ATTESA STATO
    public static final String MOTIVO_ATTESA_STATO_ATTIVO = 'Attivo';

    //CAUSALI D'ATTESA STATI
    public static final String CAUSALE_ATTESA_STATO_APERTA = 'Aperta';
    public static final String CAUSALE_ATTESA_STATO_CHIUSA = 'Chiusa';
    //ULTERIORI DETTAGLI STATO
    public static final String ULTERIORI_DETTAGLI_STATO_CHIUSO = 'Chiuso';
    public static final String ULTERIORI_DETTAGLI_STATO_APERTO = 'Aperto';

    //

    //PARERI RecordType TODO rivedere
    public static Id getRecordTypeIdParere(String objectType, Boolean indicatore) {
        Id recordTypeIdParere;
        if (objectType == 'AQP_Parere_AET__c' && indicatore) {
            recordTypeIdParere = Schema.SObjectType.AQP_Parere_AET__c.getRecordTypeInfosByDeveloperName().get('AQP_Parere_AET_con_Indicatore').getRecordTypeId();
        } else if (objectType == 'AQP_Parere_AET__c') {
            recordTypeIdParere = Schema.SObjectType.AQP_Parere_AET__c.getRecordTypeInfosByDeveloperName().get('AQP_Parere_AET_senza_Indicatore').getRecordTypeId();
        } else if (objectType == 'AQP_Parere_CIS__c' && indicatore) {
            recordTypeIdParere = Schema.SObjectType.AQP_Parere_CIS__c.getRecordTypeInfosByDeveloperName().get('AQP_Parere_CIS_con_Indicatore').getRecordTypeId();
        } else if (objectType == 'AQP_Parere_CIS__c') {
            recordTypeIdParere = Schema.SObjectType.AQP_Parere_CIS__c.getRecordTypeInfosByDeveloperName().get('AQP_Parere_CIS_senza_Indicatore').getRecordTypeId();
        } else if (objectType == 'AQP_Parere_SASCU__c') {
            recordTypeIdParere = Schema.SObjectType.AQP_Parere_SASCU__c.getRecordTypeInfosByDeveloperName().get('AQP_Parere_Sascu').getRecordTypeId();
        }
        return recordTypeIdParere;
    }
    //INVENTORY ITEM RECORD TYPES
    public static Id CONTATORE_RT = Schema.SObjectType.vlocity_cmt__InventoryItem__c.getRecordTypeInfosByDeveloperName().get('AQP_Contatore').getRecordTypeId();

    //PICKLIST VALUES
    public static String CONTATORE_STATO_ATTIVO = 'I0100';
    public static String APPUNTAMENTO_STATO_CHIUSO = 'Chiuso';
    public static String APPUNTAMENTO_STATO_ANNULLATO = 'Annullato';
    public static String APPUNTAMENTO_STATO_ATTIVITA_CONCLUSA = 'ATTIVITA CONCLUSA';

    //BATCH & SCHEDULER
    public static final String BATCH_MILESTONE_HANDLER = 'AQP_MilestoneHandlerBatch';
    public static final String SCHEDULER_MILESTONE_HANDLER = 'AQP_GestioneMilestoneScheduler';
    public static final String BATCH_RIMOZIONE_IMPIANTO = 'AQP_CreateRimozioneImpiantoBatch';
    public static final String SCHEDULER_RIMOZIONE_IMPIANTO = 'AQP_RimozioneImpiantoScheduler';
    public static final String BATCH_SCADENZA_PREVENTIVO = 'AQP_ScadenzaPreventivoBatch';
    public static final String SCHEDULER_SCADENZA_PREVENTIVO = 'AQP_ScadenzaPreventivoScheduler';
    public static final String JOB_STATUS_WAITING = 'Waiting';
    public static final String BATCH_SEND_SMS = 'AQP_SendSMSBatch';
    public static final String SCHEDULER_SEND_SMS = 'AQP_SendSmsBatchScheduler';

    //VLOCITY TEMPLATE
    public static final String TEMPLATE_VERBALE_INST_LETT_CONTA = 'docTempVerbaleInstContLettConta';

    //AQP LOG RECORD TYPE DEVELOPER NAME
    public static final String AQP_LOG_EXCEPTION_RT = 'AQP_Exception';
    public static final String AQP_LOG_INTEGRATION_RT = 'AQP_Integration_Log';
    public static final String AQP_LOG_BATCH_RT = 'AQP_Batch_Log';

    //AQP  COSTANTI ESITOWF E NUOVO ALLACCIO
    public static final String ESITO_WF_SAP_GRUPPO_SAP_CEC = '1';
    public static final String ESITO_WF_SAP_GRUPPO_SAP_CONT = '2';
    public static final String ESITO_WF_SAP_KO_CEC = 'KO CEC';
    public static final String ESITO_WF_SAP_KO_CONT = 'KO CONT';
    public static final String ESITO_WF_ATTESA = 'Attesa ESITO WF';
    public static final String ESITO_WFPdR_ATTESA = 'Attesa EsitoWFPdr';
    public static final String AVVENUTO_PAGAMENTO = 'AvvenutoPagamento';
    public static final String AUTORIZZAZIONE_LAVORI = 'AutorizzazioneLavori';
    public static final String AUTORIZZAZIONE_LAVORI_IMPIANTO_SEMPLICE = 'AutorizzazioneLavori-IdricoSemplice';
    public static final String AUTORIZZAZIONE_LAVORI_IMPIANTO_COMPLESSO = 'AutorizzazioneLavori-IdricoComplesso';
    public static final String ESITO_CHIUSURA_LAVORI = 'ChisuraLavori';
    public static final String ESITO_AQP_TECH = 'GetEsitoAQPTECH';
    public static final String ATTIVAZIONE_DA_VOLTURA = 'Attivazione da Voltura';
    //AQP NOMI INTEGRATION PROCEDURE
    public static final String AQP_RIATTIVA_MOTORE_IP = 'AQP_Riattiva_Motore';

    //RECORD TYPE COMUNICAZIONI
    public static final Id COMUNICAZIONI_PEC_RECORDTYPEID = Schema.SObjectType.AQP_Comunicazioni__c.getRecordTypeInfosByDeveloperName().get('AQP_PEC').getRecordTypeId();
    public static final Id COMUNICAZIONI_SMS_RECORDTYPEID = Schema.SObjectType.AQP_Comunicazioni__c.getRecordTypeInfosByDeveloperName().get('AQP_SMS').getRecordTypeId();
    public static final Id COMUNICAZIONI_ARCO_RECORDTYPEID = Schema.SObjectType.AQP_Comunicazioni__c.getRecordTypeInfosByDeveloperName().get('AQP_ARCO').getRecordTypeId();

    //STATI IMPIANTO
    public static final String IMPIANTO_STATO_LIBERO = 'Libero';
    public static final String IMPIANTO_STATO_NUOVO_CONTRATTO_IN_CORSO = 'Nuovo Contratto in corso';
    public static final String IMPIANTO_STATO_VOLTURA_IN_CORSO = 'Voltura in corso';
    public static final String IMPIANTO_STATO_INSTALLATO = 'Installato';
    public static final String IMPIANTO_STATO_RECEDUTO = 'Receduto';
    public static final String IMPIANTO_STATO_RECESSO_IN_CORSO = 'Recesso in corso';
    public static final String IMPIANTO_STATO_NUOVO_ALLACCIO_FIGLIO_IN_CORSO = 'Nuovo Allaccio Figlio In Corso';

    //MIGRAZIONE
    public static final String MIGRAZIONE_REALIZZAZIONE_IMPIANTO_PADRE = 'REALIZZAZIONE IMPIANTO PADRE';

    //DATA PARTENZA INDICATORI ARERA
    public static final String INDICATORE_ARERA_DATA_RICHIESTA = 'Data Richiesta Cliente';
    public static final String INDICATORE_ARERA_DATA_ATTUALE = 'Step Attuale Processo';
    public static final String INDICATORE_ARERA_DATA_RICEZIONE_PEC_COMUNE = 'Data Ricezione Pec Comune';
    /* START MOD 20/03/2024 Author:a.musto@almaviva.it BG-000681*/
    public static final String INDICATORE_ARERA_DATA_SOSTITUZIONE_CONTATORE = 'Data Sostituzione Contatore';
    /* END MOD 20/03/2024 Author:a.musto@almaviva.it BG-000681*/

    //STATI VERIFICA INCASSI
    public static final String VERIFICA_INCASSO_NEGATIVO = 'Negativo';
    public static final String VERIFICA_INCASSO_POSITIVO = 'Positivo';
    public static final String VERIFICA_INCASSO_PARZIALMENTE_VERIFICATO = 'Parzialmente Verificato';
    public static final String VERIFICA_INCASSO_STATO_APERTO = 'Aperto';
    public static final String VERIFICA_INCASSO_STATO_CHIUSO = 'Chiuso';

    //STRADARIO
    public static final String STRADARIO_STRADA_DA_DENOMINARSI = 'Strada da denominarsi';

    //SKILL
    public static final String SKILL_GRUPPO_CONCILIAZIONE = 'GRUPPO_CONCILIAZIONE';

    //STATO COMUNICAZIONE
    public static final String COMUNICAZIONE_STATO_DA_INVIARE = 'Da Inviare';
}