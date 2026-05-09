@RestResource(urlMapping='/esitoAnalisiPdr')
global with sharing class AQP_WS_EsitoAnalisiPdr {
    @HttpPost
    global static EsitoPdrResponse receiveEsito() {
        RestRequest req = RestContext.request;
        String requestBody = req.requestBody.toString();
        System.debug('Req in AQP_WS_EsitoAnalisiPdr: ' + requestBody);
        EsitoAnalisiPdrRequest reqWrapper;
        EsitoPdrResponse resp = new EsitoPdrResponse();
        try {
            reqWrapper = (EsitoAnalisiPdrRequest) JSON.deserialize(requestBody, EsitoAnalisiPdrRequest.class);
        } catch (Exception ex) {
            // Log errore di deserializzazione
            AQP_ErrorLogUtility.createErrorLog('AQP_WS_EsitoAnalisiPdr', 'receiveEsito', requestBody, 'Errore deserializzazione: ' + ex.getMessage(), String.valueOf(ex.getLineNumber()), 'AQP_Log_RT');
            resp.ESITO = 'KO';
            resp.CODESITO = '500';
            resp.MESSAGGIO = 'Errore durante l\'elaborazione: ' + ex.getMessage();
            return resp;
        }


        List<FatturaWrapper> fattureList = reqWrapper.FATTURE != null ? reqWrapper.FATTURE : new List<FatturaWrapper>();
        List<SchedaWrapper> schedaList = reqWrapper.SCHEDA_SINTESI != null ? reqWrapper.SCHEDA_SINTESI : new List<SchedaWrapper>();
        List<MessaggiWrapper> messaggiList = reqWrapper.MessaggiControlli != null ? reqWrapper.MessaggiControlli : new List<MessaggiWrapper>();
        String idCallout = reqWrapper.IdCallout;
        String koMsg = reqWrapper.E_MSG;
        //String codErrore = reqWrapper.COD_ERR;
        String esito = reqWrapper.E_ESITO;

        List<Case> linkedcase = [SELECT Id, AQP_EsitoPDR__c, AQP_AnalisiPDR_IdCallout__c, AQP_EsitoAnalisiPDR_CodErr__c, AQP_PDR_E_MSG__c, AQP_SchedaSintesiPDR__c FROM Case WHERE AQP_AnalisiPDR_IdCallout__c = :idCallout LIMIT 1];

        try {
            if (linkedcase.size() > 0) {
                List<Fattura__c> fattureToInsert = new List<Fattura__c>();
                Set<String> contoContrattualeSet = new Set<String>();

                Id pdrFattureRecordTypeId = Schema.SObjectType.Fattura__c.getRecordTypeInfosByDeveloperName().get('AQP_Fatture_Rateizzazione').getRecordTypeId();
                List<Fattura__c> fattureToDelete = [Select Id FROM Fattura__c WHERE Case__c = :linkedcase[0].Id AND RecordTypeId = :pdrFattureRecordTypeId];

                if ('OK'.equalsIgnoreCase(esito)) {
                    for (FatturaWrapper fattura : fattureList) {
                        contoContrattualeSet.add(fattura.ContoContrattuale);
                    }

                    linkedcase[0].AQP_SchedaSintesiPDR__c = '';
                    for (SchedaWrapper scheda : schedaList) {
                        if (String.isNotBlank(scheda.TestoSintesi)) linkedcase[0].AQP_SchedaSintesiPDR__c += scheda.TestoSintesi + '\r\n';
                    }

                    linkedcase[0].AQP_EsitoAnalisiPDR_CodErr__c = '';
                    for (MessaggiWrapper messaggio : messaggiList) {
                        if (String.isNotBlank(messaggio.CodMsg)) linkedcase[0].AQP_EsitoAnalisiPDR_CodErr__c += messaggio.CodMsg + ';';
                    }

                    Map<String, Account> ccAccountMap = new Map<String, Account>();
                    for (Account a : [Select Id, AQP_Conto_Contrattuale__c FROM Account WHERE AQP_Conto_Contrattuale__c IN :contoContrattualeSet]) {
                        ccAccountMap.put(a.AQP_Conto_Contrattuale__c, a);
                    }

                    
                    
                    for (FatturaWrapper fattura : fattureList) {
                        Fattura__c f = new Fattura__c();
                        //campi da popolare START
                        f.AQP_Numero_Contratto_Sap__c = fattura.Contratto;
                        f.AQP_RaccCost__c = fattura.RaccCost;
                        f.AQP_Tipo_PDR__c = fattura.TipoPdR;
                        f.AQP_Modello_PDR__c = fattura.ModelloPdR;
                        f.AQP_Modello_PDR_Unico__c = fattura.ModelloPdRUnico;

                        f.AQP_ContoContrattuale__c = fattura.ContoContrattuale;
                        f.AQP_Condizione__c = fattura.Condizione;
                        f.AQP_FtPdr__c = fattura.FtPdR;
                        f.AQP_BlocSoll__c = fattura.BlocSoll;
                        f.AQP_BPAffidamentoPagAltern__c = fattura.BPAffidamentoPagAltern;
                        f.AQP_RagioneSocialeBPAff__c = fattura.RagioneSocialeBPAff;
                        f.AQP_StatoFornitura__c = fattura.StatoFornitura;
                        f.AQP_IncNonRic__c = fattura.IncNonRic;
                        f.AQP_Periodicita__c = fattura.Periodicita;
                        f.AQP_BusinessPartner__c = fattura.BusinessPartner;
                        f.AQP_RagioneSociale__c = fattura.RagioneSociale;
                        f.AQP_CODFISC_PIVA__c = fattura.COD_FISC_P_IVA;
                        f.AQP_TIPOCLIENTE__c = fattura.TIPO_CLIENTE;
                        f.AQP_DescrizioneCliente__c = fattura.Descrizione;
                        f.AQP_Telefono1__c = fattura.Telefono1;
                        f.AQP_Telefono2__c = fattura.Telefono2;
                        f.AQP_Mail1__c = fattura.Mail1;
                        f.AQP_Mail2__c = fattura.Mail2;
                        f.AQP_DOM_FISC_VIA__c = fattura.DOM_FISC_VIA;
                        f.AQP_DOM_FISC_CIVICO__c = fattura.DOM_FISC_CIVICO;
                        f.AQP_DOM_FISC_SOTTO_CIV__c = fattura.DOM_FISC_SOTTO_CIV;
                        f.AQP_DOM_FISC_PRESSO__c = fattura.DOM_FISC_PRESSO;
                        f.AQP_DOM_FISC_CAP__c = fattura.DOM_FISC_CAP;
                        f.AQP_DOM_FISC_FRAZIONE__c = fattura.DOM_FISC_FRAZIONE;
                        f.AQP_DOM_FISC_COMUNE__c = fattura.DOM_FISC_COMUNE;
                        f.AQP_DOM_FISC_PROV__c = fattura.DOM_FISC_PROV;
                        f.AQP_DOM_FISC_PAESE__c = fattura.DOM_FISC_PAESE;
                        f.AQP_ABWRH__c = fattura.ABWRH;
                        f.AQP_ABWMA__c = fattura.ABWMA;
                        f.AQP_RECAPITO_VIA__c = fattura.RECAPITO_VIA;
                        f.AQP_RECAPITO_CIVICO__c = fattura.RECAPITO_CIVICO;
                        f.AQP_RECAPITO_SOTTO_CIV__c = fattura.RECAPITO_SOTTO_CIV;
                        f.AQP_RECAPITO_PRESSO__c = fattura.RECAPITO_PRESSO;
                        f.AQP_RECAPITO_CAP__c = fattura.RECAPITO_CAP;
                        f.AQP_RECAPITO_FRAZIONE__c = fattura.RECAPITO_FRAZIONE;
                        f.AQP_RECAPITO_COMUNE__c = fattura.RECAPITO_COMUNE;
                        f.AQP_RECAPITO_PROV__c = fattura.RECAPITO_PROV;
                        f.AQP_RECAPITO_PAESE__c = fattura.RECAPITO_PAESE;
                        f.AQP_IPA_CODE__c = fattura.IPA_CODE;
                        f.AQP_IPA_CODE_LONG__c = fattura.IPA_CODE_LONG;
                        f.AQP_Numero_Fattura__c = fattura.Fattura;
                        f.Name = fattura.Fattura;
                        f.AQP_Importo_Originario__c = String.isNotBlank(fattura.ImpOriginario) ? fattura.ImpOriginario : null;
                        f.AQP_Importo_Residuo__c = fattura.ImpResiduo;
                        f.AQP_ImpAccPD__c = fattura.ImpAccPD;
                        f.AQP_ImpAccPDUnico__c = fattura.ImpAccPDUnico;
                        f.AQP_Importo_Rateizzabile__c = fattura.ImpRateiz;
                        f.AQP_StatoContratto__c = fattura.StatoContratto;
                        f.AQP_BenefBon__c = fattura.BenefBon;
                        f.AQP_Mesi__c = fattura.Mesi;
                        f.AQP_Moduli__c = fattura.Moduli;
                        f.AQP_NComp__c = fattura.NComp;
                        f.AQP_CatTariffa__c = fattura.CatTariffa;
                        f.AQP_TipoFatt__c = fattura.TipoFatt;
                        f.AQP_PdrAttivo__c = fattura.PdRattivo;
                        f.AQP_ImpPdr__c = fattura.ImpPdR;
                        f.AQP_UltPdRdis__c = fattura.UltPdRdis;
                        f.AQP_Ultdatadis__c = fattura.Ultdatadis;
                        f.AQP_NumPdRdis__c = fattura.NumPdRdis;
                        f.AQP_DataTUlt__c = fattura.DataTUlt;
                        f.AQP_RaccStatus__c = fattura.RaccStatus;
                        f.AQP_DataEsitoRacc__c = fattura.Dataesitoracc;
                        f.AQP_Num_gg_da__c = fattura.Numggda;
                        //campi da popolare END
                        String contoContrattuale = fattura.ContoContrattuale;
                        Account acc = ccAccountMap.get(contoContrattuale);
                        if(acc != null) f.Account__c = acc.Id;
                        f.RecordTypeId = pdrFattureRecordTypeId;
                        f.Case__c = linkedcase[0].Id;
                        
                        if (fattura.DtScad != null) {
                            try {
                                /*
                                List<String> parts = fattura.DtScad.split('/');
                                if(parts.size() == 3) {
                                    String formattedDate = parts[2] + '-' + parts[1] + '-' + parts[0];
                                    f.AQP_Data_Scadenza__c = Date.valueOf(formattedDate);
                                } else {
                                    f.AQP_Data_Scadenza__c = Date.valueOf(fattura.DtScad.replaceAll('/', '-'));
                                }
                                */
                                f.AQP_Data_Scadenza__c = Date.valueOf(fattura.DtScad.replaceAll('/', '-'));
                            } catch(Exception e) {
                                AQP_ErrorLogUtility.createErrorLog('AQP_WS_EsitoAnalisiPdr', 'receiveEsito', requestBody, 'Eccezione durante parsing data: ' + e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
                                System.debug('Eccezione parsing data scadenza: ' + e.getMessage() + ' - ' + fattura.DtScad + ' - ' + e.getLineNumber());
                                resp.ESITO = 'KO';
                                resp.CODESITO = '500';
                                resp.MESSAGGIO = 'Errore durante l\'elaborazione: ' + e.getMessage();
                                return resp;
                            }
                        }
                        
                        // da valutare altri campi da aggiungere
                        
                        fattureToInsert.add(f);
                    }
                } else {
                    linkedcase[0].AQP_PDR_E_MSG__c = koMsg;
                }

                if(!fattureToDelete.isEmpty()) {
                    System.debug('Fatture da eliminare: ' + fattureToDelete);
                    delete fattureToDelete;
                }
                
                if(!fattureToInsert.isEmpty()) {
                    System.debug('Fatture da inserire: ' + fattureToInsert);
                    insert fattureToInsert; //commento per test
                }

                //linkedcase[0].AQP_EsitoAnalisiPDR_CodErr__c = codErrore;
                linkedcase[0].AQP_EsitoPDR__c = esito;
                update linkedcase;
                
                // lancio event - commento logica
                /*
                AQP_EsitoAnalisiPdr_Event__e evt = new AQP_EsitoAnalisiPdr_Event__e();
                //evt.Status__c = 'Completed';
                evt.AQP_NumRecords__c = fattureToInsert.size();
                evt.AQP_IdCallout__c = idCallout;
                EventBus.publish(evt);
                System.debug('Evento pubblicato: ' + evt);
                */
                
                resp.ESITO = 'OK';
                resp.CODESITO = '200';
                resp.MESSAGGIO = 'Fatture ricevute';
                AQP_ErrorLogUtility.createErrorLog('AQP_WS_EsitoAnalisiPdr', 'receiveEsito', requestBody, JSON.serialize(resp), 'Fatture ricevute', 'AQP_Log_RT');
                //return resp; //capire cosa riportare in response
            } else {
                
                resp.ESITO = 'KO';
                resp.CODESITO = '401';
                resp.MESSAGGIO = 'Non è stato individuato il Case';
                AQP_ErrorLogUtility.createErrorLog('AQP_WS_EsitoAnalisiPdr', 'receiveEsito', requestBody, JSON.serialize(resp), 'Non è stato individuato il Case', 'AQP_Log_RT');
                //return resp; //capire cosa riportare in response
            }
        } catch (Exception e) {
            resp.ESITO = 'KO';
            resp.CODESITO = '500';
            resp.MESSAGGIO = 'Errore durante l\'elaborazione: ' + e.getMessage();

            AQP_ErrorLogUtility.createErrorLog('AQP_WS_EsitoAnalisiPdr', 'receiveEsito', requestBody, 'Eccezione durante elaborazione: ' + e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
        }
        System.debug('Resposnse to return: ' + resp);
        return resp;
    }

    global class EsitoAnalisiPdrRequest {
        public String IdCallout;
        public String COD_ERR;
        public String E_ESITO;
        public String E_MSG;
        public List<FatturaWrapper> FATTURE;
        //public List<String> SCHEDA_SINTESI;
        //public List<String> MessaggiControlli;
        public List<SchedaWrapper> SCHEDA_SINTESI;
        public List<MessaggiWrapper> MessaggiControlli;
    }

    global class FatturaWrapper {
        public String ContoContrattuale;
        public String Condizione;
        public String FtPdR;
        public String BlocSoll;
        public String BPAffidamentoPagAltern;
        public String RagioneSocialeBPAff;
        public String Contratto;
        public String StatoFornitura;
        public String IncNonRic;
        public String Periodicita;
        public String BusinessPartner;
        public String RagioneSociale;
        public String COD_FISC_P_IVA;
        public String TIPO_CLIENTE;
        public String Descrizione;
        public String Telefono1;
        public String Telefono2;
        public String Mail1;
        public String Mail2;
        public String DOM_FISC_VIA;
        public String DOM_FISC_CIVICO;
        public String DOM_FISC_SOTTO_CIV;
        public String DOM_FISC_PRESSO;
        public String DOM_FISC_CAP;
        public String DOM_FISC_FRAZIONE;
        public String DOM_FISC_COMUNE;
        public String DOM_FISC_PROV;
        public String DOM_FISC_PAESE;
        public String ABWRH;
        public String ABWMA;
        public String RECAPITO_VIA;
        public String RECAPITO_CIVICO;
        public String RECAPITO_SOTTO_CIV;
        public String RECAPITO_PRESSO;
        public String RECAPITO_CAP;
        public String RECAPITO_FRAZIONE;
        public String RECAPITO_COMUNE;
        public String RECAPITO_PROV;
        public String RECAPITO_PAESE;
        public String IPA_CODE;
        public String IPA_CODE_LONG;
        public String TipoPdR;
        public String ModelloPdR;
        public String ModelloPdRUnico;
        public String Fattura;
        public String DtScad;
        public String ImpOriginario;
        public String ImpResiduo;
        public String ImpAccPD;
        public String ImpAccPDUnico;
        public String ImpRateiz;
        public String StatoContratto;
        public String BenefBon;
        public String Mesi;
        public String Moduli;
        public String NComp;
        public String CatTariffa;
        public String TipoFatt;
        public String PdRattivo;
        public String ImpPdR;
        public String UltPdRdis;
        public String Ultdatadis;
        public String NumPdRdis;
        public String RaccCost;
        public String DataTUlt;
        public String RaccStatus;
        public String Dataesitoracc;
        public String Numggda;
    }

    global class SchedaWrapper {
        public String TestoSintesi;
    }

    global class MessaggiWrapper {
        public String MSG_CONTROLLI_TXT;
        public String CodMsg;
    } 

    global class EsitoPdrResponse {
        public String ESITO { get; set; }
        public String CODESITO { get; set; }
        public String MESSAGGIO { get; set; }
    }
}