public class AQP_GetSynch_SAP {
    @AuraEnabled
    public static RequestGetSynch getInfoSync(string recordId) {
        try {
            RequestGetSynch result = new RequestGetSynch();
            Id idRecord = recordId;
            string objName = idRecord.getSObjectType().getDescribe().getName();
            if (objName == 'Account') {
                Account acc = [SELECT AQP_Conto_Contrattuale__c FROM Account WHERE id = :recordId LIMIT 1];
                result.CA = acc.AQP_Conto_Contrattuale__c;
            } else if (objName == 'vlocity_cmt__ServicePoint__c') {
                vlocity_cmt__ServicePoint__c imp = [SELECT AQP_Codice_Impianto__c FROM vlocity_cmt__ServicePoint__c WHERE id = :recordId LIMIT 1];
                result.IMPIANTO = imp.AQP_Codice_Impianto__c;
            } else {
                return null;
            }
            return result;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @InvocableMethod(label='callGetSynchSAP')
    public static void testcallGetSynchSAP(List<String> x) {
        //async_createRequestGetSynchACS(x[0], x[1]);
        //upsertCAasAdmin(x[0], x[1]);
    }

    @AuraEnabled(continuation=true)
    public static Object async_createRequestGetSynchACS(String ca, String impianto) {
        RequestGetSynch wrp = new RequestGetSynch();
        wrp.CA = ca;
        wrp.IMPIANTO = impianto;

        Continuation cont = new Continuation(60);
        map<String, Object> stateSync = new Map<String, Object>();
        stateSync.put('req', JSON.serialize(wrp));
        cont.state = stateSync;
        cont.continuationMethod = 'processResponseSynch';

        AQP_Integrazioni__c settings = AQP_Integrazioni__c.getInstance('AQP_GetSynch');
        //String endpoint = 'https://getsynchaqp.free.beeceptor.com' + settings.AQP_Path__c;
        Map<String, String> reqBody = new Map<String, String>();
        reqBody.put('CA', ca);
        reqBody.put('IMPIANTO', impianto);
        String endpoint = 'callout:AQPTech_SAP/' + settings.AQP_Path__c + AQP_SAPUtility.buildQueryString(reqBody);
        HttpRequest req = new HttpRequest();
        req.setEndpoint(endpoint);
        req.setTimeout(Integer.valueOf(settings.AQP_Timeout__c));
        req.setMethod(settings.AQP_Method__c);
        req.setHeader('Content-Type', 'application/json');
        req.setHeader('client_id', settings.AQP_Client_Id__c);
        req.setHeader('client_secret', settings.AQP_Client_Secret__c);
        req.setBody(JSON.serialize(wrp));

        cont.addHttpRequest(req);
        system.debug(req.getbody());
        return cont;
    }

    @AuraEnabled
    public static Object processResponseSynch(List<String> labels, Object state) {
        map<string, Object> stateObj = (map<string, Object>) state;
        String payload = (String) stateObj.get('req');
        ResponseGetSynch res = new ResponseGetSynch();
        try {
            HttpResponse response = Continuation.getResponse(labels[0]);
            res = (ResponseGetSynch) JSON.deserialize(response.getBody(), ResponseGetSynch.class);
            if (res.ESITO == 'OK') {
                System.debug('GetSync Resp OK --> ' + response.getBody());
                AQP_ErrorLogUtility.createErrorLog('AQP_GetSynch_SAP', 'createRequestGetSynchACS - OK', JSON.serialize(payload), JSON.serialize(res), '', 'AQP_Log_RT');
                upsertSynchedData(res);
            } else {
                AQP_ErrorLogUtility.createErrorLog('AQP_GetSynch_SAP', 'createRequestGetSynchACS - KO', JSON.serialize(payload), JSON.serialize(res), '', 'AQP_Log_RT');
                System.debug('GetSync Resp KO --> ' + response.getBody());
                System.debug('Codice di stato: ' + response.getStatusCode());
                System.debug('Messaggio di errore: ' + response.getStatus());
            }
        } catch (Exception ex) {
            System.debug('Exception: ' + ex.getMessage());
            System.debug('Exception: ' + ex.getStackTraceString());
            AQP_ErrorLogUtility.createErrorLog('AQP_GetSynch_SAP', 'createRequestGetSynchACS - KO Apex', JSON.serialize(payload), ex.getMessage(), String.valueOf(ex.getLineNumber()), 'AQP_Log_RT');
        }
        return res;
    }

    public static Object sync_createRequestGetSynchACS(String ca, String impianto) {
        RequestGetSynch wrp = new RequestGetSynch();
        ResponseGetSynch res = new ResponseGetSynch();
        try {
            wrp.CA = ca;
            wrp.IMPIANTO = impianto;

            AQP_Integrazioni__c settings = AQP_Integrazioni__c.getInstance('AQP_GetSynch');
            //String endpoint = 'https://getsynchaqp.free.beeceptor.com' + settings.AQP_Path__c;
            //String endpoint = 'https://0b547b9a-a538-4ae9-8f9d-ed4cbf9bdc7f.mock.pstmn.io/SyncSap';
            Map<String, String> reqBody = new Map<String, String>();
            reqBody.put('CA', ca);
            reqBody.put('IMPIANTO', impianto);
            String endpoint = 'callout:AQPTech_SAP/' + settings.AQP_Path__c + AQP_SAPUtility.buildQueryString(reqBody);
            HttpRequest req = new HttpRequest();
            req.setEndpoint(endpoint);
            req.setTimeout(Integer.valueOf(settings.AQP_Timeout__c));
            req.setMethod(settings.AQP_Method__c);
            //req.setHeader('Content-Type', 'application/json');
            req.setHeader('client_id', settings.AQP_Client_Id__c);
            req.setHeader('client_secret', settings.AQP_Client_Secret__c);
            //req.setBody(JSON.serialize(wrp));

            HttpResponse response = new Http().send(req);
            System.debug('RESSSSSPPPP --> ' + response.getBody());
            res = (ResponseGetSynch) JSON.deserialize(response.getBody(), ResponseGetSynch.class);

            if (res.ESITO == 'OK') {
                //AQP_ErrorLogUtility.createErrorLog('AQP_GetSynch_SAP', 'createRequestGetSynchACS - OK', JSON.serialize(wrp), JSON.serialize(res), '', 'AQP_Log_RT');
                System.debug('GetSync Resp OK --> ' + response.getBody());
                upsertCAasAdmin(res);
            } else {
                AQP_ErrorLogUtility.createErrorLog('AQP_GetSynch_SAP', 'createRequestGetSynchACS - KO', JSON.serialize(wrp), JSON.serialize(res), '', 'AQP_Log_RT');
                System.debug('GetSync Resp KO --> ' + response.getBody());
                System.debug('Codice di stato: ' + response.getStatusCode());
                System.debug('Messaggio di errore: ' + response.getStatus());
            }
        } catch (Exception ex) {
            System.debug('Exception: ' + ex.getMessage());
            System.debug('Exception: ' + ex.getStackTraceString());
            AQP_ErrorLogUtility.createErrorLog('AQP_GetSynch_SAP', 'sync_createRequestGetSynchACS', JSON.serialize(wrp), ex.getMessage(), String.valueOf(ex.getLineNumber()), 'AQP_Log_RT');
        }
        return res;
    }

    public static void upsertSynchedData(ResponseGetSynch res) {
        List<AQP_SAP_SynchIntegrazioni.ADDRESSES> indirizziToUpsert = new List<AQP_SAP_SynchIntegrazioni.ADDRESSES>();
        List<AQP_SAP_SynchIntegrazioni.Conti_Contrattuali> CAtoUpsert = new List<AQP_SAP_SynchIntegrazioni.Conti_Contrattuali>();

        if (res.CA != null) {
            //comincia a riempire l'array degli indirizzi dell'unfreeze con gli indirizzi dei CA
            for (Indirizzo ind : res.CA.INDIRIZZI) {
                AQP_SAP_SynchIntegrazioni.ADDRESSES synInd = new AQP_SAP_SynchIntegrazioni.ADDRESSES();
                synInd.ADRC_ADDRNUMBER = ind.ADDRNUMBER;
                synInd.ADRC_STREET = ind.StreetAddress;
                synInd.ADRC_NAME_CO = ind.Presso_c_o;
                synInd.ADRC_STR_SUPPL1 = ind.AlternateStreetAddress;
                synInd.ADRC_STR_SUPPL2 = ind.Address1;
                synInd.ADRC_STR_SUPPL3 = ind.Address;
                synInd.ADRC_COUNTRY = ind.Country;
                synInd.ADRC_CITY1 = ind.City;
                synInd.ADRC_CITY2 = ind.Frazione;
                synInd.ADRC_POST_CODE1 = ind.PostalCode;
                synInd.ADRC_REGION = ind.State;
                synInd.ADRC_HOUSE_NUM1 = ind.UnitNumber;
                synInd.ADRC_HOUSE_NUM2 = ind.Floor;
                synInd.ADRC_PO_BOX = ind.Casella_Postale;
                synInd.ADR6_SMTP_ADDR = ind.Email;
                synInd.ADR2_TEL_NUMBER = ind.Phone;
                synInd.ADR2_CELL_NUMBER = ind.MobilePhone;
                synInd.ADR2_FAX_NUMBER = ind.Fax;
                synInd.BUT021_FS_IND_STANDARD = ind.Ind_Standard;
                synInd.BUT021_FS_IND_POSTALE = ind.Ind_Postale;
                synInd.BUT021_FS_IND_DI_CONS = ind.Ind_di_Consegna;
                synInd.BUT021_FS_IND_ASSEGNI = ind.Ind_Assegni;
                //synInd.EVER = ind.Jurisdiction;
                synInd.ADRC_DEFLT_COMM = ind.Mod_Comunicaz_Std;
                synInd.ADRC_REMARK = ind.Osservazioni;

                indirizziToUpsert.add(synInd);
            }
            //prepara un oggetto CA dell'unfreeze con i dati del CA di getSynch
            AQP_SAP_SynchIntegrazioni.Conti_Contrattuali synCA = new AQP_SAP_SynchIntegrazioni.Conti_Contrattuali();
            synCA.FKKVKP_GPART = res.CA.ParentId;
            synCA.FKKVKP_ABVTY = res.CA.IBAN_Uscita;
            synCA.FKKVKP_AZAWE = res.CA.Modalit_Pagamento_Uscita;
            synCA.FKKVKP_ABWRA = res.CA.Beneficiario_Alternativo_Pagamento;
            synCA.FKKVKP_ABWRE = res.CA.Esecutore_Alternativo_Pagamento;
            synCA.FKKVKP_ADRNB = res.CA.PremisesId;
            synCA.FKKVKP_AUSGRUP_IN = res.CA.Grp_controllo_escl_fatturazione;
            synCA.FKKVKP_EBVTY = res.CA.IBAN_Entrata;
            synCA.FKKVKP_EZAWE = res.CA.Modalit_Pagamento_Entrata;
            synCA.FKKVKP_IKEY = res.CA.Chiave_Interessi;
            synCA.FKKVKP_KOFIZ_SD = res.CA.Carat_Determina_Conti;
            synCA.FKKVKP_KTOKL = res.CA.Classe_conto;
            synCA.FKKVKP_MAHNV = res.CA.Procedura_Sollecito;
            synCA.FKKVKP_MANDT = res.CA.Mandante;
            synCA.FKKVKP_MGRUP = res.CA.Raggrupp_Sollecciti;
            synCA.FKKVKP_SENDCONTROL_RH = res.CA.Modalit_Racapito_Bolletta;
            synCA.FKKVKP_VERTYP = res.CA.Cat_Compens_Regist_Pareggio;
            synCA.FKKVKP_VKONT = res.CA.Conto_Contrattuale;
            synCA.FKKVKP_ZAHLKOND = res.CA.Condizioni_Pagamento;
            synCA.FKKVKP_ZZCODRID = res.CA.Codice_RID;
            synCA.FKKVKP_ZZCOMPONENTI = res.CA.Bonus_Idrico;
            synCA.FKKVKP_ZZFINE_AGEV = String.isNotEmpty(res.CA.Bonus_Idrico_Fine) ? Date.valueOf(res.CA.Bonus_Idrico_Fine) : null;
            synCA.FKKVKP_ZZINIZIO_AGEV = String.isNotEmpty(res.CA.Bonus_Idrico_Inizio) ? Date.valueOf(res.CA.Bonus_Idrico_Inizio) : null;
            synCA.FKKVKP_ZZCIG = res.CA.CIG;
            synCA.FKKVKP_ZZCUP = res.CA.CUP;
            synCA.FKKVKP_IPA_BEGDA = String.isNotEmpty(res.CA.Data_Attivazione_FEPA) ? Date.valueOf(res.CA.Data_Attivazione_FEPA) : null;
            synCA.FKKVKP_IPA_CODE = res.CA.Codice_Univoco_PA;
            synCA.FKKVKP_IPA_CODE_LONG = res.CA.Codice_Univoco_Privati_B2B;
            synCA.TFK047S_MANSP = res.CA.Blocco_Sollecito;
            synCA.TFK047ST_MANSP_STEXT = res.CA.Desc_Blocco_Sollecito;
            synCA.FKKVKP_ADRRH = res.CA.Fattura_Divergente;
            synCA.FKKVKP_ADRMA = res.CA.Dest_Alternativo;
            synCA.FKKVKP_VKBEZ = res.CA.Def_Conto_Contr;

            CAtoUpsert.add(synCA);
        }

        if (res.IMPIANTO != null) {
            //aggiungi all'array degli indirizzi dell'unfreeze l'indirizzo dell'impianto
            AQP_SAP_SynchIntegrazioni.ADDRESSES synIndImp = new AQP_SAP_SynchIntegrazioni.ADDRESSES();
            synIndImp.ADRC_ADDRNUMBER = res.IMPIANTO.ADDRNUMBER;
            synIndImp.ADRC_STREET = res.IMPIANTO.StreetAddress;
            synIndImp.ADRC_NAME_CO = res.IMPIANTO.Presso_c_o;
            synIndImp.ADRC_STR_SUPPL1 = res.IMPIANTO.AlternateStreetAddress;
            synIndImp.ADRC_STR_SUPPL2 = res.IMPIANTO.Address1;
            synIndImp.ADRC_STR_SUPPL3 = res.IMPIANTO.Address;
            synIndImp.ADRC_COUNTRY = res.IMPIANTO.Country;
            synIndImp.ADRC_CITY1 = res.IMPIANTO.City;
            synIndImp.ADRC_CITY2 = res.IMPIANTO.Frazione;
            synIndImp.ADRC_POST_CODE1 = res.IMPIANTO.PostalCode;
            synIndImp.ADRC_REGION = res.IMPIANTO.State;
            synIndImp.ADRC_HOUSE_NUM1 = res.IMPIANTO.UnitNumber;
            synIndImp.ADRC_HOUSE_NUM2 = res.IMPIANTO.Floor;
            synIndImp.ADRC_PO_BOX = res.IMPIANTO.Casella_Postale;
            synIndImp.ADR6_SMTP_ADDR = res.IMPIANTO.Email;
            synIndImp.ADR2_TEL_NUMBER = res.IMPIANTO.Phone;
            synIndImp.ADR2_CELL_NUMBER = res.IMPIANTO.MobilePhone;
            synIndImp.ADR2_FAX_NUMBER = res.IMPIANTO.Fax;
            synIndImp.BUT021_FS_IND_STANDARD = res.IMPIANTO.Ind_Standard;
            synIndImp.BUT021_FS_IND_POSTALE = res.IMPIANTO.Ind_Postale;
            synIndImp.BUT021_FS_IND_DI_CONS = res.IMPIANTO.Ind_di_Consegna;
            synIndImp.BUT021_FS_IND_ASSEGNI = res.IMPIANTO.Ind_Assegni;
            //synIndImp.EVER = res.IMPIANTO.Jurisdiction;
            synIndImp.ADRC_DEFLT_COMM = res.IMPIANTO.Mod_Comunicaz_Std;
            synIndImp.ADRC_REMARK = res.IMPIANTO.Osservazioni;

            indirizziToUpsert.add(synIndImp);
        }
        //Chiama aggiungiIndirizzi dell'unfreeze1g
        Map<String, ID> indSFDCMap = new Map<String, ID>();
        indSFDCMap = AQP_SAP_SynchIntegrazioni.inserisciIndirizzi(indirizziToUpsert);

        //Chiama aggiungiCA dell'unfreeze
        String idBP = [SELECT id FROM Account WHERE AQP_Business_Partner__c = :res.CA.ParentId LIMIT 1].id;
        AQP_SAP_SynchIntegrazioni.inserisciConti_Contrattuali(CAtoUpsert, idBP, indSFDCMap);

        //Scrivi una logica dedicata simil Unfreeze all'upsert dell'impianto
        if (res.IMPIANTO != null) {
            vlocity_cmt__ServicePoint__c imp = new vlocity_cmt__ServicePoint__c(AQP_Edificio__c = res.IMPIANTO.Edificio, AQP_Oggetto_Allacciamento__c = res.IMPIANTO.Oggetto_Allacciamento, AQP_Sede_Allacciamento__c = res.IMPIANTO.Sede_Allacciamento, vlocity_cmt__InstallationType__c = res.IMPIANTO.Installation_Type, AQP_Codice_Impianto__c = res.IMPIANTO.Codice_Impianto, AQP_Categoria_Tariffaria__c = res.IMPIANTO.Categoria_Tariffa, AQP_Codice_Descr_Sede_Tecnica__c = res.IMPIANTO.Codice_Desc_Sede_Tecnica, AQP_Descr_Sede_Tecnica__c = res.IMPIANTO.Desc_Sede_Tecnica, AQP_Posizione_Contatore__c = res.IMPIANTO.Posizione_Contatore, AQP_Accessibilita_Contatore__c = res.IMPIANTO.Access_Contatore, AQP_Classe_rubinetto__c = res.IMPIANTO.Classe_Rubinetto, AQP_Data_Installazione_limitatore__c = String.isNotEmpty(res.IMPIANTO.Data_Installazione_Limitatore) ? Date.valueOf(res.IMPIANTO.Data_Installazione_Limitatore) : null, vlocity_cmt__Status__c = res.IMPIANTO.Stato, AQP_Sezione_Urbana__c = res.IMPIANTO.Sezione_Urbana, AQP_Foglio_Catastale__c = res.IMPIANTO.Foglio_Catastale, AQP_Particella_Catastale__c = res.IMPIANTO.Particella_Catastale, AQP_Subparticella_Subparticella__c = res.IMPIANTO.Subparticella_Catastale, AQP_Codice_Catastale_Ubicazione__c = res.IMPIANTO.Codice_Catastale_Ubicazione, AQP_Comune_Catastale__c = res.IMPIANTO.Comune_Catastale, AQP_Bus_Partner_Attuale__c = res.IMPIANTO.Business_Partner_Attuale, vlocity_cmt__PremisesId__c = indSFDCMap.get(res.IMPIANTO.ADDRNUMBER));

            upsert imp AQP_Codice_Impianto__c;
        }
    }

    public static Object upsertCAasAdmin(ResponseGetSynch resp) {
        String AQP_DevNamedCredential = 'callout:AQP_DevNamedCredential';
        Http http = new Http();
        HttpRequest req = new HttpRequest();
        string xx = JSON.serialize(resp).replaceAll('\\"', '"');
        map<string, string> bod = new Map<string, string>();
        bod.put('request', xx);
        req.setMethod('POST');
        req.setEndpoint(AQP_DevNamedCredential + '/services/apexrest/upsertCAasAdmin');
        req.setBody(JSON.serialize(bod));
        string jsonSer = JSON.serialize(bod);
        System.debug('REQUEST : ' + jsonSer);
        req.setHeader('Content-type', 'application/json;charset=UTF-8;');
        req.setHeader('Accept', 'application/json');
        HttpResponse res = http.send(req);
        System.debug(res.getBody());
        return null;
    }

    public class RequestGetSynch {
        @AuraEnabled
        public String CA;
        @AuraEnabled
        public String IMPIANTO;
        public String SISTEMA = 'CRM';
    }

    public class ResponseGetSynch {
        @AuraEnabled
        public String ESITO;
        @AuraEnabled
        public String ESITO_MESSAGE;
        @AuraEnabled
        public ContoContrattuale CA;
        @AuraEnabled
        public Impianto IMPIANTO;
    }

    public class ContoContrattuale {
        public String ParentId; //FKKVKP_GPART
        public String IBAN_Uscita; //FKKVKP_ABVTY
        public String Modalit_Pagamento_Uscita; //FKKVKP_AZAWE
        public String Beneficiario_Alternativo_Pagamento; //FKKVKP_ABWRA
        public String Esecutore_Alternativo_Pagamento; //FKKVKP_ABWRE
        public String PremisesId; //FKKVKP_ADRNB
        public String Grp_controllo_escl_fatturazione; //FKKVKP_AUSGRUP_IN
        public String IBAN_Entrata; //FKKVKP_EBVTY
        public String Modalit_Pagamento_Entrata; //FKKVKP_EZAWE
        public String Chiave_Interessi; //FKKVKP_IKEY
        public String Carat_Determina_Conti; //FKKVKP_KOFIZ_SD
        public String Classe_conto; //FKKVKP_KTOKL
        public String Procedura_Sollecito; //FKKVKP_MAHNV
        public String Mandante; //FKKVKP_MANDT
        public String Raggrupp_Sollecciti; //FKKVKP_MGRUP
        public String Modalit_Racapito_Bolletta; //FKKVKP_SENDCONTROL_RH
        public String Cat_Compens_Regist_Pareggio; //FKKVKP_VERTYP
        public String Conto_Contrattuale; //FKKVKP_VKONT
        public String Condizioni_Pagamento; //FKKVKP_ZAHLKOND
        public String Codice_RID; //FKKVKP_ZZCODRID
        public String Bonus_Idrico; //FKKVKP_ZZCOMPONENTI
        public String Bonus_Idrico_Fine; //FKKVKP_ZZFINE_AGEV
        public String Bonus_Idrico_Inizio; //FKKVKP_ZZINIZIO_AGEV
        public String CIG; //FKKVKP_ZZCIG
        public String CUP; //FKKVKP_ZZCUP
        public String Data_Attivazione_FEPA; //FKKVKP_IPA_BEGDA
        public String Codice_Univoco_PA; //FKKVKP_IPA_CODE
        public String Codice_Univoco_Privati_B2B; //FKKVKP_IPA_CODE_LONG
        public String Blocco_Sollecito; //TFK047S_MANSP
        public String Desc_Blocco_Sollecito; //TFK047ST_MANSP_STEXT
        public String Fattura_Divergente; //FKKVKP_ADRRH
        public String Dest_Alternativo; //FKKVKP_ADRMA
        public String Def_Conto_Contr; //FKKVKP_VKBEZ
        public List<Indirizzo> INDIRIZZI;
    }

    public class Indirizzo {
        public String ADDRNUMBER; //ADRC_ADDRNUMBER
        public String StreetAddress; //ADRC_STREET
        public String Presso_c_o; //ADRC_NAME_CO
        public String AlternateStreetAddress; //ADRC_STR_SUPPL1
        public String Address1; //ADRC_STR_SUPPL2
        public String Address; //ADRC_STR_SUPPL3
        public String Country; //ADRC_COUNTRY
        public String City; //ADRC_CITY1
        public String Frazione; //ADRC_CITY2
        public String PostalCode; //ADRC_POST_CODE1
        public String State; //ADRC_REGION
        public String UnitNumber; //ADRC_HOUSE_NUM1
        public String Floor; //ADRC_HOUSE_NUM2
        public String Casella_Postale; //ADRC_PO_BOX
        public String Email; //ADR6_SMTP_ADDR
        public String Phone; //ADR2_TEL_NUMBER
        public String MobilePhone; //ADR2_CELL_NUMBER
        public String Fax; //ADR2_FAX_NUMBER
        public String Ind_Standard; //BUT021_FS_IND_STANDARD
        public String Ind_Postale; //BUT021_FS_IND_POSTALE
        public String Ind_di_Consegna; //BUT021_FS_IND_DI_CONS
        public String Ind_Assegni; //BUT021_FS_IND_ASSEGNI
        public String Jurisdiction; //EVER.REGIOGROUP assente sull'unfreeze
        public String Mod_Comunicaz_Std; //ADRC_DEFLT_COMM
        public String Osservazioni; //ADRC_REMARK
    }

    public class Impianto {
        public String Numero_Contratto;
        public String Edificio;
        public String Oggetto_Allacciamento;
        public String Sede_Allacciamento;
        public String Installation_Type;
        public String Codice_Impianto;
        public String Categoria_Tariffa;
        public String Codice_Desc_Sede_Tecnica;
        public String Desc_Sede_Tecnica;
        public String Posizione_Contatore;
        public String Access_Contatore;
        public String Classe_Rubinetto;
        public String Data_Installazione_Limitatore;
        public String Stato;
        public String Sezione_Urbana;
        public String Foglio_Catastale;
        public String Particella_Catastale;
        public String Subparticella_Catastale;
        public String Codice_Catastale_Ubicazione;
        public String Comune_Catastale;
        public String Business_Partner_Attuale;
        public String ADDRNUMBER;
        public String StreetAddress;
        public String Presso_c_o;
        public String AlternateStreetAddress;
        public String Address1;
        public String Address;
        public String Country;
        public String City;
        public String Frazione;
        public String PostalCode;
        public String State;
        public String UnitNumber;
        public String Floor;
        public String Casella_Postale;
        public String Email;
        public String Phone;
        public String MobilePhone;
        public String Fax;
        public String Ind_Standard;
        public String Ind_Postale;
        public String Ind_di_Consegna;
        public String Ind_Assegni;
        public String Jurisdiction;
        public String Mod_Comunicaz_Std;
        public String Osservazioni;
    }
}