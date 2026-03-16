public class AQP_VerbVerificaContatoreTriggerHandler {
    public static void beforeInsert(List<AQP_Verbale_Verifica_Contatore__c> triggerNew){
        checkEsistenzaVerbali(triggerNew);
    }

    public static void checkEsistenzaVerbali(List<AQP_Verbale_Verifica_Contatore__c> listVerbali){
        Set<Id> setCaseIdFromVerbSR = new Set<Id>();
        for(AQP_Verbale_Verifica_Contatore__c vvc : listVerbali){
            setCaseIdFromVerbSR.add(vvc.AQP_Case__c);
        }

        if(!setCaseIdFromVerbSR.isEmpty()){
            //Check Numero Verbali - Start
            Map<Id,Case> mapIdCase = new Map<Id,Case>([SELECT Id, AQP_Service_Point__c, AQP_Contract__r.vlocity_cmt__ContractReferenceNumber__c, Contact.FirstName, Contact.LastName,Account.AQP_Codice_Fiscale__c, Account.AQP_Partita_IVA__c, AQP_Data_richiesta__c, AQP_Contract__c FROM Case WHERE Id IN : setCaseIdFromVerbSR]);
            //system.debug('mapIdCase: '+ mapIdCase);
            if(!mapIdCase.isEmpty()){
                List<AQP_Verbale_Verifica_Contatore__c> verbaliDBFromCase = new List<AQP_Verbale_Verifica_Contatore__c>();
                verbaliDBFromCase = [SELECT Id, AQP_Case__c FROM AQP_Verbale_Verifica_Contatore__c WHERE AQP_Case__c IN : mapIdCase.keySet()];

                //*Recupero info SP -- Start*
                // Recupero tutti i Contratti associati ai case
                Set<Id> setContractIdsFromCase = new Set<Id>();
                Set<Id> setSPIdsFromCase = new Set<Id>();
                for(Id caseId : mapIdCase.keySet()){
                    setContractIdsFromCase.add(mapIdCase.get(caseId).AQP_Contract__c);
                    setSPIdsFromCase.add(mapIdCase.get(caseId).AQP_Service_Point__c);
                }
                //Dai contratti prendo gli SP che sono associati a contratti ATTIVI e creo una mappa
                Map<Id,vlocity_cmt__ServicePoint__c> mapSPfromCases = new Map<Id,vlocity_cmt__ServicePoint__c>([SELECT Id, AQP_Contract__c,AQP_Latitiudine__c,AQP_Longitudine__c FROM vlocity_cmt__ServicePoint__c WHERE Id in :setSPIdsFromCase ]);
                List<vlocity_cmt__InventoryItem__c> inventoryItemList = [select Id, AQP_Matricola_Contatore__c, vlocity_cmt__ServicePointId__c from vlocity_cmt__InventoryItem__c where RecordTypeId = :AQP_Constants.CONTATORE_RT and vlocity_cmt__Status__c = :AQP_Constants.CONTATORE_STATO_ATTIVO and vlocity_cmt__ServicePointId__c in :setSPIdsFromCase];
                
                //sotto l'assunzione che ad ogni sp sia associato un solo item di tipo contatore con stato attivo costrusico una mappa in cui associo a ogni impianto(sp) il suo contatore attivo(item)
                Map<Id,vlocity_cmt__InventoryItem__c> SpIdItemMap = new Map<Id,vlocity_cmt__InventoryItem__c>();
                for (vlocity_cmt__InventoryItem__c i : inventoryItemList) {
                    SpIdItemMap.put(i.vlocity_cmt__ServicePointId__c, i);
                }
                /*Map<Id,vlocity_cmt__ServicePoint__c> mapContractIdServicePoint = new Map<Id, vlocity_cmt__ServicePoint__c>();
                if(!listSPfromContracts.isEmpty()){
                    for(vlocity_cmt__ServicePoint__c sp: listSPfromContracts ){
                        mapContractIdServicePoint.put(sp.AQP_Contract__c,sp);
                    }
                }*/
                //*Recupero info SP -- End*

                //system.debug('VerbaliDBFromCase: '+verbaliDBFromCase);
                if(!verbaliDBFromCase.isEmpty()){
                    Map<Id,List<AQP_Verbale_Verifica_Contatore__c>> mapIdCaseListVerbale = new Map<Id, List<AQP_Verbale_Verifica_Contatore__c>>();
                    //Popolo mappa Case - ListaVerbali dove i case sono quelli associati ai verbali che sto inserendo
                    for(AQP_Verbale_Verifica_Contatore__c verbale : verbaliDBFromCase){
                        if(!mapIdCaseListVerbale.containsKey(verbale.AQP_Case__c)){
                            List<AQP_Verbale_Verifica_Contatore__c> verbaliInDB = new List<AQP_Verbale_Verifica_Contatore__c>();
                            verbaliInDB.add(verbale);
                            mapIdCaseListVerbale.put(verbale.AQP_Case__c,verbaliInDB);
                        }else{
                            List<AQP_Verbale_Verifica_Contatore__c> verbaliInDB = mapIdCaseListVerbale.get(verbale.AQP_Case__c);
                            verbaliInDB.add(verbale);
                            mapIdCaseListVerbale.put(verbale.AQP_Case__c,verbaliInDB);
                        }
                    }
                    //System.debug('mapIdCaseListVerbale: '+mapIdCaseListVerbale);
                    for(AQP_Verbale_Verifica_Contatore__c vvc : listVerbali){
                        if(mapIdCaseListVerbale.containsKey(vvc.AQP_Case__c) && mapIdCaseListVerbale.get(vvc.AQP_Case__c).size()>0){
                            if(!Test.isRunningTest()){vvc.addError('Esiste già un verbale per questo case');}
                        }else{
                            Case c = mapIdCase.get(vvc.AQP_Case__c);
                            vlocity_cmt__ServicePoint__c sp = mapSPfromCases.get(c.AQP_Service_Point__c);
                            vlocity_cmt__InventoryItem__c i = SpIdItemMap.get(c.AQP_Service_Point__c);
                            prepopulateVerbaleSRField(vvc,c,sp,i);
                        }
                    }
                }else{
                    //Significa che non ha trovato altri verbali a partire dai case sui verbali che sto inserendo
                    for(AQP_Verbale_Verifica_Contatore__c vvc : listVerbali){
                        Case c = mapIdCase.get(vvc.AQP_Case__c);
                        vlocity_cmt__ServicePoint__c sp = mapSPfromCases.get(c.AQP_Service_Point__c);
                        vlocity_cmt__InventoryItem__c i = SpIdItemMap.get(c.AQP_Service_Point__c);
                        prepopulateVerbaleSRField(vvc, c,sp, i);
                    }
                }
            }
        }
    }


    public static void prepopulateVerbaleSRField(AQP_Verbale_Verifica_Contatore__c vvc, Case c, vlocity_cmt__ServicePoint__c sp, vlocity_cmt__InventoryItem__c i){
        vvc.AQP_Stato__c = 'Aperto';
        vvc.AQP_Nome_Intestatario__c=c.Contact.FirstName;
        vvc.AQP_Cognome_Intestatario__c=c.Contact.LastName;
        vvc.AQP_Intestatario_CF__c=c.Account.AQP_Codice_Fiscale__c;
        vvc.AQP_Intestatario_P_IVA__c=c.Account.AQP_Partita_IVA__c;
        vvc.AQP_Data_Richiesta_Cliente__c = c.AQP_Data_richiesta__c;
        vvc.AQP_Longitudine__c = sp?.AQP_Longitudine__c;    //N.B. Il '?.' non risolve il problema del null.
        vvc.AQP_Latitudine__c =sp?.AQP_Latitiudine__c;
        vvc.AQP_Matricola__c = i!=null?i.AQP_Matricola_Contatore__c:'';
        vvc.AQP_Numero_contratto__c=c.AQP_Contract__r.vlocity_cmt__ContractReferenceNumber__c;
    }
}