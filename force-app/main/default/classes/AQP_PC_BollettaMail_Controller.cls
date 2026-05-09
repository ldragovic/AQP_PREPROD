/**
 * @description       :
 * @author            : s.piccinelli@almaviva.it
 * @group             :
 * @last modified on  : 10-28-2025
 * @last modified by  : s.piccinelli@almaviva.it
 **/
public without sharing class AQP_PC_BollettaMail_Controller {
    public class BollettaMailControllerException extends Exception {
    }

    public class GhostImpactInfo {
        @AuraEnabled
        public Integer impactedCount;
        @AuraEnabled
        public List<String> impactedContractNumbers;
    }

    private class GhostContext {
        public List<Contract> selectedContracts = new List<Contract>();
        public List<Contract> siblingContracts = new List<Contract>();
        public Map<Id, List<String>> selectedContractNumbersByPremise = new Map<Id, List<String>>();
    }

    @AuraEnabled
    public static GhostImpactInfo getAttivazioneGhostImpact(List<String> numContratti, String email) {
        GhostContext ctx = buildGhostContext(numContratti, email);
        GhostImpactInfo info = new GhostImpactInfo();
        info.impactedCount = ctx.siblingContracts.size();
        info.impactedContractNumbers = new List<String>();
        for (Contract c : ctx.siblingContracts) {
            if (String.isNotBlank(c.AQP_Numero_Contratto__c)) {
                info.impactedContractNumbers.add(c.AQP_Numero_Contratto__c);
            }
        }
        info.impactedContractNumbers.sort();
        return info;
    }

    @AuraEnabled
    public static AQP_BollettaMailBatchUtil.ResponseWrapper attivazioneBollettaMail(List<string> numContratti, string phone, string email, string origin) {
        try {
            List<Contract> ctrs = [
                SELECT
                    Id,
                    AccountId,
                    AQP_Numero_Contratto__c,
                    AQP_CustomerAccount__c,
                    Account.ParentId,
                    Account.AQP_Conto_Contrattuale__c,
                    Account.vlocity_cmt__PremisesId__c,
                    AQP_CustomerAccount__r.AQP_Business_Partner__c
                FROM Contract
                WHERE Id IN :numContratti
            ];
            if (ctrs.isEmpty()) {
                throw new AuraHandledException('Selezionare almeno un contratto');
            }

            GhostContext ghostCtx = buildGhostContext(numContratti, email);
            AQP_BollettaMailBatchUtil.ResponseWrapper resp = callBollettaMailAPI(ctrs, 'A', email, phone);
            if (!isResponseOk(resp)) {
                return resp;
            }

            User u = [SELECT Id, ContactId FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
            // Data Richiesta: 20260401 - 20260401_Dettaglio_ISSUE_01042026.md - Item 8
            List<AQP_Tassonomia__c> tassList = [SELECT Id FROM AQP_Tassonomia__c WHERE Name = 'Servizi - Fattura Online - Attivazione'];
            List<Account> billingToUpdate = new List<Account>();
            List<Case> casetoCreate = new List<Case>();

            for (Contract c : ctrs) {
                Account a = new Account();
                a.Id = c.AccountId;
                a.AQP_Stato_BollettaMail__c = 'Attivo';
                a.AQP_Cellulare_BollettaMail__c = phone;
                a.AQP_Email_BollettaMail__c = email;
                a.AQP_Canale_BollettaMail__c = resolveSalesforceChannel(email, phone);
                billingToUpdate.add(a);

                // Data Richiesta: 20260401 - 20260401_Dettaglio_ISSUE_01042026.md - Item 9
                Case caseToInsert = new Case();
                caseToInsert.Description = buildAttivazioneDescription(phone, email);
                caseToInsert.AQP_Tassonomia__c = tassList[0].Id;
                caseToInsert.Origin = String.isNotBlank(origin) ? origin : 'WEB';
                caseToInsert.Status = 'Chiuso';
                caseToInsert.Esito__c = 'Positivo';
                caseToInsert.ContactId = u.ContactId;
                caseToInsert.AQP_Contract__c = c.Id;
                caseToInsert.AccountId = c.Account.ParentId;
                caseToInsert.AQP_BillingAccount__c = c.AccountId;
                caseToInsert.AQP_Step__c = 1;

                casetoCreate.add(caseToInsert);
            }

            if (String.isNotBlank(email) && !ghostCtx.siblingContracts.isEmpty()) {
                Set<Id> alreadyUpdatedAccountIds = new Set<Id>();
                for (Contract selCtr : ctrs) {
                    alreadyUpdatedAccountIds.add(selCtr.AccountId);
                }
                for (Contract siblingCtr : ghostCtx.siblingContracts) {
                    if (alreadyUpdatedAccountIds.contains(siblingCtr.AccountId)) {
                        continue;
                    }

                    Account ghostAcc = new Account(
                        Id = siblingCtr.AccountId,
                        AQP_Email_BollettaMail__c = email
                    );
                    billingToUpdate.add(ghostAcc);
                    alreadyUpdatedAccountIds.add(siblingCtr.AccountId);

                    List<String> selectedContractsOnPremise = ghostCtx.selectedContractNumbersByPremise.get(siblingCtr.Account.vlocity_cmt__PremisesId__c);
                    Case ghostCase = new Case();
                    ghostCase.Description = buildGhostDescription(email, selectedContractsOnPremise);
                    ghostCase.AQP_Tassonomia__c = tassList[0].Id;
                    ghostCase.Origin = String.isNotBlank(origin) ? origin : 'WEB';
                    ghostCase.Status = 'Chiuso';
                    ghostCase.Esito__c = 'Positivo';
                    ghostCase.ContactId = u.ContactId;
                    ghostCase.AQP_Contract__c = siblingCtr.Id;
                    ghostCase.AccountId = siblingCtr.Account.ParentId;
                    ghostCase.AQP_BillingAccount__c = siblingCtr.AccountId;
                    ghostCase.AQP_Step__c = 1;
                    casetoCreate.add(ghostCase);
                }
            }

            update billingToUpdate;
            insert casetoCreate;

            return resp;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    private static AQP_BollettaMailBatchUtil.ResponseWrapper callBollettaMailAPI(List<Contract> ctrList, String Azione, String Email, String Phone) {
        List<AQP_BollettaMailBatchUtil.CaAction> caWrapperList = new List<AQP_BollettaMailBatchUtil.CaAction>();
        Boolean hasEmail = String.isNotBlank(Email);
        Boolean hasPhone = String.isNotBlank(Phone);

        String canale;

        if (hasEmail || hasPhone) {
            canale = hasEmail ? (hasPhone ? 'Email_SMS' : 'Email') : 'SMS';
        }
        for (Contract c : ctrList) {
            AQP_BollettaMailBatchUtil.CaAction caWrapper = new AQP_BollettaMailBatchUtil.CaAction();
            caWrapper.CA = c.Account.AQP_Conto_Contrattuale__c;
            caWrapper.Azione = Azione;
            caWrapper.CanaleAzione = canale;
            caWrapperList.add(caWrapper);
        }

        AQP_BollettaMailBatchUtil.ResponseWrapper resp = AQP_BollettaMailBatchUtil.postBollettaMailSync(
            false,
            ctrList[0].AQP_CustomerAccount__r.AQP_Business_Partner__c,
            Email,
            Phone,
            Azione,
            caWrapperList
        );
        return resp;
    }

    public static Boolean isResponseOk(AQP_BollettaMailBatchUtil.ResponseWrapper resp) {
        return resp != null && resp.MESSAGE != null && String.isNotBlank(resp.MESSAGE.E_MSG)
            && resp.MESSAGE.E_MSG.equalsIgnoreCase('OK');
    }


    @AuraEnabled
    public static AQP_BollettaMailBatchUtil.ResponseWrapper disattivazioneBollettaMail(List<string> numContratti, string origin) {
        try {
            return disattivazioneBollettaMailCore(numContratti, origin);
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    public static AQP_BollettaMailBatchUtil.ResponseWrapper disattivazioneBollettaMailBatch(List<String> numContratti) {
        return disattivazioneBollettaMailCore(numContratti, 'WEB');
    }

    private static AQP_BollettaMailBatchUtil.ResponseWrapper disattivazioneBollettaMailCore(List<String> numContratti, String origin) {
        List<Contract> ctrs = [
            SELECT id, AccountId, AQP_CustomerAccount__c, Account.ParentId, Account.AQP_Conto_Contrattuale__c, AQP_CustomerAccount__r.AQP_Business_Partner__c
            FROM Contract
            WHERE id IN :numContratti
        ];
        User u = [SELECT Id, ContactId FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
        if (ctrs.isEmpty()) {
            throw new BollettaMailControllerException('Selezionare almeno un contratto');
        }
        AQP_BollettaMailBatchUtil.ResponseWrapper resp = callBollettaMailAPI(ctrs, 'D', null, null);
        if (!isResponseOk(resp)) {
            return resp;
        }
        // Data Richiesta: 20260401 - 20260401_Dettaglio_ISSUE_01042026.md - Item 8
        List<AQP_Tassonomia__c> tassList = [SELECT Id FROM AQP_Tassonomia__c WHERE Name = 'Servizi - Fattura Online - Disattivazione'];
        List<Account> billingToUpdate = new List<Account>();
        List<Case> casetoCreate = new List<Case>();
        for (Contract c : ctrs) {
            Account a = new Account();
            a.Id = c.AccountId;
            a.AQP_Stato_BollettaMail__c = 'Disattivo';
            a.AQP_Cellulare_BollettaMail__c = '';
            a.AQP_Email_BollettaMail__c = '';
            a.AQP_Canale_BollettaMail__c = '';

            billingToUpdate.add(a);

            // Data Richiesta: 20260401 - 20260401_Dettaglio_ISSUE_01042026.md - Item 9
            Case caseToInsert = new Case();
            caseToInsert.Description = 'Disattivazione del servizio di Fattura Online collegato alla seguente segnalazione';
            caseToInsert.AQP_Tassonomia__c = tassList[0].Id;
            caseToInsert.Origin = String.isNotBlank(origin) ? origin : 'WEB';
            caseToInsert.Status = 'Chiuso';
            caseToInsert.Esito__c = 'Positivo';
            caseToInsert.ContactId = u.ContactId;
            caseToInsert.AQP_Contract__c = c.Id;
            caseToInsert.AccountId = c.Account.ParentId;
            caseToInsert.AQP_BillingAccount__c = c.AccountId;
            caseToInsert.AQP_Step__c = 1;

            casetoCreate.add(caseToInsert);
        }
        update billingToUpdate;
        insert casetoCreate;

        return resp;
    }

    private static GhostContext buildGhostContext(List<String> numContratti, String email) {
        GhostContext ctx = new GhostContext();
        if (numContratti == null || numContratti.isEmpty()) {
            return ctx;
        }

        ctx.selectedContracts = [
            SELECT
                Id,
                AccountId,
                AQP_Numero_Contratto__c,
                AQP_CustomerAccount__c,
                Account.ParentId,
                Account.vlocity_cmt__PremisesId__c,
                Account.AQP_Conto_Contrattuale__c,
                AQP_CustomerAccount__r.AQP_Business_Partner__c
            FROM Contract
            WHERE Id IN :numContratti
        ];

        if (ctx.selectedContracts.isEmpty() || String.isBlank(email)) {
            return ctx;
        }

        Set<Id> selectedContractIds = new Set<Id>();
        Set<Id> selectedAccountIds = new Set<Id>();
        Set<Id> premiseIds = new Set<Id>();
        for (Contract ctr : ctx.selectedContracts) {
            selectedContractIds.add(ctr.Id);
            selectedAccountIds.add(ctr.AccountId);
            Id premiseId = ctr.Account.vlocity_cmt__PremisesId__c;
            if (premiseId != null) {
                premiseIds.add(premiseId);
                if (!ctx.selectedContractNumbersByPremise.containsKey(premiseId)) {
                    ctx.selectedContractNumbersByPremise.put(premiseId, new List<String>());
                }
                if (String.isNotBlank(ctr.AQP_Numero_Contratto__c)) {
                    ctx.selectedContractNumbersByPremise.get(premiseId).add(ctr.AQP_Numero_Contratto__c);
                }
            }
        }
        if (premiseIds.isEmpty()) {
            return ctx;
        }

        Id customerAccountId = ctx.selectedContracts[0].AQP_CustomerAccount__c;
        List<Contract> candidateSiblings = [
            SELECT
                Id,
                AccountId,
                AQP_Numero_Contratto__c,
                AQP_CustomerAccount__c,
                Account.ParentId,
                Account.vlocity_cmt__PremisesId__c,
                Account.AQP_Stato_BollettaMail__c,
                Account.AQP_Email_BollettaMail__c,
                Account.AQP_Conto_Contrattuale__c
            FROM Contract
            WHERE AQP_CustomerAccount__c = :customerAccountId
                AND Account.vlocity_cmt__PremisesId__c IN :premiseIds
                AND Id NOT IN :selectedContractIds
                AND Account.AQP_Stato_BollettaMail__c = 'Attivo'
                AND (Account.AQP_Email_BollettaMail__c = null OR Account.AQP_Email_BollettaMail__c != :email)
        ];

        for (Contract sibling : candidateSiblings) {
            if (selectedAccountIds.contains(sibling.AccountId)) {
                continue;
            }
            ctx.siblingContracts.add(sibling);
        }
        return ctx;
    }

    private static String resolveSalesforceChannel(String email, String phone) {
        if (String.isNotBlank(phone) && String.isNotBlank(email)) {
            return 'Email;SMS';
        }
        if (String.isNotBlank(phone)) {
            return 'SMS';
        }
        if (String.isNotBlank(email)) {
            return 'Email';
        }
        return null;
    }

    private static String buildAttivazioneDescription(String phone, String email) {
        // Data Richiesta: 20260401 - 20260401_Dettaglio_ISSUE_01042026.md - Item 9
        return 'Attivazione del servizio di Fattura Online collegato alla seguente segnalazione. Email : ' +
            (String.isNotBlank(email) ? email : '');
    }

    private static String buildGhostDescription(String email, List<String> selectedContractNumbersOnPremise) {
        String numbers = selectedContractNumbersOnPremise == null ? '' : String.join(selectedContractNumbersOnPremise, ', ');
        return 'Email di sottoscrizione aggiornata per dipendenza da attivazione su contratti numero [' +
            numbers + ']. Nuova email: ' + email;
    }
}