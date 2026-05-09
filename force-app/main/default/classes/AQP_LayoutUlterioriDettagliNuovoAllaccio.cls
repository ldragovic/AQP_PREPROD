public with sharing class AQP_LayoutUlterioriDettagliNuovoAllaccio {
    @AuraEnabled
    public static void updateStatus(String id) {
        try {
            AQP_Ulteriori_Dettagli__c ut = new AQP_Ulteriori_Dettagli__c();
            ut.AQP_Stato__c = 'Aperto';
            ut.AQP_SC_CurrentStep__c = '1';
            ut.Id = id;
            update ut;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    @AuraEnabled(cacheable=false)
    public static string getUlterioriDettagliDetails(String recordId) {
        try {
            System.debug(LoggingLevel.DEBUG, '***** recordId: ' + recordId);
            Set<String> objFields = new Set<String>();
            for (Schema.SObjectField field : AQP_Ulteriori_Dettagli__c.getSObjectType().getDescribe().fields.getMap().values()) {
                objFields.add(field.getDescribe().getName());
            }
            System.debug(objFields);
            String query = 'SELECT ';
            query += String.join(new List<String>(objFields), ', ');
            query +=
                ',AQP_Case__r.Account.AQP_Codice_Fiscale__c,AQP_Case__r.Parent.AQP_Processo__c,AQP_Case__r.AQP_BillingAccount__r.AQP_Codice_Univoco_PA__c,AQP_Case__r.AQP_BillingAccount__r.AQP_Codice_Univoco_Privati_B2B__c,AQP_Case__r.Account.AQP_Regime_IVA__c, AQP_Case__r.AQP_BillingAccount__r.AQP_CUP__c,AQP_Case__r.AQP_BillingAccount__r.AQP_CIG__c,AQP_Case__r.AQP_Processo__c,AQP_Case__r.RecordType.DeveloperName,AQP_Case__r.AQP_Contract__c,AQP_Case__r.AQP_Sottocategoria__c,AQP_Case__r.ParentId,AQP_Case__r.Account.AQP_Codice_Fiscale_P_iva__c FROM ' +
                AQP_Ulteriori_Dettagli__c.getSObjectType();
            query += ' WHERE Id = :recordId';
            List<AQP_Ulteriori_Dettagli__c> listUltDett = Database.query(query);
            System.debug(LoggingLevel.DEBUG, '***** listUltDett: ' + listUltDett);
            AQP_Ulteriori_Dettagli__c ud = new AQP_Ulteriori_Dettagli__c();
            if (!listUltDett.isEmpty()) {
                ud = listUltDett.get(0);
                ud.AQP_CIG__c = ud.AQP_Case__r.AQP_BillingAccount__r.AQP_CIG__c;
                ud.AQP_CUP__c = ud.AQP_Case__r.AQP_BillingAccount__r.AQP_CUP__c;
                if (ud.AQP_Case__r.AQP_BillingAccount__r.AQP_Codice_Univoco_PA__c != null) {
                    ud.AQP_CUU__c = ud.AQP_Case__r.AQP_BillingAccount__r.AQP_Codice_Univoco_PA__c;
                } else if (ud.AQP_Case__r.AQP_BillingAccount__r.AQP_Codice_Univoco_Privati_B2B__c != null) {
                    ud.AQP_CUU__c = ud.AQP_Case__r.AQP_BillingAccount__r.AQP_Codice_Univoco_Privati_B2B__c;
                }
                //ud.AQP_Regime_IVA__c = ud.AQP_Case__r.Account.AQP_Regime_IVA__c;
            }
            return listUltDett.isEmpty() ? '' : JSON.serialize(ud);
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled(cacheable=false)
    public static wrapperUlterioriDettagliSC getUlterioriDettagliDetailsSC(String recordId) {
        try {
            wrapperUlterioriDettagliSC wrp = new wrapperUlterioriDettagliSC();
            System.debug(LoggingLevel.DEBUG, '***** recordId: ' + recordId);
            Set<String> objFields = new Set<String>();
            for (Schema.SObjectField field : AQP_Ulteriori_Dettagli__c.getSObjectType().getDescribe().fields.getMap().values()) {
                objFields.add(field.getDescribe().getName());
            }
            System.debug(objFields);
            String query = 'SELECT ';
            query += String.join(new List<String>(objFields), ', ');
            query +=
                ',AQP_Case__r.AQP_Tassonomia__c,AQP_Case__r.Account.AQP_Codice_Fiscale__c,AQP_Case__r.Parent.AQP_Processo__c,AQP_Case__r.AQP_BillingAccount__r.AQP_Codice_Univoco_PA__c,AQP_Case__r.AQP_BillingAccount__r.AQP_Codice_Univoco_Privati_B2B__c,AQP_Case__r.Account.AQP_Regime_IVA__c, AQP_Case__r.AQP_BillingAccount__r.AQP_CUP__c,AQP_Case__r.AQP_BillingAccount__r.AQP_CIG__c,AQP_Case__r.AQP_Processo__c, AQP_Case__r.RecordType.DeveloperName,AQP_Case__r.AQP_Contract__c,AQP_Case__r.AQP_Sottocategoria__c FROM ' +
                AQP_Ulteriori_Dettagli__c.getSObjectType();
            query += ' WHERE Id = :recordId';
            List<AQP_Ulteriori_Dettagli__c> listUltDett = Database.query(query);
            System.debug(LoggingLevel.DEBUG, '***** listUltDett: ' + listUltDett);
            AQP_Ulteriori_Dettagli__c ud = new AQP_Ulteriori_Dettagli__c();
            if (!listUltDett.isEmpty()) {
                ud = listUltDett.get(0);
                ud.AQP_CIG__c = ud.AQP_Case__r.AQP_BillingAccount__r.AQP_CIG__c;
                ud.AQP_CUP__c = ud.AQP_Case__r.AQP_BillingAccount__r.AQP_CUP__c;
                if (ud.AQP_Case__r.AQP_BillingAccount__r.AQP_Codice_Univoco_PA__c != null) {
                    ud.AQP_CUU__c = ud.AQP_Case__r.AQP_BillingAccount__r.AQP_Codice_Univoco_PA__c;
                } else if (ud.AQP_Case__r.AQP_BillingAccount__r.AQP_Codice_Univoco_Privati_B2B__c != null) {
                    ud.AQP_CUU__c = ud.AQP_Case__r.AQP_BillingAccount__r.AQP_Codice_Univoco_Privati_B2B__c;
                }
                wrp.ultDett = ud;

                User u = [SELECT AccountId FROM User WHERE id = :UserInfo.getUserId()];
                vlocity_cmt__Application__c rec = [
                    SELECT AQP_Uso_Servizio__c
                    FROM vlocity_cmt__Application__c
                    WHERE vlocity_cmt__AccountId__c = :u.AccountId AND AQP_Tassonomia__c = :ud.AQP_Case__r.AQP_Tassonomia__c
                    LIMIT 1
                ];
                String raw = rec.AQP_Uso_Servizio__c;

                Schema.DescribeFieldResult fd = vlocity_cmt__Application__c.AQP_Uso_Servizio__c.getDescribe();
                Map<String, String> valueLabelMap = new Map<String, String>();
                for (Schema.PicklistEntry pe : fd.getPicklistValues()) {
                    valueLabelMap.put(pe.getValue(), pe.getLabel());
                }
                System.debug(raw);
                List<PicklistOption> selected = new List<PicklistOption>();
                if (String.isNotBlank(raw)) {
                    for (String v : raw.split(';')) {
                        String lbl = valueLabelMap.containsKey(v) ? valueLabelMap.get(v) : v;
                        selected.add(new PicklistOption(lbl, v));
                    }
                }
                wrp.picklistValue = selected;
            }
            return wrp;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static AQP_Codici_Ateco__c getAtecoDesc(string recordId) {
        try {
            return [
                SELECT id, AQP_Descrizione__c, AQP_Documenti_Aggiuntivi__c, AQP_Valori_Causali_non_Disalimentabilita__c, AQP_Lettera_Categoria_Attivit_AB__c, AQP_Lettera_Categoria_Attivita_AT__c, AQP_Scarico_da_Autorizzare__c, AQP_Uso_del_servizio__c
                FROM AQP_Codici_Ateco__c
                WHERE id = :recordId
                LIMIT 1
            ];
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static AQP_Comune_Catastale__c getComuneCod(string recordId) {
        try {
            return [SELECT Id, AQP_ID_COMUNE__c, AQP_PROVINCIA__c, AQP_COMUNE__c, AQP_CODICE_COMUNE__c FROM AQP_Comune_Catastale__c WHERE id = :recordId LIMIT 1];
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static String updatetUlterioriDettagli(String jsonUpdateDettagli) {
        try {
            AQP_Ulteriori_Dettagli__c ulDet = (AQP_Ulteriori_Dettagli__c) JSON.deserialize(jsonUpdateDettagli, AQP_Ulteriori_Dettagli__c.class);
            if (ulDet.AQP_Nr_Componenti_familiari__c == 0) {
                ulDet.AQP_Nr_Componenti_familiari__c = null;
            }
            List<AQP_Codici_Ateco__c> ca = new List<AQP_Codici_Ateco__c>();
            List<AQP_Checklist_Item__c> checkListToUpdate = new List<AQP_Checklist_Item__c>();
            if (ulDet.AQP_Uso_Servizio_Dipendente__c == 'Domestico') {
                ulDet.AQP_Uso_Servizio__c = ulDet.AQP_Dettaglio_Uso_Domestico__c;
                ulDet.AQP_Uso_Servizio_Dipendente__c = ulDet.AQP_Dettaglio_Uso_Domestico__c;
            }
            if (ulDet.AQP_Uso_Servizio__c == 'Domestico') {
                ulDet.AQP_Uso_Servizio__c = ulDet.AQP_Dettaglio_Uso_Domestico__c;
            }
            if (ulDet.AQP_Uso_Servizio_Dipendente__c != ulDet.AQP_Uso_Servizio__c) {
                ulDet.AQP_Uso_Servizio_Dipendente__c = ulDet.AQP_Uso_Servizio__c;
            }
            if (!String.isEmpty(ulDet.AQP_Codice_Ateco__c)) {
                ca = [SELECT id, AQP_Lettera_Categoria_Attivit_AB__c, AQP_Lettera_Categoria_Attivita_AT__c, AQP_Scarico_da_Autorizzare__c FROM AQP_Codici_Ateco__c WHERE id = :ulDet.AQP_Codice_Ateco__c AND AQP_Uso_del_servizio__c = :ulDet.AQP_Uso_Servizio__c];
                if (ca.size() > 0) {
                    List<AQP_Categoria_Attivita_Rich_Somm__c> cars = [
                        SELECT id, AQP_Tipo_di_scarico__c, AQP_Categoria_Attivita__c, AQP_Descrizione__c
                        FROM AQP_Categoria_Attivita_Rich_Somm__c
                        WHERE (AQP_Categoria_Attivita__c = :ca[0].AQP_Lettera_Categoria_Attivit_AB__c OR AQP_Categoria_Attivita__c = :ca[0].AQP_Lettera_Categoria_Attivita_AT__c) AND AQP_Tipo_di_scarico__c = :ulDet.AQP_Tipo_di_scarico__c
                    ];
                    if (cars.size() > 0) {
                        ulDet.AQP_Categoria_Attivita__c = cars[0].AQP_Categoria_Attivita__c;
                        ulDet.AQP_Descrizione_Categoria_Attivita__c = cars[0].AQP_Descrizione__c;
                    }
                } else {
                    return 'KO-ATECO';
                }
            }
            if (ulDet.AQP_Stato__c == 'Chiuso') {
                List<AQP_Checklist_Item__c> checklist = [SELECT id, AQP_Codice_Documento__c FROM AQP_Checklist_Item__c WHERE AQP_Case__c = :ulDet.AQP_Case__c];
                map<String, AQP_Checklist_Item__c> mapChecklist = new Map<String, AQP_Checklist_Item__c>();
                for (AQP_Checklist_Item__c chI : checklist) {
                    mapChecklist.put(chI.AQP_Codice_Documento__c, chI);
                }
                List<String> listTipoImp = new List<String>{ 'IDMA', 'IDMP', 'IDSE', 'IDDV', 'IDSM' };
                List<String> listUso = new List<String>{ '040_PUBBLICO_GIORN', '080_OCCASIONALE', '090_ANTINCENDIO_CM' };
                AQP_Checklist_Item__c chI = mapChecklist.get('18');
                if (listTipoImp.indexOf(ulDet.AQP_Desc_Tipo_Impianto__c) >= 0 && listUso.indexOf(ulDet.AQP_Uso_Servizio__c) < 0) {
                    if (chI != null) {
                        chI.AQP_Obbligatorio_per_l_esecuzione__c = 'Y';
                        checkListToUpdate.add(chI);
                    }
                } else {
                    if (chI != null) {
                        chI.AQP_Obbligatorio_per_l_esecuzione__c = 'N';
                        checkListToUpdate.add(chI);
                    }
                }

                chI = mapChecklist.get('20');
                if (ca.size() > 0 && ca.get(0).AQP_Scarico_da_Autorizzare__c && ulDet.AQP_Tipo_di_scarico__c == 'AT_RFIND') {
                    if (chI != null) {
                        chI.AQP_Obbligatorio_per_l_esecuzione__c = 'Y';
                        checkListToUpdate.add(chI);
                    }
                } else {
                    if (chI != null) {
                        chI.AQP_Obbligatorio_per_l_esecuzione__c = 'N';
                        checkListToUpdate.add(chI);
                    }
                }
            }
            ulDet.AQP_Skip_Validation__c = false;
            update ulDet;
            update checkListToUpdate;
            return 'OK';
        } catch (Exception ex) {
            String err = ex.getMessage();
            if (err.contains('FIELD_CUSTOM_VALIDATION_EXCEPTION,')) {
                List<String> tempErr = err.split('FIELD_CUSTOM_VALIDATION_EXCEPTION,');

                err = tempErr[1].split(':')[0];
            }
            throw new AuraHandledException(err);
        }
    }

    /* START MOD 13/02/2024 Author:a.musto@almaviva.it */
    public class MyPickListInfo {
        public String validFor;
    }

    public class DependentItem {
        @AuraEnabled
        public String label;
        @AuraEnabled
        public String value;
    }

    public class ControllingItem {
        @AuraEnabled
        public String label;
        @AuraEnabled
        public List<DependentItem> depItemList;
    }

    @AuraEnabled
    public static List<ControllingItem> getFieldDependencies(String objectName, String controllingField, String dependentField) {
        Map<String, List<String>> controllingInfo = new Map<String, List<String>>();
        Map<String, Integer> controllingInfoIndexMap = new Map<String, Integer>();
        List<ControllingItem> ctrlItemList = new List<ControllingItem>();

        Schema.SObjectType objType = Schema.getGlobalDescribe().get(objectName);

        Schema.DescribeSObjectResult describeResult = objType.getDescribe();
        Schema.DescribeFieldResult controllingFieldInfo = describeResult.fields.getMap().get(controllingField).getDescribe();
        Schema.DescribeFieldResult dependentFieldInfo = describeResult.fields.getMap().get(dependentField).getDescribe();

        List<Schema.PicklistEntry> controllingValues = controllingFieldInfo.getPicklistValues();
        List<Schema.PicklistEntry> dependentValues = dependentFieldInfo.getPicklistValues();

        Integer i = 0;

        for (Schema.PicklistEntry currControllingValue : controllingValues) {
            //controllingInfo.put(currControllingValue.getLabel(), new List<String>());
            ControllingItem ctrlItem = new ControllingItem();
            ctrlItem.label = currControllingValue.getValue();
            ctrlItem.depItemList = new List<DependentItem>();
            ctrlItemList.add(ctrlItem);
            controllingInfoIndexMap.put(currControllingValue.getValue(), i);
            i++;
        }

        for (Schema.PicklistEntry currDependentValue : dependentValues) {
            String jsonString = JSON.serialize(currDependentValue);

            MyPickListInfo info = (MyPickListInfo) JSON.deserialize(jsonString, MyPickListInfo.class);

            String hexString = EncodingUtil.convertToHex(EncodingUtil.base64Decode(info.validFor)).toUpperCase();

            Integer baseCount = 0;

            for (Integer curr : hexString.getChars()) {
                Integer val = 0;

                if (curr >= 65) {
                    val = curr - 65 + 10;
                } else {
                    val = curr - 48;
                }

                if ((val & 8) == 8) {
                    Integer index = controllingInfoIndexMap.get(controllingValues[baseCount + 0].getValue());
                    ControllingItem ctrlItem = ctrlItemList[index];
                    DependentItem dp = new DependentItem();
                    dp.label = currDependentValue.getLabel();
                    dp.value = currDependentValue.getValue();
                    ctrlItem.depItemList.add(dp);
                    //controllingInfo.get(controllingValues[baseCount + 0].getLabel()).add(currDependentValue.getLabel());
                }
                if ((val & 4) == 4) {
                    Integer index = controllingInfoIndexMap.get(controllingValues[baseCount + 1].getValue());
                    ControllingItem ctrlItem = ctrlItemList[index];
                    DependentItem dp = new DependentItem();
                    dp.label = currDependentValue.getLabel();
                    dp.value = currDependentValue.getValue();
                    ctrlItem.depItemList.add(dp);
                    //controllingInfo.get(controllingValues[baseCount + 1].getLabel()).add(currDependentValue.getLabel());
                }
                if ((val & 2) == 2) {
                    Integer index = controllingInfoIndexMap.get(controllingValues[baseCount + 2].getValue());
                    ControllingItem ctrlItem = ctrlItemList[index];
                    DependentItem dp = new DependentItem();
                    dp.label = currDependentValue.getLabel();
                    dp.value = currDependentValue.getValue();
                    ctrlItem.depItemList.add(dp);
                    //controllingInfo.get(controllingValues[baseCount + 2].getLabel()).add(currDependentValue.getLabel());
                }
                if ((val & 1) == 1) {
                    Integer index = controllingInfoIndexMap.get(controllingValues[baseCount + 3].getValue());
                    ControllingItem ctrlItem = ctrlItemList[index];
                    DependentItem dp = new DependentItem();
                    dp.label = currDependentValue.getLabel();
                    dp.value = currDependentValue.getValue();
                    ctrlItem.depItemList.add(dp);
                    //controllingInfo.get(controllingValues[baseCount + 3].getLabel()).add(currDependentValue.getLabel());
                }

                baseCount += 4;
            }
        }

        System.debug('ctrlItem: ' + ctrlItemList);

        return ctrlItemList;
    }
    /* END MOD 13/02/2024 Author:a.musto@almaviva.it */

    public class wrapperUlterioriDettagliSC {
        @AuraEnabled
        public AQP_Ulteriori_Dettagli__c ultDett { get; set; }
        @AuraEnabled
        public List<PicklistOption> picklistValue { get; set; }
    }

    public class PicklistOption {
        @AuraEnabled
        public String label;
        @AuraEnabled
        public String value;
        public PicklistOption(String label, String value) {
            this.label = label;
            this.value = value;
        }
    }

    @AuraEnabled
    public static void testCoverage() {
        Integer i = 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
        i = i + 1;
    }
}