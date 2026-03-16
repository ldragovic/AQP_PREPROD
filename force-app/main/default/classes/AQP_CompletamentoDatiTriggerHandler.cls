/**
 * Created by F.Irrissuto on 23/02/2024.
 */

public with sharing class AQP_CompletamentoDatiTriggerHandler {
    public class InfoVerificaBlocco {
        Id caseId { get; set; }
        String tipoUso { get; set; }
        String contatoreAggiuntivo { get; set; }
        String tipoAllaccioDaRealizzare { get; set; }
        String consortile { get; set; }
    }
    public static void beforeUpdate(List<AQP_Completamento_Dati__c> triggerNew, Map<Id, AQP_Completamento_Dati__c> triggerOldMap) {
        List<AQP_Completamento_Dati__c> complDatiRicalcoloList = new List<AQP_Completamento_Dati__c>();
        Set<Id> caseIdBloccoFirmaContrattoSet = new Set<Id>();
        Set<Id> caseIdComplDatiChiusoSet = new Set<Id>();
        for (AQP_Completamento_Dati__c compNew : triggerNew) {
            // Gestione rateizzazione
            if (compNew.AQP_Stato__c == AQP_Constants.COMPLETAMENTODATI_STATO_CHIUSO) {
                caseIdComplDatiChiusoSet.add(compNew.AQP_Case__c);
            }
            //Gestione ricalcolo AQP_Rilascio_Info__c
            if (triggerOldMap.get(compNew.Id).AQP_Promo__c != compNew.AQP_Promo__c || triggerOldMap.get(compNew.Id).AQP_Dati_Sensibili__c != compNew.AQP_Dati_Sensibili__c) {
                complDatiRicalcoloList.add(compNew);
            }
            //Gestione editabilità Contratto firmato
            if(triggerOldMap.get(compNew.Id).AQP_Contratto_firmato__c != compNew.AQP_Contratto_firmato__c){
                caseIdBloccoFirmaContrattoSet.add(compNew.AQP_Case__c);
            }
        }
        //Evolutiva: Gestione Rateizzazione
        if (!caseIdComplDatiChiusoSet.isEmpty()) {
            gestioneRateizzazione(caseIdComplDatiChiusoSet, triggerNew);
        }
        //Evolutiva: Ricalcolo Rilascio Info
        if (!complDatiRicalcoloList.isEmpty()) {
            ricalcoloRilascioInfo(complDatiRicalcoloList);
        }
        //Evolutiva editabilità Firma Contratto
        if(!caseIdBloccoFirmaContrattoSet.isEmpty()){
            gestioneContrattoFirmato(caseIdBloccoFirmaContrattoSet,triggerNew);
        }
    }
    private static void gestioneRateizzazione(Set<Id> caseIdSet, List<AQP_Completamento_Dati__c> triggerNewList) {
        Set<Id> caseBloccoRateizzazioneSet = new Set<Id>();
        Map<String, AQP_Blocco_Rateizzazione_Compl_Dati__mdt> bloccoComplDatiMap = AQP_Blocco_Rateizzazione_Compl_Dati__mdt.getAll(); // recupero le condizioni da verificare
        if (!bloccoComplDatiMap.isEmpty()) {
            List<InfoVerificaBlocco> infoVerificaRateizzazioneList = retrieveInfoBloccoRateizzazione(caseIdSet); // recupero le informazioni dei ticket coinvolti
            if (!infoVerificaRateizzazioneList.isEmpty()) {
                for (InfoVerificaBlocco infoTicket : infoVerificaRateizzazioneList) {
                    // verifico il blocco della rateizzazione per ogni ticket coinvolto
                    Boolean bloccoRateizzazione = false;
                    for (String s : bloccoComplDatiMap.keySet()) {
                        Boolean risultatoVerifica = verificaCondizione(infoTicket, bloccoComplDatiMap.get(s)); // invio al metodo ticket e condizione e verifico se il ticket è eleggibile al blocco
                        // -> true se è verificata la condizione di blocco -> false se non è verificata la condizione di blocco
                        if (risultatoVerifica) {
                            bloccoRateizzazione = true;
                            break; // mi basta anche solo una condizione della tabella per effettuare il blocco della rateizzazione
                        }
                    }
                    if (bloccoRateizzazione) {
                        caseBloccoRateizzazioneSet.add(infoTicket.caseId);
                    }
                }
                if (!caseBloccoRateizzazioneSet.isEmpty()) {
                    for (AQP_Completamento_Dati__c complDatiInstNew : triggerNewList) {
                        if (caseBloccoRateizzazioneSet.contains(complDatiInstNew.AQP_Case__c) && complDatiInstNew.AQP_Modalit_Pagamento__c != AQP_Constants.COMPLETAMENTODATI_MOD_PAGAMENTO_UNICO) {
                            complDatiInstNew.addError('AQP_Modalit_Pagamento__c', 'Non è possibile rateizzarare la modalità di pagamento. Scegliere il valore "Unico" per proseguire con il salvataggio del record.');
                        }
                    }
                }
            }
        }
    }

    private static void ricalcoloRilascioInfo(List<AQP_Completamento_Dati__c> complDatiRicList) {
        List<AQP_Rilascio_Info__mdt> rilacioInfoList = [SELECT AQP_RI__c, AQP_Qualita__c, AQP_Comunicazione__c, AQP_Societa_terzi__c FROM AQP_Rilascio_Info__mdt];
        if (!rilacioInfoList.isEmpty()) {
            for (AQP_Completamento_Dati__c cmdInst : complDatiRicList) {
                for (AQP_Rilascio_Info__mdt rli : rilacioInfoList) {
                    if (cmdInst.AQP_Promo__c.equalsIgnoreCase(rli.AQP_Comunicazione__c) && cmdInst.AQP_Dati_Sensibili__c.equalsIgnoreCase(rli.AQP_Societa_terzi__c) && rli.AQP_Qualita__c.equalsIgnoreCase('S')) {
                        cmdInst.AQP_Rilascio_Info__c = rli.AQP_RI__c;
                        break;
                    }
                }
            }
        }
    }
    private static List<infoVerificaBlocco> retrieveInfoBloccoRateizzazione(set<Id> caseIdSet) {
        List<infoVerificaBlocco> infoVerificaBloccoList = new List<infoVerificaBlocco>();
        List<AQP_Appuntamento__c> appuntamentiList = [SELECT id, AQP_STATO_APPUNTAMENTO__c, AQP_TIPO_USO__c, AQP_Contatore_Aggiuntivo__c, AQP_TIPO_ALLACCIO_DA_REALIZZARE__c, AQP_Case__c, (SELECT Id, AQP_Appuntamento__c, AQP_Fogna_Consortile_Ubicazione__c FROM Ubicazione_Impianti__r) FROM AQP_Appuntamento__c WHERE AQP_Case__c IN :caseIdSet AND AQP_STATO_APPUNTAMENTO__c = :AQP_Constants.APPUNTAMENTO_STATO_ATTIVITA_CONCLUSA];
        if (!appuntamentiList.isEmpty()) {
            for (AQP_Appuntamento__c app : appuntamentiList) {
                infoVerificaBlocco infoInst = new InfoVerificaBlocco();
                List<AQP_Ubicazione_Impianto__c> ubiList = app.Ubicazione_Impianti__r;
                if (!ubiList.isEmpty()) {
                    infoInst.consortile = verificaFognaConsortile(ubiList); // ritorna S - N - X
                }
                infoInst.caseId = app.AQP_Case__c;
                infoInst.tipoUso = app.AQP_TIPO_USO__c;
                infoInst.tipoAllaccioDaRealizzare = app.AQP_TIPO_ALLACCIO_DA_REALIZZARE__c;
                infoInst.contatoreAggiuntivo = app.AQP_Contatore_Aggiuntivo__c;
                infoVerificaBloccoList.add(infoInst);
            }
        }
        return infoVerificaBloccoList;
    }
    private static Boolean verificaCondizione(InfoVerificaBlocco info, AQP_Blocco_Rateizzazione_Compl_Dati__mdt cond) {
        Boolean verificaReturn;
        Boolean checkTipoUso = true;
        Boolean checkContatoreAggiuntivo = true;
        Boolean checkTipoAllaccio = true;
        Boolean checkConsortile = true;
        if (String.isNotEmpty(cond.AQP_TIPO_USO__c) || String.isNotEmpty(cond.AQP_CONTATORE_AGGIUNTIVO__c) || String.isNotEmpty(cond.AQP_TIPO_ALLACCIO_DA_REALIZZARE__c) || String.isNotEmpty(cond.AQP_CONSORTILE__c)) {
            if (String.isNotEmpty(cond.AQP_TIPO_USO__c) && String.isNotEmpty(info.tipoUso) && !cond.AQP_TIPO_USO__c.equalsIgnoreCase(info.tipoUso)) {
                checkTipoUso = false;
            }
            if (String.isNotEmpty(cond.AQP_CONTATORE_AGGIUNTIVO__c) && String.isNotEmpty(info.contatoreAggiuntivo) && !cond.AQP_CONTATORE_AGGIUNTIVO__c.equalsIgnoreCase(info.contatoreAggiuntivo)) {
                checkContatoreAggiuntivo = false;
            }
            if (String.isNotEmpty(cond.AQP_TIPO_ALLACCIO_DA_REALIZZARE__c) && String.isNotEmpty(info.tipoAllaccioDaRealizzare) && !cond.AQP_TIPO_ALLACCIO_DA_REALIZZARE__c.equalsIgnoreCase(info.tipoAllaccioDaRealizzare)) {
                checkTipoAllaccio = false;
            }
            if (String.isNotEmpty(cond.AQP_CONSORTILE__c) && String.isNotEmpty(info.consortile) && !cond.AQP_CONSORTILE__c.equalsIgnoreCase(info.consortile)) {
                checkConsortile = false;
            }
            verificaReturn = checkTipoUso && checkContatoreAggiuntivo && checkTipoAllaccio && checkConsortile;
        } else {
            verificaReturn = false;
        }
        return verificaReturn;
    }

    private static String verificaFognaConsortile(List<AQP_Ubicazione_Impianto__c> ubicazioniImpList) {
        String fognaConsortileResult = '';
        System.debug('Ubicazione ImpList : ' + ubicazioniImpList);
        for (Integer i = 0; i < ubicazioniImpList.size(); i++) {
            System.debug('FOgna COnsortile ' + ubicazioniImpList[i].AQP_Fogna_Consortile_Ubicazione__c);
            if (i == 0) {
                if (ubicazioniImpList[0].AQP_Fogna_Consortile_Ubicazione__c == null) {
                    return fognaConsortileResult = 'X';
                }
                fognaConsortileResult = ubicazioniImpList[0].AQP_Fogna_Consortile_Ubicazione__c;
            } else {
                if (ubicazioniImpList[i].AQP_Fogna_Consortile_Ubicazione__c != null && !fognaConsortileResult.equalsIgnoreCase(ubicazioniImpList[i].AQP_Fogna_Consortile_Ubicazione__c)) {
                    fognaConsortileResult = 'X';
                    break;
                }
            }
        }
        return fognaConsortileResult;
    }

    private static void gestioneContrattoFirmato(Set<Id> caseIdSet, List<AQP_Completamento_Dati__c> trNewList){
        List<AQP_Appuntamento__c> appList = [SELECT Id,AQP_Stato__c,AQP_Case__c,AQP_ContrattoObbligatorio__c,CreatedDate FROM AQP_Appuntamento__c WHERE AQP_Case__c IN:caseIdSet AND AQP_Stato__c = 'ATTIVITA CONCLUSA' ORDER BY CreatedDate DESC];
        if(!appList.isEmpty()){
            Map<Id,Boolean> caseIdFirmaContrattoMap = new Map<Id,Boolean>(); // chiave: caseId - valore: blocco
            for(AQP_Appuntamento__c app: appList){
                if(!caseIdFirmaContrattoMap.containsKey(app.AQP_Case__c)){
                    if(String.isNotEmpty(app.AQP_ContrattoObbligatorio__c) && app.AQP_ContrattoObbligatorio__c.equalsIgnoreCase('N')){
                        caseIdFirmaContrattoMap.put(app.AQP_Case__c, true);
                    }else{
                        caseIdFirmaContrattoMap.put(app.AQP_Case__c, false);
                    }
                }
            }
            if(!caseIdFirmaContrattoMap.isEmpty()){
                for(AQP_Completamento_Dati__c compl: trNewList){
                    if(caseIdFirmaContrattoMap.containsKey(compl.AQP_Case__c) && caseIdFirmaContrattoMap.get(compl.AQP_Case__c)){
                        compl.addError('Non è possibile modificare il campo Contratto Firmato, l\'informazione ricevuta da geocall riguardo l\'obbligatorietà del contratto, non può essere modificata.' ,compl.AQP_Contratto_firmato__c);
                    }
                }
            }

        }
    }



}