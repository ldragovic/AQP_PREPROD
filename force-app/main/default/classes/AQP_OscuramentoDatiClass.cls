public with sharing class AQP_OscuramentoDatiClass {
    public class wrapperOscuramento {
        public string BP { get; set; }
        public string CA { get; set; }
        public string CONTRACT { get; set; }
        public string CONTACT { get; set; }
        public List<string> FATTURE { get; set; }
    }

    @AuraEnabled
    public static string oscuramentoDatiInAzione(string caseId) {
        try {
            Case c = [SELECT id, Account.AQP_Business_Partner__c, AQP_BillingAccount__r.Name, AQP_Contract__r.Name, Contact.Name FROM Case WHERE id = :caseId LIMIT 1];
            wrapperOscuramento wrp = new wrapperOscuramento();
            wrp.BP = c.Account.AQP_Business_Partner__c;
            wrp.CA = c.AQP_BillingAccount__r.Name;
            wrp.CONTACT = c.Contact.Name;
            wrp.CONTRACT = c.AQP_Contract__r.Name;
            wrp.FATTURE = new List<String>();
            List<Fattura__c> fatture = [SELECT Id, Case__c, AQP_Numero_Fattura__c FROM Fattura__c WHERE Case__c = :caseId];
            for (Fattura__c f : fatture) {
                if (f.AQP_Numero_Fattura__c != null) {
                    wrp.FATTURE.add(f.AQP_Numero_Fattura__c);
                }
            }
            c.AccountId = null;
            c.AQP_BillingAccount__c = null;
            c.AQP_Contract__c = null;
            c.AQP_Email_Ricontatto__c = null;
            c.AQP_Numero_Ricontatto__c = null;
            c.AQP_Abitato__c = null;
            c.AQP_Service_Point__c = null;
            c.ContactId = null;
            c.AQP_Storico_Oscuramento_Dati__c = JSON.serialize(wrp);
            c.AQP_Allow_Oscuramento_Dati__c = true;
            update c;
            if (fatture.size() > 0) {
                delete fatture;
            }
            return 'OK';
        } catch (Exception e) {
            return 'KO';
        }
    }
}