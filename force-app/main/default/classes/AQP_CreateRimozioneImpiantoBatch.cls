/**************
 *
 *
 *    *Authors: Raffaele Mauriello
 *    *Description: Batch per la generazione dei case correlati al recesso
 *    *Data: 01/08/2023
 *    *TestClass
 *
 *
 *************/

public with sharing class AQP_CreateRimozioneImpiantoBatch implements Database.Batchable<sObject>, Database.Stateful {
    public static Id rimozioneImpiantoId;
    public static Date dataRimozioneStart;
    public static Date dataRimozioneEnd;
    public static Date dataRimozioneNuovoAllaccio;
    public static String caseStatus;
    public static String esitoPositivoCase;
    public static String recessoId;
    public static String nuovoAllaccioId;
    public Map<Id, AQP_Ulteriori_Dettagli__c> caseIdUlterioriDettagliMap = new Map<Id, AQP_Ulteriori_Dettagli__c>();

    public Database.QueryLocator start(Database.BatchableContext BC) {
        recessoId = AQP_Constants.RECESSO_RECORDTYPEID;
        nuovoAllaccioId = AQP_Constants.NUOVO_ALLACCIO_RECORDTYPEID;
        AQP_Rimozione_Impianto_Custom_Batch__mdt configBatch = AQP_Rimozione_Impianto_Custom_Batch__mdt.getInstance('Configurazione_Rimozione_Impianto');
        Decimal mesiRimozione = 6;
        Decimal giorniComunicazioneRimozione = 140;
        Decimal giorniDeltaComunicazione = 40;
        if (configBatch != null && configBatch.AQP_Numero_Mesi__c != null && configBatch.AQP_Numero_Giorni_Comunicazione__c != null && configBatch.AQP_Numero_Giorni_Post_Mail__c != null) {
            mesiRimozione = configBatch.AQP_Numero_Mesi__c;
            giorniComunicazioneRimozione = configBatch.AQP_Numero_Giorni_Comunicazione__c;
            giorniDeltaComunicazione = configBatch.AQP_Numero_Giorni_Post_Mail__c;
        }

        //Giorni per la gestione del recesso: Sono X mesi a partire dalla chiusura del case di recesso - Oggi meno X mesi
        //dataRimozione = Date.today();

        //[START MOD RM 29/02/2024]  @Author:r.mauriello@almaviva.it @Description:Gestione giorno chiusura
        dataRimozioneStart = Date.today().addMonths(-Integer.valueOf(mesiRimozione));
        dataRimozioneEnd = Date.today().addMonths(-Integer.valueOf(mesiRimozione)).addDays(1);
        //solo per test impostiamo per oggi
        /*dataRimozioneStart = Date.today();
        dataRimozioneEnd = Date.today().addDays(1);
        */
        //Giorni per la gestione del nuovo allaccio: Sono Y giorni a partire dalla data di invio comunicazione scadenza  DataComunicazione-Y Giorni
        //La data di comunicazione è calcolata nel batch AQP_MailContrattualizzazione come Oggi meno X giorni (dalla data chiusura)
        //dataRimozioneNuovoAllaccio = Date.today().addDays(-Integer.valueOf(giorniDeltaComunicazione));
        dataRimozioneNuovoAllaccio = Date.today();

        caseStatus = 'Chiuso';
        esitoPositivoCase = 'Positivo';
        List<String> statiImpiantoDaRimuovere = new List<String>{ AQP_Constants.IMPIANTO_STATO_RECEDUTO }; //GESTIONE DELLA RICONTRATTUALIZZAZIONE
        List<String> statiImpiantoLibero = new List<String>{ AQP_Constants.IMPIANTO_STATO_LIBERO };
        List<String> excludedInstallationTypeList = new List<String>{'IDMA','IIMA','IDMP','IIMP','FOAL'};

        //I campi recuperati nei fields vengono clonati dal deepclone
        String fields = 'Id,ParentId,CaseNumber,AQP_Lettura_Contatore__c, AQP_Service_Point__c,AQP_Processo__c,AQP_Tipologia__c, AQP_Sottocategoria__c, AQP_Categoria__c,';
        String fields2 = 'AQP_Macrocategoria__c, AccountId, ContactId, RecordTypeId, AQP_Skip_Engine__c, AQP_Fase__c, AQP_Contract__c,AQP_BillingAccount__c ';
        // String filters = 'FROM Case WHERE (RecordTypeId=:recessoId OR RecordTypeId=:nuovoAllaccioId) and ClosedDate>=:dataRimozioneUpperLimit AND ClosedDate<=:dataRimozione and Status=:caseStatus AND AQP_Service_Point__r.AQP_STATO__c IN : statiImpiantoDaRimuovere ';
        String filters = 'FROM Case WHERE (RecordTypeId=:recessoId AND Status=:caseStatus AND ClosedDate>=:dataRimozioneStart AND ClosedDate<:dataRimozioneEnd AND AQP_Service_Point__r.AQP_STATO__c =: statiImpiantoDaRimuovere AND Esito__c=:esitoPositivoCase AND AQP_Service_Point__r.vlocity_cmt__InstallationType__c NOT IN :excludedInstallationTypeList) OR (RecordTypeId=:nuovoAllaccioId AND AQP_Data_Mail_Ricontrattualizzazione__c=:dataRimozioneNuovoAllaccio AND Status=:caseStatus AND AQP_Service_Point__r.AQP_STATO__c =: statiImpiantoLibero AND Esito__c=:esitoPositivoCase AND AQP_Service_Point__r.vlocity_cmt__InstallationType__c NOT IN :excludedInstallationTypeList)';

        if (Test.isRunningTest()) {
            filters = 'FROM Case';
        }

        String query = 'Select' + ' ' + fields + ' ' + fields2 + ' ' + filters;

        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext BC, List<Case> caseList) {
        try {
            rimozioneImpiantoId = Schema.SObjectType.Case.getRecordTypeInfosByDeveloperName().get('AQP_Rimozione_Impianto').getRecordTypeId();
            AQP_Rimozione_Impianto_Custom_Batch__mdt configBatch = AQP_Rimozione_Impianto_Custom_Batch__mdt.getInstance('Configurazione_Rimozione_Impianto');

            if (configBatch != null) {
                String codaAssegnazione = String.isNotBlank(configBatch.AQP_Coda_Assegnazione__c) ? configBatch.AQP_Coda_Assegnazione__c : 'ATO';
                String fase = String.isNotBlank(configBatch.AQP_Fase__c) ? configBatch.AQP_Fase__c : '1';
                String operazione = String.isNotBlank(configBatch.AQP_Ordine_Operazione__c) ? configBatch.AQP_Ordine_Operazione__c : '3';
                String macrocategoria = String.isNotBlank(configBatch.AQP_Macrocategoria__c) ? configBatch.AQP_Macrocategoria__c : 'Contrattualistica';
                String categoria = String.isNotBlank(configBatch.AQP_Categoria__c) ? configBatch.AQP_Categoria__c : 'AQP_Categoria__c';
                String sottocategoria = String.isNotBlank(configBatch.AQP_Sottocategoria__c) ? configBatch.AQP_Sottocategoria__c : 'AQP_Sottocategoria__c';
                String numeroSteps = String.isNotBlank(configBatch.AQP_Numero_Steps__c) ? configBatch.AQP_Numero_Steps__c : '1';
                String processo = String.isNotBlank(configBatch.AQP_Processo__c) ? configBatch.AQP_Processo__c : 'RimozioneImpianto';
                Decimal step = configBatch.AQP_Step__c != null ? Integer.valueOf(configBatch.AQP_Step__c) : 1;
                String faseSuccessiva = String.isNotBlank(configBatch.AQP_Fase_Successiva__c) ? configBatch.AQP_Fase_Successiva__c : '1';
                String operazioneSuccessiva = String.isNotBlank(configBatch.AQP_Operazione_Successiva__c) ? configBatch.AQP_Operazione_Successiva__c : '4';

                Set<Id> caseIdSet = new Set<Id>();
                for (Case c : caseList) {
                    caseIdSet.add(c.Id);
                }

                List<Group> queueList = [SELECT Id, DeveloperName FROM Group WHERE DeveloperName = :codaAssegnazione AND Type = 'Queue'];
                List<Case> caseCorrelati = [SELECT Id, ParentId FROM Case WHERE ParentId IN :caseIdSet AND recordTypeId = :rimozioneImpiantoId];
                Set<Id> caseCorrelatiParentId = new Set<Id>();
                for (Case c : caseCorrelati) {
                    caseCorrelatiParentId.add(c.ParentId);
                }

                List<AQP_Ulteriori_Dettagli__c> ulterioriDettagliList = [
                    SELECT Id, IsDeleted, Name, RecordTypeId, CreatedDate, CreatedById, LastModifiedDate, LastModifiedById, SystemModstamp, AQP_Abitativo_Nr__c, AQP_Altro__c, AQP_Artig_Agric_Ind_Nr__c, AQP_Case__c, AQP_Codice__c, AQP_Commerciale_Nr__c, AQP_Categoria_Tariffa__c, AQP_Comune_concessione__c, AQP_Dal__c, AQP_Data_Iscrizione__c, AQP_Data_rilascio_concessione__c, AQP_Desc_Tipo_Impianto__c, AQP_Descrizione__c, AQP_Dispone__c, AQP_Domiciliazione_bancaria__c, AQP_Foglio_di_mappa__c, AQP_Fognante_depurativa__c, AQP_Fontanine_Idranti_Nr__c, AQP_Gestore__c, AQP_Il__c, AQP_Immobile__c, AQP_Impianto__c, AQP_In_Data__c, AQP_Moduli_Impegnativi_Contr_Nr__c, AQP_Non_potabile__c, AQP_Nr_Autorizzazione__c, AQP_Nr_Componenti_familiari__c, AQP_Nr_Concessione_edilizia__c, AQP_Nr_Contratto_Affitto__c, AQP_Nr_Domanda_Sanatoria__c, AQP_Nr_Iscrizione__c, AQP_Nr_Ric_pag_Sanatoria__c, AQP_Particella__c, AQP_Pericolosita__c, AQP_Potabile__c, AQP_Presenze_stabili__c, AQP_Pubblico_Nr__c, AQP_Registrato_il__c, AQP_Documenti_Aggiuntivi__c, AQP_Sezione_urbana__c, AQP_Stato__c, AQP_Subalterno_particella__c, AQP_Tipo_Richiesta__c, AQP_Tipo_Somministrazione__c, AQP_Tipo_allaccio_da_realizzare__c, AQP_Tipo_di_scarico__c, AQP_Tipo_fonte_idrica__c, AQP_Uso_AQP__c, AQP_Provvisorio__c, AQP_Tipo_Collegamento__c, AQP_Dichiarazione_muro_del_contatore__c, AQP_Numero_Moduli_Contrattuali__c, AQP_CIG__c, AQP_CUP__c, AQP_CUU__c, AQP_Codice_Destinatario__c, AQP_Data_Determina__c, AQP_Regime_IVA__c, AQP_Determina_Dirigenziale__c, AQP_Domanda_in_Sanatoria_presentata_a__c, AQP_in_qualita_di__c, AQP_Di_essere__c, AQP_Essere_dal__c, AQP_Skip_Validation__c, AQP_Non_Disalimentabile__c, AQP_BIC_SWIFT__c, AQP_Categoria_Attivita__c, AQP_Causale_Non_disalimentabilita__c, AQP_Cauzione_In_Richiesta__c, AQP_Check_Registrazione_Telefonata__c, AQP_Classificazione_Giuridica__c, AQP_Codice_Ateco__c, AQP_Consenso1__c, AQP_Consenso2__c, AQP_Descrizione_Categoria_Attivita__c, AQP_Dettaglio_Uso_Domestico__c, AQP_Disponibilita_Fonti_Idriche__c, AQP_Disponibilita_servizi_AQP__c, AQP_Flag_Preventivo__c, AQP_Fonti_Idriche_AcqRurali__c, AQP_Fonti_Idriche_Altro__c, AQP_Fonti_Idriche_Cisterne__c, AQP_Fonti_Idriche_Pozzi__c, AQP_Immobile_Realizzato__c, AQP_Impianto_Multiplo__c, AQP_Non_Accatastabile__c, AQP_Non_Accatastato__c, AQP_Persona__c, AQP_RealizImmobileAnte01011977__c, AQP_Richiede_FatturaNo__c, AQP_Richiede_FatturaSi__c, AQP_Sesso__c, AQP_Tipo_Edificio__c, AQP_Tipo_Uso__c, AQP_Titolare__c, AQP_Uso_Servizio__c, AQP_zTmpCreaFiglio__c, AQP_zTmpDelete__c, AQP_Residente__c, AQP_Comune__c, AQP_Dati_Sensibili__c, AQP_Qualita__c, AQP_Promo__c, AQP_ComuneConcessione__c, AQP_Dal_Comune__c, AQP_Nr_Autorizzazione_AUA__c, AQP_Data_rilascio_AUA__c, AQP_Tipo_Allaccio_fogna__c, AQP_Account_Servizio__c, AQP_Contratto_servizio__c, AQP_Tipo_Somministrazione_Dipendente__c, AQP_Uso_Servizio_Dipendente__c, AQP_Tipo_allaccio_da_realizzare_Dipend__c
                    FROM AQP_Ulteriori_Dettagli__c
                    WHERE AQP_Case__c IN :caseIdSet
                ];
                //Map<Id, AQP_Ulteriori_Dettagli__c> caseIdUlterioriDettagliMap = new Map<Id, AQP_Ulteriori_Dettagli__c>();
                for (AQP_Ulteriori_Dettagli__c ultDet : ulterioriDettagliList) {
                    if (!caseIdUlterioriDettagliMap.containsKey(ultDet.AQP_Case__c)) {
                        caseIdUlterioriDettagliMap.put(ultDet.AQP_Case__c, ultDet);
                    }
                }
                System.debug('RAF 1: ' + caseIdUlterioriDettagliMap);

                List<Case> caseToCloneList = new List<Case>();
                for (Case c : caseList) {
                    if (!caseCorrelatiParentId.contains(c.Id)) {
                        Case clonedCase = c.clone(false, true, false, false);
                        clonedCase.RecordTypeId = rimozioneImpiantoId;
                        clonedCase.AQP_Macrocategoria__c = macrocategoria;
                        clonedCase.AQP_Categoria__c = categoria;
                        clonedCase.AQP_Sottocategoria__c = sottocategoria;
                        clonedCase.AQP_Skip_Engine__c = true;
                        clonedCase.AQP_Fase__c = fase;
                        clonedCase.AQP_Processo__c = processo;
                        clonedCase.AQP_OrdineOperazione__c = operazione;
                        clonedCase.AQP_Step__c = step;
                        clonedCase.Steps__c = numeroSteps;
                        clonedCase.ParentId = c.Id;
                        clonedCase.OwnerId = !queueList.isEmpty() ? queueList[0].Id : UserInfo.getUserId();
                        clonedCase.AQP_Fase_Successiva__c = faseSuccessiva;
                        clonedCase.AQP_Operazione_Successiva__c = operazioneSuccessiva;
                        clonedCase.Description = 'Creato per scadenza termini Contrattualizzazione Nuovo Impianto - ' + c.CaseNumber;
                        clonedCase.Origin = 'Backoffice';
                        clonedCase.AQP_Case_creato_automaticamente__c = true;
                        clonedCase.AQP_Skill_Territory__c = 'Abitato';
                        caseToCloneList.add(clonedCase);
                    }
                }

                Set<Id> newCaseSetId = new Set<Id>();
                if (!caseToCloneList.isEmpty()) {
                    insert caseToCloneList;
                    List<AQP_Ulteriori_Dettagli__c> ulterioriDettagliToInsertList = new List<AQP_Ulteriori_Dettagli__c>();
                    System.debug('CloneCaseList: ' + caseToCloneList);
                    List<Task> taskList = new List<Task>();
                    for (Case clonedC : caseToCloneList) {
                        System.debug('RafCaseParentId: ' + clonedC.ParentId);
                        System.debug('RafMap: ' + JSON.serializePretty(caseIdUlterioriDettagliMap));
                        System.debug('Keyset:' + caseIdUlterioriDettagliMap.Keyset());
                        if (caseIdUlterioriDettagliMap.containsKey(clonedC.ParentId)) {
                            AQP_Ulteriori_Dettagli__c uD = caseIdUlterioriDettagliMap.get(clonedC.ParentId).clone(false, true, false, false);
                            ud.AQP_Case__c = clonedC.Id;
                            ulterioriDettagliToInsertList.add(uD);
                        }

                        Task t = new Task();
                        t.AQP_Azione__c = 'SceltaAzione';
                        t.AQP_Fase__c = fase;
                        t.AQP_Fase_Successiva__c = faseSuccessiva;
                        t.AQP_OrdineOperazione__c = operazione;
                        t.AQP_Operazione_Successiva__c = operazioneSuccessiva;
                        t.AQP_Parametri__c = 'ChiudiCase';
                        t.AQP_Tipo_Azione__c = 'Manuale';
                        t.WhatId = clonedC.Id;
                        t.Subject = 'Scelta Azione - ChiudiCase';
                        taskList.add(t);

                        newCaseSetId.add(clonedC.Id);
                    }

                    if (!taskList.isEmpty()) {
                        insert taskList;
                    }

                    //[START MOD RM 06/02/2024]  @Author:r.mauriello@almaviva.it @Description:Aggiunta ribaltamento TicketId
                    List<Case> newCaseList = [SELECT id, CaseNumber, AQP_TICKET_ID__c FROM Case WHERE Id IN :newCaseSetId];
                    for (Case newCase : newCaseList) {
                        newCase.AQP_TICKET_ID__c = newCase.CaseNumber;
                    }
                    if (!newCaseList.isEmpty()) {
                        update caseToCloneList;
                    }

                    if (!ulterioriDettagliToInsertList.isEmpty()) {
                        insert ulterioriDettagliToInsertList;
                    }
                }
            }
        } catch (Exception e) {
            System.debug('Exception : ' + e.getMessage() + ' at line : ' + e.getLineNumber());
        }
    }

    public void finish(Database.BatchableContext BC) {
        //Inserimento degli ulteriori dettagli
        //System.debug('FinishRaf: ' + caseIdUlterioriDettagliMap);
        //  System.debug('FinishRaf caseToCloneList: ' + caseToCloneList);
        //
    }
}