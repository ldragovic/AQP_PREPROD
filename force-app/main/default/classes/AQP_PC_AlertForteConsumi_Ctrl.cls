public without sharing class AQP_PC_AlertForteConsumi_Ctrl {
    @AuraEnabled
    public static string attivazioneAlertForteConsumi(List<string> numContratti, string phone, string email, string origin) {
        try {
            List<Contract> ctrs = [SELECT id, AccountId, Account.ParentId FROM Contract WHERE id IN :numContratti];
            User u = [SELECT Id, ContactId FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
            if (ctrs.size() <= 0) {
                return 'Selezionare almeno un contratto';
            } else {
                List<AQP_Tassonomia__c> tassList = [SELECT Id FROM AQP_Tassonomia__c WHERE Name = 'Servizi - Alert Forti Consumi - Attivazione'];
                List<Account> billingToUpdate = new List<Account>();
                List<Case> casetoCreate = new List<Case>();
                for (Contract c : ctrs) {
                    Account a = new Account();
                    a.Id = c.AccountId;
                    a.AQP_Stato_Alert_Forti_Consumi__c = 'Attivo';
                    a.AQP_Cellulare_Alert_Forti_Consumi__c = phone;
                    a.AQP_Email_Alert_Forti_Consumi__c = email;
                    if (phone != null && email != null) {
                        a.AQP_Canale_Alert_Forti_Consumi__c = 'Email;SMS';
                    } else if (phone != null) {
                        a.AQP_Canale_Alert_Forti_Consumi__c = 'SMS';
                    } else if (email != null) {
                        a.AQP_Canale_Alert_Forti_Consumi__c = 'Email';
                    }
                    billingToUpdate.add(a);
                    
                    Case caseToInsert = new Case();
                    caseToInsert.Description = 'Attivazione del servizio di Alert Forti Consumi sul CA collegato alla seguente segnalazione. Tel : ' + phone != null ? phone : '' + ' - Email : ' + email != null ? email : '';
                    caseToInsert.AQP_Tassonomia__c = tassList[0].Id;
                    caseToInsert.Origin = String.isNotBlank(origin) ? origin : 'WEB';
                    caseToInsert.Status = 'Chiuso';
                    caseToInsert.ContactId = u.ContactId;
                    caseToInsert.AQP_Contract__c = c.Id;
                    caseToInsert.AccountId = c.Account.ParentId;
                    caseToInsert.AQP_BillingAccount__c = c.AccountId;
                    caseToInsert.AQP_Step__c = 1;
                    
                    casetoCreate.add(caseToInsert);
                }
                update billingToUpdate;
                insert casetoCreate;
            }
            return 'OK';
        } catch (Exception e) {
            return e.getMessage();
        }
    }
    
    @AuraEnabled
    public static string disattivazioneAlertForteConsumi(List<string> numContratti, string origin) {
        try {
            List<Contract> ctrs = [SELECT id, AccountId, Account.ParentId FROM Contract WHERE id IN :numContratti];
            User u = [SELECT Id, ContactId FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
            if (ctrs.size() <= 0) {
                return 'Selezionare almeno un contratto';
            } else {
                List<AQP_Tassonomia__c> tassList = [SELECT Id FROM AQP_Tassonomia__c WHERE Name = 'Servizi - Alert Forti Consumi - Disattivazione'];
                List<Account> billingToUpdate = new List<Account>();
                List<Case> casetoCreate = new List<Case>();
                for (Contract c : ctrs) {
                    Account a = new Account();
                    a.Id = c.AccountId;
                    a.AQP_Stato_Alert_Forti_Consumi__c = 'Disattivo';
                    a.AQP_Cellulare_Alert_Forti_Consumi__c = '';
                    a.AQP_Email_Alert_Forti_Consumi__c = '';
                    a.AQP_Canale_Alert_Forti_Consumi__c = '';
                    
                    billingToUpdate.add(a);
                    
                    Case caseToInsert = new Case();
                    caseToInsert.Description = 'Disattivazione del servizio di Alert Forti Consumi sul CA collegato alla seguente segnalazione';
                    caseToInsert.AQP_Tassonomia__c = tassList[0].Id;
                    caseToInsert.Origin = String.isNotBlank(origin) ? origin : 'WEB';
                    caseToInsert.Status = 'Chiuso';
                    caseToInsert.ContactId = u.ContactId;
                    caseToInsert.AQP_Contract__c = c.Id;
                    caseToInsert.AccountId = c.Account.ParentId;
                    caseToInsert.AQP_BillingAccount__c = c.AccountId;
                    caseToInsert.AQP_Step__c = 1;
                    
                    casetoCreate.add(caseToInsert);
                }
                update billingToUpdate;
                insert casetoCreate;
            }
            return 'OK';
        } catch (Exception e) {
            return e.getMessage();
        }
    }

}