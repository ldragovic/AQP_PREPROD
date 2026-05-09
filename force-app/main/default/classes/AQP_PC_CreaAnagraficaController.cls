public without sharing class AQP_PC_CreaAnagraficaController {
    public class oggettiAnagrafiche {
        @AuraEnabled
        public User userPortale { get; set; }
        @AuraEnabled
        public Contact contactPortale { get; set; }
        @AuraEnabled
        public List<Account> bpPortale { get; set; }
    }

    @AuraEnabled
    public static oggettiAnagrafiche getAllCustomerObjects() {
        try {
            oggettiAnagrafiche objLIst = new oggettiAnagrafiche();

            List<User> userList = [SELECT Id, FirstName, lastName, ContactId, AccountId FROM USER WHERE Id = :UserInfo.getUserId() LIMIT 1];
            if (!userList.isEmpty()) {
                User currentUser = userList[0];
                objLIst.userPortale = currentUser;

                if (currentUser.ContactId != null) {
                    List<Contact> contactList = [
                        SELECT
                            Id,
                            FirstName,
                            LastName,
                            AQP_Sesso__c,
                            AQP_CF_dell_account__c,
                            AQP_Data_di_nascita__c,
                            AQP_Luogo_di_nascita__c,
                            AQP_Provincia_di_nascita__c,
                            Phone,
                            Email,
                            MobilePhone,
                            AQP_Ragione_Sociale__c,
                            AQP_Partita_IVA__c,
                            MailingStreet,
                            MailingCity,
                            MailingCountry,
                            MailingPostalCode,
                            MailingState,
                            AQP_Key_WEB__c
                        FROM Contact
                        WHERE Id = :currentUser.ContactId
                        LIMIT 1
                    ];

                    if (!contactList.isEmpty()) {
                        objLIst.contactPortale = contactList[0];
                    }
                }

                if (currentUser.AccountId != null) {
                    List<Account> accountBpList = [
                        SELECT
                            Id,
                            AQP_Nome__c,
                            AQP_Cognome__c,
                            AQP_Codice_Fiscale__c,
                            AQP_Sesso__c,
                            AQP_Data_di_nascita__c,
                            AQP_Luogo_di_nascita__c,
                            AQP_Telefono__c,
                            AQP_Email__c,
                            AQP_Cellulare__c,
                            AQP_Ragione_Sociale__c,
                            AQP_Partita_IVA__c,
                            vlocity_cmt__PremisesId__r.Name,
                            vlocity_cmt__PremisesId__c,
                            AQP_Provincia_impianto__c
                        FROM Account
                        WHERE Id = :currentUser.AccountId
                        LIMIT 1
                    ];
                    if (!accountBpList.isEmpty()) {
                        objLIst.bpPortale = accountBpList;
                    }
                }
            }

            return objList;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static Account createBP(String bpDataJson, String draftBpId) {
        try {
            System.debug('Dati in ingresso: ' + JSON.serializePretty(bpDataJson));

            Id recordTypeAccountBozza = Schema.getGlobalDescribe().get('Account').getDescribe().getRecordTypeInfosByDeveloperName().get('AQP_Account_Bozza').getRecordTypeId();
            Map<String, Object> bpDataMap = (Map<String, Object>) JSON.deserializeUntyped(bpDataJson);
            //CREO IL PREMISE
            vlocity_cmt__Premises__c indirizzoPrem = buildPremise(
                (String) bpDataMap.get('IndirizzoResidenzaStreet'),
                (String) bpDataMap.get('IndirizzoResidenzaCity'),
                (String) bpDataMap.get('IndirizzoResidenzaCountry'),
                (String) bpDataMap.get('IndirizzoResidenzaPostalCode'),
                (String) bpDataMap.get('IndirizzoResidenzaProvince'),
                (String) bpDataMap.get('residenzaFrazione'),
                (String) bpDataMap.get('residenzaCivico'),
                'res'
            );

            Account bpAccount = new Account();
            bpAccount.RecordTypeId = recordTypeAccountBozza;
            bpAccount.AQP_Nome__c = (String) bpDataMap.get('nomeBP');
            bpAccount.AQP_Cognome__c = (String) bpDataMap.get('cognomeBP');
            bpAccount.Name = resolveBusinessPartnerName(bpDataMap);
            String bpFiscalCode = (String) bpDataMap.get('cfBP');
            AQP_AssociaBPController.FiscalCodeDecodedData decodedFiscalCodeData = AQP_AssociaBPController.decodeFiscalCodePersonalDataInternal(bpFiscalCode);
            bpAccount.AQP_Codice_Fiscale__c = bpFiscalCode;
            // Data Richiesta: 20260409 - 20260409_Dettaglio_ISSUE_09042026.md - Item 64
            // Per PA il frontend invia cfPivaBP (campo unificato CF/P.IVA); per gli altri profili manteniamo il comportamento precedente
            String cfPivaBP = (String) bpDataMap.get('cfPivaBP');
            bpAccount.AQP_Codice_Fiscale_P_iva__c = !String.isBlank(cfPivaBP) ? cfPivaBP : (String.isBlank(bpFiscalCode) ? (String) bpDataMap.get('pivaBP') : bpFiscalCode);

            String gender = (String) bpDataMap.get('sessoBP');
            if (String.isBlank(gender) && decodedFiscalCodeData != null) {
                gender = decodedFiscalCodeData.gender;
            }
            bpAccount.AQP_Sesso__c = gender;

            String dataNascitaStr = (String) bpDataMap.get('dataNascitaBP');
            if (String.isBlank(dataNascitaStr) && decodedFiscalCodeData != null) {
                dataNascitaStr = decodedFiscalCodeData.birthDate;
            }

            if (!String.isBlank(dataNascitaStr)) {
                dataNascitaStr = dataNascitaStr.trim();
                bpAccount.AQP_Data_di_nascita__c = Date.valueOf(dataNascitaStr);
            }

            String birthPlace = (String) bpDataMap.get('luogoNascitaBP');
            if (String.isBlank(birthPlace) && decodedFiscalCodeData != null) {
                birthPlace = decodedFiscalCodeData.birthPlace;
            }
            bpAccount.AQP_Luogo_di_nascita__c = toCapitalCase(birthPlace);
            bpAccount.AQP_Telefono__c = (String) bpDataMap.get('telefonoBP');
            bpAccount.AQP_Email__c = (String) bpDataMap.get('emailBP');
            bpAccount.AQP_Cellulare__c = (String) bpDataMap.get('cellulareBP');
            bpAccount.AQP_Ragione_Sociale__c = (String) bpDataMap.get('ragioneSocialeBP');
            // Data Richiesta: 20260409 - 20260409_Dettaglio_ISSUE_09042026.md - Item 64
            // Per PA cfPivaBP contiene il valore unificato CF/P.IVA
            bpAccount.AQP_Partita_IVA__c = !String.isBlank(cfPivaBP) ? cfPivaBP : (String) bpDataMap.get('pivaBP');
            bpAccount.AQP_Tipo_Registro__c = (String) bpDataMap.get('tipoRegistroREA');
            bpAccount.AQP_Numero_Identificativo_Iscrizione__c = (String) bpDataMap.get('numeroIscrizione');
            bpAccount.AQP_Forma_giuridica__c = (String) bpDataMap.get('formaGiuridica');
            bpAccount.AQP_Provincia_Impianto__c = (String) bpDataMap.get('provinciaImpianto');
            bpAccount.AQP_SkipTech__c = true;
            String tipoAccount = (String) bpDataMap?.get('tipologiaAccount');
            // Data Richiesta: 20260409 - 20260409_Dettaglio_ISSUE_09042026.md - Item 64
            // CLM01 solo per Privato, CLM02 solo per PA; per gli altri profili dipende dalla picklist ivaInUso
            String defaultIvaInUso = 'PA'.equalsIgnoreCase(tipoAccount) ? 'CLM02' : 'CLM01';
            bpAccount.AQP_IVA_in_uso__c = defaultString((String) bpDataMap.get('ivaInUso'), defaultIvaInUso);
            bpAccount.AQP_Regime_IVA__c = mapIvaRegime(bpAccount.AQP_IVA_in_uso__c);
            applyBpProfileFields(bpAccount, tipoAccount);
            applyResidenceAddressFields(bpAccount, bpDataMap);
            applyBillingAddressFields(
                bpAccount,
                isBillingDifferent(bpDataMap) ? mapFromBillingAddress(bpDataMap) : mapFromResidenceAddress(bpDataMap)
            );
            if (!String.isEmpty(tipoAccount)) {
                if (tipoAccount.equalsIgnoreCase('PRIVATO')) {
                    bpAccount.AQP_Record_Type_Bozza__c = 'AQP_Privato';
                } else if (tipoAccount.equalsIgnoreCase('CONDOMINIO')) {
                    bpAccount.AQP_Record_Type_Bozza__c = 'AQP_Condominio';
                } else if (tipoAccount.equalsIgnoreCase('PA')) {
                    bpAccount.AQP_Record_Type_Bozza__c = 'AQP_PA';
                } else if (tipoAccount.equalsIgnoreCase('IMPRESA')) {
                    bpAccount.AQP_Record_Type_Bozza__c = 'AQP_Impresa';
                }
            }

            if (String.isEmpty(draftBpId)) {
                // Data Richiesta: 20260429 - Rework NuovoAllaccio condominio: per gli amministratori di
                // condominio, prima di invocare il WS di creazione BP, verifichiamo l'eventuale presenza in
                // anagrafica di un BP gia' censito con i medesimi dati fiscali (CF/P.IVA inseriti manualmente
                // dall'utente nel form). In caso di match esistente non procediamo con la creazione e
                // ritorniamo un messaggio warning all'LWC, in coerenza con la logica gia' presente per i
                // profili Privato in AQP_AssociaBPController.requestBPCreation.
                if (!String.isBlank(tipoAccount) && tipoAccount.equalsIgnoreCase('CONDOMINIO')) {
                    String fiscalIdentifier = !String.isBlank(cfPivaBP) ? cfPivaBP : (String.isBlank(bpFiscalCode) ? (String) bpDataMap.get('pivaBP') : bpFiscalCode);
                    if (!String.isBlank(fiscalIdentifier)) {
                        String normalizedFiscalIdentifier = fiscalIdentifier.trim().toUpperCase();
                        List<Account> existingBps = [
                            SELECT Id
                            FROM Account
                            WHERE AQP_Partita_IVA__c = :normalizedFiscalIdentifier OR AQP_Codice_Fiscale__c = :normalizedFiscalIdentifier OR AQP_Codice_Fiscale_P_iva__c = :normalizedFiscalIdentifier
                            LIMIT 1
                        ];
                        if (!existingBps.isEmpty()) {
                            AuraHandledException duplicateBpException = new AuraHandledException('Esiste già in anagrafica un cliente con questi dati fiscali. Procedi con l\'associazione');
                            duplicateBpException.setMessage('Esiste già in anagrafica un cliente con questi dati fiscali. Procedi con l\'associazione');
                            throw duplicateBpException;
                        }
                    }
                }

                //GESTIONE ADMIN
                Map<String, Object> params = new Map<String, Object>();
                params.put('account', bpAccount);
                params.put('premise', indirizzoPrem);
                Map<String, Object> resp = AQP_PC_AdminOperationsClient.call('insert_account_with_premise', params);
                System.debug('RESPONSE CALLOUT : ' + JSON.serializePretty(resp));
                Map<String, Object> dataResp = (Map<String, Object>) resp.get('data');
                System.debug('RESPONSE CALLOUT : ' + JSON.serializePretty(dataResp));
                String createdAccountId = (String) dataResp.get('accountId');
                bpAccount.Id = createdAccountId;
                // Propagate created premise id to CA flow when billing address equals residence.
                bpAccount.vlocity_cmt__PremisesId__c = (String) dataResp.get('premiseId');

                //PROVA CHIAMATA
                //callSapCreateBP(bpDataMap); NON VA FATTA PERCHE SI USA SOLO SULLA VOLTURA CON CASE BOZZA
            } else {
                bpAccount.Id = draftBpId;
                Map<String, Object> params = new Map<String, Object>();
                params.put('account', bpAccount);
                params.put('premise', indirizzoPrem);
                Map<String, Object> resp = AQP_PC_AdminOperationsClient.call('update_account_with_premise', params);
                System.debug('RESPONSE CALLOUT : ' + JSON.serializePretty(resp));
                Map<String, Object> dataResp = (Map<String, Object>) resp.get('data');
                if (dataResp != null && !String.isBlank((String) dataResp.get('premiseId'))) {
                    bpAccount.vlocity_cmt__PremisesId__c = (String) dataResp.get('premiseId');
                }
            }

            return bpAccount;
        } catch (AuraHandledException ahe) {
            // Data Richiesta: 20260429 - Rework NuovoAllaccio condominio: propaghiamo le AuraHandledException
            // (es. messaggio di duplicato BP per condominio) cosi' che il client LWC possa mostrare il
            // messaggio user-friendly come toast warning, invece di vedere un generico null/errore tecnico.
            throw ahe;
        } catch (Exception e) {
            System.debug('EXXE : ' + e.getMessage() + ' errore alla linea: ' + e.getLineNumber());
            return null;
        }
    }

    @AuraEnabled
    public static Account createCa(String caDataJson, String draftCaId, String bpAccountJson) {
        try {
            System.debug('Dati in ingresso: ' + JSON.serializePretty(caDataJson));
            Id recordTypeAccountBozza = Schema.getGlobalDescribe().get('Account').getDescribe().getRecordTypeInfosByDeveloperName().get('AQP_Account_Bozza').getRecordTypeId();
            Id recordTypeAccountBilling = Schema.getGlobalDescribe().get('Account').getDescribe().getRecordTypeInfosByDeveloperName().get('Billing').getRecordTypeId();

            Map<String, Object> caDataMap = (Map<String, Object>) JSON.deserializeUntyped(caDataJson);

            vlocity_cmt__Premises__c indirizzoPrem = buildPremise(
                (String) caDataMap.get('IndirizzoFatturazioneStreet'),
                (String) caDataMap.get('IndirizzoFatturazioneCity'),
                (String) caDataMap.get('IndirizzoFatturazioneCountry'),
                (String) caDataMap.get('IndirizzoFatturazionePostalCode'),
                (String) caDataMap.get('IndirizzoFatturazioneProvince'),
                (String) caDataMap.get('fatturazioneFrazione'),
                (String) caDataMap.get('fatturazioneCivico'),
                'fatt'
            );

            System.debug('BPACCOUNTJSON: ' + bpAccountJson);
            Map<String, Object> bpDataMap = (Map<String, Object>) JSON.deserializeUntyped(bpAccountJson);
            caDataMap.put('BpCode', bpDataMap.get('AQP_Business_Partner__c'));

            Account caAccount = new Account();

            //FIX RECORD TYPE ACCOUNT BOZZA - BILLING
            caAccount.RecordTypeId = caDataMap.containsKey('isVoltura') && (Boolean) caDataMap.get('isVoltura') == true ? recordTypeAccountBozza : recordTypeAccountBilling;
            //FIX RECORD TYPE ACCOUNT BOZZA - BILLING
            caAccount.AQP_CL_modello__c = (String) caDataMap.get('ivaInUso');
            caAccount.Name = resolveBillingAccountName(bpDataMap);
            caAccount.AQP_Nome__c = (String) bpDataMap.get('AQP_Nome__c');
            caAccount.AQP_Cognome__c = (String) bpDataMap.get('AQP_Cognome__c');
            caAccount.AQP_Ragione_Sociale__c = (String) bpDataMap.get('AQP_Ragione_Sociale__c');
            caAccount.AQP_Codice_Univoco_Privati_B2B__c = (String) caDataMap.get('ipaB2B');
            caAccount.AQP_Codice_Univoco_PA__c = (String) caDataMap.get('ipaB2G');
            caAccount.AQP_CIG__c = (String) caDataMap.get('cig');
            caAccount.AQP_CUP__c = (String) caDataMap.get('cup');
            caAccount.AQP_Numero_Determina__c = (String) caDataMap.get('numeroDetermina');
            String dataDetermina = (String) caDataMap.get('dataDetermina');
            if (!String.isBlank(dataDetermina)) {
                caAccount.AQP_Data_Determina__c = Date.valueOf(dataDetermina);
            }
            caAccount.AQP_Record_Type_Bozza__c = 'Billing';
            caAccount.ParentId = (String) bpDataMap.get('Id');
            caAccount.AQP_Provincia_impianto__c = defaultString((String) caDataMap.get('provinciaImpianto'), (String) bpDataMap.get('AQP_Provincia_Impianto__c'));
            caAccount.AQP_SkipTech__c = true;
            applyBillingAddressFields(caAccount, mapFromBillingAddress(caDataMap));
            String bpPremiseId = resolveBpPremiseId(bpDataMap);
            String isResidenzaDiversoFatturazione = stringValue(caDataMap.get('residenzaDiversoFatturazione'));
            Boolean useSameBpPremise = 'N'.equalsIgnoreCase(isResidenzaDiversoFatturazione) && !String.isBlank(bpPremiseId);
            if (useSameBpPremise) {
                caAccount.vlocity_cmt__PremisesId__c = bpPremiseId;
            }

            if (String.isEmpty(draftCaId)) {
                //FACCIO LA CHIAMATA A SAP PRIMA DI INSERIRE L'ACCOUNT

                Map<String, Object> params = new Map<String, Object>();
                params.put('account', caAccount);
                if (!useSameBpPremise) {
                    params.put('premise', indirizzoPrem);
                }

                //MOD PER IL CA ADRNUMBER
                if ('N'.equalsIgnoreCase(isResidenzaDiversoFatturazione)) {
                    String premiseId = bpPremiseId;
                    List<vlocity_cmt__Premises__c> premiseResidenza = [
                        SELECT Id, AQP_ADDRNUMBER__c
                        FROM vlocity_cmt__Premises__c
                        WHERE Id = :premiseId AND Id != NULL
                    ];

                    if (!premiseResidenza.isEmpty()) {
                        caDataMap.put('newCA_SAP_AddressSelectId', premiseResidenza[0].AQP_ADDRNUMBER__c);
                    }
                } else {
                    //LO OTTENGO DALL INSERT DEL CA CHE HA OBBLIGATORIO IL CIVICO
                }

                if (caDataMap.containsKey('isVoltura') && (Boolean) caDataMap.get('isVoltura') == true) {
                    //****************************CASO DRAFT CREA CA******************************************* */
                    Map<String, Object> resp = AQP_PC_AdminOperationsClient.call(useSameBpPremise ? 'insert_account' : 'insert_account_with_premise', params);
                    Map<String, Object> dataResp = (Map<String, Object>) resp.get('data');
                    System.debug('RESPONSE MAP: ' + JSON.serializePretty(dataResp));
                    //RECUPERO I DATI PER IL FRONT END
                    String createdAccountId = (String) dataResp.get('accountId');
                    caAccount.Id = createdAccountId;
                    if (!useSameBpPremise) {
                        String premiseId = (String) dataResp.get('premiseId');
                        caAccount.vlocity_cmt__PremisesId__c = resolvePremiseIdFromResponseOrDb(premiseId, createdAccountId);
                    }
                } else {
                    //****************************CASO SAP CREA CA******************************************* */
                    String sapResponse = callSapCreateCA(caDataMap);
                    if (sapResponse.containsIgnoreCase('ERR-') || sapResponse.containsIgnoreCase('Error')) {
                        return null;
                    } else {
                        caAccount.Name = sapResponse; // CODICE CA RICEVUTO DA SAP
                        caAccount.AQP_Conto_Contrattuale__c = sapResponse; // CODICE CA RICEVUTO DA SAP
                        Map<String, Object> resp = AQP_PC_AdminOperationsClient.call(useSameBpPremise ? 'insert_account' : 'insert_account_with_premise', params);
                        Map<String, Object> dataResp = (Map<String, Object>) resp.get('data');
                        System.debug('RESPONSE MAP: ' + JSON.serializePretty(dataResp));
                        //RECUPERO I DATI PER IL FRONT END
                        String createdAccountId = (String) dataResp.get('accountId');
                        caAccount.Id = createdAccountId;
                        if (!useSameBpPremise) {
                            String premiseId = (String) dataResp.get('premiseId');
                            caAccount.vlocity_cmt__PremisesId__c = resolvePremiseIdFromResponseOrDb(premiseId, createdAccountId);
                        }
                    }
                }
            } else {
                caAccount.Id = draftCaId;
                Map<String, Object> params = new Map<String, Object>();
                params.put('account', caAccount);
                if (!useSameBpPremise) {
                    params.put('premise', indirizzoPrem);
                }
                Map<String, Object> resp = AQP_PC_AdminOperationsClient.call(useSameBpPremise ? 'update_account' : 'update_account_with_premise', params);
                if (!useSameBpPremise) {
                    caAccount.vlocity_cmt__PremisesId__c = resolvePremiseIdFromResponseOrDb(null, draftCaId);
                }
            }

            if ((Boolean) caDataMap.get('isVoltura') == true) {
                try {
                    syncBusinessPartnerAfterCa(bpDataMap, caDataMap);
                } catch (Exception syncException) {
                    System.debug('Unable to sync BP after CA creation: ' + syncException.getMessage() + ' line: ' + syncException.getLineNumber());
                }
            }

            return caAccount;
        } catch (Exception e) {
            System.debug('EXXE : ' + e.getMessage() + ' errore alla linea: ' + e.getLineNumber());
            return null;
        }
    }

    private static void syncBusinessPartnerAfterCa(Map<String, Object> bpDataMap, Map<String, Object> caDataMap) {
        if (bpDataMap == null || String.isBlank((String) bpDataMap.get('Id'))) {
            return;
        }

        Account bpToUpdate = new Account(Id = (String) bpDataMap.get('Id'));
        bpToUpdate.AQP_SkipTech__c = true;
        bpToUpdate.AQP_IVA_in_uso__c = defaultString((String) caDataMap.get('ivaInUso'), (String) bpDataMap.get('AQP_IVA_in_uso__c'));
        bpToUpdate.AQP_Regime_IVA__c = mapIvaRegime(bpToUpdate.AQP_IVA_in_uso__c);
        applyBillingAddressFields(bpToUpdate, mapFromBillingAddress(caDataMap));
        update bpToUpdate;
    }

    private static String resolveBpPremiseId(Map<String, Object> bpDataMap) {
        if (bpDataMap == null) {
            return null;
        }

        String bpPremiseId = stringValue(bpDataMap.get('vlocity_cmt__PremisesId__c'));
        if (!String.isBlank(bpPremiseId)) {
            return bpPremiseId;
        }

        String bpId = stringValue(bpDataMap.get('Id'));
        if (String.isBlank(bpId)) {
            return null;
        }

        List<Account> bpList = [
            SELECT vlocity_cmt__PremisesId__c
            FROM Account
            WHERE Id = :bpId
            LIMIT 1
        ];
        return bpList.isEmpty() ? null : bpList[0].vlocity_cmt__PremisesId__c;
    }

    private static String resolvePremiseIdFromResponseOrDb(String premiseIdFromResponse, String accountId) {
        if (!String.isBlank(premiseIdFromResponse)) {
            return premiseIdFromResponse;
        }
        if (String.isBlank(accountId)) {
            return null;
        }

        List<Account> accountList = [
            SELECT vlocity_cmt__PremisesId__c
            FROM Account
            WHERE Id = :accountId
            LIMIT 1
        ];
        return accountList.isEmpty() ? null : accountList[0].vlocity_cmt__PremisesId__c;
    }

    private static vlocity_cmt__Premises__c buildPremise(
        String street,
        String city,
        String country,
        String postalCode,
        String state,
        String frazione,
        String civicNumber,
        String suffix
    ) {
        Map<String, String> countryMap = new Map<String, String>();
        Map<String, String> provinceMap = new Map<String, String>();
        for (AQP_Regioni_Estere__mdt metadataRecord : AQP_WizardAnagraficaController.getAllMetadata()) {
            countryMap.put(metadataRecord.Sigla_Paese__c, metadataRecord.Nome_Paese__c.toUpperCase());
            provinceMap.put(
                metadataRecord.Sigla_Paese__c + metadataRecord.Sigla_Regione__c,
                metadataRecord.Nome_Regione__c.toUpperCase()
            );
        }

        vlocity_cmt__Premises__c premise = new vlocity_cmt__Premises__c();
        premise.vlocity_cmt__StreetAddress__c = safeUpper(street);
        premise.vlocity_cmt__City__c = safeUpper(city);
        premise.vlocity_cmt__Country__c = safeUpper(country);
        premise.vlocity_cmt__PostalCode__c = safeUpper(postalCode);
        premise.vlocity_cmt__State__c = safeUpper(state);
        premise.AQP_Frazione__c = safeUpper(frazione);
        premise.vlocity_cmt__UnitNumber__c = safeUpper(civicNumber);
        premise.vlocity_cmt__PremisesIdentifier__c = 'TBD_' + String.valueOf(Datetime.now()) + '_' + suffix;

        if (!String.isBlank(premise.vlocity_cmt__Country__c) && premise.vlocity_cmt__Country__c != 'IT') {
            String key = premise.vlocity_cmt__Country__c + premise.vlocity_cmt__State__c;
            premise.vlocity_cmt__State__c = provinceMap.get(key);
            premise.vlocity_cmt__Country__c = countryMap.get(premise.vlocity_cmt__Country__c);
        }

        String concatName =
            defaultString(premise.vlocity_cmt__StreetAddress__c, '') + ' ' +
            defaultString(premise.vlocity_cmt__City__c, '') + ' ' +
            defaultString(premise.vlocity_cmt__State__c, '') + ' ' +
            defaultString(premise.vlocity_cmt__PostalCode__c, '') + ' ' +
            defaultString(premise.vlocity_cmt__Country__c, '');
        premise.Name = concatName.length() > 80 ? concatName.substring(0, 80) : concatName.trim();
        return premise;
    }

    private static void applyBpProfileFields(Account bpAccount, String tipoAccount) {
        String normalizedType = String.isBlank(tipoAccount) ? 'PRIVATO' : tipoAccount.trim().toUpperCase();
        Map<String, String> accountTypeToCategory = new Map<String, String>{
            'PRIVATO' => 'Z010',
            'IMPRESA' => 'Z011', 
            'CONDOMINIO' => 'Z009',
            'PA' => 'Z001'
        };
        bpAccount.AQP_Categoria__c = accountTypeToCategory.get(normalizedType);
        bpAccount.AQP_Classe_conto__c = bpAccount.AQP_Categoria__c;
    }

    private static void applyResidenceAddressFields(Account accountRecord, Map<String, Object> source) {
        if (source == null || stringValue(source.get('IndirizzoResidenzaCountry')) != 'IT') {
            return;
        }

        accountRecord.AQP_Indirizzo_Residenza__City__s = stringValue(source.get('IndirizzoResidenzaCity'));
        accountRecord.AQP_Indirizzo_Residenza__Street__s = stringValue(source.get('IndirizzoResidenzaStreet'));
        accountRecord.AQP_Indirizzo_Residenza__CountryCode__s = stringValue(source.get('IndirizzoResidenzaCountry'));
        accountRecord.AQP_Indirizzo_Residenza__PostalCode__s = stringValue(source.get('IndirizzoResidenzaPostalCode'));
        accountRecord.AQP_Indirizzo_Residenza__StateCode__s = stringValue(source.get('IndirizzoResidenzaProvince'));
    }

    private static void applyBillingAddressFields(Account accountRecord, Map<String, String> billingAddress) {
        if (accountRecord == null || billingAddress == null || billingAddress.get('country') != 'IT') {
            return;
        }

        accountRecord.AQP_Indirizzo_Fatturazione__City__s = billingAddress.get('city');
        accountRecord.AQP_Indirizzo_Fatturazione__Street__s = billingAddress.get('street');
        accountRecord.AQP_Indirizzo_Fatturazione__CountryCode__s = billingAddress.get('country');
        accountRecord.AQP_Indirizzo_Fatturazione__PostalCode__s = billingAddress.get('postalCode');
        accountRecord.AQP_Indirizzo_Fatturazione__StateCode__s = billingAddress.get('province');
    }

    private static Map<String, String> mapFromResidenceAddress(Map<String, Object> source) {
        return new Map<String, String>{
            'street' => stringValue(source.get('IndirizzoResidenzaStreet')),
            'city' => stringValue(source.get('IndirizzoResidenzaCity')),
            'country' => stringValue(source.get('IndirizzoResidenzaCountry')),
            'postalCode' => stringValue(source.get('IndirizzoResidenzaPostalCode')),
            'province' => stringValue(source.get('IndirizzoResidenzaProvince'))
        };
    }

    private static Map<String, String> mapFromBillingAddress(Map<String, Object> source) {
        return new Map<String, String>{
            'street' => stringValue(source.get('IndirizzoFatturazioneStreet')),
            'city' => stringValue(source.get('IndirizzoFatturazioneCity')),
            'country' => stringValue(source.get('IndirizzoFatturazioneCountry')),
            'postalCode' => stringValue(source.get('IndirizzoFatturazionePostalCode')),
            'province' => stringValue(source.get('IndirizzoFatturazioneProvince'))
        };
    }

    private static Boolean isBillingDifferent(Map<String, Object> source) {
        String flag = stringValue(source.get('residenzaDiversoFatturazione'));
        return flag == 'S' || flag == 'Y';
    }

    private static String resolveBusinessPartnerName(Map<String, Object> bpDataMap) {
        String ragioneSociale = stringValue(bpDataMap.get('ragioneSocialeBP'));
        if (String.isBlank(ragioneSociale)) {
            ragioneSociale = stringValue(bpDataMap.get('AQP_Ragione_Sociale__c'));
        }
        if (!String.isBlank(ragioneSociale)) {
            return ragioneSociale;
        }
        String nome = defaultString(stringValue(bpDataMap.get('nomeBP')), defaultString(stringValue(bpDataMap.get('AQP_Nome__c')), ''));
        String cognome = defaultString(stringValue(bpDataMap.get('cognomeBP')), defaultString(stringValue(bpDataMap.get('AQP_Cognome__c')), ''));
        return (nome + ' ' + cognome).trim();
    }

    private static String resolveBillingAccountName(Map<String, Object> bpDataMap) {
        return resolveBusinessPartnerName(bpDataMap) + ' - Fatturazione';
    }

    private static String mapIvaRegime(String ivaInUso) {
        if (String.isBlank(ivaInUso)) {
            return null;
        }
        if (ivaInUso.equalsIgnoreCase('CLM02')) {
            return 'B';
        }
        if (ivaInUso.equalsIgnoreCase('CLM01')) {
            return '2';
        }
        return null;
    }

    private static String stringValue(Object input) {
        return input == null ? null : String.valueOf(input);
    }

    private static String defaultString(String value, String defaultValue) {
        return String.isBlank(value) ? defaultValue : value;
    }

    private static String safeUpper(String value) {
        return String.isBlank(value) ? value : value.trim().toUpperCase();
    }

    public static String toCapitalCase(String value) {
        if (String.isBlank(value)) {
            return value;
        }

        String normalizedValue = value.trim().toLowerCase();
        String capitalizedValue = '';
        Boolean shouldCapitalizeNext = true;

        for (Integer i = 0; i < normalizedValue.length(); i++) {
            String currentChar = normalizedValue.substring(i, i + 1);
            capitalizedValue += shouldCapitalizeNext ? currentChar.toUpperCase() : currentChar;
            shouldCapitalizeNext = currentChar == ' ' || currentChar == '\'' || currentChar == '-';
        }

        return capitalizedValue;
    }

    @AuraEnabled
    public static vlocity_cmt__Premises__c getPremiseData(String premiseId) {
        try {
            if (String.isEmpty(premiseId)) {
                return null;
            }
            return [
                SELECT Id, Name, vlocity_cmt__StreetAddress__c, vlocity_cmt__City__c, vlocity_cmt__PostalCode__c, vlocity_cmt__Country__c, vlocity_cmt__State__c, AQP_Frazione__c, vlocity_cmt__UnitNumber__c
                FROM vlocity_cmt__Premises__c
                WHERE Id = :premiseId
            ];
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static Account getBpData(String bpId) {
        try {
            // Data Richiesta: 20260403 - 20260403_Dettaglio_ISSUE_03042026.md - Item 42
            return [
                SELECT
                    Id,
                    Name,
                    AQP_Nome__c,
                    AQP_Cognome__c,
                    AQP_Codice_Fiscale__c,
                    AQP_Sesso__c,
                    AQP_Data_di_nascita__c,
                    AQP_Luogo_di_nascita__c,
                    AQP_Telefono__c,
                    AQP_Email__c,
                    AQP_Cellulare__c,
                    AQP_Ragione_Sociale__c,
                    AQP_Partita_IVA__c,
                    AQP_Tipo_Registro__c,
                    AQP_Numero_Identificativo_Iscrizione__c,
                    AQP_Forma_giuridica__c,
                    AQP_CL_modello__c,
                    vlocity_cmt__PremisesId__r.Name,
                    vlocity_cmt__PremisesId__c,
                    AQP_Provincia_impianto__c,
                    AQP_Business_Partner__c
                FROM Account
                WHERE Id = :bpId
                LIMIT 1
            ];
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static List<Account> getBpByProcessList(String processo) {
        System.debug('PROCESSO : ' + processo);
        Set<Id> accountIdSet = new Set<Id>();
        //List<User> currentUser = [SELECT Id, ContactId FROM User WHERE Id = :UserInfo.getUserId()];
        //MESSO ID SCHIATTATO DI RIVIELLO PER TEST
        Id currentUserId = UserInfo.getUserId();
        //Id testUserId = currentUserId == '005Fg00000VLIGSIA5' ? '005Fg00000VoQ0qIAF' : '005Fg00000Vp5VMIAZ';
        List<User> currentUser = [SELECT Id, ContactId FROM User WHERE Id = :currentUserId];
        List<String> acceptableRecordTypes = new List<String>{ 'AQP_Privato', 'AQP_PA', 'AQP_Impresa', 'AQP_Condominio' };

        if (!String.isBlank(processo) && processo.equalsIgnoreCase(AQP_Constants.NOME_PROCESSO_VOLTURA)) {
            acceptableRecordTypes.add('AQP_Account_Bozza');
        }

        if (!currentUser.isEmpty() && currentUser[0].ContactId != null) {
            List<AccountContactRelation> accountContactRelationList = [
                SELECT AccountId
                FROM AccountContactRelation
                WHERE ContactId = :currentUser[0].ContactId
            ];
            List<Account> accountList = new List<Account>();
            for (accountContactRelation acr : accountContactRelationList) {
                accountIdSet.add(acr.AccountId);
            }

            System.debug('BP ID : ' + accountIdSet);
            return [
                SELECT Id, Name, AQP_Business_Partner__c, AQP_Ragione_Sociale__c, AQP_Codice_Fiscale__c, AQP_Partita_Iva__c, vlocity_cmt__PremisesId__r.Name, AQP_Nome__c, AQP_Cognome__c, RecordType.DeveloperName
                FROM Account
                WHERE Id IN :accountIdSet AND RecordType.DeveloperName IN :acceptableRecordTypes
            ];
        } else {
            return null;
        }
    }

    private static Map<String, Object> convertToSapWsBpInput(Map<String, Object> bpDataMap) {
        Map<String, Object> input = new Map<String, Object>();

        input.put('newAccResidenzaStreet', safeGet(bpDataMap, 'IndirizzoResidenzaStreet'));
        input.put('newAccresidenzaNcivico', safeGet(bpDataMap, 'residenzaCivico'));
        input.put('newAccResidenzaCity', safeGet(bpDataMap, 'IndirizzoResidenzaCity'));
        input.put('newAccResidenzaPostalCode', safeGet(bpDataMap, 'IndirizzoResidenzaPostalCode'));
        input.put('newAccresidenzaLocalita', safeGet(bpDataMap, 'residenzaFrazione'));
        input.put('newAccResidenzaCountry', safeGet(bpDataMap, 'IndirizzoResidenzaCountry'));
        input.put('newAccResidenzaProvince', safeGet(bpDataMap, 'IndirizzoResidenzaProvince'));
        input.put('isResidenzaDifferentFatturazione', safeGet(bpDataMap, 'residenzaDiversoFatturazione'));

        /*input.put('newAccFatturazioneStreet', safeGet(bpDataMap, 'IndirizzoFatturazioneStreet'));
        input.put('newAccfatturazioneNcivico', safeGet(bpDataMap, 'IndirizzoFatturazioneNumCivico'));
        input.put('newAccFatturazioneCity', safeGet(bpDataMap, 'IndirizzoFatturazioneCity'));
        input.put('newAccFatturazionePostalCode', safeGet(bpDataMap, 'IndirizzoFatturazionePostalCode'));
        input.put('newAccfatturazioneLocalita', safeGet(bpDataMap, 'fatturazioneFrazione'));
        input.put('newAccFatturazioneCountry', safeGet(bpDataMap, 'IndirizzoFatturazioneCountry'));
        input.put('newAccFatturazioneProvince', safeGet(bpDataMap, 'IndirizzoFatturazioneProvince'));*/

        input.put('newAccFirstName', safeGet(bpDataMap, 'nomeBP'));
        input.put('newAccLastName', safeGet(bpDataMap, 'cognomeBP'));
        input.put('newAccSesso', safeGet(bpDataMap, 'sessoBP'));
        input.put('newAccIvaInUso', safeGet(bpDataMap, 'ivaInUso'));
        input.put('otp_newRefEmail', safeGet(bpDataMap, 'emailBP'));
        input.put('otp_newRefMobilePhone', safeGet(bpDataMap, 'cellulareBP'));
        input.put('newAccPhone', safeGet(bpDataMap, 'telefonoBP'));
        input.put('newAccNumIdIscrizione', safeGet(bpDataMap, 'numeroIscrizione'));
        input.put('newAccTipoRegistro', safeGet(bpDataMap, 'tipoRegistroREA'));

        Object cf = safeGet(bpDataMap, 'cfBP');
        Object piva = safeGet(bpDataMap, 'pivaBP');
        // Data Richiesta: 20260409 - 20260409_Dettaglio_ISSUE_09042026.md - Item 64
        // Per PA il frontend invia cfPivaBP (campo unificato); fallback su cf e piva per gli altri profili
        Object cfPivaSap = safeGet(bpDataMap, 'cfPivaBP');
        input.put('newAccCF_PIVA', cf != null ? cf : (piva != null ? piva : cfPivaSap));
        input.put('newAccCategoria', safeGet(bpDataMap, 'categoriaBP'));
        input.put('newAccRagSoc', safeGet(bpDataMap, 'ragioneSocialeBP'));
        
        String birthPlace = (String) safeGet(bpDataMap, 'dataNascitaBP');         
        String birthSap = toCapitalCase(birthPlace); 

        input.put('newAccLuogoNascita', birthSap);
        input.put('newAccDataNascita', safeGet(bpDataMap, 'dataNascitaBP'));
        input.put('newAccTipoCFPI', safeGet(bpDataMap, 'tipoCFPI'));
        return input;
    }

    private static String callSapCreateBP(Map<String, Object> bpMap) {
        Map<String, Object> convertedInput = convertToSapWsBpInput(bpMap);
        String responseSap = AQP_callSapWS.callCreateBPWSSapStatic(convertedInput);
        return responseSap;
    }

    private static Map<String, Object> convertToSapWsCaInput(Map<String, Object> caDataMap) {
        Map<String, Object> input = new Map<String, Object>();

        input.put('newAccFatturazioneStreet', safeGet(caDataMap, 'IndirizzoFatturazioneStreet'));
        input.put('newAccfatturazioneNcivico', safeGet(caDataMap, 'fatturazioneCivico'));
        input.put('newAccFatturazionePostalCode', safeGet(caDataMap, 'IndirizzoFatturazionePostalCode'));
        input.put('newAccFatturazioneCity', safeGet(caDataMap, 'IndirizzoFatturazioneCity'));
        input.put('newAccFatturazioneCountry', safeGet(caDataMap, 'IndirizzoFatturazioneCountry'));
        input.put('newAccFatturazioneProvince', safeGet(caDataMap, 'IndirizzoFatturazioneProvince'));
        input.put('newAccfatturazioneLocalita', safeGet(caDataMap, 'fatturazioneFrazione'));

        input.put('newAccProvImpianto', safeGet(caDataMap, 'provinciaImpianto'));
        input.put('newAccIPA_B2B', safeGet(caDataMap, 'ipaB2B'));
        input.put('newAccIPA_B2G', safeGet(caDataMap, 'ipaB2G'));
        input.put('newAccCIG', safeGet(caDataMap, 'cig'));
        input.put('newAccCUP', safeGet(caDataMap, 'cup'));

        input.put('newAcc_dataDetermina', safeGet(caDataMap, 'dataDetermina'));
        input.put('newAcc_numeroDetermina', safeGet(caDataMap, 'numeroDetermina'));

        input.put('newCA_SAP_AddressSelectId', safeGet(caDataMap, 'newCA_SAP_AddressSelectId'));

        System.debug('CONVERTTOSAP: ' + JSON.serializePretty(caDataMap));
        System.debug('CONVERTTOSAP INPUT: ' + JSON.serializePretty(input));
        return input;
    }

    private static Object safeGet(Map<String, Object> lwcMap, String key) {
        return (lwcMap != null && lwcMap.containsKey(key)) ? lwcMap.get(key) : null;
    }

    private static String callSapCreateCA(Map<String, Object> caMap) {
        Map<String, Object> convertedInput = convertToSapWsCaInput(caMap);
        System.debug('CREACA: caMAP: ' + JSON.serializePretty(caMap));
        System.debug('CREACA: CONVERTEDINPUT: ' + JSON.serializePretty(convertedInput));
        String bpCode = (String) caMap.get('BpCode');
        String responseSap = AQP_callSapWS.callCreateCAWSSapStatic(convertedInput, bpCode);
        return responseSap;
    }

    @AuraEnabled
    public static Account getCaFromNuovoAllaccio(Id caseId) {
        List<Case> caseList = [SELECT Id, AQP_BillingAccount__c FROM CASE WHERE Id = :caseId];
        if (!caseList.isEmpty()) {
            return [
                SELECT
                    Id,
                    Name,
                    AQP_CL_modello__c,
                    AQP_Codice_Univoco_Privati_B2B__c,
                    AQP_Codice_Univoco_PA__c,
                    AQP_CIG__c,
                    AQP_CUP__c,
                    AQP_Data_Determina__c,
                    AQP_Numero_Determina__c,
                    AQP_Provincia_impianto__c,
                    vlocity_cmt__PremisesId__c
                FROM Account
                WHERE Id = :caseList[0].AQP_BillingAccount__c
            ];
        }
        return null;
    }
}