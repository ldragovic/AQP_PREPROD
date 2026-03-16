global class AQP_UnfreezeBPWSBatch implements Database.Batchable<SObject>, Database.Stateful, Database.AllowsCallouts {
    global Iterable<SObject> start(Database.BatchableContext bc) {
        String queryString = 'Select Id,AQP_Codice_Fiscale_P_iva__c,AQP_Partita_IVA__c,AQP_Codice_Fiscale__c from Account where AQP_Business_Partner__c=\'chiamaUnfreezeBP\'';
        return Database.query(queryString);
    }

    global void execute(Database.BatchableContext bc, List<Account> scope) {
        try {
            for (Account acct : scope) {
                string cf_piva = '';
                if (acct.AQP_Codice_Fiscale_P_iva__c != null) {
                    cf_piva = acct.AQP_Codice_Fiscale_P_iva__c;
                } else if (acct.AQP_Codice_Fiscale__c != null) {
                    cf_piva = acct.AQP_Codice_Fiscale__c;
                } else {
                    cf_piva = acct.AQP_Partita_IVA__c;
                }
                AQP_SAP_SynchIntegrazioni.getUnfreezeBPResponse response = AQP_SAP_SynchIntegrazioni.getUnfreezeBusinessPartner(cf_piva);
            }
            //delete scope;
            //update scope;
        } catch (Exception e) {
            System.debug('##AQP_sendBPandCASAPWSBatch error## ' + e.getMessage());
        }
    }

    public void finish(Database.BatchableContext bc) {
        System.debug('finish');
    }
}