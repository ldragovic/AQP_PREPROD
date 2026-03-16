/**
 * Created by F.Irrissuto on 10/07/2023.
 */

public with sharing class AQP_UlterioriDettagliTriggerHandler {
    public static void beforeInsert(List<AQP_Ulteriori_Dettagli__c> triggerNew) {
        List<Id> caseRelList = new List<Id>();
        Map<Id, Integer> mapCaseUltDett = new Map<Id, Integer>();
        for (AQP_Ulteriori_Dettagli__c ult : triggerNew) {
            caseRelList.add(ult.AQP_Case__c);
        }
        List<AggregateResult> caseUltList = [SELECT COUNT(Id) numeroUltDettagli, AQP_Case__c FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c IN :caseRelList GROUP BY AQP_Case__c];
        if (!caseUltList.isEmpty()) {
            for (AggregateResult a : caseUltList) {
                mapCaseUltDett.put((Id) a.get('AQP_Case__c'), (Integer) a.get('numeroUltDettagli'));
            }
        }
        for (AQP_Ulteriori_Dettagli__c ultDett : triggerNew) {
            if (mapCaseUltDett.containsKey(ultDett.AQP_Case__c)) {
                ultDett.addError(Label.AQP_Errore_Ulteriori_Dettagli);
            }
        }
    }

    /**
     * beforeUpdate: Metodo per popolare l'abitato alla chiusura di Ulteriori dettagli nel caso in cui il case sia sprovvisto di Service Point
     *
     * @param triggerNew
     *
     * @author :pi.fiumara@almaviva.it
     **/
    public static void beforeUpdate(List<AQP_Ulteriori_Dettagli__c> triggerNew, map<id, AQP_Ulteriori_Dettagli__c> mapTriggerNew) {
        List<AQP_Ulteriori_Dettagli__c> ultDet = [SELECT id, AQP_Case__r.OwnerId FROM AQP_Ulteriori_Dettagli__c WHERE id = :mapTriggerNew.keySet()];
        List<id> idUsers = new List<Id>();
        for (AQP_Ulteriori_Dettagli__c ult : ultDet) {
            idUsers.add(ult.AQP_Case__r.OwnerId);
        }
        Map<id, User> users = new Map<Id, User>([SELECT id, ManagerId FROM User WHERE id = :idUsers]);
        idUsers = new List<Id>();
        for (AQP_Ulteriori_Dettagli__c ult : ultDet) {
            USer u = users.get(ult.AQP_Case__r.OwnerId);
            if (u.Id != UserInfo.getUserId() && u.ManagerId != UserInfo.getUserId()) {
                ult.addError('Non è possibile modificare il record se non hai in carico il Case');
            }
        }
        /*List<Case> caseToUpdateList = new List<Case>();
        Map<String,Id> repartoIdMap = new Map<String, Id>();
        List<Id> caseRelList = new List<Id>();
        Map<Id,String> caseComuneMap = new Map<Id, String>();
        for (AQP_Ulteriori_Dettagli__c ult : triggerNew) {
            if(ult.AQP_Stato__c=='Chiuso' && ult.AQP_Comune__c!=null) {
                caseRelList.add(ult.AQP_Case__c);
                caseComuneMap.put(ult.AQP_Case__c,ult.AQP_Comune__c);
            }
        }
        if(caseComuneMap.keySet().size()>0){
            List<AQP_Reparti__c> listReparti = [SELECT Id,AQP_Abitato_ID__c FROM AQP_Reparti__c WHERE AQP_Abitato_ID__c in: caseComuneMap.values()];
            for(AQP_Reparti__c reparto: listReparti){
                repartoIdMap.put(reparto.AQP_Abitato_ID__c,reparto.Id);
            }

            List<Case> caseUltList = [SELECT Id,AQP_Service_Point__c,AQP_Abitato__c FROM Case WHERE Id IN :caseRelList ];
            for (Case caseRelated:caseUltList){
                if(caseRelated.AQP_Service_Point__c == null && caseComuneMap.get(caseRelated.Id)!= null && repartoIdMap.get(caseComuneMap.get(caseRelated.Id))!= null){
                    caseRelated.AQP_Abitato__c = repartoIdMap.get(caseComuneMap.get(caseRelated.Id));
                    caseToUpdateList.add(caseRelated);
                }
            }
        }


        if(caseToUpdateList.size()>0){
            update caseToUpdateList;
        }
        */
    }

    //[START MOD RM 27/02/2024]  @Author:r.mauriello@almaviva.it @Description: CR BG-000708
    public static void afterUpdate(Map<Id, AQP_Ulteriori_Dettagli__c> triggerNewMap, Map<Id, AQP_Ulteriori_Dettagli__c> triggerOldMap) {
        Map<String, String> caseCodiceAtecoMap = new Map<String, String>();
        Set<String> caseToRollbackSet = new Set<String>();
        Set<Id> ultDettChiusiIdSet = new Set<Id>();
        //[START MOD RM 02/04/2024]  @Author:r.mauriello@almaviva.it @Description:BG-001096
        Map<String, String> caseEmailDinamicaMap = new Map<String, String>();
        for (AQP_Ulteriori_Dettagli__c udNew : triggerNewMap.values()) {
            System.debug('triggerNewMao: ' + udNew);
            System.debug('udNew.AQP_Stato__c: ' + udNew.AQP_Stato__c);
            System.debug('udNew.AQP_Tipo_di_scarico__c: ' + udNew.AQP_Tipo_di_scarico__c);
            //. Tale documentazione è vincolata al campo CODICE ATECO in caso di tipo scarico “Assimilabile al domestico
            if (udNew.AQP_Stato__c == AQP_Constants.ULTERIORI_DETTAGLI_STATO_CHIUSO && triggerOldMap.containsKey(udNew.Id) && triggerOldMap.get(udNew.Id).AQP_Stato__c != AQP_Constants.ULTERIORI_DETTAGLI_STATO_CHIUSO && udNew.AQP_Tipo_di_scarico__c != null && udNew.AQP_Tipo_di_scarico__c.equalsIgnoreCase('AT_RFADM')) {
                if (!caseCodiceAtecoMap.containsKey(udNew.AQP_Case__c) && udNew.AQP_Codice_Ateco__c != null) {
                    caseCodiceAtecoMap.put(udNew.AQP_Case__c, udNew.AQP_Codice_Ateco__c);
                }
            }

            //[START MOD RM 27/02/2024]  @Author:r.mauriello@almaviva.it @Description: Gestione riapertura ulteriori dettagli Passaggio da Chiuso ad Aperto
            if (udNew.AQP_Stato__c == AQP_Constants.ULTERIORI_DETTAGLI_STATO_APERTO && triggerOldMap.containsKey(udNew.Id) && triggerOldMap.get(udNew.Id).AQP_Stato__c == AQP_Constants.ULTERIORI_DETTAGLI_STATO_CHIUSO) {
                caseToRollbackSet.add(udNew.AQP_Case__c);
            }


            /** [START MOD FI 27/06/2024-12:18]  @Author:f.irrissuto@almaviva.it @Description: BG-001182 **/
            if (udNew.AQP_Stato__c == AQP_Constants.ULTERIORI_DETTAGLI_STATO_CHIUSO && triggerOldMap.containsKey(udNew.Id) && triggerOldMap.get(udNew.Id).AQP_Stato__c != AQP_Constants.ULTERIORI_DETTAGLI_STATO_CHIUSO) {
                ultDettChiusiIdSet.add(udNew.Id);
                caseEmailDinamicaMap.put(udNew.AQP_Case__c, udNew.AQP_Tipo_allaccio_da_realizzare__c);
            }
            /** [END MOD FI]  @Author:f.irrissuto@almaviva.it @Description: BG-001182 **/
        }

        if (!caseCodiceAtecoMap.isEmpty()) {
            gestisciDocumentiAggiuntivi(caseCodiceAtecoMap);
        }

        if (!caseToRollbackSet.isEmpty()) {
            gestisciRollbackCheckList(caseToRollbackSet);
        }

        //[START MOD RM 27/02/2024]  @Author:r.mauriello@almaviva.it @Description: Gestione riapertura ulteriori dettagli Passaggio da Chiuso ad Aperto
        if (!caseEmailDinamicaMap.isEmpty()) {
            populateDynamicEmailSubject(caseEmailDinamicaMap);
        }
        /** [START MOD FI 27/06/2024-14:30]  @Author:f.irrissuto@almaviva.it @Description: BG-001182 **/
        if (!ultDettChiusiIdSet.isEmpty()) {
            gestioneDocumentiObbligatori(ultDettChiusiIdSet);
        }
        /** [END MOD FI]  @Author:f.irrissuto@almaviva.it @Description: BG-001182 **/
    }

    public static void gestioneDocumentiObbligatori(Set<Id> ultDettIdSet) {
        List<AQP_Ulteriori_Dettagli__c> ultDettList = [SELECT Id, AQP_Case__r.AQP_Tassonomia__c, AQP_Case__c, AQP_Uso_Servizio__c, AQP_Tipo_Somministrazione__c,AQP_Tipo_di_scarico__c FROM AQP_Ulteriori_Dettagli__c WHERE Id IN :ultDettIdSet];
        if (!ultDettList.isEmpty()) {
            Set<Id> tassomiaSet = new Set<Id>(); // costruzione di un set che contiene tutte le tassonomie coinvolte
            for (AQP_Ulteriori_Dettagli__c ult : ultDettList) {
                if (!tassomiaSet.contains(ult.AQP_Case__r.AQP_Tassonomia__c)) {
                    tassomiaSet.add(ult.AQP_Case__r.AQP_Tassonomia__c);
                }
            }
            //System.debug('tassonomia set: '+tassomiaSet);
            if (!tassomiaSet.isEmpty()) {
                List<AQP_Checklist_Template__c> ckTemplateList = [SELECT Id, AQP_Attivo__c,AQP_Tassonomia__c,AQP_Tipo_Somministrazione__c,AQP_Uso_Servizio__c,Tipo_Refluo__c,AQP_Nome_Documento__c FROM AQP_Checklist_Template__c WHERE AQP_Tassonomia__c IN :tassomiaSet AND AQP_Attivo__c = TRUE];
                if (!ckTemplateList.isEmpty()) {
                    // Costruzione mappa: chiave: idTassonomia --- valore: List<AQP_Checklist_Template__c>
                    Map<Id, List<AQP_Checklist_Template__c>> idListCkTemplateMap = new Map<Id, List<AQP_Checklist_Template__c>>();
                    for (AQP_Checklist_Template__c ckTemp : ckTemplateList) {
                        if (!idListCkTemplateMap.containsKey(ckTemp.AQP_Tassonomia__c)) {
                            List<AQP_Checklist_Template__c> ckTmpList = new List<AQP_Checklist_Template__c>();
                            ckTmpList.add(ckTemp);
                            idListCkTemplateMap.put(ckTemp.AQP_Tassonomia__c, ckTmpList);
                        } else {
                            List<AQP_Checklist_Template__c> ckTmpExList = idListCkTemplateMap.get(ckTemp.AQP_Tassonomia__c);
                            ckTmpExList.add(ckTemp);
                        }
                    }
                    //System.debug('idListCkTemplateMap: '+idListCkTemplateMap);
                    // Costruzione mappa: chiave idCase --- valore: lista (string) di documenti obbligatori
                    Map<Id, List<String>> idCaseListaDocObblMap = new Map<Id, List<String>>();
                    for (AQP_Ulteriori_Dettagli__c ultDett : ultDettList) {
                        List<AQP_Checklist_Template__c> checkListTemplateList = idListCkTemplateMap.get(ultDett.AQP_Case__r.AQP_Tassonomia__c);
                        if (!checkListTemplateList.isEmpty()) {
                            for (AQP_Checklist_Template__c ckTmp : checkListTemplateList) {
                                if ((ckTmp.AQP_Tipo_Somministrazione__c != null && ckTmp.AQP_Uso_Servizio__c != null && ckTmp.Tipo_Refluo__c != null && ckTmp.AQP_Tipo_Somministrazione__c == ultDett.AQP_Tipo_Somministrazione__c && ckTmp.AQP_Uso_Servizio__c == ultDett.AQP_Uso_Servizio__c && ckTmp.Tipo_Refluo__c == ultDett.AQP_Tipo_di_scarico__c) || (ckTmp.AQP_Tipo_Somministrazione__c == null && ckTmp.AQP_Uso_Servizio__c != null && ckTmp.Tipo_Refluo__c != null && ckTmp.AQP_Uso_Servizio__c == ultDett.AQP_Uso_Servizio__c && ckTmp.Tipo_Refluo__c == ultDett.AQP_Tipo_di_scarico__c) || (ckTmp.AQP_Tipo_Somministrazione__c != null && ckTmp.AQP_Uso_Servizio__c == null && ckTmp.Tipo_Refluo__c != null && ckTmp.AQP_Tipo_Somministrazione__c == ultDett.AQP_Tipo_Somministrazione__c && ckTmp.Tipo_Refluo__c == ultDett.AQP_Tipo_di_scarico__c) || (ckTmp.AQP_Tipo_Somministrazione__c != null && ckTmp.AQP_Uso_Servizio__c != null && ckTmp.Tipo_Refluo__c == null && ckTmp.AQP_Tipo_Somministrazione__c == ultDett.AQP_Tipo_Somministrazione__c && ckTmp.AQP_Uso_Servizio__c == ultDett.AQP_Uso_Servizio__c) || (ckTmp.AQP_Tipo_Somministrazione__c != null && ckTmp.AQP_Uso_Servizio__c == null && ckTmp.Tipo_Refluo__c == null && ckTmp.AQP_Tipo_Somministrazione__c == ultDett.AQP_Tipo_Somministrazione__c) || (ckTmp.AQP_Tipo_Somministrazione__c == null && ckTmp.AQP_Uso_Servizio__c != null && ckTmp.Tipo_Refluo__c == null && ckTmp.AQP_Uso_Servizio__c == ultDett.AQP_Uso_Servizio__c) || (ckTmp.AQP_Tipo_Somministrazione__c == null && ckTmp.AQP_Uso_Servizio__c == null && ckTmp.Tipo_Refluo__c != null && ckTmp.Tipo_Refluo__c == ultDett.AQP_Tipo_di_scarico__c)) {
                                    if (idCaseListaDocObblMap.containsKey(ultDett.AQP_Case__c)) {
                                        List<String> docStringList = idCaseListaDocObblMap.get(ultDett.AQP_Case__c);
                                        docStringList.add(ckTmp.AQP_Nome_Documento__c);
                                    } else {
                                        List<String> docObblList = new List<String>();
                                        docObblList.add(ckTmp.AQP_Nome_Documento__c);
                                        idCaseListaDocObblMap.put(ultDett.AQP_Case__c, docObblList);
                                    }
                                }
                            }
                        }
                    }
                    //System.debug('idCaseListaDocObblMap: '+idCaseListaDocObblMap);
                    if (!idCaseListaDocObblMap.isEmpty()) {
                        List<AQP_Checklist_Item__c> ckItemList = [SELECT Id, AQP_Nome_Documento__c, AQP_Case__c,AQP_Obbligatorio_per_l_accettazione__c FROM AQP_Checklist_Item__c WHERE AQP_Case__c IN :idCaseListaDocObblMap.keySet()];
                        if (!ckItemList.isEmpty()) {
                            List<AQP_Checklist_Item__c> itemListToUpdate = new List<AQP_Checklist_Item__c>();
                            for (AQP_Checklist_Item__c item : ckItemList) {
                                List<String> docObbligatoriList = idCaseListaDocObblMap.get(item.AQP_Case__c);
                                if (!docObbligatoriList.isEmpty()) {
                                    for (String nomeDoc : docObbligatoriList) {
                                        if (item.AQP_Nome_Documento__c == nomeDoc) {
                                            item.AQP_ObbligatorioAccettazioneBack__c=item.AQP_Obbligatorio_per_l_accettazione__c;
                                            System.debug('Valore in back: '+item.AQP_ObbligatorioAccettazioneBack__c);
                                            item.AQP_Obbligatorio_per_l_accettazione__c = 'Y';
                                            System.debug('Nome documento con Y: '+nomeDoc);
                                            itemListToUpdate.add(item);
                                        }
                                    }
                                }
                            }
                            //System.debug('itemListToUpdate: '+itemListToUpdate);
                            if (!itemListToUpdate.isEmpty()) {
                                update itemListToUpdate;
                            }
                        }
                    }
                }
            }
        }
    }

    public static void gestisciDocumentiAggiuntivi(Map<String, String> caseCodiceAtecoMap) {
        try {
            Map<Id, AQP_Codici_Ateco__c> codiciAtecoMap = new Map<Id, AQP_Codici_Ateco__c>(
                [
                    SELECT Id, AQP_Codici_Documenti_Aggiuntivi__c
                    FROM AQP_Codici_Ateco__c
                    WHERE Id IN :caseCodiceAtecoMap.values() AND AQP_Codici_Documenti_Aggiuntivi__c != NULL
                ]
            );
            Map<Id, List<String>> codiciAtecoDocumentiMap = new Map<Id, List<String>>();
            for (AQP_Codici_Ateco__c cAteco : codiciAtecoMap.values()) {
                if (!codiciAtecoDocumentiMap.containsKey(cAteco.Id)) {
                    List<String> tempCodList = cAteco.AQP_Codici_Documenti_Aggiuntivi__c.split(';');
                    codiciAtecoDocumentiMap.put(cAteco.Id, tempCodList);
                }
            }

            //Recupero tutti i checklist Template
            Set<String> documentCodeSet = new Set<String>();
            if (!codiciAtecoDocumentiMap.isEmpty()) {
                for (List<String> documentList : codiciAtecoDocumentiMap.values()) {
                    documentCodeSet.addAll(documentList);
                }

                if (!documentCodeSet.isEmpty()) {
                    List<AQP_Checklist_Template__c> checkTemplateList = [
                        SELECT id, AQP_Tassonomia__r.AQP_Sopralluogo__c, AQP_Codice_Documento__c
                        FROM AQP_Checklist_Template__c
                        WHERE AQP_Codice_Documento__c IN :documentCodeSet
                    ];

                    if (!checkTemplateList.isEmpty()) {
                        Map<String, Boolean> codiceDocumentoSopralluogoMap = new Map<String, Boolean>();
                        for (AQP_Checklist_Template__c cTemplate : checkTemplateList) {
                            if (!codiceDocumentoSopralluogoMap.containsKey(cTemplate.AQP_Codice_Documento__c)) {
                                codiceDocumentoSopralluogoMap.put(cTemplate.AQP_Codice_Documento__c, cTemplate.AQP_Tassonomia__r.AQP_Sopralluogo__c);
                            }
                        }

                        List<AQP_Checklist_Item__c> checkListItemList = [
                            SELECT Id, AQP_Codice_Documento__c, AQP_Obbligatorio_per_l_accettazione__c, AQP_Obbligatorio_per_l_esecuzione__c, AQP_Case__r.AQP_Tassonomia__r.AQP_Sopralluogo__c
                            FROM AQP_Checklist_Item__c
                            WHERE AQP_Case__c IN :caseCodiceAtecoMap.keySet() AND AQP_Codice_Documento__c IN :documentCodeSet
                        ];
                        for (AQP_Checklist_Item__c checkItem : checkListItemList) {
                            if (codiceDocumentoSopralluogoMap.containsKey(checkItem.AQP_Codice_Documento__c)) {
                                //[START MOD RM 22/03/2024]  @Author:r.mauriello@almaviva.it @Description: Fix Flag Sopralluogo
                                if (checkItem?.AQP_Case__r?.AQP_Tassonomia__r?.AQP_Sopralluogo__c == true) {
                                    checkItem.AQP_Obbligatorio_per_l_esecuzione__c = 'Y';
                                } else {
                                    checkItem.AQP_Obbligatorio_per_l_accettazione__c = 'Y';
                                }
                                checkItem.AQP_Documento_Aggiuntivo__c = true;
                            }
                        }

                        if (!checkListItemList.isEmpty()) {
                            update checkListItemList;
                        }
                    }
                }
            }
        } catch (Exception ex) {
            AQP_ErrorLogUtility.createErrorLog('AQP_UlterioriDettagliTriggerHandler', 'gestisciDocumentiAggiuntivi', JSON.serialize(caseCodiceAtecoMap), ex.getMessage(), String.valueOf(ex.getLineNumber()), 'AQP_Log_RT');
        }
    }

    public static void gestisciRollbackCheckList(Set<String> caseSetId) {
        if (!caseSetId.isEmpty()) {
            //CONTROLLO I CHECKLIST ITEM CHE HANNO DOCUMENTI AGGIUNTIVI
            List<AQP_Checklist_Item__c> checkListItemToClear = [SELECT Id, AQP_Documento_Aggiuntivo__c, AQP_Obbligatorio_per_l_accettazione__c, AQP_Obbligatorio_per_l_esecuzione__c,AQP_ObbligatorioAccettazioneBack__c FROM AQP_Checklist_Item__c WHERE AQP_Case__c IN :caseSetId AND (AQP_Documento_Aggiuntivo__c = TRUE OR AQP_ObbligatorioAccettazioneBack__c != NULL)];
            for (AQP_Checklist_Item__c cH : checkListItemToClear) {
                if(cH.AQP_Documento_Aggiuntivo__c){
                cH.AQP_Documento_Aggiuntivo__c = false;
                cH.AQP_Obbligatorio_per_l_accettazione__c = 'N';
                cH.AQP_Obbligatorio_per_l_esecuzione__c = 'N';
                }else if(cH.AQP_ObbligatorioAccettazioneBack__c!=null){
                    cH.AQP_Obbligatorio_per_l_accettazione__c=cH.AQP_ObbligatorioAccettazioneBack__c;
            }
            }
            if (!checkListItemToClear.isEmpty()) {
                update checkListItemToClear;
            }
        }
    }

    //[START MOD RM 02/04/2024]  @Author:r.mauriello@almaviva.it @Description:BG-001096
    public static void populateDynamicEmailSubject(Map<String, String> caseImpiantoMap) {
        List<Case> caseUpdList= new List<Case>();
        List<Case> caseList = [SELECT Id, AQP_Processo__c, AQP_Oggetto_Email_Indicatore_Dinamico__c, AQP_Ticket_Id__c FROM Case WHERE Id IN :caseImpiantoMap.keySet()];
        if(!caseList.isEmpty()){
        for (Case c : caseList) {
                if (c.AQP_Processo__c != null && (c.AQP_Processo__c.equals(AQP_Constants.NOME_PROCESSO_NUOVO_ALLACCIO) ||c.AQP_Processo__c.equals(AQP_Constants.NOME_PROCESSO_INNOVAZIONE_PREVENTIVO) || c.AQP_Processo__c.equals(AQP_Constants.NOME_PROCESSO_INNOVAZIONE_VOLTURA))) {
                if (caseImpiantoMap.containsKey(c.Id)) {
                        if (caseImpiantoMap.get(c.Id) == 'I') { // INTEGRATO
                        c.AQP_Oggetto_Email_Indicatore_Dinamico__c = 'IA05CS_'+c.AQP_Ticket_Id__c+' e IA06CS_'+c.AQP_Ticket_Id__c;
                            caseUpdList.add(c);
                        } else if (caseImpiantoMap.get(c.Id) == 'A') { // IDRICO
                        c.AQP_Oggetto_Email_Indicatore_Dinamico__c = 'IA05CS_' + c.AQP_Ticket_Id__c;
                            caseUpdList.add(c);
                        } else if (caseImpiantoMap.get(c.Id) == 'F') { //FOGNANTE
                            c.AQP_Oggetto_Email_Indicatore_Dinamico__c = 'IA06CS_' + c.AQP_Ticket_Id__c;
                            caseUpdList.add(c);
                        }
                    }
                }
            }
            if(!caseUpdList.isEmpty()) {
                update caseUpdList;
        }
        }
    }
}