public with sharing class AQP_ManageDummyLeadBatch implements Database.Batchable<SObject>, Database.Stateful, Schedulable {
    @TestVisible
    private Integer caseNumber;
    Integer dummyCapacity;
    @TestVisible
    private Exception ex;

    public Database.QueryLocator start(Database.BatchableContext btc) { 
        this.caseNumber = [SELECT COUNT() FROM Case WHERE AQP_Lead__r.AQP_IsDummy__c = TRUE];
        this.dummyCapacity = Integer.valueOf(AQP_DummyLeadCapacity__c.getInstance('MaxCapacity').AQP_Capacity__c);
        return Database.getQueryLocator([
            SELECT Id
            FROM Case
            WHERE AQP_Lead__r.AQP_IsDummy__c = TRUE AND Status = 'Chiuso'
            ORDER BY CreatedDate
        ]);
    }

    public void execute(Database.BatchableContext btc, List<Case> cases) {
        try {
            List<Case> casesToUpdate = new List<Case>();
            if (caseNumber >= dummyCapacity) {
                Set<Id> dummiesIds = (new Map<Id, Lead>([SELECT Id FROM Lead WHERE AQP_isActiveBasketLead__c = TRUE])).keySet();
                Integer numberOfDummies = dummiesIds.size();
                List<Case> dummyCases = [SELECT Id, AQP_Lead__c FROM Case WHERE AQP_Lead__c IN :dummiesIds];
                Map<Id, List<Case>> mapLeadIdCases = new Map<Id, List<Case>>();
                for (Id idDummy : dummiesIds) {
                    for (Case dummyCase : dummyCases) {
                        if (idDummy.equals(dummyCase.AQP_Lead__c)) {
                            if (!mapLeadIdCases.containsKey(idDummy)) {
                                mapLeadIdCases.put(idDummy, new List<Case>{ dummyCase });
                            } else {
                                List<Case> templist = mapLeadIdCases.get(idDummy);
                                templist.add(dummyCase);
                                mapLeadIdCases.put(idDummy, templist);
                            }
                        }
                    }
                }
                List<Lead> leadsToUpdate = new List<Lead>();
                Map<Id, Integer> capacityPerDummy = new Map<Id, Integer>();
                for (Id leadId : mapLeadIdCases.keySet()) {
                    if (mapLeadIdCases.get(leadId).size() < dummyCapacity) {
                        capacityPerDummy.put(leadId, mapLeadIdCases.get(leadId).size());
                    } else {
                        leadsToUpdate.add(new Lead(Id = leadId, AQP_isActiveBasketLead__c = false));
                    }
                }
                for (Id dummyId : capacityPerDummy.keySet()) {
                    Integer casesSize = cases.size();
                    if (casesSize == 0) {
                        break;
                    } else {
                        for (Integer i = 0; i < casesSize; i++) {
                            while (capacityPerDummy.get(dummyId) < dummyCapacity && cases.size() > 0) {
                                cases[i].AQP_Lead__c = dummyId;
                                cases[i].AccountId = null; //INFO
                                cases[i].ContactId = null;
                                capacityPerDummy.put(dummyId, capacityPerDummy.get(dummyId) + 1);
                                casesToUpdate.add(cases[i]);
                                cases.remove(i);
                            }
                            break;
                        }
                    }
                }
                if (cases.size() > 0) {
                    Lead newDummy = new Lead(
                        FirstName = 'Dummy',
                        LastName = 'Lead ' + (numberOfDummies + 1),
                        AQP_IsDummy__c = true,
                        Company = 'Company ' + (numberOfDummies + 1),
                        AQP_isActiveBasketLead__c = true
                    );
                    insert newDummy;
                    for (Case c : cases) {
                        c.AQP_Lead__c = newDummy.Id;
                        c.AccountId = null; //INFO
                        c.ContactId = null;
                        casesToUpdate.add(c);
                    }
                }
                update casesToUpdate;
                update leadsToUpdate;
            }
        } catch(Exception ex) {
            this.ex = ex;
        }
    }

    public void finish(Database.BatchableContext btc) {
        if (ex != null) {
            AQP_ErrorLogUtility.createErrorLog('AQP_ManageDummyLeadBatch', 'batch', '', ex.getMessage(), String.valueOf(ex.getLineNumber()), 'AQP_Log_RT');
        }       
    }

    public void execute(SchedulableContext sc) {
        Database.executeBatch(new AQP_ManageDummyLeadBatch());
    }

    public static void schedulerMethod() {
        String cron = '0 0 2 * * ?';
        System.schedule('AQP_ManageDummyLeadBatch Schedule Job', cron, new AQP_ManageDummyLeadBatch());
    }
}