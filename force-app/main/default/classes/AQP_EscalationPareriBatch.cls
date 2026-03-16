/**
 * Created by F.Irrissuto on 20/06/2023.
 *  * Batch quotidiano che quera tutti i pareri AET e CIS ed invia, in caso di data in scadenza, una comunicazione
 */

public class AQP_EscalationPareriBatch implements Database.Batchable<sObject>,Database.Stateful {

    public class wrParUser{
        public SObject parere;
        public String nome;
        public Id userId;
    }

    private String sObjectType;
    /*public AQP_EscalationPareriBatch() {
        // costruttore di default
    }*/

    public AQP_EscalationPareriBatch(String sObjectType) {
        this.sObjectType = sObjectType;
    }

    public Integer numPareriScaduti;
    public Integer numPareriAggiornati;
    public Integer numPareriNonAggiornati;
    public Integer numEmailDaInviare;
    public Integer numEmailInviate;
    public Integer numEmailNonInviate;




    public Database.QueryLocator start(Database.BatchableContext bc) {
        System.debug('[AQP_EscalationPareriBatch] - Start - Inizio');
        //recupero dinamicamente tutti i pareri scaduti, con lo stato diverso da chiuso e non ancora scalati
        numPareriScaduti=0;
        numPareriAggiornati=0;
        numEmailDaInviare=0;
        numEmailInviate=0;
        numEmailNonInviate=0;
        numPareriNonAggiornati=0;
        String queryString = 'SELECT Id,Name,AQP_Case__r.OwnerId,AQP_Data_Scadenza__c,OwnerId,AQP_scalato__c,AQP_Stato__c FROM ' + this.sObjectType + ' WHERE AQP_Data_Scadenza__c <TODAY AND AQP_scalato__c = false AND AQP_Stato__c!=\'' + AQP_Constants.PARERE_STATO_CHIUSO + '\'';
        System.debug('[AQP_EscalationPareriBatch] - Start - Fine');
        return Database.getQueryLocator(queryString);
    }

