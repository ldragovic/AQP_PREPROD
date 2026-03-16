public with sharing class AQP_GestioneMigrazioneBatch implements Schedulable, Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts {
    List<String> processiMigrati = new List<String>();
    Set<Id> caseMigratiIdList = new Set<Id>();
    String query;
    Boolean runAutomatic;
    List<String> processiDaEscludereList = new List<String>();

    public AQP_GestioneMigrazioneBatch() {
    }

    public AQP_GestioneMigrazioneBatch(Set<Id> IdList) {
        this.caseMigratiIdList = IdList;
    }

    //* Da usare per i processi di contrattualistica migrati
    public AQP_GestioneMigrazioneBatch(List<String> processiList) {
        this.processiMigrati = processiList;
    }

    //TODO Costruttore che prende tutti i processi automatici da avanzare
    public AQP_GestioneMigrazioneBatch(Boolean filterAutomatic, List<String> escludiProcessi) {
        this.runAutomatic = filterAutomatic;
        this.processiDaEscludereList = escludiProcessi;
    }

    public Database.QueryLocator start(Database.BatchableContext BC) {
        DateTime dt = Datetime.now().addMinutes(-30);
        System.debug(dt);
        List<Task> taskAutomatici = [SELECT Id, WhatId FROM Task WHERE AQP_Tipo_Azione__c = 'Automatico' AND Status = 'Open' AND CreatedDate < :dt];
        Set<Id> caseToRunSet = new Set<Id>();
        if (!taskAutomatici.isEmpty()) {
            for (Task t : taskAutomatici) {
                caseToRunSet.add(t.WhatId);
            }
            query = 'SELECT Id FROM CASE WHERE Id IN: caseToRunSet AND Status!=\'Chiuso\'';
        } else {
            throw new MigrationException('Nessun Ticket con Task Automatici trovati da lanciare');
        }

        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext BC, List<Case> scope) {
        for (Case c : scope) {
            Map<String, Object> ipInputAuto = new Map<String, Object>();
            Map<String, Object> ipOptions = new Map<String, Object>();
            ipInputAuto.put('caseId', c.Id);
            Map<String, Object> ipOutputAuto = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService('AQP_Motore_Automatico', ipInputAuto, ipOptions);
        }
    }

    public void finish(Database.BatchableContext BC) {
    }

    public class MigrationException extends Exception {
    }

    public void execute(SchedulableContext scon) {
        Database.executeBatch(new AQP_GestioneMigrazioneBatch(), 1);
    }
}