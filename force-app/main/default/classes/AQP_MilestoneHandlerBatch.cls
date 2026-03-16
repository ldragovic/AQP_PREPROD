public with sharing class AQP_MilestoneHandlerBatch implements Database.Batchable<sObject>, Database.Stateful {
    Set<Id> caseIdToEscalateSet = new Set<Id>();
    Set<Id> caseIdToNotifySet = new Set<Id>();
    Set<Id> amilNotifyedSet = new Set<Id>();
    public Database.QueryLocator start(Database.BatchableContext BC) {
        String query = 'SELECT Id,AQP_Arera_Notified__c, AQP_Expired__c,Active__c,Data_Scadenza__c,Case__c,Indicatore_Arera__r.Tempo_Notifica_Scadenza__c, DataScadenzaIndicatore__c, Indicatore_Arera__r.AQP_Business_Hours__c,Indicatore_Arera__r.Unita_di_tempo__c, AQP_Tempo_Rimanente__c  FROM AQP_AreraMilestoneItem__c WHERE Active__c=true AND AQP_Expired__c=false AND Indicatore_Arera__c!=null';

        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext BC, List<AQP_AreraMilestoneItem__c> scope) {
        for (AQP_AreraMilestoneItem__c amil : scope) {
            if (amil.Indicatore_Arera__r.AQP_Business_Hours__c != null && amil.Data_Scadenza__c != null) {
                Long remainingTime = BusinessHours.diff(amil.Indicatore_Arera__r.AQP_Business_Hours__c, System.now(), amil.Data_Scadenza__c);
                if (remainingTime <= 0) {
                    amil.AQP_Tempo_Rimanente__c = 'Indicatore Scaduto';
                    amil.AQP_Expired__c = true;
                    amil.Active__c = false;
                    caseIdToEscalateSet.add(amil.Case__c);
                } else {
                    if (amil.Indicatore_Arera__r.Unita_di_tempo__c != null) {
                        AQP_Gestione_Milestone__mdt mileSetting = AQP_Gestione_Milestone__mdt.getInstance('Gestione_Indicatori');
                        Decimal conversioneDurata;
                        if (amil.Indicatore_Arera__r.Unita_di_tempo__c.equalsIgnoreCase('Giorni')) {
                            conversioneDurata = mileSetting.Durata_giornata_lavorativa__c;
                        } else if (amil.Indicatore_Arera__r.Unita_di_tempo__c.equalsIgnoreCase('Ore')) {
                            conversioneDurata = 1;
                        } else if (amil.Indicatore_Arera__r.Unita_di_tempo__c.equalsIgnoreCase('Giorni solari')) {
                            conversioneDurata = mileSetting.Durata_giorno_solare__c;
                        }

                        Integer days = Integer.valueOf(Math.floor(remainingTime / (1000 * 60 * 60 * (Long) conversioneDurata)));

                        System.debug('RafDays: ' + days);
                        System.debug('RafScadenza: ' + amil.Indicatore_Arera__r.Tempo_Notifica_Scadenza__c);
                        System.debug('CaseId: ' + amil.Case__c);
                        if (amil.Indicatore_Arera__r.Tempo_Notifica_Scadenza__c != null && days < amil.Indicatore_Arera__r.Tempo_Notifica_Scadenza__c && amil.AQP_Arera_Notified__c == false) {
                            caseIdToNotifySet.add(amil.Case__c);
                            amilNotifyedSet.add(amil.Id);
                        } else {
                            //Integer days = Integer.valueOf(Math.floor(remainingTime / (1000 * 60 * 60 * (Long) conversioneDurata)));
                            Integer hours = Integer.valueOf(Math.floor((Math.mod(remainingTime, (1000 * 60 * 60 * (Long) conversioneDurata))) / (1000 * 60 * 60)));
                            Integer minutes = Integer.valueOf(Math.floor(Math.mod(remainingTime, (1000 * 60 * 60)) / (1000 * 60)));
                            Integer seconds = Integer.valueOf(Math.floor(Math.mod(remainingTime, (1000 * 60)) / 1000));

                            String giorniRimanenti = days != 1 ? ' Giorni ' : ' Giorno ';
                            String oreRimanenti = hours != 1 ? ' ore ' : ' ora ';
                            String minutiRimanenti = minutes != 1 ? ' minuti ' : ' minuto ';
                            String secondiRimanenti = seconds != 1 ? ' secondi ' : ' secondo ';
                            String tempoRimanente = days + giorniRimanenti + hours + oreRimanenti + minutes + minutiRimanenti + seconds + secondiRimanenti;
                            amil.AQP_Tempo_Rimanente__c = String.valueOf(tempoRimanente);
                        }
                    }
                }
            }
        }
        update scope;
    }

    public void finish(Database.BatchableContext BC) {
        List<Case> caseToEscalateList = [SELECT id, IsEscalated FROM Case WHERE Id IN :caseIdToEscalateSet AND isEscalated = FALSE AND Status != 'Chiuso'];
        for (Case c : caseToEscalateList) {
            c.IsEscalated = true;
        }
        update caseToEscalateList;

        List<Case> caseToNotifyList = [SELECT id, AQP_Arera_Notified__c, CaseNumber, OwnerId FROM Case WHERE Id IN :caseIdToNotifySet AND Status != 'Chiuso' AND AQP_Arera_Notified__c = FALSE];
        Map<String, User> caseIdUserMap = new Map<String, User>();
        Set<Id> OwnerIdSet = new Set<Id>();
        for (Case c : caseToNotifyList) {
            OwnerIdSet.add(c.OwnerId);
        }

        Map<Id, User> userToNotify = new Map<Id, User>([SELECT id, ManagerId FROM User WHERE Id IN :OwnerIdSet]);

        CustomNotificationType notificationType = [
            SELECT Id, DeveloperName
            FROM CustomNotificationType
            WHERE DeveloperName = 'AQP_CustomNotificationType'
        ];

        for (Case c : caseToNotifyList) {
            //c.AQP_Arera_Notified__c = true;
            String title = 'Avviso scadenza indicatore arera';
            String messageBody = 'Attenzione: un indicatore arera è in scadenza per il case numero ' + c.CaseNumber;
            Set<String> recipientsIds = new Set<String>();

            recipientsIds.add(c.OwnerId);
            if (userToNotify.containsKey(c.OwnerId) && userToNotify.get(c.OwnerId).ManagerId != null) {
                recipientsIds.add(userToNotify.get(c.OwnerId).ManagerId);
            }
            System.debug('RecipientsID: ' + recipientsIds);
            AQP_SendCustomNotificationUtility.notifyUsers(recipientsIds, c.Id, title, messageBody, notificationType.Id);
        }

        List<Case> caseToUpdateList = new List<Case>();
        caseToUpdateList.addAll(caseToEscalateList);
        caseToUpdateList.addAll(caseToNotifyList);
        if (!caseToUpdateList.isEmpty()) {
            update caseToUpdateList;
        }

        //Updato gli areraItem Notificati
        List<AQP_AreraMilestoneItem__c> amilNotifyedList = [SELECT id, AQP_Arera_Notified__c FROM AQP_AreraMilestoneItem__c WHERE Id IN :amilNotifyedSet];
        for (AQP_AreraMilestoneItem__c amil : amilNotifyedList) {
            amil.AQP_Arera_Notified__c = true;
        }
        if (!amilNotifyedList.isEmpty()) {
            update amilNotifyedList;
        }
    }
}