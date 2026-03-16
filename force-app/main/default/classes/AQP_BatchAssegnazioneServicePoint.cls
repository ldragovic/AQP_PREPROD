public with sharing class AQP_BatchAssegnazioneServicePoint implements Database.Batchable<sObject>, Database.Stateful {
    public Database.QueryLocator start(Database.BatchableContext BC) {
        String query = 'SELECT id,Status,CaseNumber,AQP_Contract__c,AQP_Service_Point__c,AQP_Contract__r.AQP_Asset__r.vlocity_cmt__ServicePointId__c,AQP_Contract__r.AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__PremisesId__r.AQP_Frazione__c,AQP_Abitato__c  FROM case WHERE AQP_Contract__c!=NULL AND AQP_Service_Point__c=NULL';
        return Database.getQueryLocator(query);
    }
    public void execute(Database.BatchableContext BC, List<Case> caseList) {
        try {
            if (!caseList.isEmpty()) {
                Map<Id, String> servicePointMap = new Map<Id, String>(); // chiave: servicePointId --- valore: city

                for (Case c : caseList) {
                    if (!servicePointMap.containsKey(c.AQP_Contract__r.AQP_Asset__r.vlocity_cmt__ServicePointId__c)) {
                        servicePointMap.put(c.AQP_Contract__r.AQP_Asset__r.vlocity_cmt__ServicePointId__c, c.AQP_Contract__r.AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__PremisesId__r.AQP_Frazione__c);
                    }
                }

                if (!servicePointMap.isEmpty()) {
                    Map<String, Id> abitatoMap = new Map<String, Id>(); // chiave: city --- valore: Id abitato

                    List<AQP_Reparti__c> repartoList = [SELECT Id, AQP_Comune__c FROM AQP_Reparti__c WHERE AQP_Comune__c IN :servicePointMap.values()];

                    if (!repartoList.isEmpty()) {
                        for (AQP_Reparti__c reparto : repartoList) {
                            abitatoMap.put(reparto.AQP_Comune__c.toUpperCase(), reparto.Id);
                        }

                        for (Case ticket : caseList) {
                            if (abitatoMap.containsKey(servicePointMap.get(ticket.AQP_Contract__r.AQP_Asset__r.vlocity_cmt__ServicePointId__c))) {
                                ticket.AQP_Service_Point__c = ticket.AQP_Contract__r.AQP_Asset__r.vlocity_cmt__ServicePointId__c;

                                if (String.isEmpty(ticket.AQP_Abitato__c)) {
                                    ticket.AQP_Abitato__c = abitatoMap.get(servicePointMap.get(ticket.AQP_Contract__r.AQP_Asset__r.vlocity_cmt__ServicePointId__c));
                                }

                                System.debug('CASE: ' + ticket.CaseNumber + ' SERVICE POINT ID: ' + ticket.AQP_Service_Point__c + ' ABITATO: ' + servicePointMap.get(ticket.AQP_Contract__r.AQP_Asset__r.vlocity_cmt__ServicePointId__c) + ' ID ABITATO: ' + ticket.AQP_Abitato__c);
                            }
                        }

                        update caseList;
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