/**
 * Created by A.Musto on 03/08/2023.
 */

global class AQP_sendBPandCASAPWSBatch implements Database.Batchable<SObject>, Database.Stateful, Database.AllowsCallouts {
    global Iterable<SObject> start(Database.BatchableContext bc) {
        String queryString = 'Select Id, Name, Type,AQP_CIG__c,AQP_Codice_Univoco_PA__c,AQP_Codice_Univoco_Privati_B2B__c, AQP_CUP__c,RecordTypeId, ParentId,Parent.AQP_Business_Partner__c, Phone, Fax, AccountNumber, Indirizzo_Di_Fatturazione__c, AQP_Business_Partner__c, AQP_Codice_Fiscale_Numerico__c, AQP_Codice_Fiscale__c, AQP_Indirizzo_Residenza__Street__s, AQP_Indirizzo_Residenza__City__s, AQP_Indirizzo_Residenza__PostalCode__s, AQP_Indirizzo_Residenza__StateCode__s, AQP_Indirizzo_Residenza__CountryCode__s, AQP_Indirizzo_Residenza__Latitude__s, AQP_Indirizzo_Residenza__Longitude__s, AQP_Indirizzo_Residenza__GeocodeAccuracy__s, AQP_Indirizzo_Residenza__c, AQP_Partita_IVA__c, AQP_Ragione_Sociale__c, Account_RecordType_DevName__c, AQP_Metodo_Pagamento__c, AQP_Conto_Contrattuale__c, AQP_Anagrafica_Account_Full__c, AQP_Numero_Identificativo_Iscrizione__c, AQP_Sesso__c, AQP_Data_di_nascita__c, AQP_Luogo_di_nascita__c, AQP_Telefono__c, AQP_Cellulare__c, AQP_Email__c, AQP_Codice_Fiscale_P_iva__c, AQP_testFormaGiuridica__c, AQP_Tipologia_Cliente__c, AQP_Provincia_impianto__c, AQP_Indirizzo_Fatturazione__Street__s, AQP_Indirizzo_Fatturazione__City__s, AQP_Indirizzo_Fatturazione__PostalCode__s, AQP_Indirizzo_Fatturazione__StateCode__s, AQP_Indirizzo_Fatturazione__CountryCode__s, AQP_Indirizzo_Fatturazione__Latitude__s, AQP_Indirizzo_Fatturazione__Longitude__s, AQP_Indirizzo_Fatturazione__GeocodeAccuracy__s, AQP_Indirizzo_Fatturazione__c, AQP_Forma_giuridica__c, AQP_IVA_in_uso__c, AQP_Tipo_Registro__c, AQP_Categoria__c, AQP_Ragione_Sociale_2__c, AQP_Nome_Gruppo_1_SAP__c, AQP_Nome_Gruppo_2_SAP__c, AQP_Cittadinanza__c, AQP_Stato_Civile__c, AQP_Desc_Tipologia_Cliente__c, AQP_Tipo_di_tassa__c, AQP_Cliente_VIP__c, AQP_Consenso_Qualit__c, AQP_Consenso_Promo__c, AQP_Consenso_Dati_Sensibili__c, AQP_Classe_Contabile_BP__c, AQP_Descr_Classe_Contabile_BP__c, AQP_Raggruppamento_BP__c, AQP_bloccato__c, AQP_lockImageFormula__c, AQP_CodiceCA__c, AQP_FlagMorosita__c, RecordType.DeveloperName, AQP_Nome__c, AQP_Cognome__c from Account where AQP_Business_Partner__c LIKE \'%TBD_%\' OR AQP_Conto_Contrattuale__c LIKE \'%TBD_%\'';
        return Database.query(queryString);
    }

    global void execute(Database.BatchableContext bc, List<Account> scope) {
        try {
            Map<String, Account> idAccMap = new Map<String, Account>();
            List<Account> accListToUpdate = new List<Account>();
            List<Id> accountBPEsistenti = new List<Id>();
            for (Account a : scope) {
                idAccMap.put(a.Id, a);
            }
            List<Case> cases = [SELECT id, AQP_BillingAccount__c, AccountId FROM Case WHERE AQP_BillingAccount__c IN :idAccMap.keySet() OR AccountId IN :idAccMap.keySet()];
            List<Id> accountIdWithCase = new List<Id>();
            for (Case c : cases) {
                accountIdWithCase.add(c.AQP_BillingAccount__c);
                accountIdWithCase.add(c.AccountId);
            }
            List<Account> accToDel = new List<Account>();
            for (Account a : scope) {
                if (!accountIdWithCase.contains(a.Id)) {
                    Account x = new Account();
                    x.Id = a.Id;
                    accToDel.add(x);
                    continue;
                }
                if (a.RecordType.DeveloperName != 'Billing') {
                    continue;
                }
                Map<String, Object> inputBP = new Map<String, Object>();

                //Start PART OF RETRY BP
                Account bpAccount = idAccMap.get(a.ParentId);
                String BPCode;
                if (bpAccount != null && bpAccount.AQP_Business_Partner__c.contains('TBD_')) {
                    inputBP = getInputBP(bpAccount);
                    //BPCode = callCreateBPWSSap(inputBP);
                    BPCode = AQP_callSAPWS.callCreateBPWSSapStatic(inputBP);
                    if (BPCode.equalsIgnoreCase('error')) {
                        continue;
                    }
                    bpAccount.AQP_Business_Partner__c = BPCode;
                    accListToUpdate.add(bpAccount);
                } else {
                    BPCode = a.Parent.AQP_Business_Partner__c;
                }

                //Start PART OF RETRY CA
                Map<String, Object> inputCA = new Map<String, Object>();
                inputCA = getInputCA(a);
                //String CACode = callCreateCAWSSap(inputCA, BPCode);
                String CACode = AQP_callSAPWS.callCreateCAWSSapStatic(inputCA, BPCode);
                if (CACode.containsIgnoreCase('error')) {
                    continue;
                }
                a.AQP_Conto_Contrattuale__c = CACode;
                accListToUpdate.add(a);
            }

            if (!accListToUpdate.isEmpty()) {
                updateAccLis(JSON.serialize(accListToUpdate));
            }
            if (!accToDel.isEmpty()) {
                delete accToDel;
            }
        } catch (Exception e) {
            System.debug('##AQP_sendBPandCASAPWSBatch error## ' + e.getMessage());
        }
    }

    public void finish(Database.BatchableContext bc) {
        Database.executeBatch(new AQP_UnfreezeBPWSBatch(), 1);
        System.debug('finish');
    }

    public static void updateAccLis(String listToUpdate) {
        List<Account> accList = (List<Account>) JSON.deserialize(listToUpdate, List<Account>.class);
        update accList;
    }

    public Map<String, Object> getInputBP(Account bp) {
        Map<String, Object> input = new Map<String, Object>();

        //Address Residenza section
        input.put('newAccResidenzaStreet', bp.AQP_Indirizzo_Residenza__Street__s);
        input.put('newAccresidenzaNcivico', '');
        input.put('newAccResidenzaCity', bp.AQP_Indirizzo_Residenza__City__s);
        input.put('newAccResidenzaPostalCode', bp.AQP_Indirizzo_Residenza__PostalCode__s);
        input.put('newAccresidenzaLocalita', '');
        input.put('newAccResidenzaCountry', bp.AQP_Indirizzo_Residenza__CountryCode__s);
        input.put('newAccResidenzaProvince', bp.AQP_Indirizzo_Residenza__StateCode__s);

        //Address Fatturazione section
        input.put('newAccFatturazioneStreet', bp.AQP_Indirizzo_Fatturazione__Street__s);
        input.put('newAccfatturazioneNcivico', '');
        input.put('newAccFatturazioneCity', bp.AQP_Indirizzo_Fatturazione__City__s);
        input.put('newAccFatturazionePostalCode', bp.AQP_Indirizzo_Fatturazione__PostalCode__s);
        input.put('newAccfatturazioneLocalita', '');
        input.put('newAccFatturazioneCountry', bp.AQP_Indirizzo_Fatturazione__CountryCode__s);
        input.put('newAccFatturazioneProvince', bp.AQP_Indirizzo_Fatturazione__StateCode__s);

        String tipo_CFPI = bp.RecordTypeId == AQP_Constants.privatoAccountRecordTypeId ? 'IT1' : 'IT2';

        //Start
        input.put('newAccFirstName', bp.AQP_Nome__c);
        input.put('newAccLastName', bp.AQP_Cognome__c);
        input.put('newAccSesso', bp.AQP_Sesso__c);
        input.put('newAccIvaInUso', bp.AQP_IVA_in_uso__c);
        input.put('otp_newRefEmail', bp.AQP_Email__c);
        input.put('otp_newRefMobilePhone', bp.AQP_Cellulare__c);
        input.put('newAccPhone', bp.AQP_Telefono__c);
        input.put('newAccNumIdIscrizione', bp.AQP_Numero_Identificativo_Iscrizione__c);
        input.put('newAccTipoRegistro', bp.AQP_Tipo_Registro__c);
        input.put('newAccCF_PIVA', bp.AQP_Codice_Fiscale_P_iva__c);
        input.put('newAccCategoria', bp.AQP_Categoria__c);
        input.put('newAccRagSoc', bp.AQP_Ragione_Sociale__c);
        input.put('newAccLuogoNascita', bp.AQP_Luogo_di_nascita__c);
        input.put('newAccDataNascita', bp.AQP_Data_di_nascita__c);
        input.put('newAccTipoCFPI', tipo_CFPI);

        return input;
    }

    public Map<String, Object> getInputCA(Account ca) {
        Map<String, Object> input = new Map<String, Object>();

        input.put('newCA_SAP_AddressSelectId', '');
        input.put('newCA_SF_AddressSelectId', '');

        input.put('newAccFatturazioneStreet', ca.AQP_Indirizzo_Fatturazione__Street__s);
        input.put('newAccfatturazioneNcivico', '');
        input.put('newAccFatturazionePostalCode', ca.AQP_Indirizzo_Fatturazione__PostalCode__s);
        input.put('newAccFatturazioneCity', ca.AQP_Indirizzo_Fatturazione__City__s);
        input.put('newAccFatturazioneCountry', ca.AQP_Indirizzo_Fatturazione__CountryCode__s);
        input.put('newAccFatturazioneProvince', ca.AQP_Indirizzo_Fatturazione__StateCode__s);

        input.put('newAccCUP', ca.AQP_CUP__c);
        input.put('newAccCIG', ca.AQP_CIG__c);
        input.put('newAccIPA_B2B', ca.AQP_Codice_Univoco_Privati_B2B__c);
        input.put('newAccIPA_B2G', ca.AQP_Codice_Univoco_PA__c);

        return input;
    }
}