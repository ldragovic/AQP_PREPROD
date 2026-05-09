public with sharing class AQP_PC_DocumentExpReminderBatch implements Database.Batchable<SObject> {
    // START
    public Database.QueryLocator start(Database.BatchableContext bc) {
        // Recupera tutti i metadata attivi
        List<AQP_DocumentExpirationReminder__mdt> configs = [SELECT AQP_DaysBeforeExpiry__c, AQP_IsActive__c FROM AQP_DocumentExpirationReminder__mdt WHERE AQP_IsActive__c = TRUE];

        if (configs.isEmpty()) {
            System.debug('Nessuna configurazione attiva trovata.');
            return Database.getQueryLocator([SELECT Id FROM Contact WHERE Id = NULL]);
        }

        // Elenco di date target
        Set<Date> targetDates = new Set<Date>();
        for (AQP_DocumentExpirationReminder__mdt cfg : configs) {
            Integer days = (cfg.AQP_DaysBeforeExpiry__c != null && cfg.AQP_DaysBeforeExpiry__c > 0) ? Integer.valueOf(cfg.AQP_DaysBeforeExpiry__c) : 60;
            targetDates.add(System.today().addDays(days));
        }

        // Query contatti che scadono in una di quelle date
        String query = 'SELECT Id, FirstName, LastName, Email, AQP_PC_DataScadenzaId__c ' + 'FROM Contact ' + 'WHERE Email != null ' + 'AND AQP_PC_DataScadenzaId__c IN :targetDates';

        System.debug('TargetDates: ' + targetDates);
        return Database.getQueryLocator(query);
    }

    // EXECUTE
    public void execute(Database.BatchableContext bc, List<Contact> scope) {
        if (scope.isEmpty())
            return;

        List<EmailTemplate> emailTemplate = [SELECT Id FROM EmailTemplate WHERE DeveloperName = 'AQP_DocumentExpiryReminder' LIMIT 1];

        if (emailTemplate.size() == 0) {
            System.debug('Template email non trovato: AQP_DocumentExpiryReminder');
            return;
        }

        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();

        for (Contact c : scope) {
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            email.setTargetObjectId(c.Id);
            email.setTemplateId(emailTemplate[0].Id);
            email.setSaveAsActivity(false);
            emails.add(email);
        }

        if (!emails.isEmpty()) {
            Messaging.sendEmail(emails, false);
            System.debug('Inviate ' + emails.size() + ' email di promemoria scadenza.');
        }
    }

    public void finish(Database.BatchableContext bc) {
        System.debug('Batch completato.');
    }
}