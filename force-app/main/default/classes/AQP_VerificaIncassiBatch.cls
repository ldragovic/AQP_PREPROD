/**
 * Created by A.Musto on 10/10/2023.
 */

global class AQP_VerificaIncassiBatch implements Database.Batchable<SObject>, Database.Stateful, Database.AllowsCallouts {
    global Iterable<SObject> start(Database.BatchableContext bc) {
        String last4days = String.valueOf(Date.today().addDays(-4));

        String queryString = 'SELECT AQP_Importo_Pagato__c, AQP_CaseId__r.AQP_Step__c, AQP_CaseId__r.isAllowAssignCase__c, AQP_CaseId__c, AQP_Data_Pagamento__c, AQP_Convertito__c, AQP_Canale_Pagamento__c, AQP_ID_Richiesta__c, AQP_Lotto__c, AQP_MAV_SAP__c, AQP_Codice_di_Pagamento__c,AQP_Appoprovincia__c, AQP_Apposportello__c, AQP_Progressivo__c, AQP_Sportello__c, AQP_Sezione__c, AQP_Numero_Fattura__c, AQP_CaseId__r.CaseNumber FROM AQP_Verifica_Incassi__c WHERE AQP_Verifica_Incasso__c <> \'Positivo\' AND AQP_CaseId__r.Status !=\'Chiuso\' AND AQP_Data_Pagamento__c <= ' + last4days;
        return Database.query(queryString);
    }

    global void execute(Database.BatchableContext bc, List<AQP_Verifica_Incassi__c> scope) {
        try {
            System.debug('##Scope => ' + scope);
            Map<String, AQP_VerificaIncassiController.verificaIncassoResponse> mResp = new Map<String, AQP_VerificaIncassiController.verificaIncassoResponse>();
            Map<String, AQP_Verifica_Incassi__c> mRec = new Map<String, AQP_Verifica_Incassi__c>();

            String queueId = [SELECT Id FROM Group WHERE DeveloperName = 'Coda_Attesa_BILCO' AND Type = 'Queue' LIMIT 1].Id;

            List<Case> casesList = new List<Case>();

            List<String> caseIdList = new List<String>();

            for (AQP_Verifica_Incassi__c vi : scope) {
                if (vi.AQP_CaseId__r.AQP_Step__c != 2) {
                    continue;
                }

                System.debug('DEBUG LOG 1: ## ' + vi.AQP_Data_Pagamento__c);

                System.debug('DEBUG LOG 2: ## ' + vi.AQP_CaseId__r.isAllowAssignCase__c);
                if (vi.AQP_Data_Pagamento__c.addDays(15) < Date.today()) {
                    if (!vi.AQP_CaseId__r.isAllowAssignCase__c) {
                        Case c = new Case();
                        c.Id = vi.AQP_CaseId__c;
                        c.isAllowAssignCase__c = true;
                        c.OwnerId = queueId;
                        casesList.add(c);
                        //AQP_VerificaIncassiController.sendEmail15days(vi.AQP_CaseId__r.CaseNumber);
                    }
                    continue;
                }
                AQP_VerificaIncassiController.verificaIncassoResponse verResp = AQP_VerificaIncassiController.sendVerificaIncassi(vi.Id, true);
                mResp.put(vi.Id, verResp);
                mRec.put(vi.Id, vi);
                caseIdList.add(vi.AQP_CaseId__c);
            }

            if (casesList.size() > 0) {
                //update casesList;
                System.debug('##Linea 47 casesList => ' + casesList);
                updateRecordsList(JSON.serialize(casesList));
            }

            System.debug('##caseIdList => ' + caseIdList);

            Map<String, List<Fattura__c>> mapFattCaseId = new Map<String, List<Fattura__c>>();
            List<Fattura__c> fattureList = [SELECT Id, Case__c, Case__r.CaseNumber, AQP_Numero_Fattura__c FROM Fattura__c WHERE Case__c IN :caseIdList];
            System.debug('##FattureList => ' + fattureList);
            System.debug('##FattureList size => ' + fattureList.size());
            for (Fattura__c f : fattureList) {
                List<Fattura__c> fList = mapFattCaseId.get(f.Case__c) != null ? mapFattCaseId.get(f.Case__c) : new List<Fattura__c>();
                fList.add(f);
                mapFattCaseId.put(f.Case__c, fList);
            }

            List<AQP_Verifica_Incassi__c> verList = new List<AQP_Verifica_Incassi__c>();

            for (String key : mResp.keySet()) {
                AQP_VerificaIncassiController.verificaIncassoResponse verResp = mResp.get(key);
                AQP_Verifica_Incassi__c vi = mRec.get(key);
                AQP_Verifica_Incassi__c veri = getRecordVeri(key, verResp, vi, mapFattCaseId);
                verList.add(veri);
            }

            if (verList.size() > 0) {
                update verList;
            }

            List<Case> cList = new List<Case>();
            for (AQP_Verifica_Incassi__c vi : verList) {
                String caseId = vi.AQP_CaseId__c;
                if (!vi.AQP_Verifica_Incasso__c.equalsIgnoreCase('Positivo')) {
                    continue;
                }
                System.debug('##VI => ' + vi);
                Case c = new Case();
                c.Id = caseId;
                /* START MOD 18/12/2023 Author:a.musto@almaviva.it CR => BG-000644*/
                //c.OwnerId = queueId;
                //c.isAllowAssignCase__c = true;
                c.AQP_TechSkip__c = true;
                c.Status = AQP_Constants.CASE_STATO_CHIUSO;
                c.Esito__c = AQP_Constants.CASE_ESITO_POSITIVO;
                c.AQP_Fase__c = '0';
                c.AQP_OrdineOperazione__c = '0';
                /* END MOD 18/12/2023 Author:a.musto@almaviva.it CR => BG-000644*/
                cList.add(c);
            }

            if (cList.size() > 0) {
                //update cList;
                System.debug('##Linea 79 cList => ' + cList);
                updateRecordsList(JSON.serialize(cList));
            }
        } catch (Exception e) {
            Id jobID = System.enqueueJob(new AQP_LogQueueable('AQP_VerificaIncassiBatch', 'execute', JSON.serialize(scope), String.valueOf(e.getCause()), String.valueOf(e.getLineNumber()), 'AQP_Integration_Log'));
        }
    }

    public void finish(Database.BatchableContext bc) {
        System.debug('finish');
    }

    public AQP_Verifica_Incassi__c getRecordVeri(String id, AQP_VerificaIncassiController.verificaIncassoResponse verResp, AQP_Verifica_Incassi__c vi, Map<String, List<Fattura__c>> mapFattCaseId) {
        AQP_Verifica_Incassi__c verToRet = new AQP_Verifica_Incassi__c();

        String esitoVI = '';
        String stato = '';

        List<String> numFattList = new List<String>();
        Map<String, String> mapFatt = new Map<String, String>();
        List<Fattura__c> fattureList = mapFattCaseId.get(vi.AQP_CaseId__c);

        for (Fattura__c f : fattureList) {
            mapFatt.put(f.AQP_Numero_Fattura__c.toUpperCase(), 'no');
            numFattList.add(f.AQP_Numero_Fattura__c.toUpperCase());
        }

        if (verResp.MESSAGE.equalsIgnoreCase('Errore')) {
            Id jobID = System.enqueueJob(new AQP_LogQueueable('AQP_VerificaIncassiController', 'updateRecordVeri', 'recordId => ' + id + '; verResp => ' + String.valueOf(verResp), verResp.MESSAGE, '', 'AQP_Integration_Log'));
            esitoVI = 'Negativo';
            stato = 'Aperto';
            //AQP_VerificaIncassiController.sendEmailKO(vi.AQP_CaseId__r.CaseNumber);
        } else if (verResp.T_OUTPUT.size() == 0) {
            esitoVI = 'Negativo';
            stato = 'Aperto';
            //AQP_VerificaIncassiController.sendEmailKO(vi.AQP_CaseId__r.CaseNumber);
        } else {
            for (AQP_VerificaIncassiController.responseStructure rs : verResp.T_OUTPUT) {
                /*if(rs.XBLNR.equalsIgnoreCase(vi.AQP_Numero_Fattura__c)){
                    esitoVI = 'Positivo';
                    stato = 'Chiuso';
                    break;
                }else {
                    esitoVI = 'Parzialmente Verificato';
                    stato = 'Aperto';
                }*/
                if (numFattList.contains(rs.XBLNR.toUpperCase())) {
                    mapFatt.put(rs.XBLNR.toUpperCase(), 'yes');
                }
            }

            for (String val : mapFatt.values()) {
                if (val == 'no') {
                    esitoVI = 'Parzialmente Verificato';
                    stato = 'Aperto';
                    break;
                }
                esitoVI = 'Positivo';
                stato = 'Chiuso';
            }
        }

        //vi.Id = id;
        vi.AQP_Verifica_Incasso__c = esitoVI;
        vi.AQP_Codice_di_Pagamento__c = verResp.codicePagamento;
        vi.AQP_Status__c = stato;
        //verToRet.AQP_CaseId__c = vi.AQP_CaseId__c;

        return vi;
    }

    //@Future
    public static void updateRecordsList(String jsonString) {
        List<Case> cList = (List<Case>) JSON.deserialize(jsonString, List<Case>.class);
        System.debug('##cList => ' + cList);
        update cList;
    }
}