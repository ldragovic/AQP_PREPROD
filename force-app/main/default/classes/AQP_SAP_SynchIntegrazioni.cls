public class AQP_SAP_SynchIntegrazioni {
    public static String sistemaResponse(String body) {
        //SISTEMO BUT000_BIRTHDATE START
        body = body.replace('--', 'null');
        body = body.replaceAll('"BUT000_BIRTHDATE":"0000-00-00"', '"BUT000_BIRTHDATE":null');
        body = body.replaceAll('"0000-00-00"', 'null');
        body = body.replaceAll('"null"', '""');
        //SISTEMO BUT000_BIRTHDATE END

        //SISTEMO PARAMETRI ROTTI START
        body = body.replaceAll('BUT000_ BUSINESS_PARTNER', 'BUT000_BUSINESS_PARTNER');
        body = body.replaceAll('FKKVKP_ AZAWE', 'FKKVKP_AZAWE');
        body = body.replaceAll('FKKVKP_ ADRRH', 'FKKVKP_ADRRH');
        body = body.replaceAll('FKKVKP_ ADRMA', 'FKKVKP_ADRMA');
        body = body.replaceAll('FKKVKP_ VKBEZ', 'FKKVKP_VKBEZ');
        body = body.replaceAll('BUT021_FS_ IND_STANDARD', 'BUT021_FS_IND_STANDARD');
        body = body.replaceAll('BUT021_FS_ IND_POSTALE', 'BUT021_FS_IND_POSTALE');
        body = body.replaceAll('BUT021_FS_ IND_DI_CONS', 'BUT021_FS_IND_DI_CONS');
        body = body.replaceAll('BUT021_FS_ IND_ASSEGNI', 'BUT021_FS_IND_ASSEGNI');
        body = body.replaceAll('"FKKVKP_ZZFINE_AGEV": ""', '"FKKVKP_ZZFINE_AGEV": null');
        body = body.replaceAll('"FKKVKP_ZZINIZIO_AGEV": ""', '"FKKVKP_ZZINIZIO_AGEV": null');
        body = body.replaceAll('"FKKVKP_IPA_BEGDA": ""', '"FKKVKP_IPA_BEGDA": null');
        //SISTEMO PARAMETRI ROTTI END

        return body;
    }

    public static getUnfreezeBPResponse getUnfreezeBusinessPartner(String FiscalData) {
        Map<String, String> reqBody = new Map<String, String>();
        reqBody.put('CODICE_FISCALE_PIVA', FiscalData);

        getUnfreezeBPResponse response = new getUnfreezeBPResponse();
        //Callout to getUnfreezeBusinessPartner START
        Http h = new Http();
        HttpRequest req = new HttpRequest();
        AQP_Integrazioni__c serviceInfo = AQP_Integrazioni__c.getValues('AQP_GetUnfreezeBP');
        req.setMethod(serviceInfo.AQP_Method__c);
        req.setTimeout(Integer.valueOf(serviceInfo.AQP_Timeout__c));
        req.setHeader('client_id', serviceInfo.AQP_Client_Id__c);
        req.setHeader('client_secret', serviceInfo.AQP_Client_Secret__c);
        String endpoint = serviceInfo.AQP_Path__c + AQP_SAPUtility.buildQueryString(reqBody);
        req.setEndpoint(endpoint);
        HttpResponse res = h.send(req);
        //Callout to getUnfreezeBusinessPartner END

        Savepoint sp = Database.setSavepoint();
        if (res.getStatusCode() == 400 || res.getStatusCode() == 500) {
            system.debug('Error: ' + res.getBody());
            AQP_ErrorLogUtility.createErrorLog('AQP_SAP_SynchIntegrazioni', 'getUnfreezeBusinessPartner', JSON.serialize(response), 'Errore http:' + res.getStatusCode(), '0', 'AQP_Log_RT');
        } else if (res.getStatusCode() >= 200 && res.getStatusCode() <= 299) {
            System.debug('RESPONSE : ' + res.getBody());
            String sanitizedBody = sistemaResponse(res.getBody()); //Serve per sistemare la response BRUTTA che ora manda sap: gli spazi nei parametri e BIRTHDATE vuota scritta così "--"
            response = (getUnfreezeBPResponse) JSON.deserialize(sanitizedBody, getUnfreezeBPResponse.class);
            if (response.Status_Code == 'OK') {
                Map<String, ID> indSFDCMap = new Map<String, ID>();
                try {
                    indSFDCMap = inserisciIndirizzi(response.ADDRESSES);
                } catch (exception e) {
                    AQP_ErrorLogUtility.createErrorLog('AQP_SAP_SynchIntegrazioni', 'UnfreezeBP - inserisciIndirizzi', req.getEndpoint(), JSON.serialize(response) + 'EXCEPTION --> ' + e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
                    Database.rollback(sp);
                    return null;
                }

                Account Business_Partner = new Account(AQP_Business_Partner__c = response.BUT000_BUSINESS_PARTNER);

                //Scelgo Record Type dell'account START
                String rt;
                if (response.BUT000_BPKIND == 'Z010') {
                    rt = 'AQP_Privato';
                } else if ((response.BUT000_BPKIND == 'Z011') || (response.BUT000_BPKIND == 'Z012') || (response.BUT000_BPKIND == 'Z014') || (response.BUT000_BPKIND == 'Z099')) {
                    rt = 'AQP_Impresa';
                } else if ((response.BUT000_BPKIND == 'Z006') || (response.BUT000_BPKIND == 'Z007') || (response.BUT000_BPKIND == 'Z008') || (response.BUT000_BPKIND == 'Z009')) {
                    rt = 'AQP_Condominio';
                } else if ((response.BUT000_BPKIND == 'Z001') || (response.BUT000_BPKIND == 'Z002') || (response.BUT000_BPKIND == 'Z003') || (response.BUT000_BPKIND == 'Z004') || (response.BUT000_BPKIND == 'Z005') || (response.BUT000_BPKIND == 'Z013')) {
                    rt = 'AQP_PA';
                } else {
                    rt = 'AQP_Impresa';
                }
                Business_Partner.recordTypeId = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = :rt LIMIT 1].Id;
                //Scelgo Record Type dell'account END

                Business_Partner.Name = response.BUT000_NAME_ORG1 + ' ' + response.BUT000_NAME_FIRST + ' ' + response.BUT000_NAME_LAST;
                Business_Partner.AQP_SkipTech__c = true;
                //Gestione Genere START
                if (String.isNotBlank(response.BUT000_XSEXU)) {
                    Business_Partner.AQP_Sesso__c = '';
                } else if (String.isNotBlank(response.BUT000_XSEXM)) {
                    Business_Partner.AQP_Sesso__c = 'M';
                } else {
                    Business_Partner.AQP_Sesso__c = 'F';
                }
                //Gestione Genere END

                //Gestione privacy START
                if (String.isNotBlank(response.EKUN_BUPINFOREL)) {
                    AQP_Rilascio_Info__mdt privacyMap = AQP_Rilascio_Info__mdt.getInstance(response.EKUN_BUPINFOREL);
                    if (privacyMap != null) {
                        Business_Partner.AQP_Consenso_Qualit__c = privacyMap.AQP_Qualita__c == 'S' ? true : false;
                        Business_Partner.AQP_Consenso_Promo__c = privacyMap.AQP_Comunicazione__c == 'S' ? true : false;
                        Business_Partner.AQP_Consenso_Dati_Sensibili__c = privacyMap.AQP_Societa_terzi__c == 'S' ? true : false;
                    }
                }
                //Gestione privacy END
                Business_Partner.AQP_Cognome__c = response.BUT000_NAME_LAST;
                Business_Partner.AQP_Nome__c = response.BUT000_NAME_FIRST;
                Business_Partner.AQP_Nome_Gruppo_1_SAP__c = response.BUT000_NAME_GRP1;
                Business_Partner.AQP_Nome_Gruppo_2_SAP__c = response.BUT000_NAME_GRP2;
                Business_Partner.AQP_Ragione_Sociale__c = response.BUT000_NAME_ORG1;
                Business_Partner.AQP_Ragione_Sociale_2__c = response.BUT000_NAME_ORG2;
                //Business_Partner.AQP_Data_di_nascita__c = response.BUT000_BIRTHDATE;
                Business_Partner.AQP_Luogo_di_nascita__c = response.BUT000_BIRTH_PLACE;
                Business_Partner.AQP_Cittadinanza__c = response.BUT000_NATIO;
                Business_Partner.AQP_Stato_Civile__c = response.BUT000_MARST;
                Business_Partner.AQP_Desc_Tipologia_Cliente__c = response.TB004_BPKINDT;
                Business_Partner.AQP_Codice_Fiscale__c = response.DFKKBPTAXNUM_COD_FISCALE;
                Business_Partner.AQP_Partita_IVA__c = response.DFKKBPTAXNUM_PARTITA_IVA;
                Business_Partner.AQP_Tipo_di_tassa__c = response.DFKKBPTAXNUM_TAXTYPE;
                Business_Partner.AQP_Cliente_VIP__c = response.EKUN_VIP == 'X' ? true : false;
                Business_Partner.AQP_Classe_Contabile_BP__c = response.EKUN_KTOKLASSE;
                Business_Partner.AQP_Descr_Classe_Contabile_BP__c = response.EKUN_KTOTX;
                Business_Partner.AQP_Raggruppamento_BP__c = response.BUT050_RELTYP;
                Business_Partner.AQP_Tipo_Registro__c = response.BUT0ID_TYPE;
                Business_Partner.AQP_Numero_Identificativo_Iscrizione_Di__c = response.BUT0ID_INSTITUTE;
                Business_Partner.AQP_Numero_Identificativo_Iscrizione__c = response.BUT0ID_IDNUMBER;
                Business_Partner.AQP_Id_Tipo_Registro__c = response.TB039B_DESCR_TIPO_ID;
                Business_Partner.AQP_FlagMorosita__c = response.FLAG_MOROSITA == 'S' ? true : false;
                Business_Partner.AQP_Flag_Fornitore__c = response.FLAG_FORNITORE == 'S' ? true : false;
                Business_Partner.vlocity_cmt__PremisesId__c = indSFDCMap.get(response.BUT021_FS_ADDRNUMBER);
                Business_Partner.AQP_CL_modello__c = response.EKUND_MASTER_KUN;
                Business_Partner.AQP_Appoggio_Bancario__c = response.TIBAN_IBAN;
                Business_Partner.AQP_Cod_Forma_Giuridica__c = response.BUT000_LEGAL_ENTY;
                Business_Partner.AQP_Forma_giuridica__c = response.LEGAL_ENTY_DESC;
                // Business_Partner.AQP_Forma_giuridica__c = response.TB019_LEGAL_ENTY_DESC;
                Business_Partner.AQP_Regime_IVA__c = response.KNVI_TAXKD;

                //AGGIUNGERE RECORD TYPE CORRETTO DEL BP

                //Upsert del BP (seconda dml)
                try {
                    upsert Business_Partner AQP_Business_Partner__c;
                    System.debug('BP Inserito');
                } catch (exception e) {
                    AQP_ErrorLogUtility.createErrorLog('AQP_SAP_SynchIntegrazioni', 'UnfreezeBP - upsertBP', req.getEndpoint(), JSON.serialize(response) + 'EXCEPTION --> ' + e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
                    Database.rollback(sp);
                    return null;
                }
                Business_Partner = [SELECT Id, AQP_Business_Partner__c FROM Account WHERE Id = :Business_Partner.Id LIMIT 1];
                try {
                    inserisciConti_Contrattuali(response.Conti_Contrattuali, Business_Partner.Id, indSFDCMap);
                } catch (exception e) {
                    AQP_ErrorLogUtility.createErrorLog('AQP_SAP_SynchIntegrazioni', 'UnfreezeBP - inserisciConti_Contrattuali', req.getEndpoint(), JSON.serialize(response) + 'EXCEPTION --> ' + e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
                    Database.rollback(sp);
                    return null;
                }
            }
        }
        return response;
    }

    public static getUnfreezeBPResponse getUnfreezeBusinessPartnerRaw(String FiscalData) {
        Map<String, String> reqBody = new Map<String, String>();
        reqBody.put('CODICE_FISCALE_PIVA', FiscalData);

        getUnfreezeBPResponse response = new getUnfreezeBPResponse();
        Http h = new Http();
        HttpRequest req = new HttpRequest();
        AQP_Integrazioni__c serviceInfo = AQP_Integrazioni__c.getValues('AQP_GetUnfreezeBP');
        req.setMethod(serviceInfo.AQP_Method__c);
        req.setTimeout(Integer.valueOf(serviceInfo.AQP_Timeout__c));
        req.setHeader('client_id', serviceInfo.AQP_Client_Id__c);
        req.setHeader('client_secret', serviceInfo.AQP_Client_Secret__c);
        String endpoint = serviceInfo.AQP_Path__c + AQP_SAPUtility.buildQueryString(reqBody);
        req.setEndpoint(endpoint);
        HttpResponse res = h.send(req);

        if (res.getStatusCode() == 400 || res.getStatusCode() == 500) {
            system.debug('Error: ' + res.getBody());
            AQP_ErrorLogUtility.createErrorLog('AQP_SAP_SynchIntegrazioni', 'getUnfreezeBusinessPartnerRaw', JSON.serialize(response), 'Errore http:' + res.getStatusCode(), '0', 'AQP_Log_RT');
        } else if (res.getStatusCode() >= 200 && res.getStatusCode() <= 299) {
            System.debug('RESPONSE RAW : ' + res.getBody());
            String sanitizedBody = sistemaResponse(res.getBody());
            response = (getUnfreezeBPResponse) JSON.deserialize(sanitizedBody, getUnfreezeBPResponse.class);
        }
        return response;
    }

    public static Id applyUnfreezeBusinessPartnerResponse(getUnfreezeBPResponse response, String logContext) {
        if (response == null || response.Status_Code != 'OK') {
            return null;
        }

        Savepoint sp = Database.setSavepoint();
        Map<String, ID> indSFDCMap = new Map<String, ID>();
        try {
            indSFDCMap = inserisciIndirizzi(response.ADDRESSES);
        } catch (exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_SAP_SynchIntegrazioni', 'UnfreezeBP - inserisciIndirizzi', logContext, JSON.serialize(response) + 'EXCEPTION --> ' + e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            Database.rollback(sp);
            return null;
        }

        Account Business_Partner = new Account(AQP_Business_Partner__c = response.BUT000_BUSINESS_PARTNER);

        String rt;
        if (response.BUT000_BPKIND == 'Z010') {
            rt = 'AQP_Privato';
        } else if ((response.BUT000_BPKIND == 'Z011') || (response.BUT000_BPKIND == 'Z012') || (response.BUT000_BPKIND == 'Z014') || (response.BUT000_BPKIND == 'Z099')) {
            rt = 'AQP_Impresa';
        } else if ((response.BUT000_BPKIND == 'Z006') || (response.BUT000_BPKIND == 'Z007') || (response.BUT000_BPKIND == 'Z008') || (response.BUT000_BPKIND == 'Z009')) {
            rt = 'AQP_Condominio';
        } else if ((response.BUT000_BPKIND == 'Z001') || (response.BUT000_BPKIND == 'Z002') || (response.BUT000_BPKIND == 'Z003') || (response.BUT000_BPKIND == 'Z004') || (response.BUT000_BPKIND == 'Z005') || (response.BUT000_BPKIND == 'Z013')) {
            rt = 'AQP_PA';
        } else {
            rt = 'AQP_Impresa';
        }
        Business_Partner.recordTypeId = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = :rt LIMIT 1].Id;

        Business_Partner.Name = response.BUT000_NAME_ORG1 + ' ' + response.BUT000_NAME_FIRST + ' ' + response.BUT000_NAME_LAST;
        Business_Partner.AQP_SkipTech__c = true;
        if (String.isNotBlank(response.BUT000_XSEXU)) {
            Business_Partner.AQP_Sesso__c = '';
        } else if (String.isNotBlank(response.BUT000_XSEXM)) {
            Business_Partner.AQP_Sesso__c = 'M';
        } else {
            Business_Partner.AQP_Sesso__c = 'F';
        }

        if (String.isNotBlank(response.EKUN_BUPINFOREL)) {
            AQP_Rilascio_Info__mdt privacyMap = AQP_Rilascio_Info__mdt.getInstance(response.EKUN_BUPINFOREL);
            if (privacyMap != null) {
                Business_Partner.AQP_Consenso_Qualit__c = privacyMap.AQP_Qualita__c == 'S' ? true : false;
                Business_Partner.AQP_Consenso_Promo__c = privacyMap.AQP_Comunicazione__c == 'S' ? true : false;
                Business_Partner.AQP_Consenso_Dati_Sensibili__c = privacyMap.AQP_Societa_terzi__c == 'S' ? true : false;
            }
        }
        Business_Partner.AQP_Cognome__c = response.BUT000_NAME_LAST;
        Business_Partner.AQP_Nome__c = response.BUT000_NAME_FIRST;
        Business_Partner.AQP_Nome_Gruppo_1_SAP__c = response.BUT000_NAME_GRP1;
        Business_Partner.AQP_Nome_Gruppo_2_SAP__c = response.BUT000_NAME_GRP2;
        Business_Partner.AQP_Ragione_Sociale__c = response.BUT000_NAME_ORG1;
        Business_Partner.AQP_Ragione_Sociale_2__c = response.BUT000_NAME_ORG2;
        Business_Partner.AQP_Luogo_di_nascita__c = response.BUT000_BIRTH_PLACE;
        Business_Partner.AQP_Cittadinanza__c = response.BUT000_NATIO;
        Business_Partner.AQP_Stato_Civile__c = response.BUT000_MARST;
        Business_Partner.AQP_Desc_Tipologia_Cliente__c = response.TB004_BPKINDT;
        Business_Partner.AQP_Codice_Fiscale__c = response.DFKKBPTAXNUM_COD_FISCALE;
        Business_Partner.AQP_Partita_IVA__c = response.DFKKBPTAXNUM_PARTITA_IVA;
        Business_Partner.AQP_Tipo_di_tassa__c = response.DFKKBPTAXNUM_TAXTYPE;
        Business_Partner.AQP_Cliente_VIP__c = response.EKUN_VIP == 'X' ? true : false;
        Business_Partner.AQP_Classe_Contabile_BP__c = response.EKUN_KTOKLASSE;
        Business_Partner.AQP_Descr_Classe_Contabile_BP__c = response.EKUN_KTOTX;
        Business_Partner.AQP_Raggruppamento_BP__c = response.BUT050_RELTYP;
        Business_Partner.AQP_Tipo_Registro__c = response.BUT0ID_TYPE;
        Business_Partner.AQP_Numero_Identificativo_Iscrizione_Di__c = response.BUT0ID_INSTITUTE;
        Business_Partner.AQP_Numero_Identificativo_Iscrizione__c = response.BUT0ID_IDNUMBER;
        Business_Partner.AQP_Id_Tipo_Registro__c = response.TB039B_DESCR_TIPO_ID;
        Business_Partner.AQP_FlagMorosita__c = response.FLAG_MOROSITA == 'S' ? true : false;
        Business_Partner.AQP_Flag_Fornitore__c = response.FLAG_FORNITORE == 'S' ? true : false;
        Business_Partner.vlocity_cmt__PremisesId__c = indSFDCMap.get(response.BUT021_FS_ADDRNUMBER);
        Business_Partner.AQP_CL_modello__c = response.EKUND_MASTER_KUN;
        Business_Partner.AQP_Appoggio_Bancario__c = response.TIBAN_IBAN;
        Business_Partner.AQP_Cod_Forma_Giuridica__c = response.BUT000_LEGAL_ENTY;
        Business_Partner.AQP_Forma_giuridica__c = response.LEGAL_ENTY_DESC;
        Business_Partner.AQP_Regime_IVA__c = response.KNVI_TAXKD;

        try {
            upsert Business_Partner AQP_Business_Partner__c;
            System.debug('BP Inserito');
        } catch (exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_SAP_SynchIntegrazioni', 'UnfreezeBP - upsertBP', logContext, JSON.serialize(response) + 'EXCEPTION --> ' + e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            Database.rollback(sp);
            return null;
        }

        Business_Partner = [SELECT Id, AQP_Business_Partner__c FROM Account WHERE Id = :Business_Partner.Id LIMIT 1];
        try {
            inserisciConti_Contrattuali(response.Conti_Contrattuali, Business_Partner.Id, indSFDCMap);
        } catch (exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_SAP_SynchIntegrazioni', 'UnfreezeBP - inserisciConti_Contrattuali', logContext, JSON.serialize(response) + 'EXCEPTION --> ' + e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            Database.rollback(sp);
            return null;
        }

        return Business_Partner.Id;
    }

    public static void inserisciConti_Contrattuali(List<Conti_Contrattuali> caSapList, Id idOfBP, Map<String, ID> premiseOnSfdcMap) {
        List<Account> caToUpsert = new List<Account>();
        for (Conti_Contrattuali sapCA : caSapList) {
            Account ca = new Account(
                ParentId = idOfBP,
                AQP_Conto_Contrattuale__c = sapCA.FKKVKP_VKONT,
                AQP_IBAN_Uscita__c = sapCA.FKKVKP_ABVTY,
                AQP_Modalit_Pagamento_Uscita__c = sapCA.FKKVKP_AZAWE,
                AQP_Beneficiario_Alternativo_Pagamento__c = sapCA.FKKVKP_ABWRA,
                AQP_Esecutore_Alternativo_Pagamento__c = sapCA.FKKVKP_ABWRE,
                vlocity_cmt__PremisesId__c = premiseOnSfdcMap.get(sapCA.FKKVKP_ADRNB),
                AQP_IBAN_Entrata__c = sapCA.FKKVKP_EBVTY,
                AQP_Modalit_Pagamento_Entrata__c = sapCA.FKKVKP_EZAWE,
                AQP_Chiave_Interessi__c = sapCA.FKKVKP_IKEY,
                AQP_Carat_Determina_Conti__c = sapCA.FKKVKP_KOFIZ_SD,
                AQP_Classe_conto__c = sapCA.FKKVKP_KTOKL,
                AQP_Procedura_Sollecito__c = sapCA.FKKVKP_MAHNV,
                AQP_Mandante__c = sapCA.FKKVKP_MANDT,
                AQP_Raggrupp_Sollecciti__c = sapCA.FKKVKP_MGRUP,
                AQP_Modalit_Racapito_Bolletta__c = sapCA.FKKVKP_SENDCONTROL_RH,
                AQP_Cat_Compens_Regist_Pareggio__c = sapCA.FKKVKP_VERTYP,
                Name = sapCA.FKKVKP_VKONT,
                AQP_Condizioni_Pagamento__c = sapCA.FKKVKP_ZAHLKOND,
                AQP_Codice_RID__c = sapCA.FKKVKP_ZZCODRID,
                AQP_Bonus_Idrico__c = sapCA.FKKVKP_ZZCOMPONENTI,
                AQP_Bonus_Idrico_Inizio__c = sapCA.FKKVKP_ZZFINE_AGEV,
                AQP_Bonus_Idrico_Fine__c = sapCA.FKKVKP_ZZINIZIO_AGEV,
                AQP_CIG__c = sapCA.FKKVKP_ZZCIG,
                AQP_CUP__c = sapCA.FKKVKP_ZZCUP,
                AQP_Data_Attivazione_FEPA__c = sapCA.FKKVKP_IPA_BEGDA,
                AQP_Codice_Univoco_PA__c = sapCA.FKKVKP_IPA_CODE,
                AQP_Codice_Univoco_Privati_B2B__c = sapCA.FKKVKP_IPA_CODE_LONG,
                //ca.AQP_Blocco_Sollecito__c = sapCA.MANSP,
                AQP_Blocco_Sollecito__c = sapCA.TFK047S_MANSP,
                AQP_Desc_Blocco_Sollecito__c = sapCA.TFK047ST_MANSP_STEXT,
                AQP_Fattura_Divergente__c = premiseOnSfdcMap.get(sapCA.FKKVKP_ADRRH),
                AQP_Dest_Alternativo__c = premiseOnSfdcMap.get(sapCA.FKKVKP_ADRMA),
                AQP_Def_Conto_Contr__c = sapCA.FKKVKP_VKBEZ
            );
            caToUpsert.add(ca);
        }
        //Upsert dei CA (terza dml)
        system.debug('INDIRIZZI : ' + JSON.serialize(premiseOnSfdcMap));
        system.debug('CA : ' + JSON.serialize(caToUpsert));
        upsert caToUpsert AQP_Conto_Contrattuale__c;
        System.debug('CA Inseriti');
    }

    public static Map<String, Id> inserisciIndirizzi(List<ADDRESSES> indirizzi) {
        List<String> ADRNRList = new List<String>();
        List<vlocity_cmt__Premises__c> premisesList = new List<vlocity_cmt__Premises__c>();
        for (ADDRESSES ind : indirizzi) {
            //[START MOD 16/02/2024] @Author:do.migliaccio@almaviva.it @Description: Compila nome premise
            String concatName = ind.ADRC_STREET + ' ' + ind.ADRC_HOUSE_NUM1 + ' ' + ind.ADRC_CITY1 + ' ' + ind.ADRC_REGION + ' ' + ind.ADRC_POST_CODE1 + ' ' + ind.ADRC_COUNTRY;
            String namePremise = (concatName.length() > 80) ? concatName.substring(0, 80) : concatName;
            //[END MOD 16/02/2024] @Author:do.migliaccio@almaviva.it @Description: Compila nome premise

            vlocity_cmt__Premises__c address = new vlocity_cmt__Premises__c(Name = namePremise, vlocity_cmt__PremisesIdentifier__c = ind.ADRC_ADDRNUMBER, AQP_ADDRNUMBER__c = ind.ADRC_ADDRNUMBER, vlocity_cmt__StreetAddress__c = ind.ADRC_STREET, AQP_Presso_c_o__c = ind.ADRC_NAME_CO, vlocity_cmt__AlternateStreetAddress__c = ind.ADRC_STR_SUPPL1, vlocity_cmt__Address1__c = ind.ADRC_STR_SUPPL2, vlocity_cmt__Address2__c = ind.ADRC_STR_SUPPL3, vlocity_cmt__Country__c = ind.ADRC_COUNTRY, vlocity_cmt__City__c = ind.ADRC_CITY1, AQP_Frazione__c = ind.ADRC_CITY2, vlocity_cmt__PostalCode__c = ind.ADRC_POST_CODE1, vlocity_cmt__State__c = ind.ADRC_REGION, vlocity_cmt__UnitNumber__c = ind.ADRC_HOUSE_NUM1, vlocity_cmt__Floor__c = ind.ADRC_HOUSE_NUM2, AQP_Casella_Postale__c = ind.ADRC_PO_BOX, AQP_Email__c = ind.ADR6_SMTP_ADDR, AQP_Phone__c = ind.ADR2_TEL_NUMBER, AQP_MobilePhone__c = ind.ADR2_CELL_NUMBER, AQP_Fax__c = ind.ADR2_FAX_NUMBER, AQP_Ind_Standard__c = ind.BUT021_FS_IND_STANDARD, AQP_Ind_Postale__c = ind.BUT021_FS_IND_POSTALE, AQP_Ind_di_Consegna__c = ind.BUT021_FS_IND_DI_CONS, AQP_Ind_Assegni__c = ind.BUT021_FS_IND_ASSEGNI, AQP_Mod_Comunicaz_Std__c = ind.ADRC_DEFLT_COMM, AQP_Osservazioni__c = ind.ADRC_REMARK);
            premisesList.add(address);
            ADRNRList.add(ind.ADRC_ADDRNUMBER);
        }
        if (!premisesList.isEmpty()) {
            //UPSERT DEGLI INDIRIZZI (prima dml)
            upsert premisesList vlocity_cmt__PremisesIdentifier__c;
            System.debug('Indirizzi Inseriti');
        }

        List<vlocity_cmt__Premises__c> premInSfdc = [SELECT id, vlocity_cmt__PremisesIdentifier__c FROM vlocity_cmt__Premises__c WHERE vlocity_cmt__PremisesIdentifier__c IN :ADRNRList];
        Map<String, ID> premiseOnSfdcMap = new Map<String, ID>();
        for (vlocity_cmt__Premises__c prem : premInSfdc) {
            premiseOnSfdcMap.put(prem.vlocity_cmt__PremisesIdentifier__c, prem.Id);
        }
        return premiseOnSfdcMap;
    }

    //[START MOD 08/01/2024] @Author:do.migliaccio@almaviva.it @Description: metodo auraenabled per chiamare unfreeze
    @AuraEnabled
    public static String callGetUnfreezeBP(String cfpiva) {
        getUnfreezeBPResponse response = new getUnfreezeBPResponse();
        response = AQP_SAP_SynchIntegrazioni.getUnfreezeBusinessPartner(cfpiva); //LDRAGO mod per chiamare diretto l'unfreeze con dato fiscale anziché record Account
        system.debug('callGetUnfreezeBP - response: ' + response);
        system.debug('callGetUnfreezeBP - response.Status_Message: ' + response.Status_Message);
        return response.Status_Message;
    }
    //[END MOD 08/01/2024] @Author:do.migliaccio@almaviva.it @Description: metodo auraenabled per chiamare unfreeze

    public class getUnfreezeBPResponse {
        public String Status_Code { get; set; }
        public String Status_Message { get; set; }
        public String BUT000_BUSINESS_PARTNER { get; set; }
        public String BUT000_NAME_LAST { get; set; }
        public String BUT000_NAME_FIRST { get; set; }
        public String BUT000_NAME_ORG1 { get; set; }
        public String BUT000_NAME_ORG2 { get; set; }
        public String DFKKBPTAXNUM_COD_FISCALE { get; set; }
        public String DFKKBPTAXNUM_PARTITA_IVA { get; set; }
        public String DFKKBPTAXNUM_TAXTYPE { get; set; }
        public String DFKKBPTAXNUM_TAXKD { get; set; } //Mapping?
        public String EKUN_KTOKLASSE { get; set; }
        public String BUT000_NAME_GRP1 { get; set; }
        public String BUT000_NAME_GRP2 { get; set; }
        public String BUT000_BIRTHDATE { get; set; }
        public String BUT000_BIRTH_PLACE { get; set; }
        public String BUT000_NATIO { get; set; }
        public String BUT000_DESCR_MARR_ST { get; set; } //Mapping?
        public String BUT000_MARST { get; set; }
        public String BUT000_XSEXU { get; set; }
        public String BUT000_XSEXM { get; set; }
        public String BUT000_XSEXF { get; set; }
        public String BUT000_BPKIND { get; set; }
        public String BUT000_DESCR_BPKIND { get; set; } //Mapping?
        public String TB004_BPKINDT { get; set; }
        public String EKUN_VIP { get; set; }
        public String EKUN_BUPINFOREL { get; set; }
        public String EKUN_KTOTX { get; set; }
        public String BUT050_RELTYP { get; set; }
        public String BUT0ID_TYPE { get; set; }
        public String BUT0ID_INSTITUTE { get; set; }
        public String BUT0ID_IDNUMBER { get; set; }
        public String TB039B_DESCR_TIPO_ID { get; set; }
        public String FLAG_MOROSITA { get; set; }
        public String FLAG_FORNITORE { get; set; }
        public String EKUND_MASTER_KUN { get; set; }
        public String TIBAN_IBAN { get; set; }
        public String BUT000_LEGAL_ENTY { get; set; }
        // public String TB019_LEGAL_ENTY_DESC { get; set; }
        public String LEGAL_ENTY_DESC { get; set; }
        public String BUT021_FS_ADDRNUMBER { get; set; }
        public String KNVI_TAXKD { get; set; }
        public List<Conti_Contrattuali> Conti_Contrattuali { get; set; }
        public List<ADDRESSES> ADDRESSES { get; set; }
    }

    public class Conti_Contrattuali {
        public String FKKVKP_VKONT { get; set; }
        public String FKKVKP_EZAWE { get; set; }
        public String FKKVKP_ZZCOMPONENTI { get; set; }
        public Date FKKVKP_ZZFINE_AGEV { get; set; }
        public Date FKKVKP_ZZINIZIO_AGEV { get; set; }
        public String MANSP { get; set; }
        public String TFK047S_MANSP { get; set; }
        public String TFK047ST_MANSP_STEXT { get; set; }
        public String FKKVKP_ABVTY { get; set; }
        public String FKKVKP_AZAWE { get; set; }
        public String FKKVKP_ABWRA { get; set; }
        public String FKKVKP_ABWRE { get; set; }
        public String FKKVKP_AUSGRUP_IN { get; set; }
        public String FKKVKP_EBVTY { get; set; }
        public String FKKVKP_IKEY { get; set; }
        public String FKKVKP_KOFIZ_SD { get; set; }
        public String FKKVKP_KTOKL { get; set; }
        public String FKKVKP_MAHNV { get; set; }
        public String FKKVKP_MANDT { get; set; }
        public String FKKVKP_MGRUP { get; set; }
        public String FKKVKP_SENDCONTROL_RH { get; set; }
        public String FKKVKP_VERTYP { get; set; }
        public String FKKVKP_ZAHLKOND { get; set; }
        public String FKKVKP_ZZCODRID { get; set; }
        public String FKKVKP_ZZCIG { get; set; }
        public String FKKVKP_ZZCUP { get; set; }
        public Date FKKVKP_IPA_BEGDA { get; set; }
        public String FKKVKP_IPA_CODE { get; set; }
        public String FKKVKP_IPA_CODE_LONG { get; set; }
        public String FKKVKP_VKBEZ { get; set; }
        public String FKKVKP_ADRNB { get; set; }
        public String FKKVKP_ADRRH { get; set; }
        public String FKKVKP_ADRMA { get; set; }
        public String FKKVKP_GPART { get; set; }
    }

    public class ADDRESSES {
        public String ADRC_ADDRNUMBER { get; set; }
        public String ADRC_STREET { get; set; }
        public String ADRC_NAME_CO { get; set; }
        public String ADRC_STR_SUPPL1 { get; set; }
        public String ADRC_STR_SUPPL2 { get; set; }
        public String ADRC_STR_SUPPL3 { get; set; }
        public String ADRC_COUNTRY { get; set; }
        public String ADRC_CITY1 { get; set; }
        public String ADRC_CITY2 { get; set; }
        public String ADRC_POST_CODE1 { get; set; }
        public String ADRC_REGION { get; set; }
        public String ADRC_HOUSE_NUM1 { get; set; }
        public String ADRC_HOUSE_NUM2 { get; set; }
        public String ADRC_PO_BOX { get; set; }
        public String ADR6_SMTP_ADDR { get; set; }
        public String ADR2_TEL_NUMBER { get; set; }
        public String ADR2_CELL_NUMBER { get; set; }
        public String ADR2_FAX_NUMBER { get; set; }
        public String ADRC_DEFLT_COMM { get; set; }
        public String ADRC_REMARK { get; set; }
        public String BUT021_FS_IND_STANDARD { get; set; }
        public String BUT021_FS_IND_POSTALE { get; set; }
        public String BUT021_FS_IND_DI_CONS { get; set; }
        public String BUT021_FS_IND_ASSEGNI { get; set; }
    }
}