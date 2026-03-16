/**
 * Created by F.Irrissuto on 19/06/2023.
 */

public without sharing class AQP_ParereCISTriggerHandler {

    public static void afterUpdate(List<AQP_Parere_CIS__c> triggerNew) {
        Map<Id, AQP_Parere_CIS__c> caseParereChiusiCISMap = new Map<Id, AQP_Parere_CIS__c>();
        Map<Id, AQP_Parere_CIS__c> caseParereInAttesaCISMap = new Map<Id, AQP_Parere_CIS__c>();
        for (AQP_Parere_CIS__c parereCIS : triggerNew) {
            AQP_Parere_CIS__c parereCISOld = (AQP_Parere_CIS__c) Trigger.oldMap.get(parereCIS.Id);
            if (parereCISOld.AQP_Stato__c!=AQP_Constants.PARERE_STATO_CHIUSO && parereCIS.AQP_Stato__c == AQP_Constants.PARERE_STATO_CHIUSO) {
                caseParereChiusiCISMap.put(parereCIS.AQP_Case__c,parereCIS);
            }else if(parereCISOld.AQP_Stato__c!=AQP_Constants.PARERE_STATO_IN_ATTESA && parereCIS.AQP_Stato__c == AQP_Constants.PARERE_STATO_IN_ATTESA){
                caseParereInAttesaCISMap.put(parereCIS.AQP_Case__c, parereCIS);
            }
        }
        if (!caseParereChiusiCISMap.isEmpty()) {
            avanzaCase(caseParereChiusiCISMap);
            sendNotification(caseParereChiusiCISMap);
        }
        if(!caseParereInAttesaCISMap.isEmpty()){
            sendNotification(caseParereInAttesaCISMap);
        }

    }

    private static void avanzaCase(Map<Id, AQP_Parere_CIS__c> caseParereMap) {
        //**parte commentata -> include nel controllo la chiusura anche del parere SASCU
        List<Case> caseList = [SELECT Id, Status,AQP_Fase_Successiva__c,AQP_Operazione_Successiva__c FROM Case WHERE Id IN :caseParereMap.keySet()]; // lista di case che hanno un parereCIS chiuso
        Set<Id> IdcaseParereAETSet = new Set<Id> (); // set di tutti i case che hanno un parereAET chiuso
        List<AQP_Parere_AET__c> pareriAETList = [SELECT Id, AQP_Stato__c, AQP_Case__c FROM AQP_Parere_AET__c WHERE AQP_Case__c IN :caseParereMap.keySet() AND AQP_Stato__c = :AQP_Constants.PARERE_STATO_CHIUSO];
        if (!pareriAETList.isEmpty()) {
            for (AQP_Parere_AET__c parereAET : pareriAETList) {
                IdcaseParereAETSet.add(parereAET.AQP_Case__c);
            }
        }
        //Set<Id> IdcaseParereSASCUSet = new Set<Id> (); // set di tutti i case che hanno un parereSASCU chiuso
        /*List<AQP_Parere_SASCU__c> pareriSASCUList = [SELECT Id, AQP_Stato__c, AQP_Case__c FROM AQP_Parere_SASCU__c WHERE AQP_Case__c IN :caseParereMap.keySet() AND AQP_Stato__c = :AQP_Constants.PARERE_STATO_CHIUSO];
        if (!pareriSASCUList.isEmpty()) {
            for (AQP_Parere_SASCU__c parereSASCU : pareriSASCUList) {
                IdcaseParereSASCUSet.add(parereSASCU.AQP_Case__c);
            }
        }*/
        if (/*!IdcaseParereSASCUSet.isEmpty() && */!IdcaseParereAETSet.isEmpty()) {
            for (Case c : caseList) {
                if (/*IdcaseParereSASCUSet.contains(c.Id) &&*/ IdcaseParereAETSet.contains(c.Id)) {
                    System.debug('TriggerCIS '+c.Id);
                    AQP_Utility.riattivaMotoreAdminCallout(c.Id,'OK','AutorizzazioneScarico');
                }
            }
        }
    }

    public static void sendNotification(Map<Id, AQP_Parere_CIS__c> cParereMap) {
        Map<Id, Case> caseMap = new Map<Id, Case> ([SELECT Id, OwnerId,CaseNumber FROM Case WHERE Id IN :cParereMap.keySet()]);
        for (Id caseId : cParereMap.keySet()) {
            Set<String> recIds = new Set<String>();
            recIds.add(caseMap.get(caseId).OwnerId);
            String title = 'PARERE CIS '+cParereMap.get(caseId).AQP_Stato__c;
            String body = 'Il parere CIS relativo al caso numero: ' + caseMap.get(caseId).CaseNumber + ' è ' +cParereMap.get(caseId).AQP_Stato__c ;
            AQP_Utility.sendCustomNotification(cParereMap.get(caseId).Id, recIds, title, body);
        }
    }

}