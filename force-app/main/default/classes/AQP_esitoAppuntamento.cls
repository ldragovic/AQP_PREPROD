/**************
 *
 *
 *    *Authors: Raffaele Mauriello
 *    *Description: Revisione Completa della classe esito appuntamento per gestire le nuove evolutive e rework avvenuti
 *    *Data: 20/02/2024
 *    *TestClass
 *
 *
 *************/

@RestResource(urlMapping='/esitoAppuntamento')
global class AQP_esitoAppuntamento {
    global class Response {
        String SFCaseNumber { get; set; }
        String IntegrationStatus { get; set; }
        String IntegrationMessage { get; set; }
    }
    public class TemplateComunicazione {
        String templateDevNamePEC { get; set; }
        String templateDevNameSMS { get; set; }
    }
    public class Comunicazione {
        String subject { get; set; }
        String body { get; set; }
    }
    public class InfoEsito {
        String causaleEsitoAppuntamento { get; set; }
        Boolean changes { get; set; }
        String docVincolante { get; set; }
        String firmaContratto { get; set; }
        String firmaPreventivo { get; set; }
        Boolean impiantoFiglio { get; set; }
        String tipoLavoroFogna { get; set; }
        String idAppuntamento { get; set; }
        String tipoServizio { get; set; }
        String MatricolaContatore { get; set; }
        String tipoLavoroIdrico { get; set; }
    }

    //[START MOD CC 24/10/2023] @Author: Carmine Calvanese @Description:Lista dei campi da controllare nei Changes
    public static List<String> campiToCheck = new List<String>{ 'PROVINCIA_RECAPITO_BOLLETTA', 'P_IVA', 'LUOGO_NASCITA', 'INDIRIZZO_RECAPITO_BOLLETTA', 'EMAIL', 'COD_FISCALE', 'EMAIL_PEC', 'DENOM_RECAPITO_BOLLETTA', 'CODICE_BP', 'CODICE_CA', 'CIVICO_RECAPITO_BOLLETTA', 'CAP_RECAPITO_BOLLETTA', 'SOTTOCIVICO_RECAPITO_BOLLETTA', 'PROVINCIA_RECAPITO_BOLLETTA', 'PRESSO_RECAPITO_BOLLETTA', 'LOCALITA_RECAPITO_BOLLETTA', 'COMUNE_RECAPITO_BOLLETTA', 'CASELLA_RECAPITO_BOLLETTA', 'SETTORE_INDUSTRIALE', 'RAG_SOC_INT', 'SESSO', 'PERSONA_FISICA_GIURIDICA', 'NUMERO_DI_REGISTRO_IMPRESA', 'LUOGO_REGISTRAZIONE_IMPRESA', 'COMUNE_AMMINISTRATIVO', 'TEL_INT', 'TEL_2_INT', 'SOTTOCIVICO_INT', 'NOME_INT', 'NAZIONE_INT', 'INDIRIZZO_INT', 'COMUNE_INT', 'COGNOME_INT', 'CIVICO_INT', 'CAP_INT' };
    public static List<String> campiToCheckInnovazioneWeb = new List<String>{ 'P_IVA', 'LUOGO_NASCITA', 'EMAIL', 'COD_FISCALE', 'EMAIL_PEC', 'CODICE_BP', 'CODICE_CA', 'SETTORE_INDUSTRIALE', 'RAG_SOC_INT', 'SESSO', 'PERSONA_FISICA_GIURIDICA', 'NUMERO_DI_REGISTRO_IMPRESA', 'LUOGO_REGISTRAZIONE_IMPRESA', 'COMUNE_AMMINISTRATIVO', 'TEL_INT', 'TEL_2_INT', 'SOTTOCIVICO_INT', 'NOME_INT', 'NAZIONE_INT', 'INDIRIZZO_INT', 'COMUNE_INT', 'COGNOME_INT', 'CIVICO_INT', 'CAP_INT' };
    //[END MOD CC 24/10/2023] @Author: Carmine Calvanese @Description:Lista dei campi da controllare nei Changes
    public static List<String> processiInvioComunicazioniPECSMSList = new List<String>{ AQP_Constants.NOME_PROCESSO_NUOVO_ALLACCIO };

    //*VARIABILI GENERALI PER LE LOGICHE DEL SERVIZIO
    public static Case caseToWork = new Case();
    public static String idTicket;
    public static InfoEsito infoEsitoGeocall;
    public static AQP_EsitoGeoCallWrapper wrp = new AQP_EsitoGeoCallWrapper();
    public static Response rsp = new Response();
    public static List<AQP_Config_Esito_GeoCall__c> operationToDoList = new List<AQP_Config_Esito_GeoCall__c>();
    public static String esito;
    public static String nomeInt;
    public static String esitoReturn;
    public static Integer indexEsitoEsistenza = 1; // Controllo Non Superato o Non eseguito
    public static AQP_Appuntamento__c appuntamentoOfCase = new AQP_Appuntamento__c();

    //*NOMI SERVIZI INTEGRAZIONE
    public static final String ESITO_APPUNTAMENTO_GEOCALL = 'esito appuntamento GeoCall';
    public static final String ATTESA_ESITO_ODL = 'attesa esito odl';

    @HttpPost
    global static Response esitoAppuntamento() {
        try {
            RestRequest request = RestContext.request;
            System.debug('request' + request.requestBody.toString());
            wrp = (AQP_EsitoGeoCallWrapper) JSON.deserialize(request.requestBody.toString(), AQP_EsitoGeoCallWrapper.class);
            wrp.Appuntamento.TIPO_SCARICO = wrp.Appuntamento.TTIPO_SCARICO;
            if (wrp.CaseNumber != null && wrp.IdAppuntamentoAgenda != null) {
                List<Case> caseList = [
                    SELECT id, Status, AQP_Migrato__c, AQP_Impianto_Padre__c, AQP_Ticket_Id__c, AQP_Nuovo_Allaccio_Figlio__c, ParentId, Parent.AQP_Processo__c, AQP_Abitato__r.AQP_Comune__c, AQP_Abitato__c, AQP_Data_Scadenza_Preventivo__c, AQP_Check_Scadenza_Preventivo__c, AQP_Processo__c, AQP_Contract__r.AQP_Unit_di_lettura__c, AQP_Firma_Contratto_Geocall__c, AQP_Service_Point__c, AQP_Service_Point__r.AQP_Stato__c, AQP_Service_Point__r.vlocity_cmt__InstallationType__c, Origin, (SELECT Id FROM Appuntamenti__r WHERE AQP_Id_Appuntamento__c = :wrp.IdAppuntamentoAgenda LIMIT 1)
                    FROM Case
                    WHERE AQP_TICKET_ID__c = :wrp.CaseNumber
                    LIMIT 1
                ];
                if (!caseList.isEmpty()) {
                    List<AQP_Appuntamento__c> appuntamentoList = new List<AQP_Appuntamento__c>();
                    //TODO Verificare la correttezza del processo NOME_PROCESSO_NUOVO_ALLACCIO_MIGRATO
                    if (caseList[0].AQP_Processo__c == AQP_Constants.NOME_PROCESSO_NUOVO_ALLACCIO_MIGRATO && caseList[0].Status == AQP_Constants.CASE_STATO_CHIUSO && caseList[0].AQP_Migrato__c == true) {
                        List<Case> caseNuovoContrattoList = [
                            SELECT id, Status, AQP_Migrato__c, Parent.AQP_TICKET_ID__c, AQP_Impianto_Padre__c, AQP_Ticket_Id__c, AQP_Nuovo_Allaccio_Figlio__c, ParentId, Parent.AQP_Processo__c, AQP_Abitato__r.AQP_Comune__c, AQP_Abitato__c, AQP_Data_Scadenza_Preventivo__c, AQP_Check_Scadenza_Preventivo__c, AQP_Processo__c, AQP_Contract__r.AQP_Unit_di_lettura__c, AQP_Firma_Contratto_Geocall__c, AQP_Service_Point__c, AQP_Service_Point__r.AQP_Stato__c, AQP_Service_Point__r.vlocity_cmt__InstallationType__c, Origin, (SELECT Id FROM Appuntamenti__r WHERE AQP_Id_Appuntamento__c = :wrp.IdAppuntamentoAgenda LIMIT 1)
                            FROM Case
                            WHERE Parent.AQP_TICKET_ID__c = :wrp.CaseNumber AND AQP_Processo__c = :AQP_Constants.NOME_PROCESSO_NUOVO_CONTRATTO AND Status != :AQP_Constants.CASE_STATO_CHIUSO AND AQP_Migrato__c = TRUE
                            LIMIT 1
                        ];
                        if (!caseNuovoContrattoList.isEmpty()) {
                            if (caseNuovoContrattoList[0].Appuntamenti__r != null) {
                                caseToWork = caseNuovoContrattoList[0];
                                appuntamentoList = caseNuovoContrattoList[0].Appuntamenti__r;
                            } else {
                                handleErrorResponse('Id appuntamento Nuovo Contratto ' + wrp.IdAppuntamentoAgenda + ' non presente in piattaforma', 'KO');
                            }
                        } else {
                            handleErrorResponse('Il sistema non è riuscito a recuperare nessun ticket di Nuovo Contratto associato al ticket ' + wrp.CaseNumber, 'KO');
                        }
                    } else {
                        if (caseList[0].Appuntamenti__r != null) {
                            caseToWork = caseList[0];
                            appuntamentoList = caseList[0].Appuntamenti__r;
                        } else {
                            handleErrorResponse('Id appuntamento ' + wrp.IdAppuntamentoAgenda + ' non presente in piattaforma', 'KO');
                        }
                    }
                    if (!appuntamentoList.isEmpty()) {
                        appuntamentoOfCase = appuntamentoList[0];
                        infoEsitoGeocall = retrieveInfoEsito(wrp, caseToWork);
                        idTicket = retrieveIdTicket(wrp);
                        if (infoEsitoGeocall != null) {
                            /** [START MOD FI 16/09/2024-15:07]  @Author:f.irrissuto@almaviva.it @Description: Verifica di coerenza dati - > Evolutiva BG-001468 **/
                            Boolean checkCoerenzaDatiGeocall = verificaCoerenzaDati(infoEsitoGeocall, wrp.IdDocumentiConsegnati);
                            if (checkCoerenzaDatiGeocall) {
                                return handleProcess(request);
                            } else {
                                handleErrorResponse('Coerenza dati non corretta, documentazione non vincolante per allaccio (N) e nessun documento da consegnare', 'KO');
                            }
                            /** [END MOD FI 16/09/2024-15:07]  @Author:f.irrissuto@almaviva.it @Description: Verifica di coerenza dati - > Evolutiva BG-001468 **/
                        } else {
                            handleErrorResponse('Impossibile elaborare le informazioni dell esito', 'OK'); //DIAMO OK A GEOCALL MA KO SU SF
                        }
                    } else {
                        handleErrorResponse('Id Appuntamento non trovato in piattaforma', 'KO');
                    }
                } else {
                    handleErrorResponse('Ticket ' + wrp.CaseNumber + ' non presente in piattaforma', 'KO');
                }
            } else {
                handleErrorResponse('Ticket non trovato, mancata valorizzazione nella richiesta del caseNumber o dell idAppuntamentoAgenda', 'KO');
            }
        } catch (Exception e) {
            handleErrorResponse('ERROR EXCEPTION: ' + e.getMessage() + ' at line ' + e.getLineNumber(), 'KO');
        }

        return rsp;
    }
    public static void chiusuraCausaleAttesa(Id caseId, String nomeIntegrazione) {
        if (String.isNotEmpty(nomeIntegrazione)) {
            String causale;
            if (nomeIntegrazione.equalsIgnoreCase(ATTESA_ESITO_ODL)) {
                causale = 'In attesa Esito OdL';
            } else if (nomeIntegrazione.equalsIgnoreCase(ESITO_APPUNTAMENTO_GEOCALL)) {
                causale = 'Attesa Esito Sopralluogo';
            }
            if (String.isNotEmpty(causale)) {
                List<AQP_Causale_d_attesa__c> causAttList = [SELECT Id, AQP_Causale__c, AQP_Data_Chiusura__c, AQP_Case__c, CreatedDate, AQP_Stato_Causale__c FROM AQP_Causale_d_attesa__c WHERE AQP_Case__c = :caseId AND AQP_Causale__c = :causale AND AQP_Stato_Causale__c = :AQP_Constants.CAUSALE_ATTESA_STATO_APERTA ORDER BY CreatedDate DESC LIMIT 1];
                if (!causAttList.isEmpty()) {
                    causAttList[0].AQP_Data_Chiusura__c = Datetime.now();
                    causAttList[0].AQP_chiusura_automatica__c = true;
                    causAttList[0].AQP_Stato_Causale__c = AQP_Constants.CAUSALE_ATTESA_STATO_CHIUSA;
                    try {
                        update causAttList[0];
                    } catch (Exception e) {
                        AQP_ErrorLogUtility.createErrorLog('AQP_esitoAppuntamento', 'chiusuraCausaleAttesa', 'caseId: ' + caseId, e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
                    }
                }
            }
        }
    }
    /**
     * [END MOD FI]  @Author:f.irrissuto@almaviva.it @Description: chiusura causale attesa esito sopralluogo
     *
     * @param idAppuntamento
     * @param ubicazioneFogneList
     **/
    public static void gestioneUbicazioniFogne(Id idAppuntamento, List<AQP_WFSap_AttivitaPreventivazione.Ubicazione_fogna> ubicazioneFogneList) {
        List<AQP_Ubicazione_Impianto__c> ubiListToInsert = new List<AQP_Ubicazione_Impianto__c>();
        Map<String, AQP_Stradario__c> ubiStradMap = new Map<String, AQP_Stradario__c>();
        if (!ubicazioneFogneList.isEmpty() && idAppuntamento != null) {
            //[START MOD RM 29/03/2024]  @Author:r.mauriello@almaviva.it @Description:BG-1003 Ricavo Vie da CodiceTratto
            Set<String> keyCodiceTrattoSet = new Set<String>();
            for (AQP_WFSap_AttivitaPreventivazione.Ubicazione_fogna ubi : ubicazioneFogneList) {
                //TODOAQP_ID_Codice_Tratto_Via__c == via_fogna da confermare
                if (ubi.via_fogna != null) {
                    keyCodiceTrattoSet.add(ubi.via_fogna);
                }
            }
            if (!keyCodiceTrattoSet.isEmpty()) {
                List<AQP_Stradario__c> stradList = [SELECT Id, AQP_ID_Codice_Tratto_Via__c, Name, AQP_key_MS__c FROM AQP_Stradario__c WHERE AQP_ID_Codice_Tratto_Via__c IN :keyCodiceTrattoSet];
                if (!stradList.isEmpty()) {
                    for (AQP_Stradario__c sdr : stradList) {
                        ubiStradMap.put(sdr.AQP_ID_Codice_Tratto_Via__c, sdr);
                    }
                }
            }

            for (AQP_WFSap_AttivitaPreventivazione.Ubicazione_fogna ubi : ubicazioneFogneList) {
                AQP_Ubicazione_Impianto__c ubiInst = new AQP_Ubicazione_Impianto__c();
                //[START MOD RM 27/03/2024]  @Author:r.mauriello@almaviva.it @Description:BG-1003
                ubiInst.RecordTypeId = AQP_Constants.UBICAZIONE_FOGNA_RECORDTYPEID;
                ubiInst.AQP_Proiezione_MT_Fogna__c = ubi.proiezione_mt_fogna;
                ubiInst.AQP_Fogna_Consortile_Ubicazione__c = ubi.fogna_consortile;
                ubiInst.AQP_Cod_Ubic_App_Fogna__c = ubi.cod_ubic_app_fogna;
                ubiInst.AQP_Id_Ubicazione__c = ubi.id_ubicazione;
                ubiInst.AQP_Da_Ubicare_Fogna__c = ubi.da_ubicare_fogna;
                if (ubi.via_fogna != null && ubiStradMap.containsKey(ubi.via_fogna)) {
                    ubiInst.AQP_Stradario__c = ubiStradMap.get(ubi.via_fogna).Id;
                    ubiInst.AQP_Via__c = ubiStradMap.get(ubi.via_fogna).Name;
                }
                ubiInst.AQP_Via4__c = ubi.via4_fogna;
                ubiInst.Civico__c = ubi.civico_fogna;
                ubiInst.Sotto_Civico__c = ubi.sottocivico_fogna;
                ubiInst.AQP_Longitutine__c = ubi.longitudine;
                ubiInst.AQP_Latitudine__c = ubi.latitudine;
                ubiInst.Impianto__c = '1'; //da ubicare
                ubiInst.AQP_Appuntamento__c = idAppuntamento;
                ubiInst.AQP_Data_Attivazione_Allacciamento__c = ubi.data_attivazione_allacciamento;
                ubiListToInsert.add(ubiInst);
            }
            if (!ubiListToInsert.isEmpty()) {
                insert ubiListToInsert;
            }
        }
    }
    //[START MOD CC 08/11/2023] @Author: Carmine Calvanese @Description:Metodo per la modifica del impianto
    public static Boolean checkModificaImpianto(Case casetoWork, AQP_EsitoGeoCallWrapper wrp) {
        Boolean modifica = false;
        //get ulteriori dettagli case
        List<AQP_Ulteriori_Dettagli__c> udList = [SELECT id, AQP_Desc_Tipo_Impianto__c FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c = :caseToWork.Id AND AQP_Stato__c = :AQP_Constants.ULTERIORI_DETTAGLI_STATO_CHIUSO];
        if (!udList.isEmpty() && casetoWork.AQP_Service_Point__r.vlocity_cmt__InstallationType__c != null && udList[0].AQP_Desc_Tipo_Impianto__c != null) {
            AQP_Mappa__c tipoImpiantoMappa = AQP_Mappa__c.getValues(casetoWork.AQP_Service_Point__r.vlocity_cmt__InstallationType__c);
            if (tipoImpiantoMappa != null) {
                String tipoImpiantoSP = tipoImpiantoMappa.AQP_Valore__c;
                AQP_Mappa__c tipoImpiantoMappa_2 = AQP_Mappa__c.getValues(udList[0].AQP_Desc_Tipo_Impianto__c);
                if (tipoImpiantoMappa_2 != null) {
                    String tipoImpiantoApiFromUD = tipoImpiantoMappa_2.AQP_Valore__c;
                    if (tipoImpiantoSP != tipoImpiantoApiFromUD && tipoImpiantoSP == 'IDRICO' && tipoImpiantoApiFromUD == 'INTEGRATO') {
                        modifica = true;
                        return modifica;
                    }
                }
            }
        }
        return modifica;
    }
    //[END MOD CC 08/11/2023] @Author: Carmine Calvanese @Description:Metodo per la modifica del impianto

    //[START MOD RM 27/12/2023]  @Author:r.mauriello@almaviva.it @Description: Gestione Documenti Geocall - Arrivano in unica stringa sia i consegnati che gli acquisiti
    public static void gestioneCodiciChecklistGeocall(String caseId, String documentiGeocall) {
        try {
            if (!String.isBlank(documentiGeocall)) {
                List<AQP_Checklist_Item__c> checklistItemList = [
                    SELECT id, AQP_Case__c, AQP_Codice_Documento__c, AQP_Acquisito__c, AQP_Obbligatorio_per_l_esecuzione__c
                    FROM AQP_Checklist_Item__c
                    WHERE AQP_Case__c = :caseId
                ];

                Map<String, AQP_Checklist_Item__c> codiceChecklistMap = new Map<String, AQP_Checklist_Item__c>();
                for (AQP_Checklist_Item__c ch : checklistItemList) {
                    if (!codiceChecklistMap.containsKey(ch.AQP_Codice_Documento__c)) {
                        codiceChecklistMap.put(ch.AQP_Codice_Documento__c, ch);
                    }
                }
                List<String> listaDocumenti = documentiGeocall.split('_');
                List<String> documentiConsegnati = listaDocumenti[0].remove('DocConsegnati:').split(';');
                List<String> documentiDaConsegnare = listaDocumenti[1].remove('DocDaConsegnare:').split(';');

                List<AQP_Checklist_Item__c> chListToUpdate = new List<AQP_Checklist_Item__c>();
                if (!codiceChecklistMap.isEmpty()) {
                    for (String codiceAquisiti : documentiConsegnati) {
                        if (codiceChecklistMap.containsKey(codiceAquisiti)) {
                            AQP_Checklist_Item__c cItem = codiceChecklistMap.get(codiceAquisiti);
                            cItem.AQP_Acquisito__c = true;
                            chListToUpdate.add(cItem);
                            //*[START MOD RM 28/05/2024]  @Author:r.mauriello@almaviva.it @Description: BG-001359
                            Integer tempIndex = checklistItemList.indexOf(cItem);
                            if (tempIndex != null) {
                                checklistItemList.remove(tempIndex);
                            }
                            //*[END MOD RM 28/05/2024]  @Author:r.mauriello@almaviva.it @Description: BG-001359
                        }
                    }

                    for (String codiceDaConsegnare : documentiDaConsegnare) {
                        if (codiceChecklistMap.containsKey(codiceDaConsegnare)) {
                            AQP_Checklist_Item__c cItem = codiceChecklistMap.get(codiceDaConsegnare);
                            cItem.AQP_Acquisito__c = false;
                            cItem.AQP_Obbligatorio_per_l_esecuzione__c = 'Y';
                            chListToUpdate.add(cItem);
                            //*[START MOD RM 28/05/2024]  @Author:r.mauriello@almaviva.it @Description: BG-001359
                            Integer tempIndex = checklistItemList.indexOf(cItem);
                            if (tempIndex != null) {
                                checklistItemList.remove(tempIndex);
                            }
                            //*[END MOD RM 28/05/2024]  @Author:r.mauriello@almaviva.it @Description: BG-001359
                        }
                    }

                    if (!chListToUpdate.isEmpty()) {
                        update chListToUpdate;
                    }
                }

                //*[START MOD RM 28/05/2024]  @Author:r.mauriello@almaviva.it @Description: BG-001359
                for (AQP_Checklist_Item__c cToClean : checklistItemList) {
                    cToClean.AQP_Acquisito__c = false;
                    cToClean.AQP_Obbligatorio_per_l_esecuzione__c = 'N';
                }
                update checklistItemList;
                //*[END MOD RM 28/05/2024]  @Author:r.mauriello@almaviva.it @Description: BG-001359
            }
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_esitoAppuntamento', 'gestioneCodiciChecklistGeocall', caseId + ' ' + documentiGeocall, e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
        }
    }
    //[END MOD RM 27/12/2023]  @Author:r.mauriello@almaviva.it @Description: Gestione Documenti Geocall
    @future(callout=true)
    public static void riattivaMotoreEsitoAppuntamento(String caseId, String esito, String nomeInt) {
        Map<String, Object> ipOutput = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService('AQP_Riattiva_Motore', new Map<String, Object>{ 'caseId' => caseId, 'ritorno' => esito, 'nomeIntegrazione' => nomeInt }, new Map<String, Object>());
    }
    public static void invioComunicazioneSMSPEC(String caseId, String appId, Boolean attesaInvioPerDocVincolante) {
        try {
            List<Case> caseList = [
                SELECT Id, AQP_Email_Ricontatto__c, AQP_Numero_Ricontatto__c, ContactId, (SELECT Id, AQP_CausaleEsitoAppuntamento__c, AQP_Concordato__c, AQP_Data_Esito_Sopralluogo__c, AQP_TIPO_ALLACCIO_DA_REALIZZARE__c, AQP_TIPO_USO__c, AQP_VIA_ACQUA__c, AQP_IdTicketOriginario__c, AQP_TICKET_IMPIANTO_PADRE__c, AQP_Case__r.AQP_Data_Scadenza_Preventivo__c, AQP_FirmaPreventivo__c, AQP_DocVincolante__c, AQP_DATA_PREVENTIVO__c, AQP_Via_edificio__c, AQP_Via4_edificio__c, AQP_Civico_edificio__c FROM Appuntamenti__r WHERE Id = :appId LIMIT 1)
                FROM Case
                WHERE Id = :caseId
                LIMIT 1
            ];
            if (!caseList.isEmpty()) {
                List<AQP_Appuntamento__c> appuntamentoList = caseList[0].Appuntamenti__r;
                if (!appuntamentoList.isEmpty()) {
                    TemplateComunicazione templateEmail = retrieveEmailTemplate(appuntamentoList[0], attesaInvioPerDocVincolante);
                    if (templateEmail != null) {
                        List<EmailTemplate> emailTemplateList = new List<EmailTemplate>();
                        Boolean comunicazionePEC = false;
                        Boolean comunicazioneSMS = false;
                        if (String.isNotBlank(caseList[0].AQP_Email_Ricontatto__c) && String.isNotEmpty(templateEmail.templateDevNamePEC)) {
                            emailTemplateList = [SELECT Id, DeveloperName, Subject, Body FROM EmailTemplate WHERE DeveloperName = :templateEmail.templateDevNamePEC LIMIT 1];
                            comunicazionePEC = true;
                        } else if (String.isNotBlank(caseList[0].AQP_Numero_Ricontatto__c) && String.isNotEmpty(templateEmail.templateDevNameSMS)) {
                            emailTemplateList = [SELECT Id, DeveloperName, Subject, Body FROM EmailTemplate WHERE DeveloperName = :templateEmail.templateDevNameSMS LIMIT 1];
                            comunicazioneSMS = true;
                        }
                        if (!emailTemplateList.isEmpty()) {
                            Messaging.SingleEmailMessage email = Messaging.renderStoredEmailTemplate(emailTemplateList[0].Id, caseList[0].ContactId, caseList[0].Id);
                            Comunicazione com = new comunicazione();
                            com = replaceCustomValue(email, appuntamentoList[0]);
                            if (com != null) {
                                if (comunicazionePEC) {
                                    Boolean esitoInsertCom = AQP_Utility.creaRecordComunicazione(caseList[0], com.subject, com.body, AQP_Constants.COMUNICAZIONI_PEC_RECORDTYPEID);
                                    if (!esitoInsertCom) {
                                        AQP_ErrorLogUtility.createErrorLog('AQP_esitoAppuntamento', 'invioComunicazioneSMSPEC', 'Case Id: ' + caseList[0].Id + ' - App Id: ' + appuntamentoList[0].Id, 'Inserimento record comunicazione non riuscito', '0', 'AQP_Log_RT');
                                    }
                                } else if (comunicazioneSMS) {
                                    //[START MOD RM 22/03/2024]  @Author:r.mauriello@almaviva.it @Description:Modifica Nuovo Gestione SMS
                                    AQP_Comunicazioni__c comunicazioneSmsToInsert = new AQP_Comunicazioni__c();
                                    comunicazioneSmsToInsert.AQP_Oggetto_PEC__c = com.subject;
                                    comunicazioneSmsToInsert.AQP_Body__c = com.subject;
                                    comunicazioneSmsToInsert.AQP_Stato__c = 'Da Inviare';
                                    comunicazioneSmsToInsert.AQP_Case__c = caseList[0].Id;
                                    comunicazioneSmsToInsert.RecordTypeId = AQP_Constants.COMUNICAZIONI_SMS_RECORDTYPEID;
                                    comunicazioneSmsToInsert.AQP_EmailTo__c = caseList[0].AQP_Numero_Ricontatto__c;
                                    insert comunicazioneSmsToInsert;
                                    //[END MOD RM 22/03/2024]  @Author:r.mauriello@almaviva.it @Description:Modifica Nuovo Gestione SMS
                                }
                            }
                        }
                    }
                }
            }
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_esitoAppuntamento', 'invioComunicazioneSMSPEC', 'App Id: ' + appId, e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
        }
    }
    public static TemplateComunicazione retrieveEmailTemplate(AQP_Appuntamento__c app, Boolean attesaPerDocVinc) {
        TemplateComunicazione templateCom = new TemplateComunicazione();
        if (String.isNotBlank(app.AQP_CausaleEsitoAppuntamento__c)) {
            String templateUniqueNamePEC;
            String templateUniqueNameSMS;
            if (app.AQP_CausaleEsitoAppuntamento__c == '2') {
                templateUniqueNamePEC = 'AQP_Appuntamento_ripianificato_su_richiesta_cliente_Causale_geocall_2';
                templateUniqueNameSMS = 'AQP_Appuntamento_ripianificato_su_richiesta_cliente_Causale_geocall_2_SMS';
            } else if (app.AQP_CausaleEsitoAppuntamento__c == '3') {
                templateUniqueNamePEC = 'AQP_Appuntamento_ripianificato_causa_gestore_Causale_geocall_3';
                templateUniqueNameSMS = 'AQP_Appuntamento_ripianificato_causa_gestore_Causale_geocall_3_SMS';
            } else if (app.AQP_CausaleEsitoAppuntamento__c == '4') {
                if (app.AQP_Concordato__c == '1') {
                    templateUniqueNamePEC = 'AQP_Esito_non_fattibile_Causale_geocall_4_appuntamento_conc_SI';
                    templateUniqueNameSMS = 'AQP_Esito_non_fattibile_Causale_geocall_4_appuntamento_conc_SI_SMS';
                } else if (app.AQP_Concordato__c == '0') {
                    templateUniqueNamePEC = 'AQP_Esito_non_fattibile_Causale_geocall_4_appuntamento_conc_NO';
                    templateUniqueNameSMS = 'AQP_Esito_non_fattibile_Causale_geocall_4_appuntamento_conc_NO_SMS';
                }
            } else if (app.AQP_CausaleEsitoAppuntamento__c == '9') {
                if (app.AQP_Concordato__c == '1') {
                    templateUniqueNamePEC = 'AQP_Intestatario_errato_Causale_geocall_9_e_appuntamento_conc_SI';
                    templateUniqueNameSMS = 'AQP_Intestatario_errato_Causale_geocall_9_e_appuntamento_conc_SI_SMS';
                } else if (app.AQP_Concordato__c == '0') {
                    templateUniqueNamePEC = 'AQP_Intestatario_errato_Causale_geocall_9_e_appuntamento_conc_NO';
                    templateUniqueNameSMS = 'AQP_Intestatario_errato_Causale_geocall_9_e_appuntamento_conc_NO_SMS';
                }
            } else if (app.AQP_CausaleEsitoAppuntamento__c == '11') {
                if (app.AQP_Concordato__c == '1') {
                    templateUniqueNamePEC = 'AQP_Necessita_autorizzazione_AUA_Causale_geocall_11_e_appuntamento_conc_SI';
                    templateUniqueNameSMS = 'AQP_Necessita_autorizzazione_AUA_Causale_geocall_11_e_appuntamento_conc_SI_SMS';
                } else if (app.AQP_Concordato__c == '0') {
                    templateUniqueNameSMS = 'AQP_Necessita_autorizzazione_AUA_Causale_geocall_11_e_appuntamento_conc_NO_SMS';
                    templateUniqueNamePEC = 'AQP_Necessita_autorizzazione_AUA_Causale_geocall_11_e_appuntamento_conc_NO';
                }
            } else if (app.AQP_CausaleEsitoAppuntamento__c == '12') {
                templateUniqueNamePEC = 'AQP_Assenza_del_cliente_su_Appuntamento_concordato_Causale_geocall_12';
                templateUniqueNameSMS = 'AQP_Assenza_del_cliente_su_Appuntamento_concordato_Causale_geocall_12_SMS';
            } else if (app.AQP_CausaleEsitoAppuntamento__c == '14') {
                if (app.AQP_Concordato__c == '1') {
                    templateUniqueNamePEC = 'AQP_Rinuncia_appuntamento_concordato_Causale_geocall_14_Appuntamento_conc_SI';
                    templateUniqueNameSMS = 'AQP_Rinuncia_appuntamento_concordato_Causale_geocall_14_Appuntamento_conc_SI_SMS';
                } else if (app.AQP_Concordato__c == '0') {
                    templateUniqueNamePEC = 'AQP_Rinuncia_appuntamento_Causale_geocall_14_Appuntamento_conc_NO';
                    templateUniqueNameSMS = 'AQP_Rinuncia_appuntamento_Causale_geocall_14_Appuntamento_conc_NO_SMS';
                }
            } else if (app.AQP_CausaleEsitoAppuntamento__c == '16') {
                templateUniqueNamePEC = 'AQP_esito_Geocall_impianto_gi_realizzato_necessario_solo_installo';
                templateUniqueNameSMS = 'AQP_esito_Geocall_impianto_gi_realizzato_necessario_solo_installo_SMS';
            } else if ((app.AQP_CausaleEsitoAppuntamento__c == '1' || app.AQP_CausaleEsitoAppuntamento__c == '6' || app.AQP_CausaleEsitoAppuntamento__c == '7') && String.isNotBlank(app.AQP_FirmaPreventivo__c) && String.isNotBlank(app.AQP_DocVincolante__c) && !attesaPerDocVinc) {
                if (app.AQP_FirmaPreventivo__c == 'NO' && app.AQP_DocVincolante__c == 'NO') {
                    templateUniqueNamePEC = 'AQP_esito_Geocall_preventivo_non_firmato_e_documentazione_vincolante_mancante';
                    templateUniqueNameSMS = 'AQP_esito_Geocall_preventivo_non_firmato_e_documentazione_vincolante_manc_SMS';
                } else if (app.AQP_FirmaPreventivo__c == 'SI' && app.AQP_DocVincolante__c == 'NO') {
                    templateUniqueNamePEC = 'AQP_esito_Geocall_preventivo_firmato_e_documentazione_vincolante_mancante';
                    templateUniqueNameSMS = 'AQP_esito_Geocall_preventivo_firmato_e_documentazione_vincolante_mancante_SMS';
                }
            }
            templateCom.templateDevNamePEC = templateUniqueNamePEC;
            templateCom.templateDevNameSMS = templateUniqueNameSMS;
        }
        return templateCom;
    }
    public static Comunicazione replaceCustomValue(Messaging.SingleEmailMessage em, AQP_Appuntamento__c app) {
        Comunicazione comToReturn = new Comunicazione();
        Map<String, String> valueReplMap = new Map<String, String>();
        //Recupero info -{%%DataAppuntamentoConcordato%%}
        if (String.isNotEmpty(app.AQP_Data_Esito_Sopralluogo__c)) {
            valueReplMap.put('{%%DataAppuntamentoConcordato%%}', String.valueOf(AQP_Utility.da8a10(app.AQP_Data_Esito_Sopralluogo__c).format()));
        }
        //Recupero info -{%%TipoAllaccio%%}
        if (String.isNotEmpty(app.AQP_TIPO_ALLACCIO_DA_REALIZZARE__c)) {
            Map<String, String> picklistEntriesTipoAllaccioDaRealMap = new Map<String, String>();
            List<Schema.PicklistEntry> picklistEntries = Schema.SObjectType.AQP_Ulteriori_Dettagli__c.fields.AQP_Tipo_allaccio_da_realizzare__c.getPicklistValues();
            for (Schema.PicklistEntry ple : picklistEntries) {
                picklistEntriesTipoAllaccioDaRealMap.put(ple.getValue(), ple.getLabel());
            }
            if (picklistEntriesTipoAllaccioDaRealMap.containsKey(app.AQP_TIPO_ALLACCIO_DA_REALIZZARE__c)) {
                valueReplMap.put('{%%TipoAllaccio%%}', picklistEntriesTipoAllaccioDaRealMap.get(app.AQP_TIPO_ALLACCIO_DA_REALIZZARE__c));
            }
        }
        //Recupero info -{%%SottoTipologiaUso%%}
        if (String.isNotEmpty(app.AQP_TIPO_USO__c)) {
            Map<String, String> picklistEntriesTipoUsoMap = new Map<String, String>();
            List<Schema.PicklistEntry> picklistEntries = Schema.SObjectType.AQP_Ulteriori_Dettagli__c.fields.AQP_Uso_Servizio__c.getPicklistValues();
            for (Schema.PicklistEntry ple : picklistEntries) {
                picklistEntriesTipoUsoMap.put(ple.getValue(), ple.getLabel());
            }
            if (picklistEntriesTipoUsoMap.containsKey(app.AQP_TIPO_USO__c)) {
                valueReplMap.put('{%%SottoTipologiaUso%%}', picklistEntriesTipoUsoMap.get(app.AQP_TIPO_USO__c));
            }
        }
        //Recupero info -{%%IndirizzoUbicazione%%}
        if (String.isNotEmpty(app.AQP_Via_edificio__c)) {
            //[START MOD RM 26/03/2024]  @Author:r.mauriello@almaviva.it @Description:Generalizzato metodo per il BG-001120
            valueReplMap.put('{%%IndirizzoUbicazione%%}', getIndirizzoUbicazione(app.AQP_Via_edificio__c, app.AQP_Via4_edificio__c, app.AQP_Civico_edificio__c));
            //[END MOD RM 26/03/2024]  @Author:r.mauriello@almaviva.it @Description:Generalizzato metodo per il BG-001120
        }
        //Recupero info -{%%DataScadenzaPreventivo%%}
        if (app.AQP_Case__r.AQP_Data_Scadenza_Preventivo__c != null) {
            valueReplMap.put('{%%DataScadenzaPreventivo%%}', String.valueOf(app.AQP_Case__r.AQP_Data_Scadenza_Preventivo__c.format()));
        }
        //Recupero info -{%%TicketCaseNuovoAllaccio%%}
        if (String.isNotEmpty(app.AQP_IdTicketOriginario__c)) {
            valueReplMap.put('{%%TicketCaseNuovoAllaccio%%}', app.AQP_IdTicketOriginario__c);
        } else if (String.isNotEmpty(app.AQP_TICKET_IMPIANTO_PADRE__c)) {
            valueReplMap.put('{%%TicketCaseNuovoAllaccio%%}', app.AQP_TICKET_IMPIANTO_PADRE__c);
        }
        // effettuo il replace delle variabili {%%x%%} presenti nel subject o body
        if (!valueReplMap.isEmpty()) {
            if (em.getSubject().contains('{%%')) {
                String subjectRepl = em.getSubject();
                for (String k : valueReplMap.keySet()) {
                    if (em.getSubject().contains(k)) {
                        subjectRepl = subjectRepl.replace(k, valueReplMap.get(k));
                    }
                }
                comToReturn.subject = subjectRepl;
            } else {
                comToReturn.subject = em.getSubject();
            }
            if (em.getPlainTextBody().contains('{%%')) {
                String bodyRepl = em.getPlainTextBody();
                for (String str : valueReplMap.keySet()) {
                    if (em.getPlainTextBody().contains(str)) {
                        bodyRepl = bodyRepl.replace(str, valueReplMap.get(str));
                    }
                }
                comToReturn.body = bodyRepl;
            } else {
                comToReturn.body = em.getPlainTextBody();
            }
        } else {
            // se non ci sono valori da sostituire -> restituisco stesso subject e body
            comToReturn.subject = em.subject;
            comToReturn.body = em.getPlainTextBody();
        }
        return comToReturn;
    }
    //[START MOD RM 12/02/2024]  @Author:r.mauriello@almaviva.it @Description: CR Nr.
    private static Integer checkControlliEsito(String idTicket, Case caseToWork, Boolean impFiglio) {
        //Ritorna 0 in caso di controlli superati, 1 se non superati
        Integer esitoEsistenza = 1;
        Boolean ticketEsisteCRM = false;
        Boolean tassonomiaNuovoAllaccio = false;
        Boolean sameAbitato = false;
        Boolean ticketStatoChiuso = false;
        Boolean noNewContractOnServicePoint = false;
        Boolean impiantiFigliLiberi = false;

        //*Controllo n.1 Il ticket deve esistere sul CRM
        List<Case> caseDaTicketList = [SELECT id, AQP_Abitato__c, AQP_Processo__c, Status, AQP_Service_Point__r.AQP_Stato__c FROM Case WHERE AQP_TICKET_ID__c = :idTicket LIMIT 1];
        if (!caseDaTicketList.isEmpty()) {
            ticketEsisteCRM = true;
            //*Controllo n.2 Il ticket deve avere tassonomia “Nuovo Allaccio”
            if ((caseDaTicketList.get(0).AQP_Processo__c == AQP_Constants.NOME_PROCESSO_NUOVO_ALLACCIO) || (caseDaTicketList.get(0).AQP_Processo__c == 'Nuova Somministrazione') || (caseDaTicketList.get(0).AQP_Processo__c ==AQP_Constants.NOME_PROCESSO_NUOVO_ALLACCIO_MIGRATO)) {
                tassonomiaNuovoAllaccio = true;
            }
            //*Controllo n.3 Il ticket deve far riferimento al medesimo territorio/abitato
            if (caseDaTicketList.get(0).AQP_Abitato__c == caseToWork.AQP_Abitato__c) {
                sameAbitato = true;
            }
            //*Controllo n.4 Il ticket deve essere in stato “Chiuso”
            if (caseDaTicketList.get(0).Status.equalsIgnoreCase(AQP_Constants.CASE_STATO_CHIUSO)) {
                ticketStatoChiuso = true;
            }

            //*Tutti i controlli precedenti sono uguali sia per Esito15 che per allaccio figlio, i seguenti si differenziano tramite il booleano impFiglio
            //*Controllo n.5 Il service point (impianto) del ticket non deve presentare ulteriori richieste (case) in corso di Nuovo Contratto
            if (impFiglio == false && caseDaTicketList.get(0).AQP_Service_Point__c != null && !caseDaTicketList.get(0).AQP_Service_Point__r.AQP_Stato__c.equalsIgnoreCase(AQP_Constants.IMPIANTO_STATO_NUOVO_CONTRATTO_IN_CORSO)) {
                noNewContractOnServicePoint = true;
            }

            //*[START MOD RM 19/02/2024]  @Author:r.mauriello@almaviva.it @Description:Controllo per caso nuovo allaccio figlio
            if (impFiglio == true) {
                if (caseDaTicketList[0].AQP_Service_Point__c != null) {
                    //*Controllo n.5 Per Allaccio Figlio Verifico che ci sia un impianto libero sul padre
                    List<vlocity_cmt__ServicePoint__c> impiantiFigliList = [
                        SELECT id, AQP_Stato__c
                        FROM vlocity_cmt__ServicePoint__c
                        WHERE AQP_Impianto_Padre__c = :caseDaTicketList[0].AQP_Service_Point__c AND (AQP_Stato__c = :AQP_Constants.IMPIANTO_STATO_LIBERO OR AQP_Stato__c = :AQP_Constants.IMPIANTO_STATO_NUOVO_ALLACCIO_FIGLIO_IN_CORSO)
                    ];

                    //[START MOD RM 11/03/2024]  @Author:r.mauriello@almaviva.it @Description: Modifica per gestire i casi in cui serve controllare lo stato nuovo allaccio figlio in corso
                    for (vlocity_cmt__ServicePoint__c spFiglio : impiantiFigliList) {
                        if (spFiglio.AQP_Stato__c.equalsIgnoreCase(AQP_Constants.IMPIANTO_STATO_LIBERO)) {
                            impiantiFigliLiberi = true;
                            break;
                        } else if (caseToWork.AQP_Service_Point__c != null && caseToWork.AQP_Service_Point__c == spFiglio.Id) {
                            impiantiFigliLiberi = true;
                            break;
                        }
                    }
                }
            }
        }

        //*Verifico che tutti i controlli siano soddisfatti
        if (impFiglio == false && ticketEsisteCRM && tassonomiaNuovoAllaccio && sameAbitato && ticketStatoChiuso && noNewContractOnServicePoint) {
            esitoEsistenza = 0;
        }

        if (impFiglio == true && ticketEsisteCRM && tassonomiaNuovoAllaccio && sameAbitato && ticketStatoChiuso && (impiantiFigliLiberi || (caseDaTicketList.get(0).AQP_Processo__c == 'Nuova Somministrazione') || (caseDaTicketList.get(0).AQP_Processo__c ==AQP_Constants.NOME_PROCESSO_NUOVO_ALLACCIO_MIGRATO))){
            esitoEsistenza = 0;
            //*COLLEGO ANCHE IMPIANTO PADRE SUL TICKET FIGLIO
            caseToWork.ParentId = caseDaTicketList[0].Id;
            caseToWork.AQP_Nuovo_Allaccio_Figlio__c = true;
        }
        return esitoEsistenza;
    }

    private static Boolean checkControlloChanges(AQP_EsitoGeoCallWrapper.Changes changesWr, Case c) {
        Boolean changesRet = false;
        List<String> listaCampiDaVerificare = new List<String>();
        if ((c.AQP_Processo__c.equalsIgnoreCase(AQP_Constants.NOME_PROCESSO_INNOVAZIONE_PREVENTIVO) || c.AQP_Processo__c.equalsIgnoreCase(AQP_Constants.NOME_PROCESSO_INNOVAZIONE_VOLTURA) || c.AQP_Processo__c.equalsIgnoreCase(AQP_Constants.NOME_PROCESSO_INNOVAZIONE_SENZA_PREVENTIVO) || c.AQP_Processo__c.equalsIgnoreCase('Innovazione Con Preventivo Migrato')) && c.Origin.equalsIgnoreCase('WEB')) {
            listaCampiDaVerificare = campiToCheckInnovazioneWeb;
        } else {
            listaCampiDaVerificare = campiToCheck;
        }
        if (changesWr != null) {
            if (changesWr.CAMPOMODIFICATO != null) {
                for (String field : listaCampiDaVerificare) {
                    if (changesWr.CAMPOMODIFICATO.containsIgnoreCase(field)) {
                        changesRet = true;
                        return changesRet;
                    }
                }
            }
        }
        return changesRet;
    }

    public static InfoEsito retrieveInfoEsito(AQP_EsitoGeoCallWrapper wrapper, Case caso) {
        InfoEsito infoEsitoRet = new InfoEsito();
        infoEsitoRet.causaleEsitoAppuntamento = wrapper.CausaleEsitoAppuntamento;
        infoEsitoRet.changes = checkControlloChanges(wrapper.Changes, caso);
        infoEsitoRet.docVincolante = wrapper.Appuntamento.DOC_NON_VINCOLANTE_X_ALLACCIO != null && wrapper.Appuntamento.DOC_NON_VINCOLANTE_X_ALLACCIO.equalsIgnoreCase('S') ? 'SI' : 'NO';
        infoEsitoRet.firmaContratto = wrapper.FirmaContratto != null && wrapper.FirmaContratto == 'S' ? 'SI' : 'NO';
        infoEsitoRet.firmaPreventivo = wrapper.FirmaPreventivo != null && wrapper.FirmaPreventivo == 'S' ? 'SI' : 'NO';
        infoEsitoRet.impiantoFiglio = wrapper.Appuntamento.CONTATORE_AGGIUNTIVO != null && wrapper.Appuntamento.CONTATORE_AGGIUNTIVO.equalsIgnoreCase('S') ? true : false;
        infoEsitoRet.tipoLavoroFogna = wrapper.Appuntamento.TIPO_LAVORO_FOGNA;
        infoEsitoRet.idAppuntamento = wrapper.IdAppuntamentoAgenda;
        infoEsitoRet.tipoServizio = wrapper.Appuntamento.TIPO_SERVIZIO;
        //[START MOD RM 19/02/2024]  @Author:r.mauriello@almaviva.it @Description: Aggiunta Matricola Contatore
        infoEsitoRet.MatricolaContatore = wrapper.Appuntamento.CONTATORE_PADRE;
        infoEsitoRet.tipoLavoroIdrico = wrapper.Appuntamento.TIPO_LAVORO_IDRICO;
        return infoEsitoRet;
    }

    //METODO PER IL RECUPERO DELL'ID TICKET NEGLI SCENARI ESITO 15 ED ALLACCIO FIGLIO
    public static String retrieveIdTicket(AQP_EsitoGeoCallWrapper wr) {
        String idTicket;
        if (String.isNotEmpty(wr.IdTicketOriginario)) {
            idTicket = wr.IdTicketOriginario;
        } else if (String.isNotEmpty(wr.Appuntamento.TICKET_IMPIANTO_PADRE)) {
            idTicket = wr.Appuntamento.TICKET_IMPIANTO_PADRE;
        }
        return idTicket;
    }

    //[START MOD RM 19/02/2024]  @Author:r.mauriello@almaviva.it @Description: Refactor metodo per restituire impianto figlio
    public static vlocity_cmt__ServicePoint__c recuperoImpiantoFiglio(String tickNumber) {
        vlocity_cmt__ServicePoint__c impFiglioDaAllacciare = new vlocity_cmt__ServicePoint__c();
        List<Case> caseImpianto = [SELECT id, AQP_Abitato__c, AQP_Abitato__r.AQP_Comune__c, AQP_Processo__c, AQP_Service_Point__c, AQP_Service_Point__r.AQP_Codice_Impianto__c FROM Case WHERE AQP_TICKET_ID__c = :tickNumber LIMIT 1];
        if (!caseImpianto.isEmpty()) {
            if (caseImpianto[0].AQP_Processo__c == AQP_Constants.NOME_PROCESSO_NUOVO_ALLACCIO && caseImpianto[0].AQP_Service_Point__r.AQP_Codice_Impianto__c != null /* == wrp.Appuntamento.COD_IMPIANTO_PADRE*/) {
                List<vlocity_cmt__ServicePoint__c> impiantiFigliLiberi = [SELECT id, AQP_Stato__c FROM vlocity_cmt__ServicePoint__c WHERE AQP_Impianto_Padre__c = :caseImpianto[0].AQP_Service_Point__c AND AQP_Stato__c = :AQP_Constants.IMPIANTO_STATO_LIBERO LIMIT 1];
                if (!impiantiFigliLiberi.isEmpty()) {
                    impFiglioDaAllacciare = impiantiFigliLiberi[0];
                    return impFiglioDaAllacciare;
                }
            }
        }
        return impFiglioDaAllacciare;
    }

    public static void gestionePreventivo(String tipoServizio, Case caso, AQP_EsitoGeoCallWrapper wrp, InfoEsito esitoInfoTick) {
        if (String.isNotBlank(tipoServizio)) {
            AQP_Scadenza_Preventivo__mdt configBatch = AQP_Scadenza_Preventivo__mdt.getInstance('ScadenzaPreventivo');
            if (configBatch != null && configBatch.Giorni_Scadenza_Preventivo__c != null) {
                if (tipoServizio.equalsIgnoreCase('P') || tipoServizio.equalsIgnoreCase('I')) {
                    if (String.isNotEmpty(wrp.Appuntamento.DATASTAMP)) {
                        Date dataInvioPreventivo = AQP_Utility.da8a10(wrp.Appuntamento.DATASTAMP);
                        if (dataInvioPreventivo != null && esitoInfoTick.firmaPreventivo == 'SI') {
                            caso.AQP_Data_Invio_Preventivo__c = dataInvioPreventivo;
                            caso.AQP_Data_Scadenza_Preventivo__c = dataInvioPreventivo.addDays(Integer.valueOf(configBatch.Giorni_Scadenza_Preventivo__c));
                            caso.AQP_Check_Scadenza_Preventivo__c = true;
                        }
                    }
                }
            }
        }
    }

    public static void gestioneOggettoDinamicoTemplate(Case c, InfoEsito esitoInfoTicket) {
        if (esitoInfoTicket.causaleEsitoAppuntamento != null && (esitoInfoTicket.causaleEsitoAppuntamento == '2' || esitoInfoTicket.causaleEsitoAppuntamento == '3' || esitoInfoTicket.causaleEsitoAppuntamento == '4' || esitoInfoTicket.causaleEsitoAppuntamento == '14' || esitoInfoTicket.causaleEsitoAppuntamento == '12' || esitoInfoTicket.causaleEsitoAppuntamento == '16')) {
            List<AQP_Ulteriori_Dettagli__c> ultDettList = [SELECT id, AQP_Tipo_allaccio_da_realizzare__c FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c = :c.Id AND AQP_Stato__c = :AQP_Constants.ULTERIORI_DETTAGLI_STATO_CHIUSO LIMIT 1];
            if (!ultDettList.isEmpty()) {
                if (ultDettList[0].AQP_Tipo_allaccio_da_realizzare__c.equalsIgnoreCase('I')) {
                    // INTEGRATO
                    c.AQP_Oggetto_Email_Indicatore_Dinamico__c = 'IA05CS_' + c.AQP_Ticket_Id__c + ' e IA06CS_' + c.AQP_Ticket_Id__c;
                } else if (ultDettList[0].AQP_Tipo_allaccio_da_realizzare__c.equalsIgnoreCase('A')) {
                    // IDRICO
                    c.AQP_Oggetto_Email_Indicatore_Dinamico__c = 'IA05CS_' + c.AQP_Ticket_Id__c;
                } else if (ultDettList[0].AQP_Tipo_allaccio_da_realizzare__c.equalsIgnoreCase('F')) {
                    //FOGNANTE
                    c.AQP_Oggetto_Email_Indicatore_Dinamico__c = 'IA06CS_' + c.AQP_Ticket_Id__c;
                }
            }
        } else if (esitoInfoTicket.causaleEsitoAppuntamento != null && (esitoInfoTicket.causaleEsitoAppuntamento == '1' || esitoInfoTicket.causaleEsitoAppuntamento == '6' || esitoInfoTicket.causaleEsitoAppuntamento == '7' || esitoInfoTicket.causaleEsitoAppuntamento == '15')) {
            if (esitoInfoTicket.tipoLavoroIdrico != null) {
                c.AQP_Oggetto_Email_Indicatore_Dinamico__c = 'IA05CS_' + c.AQP_Ticket_Id__c;
            } else if (esitoInfoTicket.tipoLavoroFogna != null && esitoInfoTicket.tipoLavoroFogna.equalsIgnoreCase('COMPLESSO')) {
                c.AQP_Oggetto_Email_Indicatore_Dinamico__c = 'IA06CS_' + c.AQP_Ticket_Id__c;
            }
        }
    }

    //[START MOD RM 20/02/2024]  @Author:r.mauriello@almaviva.it @Description: Refactor fine metodo
    private static Response eseguiOperazioniFinali(AQP_Config_Esito_GeoCall__c operationToDo, Case caseToWork, infoEsito infoEsitoGeoCall, AQP_EsitoGeoCallWrapper wrp, RestRequest request, String esito, String nomeInt, AQP_Appuntamento__c appuntamentoOfCase) {
        Response rsp = new Response();
        aggiornaInfoAppuntamento(appuntamentoOfCase, wrp, infoEsitoGeocall, operationToDo, caseToWork, request); //1 Update su Appuntamento
        chiusuraCausaleAttesa(caseToWork.Id, nomeInt); //1 Query su causale + 1 Update su causale
        gestioneUbicazioniFogne(appuntamentoOfCase.Id, wrp.UbicazioniFogna); //1 Query su Stradario + 1 Insert su Ubicazioni Impianto legati all'appuntamento
        gestioneCodiciChecklistGeocall(caseToWork.Id, wrp.IdDocumentiConsegnati); //1 Query su ChecklistItem + 1 Update su ChecklistItem

        caseToWork.AQP_Numero_Ricontatto__c = wrp.Appuntamento.TEL_RICHIEDENTE;
        caseToWork.AQP_Email_Ricontatto__c = wrp.Appuntamento.EMAIL;
        if (wrp.Appuntamento.CODICE_ZCOC != null) {
            caseToWork.AQP_Codice_ZCOC__c = wrp.Appuntamento.CODICE_ZCOC;
        }
        update caseToWork; //1 DML - Aggiorniamo il case alla fine di tutte le manipolazioni
        riattivaMotoreEsitoAppuntamento(caseToWork.Id, esito, nomeInt);
        rsp.SFCaseNumber = wrp.CaseNumber;
        rsp.IntegrationMessage = 'OK';
        rsp.IntegrationStatus = 'OK';
        return rsp;
    }

    //[START MOD RM 20/02/2024]  @Author:r.mauriello@almaviva.it @Description: AZIONE CHIUSURA CASE
    private static void gestioneAzioniOperazionToDo() {
        if (operationToDoList[0].AQP_Azione__c.equalsIgnoreCase('CHIUSURA CASE')) {
            caseToWork.Esito__c = operationToDoList[0].AQP_Esito_Chiusura__c;
            caseToWork.Causale_chiusura__c = operationToDoList[0].AQP_Causale_Chiusura__c;
            //[START MOD RM 22/03/2024]  @Author:r.mauriello@almaviva.it @Description: BG-001097
            caseToWork.AQP_Skip_Email_Chiusura__c = true;

            //*Gestiamo Caso in cui il ticket viene chiuso con esito negativo
            if (caseToWork.AQP_Service_Point__c != null && operationToDoList[0].AQP_Esito_Chiusura__c != null && operationToDoList[0].AQP_Esito_Chiusura__c.equalsIgnoreCase('Negativo')) {
                vlocity_cmt__ServicePoint__c servicePointFiglio = new vlocity_cmt__ServicePoint__c();
                servicePointFiglio.Id = caseToWork.AQP_Service_Point__c;
                servicePointFiglio.AQP_Stato__c = AQP_Constants.IMPIANTO_STATO_LIBERO;
                update servicePointFiglio;
            }
            esitoReturn = infoEsitoGeocall.changes ? operationToDoList[0].AQP_Esito_Changes__c : operationToDoList[0].AQP_Esito__c;
        } else if (operationToDoList[0].AQP_Azione__c.equalsIgnoreCase('CHECK ESISTENTE')) {
            //*CASO IN CUI PER ALLACCIO FIGLIO ARRIVA SOLO LA MATRICOLA CONTATORE-> VANNO SVOLTO CONTROLLI SULL'ESISTENZA MATRICOLA RIBATTENDO IL TICKET CHE VIENE TROVATO DA CONTROLLO
            if (infoEsitoGeocall.impiantoFiglio && idTicket == null && infoEsitoGeocall.MatricolaContatore != null) {
                List<vlocity_cmt__InventoryItem__c> contatoriList = [SELECT id, vlocity_cmt__ServicePointId__c, vlocity_cmt__ServicePointId__r.Id FROM vlocity_cmt__InventoryItem__c WHERE vlocity_cmt__SerialNumber__c = :infoEsitoGeocall.MatricolaContatore];
                if (!contatoriList.isEmpty() && contatoriList[0].vlocity_cmt__ServicePointId__c != null) {
                    List<Case> casePadreContatore = [SELECT Id, CaseNumber FROM Case WHERE AQP_Service_Point__c = :contatoriList[0].vlocity_cmt__ServicePointId__r.Id AND AQP_Processo__c = :AQP_Constants.NOME_PROCESSO_NUOVO_ALLACCIO];
                    if (!casePadreContatore.isEmpty()) {
                        //*SETTO L'ID TICKET PER I CONTROLLI SUCCESSIVI
                        idTicket = casePadreContatore[0].CaseNumber;
                    }
                    //*[START MOD RM 20/02/2024]  @Author:r.mauriello@almaviva.it @Description: IMPIANTO MULTIPLO GENERATO IN ACS (BG-000907)
                    else {
                        //*SALVA SU NUOVO CAMPO SERVICE POINT PADRE
                        caseToWork.AQP_Impianto_Padre__c = contatoriList[0].vlocity_cmt__ServicePointId__c;
                        indexEsitoEsistenza = 0; //Indico controlli superati e bypasso il check del ticketId
                    }
                }
            }
            //*CASO UNIFICATO TRA ESITO 15 E NUOVO ALLACCIO FIGLIO IN CUI VIENE INVIATO IL TICKET SOPRALLUOGO/ TICKET ALLACCIO PADRE + TICKET TROVATO DA MATRICOLA CONTATORE
            if (idTicket != null) {
                //[START MOD RM 12/02/2024]  @Author:r.mauriello@almaviva.it @Description: CR Controlli Aggiuntivi TICKET esistente
                indexEsitoEsistenza = checkControlliEsito(idTicket, caseToWork, infoEsitoGeocall.impiantoFiglio); //Ritorna 0 in caso di controlli superati, 1 se non superati
                //[END MOD RM 12/02/2024] @Author:r.mauriello@almaviva.it @Description: CR Controlli Aggiuntivi TICKET esistente
                if (operationToDoList[0].AQP_Esito__c.contains('#') && operationToDoList[0].AQP_Esito_Changes__c.contains('#') && indexEsitoEsistenza != null) {
                    List<String> esitiSplitList = new List<String>();
                    if (infoEsitoGeocall.changes) {
                        esitiSplitList = operationToDoList[0].AQP_Esito_Changes__c.split('#');
                    } else {
                        esitiSplitList = operationToDoList[0].AQP_Esito__c.split('#');
                    }
                    if (!esitiSplitList.isEmpty()) {
                        esitoReturn = esitiSplitList[indexEsitoEsistenza];
                    }
                } else {
                    AQP_ErrorLogUtility.createErrorLog('AQP_esitoAppuntamento', 'esitoAppuntamento', JSON.serialize(wrp), 'esiti non configurati correttamente o controlli falliti per l\'azione CHECK ESISTENTE in configurazioni esiti geocall', '0', 'AQP_Log_RT');
                    rsp.IntegrationMessage = 'OK';
                    rsp.IntegrationStatus = 'OK';
                    return;
                    //return rsp;
                }
            }
            //*NON SONO RIUSCITI I CONTROLLI PER CONTATORE AGGIUNTIVO / MATRICOLA > DEVO ANDARE A STEP 5
            //* OPPURE GESTIONE DI TICKET MULTIPLO ACS
            else {
                List<String> esitiSplitList = new List<String>();
                if (infoEsitoGeocall.changes) {
                    esitiSplitList = operationToDoList[0].AQP_Esito_Changes__c.split('#');
                } else {
                    esitiSplitList = operationToDoList[0].AQP_Esito__c.split('#');
                }
                if (!esitiSplitList.isEmpty()) {
                    esitoReturn = esitiSplitList[indexEsitoEsistenza];
                }
            }
        } else if ((operationToDoList[0].AQP_Azione__c.equalsIgnoreCase('CHECK MODIFICA IMPIANTO'))) {
            Boolean modificaAvvenuta = checkModificaImpianto(casetoWork, wrp);
            List<String> esitiSplitList = new List<String>();
            if (infoEsitoGeocall.changes) {
                esitiSplitList = operationToDoList[0].AQP_Esito_Changes__c.split('#');
            } else {
                esitiSplitList = operationToDoList[0].AQP_Esito__c.split('#');
            }
            if (!esitiSplitList.isEmpty()) {
                if (modificaAvvenuta) {
                    esitoReturn = esitiSplitList[0];
                } else {
                    esitoReturn = esitiSplitList[1];
                }
            }
        } else {
            esitoReturn = infoEsitoGeocall.changes ? operationToDoList[0].AQP_Esito_Changes__c : operationToDoList[0].AQP_Esito__c;
        }
    }

    private static void gestioneImpiantoFiglio() {
        //*SOLO NEL CASO DI IMPIANTO FIGLIO E CONTROLLI SUPERATI
        if (infoEsitoGeocall != null && infoEsitoGeocall.impiantoFiglio && indexEsitoEsistenza == 0) {
            // trovo e aggancio il servicePoint figlio
            //*Controlliamo se sul case non c'è il service point e lo settiamo col figlio => Non ci aspettiamo il caso AllaccioFiglio a true perchè in questo metodo entriamo solo quando si accorgono che è figlio post appuntamento
            if (caseToWork.AQP_Service_Point__c == null) {
                vlocity_cmt__ServicePoint__c servicePointFiglio = recuperoImpiantoFiglio(idTicket);
                if (servicePointFiglio.Id != null) {
                    caseToWork.AQP_Service_Point__c = servicePointFiglio.Id;
                    servicePointFiglio.AQP_Stato__c = AQP_Constants.IMPIANTO_STATO_NUOVO_ALLACCIO_FIGLIO_IN_CORSO;
                    update servicePointFiglio;
                }
            }
        }
    }

    //[START MOD RM 21/02/2024]  @Author:r.mauriello@almaviva.it @Description: METODO RESPONSE NUOVO ALLACCIO
    private static Response NuovoAllaccioHandler(RestRequest request) {
        // Response rsp = new Response();
        operationToDoList = [
            SELECT AQP_Causale__c, AQP_Azione__c, AQP_Esito_Esistenza__c, AQP_DocVincolante__c, AQP_FirmaPreventivo__c, AQP_ModificaTipoImpianto__c, AQP_Processo__c, AQP_TipoLavoro__c, AQP_Fase_Successiva_Positivo__c, AQP_Operazione_Successiva_Positivo__c, AQP_Operazione_Successiva_Negativo__c, AQP_Fase_Successiva_Negativo__c, AQP_Causale_Chiusura__c, AQP_Esito_Chiusura__c, AQP_FirmaContratto__c, AQP_Esito_Changes__c, AQP_Allaccio_Figlio__c, AQP_Esito__c
            FROM AQP_Config_Esito_GeoCall__c
            WHERE AQP_Processo__c = :caseToWork.AQP_Processo__c AND (AQP_DocVincolante__c = :infoEsitoGeocall.docVincolante OR AQP_DocVincolante__c = NULL) AND AQP_Causale__c = :infoEsitoGeocall.causaleEsitoAppuntamento AND (AQP_FirmaContratto__c = :infoEsitoGeocall.firmaContratto OR AQP_FirmaContratto__c = NULL) AND (AQP_FirmaPreventivo__c = :infoEsitoGeocall.firmaPreventivo OR AQP_FirmaPreventivo__c = NULL) AND (AQP_TipoLavoro__c = :infoEsitoGeocall.tipoLavoroFogna OR AQP_TipoLavoro__c = NULL) AND AQP_Allaccio_Figlio__c = :infoEsitoGeocall.impiantoFiglio
            LIMIT 1
        ];
        if (!operationToDoList.isEmpty()) {
            gestioneAzioniOperazionToDo();
            gestioneImpiantoFiglio();
            gestionePreventivo(infoEsitoGeocall.tipoServizio, caseToWork, wrp, infoEsitoGeocall);

            // costruzione della struttura di ritorno al motore

            esito = JSON.serialize(esitoReturn);
            System.debug('esito in EsitoAppuntamento: ' + esito);
            System.debug('esitoReturn in EsitoAppuntamento: ' + esitoReturn);
            nomeInt = ESITO_APPUNTAMENTO_GEOCALL;
            gestioneOggettoDinamicoTemplate(caseToWork, infoEsitoGeocall);
            //CHIUDO OPERAZIONI NUOVO ALLACCIO
            rsp = eseguiOperazioniFinali(operationToDoList[0], caseToWork, infoEsitoGeoCall, wrp, request, esito, nomeInt, appuntamentoOfCase);
            invioComunicazioneSMSPEC(caseToWork.Id, appuntamentoOfCase.Id, true);
        } else {
            handleErrorResponse('Il sistema non è riuscito a recuperare correttamente nessuna configurazione Esito Geocall', 'KO');
        }
        AQP_ErrorLogUtility.createErrorLog('AQP_esitoAppuntamento', 'esitoAppuntamento', JSON.serialize(wrp), 'LOG DI CHIAMATA: esitoAppuntamento x Nuovo Allaccio', '0', 'AQP_Log_RT', JSON.serialize(rsp));
        return rsp;
    }

    //[START MOD RM 21/02/2024]  @Author:r.mauriello@almaviva.it @Description: METODO RESPONSE NUOVO CONTRATTO
    private static Response NuovoContrattoHandler(RestRequest request) {
        operationToDoList = [
            SELECT AQP_Causale__c, AQP_Azione__c, AQP_DocVincolante__c, AQP_FirmaPreventivo__c, AQP_ModificaTipoImpianto__c, AQP_Processo__c, AQP_TipoLavoro__c, AQP_Fase_Successiva_Positivo__c, AQP_Operazione_Successiva_Positivo__c, AQP_Operazione_Successiva_Negativo__c, AQP_Fase_Successiva_Negativo__c, AQP_Causale_Chiusura__c, AQP_Esito_Chiusura__c, AQP_FirmaContratto__c, AQP_Esito__c
            FROM AQP_Config_Esito_GeoCall__c
            WHERE AQP_Processo__c = :caseToWork.AQP_Processo__c AND AQP_Causale__c = :infoEsitoGeocall.causaleEsitoAppuntamento
            LIMIT 1
        ];

        if (!operationToDoList.isEmpty()) {
            if (infoEsitoGeocall.causaleEsitoAppuntamento == 'D') {
                caseToWork.AQP_Necessaria_Bonifica_SAP__c = true;
            } else if (infoEsitoGeocall.causaleEsitoAppuntamento == 'B') {
                caseToWork.AQP_Escludi_da_IA10_Causa_Terzi__c = true;
                caseToWork.AQP_Escludi_da_IA10_Causa_Cliente__c = false;
            } else if (infoEsitoGeocall.causaleEsitoAppuntamento == 'C') {
                caseToWork.AQP_Escludi_da_IA10_Causa_Terzi__c = false;
                caseToWork.AQP_Escludi_da_IA10_Causa_Cliente__c = true;
            }

            esito = JSON.serialize(operationToDoList[0].AQP_Esito__c);
            nomeInt = ATTESA_ESITO_ODL;

            //gestioneAzioniOperazionToDo();
            //gestionePreventivo(infoEsitoGeocall.tipoServizio, caseToWork, wrp, infoEsitoGeocall);
            rsp = eseguiOperazioniFinali(operationToDoList[0], caseToWork, infoEsitoGeoCall, wrp, request, esito, nomeInt, appuntamentoOfCase);
        } else {
            handleErrorResponse('Il sistema non è riuscito a recuperare correttamente nessuna configurazione Esito Geocall', 'KO');
        }
        AQP_ErrorLogUtility.createErrorLog('AQP_esitoAppuntamento', 'esitoAppuntamento', JSON.serialize(wrp), 'LOG DI CHIAMATA:esitoAppuntamento x Nuovo Contratto', '0', 'AQP_Log_RT', JSON.serialize(rsp));
        return rsp;
    }

    //[START MOD RM 21/02/2024]  @Author:r.mauriello@almaviva.it @Description: METODO RESPONSE VOLTURA - SINGOLARIZZAZIONE
    private static Response altriContrattualisticaHandler(RestRequest request) {
        operationToDoList = [
            SELECT AQP_Causale__c, AQP_Azione__c, AQP_DocVincolante__c, AQP_FirmaPreventivo__c, AQP_ModificaTipoImpianto__c, AQP_Processo__c, AQP_TipoLavoro__c, AQP_Fase_Successiva_Positivo__c, AQP_Operazione_Successiva_Positivo__c, AQP_Operazione_Successiva_Negativo__c, AQP_Fase_Successiva_Negativo__c, AQP_Causale_Chiusura__c, AQP_Esito_Chiusura__c, AQP_FirmaContratto__c, AQP_Esito__c, AQP_Esito_Changes__c
            FROM AQP_Config_Esito_GeoCall__c
            WHERE AQP_Processo__c = :caseToWork.AQP_Processo__c AND AQP_Causale__c = :infoEsitoGeocall.causaleEsitoAppuntamento
            LIMIT 1
        ];

        nomeInt = ESITO_APPUNTAMENTO_GEOCALL;
        if (!operationToDoList.isEmpty()) {
            esito = JSON.serialize(operationToDoList[0].AQP_Esito__c);
            gestioneAzioniOperazionToDo();
            rsp = eseguiOperazioniFinali(operationToDoList[0], caseToWork, infoEsitoGeoCall, wrp, request, esito, nomeInt, appuntamentoOfCase);
            //invioComunicazioneSMSPEC(caseToWork.Id, appuntamentoOfCase.Id, true);
        } else {
            handleErrorResponse('Il sistema non è riuscito a recuperare correttamente nessuna configurazione Esito Geocall', 'KO');
        }
        AQP_ErrorLogUtility.createErrorLog('AQP_esitoAppuntamento', 'esitoAppuntamento', JSON.serialize(wrp), 'LOG DI CHIAMATA: esitoAppuntamento x Processo contrattualistica', '0', 'AQP_Log_RT', JSON.serialize(rsp));
        return rsp;
    }

    //[START MOD RM 21/02/2024]  @Author:r.mauriello@almaviva.it @Description: METODO RESPONSE INNOVAZIONE
    private static Response InnovazioneHandler(RestRequest request) {
        //*RAMO INNOVAZIONE
        String tipoLavoro;
        if ((infoEsitoGeocall.tipoLavoroFogna != null && infoEsitoGeocall.tipoLavoroFogna.equalsIgnoreCase('COMPLESSO')) || (infoEsitoGeocall.tipoLavoroIdrico != null && infoEsitoGeocall.tipoLavoroIdrico.equalsIgnoreCase('COMPLESSO'))) {
            tipoLavoro = 'COMPLESSO';
        } else {
            tipoLavoro = 'SEMPLICE';
        }
        if (String.isNotEmpty(tipoLavoro)) {
            operationToDoList = [
                SELECT AQP_Causale__c, AQP_Azione__c, AQP_Esito_Esistenza__c, AQP_DocVincolante__c, AQP_FirmaPreventivo__c, AQP_ModificaTipoImpianto__c, AQP_Processo__c, AQP_TipoLavoro__c, AQP_Fase_Successiva_Positivo__c, AQP_Operazione_Successiva_Positivo__c, AQP_Operazione_Successiva_Negativo__c, AQP_Fase_Successiva_Negativo__c, AQP_Causale_Chiusura__c, AQP_Esito_Chiusura__c, AQP_FirmaContratto__c, AQP_Esito__c, AQP_Esito_Changes__c
                FROM AQP_Config_Esito_GeoCall__c
                WHERE AQP_Processo__c = :caseToWork.AQP_Processo__c AND (AQP_DocVincolante__c = :infoEsitoGeocall.docVincolante OR AQP_DocVincolante__c = NULL) AND AQP_Causale__c = :infoEsitoGeocall.causaleEsitoAppuntamento AND (AQP_FirmaContratto__c = :infoEsitoGeocall.FirmaContratto OR AQP_FirmaContratto__c = NULL) AND (AQP_FirmaPreventivo__c = :infoEsitoGeocall.FirmaPreventivo OR AQP_FirmaPreventivo__c = NULL) AND (AQP_TipoLavoro__c = :tipoLavoro OR AQP_TipoLavoro__c = NULL)
                LIMIT 1
            ];
        }
        if (!operationToDoList.isEmpty()) {
            if (infoEsitoGeocall.tipoServizio != null) {
                //* IN QUESTO CASO INNOVAZIONE SI COMPORTA COME NUOVO ALLACCIO CON GESTIONE ESITO GEOCALL
                if (infoEsitoGeocall.tipoServizio.equalsIgnoreCase('P')) {
                    gestioneAzioniOperazionToDo();
                    gestionePreventivo(infoEsitoGeocall.tipoServizio, caseToWork, wrp, infoEsitoGeocall);
                    gestioneOggettoDinamicoTemplate(caseToWork, infoEsitoGeocall);
                    esito = JSON.serialize(esitoReturn);
                    nomeInt = ESITO_APPUNTAMENTO_GEOCALL;
                    rsp = eseguiOperazioniFinali(operationToDoList[0], caseToWork, infoEsitoGeoCall, wrp, request, esito, nomeInt, appuntamentoOfCase);
                    invioComunicazioneSMSPEC(caseToWork.Id, appuntamentoOfCase.Id, true);
                }
                //*IN QUESTO CASO INNOVAZIONE SI COMPORTA COME NUOVO CONTRATTO CON PIANIFICAZIONE ODL
                else if (infoEsitoGeocall.tipoServizio.equalsIgnoreCase('I')) {
                    if (infoEsitoGeocall.causaleEsitoAppuntamento == 'D') {
                        caseToWork.AQP_Necessaria_Bonifica_SAP__c = true;
                    } else if (infoEsitoGeocall.causaleEsitoAppuntamento == 'B') {
                        caseToWork.AQP_Escludi_da_IA10_Causa_Terzi__c = true;
                        caseToWork.AQP_Escludi_da_IA10_Causa_Cliente__c = false;
                    } else if (infoEsitoGeocall.causaleEsitoAppuntamento == 'C') {
                        caseToWork.AQP_Escludi_da_IA10_Causa_Terzi__c = false;
                        caseToWork.AQP_Escludi_da_IA10_Causa_Cliente__c = true;
                    }

                    esito = JSON.serialize(operationToDoList[0].AQP_Esito__c);
                    nomeInt = ATTESA_ESITO_ODL;
                    rsp = eseguiOperazioniFinali(operationToDoList[0], caseToWork, infoEsitoGeoCall, wrp, request, esito, nomeInt, appuntamentoOfCase);
                } else {
                    handleErrorResponse('Non è stato inviato un valore corretto per il Tipo Servizio', 'KO');
                }
            } else {
                handleErrorResponse('Non è stato inviato un valore corretto per il Tipo Servizio', 'KO');
            }
        } else {
            handleErrorResponse('Non è stata trovata una configurazione di esito adeguata per il processo di innovazione', 'OK');
        }
        AQP_ErrorLogUtility.createErrorLog('AQP_esitoAppuntamento', 'esitoAppuntamento', JSON.serialize(wrp), 'esitoAppuntamento x Innovazione', '0', 'AQP_Log_RT', JSON.serialize(rsp));
        return rsp;
    }

    //[START MOD RM 21/02/2024]  @Author:r.mauriello@almaviva.it @Description: Metodo per gestire la risposta di errore
    @TestVisible
    private static void handleErrorResponse(String errorMessage, String success) {
        rsp.SFCaseNumber = wrp.CaseNumber;
        rsp.IntegrationMessage = success;
        rsp.IntegrationStatus = errorMessage;
        AQP_ErrorLogUtility.createErrorLog('AQP_esitoAppuntamento', 'esitoAppuntamento', JSON.serialize(wrp), errorMessage, '0', 'AQP_Log_RT');
        riattivaMotoreEsitoAppuntamento(caseToWork.Id, 'KO_ESITO_APP', ESITO_APPUNTAMENTO_GEOCALL);
    }

    //[START MOD RM 21/02/2024]  @Author:r.mauriello@almaviva.it @Description: Metodo per gestire la ramificazione dei processi
    @TestVisible
    private static Response handleProcess(RestRequest request) {
        if (caseToWork.AQP_Processo__c == AQP_Constants.NOME_PROCESSO_NUOVO_ALLACCIO) {
            return NuovoAllaccioHandler(request);
        } else if (caseToWork.AQP_Processo__c.containsIgnoreCase('Innovazione')) {
            return InnovazioneHandler(request);
        } else if (caseToWork.AQP_Processo__c == AQP_Constants.NOME_PROCESSO_NUOVO_CONTRATTO) {
            return NuovoContrattoHandler(request);
        } else {
            return altriContrattualisticaHandler(request);
        }
    }

    //[START MOD RM 26/03/2024]  @Author:r.mauriello@almaviva.it @Description: BG-001120 Ricava la descrizione Via dal codice tratto via
    @TestVisible
    private static AQP_Stradario__c getStradarioFromCodiceTrattoVia(String codiceTrattoVia) {
        AQP_Stradario__c strdReturn = new AQP_Stradario__c();
        if (String.isNotEmpty(codiceTrattoVia)) {
            List<String> codiceTrattoViaListSplit = codiceTrattoVia.split(' ');
            if (!codiceTrattoViaListSplit.isEmpty()) {
                List<String> codiceTrattoViaKeyList = new List<String>();
                for (String s : codiceTrattoViaListSplit) {
                    if (String.isNotEmpty(s)) {
                        codiceTrattoViaKeyList.add(s);
                    }
                }
                if (!codiceTrattoViaKeyList.isEmpty()) {
                    String keyCodiceTrattoVia;
                    if (codiceTrattoViaKeyList.size() == 3) {
                        keyCodiceTrattoVia = codiceTrattoViaKeyList[0] + codiceTrattoViaKeyList[1];
                    } else if (codiceTrattoViaKeyList.size() == 2 && codiceTrattoViaKeyList[1].containsIgnoreCase('ZZZZ')) {
                        keyCodiceTrattoVia = codiceTrattoViaKeyList[0] + codiceTrattoViaKeyList[1].left(10);
                    }
                    if (String.isNotEmpty(keyCodiceTrattoVia)) {
                        List<AQP_Stradario__c> stradarioList = [SELECT Id, AQP_key_MS__c, Name, AQP_STREET__c, AQP_CITY_PART__c, AQP_POST_CODE__c FROM AQP_Stradario__c WHERE AQP_key_MS__c = :keyCodiceTrattoVia LIMIT 1];
                        if (!stradarioList.isEmpty()) {
                            strdReturn = stradarioList[0];
                            return strdReturn;
                        }
                    }
                }
            }
        }
        return strdReturn;
    }

    /**
     * [START MOD FI 31/07/2024-14:26]  @Author:f.irrissuto@almaviva.it @Descrition: BG-001435
     *
     * @param codiceTrattoVia
     * @param via4Acqua
     **/
    private static String getIndirizzoUbicazione(String viaEdificio, String via4Edificio, String civicoEdificio) {
        String indirizzoReturn = viaEdificio;
        String civicoIndirizzo = civicoEdificio == '99999' ? 'SNC' : civicoEdificio;
        AQP_Stradario__c stradviaEdificio = getStradarioFromCodiceTrattoVia(viaEdificio);
        if (stradviaEdificio.Id != null && String.isNotEmpty(via4Edificio)) {
            // presente sia viaEdificio che via4Edificio
            if (stradviaEdificio.Name.containsIgnoreCase('DA DENOMINARSI')) {
                //l'indirizzo contiene strada da denominarsi aggiungo la strada via4Edificio
                indirizzoReturn = via4Edificio + ' ' + civicoIndirizzo + ' - ' + stradviaEdificio.AQP_CITY_PART__c + ' - ' + stradviaEdificio.AQP_POST_CODE__c + ' - ' + recuperaProvincia(stradviaEdificio.AQP_CITY_PART__c);
            } else {
                // costruisco l'indirizzo classico come da requisito
                indirizzoReturn = stradviaEdificio.AQP_STREET__c + ' ' + civicoIndirizzo + ' - ' + ' ' + via4Edificio + ' - ' + stradviaEdificio.AQP_CITY_PART__c + ' - ' + stradviaEdificio.AQP_POST_CODE__c + ' - ' + recuperaProvincia(stradviaEdificio.AQP_CITY_PART__c);
            }
        } else if (stradviaEdificio.Id != null && String.isEmpty(via4Edificio)) {
            // presente viaEdificio
            indirizzoReturn = stradviaEdificio.AQP_STREET__c + ' ' + civicoIndirizzo + ' - ' + stradviaEdificio.AQP_CITY_PART__c + ' - ' + stradviaEdificio.AQP_POST_CODE__c + ' - ' + recuperaProvincia(stradviaEdificio.AQP_CITY_PART__c);
        } else {
            return indirizzoReturn;
        }
        return indirizzoReturn;
    }

    private static String recuperaProvincia(String comune) {
        String provinciaRet = '';
        if (String.isNotEmpty(comune)) {
            List<AQP_Reparti__c> repList = [SELECT Id, AQP_Provincia__c FROM AQP_Reparti__c WHERE AQP_Comune__c = :comune];
            if (!repList.isEmpty()) {
                provinciaRet = repList[0].AQP_Provincia__c;
                return provinciaRet;
            }
        }
        return provinciaRet;
    }

    /** [START MOD FI 16/09/2024-15:07]  @Author:f.irrissuto@almaviva.it @Description: Verifica di coerenza dati - > Evolutiva BG-001468 **/
    private static Boolean verificaCoerenzaDati(InfoEsito infoesitoGeocall, String docGeocall) {
        Boolean checkCoerenza = true;
        if (String.isNotEmpty(docGeocall)) {
            List<String> listaDocumenti = docGeocall.split('_');
            List<String> documentiDaConsegnare = listaDocumenti[1].remove('DocDaConsegnare:').split(';');
            if (String.isNotEmpty(infoesitoGeocall.docVincolante) && infoesitoGeocall.docVincolante.equalsIgnoreCase('NO') && documentiDaConsegnare.size() == 1 && String.isBlank(documentiDaConsegnare[0])) {
                checkCoerenza = false;
            }
        }
        return checkCoerenza;
    }
    /** [END MOD FI 16/09/2024-15:07]  @Author:f.irrissuto@almaviva.it @Description: Verifica di coerenza dati - > Evolutiva BG-001468 **/

    public static void aggiornaInfoAppuntamento(AQP_Appuntamento__c appuntamento, AQP_EsitoGeoCallWrapper wrp, InfoEsito esitoInfoSopralluogo, AQP_Config_Esito_GeoCall__c config, Case c, RestRequest req) {
        appuntamento.AQP_Stato__c = wrp.Appuntamento.STATO_APPUNTAMENTO;
        appuntamento.AQP_Changes__c = wrp.Changes.CAMPOMODIFICATO;
        appuntamento.AQP_Configurazione_Esito_GeoCall__c = config.Id;
        appuntamento.AQP_IdCallout__c = '';
        /*appuntamento.AQP_ModificaTipoImpianto__c = modificaImpianto;*/
        appuntamento.AQP_Request__c = req.requestBody.toString();
        appuntamento.AQP_DocVincolante__c = esitoInfoSopralluogo.docVincolante;
        appuntamento.AQP_FirmaPreventivo__c = esitoInfoSopralluogo.firmaPreventivo;
        appuntamento.AQP_FirmaContratto__c = esitoInfoSopralluogo.firmaContratto;
        appuntamento.AQP_TipoLavoro__c = wrp.Appuntamento.TIPO_LAVORO_IDRICO;
        appuntamento.AQP_ImpiantoFiglio__c = esitoInfoSopralluogo.impiantoFiglio ? true : false;
        appuntamento.AQP_Causale_Esito_Config__c = config.AQP_Causale__c;
        appuntamento.AQP_Case__c = c.Id;
        appuntamento.AQP_Titolo_di_possesso__c = wrp.Appuntamento.TITOLO_DI_POSSESSO;
        appuntamento.AQP_Altro_Titolo__c = wrp.Appuntamento.ALTRO_TITOLO;
        appuntamento.AQP_Data_Titolo_Possesso__c = wrp.Appuntamento.DATA_TITOLO_POSSESSO == null ? null : AQP_Utility.da8a10(wrp.Appuntamento.DATA_TITOLO_POSSESSO);
        appuntamento.AQP_Tipo_Concessione_Edilizia__c = wrp.Appuntamento.TIPO_CONCESSIONE_EDILIZIA;
        appuntamento.AQP_NUM_CONCESSIONE_EDILIZIA__c = wrp.Appuntamento.NUM_CONCESSIONE_EDILIZIA == null ? null : wrp.Appuntamento.NUM_CONCESSIONE_EDILIZIA;
        appuntamento.AQP_Numero_Concessione_Edilizia__c = wrp.Appuntamento.NUM_CONCESSIONE_EDILIZIA == null ? null : (wrp.Appuntamento.NUM_CONCESSIONE_EDILIZIA);
        appuntamento.AQP_Data_Concessione_Edilizia__c = wrp.Appuntamento.DATA_CONCESSIONE_EDILIZIA == null ? null : AQP_Utility.da8a10(wrp.Appuntamento.DATA_CONCESSIONE_EDILIZIA);
        appuntamento.AQP_Comune_Concessione_Edilizia__c = wrp.Appuntamento.COMUNE_CONCESSIONE_EDILIZIA;
        appuntamento.AQP_Fonti_idriche_alternative__c = wrp.Appuntamento.FONTI_IDRICHE_ALTERNATIVE;
        appuntamento.AQP_Componenti_Nucleo__c = wrp.Appuntamento.COMPONENTI_NUCLEO == null ? null : Decimal.valueOf(wrp.Appuntamento.COMPONENTI_NUCLEO);
        appuntamento.AQP_Proprieta_del_muro__c = wrp.Appuntamento.PROPRIETA_DEL_MURO;
        appuntamento.AQP_Autorizzazione_Scarico__c = wrp.Appuntamento.AUTORIZZAZIONE_SCARICO;
        appuntamento.AQP_Numero_autorizzazione_scarico__c = wrp.Appuntamento.NUMERO_AUTORIZZAZIONE_SCARICO == null ? null : wrp.Appuntamento.NUMERO_AUTORIZZAZIONE_SCARICO;
        appuntamento.AQP_Data_autorizzazione_scarico__c = wrp.Appuntamento.DATA_AUTORIZZAZIONE_SCARICO == null ? null : AQP_Utility.da8a10(wrp.Appuntamento.DATA_AUTORIZZAZIONE_SCARICO);
        appuntamento.AQP_Comune_autorizzazione_scarico__c = wrp.Appuntamento.COMUNE_AUTORIZZAZIONE_SCARICO;
        appuntamento.AQP_Sezione_Urbana__c = wrp.Appuntamento.SEZIONE_URBANA;
        appuntamento.AQP_Foglio__c = wrp.Appuntamento.FOGLIO;
        appuntamento.AQP_Particella__c = wrp.Appuntamento.PARTICELLA;
        appuntamento.AQP_Sub__c = wrp.Appuntamento.SUB;
        appuntamento.AQP_Non_accatastato__c = wrp.Appuntamento.NON_ACCATASTATO;
        appuntamento.AQP_Non_accatastabile__c = wrp.Appuntamento.NON_ACCATASTABILE;
        appuntamento.AQP_Qualita__c = wrp.Appuntamento.QUALITA;
        appuntamento.AQP_Comunicazione__c = wrp.Appuntamento.COMUNICAZIONE;
        appuntamento.AQP_Societa_terzi__c = wrp.Appuntamento.SOCIETA_TERZE;
        appuntamento.AQP_Adeguamento_calibro__c = wrp.Appuntamento.ADEGUAMENTO_CALIBRO;
        appuntamento.AQP_Analisi_di_laboratorio__c = wrp.Appuntamento.ANALISI_DI_LABORATORIO;
        appuntamento.AQP_AttiAutorizzativi__c = wrp.AttiAutorizzativi;
        appuntamento.AQP_CAP_int__c = wrp.Appuntamento.CAP_INT;
        appuntamento.AQP_Causale_Esito_Appuntamento__c = wrp.CausaleEsitoAppuntamento;
        appuntamento.AQP_Civico_acqua__c = wrp.Appuntamento.CIVICO_ACQUA;
        appuntamento.AQP_Civico_edificio__c = wrp.Appuntamento.CIVICO_EDIFICIO;
        appuntamento.AQP_Civico_Int__c = wrp.Appuntamento.CIVICO_INT;
        appuntamento.AQP_Cliente_Stagionale__c = wrp.Appuntamento.CLIENTE_STAGIONALE;
        appuntamento.AQP_Cod_Impianto__c = wrp.Appuntamento.COD_IMPIANTO;
        appuntamento.AQP_Cod_ubicazione_app__c = wrp.Appuntamento.COD_UBIC_APP;
        appuntamento.AQP_Codice_Comune_Catastale__c = wrp.Appuntamento.CODICE_COMUNE_CATASTALE;
        appuntamento.AQP_Cognome_Int__c = wrp.Appuntamento.COGNOME_INT;
        appuntamento.AQP_comune_catastale__c = wrp.Appuntamento.COMUNE_CATASTALE;
        appuntamento.AQP_ComuneCatastale__c = wrp.Appuntamento.COMUNE_CATASTALE;
        appuntamento.AQP_Comune_Int__c = wrp.Appuntamento.COMUNE_INT;
        appuntamento.AQP_Contatore_Aggiuntivo__c = wrp.Appuntamento.CONTATORE_AGGIUNTIVO;
        appuntamento.AQP_ContrattoObbligatorio__c = wrp.ContrattoObbligatorio;
        appuntamento.AQP_da_ubicare_acqua__c = wrp.Appuntamento.DA_UBICARE_ACQUA;
        appuntamento.AQP_Data_Esito_Sopralluogo__c = wrp.Appuntamento.DATA_ESITO_SOPRALLUOGO;
        appuntamento.AQP_Data_ticket_ACS__c = wrp.Appuntamento.DATA_TICKET_ACS == null ? null : AQP_Utility.da8a10(wrp.Appuntamento.DATA_TICKET_ACS);
        appuntamento.AQP_Esito_Appuntamento__c = wrp.EsitoAppuntamento;
        appuntamento.AQP_Esito_Sopralluogo__c = wrp.Appuntamento.ESITO_SOPRALLUOGO;
        appuntamento.AQP_Id_Appuntamento_Agenda__c = wrp.IdAppuntamentoAgenda;
        appuntamento.AQP_IdDocumentiConsegnati__c = wrp.IdDocumentiConsegnati;
        appuntamento.AQP_Indirizzo_Int__c = wrp.Appuntamento.INDIRIZZO_INT;
        appuntamento.AQP_Latitudine_acqua__c = wrp.Appuntamento.LATITUDINE_ACQUA;
        appuntamento.AQP_longitudine_acqua__c = wrp.Appuntamento.LONGITUDINE_ACQUA;
        appuntamento.AQP_Maggiorazione_Industriale__c = wrp.Appuntamento.MAGGIORAZIONE_INDUSTRIALE;
        appuntamento.AQP_MAGGIORAZIONI_VIABILITA__c = wrp.Appuntamento.MAGGIORAZIONI_VIABILITA;
        appuntamento.AQP_N_moduli_contrattuali__c = wrp.Appuntamento.N_MODULI_CONTRATTUALI == null ? null : Decimal.valueOf(wrp.Appuntamento.N_MODULI_CONTRATTUALI);
        appuntamento.AQP_Nazione_Int__c = wrp.Appuntamento.NAZIONE_INT;
        appuntamento.AQP_Nome_Int__c = wrp.Appuntamento.NOME_INT;
        appuntamento.AQP_Numero_Preventivo__c = wrp.Appuntamento.NUMERO_PREVENTIVO;
        appuntamento.AQP_Oneri_Comunali__c = wrp.Appuntamento.ONERI_COMUNALI;
        appuntamento.AQP_Pred_Aggiuntive_Nicchia_Multipli__c = wrp.PredisposizioniAggiuntiveNicchiaMultiplo;
        appuntamento.AQP_Predisposizioni_AggiuntiveTesto__c = wrp.PredisposizioniAggiuntiveTesto;
        appuntamento.AQP_Prescrizioni_requisiti_tecnici__c = wrp.Appuntamento.PRESCRIZIONI_REQUISITI_TECNCI;
        appuntamento.AQP_proiezione_mt_idrico__c = wrp.Appuntamento.PROIEZIONE_MT_IDRICO;
        appuntamento.AQP_Rag_Soc_Int__c = wrp.Appuntamento.RAG_SOC_INT;
        appuntamento.AQP_Settore_Industriale__c = wrp.Appuntamento.SETTORE_INDUSTRIALE;
        appuntamento.AQP_Sottocivico_acqua__c = wrp.Appuntamento.SOTTOCIVICO_ACQUA;
        appuntamento.AQP_Sottocivico_edificio__c = wrp.Appuntamento.SOTTOCIVICO_EDIFICIO;
        appuntamento.AQP_Sottocivico_Intestatario__c = wrp.Appuntamento.SOTTOCIVICO_INT;
        appuntamento.AQP_Tassonomia__c = wrp.Appuntamento.TASSONOMIA;
        appuntamento.AQP_Tel_2_Int__c = wrp.Appuntamento.TEL_2_INT;
        appuntamento.AQP_Tel_Int__c = wrp.Appuntamento.TEL_INT;
        appuntamento.AQP_Tipo_allacciamento_fogna__c = wrp.Appuntamento.TIPO_ALLACCIAMENTO_FOGNA;
        appuntamento.AQP_Tipo_Edificio__c = wrp.Appuntamento.TIPO_EDIFICIO;
        appuntamento.AQP_Tipo_impianto__c = wrp.Appuntamento.TIPO_IMPIANTO;
        appuntamento.AQP_Tipo_Scarico__c = wrp.Appuntamento.TTIPO_SCARICO;
        appuntamento.AQP_Tipo_Servizio__c = wrp.Appuntamento.TIPO_SERVIZIO;
        appuntamento.AQP_Tipo_uso__c = wrp.Appuntamento.TIPO_USO;
        appuntamento.AQP_Totale_preventivo__c = wrp.Appuntamento.TOTALE_PREVENTIVO == null ? null : Decimal.valueOf(wrp.Appuntamento.TOTALE_PREVENTIVO);
        appuntamento.AQP_Trasformazione__c = wrp.Appuntamento.TRASFORMAZIONE;
        appuntamento.AQP_Ubicazione_Fogna_JSON__c = wrp.UbicazioniFogna == null ? null : JSON.serialize(wrp.UbicazioniFogna);
        appuntamento.AQP_Via_acqua__c = wrp.Appuntamento.VIA_ACQUA;
        //[START MOD RM 26/03/2024]  @Author:r.mauriello@almaviva.it @Description:BG-001120 Gestione Descrizione Via dal codiceTrattoVia
        AQP_Stradario__c stradarioViaAcqua = getStradarioFromCodiceTrattoVia(wrp.Appuntamento.VIA_ACQUA);
        if (stradarioViaAcqua.Id != null) {
            appuntamento.AQP_Via_Acqua_Descrizione__c = stradarioViaAcqua.Name;
        } else {
            appuntamento.AQP_Via_Acqua_Descrizione__c = wrp.Appuntamento.VIA_ACQUA;
        }
        AQP_Stradario__c stradarioViaEdificio = getStradarioFromCodiceTrattoVia(wrp.Appuntamento.VIA_EDIFICIO);
        if (stradarioViaEdificio.Id != null) {
            appuntamento.AQP_Via_edificio_Descrizione__c = stradarioViaEdificio.Name;
        } else {
            appuntamento.AQP_Via_edificio_Descrizione__c = wrp.Appuntamento.VIA_EDIFICIO;
        }
        //[END MOD RM 26/03/2024] @Author:r.mauriello@almaviva.it @Description: Gestione Descrizione Via dal codiceTrattoVia
        appuntamento.AQP_Via_edificio__c = wrp.Appuntamento.VIA_EDIFICIO;
        appuntamento.AQP_Via4_acqua__c = wrp.Appuntamento.VIA4_ACQUA;
        appuntamento.AQP_Via4_edificio__c = wrp.Appuntamento.VIA4_EDIFICIO;
        appuntamento.AQP_CONTRATTO_DA_SUB_INN__c = wrp.Appuntamento.CONTRATTO_DA_SUB_INN;
        appuntamento.AQP_Causale_Esenzione__c = wrp.Appuntamento.CAUSALE_ESENZIONE;
        appuntamento.AQP_IdTicketOriginario__c = wrp.IdTicketOriginario;
        appuntamento.AQP_CAUSALE_ESITO_SOPRALLUOGO__c = wrp.Appuntamento.CAUSALE_ESITO_SOPRALLUOGO;
        appuntamento.AQP_CONTATORE__c = wrp.Appuntamento.CONTATORE;
        appuntamento.AQP_ESITO_SAP__c = wrp.Appuntamento.ESITO_SAP;
        appuntamento.AQP_Lettura_Contatore__c = wrp.Appuntamento.LETTURA_CONTATORE;
        appuntamento.AQP_CODICE_MAGAZZINO__c = wrp.Appuntamento.CODICE_MAGAZZINO;
        appuntamento.AQP_CODICE_DIVISIONE__c = wrp.Appuntamento.CODICE_DIVISIONE;
        appuntamento.AQP_DATA_ATTIVAZIONE_ALLACCIAMENTO__c = wrp.Appuntamento.DATA_ATTIVAZIONE_ALLACCIAMENTO;
        appuntamento.AQP_CONTATORE_ANT_SUCCESSIVO__c = wrp.Appuntamento.CONTATORE_ANT_SUCCESSIVO;
        appuntamento.AQP_ACCESSIBILITA__c = wrp.Appuntamento.ACCESSIBILITA;
        appuntamento.AQP_TIPO_LAVORO_IDRICO__c = wrp.Appuntamento.TIPO_LAVORO_IDRICO;
        appuntamento.AQP_TIPO_LAVORO_FOGNA__c = wrp.Appuntamento.TIPO_LAVORO_FOGNA;
        appuntamento.AQP_ACQUISISCE_FIRMA__c = wrp.Appuntamento.ACQUISISCE_FIRMA;
        appuntamento.AQP_ANNOTAZ_TECNICO_REALIZZATIVE__c = wrp.Appuntamento.ANNOTAZ_TECNICO_REALIZZATIVE;
        appuntamento.AQP_ANOMALIE_CONT_SOST__c = wrp.Appuntamento.ANOMALIE_CONT_SOST;
        appuntamento.AQP_ATTI_AUTORIZZATIVI__c = wrp.Appuntamento.ATTI_AUTORIZZATIVI;
        appuntamento.AQP_AUTORIZZAZIONI__c = wrp.Appuntamento.AUTORIZZAZIONI;
        appuntamento.AQP_CAP_RECAPITO_BOLLETTA__c = wrp.Appuntamento.CAP_RECAPITO_BOLLETTA;
        appuntamento.AQP_CARATTERISTICHE_LUOGO__c = wrp.Appuntamento.CARATTERISTICHE_LUOGO;
        appuntamento.AQP_CASELLA_RECAPITO_BOLLETTA__c = wrp.Appuntamento.CASELLA_RECAPITO_BOLLETTA;
        appuntamento.AQP_CAUS_NON_FATTIBILITA__c = wrp.Appuntamento.CAUS_NON_FATTIBILITA;
        appuntamento.AQP_CAUSALE_ANNULLAMENTO__c = wrp.Appuntamento.CAUSALE_ANNULLAMENTO;
        appuntamento.AQP_CAUSALE_ATTIVAZIONE_POZZETTO__c = wrp.Appuntamento.CAUSALE_ATTIVAZIONE_POZZETTO;
        appuntamento.AQP_CAUSALE_ATTIVITA__c = wrp.Appuntamento.CAUSALE_ATTIVITA;
        appuntamento.AQP_CAUSALE_NON_DISALIMENTABILITA__c = wrp.Appuntamento.CAUSALE_NON_DISALIMENTABILITA;
        appuntamento.AQP_CausaleEsitoAppuntamento__c = wrp.CausaleEsitoAppuntamento;
        appuntamento.AQP_CODICE_SIGILLO__c = wrp.Appuntamento.CODICE_SIGILLO;
        appuntamento.AQP_CODICE_ZCOC__c = wrp.Appuntamento.CODICE_ZCOC;
        appuntamento.AQP_CODICE_ZONA__c = wrp.Appuntamento.CODICE_ZONA;
        appuntamento.AQP_COGNOME_OPERATORE_ASSEGNATARIO__c = wrp.Appuntamento.COGNOME_OPERATORE_ASSEGNATARIO;
        appuntamento.AQP_COGNOME_OPERATORE_ESITO__c = wrp.Appuntamento.COGNOME_OPERATORE_ESITO;
        appuntamento.AQP_COGNOME_RICHIEDENTE__c = wrp.Appuntamento.COGNOME_RICHIEDENTE;
        appuntamento.AQP_COLLOCAZIONE_CONTATORE__c = wrp.Appuntamento.COLLOCAZIONE_CONTATORE;
        appuntamento.AQP_COMUNE_AMMINISTRATIVO__c = wrp.Appuntamento.COMUNE_AMMINISTRATIVO;
        appuntamento.AQP_COMUNE_RECAPITO_BOLLETTA__c = wrp.Appuntamento.COMUNE_RECAPITO_BOLLETTA;
        appuntamento.AQP_CON_PRESENZA_CLIENTE__c = wrp.Appuntamento.CON_PRESENZA_CLIENTE;
        appuntamento.AQP_CON_SOPRALLUOGO__c = wrp.Appuntamento.CON_SOPRALLUOGO;
        appuntamento.AQP_CONSENSO_ANTICIPO_PRESTAZIONE__c = wrp.Appuntamento.CONSENSO_ANTICIPO_PRESTAZIONE;
        // appuntamento.AQP_CONSORTILE__c = wrp.Appuntamento.CONSORTILE;
        appuntamento.AQP_CONTATORE_DA_SUB_INN__c = wrp.Appuntamento.CONTATORE_DA_SUB_INN;
        appuntamento.AQP_CONTATORE_PADRE__c = wrp.Appuntamento.CONTATORE_PADRE;
        appuntamento.AQP_CONTATORE_SOSTITUITO__c = wrp.Appuntamento.CONTATORE_SOSTITUITO;
        appuntamento.AQP_DATA_APPUNTAMENTO__c = wrp.Appuntamento.DATA_APPUNTAMENTO;
        appuntamento.AQP_DATA_CONSEGNA__c = wrp.Appuntamento.DATA_CONSEGNA;
        appuntamento.AQP_DATA_DI_NASCITA_PERSONA_FISICA__c = wrp.Appuntamento.DATA_DI_NASCITA_PERSONA_FISICA;
        appuntamento.AQP_DATA_ESECUZIONE_APPUNTAMENTO__c = wrp.Appuntamento.DATA_ESECUZIONE_APPUNTAMENTO;
        //[START MOD RM 23/04/2024]  @Author:r.mauriello@almaviva.it @Description:Aggiunta dataEsecuzioneAppuntamento
        appuntamento.AQP_DataEsecuzioneAppuntamento__c = wrp.DataEsecuzioneAppuntamento;
        appuntamento.AQP_DATA_FINE_CONTRATTO__c = wrp.Appuntamento.DATA_FINE_CONTRATTO;
        appuntamento.AQP_DATA_INIZIO_PRESTAZIONE__c = wrp.Appuntamento.DATA_INIZIO_PRESTAZIONE;
        appuntamento.AQP_DATA_INSERIMENTO_APP__c = wrp.Appuntamento.DATA_INSERIMENTO_APP;
        appuntamento.AQP_DATA_LETTURA__c = wrp.Appuntamento.DATA_LETTURA;
        appuntamento.AQP_DATA_LETTURA_CONT_PADRE__c = wrp.Appuntamento.DATA_LETTURA_CONT_PADRE;
        appuntamento.AQP_DATA_LETTURA_SOSTITUITO__c = wrp.Appuntamento.DATA_LETTURA_SOSTITUITO;
        appuntamento.AQP_DATA_PREVENTIVO__c = wrp.Appuntamento.DATA_PREVENTIVO;
        appuntamento.AQP_DATA_RICEZIONE_DISDETTA__c = wrp.Appuntamento.DATA_RICEZIONE_DISDETTA;
        appuntamento.AQP_DATA_RICEZIONE_RICHIESTA__c = wrp.Appuntamento.DATA_RICEZIONE_RICHIESTA;
        appuntamento.AQP_DATA_SBLOCCO_PRESTAZIONE__c = wrp.Appuntamento.DATA_SBLOCCO_PRESTAZIONE;
        appuntamento.AQP_DATA_SOTTOSCRIZIONE__c = wrp.Appuntamento.DATA_SOTTOSCRIZIONE;
        appuntamento.AQP_DATASTAMP__c = wrp.Appuntamento.DATASTAMP;
        appuntamento.AQP_DENOM_RECAPITO_BOLLETTA__c = wrp.Appuntamento.DENOM_RECAPITO_BOLLETTA;
        appuntamento.AQP_DETTAGLIO_TICKET_ACS__c = wrp.Appuntamento.DETTAGLIO_TICKET_ACS;
        appuntamento.AQP_DOC_NON_VINCOLANTE_X_ALLACCIO__c = wrp.Appuntamento.DOC_NON_VINCOLANTE_X_ALLACCIO;
        appuntamento.AQP_DOC_VINCOLANTE_X_ALLACCIO__c = wrp.Appuntamento.DOC_VINCOLANTE_X_ALLACCIO;
        appuntamento.AQP_DOCUMENTI_ACS__c = wrp.Appuntamento.DOCUMENTI_ACS;
        appuntamento.AQP_DOCUMENTI_SAP__c = wrp.Appuntamento.DOCUMENTI_SAP;
        appuntamento.AQP_EFFETTUA_SOPRALLUOGO__c = wrp.Appuntamento.EFFETTUA_SOPRALLUOGO;
        appuntamento.AQP_EffettuaSopralluogo__c = wrp.EffettuaSopralluogo;
        appuntamento.AQP_EMAIL__c = wrp.Appuntamento.EMAIL;
        appuntamento.AQP_EMAIL_PEC__c = wrp.Appuntamento.EMAIL_PEC;
        appuntamento.AQP_ESITATO_WS__c = wrp.Appuntamento.ESITATO_WS;
        appuntamento.AQP_Esito__c = wrp.Esito;
        appuntamento.AQP_ESITO_GEOCALL__c = wrp.Appuntamento.ESITO_GEOCALL;
        appuntamento.AQP_EsitoSAP__c = wrp.EsitoSAP;
        appuntamento.AQP_FASCIA_A__c = wrp.Appuntamento.FASCIA_A;
        appuntamento.AQP_FASCIA_DA__c = wrp.Appuntamento.FASCIA_DA;
        appuntamento.AQP_FLAG_PERSONALIZZATO__c = wrp.Appuntamento.FLAG_PERSONALIZZATO;
        appuntamento.AQP_FOGNANTE_DEPURATIVA__c = wrp.Appuntamento.FOGNANTE_DEPURATIVA;
        appuntamento.AQP_FUORI_DA_CONVENZIONE_ATO__c = wrp.Appuntamento.FUORI_DA_CONVENZIONE_ATO;
        appuntamento.AQP_ID_APPUNTAMENTO__c = wrp.Appuntamento.ID_APPUNTAMENTO;
        appuntamento.AQP_ID_TICKET_ACS__c = wrp.Appuntamento.ID_TICKET_ACS;
        appuntamento.AQP_ID_TICKET_SOL__c = wrp.Appuntamento.ID_TICKET_SOL;
        appuntamento.AQP_IMPMULTIPLO_DA_REALIZZARE__c = wrp.Appuntamento.IMPMULTIPLO_DA_REALIZZARE;
        appuntamento.AQP_IMPMULTIPLO_ESISTENTE__c = wrp.Appuntamento.IMPMULTIPLO_ESISTENTE;
        appuntamento.AQP_INDIRIZZO_RECAPITO_BOLLETTA__c = wrp.Appuntamento.INDIRIZZO_RECAPITO_BOLLETTA;
        appuntamento.AQP_INTESTATARIO_DELEGATO__c = wrp.Appuntamento.INTESTATARIO_DELEGATO;
        appuntamento.AQP_LATITUDINE__c = wrp.Appuntamento.LATITUDINE;
        appuntamento.AQP_LATITUDINE_INIZIO_PRESTAZIONE__c = wrp.Appuntamento.LATITUDINE_INIZIO_PRESTAZIONE;
        appuntamento.AQP_LATITUDINEBOOKING__c = wrp.Appuntamento.LATITUDINEBOOKING;
        appuntamento.AQP_Lettura_Contatore_Padre__c = wrp.Appuntamento.LETTURA_CONTATORE_PADRE;
        appuntamento.AQP_Lettura_Contatore_Sostituito__c = wrp.Appuntamento.LETTURA_CONTATORE_SOSTITUITO;
        appuntamento.AQP_LONGITUDINE__c = wrp.Appuntamento.LONGITUDINE;
        appuntamento.AQP_LONGITUDINE_INIZIO_PRESTAZIONE__c = wrp.Appuntamento.LONGITUDINE_INIZIO_PRESTAZIONE;
        appuntamento.AQP_LONGITUDINEBOOKING__c = wrp.Appuntamento.LONGITUDINEBOOKING;
        appuntamento.AQP_LUOGO_NASCITA__c = wrp.Appuntamento.LUOGO_NASCITA;
        appuntamento.AQP_LUOGO_REGISTRAZIONE_IMPRESA__c = wrp.Appuntamento.LUOGO_REGISTRAZIONE_IMPRESA;
        appuntamento.AQP_MANOMISSIONE_SEDE_STRADALE__c = wrp.Appuntamento.MANOMISSIONE_SEDE_STRADALE;
        appuntamento.AQP_MAT__c = wrp.Appuntamento.MAT;
        appuntamento.AQP_Maggiorazioni_viabilit__c = wrp.Appuntamento.MAGGIORAZIONI_VIABILITA;
        appuntamento.AQP_MODALITA_DI_PAGAMENTO__c = wrp.Appuntamento.MODALITA_DI_PAGAMENTO;
        appuntamento.AQP_MODIFICATI_DATI_IN_CAMPO__c = wrp.Appuntamento.MODIFICATI_DATI_IN_CAMPO;
        appuntamento.AQP_MULTIPLO__c = wrp.Appuntamento.MULTIPLO;
        appuntamento.AQP_MULTIPLO_DA_ATTIVARE__c = wrp.Appuntamento.MULTIPLO_DA_ATTIVARE;
        appuntamento.AQP_MULTIPLO_PUNTI_TOTALI__c = wrp.Appuntamento.MULTIPLO_PUNTI_TOTALI;
        appuntamento.AQP_N_MODULI_RILEVATI__c = wrp.Appuntamento.N_MODULI_RILEVATI;
        appuntamento.AQP_NECESSITA_BON_SOSTITUZIONE__c = wrp.Appuntamento.NECESSITA_BON_SOSTITUZIONE;
        appuntamento.AQP_NOLO_CONTATORE__c = wrp.Appuntamento.NOLO_CONTATORE;
        appuntamento.AQP_NOME_OPERATORE_ASSEGNATARIO__c = wrp.Appuntamento.NOME_OPERATORE_ASSEGNATARIO;
        appuntamento.AQP_NOME_OPERATORE_ESITO__c = wrp.Appuntamento.NOME_OPERATORE_ESITO;
        appuntamento.AQP_NOME_SQUADRA__c = wrp.Appuntamento.NOME_SQUADRA;
        appuntamento.AQP_NON_DISALIMENTABILE__c = wrp.Appuntamento.NON_DISALIMENTABILE;
        appuntamento.AQP_NON_FATTIBILITA_ALLACCIAMENTO__c = wrp.Appuntamento.NON_FATTIBILITA_ALLACCIAMENTO;
        appuntamento.AQP_NOTE_ABITATO__c = wrp.Appuntamento.NOTE_ABITATO;
        appuntamento.AQP_NOTE_INSTALLATORE__c = wrp.Appuntamento.NOTE_INSTALLATORE;
        appuntamento.AQP_NOTE_PER_IL_LETTURISTA__c = wrp.Appuntamento.NOTE_PER_IL_LETTURISTA;
        appuntamento.AQP_NUM_COMPONENTI_RILEVATI__c = wrp.Appuntamento.NUM_COMPONENTI_RILEVATI;
        appuntamento.AQP_NUMERO_DI_REGISTRO_IMPRESA__c = wrp.Appuntamento.NUMERO_DI_REGISTRO_IMPRESA;
        appuntamento.AQP_ORA_ESITO__c = wrp.Appuntamento.ORA_ESITO;
        appuntamento.AQP_ORA_INIZIO_PRESTAZIONE__c = wrp.Appuntamento.ORA_INIZIO_PRESTAZIONE;
        appuntamento.AQP_ORA_RICEZIONE_DISDETTA__c = wrp.Appuntamento.ORA_RICEZIONE_DISDETTA;
        appuntamento.AQP_ORA_RICEZIONE_RICHIESTA__c = wrp.Appuntamento.ORA_RICEZIONE_RICHIESTA;
        appuntamento.AQP_ORA_SBLOCCO_PRESTAZIONE__c = wrp.Appuntamento.ORA_SBLOCCO_PRESTAZIONE;
        appuntamento.AQP_P_IVA__c = wrp.Appuntamento.P_IVA;
        appuntamento.AQP_PAVIMENTAZIONE_STRADALE__c = wrp.Appuntamento.PAVIMENTAZIONE_STRADALE;
        appuntamento.AQP_PERSONA_FISICA_GIURIDICA__c = wrp.Appuntamento.PERSONA_FISICA_GIURIDICA;
        appuntamento.AQP_PERTINENZA_REALIZZ_IMPIANTI__c = wrp.Appuntamento.PERTINENZA_REALIZZ_IMPIANTI;
        appuntamento.AQP_PRESCRIZIONI_TECNICHE__c = wrp.Appuntamento.PRESCRIZIONI_TECNICHE;
        appuntamento.AQP_PRESENZE_STABILI__c = wrp.Appuntamento.PRESENZE_STABILI;
        appuntamento.AQP_PRESSO_RECAPITO_BOLLETTA__c = wrp.Appuntamento.PRESSO_RECAPITO_BOLLETTA;
        appuntamento.AQP_PRIMA_DATA_PROPOSTA__c = wrp.Appuntamento.PRIMA_DATA_PROPOSTA;
        appuntamento.AQP_PRIVATO_ORGANIZZAZIONE__c = wrp.Appuntamento.PRIVATO_ORGANIZZAZIONE;
        // appuntamento.AQP_PROIEZIONE_MT_FOGNA__c = wrp.Appuntamento.PROIEZIONE_MT_FOGNA;
        appuntamento.AQP_PROVINCIA_RECAPITO_BOLLETTA__c = wrp.Appuntamento.PROVINCIA_RECAPITO_BOLLETTA;
        appuntamento.AQP_RIPRISTINO_FOGNA_ESISTENTE__c = wrp.Appuntamento.RIPRISTINO_FOGNA_ESISTENTE;
        appuntamento.AQP_RIPRISTINO_IDRICO_ESISTENTE__c = wrp.Appuntamento.RIPRISTINO_IDRICO_ESISTENTE;
        appuntamento.AQP_RITARDO_CAUSA_CLIENTE__c = wrp.Appuntamento.RITARDO_CAUSA_CLIENTE;
        appuntamento.AQP_SEQUENZA_CONTATORI__c = wrp.Appuntamento.SEQUENZA_CONTATORI;
        appuntamento.AQP_SESSO__c = wrp.Appuntamento.SESSO;
        appuntamento.AQP_SMS__c = wrp.Appuntamento.SMS;
        appuntamento.AQP_SOCIETA_TERZE__c = wrp.Appuntamento.SOCIETA_TERZE;
        appuntamento.AQP_SOTTOCIVICO_RECAPITO_BOLLETTA__c = wrp.Appuntamento.SOTTOCIVICO_RECAPITO_BOLLETTA;
        appuntamento.AQP_STAMPA_CONSEGNACONTRATTO__c = wrp.Appuntamento.STAMPA_CONSEGNACONTRATTO;
        appuntamento.AQP_STATO_APPUNTAMENTO__c = wrp.Appuntamento.STATO_APPUNTAMENTO;
        appuntamento.AQP_TEL_RICHIEDENTE__c = wrp.Appuntamento.TEL_RICHIEDENTE;
        appuntamento.AQP_TICKET_IMPIANTO_PADRE__c = wrp.Appuntamento.TICKET_IMPIANTO_PADRE;
        appuntamento.AQP_TIPO_ALLACCIO_DA_REALIZZARE__c = wrp.Appuntamento.TIPO_ALLACCIO_DA_REALIZZARE;
        appuntamento.AQP_TIPO_LETTURA__c = wrp.Appuntamento.TIPO_LETTURA;
        appuntamento.AQP_TIPO_LETTURA_SUB__c = wrp.Appuntamento.TIPO_LETTURA_SUB;
        appuntamento.AQP_TIPOLOGIA_CONTRATTO__c = wrp.Appuntamento.TIPOLOGIA_CONTRATTO;
        appuntamento.AQP_UNITA_MODULO_CONTRATTUALE__c = wrp.Appuntamento.UNITA_MODULO_CONTRATTUALE;
        appuntamento.AQP_PIANO_TUTELA_DELLE_ACQUE__c = wrp.Appuntamento.PIANO_TUTELA_DELLE_ACQUE;
        appuntamento.AQP_CLIENTE_PRESENTE__c = wrp.Appuntamento.CLIENTE_PRESENTE;
        appuntamento.AQP_CLASSIFICAZIONE_FISCALE__c = wrp.Appuntamento.CLASSIFICAZIONE_FISCALE;
        appuntamento.AQP_COD_FISCALE__c = wrp.Appuntamento.COD_FISCALE;
        appuntamento.AQP_COD_FISCALE_RICH__c = wrp.Appuntamento.COD_FISCALE_RICH;
        //START MOD d.basso@almaviva.it 19/01/2024 nuovo contratto
        appuntamento.AQP_CODICE_CA__c = wrp.Appuntamento.CODICE_CA;
        appuntamento.AQP_CODICE_BP__c = wrp.Appuntamento.CODICE_BP;
        //                    appuntamento.AQP_COD_UBIC_APP_FOGNA__c = wrp.Appuntamento.;
        //                    appuntamento.AQP_ID_UBICAZIONE__c = wrp.Appuntamento.;
        //END MOD d.basso@almaviva.it 19/01/2024 nuovo contratto
        update appuntamento;
    }
}