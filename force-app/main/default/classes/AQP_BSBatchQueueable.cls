/**
 * Created by A.Musto on 29/11/2023.
 */

public with sharing class AQP_BSBatchQueueable implements Queueable, Database.AllowsCallouts {
    public Map<String, List<Fattura__c>> mapFattCase;
    public Case c;
    public List<AQP_Blocco_Sblocco__c> bsList = new List<AQP_Blocco_Sblocco__c>();
    public String nomeMetodoBS;

    public AQP_BSBatchQueueable(Case cCstr, List<AQP_Blocco_Sblocco__c> bsListCstr, Map<String, List<Fattura__c>> mapFattCaseCstr, String nomeMetodoBSCstr) {
        bsList = bsListCstr;
        c = cCstr;
        mapFattCase = mapFattCaseCstr;
        nomeMetodoBS = nomeMetodoBSCstr;
    }

    public void execute(QueueableContext context) {
        System.debug('Dentro EXECUTE DELLA CODA');
        //Raccolta dati per Blocco Contratto
        String contractId = c.AQP_Contract__c;
        String contractNumber = '';
        if (!String.isBlank(contractId)) {
            contractNumber = [SELECT Id, AQP_Numero_Contratto__c FROM Contract WHERE Id = :contractId LIMIT 1].AQP_Numero_Contratto__c;
        }

        //Raccolta dati per Blocco Conto Contrattuale
        String accountId = c.AQP_BillingAccount__c;
        String caNumber = '';
        if (!String.isBlank(accountId)) {
            caNumber = [SELECT Id, AQP_Conto_Contrattuale__c FROM Account WHERE Id = :accountId LIMIT 1].AQP_Conto_Contrattuale__c;
        }

        String emailAddress = c.AQP_Ultima_mailAddress_Manuale__c;
        String caseNumber = c.CaseNumber;

        AQP_Blocco_Sblocco__c bs = new AQP_Blocco_Sblocco__c();
        List<AQP_Blocco_Sblocco__c> newBSList = new List<AQP_Blocco_Sblocco__c>();
        if (bsList == null) {
            return;
        }
        if (bsList.size() == 1) {
            bs = bsList[0];
        } else if (bsList.size() > 1) {
            for (Integer i = 0; i < bsList.size(); i++) {
                if (i == 0) {
                    bs = bsList[i];
                } else {
                    newBSList.add(bsList[i]);
                }
            }
        } else {
            return;
        }

        String tipologiaCase = String.isNotBlank(c.AQP_Tipologia__c) ? c.AQP_Tipologia__c : null;

        if (tipologiaCase != bs.AQP_Tipologia__c) {
            return;
        }

        String codiceProc = bs.AQP_Codice_Processo_Sosp__c;
        String codiceTipo = bs.AQP_Codice_Tipo_Sosp__c;
        String tipoSosp = bs.AQP_Tipo_Sosp__c;
        String motivoBlocco = String.isNotBlank(bs.AQP_Motivo_Sospensione__c) ? bs.AQP_Motivo_Sospensione__c : '';
        String nomeMetodo = '';

        if (tipoSosp.equalsIgnoreCase('Per Contratto')) {
            //call BAPI BS_CONTRATTO
            if (nomeMetodoBS.equalsIgnoreCase('Blocco')) {
                nomeMetodo = 'bloccoContratto';
            } else {
                nomeMetodo = 'sbloccoContratto';
            }

            if (!String.isBlank(contractNumber)) {
                AQP_BloccoSbloccoSAP.bsAsyncCallOutSAP(codiceProc, codiceTipo, motivoBlocco, nomeMetodo, contractNumber, contractId, emailAddress, caseNumber);
            }
        } else if (tipoSosp.equalsIgnoreCase('Per Fattura')) {
            //call BAPI FATT_MOI
            if (nomeMetodoBS.equalsIgnoreCase('Blocco')) {
                nomeMetodo = 'bloccoFatturazione';
            } else {
                nomeMetodo = 'sbloccoFatturazione';
            }

            AQP_BloccoSbloccoSAP.bsAsyncCallOutSAP(codiceProc, codiceTipo, motivoBlocco, nomeMetodo, '', JSON.serialize(mapFattCase.get(c.Id)), emailAddress, caseNumber);
        } else {
            //call BAPI FATT_MOI
            if (nomeMetodoBS.equalsIgnoreCase('Blocco')) {
                nomeMetodo = 'bloccoContoContrattuale';
            } else {
                nomeMetodo = 'sbloccoContoContrattuale';
            }

            if (!String.isBlank(caNumber)) {
                AQP_BloccoSbloccoSAP.bsAsyncCallOutSAP(codiceProc, codiceTipo, motivoBlocco, nomeMetodo, caNumber, accountId, emailAddress, caseNumber);
            }
        }

        System.debug('newBSList size => ' + newBSList.size());
        if (newBSList.size() > 0) {
            System.debug('Encodo il restante');
            Id jobId = System.enqueueJob(new AQP_BSBatchQueueable(c, newBSList, mapFattCase, nomeMetodoBS));
        }
    }
}