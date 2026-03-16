/**
 * Created by Pi.Fiumara on 24/07/2023.
 */

public with sharing class AQP_AcceptCaseController {
    public class AQP_AcceptCaseResponse {
        @AuraEnabled
        public String message;

        @AuraEnabled
        public Boolean success;

        @AuraEnabled
        public Boolean isTicketTrasferiti;
    }

    @AuraEnabled
    public static AQP_AcceptCaseResponse checkCaseOwnership(String caseId) {
        try {
            AQP_AcceptCaseResponse checkResponse = new AQP_AcceptCaseResponse();
            checkResponse.success = false;
            checkResponse.message = 'Attenzione si è verificato un errore.Contattare il System Admin';
            User currentUser = [SELECT Id, Profile.Name FROM User WHERE Id = :UserInfo.getUserId()];
            List<Case> caseList = [SELECT id, OwnerId, Owner.Name, Owner.Type FROM Case WHERE Id = :caseId];
            if (!caseList.isEmpty() && currentUser != null) {
                if (caseList[0].OwnerId.equals(currentUser.Id)) {
                    checkResponse.message = 'Attenzione: Sei già Owner del Case';
                    return checkResponse;
                }else if (caseList[0].Owner.Type == 'Queue') {
                    List<QueueSObject> queueToTransferList = [
                        SELECT Queue.Id, Queue.Name, Queue.Type, Queue.DeveloperName
                        FROM QueueSObject
                        WHERE Queue.Type = 'Queue' AND Queue.Name = :caseList[0].Owner.Name
                        LIMIT 1
                    ];
                    if (!queueToTransferList.isEmpty()) {
                        List<GroupMember> membersList = [SELECT UserOrGroupId FROM GroupMember WHERE GroupId = :queueToTransferList[0].Queue.Id];
                        if (!membersList.isEmpty()) {
                            Set<Id> usersIdSet = new Set<Id>();
                            for (GroupMember member : membersList) {
                                if (String.isNotEmpty(member.UserOrGroupId)) {
                                    usersIdSet.add(member.UserOrGroupId);
                                }
                            }
                            if (!usersIdSet.isEmpty()) {
                                Map<Id, User> mapIdUser = new Map<Id, User>([SELECT Id, Name FROM User WHERE Id IN :usersIdSet]);
                                if (!mapIdUser.isEmpty()) {
                                    if (mapIdUser.containsKey(currentUser.Id)) {
                                        checkResponse.isTicketTrasferiti = true;
                                        checkResponse.success = true;
                                        checkResponse.message = 'Prendi in carico il case';
                                        return checkResponse;
                                    } else {
                                        checkResponse.message = 'Attenzione: Non puoi prendere in carico Case non appartenenti alla Coda';
                                        return checkResponse;
                                    }
                                }
                            }
                        }
                    } else {
                        checkResponse.message = 'Attenzione: Non puoi prendere in carico Case, coda non trovata';
                        return checkResponse;
                    }
                } else {
                    checkResponse.message = 'Attenzione non è possibile prendere in carico il Case, il case non e assegnato ad una coda';
                    return checkResponse;
                }
            }
            return checkResponse;
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_AcceptCaseController', 'checkCaseOwnership', JSON.serialize(caseId), e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static AQP_AcceptCaseResponse acceptCaseOwnership(String caseId) {
        AQP_AcceptCaseResponse resp = new AQP_AcceptCaseResponse();
        resp.success = false;
        try {
            User currentUser = [SELECT Id, Profile.Name FROM User WHERE Id = :UserInfo.getUserId()];
            List<Case> caseList = [SELECT id, OwnerId,isAllowAssignCase__c,Status,AQP_Step__c,AQP_Processo__c FROM Case WHERE Id = :caseId];
            if (!caseList.isEmpty()) {
                if(!caseList[0].isAllowAssignCase__c && caseList[0].AQP_Processo__c.equalsIgnoreCase('VerificaIncassi') && caseList[0].AQP_Step__c == 2){
                    if (caseList[0].Status == AQP_Constants.CASE_STATO_CHIUSO) {
                        resp.success = false;
                        resp.message = 'Non è possibile prendere in carico il Caso perché chiuso a valle della verifica incassi eseguita nei 15 giorni di attesa.';
                        return resp;
                    } else {
                        resp.success = false;
                        resp.message = 'Non è possibile prendere in carico il Caso perché non sono passati 15 giorni dalla data di pagamento';
                        return resp;
                    }
                }else{
                    caseList[0].OwnerId = currentUser.Id;
                    caseList[0].Status = AQP_Constants.CASE_STATO_PRESO_IN_CARICO;
                    caseList[0].AQP_TechSkip__c = true;
                    update caseList;
                    resp.success  = true;
                }
            }
            return resp;
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_AcceptCaseController', 'acceptCaseOwnership', JSON.serialize(caseId), e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            throw new AuraHandledException(e.getMessage());
        }
    }

    public static Map<String, List<String>> getCodaTrasferitiUserMap() {
        Map<String, List<String>> queueUserMap = new Map<String, List<String>>();

        List<QueueSObject> queueToTransfer = [
            SELECT Queue.Id, Queue.Name, Queue.Type
            FROM QueueSObject
            WHERE Queue.Type = 'Queue' AND Queue.DeveloperName = 'AQP_Coda_Attesa'
        ];

        if (queueToTransfer != null && !queueToTransfer.isEmpty()) {
            Set<Id> queueIdSet = new Set<Id>();
            for (QueueSObject q : queueToTransfer) {
                queueIdSet.add(q.Queue.Id);
            }

            List<GroupMember> utentiCodaTrasferimento = [
                SELECT UserOrGroupId, GroupId
                FROM GroupMember
                WHERE GroupId IN :queueIdSet
            ];

            if (utentiCodaTrasferimento != null && !utentiCodaTrasferimento.isEmpty()) {
                for (GroupMember member : utentiCodaTrasferimento) {
                    if (!queueUserMap.containsKey(member.groupId)) {
                        queueUserMap.put(member.groupId, new List<String>{ member.UserOrGroupId });
                    } else {
                        List<String> tempUserList = queueUserMap.get(member.groupId);
                        tempUserList.add(member.UserOrGroupId);
                        queueUserMap.put(member.groupId, tempUserList);
                    }
                }
            }
        }
        return queueUserMap;
    }

    @AuraEnabled
    public static void closeCaseAndUpdateTask(Id caseId) {
        // Query the case and task
        Case caseToUpdate = [SELECT Id, Status FROM Case WHERE Id = :caseId];
        List<Task> taskToUpdate = [SELECT Id, Subject, Status FROM Task WHERE WhatId = :caseId AND AQP_Tipo_Azione__c = 'Automatico' AND Status NOT IN ('Completed', 'Closed') LIMIT 1];
        Task task = null;
        if (taskToUpdate.size() > 0) {
            task = taskToUpdate[0];
        }
        // Update the Case
        caseToUpdate.Status = 'Chiuso';
        caseToUpdate.AQP_OrdineOperazione__c = '0';
        caseToUpdate.AQP_Fase__c = '0';

        // Update the Task
        if (task != null) {
            task.Status = 'Completed';
        }

        // Save both records
        update caseToUpdate;
        if (task != null) {
            update task;
        }
    }

    @AuraEnabled
    public static Boolean hasOpenTask(Id caseId) {
        // Controlla se c'è un Task con stato "Aperto" associato al Case
        Case c = [SELECT id, AQP_Processo__c FROM Case WHERE id = :caseId];
        Integer countTasks = [
            SELECT COUNT()
            FROM Task
            WHERE WhatId = :caseId AND AQP_Tipo_Azione__c = 'Automatico' AND Status NOT IN ('Completed', 'Closed')
        ]; // Aggiorna gli stati secondo la tua configurazione
        Boolean openTask = (countTasks > 0) && c.AQP_Processo__c == 'RichiestaInformazioneMulticanale';
        return openTask;
    }
}