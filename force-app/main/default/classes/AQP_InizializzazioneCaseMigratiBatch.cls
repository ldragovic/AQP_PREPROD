public with sharing class AQP_InizializzazioneCaseMigratiBatch implements Database.Batchable<sObject>, Database.Stateful {
    public Integer numeroCaseAssociatiCorrettamente;
    public Integer numeroCaseNonAssociatiCorrettamente;
    public Integer numeroCaseAggiornatiCorrettamente;
    public Integer numeroCaseNonAggiornatiCorrettamente;

    public Database.QueryLocator start(Database.BatchableContext BC) {
        String fields = 'Id,CaseNumber,Status,Tassonomia__c';
        String filters = Test.isRunningTest() ? 'FROM Case' : 'FROM Case WHERE Tassonomia__c!=null And AQP_Tassonomia__c=null And Status!=\'Chiuso\'';
        String query = 'SELECT' + ' ' + fields + ' ' + filters;
        numeroCaseAssociatiCorrettamente = 0;
        numeroCaseNonAssociatiCorrettamente = 0;
        numeroCaseAggiornatiCorrettamente = 0;
        numeroCaseNonAggiornatiCorrettamente = 0;
        return Database.getQueryLocator(query);
    }
    public void execute(Database.BatchableContext BC, List<Case> caseList) {
        try {
            if (!caseList.isEmpty()) {
                List<AQP_Tassonomia__c> tassList = [SELECT Id, Name, AQP_Macrocategoria__c, AQP_Categoria__c, AQP_Sottocategoria__c, Processo_picklist__c, AQP_Record_Type_DeveloperName__c,AQP_Steps__c FROM AQP_Tassonomia__c];
                if (!tassList.isEmpty()) {
                    Map<String, AQP_Tassonomia__c> tassonomiaMap = new Map<String, AQP_Tassonomia__c>();
                    Set<String> recordTypeDevName = new Set<String>();
                    for (AQP_Tassonomia__c tass : tassList) {
                        String s = tass.AQP_Macrocategoria__c + ' - ' + tass.AQP_Categoria__c + ' - ' + tass.AQP_Sottocategoria__c; //creo la chiave
                        if (!tassonomiaMap.containsKey(s)) {
                            tassonomiaMap.put(s, tass);
                        }
                        if (!recordTypeDevName.contains(tass.AQP_Record_Type_DeveloperName__c)) {
                            recordTypeDevName.add(tass.AQP_Record_Type_DeveloperName__c);
                        }
                    }
                    if (!recordTypeDevName.isEmpty()) {
                        List<Case> caseUpList = new List<Case>();
                        Map<String, Id> recordTypeMap = new Map<String, Id>();
                        List<RecordType> recordTypeList = [SELECT Id, DeveloperName FROM RecordType WHERE DeveloperName IN :recordTypeDevName];
                        for (RecordType rctype : recordTypeList) {
                            if (!recordTypeMap.containsKey(rctype.DeveloperName)) {
                                recordTypeMap.put(rctype.DeveloperName, rctype.Id);
                            }
                        }
                        for (Case c : caseList) {
                            if (tassonomiaMap.containsKey(c.Tassonomia__c)) {
                                c.AQP_Tassonomia__c = tassonomiaMap.get(c.Tassonomia__c).Id;
                                c.AQP_Processo__c = tassonomiaMap.get(c.Tassonomia__c).Processo_picklist__c;
                                c.RecordTypeId = recordTypeMap.get(tassonomiaMap.get(c.Tassonomia__c).AQP_Record_Type_DeveloperName__c);
                                c.Steps__c = tassonomiaMap.get(c.Tassonomia__c).AQP_Steps__c;
                                System.debug('CASE: ' + c.CaseNumber + ' -> Tassonomia associata Id: ' + tassonomiaMap.get(c.Tassonomia__c).Id + ' -> Processo associato: ' + tassonomiaMap.get(c.Tassonomia__c).Processo_picklist__c + ' -> RecordType associato: ' + recordTypeMap.get(tassonomiaMap.get(c.Tassonomia__c).AQP_Record_Type_DeveloperName__c)+' ***Steps: ' + tassonomiaMap.get(c.Tassonomia__c).AQP_Steps__c);
                                caseUpList.add(c);
                                numeroCaseAssociatiCorrettamente++;
                            } else {
                                numeroCaseNonAssociatiCorrettamente++;
                            }
                        }
                        if(!caseUpList.isEmpty()){
                           Database.SaveResult[] srList =Database.update(caseUpList,false);
                        }
                    }
                }
            }
        } catch (Exception e) {
            System.debug('Exception : ' + e.getMessage() + ' at line : ' + e.getLineNumber());
        }
    }
    public void finish(Database.BatchableContext BC) {
        System.debug('[AQP_InizializzazioneCaseMigratiBatch] - finish - Inizio');
        AQP_Log__c logBatch = new AQP_Log__c();
        logBatch.RecordTypeId=AQP_Constants.logBatchRecordTypeId;
        logBatch.className__c = 'AQP_InizializzazioneCaseMigratiBatch';
        logBatch.methodName__c = 'Finish';
        logBatch.response__c= '*** Numero di case Associati correttamente: '+numeroCaseAssociatiCorrettamente +' *** Numero di case non Associati correttamente: '+numeroCaseNonAssociatiCorrettamente;
        insert logBatch;
        System.debug('[AQP_InizializzazioneCaseMigratiBatch] - finish - Inizio');
    }
}