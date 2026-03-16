/**
 * Created by A.Musto on 22/03/2024.
 */

global without sharing class AQP_ScheduleBSJob implements Schedulable {

    global Map<String, List<AQP_Blocco_Sblocco__c>> bsMap;
    global List<Case> newCasesList;
    global Map<String, List<Fattura__c>> mapFattCase;

    global AQP_ScheduleBSJob(Map<String, List<AQP_Blocco_Sblocco__c>> bsMapCstr, List<Case> newCasesListCstr, Map<String, List<Fattura__c>> mapFattCaseCstr){
        bsMap = bsMapCstr;
        newCasesList = newCasesListCstr;
        mapFattCase = mapFattCaseCstr;
    }

    global void execute(SchedulableContext SC) {
        Id jobId = System.enqueueJob(new AQP_BSBatchCaseQueueable(newCasesList, bsMap, mapFattCase, 'Sblocco'));
    }
}