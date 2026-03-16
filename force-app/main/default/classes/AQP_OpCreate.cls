@RestResource(urlMapping='/OPCreate')
global with sharing class AQP_OpCreate {
    public static String processo;
    public class MyException extends Exception {
    }
    global class OpCreateResponse {
        global String ID_richiesta { get; set; }
        global String SOL_Transaction_ID { get; set; }
        global String Ticket_ID { get; set; }
        global String Esito { get; set; }
        global String Descrizione_esito { get; set; }
    }

    @HttpPost
    global static OpCreateResponse post() {
        RestRequest request = RestContext.request;
        OpCreateResponse resp = new OpCreateResponse();
        AQP_OPCreateWrapper op = new AQP_OPCreateWrapper();
        op = (AQP_OPCreateWrapper) JSON.deserialize(request.requestBody.toString(), AQP_OPCreateWrapper.class);
        System.debug('*** Request = ' + JSON.serialize(op));
        Case c = new Case();
        AQP_Variazioni_Clienti__c v = new AQP_Variazioni_Clienti__c();
        AQP_Ulteriori_Dettagli__c ud = new AQP_Ulteriori_Dettagli__c();
        AQP_Appuntamento__c ap = new AQP_Appuntamento__c();
        List<AQP_Ubicazione_Impianto__c> ub = new List<AQP_Ubicazione_Impianto__c>();
        List<AQP_AreraMilestoneItem__c> indicatoriARERA = new List<AQP_AreraMilestoneItem__c>();

        String idBP;
        String idCA;
        String idContratto;
        String Abitato;
        String spId;
        Boolean isVariazione = op.Problem_Type.equalsIgnoreCase('VARIAZIONE');
        Boolean isUlterioriDettagli = op.Problem_Type.equalsIgnoreCase('CONTRATTUALISTICA');
        Boolean isEngine = false;

        /*Di seguito elenco nomi parlanti per leggere meglio il codice START
        // dettagli Appuntamento = op.Indirizzo_Guasto;
        // origine AQPFacile = op.Importance;
        // numero Autorizzazione = String.valueOf(op.Numero_Contratto);
        // tipo allaccio fogna = op.Altro;
        // comune autorizzazione = op.Gestore;
        // data rilascio autorizzazione = op.Provvisorio;
        // codice fiscale dello user collegato su AQPFacile = op.Partita_IVA3;
        // Codice Ateco degli ulteriori dettagli = op.Cauzione_In_Richiesta;
        // Comune presso cui è stata presentata domanda di sanatoria + ";" + Data di domanda sanatoria = op.Domanda_di_sanatoria_pres_a
        // ud.AQP_Desc_Tipo_Impianto__c = op.Num_Contratto_Contrattualisti; //20240418 Per passare la descrizione tipo impianto
        */

        if (String.isBlank(op.Problem_Type)) {
            resp.Esito = 'KO';
            resp.Descrizione_esito = 'Problem_Type è obbligatorio';
            return resp;
        }
        if (String.isBlank(op.Problem_Category)) {
            resp.Esito = 'KO';
            resp.Descrizione_esito = 'Problem_Category è obbligatorio';
            return resp;
        }
        if (String.isBlank(op.Problem_Summary)) {
            resp.Esito = 'KO';
            resp.Descrizione_esito = 'Problem_Summary è obbligatorio';
            return resp;
        }
        if (String.IsBlank(op.Importance) && String.IsBlank(op.Protocollo_Proteus)) {
            resp.Esito = 'KO';
            resp.Descrizione_esito = 'L\'origine del case è obbligatoria';
            return resp;
        }

        op.Problem_Type = op.Problem_Type.toUpperCase();
        op.Problem_Category = op.Problem_Category.toUpperCase();
        op.Problem_Summary = op.Problem_Summary.toUpperCase();

        //VERIFICARE ESISTENZA DELLA TASSONOMIA START
        List<AQP_Tassonomia__c> TassonomiaEsiste = new List<AQP_Tassonomia__c>();
        TassonomiaEsiste = [SELECT id, AQP_APP__c, AQP_Web__c, AQP_Codice__c, AQP_Record_Type_Ulteriori_Dettagli__c, Name, AQP_Sottocategoria__c FROM AQP_Tassonomia__c WHERE AQP_Macrocategoria__c = :op.Problem_Type AND AQP_Categoria__c = :op.Problem_Category AND AQP_Sottocategoria__c = :op.Problem_Summary LIMIT 1];
        if (TassonomiaEsiste.size() <= 0) {
            resp.Esito = 'KO';
            resp.Descrizione_esito = 'La tassonomia specificata è inesistente';
            return resp;
        }
        c.AQP_Tassonomia__c = TassonomiaEsiste[0].Id;
        Map<String, String> tipoRichiestaUDMap = new Map<String, String>{ 'Integrata' => '0', 'Idrica' => '1', '000000000000348' => '2', '000000000000349' => '2', 'Tronco' => '3', 'Fonti Alternative' => '4', '100000030' => 'Nuovo Allaccio', '100000999' => 'Nuovo Contratto' };
        if (tipoRichiestaUDMap.containsKey(TassonomiaEsiste[0].AQP_Codice__c)) {
            processo = tipoRichiestaUDMap.get(TassonomiaEsiste[0].AQP_Codice__c);
        }

        if (String.IsBlank(op.Protocollo_Proteus)) {
            //I controlli devono valere solo per AQPFacile
            if (TassonomiaEsiste[0].AQP_APP__c == false && TassonomiaEsiste[0].AQP_Web__c == false) {
                resp.Esito = 'KO';
                resp.Descrizione_esito = 'La tassonomia specificata non è disponibile per APP e/o WEB';
                return resp;
            }
            if ((TassonomiaEsiste[0].AQP_APP__c == false && op.Importance.equalsIgnoreCase('APP')) || (TassonomiaEsiste[0].AQP_Web__c == false && op.Importance.equalsIgnoreCase('WEB'))) {
                resp.Esito = 'KO';
                resp.Descrizione_esito = 'La tassonomia specificata non è disponibile per ' + op.Importance;
                return resp;
            }
        }
        System.debug('La tassonomia del case è ' + c.AQP_Tassonomia__c);
        //VERIFICARE ESISTENZA DELLA TASSONOMIA END

        Savepoint sp = Database.setSavepoint();

        //Cerco eventuale BP
        if (op.EmployeeID != null) {
            List<Account> bPartner = new List<Account>();
            String strEmployeeId = String.valueOf(op.EmployeeID);
            bPartner = [SELECT id FROM Account WHERE AQP_Business_Partner__c = :strEmployeeId LIMIT 1];
            if (bPartner.size() > 0) {
                idBP = bPartner[0].id;
            } else {
                try {
                    Account nuovoBP = new Account();
                    nuovoBP.recordTypeId = [SELECT Id FROM RecordType WHERE SObjectType = 'Account' AND DeveloperName = 'AQP_Privato' LIMIT 1].Id;
                    nuovoBP.AQP_Business_Partner__c = String.valueOf(op.EmployeeID);
                    nuovoBP.Name = String.valueOf(op.EmployeeID);
                    insert nuovoBP;
                    idBP = nuovoBP.id;
                    System.debug('Nuovo BP registrato');
                } catch (Exception e) {
                    resp.Esito = 'KO';
                    resp.Descrizione_esito = 'Inserimento BP Fallito';
                    System.debug('Errore è: ' + e.getStackTraceString());
                    Database.rollback(sp);
                    //STAMPA LOG START
                    AQP_ErrorLogUtility.createErrorLog('AQP_OpCreate', 'post - inserimento BP', JSON.serialize(op), e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
                    //STAMPA LOG END
                    return resp;
                }
            }
            System.debug('id BP = ' + idBP);
        }
        //Cerco eventuale CA
        if (!String.isEmpty(op.CONTO_CONTRATTUALE)) {
            List<Account> cContrattuale = new List<Account>();
            cContrattuale = [SELECT id FROM Account WHERE AQP_Conto_Contrattuale__c = :op.CONTO_CONTRATTUALE LIMIT 1];
            if (cContrattuale.size() > 0) {
                idCA = cContrattuale[0].id;
            } else {
                try {
                    Account nuovoCA = new Account();
                    //Non cerco il recordType del CA perchè di default SF crea account di tipo billing
                    nuovoCA.AQP_Conto_Contrattuale__c = String.valueOf(op.CONTO_CONTRATTUALE);
                    nuovoCA.Name = String.valueOf(op.CONTO_CONTRATTUALE);
                    nuovoCA.ParentID = idBP;
                    insert nuovoCA;
                    idCA = nuovoCA.id;
                    System.debug('Nuovo CA registrato');
                } catch (Exception e) {
                    resp.Esito = 'KO';
                    resp.Descrizione_esito = 'Inserimento CA Fallito';
                    System.debug('Errore è: ' + e.getStackTraceString());
                    Database.rollback(sp);
                    //STAMPA LOG START
                    AQP_ErrorLogUtility.createErrorLog('AQP_OpCreate', 'post - inserimento CA', JSON.serialize(op), e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
                    //STAMPA LOG END
                    return resp;
                }
                System.debug('id CA = ' + idCA);
            }
        }

        //IF con le logiche del Protocollo
        if (!String.isEmpty(op.Protocollo_Proteus)) {
            try {
                c = buildCaseProtocollo(op);
                insert c;
                c = [SELECT CaseNumber, Data_Scadenza_Indicatore__c FROM Case WHERE Id = :c.Id LIMIT 1];
                //FIX DE MI FRATELLO A.A : DESCR : PRIORITA'
                DateTime dtIndicatore = c.Data_Scadenza_Indicatore__c;
                if (dtIndicatore == null) {
                    c.Priority = 'Nulla';
                } else {
                    DateTime now = DateTime.now();
                    // Calcola la differenza in giorni
                    Integer daysDiff = now.date().daysBetween(dtIndicatore.date());
                    if (daysDiff <= 2) {
                        c.Priority = 'Urgente';
                    } else if (daysDiff <= 5) {
                        c.Priority = 'High';
                    } else if (daysDiff <= 15) {
                        c.Priority = 'Medium';
                    } else {
                        c.Priority = 'Low';
                    }
                }
                c.AQP_SkipTrigger__c = true;
                update c;
                //FINE FIX DE MI FRATELLO A.A.
                resp.Ticket_ID = c.CaseNumber;
                resp.Esito = 'OK';
                resp.SOL_Transaction_ID = op.SOL_Transaction_ID;
                System.debug('PROTOCOLLO OK -->' + resp);
                return resp;
            } catch (Exception e) {
                resp.Esito = 'KO';
                if (e instanceof MyException) {
                    resp.Descrizione_esito = e.getMessage();
                } else {
                    resp.Descrizione_esito = 'Richiesta formulata in modo errato. Rivedere parametri.';
                }
                System.debug('Errore è: ' + e.getStackTraceString());
                Database.rollback(sp);
                //STAMPA LOG START
                AQP_ErrorLogUtility.createErrorLog('AQP_OpCreate', 'post - Protocollo', JSON.serialize(op), e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
                //STAMPA LOG END
                return resp;
            }
        } else {
            //AQPFacile
            try {
                c = prepareCase(op, isUlterioriDettagli, idBP, idCA);
            } catch (Exception e) {
                //lavorazione del case fallita
                Database.rollback(sp);
                resp.Esito = 'KO';
                resp.Descrizione_esito = e.getMessage();
                //STAMPA LOG START
                AQP_ErrorLogUtility.createErrorLog('AQP_OpCreate', 'prepareCase', JSON.serialize(op), e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
                //STAMPA LOG END
                return resp;
            }
        }

        if (isUlterioriDettagli) {
            try {
                ud = prepareUlterioriDettagli(op);
            } catch (Exception e) {
                //lavorazione ulteriori dettagli fallita
                Database.rollback(sp);
                resp.Esito = 'KO';
                resp.Descrizione_esito = e.getMessage();
                //System.debug('Errore è: ' + e.getStackTraceString());
                //STAMPA LOG START
                AQP_ErrorLogUtility.createErrorLog('AQP_OpCreate', 'prepareUlterioriDettagli', JSON.serialize(op), e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
                //STAMPA LOG END
                return resp;
            }

            if (!String.isEmpty(String.valueof(op.ID_Appuntamento_Geocall))) {
                ap.AQP_Id_Appuntamento__c = String.valueof(op.ID_Appuntamento_Geocall);
            }
        }
        if (isVariazione) {
            try {
                v = prepareVariazione(op);
            } catch (Exception e) {
                //lavorazione della variazione fallita
                Database.rollback(sp);
                resp.Esito = 'KO';
                resp.Descrizione_esito = e.getMessage();
                //System.debug('Errore è: ' + e.getStackTraceString());
                //STAMPA LOG START
                AQP_ErrorLogUtility.createErrorLog('AQP_OpCreate', 'prepareVariazione', JSON.serialize(op), e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
                //STAMPA LOG END
                return resp;
            }
        }

        if (!String.isEmpty(op.Appo_Ubicazione_Impianti)) {
            try {
                ub = prepareUbicazioneImpianto(op.Appo_Ubicazione_Impianti, op.Sottocivico_Variazione);

                //verifico che il tipo somministrazione sia Fonte Alternativa per settare Tipo Ubicazione a Integrata
                if (op.Tipo_Somministrazione == 'Fonti Alternative') {
                    if (ub.size() > 1) {
                        ub.remove(1);
                    }
                    ub[0].AQP_Tipo_Impianto__c = 'Integrato';
                }
            } catch (Exception e) {
                //lavorazione dell'ubicazione fallita
                Database.rollback(sp);
                resp.Esito = 'KO';
                resp.Descrizione_esito = e.getMessage();
                //System.debug('Errore è: ' + e.getStackTraceString());
                //STAMPA LOG START
                AQP_ErrorLogUtility.createErrorLog('AQP_OpCreate', 'prepareUbicazioneImpianto', JSON.serialize(op), e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
                //STAMPA LOG END
                return resp;
            }

            if (ub.size() > 0) {
                //if (ub[0].AQP_Tipo_Impianto__c == 'Idrico' || ub[0].AQP_Tipo_Impianto__c == 'Integrato')
                c.AQP_Abitato__c = [SELECT id FROM AQP_Reparti__c WHERE AQP_Comune__c = :ub[0].AQP_Localita__c LIMIT 1].Id;
            }
        }

        //CONTROLLO TASSONOMIA PER AVVIO PROCEDURE SPECIFICHE
        if (TassonomiaEsiste[0].AQP_Codice__c == '100000030' || TassonomiaEsiste[0].AQP_Codice__c == '000000000000348' || TassonomiaEsiste[0].AQP_Codice__c == '2345111') {
            //Nuovo Allaccio e InnovazionePreventivo, InnovazioneVoltura
            isEngine = true;
            c.AQP_Fase__c = '2';
            c.AQP_OrdineOperazione__c = '1';
            c.AQP_Skip_Engine__c = true;
            //Logiche per gestire l'impianto sul nuovo allaccio figlio START
            if (TassonomiaEsiste[0].AQP_Codice__c == '100000030' && !String.isEmpty(op.TicketPadre)) {
                c.AQP_Nuovo_Allaccio_Figlio__c = true;
                vlocity_cmt__ServicePoint__c impFiglioLibero = AQP_esitoAppuntamento.recuperoImpiantoFiglio(op.TicketPadre);
                if (impFiglioLibero.id != null) {
                    c.AQP_Service_Point__c = impFiglioLibero.id;
                    spId = impFiglioLibero.id;
                } else {
                    throw new myException('Non sono disponibili posti sulla rastrelliera');
                }
            }
            //Logiche per gestire l'impianto sul nuovo allaccio figlio END
        } else if (TassonomiaEsiste[0].AQP_Codice__c == '100000999') {
            //Nuovo Contratto
            isEngine = true;
            c.AQP_Fase__c = '1';
            c.AQP_OrdineOperazione__c = '21';
            c.AQP_Skip_Engine__c = true;

            //Validazioni nuovo contratto start
            List<Case> infoTktPadre = [SELECT id, AQP_Macrocategoria__c, AQP_Categoria__c, AQP_Sottocategoria__c, Esito__c, Status, AQP_Service_point__c, AQP_Service_point__r.AQP_Codice_Impianto__c, AQP_Service_point__r.vlocity_cmt__InstallationType__c, AQP_Service_point__r.AQP_Stato__c FROM Case WHERE AQP_Ticket_ID__c = :op.TicketPadre LIMIT 1];
            if (infoTktPadre.size() > 0) {
                if (!String.isEmpty(infoTktPadre[0].AQP_Service_point__r.AQP_Codice_Impianto__c)) {
                    if (!(infoTktPadre[0].AQP_Macrocategoria__c == 'Contrattualistica' && infoTktPadre[0].AQP_Categoria__c == 'Nuova Somministrazione' && (infoTktPadre[0].AQP_Sottocategoria__c == 'Nuovo Allaccio' || infoTktPadre[0].AQP_Sottocategoria__c == 'Nuovo Allaccio Migrato'))) {
                        throw new MyException('Il case indicato non è un case di nuovo allaccio');
                    } else if (infoTktPadre[0].Esito__c != AQP_Constants.CASE_ESITO_POSITIVO || infoTktPadre[0].Status != AQP_Constants.CASE_STATO_CHIUSO) {
                        throw new MyException('Il case di nuovo allaccio indicato non è chiuso con esito positivo');
                    }
                    /* aggiungi questa validazione
                        List<vlocity_cmt__ServicePoint__c> impiantiFigliList = [SELECT Id FROM vlocity_cmt__ServicePoint__c WHERE AQP_Impianto_Padre__c = :caseList[0].Parent.AQP_Service_Point__c];

                        if (String.isNotBlank(caseList[0].Parent.AQP_Service_Point__r.AQP_Impianto_Padre__c) || !impiantiFigliList.isEmpty()) {
                            return validationResultHandler(result, false, 'Non è possibile effettuare un Nuovo Contratto su una rastrelliera');
                            */
                    else if (infoTktPadre[0].AQP_Service_point__r.AQP_Stato__c != 'Libero') {
                        throw new MyException('L\'impianto selezionato non è in stato libero');
                    }
                    List<Contract> contrattiAttivi = [SELECT AQP_Stato_Contratto__c FROM Contract WHERE AQP_Stato_Contratto__c = '03' AND AQP_Asset__c IN (SELECT id FROM Asset WHERE vlocity_cmt__ServicePointId__c = :infoTktPadre[0].AQP_Service_point__c)];
                    if (!contrattiAttivi.isEmpty()) {
                        throw new MyException('L\'impianto selezionato è già associato ad un contratto attivo');
                    }

                    c.AQP_Service_Point__c = infoTktPadre[0].AQP_Service_point__c;
                } else {
                    throw new MyException('Errore imprevisto, il ticket di allaccio passato in input non è associato ad alcun impianto');
                }
            } else {
                throw new MyException('Per un case di nuovo contratto, è obbligatorio specificare il ticket di allaccio controllante');
            }
            //Validazioni nuovo contratto End
        }

        try {
            //MOD LDRAGO PER PROVARE LO SPLIT DELL'APPUNTAMENTO START
            Map<String, String> valoriAppuntamento = new Map<String, String>();
            if (!String.isEmpty(op.Indirizzo_Guasto)) {
                List<String> slices = op.Indirizzo_Guasto.split('_');
                List<String> paramNames = new List<String>{ 'IdFascia:', 'FasciaDA:', 'FasciaA:', 'DataAppuntamento:', 'Latitudine:', 'Longitudine:', 'concordato:' };

                for (String slice : slices) {
                    for (String param : paramNames) {
                        if (slice.startsWith(param)) {
                            valoriAppuntamento.put(param, slice.substring(param.length()));
                            //System.debug(param + slice.substring(param.length()));
                        }
                    }
                }

                ap.AQP_Id_Fascia__c = valoriAppuntamento.get('IdFascia:');
                ap.AQP_Data_Appuntamento_Riservato__c = valoriAppuntamento.get('DataAppuntamento:');
                ap.AQP_Fascia_da_App_Riservato__c = valoriAppuntamento.get('FasciaDA:');
                ap.AQP_Fascia_A_App_Riservato__c = valoriAppuntamento.get('FasciaA:');
                String concordatoValue = valoriAppuntamento.get('concordato:');
                ap.AQP_Concordato__c = (concordatoValue != null && concordatoValue.equalsIgnoreCase('true')) ? '1' : '0';

                Integer YYYY = Integer.valueOf(ap.AQP_Data_Appuntamento_Riservato__c.substring(0, 4));
                Integer MM = Integer.valueOf(ap.AQP_Data_Appuntamento_Riservato__c.substring(4, 6));
                Integer GG = Integer.valueOf(ap.AQP_Data_Appuntamento_Riservato__c.substring(6, 8));
                Integer HHA = Integer.valueOf(ap.AQP_Fascia_A_App_Riservato__c.substring(0, 2));
                Integer mmA = Integer.valueOf(ap.AQP_Fascia_A_App_Riservato__c.substring(2, 4));
                Integer HHDA = Integer.valueOf(ap.AQP_Fascia_da_App_Riservato__c.substring(0, 2));
                Integer mmDA = Integer.valueOf(ap.AQP_Fascia_da_App_Riservato__c.substring(2, 4));
                ap.AQP_Data_A__c = DateTime.newInstance(YYYY, MM, GG, HHA, mmA, 0);
                ap.AQP_Data_Da__c = DateTime.newInstance(YYYY, MM, GG, HHDA, mmDA, 0);

                ap.AQP_TIPO_SERVIZIO__c = 'P';
            }
            //MOD LDRAGO PER PROVARE LO SPLIT DELL'APPUNTAMENTO END

            //c.ownerID ='0053O000008wDxCQAU'; //Assegnazione a LDRAGO per i test
            c.AQP_Skill_Territory__c = 'Compartimento';
            //c.AQP_Abitato__c = 'a6h3O0000004vbzQAA';
            c.AQP_SkipCreaUltDett__c = true;

            //GESTIONE DOMICILIAZIONE PER APERTURA DI CASE GIA CHIUSI START + MOD 20240322 AllacciAbusivi
            if (tassonomiaEsiste[0].AQP_Codice__c == '000000000000421' || tassonomiaEsiste[0].AQP_Codice__c == '000000000000420' || tassonomiaEsiste[0].AQP_Codice__c == '000000000000496') {
                c.AQP_OrdineOperazione__c = '0';
                c.AQP_Fase__c = '0';
                c.Status = 'Chiuso';
                c.Esito__c = 'Positivo';
            }
            //GESTIONE DOMICILIAZIONE PER APERTURA DI CASE GIA CHIUSI END

            if (c.AQP_Skip_Engine__c != true) {
                //20240912 per evitare di attivare l'omnichannel quando il case in entrata deve essere assegnato dal motore
                String codaBackOffice = [SELECT id FROM Group WHERE DeveloperName = 'Compartimento_BackOffice' LIMIT 1].Id;
                c.ownerid = codaBackOffice;
            }
            if (ap.AQP_Data_Appuntamento_Riservato__c != null) {
                Integer YYYY = Integer.valueOf(ap.AQP_Data_Appuntamento_Riservato__c.substring(0, 4));
                Integer MM = Integer.valueOf(ap.AQP_Data_Appuntamento_Riservato__c.substring(4, 6));
                Integer GG = Integer.valueOf(ap.AQP_Data_Appuntamento_Riservato__c.substring(6, 8));
                Integer HHA = Integer.valueOf(ap.AQP_Fascia_A_App_Riservato__c.substring(0, 2));
                Integer mmA = Integer.valueOf(ap.AQP_Fascia_A_App_Riservato__c.substring(2, 4));
                Integer HHDA = Integer.valueOf(ap.AQP_Fascia_da_App_Riservato__c.substring(0, 2));
                Integer mmDA = Integer.valueOf(ap.AQP_Fascia_da_App_Riservato__c.substring(2, 4));
                c.AQP_Data_Appuntamento_Riservato__c = Date.newInstance(YYYY, MM, GG);
            }
            insert c;
            c = [SELECT Id, AQP_Abitato__c, CaseNumber, AQP_Tassonomia__c, AQP_Fase__c, Data_Scadenza_Indicatore__c FROM Case WHERE Id = :c.Id LIMIT 1];

            //FIX DE MI FRATELLO A.A : DESCR : PRIORITA'
            DateTime dtIndicatore = c.Data_Scadenza_Indicatore__c;
            if (dtIndicatore == null) {
                c.Priority = 'Nulla';
            } else {
                DateTime now = DateTime.now();
                // Calcola la differenza in giorni
                Integer daysDiff = now.date().daysBetween(dtIndicatore.date());
                if (daysDiff <= 2) {
                    c.Priority = 'Urgente';
                } else if (daysDiff <= 5) {
                    c.Priority = 'High';
                } else if (daysDiff <= 15) {
                    c.Priority = 'Medium';
                } else {
                    c.Priority = 'Low';
                }
            }
            c.AQP_SkipTrigger__c = true;
            update c;
            //FINE FIX DE MI FRATELLO A.A.
            //Verifico presenza di abitato START
            if (c.AQP_Abitato__c == null && tassonomiaEsiste[0].AQP_Codice__c != '000000000000134' && tassonomiaEsiste[0].AQP_Codice__c != '000000000000496') {
                throw new MyException('È obbligatorio specificare la territorialità');
            }
            //Verifico presenza di abitato END

            if (isVariazione) {
                v.AQP_IDRICHIESTAASSOCIATA__c = c.id;
                insert v;
            }
            if (isUlterioriDettagli) {
                ud.Name = c.CaseNumber + ' - Ulteriori Dettagli';
                if (c.AQP_Fase__c != '1' || TassonomiaEsiste[0].AQP_Codice__c == '100000999') {
                    //Nuovo Allaccio, InnovazionePreventivo, InnovazioneVoltura,  Nuovo Contratto
                    ud.AQP_Stato__c = 'Chiuso';
                    ud.AQP_Impianto__c = '0';
                } else {
                    ud.AQP_Stato__c = 'Aperto';
                }
                //Recupero desc tipo impianto dal case controllante in caso di nuovo contratto START - Richiesta IT 20240507
                if (TassonomiaEsiste[0].AQP_Codice__c == '100000999') {
                    ud.AQP_Impianto__c = '1'; //imposto il valore corretto poiché 5 righe sopra era settato un valore errato
                    List<Case> descTipoImp = [SELECT AQP_Service_point__c, AQP_Service_point__r.vlocity_cmt__InstallationType__c FROM Case WHERE AQP_Ticket_ID__c = :op.TicketPadre LIMIT 1];
                    if (descTipoImp.size() > 0) {
                        ud.AQP_Desc_Tipo_Impianto__c = descTipoImp[0].AQP_Service_point__r.vlocity_cmt__InstallationType__c;
                        spId = descTipoImp[0].AQP_Service_point__c;
                    }
                }
                //Recupero desc tipo impianto dal case controllante in caso di nuovo contratto END - Richiesta IT 20240507

                if (TassonomiaEsiste[0].AQP_Codice__c == '000000000000348' || TassonomiaEsiste[0].AQP_Codice__c == '2345111') {
                    //InnovazionePreventivo e InnovazioneVoltura prevedono sempre che il lavoro sia Fognante
                    ud.AQP_Tipo_allaccio_da_realizzare__c = 'F';
                }
                ud.AQP_Case__c = c.Id;
                if (!String.isBlank(TassonomiaEsiste[0].AQP_Record_Type_Ulteriori_Dettagli__c)) {
                    Schema.RecordTypeInfo rti = Schema.SObjectType.AQP_Ulteriori_Dettagli__c.getRecordTypeInfosByDeveloperName().get(TassonomiaEsiste[0].AQP_Record_Type_Ulteriori_Dettagli__c);
                    System.debug('*****RTI ' + rti);
                    ud.RecordTypeId = rti.getRecordTypeId();
                } else if (TassonomiaEsiste[0].AQP_Codice__c == '100000999') {
                    ud.RecordTypeId = AQP_Constants.NUOVO_CONTRATTO_ULTERIORI_DETTAGLI_RECORDTYPEID;
                }
                System.debug('L?ULTERIORE DETTAGLIO --> ' + ud);
                insert ud;
                ud = [SELECT Id FROM AQP_Ulteriori_Dettagli__c WHERE Id = :ud.id LIMIT 1];
            }

            if (ub.size() > 0) {
                for (AQP_Ubicazione_Impianto__c ubicazione : ub) {
                    ubicazione.AQP_Ulteriori_Dettagli__c = ud.id;
                    ubicazione.AQP_SkipValidationStep__c = true;
                    //MOD LDRAGO PER PROVARE LO SPLIT DELL'APPUNTAMENTO START
                    if (!String.isEmpty(op.Indirizzo_Guasto)) {
                        ubicazione.AQP_Latitudine__c = valoriAppuntamento.get('Latitudine:');
                        ubicazione.AQP_Longitutine__c = valoriAppuntamento.get('Longitudine:');
                    }
                    //MOD LDRAGO PER PROVARE LO SPLIT DELL'APPUNTAMENTO END
                }
                insert ub;
            }

            //MOTORE Richiamo qui le eventuali validazioni e operazioni START
            if (isEngine) {
                List<String> indicatori = new List<String>();
                if (TassonomiaEsiste[0].AQP_Codice__c == '100000999') {
                    //Nuovo Contratto
                    indicatori.add('IA10');
                    indicatoriARERA = createAreraMilestoneItem(indicatori, c.id);
                    startEngineOpCreate(c.id, '1', '21');
                } else if (TassonomiaEsiste[0].AQP_Codice__c == '100000030' || TassonomiaEsiste[0].AQP_Codice__c == '000000000000348' || TassonomiaEsiste[0].AQP_Codice__c == '2345111') {
                    //NuovoAllaccio, InnovazionePreventivo, InnovazioneVoltura
                    indicatori.add('IA05CS-IA06CS');
                    indicatoriARERA = createAreraMilestoneItem(indicatori, c.id);
                    startEngineOpCreate(c.id, '2', '1');
                }
                if (indicatoriARERA.size() > 0) {
                    insert indicatoriARERA;
                }
            }
            //MOTORE Richiamo qui le eventuali validazioni e operazioni END

            if (!String.isEmpty(ap.AQP_Id_Appuntamento__c)) {
                ap.AQP_Case__c = c.id;
                insert ap;
                ap = [SELECT Id FROM AQP_Appuntamento__c WHERE Id = :ap.Id LIMIT 1];
                callConfermaData(c.id, ap.Id);
            }

            if (!String.isEmpty(spId)) {
                updateSP(spId, tassonomiaEsiste[0].AQP_Codice__c);
            }

            resp.Ticket_ID = c.CaseNumber;
            resp.Esito = 'OK';
            resp.SOL_Transaction_ID = op.SOL_Transaction_ID;
            AQP_ErrorLogUtility.createErrorLog('AQP_OpCreate', 'Case OK', JSON.serialize(op), JSON.serialize(resp), '', 'AQP_Log_RT');
        } catch (Exception e) {
            resp.Esito = 'KO';
            resp.Descrizione_esito = 'Richiesta formulata in modo errato. Rivedere parametri.';
            if (e.getMessage().contains('territorialità')) {
                resp.Descrizione_esito = e.getMessage();
            }
            Database.rollback(sp);
            //STAMPA LOG START
            AQP_ErrorLogUtility.createErrorLog('AQP_OpCreate', 'post - AQPFacile', JSON.serialize(op), e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            //STAMPA LOG END
            return resp;
        }
        return resp;
    }

    public static Case buildCaseProtocollo(AQP_OPCreateWrapper op) {
        Case c = new Case();
        String Abitato;
        String IdAssegnatario;

        //per assegnare il case a coda o operatore LDRAGO
        if (!String.isEmpty(op.ASSIGNED_TO_ACS)) {
            List<User> UtenteAssegnatario = new List<User>();
            system.debug('è user l\'assegnatario');
            UtenteAssegnatario = [SELECT id, AQP_Utente__c FROM User WHERE AQP_Utente__c = :op.ASSIGNED_TO_ACS LIMIT 1];
            system.debug('quanti user ' + UtenteAssegnatario.size());
            if (UtenteAssegnatario.size() > 0) {
                system.debug('User trovato, ID = ' + UtenteAssegnatario[0].id);
                IdAssegnatario = UtenteAssegnatario[0].id;
            } else {
                throw new MyException('Utente specificato per l\'assegnazione inesistente');
            }
            //System.debug('Assegnatario è uno user: ' + IdAssegnatario);
        } else if (!String.isEmpty(op.Gruppo_ACS)) {
            system.debug('è GRUPPO l\'assegnatario');
            List<Group> CodaAssegnataria = new List<Group>();
            CodaAssegnataria = [SELECT id FROM Group WHERE DeveloperName = :op.Gruppo_ACS LIMIT 1];
            system.debug('quanti GRUPPI ' + CodaAssegnataria.size());
            if (CodaAssegnataria.size() > 0) {
                system.debug('GRUPPO trovato, ID = ' + CodaAssegnataria[0].id);
                IdAssegnatario = CodaAssegnataria[0].id;
            } else {
                throw new MyException('Gruppo specificato non esistente a sistema');
            }
            //System.debug('Assegnatario è una coda: ' + IdAssegnatario);
        } else {
            throw new MyException('I parametri di assegnazione del case non sono indicati correttamente.');
        }
        c.Ownerid = IdAssegnatario; //ASSIGNED_TO_ACS

        //per stabilire l'abitato del case LDRAGO
        op.Compartimento_ACS = op.Compartimento_ACS != 'null' ? op.Compartimento_ACS : '';
        if (!String.isEmpty(op.Compartimento_ACS)) {
            List<AQP_Reparti__c> Reparti = new List<AQP_Reparti__c>();
            Reparti = [SELECT id FROM AQP_Reparti__c WHERE AQP_Comune__c = :op.Compartimento_ACS LIMIT 1];
            if (Reparti.size() > 0) {
                Abitato = Reparti[0].id;
            } else {
                throw new MyException('Nessun abitato trovato con questi parametri');
            }
            //System.debug('Abitato è: ' + Abitato);
        }
        if (op.Data_Protocollo == null) {
            throw new MyException('Impossibile inserire case senza Data_Protocollo');
        }
        c.AQP_Abitato__c = Abitato;
        c.AQP_Macrocategoria__c = op.Problem_Type;
        c.AQP_Categoria__c = op.Problem_Category;
        c.AQP_Sottocategoria__c = op.Problem_Summary;
        c.Origin = op.Provenienza;
        c.AQP_Data_Protocollo_Proteus__c = op.Data_Protocollo;
        c.AQP_Data_richiesta__c = op.Data_Protocollo;
        c.AQP_Id_Fascicolo_Arco__c = op.ID_fascicolo_ARCO;
        c.Description = op.Problem_Description;
        c.AQP_Descrizione_Protocollo__c = op.Problem_Description; //CR Regalata 20241114 LDRAGO
        c.AQP_ID_Protocollo_Proteus__c = op.Protocollo_Proteus;
        c.AQP_Utente_Proteus__c = op.Utente_Proteus;
        c.AQP_Utente_ACS__c = op.Utente_ACS;
        c.AQP_Skill_Territory__c = 'Compartimento';
        //c.Status = 'Assegnato';
        return c;
    }

    //Metodo per creare il case di AQPFacile
    public static Case prepareCase(AQP_OPCreateWrapper op, Boolean isUlterioriDettagli, String idBP, String idCA) {
        Case c = new Case();
        String idContratto;
        String Abitato;
        String ticketPadre;
        Boolean isVariazione = false;

        //cerco eventuale abitato del case
        String territorioAQPFacile;
        if (!String.isEmpty(op.Comune_Abitato)) {
            territorioAQPFacile = op.Comune_Abitato;
        } else if (!String.isEmpty(op.localitaChiamante)) {
            territorioAQPFacile = op.localitaChiamante;
        }

        if (!String.isEmpty(territorioAQPFacile)) {
            List<AQP_Reparti__c> Reparti = new List<AQP_Reparti__c>();
            Reparti = [SELECT id FROM AQP_Reparti__c WHERE AQP_Comune__c = :territorioAQPFacile LIMIT 1];
            if (Reparti.size() > 0)
                Abitato = Reparti[0].id;
            System.debug('Abitato è: ' + Abitato);
        }

        if (!String.isEmpty(op.TicketPadre)) {
            List<Case> tktPadre = [SELECT Id FROM Case WHERE AQP_Ticket_ID__c = :op.TicketPadre LIMIT 1];
            if (tktPadre.size() > 0) {
                ticketPadre = tktPadre[0].Id;
            } else {
                throw new MyException('TicketPadre passato in input inesistente');
            }
        }

        //Popolo i campi del case in comune a tutti i processi
        c.ParentId = ticketPadre;
        c.AQP_Macrocategoria__c = op.Problem_Type;
        c.AQP_Categoria__c = op.Problem_Category;
        c.AQP_Sottocategoria__c = op.Problem_Summary;
        c.Description = op.Problem_Description;
        c.AQP_Id_fascicolo_ARCO__c = op.ID_fascicolo_ARCO;
        c.AQP_ID_Ticket_SOL__c = String.valueOf(Decimal.Valueof(op.SOL_Transaction_ID.substring(6)));
        c.AQP_Codice_Utente_Internet__c = String.valueof(op.CodiceUtenteInternet);
        c.AQP_Numero_Fattura__c = op.Numero_Fattura;
        c.AQP_Numero_Ricontatto__c = op.Telefono_Chiamante;
        c.AQP_Numero_telefonico_richiedente__c = op.Phone_Number2;
        c.AQP_Ragione_Sociale__c = op.RagSociale;
        c.AQP_Abitato__c = Abitato;
        //c.AQP_Anno_fattura__c = op.Anno_Fattura;
        c.AQP_BillingAccount__c = idCA;
        c.Accountid = idBP;
        c.AQP_Email_Ricontatto__c = op.Indirizzo_E_Mail_Chiamante;
        c.Origin = op.Importance;
        //c.Status = 'Assegnato';
        c.AQP_Iban__c = op.Iban;
        c.AQP_Chiamante__c = (op.Nome != null ? op.Nome + ' ' : '') + (op.Chiamante != null ? op.Chiamante : '');
        c.AQP_CF_Chiamante_web__c = op.Partita_IVA3;
        //c.ownerid = codaBackOffice;

        //Sitemo Data_Da e Data_Da START
        if (!String.isEmpty(op.Dal_Giorno) && !String.isEmpty(op.Dalle_Ore)) {
            String[] strTimeSplit = op.Dalle_Ore.split(':');
            Time oraDa = Time.newInstance(Integer.valueOf(strTimeSplit[0]), Integer.valueOf(strTimeSplit[1]), Integer.valueOf(strTimeSplit[2]), 0);
            c.AQP_Appuntamento_Dal__c = DateTime.newInstance(Date.valueOf(op.Dal_Giorno), oraDa);
        }
        if (!String.isEmpty(op.Al_Giorno) && !String.isEmpty(op.Alle_Ore)) {
            String[] strTimeSplit = op.Alle_Ore.split(':');
            Time oraA = Time.newInstance(Integer.valueOf(strTimeSplit[0]), Integer.valueOf(strTimeSplit[1]), Integer.valueOf(strTimeSplit[2]), 0);
            c.AQP_Appuntamento_Al__c = DateTime.newInstance(Date.valueOf(op.Al_Giorno), oraA);
        }
        //Sitemo Data_Da e Data_Da END

        if (isUlterioriDettagli) {
            if (!String.isEmpty(op.Anno_Contratto_Contrattualisti)) {
                List<Contract> contratto = new List<Contract>();
                contratto = [SELECT id FROM Contract WHERE AQP_Numero_Contratto__c = :op.Anno_Contratto_Contrattualisti LIMIT 1];
                if (contratto.size() > 0) {
                    if (op.Problem_Category == 'VOLTURA') {
                        c.AQP_BillingAccount__c = idCA;
                        c.Accountid = idBP;
                    } else {
                        c.AQP_BillingAccount__c = null;
                        c.Accountid = null;
                    }
                    idContratto = contratto[0].id;
                } else {
                    throw new MyException('Il contratto passato in input non è presente nell\'anagrafica del CRM');
                }
                System.debug('idContrattoContrattualisti = ' + idContratto);
            }
            c.AQP_CAP_chiamante__c = op.CAP2;
            c.AQP_Codice_Fiscale_Richiedente__c = op.Codice_Fiscale3;
            c.AQP_N_Contatore__c = string.valueOf(op.Contatore5); //NuovoContratto e NuovoAllaccio non ce l'hanno
            c.AQP_Via_Richiedente__c = op.Indirizzo2;
            c.AQP_PIVA_CF_Richiedente__c = op.Partita_IVACF_SEC2;
            c.AQP_Provincia_richiedente__c = op.Provincia2; //Recesso non la usa
            c.AQP_Comune_Richiedente__c = op.Localita2;
            String tassName = op.Problem_Type + ' ' + op.Problem_Category + ' ' + op.Problem_Summary;
            /*if (tassName.contains('VOLTURA')) {
                c.AQP_ContrattoOriginario__c = idContratto;
            } else {  20240905 --> AQP_ContrattoOriginario__c è un campo obsoleto*/
            c.AQP_Contract__c = idContratto;
            //}
        } else {
            if (!String.isEmpty(op.Anno_Contratto)) {
                List<Contract> contratto = new List<Contract>();
                contratto = [SELECT id FROM Contract WHERE AQP_Numero_Contratto__c = :op.Anno_Contratto LIMIT 1];
                if (contratto.size() > 0) {
                    idContratto = contratto[0].id;
                    c.AQP_BillingAccount__c = null;
                    c.Accountid = null;
                } else {
                    throw new MyException('Il contratto passato in input non è presente nell\'anagrafica del CRM');
                }
                System.debug('idContratto = ' + idContratto);
            }
            c.AQP_CAP_Chiamante__c = op.CAP_Chiamante;
            c.AQP_Codice_Fiscale_Richiedente__c = op.Codice_Fiscale2;
            c.AQP_N_Contatore__c = string.valueOf(op.Contatore);
            c.AQP_Via_Richiedente__c = op.Indirizzo_Chiamante;
            c.AQP_PIVA_CF_Richiedente__c = op.Partita_IVA2;
            c.AQP_Provincia_Richiedente__c = op.ProvResidenza;
            if (!String.isEmpty(op.Localita_Residenza)) {
                c.AQP_Comune_Richiedente__c = op.Localita_Residenza;
            }
            if (!String.isEmpty(op.LocalitaChiamante)) {
                c.AQP_Comune_Richiedente__c = op.LocalitaChiamante;
            }
            c.AQP_Contract__c = idContratto;
        }

        return c;
    }

    //Metodo per creare ulteriori dettagli
    public static AQP_Ulteriori_Dettagli__c prepareUlterioriDettagli(AQP_OPCreateWrapper op) {
        AQP_Ulteriori_Dettagli__c ud = new AQP_Ulteriori_Dettagli__c();
        ud.AQP_Tipo_Richiesta__c = processo;

        //Trascodifico Tipo_Somministazione
        if (!String.isEmpty(op.Tipo_Somministrazione)) {
            Map<String, String> valoriTipoSomministrazione = new Map<String, String>{ 'Integrata' => '0', 'Idrica' => '1', 'Fognante/Depurativa' => '2', 'Tronco' => '3', 'Fonti Alternative' => '4' };

            if (valoriTipoSomministrazione.containsKey(op.Tipo_Somministrazione)) {
                ud.AQP_Tipo_somministrazione__c = valoriTipoSomministrazione.get(op.Tipo_Somministrazione);
            } else {
                throw new MyException('Tipo_Somministrazione specificata non prevista');
            }
            //MOD PER VALORIZZARE TIPO ALLACCIO DA REALIZZARE 20231202 START
            Map<String, String> valoriTipoAllaccioDaRealizzare = new Map<String, String>{ 'Integrata' => 'I', 'Idrica' => 'A', 'Fognante/Depurativa' => 'F', 'Fonti Alternative' => 'F', 'Tronco' => '' }; //'Fonti Alternative' => 'I'
            if (valoriTipoAllaccioDaRealizzare.containsKey(op.Tipo_Somministrazione)) {
                ud.AQP_Tipo_allaccio_da_realizzare__c = valoriTipoAllaccioDaRealizzare.get(op.Tipo_Somministrazione);
            } else {
                throw new MyException('TipoAllaccioDaRealizzare - Problema di definizione');
            }
            //MOD PER VALORIZZARE TIPO ALLACCIO DA REALIZZARE 20231202 END
        }
        ud.AQP_Desc_Tipo_Impianto__c = op.Num_Contratto_Contrattualisti; //20240418 Per passare la descrizione tipo impianto

        ud.AQP_Abitativo_Nr__c = op.Abitativo_Nr;
        ud.AQP_Artig_Agric_Ind_Nr__c = op.Artig_Agric_Ind_Nr;
        ud.AQP_Commerciale_Nr__c = op.Commerciale_Nr;
        if (!String.isEmpty(op.ComuneConcessione)) {
            List<AQP_Comune_Catastale__c> comConc = [SELECT Id FROM AQP_Comune_Catastale__c WHERE Name = :op.ComuneConcessione];
            if (comConc.size() > 0) {
                ud.AQP_ComuneConcessione__c = comConc[0].Id;
                ud.AQP_Comune_concessione__c = op.ComuneConcessione;
            } else {
                throw new MyException('Comune Concessione Edilizia Obbligatorio');
            }
        }

        ud.AQP_Nr_Contratto_Affitto__c = op.Contratto_Affitto_N;
        ud.AQP_Registrato_il__c = Date.ValueOf(op.Contratto_Affitto_reg_il);
        ud.AQP_Dal__c = op.Rilasciata_Dal;
        ud.AQP_Data_rilascio_concessione__c = Date.ValueOf(op.Data_Concessione_Edilizia);
        ud.AQP_Data_Iscrizione__c = Date.ValueOf(op.Data_Iscriz_Camera_Commercio);
        ud.AQP_Codice__c = op.Dati_Catastali_CodiceComune;
        if (!String.isEmpty(op.Dati_Catastali_CodiceComune)) {
            List<AQP_Comune_Catastale__c> cs = [SELECT Id FROM AQP_Comune_Catastale__c WHERE AQP_CODICE_COMUNE__c = :op.Dati_Catastali_CodiceComune];
            if (cs.size() > 0) {
                ud.AQP_Comune__c = cs[0].Id;
            } else {
                throw new MyException('Nessun comune corrispondente al codice catastale passato in input');
            }
        }
        if (!String.IsBlank(op.Dati_Catastali_FoglioDiMappa))
            ud.AQP_Foglio_di_mappa__c = String.valueof(op.Dati_Catastali_FoglioDiMappa);
        if (!String.IsBlank(op.Dati_Catastali_Particella))
            ud.AQP_Particella__c = String.valueof(op.Dati_Catastali_Particella);
        ud.AQP_Sezione_urbana__c = op.Dati_Catastali_SezioneUrbana;
        if (!String.IsBlank(op.Dati_Catastali_SubParticella))
            ud.AQP_Subalterno_particella__c = String.valueof(op.Dati_Catastali_SubParticella);
        ud.AQP_Fontanine_Idranti_Nr__c = op.Fontanine_Idranti;
        ud.AQP_Moduli_Impegnativi_Contr_Nr__c = op.Moduli_Impegnativi_Contrattual;
        ud.AQP_Nr_Iscrizione__c = op.N_iscrizione_Camera_Commercio;
        ud.AQP_Nr_Concessione_edilizia__c = op.Nr_Concessione_Edilizia;
        ud.AQP_Nr_Autorizzazione_AUA__c = String.valueOf(op.Nr_Autorizzazione);
        ud.AQP_Data_rilascio_AUA__c = Date.ValueOf(op.Data_Autoriz_Scarico);
        ud.AQP_Presenze_stabili__c = op.Presenze_Stabili;
        ud.AQP_Pubblico_Nr__c = op.Pubblico;
        ud.AQP_Tipo_di_scarico__c = op.Tipo_di_Scarico;
        //ud.AQP_In_qualita_di__c = op.In_qualita_di;
        ud.AQP_Titolare__c = op.In_qualita_di;

        //Trascodifico Fonti_alternative
        if (!String.isEmpty(op.Fonti_alternative)) {
            Map<String, String> valoriTipoFonteIdrica = new Map<String, String>{ 'Pozzi' => '1', 'Cisterne' => '2', 'Acquedotti Rurali/Industriali' => '3', 'Altro' => '4', 'Nessuno' => '5' };

            if (valoriTipoFonteIdrica.containsKey(op.Fonti_alternative)) {
                ud.AQP_Tipo_fonte_idrica__c = valoriTipoFonteIdrica.get(op.Fonti_alternative);
                ud.AQP_Disponibilita_Fonti_Idriche__c = (ud.AQP_Tipo_fonte_idrica__c == '5') ? 'Non Dispone' : 'Dispone';
            } else {
                throw new MyException('Fonti_alternative specificate non previste');
            }
        }

        if (!String.IsBlank(op.CompNucleoFamiglia))
            ud.AQP_Nr_Componenti_familiari__c = Decimal.valueof(op.CompNucleoFamiglia);

        if (!String.IsBlank(op.Disponibilita_Fonti_Idriche))
            ud.AQP_Dispone__c = Boolean.valueof(op.Disponibilita_Fonti_Idriche); //RECESSO

        //Valorizzazione Picklist Uso START
        //ud.AQP_Uso_AQP__c = op.Fognante_Depurativa;
        ud.AQP_Uso_Servizio__c = op.Potabile;
        //Valorizzazione Picklist Uso END
        ud.AQP_Dettaglio_Uso_Domestico__c = op.SottoTipoUsoDom;

        //Valorizzazione Picklist Immobile START
        if (op.Immobile_Realizzato != null) {
            if (op.Immobile_Realizzato == '3') {
                ud.AQP_Immobile__c = '3';
                ud.AQP_RealizImmobileAnte01011977__c = true;
            } else if (op.Immobile_Realizzato == '1' || op.Immobile_Realizzato == '2' || op.Immobile_Realizzato == '4') {
                ud.AQP_Immobile__c = op.Immobile_Realizzato;
            } else {
                throw new MyException('Valore per Immobile_Realizzato specificato, non previsto');
            }
        }
        //Valorizzazione Picklist Immobile END

        ud.AQP_Domanda_in_Sanatoria_presentata_a__c = op.Domanda_di_sanatoria_pres_a;
        if (op.Domanda_di_sanatoria_pres_a != null && op.Domanda_di_sanatoria_pres_a.contains(';')) {
            List<String> slices = op.Domanda_di_sanatoria_pres_a.split(';');
            ud.AQP_Domanda_in_Sanatoria_presentata_a__c = slices[0];
            if (slices.size() > 1) {
                ud.AQP_In_Data__c = Date.valueOf(slices[1]);
            }
        }

        if (!String.IsBlank(op.Ric_Pag_Domanda_Sanatoria))
            ud.AQP_Nr_Domanda_Sanatoria__c = op.Ric_Pag_Domanda_Sanatoria;

        ud.AQP_BIC_SWIFT__c = op.Bic_Swift;
        ud.AQP_Causale_Non_disalimentabilita__c = op.Causali_non_disalimentabilita;
        ud.AQP_Di_essere__c = op.Di_essere;
        ud.AQP_Essere_dal__c = op.Essere_dal != null ? Date.valueOf(op.Essere_dal) : null;
        ud.AQP_Domiciliazione_bancaria__c = op.Iban;
        ud.AQP_Non_Accatastabile__c = (op.No_accatastabile == 'S') ? true : false;
        ud.AQP_Non_Accatastato__c = (op.No_accatastato == 'S') ? true : false;
        ud.AQP_Promo__c = (op.Promo == 'S') ? 'SI' : 'NO';
        ud.AQP_Qualita__c = (op.Qualita == 'S') ? true : false;
        ud.AQP_Dati_Sensibili__c = (op.Dati_sensibili == 'S') ? 'SI' : 'NO';
        ud.AQP_Non_Disalimentabile__c = op.Non_disalimentabile;
        //ud.??? = op.Rid;
        ud.AQP_Tipo_Edificio__c = op.Tipo_edificio;

        //29/02/2024 LDRAGO - POPOLAMENTO UD Sezione: Autorizzazione Conferimento Reflui (IMHOFF) START
        ud.AQP_Il__c = (op.Provvisorio != null) ? Date.valueOf(op.Provvisorio) : null;
        ud.AQP_Nr_Autorizzazione__c = String.valueOf(op.Numero_Contratto);
        if (!String.isEmpty(op.Gestore)) {
            ud.AQP_Dal_Comune__c = [SELECT id FROM AQP_Comune_Catastale__c WHERE AQP_Comune__c = :op.Gestore LIMIT 1].id;
        }
        if (!String.isEmpty(String.valueOf(op.Altro))) {
            ud.AQP_Tipo_Allaccio_fogna__c = String.valueOf(op.Altro);
        }
        //29/02/2024 LDRAGO - POPOLAMENTO UD Sezione: Autorizzazione Conferimento Reflui (IMHOFF) END

        //POPOLAMENTO CODICE ATECO START
        if (!String.isEmpty(op.Cauzione_In_Richiesta)) {
            List<AQP_Codici_Ateco__c> codAteList = [SELECT id, Name, AQP_Descrizione__c FROM AQP_Codici_Ateco__c WHERE Name = :op.Cauzione_In_Richiesta LIMIT 1];
            if (codAteList.size() >= 0) {
                ud.AQP_Codice_Ateco__c = codAteList[0].id;
                ud.AQP_Descrizione__c = codAteList[0].AQP_Descrizione__c;
            } else {
                throw new MyException('Codice Ateco Inesistente');
            }
        }
        //POPOLAMENTO CODICE ATECO END

        return ud;
        //mappare il parametro op.Disponibilita_servizi_AQP che viene passato in input in caso di RECESSO
        //Scrivere Codice per gestire il parametro op.Appo_Contratti_Insediamento
    }

    //Metodo per creare l'oggetto Variazione
    public static AQP_Variazioni_Clienti__c prepareVariazione(AQP_OPCreateWrapper op) {
        AQP_Variazioni_Clienti__c v = new AQP_Variazioni_Clienti__c();

        //Controllo tutti i campi della data di nascita variazione START
        Integer x = 0;
        if (String.isBlank(String.valueOf(op.Giorno_Verifica)))
            x = x + 1;
        if (String.isBlank(String.valueOf(op.Mese_Verifica)))
            x = x + 1;
        if (String.isBlank(String.valueOf(op.Anno_Verifica)))
            x = x + 1;
        if (x > 0 && x != 3) {
            throw new MyException('Per variare la data di nascita, Anno_Verifica, Mese_Verifica e Giorno_Verifica sono parametri obbligatori');
        } else if (x == 0)
            v.AQP_DATA_NASCITA__c = Date.newInstance(op.Anno_Verifica, op.Mese_Verifica, op.Giorno_Verifica);
        //Controllo tutti i campi della data di nascita variazione END

        if (op.Problem_Type.equalsIgnoreCase('VARIAZIONE') && op.Problem_Category.equalsIgnoreCase('RECAPITO')) {
            v.AQP_CAP__c = op.CAP_Variazione; //AQP_CAP__C non è dello stesso tipo tra tutti gli ambienti
            v.AQP_CIVICO__c = op.Civico_Variazione;
            v.AQP_LOCALITA__c = op.Localita_Variazione;
            v.AQP_MOTIVO_RICHIESTA__c = op.Motivo_Richiesta_Variazione;
            v.AQP_PROVINCIA__c = op.Provincia_Variazione;
            v.AQP_RAGSOCIALE_NOMINATIVO__c = op.RagSociale_Nominativo_Variazio;

            if (!String.IsBlank(op.TelefonoVarRec_Variazione))
                v.AQP_TELEFONOVARREC__c = op.TelefonoVarRec_Variazione;
            v.AQP_VIA__c = op.Via_Variazione;
        } else {
            v.AQP_CODICE_FISCALE__c = op.Codice_Fiscale_Verifica;
            v.AQP_COGNOME__c = op.Cognome_Verifica;
            v.AQP_LUOGO_DI_NASCITA__c = op.Luogo_di_Nascita_Verifica;
            v.AQP_NOME__c = op.Nome_Verifica;
            v.AQP_PARTITA_IVA__c = op.Partita_IVA_Verifica;
            v.AQP_PERSONA__c = op.Persona_Verifica;
            v.AQP_PROVINCIA__c = op.ProvNascita_Verifica;
            v.AQP_RAGSOCIALE_NOMINATIVO__c = op.RagSociale_Nominativo_Variazio;
            //Trascodifico Sesso
            if (!String.isEmpty(op.Sesso_Verifica)) {
                Map<String, String> valoriSesso = new Map<String, String>{ 'Maschio' => '0', 'Femmina' => '1', 'M' => '0', 'F' => '1' };
                if (valoriSesso.containsKey(op.Sesso_Verifica)) {
                    v.AQP_SESSO__c = valoriSesso.get(op.Sesso_Verifica);
                } else {
                    throw new MyException('Sesso può essere: Maschio, Femmina o vuoto');
                }
            }
        }
        return v;
    }

    public static List<AQP_Ubicazione_Impianto__c> prepareUbicazioneImpianto(string appoUbicazioneImpianti, String sottocivico) {
        //Stringa di esempio mandata da AQPFacile --> "VIA PRINCIPE DI PIEMONTE, 4_COPERTINO_LE_73043_1_1_VIA PRINCIPE DI PIEMONTE, 4_COPERTINO_LE_73043_2_1___________________"

        List<AQP_Ubicazione_Impianto__c> ub = new List<AQP_Ubicazione_Impianto__c>();
        Integer numeroUbicazioni = appoUbicazioneImpianti.countMatches(',');

        list<String> listComuni = new List<String>();

        for (Integer i = 0; i < numeroUbicazioni; i++) {
            ub.add(new AQP_Ubicazione_Impianto__c());

            // Affetto appoUbicazioneImpianti
            ub[i].AQP_Via__c = appoUbicazioneImpianti.substringBefore(', ');

            Integer posInizio = ub[i].AQP_Via__c.length() + 2;
            Integer posFine = appoUbicazioneImpianti.indexOf('_');
            ub[i].Civico__c = appoUbicazioneImpianti.substring(posInizio, posFine);

            posInizio = posFine + 1;
            posFine = appoUbicazioneImpianti.indexOf('_', posInizio);
            ub[i].AQP_Localita__c = appoUbicazioneImpianti.substring(posInizio, posFine);
            listComuni.add(ub[i].AQP_Localita__c);

            posInizio = posFine + 1;
            posFine = appoUbicazioneImpianti.indexOf('_', posInizio);
            String siglaProvincia = appoUbicazioneImpianti.substring(posInizio, posFine); //AQP_Provincia__c è una picklist con gli API estesi e AQPFacile mi manda le sigle

            posInizio = posFine + 1;
            posFine = appoUbicazioneImpianti.indexOf('_', posInizio);
            ub[i].AQP_CAP__c = appoUbicazioneImpianti.substring(posInizio, posFine);

            posInizio = posFine + 1;
            posFine = appoUbicazioneImpianti.indexOf('_', posInizio);
            ub[i].AQP_Tipo_Impianto__c = (appoUbicazioneImpianti.substring(posInizio, posFine) == '1') ? 'Idrico' : (appoUbicazioneImpianti.substring(posInizio, posFine) == '2') ? 'Fognante' : null;

            posInizio = posFine + 1;
            posFine = appoUbicazioneImpianti.indexOf('_', posInizio);
            ub[i].Impianto__c = appoUbicazioneImpianti.substring(posInizio, posFine);

            ub[i].Sotto_Civico__c = sottocivico;

            //Preparo l'altro indrizzo da affettare
            posInizio = posFine + 1;
            posFine = appoUbicazioneImpianti.indexOf('_', posInizio);
            appoUbicazioneImpianti = appoUbicazioneImpianti.substring(posInizio);

            ub[i].RecordTypeId = AQP_CONSTANTS.UBICAZIONE_IMPIANTO_RECORDTYPEID;

            //SOLUZIONE BRUTTA START
            List<AQP_Stradario__c> stradarioList = [SELECT Id, AQP_CITYP_PART__c, AQP_CITY_PART__c, AQP_CITY_CODE__c, AQP_POST_CODE__c, AQP_REGIOGROUP__c, AQP_STREET__c, AQP_HOUSENUM_L__c, AQP_HOUSENUM_H__c, AQP_ID_Codice_Tratto_Via__c FROM AQP_Stradario__c WHERE AQP_STREET__c LIKE :'%' + ub[i].AQP_Via__c + '%' AND AQP_CITYP_PART__c LIKE :'%' + ub[i].AQP_Localita__c + '%'];
            if (!stradarioList.isEmpty()) {
                for (AQP_Stradario__c str : stradarioList) {
                    if (ub[i].Civico__c.isNumeric() && Integer.valueOf(ub[i].Civico__c) >= Integer.valueOf(str.AQP_HOUSENUM_L__c) && Integer.valueOf(ub[i].Civico__c) <= Integer.valueOf(str.AQP_HOUSENUM_H__c)) {
                        ub[i].AQP_Stradario__c = stradarioList[0].Id;
                    }
                }
            } else {
                stradarioList = [SELECT Id, AQP_CITYP_PART__c, AQP_CITY_CODE__c, AQP_POST_CODE__c, AQP_REGIOGROUP__c, AQP_STREET__c, AQP_HOUSENUM_L__c, AQP_HOUSENUM_H__c, AQP_ID_Codice_Tratto_Via__c FROM AQP_Stradario__c WHERE AQP_STREET__c = :AQP_Constants.STRADARIO_STRADA_DA_DENOMINARSI AND AQP_CITYP_PART__c = :ub[i].AQP_Localita__c LIMIT 1];
                ub[i].AQP_Stradario__c = stradarioList[0].Id;
            }
            //SOLUZIONE BRUTTA END
        }

        //POPOLARE SEZIONE "INFO UBICAZIONE" PER TUTTE le Ubicazioni START
        List<AQP_Reparti__c> repartiList = [SELECT id, AQP_Comune__c, AQP_Latitudine_Centroide__c, AQP_Longitudine_Centroide__c FROM AQP_Reparti__c WHERE AQP_Comune__c = :listComuni];
        List<AQP_Info_Manto_Stradale__c> mantoStradaleList = [SELECT id, AQP_Comune__c FROM AQP_Info_Manto_Stradale__c WHERE AQP_Comune__c = :listComuni];

        Map<String, String> mantiStradaliMap = new Map<String, String>();
        Map<String, String> abitatiMap = new Map<String, String>();

        for (AQP_Info_Manto_Stradale__c m : mantoStradaleList) {
            String comune = (m.AQP_Comune__c).toUpperCase();
            mantiStradaliMap.put(comune, m.Id);
        }
        for (AQP_Reparti__c r : repartiList) {
            String comune = (r.AQP_Comune__c).toUpperCase();
            abitatiMap.put(comune, r.Id);
            abitatiMap.put(comune + '_LAT', r.AQP_Latitudine_Centroide__c);
            abitatiMap.put(comune + '_LONG', r.AQP_Longitudine_Centroide__c);
        }

        for (AQP_Ubicazione_Impianto__c u : ub) {
            String comune = (u.AQP_Localita__c).toUpperCase();
            u.AQP_Latitudine__c = abitatiMap.get(comune + '_LAT');
            u.AQP_Longitutine__c = abitatiMap.get(comune + '_LONG');
            u.AQP_Reparto__c = abitatiMap.get(comune);
            u.AQP_Info_Manto_Stradale__c = mantiStradaliMap.get(comune);
        }
        //POPOLARE SEZIONE "INFO UBICAZIONE" PER TUTTE le Ubicazioni END

        return ub;
    }

    @future(callout=true)
    public static void callPredisposizioneInstallo(Id cId) {
        try {
            AQP_ApexIntegrazioni.invokeWfSAPCallout(cId, 'wfSapCreaZCOC');
        } catch (exception e) {
            throw new MyException('Con OPCreate tutto bene, ma non è stato possibile chiamare con successo SAP su PredisposizioneInstal');
        }
    }

    @future(callout=true)
    public static void callConfermaData(Id cId, Id apId) {
        String result;
        Case c = [SELECT Id, CaseNumber, AQP_Ticket_ID__c, AQP_Tassonomia__c, AQP_Fase__c FROM Case WHERE Id = :cId LIMIT 1];
        AQP_Appuntamento__c ap = [SELECT Id, AQP_Stato__c, AQP_Id_Appuntamento__c, AQP_Id_Fascia__c, AQP_Data_Appuntamento_Riservato__c, AQP_Fascia_da_App_Riservato__c, AQP_Fascia_A_App_Riservato__c FROM AQP_Appuntamento__c WHERE Id = :apId LIMIT 1];
        aQP_GeoCallSchemaController.responseConfermaAppuntamento resp = new aQP_GeoCallSchemaController.responseConfermaAppuntamento();
        resp.CodiceErrore = '000000';
        try {
            resp = aQP_GestioneAppUtilityController.ConfermaAppuntamentoAQPFacile(c, ap);
        } catch (exception e) {
            throw new MyException('Con OPCreate tutto bene, ma non è stato possibile passare a Geocall l\'idTicket del CRM');
        }

        if (resp.CodiceErrore == '000000') {
            result = 'OK';
            System.debug('*********************HAI CHIAMATO CON SUCCESSO IL CONFERMA DATA******************');
            //INVIO COMUNICAZIONE PRESA APPUNTAMENTO AQP FACILE - AA - 27/09/2024
            map<string, Object> args = new Map<String, Object>();
            args.put('ContextId', cId);
            args.put('parametri', 'AQP_Appuntamento_Concordato_NA');
            AQP_ApexEngineCallable apxEng = new AQP_ApexEngineCallable();
            apxEng.invioComunicazioneSMSPEC(args);
        } else {
            result = 'KO';
            System.debug('++++++++++++++++++++++++È ESPLOSO MALE IL CONFERMA DATA++++++++++++++++++++');
        }
    }
    @future
    public static void startEngineOpCreate(Id cId, String faseNuova, String operazioneNuova) {
        try {
            Map<String, Object> ipOptions = new Map<String, Object>();
            Map<String, Object> ipInput = new Map<String, Object>();
            /*Case c = [SELECT Id, CaseNumber, AQP_Tassonomia__c, AQP_Fase__c FROM Case WHERE Id = :cId LIMIT 1];*/
            List<Task> taskList = [SELECT Id, WhatId, Status FROM Task WHERE WhatId = :cId AND Status = 'Open'];
            if (!taskList.isEmpty()) {
                for (Task t : taskList) {
                    t.Status = 'Completed';
                }
                update taskList;
            }
            ipInput.put('caseId', cId);
            ipInput.put('FaseNuova', faseNuova);
            ipInput.put('OperazioneNuova', operazioneNuova); //Operazione da stabilire nell'Operation Matrix
            ipInput.put('CanaleIngresso', 'Compartimento Front Office');
            System.debug('creaCase - AQP_Motore_CasePosizionato');
            Map<String, Object> ipOutput = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService('AQP_Motore_CasePosizionato', ipInput, ipOptions);

            //In caso di nuovo contratto invoco direttamente SAP su PredisposizioneInstallo START
            if (faseNuova == '1' && operazioneNuova == '21') {
                //callPredisposizioneInstallo(c.id);
                AQP_ApexIntegrazioni.invokeWfSAPCallout(cId, 'wfSapCreaZCOC');
            }
            //In caso di nuovo contratto invoco direttamente SAP su PredisposizioneInstallo END
        } catch (Exception e) {
            throw new MyException('Sto motore, tipo la SF71');
        }
    }

    public static void updateSP(Id spId, String tassonomia) {
        try {
            vlocity_cmt__ServicePoint__c spToUpdate = [SELECT id FROM vlocity_cmt__ServicePoint__c WHERE id = :spId];
            if (tassonomia == '100000999') {
                spToUpdate.AQP_Stato__c = 'Nuovo Contratto in corso';
            } else {
                spToUpdate.AQP_Stato__c = 'Nuovo Allaccio Figlio In Corso';
            }
            update spToUpdate;
        } catch (Exception e) {
            throw new MyException('Errore nell\'aggiornamento dell\'impianto');
        }
    }

    public static List<AQP_AreraMilestoneItem__c> createAreraMilestoneItem(List<String> milestoneToGet, String caseId) {
        try {
            List<AQP_AreraMilestoneItem__c> milestoneList = new List<AQP_AreraMilestoneItem__c>();
            List<AQP_Indicatore_Arera__c> indicatoriList = [SELECT Id, Name FROM AQP_Indicatore_Arera__c WHERE Name IN :milestoneToGet];

            for (AQP_Indicatore_Arera__c indicatore : indicatoriList) {
                AQP_AreraMilestoneItem__c temp = new AQP_AreraMilestoneItem__c();
                temp.Indicatore_Arera__c = indicatore.Id;
                temp.Case__c = caseId;
                temp.Data_Partenza__c = System.now();
                temp.Active__c = true;

                milestoneList.add(temp);
            }
            return milestoneList;
        } catch (Exception e) {
            throw new MyException('Errore durante la creazione delle milestone');
        }
    }
}