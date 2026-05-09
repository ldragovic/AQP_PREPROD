public with sharing class AQP_CloseCaseController {

    @AuraEnabled
    public static String searchContracts(String searchKey) {
            String key = '%' + searchKey + '%';
            return JSON.serialize(
                [
                    SELECT Id, AQP_Numero_Contratto__c
                    FROM Contract
                    WHERE AQP_Numero_Contratto__c LIKE :key
                    ORDER BY AQP_Numero_Contratto__c
                    LIMIT 50
                ]
            );
        }

        public class ResultWrapper {
        @AuraEnabled public Boolean success;
        @AuraEnabled public String message;
    }

    @AuraEnabled
    public static ResultWrapper associateContractToCase(Id caseId, Id contractId) {
        ResultWrapper result = new ResultWrapper();
        Case caseRec = [
            SELECT Id, AccountId, AQP_BillingAccount__c,AQP_Nuovo_Contratto__c,Esito__c,Causale_chiusura__c,AQP_Contract__c,ParentId,RecordTypeId,AQP_Service_Point__c,Parent.RecordTypeId,Parent.AQP_Processo__c
            FROM Case WHERE Id = :caseId LIMIT 1
        ];
        // Start CONTROLLI
        //1. Controllo Contratto Uscente diverso dall'Entrante
        Boolean valid = contractId != caseRec.AQP_Contract__c;
        if (!valid) {
            result.success = false;
            result.message = 'Errore nella selezione del contratto: scegliere un Nuovo Contratto Uscente diverso dal Contratto Entrante';
            return result;
        }
        //2. Controllo Coerenza Contratto - Impianto
        Contract contrNuovo = [SELECT Id,AccountId,Account.ParentId,AQP_Asset__r.vlocity_cmt__ServicePointId__c FROM Contract WHERE Id=:contractId];
        if(String.isNotEmpty(caseRec.AQP_Service_Point__c) && String.isNotEmpty(contrNuovo.AQP_Asset__r.vlocity_cmt__ServicePointId__c)){
            Boolean checkImpianto = caseRec.AQP_Service_Point__c != contrNuovo.AQP_Asset__r.vlocity_cmt__ServicePointId__c;
            if (checkImpianto) {
                result.success = false;
                result.message = 'Errore nella selezione del contratto: l\'impianto presente sul case non corrisponde all\'impianto presente sul Nuovo Contratto inserito';
                return result;
            }
        }else{
            result.success = false;
            result.message = 'Attenzione non è possibile associare il contratto per mancanza dell\'impianto sul case o dell\'impianto sul Nuovo Contratto';
            return result;
        }
        //3. Controllo ulteriori dettagli presente e chiuso
        List<AQP_Ulteriori_Dettagli__c> ultDettList = [SELECT Id, AQP_Stato__c FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c = :caseId AND AQP_Stato__c = :AQP_Constants.ULTERIORI_DETTAGLI_STATO_CHIUSO];
        if(ultDettList.isEmpty()){
            result.success = false;
            result.message = 'E\'necessario censire e chiudere l\'oggetto "Ulteriori Dettagli", dedicato alla raccolta delle specifiche';
            return result;
        }
        //4. Controllo checklist item
        List<AQP_Checklist_Item__c> ckList = [SELECT Id, AQP_Obbligatorio_per_l_accettazione__c, AQP_Acquisito__c, AQP_Case__c FROM AQP_Checklist_Item__c WHERE AQP_Case__c = :caseId];
        Boolean erroreCkt = false;
        if (!ckList.isEmpty()) {
            for (AQP_Checklist_Item__c ckt : ckList) {
                if (ckt.AQP_Obbligatorio_per_l_accettazione__c == 'Y' && !ckt.AQP_Acquisito__c) {
                    erroreCkt = true;
                }
            }
            if (erroreCkt) {
                result.success = false;
                result.message = 'Attenzione: ci sono documenti obbligatori per l\'accettazione della richiesta non acquisiti';
                return result;
            }
        }
        // END CONTROLLI
        //Start CHECK E CREAZIONE DOMICILIAZIONE
        //Start CHECKIA66
        checkIA66(caseRec.Id);
        caseRec.Esito__c = 'Positivo';
        caseRec.Causale_chiusura__c = 'Processo terminato';
        //Start - GESTIONE RIATTIVAZIONE INNOVAZIONE
        //End - GESTIONE RIATTIVAZIONE INNOVAZIONE
        caseRec.AQP_Nuovo_Contratto__c = contractId;
        caseRec.AQP_BillingAccount__c = contrNuovo.AccountId;
        caseRec.AccountId = contrNuovo.Account.ParentId;
        caseRec.AQP_SkipTrigger__c = true;
        caseRec.Status = AQP_Constants.CASE_STATO_CHIUSO;
        caseRec.AQP_Fase__c = '0';
        caseRec.AQP_OrdineOperazione__c = '0';
        riattivazioneInnovazione(caseRec);
        update caseRec;
        chiudiTask(caseRec.Id);
        checkDomiciliazione(caseRec.Id);
        result.success = true;
        result.message = 'Contratto associato correttamente. Chiusura del case in corso..';
        return result;
    }

    @AuraEnabled
    public static void chiudiTask(Id CaseId) {
        List<Task> taskList = [SELECT Id, WhatId, Status FROM Task WHERE WhatId  =: CaseId AND Status = 'Open'];
        if (!taskList.isEmpty()) {
            for (Task t : taskList) {
                t.Status = 'Completed';
            }
            update taskList;
        }
    }

    private static void checkDomiciliazione(Id caseId){
        try{
            AQP_ApexCondizioni.RitornoCond rit = new AQP_ApexCondizioni.RitornoCond();
            rit =AQP_ApexCondizioni.checkDomiciliazione(caseId);
            if(rit.valore.equalsIgnoreCase('SI')){
                creaCase(caseId,'Domiciliazione#Servizi#Autorizzazione#1#5#CaseFiglio');
            }
        }catch (Exception e){
            AQP_ErrorLogUtility.createErrorLog('AQP_CloseCaseController', 'checkDomiciliazione', '', e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
        }
    }

    private static void riattivazioneInnovazione(Case c){
        try{
            Integer esitoPositivoCheckInnovazione = AQP_VolturaUtility.checkInnovazione(c);
            System.debug('***Esito Check Innovazione in close case controller: ' + esitoPositivoCheckInnovazione);
            if (esitoPositivoCheckInnovazione == -1) {
                AQP_ErrorLogUtility.createErrorLog('AQP_CloseCaseController', 'riattivazioneInnovazione', 'caseId: ' + c.Id, 'Mancato sblocco del case di innovazione', 'check innovazione non andato a buon fine', 'AQP_Log_RT');
            }
            if(String.isNotEmpty(c.ParentId) && c.Parent.AQP_Processo__c =='InnovazioneVoltura'){
                Case caseInn = c.Parent;
                caseInn.AccountId=c.AccountId;
                caseInn.AQP_BillingAccount__c=c.AQP_BillingAccount__c;
                update caseInn;
            }

        }catch (Exception e){
            AQP_ErrorLogUtility.createErrorLog('AQP_CloseCaseController', 'riattivazioneInnovazione', '', e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
        }
    }

    private static void checkIA66(Id caseId){
        try{
            AQP_ApexCondizioni.RitornoCond rit = new AQP_ApexCondizioni.RitornoCond();
            rit =AQP_ApexCondizioni.checkIA66(caseId);
        }catch (Exception e){
            AQP_ErrorLogUtility.createErrorLog('AQP_CloseCaseController', 'checkIA66', '', e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
        }
    }


    private static void creaCase(Id cId, String parametri){
        Map<String, Object> args = new Map<String, Object>{
                'ContextId' => cId,
                'Parametri' => parametri
        };
        AQP_ApexEngineCallable engCallInstance = new AQP_ApexEngineCallable();
        engCallInstance.creaCase(args);
    }
}