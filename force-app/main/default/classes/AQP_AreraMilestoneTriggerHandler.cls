/**************
 *
 *
 *    *Authors: Raffaele Mauriello
 *    *Description: Trigger per la gestione degli indicatori Arera. Rifattorizzata il 03/07. I metodi di calcolo, dato che sono generici, sono presenti nella classe AQP_AreraMilestoneBusinessUtility.
 *    *Data: 03/07/2023
 *    *TestClass
 *
 *
 *************/
public without sharing class AQP_AreraMilestoneTriggerHandler {
    public static void beforeInsert(List<AQP_AreraMilestoneItem__c> triggerNew) {
        System.debug('AQP_AreraMilestoneTriggerHandler----------------START-------');
        Set<Id> indicatoreAreraSet = new Set<Id>();
        Set<Id> caseIdSet = new Set<Id>();
        for (AQP_AreraMilestoneItem__c amil : triggerNew) {
            if (amil.Indicatore_Arera__c != null) {
                indicatoreAreraSet.add(amil.Indicatore_Arera__c);
            }
            if (amil.Case__c != null) {
                caseIdSet.add(amil.Case__c);
            }
        }

        if (!indicatoreAreraSet.isEmpty()) {
            System.debug('AQP_AreraMilestoneTriggerHandler----------------Sto IF-------');
            Map<Id, AQP_Indicatore_Arera__c> indicatoreAreraMap = new Map<Id, AQP_Indicatore_Arera__c>([SELECT id, Durata__c, AQP_Business_Hours__c, Unita_di_tempo__c, AQP_Data_Apertura__c FROM AQP_Indicatore_Arera__c WHERE Id IN :indicatoreAreraSet]);

            /** do.migliaccio@almaviva.it - Data Partenza settato da campo su case - START **/
            Map<Id, Case> caseMap = new Map<Id, Case>([SELECT Id, AQP_Data_richiesta__c, AQP_DATA_RICEZIONE_PEC_DA_COMUNE_IA65__c, RecordTypeId, AQP_Data_Avvio_Indicatore_IA66__c FROM Case WHERE Id IN :caseIdSet]);
            /** do.migliaccio@almaviva.it - Data Partenza settato da campo su case - END **/

            for (AQP_AreraMilestoneItem__c amil : triggerNew) {
                if (amil.Indicatore_Arera__c != null && indicatoreAreraMap.containsKey(amil.Indicatore_Arera__c) && indicatoreAreraMap.get(amil.Indicatore_Arera__c).AQP_Business_Hours__c != null) {
                    /** do.migliaccio@almaviva.it - Data Partenza settato da campo su case - START **/
                    //Per settare data partenza milestone in base ad un campo del case, aggiungere casistica.
                    if (amil.Case__c != null && caseMap.containsKey(amil.Case__c)) {
                        //[START MOD RM 09/10/2023]  @Author:r.mauriello@almaviva.it @Description: Gestione Data Apertura Milestone da campo su Indicatore Arera
                        String valoreDataPartenza = String.isNotEmpty(indicatoreAreraMap.get(amil.Indicatore_Arera__c).AQP_Data_Apertura__c) ? indicatoreAreraMap.get(amil.Indicatore_Arera__c).AQP_Data_Apertura__c : AQP_Constants.INDICATORE_ARERA_DATA_RICHIESTA;
                        if (valoreDataPartenza.equals(AQP_Constants.INDICATORE_ARERA_DATA_RICHIESTA)) {
                            amil.Data_Partenza__c = caseMap.get(amil.Case__c).AQP_Data_richiesta__c; //--> Sempre popolato di default
                        } else if (valoreDataPartenza.equals(AQP_Constants.INDICATORE_ARERA_DATA_ATTUALE)) {
                            amil.Data_Partenza__c = System.now();
                        } else if (valoreDataPartenza.equals(AQP_Constants.INDICATORE_ARERA_DATA_RICEZIONE_PEC_COMUNE)) {
                            //amil.Data_Partenza__c = caseMap.get(amil.Case__c).AQP_DATA_RICEZIONE_PEC_DA_COMUNE_IA65__c != null ? caseMap.get(amil.Case__c).AQP_DATA_RICEZIONE_PEC_DA_COMUNE_IA65__c : caseMap.get(amil.Case__c).AQP_Data_richiesta__c;
                            amil.Data_Partenza__c = caseMap.get(amil.Case__c).AQP_DATA_RICEZIONE_PEC_DA_COMUNE_IA65__c != null ? caseMap.get(amil.Case__c).AQP_DATA_RICEZIONE_PEC_DA_COMUNE_IA65__c : caseMap.get(amil.Case__c).AQP_Data_Avvio_Indicatore_IA66__c != null ? caseMap.get(amil.Case__c).AQP_Data_Avvio_Indicatore_IA66__c : caseMap.get(amil.Case__c).AQP_Data_richiesta__c;
                        }
                        //[END MOD RM 09/10/2023] @Author:r.mauriello@almaviva.it @Description:Gestione Data Apertura Milestone da campo su Indicatore Arera
                        /* START MOD 20/03/2024 Author:a.musto@almaviva.it BG-000681*/
                        else if(valoreDataPartenza.equals(AQP_Constants.INDICATORE_ARERA_DATA_SOSTITUZIONE_CONTATORE)){
                            List<AQP_Verbale_Verifica_Contatore__c> vvcList = [SELECT Id, AQP_Data_Sostituzione_Contatore__c FROM AQP_Verbale_Verifica_Contatore__c WHERE AQP_Case__c =: amil.Case__c];
                            if(vvcList.size()==0){
                                amil.Data_Partenza__c = System.now();
                            }else{
                                AQP_Verbale_Verifica_Contatore__c vvc = vvcList[0];
                                amil.Data_Partenza__c =  vvc.AQP_Data_Sostituzione_Contatore__c!= null ? vvc.AQP_Data_Sostituzione_Contatore__c : System.now();
                                System.debug('##amil => '+amil);
                                System.debug('##amil.Data_Partenza__c => '+amil.Data_Partenza__c);
                            }
                        }
                        /* END MOD 20/03/2024 Author:a.musto@almaviva.it BG-000681*/
                    }
                    /** do.migliaccio@almaviva.it - Data Partenza settato da campo su case - END **/

                    Decimal dayToAdd = indicatoreAreraMap.get(amil.Indicatore_Arera__c).Durata__c;
                    Id busHourId = indicatoreAreraMap.get(amil.Indicatore_Arera__c).AQP_Business_Hours__c;
                    String unitaTempo = indicatoreAreraMap.get(amil.Indicatore_Arera__c).Unita_di_tempo__c;
                    Datetime endDateTime = AQP_AreraMilestoneBusinessUtility.calcolaDataScadenza(amil, busHourId, dayToAdd, unitaTempo);
                    amil.Data_Scadenza__c = endDateTime;
                    amil.AQP_Tempo_rimanente__c = AQP_AreraMilestoneBusinessUtility.calcolaTempoRimanente(amil, busHourId, endDateTime, unitaTempo);
                    System.debug('LENG tempo rimanente => '+amil.AQP_Tempo_rimanente__c.length());
                }
            }
        }

        System.debug('##AMIL FINALE => '+triggerNew);
    }
}