    public void execute(Database.BatchableContext bc, List<SObject> pareriList) {
        System.debug('[AQP_EscalationPareriBatch] - execute - Inizio');
        try {
            List<wrParUser> wrPareriUsersList = new list<wrParUser>();
            Set<Id> userIdSet = new Set<Id>();
            List<Messaging.SingleEmailMessage> allmsgList = new List<Messaging.SingleEmailMessage>();
            numPareriScaduti = pareriList.size();
            //recupero il template generico per la scadenza dei pareri
            OrgWideEmailAddress owea = new OrgWideEmailAddress();
            if(!Test.isRunningTest()) { owea = [SELECT Id, Address, DisplayName FROM OrgWideEmailAddress WHERE DisplayName = 'aqp.it']; } //Si deve settare in base all'orgwideadderess che vede il running user
            EmailTemplate emailTemplate = [SELECT Id, Subject, Description, HtmlValue, DeveloperName, Body FROM EmailTemplate WHERE DeveloperName = :'AQP_ScadenzaPareri'];
            if (!pareriList.isEmpty() && emailTemplate != null) { // ho pareri da elaborare ed un template per la comunicazione?
                for (SObject parere : pareriList) { // mi costruisco l'userIdSet per recuperare gli utenti
                    if (!userIdSet.contains((Id)parere.get('OwnerId'))){
                        userIdSet.add((Id)parere.get('OwnerId'));
                    }
                    if (!userIdSet.contains((Id)parere.getSObject('AQP_Case__r').get('OwnerId'))) {
                        userIdSet.add((Id)parere.getSObject('AQP_Case__r').get('OwnerId'));
                    }
                }
                Map<Id,User> mapIdUser = new Map<Id,User>([SELECT Id,Name,ManagerId,Manager.Name FROM User WHERE Id IN :userIdSet]); // recupero tutti gli utenti coinvolti nelle comunicazioni ed i loro manager
                for (SObject par : pareriList) { // In ogni parere, per ogni utente da notificare, creo una istanza di wrParereUser
                    Set<Id> newIdSet = new set<Id>(); //instanzio per ogni parere un set di Id
                    newIdSet.add((Id)par.get('OwnerId')); // aggiungo sempre l'owner del parere
                    wrParUser wrParUs= new wrParUser();
                    wrParUs.parere=par;
                    wrParUs.userId=mapIdUser.get((Id)par.get('OwnerId')).Id;
                    wrParUs.nome=mapIdUser.get((Id)par.get('OwnerId')).Name;
                    wrPareriUsersList.add(wrParUs);
                    if (!newIdSet.contains((Id)par.getSObject('AQP_Case__r').get('OwnerId'))) { // mi chiedo se l'owner del case è già presente nel set degli utenti da avvisare
                        newIdSet.add((Id)par.getSObject('AQP_Case__r').get('OwnerId'));
                        wrParUser wrParUsCaseOwn= new wrParUser();
                        wrParUsCaseOwn.parere=par;
                        wrParUsCaseOwn.userId=mapIdUser.get((Id)par.getSObject('AQP_Case__r').get('OwnerId')).Id;
                        wrParUsCaseOwn.nome=(String) mapIdUser.get((Id)par.getSObject('AQP_Case__r').get('OwnerId')).Name;
                        wrPareriUsersList.add(wrParUsCaseOwn);
                    }
                    if (mapIdUser.get((Id)par.get('OwnerId')).ManagerId!=null && !newIdSet.contains(mapIdUser.get((Id)par.get('OwnerId')).ManagerId)) { // mi chiedo se il manager dell'owner del parere esiste e se è già presente nel set degli utenti da avvisare
                        newIdSet.add(mapIdUser.get((Id)par.get('OwnerId')).ManagerId);
                        wrParUser wrParUsOwnManager= new wrParUser();
                        wrParUsOwnManager.parere=par;
                        wrParUsOwnManager.userId=mapIdUser.get((Id)par.get('OwnerId')).ManagerId;
                        wrParUsOwnManager.nome=mapIdUser.get((Id)par.get('OwnerId')).Manager.Name;
                        wrPareriUsersList.add(wrParUsOwnManager);
                    }
                    if (mapIdUser.get((Id)par.getSObject('AQP_Case__r').get('OwnerId')).ManagerId!=null &&!newIdSet.contains(mapIdUser.get((Id)par.getSObject('AQP_Case__r').get('OwnerId')).ManagerId)) { // mi chiedo se il manager dell'owner del case è già presente nel set degli utenti da avvisare
                        newIdSet.add(mapIdUser.get((Id)par.getSObject('AQP_Case__r').get('OwnerId')).ManagerId);
                        wrParUser wrParUsCaseOwnManager= new wrParUser();
                        wrParUsCaseOwnManager.parere=par;
                        wrParUsCaseOwnManager.userId=mapIdUser.get((Id)par.getSObject('AQP_Case__r').get('OwnerId')).ManagerId;
                        wrParUsCaseOwnManager.nome =mapIdUser.get((Id)par.getSObject('AQP_Case__r').get('OwnerId')).Manager.Name;
                        wrPareriUsersList.add(wrParUsCaseOwnManager);
                    }
                    par.put('AQP_scalato__c',true);
                }


                for (wrParUser wrUs : wrPareriUsersList) {
                    Messaging.SingleEmailMessage msg = new Messaging.SingleEmailMessage();
                    List<String> setToAddressesList = new List<String>();
                    setToAddressesList.add(wrUs.userId);
                    if (owea != null) {
                        msg.setSenderDisplayName(owea.DisplayName);
                        msg.setReplyTo(owea.Address);
                    } else {
                        msg.setSenderDisplayName('Company Support');
                        msg.setReplyTo('no-reply@company.com');
                    }
                    String subj =emailTemplate.Subject;
                    String htmlBody= emailTemplate.Body;
                    subj = subj.replace('{!NomeParere}', (String) wrUs.parere.get('Name'));
                    htmlBody = htmlBody.replace('{!NomeParere}', (String) wrUs.parere.get('Name'));
                    htmlBody = htmlBody.replace('{!StatoParere}', (String) wrUs.parere.get('AQP_Stato__c'));
                    htmlBody = htmlBody.replace('{!DataScadenza}', String.valueOf(wrUs.parere.get('AQP_Data_Scadenza__c')).removeEnd(' 00:00:00'));
                    htmlBody = htmlBody.replace('{!NomeUtente}', wrUs.nome);
                    msg.setTemplateId(emailTemplate.Id); //template opportunamente personalizzato
                    msg.setToAddresses(setToAddressesList); // singolo utente a cui inviare email
                    msg.setSubject(subj);
                    msg.setHTMLBody(htmlBody);
                    msg.setTargetObjectId(wrUs.userId);
                    msg.setWhatId((Id)wrUs.parere.get('Id'));
                    msg.setSaveAsActivity(false);
                    msg.setUseSignature(false);
                    allmsgList.add(msg);
                }
                numEmailDaInviare=wrPareriUsersList.size();
            }

            if(!allmsgList.isEmpty()){
                Messaging.SendEmailResult[] results= Messaging.sendEmail(allmsgList,false);
                for (Messaging.SendEmailResult mr : results)
                {
                    if (mr.isSuccess()) {
                        numEmailInviate+=1;
                    } else {
                        numEmailNonInviate+=1;
                    }
                }

                Database.SaveResult[] srList =Database.update(pareriList);
                for (Database.SaveResult sr : srList) {
                    if (sr.isSuccess()) {
                        numPareriAggiornati+=1;
                    }
                    else {
                        numPareriNonAggiornati+=1;
                    }
                }

            }

        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_EscalationPareriBatch', 'execute', 'pareriList', String.valueOf(e.getMessage()), String.valueOf(e.getLineNumber()),'AQP_Batch_Log');
        }
        System.debug('[AQP_EscalationPareriBatch] - execute - Fine');
    }

    public void finish(Database.BatchableContext bc) {
        System.debug('[AQP_EscalationPareriBatch] - finish - Inizio');
        AQP_Log__c logBatch = new AQP_Log__c();
        logBatch.RecordTypeId=AQP_Constants.logBatchRecordTypeId;
        logBatch.className__c = 'AQP_EscalationPareriBatch';
        logBatch.methodName__c = 'Finish';
        logBatch.response__c= '***Numero di pareri Scaduti: '+numPareriScaduti+'***Numero di pareri Aggiornati: '+numPareriAggiornati+'***Numero di pareri non Aggiornati: '+numPareriNonAggiornati+'***Numero di Email da Inviare: '+numEmailDaInviare +'***Numero di Email Inviate: '+numEmailInviate+ '***Numero di Email Non Inviate: '+numEmailNonInviate;
        insert logBatch;
        System.debug('[AQP_EscalationPareriBatch] - finish - Fine');
    }

}