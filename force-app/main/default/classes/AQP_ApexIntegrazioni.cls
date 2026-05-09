public without sharing class AQP_ApexIntegrazioni {
    public class wrpRitornoIntegrazioni {
        public String Stato;
        public String Messaggio;
    }

    public static Set<String> idsRecordTypeForIA66 = new Set<String>{
            AQP_Constants.VOLTURA_RECORDTYPEID, AQP_Constants.INNOVAZIONE_CON_VOLTURA_RECORDTYPEID, AQP_Constants.INNOVAZIONE_CON_PREVENTIVO_RECORDTYPEID, AQP_Constants.INNOVAZIONE_SENZA_PREVENTIVO_RECORDTYPEID, AQP_Constants.NUOVO_CONTRATTO_RECORDTYPEID, AQP_Constants.NUOVO_ALLACCIO_RECORDTYPEID, AQP_Constants.RECESSO_RECORDTYPEID
    };

    //[START MOD RM 21/02/2024]  @Author:r.mauriello@almaviva.it @Description:Wrapper Deprecato
    /* public class esitoWrpNuovoAllaccio {
        public string esito;
        public String firmaContratto;
        public String firmaPreventivo;
        public String docVinc;
        public string TipoLavoro;
        public Boolean ImpiantoFiglio;
        //[START MOD CC 24/10/2023] @Author: Carmine Calvanese @Description:New Campi del wrp di ritorno di nuovo allaccio
        public String modificaImpianto;
        public String azione;
        public String esitoEsistenza;
        //[END MOD CC 24/10/2023] @Author: Carmine Calvanese @Description:New Campi del wrp di ritorno di nuovo allaccio
    }*/

    static String integrazioneRiattivaMotore = 'AQP_Motore_Ritorno_Integrazione';
    // tutte le integrazioni devono essere sviluppate come @Future e come ultima operazione devono chiamare integrazioneRiattivaMotore

    public static void getCreazioneLavoroReturn(String caseId) {
        ID jobID = System.enqueueJob(new QueueableConfermaAppuntamento(caseId, 'getCreazioneLavoroReturn'));
    }

    public static void getCheckLetturaReturn(String caseId) {
        ID jobID = System.enqueueJob(new QueueableConfermaAppuntamento(caseId, 'checkLettura'));
    }

    public static void getEseguiVolturaReturn(String caseId) {
        ID jobID = System.enqueueJob(new QueueableConfermaAppuntamento(caseId, 'WfSapVoltura'));
    }

    //# Raffaele Granato: Processo: Domiciliazione - Fase: Chisura Case
    public static void chiusuraCaseDomiciliazioneInvoke(String caseId) {
        ID jobID = System.enqueueJob(new QueueableConfermaAppuntamento(caseId, 'chiusuraCaseDomiciliazioneInvoke'));
    }

    //SIMONE PICCINELLI: VERIFICA CONTATORE
    @future(callout=true)
    public static void getIntegrazioneLettereReturn(String caseId) {
        AQP_SAPUtility.retWrapper result = AQP_GetParametriLettereVerificaContatore.aggiornaVerbale(caseId);
        Map<String, Object> ipOutputErr = new Map<String, Object>();
        Map<String, Object> input = new Map<String, Object>();

        input.put('caseId', caseId);
        input.put('ritorno', result.esito);
        input.put('messaggio', result.messaggio);
        ipOutputErr = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(integrazioneRiattivaMotore, input, new Map<String, Object>());
    }

    //# Raffaele Granato: Processo: Domiciliazione - Fase: Chisura Case

    //# Dario Basso: Trasformazione dei ritorni delle integrazioni in Parametri per RiattivaCase
    /* public static String EsitoInParametro(String processo, String esito, String caseId, String nomeIntegrazione) {
        System.debug('EsitoInParametro: ' + processo);
        if (processo.equalsIgnoreCase('Verifica Livello Pressione')) {
            return VerificaLivelloPressione(processo, esito, caseId, nomeIntegrazione);
        } else if (processo.equalsIgnoreCase('altro')) {
            return esito;
        } else if (processo.equalsIgnoreCase('Singolarizzazione')) {
            if (nomeIntegrazione.equalsIgnoreCase('esito appuntamento GeoCall')) {
                return returnAzioneEsitoGeoCall(processo, esito, caseId, nomeIntegrazione);
            } else if (nomeIntegrazione.equalsIgnoreCase('esito appuntamento WF SAP OdV e RF ISU')) {
                return esito;
            }
        } else if (processo.equalsIgnoreCase(AQP_Constants.NOME_PROCESSO_NUOVO_ALLACCIO)) {
            if (nomeIntegrazione.equalsIgnoreCase('esito appuntamento GeoCall')) {
                return esito;
            }
        }
        //[START MOD CC 08/11/2023] @Author: Carmine Calvanese @Description:
        else if (processo.containsIgnoreCase('Innovazione')) {
            if (nomeIntegrazione.equalsIgnoreCase('esito appuntamento GeoCall')) {
                return returnAzioneEsitoGeoCall(processo, esito, caseId, nomeIntegrazione);
            } else if (nomeIntegrazione.equalsIgnoreCase('attesa esito odl')) {
                return returnAzioneEsitoGeoCall(processo, esito, caseId, nomeIntegrazione);
            } else {
                return esito;
            }
        }
        //[END MOD CC 08/11/2023] @Author: Carmine Calvanese @Description:
        else if (processo.equalsIgnoreCase(AQP_Constants.NOME_PROCESSO_NUOVO_CONTRATTO)) {
            if (nomeIntegrazione.equalsIgnoreCase('esito appuntamento GeoCall')) {
                return returnAzioneEsitoGeoCall(processo, esito, caseId, nomeIntegrazione);
            } else if (nomeIntegrazione.equalsIgnoreCase('attesa esito odl')) {
                return returnNuovoContrattoAttesaEsitoOdl(processo, esito, caseId, nomeIntegrazione);
            } else {
                return esito;
            }
        } else {
            return esito;
        }
        return '';
    }*/

    //[START MOD RM 21/02/2024]  @Author:r.mauriello@almaviva.it @Description:Refactor Esito in Parametro ---> E' solo un'utility dell'Integration procedure
    public static String EsitoInParametro(String processo, String esito, String caseId, String nomeIntegrazione) {
        System.debug('EsitoInParametro: ' + esito);
        return esito;
    }
    //[END MOD RM 21/02/2024] @Author:r.mauriello@almaviva.it @Description: Refactor Esito in Parametro ---> E' solo un'utility dell'Integration procedure

    @future(callout=true)
    public static void chiusuraAnticipataSAP(string caseId) {
        List<Case> cases = [SELECT id, ParentId, AQP_Numero_Fattura_Unica__c, AQP_TICKET_ID__c, Status, AQP_Processo__c, AQP_Service_Point__c, AQP_Service_Point__r.AQP_Stato__c, AQP_Service_Point__r.AQP_Codice_Impianto__c, AQP_Numero_Preventivo__c, AQP_Numero_Fattura__c, AQP_Data_Scadenza_MAV__c, AQP_Pagamento_avvenuto__c, AQP_MAV_Scaduto__c, AQP_Preventivo_Scaduto__c FROM Case WHERE Id = :caseId];

        //[START MOD RM 29/03/2024]  @Author:r.mauriello@almaviva.it @Description:Chiusura anticipata SAP per Nuovo Contratto - causale Geocall o START
        AQP_ChiusuraAnticipataSapWS.chiusuraAnticipataResponse resp = new AQP_ChiusuraAnticipataSapWS.chiusuraAnticipataResponse();
        if (!cases.isEmpty() && cases[0].AQP_Processo__c.equals(AQP_Constants.NOME_PROCESSO_NUOVO_CONTRATTO)) {
            resp = AQP_ChiusuraAnticipataSapWS.chiusuraAnticipataSapNuovoContratto(cases, 'C');
        } else {
            if (!cases.isEmpty() && cases[0].AQP_MAV_Scaduto__c) {
                resp = AQP_ChiusuraAnticipataSapWS.chiusuraAnticipataSapBulk(cases, 'F');
            } else if (!cases.isEmpty() && cases[0].AQP_Preventivo_Scaduto__c) {
                resp = AQP_ChiusuraAnticipataSapWS.chiusuraAnticipataSapBulk(cases, 'P');
            } else {
                return;
            }
        }
        Map<String, Object> ipOutputErr = new Map<String, Object>();
        Map<String, Object> input = new Map<String, Object>();
        //[START MOD CC 24/10/2023] @Author: Carmine Calvanese @Description:Cambio tipo di ritorno
        if (!resp.ChiusuraResponse.isEmpty()) {
            input.put('caseId', caseId);
            input.put('ritorno', resp.ChiusuraResponse[0].ESITO);
            //[START MOD RM 28/11/2023]  @Author:r.mauriello@almaviva.it @Description:
            if (!resp.ChiusuraResponse[0].T_MSG.isEmpty()) {
                input.put('messaggio', resp.ChiusuraResponse[0].T_MSG[0].TEXT);
            }
            //[END MOD RM 28/11/2023] @Author:r.mauriello@almaviva.it @Description:ù
        }

        //[END MOD CC 24/10/2023] @Author: Carmine Calvanese @Description:Cambio tipo di ritorno
        ipOutputErr = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(integrazioneRiattivaMotore, input, new Map<String, Object>());
    }
    //[START MOD FI 15/07/2022]  @Author:Carmine O'Producer  @Description: wfSap
    public static void invokeWfSAPCallout(String caseId, String nomeIntegrazione) {
        ID jobID = System.enqueueJob(new QueueableConfermaAppuntamento(caseId, 'invokeWfSAPCallout', nomeIntegrazione));
    }
    //[END MOD FI 15/07/2022]  @Author:Carmine O'Producer  @Description: wfSap

    //[START MOD FI 11/07/2022]  @Author:f.irrissuto@almaviva.it @Description: CompletamentoDati
    @Future(Callout=true)
    public static void completamentoDatiReturn(String caseId) {
        System.debug('completamentoDatiReturn + caseId: ' + caseId);
        Map<String, Object> input = new Map<String, Object>();
        wrpRitornoIntegrazioni ritornoIntWrapper = new wrpRitornoIntegrazioni();
        AQP_CompletamentoDatiWS.completamentoDatiResponse resp = AQP_CompletamentoDatiWS.sendCompletamentoDati(caseId);
        System.debug('completamentoDatiReturn - response: ' + resp);
        ritornoIntWrapper.Stato = resp.ESITO;
        ritornoIntWrapper.Messaggio = resp.message;
        input.put('caseId', caseId);
        input.put('ritorno', ritornoIntWrapper.stato);
        input.put('messaggio', ritornoIntWrapper.Messaggio);
        // operazione AQP_Riattiva_Motore
        Map<String, Object> ipOutputErr = new Map<String, Object>();
        System.debug('completamentoDatiReturn - chiamaRiattivaMotore: ' + integrazioneRiattivaMotore);
        ipOutputErr = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(integrazioneRiattivaMotore, input, new Map<String, Object>());
    }
    public static void annullamentoLavoriAQPTechReturn(String caseId) {
        ID jobID = System.enqueueJob(new QueueableConfermaAppuntamento(caseId, 'annullamentoLavoriAQPTechReturn'));
    }

    public static void checkLetturareturn(String caseId) {
        System.debug('checkLetturareturn - caseId: ' + caseId);
        Map<String, Object> input = new Map<String, Object>();
        wrpRitornoIntegrazioni ritornoIntWrapper = new wrpRitornoIntegrazioni();
        AQP_CheckLetturaService.CheckLetturaOutput resp = AQP_CheckLetturaService.SendLetturaDati(caseId);
        System.debug('checkLetturareturn - response: ' + resp);
        Case cs = [SELECT Id, AQP_AccolloDebitoria__c FROM Case WHERE Id = :caseId LIMIT 1];
        ritornoIntWrapper.Stato = resp.ESITO;
        if (resp.ESITO == 'OK') {
            if (cs.AQP_AccolloDebitoria__c != null && (cs.AQP_AccolloDebitoria__c == 'TOTALE' || cs.AQP_AccolloDebitoria__c == 'PARZIALE')) {
                ritornoIntWrapper.Stato = 'LetturaOKCreaCase';
            } else {
                ritornoIntWrapper.Stato = 'OK';
            }
        }
        ritornoIntWrapper.Messaggio = resp.errorMessage;
        input.put('caseId', caseId);
        input.put('ritorno', ritornoIntWrapper.Stato);
        input.put('messaggio', ritornoIntWrapper.Messaggio);

        System.debug('checkLetturareturn - input for integrazioneRiattivaMotore: ' + input);

        Map<String, Object> ipOutputErr = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(
                integrazioneRiattivaMotore, input, new Map<String, Object>());
    }


    public static void eseguiVolturareturn(String caseId) {
        System.debug('eseguiVolturareturn + caseId: ' + caseId);
        Map<String, Object> input = new Map<String, Object>();
        wrpRitornoIntegrazioni ritornoIntWrapper = new wrpRitornoIntegrazioni();
        AQP_EseguiVolturaService.EseguiVolturaResponse resp = AQP_EseguiVolturaService.sendEseguiVolturaRequest(caseId);
        System.debug('eseguiVolturareturn - response: ' + resp);
        if (resp.ESITO.equalsIgnoreCase('KO')) {
            String esitoInstradamento = recuperaTipoErrore(resp, caseId);
            if (String.isNotEmpty(esitoInstradamento)) {
                ritornoIntWrapper.Stato = esitoInstradamento;
                if(esitoInstradamento.equalsIgnoreCase('KOFunzionale')){
                    List<Case> caseList = [SELECT Id,OwnerId,CaseNumber FROM Case WHERE Id=:caseId LIMIT 1];
                    if(!caseList.isEmpty()){
                        sendCustomNotification(caseList[0].OwnerId,caseList[0]);
                    }
                }
            } else {
                ritornoIntWrapper.Stato = resp.ESITO;
            }
        } else {
            ritornoIntWrapper.Stato = resp.ESITO;
        }
        ritornoIntWrapper.Messaggio = resp.message;
        input.put('caseId', caseId);
        input.put('ritorno', ritornoIntWrapper.stato);
        input.put('messaggio', ritornoIntWrapper.Messaggio);
        // operazione AQP_Riattiva_Motore
        Map<String, Object> ipOutputErr = new Map<String, Object>();
        System.debug('eseguiVolturareturn - chiamaRiattivaMotore: ' + integrazioneRiattivaMotore);
        ipOutputErr = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(integrazioneRiattivaMotore, input, new Map<String, Object>());
    }

    public static void registrazionePdRReturn(String caseId) {
        System.debug('registrazionePdRReturn + caseId: ' + caseId);
        Map<String, Object> input = new Map<String, Object>();
        wrpRitornoIntegrazioni ritornoIntWrapper = new wrpRitornoIntegrazioni();
        AQP_RegistrazionePdRWS.RegistrazionePdRResponse resp = AQP_RegistrazionePdRWS.sendRegistrazionePdR(caseId);
        System.debug('registrazionePdRReturn - response: ' + resp);
        ritornoIntWrapper.Stato = resp.ESITO;
        ritornoIntWrapper.Messaggio = resp.message;
        input.put('caseId', caseId);
        input.put('ritorno', ritornoIntWrapper.stato);
        input.put('messaggio', ritornoIntWrapper.Messaggio);
        Map<String, Object> ipOutputErr = new Map<String, Object>();
        System.debug('registrazionePdRReturn - chiamaRiattivaMotore: ' + integrazioneRiattivaMotore);
        ipOutputErr = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(integrazioneRiattivaMotore, input, new Map<String, Object>());
    }

    public static void stampaPdRReturn(String caseId) {
        System.debug('stampaPdRReturn + caseId: ' + caseId);
        Map<String, Object> input = new Map<String, Object>();
        wrpRitornoIntegrazioni ritornoIntWrapper = new wrpRitornoIntegrazioni();
        AQP_StampaPdRWS.StampaPDRResponse resp = AQP_StampaPdRWS.sendStampaPdR(caseId);
        System.debug('stampaPdRReturn - response: ' + resp);
        ritornoIntWrapper.Stato = resp.ESITO;
        ritornoIntWrapper.Messaggio = resp.message;
        input.put('caseId', caseId);
        input.put('ritorno', ritornoIntWrapper.stato);
        input.put('messaggio', ritornoIntWrapper.Messaggio);
        Map<String, Object> ipOutputErr = new Map<String, Object>();
        System.debug('stampaPdRReturn - chiamaRiattivaMotore: ' + integrazioneRiattivaMotore);
        ipOutputErr = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(integrazioneRiattivaMotore, input, new Map<String, Object>());
    }



    //[END MOD FI 11/07/2022]  @Author:f.irrissuto@almaviva.it @Description: CompletamentoDati
    public static void ConfermaAppuntamento(String caseId) {
        ID jobID = System.enqueueJob(new QueueableConfermaAppuntamento(caseId, 'confermaAppuntamento'));
    }

    public static void AppuntamentoAutomatico(string caseId) {
        ID jobID = System.enqueueJob(new QueueableConfermaAppuntamento(caseId, 'AppuntamentoAutomatico'));
    }
    public static void getRegistrazionePdRReturn(String caseId) {
        ID jobID = System.enqueueJob(new QueueableConfermaAppuntamento(caseId, 'RegistrazionePdr'));
    }
    public static void getStampaPdRReturn(String caseId) {
        ID jobID = System.enqueueJob(new QueueableConfermaAppuntamento(caseId, 'StampaPDR'));
    }

    public static void ContrattoAttivo(String caseId) {
        ID jobID = System.enqueueJob(new QueueableConfermaAppuntamento(caseId, 'getContrattoAttivo'));
    }

    /* public static String returnAzioneEsitoGeoCall(String processo, String esito, String caseId, String nomeIntegrazione) {
        esitoWrpNuovoAllaccio esitoWrp = new esitoWrpNuovoAllaccio();
        //[START MOD CC 08/11/2023] @Author: Carmine Calvanese @Description:Innovazione
        if (processo.containsIgnoreCase('Innovazione')) {
            esitoWrp = (esitoWrpNuovoAllaccio) JSON.deserialize(esito, esitoWrpNuovoAllaccio.class);
            return [
                SELECT AQP_Esito__c
                FROM AQP_Config_Esito_GeoCall__c
                WHERE AQP_Processo__c = :processo AND (AQP_DocVincolante__c = :esitoWrp.docVinc OR AQP_DocVincolante__c = NULL) AND AQP_Causale__c = :esitoWrp.esito AND (AQP_FirmaContratto__c = :esitoWrp.firmaContratto OR AQP_FirmaContratto__c = NULL) AND (AQP_FirmaPreventivo__c = :esitoWrp.firmaPreventivo OR AQP_FirmaPreventivo__c = NULL) AND AQP_TipoLavoro__c = :esitoWrp.TipoLavoro AND (AQP_ModificaTipoImpianto__c = :esitoWrp.modificaImpianto OR AQP_ModificaTipoImpianto__c = NULL)
                LIMIT 1
            ]
            ?.AQP_Esito__c;
        } /* else if (processo.equalsIgnoreCase(AQP_Constants.NOME_PROCESSO_NUOVO_ALLACCIO)) {
            esitoWrp = (esitoWrpNuovoAllaccio) JSON.deserialize(esito, esitoWrpNuovoAllaccio.class);
            System.debug('esitoAQPPP: ' + esitoWrp);
            */ /**
 * [START MOD FI 12/02/2024-17:16]  @Author:f.irrissuto@almaviva.it @Description:AQP_NewCustomerPlatform_BBP12_Nuovo Allaccio - Evolutive_v1
 *
 * @param processo
 * @param esito
 * @param caseId
 * @param nomeIntegrazione
 *
 * @return
 **/ /*
            List<AQP_Config_Esito_GeoCall__c> configList = new List<AQP_Config_Esito_GeoCall__c>();
            String esitoRet;
            */ /**
 * [END MOD FI]  @Author:f.irrissuto@almaviva.it @Description: AQP_NewCustomerPlatform_BBP12_Nuovo Allaccio - Evolutive_v1
 *
 * @param processo
 * @param esito
 * @param caseId
 * @param nomeIntegrazione
 *
 * @return
 **/ /*
            //[START MOD CC 24/10/2023] @Author: Carmine Calvanese @Description:Query per la config con l'esito del check esistenza
            if (esitoWrp.azione.containsIgnoreCase('CHECK ESISTENTE')) {
                */ /**
 * [START MOD FI 12/02/2024-17:16]  @Author:f.irrissuto@almaviva.it @Description:AQP_NewCustomerPlatform_BBP12_Nuovo Allaccio - Evolutive_v1
 *
 * @param processo
 * @param esito
 * @param caseId
 * @param nomeIntegrazione
 *
 * @return
 **/ /*
                configList = [
                    SELECT AQP_Esito__c, AQP_Esito_Changes__c
                    FROM AQP_Config_Esito_GeoCall__c
                    WHERE AQP_Processo__c = :processo AND (AQP_DocVincolante__c = :esitoWrp.docVinc OR AQP_DocVincolante__c = NULL) AND AQP_Causale__c = :esitoWrp.esito AND AQP_Esito_Esistenza__c = :esitoWrp.esitoEsistenza AND (AQP_FirmaContratto__c = :esitoWrp.firmaContratto OR AQP_FirmaContratto__c = NULL) AND (AQP_FirmaPreventivo__c = :esitoWrp.firmaPreventivo OR AQP_FirmaPreventivo__c = NULL)
                    LIMIT 1
                ];
                if (!configList.isEmpty()) {
                    esitoRet = esitoWrp.controlloChanges ? configList[0].AQP_Esito_Changes__c : configList[0].AQP_Esito__c;
                }
                return esitoRet;
                */ /**
 * [END MOD FI]  @Author:f.irrissuto@almaviva.it @Description: AQP_NewCustomerPlatform_BBP12_Nuovo Allaccio - Evolutive_v1
 *
 * @param processo
 * @param esito
 * @param caseId
 * @param nomeIntegrazione
 *
 * @return
 **/ /*
     */ /*return [
                    SELECT AQP_Esito__c
                    FROM AQP_Config_Esito_GeoCall__c
                    WHERE AQP_Processo__c = :processo AND (AQP_DocVincolante__c = :esitoWrp.docVinc OR AQP_DocVincolante__c = NULL) AND AQP_Causale__c = :esitoWrp.esito AND AQP_Esito_Esistenza__c = :esitoWrp.esitoEsistenza AND (AQP_FirmaContratto__c = :esitoWrp.firmaContratto OR AQP_FirmaContratto__c = NULL) AND (AQP_FirmaPreventivo__c = :esitoWrp.firmaPreventivo OR AQP_FirmaPreventivo__c = NULL)
                    LIMIT 1
                ]
                ?.AQP_Esito__c;*/ /*
            }
            //[END MOD CC 24/10/2023] @Author: Carmine Calvanese @Description:Query per la config con l'esito del check esistenza
            else if (esitoWrp.ImpiantoFiglio) {
                return [
                    SELECT AQP_Esito__c
                    FROM AQP_Config_Esito_GeoCall__c
                    WHERE AQP_Processo__c = :processo AND (AQP_DocVincolante__c = :esitoWrp.docVinc OR AQP_DocVincolante__c = NULL) AND AQP_Causale__c = :esitoWrp.esito AND (AQP_FirmaContratto__c = :esitoWrp.firmaContratto OR AQP_FirmaContratto__c = NULL) AND (AQP_FirmaPreventivo__c = :esitoWrp.firmaPreventivo OR AQP_FirmaPreventivo__c = NULL) AND AQP_TipoLavoro__c = :esitoWrp.TipoLavoro AND (AQP_ModificaTipoImpianto__c = 'SI' OR AQP_ModificaTipoImpianto__c = NULL)
                    LIMIT 1
                ]
                ?.AQP_Esito__c;
            } else {
                */ /**
     * [START MOD FI 12/02/2024-17:16]  @Author:f.irrissuto@almaviva.it @Description:AQP_NewCustomerPlatform_BBP12_Nuovo Allaccio - Evolutive_v1
     *
     * @param processo
     * @param esito
     * @param caseId
     * @param nomeIntegrazione
     *
     * @return
     **/ /*
                configList = [
                    SELECT AQP_Esito__c, AQP_Esito_Changes__c
                    FROM AQP_Config_Esito_GeoCall__c
                    WHERE AQP_Processo__c = :processo AND (AQP_DocVincolante__c = :esitoWrp.docVinc OR AQP_DocVincolante__c = NULL) AND AQP_Causale__c = :esitoWrp.esito AND AQP_TipoLavoro__c = NULL AND (AQP_FirmaContratto__c = :esitoWrp.firmaContratto OR AQP_FirmaContratto__c = NULL) AND (AQP_FirmaPreventivo__c = :esitoWrp.firmaPreventivo OR AQP_FirmaPreventivo__c = NULL) AND AQP_ModificaTipoImpianto__c = NULL
                    LIMIT 1
                ];
                if (!configList.isEmpty()) {
                    esitoRet = esitoWrp.controlloChanges ? configList[0].AQP_Esito_Changes__c : configList[0].AQP_Esito__c;
                }
                return esitoRet;
                */ /**
     * [END MOD FI]  @Author:f.irrissuto@almaviva.it @Description: AQP_NewCustomerPlatform_BBP12_Nuovo Allaccio - Evolutive_v1
     *
     * @param processo
     * @param esito
     * @param caseId
     * @param nomeIntegrazione
     *
     * @return
     **/ /*
     */ /*return [
                    SELECT AQP_Esito__c
                    FROM AQP_Config_Esito_GeoCall__c
                    WHERE AQP_Processo__c = :processo AND (AQP_DocVincolante__c = :esitoWrp.docVinc OR AQP_DocVincolante__c = NULL) AND AQP_Causale__c = :esitoWrp.esito AND AQP_TipoLavoro__c = NULL AND (AQP_FirmaContratto__c = :esitoWrp.firmaContratto OR AQP_FirmaContratto__c = NULL) AND (AQP_FirmaPreventivo__c = :esitoWrp.firmaPreventivo OR AQP_FirmaPreventivo__c = NULL) AND AQP_ModificaTipoImpianto__c = NULL
                    LIMIT 1
                ]
                ?.AQP_Esito__c;*/ /*
            }
        }*/
    // return [SELECT AQP_Esito__c FROM AQP_Config_Esito_GeoCall__c WHERE AQP_Processo__c = :processo AND AQP_Causale__c = :esito LIMIT 1]?.AQP_Esito__c;
    //}

    /* public static String returnNuovoContrattoAttesaEsitoOdl(String processo, String esito, String caseId, String nomeIntegrazione) {
        esitoWrpNuovoAllaccio esitoWrp = new esitoWrpNuovoAllaccio();
        esitoWrp = (esitoWrpNuovoAllaccio) JSON.deserialize(esito, esitoWrpNuovoAllaccio.class);
        System.debug('returnNuovoContrattoAttesaEsitoOdl: ' + esitoWrp);
        return [
            SELECT AQP_Esito__c
            FROM AQP_Config_Esito_GeoCall__c
            WHERE AQP_Processo__c = :processo AND AQP_Causale__c = :esitoWrp.esito
            LIMIT 1
        ]
        ?.AQP_Esito__c;
    } */

    private static String VerificaLivelloPressione(String processo, String esito, String caseId, String nomeIntegrazione) {
        return esito;
    }

    public class QueueableConfermaAppuntamento implements Queueable, Database.AllowsCallouts {
        public string caseId { get; set; }
        public string method { get; set; }
        public string nomeIntegrazione { get; set; }
        public QueueableConfermaAppuntamento(string casoId, string method, string nomeIntegrazione) {
            this.caseId = casoId;
            this.method = method;
            this.nomeIntegrazione = nomeIntegrazione;
        }

        public QueueableConfermaAppuntamento(string casoId, string method) {
            this.caseId = casoId;
            this.method = method;
        }

        public void execute(QueueableContext context) {
            if (method == 'confermaAppuntamento') {
                confermaAppuntamento(caseId);
            } else if (method == 'getCreazioneLavoroReturn') {
                getCreazioneLavoroReturn(caseId);
            } else if (method == 'AppuntamentoAutomatico') {
                AppuntamentoAutomatico(caseId);
            } else if (method == 'chiusuraCaseDomiciliazioneInvoke') {
                chiusuraCaseDomiciliazioneInvoke(caseId);
            } else if (method == 'invokeWfSAPCallout') {
                invokeWfSAPCallout(caseId, nomeIntegrazione);
            } else if (method == 'creaCaseNuovoAllaccioFiglio') {
                creaCaseNuovoAllaccioFiglioQueueable(caseId);
            } else if (method == 'getContrattoAttivo') {
                getContrattoAttivo(caseId);
            } else if (method == 'annullamentoLavoriAQPTechReturn') {
                annullamentoLavoriAQPTech(caseId);
            }else if (method == 'RegistrazionePdr') {
                registrazionePdRReturn(caseId);
            }else if (method == 'StampaPDR') {
                stampaPdRReturn(caseId);
            } else if (method == 'checkLettura') {
                checkLetturareturn(caseId);
            } else if (method == 'WfSapVoltura') {
                eseguiVolturareturn(caseId);
            }
        }

        public void annullamentoLavoriAQPTech(string caseId) {
            System.debug('annullamentoLavoriAQPTechReturn + caseId: ' + caseId);
            Map<String, Object> input = new Map<String, Object>();
            wrpRitornoIntegrazioni ritornoIntWrapper = new wrpRitornoIntegrazioni();
            List<Case> caseList = [SELECT id, AQP_TICKET_ID__c FROM Case WHERE Id = :caseId];
            if (!caseList.isEmpty()) {
                AQP_AnnullamentoLavoriAqpTech.Response respFromAQPTech = AQP_AnnullamentoLavoriAqpTech.setAnnullamentoLavori(caseList[0].AQP_TICKET_ID__c, 'MAV/fattura scaduto');
                System.debug('annullamentoLavoriAQPTechReturn - response: ' + respFromAQPTech);
                ritornoIntWrapper.Stato = respFromAQPTech.IntegrationStatus;
                ritornoIntWrapper.Messaggio = respFromAQPTech.IntegrationMessage;
                input.put('caseId', caseId);
                input.put('ritorno', ritornoIntWrapper.stato);
                input.put('messaggio', ritornoIntWrapper.Messaggio);
                AQP_ErrorLogUtility.createErrorLog('AQP_ApexIntegrazioni - set annullamento lavori', 'setAnnullamentoLavori', JSON.serialize(caseList[0].AQP_TICKET_ID__c + ' - MAV/fattura scaduto'), JSON.serialize(respFromAQPTech), '0', 'AQP_Log_RT');
                Map<String, Object> ipOutputErr = new Map<String, Object>();
                System.debug('annullamentoLavoriAQPTechReturn - chiamaRiattivaMotore: ' + integrazioneRiattivaMotore);
                ipOutputErr = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(integrazioneRiattivaMotore, input, new Map<String, Object>());
                return;
            }
        }

        public void chiusuraCaseDomiciliazioneInvoke(String caseId) {
            Map<String, Object> ipOutputErr = new Map<String, Object>();
            Map<String, Object> input = new Map<String, Object>();
            String esitoChiusura = [SELECT Esito__c FROM Case WHERE Id = :caseId]?.Esito__c;
            if ('Negativo'.equalsIgnoreCase(esitoChiusura)) {
                input.put('caseId', caseId);
                input.put('ritorno', 'OK');
                ipOutputErr = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(integrazioneRiattivaMotore, input, new Map<String, Object>());
                return;
            }
            AQP_sendCaseToAQPTech.responseDomiciliazioneWrapper response = AQP_sendCaseToAQPTech.createRequestChiusuraDomiciliazione(caseId);
            input.put('caseId', caseId);
            input.put('ritorno', response.Esito);
            input.put('messaggio', String.isEmpty(response.DescrizioneEsito) ? response.InfoMessage?.errorDescription : response.DescrizioneEsito);
            // operazione AQP_Riattiva_Motore
            System.debug('getCreazioneLavoroReturn - chiamaRiattivaMotore: ' + integrazioneRiattivaMotore);
            ipOutputErr = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(integrazioneRiattivaMotore, input, new Map<String, Object>());
        }

        public void confermaAppuntamento(string caseId) {
            Map<String, Object> ipOutputErr = new Map<String, Object>();
            Map<String, Object> input = new Map<String, Object>();
            //Case caso, aQP_GeoCallSchemaController.FasciaOraria fascia, Boolean isModifica, Boolean isPrimaData
            List<Case> cases = [
                    SELECT id, RecordTypeId, AQP_Macrocategoria__c, AQP_Service_Point__c, AQP_Service_Point__r.AQP_Posizione_Contatore__c, AQP_Processo__c, CaseNumber, AQP_TICKET_ID__c, Account.AQP_Business_Partner__c, AQP_Contract__c, AQP_Contract__r.AQP_CA__c, ParentId, Parent.AQP_TICKET_ID__c, AQP_Data_richiesta__c, AQP_Tassonomia__c, AQP_Tassonomia__r.AQP_Tipo_Allaccio__c, AQP_Tassonomia__r.AQP_Tipo_Lavoro__c, AQP_Tassonomia__r.AQP_Tipo_Servizio__c, Account.AQP_Ragione_Sociale__c, Account.AQP_Indirizzo_Residenza__c, Contact.FirstName, Contact.LastName, Account.RecordType.DeveloperName, Account.Name, Account.AQP_Sesso__c, Account.AQP_Luogo_di_nascita__c, Account.AQP_Data_di_nascita__c, Account.AQP_Numero_Identificativo_Iscrizione__c, Account.AQP_Codice_Fiscale__c, Account.AQP_Codice_Fiscale_Numerico__c, Contact.Phone, Contact.AQP_Codice_Fiscale__c, AQP_Service_Point__r.AQP_Codice_Impianto__c, Account.AQP_Indirizzo_Residenza__StateCode__s, Account.AQP_Email__c, Account.Fax, Account.AQP_Indirizzo_Residenza__PostalCode__s, Account.AQP_Cellulare__c, Account.AQP_Telefono__c, Account.AQP_Indirizzo_Residenza__CountryCode__s, Account.AQP_Indirizzo_Residenza__Street__s, Account.AQP_Indirizzo_Residenza__City__s, AQP_Data_Appuntamento_Riservato__c,AQP_BillingAccount__r.AQP_Conto_Contrattuale__c
                    FROM Case
                    WHERE Id = :caseId
            ];
            Case caso = new Case();
            if (cases.size() == 0) {
                input.put('caseId', caseId);
                input.put('ritorno', 'KO');
                input.put('messaggio', 'Il case non esiste');
                ipOutputErr = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(integrazioneRiattivaMotore, input, new Map<String, Object>());
            } else {
                caso = cases[0];
            }
            List<AQP_Appuntamento__c> appsAperti = [SELECT id, AQP_Concordato__c, AQP_Riservato__c, AQP_Id_Appuntamento__c, AQP_Data_A__c, AQP_Data_Da__c, AQP_Stato__c, AQP_Id_Fascia__c, AQP_Fascia_da_App_Riservato__c, AQP_Fascia_A_App_Riservato__c, AQP_Data_Appuntamento_Riservato__c, AQP_Id_App_Prima_Data__c FROM AQP_Appuntamento__c WHERE AQP_Case__c = :caso.Id AND (AQP_Stato__c = 'APERTO' OR AQP_Stato__c = 'DA CONFERMARE' OR AQP_Stato__c = 'RISERVATO')];
            AQP_Appuntamento__c appAperto = new AQP_Appuntamento__c();
            AQP_Appuntamento__c appdaConfermare = new AQP_Appuntamento__c();
            aQP_GeoCallSchemaController.FasciaOraria fascia = new aQP_GeoCallSchemaController.FasciaOraria();
            if (appsAperti.size() > 0) {
                for (AQP_Appuntamento__c app : appsAperti) {
                    if (app.AQP_Stato__c == 'APERTO' || app.AQP_Stato__c == 'RISERVATO') {
                        appAperto = app;
                    } else if (app.AQP_Stato__c == 'DA CONFERMARE') {
                        fascia.idFascia = app.AQP_Id_Fascia__c;
                        /*fascia.dataAppuntamento = '' + app.AQP_Data_Da__c.year() + addZeroDate(app.AQP_Data_Da__c.month()) + addZeroDate(app.AQP_Data_Da__c.day());
                        fascia.fasciaAApp = '' + addZeroDate(app.AQP_Data_A__c.hour()) + addZeroDate(app.AQP_Data_A__c.minute());
                        fascia.fasciaDaApp = '' + addZeroDate(app.AQP_Data_Da__c.hour()) + addZeroDate(app.AQP_Data_Da__c.minute());*/
                        fascia.dataAppuntamento = '' + app.AQP_Data_Appuntamento_Riservato__c;
                        fascia.fasciaAApp = '' + app.AQP_Fascia_A_App_Riservato__c;
                        fascia.fasciaDaApp = '' + app.AQP_Fascia_da_App_Riservato__c;
                        fascia.idApp = app.AQP_Id_App_Prima_Data__c;
                        appDaConfermare = app;
                    }
                }
            }
            aQP_GestioneAppUtilityController.appDaConf = appDaConfermare;
            aQP_GeoCallSchemaController.responseConfermaAppuntamento resp = aQP_GestioneAppUtilityController.ConfermaAppuntamentoSync(caso, fascia, appAperto, appDaConfermare);
            input.put('caseId', caseId);
            if (resp.CodiceErrore == '000000') {
                input.put('ritorno', 'OK');
            } else {
                input.put('ritorno', 'KO');
            }
            ipOutputErr = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(integrazioneRiattivaMotore, input, new Map<String, Object>());
        }

        public void getCreazioneLavoroReturn(String caseId) {
            System.debug('getCreazioneLavoroReturn: ' + caseId);

            Map<String, Object> input = new Map<String, Object>();
            Datetime start = System.now();

            //commentato per testare
            //        String response = AQP_sendCaseToAQPTech.makePostRequest(caseId);
            wrpRitornoIntegrazioni response = AQP_sendCaseToAQPTech.makePostRequest(caseId);
            //String response = 'OK';
            //        System.debug('getCreazioneLavoroReturn - response: ' + response);
            //        if (response.equalsIgnoreCase('OK')) {
            input.put('caseId', caseId);
            input.put('ritorno', response.Stato);
            input.put('messaggio', response.Messaggio);

            // operazione AQP_Riattiva_Motore
            Map<String, Object> ipOutputErr = new Map<String, Object>();
            System.debug('getCreazioneLavoroReturn - chiamaRiattivaMotore: ' + integrazioneRiattivaMotore);
            ipOutputErr = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(integrazioneRiattivaMotore, input, new Map<String, Object>());
            //        }
        }

        public void invokeWfSAPCallout(String caseId, String nomeIntegrazione) {
            Map<String, Object> input = new Map<String, Object>();
            wrpRitornoIntegrazioni ritornoIntWrapper = new wrpRitornoIntegrazioni();
            Map<String, Object> ipOutputErr = new Map<String, Object>();
            AQP_WFSap_AttivitaPreventivazione.ResponseSAP returnOfwfSap = AQP_WFSap_AttivitaPreventivazione.createAllRequest(caseId, nomeIntegrazione);
            if (nomeIntegrazione.equalsIgnoreCase('wfSapContratto') && returnOfwfSap.ESITO.equalsIgnoreCase('KO')) {
                String esitoInstradamento = recuperaTipologiaErrore(returnOfwfSap, caseId);
                if (String.isNotEmpty(esitoInstradamento)) {
                    ritornoIntWrapper.Stato = esitoInstradamento;
                } else {
                    ritornoIntWrapper.Stato = returnOfwfSap.ESITO;
                }
            } else {
                ritornoIntWrapper.Stato = returnOfwfSap.ESITO;
            }
            ritornoIntWrapper.Messaggio = returnOfwfSap.Messaggio;
            input.put('caseId', caseId);
            input.put('ritorno', ritornoIntWrapper.stato);
            input.put('messaggio', ritornoIntWrapper.Messaggio);
            ipOutputErr = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(integrazioneRiattivaMotore, input, new Map<String, Object>());
        }

        public void AppuntamentoAutomatico(string caseId) {
            try {
                List<Case> cases = [
                        SELECT id, RecordTypeId, ParentId, Parent.AQP_TICKET_ID__c, Contact.Phone, Contact.LastName, AQP_Service_Point__r.AQP_Posizione_Contatore__c, AQP_Service_Point__r.AQP_Longitudine__c, AQP_Service_Point__r.AQP_Latitiudine__c, Contact.FirstName, Contact.AQP_Codice_Fiscale__c, CaseNumber, AQP_TICKET_ID__c, AQP_Tassonomia__r.AQP_Tipo_Servizio__c, AQP_Tassonomia__r.AQP_Tipo_Lavoro__c, AQP_Tassonomia__r.AQP_Tipo_Allaccio__c, AQP_Tassonomia__c, AQP_Service_Point__r.vlocity_cmt__PremisesId__c, AQP_Service_Point__r.AQP_Codice_Impianto__c, AQP_Service_Point__c, AQP_Processo__c, AQP_Macrocategoria__c, AQP_Data_richiesta__c, AQP_Contract__r.AQP_CA__c, AQP_Contract__c, AQP_Categoria__c, AQP_BillingAccount__r.AQP_Conto_Contrattuale__c, Account.RecordType.DeveloperName, Account.Name, Account.Fax, Account.AQP_Telefono__c, Account.AQP_Sesso__c, Account.AQP_Ragione_Sociale__c, Account.AQP_Numero_Identificativo_Iscrizione__c, Account.AQP_Nome__c, Account.AQP_Luogo_di_nascita__c, Account.AQP_Indirizzo_Residenza__Street__s, Account.AQP_Indirizzo_Residenza__StateCode__s, Account.AQP_Indirizzo_Residenza__PostalCode__s, Account.AQP_Indirizzo_Residenza__CountryCode__s, Account.AQP_Indirizzo_Residenza__City__s, Account.AQP_Indirizzo_Residenza__c, Account.AQP_Email__c, Account.AQP_Data_di_nascita__c, Account.AQP_Cognome__c, Account.AQP_Codice_Fiscale_Numerico__c, Account.AQP_Codice_Fiscale__c, Account.AQP_Cellulare__c, Account.AQP_Business_Partner__c, Parent.ParentId, Parent.Parent.AQP_TICKET_ID__c
                        FROM Case
                        WHERE Id = :caseId
                ];
                Case caso = new Case();
                if (cases.size() != 0) {
                    caso = cases[0];
                }
                // GESTIONE REQUEST CONFERMA-APPUNTAMENTO
                aQP_GestioneAppUtilityController.isAuto = true;

                aQP_GeoCallSchemaController.respMotoreAppAutomatico respAppuntamento = aQP_GestioneAppUtilityController.getAppuntamentoAutomatico(caso);

                Map<String, Object> ipOutputErr = new Map<String, Object>();
                Map<String, Object> input = new Map<String, Object>();
                input.put('caseId', caseId);
                input.put('ritorno', respAppuntamento.ESITO);
                input.put('messaggio', respAppuntamento.MSG);

                ipOutputErr = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(integrazioneRiattivaMotore, input, new Map<String, Object>());
            } catch (Exception ex) {
                AQP_ErrorLogUtility.createErrorLog('AQP_ApexIntegrazioni', 'AppuntamentoAutomatico', caseId, ex.getMessage(), String.valueOf(ex.getLineNumber()), 'AQP_Log_RT');
            }
        }

        public void creaCaseNuovoAllaccioFiglioQueueable(String caseId) {
            try {
                List<Case> caseNA = [
                        SELECT Id, Origin, AccountId, AQP_BillingAccount__c, ContactId, ParentId, AQP_Numero_Ricontatto__c, AQP_Email_Ricontatto__c, AQP_Email_di_ricontatto_non_disponibile__c, AQP_Migrato__c, AQP_Data_Preventivo_Ulti__c
                        FROM Case
                        WHERE Id = :caseId
                ];
                if (!caseNA.isEmpty()) {
                    String macroCat = 'Contrattualistica';
                    String cat = 'Nuova Somministrazione';
                    String sottoCat = 'Nuovo Allaccio';
                    String casePadreFiglio = 'CasePadre';
                    Case c = new Case();
                    c.AQP_Macrocategoria__c = macroCat;
                    c.AQP_Categoria__c = cat;
                    c.AQP_Sottocategoria__c = sottoCat;
                    c.Origin = caseNA[0].Origin;
                    c.AccountId = caseNA[0].AccountId;
                    c.AQP_BillingAccount__c = caseNA[0].AQP_BillingAccount__c;
                    c.ContactId = caseNA[0].ContactId;
                    c.AQP_Numero_Ricontatto__c = caseNA[0].AQP_Numero_Ricontatto__c;
                    c.AQP_Email_Ricontatto__c = caseNA[0].AQP_Email_Ricontatto__c;
                    c.AQP_Email_di_ricontatto_non_disponibile__c = caseNA[0].AQP_Email_di_ricontatto_non_disponibile__c;

                    System.debug('creaCase - contact id:' + c.ContactId);
                    c.ParentId = caseNA[0].ParentId;
                    c.AQP_SkipCreaUltDett__c = true;

                    System.debug('creaCase - parentid:' + c.ParentId);
                    c.AQP_Fase__c = '1';
                    c.AQP_OrdineOperazione__c = '1';

                    if (caseNA[0].AQP_Migrato__c == true) {
                        c.AQP_Data_richiesta__c = caseNa[0].AQP_Data_Preventivo_Ulti__c != null ? caseNa[0].AQP_Data_Preventivo_Ulti__c : System.now();
                        c.Description = 'Generato dalla migrazione';
                    }

                    List<Case> caseList = new List<Case>();
                    caseList.add(c);
                    insert caseList;

                    System.debug('c.AQP_SkipCreaUltDett__c: ' + c.AQP_SkipCreaUltDett__c + ' - ' + caseId + ' - ' + c.ParentId);
                    List<AQP_Ulteriori_Dettagli__c> lstUltDettAllaccio = [
                            SELECT id, AQP_Di_essere__c, AQP_Titolare__c, AQP_Essere_dal__c, AQP_Immobile__c, AQP_Nr_Concessione_edilizia__c, AQP_Data_rilascio_concessione__c, AQP_ComuneConcessione__c, AQP_Disponibilita_Fonti_Idriche__c, AQP_Nr_Componenti_familiari__c, AQP_Dichiarazione_muro_del_contatore__c, AQP_Nr_Autorizzazione_AUA__c, AQP_Data_rilascio_AUA__c, AQP_Dal_Comune__c, AQP_Sezione_urbana__c, AQP_Foglio_di_mappa__c, AQP_Particella__c, AQP_Subalterno_particella__c, AQP_Non_Accatastato__c, AQP_Non_Accatastabile__c, AQP_Tipo_Allaccio_fogna__c, AQP_Tipo_Somministrazione__c, AQP_Tipo_Richiesta__c, AQP_Tipo_allaccio_da_realizzare__c, AQP_Desc_Tipo_Impianto__c, AQP_Impianto__c, AQP_Tipo_di_scarico__c, AQP_Uso_Servizio__c, AQP_Numero_Moduli_Contrattuali__c, AQP_Codice_Ateco__c, AQP_Descrizione__c, AQP_Non_Disalimentabile__c, AQP_Causale_Non_disalimentabilita__c, AQP_Categoria_Attivita__c, AQP_Descrizione_Categoria_Attivita__c, AQP_Documenti_Aggiuntivi__c, AQP_Domanda_in_Sanatoria_presentata_a__c, AQP_Nr_Domanda_Sanatoria__c, AQP_In_Data__c, AQP_Commerciale_Nr__c, AQP_Pubblico_Nr__c, AQP_Abitativo_Nr__c, AQP_Artig_Agric_Ind_Nr__c, AQP_Presenze_stabili__c, AQP_Fontanine_Idranti_Nr__c, AQP_Nr_Contratto_Affitto__c, AQP_Registrato_il__c, AQP_Tipo_fonte_idrica__c, AQP_Gestore__c, AQP_Altro__c, AQP_Disponibilita_servizi_AQP__c, AQP_Comune__c, AQP_Codice__c, AQP_Tipo_Edificio__c, AQP_Nr_Iscrizione__c, AQP_Data_Iscrizione__c, AQP_Regime_IVA__c, AQP_Nr_Autorizzazione__c, AQP_Il__c, AQP_CUP__c, AQP_CUU__c, AQP_CIG__c, AQP_Data_Determina__c, AQP_Determina_Dirigenziale__c, AQP_Codice_Destinatario__c, AQP_Domiciliazione_bancaria__c, AQP_BIC_SWIFT__c, AQP_Dati_Sensibili__c, AQP_Promo__c, RecordTypeId
                            FROM AQP_Ulteriori_Dettagli__c
                            WHERE AQP_Case__c = :caseId
                            ORDER BY CreatedDate DESC
                            LIMIT 1
                    ];
                    AQP_Ulteriori_Dettagli__c udRecord = new AQP_Ulteriori_Dettagli__c();
                    if (!lstUltDettAllaccio.isEmpty()) {
                        udRecord = lstUltDettAllaccio[0].clone(false, true, false, false);
                        udRecord.AQP_Case__c = caseList[0].Id;
                        System.debug('creo ulteriori dettagli clonandolo dal nuovo allaccio');
                        insert udRecord;
                        System.debug('dopo aver clonato');

                        List<AQP_Ubicazione_Impianto__c> lstUbiImp = [
                                SELECT id, Name, AQP_Ulteriori_Dettagli__c, AQP_Tipo_Impianto__c, Impianto__c, AQP_Latitudine__c, AQP_Longitutine__c, AQP_Impianto_multiplo__c, AQP_Provincia__c, AQP_Localita__c, AQP_CAP__c, AQP_Via__c, Civico__c, Sotto_Civico__c, AQP_Via4__c, AQP_Premise__c, AQP_Info_Manto_Stradale__c, AQP_Quantita_Canne__c, AQP_Rastrelliera__c, AQP_Numero_Canne_Disponibili__c, AQP_Stradario__c, AQP_Indirizzo_Stradario_Ricercato__c, AQP_Indirizzo_Sit_Ricercato__c, AQP_Reparto__c, AQP_Localita_Abitato__c, AQP_Provincia_Reparto__c, AQP_Cap_Reparto__c, AQP_Appuntamento__c
                                FROM AQP_Ubicazione_Impianto__c
                                WHERE AQP_Ulteriori_Dettagli__c = :lstUltDettAllaccio[0].Id
                                LIMIT 1
                        ];

                        System.debug('creazione ubicazione impianto: ' + lstUbiImp);
                        if (!lstUbiImp.isEmpty()) {
                            AQP_Ubicazione_Impianto__c ubiImp = lstUbiImp[0];
                            AQP_Ubicazione_Impianto__c ubiImpClone = ubiImp.clone(false, true, false, false);
                            ubiImpClone.AQP_Ulteriori_Dettagli__c = udRecord.Id;
                            insert ubiImpClone;
                        }
                    }

                    List<Case> lstCaseUpdate = new List<Case>();
                    caseNA[0].ParentId = caseList[0].id;
                    lstCaseUpdate.add(caseNA[0]);
                    System.debug('creaCase - caseNA[0].ParentId:' + caseNA[0].ParentId);
                    update lstCaseUpdate;
                    System.debug('creaCase - dopo update');

                    Map<String, Object> ipOptions = new Map<String, Object>();
                    Map<String, Object> input = new Map<String, Object>();

                    input.put('caseId', caseId);
                    input.put('ritorno', 'OK');
                    Map<String, Object> ipOutputErr = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(integrazioneRiattivaMotore, input, new Map<String, Object>());
                }
            } catch (Exception ex) {
                AQP_ErrorLogUtility.createErrorLog('AQP_ApexIntegrazioni', 'creaCaseNuovoAllaccioFiglioQueueable', caseId, ex.getMessage(), String.valueOf(ex.getLineNumber()), 'AQP_Log_RT');
                Map<String, Object> ipOptions = new Map<String, Object>();
                Map<String, Object> input = new Map<String, Object>();

                input.put('caseId', caseId);
                input.put('ritorno', 'KO');
                input.put('messaggio', ex.getMessage());
                Map<String, Object> ipOutputErr = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(integrazioneRiattivaMotore, input, new Map<String, Object>());
            }
        }

        public void getContrattoAttivo(String caseId) {
            String stato = 'OK';
            String messaggio;
            Contract contrAttivo = new Contract();

            List<Case> caseList = [
                    SELECT Id, Esito__c, AQP_Iban__c, AQP_AccolloDebitoria__c, AQP_DataAccolloDebitoria__c, ParentId, Parent.RecordType.DeveloperName, AQP_BillingAccount__c, AQP_Service_Point__r.Name, AQP_Service_Point__c
                    FROM Case
                    WHERE Id = :caseId
                    LIMIT 1
            ];

            if (caseList.size() > 0) {
                Case caseAttuale = caseList[0];

                List<Task_WFSAP__c> taskInstallo = [
                        SELECT id, AQP_Case__c, AQP_Nome_WFSAP__c, AQP_idCallout__c
                        FROM Task_WFSAP__c
                        WHERE AQP_Case__c = :caseAttuale.Id AND AQP_Nome_WFSAP__c = 'AQP_InstalloEseguito'
                        LIMIT 1
                ];

                if (taskInstallo.size() > 0) {
                    List<Task_WFSAP__c> taskEsitoInstallo = [
                            SELECT id, AQP_Case__c, AQP_Nome_WFSAP__c, AQP_Request__c
                            FROM Task_WFSAP__c
                            WHERE AQP_Case__c = :caseAttuale.Id AND AQP_Nome_WFSAP__c = 'EsitoWfSap' AND AQP_idCallout__c = :taskInstallo[0].AQP_idCallout__c
                            LIMIT 1
                    ];
                    if (taskEsitoInstallo.size() > 0) {
                        AQP_EsitoWFSapRestWS.EsitoRequest esitoInstallo = (AQP_EsitoWFSapRestWS.EsitoRequest) JSON.deserialize(taskEsitoInstallo[0].AQP_Request__c, AQP_EsitoWFSapRestWS.EsitoRequest.class);

                        System.debug('***getContrattoAttivo 1');
                        contrAttivo.AQP_Numero_Contratto__c = esitoInstallo.ContrattoAttivato;
                        contrAttivo.AccountId = caseAttuale.AQP_BillingAccount__c;
                        contrAttivo.Status = 'Draft';
                        contrAttivo.StartDate = System.today();

                        if (!String.isEmpty(caseAttuale.AQP_Iban__c)) {
                            System.debug('***getContrattoAttivo 3');
                            string esitoDom = AQP_VolturaUtility.callDomiciliazione(caseAttuale);
                            if (esitoDom == 'KO') {
                                System.debug('***getContrattoAttivo 4');
                                stato = 'KO';
                                messaggio = 'Si è verificato un problema durante la Domiciliazione verso SAP. Riprovare';
                            }
                        }

                        try {
                            upsert contrAttivo;
                            caseAttuale.AQP_Contract__c = contrAttivo.Id;
                            update caseAttuale;
                        } catch (Exception e) {
                            stato = 'KO';
                            messaggio = 'Si è verificato un problema durante la creazione del nuovo contratto. Riprovare';
                            AQP_ErrorLogUtility.createErrorLog('AQP_ApexIntegrazioni', 'getContrattoAttivo', 'caseId: ' + caseId + ' - Contratto da inserire : ' + JSON.serialize(contrAttivo), e.getMessage(), 'creazione Contratto Voltura', 'AQP_Log_RT');
                        }
                    } else {
                        stato = 'KO';
                        messaggio = 'Tast WF SAP Esito Installo Eseguito non trovato';
                        AQP_ErrorLogUtility.createErrorLog('AQP_ApexIntegrazioni', 'getContrattoAttivo', 'caseId: ' + caseId + ' - Contratto da inserire : ' + JSON.serialize(contrAttivo), messaggio, 'creazione Contratto Voltura', 'AQP_Log_RT');
                    }
                } else {
                    stato = 'KO';
                    messaggio = 'Tast WF SAP AQP_InstalloEseguito non trovato';
                    AQP_ErrorLogUtility.createErrorLog('AQP_ApexIntegrazioni', 'getContrattoAttivo', 'caseId: ' + caseId + ' - Contratto da inserire : ' + JSON.serialize(contrAttivo), messaggio, 'creazione Contratto Voltura', 'AQP_Log_RT');
                }
            } else {
                stato = 'KO';
                messaggio = 'Case non trovato';
                AQP_ErrorLogUtility.createErrorLog('AQP_ApexIntegrazioni', 'getContrattoAttivo', 'caseId: ' + caseId + ' - Contratto da inserire : ' + JSON.serialize(contrAttivo), messaggio, 'creazione Contratto Voltura', 'AQP_Log_RT');
            }

            Map<String, Object> input = new Map<String, Object>();
            input.put('caseId', caseId);
            input.put('ritorno', stato);
            input.put('messaggio', messaggio);

            Map<String, Object> ipOutputErr = new Map<String, Object>();
            System.debug('AQP_ApexIntegrazioni - getContrattoAttivo: ' + integrazioneRiattivaMotore);
            ipOutputErr = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(integrazioneRiattivaMotore, input, new Map<String, Object>());
        }
    }

    public static void creaCaseNuovoAllaccioFiglio(String caseId) {
        ID jobID = System.enqueueJob(new QueueableConfermaAppuntamento(caseId, 'creaCaseNuovoAllaccioFiglio'));
    }

    public static string addZeroDate(Integer num) {
        num = Integer.valueOf(num);
        return num < 10 ? '0' + num : '' + num;
    }

    @testVisible
    private static String recuperaTipologiaErrore(AQP_WFSap_AttivitaPreventivazione.ResponseSAP rspSAP, String caseId) {
        String esitoReturn;
        List<AQP_WFSap_AttivitaPreventivazione.T_MSG> tmsgList = new List<AQP_WFSap_AttivitaPreventivazione.T_MSG>();
        tmsgList = rspSAP.T_MSG;
        if (!tmsgList.isEmpty()) {
            AQP_WFSap_AttivitaPreventivazione.T_MSG tmsg = new AQP_WFSap_AttivitaPreventivazione.T_MSG();
            tmsg = tmsgList[0];
            if (String.isNotEmpty(tmsg.CODESITO) && String.isNotEmpty((tmsg.MSGNR))) {
                List<Gestione_Errori_KO_SAP__mdt> gestioneErroriSAPList = [SELECT AQP_Tipologia_Errore__c, AQP_Codice_Errore_MSGNR__c, AQP_Codice_Esito__c FROM Gestione_Errori_KO_SAP__mdt WHERE AQP_Codice_Errore_MSGNR__c = :tmsg.MSGNR AND AQP_Codice_Esito__c = :tmsg.CODESITO LIMIT 1];
                if (!gestioneErroriSAPList.isEmpty()) {
                    esitoReturn = gestioneErroriSAPList[0].AQP_Tipologia_Errore__c;
                    if (gestioneErroriSAPList[0].AQP_Tipologia_Errore__c.equalsIgnoreCase('KOFunzionale')) {
                        List<AQP_Appuntamento__c> appList = [SELECT Id, AQP_visibilit_EditTech__c, AQP_Case__c, AQP_STATO_APPUNTAMENTO__c FROM AQP_Appuntamento__c WHERE AQP_Case__c = :caseId AND AQP_STATO_APPUNTAMENTO__c = :AQP_Constants.APPUNTAMENTO_STATO_ATTIVITA_CONCLUSA ORDER BY CreatedDate DESC LIMIT 1];
                        if (!appList.isEmpty()) {
                            appList[0].AQP_visibilit_EditTech__c = true;
                            update appList[0];
                        }
                    }
                }
            }
        }
        return esitoReturn;
    }

    @testVisible
    private static String recuperaTipoErrore(AQP_EseguiVolturaService.EseguiVolturaResponse rspSAP, String caseId) {
        String esitoReturn = rspSAP.ESITO;
        List<AQP_EseguiVolturaService.T_MSG> tmsgList = new List<AQP_EseguiVolturaService.T_MSG>();
        if (rspSAP.T_MSG != null) {
            tmsgList = rspSAP.T_MSG;
            if (!tmsgList.isEmpty()) {
                AQP_EseguiVolturaService.T_MSG tmsg = new AQP_EseguiVolturaService.T_MSG();
                tmsg = tmsgList[0];
                if (String.isNotEmpty(tmsg.CODESITO) && String.isNotEmpty((tmsg.MSGNR))) {
                    List<Gestione_Errori_KO_Voltura__mdt> gestioneErroriSAPList = [SELECT AQP_Tipologia_Errore__c, AQP_Descrizione__c, AQP_CodiceErrore__c, AQP_Codice_Esito__c FROM Gestione_Errori_KO_Voltura__mdt WHERE AQP_CodiceErrore__c = :tmsg.MSGNR AND AQP_Codice_Esito__c = :tmsg.CODESITO LIMIT 1];
                    if (!gestioneErroriSAPList.isEmpty()) {
                        esitoReturn = gestioneErroriSAPList[0].AQP_Tipologia_Errore__c;
                    }
                }
            }
        }
        return esitoReturn;
    }

    private static void sendCustomNotification(Id userId ,Case c){
        CustomNotificationType notificationType = [
                SELECT Id, DeveloperName
                FROM CustomNotificationType
                WHERE DeveloperName = 'AQP_CustomNotificationType'
        ];
        String title = 'Errore Funzionale Esegui Voltura';
        String messageBody = 'Attenzione: errore funzionale da gestire per il ticket ' + c.CaseNumber;
        Set<String> recipientsIds = new Set<String>();
        recipientsIds.add(userId);
        AQP_SendCustomNotificationUtility.notifyUsers(recipientsIds, c.Id, title, messageBody, notificationType.Id);
    }

    /*public static String recuperaTipoErroreNew(AQP_EseguiVolturaService.EseguiVolturaResponse rspSAP, String caseId) {
        String esitoReturn = rspSAP.ESITO;
        Boolean unfreezeBool = false;
        List<AQP_EseguiVolturaService.T_MSG> tmsgList = new List<AQP_EseguiVolturaService.T_MSG>();
        if (rspSAP.T_MSG != null) {
            tmsgList = rspSAP.T_MSG;
            if (!tmsgList.isEmpty()) {
                List<Gestione_Errori_KO_Voltura__mdt> gestioneErroriSAPList = [SELECT AQP_Tipologia_Errore__c, AQP_Descrizione__c, AQP_CodiceErrore__c, AQP_Codice_Esito__c FROM Gestione_Errori_KO_Voltura__mdt];
                if (!gestioneErroriSAPList.isEmpty()) {
                    Map<String, Gestione_Errori_KO_Voltura__mdt> mdtMap = new Map<String, Gestione_Errori_KO_Voltura__mdt>();
                    for (Gestione_Errori_KO_Voltura__mdt mdtItem : gestioneErroriSAPList) {
                        String key = mdtItem.AQP_CodiceErrore__c + mdtItem.AQP_Codice_Esito__c;
                        mdtMap.put(key, mdtItem);
                    }
                    if (!mdtMap.isEmpty()) {
                        for (integer i = 0; i < tmsgList.size(); i++) {
                            if (i == 0) {
                                if (String.isNotEmpty(tmsgList[i].CODESITO) && String.isNotEmpty(tmsgList[i].MSGNR) && mdtMap.containsKey(tmsgList[i].CODESITO + tmsgList[i].MSGNR) ) {
                                    esitoReturn = mdtMap.get(tmsgList[i].CODESITO + tmsgList[i].MSGNR).AQP_Tipologia_Errore__c;
                                }
                            }
                            if (String.isNotEmpty(tmsgList[i].CODESITO) && String.isNotEmpty((tmsgList[i].MSGNR))) {
                                if (tmsgList[i].CODESITO.equalsIgnoreCase('144') && tmsgList[i].MSGNR.equalsIgnoreCase('ZNPA_MSG')) {
                                    unfreezeBool = true;
                                }
                            }
                        }
                        if (unfreezeBool) {
                            esitoReturn = esitoReturn + '_UNFREEZE';
                        }
                    }
                }
            }
        }
        return esitoReturn;
    }*/
}