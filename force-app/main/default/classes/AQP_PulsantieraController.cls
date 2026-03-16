/**
 * Created by A.Musto on 23/05/2023.
 */

public without sharing class AQP_PulsantieraController {
    public class contractAccountInfo {
        @AuraEnabled
        public String customerAccount { get; set; }
        @AuraEnabled
        public String billingAccount { get; set; }
        @AuraEnabled
        public String servicePoint { get; set; }
        @AuraEnabled
        public String abitato { get; set; }
    }

    @AuraEnabled
    public static Account getAccountInfo(String accountId) {
        return [SELECT Id, RecordType.DeveloperName, ParentId FROM Account WHERE Id = :accountId LIMIT 1];
    }

    @AuraEnabled
    public static string getObjectName(String recordId) {
        try {
            Id record = recordId;
            string objName = record.getSObjectType().getDescribe().getName();
            return objName;
        } catch (Exception e) {
            return 'HomePage';
        }
    }

    /*@AuraEnabled
    public static Map<String,Task> getTaskRelatedToCase(String recordId){
        List<Task> tList = [SELECT Id, Subject, AQP_Fase__c, AQP_OrdineOperazione__c, AQP_Task_Prec__c, Status FROM Task WHERE WhatId =: recordId ORDER BY CreatedDate DESC];
        Map<String,Task> mapToRet = new Map<String,Task>();

        for(Task t : tList){
            mapToRet.put(t.Id,t);
        }

        return  mapToRet;
    }*/

    /*@AuraEnabled
    public static List<String> getAllTipoRichiesta(){
        List<String> pickListValuesList= new List<String>();
        Schema.DescribeFieldResult fieldResult = Case.AQP_Macrocategoria__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        for( Schema.PicklistEntry pickListVal : ple){
            pickListValuesList.add(pickListVal.getValue());
        }

        pickListValuesList.sort();
        return pickListValuesList;
    }*/

    @AuraEnabled
    public static List<AQP_Configurazione_Pulsantiera__c> getButtonsByObjectPage(String objectPage, String accountRecordTypeName) {
        system.debug('objectPage: ' + objectPage + ' accountRecordTypeName: ' + accountRecordTypeName);
        List<AQP_Configurazione_Pulsantiera__c> buttonLabes = new List<AQP_Configurazione_Pulsantiera__c>();
        if (String.isBlank(accountRecordTypeName)) {
            buttonLabes = [SELECT Name, Tipo_Richiesta__c FROM AQP_Configurazione_Pulsantiera__c WHERE Pagina_Oggetto__c = :objectPage];
        } else {
            buttonLabes = [SELECT Name, Tipo_Richiesta__c FROM AQP_Configurazione_Pulsantiera__c WHERE Pagina_Oggetto__c = :objectPage AND Tipo_Account__c = :accountRecordTypeName];
        }
        system.debug('buttonLabes: ' + buttonLabes);
        return buttonLabes;
    }

    @AuraEnabled
    public static contractAccountInfo getContractInfo(String contractId) {
        Map<String, Id> mapAbitato = new Map<String, Id>();
        Map<String, String> servicePointCityMap = new Map<String, String>();
        contractAccountInfo cai = new contractAccountInfo();
        Contract c = new Contract();
        c = [SELECT Account.Account_RecordType_DevName__c, Account.Id, Account.ParentId, Account.RecordTypeId, AQP_Asset__r.vlocity_cmt__ServicePointId__c FROM Contract WHERE Id = :contractId LIMIT 1];
        if (c.Account.RecordTypeId == AQP_Constants.privatoAccountRecordTypeId || c.Account.RecordTypeId == AQP_Constants.paAccountRecordTypeId || c.Account.RecordTypeId == AQP_Constants.condominioAccountRecordTypeId || c.Account.RecordTypeId == AQP_Constants.impresaAccountRecordTypeId) {
            //in base al contratto devo capire l'account associato. Se customer, devo andare a pescare anche il billing
            //Se billing, il customer lo tengo nel parent.
            cai.customerAccount = c.AccountId;
            cai.billingAccount = [SELECT Id FROM Account WHERE ParentId = :c.AccountId AND Account.RecordTypeId = :AQP_Constants.billingAccountRecordTypeId LIMIT 1].Id;
        } else if (c.Account.RecordTypeId == AQP_Constants.billingAccountRecordTypeId) {
            cai.customerAccount = c.Account.ParentId;
            cai.billingAccount = c.Account.Id;
        }
        if (c.AQP_Asset__r.vlocity_cmt__ServicePointId__c != null) {
            cai.servicePoint = c.AQP_Asset__r.vlocity_cmt__ServicePointId__c;
            if (cai.servicePoint != null) {
                List<vlocity_cmt__ServicePoint__c> premiseQuery = [SELECT Id, vlocity_cmt__PremisesId__r.vlocity_cmt__City__c FROM vlocity_cmt__ServicePoint__c WHERE Id = :cai.servicePoint];
                for (vlocity_cmt__ServicePoint__c servicePointId : premiseQuery) {
                    if (premiseQuery.size() > 0) {
                        servicePointCityMap.put(servicePointId.Id, servicePointId.vlocity_cmt__PremisesId__r.vlocity_cmt__City__c);
                    }
                }
                List<AQP_Reparti__c> repartoList = [SELECT Id, AQP_Abitato_ID__c FROM AQP_Reparti__c WHERE AQP_Abitato_ID__c IN :servicePointCityMap.values()];
                for (AQP_Reparti__c reparto : repartoList) {
                    mapAbitato.put(reparto.AQP_Abitato_ID__c, reparto.Id);
                }
                if (mapAbitato.get(servicePointCityMap.get(cai.servicePoint)) != null) {
                    cai.abitato = mapAbitato.get(servicePointCityMap.get(cai.servicePoint));
                }
            }
        }
        system.debug('cai: ' + cai);
        return cai;
    }

    @AuraEnabled
    public static List<Task> getTaskRelatedToCase(String recordId) {
        return [SELECT Id, Subject, AQP_Fase__c, AQP_OrdineOperazione__c, AQP_Task_Prec__c, Status FROM Task WHERE WhatId = :recordId ORDER BY CreatedDate DESC];
    }

    @AuraEnabled
    public static Case getCaseInfo(String recordId) {
        return [SELECT Id, AQP_OrdineOperazione__c, AQP_Operazione_Successiva__c, AQP_Fase__c, AQP_Fase_Successiva__c, AQP_BillingAccount__c, AccountId, AQP_Contract__c FROM Case WHERE Id = :recordId LIMIT 1];
    }

    @AuraEnabled
    public static void goBackActionOnCaseSameStep(String recordId, String operation, String currentTaskId, String prevTaskId) {
        Case c = new Case();
        c.Id = recordId;
        c.AQP_OrdineOperazione__c = operation;

        update c;

        List<Task> tList = new List<Task>();
        Task currTask = new Task();
        currTask.Id = currentTaskId;
        currTask.Status = 'Backed';

        tList.add(currTask);

        Task prevTask = new Task();
        prevTask.Id = prevTaskId;
        prevTask.Status = 'Open';

        tList.add(prevTask);

        System.debug('##TList => ' + tList);

        update tList;
    }
}