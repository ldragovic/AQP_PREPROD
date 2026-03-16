/**
 * Gestione Workflow SAP
 *
 * @author Carmine Producer (AKA Carmine Calvanese), Fabrizio Irrissuto, Raffaele Granato
 *              Test Class: AQP_WFSap_AttivitaPreventivazione_Test
 *
 * @since 2023-09-12
 */
public with sharing class AQP_WFSap_AttivitaPreventivazione {
    /**
     * Creazione Request del Workflow SAP, invio della Request e gestione della Response
     */

    //#Carmine O' Producer
    public static final Integer ENDINDEX = 10; //paramentro di subString per la creazione dell'Id callout
    //#Carmine O' Producer

    public static ResponseSAP createAllRequest(String caseId, String nomeWorkFlow) {
        Request req = new Request();
        requestZCoc reqCoc = new requestZCoc();
        requestInst reqInst = new requestInst();
        ResponseSAP esito = new ResponseSAP();

        try {
            Case caseInfo = [
                SELECT Id, Status, AQP_Step__c, AQP_Gruppo_Lavorazione__c, CaseNumber, AQP_Processo__c, AQP_TICKET_ID__c, AQP_Testo_Tassonomia__c, AccountId, AQP_Contract__r.EndDate, Account.AQP_Business_Partner__c, AQP_BillingAccount__r.AQP_Conto_Contrattuale__c, Parent.AQP_TICKET_ID__c, AQP_IBAN__c, AQP_Service_Point__r.vlocity_cmt__ServicePointNumber__c, AQP_Service_Point__r.AQP_Codice_Impianto__c, AQP_Service_Point__r.AQP_Impianto_Padre__r.AQP_Codice_Impianto__c, AQP_Service_Point__r.AQP_Impianto_Padre__r.vlocity_cmt__ServicePointNumber__c, AQP_Service_Point__r.AQP_Latitiudine__c, AQP_Service_Point__r.AQP_Longitudine__c, AQP_Tassonomia__c, AQP_Service_Point__r.AQP_Sede_Allacciamento__c,Parent.RecordTypeId,Parent.Status,Parent.AQP_Migrato__c,AQP_Migrato__c,ParentId,RecordTypeId
                FROM Case
                WHERE Id = :caseId
                LIMIT 1
            ];

            //#Carmine o' Producer
            req.IdCallout = createIdCallout(caseInfo.AQP_TICKET_ID__c);
            reqCoc.IdCallout = createIdCallout(caseInfo.AQP_TICKET_ID__c);
            reqInst.IdCallout = createIdCallout(caseInfo.AQP_TICKET_ID__c);
            //#Carmine o' Producer

            //[START MOD RM 04/12/2023]  @Author:r.mauriello@almaviva.it @Description:Gestione Servizio da richiamare
            //Boolean serviceAttivitaPreventivazione = true; //MOD d.basso@almaviva.it 19/01/2024
            List<String> processiZCoc = new List<String>();
            processiZCoc.add(AQP_Constants.NOME_PROCESSO_NUOVO_CONTRATTO);
            processiZCoc.add(AQP_Constants.NOME_PROCESSO_INNOVAZIONE_VOLTURA);
            processiZCoc.add(AQP_Constants.NOME_PROCESSO_INNOVAZIONE_PREVENTIVO);
            processiZCoc.add(AQP_Constants.NOME_PROCESSO_INNOVAZIONE_SENZA_PREVENTIVO);

            List<String> processiSapContratto = new List<String>();
            processiSapContratto.add(AQP_Constants.NOME_PROCESSO_NUOVO_CONTRATTO);
            processiSapContratto.add(AQP_Constants.NOME_PROCESSO_INNOVAZIONE_VOLTURA);
            processiSapContratto.add(AQP_Constants.NOME_PROCESSO_INNOVAZIONE_PREVENTIVO);
            processiSapContratto.add(AQP_Constants.NOME_PROCESSO_INNOVAZIONE_SENZA_PREVENTIVO);

            List<String> processiOffPrev = new List<String>();
            processiOffPrev.add(AQP_Constants.NOME_PROCESSO_NUOVO_ALLACCIO);
            processiOffPrev.add(AQP_Constants.NOME_PROCESSO_INNOVAZIONE_VOLTURA);
            processiOffPrev.add(AQP_Constants.NOME_PROCESSO_INNOVAZIONE_PREVENTIVO);
            processiOffPrev.add(AQP_Constants.NOME_PROCESSO_INNOVAZIONE_SENZA_PREVENTIVO);

            List<String> processiPrevOdvMav = new List<String>();
            processiPrevOdvMav.add(AQP_Constants.NOME_PROCESSO_NUOVO_ALLACCIO);
            processiPrevOdvMav.add(AQP_Constants.NOME_PROCESSO_INNOVAZIONE_VOLTURA);
            processiPrevOdvMav.add(AQP_Constants.NOME_PROCESSO_INNOVAZIONE_PREVENTIVO);
            processiPrevOdvMav.add(AQP_Constants.NOME_PROCESSO_INNOVAZIONE_SENZA_PREVENTIVO);
            string serviceName = 'AQP_AttivitaPreventivazione';
            String requestString;
            string idCallout; //MOD d.basso@almaviva.it 26/01/2024
            if (processiZCoc.contains(caseInfo.AQP_Processo__c) && 'wfSapCreaZCOC'.equalsIgnoreCase(nomeWorkFlow)) {
                system.debug('createAllRequest - caseInfo:' + caseInfo);
                reqCoc = wfSapCreaZCOCRequestPreparation(reqCoc, caseInfo);
                system.debug('createAllRequest - reqCoc:' + reqCoc);
                serviceName = 'AQP_PredisposizioneInstallo';
                idCallout = reqCoc.IdCallout; //MOD d.basso@almaviva.it 26/01/2024
                //serviceAttivitaPreventivazione = false; //LDRAGO per serializzare la request di PredisposizioneInstallo
                requestString = JSON.serialize(reqCoc); //MOD d.basso@almaviva.it 19/01/2024
            } else if (processiSapContratto.contains(caseInfo.AQP_Processo__c) && 'wfSapContratto'.equalsIgnoreCase(nomeWorkFlow)) {
                reqInst = wfSapContrattoRequestPreparation(reqInst, caseInfo);
                //serviceName = 'AQP InstalloEseguito';
                serviceName = 'AQP_InstalloEseguito'; //MOD d.basso@almaviva.it 26/01/2024
                idCallout = reqInst.IdCallout; //MOD d.basso@almaviva.it 26/01/2024
                requestString = JSON.serialize(reqInst); //MOD d.basso@almaviva.it 19/01/2024
            } else if (processiOffPrev.contains(caseInfo.AQP_Processo__c) && 'wfSAPOffPrev'.equalsIgnoreCase(nomeWorkFlow)) {
                req = wfSAPOffPrevRequestPreparation(req, caseInfo);
                idCallout = req.IdCallout; //MOD d.basso@almaviva.it 26/01/2024
                requestString = JSON.serialize(req); //MOD d.basso@almaviva.it 19/01/2024
            } else if (processiPrevOdvMav.contains(caseInfo.AQP_Processo__c) && 'wfSAPPrevOdvMav'.equalsIgnoreCase(nomeWorkFlow)) {
                req = wfSAPPrevOdvMavRequestPreparation(req, caseInfo);
                idCallout = req.IdCallout; //MOD d.basso@almaviva.it 26/01/2024
                requestString = JSON.serialize(req); //MOD d.basso@almaviva.it 19/01/2024
            } else {
                esito.ESITO = 'KO';
                return esito;
            }
            //[END MOD RM 04/12/2023]  @Author:r.mauriello@almaviva.it @Description: Gestione Servizio da richiamare

            // String requestString = serviceAttivitaPreventivazione == true ? JSON.serialize(req) : JSON.serialize(reqCoc); //MOD d.basso@almaviva.it 19/01/2024
            //return doTheCallback(requestString, caseInfo, req.IdCallout, serviceName);
            return doTheCallback(requestString, caseInfo, idCallout, serviceName); //MOD d.basso@almaviva.it 26/01/2024
        } catch (Exception ex) {
            AQP_ErrorLogUtility.createErrorLog('AQP_WFSap_AttivitaPreventivazione', 'createAllRequest', caseId + '_' + nomeWorkFlow, ex.getMessage(), String.valueOf(ex.getLineNumber()), 'AQP_Log_RT');
            esito.ESITO = 'KO';
            return esito;
        }
    }

    /**
     * Metodo per la creazione di un id Univoco della chiamata
     *
     * @return
     **/
    public static String createIdCallout(String ticketId) {
        String idCallout;
        Blob b = Crypto.GenerateAESKey(128);
        String h = EncodingUtil.ConvertTohex(b);
        idCallout = ticketId + h.substring(0, 10);
        return idCallout;
    }

    /**
     * Metodo che crea la request per il servizio ZCOC
     *
     * @param req Request
     * @param caseInfo Case di Nuovo Contratto
     *
     * @return `Request`
     */
    /*
    public static RequestZCoc wfSapCreaZCOCRequestPreparation(RequestZCoc reqZcoc, Case caseInfo) {
        List<AQP_Ulteriori_Dettagli__c> ulterioriDettagli = [
            SELECT id, AQP_Nr_Autorizzazione_AUA__c, AQP_Tipo_di_scarico__c, AQP_Nr_Autorizzazione__c, AQP_Causale_Non_disalimentabilita__c, AQP_Codice_Ateco__r.AQP_Codice_Ateco__c, AQP_Tipo_fonte_idrica__c, AQP_Dati_Sensibili__c, AQP_Promo__c, AQP_Qualita__c, AQP_Dal__c, AQP_Il__c, AQP_Tipo_Allaccio_fogna__c, AQP_Dichiarazione_muro_del_contatore__c, AQP_Di_essere__c, AQP_Immobile__c, AQP_Titolare__c, AQP_Essere_dal__c, AQP_Nr_Concessione_edilizia__c, AQP_Data_rilascio_concessione__c, AQP_Comune_concessione__c, AQP_Nr_Componenti_familiari__c, AQP_Sezione_urbana__c, AQP_Foglio_di_mappa__c, AQP_Particella__c, AQP_Subalterno_particella__c, AQP_Non_Accatastato__c, AQP_Non_Accatastabile__c, AQP_Non_Disalimentabile__c, AQP_Tipo_Uso__c, AQP_Numero_Moduli_Contrattuali__c, AQP_Tipo_Edificio__c
            FROM AQP_Ulteriori_Dettagli__c
            WHERE AQP_Case__c = :caseInfo.Id AND AQP_Stato__c = 'Chiuso'
        ];
        List<AQP_Appuntamento__c> appuntamento = [
            SELECT id, AQP_NUM_CONCESSIONE_EDILIZIA__c, AQP_DATA_CONCESSIONE_EDILIZIA__c, AQP_Fonti_idriche_alternative__c, AQP_Comune_concessione__c, AQP_COMPONENTI_NUCLEO__c, AQP_Proprieta_del_muro__c, AQP_Tipo_allacciamento_fogna__c, AQP_SEZIONE_URBANA__c, AQP_FOGLIO__c, AQP_PARTICELLA__c, AQP_SUB__c, AQP_NON_ACCATASTATO__c, AQP_Non_accatastabile__c, AQP_NON_DISALIMENTABILE__c, AQP_TIPO_USO__c, AQP_SETTORE_INDUSTRIALE__c, AQP_CAUSALE_NON_DISALIMENTABILITA__c, AQP_TIPO_SCARICO__c, AQP_N_MODULI_CONTRATTUALI__c, AQP_TIPO_EDIFICIO__c, AQP_COMUNE_CONCESSIONE_EDILIZIA__c
            FROM AQP_Appuntamento__c
            WHERE AQP_Case__c = :caseInfo.ParentId
            AND AQP_Stato__c= 'ATTIVITA CONCLUSA'
        ];
        
        reqZcoc.CaseNumberContratto = caseInfo.AQP_TICKET_ID__c;
        reqZcoc.BP = caseInfo.Account?.AQP_Business_Partner__c;
        reqZcoc.CA = caseInfo.AQP_BillingAccount__r?.AQP_Conto_Contrattuale__c;
        reqZcoc.CaseNumberAllaccio = caseInfo.Parent?.AQP_TICKET_ID__c;
        reqZcoc.Tassonomia = caseInfo?.AQP_Processo__c.equalsIgnoreCase(AQP_Constants.NOME_PROCESSO_NUOVO_CONTRATTO) ? 'K' : 'I';
        
        if (!ulterioriDettagli.isEmpty()) {
            reqZcoc.Diessere = ulterioriDettagli[0].AQP_Di_essere__c;
            reqZcoc.Titolare = ulterioriDettagli[0].AQP_Titolare__c;
            reqZcoc.EssereDal = String.valueOf(ulterioriDettagli[0].AQP_Essere_dal__c);
            reqZcoc.Immobile = Integer.valueOf(ulterioriDettagli[0].AQP_Immobile__c);
            reqZcoc.NumAllaFo = ulterioriDettagli[0].AQP_Nr_Autorizzazione_AUA__c;
            reqZcoc.DataAllaFo = String.valueOf(ulterioriDettagli[0].AQP_Il__c);
            reqZcoc.ComuneAllaFO = ulterioriDettagli[0].AQP_Dal__c;
            
            String RIToPass;
            Map<String, AQP_Rilascio_Info__mdt> mcsRilasciMap = AQP_Rilascio_Info__mdt.getAll();
            for (String s : mcsRilasciMap.keySet()) {
                if (mcsRilasciMap.get(s).AQP_Qualita__c == (ulterioriDettagli[0].AQP_Qualita__c ? 'S' : 'N') && 
                    mcsRilasciMap.get(s).AQP_Comunicazione__c == (ulterioriDettagli[0].AQP_Dati_Sensibili__c ? 'S' : 'N') && 
                    mcsRilasciMap.get(s).AQP_Societa_terzi__c == (ulterioriDettagli[0].AQP_Promo__c ? 'S' : 'N')) {
                    RIToPass = mcsRilasciMap.get(s).AQP_RI__c;
                }
            }
            reqZcoc.RilascioInfo = RIToPass;
        }
        if (!appuntamento.isEmpty()) {
            reqZcoc.NumConc = String.valueOf(appuntamento[0].AQP_NUM_CONCESSIONE_EDILIZIA__c);
            reqZcoc.DataConc = String.valueOf(appuntamento[0].AQP_DATA_CONCESSIONE_EDILIZIA__c);
            reqZcoc.FontiAlternative = appuntamento[0].AQP_Fonti_idriche_alternative__c;            
            reqZcoc.ComuneConc = appuntamento[0].AQP_COMUNE_CONCESSIONE_EDILIZIA__c;
            reqZcoc.NumComponenti = Integer.ValueOf(appuntamento[0].AQP_COMPONENTI_NUCLEO__c); // Valore per NumComponenti di tipo Integer
            reqZcoc.PropMuro = appuntamento[0].AQP_Proprieta_del_muro__c;
            reqZcoc.AllaccioFogna = appuntamento[0].AQP_Tipo_allacciamento_fogna__c;
            reqZcoc.SezUrbana = appuntamento[0].AQP_SEZIONE_URBANA__c;
            reqZcoc.Foglio = appuntamento[0].AQP_FOGLIO__c;
            reqZcoc.Particella = appuntamento[0].AQP_PARTICELLA__c;
            reqZcoc.Subalterno = appuntamento[0].AQP_SUB__c;
            reqZcoc.NoAccatastato = appuntamento[0].AQP_NON_ACCATASTATO__c;
            reqZcoc.NoAccatastabile = appuntamento[0].AQP_Non_accatastabile__c;
            reqZcoc.NON_DISALIMENTABILE = appuntamento[0].AQP_NON_DISALIMENTABILE__c;
            reqZcoc.tipo_uso = appuntamento[0].AQP_TIPO_USO__c;
            reqZcoc.settore_industriale = appuntamento[0].AQP_SETTORE_INDUSTRIALE__c;
            reqZcoc.Causale_disalimentabilit = appuntamento[0].AQP_CAUSALE_NON_DISALIMENTABILITA__c;
            reqZcoc.Tipologia_refluo = appuntamento[0].AQP_TIPO_SCARICO__c; 
            reqZcoc.n_moduli_contrattuali = String.valueOf(appuntamento[0].AQP_N_MODULI_CONTRATTUALI__c);
            reqZcoc.Tipo_edificio = appuntamento[0].AQP_TIPO_EDIFICIO__c;
        }
        return reqZcoc;
    }
    */

    //LDRAGO per scrivere la request della ZCOC guardando l'esito dell'apputamento 20240111 START
    public static RequestZCoc wfSapCreaZCOCRequestPreparation(RequestZCoc reqZcoc, Case caseInfo) {
        List<AQP_Ulteriori_Dettagli__c> ulterioriDettagli = [
            SELECT id, AQP_Uso_Servizio__c, AQP_ComuneConcessione__r.Name, AQP_Nr_Autorizzazione_AUA__c, AQP_Tipo_di_scarico__c, AQP_Numero_Moduli_Contrattuali__c, AQP_Nr_Autorizzazione__c, AQP_Causale_Non_disalimentabilita__c, AQP_Codice_Ateco__r.AQP_Codice_Ateco__c, AQP_Tipo_fonte_idrica__c, AQP_Dati_Sensibili__c, AQP_Promo__c, AQP_Qualita__c, AQP_Dal__c, AQP_Il__c, AQP_Tipo_Allaccio_fogna__c, AQP_Dichiarazione_muro_del_contatore__c, AQP_Di_essere__c, AQP_Immobile__c, AQP_Titolare__c, AQP_Essere_dal__c, AQP_Nr_Concessione_edilizia__c, AQP_Data_rilascio_concessione__c, AQP_Comune_concessione__c, AQP_Nr_Componenti_familiari__c, AQP_Sezione_urbana__c, AQP_Foglio_di_mappa__c, AQP_Particella__c, AQP_Subalterno_particella__c, AQP_Non_Accatastato__c, AQP_Non_Accatastabile__c, AQP_Non_Disalimentabile__c, AQP_Tipo_Uso__c, AQP_Moduli_Impegnativi_Contr_Nr__c, AQP_Tipo_Edificio__c
            FROM AQP_Ulteriori_Dettagli__c
            WHERE AQP_Case__c = :caseInfo.Id AND AQP_Stato__c = 'Chiuso'
        ];
        List<AQP_Appuntamento__c> appuntamento = [
            SELECT id, AQP_NUM_CONCESSIONE_EDILIZIA__c, AQP_DATA_CONCESSIONE_EDILIZIA__c, AQP_Fonti_idriche_alternative__c, AQP_COMPONENTI_NUCLEO__c, AQP_Proprieta_del_muro__c, AQP_Tipo_allacciamento_fogna__c, AQP_SEZIONE_URBANA__c, AQP_FOGLIO__c, AQP_PARTICELLA__c, AQP_SUB__c, AQP_NON_ACCATASTATO__c, AQP_Non_accatastabile__c, AQP_NON_DISALIMENTABILE__c, AQP_TIPO_USO__c, AQP_SETTORE_INDUSTRIALE__c, AQP_CAUSALE_NON_DISALIMENTABILITA__c, AQP_TIPO_SCARICO__c, AQP_N_MODULI_CONTRATTUALI__c, AQP_TIPO_EDIFICIO__c, AQP_COMUNE_CONCESSIONE_EDILIZIA__c
            FROM AQP_Appuntamento__c
            WHERE AQP_Case__c = :caseInfo.ParentId AND AQP_Stato__c = 'ATTIVITA CONCLUSA'
        ];

        reqZcoc.CaseNumberContratto = caseInfo.AQP_TICKET_ID__c;
        reqZcoc.BP = caseInfo.Account?.AQP_Business_Partner__c;
        reqZcoc.CA = caseInfo.AQP_BillingAccount__r?.AQP_Conto_Contrattuale__c;
        reqZcoc.CaseNumberAllaccio = caseInfo.Parent?.AQP_TICKET_ID__c;
        reqZcoc.Tassonomia = caseInfo?.AQP_Processo__c.equalsIgnoreCase(AQP_Constants.NOME_PROCESSO_NUOVO_CONTRATTO) ? 'K' : 'I';

        if (!ulterioriDettagli.isEmpty()) {
            reqZcoc.Diessere = ulterioriDettagli[0].AQP_Di_essere__c;
            reqZcoc.Titolare = ulterioriDettagli[0].AQP_Titolare__c;
            reqZcoc.EssereDal = String.valueOf(ulterioriDettagli[0].AQP_Essere_dal__c);
            reqZcoc.Immobile = Integer.valueOf(ulterioriDettagli[0].AQP_Immobile__c);
            reqZcoc.NumAllaFo = ulterioriDettagli[0].AQP_Nr_Autorizzazione_AUA__c;
            reqZcoc.DataAllaFo = String.valueOf(ulterioriDettagli[0].AQP_Il__c);
            reqZcoc.ComuneAllaFO = ulterioriDettagli[0].AQP_Dal__c;

            String RIToPass;
            Map<String, AQP_Rilascio_Info__mdt> mcsRilasciMap = AQP_Rilascio_Info__mdt.getAll();
            for (String s : mcsRilasciMap.keySet()) {
                ulterioriDettagli[0].AQP_Qualita__c = true; //LDRAGO Qualità è sempre true
                if (mcsRilasciMap.get(s).AQP_Qualita__c == (ulterioriDettagli[0].AQP_Qualita__c ? 'S' : 'N') && mcsRilasciMap.get(s).AQP_Comunicazione__c == (ulterioriDettagli[0].AQP_Dati_Sensibili__c == 'SI' ? 'S' : 'N') && mcsRilasciMap.get(s).AQP_Societa_terzi__c == (ulterioriDettagli[0].AQP_Promo__c == 'SI' ? 'S' : 'N')) {
                    RIToPass = mcsRilasciMap.get(s).AQP_RI__c;
                }
            }
            reqZcoc.RilascioInfo = RIToPass;

            //CAMPI SPECCHIO DELL'APPUNTAMENTO START
            reqZcoc.Tipologia_refluo = ulterioriDettagli[0].AQP_Tipo_di_scarico__c;
            reqZcoc.tipo_uso = ulterioriDettagli[0].AQP_Uso_Servizio__c;
            reqZcoc.Tipo_edificio = ulterioriDettagli[0].AQP_Tipo_Edificio__c;
            reqZcoc.Subalterno = String.valueOf(ulterioriDettagli[0].AQP_Subalterno_particella__c);
            reqZcoc.SezUrbana = ulterioriDettagli[0].AQP_Sezione_urbana__c;
            reqZcoc.settore_industriale = ulterioriDettagli[0].AQP_Codice_Ateco__r.AQP_Codice_Ateco__c;
            reqZcoc.PropMuro = ulterioriDettagli[0].AQP_Dichiarazione_muro_del_contatore__c;
            reqZcoc.Particella = String.valueOf(ulterioriDettagli[0].AQP_Particella__c);
            reqZcoc.NumConc = String.valueOf(ulterioriDettagli[0].AQP_Nr_Concessione_edilizia__c);
            reqZcoc.NumComponenti = Integer.valueOf(ulterioriDettagli[0].AQP_Nr_Componenti_familiari__c);
            reqZcoc.NON_DISALIMENTABILE = ulterioriDettagli[0].AQP_Non_Disalimentabile__c;
            reqZcoc.NoAccatastato = ulterioriDettagli[0].AQP_Non_Accatastato__c == true ? 'S' : 'N';
            reqZcoc.NoAccatastabile = ulterioriDettagli[0].AQP_Non_Accatastabile__c == true ? 'S' : 'N';
            reqZcoc.n_moduli_contrattuali = String.valueOf(ulterioriDettagli[0].AQP_Moduli_Impegnativi_Contr_Nr__c);
            reqZcoc.FontiAlternative = ulterioriDettagli[0].AQP_Tipo_fonte_idrica__c != null ? ulterioriDettagli[0].AQP_Tipo_fonte_idrica__c : '5';
            reqZcoc.Foglio = String.valueOf(ulterioriDettagli[0].AQP_Foglio_di_mappa__c);
            reqZcoc.DataConc = String.valueOf(ulterioriDettagli[0].AQP_Data_rilascio_concessione__c);
            reqZcoc.AllaccioFogna = ulterioriDettagli[0].AQP_Tipo_Allaccio_fogna__c;
            reqZcoc.Causale_disalimentabilit = ulterioriDettagli[0].AQP_Causale_Non_disalimentabilita__c;
            reqZcoc.ComuneConc = ulterioriDettagli[0].AQP_ComuneConcessione__r.Name;
            //CAMPI SPECCHIO DELL'APPUNTAMENTO END
        }
        return reqZcoc;
    }
    //LDRAGO per scrivere la request della ZCOC guardando l'esito dell'apputamento 20240111 END

    /**
     * Metodo che crea la request per il servizio Preventivo, OdV, passaggio del Preventivo in stato ULTI ed emissione della fattura per saldo
     *
     * @param req Request
     * @param caseInfo Case di Nuovo Allaccio
     *
     * @return `Request`
     */
    public static Request wfSAPPrevOdvMavRequestPreparation(Request req, Case caseInfo) {
        try {
            AQP_Appuntamento__c lastTaskCreated = retrieveLastTaskCreated(caseInfo);
            String riToPass = retrieveRI(lastTaskCreated);
            req.CaseNumber = caseInfo.AQP_TICKET_ID__c;
            //[START-MOD 27/09/2023] - Carmine Calvanese - O'Producer - Gestione Impianto figlio
            if (lastTaskCreated.AQP_ImpiantoFiglio__c) {
                req.impiantoFiglio = caseInfo.AQP_Service_Point__r.AQP_Codice_Impianto__c;
                req.cod_ubic_app = caseInfo.AQP_Service_Point__r.AQP_Sede_Allacciamento__c; //Firri - Evo BG-001134
                //req.cod_impianto = caseInfo.AQP_Service_Point__r?.AQP_Impianto_Padre__r?.AQP_Codice_Impianto__c;
            } else {
                req.cod_ubic_app = lastTaskCreated.AQP_Cod_ubicazione_app__c; //Firri - Evo BG-001134
                req.cod_impianto = lastTaskCreated.AQP_COD_IMPIANTO__c;
            }
            //[END-MOD 27/09/2023] - Carmine Calvanese - O'Producer - Gestione Impianto figlio

            //*[START MOD RM 27/12/2023]  @Author:r.mauriello@almaviva.it @Description: Gestione Id documenti da inviare a SAP
            //!LOGICA OLD
            // Map<String, String> mapDocumenti = retrieveChecklistItem(caseInfo);
            // String documentiAcquisti = mapDocumenti.get('documentiAcquisti') != '' ? mapDocumenti.get('documentiAcquisti') : null;
            // String documentiDaConsegnare = mapDocumenti.get('documentiDaConsegnare') != '' ? mapDocumenti.get('documentiDaConsegnare') : null;
            /*  if (documentiAcquisti != null && lastTaskCreated.AQP_IdDocumentiConsegnati__c != null) {
                req.IdDocumentiConsegnati = documentiAcquisti + lastTaskCreated.AQP_IdDocumentiConsegnati__c;
            } else if (documentiAcquisti != null && lastTaskCreated.AQP_IdDocumentiConsegnati__c == null) {
                req.IdDocumentiConsegnati = documentiAcquisti;
            } else if (lastTaskCreated.AQP_IdDocumentiConsegnati__c != null && documentiAcquisti == null) {
                req.IdDocumentiConsegnati = lastTaskCreated.AQP_IdDocumentiConsegnati__c;
            } else {
                req.IdDocumentiConsegnati = null;
            }
            req.IdDocumentiDaConsegnare = documentiDaConsegnare;*/
            Map<String, String> mapDocumenti = retrieveGeocallChecklist(caseInfo);
            if (mapDocumenti != null) {
                req.IdDocumentiConsegnati = mapDocumenti.containsKey('documentiConsegnati') ? mapDocumenti.get('documentiConsegnati') : null;
                req.IdDocumentiDaConsegnare = mapDocumenti.containsKey('documentiDaConsegnare') ? mapDocumenti.get('documentiDaConsegnare') : null;
            } else {
                req.IdDocumentiConsegnati = null;
                req.IdDocumentiDaConsegnare = null;
            }
            //*[END MOD RM 27/12/2023] @Author:r.mauriello@almaviva.it @Description: Gestione Id documenti

            req.data_lettura_sostituito = lastTaskCreated.AQP_DATA_LETTURA_SOSTITUITO__c;
            req.tassonomia = caseInfo?.AQP_Processo__c.equalsIgnoreCase(AQP_Constants.NOME_PROCESSO_NUOVO_ALLACCIO) ? 'A' : 'I';
            req.data_lettura = lastTaskCreated.AQP_DATA_LETTURA__c;
            req.ModPagamento = lastTaskCreated?.AQP_MODALITA_DI_PAGAMENTO__c;
            req.Business_partner = caseInfo.Account?.AQP_Business_Partner__c;
            req.Conto_contrattuale = caseInfo.AQP_BillingAccount__r?.AQP_Conto_Contrattuale__c;
            req.cliente_stagionale = lastTaskCreated.AQP_Cliente_Stagionale__c;
            req.comune_autorizzazione_scarico = lastTaskCreated.AQP_Comune_autorizzazione_scarico__c;
            req.data_ticket_acs = dateConvertor(lastTaskCreated.AQP_Data_ticket_ACS__c);
            req.particella = lastTaskCreated.AQP_Particella__c;
            req.sub = lastTaskCreated.AQP_Sub__c;
            req.autorizzazione_scarico = lastTaskCreated.AQP_Autorizzazione_Scarico__c;
            req.titolo_di_possesso = lastTaskCreated.AQP_Titolo_di_possesso__c;
            req.altro_titolo = lastTaskCreated.AQP_Altro_Titolo__c;
            req.numero_autorizzazione_scarico = lastTaskCreated.AQP_Numero_autorizzazione_scarico__c;
            req.num_concessione_edilizia = String.valueOf(lastTaskCreated.AQP_Numero_Concessione_Edilizia__c);
            req.data_autorizzazione_scarico = dateConvertor(lastTaskCreated.AQP_Data_autorizzazione_scarico__c);
            req.data_concessione_edilizia = dateConvertor(lastTaskCreated.AQP_Data_Concessione_Edilizia__c);
            req.foglio = String.valueOf(lastTaskCreated.AQP_Foglio__c);
            req.sezione_urbana = lastTaskCreated.AQP_Sezione_Urbana__c;
            req.codice_comune_catastale = lastTaskCreated.AQP_Codice_Comune_Catastale__c;
            req.comune_catastale = lastTaskCreated.AQP_ComuneCatastale__c;
            req.RAG_SOC_INT = lastTaskCreated.AQP_Rag_Soc_Int__c;
            req.tipo_scarico = lastTaskCreated.AQP_Tipo_Scarico__c;
            req.n_moduli_contrattuali = String.valueOf(lastTaskCreated.AQP_N_moduli_contrattuali__c);
            req.tipo_uso = lastTaskCreated.AQP_Tipo_uso__c;
            req.tipo_concessione_edilizia = lastTaskCreated.AQP_Tipo_Concessione_Edilizia__c;
            req.Esito_sopralluogo = lastTaskCreated.AQP_Esito_Sopralluogo__c;
            req.data_esito_sopralluogo = lastTaskCreated.AQP_Data_Esito_Sopralluogo__c;
            req.Atti_utorizzativi = lastTaskCreated.AQP_AttiAutorizzativi__c;
            req.PredisposizioniAggiuntiveNicchiaMultiplo = lastTaskCreated.AQP_Pred_Aggiuntive_Nicchia_Multipli__c;
            req.PredisposizioniAggiuntiveTesto = lastTaskCreated.AQP_Predisposizioni_AggiuntiveTesto__c;
            req.Contratto_obbligatorio = lastTaskCreated.AQP_ContrattoObbligatorio__c;
            req.via4_acqua = lastTaskCreated.AQP_Via4_acqua__c;
            req.via_acqua = lastTaskCreated.AQP_Via_acqua__c;
            req.civico_acqua = lastTaskCreated.AQP_Civico_acqua__c;
            req.sottocivico_acqua = lastTaskCreated.AQP_Sottocivico_acqua__c;
            req.latitudine_acqua = lastTaskCreated.AQP_Latitudine_acqua__c;
            req.longitudine_acqua = lastTaskCreated.AQP_longitudine_acqua__c;
            req.da_ubicare_acqua = lastTaskCreated.AQP_da_ubicare_acqua__c;
            req.non_accatastabile = lastTaskCreated.AQP_Non_accatastabile__c;
            req.non_accatastato = lastTaskCreated.AQP_Non_accatastato__c;
            req.proprieta_del_muro = lastTaskCreated.AQP_Proprieta_del_muro__c;
            req.causale_esenzione = lastTaskCreated.AQP_Causale_Esenzione__c;
            req.data_fine_contratto = lastTaskCreated.AQP_DATA_FINE_CONTRATTO__c;
            req.contratto_da_sub_inn = lastTaskCreated.AQP_ImpiantoFiglio__c ? lastTaskCreated.AQP_CONTRATTO_DA_SUB_INN__c : null;
            req.TIPO_LAVORO_FOGNA = lastTaskCreated.AQP_TIPO_LAVORO_FOGNA__c;
            req.TIPO_LAVORO_IDRICO = lastTaskCreated.AQP_TIPO_LAVORO_IDRICO__c;
            req.analisi_di_laboratorio = lastTaskCreated.AQP_Analisi_di_laboratorio__c;
            req.tipo_servizio = lastTaskCreated.AQP_Tipo_Servizio__c;
            req.Tipo_edificio = lastTaskCreated.AQP_Tipo_Edificio__c;
            req.Info_BP_privacy = riToPass;
            req.num_componenti_rilevati = String.valueOf(lastTaskCreated.AQP_Componenti_Nucleo__c);
            req.totale_preventivo = lastTaskCreated.AQP_Totale_preventivo__c;
            req.adeguamento_calibro = lastTaskCreated.AQP_Adeguamento_calibro__c;
            req.numero_preventivo = lastTaskCreated.AQP_Numero_Preventivo__c;
            req.TEL_INT = lastTaskCreated.AQP_Tel_Int__c;
            req.data_titolo_possesso = dateConvertor(lastTaskCreated.AQP_Data_Titolo_Possesso__c);
            req.TEL_2_INT = lastTaskCreated.AQP_Tel_2_Int__c;
            req.SOTTOCIVICO_INT = lastTaskCreated.AQP_Sottocivico_Intestatario__c;
            req.NOME_INT = lastTaskCreated.AQP_Nome_Int__c;
            req.NAZIONE_INT = lastTaskCreated.AQP_Nazione_Int__c;
            req.INDIRIZZO_INT = lastTaskCreated.AQP_Indirizzo_Int__c;
            req.COMUNE_INT = lastTaskCreated.AQP_Comune_Int__c;
            req.COGNOME_INT = lastTaskCreated.AQP_Cognome_Int__c;
            req.CIVICO_INT = lastTaskCreated.AQP_Civico_Int__c;
            req.CAP_INT = lastTaskCreated.AQP_CAP_int__c;
            req.trasformazione = lastTaskCreated.AQP_Trasformazione__c;
            req.tipo_impianto = lastTaskCreated.AQP_Tipo_impianto__c;
            req.proiezione_mt_idrico = lastTaskCreated.AQP_proiezione_mt_idrico__c;
            req.collocazione_contatore = lastTaskCreated.AQP_collocazione_contatore__c;
            req.latitudine_acqua = lastTaskCreated.AQP_Latitudine_acqua__c;
            req.longitudine_acqua = lastTaskCreated.AQP_longitudine_acqua__c;
            req.da_ubicare_acqua = lastTaskCreated.AQP_da_ubicare_acqua__c;
            req.civico_edificio = lastTaskCreated.AQP_Civico_edificio__c;
            req.data_attivazione_allacciamento = lastTaskCreated.AQP_DATA_ATTIVAZIONE_ALLACCIAMENTO__c;
            req.sottocivico_edificio = lastTaskCreated.AQP_Sottocivico_edificio__c;
            req.via4_edificio = lastTaskCreated.AQP_Via4_edificio__c;
            req.via_edificio = lastTaskCreated.AQP_Via_edificio__c;
            req.civico_acqua = lastTaskCreated.AQP_Civico_acqua__c;
            req.sottocivico_acqua = lastTaskCreated.AQP_Sottocivico_acqua__c;
            req.latitudine_acqua = lastTaskCreated.AQP_Latitudine_acqua__c;
            req.longitudine_acqua = lastTaskCreated.AQP_longitudine_acqua__c;
            req.maggiorazioni_viabilita = lastTaskCreated.AQP_Maggiorazioni_viabilit__c;
            req.oneri_comunali = lastTaskCreated.AQP_Oneri_Comunali__c;
            //# Raffaele Granato: Aggiunta campi dopo check con Lucia - 24/10/2023
            req.sezione_urbana = lastTaskCreated.AQP_SEZIONE_URBANA__c;
            req.foglio = lastTaskCreated.AQP_FOGLIO__c;
            req.particella = lastTaskCreated.AQP_PARTICELLA__c;
            req.sub = lastTaskCreated.AQP_SUB__c;
            req.non_accatastato = lastTaskCreated.AQP_NON_ACCATASTATO__c;
            req.non_accatastabile = lastTaskCreated.AQP_NON_ACCATASTABILE__c;
            req.num_concessione_edilizia = String.valueOf(lastTaskCreated.AQP_Numero_Concessione_Edilizia__c);
            req.tipo_concessione_edilizia = lastTaskCreated.AQP_TIPO_CONCESSIONE_EDILIZIA__c;
            req.data_concessione_edilizia = dateConvertor(lastTaskCreated.AQP_DATA_CONCESSIONE_EDILIZIA__c);
            req.titolo_di_possesso = lastTaskCreated.AQP_TITOLO_DI_POSSESSO__c;
            req.altro_titolo = lastTaskCreated.AQP_ALTRO_TITOLO__c;
            req.data_titolo_possesso = dateConvertor(lastTaskCreated.AQP_DATA_TITOLO_POSSESSO__c);
            req.fonti_idriche_alternative = lastTaskCreated.AQP_FONTI_IDRICHE_ALTERNATIVE__c;
            req.proprieta_del_muro = lastTaskCreated.AQP_PROPRIETA_DEL_MURO__c;
            req.tipo_allacciamento_fogna = lastTaskCreated.AQP_TIPO_ALLACCIAMENTO_FOGNA__c;
            req.numero_autorizzazione_scarico = lastTaskCreated.AQP_NUMERO_AUTORIZZAZIONE_SCARICO__c;
            req.data_autorizzazione_scarico = dateConvertor(lastTaskCreated.AQP_DATA_AUTORIZZAZIONE_SCARICO__c);
            req.settore_industriale = lastTaskCreated.AQP_SETTORE_INDUSTRIALE__c;
            req.num_componenti_rilevati = lastTaskCreated.AQP_NUM_COMPONENTI_RILEVATI__c;
            //req.cod_impianto = lastTaskCreated.AQP_COD_IMPIANTO__c;
            req.autorizzazione_scarico = lastTaskCreated.AQP_AUTORIZZAZIONE_SCARICO__c;
            req.maggiorazione_industriale = lastTaskCreated.AQP_MAGGIORAZIONE_INDUSTRIALE__c;
            req.prescrizioni_requisiti_tecnci = lastTaskCreated.AQP_Prescrizioni_requisiti_tecnici__c;
            req.IdAppuntamentoGeocall = lastTaskCreated.AQP_Id_Appuntamento_Agenda__c;
            req.FirmaPreventivo = lastTaskCreated.AQP_FirmaPreventivo__c;
            req.FirmaContratto = lastTaskCreated.AQP_FirmaContratto__c;
            req.email = lastTaskCreated.AQP_EMAIL__c;
            req.NON_DISALIMENTABILE = lastTaskCreated.AQP_NON_DISALIMENTABILE__c;
            req.causale_esito_sopralluogo = lastTaskCreated.AQP_CAUSALE_ESITO_SOPRALLUOGO__c;
            req.codice_zcoc = lastTaskCreated.AQP_CODICE_ZCOC__c;
            req.contatore = lastTaskCreated.AQP_CONTATORE__c;
            req.data_lettura = lastTaskCreated.AQP_DATA_LETTURA__c;
            req.data_lettura_sostituito = lastTaskCreated.AQP_DATA_LETTURA_SOSTITUITO__c;
            req.esito_geocall = lastTaskCreated.AQP_ESITO_GEOCALL__c;
            req.esito_sap = lastTaskCreated.AQP_ESITO_SAP__c;
            req.id_appuntamento = lastTaskCreated.AQP_Id_Appuntamento_Agenda__c;
            req.latitudine = lastTaskCreated.AQP_LATITUDINE__c;
            req.lettura_contatore = lastTaskCreated.AQP_Lettura_Contatore__c;
            req.lettura_contatore_sostituito = lastTaskCreated.AQP_Lettura_Contatore_Sostituito__c;
            req.codice_magazzino = lastTaskCreated.AQP_CODICE_MAGAZZINO__c;
            req.longitudine = lastTaskCreated.AQP_LONGITUDINE__c;
            req.note_per_il_letturista = lastTaskCreated.AQP_NOTE_PER_IL_LETTURISTA__c;
            req.note_installatore = lastTaskCreated.AQP_NOTE_INSTALLATORE__c;
            req.codice_ca = lastTaskCreated.AQP_CODICE_CA__c;
            req.codice_divisione = lastTaskCreated.AQP_CODICE_DIVISIONE__c;
            req.cod_ubic_app_fogna = lastTaskCreated.AQP_COD_UBIC_APP_FOGNA__c;
            req.id_ubicazione = lastTaskCreated.AQP_ID_UBICAZIONE__c;
            req.data_attivazione_allacciamento = lastTaskCreated.AQP_DATA_ATTIVAZIONE_ALLACCIAMENTO__c;
            req.sequenza_contatori = lastTaskCreated.AQP_SEQUENZA_CONTATORI__c;
            //# Raffaele Granato: Aggiunta campi dopo check con Lucia - 24/10/2023
            req.contatore_aggiuntivo = lastTaskCreated.AQP_Contatore_Aggiuntivo__c;
            req.comune_amministrativo = lastTaskCreated.AQP_COMUNE_AMMINISTRATIVO__c;
            req.Ubicazioni_fogna = lastTaskCreated.AQP_Ubicazione_Fogna_JSON__c != null ? buildUbicazioneImpianto(lastTaskCreated.AQP_Ubicazione_Fogna_JSON__c) : new List<Ubicazione_fogna>();
            return req;
        } catch (Exception e) {
            return null;
        }
    }

    /**
     * Metodo che crea la request per il servizio Offerta-Preventivo
     *
     * @param req Request
     * @param caseInfo Case di Nuovo Allaccio
     *
     * @return `Request`
     */
    public static Request wfSAPOffPrevRequestPreparation(Request req, Case caseInfo) {
        try {
            AQP_Appuntamento__c lastTaskCreated = retrieveLastTaskCreated(caseInfo);
            String riToPass = retrieveRI(lastTaskCreated);
            req.CaseNumber = caseInfo.AQP_TICKET_ID__c;
            //[START-MOD 27/09/2023] - Carmine Calvanese - O'Producer
            if (lastTaskCreated.AQP_ImpiantoFiglio__c) {
                req.cod_ubic_app = caseInfo.AQP_Service_Point__r.AQP_Sede_Allacciamento__c; //Firri - Evo BG-001134
                req.impiantoFiglio = caseInfo.AQP_Service_Point__r.AQP_Codice_Impianto__c;
                //req.cod_impianto = caseInfo.AQP_Service_Point__r?.AQP_Impianto_Padre__r?.AQP_Codice_Impianto__c;
            } else {
                req.cod_ubic_app = lastTaskCreated.AQP_Cod_ubicazione_app__c; //Firri - Evo BG-001134
                req.cod_impianto = lastTaskCreated.AQP_COD_IMPIANTO__c;
            }
            //[END-MOD 27/09/2023] - Carmine Calvanese - O'Producer

            //*[START MOD RM 27/12/2023]  @Author:r.mauriello@almaviva.it @Description: Gestione Nuova Logica Documenti
            //!LOGICA DOCUMENTI OLD DEPRECATA
            /*Map<String, String> mapDocumenti = retrieveChecklistItem(caseInfo);
            String documentiAcquisti = mapDocumenti.get('documentiAcquisti') != '' ? mapDocumenti.get('documentiAcquisti') : null;
            String documentiDaConsegnare = mapDocumenti.get('documentiDaConsegnare') != '' ? mapDocumenti.get('documentiDaConsegnare') : null;
            if (documentiAcquisti != null && lastTaskCreated.AQP_IdDocumentiConsegnati__c != null) {
                req.IdDocumentiConsegnati = documentiAcquisti + lastTaskCreated.AQP_IdDocumentiConsegnati__c;
            } else if (documentiAcquisti != null && lastTaskCreated.AQP_IdDocumentiConsegnati__c == null) {
                req.IdDocumentiConsegnati = documentiAcquisti;
            } else if (lastTaskCreated.AQP_IdDocumentiConsegnati__c != null && documentiAcquisti == null) {
                req.IdDocumentiConsegnati = lastTaskCreated.AQP_IdDocumentiConsegnati__c;
            } else {
                req.IdDocumentiConsegnati = null;
            }*/
            Map<String, String> mapDocumenti = retrieveGeocallChecklist(caseInfo);
            if (mapDocumenti != null) {
                req.IdDocumentiConsegnati = mapDocumenti.containsKey('documentiConsegnati') ? mapDocumenti.get('documentiConsegnati') : null;
                req.IdDocumentiDaConsegnare = mapDocumenti.containsKey('documentiDaConsegnare') ? mapDocumenti.get('documentiDaConsegnare') : null;
            } else {
                req.IdDocumentiConsegnati = null;
                req.IdDocumentiDaConsegnare = null;
            }
            // req.IdDocumentiDaConsegnare = documentiDaConsegnare;
            //*[END MOD RM 27/12/2023] @Author:r.mauriello@almaviva.it @Description: Gestione Nuova Logica Documenti

            req.accessibilita = lastTaskCreated.AQP_ACCESSIBILITA__c;
            req.contatore_ant_successivo = lastTaskCreated.AQP_CONTATORE_ANT_SUCCESSIVO__c;
            req.comune_amministrativo = lastTaskCreated.AQP_COMUNE_AMMINISTRATIVO__c;
            req.tassonomia = caseInfo?.AQP_Processo__c.equalsIgnoreCase(AQP_Constants.NOME_PROCESSO_NUOVO_ALLACCIO) ? 'A' : 'I';
            req.comune_concessione_edilizia = lastTaskCreated.AQP_Comune_Concessione_Edilizia__c;
            req.contatore_aggiuntivo = lastTaskCreated.AQP_Contatore_Aggiuntivo__c;
            req.Business_partner = caseInfo.Account.AQP_Business_Partner__c;
            req.Conto_contrattuale = caseInfo.AQP_BillingAccount__r?.AQP_Conto_Contrattuale__c;
            req.cliente_stagionale = lastTaskCreated.AQP_Cliente_Stagionale__c;
            req.comune_autorizzazione_scarico = lastTaskCreated.AQP_Comune_autorizzazione_scarico__c;
            req.data_ticket_acs = dateConvertor(lastTaskCreated.AQP_Data_ticket_ACS__c);
            req.codice_comune_catastale = lastTaskCreated.AQP_Codice_Comune_Catastale__c;
            req.comune_catastale = lastTaskCreated.AQP_ComuneCatastale__c;
            req.RAG_SOC_INT = lastTaskCreated.AQP_Rag_Soc_Int__c;
            req.tipo_scarico = lastTaskCreated.AQP_Tipo_Scarico__c;
            req.n_moduli_contrattuali = String.valueOf(lastTaskCreated.AQP_N_moduli_contrattuali__c);
            req.tipo_uso = lastTaskCreated.AQP_Tipo_uso__c;
            req.Esito_sopralluogo = lastTaskCreated.AQP_Esito_Sopralluogo__c;
            req.data_esito_sopralluogo = lastTaskCreated.AQP_Data_Esito_Sopralluogo__c;
            req.Atti_utorizzativi = lastTaskCreated.AQP_AttiAutorizzativi__c;
            req.PredisposizioniAggiuntiveNicchiaMultiplo = lastTaskCreated.AQP_Pred_Aggiuntive_Nicchia_Multipli__c;
            req.PredisposizioniAggiuntiveTesto = lastTaskCreated.AQP_Predisposizioni_AggiuntiveTesto__c;
            req.Contratto_obbligatorio = lastTaskCreated.AQP_ContrattoObbligatorio__c;
            req.via4_acqua = lastTaskCreated.AQP_Via4_acqua__c;
            req.via_acqua = lastTaskCreated.AQP_Via_acqua__c;
            req.civico_acqua = lastTaskCreated.AQP_Civico_acqua__c;
            req.sottocivico_acqua = lastTaskCreated.AQP_Sottocivico_acqua__c;
            req.latitudine_acqua = lastTaskCreated.AQP_Latitudine_acqua__c;
            req.longitudine_acqua = lastTaskCreated.AQP_longitudine_acqua__c;
            req.da_ubicare_acqua = lastTaskCreated.AQP_da_ubicare_acqua__c;
            req.causale_esenzione = lastTaskCreated.AQP_Causale_Esenzione__c;
            req.data_fine_contratto = lastTaskCreated.AQP_DATA_FINE_CONTRATTO__c;
            req.contratto_da_sub_inn = lastTaskCreated.AQP_ImpiantoFiglio__c ? lastTaskCreated.AQP_CONTRATTO_DA_SUB_INN__c : null;
            req.TIPO_LAVORO_FOGNA = lastTaskCreated.AQP_TIPO_LAVORO_FOGNA__c;
            req.TIPO_LAVORO_IDRICO = lastTaskCreated.AQP_TIPO_LAVORO_IDRICO__c;
            req.analisi_di_laboratorio = lastTaskCreated.AQP_Analisi_di_laboratorio__c;
            req.tipo_servizio = lastTaskCreated.AQP_Tipo_Servizio__c;
            req.Tipo_edificio = lastTaskCreated.AQP_Tipo_Edificio__c;
            req.totale_preventivo = lastTaskCreated.AQP_Totale_preventivo__c;
            req.adeguamento_calibro = lastTaskCreated.AQP_Adeguamento_calibro__c;
            req.numero_preventivo = lastTaskCreated.AQP_Numero_Preventivo__c;
            req.TEL_INT = lastTaskCreated.AQP_Tel_Int__c;
            req.TEL_2_INT = lastTaskCreated.AQP_Tel_2_Int__c;
            req.SOTTOCIVICO_INT = lastTaskCreated.AQP_Sottocivico_Intestatario__c;
            req.NOME_INT = lastTaskCreated.AQP_Nome_Int__c;
            req.NAZIONE_INT = lastTaskCreated.AQP_Nazione_Int__c;
            req.INDIRIZZO_INT = lastTaskCreated.AQP_Indirizzo_Int__c;
            req.COMUNE_INT = lastTaskCreated.AQP_Comune_Int__c;
            req.COGNOME_INT = lastTaskCreated.AQP_Cognome_Int__c;
            req.CIVICO_INT = lastTaskCreated.AQP_Civico_Int__c;
            req.CAP_INT = lastTaskCreated.AQP_CAP_int__c;
            req.trasformazione = lastTaskCreated.AQP_Trasformazione__c;
            req.tipo_impianto = lastTaskCreated.AQP_Tipo_impianto__c;
            req.contatore_da_sub_inn = lastTaskCreated.AQP_CONTATORE_DA_SUB_INN__c;
            req.proiezione_mt_idrico = lastTaskCreated.AQP_proiezione_mt_idrico__c;
            req.collocazione_contatore = lastTaskCreated.AQP_collocazione_contatore__c;
            req.latitudine_acqua = lastTaskCreated.AQP_Latitudine_acqua__c;
            req.longitudine_acqua = lastTaskCreated.AQP_longitudine_acqua__c;
            req.da_ubicare_acqua = lastTaskCreated.AQP_da_ubicare_acqua__c;
            req.maggiorazioni_viabilita = lastTaskCreated.AQP_Maggiorazioni_viabilit__c;
            req.oneri_comunali = lastTaskCreated.AQP_Oneri_Comunali__c;
            req.civico_edificio = lastTaskCreated.AQP_Civico_edificio__c;
            req.sottocivico_edificio = lastTaskCreated.AQP_Sottocivico_edificio__c;
            req.via4_edificio = lastTaskCreated.AQP_Via4_edificio__c;
            req.via_edificio = lastTaskCreated.AQP_Via_edificio__c;
            req.civico_acqua = lastTaskCreated.AQP_Civico_acqua__c;
            req.sottocivico_acqua = lastTaskCreated.AQP_Sottocivico_acqua__c;
            req.latitudine_acqua = lastTaskCreated.AQP_Latitudine_acqua__c;
            req.longitudine_acqua = lastTaskCreated.AQP_longitudine_acqua__c;
            //# Raffaele Granato: Aggiunta campi dopo check con Lucia - 24/10/2023
            req.sezione_urbana = lastTaskCreated.AQP_SEZIONE_URBANA__c;
            req.foglio = lastTaskCreated.AQP_FOGLIO__c;
            req.particella = lastTaskCreated.AQP_PARTICELLA__c;
            req.sub = lastTaskCreated.AQP_SUB__c;
            req.non_accatastato = lastTaskCreated.AQP_NON_ACCATASTATO__c;
            req.non_accatastabile = lastTaskCreated.AQP_NON_ACCATASTABILE__c;
            req.num_concessione_edilizia = String.valueOf(lastTaskCreated.AQP_Numero_Concessione_Edilizia__c);
            req.tipo_concessione_edilizia = lastTaskCreated.AQP_TIPO_CONCESSIONE_EDILIZIA__c;
            req.data_concessione_edilizia = dateConvertor(lastTaskCreated.AQP_DATA_CONCESSIONE_EDILIZIA__c);
            req.titolo_di_possesso = lastTaskCreated.AQP_TITOLO_DI_POSSESSO__c;
            req.altro_titolo = lastTaskCreated.AQP_ALTRO_TITOLO__c;
            req.data_titolo_possesso = dateConvertor(lastTaskCreated.AQP_DATA_TITOLO_POSSESSO__c);
            req.fonti_idriche_alternative = lastTaskCreated.AQP_FONTI_IDRICHE_ALTERNATIVE__c;
            req.proprieta_del_muro = lastTaskCreated.AQP_PROPRIETA_DEL_MURO__c;
            req.tipo_allacciamento_fogna = lastTaskCreated.AQP_TIPO_ALLACCIAMENTO_FOGNA__c;
            req.numero_autorizzazione_scarico = lastTaskCreated.AQP_NUMERO_AUTORIZZAZIONE_SCARICO__c;
            req.data_autorizzazione_scarico = dateConvertor(lastTaskCreated.AQP_DATA_AUTORIZZAZIONE_SCARICO__c);
            req.settore_industriale = lastTaskCreated.AQP_SETTORE_INDUSTRIALE__c;
            req.num_componenti_rilevati = lastTaskCreated.AQP_NUM_COMPONENTI_RILEVATI__c;
            //            req.cod_impianto = lastTaskCreated.AQP_COD_IMPIANTO__c;
            req.autorizzazione_scarico = lastTaskCreated.AQP_AUTORIZZAZIONE_SCARICO__c;
            req.maggiorazione_industriale = lastTaskCreated.AQP_MAGGIORAZIONE_INDUSTRIALE__c;
            req.prescrizioni_requisiti_tecnci = lastTaskCreated.AQP_Prescrizioni_requisiti_tecnici__c;
            req.IdAppuntamentoGeocall = lastTaskCreated.AQP_Id_Appuntamento_Agenda__c;
            req.FirmaPreventivo = lastTaskCreated.AQP_FirmaPreventivo__c;
            req.FirmaContratto = lastTaskCreated.AQP_FirmaContratto__c;
            req.email = lastTaskCreated.AQP_EMAIL__c;
            req.NON_DISALIMENTABILE = lastTaskCreated.AQP_NON_DISALIMENTABILE__c;
            req.causale_esito_sopralluogo = lastTaskCreated.AQP_CAUSALE_ESITO_SOPRALLUOGO__c;
            req.codice_zcoc = lastTaskCreated.AQP_CODICE_ZCOC__c;
            req.contatore = lastTaskCreated.AQP_CONTATORE__c;
            req.data_lettura = lastTaskCreated.AQP_DATA_LETTURA__c;
            req.data_lettura_sostituito = lastTaskCreated.AQP_DATA_LETTURA_SOSTITUITO__c;
            req.esito_geocall = lastTaskCreated.AQP_ESITO_GEOCALL__c;
            req.esito_sap = lastTaskCreated.AQP_ESITO_SAP__c;
            req.id_appuntamento = lastTaskCreated.AQP_Id_Appuntamento_Agenda__c;
            req.latitudine = lastTaskCreated.AQP_LATITUDINE__c;
            req.lettura_contatore = lastTaskCreated.AQP_Lettura_Contatore__c;
            req.lettura_contatore_sostituito = lastTaskCreated.AQP_Lettura_Contatore_Sostituito__c;
            req.codice_magazzino = lastTaskCreated.AQP_CODICE_MAGAZZINO__c;
            req.longitudine = lastTaskCreated.AQP_LONGITUDINE__c;
            req.note_per_il_letturista = lastTaskCreated.AQP_NOTE_PER_IL_LETTURISTA__c;
            req.note_installatore = lastTaskCreated.AQP_NOTE_INSTALLATORE__c;
            req.codice_ca = lastTaskCreated.AQP_CODICE_CA__c;
            req.codice_divisione = lastTaskCreated.AQP_CODICE_DIVISIONE__c;
            req.cod_ubic_app_fogna = lastTaskCreated.AQP_COD_UBIC_APP_FOGNA__c;
            req.id_ubicazione = lastTaskCreated.AQP_ID_UBICAZIONE__c;
            req.data_attivazione_allacciamento = lastTaskCreated.AQP_DATA_ATTIVAZIONE_ALLACCIAMENTO__c;
            req.sequenza_contatori = lastTaskCreated.AQP_SEQUENZA_CONTATORI__c;
            //req.via_edificio='075012045240';
            req.via_edificio = lastTaskCreated.AQP_VIA_EDIFICIO__c;
            req.ModPagamento = lastTaskCreated?.AQP_MODALITA_DI_PAGAMENTO__c;
            req.Info_BP_privacy = riToPass;

            //# Raffaele Granato: Aggiunta campi dopo check con Lucia - 24/10/2023
            req.Ubicazioni_fogna = lastTaskCreated.AQP_Ubicazione_Fogna_JSON__c != null ? buildUbicazioneImpianto(lastTaskCreated.AQP_Ubicazione_Fogna_JSON__c) : new List<Ubicazione_fogna>();
            return req;
        } catch (Exception e) {
            return null;
        }
    }

    /**
     * Metodo che crea la request per il servizio di Nuovo Contratto
     *
     * @param req Request
     * @param caseInfo Case di Nuovo Contratto
     *
     * @return `Request`
     */
    public static requestInst wfSapContrattoRequestPreparation(requestInst req, Case caseInfo) {
        try {
            AQP_Appuntamento__c lastTaskCreated = retrieveLastTaskCreated(caseInfo);

            req.accessibilita = lastTaskCreated.AQP_ACCESSIBILITA__c;
            req.causale_esito_sopralluogo = lastTaskCreated.AQP_CAUSALE_ESITO_SOPRALLUOGO__c;
            req.civico_acqua = lastTaskCreated.AQP_Civico_acqua__c;
            req.civico_edificio = lastTaskCreated.AQP_Civico_edificio__c;
            req.cod_impianto = caseInfo.AQP_Service_Point__r?.vlocity_cmt__ServicePointNumber__c;
            req.cod_impianto_padre = caseInfo.AQP_Service_Point__r.AQP_Impianto_Padre__r?.vlocity_cmt__ServicePointNumber__c;
            req.cod_ubic_app = lastTaskCreated.AQP_Cod_ubicazione_app__c;
            req.codice_ca = lastTaskCreated.AQP_CODICE_CA__c;
            req.codice_divisione = lastTaskCreated.AQP_CODICE_DIVISIONE__c;
            req.codice_magazzino = lastTaskCreated.AQP_CODICE_MAGAZZINO__c;
            req.contatore_da_sub_inn = lastTaskCreated.AQP_CONTATORE_DA_SUB_INN__c;
            req.codice_zcoc = lastTaskCreated.AQP_CODICE_ZCOC__c;
            req.collocazione_contatore = lastTaskCreated.AQP_collocazione_contatore__c;
            req.contatore = lastTaskCreated.AQP_CONTATORE__c;
            req.contatore_ant_successivo = lastTaskCreated.AQP_CONTATORE_ANT_SUCCESSIVO__c;
            req.data_lettura = lastTaskCreated.AQP_DATA_LETTURA__c;
            req.data_lettura_sostituito = lastTaskCreated.AQP_DATA_LETTURA_SOSTITUITO__c;
            req.esito_geocall = lastTaskCreated.AQP_Esito_Appuntamento__c;
            req.esito_sap = lastTaskCreated.AQP_ESITO_SAP__c;
            req.id_appuntamento = lastTaskCreated.AQP_Id_Appuntamento_Agenda__c;
            if(caseInfo.ParentId!=null && caseInfo.RecordTypeId == AQP_Constants.NUOVO_CONTRATTO_RECORDTYPEID && caseInfo.Status!=AQP_Constants.CASE_STATO_CHIUSO && caseInfo.AQP_Migrato__c == true && caseInfo.Parent.RecordTypeId == AQP_Constants.NUOVO_ALLACCIO_MIGRATO_RECORDTYPEID && caseInfo.Parent.Status==AQP_Constants.CASE_STATO_CHIUSO && caseInfo.Parent.AQP_Migrato__c == true){
                req.id_ticket = caseInfo.Parent.AQP_TICKET_ID__c;
            }else{
                req.id_ticket = caseInfo.AQP_TICKET_ID__c;
            }
            req.Id_ticket_allaccio = caseInfo.Parent.AQP_TICKET_ID__c;
            req.latitudine = caseInfo.AQP_Service_Point__r?.AQP_Latitiudine__c;
            req.latitudine_acqua = lastTaskCreated.AQP_Latitudine_acqua__c;
            req.lettura_contatore = lastTaskCreated.AQP_Lettura_Contatore__c == null ? null : Decimal.valueOf(lastTaskCreated.AQP_Lettura_Contatore__c);
            req.lettura_contatore_sostituito = lastTaskCreated.AQP_Lettura_Contatore_Sostituito__c == null ? null : Decimal.valueOf(lastTaskCreated.AQP_Lettura_Contatore_Sostituito__c);
            req.longitudine = caseInfo.AQP_Service_Point__r?.AQP_Longitudine__c;
            req.longitudine_acqua = lastTaskCreated.AQP_longitudine_acqua__c;
            req.note_installatore = lastTaskCreated.AQP_NOTE_INSTALLATORE__c;
            req.note_per_il_letturista = lastTaskCreated.AQP_NOTE_PER_IL_LETTURISTA__c;
            req.proiezione_mt_idrico = lastTaskCreated.AQP_proiezione_mt_idrico__c;
            req.sequenza_contatori = lastTaskCreated.AQP_SEQUENZA_CONTATORI__c;
            req.sottocivico_acqua = lastTaskCreated.AQP_Sottocivico_acqua__c;
            req.sottocivico_edificio = lastTaskCreated.AQP_Sottocivico_edificio__c;
            req.tipo_servizio = lastTaskCreated.AQP_Tipo_Servizio__c;
            req.via_acqua = lastTaskCreated.AQP_Via_acqua__c;
            req.via_edificio = lastTaskCreated.AQP_Via_edificio__c;
            req.via4_acqua = lastTaskCreated.AQP_Via4_acqua__c;
            req.via4_edificio = lastTaskCreated.AQP_Via4_edificio__c;

            req.Ubicazioni_fogna = new List<Ubicazione_fogna>();

            /*   if(caseInfo.AQP_Processo__c != AQP_Constants.NOME_PROCESSO_NUOVO_CONTRATTO){
                //            Ubicazione_fogna fogna = new Ubicazione_fogna();
                
                List<AQP_Ubicazione_Impianto__c> lstUbiFogna = [SELECT id , AQP_Appuntamento__c, AQP_Longitutine__c, AQP_Latitudine__c, 
                                                                AQP_Data_Attivazione_Allacciamento__c,AQP_Id_Ubicazione__c,
                                                                AQP_Cod_Ubic_App_Fogna__c
                                                                FROM AQP_Ubicazione_Impianto__c 
                                                                WHERE AQP_Appuntamento__c = :req.id_appuntamento]; 
                for (AQP_Ubicazione_Impianto__c ubi : lstUbiFogna) {
                    Ubicazione_fogna fogna = new Ubicazione_fogna();
                    fogna.id_ubicazione = ubi.AQP_Id_Ubicazione__c;
                    fogna.cod_ubic_app_fogna = ubi.AQP_Cod_Ubic_App_Fogna__c;
                    fogna.longitudine = ubi.AQP_Longitutine__c;
                    fogna.latitudine = ubi.AQP_Latitudine__c;
                    fogna.data_attivazione_allacciamento = ubi.AQP_Data_Attivazione_Allacciamento__c;
                    req.Ubicazioni_fogna.add(fogna);
                }
            }else{*/
            List<AQP_Ubicazione_Impianto__c> dettagliFogne = AQP_ApexCondizioni.getUbicazioniImpiantoDaEsitoAppuntamento(lastTaskCreated.AQP_Request__c);

            for (AQP_Ubicazione_Impianto__c ubi : dettagliFogne) {
                if (ubi.AQP_Tipo_Impianto__c == 'Fognante') {
                    Ubicazione_fogna fogna = new Ubicazione_fogna();
                    fogna.cod_ubic_app_fogna = ubi.AQP_cod_ubicazione_apparecchiatura_SAP__c;
                    fogna.data_attivazione_allacciamento = lastTaskCreated.AQP_DATA_ATTIVAZIONE_ALLACCIAMENTO__c;
                    fogna.id_ubicazione = ubi.AQP_Id_Ubicazione__c; //Inserito valore random per richiesta SAP
                    /* Commentato poichè al momento l'associazione cod_ubic_app_fogna e recoordUbicazione è randomica
                        fogna.longitudine = ubi.AQP_Longitutine__c;
                        fogna.latitudine = ubi.AQP_Latitudine__c;
;
                        */
                    req.Ubicazioni_fogna.add(fogna);
                }
            }

            // }

            return req;
        } catch (Exception ex) {
            return null;
        }
    }

    /**
     * Recupero dell'ultimo Task Esito GeoCall creato
     *
     * @param caseInfo Case di Nuovo Allaccio
     *
     * @return `AQP_Appuntamento__c`
     */
    public static AQP_Appuntamento__c retrieveLastTaskCreated(Case caseInfo) {
        List<AQP_Appuntamento__c> taskEsitiGeoCall = [
            SELECT
                Id,
                Name,
                AQP_IdCallout__c,
                AQP_Causale__c,
                AQP_TipoLavoro__c,
                AQP_Request__c,
                AQP_Case__c,
                AQP_Configurazione_Esito_GeoCall__c,
                AQP_TITOLO_DI_POSSESSO__c,
                AQP_ALTRO_TITOLO__c,
                AQP_TIPO_CONCESSIONE_EDILIZIA__c,
                AQP_Numero_Concessione_Edilizia__c,
                AQP_COMUNE_CONCESSIONE_EDILIZIA__c,
                AQP_FONTI_IDRICHE_ALTERNATIVE__c,
                AQP_PROPRIETA_DEL_MURO__c,
                AQP_AUTORIZZAZIONE_SCARICO__c,
                AQP_COMUNE_AUTORIZZAZIONE_SCARICO__c,
                AQP_SEZIONE_URBANA__c,
                AQP_FOGLIO__c,
                AQP_PARTICELLA__c,
                AQP_SUB__c,
                AQP_NON_ACCATASTATO__c,
                AQP_NON_ACCATASTABILE__c,
                AQP_QUALITA__c,
                AQP_COMUNICAZIONE__c,
                AQP_Societa_terzi__c,
                AQP_IdDocumentiConsegnati__c,
                AQP_ContrattoObbligatorio__c,
                AQP_AttiAutorizzativi__c,
                AQP_Predisposizioni_AggiuntiveTesto__c,
                AQP_Pred_Aggiuntive_Nicchia_Multipli__c,
                AQP_Id_Appuntamento_Agenda__c,
                AQP_Causale_Esito_Appuntamento__c,
                AQP_Esito_Appuntamento__c,
                AQP_TIPO_EDIFICIO__c,
                AQP_ModPagamento__c,
                AQP_ComuneCatastale__c,
                AQP_COMUNE_CATASTALE__c,
                AQP_CODICE_COMUNE_CATASTALE__c,
                AQP_ESITO_SOPRALLUOGO__c,
                AQP_TIPO_ALLACCIAMENTO_FOGNA__c,
                AQP_DATA_ESITO_SOPRALLUOGO__c,
                AQP_CLIENTE_STAGIONALE__c,
                AQP_TIPO_SCARICO__c,
                AQP_SETTORE_INDUSTRIALE__c,
                AQP_TIPO_SERVIZIO__c,
                AQP_VIA_EDIFICIO__c,
                AQP_VIA4_EDIFICIO__c,
                AQP_CIVICO_EDIFICIO__c,
                AQP_SOTTOCIVICO_EDIFICIO__c,
                AQP_COD_IMPIANTO__c,
                AQP_TASSONOMIA__c,
                AQP_NUMERO_PREVENTIVO__c,
                AQP_ANALISI_DI_LABORATORIO__c,
                AQP_CONTATORE_AGGIUNTIVO__c,
                AQP_MAGGIORAZIONE_INDUSTRIALE__c,
                AQP_ADEGUAMENTO_CALIBRO__c,
                AQP_Maggiorazioni_viabilit__c,
                AQP_ONERI_COMUNALI__c,
                AQP_Prescrizioni_requisiti_tecnici__c,
                AQP_TRASFORMAZIONE__c,
                AQP_TIPO_IMPIANTO__c,
                AQP_TIPO_USO__c,
                AQP_VIA_ACQUA__c,
                AQP_VIA4_ACQUA__c,
                AQP_CIVICO_ACQUA__c,
                AQP_SOTTOCIVICO_ACQUA__c,
                AQP_Cod_ubicazione_app__c,
                AQP_PROIEZIONE_MT_IDRICO__c,
                AQP_COLLOCAZIONE_CONTATORE__c,
                AQP_LATITUDINE_ACQUA__c,
                AQP_LONGITUDINE_ACQUA__c,
                AQP_DA_UBICARE_ACQUA__c,
                AQP_TEL_INT__c,
                AQP_TEL_2_INT__c,
                AQP_Sottocivico_Intestatario__c,
                AQP_RAG_SOC_INT__c,
                AQP_NOME_INT__c,
                AQP_NAZIONE_INT__c,
                AQP_INDIRIZZO_INT__c,
                AQP_COMUNE_INT__c,
                AQP_COGNOME_INT__c,
                AQP_CIVICO_INT__c,
                AQP_CAP_INT__c,
                AQP_Ubicazione_Fogna_JSON__c,
                AQP_CONTRATTO_DA_SUB_INN__c,
                AQP_CAUSALE_ESENZIONE__c,
                AQP_Changes__c,
                AQP_ACCESSIBILITA__c,
                AQP_ACQUISISCE_FIRMA__c,
                AQP_ANNOTAZ_TECNICO_REALIZZATIVE__c,
                AQP_ANOMALIE_CONT_SOST__c,
                AQP_ATTI_AUTORIZZATIVI__c,
                AQP_AUTORIZZAZIONI__c,
                AQP_CAMPOMODIFICATO__c,
                AQP_CAP_RECAPITO_BOLLETTA__c,
                AQP_CARATTERISTICHE_LUOGO__c,
                AQP_CASELLA_RECAPITO_BOLLETTA__c,
                AQP_CAUSALE_ANNULLAMENTO__c,
                AQP_CAUSALE_ATTIVAZIONE_POZZETTO__c,
                AQP_CAUSALE_ATTIVITA__c,
                AQP_CAUSALE_ESITO_SOPRALLUOGO__c,
                AQP_CAUSALE_NON_DISALIMENTABILITA__c,
                AQP_CAUS_NON_FATTIBILITA__c,
                AQP_CIVICO_FOGNA__c,
                AQP_CIVICO_RECAPITO_BOLLETTA__c,
                AQP_CLASSIFICAZIONE_FISCALE__c,
                AQP_CLIENTE_ACCETTA_PREVENTIVO__c,
                AQP_CLIENTE_PRESENTE__c,
                AQP_CODICE_BP__c,
                AQP_CODICE_CA__c,
                AQP_CODICE_DIVISIONE__c,
                AQP_CODICE_MAGAZZINO__c,
                AQP_CODICE_SIGILLO__c,
                AQP_CODICE_ZCOC__c,
                AQP_CODICE_ZONA__c,
                AQP_COD_FISCALE_RICH__c,
                AQP_COD_FISCALE__c,
                AQP_COD_IMPIANTO_PADRE__c,
                AQP_COD_UBIC_APP_FOGNA__c,
                AQP_COD_UBIC_APP__c,
                AQP_COGNOME_OPERATORE_ASSEGNATARIO__c,
                AQP_COGNOME_OPERATORE_ESITO__c,
                AQP_COGNOME_RICHIEDENTE__c,
                AQP_COMUNE_AMMINISTRATIVO__c,
                AQP_COMUNE_RECAPITO_BOLLETTA__c,
                AQP_CONSENSO_ANTICIPO_PRESTAZIONE__c,
                AQP_CONSORTILE__c,
                AQP_CONTATORE_ANT_SUCCESSIVO__c,
                AQP_CONTATORE_DA_SUB_INN__c,
                AQP_CONTATORE_PADRE__c,
                AQP_CONTATORE_SOSTITUITO__c,
                AQP_CONTATORE__c,
                AQP_CON_PRESENZA_CLIENTE__c,
                AQP_CON_SOPRALLUOGO__c,
                AQP_CausaleEsitoAppuntamento__c,
                AQP_ClientePresente__c,
                AQP_DATASTAMP__c,
                AQP_DATA_APPUNTAMENTO__c,
                AQP_DATA_ATTIVAZIONE_ALLACCIAMENTO__c,
                AQP_DATA_CONSEGNA__c,
                AQP_DATA_DI_NASCITA_PERSONA_FISICA__c,
                AQP_DATA_ESECUZIONE_APPUNTAMENTO__c,
                AQP_DATA_FINE_CONTRATTO__c,
                AQP_DATA_INIZIO_PRESTAZIONE__c,
                AQP_DATA_INSERIMENTO_APP__c,
                AQP_DATA_LETTURA_CONT_PADRE__c,
                AQP_DATA_LETTURA_SOSTITUITO__c,
                AQP_DATA_LETTURA__c,
                AQP_DATA_PREVENTIVO__c,
                AQP_DATA_RICEZIONE_DISDETTA__c,
                AQP_DATA_RICEZIONE_RICHIESTA__c,
                AQP_DATA_SBLOCCO_PRESTAZIONE__c,
                AQP_DATA_SOTTOSCRIZIONE__c,
                AQP_DATA_TICKET_SOL__c,
                AQP_DA_UBICARE_FOGNA__c,
                AQP_DENOM_RECAPITO_BOLLETTA__c,
                AQP_DETTAGLIO_TICKET_ACS__c,
                AQP_DOCUMENTI_ACS__c,
                AQP_DOCUMENTI_SAP__c,
                AQP_DOC_NON_VINCOLANTE_X_ALLACCIO__c,
                AQP_DOC_VINCOLANTE_X_ALLACCIO__c,
                AQP_DataEsecuzioneAppuntamento__c,
                AQP_EFFETTUA_SOPRALLUOGO__c,
                AQP_EMAIL_PEC__c,
                AQP_EMAIL__c,
                AQP_ESITATO_WS__c,
                AQP_ESITO_GEOCALL__c,
                AQP_ESITO_SAP__c,
                AQP_EffettuaSopralluogo__c,
                AQP_EsitoAppuntamento__c,
                AQP_EsitoSAP__c,
                AQP_Esito__c,
                AQP_FASCIA_A__c,
                AQP_FASCIA_DA__c,
                AQP_FLAG_PERSONALIZZATO__c,
                AQP_FOGNANTE_DEPURATIVA__c,
                AQP_FOGNA_CONSORTILE__c,
                AQP_FUORI_DA_CONVENZIONE_ATO__c,
                AQP_ID_APPUNTAMENTO__c,
                AQP_ID_TICKET_ACS__c,
                AQP_ID_TICKET_SOL__c,
                AQP_ID_UBICAZIONE__c,
                AQP_IMPMULTIPLO_DA_REALIZZARE__c,
                AQP_IMPMULTIPLO_ESISTENTE__c,
                AQP_INDIRIZZO_RECAPITO_BOLLETTA__c,
                AQP_INTESTATARIO_DELEGATO__c,
                AQP_IdAppuntamentoAgenda__c,
                AQP_IdTicketOriginario__c,
                AQP_LATITUDINEBOOKING__c,
                AQP_LATITUDINE_INIZIO_PRESTAZIONE__c,
                AQP_LATITUDINE__c,
                AQP_LONGITUDINEBOOKING__c,
                AQP_LONGITUDINE_INIZIO_PRESTAZIONE__c,
                AQP_LONGITUDINE__c,
                AQP_LUOGO_NASCITA__c,
                AQP_LUOGO_REGISTRAZIONE_IMPRESA__c,
                AQP_MAGGIORAZIONI_VIABILITA__c,
                AQP_MANOMISSIONE_SEDE_STRADALE__c,
                AQP_MAT__c,
                AQP_MODALITA_DI_PAGAMENTO__c,
                AQP_MODIFICATI_DATI_IN_CAMPO__c,
                AQP_MULTIPLO_DA_ATTIVARE__c,
                AQP_MULTIPLO_PUNTI_TOTALI__c,
                AQP_MULTIPLO__c,
                AQP_NECESSITA_BON_SOSTITUZIONE__c,
                AQP_NOLO_CONTATORE__c,
                AQP_NOME_OPERATORE_ASSEGNATARIO__c,
                AQP_NOME_OPERATORE_ESITO__c,
                AQP_NOME_RICHIEDENTE__c,
                AQP_NOME_SQUADRA__c,
                AQP_NON_DISALIMENTABILE__c,
                AQP_NON_FATTIBILITA_ALLACCIAMENTO__c,
                AQP_NOTE_ABITATO__c,
                AQP_NOTE_INSTALLATORE__c,
                AQP_NOTE_PER_IL_LETTURISTA__c,
                AQP_NUMERO_DI_REGISTRO_IMPRESA__c,
                AQP_NUM_COMPONENTI_RILEVATI__c,
                AQP_NUM_CONCESSIONE_EDILIZIA__c,
                AQP_N_MODULI_RILEVATI__c,
                AQP_ORA_ESITO__c,
                AQP_ORA_INIZIO_PRESTAZIONE__c,
                AQP_ORA_RICEZIONE_DISDETTA__c,
                AQP_ORA_RICEZIONE_RICHIESTA__c,
                AQP_ORA_SBLOCCO_PRESTAZIONE__c,
                AQP_PAVIMENTAZIONE_STRADALE__c,
                AQP_PERSONA_FISICA_GIURIDICA__c,
                AQP_PERTINENZA_REALIZZ_IMPIANTI__c,
                AQP_PIANO_TUTELA_DELLE_ACQUE__c,
                AQP_PREDISP_NICCHIA_MULTIPLO__c,
                AQP_PRESCRIZIONI_REQUISITI_TECNCI__c,
                AQP_PRESCRIZIONI_TECNICHE__c,
                AQP_PRESENZE_STABILI__c,
                AQP_PRESSO_RECAPITO_BOLLETTA__c,
                AQP_PRIMA_DATA_PROPOSTA__c,
                AQP_PRIVATO_ORGANIZZAZIONE__c,
                AQP_PROIEZIONE_MT_FOGNA__c,
                AQP_PROVINCIA_RECAPITO_BOLLETTA__c,
                AQP_P_IVA__c,
                AQP_PredisposizioniAggiuntiveTesto__c,
                AQP_RIPRISTINO_FOGNA_ESISTENTE__c,
                AQP_RIPRISTINO_IDRICO_ESISTENTE__c,
                AQP_RITARDO_CAUSA_CLIENTE__c,
                AQP_SEQUENZA_CONTATORI__c,
                AQP_SESSO__c,
                AQP_SMS__c,
                AQP_SOCIETA_TERZE__c,
                AQP_SOTTOCIVICO_FOGNA__c,
                AQP_SOTTOCIVICO_INT__c,
                AQP_SOTTOCIVICO_RECAPITO_BOLLETTA__c,
                AQP_STAMPA_CONSEGNACONTRATTO__c,
                AQP_STATO_APPUNTAMENTO__c,
                AQP_TEL_RICHIEDENTE__c,
                AQP_TICKET_IMPIANTO_PADRE__c,
                AQP_TIPOLOGIA_CONTRATTO__c,
                AQP_TIPO_ALLACCIO_DA_REALIZZARE__c,
                AQP_TIPO_LAVORO_FOGNA__c,
                AQP_TIPO_LAVORO_IDRICO__c,
                AQP_TIPO_LETTURA_SUB__c,
                AQP_TIPO_LETTURA__c,
                AQP_UNITA_MODULO_CONTRATTUALE__c,
                AQP_UbicazioniFogna__c,
                AQP_VIA4_FOGNA__c,
                AQP_VIA_FOGNA__c,
                AQP_COMPONENTI_NUCLEO__c,
                AQP_DATA_AUTORIZZAZIONE_SCARICO__c,
                AQP_DATA_CONCESSIONE_EDILIZIA__c,
                AQP_DATA_TICKET_ACS__c,
                AQP_DATA_TITOLO_POSSESSO__c,
                    AQP_NUMERO_AUTORIZZAZIONE_SCARICO__c,
                AQP_N_MODULI_CONTRATTUALI__c,
                AQP_TOTALE_PREVENTIVO__c,
                AQP_ImpiantoFiglio__c,
                AQP_Lettura_Contatore_Sostituito__c,
                AQP_Lettura_Contatore_Padre__c,
                AQP_Lettura_Contatore__c,
                AQP_Appuntamento__c,
                AQP_DocVincolante__c,
                AQP_FirmaContratto__c,
                AQP_FirmaPreventivo__c,
                AQP_ModificaTipoImpianto__c
            FROM AQP_Appuntamento__c
            WHERE AQP_Case__c = :caseInfo.Id AND AQP_Stato__c != 'ANNULLATO' AND AQP_Stato__c != 'ATTIVITA ANNULLATA'
            ORDER BY CreatedDate DESC
            LIMIT 1
        ];

        return taskEsitiGeoCall.isEmpty() ? new AQP_Appuntamento__c() : taskEsitiGeoCall.get(0);
    }

    //[START MOD CC 07/11/2023] @Author: Carmine Calvanese @Description:Metodo Per la conversione della data in stringa yyyy-mm-dd
    public static String dateConvertor(Date input) {
        String dateConverted;
        if (input != null) {
            DateTime inp = input;
            dateConverted = inp.formatGmt('yyyy-MM-dd');
        }

        return dateConverted;
    }
    //[END MOD CC 07/11/2023] @Author: Carmine Calvanese @Description:Metodo Per la conversione della data in stringa yyyy-mm-dd

    //[START MOD RM 27/12/2023]  @Author:r.mauriello@almaviva.it @Description:Recupero documenti consegnati/da consegnare da GeoCall
    //Non prendiamo più il valore dagli item checklist ma da quello comunicato da geocall sull'oggetto Appuntamento
    public static Map<String, String> retrieveGeocallChecklist(Case caseInfo) {
        //TODO Capire quale è appuntamento esito geocall
        List<AQP_Appuntamento__c> appGeoList = [
            SELECT id, AQP_IdDocumentiConsegnati__c, AQP_Case__c
            FROM AQP_Appuntamento__c
            WHERE AQP_Case__c = :caseInfo.Id AND AQP_IdDocumentiConsegnati__c!=NULL
            ORDER BY createdDate DESC
            LIMIT 1
        ];

        //Formato Substring DocConsegnati:01;03;04_DocDaConsegnare:02;07 -- Come fare check se formato ricevuto non corretto?

        if (!appGeoList.isEmpty() && String.isNotBlank(appGeoList[0].AQP_IdDocumentiConsegnati__c)) {
            String idDocumentiConsegnati = appGeoList[0].AQP_IdDocumentiConsegnati__c;
            List<String> listaDocumenti = idDocumentiConsegnati.split('_');
            system.debug('ListaDoc: ' + listaDocumenti);
            String documentiConsegnati = listaDocumenti[0].remove('DocConsegnati:');
            String documentiDaConsegnare = listaDocumenti[1].remove('DocDaConsegnare:');
            return new Map<String, String>{ 'documentiConsegnati' => documentiConsegnati, 'documentiDaConsegnare' => documentiDaConsegnare };
        }
        return null;
    }

    /**
     * Recupero del valore AQP_RI__c dal Custom Metadata AQP_Rilascio_Info__mdt
     *
     * @param lastTaskCreated Task Esito GeoCall
     *
     * @return `String`
     */
    public static String retrieveRI(AQP_Appuntamento__c lastTaskCreated) {
        // String RIToPass;
        // Map<String, AQP_Rilascio_Info__mdt> mcsRilasciMap = AQP_Rilascio_Info__mdt.getAll();
        // for (String s : mcsRilasciMap.keySet()) {
        //     if (
        //         mcsRilasciMap.get(s).AQP_Qualita__c == lastTaskCreated.AQP_Qualita__c &&
        //         mcsRilasciMap.get(s).AQP_Comunicazione__c == lastTaskCreated.AQP_Comunicazione__c &&
        //         mcsRilasciMap.get(s).AQP_Societa_terzi__c == lastTaskCreated.AQP_Societa_terzi__c
        //     ) {
        //         RIToPass = mcsRilasciMap.get(s).AQP_RI__c;
        //     }
        // }
        List<AQP_Rilascio_Info__mdt> rilacioInfo = [
            SELECT AQP_RI__c
            FROM AQP_Rilascio_Info__mdt
            WHERE AQP_Qualita__c = :lastTaskCreated.AQP_Qualita__c AND AQP_Comunicazione__c = :lastTaskCreated.AQP_Comunicazione__c AND AQP_Societa_terzi__c = :lastTaskCreated.AQP_Societa_terzi__c
        ];
        return rilacioInfo.isEmpty() ? null : rilacioInfo.get(0).AQP_RI__c;
    }

    /**
     * Creazione di Ubicazione Fogna da passare nella request
     *
     * @param ubicazioneFognaJson JSON di Ubicazione Fogna
     *
     * @return `List<Ubicazione_fogna>`
     */
    public static List<Ubicazione_fogna> buildUbicazioneImpianto(String ubicazioneFognaJson) {
        List<Ubicazione_fogna> ubicazioneFogna = (List<Ubicazione_fogna>) JSON.deserialize(ubicazioneFognaJson, List<Ubicazione_fogna>.class);
        List<Ubicazione_fogna> listUbicazioniFogna = new List<Ubicazione_fogna>();

        for (Ubicazione_Fogna u : ubicazioneFogna) {
            Ubicazione_fogna uf = new Ubicazione_fogna();
            uf.id_ubicazione = u.id_ubicazione;
            uf.civico_fogna = u.civico_fogna;
            uf.cod_ubic_app_fogna = u.cod_ubic_app_fogna;
            uf.da_ubicare_fogna = u.da_ubicare_fogna;
            uf.fogna_consortile = u.fogna_consortile;
            uf.latitudine = u.latitudine;
            uf.longitudine = u.longitudine;
            uf.proiezione_mt_fogna = u.proiezione_mt_fogna;
            uf.sottocivico_fogna = u.sottocivico_fogna;
            uf.via4_fogna = u.via4_fogna;
            uf.via_fogna = u.via_fogna;
            listUbicazioniFogna.add(uf);
        }

        return listUbicazioniFogna;
    }

    public static void creaCausaleAttesaWF(Case c) {
        List<AQP_Motivo_Attesa__c> motAttList = [
            SELECT Id, AQP_Tassonomia__c, AQP_Stato__c, AQP_Causale__c, AQP_Responsabilit__c, AQP_Blocca_Mailestone__c
            FROM AQP_Motivo_Attesa__c
            WHERE AQP_Tassonomia__c = :c.AQP_Tassonomia__c AND AQP_Stato__c = :AQP_Constants.MOTIVO_ATTESA_STATO_ATTIVO AND AQP_Causale__c = 'In attesa Esito WF SAP' AND AQP_Responsabilit__c = 'AQP'
            LIMIT 1
        ];
        if (!motAttList.isEmpty()) {
            AQP_Causale_d_attesa__c causale = new AQP_Causale_d_attesa__c();
            causale.AQP_Case__c = c.Id;
            causale.AQP_Motivo_Attesa__c = motAttList[0].Id;
            causale.AQP_Blocca_Milestone__c = motAttList[0].AQP_Blocca_Mailestone__c;
            causale.AQP_Stato_Case__c = c.Status;
            causale.AQP_Step_avanzamento__c = String.valueOf(c.AQP_Step__c);
            causale.AQP_Gruppo__c = c.AQP_Gruppo_Lavorazione__c;
            insert causale;
            c.Status = AQP_Constants.CASE_STATO_IN_ATTESA;
            update c;
        } else {
            AQP_ErrorLogUtility.createErrorLog('AQP_WFSap_AttivitaPreventivazione', 'creaCausaleAttesaWF', 'caseId: ' + c.Id, 'Causale d\'attesa "In attesa Esito WF" non trovata o non attiva', 'Causale:In attesa Esito WF - Responsabilità:AQP', 'AQP_Log_RT');
        }
    }
    /**
     * Creazione di Ubicazione Fogna da passare nella request
     *
     * @param ubicazioneFognaJson JSON di Ubicazione Fogna
     *
     * @return `List<Ubicazione_fogna>`
     */
    public static List<Ubicazione_fogna> buildUbicazioneImpiantoNuovoContratto(String ubicazioneFognaJson) {
        List<Ubicazione_fogna> ubicazioneFogna = (List<Ubicazione_fogna>) JSON.deserialize(ubicazioneFognaJson, List<Ubicazione_fogna>.class);
        List<Ubicazione_fogna> listUbicazioniFogna = new List<Ubicazione_fogna>();

        for (Ubicazione_Fogna u : ubicazioneFogna) {
            Ubicazione_fogna uf = new Ubicazione_fogna();
            uf.id_ubicazione = u.id_ubicazione;
            uf.cod_ubic_app_fogna = u.cod_ubic_app_fogna;
            uf.latitudine = u.latitudine;
            uf.longitudine = u.longitudine;
            uf.data_attivazione_allacciamento = u.data_attivazione_allacciamento;
            listUbicazioniFogna.add(uf);
        }

        return listUbicazioniFogna;
    }

    /**
     * Invio della Request e gestione della Response
     *
     * @param request Request
     * @param caseId Id del Case
     * @param idCallout
     *
     * @return `ResponseSAP`
     */
    public static ResponseSAP doTheCallback(String request, Case c, String idCallout, String serviceName) {
        system.debug('doTheCallBack - inizio');
        ResponseSAP response = new ResponseSAP();
        try {
            Http h = new Http();
            HttpRequest req = new HttpRequest();

            AQP_Integrazioni__c integrazione = AQP_Integrazioni__c.getValues(serviceName);
            String endopoint = integrazione.AQP_Path__c;
            req.setMethod(integrazione.AQP_Method__c);
            req.setHeader('client_id', integrazione.AQP_Client_Id__c);
            req.setHeader('client_secret', integrazione.AQP_Client_Secret__c);
            if (integrazione.AQP_Timeout__c != null) {
                req.setTimeout(Integer.valueOf(integrazione.AQP_Timeout__c));
            } else {
                req.setTimeout(60000);
            }

            req.setEndpoint(endopoint);
            req.setHeader('Content-Type', 'application/json');
            req.setMethod('POST');
            req.setBody(request);
            system.debug('doTheCallBack - prima della send:' + req);
            system.debug('              -          request:' + request);
            HttpResponse res = h.send(req);
            system.debug('doTheCallBack - res:' + res);
            /* if (res.getStatusCode() == 200) {
                response = (Response) JSON.deserialize(res.getBody(), Response.class);
            } else {
                response.ACK = 'KO';
                response.Messaggio = 'Error Http ' + res.getStatusCode();

                AQP_Log__c errorInsertLog = new AQP_Log__c();
                errorInsertLog.className__c = 'AQP_WFSap_AttivitaPreventivazione';
                errorInsertLog.cause__c = 'Error Http ' + res.getStatusCode();
                errorInsertLog.payload__c = request;
                // errorInsertLog.
                insert errorInsertLog;
            }*/

            //[START MOD RM 17/11/2023]  @Author:r.mauriello@almaviva.it @Description: Gestione OK/KO Servizio , No Status Code
            if (res.getStatusCode() == 400 || res.getStatusCode() == 500) {
                response.ESITO = 'KO';
                response.ID_CALLOUT = null;
                system.debug('Error: ' + res.getBody());

                T_MSG errorMessage = new T_MSG();
                errorMessage.TEXT = 'Bad Request';
                List<T_MSG> tmsgList = new List<T_MSG>();
                tmsgList.add(errorMessage);
                response.T_MSG = tmsgList;
                response.Messaggio = errorMessage.TEXT;

                Task_WFSAP__c ts = new Task_WFSAP__c();
                ts.AQP_Request__c = request;
                ts.AQP_Case__c = c.Id;
                ts.AQP_Nome_WFSAP__c = serviceName; // MOD d.basso@almaviva.it 26/01/2024
                insert ts;
                AQP_ErrorLogUtility.createErrorLog('AQP_WFSap_AttivitaPreventivazione', 'doTheCallback', request, res.getBody(), '0', 'AQP_Log_RT');

                return response;
            } else {
                response = (ResponseSAP) JSON.deserialize(res.getBody(), ResponseSAP.class);
                system.debug('ResponseSAP: ' + response);
                Task_WFSAP__c ts = new Task_WFSAP__c();
                ts.AQP_Request__c = request;
                ts.AQP_idCallout__c = idCallout;
                ts.AQP_Case__c = c.Id;
                ts.AQP_Esito__c = response.ESITO;
                ts.AQP_Nome_WFSAP__c = serviceName; // MOD d.basso@almaviva.it 26/01/2024
                //ts.AQP_Messaggio__c = response.;
                insert ts;
                if (response.ESITO == 'OK') {
                    creaCausaleAttesaWF(c);
                } else {
                    //[START MOD RM 17/05/2024]  @Author:r.mauriello@almaviva.it @Description: Gestione Errori
                    response.Messaggio = '';
                    for (T_MSG error : response.T_MSG) {
                        response.Messaggio += '\u2022' + 'Errore: ' + error.TEXT + ';';
                    }
                    /*if (response.T_MSG[0] != null) {
                        response.Messaggio = response.T_MSG[0].TEXT;
                    }*/
                    //[END MOD RM 17/05/2024] @Author:r.mauriello@almaviva.it @Description:Gestione Errori
                }
                //AQP_ErrorLogUtility.createErrorLog('AQP_WFSap_AttivitaPreventivazione', 'doTheCallback', request, res.getBody(), '0', 'AQP_Log_RT');
                AQP_ErrorLogUtility.createErrorLogForCase('AQP_WFSap_AttivitaPreventivazione', 'doTheCallback', JSON.serialize(request), res.getBody(), '0', c.Id, 'AQP_Log_RT');
                return response;
            }
        } catch (Exception e) {
            response.ESITO = 'KO';
            response.ID_CALLOUT = null;

            T_MSG errorMessage = new T_MSG();
            errorMessage.TEXT = e.getMessage();
            errorMessage.CODESITO = String.valueof(e.getLineNumber());
            List<T_MSG> tmsgList = new List<T_MSG>();
            tmsgList.add(errorMessage);
            response.T_MSG = tmsgList;
            response.Messaggio = errorMessage.TEXT;

            Task_WFSAP__c ts = new Task_WFSAP__c();
            ts.AQP_Nome_WFSAP__c = serviceName; // MOD d.basso@almaviva.it 26/01/2024
            ts.AQP_Request__c = request;
            ts.AQP_Case__c = c.Id;
            insert ts;
            AQP_ErrorLogUtility.createErrorLog('AQP_WFSap_AttivitaPreventivazione', 'doTheCallback', request, response + ' ' + String.valueOf(e.getCause()), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            return response;
        }
    }

    public class Response {
        public String ACK { get; set; }
        public String IdCallout { get; set; }
        public String Messaggio { get; set; }
        //# Raffaele Granato: ZCOC - ODV
        public String numeroPreventivo { get; set; }
        public String numeroODV { get; set; }
        public String utenteSAP { get; set; }
        public String esito { get; set; }
        public String codEsito { get; set; }
        //# Raffaele Granato: ZCOC - ODV
    }

    //[START MOD RM 17/11/2023]  @Author:r.mauriello@almaviva.it @Description: Nuova Response SAP
    public class ResponseSAP {
        public String ESITO { get; set; }
        public String ID_CALLOUT { get; set; }
        public String ID_OGGETTO { get; set; }
        public List<T_MSG> T_MSG { get; set; }
        //# Raffaele Granato: ZCOC - ODV
        public String numeroPreventivo { get; set; }
        public String numeroODV { get; set; }
        public String utenteSAP { get; set; }
        public String codEsito { get; set; }
        //# Raffaele Granato: ZCOC - ODV
        public String Messaggio { get; set; } //* Campo Tecnico per il motore
    }

    public class T_MSG {
        public String CODESITO { get; set; }
        public String MSGNR { get; set; }
        public String TEXT { get; set; }
    }
    //[END MOD RM 17/11/2023] @Author:r.mauriello@almaviva.it @Description: Nuova Response SAP

    public class Request {
        public String CaseNumber { get; set; }
        public String IdCallout { get; set; }
        public String ImpiantoFiglio { get; set; }
        public String IdDocumentiConsegnati { get; set; }
        public String IdDocumentiDaConsegnare { get; set; }
        public String Contratto_obbligatorio { get; set; }
        public String Atti_utorizzativi { get; set; }
        public String PredisposizioniAggiuntiveTesto { get; set; }
        public String PredisposizioniAggiuntiveNicchiaMultiplo { get; set; }
        public String Tipo_edificio { get; set; }
        public String ModPagamento { get; set; }
        public String comune_amministrativo { get; set; }
        public String comune_catastale { get; set; }
        public String codice_comune_catastale { get; set; }
        public String sezione_urbana { get; set; }
        public String foglio { get; set; }
        public String particella { get; set; }
        public String sub { get; set; }
        public String non_accatastato { get; set; }
        public String non_accatastabile { get; set; }
        public String Business_partner { get; set; }
        public String Conto_contrattuale { get; set; }
        public String Esito_sopralluogo { get; set; }
        public String Info_BP_privacy { get; set; }
        public String num_concessione_edilizia { get; set; }
        public String tipo_concessione_edilizia { get; set; }
        public String data_concessione_edilizia { get; set; }
        public String comune_concessione_edilizia { get; set; }
        public String titolo_di_possesso { get; set; }
        public String altro_titolo { get; set; }
        public String data_titolo_possesso { get; set; }
        public String fonti_idriche_alternative { get; set; }
        public String proprieta_del_muro { get; set; }
        public String tipo_allacciamento_fogna { get; set; }
        public String numero_autorizzazione_scarico { get; set; }
        public String data_autorizzazione_scarico { get; set; }
        public String comune_autorizzazione_scarico { get; set; }
        public String data_esito_sopralluogo { get; set; }
        public String cliente_stagionale { get; set; }
        public String tipo_scarico { get; set; }
        public String settore_industriale { get; set; }
        public String data_ticket_acs { get; set; }
        public String n_moduli_contrattuali { get; set; }
        public String causale_esenzione { get; set; }
        public String data_fine_contratto { get; set; }
        public String contratto_da_sub_inn { get; set; }
        public String num_componenti_rilevati { get; set; }
        public String tipo_servizio { get; set; }
        public String via_edificio { get; set; }
        public String via4_edificio { get; set; }
        public String civico_edificio { get; set; }
        public String sottocivico_edificio { get; set; }
        public String cod_impianto { get; set; }
        public String tassonomia { get; set; }
        public String numero_preventivo { get; set; }
        public String analisi_di_laboratorio { get; set; }
        public String autorizzazione_scarico { get; set; }
        public String contatore_aggiuntivo { get; set; }
        public String maggiorazione_industriale { get; set; }
        public String adeguamento_calibro { get; set; }
        public String maggiorazioni_viabilita { get; set; }
        public String oneri_comunali { get; set; }
        public String prescrizioni_requisiti_tecnci { get; set; }
        public Decimal totale_preventivo { get; set; }
        public String trasformazione { get; set; }
        public String tipo_impianto { get; set; }
        public String tipo_uso { get; set; }
        public String via_acqua { get; set; }
        public String via4_acqua { get; set; }
        public String civico_acqua { get; set; }
        public String sottocivico_acqua { get; set; }
        public String cod_ubic_app { get; set; }
        public String proiezione_mt_idrico { get; set; }
        public String collocazione_contatore { get; set; }
        public String latitudine_acqua { get; set; }
        public String longitudine_acqua { get; set; }
        public String da_ubicare_acqua { get; set; }
        public String TEL_INT { get; set; }
        public String TEL_2_INT { get; set; }
        public String SOTTOCIVICO_INT { get; set; }
        public String RAG_SOC_INT { get; set; }
        public String NOME_INT { get; set; }
        public String NAZIONE_INT { get; set; }
        public String INDIRIZZO_INT { get; set; }
        public String COMUNE_INT { get; set; }
        public String COGNOME_INT { get; set; }
        public String CIVICO_INT { get; set; }
        public String CAP_INT { get; set; }
        public List<Ubicazione_fogna> Ubicazioni_fogna { get; set; }
        public String IdAppuntamentoGeocall { get; set; }
        public String FirmaPreventivo { get; set; }
        public String FirmaContratto { get; set; }
        public String email { get; set; }
        public String TIPO_LAVORO_IDRICO { get; set; }
        public String TIPO_LAVORO_FOGNA { get; set; }
        public String NON_DISALIMENTABILE { get; set; }
        //# Raffaele Granato: ZCOC - ODV
        public String bp { get; set; }
        public String ca { get; set; }
        public String ticketAllaccio { get; set; }
        //# Raffaele Granato: ZCOC - ODV
        //# Raffaele Granato: Nuovo Contratto
        public String idTicketAllaccio { get; set; }
        public String iban { get; set; }
        public String bic { get; set; }
        public String cod_impianto_padre { get; set; }
        public String causale_esito_sopralluogo { get; set; }
        public String codice_zcoc { get; set; }
        public String contatore { get; set; }
        public String contatore_da_sub_inn { get; set; }
        public String data_lettura { get; set; }
        public String data_lettura_sostituito { get; set; }
        public String esito_geocall { get; set; }
        public String esito_sap { get; set; }
        public String id_appuntamento { get; set; }
        public String latitudine { get; set; }
        public String lettura_contatore { get; set; }
        public String lettura_contatore_sostituito { get; set; }
        public String codice_magazzino { get; set; }
        public String longitudine { get; set; }
        public String note_per_il_letturista { get; set; }
        public String note_installatore { get; set; }
        public String id_ticket { get; set; }
        public String codice_ca { get; set; }
        public String codice_divisione { get; set; }
        public String cod_ubic_app_fogna { get; set; }
        public String id_ubicazione { get; set; }
        public String data_attivazione_allacciamento { get; set; }
        public String sequenza_contatori { get; set; }
        public String contatore_ant_successivo { get; set; }
        public String accessibilita { get; set; }
        //# Raffaele Granato: Nuovo Contratto
    }

    public class RequestInst {
        public String IdCallout { get; set; }
        public String Id_ticket_allaccio { get; set; }
        public String cod_impianto_padre { get; set; }
        public String causale_esito_sopralluogo { get; set; }
        public String codice_zcoc { get; set; }
        public String contatore { get; set; }
        public String contatore_da_sub_inn { get; set; }
        public String data_lettura { get; set; }
        public String data_lettura_sostituito { get; set; }
        public String esito_geocall { get; set; }
        public String esito_sap { get; set; }
        public String id_appuntamento { get; set; }
        public String latitudine { get; set; }
        public Decimal lettura_contatore { get; set; }
        public Decimal lettura_contatore_sostituito { get; set; }
        public String codice_magazzino { get; set; }
        public String longitudine { get; set; }
        public String note_per_il_letturista { get; set; }
        public String note_installatore { get; set; }
        public String collocazione_contatore { get; set; }
        public String id_ticket { get; set; }
        public String cod_ubic_app { get; set; }
        public String codice_ca { get; set; }
        public String codice_divisione { get; set; }
        public String sequenza_contatori { get; set; }
        public String contatore_ant_successivo { get; set; }
        public String accessibilita { get; set; }
        public String cod_impianto { get; set; }
        public String tipo_servizio { get; set; }
        public String civico_edificio { get; set; }
        public String sottocivico_edificio { get; set; }
        public String via4_edificio { get; set; }
        public String via_edificio { get; set; }
        public String civico_acqua { get; set; }
        public String sottocivico_acqua { get; set; }
        public String latitudine_acqua { get; set; }
        public String longitudine_acqua { get; set; }
        public String proiezione_mt_idrico { get; set; }
        public String via4_acqua { get; set; }
        public String via_acqua { get; set; }
        public List<Ubicazione_fogna> Ubicazioni_fogna { get; set; }
    }

    public class Ubicazione_fogna {
        public String id_ubicazione { get; set; }
        public String via_fogna { get; set; }
        public String via4_fogna { get; set; }
        public String civico_fogna { get; set; }
        public String sottocivico_fogna { get; set; }
        public String cod_ubic_app_fogna { get; set; }
        public String proiezione_mt_fogna { get; set; }
        public String longitudine { get; set; }
        public String latitudine { get; set; }
        public String fogna_consortile { get; set; }
        public String da_ubicare_fogna { get; set; }
        public String data_attivazione_allacciamento { get; set; }
        //public String consortile { get; set; }
    }

    //[START MOD RM 04/12/2023]  @Author:r.mauriello@almaviva.it @Description:Servizio PredisposizioneInstallo
    public class requestZCoc {
        //* Raffaele Mauriello: Aggiunta Elementi Predisposizione installo
        public String IdCallout { get; set; }
        public String CaseNumberContratto { get; set; }
        public String CaseNumberAllaccio { get; set; }
        public String BP { get; set; }
        public String CA { get; set; }
        public String Tassonomia { get; set; }
        public String Diessere { get; set; }
        public String Titolare { get; set; }
        public String EssereDal { get; set; }
        public Integer Immobile { get; set; }
        public String NumConc { get; set; }
        public String DataConc { get; set; }
        public String ComuneConc { get; set; }
        public String FontiAlternative { get; set; }
        public Integer NumComponenti { get; set; }
        public String PropMuro { get; set; }
        public String AllaccioFogna { get; set; }
        public String NumAllaFo { get; set; }
        public String DataAllaFo { get; set; }
        public String ComuneAllaFO { get; set; }
        public String SezUrbana { get; set; }
        public String Foglio { get; set; }
        public String Particella { get; set; }
        public String Subalterno { get; set; }
        public String NoAccatastato { get; set; }
        public String NoAccatastabile { get; set; }
        public String RilascioInfo { get; set; }
        public String NON_DISALIMENTABILE { get; set; }
        public String tipo_uso { get; set; }
        public String settore_industriale { get; set; }
        public String Causale_disalimentabilit { get; set; }
        public String Tipologia_refluo { get; set; }
        public String n_moduli_contrattuali { get; set; }
        public String Tipo_edificio { get; set; }
    }
}