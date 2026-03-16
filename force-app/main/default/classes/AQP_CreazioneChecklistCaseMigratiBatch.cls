public with sharing class AQP_CreazioneChecklistCaseMigratiBatch implements Database.Batchable<sObject>, Database.Stateful {
    public Integer numeroCaseProcessati;
    public Database.QueryLocator start(Database.BatchableContext BC) {
        String fields = 'Id,AQP_Tassonomia__c';
        String filters = 'FROM Case where AQP_Migrato__c=TRUE AND Status!=\'Chiuso\' AND SFUrl__c=\'1\'';
        String query = 'SELECT' + ' ' + fields + ' ' + filters;
        numeroCaseProcessati = 0;
        return Database.getQueryLocator(query);
    }
    public void execute(Database.BatchableContext BC, List<Case> caseList) {
        try {
            if (!caseList.isEmpty()) {
                List<Case> caseToProcessList = new List<Case>();
                Set<Id> tassonomieChecklistIdSet = new Set<Id>();
                for (Case c : caseList) {
                    if (String.isNotEmpty(c.AQP_Tassonomia__c)) {
                        caseToProcessList.add(c);
                        numeroCaseProcessati++;
                        if (!tassonomieChecklistIdSet.contains(c.AQP_Tassonomia__c)) {
                            tassonomieChecklistIdSet.add(c.AQP_Tassonomia__c);
                        }
                    }
                }
                if (!tassonomieChecklistIdSet.isEmpty()) {
                    List<AQP_Checklist_Template__c> ckTemplateList = [SELECT Id, AQP_Tassonomia__c, AQP_Attivo__c, AQP_Nome_Documento__c, AQP_Destinazione_D_uso__c, AQP_Obbligatorio_per_l_accettazione__c, AQP_Obbligatorio_per_l_esecuzione__c, AQP_Codice_Documento__c FROM AQP_Checklist_Template__c WHERE AQP_Tassonomia__c IN :tassonomieChecklistIdSet];
                    Map<Id, List<AQP_Checklist_Template__c>> checkListTemplateTassonomieMap = new Map<Id, List<AQP_Checklist_Template__c>>();
                    for (AQP_Checklist_Template__c ckTemplate : ckTemplateList) {
                        if (checkListTemplateTassonomieMap.containsKey(ckTemplate.AQP_Tassonomia__c)) {
                            checkListTemplateTassonomieMap.get(ckTemplate.AQP_Tassonomia__c).add(ckTemplate);
                        } else {
                            List<AQP_Checklist_Template__c> checkTempList = new List<AQP_Checklist_Template__c>();
                            checkTempList.add(ckTemplate);
                            checkListTemplateTassonomieMap.put(ckTemplate.AQP_Tassonomia__c, checkTempList);
                        }
                    }
                    Set<AQP_Checklist_Item__c> ckItemSetToInsert = new Set<AQP_Checklist_Item__c>();
                    for (Case c : caseToProcessList) {
                        List<AQP_Checklist_Template__c> ckTempList = new List<AQP_Checklist_Template__c>();
                        if (checkListTemplateTassonomieMap.containsKey(c.AQP_Tassonomia__c)) {
                            ckTempList = checkListTemplateTassonomieMap.get(c.AQP_Tassonomia__c);
                            if (!ckTempList.isEmpty()) {
                                for (AQP_Checklist_Template__c ckT : ckTempList) {
                                    if (ckt.AQP_Attivo__c) {
                                        AQP_Checklist_Item__c ckItem = new AQP_Checklist_Item__c();
                                        ckItem.AQP_Case__c = c.Id;
                                        ckItem.AQP_Nome_Documento__c = ckT.AQP_Nome_Documento__c;
                                        ckItem.AQP_Destinazione_D_uso__c = ckT.AQP_Destinazione_D_uso__c;
                                        ckItem.AQP_Obbligatorio_per_l_accettazione__c = ckT.AQP_Obbligatorio_per_l_accettazione__c;
                                        ckItem.AQP_Obbligatorio_per_l_esecuzione__c = ckT.AQP_Obbligatorio_per_l_esecuzione__c;
                                        ckItem.AQP_Codice_Documento__c = ckT.AQP_Codice_Documento__c;
                                        if (!ckItemSetToInsert.contains(ckItem)) {
                                            ckItemSetToInsert.add(ckItem);
                                        }
                                    }
                                }
                            }
                        }
                    }
                    if (!ckItemSetToInsert.isEmpty()) {
                        List<AQP_Checklist_Item__c> itemChecklistToInsertList = new List<AQP_Checklist_Item__c>();
                        itemChecklistToInsertList.addAll(ckItemSetToInsert);
                        insert itemChecklistToInsertList;
                        System.debug('CkItemListInsert: ' + JSON.serializePretty(itemChecklistToInsertList));
                    }
                }
            }
        } catch (Exception e) {
            System.debug('Exception : ' + e.getMessage() + ' at line : ' + e.getLineNumber());
        }
    }
    public void finish(Database.BatchableContext BC) {
        System.debug('[AQP_CreazioneChecklistCaseMigratiBatch] - finish - Inizio');
        AQP_Log__c logBatch = new AQP_Log__c();
        logBatch.RecordTypeId = AQP_Constants.logBatchRecordTypeId;
        logBatch.className__c = 'AQP_InizializzazioneCaseMigratiBatch';
        logBatch.methodName__c = 'Finish';
        logBatch.response__c = 'Numero case processati: ' + numeroCaseProcessati;
        insert logBatch;
        System.debug('[AQP_CreazioneChecklistCaseMigratiBatch] - finish - Fine');
    }
}