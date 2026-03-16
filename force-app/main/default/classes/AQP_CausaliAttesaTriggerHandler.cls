public with sharing class AQP_CausaliAttesaTriggerHandler {
    public static void afterUpdate(List<AQP_Causale_d_attesa__c> triggerNew) {
        List<Id> caseIdList = new List<Id>();
        for (AQP_Causale_d_attesa__c c : triggerNew) {
            if (c.AQP_Data_Chiusura__c <= Datetime.now() && !c.AQP_chiusura_automatica__c) {
                caseIdList.add(c.AQP_Case__c);
            }
        }
        if (!caseIdList.isEmpty()) {
            avanzaCase(caseIdList);
            sbloccaMilestone(caseIdList);
        }
    }

    /*public static void beforeUpdate(map<id, AQP_Causale_d_attesa__c> mapTriggerNew) {
        User currentUser = [SELECT Id,Profile.Name from User where Id=:UserInfo.getUserId()];
        map<Id,AQP_Causale_d_attesa__c> recs = new map<Id,AQP_Causale_d_attesa__c>([SELECT id, AQP_Case__r.OwnerId FROM AQP_Causale_d_attesa__c WHERE id = :mapTriggerNew.keySet()]);
        List<id> idUsers = new List<Id>();
        for (AQP_Causale_d_attesa__c rec : recs.values()) {
            idUsers.add(rec.AQP_Case__r.OwnerId);
        }
        Map<id, User> users = new Map<Id, User>([SELECT id, ManagerId FROM User WHERE id = :idUsers]);
        idUsers = new List<Id>();
        for (Id recId : mapTriggerNew.keySet()) {
            if(recs.containsKey(recId) && users.containsKey(recs.get(recId).AQP_Case__r.OwnerId)){
                USer u = users.get(recs.get(recId).AQP_Case__r.OwnerId);
                if (u.Id != UserInfo.getUserId() && u.ManagerId != UserInfo.getUserId() && currentUser.Profile.Name!='System Administrator' && currentUser.Profile.Name!='AQP_Mulesoft_Profile') {
                    mapTriggerNew.get(recId).addError('Non è possibile modificare il record se non hai in carico il Case');
                }
            }
        }
    }*/

    public static void afterInsert(List<AQP_Causale_d_attesa__c> triggerNew) {
        List<Id> casePotenzialiMileDaStoppare = new List<Id>();
        List<AQP_Causale_d_attesa__c> listNotifyAppuntamento = new List<AQP_Causale_d_attesa__c>();
        for (AQP_Causale_d_attesa__c causale : triggerNew) {
            if (causale.AQP_Blocca_Milestone__c) {
                casePotenzialiMileDaStoppare.add(causale.AQP_Case__c);
            }
            if (causale.AQP_Causale__c == 'Indisponibilità appuntamento') {
                listNotifyAppuntamento.add(causale);
            }
        }
        if (!listNotifyAppuntamento.isEmpty()) {
            createEventNotify(listNotifyAppuntamento);
        }
        if (!casePotenzialiMileDaStoppare.isEmpty()) {
            bloccaMilestone(casePotenzialiMileDaStoppare);
        }
    }

    private static void createEventNotify(List<AQP_Causale_d_attesa__c> listNotifyAppuntamento) {
        List<Event> eventsNotify = new List<Event>();
        for (AQP_Causale_d_attesa__c c : listNotifyAppuntamento) {
            Event e = new Event();
            e.WhatId = c.AQP_Case__c;
            e.StartDateTime = System.now();
            e.EndDateTime = System.now().addHours(2);
            e.IsReminderSet = true;
            e.Subject = 'Notifica Appuntamento';
            e.ReminderDateTime = e.EndDateTime;
            e.RecordTypeId = AQP_Constants.eventNotify_RecordTypeId;
            eventsNotify.add(e);
        }
        insert eventsNotify;
    }

    private static void bloccaMilestone(List<Id> caseMileDaBlocc) {
        List<AQP_AreraMilestoneItem__c> areraItemList = [
            SELECT Id, Case__c, Active__c, AQP_Suspended__c, AQP_Data_Sospensione__c
            FROM AQP_AreraMilestoneItem__c
            WHERE Active__c = TRUE AND Case__c IN :caseMileDaBlocc
        ];

        if (!areraItemList.isEmpty()) {
            for (AQP_AreraMilestoneItem__c itemArera : areraItemList) {
                itemArera.Active__c = false;
                itemArera.AQP_Suspended__c = true;
                itemArera.AQP_Blocco_Causale__c = true;
                itemArera.AQP_Data_Sospensione__c = System.now();
            }
        }
        update areraItemList;
    }

    private static void sbloccaMilestone(List<Id> caseMileDaSbloccareList) {
        List<AQP_AreraMilestoneItem__c> areraItemListSusp = [
            SELECT Id, Case__c, AQP_Blocco_Causale__c, AQP_Suspended__c, Indicatore_Arera__r.AQP_Business_Hours__c, AQP_Data_Sospensione__c, Data_Scadenza__c
            FROM AQP_AreraMilestoneItem__c
            WHERE AQP_Suspended__c = TRUE AND AQP_Blocco_Causale__c = TRUE AND Case__c IN :caseMileDaSbloccareList
        ];

        if (!areraItemListSusp.isEmpty()) {
            for (AQP_AreraMilestoneItem__c itemSusp : areraItemListSusp) {
                itemSusp.Active__c = true;
                itemSusp.AQP_Suspended__c = false;
                itemSusp.AQP_Blocco_Causale__c = false;
                itemSusp.Data_Scadenza__c = AQP_AreraMilestoneBusinessUtility.calcolaTempoSospensione(itemSusp, itemSusp.Indicatore_Arera__r.AQP_Business_Hours__c);
                itemSusp.AQP_Data_Sospensione__c = null;
            }
        }

        update areraItemListSusp;
    }

    private static void avanzaCase(List<Id> casePotDaAvanzareIdList) {
        Map<Id, Integer> mapCaseConCausaliAperte = new Map<Id, Integer>();
        Set<Id> caseIdDaSbloccare = new Set<Id>();
        List<AggregateResult> caseConCausaliAperte = [
            SELECT COUNT(Id) numeroCausali, AQP_Case__c
            FROM AQP_Causale_d_attesa__c
            WHERE AQP_Case__c IN :casePotDaAvanzareIdList AND (AQP_Data_Chiusura__c > TODAY OR AQP_Data_Chiusura__c = NULL)
            GROUP BY AQP_Case__c
        ];
        if (!caseConCausaliAperte.isEmpty()) {
            for (AggregateResult a : caseConCausaliAperte) {
                mapCaseConCausaliAperte.put((Id) a.get('AQP_Case__c'), (Integer) a.get('numeroCausali'));
            }
        }

        for (Id idCase : casePotDaAvanzareIdList) {
            if (!mapCaseConCausaliAperte.containsKey(idCase)) {
                caseIdDaSbloccare.add(idCase);
            }
        }

        if (!caseIdDaSbloccare.isEmpty()) {
            List<Case> caseDaSbloccare = [SELECT Id, Status FROM Case WHERE Id IN :caseIdDaSbloccare AND Status!='Chiuso'];
            for (Case c : caseDaSbloccare) {
                //PROBABILMENTE VA IN ASSEGNATO
                c.Status = AQP_Constants.CASE_STATO_ASSEGNATO;
                c.AQP_TechSkip__c = true;
            }
            update caseDaSbloccare;
        }
    }
}