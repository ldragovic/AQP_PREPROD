public with sharing class AQP_CreazioneUltDettagliCaseMigratiBatch implements Database.Batchable<sObject>, Database.Stateful {
    public Integer numeroCaseProcessati;
    public Database.QueryLocator start(Database.BatchableContext BC) {
        String fields = 'Id,Status,AQP_Migrato__c,AQP_Tassonomia__c,CaseNumber,AQP_Tassonomia__r.AQP_Record_Type_Ulteriori_Dettagli__c,(SELECT Id FROM Ulteriori_dettagli__r)';
        String filters = 'FROM Case WHERE AQP_Migrato__c = TRUE AND Status!=\'Chiuso\'';
        String query = 'SELECT' + ' ' + fields + ' ' + filters;
        numeroCaseProcessati=0;
        return Database.getQueryLocator(query);
    }
    public void execute(Database.BatchableContext BC, List<Case> caseList) {
        try {
            if(!caseList.isEmpty()){
                Set<Id> tassonomieIdSet = new Set<Id>();
                List<Case> caseToProcess = new List<Case>();
                for(Case c : caseList){
                    if(c.Ulteriori_dettagli__r.isEmpty()){
                        caseToProcess.add(c);
                        if(!tassonomieIdSet.contains(c.AQP_Tassonomia__c)){
                            tassonomieIdSet.add(c.AQP_Tassonomia__c);
                        }
                    }
                }
                if(!caseToProcess.isEmpty() && !tassonomieIdSet.isEmpty()){
                    Map<Id,AQP_Tassonomia__c> tassMapp = new Map<Id,AQP_Tassonomia__c>([SELECT Id,Name,AQP_Record_Type_Ulteriori_Dettagli__c FROM AQP_Tassonomia__c WHERE AQP_Record_Type_Ulteriori_Dettagli__c!=NULL AND Id IN: tassonomieIdSet]) ;
                    if(!tassMapp.isEmpty()){
                        Set<String> developerNameUltDettSet = new Set<String>();
                        for(Id tassId: tassMapp.keySet()){
                            if(!developerNameUltDettSet.contains(tassMapp.get(tassId).AQP_Record_Type_Ulteriori_Dettagli__c)){
                                developerNameUltDettSet.add(tassMapp.get(tassId).AQP_Record_Type_Ulteriori_Dettagli__c);
                            }
                        }
                        if(!developerNameUltDettSet.isEmpty()){
                            Map<String,Id> recordTypeMap = new Map<String,Id>();
                            List<RecordType> recordTypeList = [SELECT Id,DeveloperName FROM RecordType WHERE RecordType.DeveloperName IN:developerNameUltDettSet];
                            if(!recordTypeList.isEmpty()){
                                for(RecordType recordType : recordTypeList){
                                    recordTypeMap.put(recordType.DeveloperName,recordType.Id);
                                }
                                List<AQP_Ulteriori_Dettagli__c> ultDettList = new List<AQP_Ulteriori_Dettagli__c>();
                                for(Case caso: caseToProcess){
                                    if(tassMapp.containsKey(caso.AQP_Tassonomia__c)){
                                        AQP_Ulteriori_Dettagli__c udRecord = new AQP_Ulteriori_Dettagli__c();
                                        udRecord.Name = caso.CaseNumber + ' - Ulteriori Dettagli';
                                        udRecord.AQP_Stato__c = 'Aperto';
                                        udRecord.AQP_Case__c = caso.Id;
                                        if(recordTypeMap.containsKey(caso.AQP_Tassonomia__r.AQP_Record_Type_Ulteriori_Dettagli__c)){
                                            udRecord.RecordTypeId = recordTypeMap.get(caso.AQP_Tassonomia__r.AQP_Record_Type_Ulteriori_Dettagli__c);
                                            System.debug('REC_: '+recordTypeMap.get(caso.AQP_Tassonomia__r.AQP_Record_Type_Ulteriori_Dettagli__c));
                                        }
                                        numeroCaseProcessati++;
                                        ultDettList.add(udRecord);
                                    }
                                }
                                if(!ultDettList.isEmpty()){
                                    insert ultDettList;
                                    //System.debug('Lista di insert: '+JSON.serializePretty(ultDettList));
                                }
                            }
                        }
                    }
                }
            }
        } catch (Exception e) {
            System.debug('Exception : ' + e.getMessage() + ' at line : ' + e.getLineNumber());
        }
    }
    public void finish(Database.BatchableContext BC) {
        System.debug('[AQP_CreazioneUltDettagliCaseMigratiBatch] - finish - Inizio');
        AQP_Log__c logBatch = new AQP_Log__c();
        logBatch.RecordTypeId=AQP_Constants.logBatchRecordTypeId;
        logBatch.className__c = 'AQP_CreazioneUltDettagliCaseMigratiBatch';
        logBatch.methodName__c = 'Finish';
        logBatch.response__c= 'Numero case migrati processati: '+numeroCaseProcessati;
        insert logBatch;
        System.debug('[AQP_CreazioneUltDettagliCaseMigratiBatch] - finish - Fine');
    }
}