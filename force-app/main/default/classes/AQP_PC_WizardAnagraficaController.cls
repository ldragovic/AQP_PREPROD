public without sharing class AQP_PC_WizardAnagraficaController {
    public static String nameBP { get; set; }
    public static Map<String, String> mapCountry;
    public static Map<String, String> mapProvince;
    private static final Set<String> WEB_ACCOUNT_RT_DEVNAMES = new Set<String>{
        'AQP_Persona_Fisica_WEB',
        'AQP_Impresa_WEB',
        'AQP_Condominio_WEB',
        'AQP_PA_WEB'
    };

    @AuraEnabled
    public static Map<String, String> insertBPandCA(String jsonAccount, Boolean noBP_CA) {
        List<AQP_Regioni_Estere__mdt> regEster = getAllMetadata();
        mapCountry = new Map<String, String>();
        mapProvince = new Map<String, String>();
        for (AQP_Regioni_Estere__mdt r_e : regEster) {
            mapCountry.put(r_e.Sigla_Paese__c, r_e.Nome_Paese__c.toUpperCase());
            String key = r_e.Sigla_Paese__c + r_e.Sigla_Regione__c;
            mapProvince.put(key, r_e.Nome_Regione__c.toUpperCase());
        }

        Map<String, Object> mapAccount = (Map<String, Object>) JSON.deserializeUntyped(jsonAccount);
        Map<String, String> mapIdsToReturn = new Map<String, String>();
        if (mapAccount == null || mapAccount.isEmpty()) {
            mapIdsToReturn.put('Error', 'Errore nella creazione degli account');
            return mapIdsToReturn;
        }

        Boolean skipCAForFlow = false;
        if (mapAccount.containsKey('skipCAForFlow') && mapAccount.get('skipCAForFlow') != null) {
            skipCAForFlow = String.valueOf(mapAccount.get('skipCAForFlow')).equalsIgnoreCase('true');
        }

        Account bpa = new Account();
        String rtAccount = String.valueOf(mapAccount.get('accountRTDevName'));
        bpa.AQP_Business_Partner__c = String.valueOf(mapAccount.get('BPCodeWS'));

        if (rtAccount == 'AQP_Privato') {
            bpa.RecordTypeId = AQP_Constants.privatoAccountRecordTypeId;
            bpa.AQP_Nome__c = String.valueOf(mapAccount.get('AQP_Nome__c'));
            bpa.AQP_Cognome__c = String.valueOf(mapAccount.get('AQP_Cognome__c'));
            bpa.Name = bpa.AQP_Nome__c + ' ' + bpa.AQP_Cognome__c;
            bpa.AQP_Codice_Fiscale__c = String.valueOf(mapAccount.get('AQP_Codice_Fiscale__c'));
            bpa.AQP_Codice_Fiscale_P_iva__c = String.valueOf(mapAccount.get('AQP_Codice_Fiscale__c'));
            bpa.AQP_Sesso__c = String.valueOf(mapAccount.get('AQP_Sesso__c'));
            bpa.AQP_Luogo_di_nascita__c = String.valueOf(mapAccount.get('AQP_Luogo_di_nascita__c'));
            bpa.AQP_Data_di_nascita__c = getDateFromString(String.valueOf(mapAccount.get('AQP_Data_di_nascita__c')));
        } else {
            bpa.AQP_Numero_Identificativo_Iscrizione__c = String.valueOf(mapAccount.get('AQP_Numero_Identificativo_Iscrizione__c'));
            bpa.AQP_Ragione_Sociale__c = String.valueOf(mapAccount.get('AQP_Ragione_Sociale__c'));
            bpa.Name = bpa.AQP_Ragione_Sociale__c;
            bpa.AQP_Codice_Fiscale_P_iva__c = String.valueOf(mapAccount.get('AQP_Codice_Fiscale_P_iva__c'));
            String cfOrIva = String.valueOf(mapAccount.get('AQP_Codice_Fiscale_P_iva__c'));

            if (rtAccount == 'AQP_Impresa') {
                if (cfOrIva != null && cfOrIva.length() == 16) {
                    bpa.AQP_Codice_Fiscale__c = cfOrIva;
                } else {
                    bpa.AQP_Partita_IVA__c = cfOrIva;
                }
                bpa.RecordTypeId = AQP_Constants.impresaAccountRecordTypeId;
                bpa.AQP_Forma_giuridica__c = String.valueOf(mapAccount.get('AQP_Forma_giuridica__c'));
                bpa.AQP_Tipo_Registro__c = String.valueOf(mapAccount.get('AQP_Tipo_Registro__c'));
            } else if (rtAccount == 'AQP_PA') {
                if (cfOrIva != null && (cfOrIva.startsWithIgnoreCase('8') || cfOrIva.startsWithIgnoreCase('9'))) {
                    bpa.AQP_Codice_Fiscale__c = cfOrIva;
                } else {
                    bpa.AQP_Partita_IVA__c = cfOrIva;
                }
                bpa.RecordTypeId = AQP_Constants.paAccountRecordTypeId;
                bpa.AQP_Forma_giuridica__c = String.valueOf(mapAccount.get('AQP_Forma_giuridica__c'));
            } else if (rtAccount == 'AQP_Condominio') {
                if (cfOrIva != null && cfOrIva.length() == 16) {
                    bpa.AQP_Codice_Fiscale__c = cfOrIva;
                } else {
                    bpa.AQP_Partita_IVA__c = cfOrIva;
                }
                bpa.RecordTypeId = AQP_Constants.condominioAccountRecordTypeId;
                bpa.AQP_Tipo_Registro__c = String.valueOf(mapAccount.get('AQP_Tipo_Registro__c'));
            }
        }

        bpa.AQP_Email__c = String.valueOf(mapAccount.get('AQP_Email__c'));
        bpa.AQP_Telefono__c = String.valueOf(mapAccount.get('AQP_Telefono__c'));
        bpa.AQP_Cellulare__c = String.valueOf(mapAccount.get('AQP_Cellulare__c'));
        bpa.AQP_IVA_in_uso__c = String.valueOf(mapAccount.get('AQP_IVA_in_uso__c'));
        bpa.AQP_Categoria__c = String.valueOf(mapAccount.get('AQP_Categoria__c'));
        bpa.AQP_SkipTech__c = true;
        bpa.AQP_Classe_conto__c = String.valueOf(mapAccount.get('AQP_Categoria__c'));

        Map<String, Object> mapIndirizzoResidenza = (Map<String, Object>) mapAccount.get('Indirizzo');
        if (mapIndirizzoResidenza != null && String.valueOf(mapIndirizzoResidenza.get('country')) == 'IT') {
            bpa.AQP_Indirizzo_Residenza__City__s = String.valueOf(mapIndirizzoResidenza.get('city'));
            bpa.AQP_Indirizzo_Residenza__Street__s = String.valueOf(mapIndirizzoResidenza.get('street'));
            bpa.AQP_Indirizzo_Residenza__CountryCode__s = String.valueOf(mapIndirizzoResidenza.get('country'));
            bpa.AQP_Indirizzo_Residenza__PostalCode__s = String.valueOf(mapIndirizzoResidenza.get('postalCode'));
            bpa.AQP_Indirizzo_Residenza__StateCode__s = String.valueOf(mapIndirizzoResidenza.get('province'));
        }

        Map<String, Object> mapIndirizzoFatturazione = (Map<String, Object>) mapAccount.get('IndirizzoFatturazione');
        if (mapIndirizzoFatturazione != null && String.valueOf(mapIndirizzoFatturazione.get('country')) == 'IT') {
            bpa.AQP_Indirizzo_Fatturazione__City__s = String.valueOf(mapIndirizzoFatturazione.get('city'));
            bpa.AQP_Indirizzo_Fatturazione__Street__s = String.valueOf(mapIndirizzoFatturazione.get('street'));
            bpa.AQP_Indirizzo_Fatturazione__CountryCode__s = String.valueOf(mapIndirizzoFatturazione.get('country'));
            bpa.AQP_Indirizzo_Fatturazione__PostalCode__s = String.valueOf(mapIndirizzoFatturazione.get('postalCode'));
            bpa.AQP_Indirizzo_Fatturazione__StateCode__s = String.valueOf(mapIndirizzoFatturazione.get('province'));
        }

        vlocity_cmt__Premises__c resAddress = new vlocity_cmt__Premises__c();
        vlocity_cmt__Premises__c fattAddress = new vlocity_cmt__Premises__c();
        if (mapIndirizzoResidenza != null) {
            resAddress.vlocity_cmt__City__c = String.valueOf(mapIndirizzoResidenza.get('city')).toUpperCase();
            resAddress.vlocity_cmt__StreetAddress__c = String.valueOf(mapIndirizzoResidenza.get('street')).toUpperCase();
            resAddress.vlocity_cmt__Country__c = String.valueOf(mapIndirizzoResidenza.get('country')).toUpperCase();
            resAddress.vlocity_cmt__PostalCode__c = String.valueOf(mapIndirizzoResidenza.get('postalCode')).toUpperCase();
            resAddress.vlocity_cmt__State__c = String.valueOf(mapIndirizzoResidenza.get('province')).toUpperCase();
            resAddress.AQP_Frazione__c = String.valueOf(mapIndirizzoResidenza.get('localita')).toUpperCase();
            resAddress.vlocity_cmt__UnitNumber__c = String.valueOf(mapIndirizzoResidenza.get('numCivico')).toUpperCase();
            resAddress.vlocity_cmt__PremisesIdentifier__c = 'TBD_' + String.valueOf(Datetime.now()) + '_res';
            if (resAddress.vlocity_cmt__Country__c != 'IT') {
                String key = resAddress.vlocity_cmt__Country__c + resAddress.vlocity_cmt__State__c;
                resAddress.vlocity_cmt__State__c = mapProvince.get(key);
                resAddress.vlocity_cmt__Country__c = mapCountry.get(resAddress.vlocity_cmt__Country__c);
            }
            String concatNameRes = resAddress.vlocity_cmt__StreetAddress__c + ' ' + resAddress.vlocity_cmt__City__c + ' ' + resAddress.vlocity_cmt__State__c + ' ' + resAddress.vlocity_cmt__PostalCode__c + ' ' + resAddress.vlocity_cmt__Country__c;
            String namePremiseRes = (concatNameRes.length() > 80) ? concatNameRes.substring(0, 80) : concatNameRes;
            resAddress.Name = namePremiseRes;
            insert resAddress;
            bpa.vlocity_cmt__PremisesId__c = resAddress.Id;
        }

        if (mapIndirizzoFatturazione != null) {
            fattAddress.vlocity_cmt__City__c = String.valueOf(mapIndirizzoFatturazione.get('city')).toUpperCase();
            fattAddress.vlocity_cmt__StreetAddress__c = String.valueOf(mapIndirizzoFatturazione.get('street')).toUpperCase();
            fattAddress.vlocity_cmt__Country__c = String.valueOf(mapIndirizzoFatturazione.get('country')).toUpperCase();
            fattAddress.vlocity_cmt__PostalCode__c = String.valueOf(mapIndirizzoFatturazione.get('postalCode')).toUpperCase();
            fattAddress.vlocity_cmt__State__c = String.valueOf(mapIndirizzoFatturazione.get('province')).toUpperCase();
            fattAddress.AQP_Frazione__c = String.valueOf(mapIndirizzoFatturazione.get('localita')).toUpperCase();
            fattAddress.vlocity_cmt__UnitNumber__c = String.valueOf(mapIndirizzoFatturazione.get('numCivico')).toUpperCase();
            fattAddress.vlocity_cmt__PremisesIdentifier__c = 'TBD_' + String.valueOf(Datetime.now()) + '_fatt';
            if (fattAddress.vlocity_cmt__Country__c != 'IT') {
                String key = fattAddress.vlocity_cmt__Country__c + fattAddress.vlocity_cmt__State__c;
                fattAddress.vlocity_cmt__State__c = mapProvince.get(key);
                fattAddress.vlocity_cmt__Country__c = mapCountry.get(fattAddress.vlocity_cmt__Country__c);
            }
            String concatNameFatt = fattAddress.vlocity_cmt__StreetAddress__c + ' ' + fattAddress.vlocity_cmt__City__c + ' ' + fattAddress.vlocity_cmt__State__c + ' ' + fattAddress.vlocity_cmt__PostalCode__c + ' ' + fattAddress.vlocity_cmt__Country__c;
            String namePremiseFatt = (concatNameFatt.length() > 80) ? concatNameFatt.substring(0, 80) : concatNameFatt;
            fattAddress.Name = namePremiseFatt;
        }

        if (noBP_CA != null && noBP_CA) {
            nameBP = bpa.Name;
            bpa.RecordTypeId = AQP_Constants.bozzaAccountRecordTypeId;
            bpa.AQP_Record_Type_Bozza__c = rtAccount;
        }

        try {
            if (noBP_CA != null && noBP_CA) {
                insert bpa;
            } else {
                upsert bpa AQP_Business_Partner__c;
            }
            mapIdsToReturn.put('IdBusinessPartner', bpa.Id);
            mapAccount.put('IdBusinessPartner', bpa.Id);

            if (skipCAForFlow) {
                mapIdsToReturn.put('IdBillingAccount', null);
            } else {
                String jsonToCreateCA = JSON.serialize(mapAccount);
                String idCA = AQP_WizardAnagraficaController.insertCA(jsonToCreateCA, noBP_CA);
                mapIdsToReturn.put('IdBillingAccount', idCA);
            }
        } catch (Exception e) {
            System.debug('#AQP_PC_WizardAnagraficaController insertBPandCA Error: ' + e.getMessage());
            mapIdsToReturn.put('Errore IdBusinessPartner ', e.getMessage());
        }
        return mapIdsToReturn;
    }

    private static Date getDateFromString(String dataInput) {
        Integer anno = Integer.valueOf(dataInput.split('-')[0]);
        Integer mese = Integer.valueOf(dataInput.split('-')[1]);
        Integer giorno = Integer.valueOf(dataInput.split('-')[2]);
        return Date.newInstance(anno, mese, giorno);
    }

    @AuraEnabled
    public static String checkConguenzaCF(String nome, String cognome, String cf) {
        String esitoCheck = 'Esiste un incongruenza tra i seguenti dati: Nome, Cognome, Codice Fiscale';
        try {
            List<Account> acc = [
                SELECT Id
                FROM Account
                WHERE AQP_Codice_Fiscale__c = :cf
                AND (
                    RecordTypeId = null
                    OR RecordType.DeveloperName NOT IN :WEB_ACCOUNT_RT_DEVNAMES
                )
            ];
            if (!acc.isEmpty()) {
                return 'Esiste già un\'Account con il seguente codice fiscale. Procedere con la ricerca per CF.';
            }

            String cfValid = AQP_Codice_Fiscale_check.CheckFiscalCode(cf, nome, cognome);
            if (cfValid == 'OK') {
                if (nome != null && nome != '' && cognome != null && cognome != '') {
                    String primaParteCF = AQP_Codice_Fiscale_check.calcNomeCognomeCF(nome, cognome);
                    if (cf.startsWithIgnoreCase(primaParteCF)) {
                        esitoCheck = 'OK';
                    }
                }
            } else {
                esitoCheck = cfValid;
            }
        } catch (Exception e) {
            System.debug('AQP_PC_checkCongruenzaCF Exception ==> ' + e.getMessage());
            esitoCheck = e.getMessage();
        }
        return esitoCheck;
    }

    @AuraEnabled(cacheable=true)
    public static Map<String, String> getCaseContactData(String caseId) {
        Map<String, String> result = new Map<String, String>();
        if (String.isBlank(caseId)) {
            return result;
        }

        List<Case> caseList = [
            SELECT Id, ContactId, Contact.Email, Contact.MobilePhone, Contact.Phone
            FROM Case
            WHERE Id = :caseId
            LIMIT 1
        ];

        if (caseList.isEmpty() || caseList[0].ContactId == null) {
            return result;
        }

        Contact c = caseList[0].Contact;
        result.put('email', c.Email);
        result.put('mobilePhone', c.MobilePhone);
        result.put('phone', c.Phone);
        return result;
    }

    public static List<AQP_Regioni_Estere__mdt> getAllMetadata() {
        return [SELECT MasterLabel, Nome_Paese__c, Nome_Regione__c, Sigla_Paese__c, Sigla_Regione__c FROM AQP_Regioni_Estere__mdt];
    }

    @AuraEnabled
    public static String unfreezeBPAndGetAccountId(String cfpiva) {
        if (String.isBlank(cfpiva)) {
            throw new AuraHandledException('Codice fiscale/partita IVA non valorizzato.');
        }

        AQP_SAP_SynchIntegrazioni.getUnfreezeBPResponse response = AQP_SAP_SynchIntegrazioni.getUnfreezeBusinessPartner(cfpiva);
        if (response == null || response.Status_Code != 'OK' || String.isBlank(response.BUT000_BUSINESS_PARTNER)) {
            throw new AuraHandledException('Errore durante UnfreezeBP.');
        }

        List<Account> bpList = [
            SELECT Id
            FROM Account
            WHERE AQP_Business_Partner__c = :response.BUT000_BUSINESS_PARTNER
            LIMIT 1
        ];
        if (bpList.isEmpty()) {
            throw new AuraHandledException('Unfreeze completato ma BP non trovato su Salesforce.');
        }
        return bpList[0].Id;
    }
}