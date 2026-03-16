/**
 * Created by Do.Migliaccio on 09/10/2023.
 */

public with sharing class AQP_VerificaIncassiTriggerHandler {


    public static void beforeInsert(List<AQP_Verifica_Incassi__c> triggerNew) {
        //checkEsistenzaFattura(triggerNew);    --> Non più a trigger ma quando clicchi il tasto 'Esegui Verifica / Salva'
        checkDocumentoObbligatorio(triggerNew);
        checkUniqueVerificaIncassi(triggerNew);

        /* START MOD 19/01/2024 Author:a.musto@almaviva.it BG-000643*/
        setLottoOnrecord(triggerNew);
        /* END MOD 19/01/2024 Author:a.musto@almaviva.it BG-000643*/

    }

    public static void beforeUpdate(List<AQP_Verifica_Incassi__c> triggerOld, List<AQP_Verifica_Incassi__c> triggerNew) {
        /* START MOD 19/01/2024 Author:a.musto@almaviva.it BG-000643*/
        setLottoOnrecord(triggerNew);
        /* END MOD 19/01/2024 Author:a.musto@almaviva.it BG-000643*/

    }

    //Il controllo seguente verrà fatto al momento della pressione del tasto e non prima della creazione del record
    /*private static void checkEsistenzaFattura(List<AQP_Verifica_Incassi__c> verificaIncassiList) {
        //Metodo per controllare se esiste la fattura legata al case.
        Set<Id> caseIds = getCaseIdSet(verificaIncassiList);
        *//*Set<Id> caseIds = new Set<Id>();
        for(AQP_Verifica_Incassi__c vri: verificaIncassiList){
            if(vri.AQP_CaseId__c != null){
                caseIds.add(vri.AQP_CaseId__c);
            }
        }*//*

        //Cerco i record di fatture che hanno come caseId quelli usati dai record in ingresso.
        List<Fattura__c> fattureDBList = new List<Fattura__c>();
        fattureDBList =[SELECT Id, Case__c, Case__r.CaseNumber, AQP_Numero_Fattura__c FROM Fattura__c WHERE Case__c IN: caseIds];
        System.debug('fattureDBList: '+fattureDBList);

        Map<Id,String> fatturaIdCaseFatturaNumber = new Map<Id, String>();
        Set<Id> fattureCaseIds = new Set<Id>();
        for(Fattura__c f: fattureDBList){
            //fattureCaseIds.add(f.Case__c);
            fatturaIdCaseFatturaNumber.put(f.Case__c, f.AQP_Numero_Fattura__c);
        }

        //Vedo se esiste un record di Fattura legato al case usato sul record di Verifica Incassi. Se non esiste => errore
        for(AQP_Verifica_Incassi__c vi: verificaIncassiList){
            if(!fatturaIdCaseFatturaNumber.containsKey(vi.AQP_CaseId__c)){
                vi.addError('Non esistono Fatture per il corrente case.');
            }else{
                vi.AQP_Numero_Fattura__c = fatturaIdCaseFatturaNumber.get(vi.AQP_CaseId__c);
            }
        }
    }*/

    private static void checkDocumentoObbligatorio(List<AQP_Verifica_Incassi__c> verificaIncassiList) {
        Set<Id> caseIds = getCaseIdSet(verificaIncassiList);

        //Cerco i record di checklistItems con nomeDocumento 'Ricevuta di pagamento effettuato dal cliente' && Acquisito a 'True' che hanno come caseId quelli usati dai record in ingresso.
        //Nome Doc: Ricevuta di pagamento effettuato dal cliente
        //TODO: Per ora la ricerca funziona per nome, se verrà introdottoil codicedocumento sulla checklist => adeguare query
        List<AQP_Checklist_Item__c> cliDBList = new List<AQP_Checklist_Item__c>();
        cliDBList =[SELECT Id, AQP_Case__c, AQP_Case__r.CaseNumber FROM AQP_Checklist_Item__c WHERE AQP_Case__c IN: caseIds AND AQP_Acquisito__c = TRUE AND AQP_Nome_Documento__c = 'Ricevuta di pagamento effettuato dal cliente'];
        system.debug('cliDBList: '+cliDBList);

        Set<Id> cliCaseIds = new Set<Id>();
        for(AQP_Checklist_Item__c cli: cliDBList){
            cliCaseIds.add(cli.AQP_Case__c);
        }

        //Se il case indicato sul record di VI non rientra nel set ottenuto significa che il doc non è stato acquisito
        for(AQP_Verifica_Incassi__c vi: verificaIncassiList){
            if(!cliCaseIds.contains(vi.AQP_CaseId__c)){
                vi.addError('Attenzione: ci sono documenti obbligatori per l\'accettazione della richiesta non acquisiti');
            }
        }

    }

    private static void checkUniqueVerificaIncassi(List<AQP_Verifica_Incassi__c> verificaIncassiList) {
        //Metodo per controllare se già esiste un record di VerificaIncassi al case associato.
        Set<Id> caseIds = getCaseIdSet(verificaIncassiList);
        /*Set<Id> caseIds = new Set<Id>();
        for(AQP_Verifica_Incassi__c vri: verificaIncassiList){
            if(vri.AQP_CaseId__c != null){
                caseIds.add(vri.AQP_CaseId__c);
            }
        }*/

        //Cerco i record di verificaIncassi che hanno come caseId quelli usati dai record in ingresso.
        List<AQP_Verifica_Incassi__c> vriDBList = new List<AQP_Verifica_Incassi__c>();
        vriDBList =[SELECT Id, AQP_CaseId__c, AQP_CaseId__r.CaseNumber FROM AQP_Verifica_Incassi__c WHERE AQP_CaseId__c IN: caseIds];
        system.debug('vriDBList: '+vriDBList);

        if(vriDBList.size()>0){
            Map<Id,String> caseIdCaseNumber = new Map<Id, String>();
            for(AQP_Verifica_Incassi__c vi: vriDBList){
                caseIdCaseNumber.put(vi.AQP_CaseId__c, vi.AQP_CaseId__r.CaseNumber);
            }

            for(AQP_Verifica_Incassi__c vi: verificaIncassiList){
                if(caseIdCaseNumber.containsKey(vi.AQP_CaseId__c)){
                    vi.addError('Esiste già un record Verifica Incassi per il case: '+caseIdCaseNumber.get(vi.AQP_CaseId__c));
                    //vi.addError('Esiste già un record Verifica Incassi per il case.');
                }
            }
        }
    }


    private static Set<Id> getCaseIdSet(List<AQP_Verifica_Incassi__c> verificaIncassiList){
        //Per ottenere i caseId utilizzati nei record in ingresso
        Set<Id> caseIds = new Set<Id>();
        for(AQP_Verifica_Incassi__c vri: verificaIncassiList){
            if(vri.AQP_CaseId__c != null){
                caseIds.add(vri.AQP_CaseId__c);
            }
        }
        return caseIds;
    }

    /* START MOD 19/01/2024 Author:a.musto@almaviva.it BG-000643*/
    public static void setLottoOnrecord(List<AQP_Verifica_Incassi__c> verificaIncassiList){

        List<AQP_Config_Menu_Canale_Pagamenti__c> confMenList = [SELECT Id, AQP_Canale_Pagamento__c, AQP_Tipologia_Pagamento__c, AQP_Lotto_Pagamento__c FROM AQP_Config_Menu_Canale_Pagamenti__c];

        Map<String,String> confMenuMap = new Map<String, String>();
        for(AQP_Config_Menu_Canale_Pagamenti__c conf : confMenList){
            String keyMap = conf.AQP_Canale_Pagamento__c+'<->'+conf.AQP_Tipologia_Pagamento__c;
            confMenuMap.put(keyMap,conf.Id);
        }

        for(AQP_Verifica_Incassi__c vi : verificaIncassiList){
            if(String.isBlank(vi.AQP_Tipologia_Pagamento__c)){
                continue;
            }

            if(String.isBlank(vi.AQP_Canale_Pagamento__c)){
                continue;
            }

            String keyMap = vi.AQP_Canale_Pagamento__c+'<->'+vi.AQP_Tipologia_Pagamento__c;
            String lottoId = confMenuMap.get(keyMap);

            if(String.isBlank(lottoId)){
                vi.addError('Errore, non è presente un lotto per il "Tipo Pagamento" e "Canale Pagamento" scelto');
            }

            vi.AQP_Config_Menu_Canale_Pagamenti__c = lottoId;
        }

    }
    /* END MOD 19/01/2024 Author:a.musto@almaviva.it BG-000643*/
}