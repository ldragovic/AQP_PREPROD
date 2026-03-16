public class AQP_ScadenzaFatturaMAVBatch implements Schedulable, Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts {
    Boolean isException = false;
    public static String nuovoAllaccioId;
    public static String innovazionePreventivoId;
    public static String volturaInnovazionePreventivoId;
    public static String caseStatus;
    public Database.QueryLocator start(Database.BatchableContext BC) {
        Date yesterday = Date.today().addDays(-1);

        nuovoAllaccioId = AQP_Constants.NUOVO_ALLACCIO_RECORDTYPEID;
        innovazionePreventivoId = AQP_Constants.INNOVAZIONE_CON_PREVENTIVO_RECORDTYPEID;
        volturaInnovazionePreventivoId = AQP_Constants.INNOVAZIONE_CON_VOLTURA_RECORDTYPEID;
        caseStatus = 'Chiuso';
        List<String> recordTypeList = new List<String>();
        recordTypeList.add(nuovoAllaccioId);
        recordTypeList.add(innovazionePreventivoId);
        recordTypeList.add(volturaInnovazionePreventivoId);
        String query = 'SELECT id, RecordTypeId,AQP_ModificaImpianto__c,AQP_TICKET_ID__c, Status, AQP_Processo__c, AQP_Service_Point__r.AQP_Codice_Impianto__c, AQP_Numero_Preventivo__c, AQP_Numero_Fattura__c, AQP_Data_Scadenza_MAV__c, AQP_Pagamento_avvenuto__c, AQP_MAV_Scaduto__c,AQP_Data_Scadenza_Preventivo__c,AQP_Service_Point__r.vlocity_cmt__InstallationType__c FROM Case WHERE RecordTypeId IN :recordTypeList AND AQP_Data_Scadenza_MAV__c = ' + String.valueOf(yesterday) + ' AND AQP_MAV_Scaduto__c = false AND AQP_Pagamento_avvenuto__c = false AND Status!=:caseStatus';
        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext BC, List<Case> scope) {
        try {
            Case caseToCheck = new Case();
            if (scope.size() > 0) {
                caseToCheck = scope.get(0);
                volturaInnovazionePreventivoId = AQP_Constants.INNOVAZIONE_CON_VOLTURA_RECORDTYPEID;
                Boolean checkModificaImpianto = false;
                if (caseToCheck.RecordTypeId == volturaInnovazionePreventivoId) {
                    checkModificaImpianto=AQP_Utility.checkModificaImpianto(caseToCheck);
                }
                if (checkModificaImpianto) {
                    chiudiTask(caseToCheck);
                    instradaMotore(caseToCheck);
                }else{
                    AQP_AnnullamentoLavoriAqpTech.Response respFromAQPTech = AQP_AnnullamentoLavoriAqpTech.setAnnullamentoLavori(caseToCheck.AQP_TICKET_ID__c, 'MAV/fattura scaduto');
                    AQP_ErrorLogUtility.createErrorLog('AQP_ScadenzaFatturaMavBatch - set annullamento lavori', 'setAnnullamentoLavori', JSON.serialize(caseToCheck.AQP_TICKET_ID__c+' - MAV/fattura scaduto'), JSON.serialize(respFromAQPTech), '0', 'AQP_Log_RT');
                    if(respFromAQPTech.IntegrationStatus.equalsIgnoreCase('OK')){
                     caseToCheck.AQP_Inviato_AQP_Tech_Annullamento_Lavori__c=true;
                    }
                    caseToCheck.AQP_MAV_Scaduto__c = true;
                    caseTOCheck.AQP_ChiusuraSAP__c = true;
                    update caseToCheck;
                }
            }
        } catch (Exception e) {
            isException = true;
        }
    }

    public void finish(Database.BatchableContext BC) {
        Date yesteday = Date.today().addDays(-1);
        nuovoAllaccioId = AQP_Constants.NUOVO_ALLACCIO_RECORDTYPEID;
        innovazionePreventivoId = AQP_Constants.INNOVAZIONE_CON_PREVENTIVO_RECORDTYPEID;
        volturaInnovazionePreventivoId = AQP_Constants.INNOVAZIONE_CON_VOLTURA_RECORDTYPEID;
        List<String> recordTypeList = new List<String>();
        recordTypeList.add(nuovoAllaccioId);
        recordTypeList.add(innovazionePreventivoId);
        recordTypeList.add(volturaInnovazionePreventivoId);
        List<Case> caseTocheck = [SELECT id, AQP_TICKET_ID__c, Status, RecordTypeId, AQP_Data_Scadenza_MAV__c, AQP_Pagamento_avvenuto__c, AQP_MAV_Scaduto__c FROM Case WHERE RecordTypeId IN:recordTypeList AND AQP_Data_Scadenza_MAV__c = :yesteday AND AQP_MAV_Scaduto__c = FALSE AND AQP_Pagamento_avvenuto__c = FALSE AND Status!='Chiuso'];
        if (caseTocheck.size() > 0 && isException == false) {
            Database.executeBatch(new AQP_ScadenzaFatturaMAVBatch(), 1);
        }
        //Quando il batch ha completato i singoli chunk inviao chiusura a sap
        else {
            String tipoDocumento = 'F';
            Id batchJobId = Database.executeBatch(new AQP_ChiusuraSapBatch(tipoDocumento), 1);
        }
    }

    public void execute(SchedulableContext scon) {
        Database.executeBatch(new AQP_ScadenzaFatturaMAVBatch(), 1);
    }

    public static void instradaMotore(Case c)  {
                Task t = new Task();
                t.AQP_Azione__c = 'SceltaAzione';
                t.AQP_Fase__c = '8';
                t.AQP_OrdineOperazione__c = '5';
                t.AQP_Fase_Successiva__c = '8';
                t.AQP_Operazione_Successiva__c = '6';
                t.AQP_Parametri__c = 'Chiudi Case';
                t.Status = 'Open';
                t.AQP_Tipo_Azione__c = 'Manuale';
                t.Subject = 'Prossima Azione';
                t.WhatId=c.Id;
                c.AQP_Azione_corrente__c = t.AQP_Azione__c;
                c.AQP_Fase__c = '8';
                c.AQP_OrdineOperazione__c = '5';
                c.AQP_Fase_Successiva__c = '8';
                c.AQP_Operazione_Successiva__c = '6';
                c.AQP_Step__c = 8;
                c.AQP_MAV_Scaduto__c = true;
                c.AQP_ChiusuraSAP__c = true;
                c.AQP_ChiusuraSapAvvenuta__c = true;
                List<Group> queueBack = [SELECT Id, DeveloperName FROM Group WHERE Type = 'Queue' AND DeveloperName = 'Compartimento_BackOffice'];
                if(!queueBack.isEmpty()){
                    c.OwnerId=queueBack[0].Id;
                    c.AQP_Skill_Territory__c='Compartimento';
                    c.Status=AQP_Constants.CASE_STATO_ASSEGNATO;
                }
                insert t;
                update c;
    }

    public static void chiudiTask(Case caseToWork) {
        List<Task> taskList = [SELECT Id, WhatId, Status FROM Task WHERE WhatId=:caseToWork.Id AND Status = 'Open'];
        if (!taskList.isEmpty()) {
            for (Task t : taskList) {
                t.Status = 'Completed';
            }
            update taskList;
        }
    }
}