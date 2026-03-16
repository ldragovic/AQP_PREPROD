public with sharing class AQP_InizializzazioneStatoSPBatch implements Database.Batchable<sObject>, Database.Stateful {
    public Database.QueryLocator start(Database.BatchableContext BC) {
        String query = 'SELECT Id,AQP_Asset__r.vlocity_cmt__ServicePointId__r.AQP_Stato__c,AQP_Asset__r.vlocity_cmt__ServicePointId__c from Contract where AQP_Stato_Contratto__c!=\'05\' AND AQP_Asset__r.vlocity_cmt__ServicePointId__c!=null';
        return Database.getQueryLocator(query);
    }
    public void execute(Database.BatchableContext BC, List<Contract> contractList) {
        try {
            if(!contractList.isEmpty()) {
                Set<Id> servicePointsIdSet = new Set<Id>();
                for(Contract c: contractList) {
                    servicePointsIdSet.add(c.AQP_Asset__r.vlocity_cmt__ServicePointId__c);
                }
                if(!servicePointsIdSet.isEmpty()) {
                    List<vlocity_cmt__ServicePoint__c> servicePointsList = [SELECT Id,AQP_Stato__c FROM vlocity_cmt__ServicePoint__C WHERE Id IN :servicePointsIdSet];
                    if(!servicePointsList.isEmpty()){
                        for(vlocity_cmt__ServicePoint__c sp: servicePointsList){
                            sp.AQP_Stato__c=AQP_Constants.IMPIANTO_STATO_INSTALLATO;
                        }
                        update servicePointsList;
                    }
                }
            }
        } catch (Exception e) {
            System.debug('Exception : ' + e.getMessage() + ' at line : ' + e.getLineNumber());
        }
    }
    public void finish(Database.BatchableContext BC) {
    }
}