public without sharing class AQP_PC_UlterioriDettagli_Utility {
    @AuraEnabled
    public static AQP_Ulteriori_Dettagli__c retrieveUlterioriDettagli(string caseId) {
        Set<String> objFields = new Set<String>();
        for (Schema.SObjectField field : AQP_Ulteriori_Dettagli__c.getSObjectType().getDescribe().fields.getMap().values()) {
            objFields.add(field.getDescribe().getName());
        }
        System.debug(objFields);
        String query = 'SELECT ';
        query += String.join(new List<String>(objFields), ', ');
        query += ',AQP_Case__r.AccountId,AQP_Case__r.Parent.AQP_TICKET_ID__c, AQP_Case__r.Parent.AccountId,AQP_Case__r.Account.AQP_Codice_Fiscale__c,AQP_Case__r.Parent.AQP_Processo__c,AQP_Case__r.AQP_BillingAccount__r.AQP_Codice_Univoco_PA__c,AQP_Case__r.AQP_BillingAccount__r.AQP_Codice_Univoco_Privati_B2B__c,AQP_Case__r.Account.AQP_Regime_IVA__c, AQP_Case__r.AQP_BillingAccount__r.AQP_CUP__c,AQP_Case__r.AQP_BillingAccount__r.AQP_CIG__c,AQP_Case__r.AQP_Processo__c, AQP_Case__r.RecordType.DeveloperName,AQP_Case__r.AQP_Sottocategoria__c, AQP_Case__r.AQP_Ticket_Esito_15__c FROM ' + AQP_Ulteriori_Dettagli__c.getSObjectType();
        query += ' WHERE AQP_Case__c = :caseId';
        List<AQP_Ulteriori_Dettagli__c> ultDett = Database.query(query);
        if (ultDett.size() > 0) {
            return ultDett[0];
        } else {
            List<Case> cases = [
                SELECT id, AQP_Contract__r.AQP_Asset__r.vlocity_cmt__ServicePointId__c, AQP_ContrattoOriginario__c, AQP_Processo__c, AccountId, ParentId, Parent.AccountId, CaseNumber, AQP_Service_Point__c, RecordTypeId, RecordType.DeveloperName, AQP_Tassonomia__c, AQP_Contract__c, AQP_Ticket_Esito_15__c
                FROM Case
                WHERE Id = :caseId
            ];
            if (cases.size() > 0) {
                Case c = cases[0];
                c.AQP_Service_point__c = c.AQP_Contract__r.AQP_Asset__r.vlocity_cmt__ServicePointId__c;
                List<AQP_Tassonomia__c> tassonomia = [SELECT id, AQP_Record_Type_Ulteriori_Dettagli__c FROM AQP_Tassonomia__c WHERE Id = :c.AQP_Tassonomia__c];
                Schema.RecordTypeInfo rti = Schema.SObjectType.AQP_Ulteriori_Dettagli__c.getRecordTypeInfosByDeveloperName().get(tassonomia[0].AQP_Record_Type_Ulteriori_Dettagli__c);
                AQP_Ulteriori_Dettagli__c udRecord = new AQP_Ulteriori_Dettagli__c();
                udRecord.Name = c.CaseNumber + ' - Ulteriori Dettagli';
                udRecord.AQP_Stato__c = 'Aperto';
                udRecord.AQP_Case__c = c.Id;

                if (rti != null) {
                    udRecord.RecordTypeId = rti.getRecordTypeId();
                }

                if (c.AQP_Processo__c == AQP_Constants.NOME_PROCESSO_VOLTURA || c.AQP_Processo__c == AQP_Constants.NOME_PROCESSO_INNOVAZIONE_SENZA_PREVENTIVO || c.AQP_Processo__c == AQP_Constants.NOME_PROCESSO_INNOVAZIONE_VOLTURA || c.AQP_Processo__c == AQP_Constants.NOME_PROCESSO_INNOVAZIONE_PREVENTIVO) {
                    try {
                        insert udRecord;
                        udRecord = AQP_CaseTriggerHandler.popolaUlterioriDettagliContract(c, udRecord);
                        udRecord = AQP_CaseTriggerHandler.prepopolaUlterioriDettagliSP(c, udRecord);
                        udRecord.AQP_Tipo_Somministrazione_Dipendente__c = AQP_Utility.getTipoSomministrazioneFromDescImpianto(udRecord.AQP_Desc_Tipo_Impianto__c); //LDRAGO 20240326
                        udRecord.AQP_Tipo_Somministrazione__c = udRecord.AQP_Tipo_Somministrazione_Dipendente__c;
                        udRecord.AQP_Skip_Validation__c = true;
                        if (c.AQP_Processo__c != AQP_Constants.NOME_PROCESSO_VOLTURA) {
                            udRecord.AQP_Tipo_Richiesta__c = '2';
                        } else {
                            udRecord.AQP_Tipo_Richiesta__c = '1';
                            udRecord.AQP_Di_essere__c = '';
                            udRecord.AQP_Titolare__c = '';
                            udRecord.AQP_Essere_dal__c = null;
                        }
                        update udRecord;
                    } catch (Exception ex) {
                        udRecord = Database.query(query);
                        AQP_ErrorLogUtility.createErrorLogForCase('AQP_CaseTriggerHandler', 'createUlterioriDettagli', JSON.serialize(c), ex.getMessage(), String.valueOf(ex.getLineNumber()), c.Id, 'AQP_Log_RT');
                        udRecord.Name = c.CaseNumber + ' - Ulteriori Dettagli';
                        udRecord.AQP_Stato__c = 'Aperto';
                        if (rti != null) {
                            udRecord.RecordTypeId = rti.getRecordTypeId();
                        }
                        if (udRecord.Id != null) {
                            update udRecord;
                        } else {
                            udRecord = new AQP_Ulteriori_Dettagli__c();
                            udRecord.Name = c.CaseNumber + ' - Ulteriori Dettagli';
                            udRecord.AQP_Stato__c = 'Aperto';
                            udRecord.AQP_Case__c = c.Id;
                            if (rti != null) {
                                udRecord.RecordTypeId = rti.getRecordTypeId();
                            }
                            insert udRecord;
                        }
                    }
                } else if (c.AQP_Processo__c == AQP_Constants.NOME_PROCESSO_NUOVO_CONTRATTO) {
                    if (c.ParentId != null) {
                        String idTicketNuovoAllaccioEsitato = c.AQP_Ticket_Esito_15__c == true ? c.AQP_Case_Nuovo_Allaccio__c : c.ParentId;

                        List<AQP_Ulteriori_Dettagli__c> lstUltDettAllaccio = [
                            SELECT id, Name, AQP_Abitativo_Nr__c, AQP_Altro__c, AQP_Artig_Agric_Ind_Nr__c, AQP_Codice__c, AQP_Commerciale_Nr__c, AQP_Comune_concessione__c, AQP_Dal__c, AQP_Data_Iscrizione__c, AQP_Data_rilascio_concessione__c, AQP_Desc_Tipo_Impianto__c, AQP_Descrizione__c, AQP_Dispone__c, AQP_Domiciliazione_bancaria__c, AQP_Foglio_di_mappa__c, AQP_Fognante_depurativa__c, AQP_Fontanine_Idranti_Nr__c, AQP_Gestore__c, AQP_Il__c, AQP_Immobile__c, AQP_Impianto__c, AQP_In_Data__c, AQP_Moduli_Impegnativi_Contr_Nr__c, AQP_Non_potabile__c, AQP_Nr_Autorizzazione__c, AQP_Nr_Componenti_familiari__c, AQP_Nr_Concessione_edilizia__c, AQP_Nr_Contratto_Affitto__c, AQP_Nr_Domanda_Sanatoria__c, AQP_Nr_Iscrizione__c, AQP_Nr_Ric_pag_Sanatoria__c, AQP_Particella__c, AQP_Pericolosita__c, AQP_Potabile__c, AQP_Presenze_stabili__c, AQP_Pubblico_Nr__c, AQP_Registrato_il__c, AQP_Documenti_Aggiuntivi__c, AQP_Sezione_urbana__c, AQP_Stato__c, AQP_Subalterno_particella__c, AQP_Tipo_Richiesta__c, AQP_Tipo_Somministrazione__c, AQP_Tipo_di_scarico__c, AQP_Tipo_fonte_idrica__c, AQP_Uso_AQP__c, AQP_Provvisorio__c, AQP_Tipo_Collegamento__c, AQP_Dichiarazione_muro_del_contatore__c, AQP_Numero_Moduli_Contrattuali__c, AQP_CIG__c, AQP_CUP__c, AQP_CUU__c, AQP_Codice_Destinatario__c, AQP_Data_Determina__c, AQP_Regime_IVA__c, AQP_Determina_Dirigenziale__c, AQP_Domanda_in_Sanatoria_presentata_a__c, AQP_in_qualita_di__c, AQP_Di_essere__c, AQP_Essere_dal__c, AQP_Skip_Validation__c, AQP_Non_Disalimentabile__c, AQP_BIC_SWIFT__c, AQP_Categoria_Attivita__c, AQP_Causale_Non_disalimentabilita__c, AQP_Cauzione_In_Richiesta__c, AQP_Check_Registrazione_Telefonata__c, AQP_Classificazione_Giuridica__c, AQP_Codice_Ateco__c, AQP_Consenso1__c, AQP_Consenso2__c, AQP_Descrizione_Categoria_Attivita__c, AQP_Dettaglio_Uso_Domestico__c, AQP_Disponibilita_Fonti_Idriche__c, AQP_Disponibilita_servizi_AQP__c, AQP_Flag_Preventivo__c, AQP_Fonti_Idriche_AcqRurali__c, AQP_Fonti_Idriche_Altro__c, AQP_Fonti_Idriche_Cisterne__c, AQP_Fonti_Idriche_Pozzi__c, AQP_Immobile_Realizzato__c, AQP_Impianto_Multiplo__c, AQP_Non_Accatastabile__c, AQP_Non_Accatastato__c, AQP_Persona__c, AQP_RealizImmobileAnte01011977__c, AQP_Richiede_FatturaNo__c, AQP_Richiede_FatturaSi__c, AQP_Sesso__c, AQP_Tipo_Edificio__c, AQP_Tipo_Uso__c, AQP_Titolare__c, AQP_Uso_Servizio__c, AQP_zTmpCreaFiglio__c, AQP_zTmpDelete__c, AQP_Residente__c, AQP_Comune__c, AQP_Dati_Sensibili__c, AQP_Qualita__c, AQP_Promo__c, AQP_ComuneConcessione__c, AQP_Dal_Comune__c, AQP_Nr_Autorizzazione_AUA__c, AQP_Data_rilascio_AUA__c, AQP_Tipo_Allaccio_fogna__c, AQP_Account_Servizio__c, AQP_Contratto_servizio__c, RecordTypeId, AQP_Tipo_allaccio_da_realizzare__c
                            FROM AQP_Ulteriori_Dettagli__c
                            WHERE AQP_Case__c = :idTicketNuovoAllaccioEsitato
                            ORDER BY CreatedDate DESC
                            LIMIT 1
                        ];

                        List<AQP_Appuntamento__c> lstEsitoAppunt = [
                            SELECT Id, AQP_Titolo_di_possesso__c, AQP_Causale_Esito_Sopralluogo__c, AQP_Request__c, AQP_ALTRO_TITOLO__c, AQP_DATA_TITOLO_POSSESSO__c, AQP_NUM_CONCESSIONE_EDILIZIA__c, AQP_Tipo_Concessione_Edilizia__c, AQP_Numero_Concessione_Edilizia__c, AQP_DATA_CONCESSIONE_EDILIZIA__c, AQP_COMUNE_CONCESSIONE_EDILIZIA__c, AQP_Fonti_idriche_alternative__c, AQP_COMPONENTI_NUCLEO__c, AQP_Proprieta_del_muro__c, AQP_NUMERO_AUTORIZZAZIONE_SCARICO__c, AQP_DATA_AUTORIZZAZIONE_SCARICO__c, AQP_COMUNE_AUTORIZZAZIONE_SCARICO__c, AQP_SEZIONE_URBANA__c, AQP_FOGLIO__c, AQP_PARTICELLA__c, AQP_SUB__c, AQP_NON_ACCATASTATO__c, AQP_Non_accatastabile__c, AQP_Tipo_allacciamento_fogna__c, AQP_TIPO_ALLACCIO_DA_REALIZZARE__c, AQP_TIPO_IMPIANTO__c, AQP_TIPO_SCARICO__c, AQP_TIPO_USO__c, AQP_N_MODULI_CONTRATTUALI__c, AQP_SETTORE_INDUSTRIALE__c, AQP_NON_DISALIMENTABILE__c, AQP_CAUSALE_NON_DISALIMENTABILITA__c, AQP_COMUNE_CATASTALE__c, AQP_CODICE_COMUNE_CATASTALE__c, AQP_TIPO_EDIFICIO__c, AQP_CLASSIFICAZIONE_FISCALE__c, AQP_Societa_terzi__c, AQP_COMUNICAZIONE__c, AQP_QUALITA__c
                            FROM AQP_Appuntamento__c
                            WHERE AQP_Case__c = :idTicketNuovoAllaccioEsitato AND AQP_Stato__c = 'ATTIVITA CONCLUSA'
                            ORDER BY CreatedDate DESC
                            LIMIT 1
                        ];
                        List<AQP_Completamento_Dati__c> lstComplDati = [
                            SELECT AQP_Di_essere__c, AQP_Titolare__c, AQP_Essere_dal__c, AQP_Immobile__c, AQP_Numero_Concessione__c, AQP_Data_concessione__c, AQP_Comune_concessione__c, AQP_Fonti_alternative__c, AQP_Numero_componenti__c, AQP_Propriet_del_muro__c, AQP_Numero_alla_fogna__c, AQP_Data_alla_fogna__c, AQP_Comune_alla_fogna__c, AQP_Sezione_Urbana__c, AQP_Foglio__c, AQP_Particella__c, AQP_Subalterno__c, AQP_No_Accatastato__c, AQP_Non_accatastabile__c, AQP_Allaccio_Fogna__c, AQP_Rilascio_Info__c
                            FROM AQP_Completamento_Dati__c
                            WHERE AQP_Case__c = :idTicketNuovoAllaccioEsitato
                        ];

                        AQP_EsitoGeoCallWrapper appuntamentoWRP = new AQP_EsitoGeoCallWrapper();
                        if (!lstEsitoAppunt.isEmpty()) {
                            AQP_Appuntamento__c esitoAppunt = lstEsitoAppunt[0];

                            //POPOLA I COMUNI START
                            List<String> comuniDaTrovare = new List<String>{ esitoAppunt.AQP_COMUNE_CONCESSIONE_EDILIZIA__c, esitoAppunt.AQP_COMUNE_CATASTALE__c, esitoAppunt.AQP_COMUNE_AUTORIZZAZIONE_SCARICO__c };
                            String queryComuni = 'SELECT Id, Name FROM AQP_Comune_Catastale__c WHERE Name IN :comuniDaTrovare';
                            List<AQP_Comune_Catastale__c> listaComuni = Database.query(queryComuni);
                            Map<String, String> mappaComuniID = new Map<String, String>();
                            for (AQP_Comune_Catastale__c comune : listaComuni) {
                                mappaComuniID.put(comune.Name, comune.ID);
                            }
                            //POPOLA I COMUNI END

                            if (!lstUltDettAllaccio.isEmpty()) {
                                AQP_Ulteriori_Dettagli__c ultDettAllaccio = lstUltDettAllaccio[0];

                                if (!String.IsBlank(esitoAppunt.AQP_COMUNE_CATASTALE__c)) {
                                    udRecord.AQP_Comune__c = mappaComuniID.get(esitoAppunt.AQP_COMUNE_CATASTALE__c);
                                }
                                if (!String.IsBlank(esitoAppunt.AQP_COMUNE_CONCESSIONE_EDILIZIA__c)) {
                                    udRecord.AQP_ComuneConcessione__c = mappaComuniID.get(esitoAppunt.AQP_COMUNE_CONCESSIONE_EDILIZIA__c);
                                }
                                if (!String.IsBlank(esitoAppunt.AQP_COMUNE_AUTORIZZAZIONE_SCARICO__c)) {
                                    udRecord.AQP_Dal_Comune__c = mappaComuniID.get(esitoAppunt.AQP_COMUNE_AUTORIZZAZIONE_SCARICO__c);
                                }

                                udRecord.AQP_Impianto__c = '1';
                                udRecord.AQP_Tipo_Richiesta__c = 'Nuovo Contratto';
                                udRecord.AQP_Disponibilita_Fonti_Idriche__c = 'Dispone';
                                udRecord.Name = c.CaseNumber + ' - Ulteriori Dettagli';
                                udRecord.AQP_Stato__c = 'Aperto';
                                udRecord.AQP_Case__c = c.Id;
                                udRecord.RecordTypeId = AQP_Constants.NUOVO_CONTRATTO_ULTERIORI_DETTAGLI_RECORDTYPEID;

                                // popolamento dall'esito appuntamento
                                udrecord.AQP_Il__c = esitoAppunt.AQP_DATA_AUTORIZZAZIONE_SCARICO__c != null ? esitoAppunt.AQP_DATA_AUTORIZZAZIONE_SCARICO__c : udRecord.AQP_Il__c;
                                udRecord.AQP_Nr_Autorizzazione__c = esitoAppunt.AQP_NUMERO_AUTORIZZAZIONE_SCARICO__c != null ? esitoAppunt.AQP_NUMERO_AUTORIZZAZIONE_SCARICO__c : udRecord.AQP_Nr_Autorizzazione__c;
                                udRecord.AQP_Di_essere__c = esitoAppunt.AQP_Titolo_di_possesso__c != null ? esitoAppunt.AQP_Titolo_di_possesso__c : udRecord.AQP_Di_essere__c;
                                udRecord.AQP_Titolare__c = esitoAppunt.AQP_ALTRO_TITOLO__c != null ? esitoAppunt.AQP_ALTRO_TITOLO__c : udRecord.AQP_Titolare__c;
                                udRecord.AQP_Essere_dal__c = esitoAppunt.AQP_DATA_TITOLO_POSSESSO__c != null ? esitoAppunt.AQP_DATA_TITOLO_POSSESSO__c : udRecord.AQP_Essere_dal__c;
                                udRecord.AQP_Dichiarazione_muro_del_contatore__c = esitoAppunt.AQP_Proprieta_del_muro__c != null ? esitoAppunt.AQP_Proprieta_del_muro__c : udRecord.AQP_Dichiarazione_muro_del_contatore__c;
                                udRecord.AQP_Immobile__c = esitoAppunt.AQP_Tipo_Concessione_Edilizia__c != null ? esitoAppunt.AQP_Tipo_Concessione_Edilizia__c : udRecord.AQP_Immobile__c;
                                udRecord.AQP_Nr_Concessione_edilizia__c = esitoAppunt.AQP_NUM_CONCESSIONE_EDILIZIA__c != null ? esitoAppunt.AQP_NUM_CONCESSIONE_EDILIZIA__c : udRecord.AQP_Nr_Concessione_edilizia__c;
                                udRecord.AQP_Data_rilascio_concessione__c = esitoAppunt.AQP_DATA_CONCESSIONE_EDILIZIA__c != null ? esitoAppunt.AQP_DATA_CONCESSIONE_EDILIZIA__c : udRecord.AQP_Data_rilascio_concessione__c;
                                udRecord.AQP_Tipo_fonte_idrica__c = esitoAppunt.AQP_Fonti_idriche_alternative__c != null ? esitoAppunt.AQP_Fonti_idriche_alternative__c : udRecord.AQP_Tipo_fonte_idrica__c;
                                udRecord.AQP_Nr_Componenti_familiari__c = esitoAppunt.AQP_COMPONENTI_NUCLEO__c != null ? esitoAppunt.AQP_COMPONENTI_NUCLEO__c : udRecord.AQP_Nr_Componenti_familiari__c;
                                udRecord.AQP_Dichiarazione_muro_del_contatore__c = esitoAppunt.AQP_Proprieta_del_muro__c != null ? esitoAppunt.AQP_Proprieta_del_muro__c : udRecord.AQP_Dichiarazione_muro_del_contatore__c;
                                udRecord.AQP_Nr_Autorizzazione_AUA__c = esitoAppunt.AQP_NUMERO_AUTORIZZAZIONE_SCARICO__c != null ? esitoAppunt.AQP_NUMERO_AUTORIZZAZIONE_SCARICO__c : udRecord.AQP_Nr_Autorizzazione_AUA__c;
                                udRecord.AQP_Data_rilascio_AUA__c = esitoAppunt.AQP_DATA_AUTORIZZAZIONE_SCARICO__c != null ? esitoAppunt.AQP_DATA_AUTORIZZAZIONE_SCARICO__c : udRecord.AQP_Data_rilascio_AUA__c;
                                udRecord.AQP_Sezione_urbana__c = esitoAppunt.AQP_SEZIONE_URBANA__c != null ? esitoAppunt.AQP_SEZIONE_URBANA__c : udRecord.AQP_Sezione_urbana__c;
                                udRecord.AQP_Foglio_di_mappa__c = esitoAppunt.AQP_FOGLIO__c != null ? esitoAppunt.AQP_FOGLIO__c : udRecord.AQP_Foglio_di_mappa__c;
                                udRecord.AQP_Particella__c = esitoAppunt.AQP_PARTICELLA__c != null ? esitoAppunt.AQP_PARTICELLA__c : udRecord.AQP_Particella__c;
                                udRecord.AQP_Subalterno_particella__c = esitoAppunt.AQP_SUB__c != null ? esitoAppunt.AQP_SUB__c : udRecord.AQP_Subalterno_particella__c;
                                udRecord.AQP_Tipo_Edificio__c = esitoAppunt.AQP_TIPO_EDIFICIO__c != null ? esitoAppunt.AQP_TIPO_EDIFICIO__c : udRecord.AQP_Tipo_Edificio__c;

                                if (esitoAppunt.AQP_NON_ACCATASTATO__c != null) {
                                    if (esitoAppunt.AQP_NON_ACCATASTATO__c == 'S') {
                                        udRecord.AQP_Non_Accatastato__c = true;
                                    } else {
                                        udRecord.AQP_Non_Accatastato__c = false;
                                    }
                                }

                                if (esitoAppunt.AQP_Non_accatastabile__c != null) {
                                    if (esitoAppunt.AQP_Non_accatastabile__c == 'S') {
                                        udRecord.AQP_Non_Accatastabile__c = true;
                                    } else {
                                        udRecord.AQP_Non_Accatastabile__c = false;
                                    }
                                }

                                //LDRAGO 20240326 per le logiche delle dependent picklist START
                                udRecord.AQP_Uso_Servizio_Dipendente__c = esitoAppunt.AQP_TIPO_USO__c != null ? esitoAppunt.AQP_TIPO_USO__c : udRecord.AQP_Uso_Servizio__c;
                                udRecord.AQP_Uso_Servizio__c = udRecord.AQP_Uso_Servizio_Dipendente__c;
                                udRecord.AQP_Tipo_allaccio_da_realizzare_Dipend__c = esitoAppunt.AQP_TIPO_ALLACCIO_DA_REALIZZARE__c != null ? esitoAppunt.AQP_TIPO_ALLACCIO_DA_REALIZZARE__c : udRecord.AQP_Tipo_allaccio_da_realizzare__c;
                                udRecord.AQP_Tipo_allaccio_da_realizzare__c = udRecord.AQP_Tipo_allaccio_da_realizzare_Dipend__c;
                                udRecord.AQP_Desc_Tipo_Impianto__c = esitoAppunt.AQP_TIPO_IMPIANTO__c != null ? esitoAppunt.AQP_TIPO_IMPIANTO__c : udRecord.AQP_Desc_Tipo_Impianto__c;
                                udRecord.AQP_Tipo_Somministrazione_Dipendente__c = AQP_Utility.getTipoSomministrazioneFromDescImpianto(udRecord.AQP_Desc_Tipo_Impianto__c); //LDRAGO 20240326
                                udRecord.AQP_Tipo_Somministrazione__c = udRecord.AQP_Tipo_Somministrazione_Dipendente__c;
                                //LDRAGO 20240326 per le logiche delle dependent picklist END
                                udRecord.AQP_Tipo_Allaccio_fogna__c = esitoAppunt.AQP_Tipo_allacciamento_fogna__c != null ? esitoAppunt.AQP_Tipo_allacciamento_fogna__c : udRecord.AQP_Tipo_Allaccio_fogna__c;
                                udRecord.AQP_Tipo_di_scarico__c = esitoAppunt.AQP_TIPO_SCARICO__c != null ? esitoAppunt.AQP_TIPO_SCARICO__c : udRecord.AQP_Tipo_di_scarico__c;
                                udRecord.AQP_Moduli_Impegnativi_Contr_Nr__c = esitoAppunt.AQP_N_MODULI_CONTRATTUALI__c != null ? esitoAppunt.AQP_N_MODULI_CONTRATTUALI__c : udRecord.AQP_Numero_Moduli_Contrattuali__c;
                                if (esitoAppunt.AQP_SETTORE_INDUSTRIALE__c != null) {
                                    List<AQP_Codici_Ateco__c> codAteList = [SELECT id FROM AQP_Codici_Ateco__c WHERE AQP_Codice_Ateco__c = :esitoAppunt.AQP_SETTORE_INDUSTRIALE__c LIMIT 1];
                                    if (!codAteList.isEmpty()) {
                                        udRecord.AQP_Codice_Ateco__c = codAteList[0].Id;
                                    }
                                }
                                udRecord.AQP_Non_Disalimentabile__c = esitoAppunt.AQP_NON_DISALIMENTABILE__c != null ? esitoAppunt.AQP_NON_DISALIMENTABILE__c : udRecord.AQP_Non_Disalimentabile__c;
                                udRecord.AQP_Causale_Non_disalimentabilita__c = esitoAppunt.AQP_CAUSALE_NON_DISALIMENTABILITA__c != null ? esitoAppunt.AQP_CAUSALE_NON_DISALIMENTABILITA__c : udRecord.AQP_Causale_Non_disalimentabilita__c;
                                if (esitoAppunt.AQP_COMUNE_CATASTALE__C != null) {
                                    List<AQP_Comune_Catastale__c> lstComune = [SELECT Id FROM AQP_Comune_Catastale__c WHERE AQP_COMUNE__c = :esitoAppunt.AQP_COMUNE_CATASTALE__C];
                                    if (lstComune.size() > 0) {
                                        AQP_Comune_Catastale__c comune = lstComune[0];
                                        if (comune != null) {
                                            udRecord.AQP_Comune__c = comune.Id;
                                        }
                                    }
                                }

                                udRecord.AQP_Tipo_Edificio__c = esitoAppunt.AQP_TIPO_EDIFICIO__c != null ? esitoAppunt.AQP_TIPO_EDIFICIO__c : udRecord.AQP_Tipo_Edificio__c;
                                udRecord.AQP_Regime_IVA__c = esitoAppunt.AQP_CLASSIFICAZIONE_FISCALE__c != null ? esitoAppunt.AQP_CLASSIFICAZIONE_FISCALE__c : udRecord.AQP_Regime_IVA__c;
                                if (!lstComplDati.isEmpty()) {
                                    AQP_Completamento_Dati__c complDati = lstComplDati[0];
                                    udRecord.AQP_Di_essere__c = complDati.AQP_Di_essere__c != null ? complDati.AQP_Di_essere__c : udRecord.AQP_Di_essere__c;
                                    udRecord.AQP_Titolare__c = complDati.AQP_Titolare__c != null ? complDati.AQP_Titolare__c : udRecord.AQP_Titolare__c;
                                    udRecord.AQP_Essere_dal__c = complDati.AQP_Essere_dal__c != null ? complDati.AQP_Essere_dal__c : udRecord.AQP_Essere_dal__c;
                                    udRecord.AQP_Immobile__c = complDati.AQP_Immobile__c != null ? complDati.AQP_Immobile__c : udRecord.AQP_Immobile__c;
                                    udRecord.AQP_Nr_Concessione_edilizia__c = String.valueOf(complDati.AQP_Numero_Concessione__c) != null ? String.valueOf(complDati.AQP_Numero_Concessione__c) : udRecord.AQP_Nr_Concessione_edilizia__c;
                                    udRecord.AQP_Data_rilascio_concessione__c = complDati.AQP_Data_concessione__c != null ? complDati.AQP_Data_concessione__c : udRecord.AQP_Data_rilascio_concessione__c;
                                    udRecord.AQP_ComuneConcessione__c = complDati.AQP_Comune_concessione__c != null ? complDati.AQP_Comune_concessione__c : udRecord.AQP_ComuneConcessione__c;
                                    udRecord.AQP_Tipo_fonte_idrica__c = complDati.AQP_Fonti_alternative__c != null ? complDati.AQP_Fonti_alternative__c : udRecord.AQP_Tipo_fonte_idrica__c;
                                    udRecord.AQP_Nr_Componenti_familiari__c = complDati.AQP_Numero_componenti__c != null ? complDati.AQP_Numero_componenti__c : udRecord.AQP_Nr_Componenti_familiari__c;
                                    udRecord.AQP_Dichiarazione_muro_del_contatore__c = complDati.AQP_Propriet_del_muro__c != null ? complDati.AQP_Propriet_del_muro__c : udRecord.AQP_Dichiarazione_muro_del_contatore__c;
                                    udRecord.AQP_Nr_Autorizzazione_AUA__c = complDati.AQP_Numero_alla_fogna__c != null ? complDati.AQP_Numero_alla_fogna__c : udRecord.AQP_Nr_Autorizzazione_AUA__c;
                                    udRecord.AQP_Data_rilascio_AUA__c = complDati.AQP_Data_alla_fogna__c != null ? complDati.AQP_Data_alla_fogna__c : udRecord.AQP_Data_rilascio_AUA__c;
                                    udRecord.AQP_Dal_Comune__c = complDati.AQP_Comune_alla_fogna__c != null ? complDati.AQP_Comune_alla_fogna__c : udRecord.AQP_Dal_Comune__c;
                                    udRecord.AQP_Sezione_urbana__c = complDati.AQP_Sezione_Urbana__c != null ? complDati.AQP_Sezione_Urbana__c : udRecord.AQP_Sezione_urbana__c;
                                    udRecord.AQP_Foglio_di_mappa__c = complDati.AQP_Foglio__c != null ? complDati.AQP_Foglio__c : udRecord.AQP_Foglio_di_mappa__c;
                                    udRecord.AQP_Particella__c = complDati.AQP_Particella__c != null ? complDati.AQP_Particella__c : udRecord.AQP_Particella__c;
                                    udRecord.AQP_Subalterno_particella__c = complDati.AQP_Subalterno__c != null ? complDati.AQP_Subalterno__c : udRecord.AQP_Subalterno_particella__c;
                                    udRecord.AQP_Non_Accatastato__c = complDati.AQP_No_Accatastato__c != null ? complDati.AQP_No_Accatastato__c : udRecord.AQP_Non_Accatastato__c;
                                    udRecord.AQP_Non_Accatastabile__c = complDati.AQP_Non_accatastabile__c != null ? complDati.AQP_Non_accatastabile__c : udRecord.AQP_Non_Accatastabile__c;
                                    udRecord.AQP_Tipo_Allaccio_fogna__c = complDati.AQP_Allaccio_Fogna__c != null ? complDati.AQP_Allaccio_Fogna__c : udRecord.AQP_Tipo_Allaccio_fogna__c;
                                }

                                //LDRAGO 20240926 Richiesta del BSN a Lucia durante i collaudi a Modugno START
                                if (udRecord.AQP_Tipo_fonte_idrica__c == '1' || udRecord.AQP_Tipo_fonte_idrica__c == '2' || udRecord.AQP_Tipo_fonte_idrica__c == '3' || udRecord.AQP_Tipo_fonte_idrica__c == '4') {
                                    udRecord.AQP_Disponibilita_Fonti_Idriche__c = 'Dispone';
                                } else if (udRecord.AQP_Tipo_fonte_idrica__c == '5') {
                                    udRecord.AQP_Disponibilita_Fonti_Idriche__c = 'Non Dispone';
                                } else if (udRecord.AQP_Tipo_fonte_idrica__c == null) {
                                    udRecord.AQP_Disponibilita_Fonti_Idriche__c = null;
                                }

                                upsert udRecord; //MOD d.basso@almaviva.it

                                //[START MOD RM 14/02/2024]  @Author:r.mauriello@almaviva.it @Description:Gestione Ub Impianto per esito 15 e tutti gli altri casi
                                if (c.AQP_Ticket_Esito_15__c == true) {
                                    List<AQP_Appuntamento__c> esitoAppuntamentoOriginario = [
                                        SELECT Id, AQP_Titolo_di_possesso__c, AQP_Causale_Esito_Sopralluogo__c, AQP_Request__c, AQP_ALTRO_TITOLO__c, AQP_DATA_TITOLO_POSSESSO__c, AQP_Tipo_Concessione_Edilizia__c, AQP_Numero_Concessione_Edilizia__c, AQP_DATA_CONCESSIONE_EDILIZIA__c, AQP_COMUNE_CONCESSIONE_EDILIZIA__c, AQP_Fonti_idriche_alternative__c, AQP_COMPONENTI_NUCLEO__c, AQP_Proprieta_del_muro__c, AQP_NUMERO_AUTORIZZAZIONE_SCARICO__c, AQP_DATA_AUTORIZZAZIONE_SCARICO__c, AQP_COMUNE_AUTORIZZAZIONE_SCARICO__c, AQP_SEZIONE_URBANA__c, AQP_FOGLIO__c, AQP_PARTICELLA__c, AQP_SUB__c, AQP_NON_ACCATASTATO__c, AQP_Non_accatastabile__c, AQP_Tipo_allacciamento_fogna__c, AQP_TIPO_ALLACCIO_DA_REALIZZARE__c, AQP_TIPO_IMPIANTO__c, AQP_TIPO_SCARICO__c, AQP_TIPO_USO__c, AQP_N_MODULI_CONTRATTUALI__c, AQP_SETTORE_INDUSTRIALE__c, AQP_NON_DISALIMENTABILE__c, AQP_CAUSALE_NON_DISALIMENTABILITA__c, AQP_COMUNE_CATASTALE__c, AQP_CODICE_COMUNE_CATASTALE__c, AQP_TIPO_EDIFICIO__c, AQP_CLASSIFICAZIONE_FISCALE__c, AQP_Societa_terzi__c, AQP_COMUNICAZIONE__c, AQP_QUALITA__c
                                        FROM AQP_Appuntamento__c
                                        WHERE AQP_Case__c = :c.ParentId AND AQP_Stato__c = 'ATTIVITA CONCLUSA'
                                        ORDER BY CreatedDate DESC
                                        LIMIT 1
                                    ];

                                    if (!esitoAppuntamentoOriginario.isEmpty()) {
                                        if (String.isNotBlank(esitoAppuntamentoOriginario[0].AQP_Request__c)) {
                                            List<AQP_Ubicazione_Impianto__c> ubicazioniList = AQP_ApexCondizioni.getUbicazioniImpiantoDaEsitoAppuntamento(esitoAppuntamentoOriginario[0].AQP_Request__c);
                                            if (!ubicazioniList.isEmpty()) {
                                                for (AQP_Ubicazione_Impianto__c ub : ubicazioniList) {
                                                    ub.AQP_Appuntamento__c = esitoAppuntamentoOriginario[0].id;
                                                    ub.AQP_Ulteriori_Dettagli__c = udRecord.id;
                                                }
                                                insert ubicazioniList;
                                            }
                                            //12/02/2024 LDRAGO MOD per creare le ubicazioni impianto dall'esito dell'appuntamento END
                                        }
                                    }
                                } else {
                                    //12/02/2024 LDRAGO MOD per creare le ubicazioni impianto dall'esito dell'appuntamento START
                                    if (String.isNotBlank(esitoAppunt.AQP_Request__c)) {
                                        List<AQP_Ubicazione_Impianto__c> ubicazioniList = AQP_ApexCondizioni.getUbicazioniImpiantoDaEsitoAppuntamento(esitoAppunt.AQP_Request__c);
                                        if (!ubicazioniList.isEmpty()) {
                                            for (AQP_Ubicazione_Impianto__c ub : ubicazioniList) {
                                                //ub.AQP_Appuntamento__c = esitoAppunt.id;
                                                ub.AQP_Ulteriori_Dettagli__c = udRecord.id;
                                            }
                                            insert ubicazioniList;
                                        }
                                    }
                                }
                            }

                            /*rit = condizioniReturnHandler('OK', 'Ulteriori dettagli ereditato correttamente', false);
                             return rit;*/
                        } else {
                            /*rit = condizioniReturnHandler('KO', 'Non è stato trovato alcun record di ulteriori dettagli da ereditare', true);
                             return rit;*/
                        }

                        //return rit;
                        // return ritRastr;
                    } else {
                        /* rit = condizioniReturnHandler('KO', 'Non è stato specificato un case di nuovo allaccio', true);
                         return rit;*/
                    }

                    if (c.AccountId != c.Parent.AccountId) {
                        udRecord.AQP_Di_essere__c = '';
                        udRecord.AQP_Titolare__c = '';
                        udRecord.AQP_Essere_dal__c = null;
                        udRecord.AQP_Dichiarazione_muro_del_contatore__c = '';
                    }
                    udRecord.AQP_Skip_Validation__c = true;
                    //RM FIX ULTERIORI DETTAGLI NC
                    upsert udRecord;
                    //insert udRecord; //RIGA ORIGINARIA
                } else {
                    udRecord.AQP_Skip_Validation__c = true;
                    insert udRecord;
                }

                ultDett = Database.query(query);
                return ultDett[0];
            } else {
                return null;
            }
        }
    }

    @AuraEnabled
    public static AQP_Codici_Ateco__c getAtecoDesc(string recordId) {
        try {
            return [
                SELECT id, AQP_Descrizione__c, AQP_Documenti_Aggiuntivi__c, AQP_Testo_checkbox_AssimilabileDomestico__c, AQP_Testo_checkbox_Industriale__c, AQP_Valori_Causali_non_Disalimentabilita__c, AQP_Lettera_Categoria_Attivit_AB__c, AQP_Lettera_Categoria_Attivita_AT__c, AQP_Scarico_da_Autorizzare__c, AQP_Uso_del_servizio__c
                FROM AQP_Codici_Ateco__c
                WHERE id = :recordId
                LIMIT 1
            ];
        } catch (Exception e) {
            return null;
            //throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static AQP_Comune_Catastale__c getComuneCod(string recordId) {
        try {
            return [SELECT Id, AQP_ID_COMUNE__c, AQP_PROVINCIA__c, AQP_COMUNE__c, AQP_CODICE_COMUNE__c FROM AQP_Comune_Catastale__c WHERE id = :recordId LIMIT 1];
        } catch (Exception e) {
            return null;
            //throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static String searchAteco(String searchKey) {
        String key = '%' + searchKey + '%';
        return JSON.serialize(
            [
                SELECT Id, Name, AQP_Descrizione__c
                FROM AQP_Codici_Ateco__c
                WHERE Name LIKE :key OR AQP_Descrizione__c LIKE :key OR Id = :searchKey
                ORDER BY Name
                LIMIT 50
            ]
        );
    }

    @AuraEnabled
    public static String searchComune(String searchKey) {
        String key = '%' + searchKey + '%';
        return JSON.serialize(
            [
                SELECT Id, Name
                FROM AQP_Comune_Catastale__c
                WHERE (Name LIKE :key OR Id = :searchKey) AND AQP_PROVINCIA__c IN ('BA', 'BT', 'BR', 'LE', 'FG', 'TA', 'AV') //LDRAGO 20260317 - filtro su province servite richiesto come una delle feature IMPRESCINDIBILI
                ORDER BY Name
                LIMIT 50
            ]
        );
    }

    @AuraEnabled
    public static String updateUlterioriDettagliVolt(String jsonUpdateDettagli) {
        try {
            AQP_Ulteriori_Dettagli__c ulDet = (AQP_Ulteriori_Dettagli__c) JSON.deserialize(jsonUpdateDettagli, AQP_Ulteriori_Dettagli__c.class);
            if (ulDet.AQP_Nr_Componenti_familiari__c == 0) {
                ulDet.AQP_Nr_Componenti_familiari__c = null;
            }
            List<AQP_Codici_Ateco__c> ca = new List<AQP_Codici_Ateco__c>();
            List<AQP_Checklist_Item__c> checkListToUpdate = new List<AQP_Checklist_Item__c>();
            if (ulDet.AQP_Uso_Servizio_Dipendente__c == 'Domestico') {
                ulDet.AQP_Uso_Servizio__c = ulDet.AQP_Dettaglio_Uso_Domestico__c;
                ulDet.AQP_Uso_Servizio_Dipendente__c = ulDet.AQP_Dettaglio_Uso_Domestico__c;
            }
            if (ulDet.AQP_Uso_Servizio__c == 'Domestico') {
                ulDet.AQP_Uso_Servizio__c = ulDet.AQP_Dettaglio_Uso_Domestico__c;
            }
            if (!String.isEmpty(ulDet.AQP_Codice_Ateco__c)) {
                ca = [SELECT id, AQP_Lettera_Categoria_Attivit_AB__c, AQP_Lettera_Categoria_Attivita_AT__c, AQP_Scarico_da_Autorizzare__c FROM AQP_Codici_Ateco__c WHERE id = :ulDet.AQP_Codice_Ateco__c AND AQP_Uso_del_servizio__c = :ulDet.AQP_Uso_Servizio__c];
                if (ca.size() > 0) {
                    List<AQP_Categoria_Attivita_Rich_Somm__c> cars = [
                        SELECT id, AQP_Tipo_di_scarico__c, AQP_Categoria_Attivita__c, AQP_Descrizione__c
                        FROM AQP_Categoria_Attivita_Rich_Somm__c
                        WHERE (AQP_Categoria_Attivita__c = :ca[0].AQP_Lettera_Categoria_Attivit_AB__c OR AQP_Categoria_Attivita__c = :ca[0].AQP_Lettera_Categoria_Attivita_AT__c) AND AQP_Tipo_di_scarico__c = :ulDet.AQP_Tipo_di_scarico__c
                    ];
                    if (cars.size() > 0) {
                        ulDet.AQP_Categoria_Attivita__c = cars[0].AQP_Categoria_Attivita__c;
                        ulDet.AQP_Descrizione_Categoria_Attivita__c = cars[0].AQP_Descrizione__c;
                    }
                } else {
                    return 'KO-ATECO';
                }
            }
            if (ulDet.AQP_Stato__c == 'Chiuso') {
                List<AQP_Checklist_Item__c> checklist = [SELECT id, AQP_Codice_Documento__c FROM AQP_Checklist_Item__c WHERE AQP_Case__c = :ulDet.AQP_Case__c];
                map<String, AQP_Checklist_Item__c> mapChecklist = new Map<String, AQP_Checklist_Item__c>();
                for (AQP_Checklist_Item__c chI : checklist) {
                    mapChecklist.put(chI.AQP_Codice_Documento__c, chI);
                }
                List<String> listTipoImp = new List<String>{ 'IDMA', 'IDMP', 'IDSE', 'IDDV', 'IDSM' };
                List<String> listUso = new List<String>{ '040_PUBBLICO_GIORN', '080_OCCASIONALE', '090_ANTINCENDIO_CM' };
                AQP_Checklist_Item__c chI = mapChecklist.get('18');
                if (listTipoImp.indexOf(ulDet.AQP_Desc_Tipo_Impianto__c) >= 0 && listUso.indexOf(ulDet.AQP_Uso_Servizio__c) < 0) {
                    if (chI != null) {
                        chI.AQP_Obbligatorio_per_l_esecuzione__c = 'Y';
                        checkListToUpdate.add(chI);
                    }
                } else {
                    if (chI != null) {
                        chI.AQP_Obbligatorio_per_l_esecuzione__c = 'N';
                        checkListToUpdate.add(chI);
                    }
                }

                chI = mapChecklist.get('20');
                if (ca.size() > 0 && ca.get(0).AQP_Scarico_da_Autorizzare__c && ulDet.AQP_Tipo_di_scarico__c == 'AT_RFIND') {
                    if (chI != null) {
                        chI.AQP_Obbligatorio_per_l_esecuzione__c = 'Y';
                        checkListToUpdate.add(chI);
                    }
                } else {
                    if (chI != null) {
                        chI.AQP_Obbligatorio_per_l_esecuzione__c = 'N';
                        checkListToUpdate.add(chI);
                    }
                }
            }

            List<String> tipoImpiantoMultipli = new List<String>{ 'IISE', 'IIMP', 'IIMA', 'FOAL' };
            if (tipoImpiantoMultipli.indexOf(ulDet.AQP_Desc_Tipo_Impianto__c) >= 0) {
                ulDet.AQP_Tipo_allaccio_da_realizzare__c = 'I';
            } else {
                ulDet.AQP_Tipo_allaccio_da_realizzare__c = 'A';
            }
            ulDet.AQP_Stato__c = 'Chiuso';
            ulDet.AQP_Skip_Validation__c = false;
            update ulDet;
            update checkListToUpdate;
            return 'OK';
        } catch (Exception ex) {
            String err = ex.getMessage();
            if (err.contains('FIELD_CUSTOM_VALIDATION_EXCEPTION,')) {
                List<String> tempErr = err.split('FIELD_CUSTOM_VALIDATION_EXCEPTION,');

                err = tempErr[1].split(':')[0];
            }
            throw new AuraHandledException(err);
        }
    }

    @AuraEnabled
    public static List<ControllingItem> getFieldDependencies(String objectName, String controllingField, String dependentField) {
        Map<String, List<String>> controllingInfo = new Map<String, List<String>>();
        Map<String, Integer> controllingInfoIndexMap = new Map<String, Integer>();
        List<ControllingItem> ctrlItemList = new List<ControllingItem>();

        Schema.SObjectType objType = Schema.getGlobalDescribe().get(objectName);

        Schema.DescribeSObjectResult describeResult = objType.getDescribe();
        Schema.DescribeFieldResult controllingFieldInfo = describeResult.fields.getMap().get(controllingField).getDescribe();
        Schema.DescribeFieldResult dependentFieldInfo = describeResult.fields.getMap().get(dependentField).getDescribe();

        List<Schema.PicklistEntry> controllingValues = controllingFieldInfo.getPicklistValues();
        List<Schema.PicklistEntry> dependentValues = dependentFieldInfo.getPicklistValues();

        Integer i = 0;

        for (Schema.PicklistEntry currControllingValue : controllingValues) {
            //controllingInfo.put(currControllingValue.getLabel(), new List<String>());
            ControllingItem ctrlItem = new ControllingItem();
            ctrlItem.label = currControllingValue.getValue();
            ctrlItem.depItemList = new List<DependentItem>();
            ctrlItemList.add(ctrlItem);
            controllingInfoIndexMap.put(currControllingValue.getValue(), i);
            i++;
        }

        for (Schema.PicklistEntry currDependentValue : dependentValues) {
            String jsonString = JSON.serialize(currDependentValue);

            MyPickListInfo info = (MyPickListInfo) JSON.deserialize(jsonString, MyPickListInfo.class);

            String hexString = EncodingUtil.convertToHex(EncodingUtil.base64Decode(info.validFor)).toUpperCase();

            Integer baseCount = 0;

            for (Integer curr : hexString.getChars()) {
                Integer val = 0;

                if (curr >= 65) {
                    val = curr - 65 + 10;
                } else {
                    val = curr - 48;
                }

                if ((val & 8) == 8) {
                    Integer index = controllingInfoIndexMap.get(controllingValues[baseCount + 0].getValue());
                    ControllingItem ctrlItem = ctrlItemList[index];
                    DependentItem dp = new DependentItem();
                    dp.label = currDependentValue.getLabel();
                    dp.value = currDependentValue.getValue();
                    ctrlItem.depItemList.add(dp);
                    //controllingInfo.get(controllingValues[baseCount + 0].getLabel()).add(currDependentValue.getLabel());
                }
                if ((val & 4) == 4) {
                    Integer index = controllingInfoIndexMap.get(controllingValues[baseCount + 1].getValue());
                    ControllingItem ctrlItem = ctrlItemList[index];
                    DependentItem dp = new DependentItem();
                    dp.label = currDependentValue.getLabel();
                    dp.value = currDependentValue.getValue();
                    ctrlItem.depItemList.add(dp);
                    //controllingInfo.get(controllingValues[baseCount + 1].getLabel()).add(currDependentValue.getLabel());
                }
                if ((val & 2) == 2) {
                    Integer index = controllingInfoIndexMap.get(controllingValues[baseCount + 2].getValue());
                    ControllingItem ctrlItem = ctrlItemList[index];
                    DependentItem dp = new DependentItem();
                    dp.label = currDependentValue.getLabel();
                    dp.value = currDependentValue.getValue();
                    ctrlItem.depItemList.add(dp);
                    //controllingInfo.get(controllingValues[baseCount + 2].getLabel()).add(currDependentValue.getLabel());
                }
                if ((val & 1) == 1) {
                    Integer index = controllingInfoIndexMap.get(controllingValues[baseCount + 3].getValue());
                    ControllingItem ctrlItem = ctrlItemList[index];
                    DependentItem dp = new DependentItem();
                    dp.label = currDependentValue.getLabel();
                    dp.value = currDependentValue.getValue();
                    ctrlItem.depItemList.add(dp);
                    //controllingInfo.get(controllingValues[baseCount + 3].getLabel()).add(currDependentValue.getLabel());
                }

                baseCount += 4;
            }
        }

        System.debug('ctrlItem: ' + ctrlItemList);

        return ctrlItemList;
    }

    @AuraEnabled
    public static AQP_Appuntamento__c salvaAppuntamento(Case caso, aQP_GeoCallSchemaController.FasciaOraria fascia, string idApp, string dataPrimaData, string daPrimaData, string aPrimaData, string concordato) {
        try {
            AQP_Appuntamento__c app = aQP_GestioneAppUtilityController.salvaAppuntamento(caso, fascia, idApp, dataPrimaData, daPrimaData, aPrimaData, '1');

            return app;
        } catch (Exception e) {
            return null;
        }
    }

    public class wrapperRecap {
        @AuraEnabled
        public AQP_Appuntamento__c app { get; set; }
        @AuraEnabled
        public AQP_Ulteriori_Dettagli__c ultDett { get; set; }
        @AuraEnabled
        public AQP_Ubicazione_Impianto__c UbiImp { get; set; }
    }

    @AuraEnabled
    public static wrapperRecap getDettagliRecap(string caseId) {
        wrapperRecap wrp = new wrapperRecap();
        try {
            wrp.ultDett = [SELECT id FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c = :caseId LIMIT 1];
            // Data Richiesta: 20260414 - 20260414_Dettaglio_ISSUE_14042026.md - Item 83
            wrp.UbiImp = [SELECT id, AQP_Via__c, Civico__c, AQP_Localita__c, AQP_Localita_Abitato__c, AQP_CAP__c FROM AQP_Ubicazione_Impianto__c WHERE AQP_Ulteriori_Dettagli__c = :wrp.ultDett.Id LIMIT 1];
            if (wrp.UbiImp != null && String.isBlank(wrp.UbiImp.AQP_Localita__c)) {
                wrp.UbiImp.AQP_Localita__c = wrp.UbiImp.AQP_Localita_Abitato__c;
            }
            wrp.app = [SELECT id, AQP_Data_A__c, AQP_Data_Da__c FROM AQP_Appuntamento__c WHERE AQP_Stato__c = 'DA CONFERMARE' AND AQP_Case__c = :caseId LIMIT 1];
            return wrp;
        } catch (Exception e) {
            return wrp;
        }
    }

    public class wrapperInsertUbi {
        @AuraEnabled
        public string esito { get; set; }
        @AuraEnabled
        public string errorMessage { get; set; }
    }

    @AuraEnabled
    public static wrapperInsertUbi saveUbiImpiantoPadre(string caseId, string parentId) {
        wrapperInsertUbi wrp = new wrapperInsertUbi();
        try {
            List<AQP_Ulteriori_Dettagli__c> ultDettagliCaseFiglio = [
                SELECT id, AQP_Case__r.ParentId, AQP_Case__r.AQP_Nuovo_Allaccio_Figlio__c, AQP_Case__r.Parent.AQP_Processo__c
                FROM AQP_Ulteriori_Dettagli__c
                WHERE AQP_Case__c = :caseId
            ];
            List<AQP_Ubicazione_Impianto__c> ubImpiantoCasePadreList = [
                SELECT id, AQP_Ulteriori_Dettagli__r.AQP_Case__r.AQP_Service_Point__c, AQP_Ulteriori_Dettagli__r.AQP_Case__r.AQP_Service_Point__r.AQP_Longitudine__c, AQP_Ulteriori_Dettagli__r.AQP_Case__r.AQP_Service_Point__r.AQP_Latitiudine__c, AQP_Ulteriori_Dettagli__c, AQP_Tipo_Impianto__c, Impianto__c, AQP_Latitudine__c, AQP_Longitutine__c, AQP_Impianto_multiplo__c, AQP_Provincia__c, AQP_Localita__c, AQP_CAP__c, AQP_Via__c, Civico__c, Sotto_Civico__c, AQP_Via4__c, AQP_Premise__c, AQP_Info_Manto_Stradale__c, AQP_Quantita_Canne__c, AQP_Rastrelliera__c, AQP_Numero_Canne_Disponibili__c, AQP_Stradario__c, AQP_Indirizzo_Stradario_Ricercato__c, AQP_Indirizzo_Sit_Ricercato__c, AQP_Reparto__c, AQP_Localita_Abitato__c, AQP_Provincia_Reparto__c, AQP_Cap_Reparto__c, AQP_Appuntamento__c, AQP_Id_Ubicazione__c, AQP_Data_Attivazione_Allacciamento__c, AQP_Cod_Ubic_App_Fogna__c, AQP_cod_ubicazione_apparecchiatura_SAP__c, AQP_Reparto__r.Name
                FROM AQP_Ubicazione_Impianto__c
                WHERE AQP_Ulteriori_Dettagli__r.AQP_Case__c = :parentId AND (AQP_Tipo_Impianto__c = :'Idrico' OR AQP_Tipo_Impianto__c = :'Integrato')
            ];

            if (!ubImpiantoCasePadreList.isEmpty()) {
                List<AQP_Ubicazione_Impianto__c> ubImpiantoList = [
                    SELECT id, AQP_Ulteriori_Dettagli__r.AQP_Case__r.AQP_Service_Point__c, AQP_Ulteriori_Dettagli__r.AQP_Case__r.AQP_Service_Point__r.AQP_Longitudine__c, AQP_Ulteriori_Dettagli__r.AQP_Case__r.AQP_Service_Point__r.AQP_Latitiudine__c, AQP_Ulteriori_Dettagli__c, AQP_Tipo_Impianto__c, Impianto__c, AQP_Latitudine__c, AQP_Longitutine__c, AQP_Impianto_multiplo__c, AQP_Provincia__c, AQP_Localita__c, AQP_CAP__c, AQP_Via__c, Civico__c, Sotto_Civico__c, AQP_Via4__c, AQP_Premise__c, AQP_Info_Manto_Stradale__c, AQP_Quantita_Canne__c, AQP_Rastrelliera__c, AQP_Numero_Canne_Disponibili__c, AQP_Stradario__c, AQP_Indirizzo_Stradario_Ricercato__c, AQP_Indirizzo_Sit_Ricercato__c, AQP_Reparto__c, AQP_Localita_Abitato__c, AQP_Provincia_Reparto__c, AQP_Cap_Reparto__c, AQP_Appuntamento__c, AQP_Id_Ubicazione__c, AQP_Data_Attivazione_Allacciamento__c, AQP_Cod_Ubic_App_Fogna__c, AQP_cod_ubicazione_apparecchiatura_SAP__c, AQP_Reparto__r.Name
                    FROM AQP_Ubicazione_Impianto__c
                    WHERE AQP_Ulteriori_Dettagli__r.AQP_Case__c = :caseId AND (AQP_Tipo_Impianto__c = :'Idrico' OR AQP_Tipo_Impianto__c = :'Integrato')
                ];

                AQP_Ubicazione_Impianto__c ubAggiornato = new AQP_Ubicazione_Impianto__c();
                ubAggiornato = ubImpiantoCasePadreList[0].clone();

                if (ubImpiantoCasePadreList[0].AQP_Ulteriori_Dettagli__r.AQP_Case__r.AQP_Service_Point__c != null && ubImpiantoCasePadreList[0].AQP_Ulteriori_Dettagli__r.AQP_Case__r.AQP_Service_Point__r.AQP_Longitudine__c != null && ubImpiantoCasePadreList[0].AQP_Ulteriori_Dettagli__r.AQP_Case__r.AQP_Service_Point__r.AQP_Latitiudine__c != null) {
                    ubAggiornato.AQP_Latitudine__c = ubImpiantoCasePadreList[0].AQP_Ulteriori_Dettagli__r.AQP_Case__r.AQP_Service_Point__r.AQP_Latitiudine__c;
                    ubAggiornato.AQP_Longitutine__c = ubImpiantoCasePadreList[0].AQP_Ulteriori_Dettagli__r.AQP_Case__r.AQP_Service_Point__r.AQP_Longitudine__c;
                }
                ubAggiornato.AQP_Ulteriori_Dettagli__c = ultDettagliCaseFiglio[0].Id;
                if (!ubImpiantoList.isEmpty()) {
                    ubAggiornato.Id = ubImpiantoList[0].Id;
                }
                upsert ubAggiornato;
            }
            wrp.esito = 'OK';
            wrp.errorMessage = '';
        } catch (Exception e) {
            wrp.esito = 'KO';
            wrp.errorMessage = e.getMessage();
        }
        return wrp;
    }

    @AuraEnabled
    public static wrapperInsertUbi saveUbicazioneImpianto(string caseId, string lat, string longi, string via, string comune, string codicePostale, string civico) {
        wrapperInsertUbi wrp = new wrapperInsertUbi();
        try {
            List<AQP_Ulteriori_Dettagli__c> ultDett = [
                SELECT id, AQP_Desc_Tipo_Impianto__c, AQP_Case__r.AQP_Processo__c, AQP_Case__r.AQP_Abitato__c, AQP_Comune__c, AQP_Comune__r.AQP_COMUNE__c, AQP_Comune__r.Name
                FROM AQP_Ulteriori_Dettagli__c
                WHERE AQP_Case__c = :caseId
            ];
            if (ultDett.size() > 0) {
                List<AQP_Ubicazione_Impianto__c> ubImpEsi = [SELECT id FROM AQP_Ubicazione_Impianto__c WHERE AQP_Ulteriori_Dettagli__c = :ultDett[0].Id AND (AQP_Tipo_Impianto__c = 'Integrato' OR AQP_Tipo_Impianto__c = 'Idrico')];

                AQP_Ubicazione_Impianto__c ub = new AQP_Ubicazione_Impianto__c();
                if (ubImpEsi.size() > 0) {
                    ub = ubImpEsi[0];
                    ub.AQP_Stradario__c = null;
                    ub.AQP_Info_Manto_Stradale__c = null;
                    ub.AQP_Reparto__c = null;
                }
                ub.AQP_Ulteriori_Dettagli__c = ultDett[0].Id;
                ub.AQP_Via__c = via;
                ub.Civico__c = civico;
                ub.AQP_CAP__c = codicePostale;
                ub.AQP_Localita__c = comune;
                ub.AQP_Via4__c = via + ' ' + civico;
                ub.Impianto__c = '1';

                ub.AQP_Longitutine__c = longi.left(15);
                ub.AQP_Latitudine__c = lat.left(15);

                List<String> tipoImpiantoMultipli = new List<String>{ 'IISE', 'IIMP', 'IIMA', 'FOAL' };
                if (ultDett[0].AQP_Case__r.AQP_Processo__c == AQP_Constants.NOME_PROCESSO_INNOVAZIONE_SENZA_PREVENTIVO || ultDett[0].AQP_Case__r.AQP_Processo__c == AQP_Constants.NOME_PROCESSO_INNOVAZIONE_VOLTURA || ultDett[0].AQP_Case__r.AQP_Processo__c == AQP_Constants.NOME_PROCESSO_INNOVAZIONE_PREVENTIVO) {
                    ub.AQP_Tipo_Impianto__c = 'Fognante';
                    ub.id = null;
                } else {
                    if (tipoImpiantoMultipli.indexOf(ultDett[0].AQP_Desc_Tipo_Impianto__c) >= 0) {
                        ub.AQP_Tipo_Impianto__c = 'Integrato';
                    } else {
                        ub.AQP_Tipo_Impianto__c = 'Idrico';
                    }
                }

                List<AQP_Stradario__c> stradarioList = [
                    SELECT Id, AQP_CITYP_PART__c, AQP_CITY_PART__c, AQP_CITY_CODE__c, AQP_POST_CODE__c, AQP_REGIOGROUP__c, AQP_STREET__c, AQP_HOUSENUM_L__c, AQP_HOUSENUM_H__c, AQP_ID_Codice_Tratto_Via__c
                    FROM AQP_Stradario__c
                    WHERE AQP_STREET__c LIKE :'%' + ub.AQP_Via__c + '%' AND AQP_CITYP_PART__c LIKE :'%' + ub.AQP_Localita__c + '%'
                ];
                if (!stradarioList.isEmpty()) {
                    ub.AQP_Stradario__c = stradarioList[0].Id;
                } else {
                    stradarioList = [
                        SELECT Id, AQP_CITYP_PART__c, AQP_CITY_CODE__c, AQP_POST_CODE__c, AQP_REGIOGROUP__c, AQP_STREET__c, AQP_HOUSENUM_L__c, AQP_HOUSENUM_H__c, AQP_ID_Codice_Tratto_Via__c
                        FROM AQP_Stradario__c
                        WHERE AQP_STREET__c = :AQP_Constants.STRADARIO_STRADA_DA_DENOMINARSI AND AQP_CITYP_PART__c = :ub.AQP_Localita__c
                        LIMIT 1
                    ];
                    if (!stradarioList.isEmpty()) {
                        ub.AQP_Stradario__c = stradarioList[0].Id;
                    }
                }

                List<AQP_Reparti__c> repartiList = [SELECT id, AQP_Comune__c, AQP_Latitudine_Centroide__c, AQP_Longitudine_Centroide__c FROM AQP_Reparti__c WHERE AQP_Comune__c = :ub.AQP_Localita__c];
                List<AQP_Info_Manto_Stradale__c> mantoStradaleList = [SELECT id, AQP_Comune__c FROM AQP_Info_Manto_Stradale__c WHERE AQP_Comune__c = :ub.AQP_Localita__c];
                if (repartiList.size() > 0) {
                    ub.AQP_Reparto__c = repartiList[0].Id;
                }
                if (mantoStradaleList.size() > 0) {
                    ub.AQP_Info_Manto_Stradale__c = mantoStradaleList[0].Id;
                }

                if (ultDett[0].AQP_Case__r.AQP_Processo__c == AQP_Constants.NOME_PROCESSO_INNOVAZIONE_SENZA_PREVENTIVO || ultDett[0].AQP_Case__r.AQP_Processo__c == AQP_Constants.NOME_PROCESSO_INNOVAZIONE_VOLTURA || ultDett[0].AQP_Case__r.AQP_Processo__c == AQP_Constants.NOME_PROCESSO_INNOVAZIONE_PREVENTIVO) {
                    Id abitatoCase = ultDett[0].AQP_Case__r.AQP_Abitato__c;
                    if (abitatoCase != null && ub.AQP_Reparto__c != null && abitatoCase == ub.AQP_Reparto__c) {
                        upsert ub;
                        wrp.esito = 'OK';
                        return wrp;
                    } else {
                        wrp.esito = 'KO';
                        wrp.errorMessage = System.Label.AQP_PC_ErroreRepartoUbicazione;
                        return wrp;
                    }
                }

                if (ultDett[0].AQP_Case__r.AQP_Processo__c == AQP_Constants.NOME_PROCESSO_NUOVO_ALLACCIO) {
                    String comuneCatastale = ultDett[0].AQP_Comune__r != null && !String.isBlank(ultDett[0].AQP_Comune__r.AQP_COMUNE__c) ? ultDett[0].AQP_Comune__r.AQP_COMUNE__c : ultDett[0].AQP_Comune__r != null ? ultDett[0].AQP_Comune__r.Name : null;
                    String comuneUbicazione = ub.AQP_Localita__c;
                    if (!String.isBlank(comuneCatastale) && !String.isBlank(comuneUbicazione) && comuneCatastale.trim().toLowerCase() != comuneUbicazione.trim().toLowerCase()) {
                        wrp.esito = 'KO';
                        wrp.errorMessage = System.Label.AQP_PC_ErroreRepartoUbicazione;
                        return wrp;
                    }
                }

                upsert ub;
                wrp.esito = 'OK';
                return wrp;
            } else {
                wrp.esito = 'KO';
                wrp.errorMessage = 'Non è stato possibile inserire il record relativo all\'ubicazione dell\'impianto a causa della mancanza dei dati nella sezione Ulteriori Dettagli. Si prega di tornare indietro e completare il form nella sezione Ulteriori Dettagli prima di procedere';
                return wrp;
            }
        } catch (Exception e) {
            wrp.esito = 'KO';
            wrp.errorMessage = e.getMessage();
            return wrp;
        }
    }

    public class PicklistOption {
        @AuraEnabled
        public String label;
        @AuraEnabled
        public String value;
        public PicklistOption(String label, String value) {
            this.label = label;
            this.value = value;
        }
    }

    public class MyPickListInfo {
        public String validFor;
    }

    @AuraEnabled
    public static void deleteUlterioriDettagli(String caseId) {
        try {
            List<AQP_Ulteriori_Dettagli__c> toDelete = [
                SELECT Id
                FROM AQP_Ulteriori_Dettagli__c
                WHERE AQP_Case__c = :caseId
            ];
            if (!toDelete.isEmpty()) {
                delete toDelete;
            }
        } catch (Exception ex) {
            AQP_ErrorLogUtility.createErrorLog('AQP_PC_UlterioriDettagli_Utility', 'deleteUlterioriDettagli', caseId, ex.getMessage(), String.valueOf(ex.getLineNumber()), 'AQP_Log_RT');
            throw new AuraHandledException(ex.getMessage());
        }
    }

    public class DependentItem {
        @AuraEnabled
        public String label;
        @AuraEnabled
        public String value;
    }

    public class ControllingItem {
        @AuraEnabled
        public String label;
        @AuraEnabled
        public List<DependentItem> depItemList;
    }
}