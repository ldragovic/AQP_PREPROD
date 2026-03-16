/**
 * Created by A.Musto on 29/11/2023.
 */

public with sharing class AQP_BSBatchCaseQueueable implements Queueable, Database.AllowsCallouts {
    public Map<String, List<Fattura__c>> mapFattCase;
    public List<Case> cList;
    public Map<String, List<AQP_Blocco_Sblocco__c>> bsMap;
    public String nomeMetodoBS;

    public AQP_BSBatchCaseQueueable(List<Case> cListCstr, Map<String, List<AQP_Blocco_Sblocco__c>> bsMapCstr, Map<String, List<Fattura__c>> mapFattCaseCstr, String nomeMetodoBSCstr) {
        bsMap = bsMapCstr;
        cList = cListCstr;
        mapFattCase = mapFattCaseCstr;
        nomeMetodoBS = nomeMetodoBSCstr;
    }

    public void execute(QueueableContext context) {
        List<Case> newcList = new List<Case>();
        Case c = new Case();
        if (cList.size() == 1) {
            c = cList[0];
        } else if (cList.size() > 1) {
            for (Integer i = 0; i < cList.size(); i++) {
                if (i == 0) {
                    c = cList[i];
                } else {
                    newcList.add(cList[i]);
                }
            }
        } else {
            return;
        }

        List<AQP_Blocco_Sblocco__c> bsList = bsMap.get(c.AQP_Tassonomia__c);

        //Id jobId =  System.enqueueJob(new AQP_BSBatchQueueable(c,bsList,mapFattCase,nomeMetodoBS));
        sendBSBatchAsynchMode(JSON.serialize(c), JSON.serialize(bsList), JSON.serialize(mapFattCase), nomeMetodoBS);

        try {
            if (newcList.size() > 0) {
                Id jobId2 = System.enqueueJob(new AQP_BSBatchCaseQueueable(newcList, bsMap, mapFattCase, nomeMetodoBS));
            }
        } catch (Exception ex) {
            System.debug('LOG ERROR ENQUEUE');
        }
    }

    @Future(Callout=true)
    public static void sendBSBatchAsynchMode(String cStr, String bsListStr, String mapFattCaseStr, String nomeMetodo) {
        Case c = (Case) JSON.deserialize(cStr, Case.class);
        List<AQP_Blocco_Sblocco__c> bsList = (List<AQP_Blocco_Sblocco__c>) JSON.deserialize(bsListStr, List<AQP_Blocco_Sblocco__c>.class);
        Map<String, List<Fattura__c>> mapFattCase = (Map<String, List<Fattura__c>>) JSON.deserialize(mapFattCaseStr, Map<String, List<Fattura__c>>.class);
        Id jobId = System.enqueueJob(new AQP_BSBatchQueueable(c, bsList, mapFattCase, nomeMetodo));
    }
}