/**************
 *
 *
 *    *Authors: Raffaele Mauriello
 *    *Description: Classe per la gestione dei case da chiudere su SAP e gestione del retry dei preventivi scaduti
 *    *Data: 25/10/2023
 *    *TestClass
 *
 *
 *************/
public with sharing class AQP_ChiusuraSapBatch implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts {
    String tipoDocumento;

    public AQP_ChiusuraSapBatch(String documento) {
        this.tipoDocumento = documento;
    }

    public Database.QueryLocator start(Database.BatchableContext BC) {
        List<String> processiDaElaborare = new List<String>();
        processiDaElaborare.add(AQP_Constants.NUOVO_ALLACCIO_RECORDTYPEID);
        processiDaElaborare.add(AQP_Constants.INNOVAZIONE_CON_PREVENTIVO_RECORDTYPEID);
        processiDaElaborare.add(AQP_Constants.INNOVAZIONE_CON_VOLTURA_RECORDTYPEID);

        if (this.tipoDocumento.equalsIgnoreCase('P')) {
            String fields = 'Id,AQP_Processo__c,AQP_ChiusuraSAP__c,CaseNumber,AQP_TICKET_ID__c,AQP_Numero_Preventivo__c,AQP_Numero_Fattura__c,AQP_Service_Point__r.AQP_Codice_Impianto__c,AQP_Fase__c,AQP_OrdineOperazione__c,AQP_Fase_Successiva__c,AQP_Operazione_Successiva__c,AQP_Step__c,AQP_ChiusuraSapAvvenuta__c,Status,AQP_Gruppo_Lavorazione__c,AQP_Tassonomia__c,RecordTypeId';
            String filtersPreventivo = 'FROM Case WHERE  RecordTypeId IN: processiDaElaborare AND  AQP_ChiusuraSAP__c=true AND AQP_Preventivo_Scaduto__c=true AND AQP_ChiusuraSapAvvenuta__c=false';
            String queryPreventivo = 'Select' + ' ' + fields + ' ' + filtersPreventivo;
            return Database.getQueryLocator(queryPreventivo);
        } else if (this.tipoDocumento.equalsIgnoreCase('F')) {
            String fields = 'Id,AQP_Processo__c,AQP_ChiusuraSAP__c,CaseNumber,AQP_TICKET_ID__c,AQP_Numero_Preventivo__c,AQP_Numero_Fattura__c,AQP_Numero_Fattura_Unica__c,AQP_Service_Point__r.AQP_Codice_Impianto__c,AQP_Fase__c,AQP_OrdineOperazione__c,AQP_Fase_Successiva__c,AQP_Operazione_Successiva__c,AQP_Step__c,AQP_ChiusuraSapAvvenuta__c,Status,AQP_Gruppo_Lavorazione__c,AQP_Tassonomia__c,RecordTypeId';
            String filtersFatturazione = 'FROM Case WHERE  RecordTypeId IN: processiDaElaborare AND  AQP_ChiusuraSAP__c=true AND AQP_MAV_Scaduto__c=true AND AQP_ChiusuraSapAvvenuta__c=false';
            String queryFatturazione = 'Select' + ' ' + fields + ' ' + filtersFatturazione;
            return Database.getQueryLocator(queryFatturazione);
        } else {
            return null;
        }
    }

    public void execute(Database.BatchableContext BC, List<Case> caseList) {
        try {
            AQP_ChiusuraAnticipataSapWS.chiusuraAnticipataResponse responseList = (AQP_ChiusuraAnticipataSapWS.chiusuraAnticipataResponse) AQP_ChiusuraAnticipataSapWS.chiusuraAnticipataSapBulk(caseList, this.tipoDocumento);
            Map<String, Case> caseNumberCaseMap = new Map<String, Case>();
            List<Case> caseOKList = new List<Case>();
            List<Case> caseKOList = new List<Case>();
            Set<Id> caseIdSet = new Set<Id>();
            Set<Id> tassonomieIdSet = new Set<Id>();
                for (Case c : caseList) {
                    if (!caseNumberCaseMap.containsKey(c.AQP_TICKET_ID__c)) {
                        caseNumberCaseMap.put(c.AQP_TICKET_ID__c, c);
                    }
                    }

            List<Case> caseToUpdate = new List<Case>();
                    System.debug('ResponseSAP: ' + JSON.serializePretty(responseList));
                    for (AQP_ChiusuraAnticipataSapWS.chiusuraResponse cResp : responseList.ChiusuraResponse) {
                        if (cResp.ESITO != null && caseNumberCaseMap.containsKey(cResp.CaseNumber)) {
                    caseIdSet.add(caseNumberCaseMap.get(cResp.CaseNumber).Id);
                    if (!tassonomieIdSet.contains(caseNumberCaseMap.get(cResp.CaseNumber).AQP_Tassonomia__c)) {
                        tassonomieIdSet.add(caseNumberCaseMap.get(cResp.CaseNumber).AQP_Tassonomia__c);
                    }
                    if (cResp.ESITO.equalsIgnoreCase('OK')) {
                        caseOKList.add(caseNumberCaseMap.get(cResp.CaseNumber));
                    } else if (cResp.ESITO.equalsIgnoreCase('KO')) {
                                caseKOList.add(caseNumberCaseMap.get(cResp.CaseNumber));
                            }
                        }
                    }
            if (!caseIdSet.isEmpty() && !caseKOList.isEmpty()) {
                chiudiTask(caseIdSet);
                        instradaMotore(caseKOList, 'KO');
                    }
            if (!caseIdSet.isEmpty() && !caseOKList.isEmpty() && !tassonomieIdSet.isEmpty()) {
                chiudiTask(caseIdSet);
                creaCausaliAttesaWF(caseOKList, tassonomieIdSet);
                instradaMotore(caseOKList, 'OK');
                }

            if (!caseToUpdate.isEmpty()) {
                update caseToUpdate;
            }
        } catch (Exception ex) {
            AQP_ErrorLogUtility.createErrorLog('AQP_ChiusuraSapBatch', 'execute', string.valueOf(caseList), ex.getMessage(), String.valueOf(ex.getLineNumber()), 'AQP_Log_RT');
        }
    }

    public void finish(Database.BatchableContext BC) {
    }

    public static void chiudiTask(Set<Id> caseIdSet) {
        List<Task> taskList = [SELECT Id, WhatId, Status FROM Task WHERE WhatId IN :caseIdSet AND Status = 'Open'];
        if (!taskList.isEmpty()) {
            for (Task t : taskList) {
                t.Status = 'Completed';
            }
            update taskList;
        }
    }

    public static void creaCausaliAttesaWF(List<Case> cList, Set<Id> tassIdSet) {
        List<AQP_Motivo_Attesa__c> motAttList = [
            SELECT Id, AQP_Tassonomia__c, AQP_Stato__c, AQP_Causale__c, AQP_Responsabilit__c, AQP_Blocca_Mailestone__c
            FROM AQP_Motivo_Attesa__c
            WHERE AQP_Tassonomia__c IN :tassIdSet AND AQP_Stato__c = :AQP_Constants.MOTIVO_ATTESA_STATO_ATTIVO AND AQP_Causale__c = 'In attesa Esito WF SAP' AND AQP_Responsabilit__c = 'AQP'
        ];
        if (!motAttList.isEmpty()) {
            Map<Id, AQP_Motivo_Attesa__c> motAttMap = new Map<Id, AQP_Motivo_Attesa__c>();
            for (AQP_Motivo_Attesa__c motAtt : motAttList) {
                if (!motAttMap.containsKey(motAtt.AQP_Tassonomia__c)) {
                    motAttMap.put(motAtt.AQP_Tassonomia__c, motAtt);
                }
            }
            List<AQP_Causale_d_attesa__c> causAttList = new List<AQP_Causale_d_attesa__c>();
            for (Case tkt : cList) {
                AQP_Causale_d_attesa__c causale = new AQP_Causale_d_attesa__c();
                causale.AQP_Case__c = tkt.Id;
                causale.AQP_Motivo_Attesa__c = motAttMap.get(tkt.AQP_Tassonomia__c).Id;
                causale.AQP_Blocca_Milestone__c = motAttMap.get(tkt.AQP_Tassonomia__c).AQP_Blocca_Mailestone__c;
                causale.AQP_Stato_Case__c = tkt.Status;
                causale.AQP_Step_avanzamento__c = String.valueOf(tkt.AQP_Step__c);
                causale.AQP_Gruppo__c = tkt.AQP_Gruppo_Lavorazione__c;
                causAttList.add(causale);
            }
            if (!causAttList.isEmpty()) {
                insert causAttList;
            }
        } else {
            AQP_ErrorLogUtility.createErrorLog('AQP_ChiusuraSapBatch', 'creaCausaliAttesaWF', 'caseIdList: ' + cList, 'Causale d\'attesa "In attesa Esito WF" non trovata o non attiva', 'Causale:In attesa Esito WF - Responsabilità:AQP', 'AQP_Log_RT');
        }
    }

    public static void instradaMotore(List<Case> caseList, String esito) {
        List<Task> taskToInsert = new List<Task>();
        List<Case> caseToUpdate = new List<Case>();
        List<Group> queueAMSList = [SELECT Id, DeveloperName FROM Group WHERE Type = 'Queue' AND DeveloperName = 'AQP_AMS_CRM'];
        for (Case c : caseList) {
            if (esito.equalsIgnoreCase('OK')) {
                if (c.RecordTypeId == AQP_Constants.NUOVO_ALLACCIO_RECORDTYPEID) {
                    Task t = new Task();
                    t.AQP_Azione__c = 'RiattivaCase';
                    t.AQP_Fase__c = '6';
                    t.AQP_OrdineOperazione__c = '5';
                    t.AQP_Fase_Successiva__c = '6#6#6#6';
                    t.AQP_Operazione_Successiva__c = '5#8#6#7';
                    t.AQP_Parametri__c = 'Attesa ESITO WF#OK#KO CEC#KO CONT';
                    t.Status = 'Open';
                    t.AQP_Tipo_Azione__c = 'Manuale';
                    t.Subject = 'In attesa Esito SAP';
                    t.WhatId=c.Id;
                    c.AQP_Azione_corrente__c = t.AQP_Azione__c;
                    c.AQP_Fase__c = '6';
                    c.AQP_OrdineOperazione__c = '5';
                    c.AQP_Fase_Successiva__c = '6#6#6#6';
                    c.AQP_Operazione_Successiva__c = '5#8#6#7';
                    c.AQP_Step__c = 6;
                    c.AQP_ChiusuraSAP__c = false;
                    c.AQP_ChiusuraSapAvvenuta__c = true;
                    c.Status = AQP_Constants.CASE_STATO_IN_ATTESA;
                    taskToInsert.add(t);
                    caseToUpdate.add(c);
                } else if (c.RecordTypeId == AQP_Constants.INNOVAZIONE_CON_PREVENTIVO_RECORDTYPEID || c.RecordTypeId == AQP_Constants.INNOVAZIONE_CON_VOLTURA_RECORDTYPEID) {
                    Task t = new Task();
                    t.AQP_Azione__c = 'RiattivaCase';
                    t.AQP_Fase__c = '9';
                    t.AQP_OrdineOperazione__c = '5';
                    t.AQP_Fase_Successiva__c = '9#9#9#9';
                    t.AQP_Operazione_Successiva__c = '5#8#6#7';
                    t.AQP_Parametri__c = 'Attesa ESITO WF#OK#KO CEC#KO CONT';
                    t.Status = 'Open';
                    t.AQP_Tipo_Azione__c = 'Manuale';
                    t.Subject = 'In attesa Esito SAP';
                    t.WhatId=c.Id;
                    c.AQP_Azione_corrente__c = t.AQP_Azione__c;
                    c.AQP_Fase__c = '9';
                    c.AQP_OrdineOperazione__c = '5';
                    c.AQP_Fase_Successiva__c = '9#9#9#9';
                    c.AQP_Operazione_Successiva__c = '5#8#6#7';
                    c.AQP_Step__c = 9;
                    c.AQP_ChiusuraSAP__c = false;
                    c.AQP_ChiusuraSapAvvenuta__c = true;
                    c.Status = AQP_Constants.CASE_STATO_IN_ATTESA;
                    taskToInsert.add(t);
                    caseToUpdate.add(c);
                }
            } else if (esito.equalsIgnoreCase('KO')) {
                if (!queueAMSList.isEmpty()) {
                    c.OwnerId = queueAMSList[0].Id;
                }
                if (c.RecordTypeId == AQP_Constants.NUOVO_ALLACCIO_RECORDTYPEID) {
                    Task t = new Task();
                    t.AQP_Azione__c = 'SceltaAzione';
                    t.AQP_Fase__c = '6';
                    t.AQP_OrdineOperazione__c = '1';
                    t.AQP_Fase_Successiva__c = '6';
                    t.AQP_Operazione_Successiva__c = '2';
                    t.AQP_Parametri__c = 'Errore nell\'integrazione Chiusura Anticipata SAP- premere avanti per riprovare la chiamata';
                    t.Status = 'Open';
                    t.AQP_Tipo_Azione__c = 'Manuale';
                    t.Subject = 'Prossima Azione';
                    t.WhatId=c.Id;
                    c.AQP_Azione_corrente__c = t.AQP_Azione__c;
                    c.AQP_Fase__c = '6';
                    c.AQP_OrdineOperazione__c = '1';
                    c.AQP_Fase_Successiva__c = '6';
                    c.AQP_Operazione_Successiva__c = '2';
                    c.AQP_Step__c = 6;
                    c.AQP_ChiusuraSAP__c = false;
                    c.AQP_ChiusuraSapAvvenuta__c = true;
                    taskToInsert.add(t);
                    caseToUpdate.add(c);
                } else if (c.RecordTypeId == AQP_Constants.INNOVAZIONE_CON_PREVENTIVO_RECORDTYPEID || c.RecordTypeId == AQP_Constants.INNOVAZIONE_CON_VOLTURA_RECORDTYPEID) {
                    Task t = new Task();
                    t.AQP_Azione__c = 'SceltaAzione';
                    t.AQP_Fase__c = '9';
                    t.AQP_OrdineOperazione__c = '1';
                    t.AQP_Fase_Successiva__c = '9';
                    t.AQP_Operazione_Successiva__c = '2';
                    t.AQP_Parametri__c = 'Errore nell\'integrazione Chiusura Anticipata SAP- premere avanti per riprovare la chiamata';
                    t.Status = 'Open';
                    t.AQP_Tipo_Azione__c = 'Manuale';
                    t.Subject = 'Prossima Azione';
                    t.WhatId=c.Id;
                    c.AQP_Azione_corrente__c = t.AQP_Azione__c;
                    c.AQP_Fase__c = '9';
                    c.AQP_OrdineOperazione__c = '1';
                    c.AQP_Fase_Successiva__c = '9';
                    c.AQP_Operazione_Successiva__c = '2';
                    c.AQP_Step__c = 9;
                    c.AQP_ChiusuraSAP__c = false;
                    c.AQP_ChiusuraSapAvvenuta__c = true;
                    taskToInsert.add(t);
                    caseToUpdate.add(c);
                }
            }
        }
        if (!taskToInsert.isEmpty()) {
            insert taskToInsert;
        }
        if (!caseToUpdate.isEmpty()) {
            update caseToUpdate;
        }
    }
}