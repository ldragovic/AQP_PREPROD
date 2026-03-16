public with sharing class AQP_warningMorositaClass {
    public class wrapperMorosita {
        @AuraEnabled
        public Case caseMorosita { get; set; }
        @AuraEnabled
        public AQP_Configurazione_Check_Morosita__mdt configMorosita { get; set; }
        @AuraEnabled
        public Integer numberCA { get; set; }
    }

    @AuraEnabled
    public static wrapperMorosita getInfoMorosita(string recordId) {
        try {
            Case c = [SELECT id, AQP_BillingAccount__c, AccountId, AQP_Processo__c FROM Case WHERE id = :recordId LIMIT 1];
            AQP_Configurazione_Check_Morosita__mdt mdtMorosita = [SELECT AQP_Limite_importo_morosita__c, AQP_Numero_CA_massimi__c FROM AQP_Configurazione_Check_Morosita__mdt WHERE DeveloperName = 'CheckMorosita' LIMIT 1];
            List<Account> accounts = new List<Account>();
            if(c.AccountId!=null){
             accounts = [SELECT id FROM Account WHERE ParentId = :c.AccountId];
            }
            wrapperMorosita wrp = new wrapperMorosita();
            wrp.caseMorosita = c;
            wrp.configMorosita = mdtMorosita;
            wrp.numberCA = accounts.size();
            return wrp;
        } catch (Exception e) {
            return null;
        }
    }
}