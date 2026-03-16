/**
 * Created by F.Irrissuto on 19/06/2023.
 */

public without sharing class AQP_ParereAETTriggerHandler {
    public static void afterUpdate(List<AQP_Parere_AET__c> triggerNew) {
        Map<Id, AQP_Parere_AET__c> caseParereChiusiAetMap = new Map<Id, AQP_Parere_AET__c>();
        Map<Id, AQP_Parere_AET__c> caseParereInAttesaAetMap = new Map<Id, AQP_Parere_AET__c>();
        for (AQP_Parere_AET__c parereAET : triggerNew) {
            AQP_Parere_AET__c parereAETOld = (AQP_Parere_AET__c) Trigger.oldMap.get(parereAET.Id);
            if (parereAETOld.AQP_Stato__c!=AQP_Constants.PARERE_STATO_CHIUSO && parereAET.AQP_Stato__c == AQP_Constants.PARERE_STATO_CHIUSO) {
                caseParereChiusiAetMap.put(parereAET.AQP_Case__c, parereAET);
            }else if (parereAETOld.AQP_Stato__c!=AQP_Constants.PARERE_STATO_IN_ATTESA && parereAET.AQP_Stato__c == AQP_Constants.PARERE_STATO_IN_ATTESA){
                caseParereInAttesaAetMap.put(parereAET.AQP_Case__c, parereAET);
            }

        }
        if (!caseParereChiusiAetMap.isEmpty()) {
            avanzaCase(caseParereChiusiAetMap);
            sendNotification(caseParereChiusiAetMap);
        }
        if(!caseParereInAttesaAetMap.isEmpty()){
            sendNotification(caseParereInAttesaAetMap);
        }

    }


    private static void avanzaCase(Map<Id, AQP_Parere_AET__c> caseParereMap) {
        //**parte commentata -> include nel controllo la chiusura anche del parere SASCU
        List<Case> caseList = [SELECT Id, Status,AQP_Fase_Successiva__c,AQP_Operazione_Successiva__c FROM Case WHERE Id IN :caseParereMap.keySet()]; // lista di case che hanno un parereAET chiuso
        Set<Id> IdcaseParereCISSet = new Set<Id> (); // set di tutti i case che hanno un parereCIS chiuso
        List<AQP_Parere_CIS__c> pareriCISList = [SELECT Id, AQP_Stato__c, AQP_Case__c FROM AQP_Parere_CIS__c WHERE AQP_Case__c IN :caseParereMap.keySet() AND AQP_Stato__c = :AQP_Constants.PARERE_STATO_CHIUSO];
        if (!pareriCISList.isEmpty()) {
            for (AQP_Parere_CIS__c parereCIS : pareriCISList) {
                IdcaseParereCISSet.add(parereCIS.AQP_Case__c);
            }
        }
        //Set<Id> IdcaseParereSASCUSet = new Set<Id> (); // set di tutti i case che hanno un parereSASCU chiuso
        //List<AQP_Parere_SASCU__c> pareriSASCUList = [SELECT Id, AQP_Stato__c, AQP_Case__c FROM AQP_Parere_SASCU__c WHERE AQP_Case__c IN :caseParereMap.keySet() AND AQP_Stato__c = :AQP_Constants.PARERE_STATO_CHIUSO];
        /*if (!pareriSASCUList.isEmpty()) {
            for (AQP_Parere_SASCU__c parereSASCU : pareriSASCUList) {
                IdcaseParereSASCUSet.add(parereSASCU.AQP_Case__c);
            }
        }*/
        if (/*!IdcaseParereSASCUSet.isEmpty() &&*/!IdcaseParereCISSet.isEmpty()) {
            for (Case c : caseList) {
                if (/*IdcaseParereSASCUSet.contains(c.Id) && */IdcaseParereCISSet.contains(c.Id)) {
                    AQP_Utility.riattivaMotoreAdminCallout(c.Id,'OK','AutorizzazioneScarico');
                }
            }


        }
    }

    public static void sendNotification(Map<Id, AQP_Parere_AET__c> cParereMap) {
        Map<Id, Case> caseMap = new Map<Id, Case> ([SELECT Id, OwnerId,CaseNumber FROM Case WHERE Id IN :cParereMap.keySet()]);
        for (Id caseId : cParereMap.keySet()) {
            Set<String> recIds = new Set<String>();
            recIds.add(caseMap.get(caseId).OwnerId);
            String title = 'PARERE AET '+cParereMap.get(caseId).AQP_Stato__c;
            String body = 'Il parere AET relativo al caso numero: ' + caseMap.get(caseId).CaseNumber + ' è ' +cParereMap.get(caseId).AQP_Stato__c ;
            AQP_Utility.sendCustomNotification(cParereMap.get(caseId).Id, recIds, title, body);
        }
    }


}