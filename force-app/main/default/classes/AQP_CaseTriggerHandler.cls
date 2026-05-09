public without sharing class AQP_CaseTriggerHandler {
    //# Raffaele Granato: IA66
    public static Set<String> idsRecordTypeForIA66 = new Set<String>{ AQP_Constants.VOLTURA_RECORDTYPEID, AQP_Constants.INNOVAZIONE_CON_VOLTURA_RECORDTYPEID, AQP_Constants.INNOVAZIONE_CON_PREVENTIVO_RECORDTYPEID, AQP_Constants.INNOVAZIONE_SENZA_PREVENTIVO_RECORDTYPEID, AQP_Constants.NUOVO_CONTRATTO_RECORDTYPEID, AQP_Constants.NUOVO_ALLACCIO_RECORDTYPEID, AQP_Constants.RECESSO_RECORDTYPEID };
    //# Raffaele Granato: IA66

    public static void beforeUpdate(List<Case> triggerNew, List<Case> triggerOld) {
        /* START MOD 19/01/2024 Author:d.basso@basso.it */
        checkCaseNuovoContrattoCambioParent(triggerNew, triggerOld);
        /* END MOD 19/01/2024 Author:d.basso@basso.it */
        /* START MOD 09/01/2024 Author:a.musto@almaviva.it BG-000637 - Solo il gruppo di Concilizione può aprire un case con la radice Legale - Conciliazione Arera*/
        checkGruppoConciliazione(triggerNew, triggerOld);
        /* END MOD 09/01/2024 Author:a.musto@almaviva.it */
        /* START MOD 28/07/2023 Author:a.musto@almaviva.it TSK: Check Case->Contract without Lookup Filter*/
        checkContract(triggerNew);
        /* END MOD 28/07/2023 Author:a.musto@almaviva.it TSK: Check Case->Contract without Lookup Filter*/
        /* START MOD 07/09/2023 Author:do.migliaccio@almaviva.it TSK: Check Case->Compilare campi Email&Numero Ricontatto in base al Contact associato al case*/
        checkContactBefUpd(triggerNew, triggerOld);
        /* END MOD 07/09/2023 Author:do.migliaccio@almaviva.it TSK: Check Case->Compilare campi Email&Numero Ricontatto in base al Contact associato al case*/

        /* START MOD 08/08/2023 Author:a.musto@almaviva.it BUG:BG-000021 -> Case chiuso non può essere editabile*/
        //TEMP A.A. - PERFORMANCE TEST
        checkCaseStatusAndOwner(triggerNew, triggerOld);
        /* END MOD 08/08/2023 Author:a.musto@almaviva.it BUG:BG-000021 -> Case chiuso non può essere editabile*/

        /* START MOD 06/12/2023 Author:a.musto@almaviva.it TSK -> BG-000542*/
        checkDettagliRichiestaCase(triggerNew, triggerOld);
        /* END MOD 06/12/2023 Author:a.musto@almaviva.it TSK -> BG-000542*/

        /* START MOD 06/12/2023 Author:a.musto@almaviva.it TSK -> BG-000459*/
        checkDataRichiestaClienteCase(triggerNew, triggerOld);
        /* END MOD 06/12/2023 Author:a.musto@almaviva.it TSK -> BG-000459*/

        /* START MOD 25/01/2024 Author:a.musto@almaviva.it TSK -> BG-000462*/
        cleanMotivoRiassagnazioneCase(triggerNew, triggerOld);
        /* END MOD 25/01/2024 Author:a.musto@almaviva.it TSK -> BG-000462*/
        cleanContractAndCA(triggerNew, triggerOld);
        /** [START MOD FI 11/12/2023-14:18]  @Author:f.irrissuto@almaviva.it @Description: BG-000505 **/
        checkModificaBP(triggerNew, triggerOld);
        checkModificaCA(triggerNew, triggerOld);
        /** [END MOD FI]  @Author:f.irrissuto@almaviva.it @Description: BG-000505 **/
        checkTipologiaFatturazione(triggerNew, triggerOld);
        //[START MOD 28/11/2023] @Author: Carmine Calvanese @Description:Metodo per ricalcolare la milestone con la data richiesta nuova
        //ricalcolaMilestone(triggerNew, triggerOld);
        //[END MOD 28/11/2023] @Author: Carmine Calvanese @Description:Metodo per ricalcolare la milestone con la data richiesta nuova

        //[START MOD 25/10/2023] @Author:do.migliaccio@almaviva.it @Description:
        //[START MOD 25/10/2023] @Author:A.Alberini @Description: Commentati i metodi per call con Marco 26/10 dove dice che serve ubicazione impianto
        /*setAbitatoFromComuneTronco(triggerNew);
         manageAbitatoForManutenzioneTronchi(triggerNew, triggerOld);*/
        //[START MOD 25/10/2023] @Author:A.Alberini @Description:
        //[END MOD 25/10/2023] @Author:do.migliaccio@almaviva.it @Description:

        //# A.A. BUG520 #
        if (triggerNew.size() == 1) {
            for (case c : triggerNew) {
                if (c.RecordTypeId == AQP_Constants.richiestaInformazioniScrittaIA65_RecordTypeId) {
                    c.AQP_Data_Ricezione_PEC_Da_Comune_IA65__c = c.AQP_Data_richiesta__c;
                }
            }
            if (triggerNew[0].AQP_Reparto_Comune__c != null) {
                triggerNew[0].AQP_Abitato__c = triggerNew[0].AQP_Reparto_Comune__c;
            }
            //[START MOD A.A. 16/02/2024]  @Author:a.alberini@almaviva.it @Description: compilazione campi indirizzo per App Lettera!
            if (triggerNew[0].AQP_BillingAccount__c != null && triggerNew[0].AQP_BillingAccount__c != triggerOld[0].AQP_BillingAccount__c) {
                List<Account> accs = [
                    SELECT Parent.Name, vlocity_cmt__PremisesId__r.AQP_Presso_c_o__c, vlocity_cmt__PremisesId__r.vlocity_cmt__City__c, vlocity_cmt__PremisesId__r.vlocity_cmt__Country__c, vlocity_cmt__PremisesId__r.vlocity_cmt__PostalCode__c, vlocity_cmt__PremisesId__r.vlocity_cmt__State__c, vlocity_cmt__PremisesId__r.vlocity_cmt__StreetAddress__c, vlocity_cmt__PremisesId__r.vlocity_cmt__UnitNumber__c, AQP_Indirizzo_Residenza__GeocodeAccuracy__s
                    FROM Account
                    WHERE id = :triggerNew[0].AQP_BillingAccount__c
                    LIMIT 1
                ];
                if (accs.size() > 0) {
                    triggerNew[0].AQP_Citt_Destinatario_lettera_di_chiusur__c = accs[0].vlocity_cmt__PremisesId__r?.vlocity_cmt__City__c;
                    triggerNew[0].AQP_Nazione_Destinatario_lettera_di_chiu__c = accs[0].vlocity_cmt__PremisesId__r?.vlocity_cmt__Country__c;
                    triggerNew[0].AQP_CAP_Destinatario_lettera_di_chiusura__c = accs[0].vlocity_cmt__PremisesId__r?.vlocity_cmt__PostalCode__c;
                    triggerNew[0].AQP_Provincia_Destinatario_lettera_di_ch__c = accs[0].vlocity_cmt__PremisesId__r?.vlocity_cmt__State__c;
                    triggerNew[0].AQP_Via_Destinatario_lettera_di_chiusura__c = accs[0].vlocity_cmt__PremisesId__r?.vlocity_cmt__StreetAddress__c;
                    triggerNew[0].AQP_Civico_Destinatario_lettera_di_chius__c = accs[0].vlocity_cmt__PremisesId__r?.vlocity_cmt__UnitNumber__c;
                    triggerNew[0].AQP_Nome_Destinatario_lettera_di_chiusur__c = accs[0].Parent?.Name;
                    triggerNew[0].AQP_Presso_c_o_destinat_lett_di_chiusura__c = accs[0].vlocity_cmt__PremisesId__r?.AQP_Presso_c_o__c; //LDRAGO 20241129 CR regalata per aggiungere il presso alle lettere di chiusura
                }
            }
            //[END MOD A.A. 16/02/2024] @Author:a.alberini@almaviva.it @Description:
        }

        //# Raffaele Granato:  (SPOSTARE IN AFTER UPDATE)
        /*for (Case c : triggerNew) {ù
            if (AQP_Constants.RECESSO_RECORDTYPEID.equalsIgnoreCase(c.RecordTypeId) && 'Chiuso'.equalsIgnoreCase(c.Status) && c.AQP_Data_Avvio_indicatore_IA66__c == null) {
                c.AQP_Data_Avvio_indicatore_IA66__c = Datetime.now();
            }
            c.AQP_TechSkip__c = false;
        }*/
        /*if (!mapCaseAndContract.isEmpty()) {
            Map<Id, Contract> mapContract = new Map<Id, Contract>([SELECT Id, EndDate FROM Contract WHERE Id IN :mapCaseAndContract.values()]);
            for (Case c : triggerNew) {
                if (mapCaseAndContract.containsKey(c.Id)) {
                    //AA - GESTIONE INDICATORE IA66 RECESSO - TO DO COMUNICAZIONE
                }
            }
        }*/
        //# Raffaele Granato: IA66
    }

    public static void afterUpdate(List<Case> triggerNew, Map<Id, Case> triggerOldMap) {
        /* START MOD 10/01/2024 Author:a.musto@almaviva.it BUG BG-000654*/
        checkDigitareFatturaField(triggerNew, triggerOldMap.values());
        /* END MOD 10/01/2024 Author:a.musto@almaviva.it BUG BG-000654*/

        List<Case> caseAutorizzComplMileList = new List<Case>();
        List<Case> caseIniSportelloList = new List<Case>();
        List<Case> caseResetNCAQPStatoSPList = new List<Case>();
        List<Case> caseCostrTronchiIA19CSMileList = new List<Case>();
        List<Case> caseCostrTronchiIA23LCMileList = new List<Case>();
        List<Case> caseRichInfoScrittaIA65CreaMileList = new List<Case>();
        /* do.migliaccio - Richiesta Informazione Scritta IA65 - Crea Milestone */
        List<Case> caseRichInfoScrittaIA65CompletaMileList = new List<Case>();
        /* do.migliaccio - Richiesta Informazione Scritta IA65 - Completa Milestone */
        /* START MOD 03/08/2023 Author:a.musto@almaviva.it TSK: Reclamo - Anomalie*/
        List<Case> caseDataRispostaScrittaInviataMileList = new List<Case>();
        Set<Id> caseCompletaMilestoneIdSet = new Set<Id>();
        /* END MOD 03/08/2023 Author:a.musto@almaviva.it TSK: Reclamo - Anomalie*/
        Set<Id> caseVerContSet = new Set<Id>();
        //[START MOD RM 04/10/2023]  @Author:r.mauriello@almaviva.it @Description:
        List<Case> caseRecessoList = new List<Case>();
        List<Case> caseRecedutiList = new List<Case>();
        List<Case> caseImpiantoLiberoList = new List<Case>();

        //# Raffaele Granato: IA66
        Set<Id> idReparti = new Set<Id>();
        List<Case> caseContrattualisticaIA66CreaMileList = new List<Case>();
        List<Case> caseContrattualisticaIA66CompletaMileList = new List<Case>();

        for (Case c : triggerNew) {
            idReparti.add(c.AQP_Abitato__c);
        }
        //Map<Id, AQP_Reparti__c> mapReparti = new Map<Id, AQP_Reparti__c>([SELECT Id, AQP_Conto_Terzi_Idrico__c, AQP_Conto_Terzi_Fogna__c FROM AQP_Reparti__c WHERE Id IN :idReparti]);
        //# Raffaele Granato: IA66
        //list<string> idCaseIA66 = new List<string>();
        for (Case c : triggerNew) {
            if (c.RecordTypeId == AQP_Constants.autorizzazioneAlloScarico_ConIndicatore_RecordTypeID) {
                // RT AutorizzazioneScaricoI07
                if (triggerOldMap.get(c.Id).AQP_Data_Invio_Parere__c == null && c.AQP_Data_Invio_Parere__c != null) {
                    caseAutorizzComplMileList.add(c);
                }
            } else if (c.RecordTypeId == AQP_Constants.CostruzioneTronchi_RecordTypeId) {
                // RT Costruzione Tronchi
                if (!triggerOldMap.get(c.Id).AQP_Preventivo_inviato__c && c.AQP_Preventivo_inviato__c) {
                    caseCostrTronchiIA19CSMileList.add(c);
                }
                if (!triggerOldMap.get(c.Id).AQP_Lavori_completati__c && c.AQP_Lavori_completati__c) {
                    caseCostrTronchiIA23LCMileList.add(c);
                }
            } else if (c.RecordTypeId == AQP_Constants.richiestaInformazioniScrittaIA65_RecordTypeId) {
                if (triggerOldMap.get(c.Id).AQP_Data_Ricezione_PEC_Da_Comune_IA65__c == null && c.AQP_Data_Ricezione_PEC_Da_Comune_IA65__c != null) {
                    system.debug('AFTER UPDATE CASE- IA65-Cambio dataRicezPEC');
                    caseRichInfoScrittaIA65CreaMileList.add(c);
                }
                if (triggerOldMap.get(c.Id).AQP_Data_Invio_Pec_Cliente_IA65__c == null && c.AQP_Data_Invio_Pec_Cliente_IA65__c != null && triggerOldMap.get(c.Id).AQP_Data_Ricezione_PEC_Da_Comune_IA65__c != null && c.AQP_Data_Ricezione_PEC_Da_Comune_IA65__c != null) {
                    caseRichInfoScrittaIA65CompletaMileList.add(c);
                }
            }
            /* START MOD 03/08/2023 Author:a.musto@almaviva.it TSK: Reclamo - Anomalie*/
            //START MOD 07/08/2023 Author:a.musto@almaviva.it TSK: Reclamo - Standard => add OR Condition
            else if (c.RecordTypeId == AQP_Constants.reclamoAnomalie_RecordTypeId || c.RecordTypeId == AQP_Constants.reclamoStandard_RecordTypeId) {
                if (triggerOldMap.get(c.Id).AQP_DataRispostaScrittaSend__c == null && c.AQP_DataRispostaScrittaSend__c != null) {
                    caseDataRispostaScrittaInviataMileList.add(c);
                }
            }
            /* END MOD 03/08/2023 Author:a.musto@almaviva.it TSK: Reclamo - Anomalie*/

            //# Raffaele Granato: IA66
            /*if (!mapReparti.isEmpty() && mapReparti.containsKey(c.AQP_Abitato__c) && (mapReparti.get(c.AQP_Abitato__c).AQP_Conto_Terzi_Idrico__c) && c.AQP_Processo__c==AQP_Constants.NOME_PROCESSO_VOLTURA) {
                if (c.AQP_Data_Avvio_Indicatore_IA66__c != null && c.AQP_Data_Chiusura_Indicatore_IA66__c == null) {
                    idCaseIA66.add(c.Id);
                }
            }*/
            /*if (idsRecordTypeForIA66.contains(c.RecordTypeId) && String.isNotEmpty(c.AQP_Abitato__c)) {
                if (!mapReparti.isEmpty() && mapReparti.containsKey(c.AQP_Abitato__c) && (mapReparti.get(c.AQP_Abitato__c).AQP_Conto_Terzi_Idrico__c || mapReparti.get(c.AQP_Abitato__c).AQP_Conto_Terzi_Fogna__c)) {
                    if (triggerOldMap.get(c.Id).AQP_Data_Avvio_Indicatore_IA66__c == null && c.AQP_Data_Avvio_Indicatore_IA66__c != null) {
                        caseContrattualisticaIA66CreaMileList.add(c);
                    }
                    if (triggerOldMap.get(c.Id).AQP_Data_Chiusura_Indicatore_IA66__c == null && c.AQP_Data_Chiusura_Indicatore_IA66__c != null && triggerOldMap.get(c.Id).AQP_Data_Avvio_Indicatore_IA66__c != null && c.AQP_Data_Avvio_Indicatore_IA66__c != null) {
                        caseContrattualisticaIA66CompletaMileList.add(c);
                    }
                }
            }*/
            //# Raffaele Granato: IA66

            //[START MOD RM 04/10/2023]  @Author:r.mauriello@almaviva.it @Description:Recesso Impianto
            if (c.RecordTypeId.equals(AQP_Constants.RECESSO_RECORDTYPEID)) {
                //Verifico se sto in fase chiusura
                if (c.Status.equalsIgnoreCase(AQP_Constants.CASE_STATO_CHIUSO) && !c.Status.equalsIgnoreCase(triggerOldMap.get(c.Id).Status)) {
                    caseRecedutiList.add(c);
                }
                //Sono in fase di aggancio del SP sul case
                else if (c.AQP_Service_Point__c != null && (c.AQP_Service_Point__c != triggerOldMap.get(c.Id).AQP_Service_Point__c)) {
                    caseRecessoList.add(c);
                }
            }

            /* START MOD 08/02/2024 Author:d.basso@almaviva.it */
            if (c.RecordTypeId.equals(AQP_Constants.NUOVO_CONTRATTO_RECORDTYPEID) || c.RecordTypeId.equals(AQP_Constants.NUOVO_ALLACCIO_RECORDTYPEID)) {
                //Verifico se sto in fase chiusura con Esito Negativo
                if ('Negativo'.equalsIgnoreCase(c.Esito__c) && (c.Status.equalsIgnoreCase(AQP_Constants.CASE_STATO_CHIUSO) && !c.Status.equalsIgnoreCase(triggerOldMap.get(c.Id).Status))) {
                    caseImpiantoLiberoList.add(c);
                }
            }
            /* END MOD 08/02/2024 Author:d.basso@almaviva.it */

            if (c.Status.equalsIgnoreCase(AQP_Constants.CASE_STATO_CHIUSO) && !c.Status.equalsIgnoreCase(triggerOldMap.get(c.Id).Status)) {
                caseCompletaMilestoneIdSet.add(c.Id);
            }
            if (triggerOldMap.get(c.Id).RecordTypeId == AQP_Constants.NUOVO_CONTRATTO_RECORDTYPEID && c.RecordTypeId != AQP_Constants.NUOVO_CONTRATTO_RECORDTYPEID) {
                caseResetNCAQPStatoSPList.add(c);
            }
            if ((c.RecordTypeId == AQP_Constants.VERIFICA_CONTATORE_RECORDTYPEID && triggerOldMap.get(c.Id).AQP_Contract__c != c.AQP_Contract__c) || (c.AQP_Processo__c == AQP_Constants.NOME_PROCESSO_VERIFICA_MONTATO && triggerOldMap.get(c.Id).AQP_Processo__c != AQP_Constants.NOME_PROCESSO_VERIFICA_MONTATO) || (c.AQP_Processo__c == AQP_Constants.NOME_PROCESSO_VERIFICA_SOSTITUITO && triggerOldMap.get(c.Id).AQP_Processo__c != AQP_Constants.NOME_PROCESSO_VERIFICA_SOSTITUITO)) {
                caseVerContSet.add(c.Id);
            }
        }

        /*if (idCaseIA66.size() > 0) {
            ID jobID = System.enqueueJob(new AQP_Utility.QueueableComunicazioneIA66(idCaseIA66));
        }*/
        if (!caseAutorizzComplMileList.isEmpty()) {
            completaMilestone(caseAutorizzComplMileList, 'I07');
        }
        if (!caseCostrTronchiIA19CSMileList.isEmpty()) {
            completaMilestone(caseCostrTronchiIA19CSMileList, 'IA19CS');
        }
        if (!caseCostrTronchiIA23LCMileList.isEmpty()) {
            completaMilestone(caseCostrTronchiIA23LCMileList, 'IA23LC');
        }
        /* do.migliaccio - Richiesta Informazione Scritta IA65 */
        if (!caseRichInfoScrittaIA65CreaMileList.isEmpty()) {
            creaMilestone(caseRichInfoScrittaIA65CreaMileList, 'IA65');
        }
        if (!caseRichInfoScrittaIA65CompletaMileList.isEmpty()) {
            completaMilestone(caseRichInfoScrittaIA65CompletaMileList, 'IA65');
        }
        /* do.migliaccio - Richiesta Informazione Scritta IA65 */
        /* START MOD 03/08/2023 Author:a.musto@almaviva.it TSK: Reclamo - Anomalie*/
        if (!caseDataRispostaScrittaInviataMileList.isEmpty()) {
            completaMilestone(caseDataRispostaScrittaInviataMileList, 'IA48');
        }
        /* END MOD 03/08/2023 Author:a.musto@almaviva.it TSK: Reclamo - Anomalie*/
        if (!caseRecessoList.isEmpty()) {
            setStatoImpiantoRecesso(caseRecessoList);
        }
        if (!caseRecedutiList.isEmpty()) {
            setStatoImpiantoReceduto(caseRecedutiList);
        }
        /* START MOD 19/01/2024 Author:d.basso@basso.it */
        if (!caseImpiantoLiberoList.isEmpty()) {
            setStatoImpiantoLibero(caseImpiantoLiberoList);
        }
        /* END MOD 19/01/2024 Author:d.basso@basso.it */
        if (!caseCompletaMilestoneIdSet.isEmpty()) {
            completaMilestoneChiusura(caseCompletaMilestoneIdSet);
        }
        if (!caseResetNCAQPStatoSPList.isEmpty()) {
            setStatoImpiantoLibero(caseResetNCAQPStatoSPList);
        }
        //# Raffaele Granato: IA66
        /*if (!caseContrattualisticaIA66CreaMileList.isEmpty()) {
            creaMilestone(caseContrattualisticaIA66CreaMileList, 'IA66');
        }
        if (!caseContrattualisticaIA66CompletaMileList.isEmpty()) {
            completaMilestone(caseContrattualisticaIA66CompletaMileList, 'IA66');
        }*/
        //# Raffaele Granato: IA66
        if (!caseVerContSet.isEmpty()) {
            System.enqueueJob(new AQP_MatricolaDispatcherQueueable(caseVerContSet));
        }
        //[START MOD 28/11/2023] @Author: Carmine Calvanese @Description:Metodo per ricalcolare la milestone con la data richiesta nuova
        ricalcolaMilestone(triggerNew, triggerOldMap);
        //[END MOD 28/11/2023] @Author: Carmine Calvanese @Description:Metodo per ricalcolare la milestone con la data richiesta nuova

        //[START MOD RM 01/03/2024]  @Author:r.mauriello@almaviva.it @Description:Creazione UltDettagli al cambio tassonomia
        if (triggerNew.size() == 1 && triggerNew[0].AQP_Processo__c != triggerOldMap.get(triggerNew[0].Id).AQP_Processo__c) {
            cambioTassonomiaUlterioriDettagli(triggerNew[0]);
            if (triggerOldMap.get(triggerNew[0].Id).AQP_Processo__c.equalsIgnoreCase(AQP_Constants.NOME_PROCESSO_NUOVO_ALLACCIO) && triggerOldMap.get(triggerNew[0].Id).AQP_Nuovo_Allaccio_Figlio__c) {
                ripristinaStatoImpiantoFiglio(triggerNew[0]);
            }
        }
        //[END MOD RM 01/03/2024]  @Author:r.mauriello@almaviva.it @Description:Creazione UltDettagli al cambio tassonomia

        //[START MOD A.A. 28/11/2023]  @Author:a.alberini@almaviva.it @Description:
        if (triggerNew.size() == 1) {
            Case c = triggerNew[0];
            Case cOld = triggerOldMap.get(c.Id);
            if (!(c.AQP_Contract__c == cOld.AQP_Contract__c && c.AQP_ContrattoOriginario__c == cOld.AQP_ContrattoOriginario__c) || triggerNew[0].AQP_Processo__c != triggerOldMap.get(triggerNew[0].Id).AQP_Processo__c) {
                List<AQP_Ulteriori_Dettagli__c> ultDett = [SELECT id, (SELECT id FROM Ubicazione_Impianti__r) FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Stato__c = 'Aperto' AND AQP_Case__c = :c.Id];
                if (ultDett.size() > 0 && c.AQP_Processo__c != 'AutorizzazioneScaricoI07' && c.AQP_Processo__c != 'AutorizzazioneScarico' && c.AQP_Processo__c != AQP_Constants.NOME_PROCESSO_NUOVO_CONTRATTO && c.AQP_Processo__c != AQP_Constants.NOME_PROCESSO_NUOVO_ALLACCIO && (c.AQP_Contract__c != null || c.AQP_ContrattoOriginario__c != null)) {
                    Boolean isUpdate = false;
                    if (c.AQP_Processo__c.equalsIgnoreCase('Voltura')) {
                        ultDett[0] = resetDefaultParUlterioriDettagliVoltura(c, ultDett[0]);
                    }
                    if (c.AQP_Contract__c != null || c.AQP_ContrattoOriginario__c != null) {
                        isUpdate = true;
                        ultDett[0] = popolaUlterioriDettagliContract(c, ultDett[0]);
                    }
                    if (c.AQP_Service_point__c != null) {
                        isUpdate = true;
                        ultDett[0] = prepopolaUlterioriDettagliSP(c, ultDett[0]);
                    }
                    if (c.AQP_Processo__c.equalsIgnoreCase('Voltura')) {
                        isUpdate = true;
                        ultDett[0] = prepopolaDefaultParUlterioriDettagliVoltura(c, ultDett[0]);
                    }
                    if (isUpdate) {
                        ultDett[0].AQP_Skip_Validation__c = true;
                        update ultDett[0];
                    }
                }
            }
        }
        //[END MOD A.A. 28/11/2023] @Author:a.alberini@almaviva.it @Description:

        /* START MOD 17/11/2023 Author:a.musto@almaviva.it CR Blocco Sblocco*/
        List<Case> triggerOld = new List<Case>();
        for (Case c : triggerOldMap.values()) {
            triggerOld.add(c);
        }
        checkUnlockBapiBSRecord(triggerNew, triggerOld);
        /* END MOD 17/11/2023 Author:a.musto@almaviva.it CR Blocco Sblocco*/
        if (!caseIniSportelloList.isEmpty()) {
            update caseIniSportelloList;
        }
    }

    //[START MOD 28/11/2023] @Author: Carmine Calvanese @Description:Metodo Per ricalcolare la milestone
    public static void ricalcolaMilestone(List<Case> triggerNew, Map<Id, Case> oldCaseMap) {
        // Map<ID, Case> oldCaseMap = new Map<ID, Case>();
        // for(Case oldCase : triggerOld){
        //     oldCaseMap.put(oldCase.Id, oldCase);
        // }

        // List<Case> caseMilestoneDaRicalcolare = new List<Case>();
        // Set<Id> idCaseMilestoneDaRicalcolare = new Set<Id>();
        Map<ID, Case> caseMilestoneDaRicalcolareMap = new Map<ID, Case>();
        for (Case newCase : triggerNew) {
            if (newCase.AQP_Data_richiesta__c != oldCaseMap.get(newCase.Id)?.AQP_Data_richiesta__c) {
                if (newCase.AQP_Step__c == 1) {
                    // caseMilestoneDaRicalcolare.add(newCase);
                    // idCaseMilestoneDaRicalcolare.add(newCase.Id);
                    caseMilestoneDaRicalcolareMap.put(newCase.Id, newCase);
                }
            }
        }

        List<AQP_AreraMilestoneItem__c> mileStoneDaRicalcolare = [
            SELECT id, Case__c, Indicatore_Arera__c, Active__c, Data_Partenza__c, Data_Scadenza__c, Indicatore_Arera__r.Unita_di_tempo__c, Indicatore_Arera__r.Durata__c, Indicatore_Arera__r.AQP_Business_Hours__c
            FROM AQP_AreraMilestoneItem__c
            WHERE Active__c = TRUE AND Case__c = :caseMilestoneDaRicalcolareMap.keySet() AND Indicatore_Arera__r.AQP_Data_Apertura__c = :AQP_Constants.INDICATORE_ARERA_DATA_RICHIESTA
        ];
        if (!mileStoneDaRicalcolare.isEmpty()) {
            List<AQP_AreraMilestoneItem__c> milestoneRicalcolate = new List<AQP_AreraMilestoneItem__c>();
            for (AQP_AreraMilestoneItem__c ami : mileStoneDaRicalcolare) {
                Case caseDetail = caseMilestoneDaRicalcolareMap.get(ami.Case__c);
                //Ricalcolo Milestone
                ami.Data_Partenza__c = caseDetail.AQP_Data_richiesta__c;
                Decimal dayToAdd = ami.Indicatore_Arera__r.Durata__c;
                Id busHourId = ami.Indicatore_Arera__r.AQP_Business_Hours__c;
                String unitaTempo = ami.Indicatore_Arera__r.Unita_di_tempo__c;
                Datetime endDateTime = AQP_AreraMilestoneBusinessUtility.calcolaDataScadenza(ami, busHourId, dayToAdd, unitaTempo);
                ami.Data_Scadenza__c = endDateTime;
                ami.AQP_Tempo_rimanente__c = AQP_AreraMilestoneBusinessUtility.calcolaTempoRimanente(ami, busHourId, endDateTime, unitaTempo);
                milestoneRicalcolate.add(ami);
            }
            update milestoneRicalcolate;
        }
    }
    //[END MOD 28/11/2023] @Author: Carmine Calvanese @Description:Metodo Per ricalcolare la milestone

    private static void completaMilestone(List<Case> casesList, String IndicatoreAreraName) {
        List<AQP_AreraMilestoneItem__c> amilItemList = [
            SELECT Id, AQP_Suspended__c, AQP_Is_Completed__c, Active__c, AQP_Data_Completamento__c, Indicatore_Arera__r.Name, Case__r.AQP_Data_Invio_Pec_Cliente_IA65__c, Case__r.RecordTypeId, AQP_Expired__c
            FROM AQP_AreraMilestoneItem__c
            WHERE Case__c IN :casesList AND Indicatore_Arera__r.Name = :IndicatoreAreraName
        ];
        if (!amilItemList.isEmpty()) {
            for (AQP_AreraMilestoneItem__c amil : amilItemList) {
                amil.AQP_Is_Completed__c = true;
                amil.AQP_Suspended__c = false;
                amil.Active__c = false;
                if (amil.Case__r.RecordTypeId == AQP_Constants.richiestaInformazioniScrittaIA65_RecordTypeId && amil.AQP_Expired__c == false) {
                    /* do.migliaccio - Richiesta Informazione Scritta IA65 */
                    amil.AQP_Data_Completamento__c = amil.Case__r.AQP_Data_Invio_Pec_Cliente_IA65__c;
                } else {
                    amil.AQP_Data_Completamento__c = System.now();
                }
            }
            update amilItemList;
        }
    }

    private static void creaMilestone(List<Case> casesList, String IndicatoreAreraName) {
        List<AQP_Indicatore_Arera__c> indicatoreArera = [SELECT Id FROM AQP_Indicatore_Arera__c WHERE Name = :IndicatoreAreraName LIMIT 1];
        if (!indicatoreArera.isEmpty()) {
            if (!casesList.isEmpty()) {
                List<AQP_AreraMilestoneItem__c> amilItemToInsert = new List<AQP_AreraMilestoneItem__c>();
                for (Case c : casesList) {
                    AQP_AreraMilestoneItem__c amil = new AQP_AreraMilestoneItem__c();
                    amil.Case__c = c.Id;
                    amil.Indicatore_Arera__c = indicatoreArera[0].Id;
                    if (c.RecordTypeId == AQP_Constants.richiestaInformazioniScrittaIA65_RecordTypeId && c.AQP_Data_Invio_Pec_Cliente_IA65__c != null) {
                        amil.AQP_Is_Completed__c = true;
                        amil.AQP_Suspended__c = false;
                        amil.Active__c = false;
                        amil.AQP_Data_Completamento__c = c.AQP_Data_Invio_Pec_Cliente_IA65__c;
                    } else {
                        amil.AQP_Is_Completed__c = false;
                        amil.AQP_Suspended__c = false;
                        amil.Active__c = true;
                    }
                    amilItemToInsert.add(amil);
                }
                if (!amilItemToInsert.isEmpty()) {
                    insert amilItemToInsert;
                }
            }
        } else {
            system.debug('Case Trigger Handler - creaMilestone - Nome Indicatore Arera non fornito o non corretto => Milestone Item non creato.');
        }
    }

    public static void beforeInsert(List<Case> triggerNew) {
        /* START MOD 17/01/2024 Author:a.musto@almaviva.it BG-000836*/
        checkMulticanaleOriginBefore(triggerNew);
        /* END MOD 17/01/2024 Author:a.musto@almaviva.it BG-000836*/

        //[START MOD 28/11/2023] @Author:do.migliaccio@almaviva.it @Description: BG-000637 - Solo il gruppo di Concilizione può aprire un case con la radice Legale - Conciliazione Arera
        checkGruppoConciliazione(triggerNew, new List<Case>());
        //[END MOD 28/11/2023] @Author:do.migliaccio@almaviva.it @Description: BG-000637 - Solo il gruppo di Concilizione può aprire un case con la radice Legale - Conciliazione Arera
        /* START MOD 28/07/2023 Author:a.musto@almaviva.it TSK: Check Case->Contract without Lookup Filter*/
        checkContract(triggerNew);
        /* END MOD 28/07/2023 Author:a.musto@almaviva.it TSK: Check Case->Contract without Lookup Filter*/

        /* START MOD 07/09/2023 Author:do.migliaccio@almaviva.it TSK: Check Case->Compilare campi Email&Numero Ricontatto in base al Contact associato al case*/
        checkContact(triggerNew);
        /* END MOD 07/09/2023 Author:do.migliaccio@almaviva.it TSK: Check Case->Compilare campi Email&Numero Ricontatto in base al Contact associato al case*/

        /**[START MOD 13/09/2023 10:26]@Author:pi.fiumara@almaviva.it @Description:*Compilazione Campo Case Numero Operatore*/
        setNumeroReparto(triggerNew);
        /**[END MOD 13/09/2023 10:26]@Author:pi.fiumara@almaviva.it @Description: **/

        List<Case> casesToInsert = new List<Case>();
        List<ServiceResourceSkill> ServiceResourceSkill = [
            SELECT Skill.DeveloperName, ServiceResource.RelatedRecord.Name, ServiceResource.RelatedRecordId
            FROM ServiceResourceSkill
            WHERE ServiceResource.RelatedRecordId = :UserInfo.getUserId() AND Skill.DeveloperName = 'GRUPPO_METCM'
        ];
        //WHERE ServiceResource.RelatedRecordId = :UserInfo.getUserId() AND Skill.DeveloperName = 'Direzione_Commerciale' //MOD d.basso@almaviva.it 29/01/2024
        List<Group> queueCanaliAsincroni = [SELECT Id FROM Group WHERE DeveloperName = 'AQP_I_Livello_Canali_Asincroni'];
        for (Case c : triggerNew) {
            /*if (!String.isEmpty(c.AQP_Ticket_ID_ACS__c)) {
                c.AQP_TICKET_ID__c = c.AQP_Ticket_ID_ACS__c;
            } else {
                c.AQP_TICKET_ID__c = c.CaseNumber;
            }*/
            if (c.AQP_Macrocategoria__c == 'Contrattualistica' && c.AQP_Categoria__c == 'Manutenzione') {
                if (c.AQP_Customer_account_Attribuzione_Lavori__c == null) {
                    c.AQP_Customer_account_Attribuzione_Lavori__c = c.AccountId;
                }
                if (c.AQP_Billing_account_Attribuzione_Lavori__c == null) {
                    c.AQP_Billing_account_Attribuzione_Lavori__c = c.AQP_BillingAccount__c;
                }
            }

            //# Raffaele Granato: Tipizzazione
            //[START MOD RM 23/05/2024]  @Author:r.mauriello@almaviva.it @Description: Commentato Tipizzazione per requisito deprecato
            /* Set<String> originValues = new Set<String>{ 'PEC', 'Fax', 'Posta' };
            if (originValues.contains(c.Origin)) {
                if (!queueCanaliAsincroni.isEmpty()) {
                    c.AQP_Macrocategoria__c = String.isEmpty(c.AQP_Macrocategoria__c) ? 'Multicanale' : c.AQP_Macrocategoria__c;
                    c.AQP_Categoria__c = String.isEmpty(c.AQP_Categoria__c) ? '-' : c.AQP_Categoria__c;
                    c.AQP_Sottocategoria__c = String.isEmpty(c.AQP_Sottocategoria__c) ? '-' : c.AQP_Sottocategoria__c;
                    c.OwnerId = queueCanaliAsincroni.get(0).Id;
                }
            }*/
            //# Raffaele Granato: Tipizzazione
            //# A.A. BUG520 #
            if (c.RecordTypeId == AQP_Constants.richiestaInformazioniScrittaIA65_RecordTypeId) {
                c.AQP_Data_Ricezione_PEC_Da_Comune_IA65__c = c.AQP_Data_richiesta__c;
            }
        }

        /*if(casesToInsert.size()>0){
                insert casesToInsert;
            }*/
    }

    public static void setNumeroReparto(List<Case> triggerNew) {
        List<Id> listAbitato = new List<Id>();
        Map<Id, String> repartiMap = new Map<Id, String>();
        for (Case c : triggerNew) {
            System.debug('Abitato ' + c.AQP_Abitato__c);
            if (c.AQP_Abitato__c != null) {
                listAbitato.add(c.AQP_Abitato__c);
            }
        }
        if (listAbitato.size() > 0) {
            List<AQP_Reparti__c> repartoList = [SELECT Id, AQP_Tel_Mobile_Caposquadra__c FROM AQP_Reparti__c WHERE Id IN :listAbitato];
            System.debug('repartoList ' + repartoList);
            for (AQP_Reparti__c reparto : repartoList) {
                repartiMap.put(reparto.Id, reparto.AQP_Tel_Mobile_Caposquadra__c);
            }
            System.debug('repartiMap ' + repartiMap);
        }
        for (Case c : triggerNew) {
            if (repartiMap.size() > 0 && listAbitato.size() > 0) {
                if (c.AQP_Abitato__c != null) {
                    c.AQP_Telefono_CapoReparto__c = repartiMap.get(c.AQP_Abitato__c);
                }
            }
        }
    }

    public static void afterInsert(List<Case> triggerNew, Map<Id, Case> triggerNewMap, Map<Id, Case> triggerOldMap) {
        List<Case> listaCaseManutenzione = new List<Case>();
        List<Case> listCaseTipizzazione = new List<Case>();
        //[START MOD RM 04/10/2023]  @Author:r.mauriello@almaviva.it @Description: Stato Impianto Recesso
        List<Case> listCaseRecesso = new List<Case>();
        Set<String> originValues = new Set<String>{ 'PEC', 'Fax', 'Posta' };

        for (Case c : triggerNew) {
            if (c.AQP_PDF_Automatico__c) {
                listaCaseManutenzione.add(c);
            }
            //# Raffaele Granato: Tipizzazione
            if (originValues.contains(c.Origin)) {
                listCaseTipizzazione.add(c);
            }
            //# Raffaele Granato: Tipizzazione

            //[START MOD RM 04/10/2023]  @Author:r.mauriello@almaviva.it @Description:Stato Impianto Recesso
            if (c.RecordTypeId.equals(AQP_Constants.RECESSO_RECORDTYPEID) && c.AQP_Service_Point__c != null) {
                listCaseRecesso.add(c);
            }
            //[END MOD RM 04/10/2023] @Author:r.mauriello@almaviva.it @Description:Stato Impianto Recesso
        }
        if (listaCaseManutenzione.size() > 0) {
            try {
                manutenzione(listaCaseManutenzione, triggerOldMap);
            } catch (Exception e) {
                //AQP_ErrorLogUtility.createErrorLog('AQP_CaseTriggerHandler', 'afterInsert', '', e.getMessage(), 'Errore Grave', 'AQP_Log_RT');
                System.debug('Errore Grave' + e);
            }
        }
        if (!listCaseTipizzazione.isEmpty()) {
            creaMilestone(listCaseTipizzazione, 'Tipizzazione');
        }
        if (triggerNew.size() == 1) {
            createUlterioriDettagli(triggerNew[0], true);
        }

        if (!listCaseRecesso.isEmpty()) {
            setStatoImpiantoRecesso(listCaseRecesso);
        }
    }

    public static void createUlterioriDettagli(Case c, Boolean checkOrigin) {
        try {
            List<AQP_Tassonomia__c> tassonomia = [SELECT id, AQP_Record_Type_Ulteriori_Dettagli__c FROM AQP_Tassonomia__c WHERE Id = :c.AQP_Tassonomia__c];
            if (tassonomia.size() > 0 && String.isNotBlank(tassonomia[0].AQP_Record_Type_Ulteriori_Dettagli__c) && ((c.Origin != 'WEB' && c.Origin != 'APP' && checkOrigin) || !checkOrigin)) {
                Schema.RecordTypeInfo rti = Schema.SObjectType.AQP_Ulteriori_Dettagli__c.getRecordTypeInfosByDeveloperName().get(tassonomia[0].AQP_Record_Type_Ulteriori_Dettagli__c);
                if (rti != null) {
                    if (c.RecordTypeId == AQP_Constants.VOLTURA_RECORDTYPEID) {
                        //*[START MOD RM 18/04/2024]  @Author:r.mauriello@almaviva.it @Description:Check dello skip insert UD per scenario innovazione voltura
                        if (c.AQP_SkipCreaUltDett__c == false) {
                            AQP_Ulteriori_Dettagli__c udRecord = new AQP_Ulteriori_Dettagli__c();
                            udRecord.Name = c.CaseNumber + ' - Ulteriori Dettagli';
                            udRecord.AQP_Stato__c = 'Aperto';
                            udRecord.AQP_Case__c = c.Id;
                            udRecord.RecordTypeId = rti.getRecordTypeId();
                            Date dataRichiesta = c.AQP_Data_richiesta__c.date();
                            udRecord.AQP_Data_Fine_Contratto__c = dataRichiesta.addYears(4);
                            udRecord.AQP_Impianto__c = '1';
                            udRecord.AQP_Tipo_Richiesta__c = '1';
                            //*[START MOD RM 24/05/2024]  @Author:r.mauriello@almaviva.it @Description:BG-001292
                            try {
                                System.debug('SuperRAF');
                                if (c.AQP_Case_creato_automaticamente__c == true) {
                                    udRecord = popolaUlterioriDettagliContract(c, udRecord);
                                    udRecord = prepopolaUlterioriDettagliSP(c, udRecord);
                                    //[START MOD A.A. 23/09/2024]  @Author:a.alberini@almaviva.it @Description: BG-001668
                                    udRecord = prepopolaDefaultParUlterioriDettagliVoltura(c, udRecord);
                                    if (c.ParentId != null) {
                                        udRecord = recuperaDatiDaParent(c, udRecord);
                                    }
                                    //[END MOD A.A. 23/09/2024] @Author:a.alberini@almaviva.it @Description:
                                }
                                //*[END MOD RM 24/05/2024]  @Author:r.mauriello@almaviva.it @Description:BG-001292
                                insert udRecord;
                            } catch (Exception ex) {
                                AQP_ErrorLogUtility.createErrorLogForCase('AQP_CaseTriggerHandler', 'createUlterioriDettagli', JSON.serialize(c), ex.getMessage(), String.valueOf(ex.getLineNumber()), c.Id, 'AQP_Log_RT');
                                AQP_Ulteriori_Dettagli__c udRecordBlank = new AQP_Ulteriori_Dettagli__c();
                                udRecordBlank.Name = c.CaseNumber + ' - Ulteriori Dettagli';
                                udRecordBlank.AQP_Stato__c = 'Aperto';
                                udRecordBlank.AQP_Case__c = c.Id;
                                udRecordBlank.RecordTypeId = rti.getRecordTypeId();
                                insert udRecordBlank;
                            }
                        }
                        //*[END MOD RM 18/04/2024]  @Author:r.mauriello@almaviva.it @Description:Check dello skip insert UD per scenario innovazione voltura
                    } else if (c.RecordTypeId == AQP_Constants.fornituraOccasionale_RecordTypeId) {
                        AQP_Ulteriori_Dettagli__c udRecord = new AQP_Ulteriori_Dettagli__c();
                        udRecord.Name = c.CaseNumber + ' - Ulteriori Dettagli';
                        udRecord.AQP_Stato__c = 'Aperto';
                        udRecord.AQP_Case__c = c.Id;
                        udRecord.RecordTypeId = rti.getRecordTypeId();
                        udRecord.AQP_Tipo_Richiesta__c = '0';
                        insert udRecord;
                    }
                    /* START MOD 13/02/2024 Author:a.musto@almaviva.it */ else if (c.RecordTypeId == AQP_Constants.SINGOLARIZZAZIONE_RECORDTYPEID) {
                        AQP_Ulteriori_Dettagli__c udRecord = new AQP_Ulteriori_Dettagli__c();
                        udRecord.Name = c.CaseNumber + ' - Ulteriori Dettagli';
                        udRecord.AQP_Stato__c = 'Chiuso';
                        udRecord.AQP_Case__c = c.Id;
                        udRecord.RecordTypeId = rti.getRecordTypeId();
                        udRecord.AQP_Impianto__c = '1';
                        insert udRecord;
                    }
                    /* END MOD 13/02/2024 Author:a.musto@almaviva.it */
                    //[START MOD A.A. 14/02/2024]  @Author:a.alberini@almaviva.it @Description:
                    else if (c.RecordTypeId == AQP_Constants.INNOVAZIONE_SENZA_PREVENTIVO_RECORDTYPEID || c.RecordTypeId == AQP_Constants.INNOVAZIONE_CON_PREVENTIVO_RECORDTYPEID || c.RecordTypeId == AQP_Constants.INNOVAZIONE_CON_VOLTURA_RECORDTYPEID) {
                        AQP_Ulteriori_Dettagli__c udRecord = new AQP_Ulteriori_Dettagli__c();
                        udRecord.Name = c.CaseNumber + ' - Ulteriori Dettagli';
                        udRecord.AQP_Stato__c = 'Aperto';
                        udRecord.AQP_Case__c = c.Id;
                        udrecord.AQP_Tipo_Richiesta__c = '2';
                        udrecord.AQP_Impianto__c = '1';
                        udRecord.RecordTypeId = rti.getRecordTypeId();
                        insert udRecord;
                    }
                    //[END MOD A.A. 14/02/2024] @Author:a.alberini@almaviva.it @Description:
                    else {
                        if (!c.AQP_SkipCreaUltDett__c) {
                            // MOD 12/01/2024 Author:d.basso@almaviva.it
                            AQP_Ulteriori_Dettagli__c udRecord = new AQP_Ulteriori_Dettagli__c();
                            udRecord.Name = c.CaseNumber + ' - Ulteriori Dettagli';
                            udRecord.AQP_Stato__c = 'Aperto';
                            udRecord.AQP_Case__c = c.Id;
                            udRecord.RecordTypeId = rti.getRecordTypeId();
                            insert udRecord;
                        } // MOD 12/01/2024 Author:d.basso@almaviva.it
                    }
                }
            }
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_CaseTriggerHandler', 'afterInsert', '', e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
        }
    }

    //[START MOD A.A. 23/09/2024]  @Author:a.alberini@almaviva.it @Description: BG-001668
    public static AQP_Ulteriori_Dettagli__c recuperaDatiDaParent(Case c, AQP_Ulteriori_Dettagli__c udRecord) {
        List<AQP_Ulteriori_Dettagli__c> lstUltDettInnovazione = [
            SELECT id, AQP_Dettaglio_Uso_Domestico__c, AQP_Moduli_Impegnativi_Contr_Nr__c, AQP_Di_essere__c, AQP_Titolare__c, AQP_Essere_dal__c, AQP_Immobile__c, AQP_Nr_Concessione_edilizia__c, AQP_Data_rilascio_concessione__c, AQP_ComuneConcessione__c, AQP_Disponibilita_Fonti_Idriche__c, AQP_Nr_Componenti_familiari__c, AQP_Dichiarazione_muro_del_contatore__c, AQP_Nr_Autorizzazione_AUA__c, AQP_Data_rilascio_AUA__c, AQP_Dal_Comune__c, AQP_Sezione_urbana__c, AQP_Foglio_di_mappa__c, AQP_Particella__c, AQP_Subalterno_particella__c, AQP_Non_Accatastato__c, AQP_Non_Accatastabile__c, AQP_Tipo_Allaccio_fogna__c, AQP_Tipo_Somministrazione__c, AQP_Tipo_Richiesta__c, AQP_Tipo_allaccio_da_realizzare__c, AQP_Desc_Tipo_Impianto__c, AQP_Impianto__c, AQP_Tipo_di_scarico__c, AQP_Uso_Servizio__c, AQP_Numero_Moduli_Contrattuali__c, AQP_Codice_Ateco__c, AQP_Descrizione__c, AQP_Non_Disalimentabile__c, AQP_Causale_Non_disalimentabilita__c, AQP_Categoria_Attivita__c, AQP_Descrizione_Categoria_Attivita__c, AQP_Documenti_Aggiuntivi__c, AQP_Domanda_in_Sanatoria_presentata_a__c, AQP_Nr_Domanda_Sanatoria__c, AQP_In_Data__c, AQP_Commerciale_Nr__c, AQP_Pubblico_Nr__c, AQP_Abitativo_Nr__c, AQP_Artig_Agric_Ind_Nr__c, AQP_Presenze_stabili__c, AQP_Fontanine_Idranti_Nr__c, AQP_Nr_Contratto_Affitto__c, AQP_Registrato_il__c, AQP_Tipo_fonte_idrica__c, AQP_Gestore__c, AQP_Altro__c, AQP_Disponibilita_servizi_AQP__c, AQP_Comune__c, AQP_Codice__c, AQP_Tipo_Edificio__c, AQP_Nr_Iscrizione__c, AQP_Data_Iscrizione__c, AQP_Regime_IVA__c, AQP_Nr_Autorizzazione__c, AQP_Il__c, AQP_CUP__c, AQP_CUU__c, AQP_CIG__c, AQP_Data_Determina__c, AQP_Determina_Dirigenziale__c, AQP_Codice_Destinatario__c, AQP_Dati_Sensibili__c, AQP_Promo__c, RecordTypeId, AQP_Uso_Servizio_Dipendente__c
            FROM AQP_Ulteriori_Dettagli__c
            WHERE AQP_Case__c = :c.ParentId
            ORDER BY CreatedDate DESC
            LIMIT 1
        ];
        udRecord.AQP_Uso_Servizio__c = lstUltDettInnovazione[0].AQP_Uso_Servizio__c;
        udRecord.AQP_Uso_Servizio_Dipendente__c = lstUltDettInnovazione[0].AQP_Uso_Servizio_Dipendente__c;
        udRecord.AQP_Sezione_Urbana__c = lstUltDettInnovazione[0].AQP_Sezione_Urbana__c;
        udRecord.AQP_Foglio_di_mappa__c = lstUltDettInnovazione[0].AQP_Foglio_di_mappa__c;
        udRecord.AQP_Particella__c = lstUltDettInnovazione[0].AQP_Particella__c;
        udRecord.AQP_Subalterno_particella__c = lstUltDettInnovazione[0].AQP_Subalterno_particella__c;
        udRecord.AQP_Dettaglio_Uso_Domestico__c = lstUltDettInnovazione[0].AQP_Dettaglio_Uso_Domestico__c;
        udRecord.AQP_Moduli_Impegnativi_Contr_Nr__c = lstUltDettInnovazione[0].AQP_Moduli_Impegnativi_Contr_Nr__c;
        udRecord.AQP_Nr_Componenti_familiari__c = lstUltDettInnovazione[0].AQP_Nr_Componenti_familiari__c;
        udRecord.AQP_Codice_Ateco__c = lstUltDettInnovazione[0].AQP_Codice_Ateco__c;
        udRecord.AQP_Immobile__c = lstUltDettInnovazione[0].AQP_Immobile__c;
        udRecord.AQP_Nr_Concessione_edilizia__c = lstUltDettInnovazione[0].AQP_Nr_Concessione_edilizia__c;
        udRecord.AQP_Data_rilascio_concessione__c = lstUltDettInnovazione[0].AQP_Data_rilascio_concessione__c;
        udRecord.AQP_ComuneConcessione__c = lstUltDettInnovazione[0].AQP_ComuneConcessione__c;
        udRecord.AQP_Di_essere__c = lstUltDettInnovazione[0].AQP_Di_essere__c;
        udRecord.AQP_Titolare__c = lstUltDettInnovazione[0].AQP_Titolare__c;
        udRecord.AQP_Essere_dal__c = lstUltDettInnovazione[0].AQP_Essere_dal__c;
        udRecord.AQP_Dichiarazione_muro_del_contatore__c = lstUltDettInnovazione[0].AQP_Dichiarazione_muro_del_contatore__c;
        return udRecord;
    }
    //[END MOD A.A. 23/09/2024] @Author:a.alberini@almaviva.it @Description:

    //[START MOD RM 04/03/2024]  @Author:r.mauriello@almaviva.it @Description: Gestione Ulteriori Dettagli al cambio Tassonomia
    public static void cambioTassonomiaUlterioriDettagli(Case c) {
        List<AQP_Ulteriori_Dettagli__c> ultDettList = [SELECT Id FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c = :c.Id];

        if (!ultDettList.isEmpty()) {
            List<AQP_Ubicazione_Impianto__c> ubImpiantoList = [SELECT Id FROM AQP_Ubicazione_Impianto__c WHERE AQP_Ulteriori_Dettagli__c = :ultDettList[0].Id];
            if (!ubImpiantoList.isEmpty()) {
                delete ubImpiantoList;
            }
            delete ultDettList;
        }
        createUlterioriDettagli(c, false);
    }
    //[END MOD RM 04/03/2024]  @Author:r.mauriello@almaviva.it @Description: Gestione Ulteriori Dettagli al cambio Tassonomia
    public static void ripristinaStatoImpiantoFiglio(Case c) {
        if (String.isNotEmpty(c.AQP_Service_Point__c)) {
            List<vlocity_cmt__ServicePoint__c> impiantiFigliList = [
                SELECT id, AQP_Stato__c
                FROM vlocity_cmt__ServicePoint__c
                WHERE Id = :c.AQP_Service_Point__c AND AQP_Stato__c = :AQP_Constants.IMPIANTO_STATO_NUOVO_ALLACCIO_FIGLIO_IN_CORSO
            ];
            if (!impiantiFigliList.isEmpty()) {
                impiantiFigliList[0].AQP_Stato__c = AQP_Constants.IMPIANTO_STATO_LIBERO;
                update impiantiFigliList;
            }
        }
    }
    /**
     * manutenzione: Metodo per la generazione massiva dei template attraverso il batch per il processo Manutenzione Consumi Non in Linea e per la gestione dei case Contrattualistica Manutenzione Impianti e tronchi
     *
     * @param triggerNew
     * @param triggerOldMap
     *
     * @author :pi.fiumara@almaviva.it
     **/
    public static void manutenzione(List<Case> triggerNew, Map<Id, Case> triggerOldMap) {
        List<Id> listaCaseManutenzioneConsumi = new List<Id>();
        for (Case c : triggerNew) {
            listaCaseManutenzioneConsumi.add(c.Id);
        }
        if (listaCaseManutenzioneConsumi.size() > 0) {
            List<Case> caseListPDF = [
                SELECT CaseNumber, AQP_PDF_Automatico__c, AQP_Tassonomia__r.AQP_PDF_Automatico__c, AQP_Tassonomia__r.AQP_PDF_Automatico__r.Name, AQP_Tassonomia__r.AQP_Generazione_Automatica_PDF__c, RecordTypeId, AQP_Multi_PDF__c, AQP_Categoria__c, AQP_Macrocategoria__c, AQP_Sottocategoria__c, AQP_Contract__r.AQP_Asset__r.vlocity_cmt__ServicePointId__c, AQP_Service_Point__c, AQP_Service_Point__r.vlocity_cmt__PremisesId__r.vlocity_cmt__City__c, AQP_Abitato__r.AQP_Tel_Mobile_Caposquadra__c
                FROM CASE
                WHERE Id IN :listaCaseManutenzioneConsumi
                FOR UPDATE
            ];

            Id BatchId = Database.executeBatch(new AQP_ManutenzioneConsumiBatch(caseListPDF, 0, caseListPDF.size()), 1);
        }
    }

    /* START MOD 28/07/2023 Author:a.musto@almaviva.it TSK: Check Case->Contract without Lookup Filter*/
    public static void checkContract(List<Case> triggerNew) {
        /**
         * Metodo per controllare se il contratto legato al Case è legato al CA e al BP già presente sul case.
         * Se sul Case non ci sono BP e CA li popola prendendo i dati dal contratto legato
         */
        try {
            List<String> contractIds = new List<String>();
            Map<String, Case> caseMap = new Map<String, Case>();
            Map<String, Contract> contractMap = new Map<String, Contract>();
            /*Aggiunta Variabili per popolare sul case i dati dell'abitato*/
            List<Id> servicePointIdList = new List<Id>();
            Map<String, String> servicePointCityMap = new Map<String, String>();
            //# Raffaele Granato: IA66
            //Set<Id> idReparti = new Set<Id>();
            //# Raffaele Granato: IA66
            for (Case c : triggerNew) {
                if (c.AQP_Contract__c != null) {
                    contractIds.add(c.AQP_Contract__c);
                }
                if (c.AQP_ContrattoOriginario__c != null) {
                    contractIds.add(c.AQP_ContrattoOriginario__c);
                }
                if (c.AQP_Nuovo_Contratto__c != null) {
                    contractIds.add(c.AQP_Nuovo_Contratto__c);
                }

                if (!caseMap.containsKey(c.Id)) {
                    caseMap.put(c.Id, c);
                }

                //# Raffaele Granato: IA66
                //idReparti.add(c.AQP_Abitato__c);
                //# Raffaele Granato: IA66
            }

            //# Raffaele Granato: IA66
            //Map<Id, AQP_Reparti__c> mapReparti = new Map<Id, AQP_Reparti__c>([SELECT Id, AQP_Conto_Terzi_Idrico__c, AQP_Conto_Terzi_Fogna__c FROM AQP_Reparti__c WHERE Id IN :idReparti]);
            //# Raffaele Granato: IA66

            System.debug('FixRafNull : ' + contractIds);
            if (contractIds.isEmpty()) {
                return;
            }

            for (Contract c : [SELECT Id, AccountId, Account.ParentId, AQP_Asset__r.vlocity_cmt__ServicePointId__c, StartDate FROM Contract WHERE Id IN :contractIds]) {
                contractMap.put(c.Id, c);
            }

            for (Case c : triggerNew) {
                String caId = c.AQP_BillingAccount__c;
                String bpId = c.AccountId;
                String contractId = '';
                String contractOriginId = '';
                String contractNuovoId = '';
                Boolean isOriginario = false;
                if (c.AQP_Contract__c != null) {
                    contractId = c.AQP_Contract__c;
                }
                if (c.AQP_ContrattoOriginario__c != null) {
                    contractOriginId = c.AQP_ContrattoOriginario__c;
                    isOriginario = true;
                }
                if (c.AQP_Nuovo_Contratto__c != null) {
                    contractNuovoId = c.AQP_Nuovo_Contratto__c;
                }

                if (String.isBlank(contractId) && contractMap.containsKey(contractId) && String.isBlank(contractOriginId)) {
                    continue;
                }

                Contract contr = contractMap.get(contractId);
                Contract contrOrigin = contractMap.get(contractOriginId);
                Contract contrNuovo = contractMap.get(contractNuovoId);

                if (contr != null && String.isBlank(bpId) && String.isBlank(caId) && c.AQP_Processo__c != null && !c.AQP_Processo__c.equalsIgnoreCase(AQP_Constants.NOME_PROCESSO_INNOVAZIONE_VOLTURA) && !c.AQP_Processo__c.equalsIgnoreCase(AQP_Constants.NOME_PROCESSO_VOLTURA)) {
                    c.AQP_BillingAccount__c = contr.AccountId;
                    c.AccountId = contr.Account.ParentId;
                } /*else if (!String.isBlank(bpId) && String.isBlank(caId)) {
                        if (bpId != contr?.Account?.ParentId) {
                            c.addError('Il contratto selezionato non è legato al Account (BP) legato al Case!');
                        } else {
                            c.AQP_BillingAccount__c = contr.AccountId;
                        }
                    } else if (String.isBlank(bpId) && !String.isBlank(caId)) {
                        if (caId != contr.AccountId) {
                            c.addError('Il contratto selezionato non è legato al Billing Account (CA) legato al Case!');
                        } else {
                            c.AccountId = contr.Account.ParentId;
                        }
                    } else if (!String.isBlank(bpId) && !String.isBlank(caId)) {
                        if (caId != contr.AccountId) {
                            c.addError('Il contratto selezionato non è legato al Billing Account (CA) legato al Case!');
                        }
                    }*/
                //[START MOD RM 01/08/2023]  @Author:r.mauriello@almaviva.it @Description:  Aggiunta del servicePoint al case quando non presente e si lega un Contratto. Da capire se va sempre fatto
                //if (c.AQP_Service_Point__c == null) {
                if (contr != null && c.AQP_Processo__c != null && (c.AQP_Processo__c.equalsIgnoreCase(AQP_Constants.NOME_PROCESSO_INNOVAZIONE_VOLTURA) || c.AQP_Processo__c.equalsIgnoreCase(AQP_Constants.NOME_PROCESSO_VOLTURA))) {
                    c.AQP_CA_Uscente__c = contr.AccountId;
                    c.AQP_BP_Uscente__c = contr.Account.ParentId;
                }
                if (contrNuovo != null && c.AQP_Processo__c != null && (c.AQP_Processo__c.equalsIgnoreCase(AQP_Constants.NOME_PROCESSO_INNOVAZIONE_VOLTURA) || c.AQP_Processo__c.equalsIgnoreCase(AQP_Constants.NOME_PROCESSO_VOLTURA))) {
                    c.AQP_BillingAccount__c = contrNuovo.AccountId;
                    c.AccountId = contrNuovo.Account.ParentId;
                }

                c.AQP_Service_Point__c = contr.AQP_Asset__r.vlocity_cmt__ServicePointId__c;
                servicePointIdList.add(c.AQP_Service_Point__c);
                if (c.AQP_Processo__c == AQP_Constants.NOME_PROCESSO_VERIFICA_MONTATO || c.AQP_Processo__c == AQP_Constants.NOME_PROCESSO_VERIFICA_SOSTITUITO || c.AQP_Processo__c == AQP_Constants.NOME_PROCESSO_VERBALE_SOSTITUZIONE_CONTATORE || c.AQP_Processo__c == AQP_Constants.NOME_PROCESSO_VOLTURA) {
                    List<vlocity_cmt__InventoryItem__c> vIt = [SELECT id, vlocity_cmt__SerialNumber__c FROM vlocity_cmt__InventoryItem__c WHERE vlocity_cmt__Status__c = :AQP_Constants.CONTATORE_STATO_ATTIVO AND vlocity_cmt__ServicePointId__c = :c.AQP_Service_Point__c AND RecordTypeId = :AQP_Constants.CONTATORE_RT];
                    if (vIt.size() > 0) {
                        if (c.AQP_Processo__c != AQP_Constants.NOME_PROCESSO_VOLTURA) {
                            c.AQP_Contatore_in_verifica__c = vIt[0].Id;
                        } else {
                            c.AQP_Matricola_Contatore_Da_SP__c = vIt[0].vlocity_cmt__SerialNumber__c;
                        }
                    }
                }
                //}
                //[END MOD RM 01/08/2023]  @Author:r.mauriello@almaviva.it @Description:  Aggiunta del servicePoint al case quando non presente e si lega un Contratto

                //# Raffaele Granato: IA66
                /*if (idsRecordTypeForIA66.contains(c.RecordTypeId) && String.isNotEmpty(c.AQP_Abitato__c)) {
                    if (!mapReparti.isEmpty() && mapReparti.containsKey(c.AQP_Abitato__c) && (mapReparti.get(c.AQP_Abitato__c).AQP_Conto_Terzi_Idrico__c || mapReparti.get(c.AQP_Abitato__c).AQP_Conto_Terzi_Fogna__c)) {
                        c.AQP_Data_Avvio_Indicatore_IA66__c = contr?.StartDate;
                    }
                }*/
                //# Raffaele Granato: IA66
            }
            /**[START MOD 07/09/2023 09:52]@Author:pi.fiumara@almaviva.it @Description:*Aggiunta dell'abitato al case quando si aggiunge il contratto*/
            if (servicePointIdList.size() > 0) {
                List<vlocity_cmt__ServicePoint__c> premiseQuery = [SELECT Id, vlocity_cmt__PremisesId__r.AQP_Frazione__c FROM vlocity_cmt__ServicePoint__c WHERE Id IN :servicePointIdList];
                for (vlocity_cmt__ServicePoint__c servicePointId : premiseQuery) {
                    if (premiseQuery.size() > 0) {
                        servicePointCityMap.put(servicePointId.Id, servicePointId.vlocity_cmt__PremisesId__r.AQP_Frazione__c.toUpperCase());
                    }
                }
                Map<String, Id> mapAbitato = new Map<String, Id>();
                //[START MOD 17/10/2023] @Author:do.migliaccio@almaviva.it @Description: Sostituzione 'AQP_Abitato_ID__c' con 'AQP_Comune__c'
                //List<AQP_Reparti__c> repartoList = [SELECT Id, AQP_Abitato_ID__c FROM AQP_Reparti__c WHERE AQP_Abitato_ID__c IN :servicePointCityMap.values()]; old
                List<AQP_Reparti__c> repartoList = [SELECT Id, AQP_Comune__c, AQP_Comune_SAP__c FROM AQP_Reparti__c WHERE AQP_Comune__c IN :servicePointCityMap.values() OR AQP_Comune_SAP__c IN :servicePointCityMap.values()];
                for (AQP_Reparti__c reparto : repartoList) {
                    //mapAbitato.put(reparto.AQP_Abitato_ID__c, reparto.Id); old
                    mapAbitato.put(reparto.AQP_Comune__c.toUpperCase(), reparto.Id);
                    if (reparto.AQP_Comune_SAP__c != null)
                        mapAbitato.put(reparto.AQP_Comune_SAP__c.toUpperCase(), reparto.Id);
                }
                for (Case c : triggerNew) {
                    //if (c.AQP_Abitato__c == null) {
                    c.AQP_Abitato__c = mapAbitato.get(servicePointCityMap.get(c.AQP_Service_Point__c));
                    //}
                }
                //[END MOD 17/10/2023] @Author:do.migliaccio@almaviva.it @Description: Sostituzione 'AQP_Abitato_ID__c' con 'AQP_Comune__c'
            }
            /**[END MOD 07/09/2023 09:53]@Author:pi.fiumara@almaviva.it @Description: *Aggiunta dell'abitato al case quando si aggiunge il contratto*/
        } catch (Exception e) {
            System.debug('Exception e: ' + e.getMessage() + ' at line ' + e.getLineNumber());
        }
    }
    /* END MOD 28/07/2023 Author:a.musto@almaviva.it TSK: Check Case->Contract without Lookup Filter*/

    /* START MOD 07/09/2023 Author:do.migliaccio@almaviva.it TSK: Check Case->Compilare campi Email&Numero Ricontatto in base al Contact associato al case*/
    public static void checkContact(List<Case> triggerNew) {
        /**
         * Metodo per compilare automaticamente Numero di Ricontatto ed Email di ricontatto a partire dal Contact legato al case.
         */
        try {
            Set<String> contactIdsFromCase = new Set<String>();
            List<Case> caseToUpdate = new List<Case>();
            for (Case c : triggerNew) {
                if (c.ContactId != null && !c.AQP_Case_creato_automaticamente__c) {
                    contactIdsFromCase.add(c.ContactId);
                    caseToUpdate.add(c);
                }
            }

            if (!caseToUpdate.isEmpty()) {
                List<Contact> contactsList = new List<Contact>();
                contactsList = [SELECT Id, Email, MobilePhone, Phone FROM Contact WHERE Id IN :contactIdsFromCase];
                if (!contactsList.isEmpty()) {
                    Map<Id, Contact> mapIdContact = new Map<Id, Contact>(contactsList);

                    for (Case c : caseToUpdate) {
                        if (mapIdContact.get(c.ContactId) != null) {
                            c.AQP_Email_Ricontatto__c = mapIdContact.get(c.ContactId).Email;
                            if (mapIdContact.get(c.ContactId).MobilePhone != null) {
                                c.AQP_Numero_Ricontatto__c = mapIdContact.get(c.ContactId).MobilePhone;
                            } else {
                                c.AQP_Numero_Ricontatto__c = mapIdContact.get(c.ContactId).Phone;
                            }
                        }
                    }
                }
            }
        } catch (Exception e) {
            System.debug('Exception e: ' + e.getMessage() + ' at line ' + e.getLineNumber());
        }
    }

    public static void checkContactBefUpd(List<Case> triggerNew, List<Case> triggerOld) {
        List<Case> caseToUpdate = new List<Case>();
        Map<Id, Case> mapCaseTriggerNew = new Map<Id, Case>(triggerNew);
        Map<Id, Case> mapCaseTriggerOld = new Map<Id, Case>(triggerOld);

        for (Id key : mapCaseTriggerNew.keySet()) {
            if (mapCaseTriggerNew.get(key).ContactId != mapCaseTriggerOld.get(key).ContactId) {
                caseToUpdate.add(mapCaseTriggerNew.get(key));
            }
        }

        if (!caseToUpdate.isEmpty()) {
            checkContact(caseToUpdate);
        }
    }
    /* END MOD 07/09/2023 Author:do.migliaccio@almaviva.it TSK: Check Case->Compilare campi Email&Numero Ricontatto in base al Contact associato al case*/

    //[START MOD 25/10/2023] @Author:do.migliaccio@almaviva.it @Description: Gestione Abitato - Stradario per RT Manutenzione_Tronchi
    /*public static void setAbitatoFromComuneTronco(List<Case> triggerNew) {
        for (Case c : triggerNew) {
            System.debug('ComuneTronco ' + c.AQP_ComuneTronco__c);
            if (c.AQP_ComuneTronco__c != null && c.RecordTypeId.equals(AQP_Constants.MANUTENZIONE_TRONCHI_IMPIANTI_RECORDTYPEID)) {
                c.AQP_Abitato__c = c.AQP_ComuneTronco__c;
            }
        }
    }*/

    /*public static void manageAbitatoForManutenzioneTronchi(List<Case> triggerNew, List<Case> triggerOld) {
        //Metodo che controlla se la via indicata sul case è consistente con i dati dei reparti a DB
        List<Case> caseToCheck = new List<Case>();
        Set<String> repartiIdsFromCase = new Set<String>(); //Per recuperare il Comune associato all'Id Reparto del case in ingresso
        Set<String> stradeFromCase = new Set<String>();
        Map<Id, Case> mapCaseTriggerOld = new Map<Id, Case>(triggerOld);

        for (Case c : triggerNew) {
            Case oldCase = mapCaseTriggerOld.get(c.Id);
            if (c.RecordTypeId == AQP_Constants.MANUTENZIONE_TRONCHI_IMPIANTI_RECORDTYPEID && !c.AQP_TechSkip__c && (c.AQP_ComuneTronco__c != oldcase.AQP_ComuneTronco__c || c.AQP_Via_Tronco__c != oldCase.AQP_Via_Tronco__c)) {
                repartiIdsFromCase.add(c.AQP_ComuneTronco__c);
                stradeFromCase.add(c.AQP_Via_Tronco__c);
                caseToCheck.add(c);
            }
        }
        system.debug('caseToCheck: ' + caseToCheck);
        if (caseToCheck.isEmpty()) {
            return;
        }
        system.debug('stradeFromCase: ' + stradeFromCase);
        List<AQP_Reparti__c> repartiDB = [SELECT Id, AQP_Comune__c FROM AQP_Reparti__c WHERE Id IN :repartiIdsFromCase];
        if (!repartiDB.isEmpty()) {
            Map<Id, AQP_Reparti__c> mapIdReparti = new Map<Id, AQP_Reparti__c>(repartiDB); //Questo lo uso per fare il controllo di comune su case in ingresso = comune in reparto a db
            List<String> comuniDB = new List<String>(); //Questa la uso per fare la query su stradario
            for (AQP_Reparti__c r : repartiDB) {
                comuniDB.add(r.AQP_Comune__c);
            }
            List<AQP_Stradario__c> listStradari = new List<AQP_Stradario__c>();
            listStradari = [SELECT Id, AQP_CITY_PART__c, AQP_STREET__c FROM AQP_Stradario__c WHERE AQP_CITY_PART__c IN :comuniDB AND AQP_STREET__c IN :stradeFromCase];
            system.debug('listStradari: ' + listStradari);
            if (listStradari.isEmpty()) {
                for (Case c : triggerNew) {
                    c.addError('Non è stata trovata la via inserita. Controllare il campo via tronco o inserire una via da  denominarsi');
                }
            } else {
                Map<String, List<String>> mapComuneVie = new Map<String, List<String>>();
                for (AQP_Stradario__c s : listStradari) {
                    if (mapComuneVie.containsKey(s.AQP_CITY_PART__c)) {
                        List<String> listaStrade = mapComuneVie.get(s.AQP_CITY_PART__c);
                        listaStrade.add(s.AQP_STREET__c);
                        mapComuneVie.put(s.AQP_CITY_PART__c, listaStrade);
                    } else {
                        List<String> strade = new List<String>();
                        strade.add(s.AQP_STREET__c);
                        mapComuneVie.put(s.AQP_CITY_PART__c, strade);
                    }
                }
                system.debug('Map Comune Strade: ' + mapComuneVie);
                for (Case c : caseToCheck) {
                    if (!mapComuneVie.get(mapIdReparti.get(c.AQP_ComuneTronco__c).AQP_Comune__c).contains(c.AQP_Via_Tronco__c)) {
                        c.addError('Non è stata trovata la via inserita. Controllare il campo via tronco o inserire una via da  denominarsi');
                    }
                }
            }
        } else {
            for (Case c : triggerNew) {
                c.addError('Non è stata trovata la via inserita. Controllare il campo via tronco o inserire una via da  denominarsi');
            }
        }
    }*/
    //[END MOD 25/10/2023] @Author:do.migliaccio@almaviva.it @Description: Gestione Abitato - Stradario per RT Manutenzione_Tronchi

    /* START MOD 08/08/2023 Author:a.musto@almaviva.it BUG:BG-000021 -> Case chiuso non può essere editabile*/
    public static void checkCaseStatusAndOwner(List<Case> triggerNew, List<Case> triggerOld) {
        Integer sizeList = triggerNew.size();
        List<String> profileIdList = new List<String>();
        for (Profile p : [SELECT Id FROM Profile WHERE Name IN ('AQP Operatore', 'AQP Sola Lettura')]) {
            profileIdList.add(p.Id);
        }
        String userProfileId = UserInfo.getProfileId();
        String userId = UserInfo.getUserId();

        if (!profileIdList.contains(userProfileId)) {
            return;
        }

        List<Id> UserIds = new List<Id>();
        UserIds.add(UserInfo.getUserId());
        for (Integer i = 0; i < sizeList; i++) {
            UserIds.add(triggerOld[i].OwnerId);
        }
        Map<Id, User> mapUserId = new Map<Id, User>([SELECT id, ManagerId, AQP_Allow_MassChangeOwner__c, UserRoleId FROM User WHERE id = :UserIds]);
        Map<Id, RoleInfo> roleInfoHierarchy = getRoleHierarchyWithSuperiorsAndLeafInfo();
        for (Integer i = 0; i < sizeList; i++) {
            Case oldCase = triggerOld[i];
            Case newCase = triggerNew[i];

            if (oldcase.Origin == 'SCM' || (oldCase.Data_Scadenza_Indicatore__c == null && newCase.Data_Scadenza_Indicatore__c != null) || (oldCase.Data_Scadenza_Indicatore__c != null && newCase.Data_Scadenza_Indicatore__c != oldCase.Data_Scadenza_Indicatore__c)) {
                continue;
            }

            /* START MOD 30/10/2023 Author:a.musto@almaviva.it */
            /***
             * Dalla call del 30/10/2023 con Anastasio è emerso che il Case non deve essere modificato in alcun modo una volta chiuso, neanche per essere ri-aperto o ri-lavorato
             */
            /*if (oldCase.Status == 'Chiuso' && newCase.Status == 'Chiuso' && (newCase.AQP_TechSkip__c == false) && (oldCase.AQP_TechSkip__c == false)) {
                    newCase.addError('Non è possibile modificare un Case in stato Chiuso!');
                }*/

            if (oldCase.Status == 'Chiuso' && (newCase.AQP_TechSkip__c == false) && (oldCase.AQP_TechSkip__c == false) && !newCase.AQP_Allow_Oscuramento_Dati__c) {
                newCase.addError('Non è possibile modificare un Case in stato Chiuso!');
            }
            /* END MOD 30/10/2023 Author:a.musto@almaviva.it */

            System.debug('TRIGGER => OldOwnerID => ' + oldCase.OwnerId);
            System.debug('TRIGGER => NewOwnerID => ' + newCase.OwnerId);
            System.debug('TRIGGER => userId => ' + userId);
            User responsabile = mapUserId.get(oldCase.OwnerId);

            User u1 = mapUserId.get(UserInfo.getUserId());
            User u2 = mapUserId.get(oldCase.OwnerId);
            Boolean flagChangeOwner = checkUserRoles(u1, u2, roleInfoHierarchy);
            if (checkFoglia(u1, roleInfoHierarchy) && oldCase.OwnerId.getsobjecttype() == Group.SobjectType && !newCase.AQP_TechSkip__c) {
                newCase.addError('Non è possibile modificare la Coda del case!');
            }
            if (oldCase.OwnerId != newCase.OwnerId && flagChangeOwner && oldCase.OwnerId.getsobjecttype() != Group.SobjectType && !newCase.AQP_TechSkip__c && !newCase.AQP_Allow_Oscuramento_Dati__c) {
                newCase.addError('Non è possibile modificare l\'owner del Case!');
            }

            List<PermissionSetAssignment> psaList = [
                SELECT Id
                FROM PermissionSetAssignment
                WHERE AssigneeId = :UserInfo.getUserId() AND PermissionSet.Name = 'AQP_AllowEditCase'
            ];

            if (psaList.isEmpty()) {
                if (oldCase.AQP_Fase_Successiva__c == newCase.AQP_Fase_Successiva__c && oldCase.AQP_Operazione_Successiva__c == newCase.AQP_Operazione_Successiva__c && oldCase.OwnerId == newCase.OwnerId && userId != newCase.OwnerId && !newCase.AQP_TechSkip__c && !newCase.AQP_Allow_Oscuramento_Dati__c) {
                    System.debug('Entrato nel controllo');
                    newCase.addError('Non è possibile modificare un Case che non hai in carico!');
                }
            }
        }
    }
    /* END MOD 08/08/2023 Author:a.musto@almaviva.it BUG:BG-000021 -> Case chiuso non può essere editabile*/

    //[START MOD RM 04/10/2023]  @Author:r.mauriello@almaviva.it @Description:
    public static void setStatoImpiantoRecesso(List<Case> caseRecessoList) {
        Set<Id> impiantoIdSet = new Set<Id>();
        for (Case c : caseRecessoList) {
            impiantoIdSet.add(c.AQP_Service_Point__c);
        }

        List<vlocity_cmt__ServicePoint__c> impiantoList = [SELECT id, AQP_Stato__c FROM vlocity_cmt__ServicePoint__c WHERE Id IN :impiantoIdSet];
        for (vlocity_cmt__ServicePoint__c sp : impiantoList) {
            sp.AQP_Stato__c = AQP_Constants.IMPIANTO_STATO_RECESSO_IN_CORSO;
        }

        update impiantoList;
    }

    public static void setStatoImpiantoReceduto(List<Case> caseRecessoList) {
        Map<String, Case> impiantoCaseMap = new Map<String, Case>();
        for (Case c : caseRecessoList) {
            if (!impiantoCaseMap.containsKey(c.AQP_Service_Point__c)) {
                impiantoCaseMap.put(c.AQP_Service_Point__c, c);
            }
        }

        //CHECK ESITO
        List<vlocity_cmt__ServicePoint__c> impiantoList = [SELECT id, AQP_Stato__c FROM vlocity_cmt__ServicePoint__c WHERE Id IN :impiantoCaseMap.keyset()];
        for (vlocity_cmt__ServicePoint__c sp : impiantoList) {
            if (impiantoCaseMap.containsKey(sp.Id) && impiantoCaseMap.get(sp.Id).Esito__c != null) {
                if (impiantoCaseMap.get(sp.Id).Esito__c.equals(AQP_Constants.CASE_ESITO_NEGATIVO)) {
                    sp.AQP_Stato__c = AQP_Constants.IMPIANTO_STATO_INSTALLATO;
                } else if (impiantoCaseMap.get(sp.Id).Esito__c.equals(AQP_Constants.CASE_ESITO_POSITIVO)) {
                    sp.AQP_Stato__c = AQP_Constants.IMPIANTO_STATO_RECEDUTO;
                }
            }
        }

        update impiantoList;
    }

    /* START MOD 19/01/2024 Author:d.basso@basso.it */
    public static void setStatoImpiantoLibero(List<Case> caseImpiantoLiberoList) {
        Set<Id> impiantoIdSet = new Set<Id>();
        for (Case c : caseImpiantoLiberoList) {
            impiantoIdSet.add(c.AQP_Service_Point__c);
        }

        List<vlocity_cmt__ServicePoint__c> impiantoList = [SELECT id, AQP_Stato__c FROM vlocity_cmt__ServicePoint__c WHERE Id IN :impiantoIdSet AND AQP_Stato__c != :AQP_Constants.IMPIANTO_STATO_LIBERO];
        for (vlocity_cmt__ServicePoint__c sp : impiantoList) {
            sp.AQP_Stato__c = AQP_Constants.IMPIANTO_STATO_LIBERO;
        }

        update impiantoList;
    }
    /* END MOD 19/01/2024 Author:d.basso@basso.it */
    public static void completaMilestoneChiusura(Set<Id> caseMilestoneIdSet) {
        List<AQP_AreraMilestoneItem__c> amilItemList = [
            SELECT Id, AQP_Suspended__c, AQP_Is_Completed__c, Active__c, AQP_Data_Completamento__c, Indicatore_Arera__r.Name, Case__r.AQP_Data_Invio_Pec_Cliente_IA65__c, Case__r.RecordTypeId, AQP_Expired__c
            FROM AQP_AreraMilestoneItem__c
            WHERE Case__c IN :caseMilestoneIdSet AND Active__c = TRUE
        ];
        if (!amilItemList.isEmpty()) {
            for (AQP_AreraMilestoneItem__c amil : amilItemList) {
                amil.AQP_Is_Completed__c = true;
                amil.AQP_Suspended__c = false;
                amil.Active__c = false;
                amil.AQP_Data_Completamento__c = System.now();
            }
            update amilItemList;
        }
    }
    /* START MOD 17/11/2023 Author:a.musto@almaviva.it CR Blocco Sblocco*/
    public static void checkUnlockBapiBSRecord(List<Case> triggerNew, List<Case> triggerOld) {
        List<String> caseTassIdList = new List<String>();
        List<String> caseIdList = new List<String>();
        List<Case> newCasesList = new List<Case>();

        //Evitare di richiamare stesso case fare confornto on oldStatus != Chiuso e newStatus = Chiuso
        Integer indexSize = triggerNew.size();
        Map<String, Case> newCaseMap = new Map<String, Case>();
        Map<String, Case> oldCaseMap = new Map<String, Case>();
        for (Integer i = 0; i < indexSize; i++) {
            Case oldCase = triggerOld[i];
            Case newCase = triggerNew[i];

            oldCaseMap.put(oldCase.Id, oldCase);
            newCaseMap.put(newCase.Id, newCase);
        }

        for (Case c : triggerNew) {
            Case newCase = newCaseMap.get(c.Id);
            Case oldCase = oldCaseMap.get(c.Id);
            System.debug('#_#newCase.Status => ' + newCase.Status);
            System.debug('#_#oldCase.Status => ' + oldCase.Status);
            if (newCase.Status != AQP_Constants.CASE_STATO_CHIUSO || (newCase.Status == AQP_Constants.CASE_STATO_CHIUSO && oldCase.Status == AQP_Constants.CASE_STATO_CHIUSO)) {
                continue;
            }
            caseTassIdList.add(c.AQP_Tassonomia__c);
            caseIdList.add(c.Id);
            newCasesList.add(c);
        }

        if (caseTassIdList.size() == 0) {
            return;
        }

        List<Fattura__c> fList = [SELECT Id, AQP_Numero_Fattura__c, Case__c, AQP_CheckedPDR__c, Case__r.AQP_Processo__c, RecordTypeId FROM Fattura__c WHERE Case__c IN :caseIdList];
        Map<String, List<Fattura__c>> mapFattCase = new Map<String, List<Fattura__c>>();

        for (Fattura__c f : fList) {
            if ('Fattura Rateizzazione'.equalsIgnoreCase(f.Case__r?.AQP_Processo__c) && !f.AQP_CheckedPDR__c && f.RecordTypeId == AQP_Constants.FATTURE_RATEIZZAZIONE_RECORDTYPEID) {
                continue;
            }

            List<Fattura__c> fListTemp = mapFattCase.get(f.Case__c);

            if (fListTemp == null) {
                fListTemp = new List<Fattura__c>();
            }

            fListTemp.add(f);
            mapFattCase.put(f.Case__c, fListTemp);
        }

        List<AQP_Blocco_Sblocco__c> bsList = [
            SELECT Id, RecordType.Name, AQP_Codice_Processo_Sosp__c, AQP_Codice_Tipo_Sosp__c, AQP_Motivo_Sospensione__c, AQP_Tipo_Sosp__c, AQP_Tassonomia__c, AQP_Tipologia__c
            FROM AQP_Blocco_Sblocco__c
            WHERE AQP_Tassonomia__c IN :caseTassIdList AND RecordType.DeveloperName = 'AQP_Sblocco_RT'
        ];

        if (bsList.size() == 0) {
            return;
        }

        Map<String, List<AQP_Blocco_Sblocco__c>> bsMap = new Map<String, List<AQP_Blocco_Sblocco__c>>();

        for (AQP_Blocco_Sblocco__c bs : bsList) {
            List<AQP_Blocco_Sblocco__c> bsL = new List<AQP_Blocco_Sblocco__c>();
            if (bsMap.get(bs.AQP_Tassonomia__c) != null) {
                bsL = bsMap.get(bs.AQP_Tassonomia__c);
            }
            bsL.add(bs);
            if (bs.AQP_Tipologia__c == null) {
                bsMap.put(bs.AQP_Tassonomia__c, bsL);
            } else if (bs.AQP_Tipologia__c == triggerNew[0].AQP_Tipologia__c) {
                bsMap.put(bs.AQP_Tassonomia__c, bsL);
            }
        }

        String hour = String.valueOf(Datetime.now().hour());
        String min = String.valueOf(Datetime.now().minute() + 1);
        String ss = String.valueOf(Datetime.now().second());
        String year = String.valueOf(Datetime.now().year());

        DateTime now = DateTime.now();
        DateTime minutiAft = now.addMinutes(1);
        string formato = 0 + ' ' + minutiAft.minute() + ' ' + minutiAft.Hour() + ' ' + minutiAft.day() + ' ' + minutiAft.month() + ' ? ' + minutiAft.year();

        AQP_ScheduleBSJob s = new AQP_ScheduleBSJob(bsMap, newCasesList, mapFattCase);
        string uuid = String.valueOf(Crypto.getRandomLong());
        System.schedule('Sblocco Scheduled : ' + uuid.left(10) + ' - ' + String.valueOf(Datetime.now()), formato, s);
        //Id jobId = System.enqueueJob(new AQP_BSBatchCaseQueueable(newCasesList, bsMap, mapFattCase, 'Sblocco'));

        /*for (Case c : newCasesList) {
            List<AQP_Blocco_Sblocco__c> bsListToPass = new List<AQP_Blocco_Sblocco__c>();
            bsListToPass = bsMap.get(c.AQP_Tassonomia__c);
            sendBSBatchAsynchMode(JSON.serialize(c), JSON.serialize(bsListToPass), JSON.serialize(mapFattCase));
        }*/
    }

    @Future(Callout=true)
    public static void sendBSBatchAsynchMode(String cStr, String bsMapStr, String mapFattCaseStr) {
        Case c = (Case) JSON.deserialize(cStr, Case.class);
        List<AQP_Blocco_Sblocco__c> bsList = (List<AQP_Blocco_Sblocco__c>) JSON.deserialize(bsMapStr, List<AQP_Blocco_Sblocco__c>.class);
        Map<String, List<Fattura__c>> mapFattCase = (Map<String, List<Fattura__c>>) JSON.deserialize(mapFattCaseStr, Map<String, List<Fattura__c>>.class);
        Id jobId = System.enqueueJob(new AQP_BSBatchQueueable(c, bsList, mapFattCase, 'Sblocco'));
    }
    /* END MOD 17/11/2023 Author:a.musto@almaviva.it CR Blocco Sblocco*/

    //[START MOD 28/11/2023] @Author:do.migliaccio@almaviva.it @Description: BG-000637 - Solo il gruppo di Concilizione può aprire un case con la radice Legale - Conciliazione Arera
    public static void checkGruppoConciliazione(List<Case> triggerNew, List<Case> triggerOld) {
        //Si suppone che ogni user sia associato ad una skill con la quale fare il check.
        Id currentuserId = UserInfo.getUserId();
        List<ServiceResourceSkill> srkList = [SELECT id, Skill.DeveloperName FROM ServiceResourceSkill WHERE ServiceResource.RelatedRecord.Id = :currentuserId LIMIT 1];
        Integer sizeList = triggerNew.size();
        if (!srkList.isEmpty()) {
            ServiceResourceSkill srk = srkList.get(0);
            for (Integer i = 0; i < sizeList; i++) {
                Case c = triggerNew[i];
                if (triggerOld.size() == 0) {
                    if (String.isNotBlank(c.AQP_Macrocategoria__c) && c.AQP_Macrocategoria__c.equalsIgnoreCase('Legale') && String.isNotBlank(c.AQP_Categoria__c) && c.AQP_Categoria__c.equalsIgnoreCase('conciliazione arera') && srk.Skill.DeveloperName != '' && srk.skill.DeveloperName != AQP_Constants.SKILL_GRUPPO_CONCILIAZIONE) {
                        c.addError('Solo il gruppo di Concilizione può aprire un case con la radice Legale - Conciliazione Arera.');
                    }
                } else {
                    Case oldCase = triggerOld[i];
                    if (oldCase.AQP_Tassonomia__c != c.AQP_Tassonomia__c && String.isNotBlank(c.AQP_Macrocategoria__c) && c.AQP_Macrocategoria__c.equalsIgnoreCase('Legale') && String.isNotBlank(c.AQP_Categoria__c) && c.AQP_Categoria__c.equalsIgnoreCase('conciliazione arera') && srk.Skill.DeveloperName != '' && srk.skill.DeveloperName != AQP_Constants.SKILL_GRUPPO_CONCILIAZIONE) {
                        c.addError('Solo il gruppo di Concilizione può aprire un case con la radice Legale - Conciliazione Arera.');
                    }
                }
            }
        } else {
            for (Integer i = 0; i < sizeList; i++) {
                Case c = triggerNew[i];
                if (triggerOld.size() == 0) {
                    if (String.isNotBlank(c.AQP_Macrocategoria__c) && c.AQP_Macrocategoria__c.equalsIgnoreCase('Legale') && String.isNotBlank(c.AQP_Categoria__c) && c.AQP_Categoria__c.equalsIgnoreCase('conciliazione arera')) {
                        c.addError('Solo il gruppo di Concilizione può aprire un case con la radice Legale - Conciliazione Arera.');
                    }
                } else {
                    Case oldCase = triggerOld[i];
                    if (oldCase.AQP_Tassonomia__c != c.AQP_Tassonomia__c && String.isNotBlank(c.AQP_Macrocategoria__c) && c.AQP_Macrocategoria__c.equalsIgnoreCase('Legale') && String.isNotBlank(c.AQP_Categoria__c) && c.AQP_Categoria__c.equalsIgnoreCase('conciliazione arera')) {
                        c.addError('Solo il gruppo di Concilizione può aprire un case con la radice Legale - Conciliazione Arera.');
                    }
                }
            }
        }
    }
    //[END MOD 28/11/2023] @Author:do.migliaccio@almaviva.it @Description: BG-000637 - Solo il gruppo di Concilizione può aprire un case con la radice Legale - Conciliazione Arera

    //[START MOD A.A. 28/11/2023]  @Author:a.alberini@almaviva.it @Description:
    public static AQP_Ulteriori_Dettagli__c prepopolaUlterioriDettagliSP(Case c, AQP_Ulteriori_Dettagli__c u) {
        List<vlocity_cmt__ServicePoint__c> sp = [
            SELECT
                id,
                vlocity_cmt__PremisesId__r.vlocity_cmt__City__c,
                AQP_Sezione_Urbana__c,
                AQP_Foglio_Catastale__c,
                AQP_Particella_Catastale__c,
                AQP_Subparticella_Subparticella__c,
                AQP_Accessibilita_Contatore__c,
                vlocity_cmt__InstallationType__c,
                AQP_Codice_Catastale_Ubicazione__c,
                AQP_Longitudine__c,
                AQP_Latitiudine__c,
                (
                    SELECT id, AQP_Tipologia_Tariffa__c, vlocity_cmt__PremiseId__r.vlocity_cmt__Floor__c, vlocity_cmt__PremiseId__r.AQP_Frazione__c, RecordType.DeveloperName, AQP_Sede_Tecnica__c, vlocity_cmt__PremiseId__r.vlocity_cmt__State__c, vlocity_cmt__PremiseId__r.vlocity_cmt__StreetAddress__c, vlocity_cmt__PremiseId__r.vlocity_cmt__UnitNumber__c, vlocity_cmt__PremiseId__r.vlocity_cmt__PostalCode__c, vlocity_cmt__PremiseId__r.vlocity_cmt__City__c
                    FROM vlocity_cmt__InventoryItems__r
                    WHERE vlocity_cmt__Status__c = :AQP_Constants.CONTATORE_STATO_ATTIVO
                )
            FROM vlocity_cmt__ServicePoint__c
            WHERE Id = :c.AQP_Service_point__c
        ];
        if (sp.size() > 0) {
            u.AQP_Sezione_urbana__c = sp[0].AQP_Sezione_Urbana__c;
            u.AQP_Foglio_di_mappa__c = (sp[0].AQP_Foglio_Catastale__c);
            u.AQP_Particella__c = (sp[0].AQP_Particella_Catastale__c);
            u.AQP_Subalterno_particella__c = (sp[0].AQP_Subparticella_Subparticella__c);
            u.AQP_Desc_Tipo_Impianto__c = sp[0].vlocity_cmt__InstallationType__c;
            u.AQP_Codice__c = sp[0].AQP_Codice_Catastale_Ubicazione__c;
            if (String.isNotBlank(sp[0].AQP_Codice_Catastale_Ubicazione__c)) {
                List<AQP_Comune_Catastale__c> cs = [SELECT Id FROM AQP_Comune_Catastale__c WHERE AQP_CODICE_COMUNE__c = :sp[0].AQP_Codice_Catastale_Ubicazione__c];
                if (cs.size() > 0) {
                    u.AQP_Comune__c = cs[0].Id;
                }
            }
            List<vlocity_cmt__InventoryItem__c> IvIt = sp[0].vlocity_cmt__InventoryItems__r;
            List<AQP_Ubicazione_Impianto__c> ubImp = new List<AQP_Ubicazione_Impianto__c>();
            List<String> comuniQuery = new List<String>();
            List<String> streetQuery = new List<String>();
            for (vlocity_cmt__InventoryItem__c it : IvIt) {
                comuniQuery.add(it.vlocity_cmt__PremiseId__r?.vlocity_cmt__City__c);
                comuniQuery.add(it.vlocity_cmt__PremiseId__r?.AQP_Frazione__c);
                streetQuery.add(it.vlocity_cmt__PremiseId__r?.vlocity_cmt__StreetAddress__c);
            }
            string comuneSp = sp[0].vlocity_cmt__PremisesId__r?.vlocity_cmt__City__c;
            List<AQP_Info_Manto_Stradale__c> mantoStradale = [SELECT id FROM AQP_Info_Manto_Stradale__c WHERE AQP_Comune__c = :comuneSp];
            List<AQP_Reparti__c> comuniRes = [SELECT id, AQP_Comune__c FROM AQP_Reparti__c WHERE AQP_Comune__c = :comuniQuery];
            List<AQP_Stradario__c> stradarioRes = [SELECT id, AQP_CITY_PART__c, AQP_STREET__c, AQP_HOUSENUM_L__c, AQP_HOUSENUM_H__c, AQP_CITYP_PART__c FROM AQP_Stradario__c WHERE AQP_CITYP_PART__c = :comuniQuery AND AQP_STREET__c = :streetQuery];
            map<string, string> mapRepartiId = new Map<string, string>();
            map<string, List<AQP_Stradario__c>> mapStradarioId = new Map<string, List<AQP_Stradario__c>>();
            for (AQP_Reparti__c r : comuniRes) {
                mapRepartiId.put(r.AQP_Comune__c, r.id);
            }
            for (AQP_Stradario__c s : stradarioRes) {
                string key = s.AQP_CITYP_PART__c + s.AQP_STREET__c;
                if (!mapStradarioId.containsKey(key)) {
                    mapStradarioId.put(key, new List<AQP_Stradario__c>());
                }
                mapStradarioId.get(key).add(s);
            }
            List<AQP_Ubicazione_Impianto__c> ubis = u.Ubicazione_Impianti__r;
            if (ubis.size() > 0) {
                delete ubis;
            }
            for (vlocity_cmt__InventoryItem__c it : IvIt) {
                if (it.RecordType.DeveloperName == 'AQP_Contatore') {
                    u.AQP_Tipo_di_scarico__c = IvIt[0].AQP_Tipologia_Tariffa__c;
                }
                if (c.AQP_Processo__c == 'InnovazionePreventivo' || c.AQP_Processo__c == 'InnovazioneVoltura') {
                    AQP_Ubicazione_Impianto__c ub = new AQP_Ubicazione_Impianto__c();
                    if (it.RecordType.DeveloperName == 'AQP_Contatore') {
                        ub.AQP_Tipo_Impianto__c = 'Idrico';
                        ub.Impianto__c = '0';
                        ub.AQP_CAP__c = it.vlocity_cmt__PremiseId__r?.vlocity_cmt__PostalCode__c;
                        ub.Civico__c = it.vlocity_cmt__PremiseId__r?.vlocity_cmt__UnitNumber__c;
                        ub.Sotto_Civico__c = it.vlocity_cmt__PremiseId__r?.vlocity_cmt__Floor__c;
                        ub.AQP_Via__c = it.vlocity_cmt__PremiseId__r?.vlocity_cmt__StreetAddress__c;
                        ub.AQP_Localita__c = it.vlocity_cmt__PremiseId__r?.vlocity_cmt__City__c;
                        ub.AQP_Provincia__c = it.vlocity_cmt__PremiseId__r?.vlocity_cmt__State__c;
                        ub.AQP_Ulteriori_Dettagli__c = u.Id;
                        ub.AQP_Reparto__c = mapRepartiId.get(it.vlocity_cmt__PremiseId__r?.AQP_Frazione__c);
                        ub.AQP_Longitutine__c = sp[0].AQP_Longitudine__c;
                        ub.AQP_Latitudine__c = sp[0].AQP_Latitiudine__c;
                        string key = it.vlocity_cmt__PremiseId__r?.AQP_Frazione__c + it.vlocity_cmt__PremiseId__r?.vlocity_cmt__StreetAddress__c;
                        List<AQP_Stradario__c> tempStrad = mapStradarioId.get(key);
                        for (AQP_Stradario__c s : tempStrad) {
                            String civico = it.vlocity_cmt__PremiseId__r?.vlocity_cmt__UnitNumber__c;
                            if (civico != null && civico.isNumeric() && Integer.valueOf(civico) >= Integer.valueOf(s.AQP_HOUSENUM_L__c) && Integer.valueOf(civico) <= Integer.valueOf(s.AQP_HOUSENUM_H__c)) {
                                ub.AQP_Stradario__c = s.Id;
                                break;
                            }
                        }
                        if (mantoStradale.size() > 0) {
                            ub.AQP_Info_Manto_Stradale__c = mantoStradale[0].Id;
                        }
                        ubImp.add(ub);
                    } else {
                        ub.AQP_Tipo_Impianto__c = 'Fognante';
                        ub.Impianto__c = '0';
                        ub.AQP_CAP__c = it.vlocity_cmt__PremiseId__r?.vlocity_cmt__PostalCode__c;
                        ub.Civico__c = it.vlocity_cmt__PremiseId__r?.vlocity_cmt__UnitNumber__c;
                        ub.Sotto_Civico__c = '';
                        ub.AQP_Via__c = it.vlocity_cmt__PremiseId__r?.vlocity_cmt__StreetAddress__c;
                        ub.AQP_Localita__c = it.vlocity_cmt__PremiseId__r?.vlocity_cmt__City__c;
                        ub.AQP_Provincia__c = it.vlocity_cmt__PremiseId__r?.vlocity_cmt__State__c;
                        ub.AQP_Ulteriori_Dettagli__c = u.Id;
                        ub.AQP_Reparto__c = mapRepartiId.get(it.vlocity_cmt__PremiseId__r?.AQP_Frazione__c);
                        ub.AQP_Cod_Ubic_App_Fogna__c = it.AQP_Sede_Tecnica__c;
                        string key = it.vlocity_cmt__PremiseId__r?.AQP_Frazione__c + it.vlocity_cmt__PremiseId__r?.vlocity_cmt__StreetAddress__c;
                        List<AQP_Stradario__c> tempStrad = mapStradarioId.get(key);
                        for (AQP_Stradario__c s : tempStrad) {
                            String civico = it.vlocity_cmt__PremiseId__r?.vlocity_cmt__UnitNumber__c;
                            if (civico != null && civico.isNumeric() && Integer.valueOf(civico) >= Integer.valueOf(s.AQP_HOUSENUM_L__c) && Integer.valueOf(civico) <= Integer.valueOf(s.AQP_HOUSENUM_H__c)) {
                                ub.AQP_Stradario__c = s.Id;
                                break;
                            }
                        }
                        ubImp.add(ub);
                    }
                }
            }
            insert ubImp;
        }
        return u;
    }

    public static AQP_Ulteriori_Dettagli__c popolaUlterioriDettagliContract(Case c, AQP_Ulteriori_Dettagli__c u) {
        List<Contract> contr = new List<Contract>();
        if (c.AQP_Contract__c != null) {
            contr = [
                SELECT id, AQP_Comune_immobile_da_servire__c, vlocity_cmt__ContractType__c, AQP_Altro_titolo__c, AQP_Data_Di_essere__c, AQP_Uso_Servizio__c, AQP_Settore_Industriale__c, AQP_Proprieta_del_muro__c, AQP_Tipo_allacciamento_fogna__c, AQP_Nr_Allacciamenti_fogna__c, AQP_Data_allacciamento_fogna__c, AQP_Comune_allacciamento_fogna__c, AQP_Operando_AF_MODCO__c, AQP_Operando_AF_NUMCO__c, AQP_Tipo_immobile_da_servire__c, AQP_Nr_immobile_da_servire__c, AQP_Data_immobile_da_servire__c
                FROM Contract
                WHERE id = :c.AQP_Contract__c
            ];
        } else {
            contr = [
                SELECT id, AQP_Comune_immobile_da_servire__c, vlocity_cmt__ContractType__c, AQP_Altro_titolo__c, AQP_Data_Di_essere__c, AQP_Uso_Servizio__c, AQP_Settore_Industriale__c, AQP_Proprieta_del_muro__c, AQP_Tipo_allacciamento_fogna__c, AQP_Nr_Allacciamenti_fogna__c, AQP_Data_allacciamento_fogna__c, AQP_Comune_allacciamento_fogna__c, AQP_Operando_AF_MODCO__c, AQP_Operando_AF_NUMCO__c, AQP_Tipo_immobile_da_servire__c, AQP_Nr_immobile_da_servire__c, AQP_Data_immobile_da_servire__c
                FROM Contract
                WHERE id = :c.AQP_ContrattoOriginario__c
            ];
        }

        if (contr.size() > 0) {
            List<AQP_Comune_Catastale__c> comList = [SELECT Id, Name FROM AQP_Comune_Catastale__c WHERE Name = :contr[0].AQP_Comune_immobile_da_servire__c LIMIT 1];
            if (comList.size() > 0) {
                u.AQP_ComuneConcessione__c = comList[0].Id;
            }
            if (contr[0].AQP_Operando_AF_NUMCO__c != null) {
                u.AQP_Moduli_Impegnativi_Contr_Nr__c = Decimal.valueOf(contr[0].AQP_Operando_AF_NUMCO__c);
            }
            u.AQP_Di_essere__c = contr[0].vlocity_cmt__ContractType__c;
            u.AQP_Titolare__c = contr[0].AQP_Altro_titolo__c;
            u.AQP_Essere_dal__c = contr[0].AQP_Data_Di_essere__c;
            u.AQP_Dichiarazione_muro_del_contatore__c = contr[0].AQP_Proprieta_del_muro__c;
            u.AQP_Uso_Servizio__c = contr[0].AQP_Uso_Servizio__c;
            u.AQP_Uso_Servizio_Dipendente__c = contr[0].AQP_Uso_Servizio__c;
            if (contr[0].AQP_Operando_AF_MODCO__c != null) {
                u.AQP_Nr_Componenti_familiari__c = Decimal.valueOf(contr[0].AQP_Operando_AF_MODCO__c);
            }

            u.AQP_Immobile__c = contr[0]?.AQP_Tipo_immobile_da_servire__c;
            u.AQP_Nr_Concessione_edilizia__c = contr[0]?.AQP_Nr_immobile_da_servire__c;
            u.AQP_Data_rilascio_concessione__c = contr[0]?.AQP_Data_immobile_da_servire__c;
            List<AQP_Codici_Ateco__c> CodAte = [SELECT id FROM AQP_Codici_Ateco__c WHERE AQP_Codice_Ateco__c = :contr[0].AQP_Settore_Industriale__c];
            if (CodAte.size() > 0) {
                u.AQP_Codice_Ateco__c = CodAte[0]?.Id;
            }
            u.AQP_Tipo_Allaccio_fogna__c = contr[0].AQP_Tipo_allacciamento_fogna__c;
        }
        return u;
    }
    //[END MOD A.A. 28/11/2023] @Author:a.alberini@almaviva.it @Description:

    public static AQP_Ulteriori_Dettagli__c prepopolaDefaultParUlterioriDettagliVoltura(Case c, AQP_Ulteriori_Dettagli__c u) {
        u.AQP_Nr_Componenti_familiari__c = null;
        u.AQP_Immobile__c = null;
        u.AQP_Nr_Concessione_edilizia__c = null;
        u.AQP_ComuneConcessione__c = null;
        u.AQP_Di_essere__c = null;
        u.AQP_Titolare__c = null;
        u.AQP_Essere_dal__c = null;
        u.AQP_Data_rilascio_concessione__c = null;
        u.AQP_Tipo_Allaccio_fogna__c = null;
        return u;
    }

    public static AQP_Ulteriori_Dettagli__c resetDefaultParUlterioriDettagliVoltura(Case c, AQP_Ulteriori_Dettagli__c u) {
        u.AQP_Tipo_Somministrazione_Dipendente__c = null;
        u.AQP_Dettaglio_Uso_Domestico__c = null;
        u.AQP_Desc_Tipo_Impianto__c = null;
        u.AQP_Uso_Servizio_Dipendente__c = null;
        u.AQP_Tipo_di_scarico__c = null;
        u.AQP_Non_Disalimentabile__c = null;
        u.AQP_Causale_Non_disalimentabilita__c = null;
        u.AQP_Moduli_Impegnativi_Contr_Nr__c = null;
        //u.AQP_Data_Fine_Contratto__c = null;
        u.AQP_Codice_Ateco__c = null;
        u.AQP_Documenti_Aggiuntivi__c = null;
        u.AQP_Nr_Domanda_Sanatoria__c = null;
        u.AQP_In_Data__c = null;
        u.AQP_Domanda_in_Sanatoria_presentata_a__c = null;
        u.AQP_Abitativo_Nr__c = null;
        u.AQP_Commerciale_Nr__c = null;
        u.AQP_Pubblico_Nr__c = null;
        u.AQP_Disponibilita_Fonti_Idriche__c = null;
        u.AQP_Tipo_fonte_idrica__c = null;
        u.AQP_Gestore__c = null;
        u.AQP_Altro__c = null;
        u.AQP_Dichiarazione_muro_del_contatore__c = null;
        u.AQP_Nr_Contratto_Affitto__c = null;
        u.AQP_Registrato_il__c = null;
        u.AQP_Dal_Comune__c = null;
        u.AQP_Il__c = null;
        u.AQP_Nr_Autorizzazione__c = null;
        u.AQP_Nr_Autorizzazione_AUA__c = null;
        u.AQP_Data_rilascio_AUA__c = null;
        u.AQP_Comune__c = null;
        u.AQP_Codice__c = null;
        u.AQP_Sezione_urbana__c = null;
        u.AQP_Foglio_di_mappa__c = null;
        u.AQP_Particella__c = null;
        u.AQP_Subalterno_particella__c = null;
        u.AQP_Tipo_Edificio__c = null;
        u.AQP_Dati_Sensibili__c = null;
        u.AQP_Promo__c = null;
        u.AQP_Domiciliazione_bancaria__c = null;
        u.AQP_BIC_SWIFT__c = null;
        return u;
    }

    /* START MOD 06/12/2023 Author:a.musto@almaviva.it TSK -> BG-000542*/
    public static void checkDettagliRichiestaCase(List<Case> triggerNew, List<Case> triggerOld) {
        Integer caseSizesList = triggerNew.size();
        for (Integer i = 0; i < caseSizesList; i++) {
            Case oldCase = triggerOld[i];
            Case newCase = triggerNew[i];

            /* START MOD 04/03/2024 Author:a.musto@almaviva.it => Modifica campo dettaglio richiesta in Description*/

            /*if (newCase.AQP_Fase__c == '1' || oldCase.AQP_Dettaglio_Richiesta__c == newCase.AQP_Dettaglio_Richiesta__c) {
                continue;
            }*/
            if (newCase.AQP_Fase__c == '1' || oldCase.Description == newCase.Description) {
                continue;
            }

            /* END MOD 04/03/2024 Author:a.musto@almaviva.it => Modifica campo dettaglio richiesta in Description*/

            newCase.addError('il campo "Dettaglio Richiesta" è modificabile solo al primo step!');
        }
    }
    /* END MOD 06/12/2023 Author:a.musto@almaviva.it TSK -> BG-000542*/
    public static void checkTipologiaFatturazione(List<Case> triggerNew, List<Case> triggerOld) {
        Integer caseSizesList = triggerNew.size();
        for (Integer i = 0; i < caseSizesList; i++) {
            Case oldCase = triggerOld[i];
            Case newCase = triggerNew[i];
            if (newCase.AQP_Fase__c == '1' || oldCase.AQP_Tipologia__c == newCase.AQP_Tipologia__c || !newCase.AQP_Processo__c.equalsIgnoreCase('Fattura Rateizzazione')) {
                continue;
            }
            newCase.addError('il campo "Tipologia" è modificabile solo al primo step!');
        }
    }
    /* START MOD 06/12/2023 Author:a.musto@almaviva.it TSK -> BG-000459*/
    public static void checkDataRichiestaClienteCase(List<Case> triggerNew, List<Case> triggerOld) {
        Integer caseSizesList = triggerNew.size();
        for (Integer i = 0; i < caseSizesList; i++) {
            Case oldCase = triggerOld[i];
            Case newCase = triggerNew[i];

            if (newCase.AQP_Fase__c == '1' || oldCase.AQP_Data_richiesta__c == newCase.AQP_Data_richiesta__c) {
                continue;
            }

            newCase.addError('il campo "Data ric. richiesta cliente" è modificabile solo al primo step!');
        }
    }
    /* END MOD 06/12/2023 Author:a.musto@almaviva.it TSK -> BG-000459*/
    public static void checkModificaBP(List<Case> triggerNew, List<Case> triggerOld) {
        Integer caseSizesList = triggerNew.size();
        for (Integer i = 0; i < caseSizesList; i++) {
            Case oldCase = triggerOld[i];
            Case newCase = triggerNew[i];

            if (newCase.AQP_Fase__c == '1' || oldCase.AccountId == newCase.AccountId || newCase.AQP_Allow_Oscuramento_Dati__c) {
                continue;
            }

            newCase.AccountId.addError('il BP è modificabile solo al primo step!');
        }
    }

    public static void checkModificaCA(List<Case> triggerNew, List<Case> triggerOld) {
        Integer caseSizesList = triggerNew.size();
        for (Integer i = 0; i < caseSizesList; i++) {
            Case oldCase = triggerOld[i];
            Case newCase = triggerNew[i];

            if (newCase.AQP_Fase__c == '1' || oldCase.AQP_BillingAccount__c == newCase.AQP_BillingAccount__c || newCase.AQP_Allow_Oscuramento_Dati__c) {
                continue;
            }

            newCase.AQP_BillingAccount__c.addError('il CA è modificabile solo al primo step!');
        }
    }

    /* START MOD 10/01/2024 Author:a.musto@almaviva.it BUG BG-000654*/
    public static void checkDigitareFatturaField(List<Case> triggerNew, List<Case> triggerOld) {
        Integer caseSizesList = triggerNew.size();
        List<String> idCaseList = new List<String>();
        Map<String, Integer> caseNumFattMap = new Map<String, Integer>();

        for (Case c : triggerNew) {
            if (!c.AQP_Testo_Tassonomia__c.startsWith('Fatturazione - Verifica Incassi') && !c.AQP_Testo_Tassonomia__c.startsWith('Fatturazione PA - Errore Esito')) {
                continue;
            }
            idCaseList.add(c.Id);
            caseNumFattMap.put(c.Id, 0);
        }

        if (idCaseList.size() == 0) {
            return;
        }

        List<Fattura__c> fattList = [SELECT Id, Case__c FROM Fattura__c WHERE Case__c IN :idCaseList];
        for (Fattura__c f : fattList) {
            Integer numFatt = caseNumFattMap.get(f.Case__c);
            numFatt += 1;
            caseNumFattMap.put(f.Case__c, numFatt);
        }

        for (Integer i = 0; i < caseSizesList; i++) {
            Case oldCase = triggerOld[i];
            Case newCase = triggerNew[i];

            if (!newCase.AQP_Testo_Tassonomia__c.startsWith('Fatturazione - Verifica Incassi') && !newCase.AQP_Testo_Tassonomia__c.startsWith('Fatturazione PA - Errore Esito')) {
                continue;
            }

            Integer numFatt = caseNumFattMap.get(newCase.Id);

            if (String.isNotBlank(newCase.AQP_Digitare_fatture_SD__c) && numFatt > 0) {
                newCase.addError('Non è possibile popolare il campo "Digitare fatture SD" se ci sono fatture allegate!');
            }
        }
    }
    /* END MOD 10/01/2024 Author:a.musto@almaviva.it BUG BG-000654*/

    /* START MOD 16/01/2024 Author:a.musto@almaviva.it BG-000836*/
    public static void checkMulticanaleOriginBefore(List<Case> triggerNew) {
        System.debug('##Dentro checkMulticanaleOriginBefore');
        for (Case c : triggerNew) {
            if (String.isBlank(c.AQP_Processo__c)) {
                continue;
            }

            if (!c.AQP_Processo__c.equalsIgnoreCase('MulticanaleDaRiclassificare')) {
                continue;
            }

            String origin = c.Origin;
            if (origin.equalsIgnoreCase('web') || origin.equalsIgnoreCase('app')) {
                c.AQP_Canale_di_ingresso__c = 'WEB';
            }
        }
    }
    /* END MOD 16/01/2024 Author:a.musto@almaviva.it BG-000836*/

    /* START MOD 19/01/2024 Author:d.basso@almaviva.it */
    public static void checkCaseNuovoContrattoCambioParent(List<Case> triggerNew, List<Case> triggerOld) {
        Set<Id> parentIds = new Set<Id>();
        for (Integer i = 0; i < triggerNew.size(); i++) {
            if (triggerNew[i].AQP_Sottocategoria__c.equalsIgnoreCase('Nuovo Contratto') && triggerOld[i].ParentId != triggerNew[i].ParentId && triggerNew[i].ParentId != null) {
                parentIds.add(triggerNew[i].ParentId);
            }
        }
        if (!parentIds.isEmpty()) {
            Map<Id, Case> parentCaseMap = new Map<Id, Case>(
                [
                    SELECT AQP_Service_Point__c, AQP_Abitato__c, AQP_Service_Point__r.AQP_Stato__c
                    FROM Case
                    WHERE Id IN :parentIds
                ]
            );
            for (Integer i = 0; i < triggerNew.size(); i++) {
                if (triggerNew[i].AQP_Sottocategoria__c.equalsIgnoreCase('Nuovo Contratto') && triggerOld[i].ParentId != triggerNew[i].ParentId) {
                    if (triggerNew[i].ParentId != null) {
                        Case caseNA = parentCaseMap.get(triggerNew[i].ParentId);
                        if (caseNA != null) {
                            if (!triggerNew[i].AQP_Case_creato_automaticamente__c && !caseNA.AQP_Service_Point__r.AQP_Stato__c.equalsIgnoreCase(AQP_Constants.IMPIANTO_STATO_LIBERO)) {
                                triggerNew[i].addError('Non è possibile associare un impianto non libero');
                            } else {
                                triggerNew[i].AQP_Service_Point__c = caseNA.AQP_Service_Point__c;
                                triggerNew[i].AQP_Abitato__c = caseNA.AQP_Abitato__c;
                                System.debug('caseTriggerHandler - update service point: ' + triggerNew[i].AQP_Service_Point__c);
                            }
                        }
                    } else {
                        triggerNew[i].AQP_Service_Point__c = null;
                    }
                }
            }
        }
    }
    /* END MOD 19/01/2024 Author:d.basso@almaviva.it */

    /* START MOD 25/01/2024 Author:a.musto@almaviva.it TSK -> BG-000462*/
    public static void cleanMotivoRiassagnazioneCase(List<Case> triggerNew, List<Case> triggerOld) {
        Integer listSize = triggerNew.size();
        for (Integer i = 0; i < listSize; i++) {
            Case newCase = triggerNew[i];
            Case oldCase = triggerOld[i];

            if (String.isBlank(oldCase.AQP_Motivo_Riassegnazione__c)) {
                continue;
            }

            if (String.isNotBlank(oldCase.AQP_Motivo_Riassegnazione__c) && oldCase.AQP_TechSkip__c && !newCase.AQP_TechSkip__c) {
                newCase.AQP_Motivo_Riassegnazione__c = null;
            }
        }
    }
    /* END MOD 25/01/2024 Author:a.musto@almaviva.it TSK -> BG-000462*/
    public static void cleanContractAndCA(List<Case> triggerNew, List<Case> triggerOld) {
        Integer listSize = triggerNew.size();
        for (Integer i = 0; i < listSize; i++) {
            Case newCase = triggerNew[i];
            Case oldCase = triggerOld[i];
            if ((newCase.AQP_Categoria__c.equalsIgnoreCase('Nuova Somministrazione') && newCase.AQP_Sottocategoria__c.equalsIgnoreCase('Nuovo Allaccio')) && (newCase.AQP_Step__c == 1) && !(oldCase.AQP_Categoria__c.equalsIgnoreCase('Nuova Somministrazione') && oldCase.AQP_Sottocategoria__c.equalsIgnoreCase('Nuovo Allaccio'))) {
                newCase.AQP_Service_Point__c = null;
                newCase.AQP_Contract__c = null;
                newCase.AQP_BillingAccount__c = null;
            } else if ((newCase.AQP_Categoria__c.equalsIgnoreCase('Voltura') && newCase.AQP_Sottocategoria__c.equalsIgnoreCase('Servizio') && !(oldCase.AQP_Categoria__c.equalsIgnoreCase('Voltura') && oldCase.AQP_Sottocategoria__c.equalsIgnoreCase('Servizio'))) || (newCase.AQP_Categoria__c.equalsIgnoreCase('Voltura') && newCase.AQP_Sottocategoria__c.equalsIgnoreCase('Con innovazione senza preventivo') && !(oldCase.AQP_Categoria__c.equalsIgnoreCase('Voltura') && oldCase.AQP_Sottocategoria__c.equalsIgnoreCase('Con innovazione senza preventivo'))) || (newCase.AQP_Categoria__c.equalsIgnoreCase('Nuova Somministrazione') && newCase.AQP_Sottocategoria__c.equalsIgnoreCase('Nuovo Contratto') && !(oldCase.AQP_Categoria__c.equalsIgnoreCase('Nuova Somministrazione') && oldCase.AQP_Sottocategoria__c.equalsIgnoreCase('Nuovo Contratto'))) || (newCase.AQP_Categoria__c.equalsIgnoreCase('Voltura con Innovazione') && newCase.AQP_Sottocategoria__c.equalsIgnoreCase('Con preventivo') && !(oldCase.AQP_Categoria__c.equalsIgnoreCase('Voltura con Innovazione') && oldCase.AQP_Sottocategoria__c.equalsIgnoreCase('Con preventivo'))) || (newCase.AQP_Categoria__c.equalsIgnoreCase('Fattura') && newCase.AQP_Sottocategoria__c.equalsIgnoreCase('Rateizzazione') && !(oldCase.AQP_Categoria__c.equalsIgnoreCase('Fattura') && oldCase.AQP_Sottocategoria__c.equalsIgnoreCase('Rateizzazione'))) && newCase.AQP_Step__c == 1) {
                newCase.AQP_Contract__c = null;
                newCase.AQP_BillingAccount__c = null;
            }
        }
    }

    public class RoleInfo {
        public UserRole role;
        public Boolean isLeaf;
        public List<Id> superiors;

        public RoleInfo(UserRole role, Boolean isLeaf, List<Id> superiors) {
            this.role = role;
            this.isLeaf = isLeaf;
            this.superiors = superiors;
        }
    }

    public static Map<Id, RoleInfo> getRoleHierarchyWithSuperiorsAndLeafInfo() {
        // Query all roles
        List<UserRole> allRoles = [SELECT Id, Name, ParentRoleId FROM UserRole];
        // Create a map to hold the hierarchy and leaf information
        Map<Id, RoleInfo> roleHierarchyMap = new Map<Id, RoleInfo>();
        // Create a temporary map to easily find roles by their Id
        Map<Id, UserRole> roleMap = new Map<Id, UserRole>();
        for (UserRole role : allRoles) {
            roleMap.put(role.Id, role);
        }
        // Create a set to track all roles that are parents
        Set<Id> parentRoleIds = new Set<Id>();
        for (UserRole role : allRoles) {
            if (role.ParentRoleId != null) {
                parentRoleIds.add(role.ParentRoleId);
            }
        }

        // Iterate through all roles to build the hierarchy
        for (UserRole role : allRoles) {
            // Initialize the list of superior roles for the current role
            List<Id> superiorRoles = new List<Id>();

            // Traverse upwards in the hierarchy using ParentRoleId
            Id parentId = role.ParentRoleId;
            while (parentId != null) {
                UserRole parentRole = roleMap.get(parentId);
                if (parentRole != null) {
                    superiorRoles.add(parentRole.Id);
                    parentId = parentRole.ParentRoleId;
                } else {
                    break; // Prevent infinite loop in case of data inconsistency
                }
            }
            // Determine if the role is a leaf
            Boolean isLeaf = !parentRoleIds.contains(role.Id);
            // Add the role info to the map
            roleHierarchyMap.put(role.Id, new RoleInfo(role, isLeaf, superiorRoles));
        }
        return roleHierarchyMap;
    }

    public static Boolean checkUserRoles(User userId1, User userId2, Map<Id, RoleInfo> roleInfoHierarchy) {
        // Ottieni i ruoli di entrambi gli utenti
        try {
            User responsabile = userId1;
            User owner = userId2;

            Id userRoleId1 = responsabile.UserRoleId;
            Id userRoleId2 = owner.UserRoleId;

            if (userRoleId1 == null || userRoleId2 == null) {
                System.debug('Uno o entrambi gli utenti non hanno un ruolo definito.');
                return true;
            }

            // Verifica se il ruolo di userId1 è una foglia
            Boolean isLeaf = roleInfoHierarchy.get(userRoleId1).isLeaf;
            if (isLeaf) {
                System.debug('Il ruolo dell\'utente 1 è una foglia.');
                return true;
            } else {
                System.debug('Il ruolo dell\'utente 1 NON è una foglia.');
            }

            // Ottieni tutti i ruoli superiori di userId1
            Boolean flagSelfRole = (responsabile == owner);
            List<Id> user2ParentRoles = getParentRoles(userRoleId2, flagSelfRole, roleInfoHierarchy);

            // Verifica se userId1 è superiore a userId2
            Boolean isUser1Higher = user2ParentRoles.contains(userRoleId1);

            // Output risultati

            if (isUser1Higher) {
                System.debug('Il ruolo dell\'utente 1 è superiore al ruolo dell\'utente 2.');
            } else {
                System.debug('Il ruolo dell\'utente 1 NON è superiore al ruolo dell\'utente 2.');
                return true;
            }
            return false;
        } catch (Exception e) {
            return true;
        }
    }

    public static Boolean checkFoglia(User userId1, Map<Id, RoleInfo> roleInfoHierarchy) {
        // Ottieni i ruoli di entrambi gli utenti
        try {
            User owner = userId1;

            Id userRoleId1 = owner.UserRoleId;

            if (userRoleId1 == null) {
                System.debug('Uno o entrambi gli utenti non hanno un ruolo definito.');
                return true;
            }

            Boolean isLeaf = roleInfoHierarchy.get(userRoleId1).isLeaf;
            if (isLeaf) {
                System.debug('Il ruolo dell\'utente 1 è una foglia.');
                return true;
            } else {
                System.debug('Il ruolo dell\'utente 1 NON è una foglia.');
            }
            return false;
        } catch (Exception e) {
            return true;
        }
    }

    // Funzione per ottenere tutti i parent roles
    public static List<Id> getParentRoles(Id roleId, Boolean flagSelfRole, Map<Id, RoleInfo> roleInfoHierarchy) {
        List<Id> parentRoles = roleInfoHierarchy.get(roleId).superiors;
        if (flagSelfRole) {
            parentRoles.add(roleId);
        }
        return parentRoles;
    }
}