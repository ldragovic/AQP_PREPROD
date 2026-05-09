public class AQP_ApexCondizioni {
    public class RitornoCond {
        public String valore;
        public String messaggio;
        public Boolean errore;
    }

    public static RitornoCond checkIA66(String caseId) {
        RitornoCond rit = new RitornoCond();
        try {
            List<Case> cases = [
                SELECT Id, AQP_TICKET_ID__c, AQP_Processo__c, Esito__c, AQP_Sottocategoria__c, AQP_Abitato__r.AQP_Conto_Terzi_Idrico__c, AQP_Abitato__r.AQP_Conto_Terzi_Fogna__c, AQP_Abitato__r.AQP_PEC_Comunicazione_Idrico__c, AQP_Abitato__r.AQP_PEC_Comunicazione_Fogna__c, AQP_Abitato__r.AQP_Comune__c, AQP_ContrattoOriginario__r.AQP_CustomerAccount__r.AQP_Business_Partner__c, AQP_Contract__r.AQP_CustomerAccount__r.AQP_Business_Partner__c, Contact.Name, AQP_Contract__r.AQP_Numero_Contratto__c, AQP_ContrattoOriginario__r.AQP_Numero_Contratto__c, toLabel(AQP_Contract__r.AQP_Categoria_tariffa__c), AQP_Service_Point__r.vlocity_cmt__PremisesId__r.Name, AQP_Contract__r.StartDate, AQP_Contract__r.EndDate, AQP_Email_Ricontatto__c, AQP_Nuovo_Contratto__r.AQP_CustomerAccount__r.AQP_Business_Partner__c, AQP_Data_Avvio_Indicatore_IA66__c, AQP_Service_Point__r.vlocity_cmt__InstallationType__c, AQP_Service_Point__c
                FROM Case
                WHERE id = :caseId
            ];
            if (cases.size() > 0) {
                string esitoChiusura = cases[0].Esito__c;
                List<String> processiIA66EsitoWF = new List<String>{ AQP_Constants.NOME_PROCESSO_NUOVO_CONTRATTO, AQP_Constants.NOME_PROCESSO_INNOVAZIONE_PREVENTIVO, AQP_Constants.NOME_PROCESSO_INNOVAZIONE_VOLTURA };
                if ((!processiIA66EsitoWF.contains(cases[0].AQP_Processo__c) && 'Negativo'.equalsIgnoreCase(esitoChiusura)) || (processiIA66EsitoWF.contains(cases[0].AQP_Processo__c) && cases[0].AQP_Data_Avvio_Indicatore_IA66__c == null)) {
                    rit.valore = 'OK';
                    rit.messaggio = '';
                    rit.errore = false;
                    return rit;
                }
                if (!cases[0].AQP_Abitato__r.AQP_Conto_Terzi_Idrico__c) {
                    rit.valore = 'OK';
                    rit.messaggio = '';
                    rit.errore = false;
                    return rit;
                }
                List<ContentVersion> cvs = new List<ContentVersion>();
                map<string, case> mapCase = new Map<string, Case>();
                for (Case c : cases) {
                    cvs.add(AQP_Utility.createCSV(c));
                    mapCase.put(c.AQP_TICKET_ID__c, c);
                }
                EmailTemplate et = [SELECT Id, DeveloperName, Subject, Body FROM EmailTemplate WHERE DeveloperName = 'AQP_Email_IA66_Comune' LIMIT 1];
                insert cvs;
                List<string> cdId = new List<String>();
                List<string> cvId = new List<String>();
                map<string, string> caseToContentVersion = new Map<string, string>();
                for (ContentVersion cv : cvs) {
                    System.debug(cv.Title);
                    String ticketId = cv.title.split('_')[1].replaceAll('.csv', '');
                    string idCase = mapCase.get(ticketId).Id;
                    caseToContentVersion.put(idCase, cv.Id);
                    cvId.add(cv.Id);
                }
                List<ContentVersion> contentVersionList = [SELECT id, ContentDocumentId FROM ContentVersion WHERE Id = :cvId];
                for (ContentVersion cv : contentVersionList) {
                    cdId.add(cv.ContentDocumentId);
                }
                List<ContentDocument> contentDocuments = [SELECT id, Title FROM contentDocument WHERE id = :cdId];
                list<ContentDocumentLink> cdls = new List<ContentDocumentLink>();

                for (ContentDocument cdElement : contentDocuments) {
                    ContentDocumentLink cDocLink = new ContentDocumentLink();
                    cDocLink.ContentDocumentId = cdElement.Id;
                    String ticketId = cdElement.title.split('_')[1].replaceAll('.csv', '');
                    cDocLink.LinkedEntityId = mapCase.get(ticketId).Id;
                    cDocLink.ShareType = 'I'; //V - Viewer permission. C - Collaborator permission. I - Inferred permission.
                    cDocLink.Visibility = 'AllUsers'; //AllUsers, InternalUsers, SharedUsers
                    cdls.add(cDocLink);
                }
                insert cdls;
                List<AQP_Comunicazioni__c> comToIns = new List<AQP_Comunicazioni__c>();
                for (Case c : cases) {
                    AQP_Comunicazioni__c com = new AQP_Comunicazioni__c();
                    com.AQP_Oggetto_PEC__c = et.Subject;
                    com.AQP_Body__c = et.body;
                    com.RecordTypeId = AQP_Constants.COMUNICAZIONI_PEC_RECORDTYPEID;
                    //com.AQP_EmailTo__c = c.AQP_Email_Ricontatto__c;
                    string email = null;
                    if (c.AQP_Abitato__r.AQP_Conto_Terzi_Idrico__c) {
                        email = c.AQP_Abitato__r.AQP_PEC_Comunicazione_Idrico__c;
                    }
                    /*if(c.AQP_Abitato__r.AQP_Conto_Terzi_Idrico__c){
                        if(email!=null){
                            email = email + ';';
                        }
                        email = email + c.AQP_Abitato__r.AQP_PEC_Comunicazione_Fogna__c;
                    }*/
                    com.AQP_Comunicazione_IA66__c = true;
                    com.AQP_Case__c = c.Id;
                    com.AQP_Stato__c = 'Da Inviare';
                    com.AQP_EmailFrom__c = 'TBD@noreplyAQP.it';
                    com.AQP_EmailTo__c = email;
                    comToIns.add(com);
                    c.AQP_Data_Avvio_indicatore_IA66__c = Datetime.now();
                    c.AQP_Data_Chiusura_Indicatore_IA66__c = System.today();
                }
                insert comToIns;
                List<AQP_AllegatiComunicazioni__c> newAllegatiComunicazione = new List<AQP_AllegatiComunicazioni__c>();
                for (AQP_Comunicazioni__c com : comToIns) {
                    string idCV = caseToContentVersion.get(com.AQP_Case__c);
                    AQP_AllegatiComunicazioni__c ac = new AQP_AllegatiComunicazioni__c();
                    ac.AQP_Comunicazioni__c = com.Id;
                    ac.AQP_ContentVersion__c = idCV;
                    newAllegatiComunicazione.add(ac);
                }
                insert newAllegatiComunicazione;
                update cases;
                rit.valore = 'OK';
                rit.messaggio = '';
                rit.errore = false;
                return rit;
            } else {
                rit.valore = 'KO';
                rit.messaggio = 'Case non trovato.';
                rit.errore = false;
            }

            return rit;
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_ApexCondizioni', 'checkIA66', '', e.getMessage(), 'Errore Grave', 'AQP_Log_RT');
            rit.valore = 'KO';
            rit.messaggio = e.getMessage();
            rit.errore = true;

            return rit;
        }
    }

    public static RitornoCond aggiornaUbicazioneImpiantoFiglio(String caseId) {
        RitornoCond rit = new RitornoCond();
        List<AQP_Ulteriori_Dettagli__c> ultDettagliCaseFiglio = [
            SELECT id, AQP_Case__r.ParentId, AQP_Case__r.AQP_Nuovo_Allaccio_Figlio__c, AQP_Case__r.Parent.AQP_Processo__c
            FROM AQP_Ulteriori_Dettagli__c
            WHERE AQP_Case__c = :caseId
        ];
        if (!ultDettagliCaseFiglio.isEmpty()) {
            String ParentId = ultDettagliCaseFiglio[0].AQP_Case__r.ParentId;
            if (String.isNotBlank(ParentId)) {
                List<AQP_Ubicazione_Impianto__c> ubImpiantoCasePadreList = [
                    SELECT id, AQP_Ulteriori_Dettagli__r.AQP_Case__r.AQP_Service_Point__c, AQP_Ulteriori_Dettagli__r.AQP_Case__r.AQP_Service_Point__r.AQP_Longitudine__c, AQP_Ulteriori_Dettagli__r.AQP_Case__r.AQP_Service_Point__r.AQP_Latitiudine__c, AQP_Ulteriori_Dettagli__c, AQP_Tipo_Impianto__c, Impianto__c, AQP_Latitudine__c, AQP_Longitutine__c, AQP_Impianto_multiplo__c, AQP_Provincia__c, AQP_Localita__c, AQP_CAP__c, AQP_Via__c, Civico__c, Sotto_Civico__c, AQP_Via4__c, AQP_Premise__c, AQP_Info_Manto_Stradale__c, AQP_Quantita_Canne__c, AQP_Rastrelliera__c, AQP_Numero_Canne_Disponibili__c, AQP_Stradario__c, AQP_Indirizzo_Stradario_Ricercato__c, AQP_Indirizzo_Sit_Ricercato__c, AQP_Reparto__c, AQP_Localita_Abitato__c, AQP_Provincia_Reparto__c, AQP_Cap_Reparto__c, AQP_Appuntamento__c, AQP_Id_Ubicazione__c, AQP_Data_Attivazione_Allacciamento__c, AQP_Cod_Ubic_App_Fogna__c, AQP_cod_ubicazione_apparecchiatura_SAP__c, AQP_Reparto__r.Name
                    FROM AQP_Ubicazione_Impianto__c
                    WHERE AQP_Ulteriori_Dettagli__r.AQP_Case__c = :ParentId AND (AQP_Tipo_Impianto__c = :'Idrico' OR AQP_Tipo_Impianto__c = :'Integrato')
                ];

                if (!ubImpiantoCasePadreList.isEmpty()) {
                    List<AQP_Ubicazione_Impianto__c> ubImpiantoList = [
                        SELECT id, AQP_Ulteriori_Dettagli__r.AQP_Case__r.AQP_Service_Point__c, AQP_Ulteriori_Dettagli__r.AQP_Case__r.AQP_Service_Point__r.AQP_Longitudine__c, AQP_Ulteriori_Dettagli__r.AQP_Case__r.AQP_Service_Point__r.AQP_Latitiudine__c, AQP_Ulteriori_Dettagli__c, AQP_Tipo_Impianto__c, Impianto__c, AQP_Latitudine__c, AQP_Longitutine__c, AQP_Impianto_multiplo__c, AQP_Provincia__c, AQP_Localita__c, AQP_CAP__c, AQP_Via__c, Civico__c, Sotto_Civico__c, AQP_Via4__c, AQP_Premise__c, AQP_Info_Manto_Stradale__c, AQP_Quantita_Canne__c, AQP_Rastrelliera__c, AQP_Numero_Canne_Disponibili__c, AQP_Stradario__c, AQP_Indirizzo_Stradario_Ricercato__c, AQP_Indirizzo_Sit_Ricercato__c, AQP_Reparto__c, AQP_Localita_Abitato__c, AQP_Provincia_Reparto__c, AQP_Cap_Reparto__c, AQP_Appuntamento__c, AQP_Id_Ubicazione__c, AQP_Data_Attivazione_Allacciamento__c, AQP_Cod_Ubic_App_Fogna__c, AQP_cod_ubicazione_apparecchiatura_SAP__c, AQP_Reparto__r.Name
                        FROM AQP_Ubicazione_Impianto__c
                        WHERE AQP_Ulteriori_Dettagli__r.AQP_Case__c = :caseId AND (AQP_Tipo_Impianto__c = :'Idrico' OR AQP_Tipo_Impianto__c = :'Integrato')
                    ];

                    AQP_Ubicazione_Impianto__c ubAggiornato = new AQP_Ubicazione_Impianto__c();
                    ubAggiornato = ubImpiantoCasePadreList[0].clone(); //Clono i dati da ubicazione impianto padre
                    //Prendo le informazioni di lat e long dall'impianto sul case padre
                    if (ubImpiantoCasePadreList[0].AQP_Ulteriori_Dettagli__r.AQP_Case__r.AQP_Service_Point__c != null && ubImpiantoCasePadreList[0].AQP_Ulteriori_Dettagli__r.AQP_Case__r.AQP_Service_Point__r.AQP_Longitudine__c != null && ubImpiantoCasePadreList[0].AQP_Ulteriori_Dettagli__r.AQP_Case__r.AQP_Service_Point__r.AQP_Latitiudine__c != null) {
                        ubAggiornato.AQP_Latitudine__c = ubImpiantoCasePadreList[0].AQP_Ulteriori_Dettagli__r.AQP_Case__r.AQP_Service_Point__r.AQP_Latitiudine__c;
                        ubAggiornato.AQP_Longitutine__c = ubImpiantoCasePadreList[0].AQP_Ulteriori_Dettagli__r.AQP_Case__r.AQP_Service_Point__r.AQP_Longitudine__c;
                    }
                    ubAggiornato.AQP_Ulteriori_Dettagli__c = ultDettagliCaseFiglio[0].Id;
                    if (!ubImpiantoList.isEmpty()) {
                        ubAggiornato.Id = ubImpiantoList[0].Id;
                    }
                    List<AQP_Ubicazione_Impianto__c> ubList = [SELECT Id, AQP_Reparto__c, AQP_Reparto__r.Name FROM AQP_Ubicazione_Impianto__c WHERE AQP_Ulteriori_Dettagli__r.AQP_Case__c = :caseId AND RecordTypeId = :AQP_Constants.UBICAZIONE_FOGNA_RECORDTYPEID];
                    if (!ubList.isEmpty()) {
                        if (ubList[0].AQP_Reparto__c != ubAggiornato.AQP_Reparto__c) {
                            rit.valore = 'KO';
                            rit.messaggio = 'Coerenza tra abitati delle ubicazioni non rispettata: abitato ubicazione/i presente/i su allaccio figlio: ' + ubList[0].AQP_Reparto__r.Name + ', abitato da ubicazione allaccio padre: ' + ubAggiornato.AQP_Reparto__r.Name;
                            rit.errore = true;
                            return rit;
                        }
                    }
                    upsert ubAggiornato;
                    //Leghiamo un service point figlio libero al case e lo settiamo in stato nuovo allaccio figlio in corso
                    List<vlocity_cmt__ServicePoint__c> impiantiFigliList = [
                        SELECT id, AQP_Stato__c
                        FROM vlocity_cmt__ServicePoint__c
                        WHERE AQP_Impianto_Padre__c = :ubImpiantoCasePadreList[0].AQP_Ulteriori_Dettagli__r.AQP_Case__r.AQP_Service_Point__c AND AQP_Stato__c = :AQP_Constants.IMPIANTO_STATO_LIBERO
                    ];
                    if (!impiantiFigliList.isEmpty()) {
                        impiantiFigliList[0].AQP_Stato__c = AQP_Constants.IMPIANTO_STATO_NUOVO_ALLACCIO_FIGLIO_IN_CORSO;
                        update impiantiFigliList;

                        Case c = new Case();
                        c.Id = caseId;
                        c.AQP_Service_Point__c = impiantiFigliList[0].Id;
                        c.AQP_Nuovo_Allaccio_Figlio__c = true;
                        update c;

                        rit.valore = 'OK';
                        rit.messaggio = '';
                        rit.errore = false;
                        return rit;
                    } else if (String.isNotEmpty(ultDettagliCaseFiglio[0].AQP_Case__r.Parent.AQP_Processo__c) && (ultDettagliCaseFiglio[0].AQP_Case__r.Parent.AQP_Processo__c.equalsIgnoreCase(AQP_Constants.NOME_PROCESSO_NUOVO_ALLACCIO_MIGRATO) || ultDettagliCaseFiglio[0].AQP_Case__r.Parent.AQP_Processo__c.equalsIgnoreCase('Nuova Somministrazione'))) {
                        Case c = new Case();
                        c.Id = caseId;
                        c.AQP_Nuovo_Allaccio_Figlio__c = true;
                        update c;
                        rit.valore = 'OK';
                        rit.messaggio = '';
                        rit.errore = false;
                        return rit;
                    } else {
                        rit.valore = 'KO';
                        rit.messaggio = 'Impianti figli liberi non trovati';
                        rit.errore = true;
                        return rit;
                    }
                }
            }
        } else {
            rit.valore = 'KO';
            rit.messaggio = 'Ulteriori dettagli non trovato';
            rit.errore = true;
            return rit;
        }
        rit.valore = 'KO';
        rit.messaggio = 'Creazione/aggiornamento ubicazione non riuscita';
        rit.errore = true;
        return rit;
    }

    public static RitornoCond checkDomiciliazione(String caseId) {
        System.debug('checkDomiciliazione: ' + caseId);
        RitornoCond rit = new RitornoCond();
        try {
            List<Case> cases = [SELECT id, AQP_Migrato__c, Status, Esito__c FROM Case WHERE id = :caseId];
            if (cases.size() > 0) {
                if (cases[0].AQP_Migrato__c || (cases[0].Status == AQP_Constants.CASE_STATO_CHIUSO && cases[0].Esito__c == AQP_Constants.CASE_ESITO_NEGATIVO)) {
                    rit.valore = 'NO';
                    rit.messaggio = '';
                    rit.errore = false;
                    return rit;
                }
            }
            List<AQP_Ulteriori_Dettagli__c> lstUltDett = [SELECT id, AQP_Domiciliazione_bancaria__c FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c = :caseId];
            if (!lstUltDett.isEmpty()) {
                AQP_Ulteriori_Dettagli__c ultDett = lstUltDett[0];
                if (ultDett.AQP_Domiciliazione_bancaria__c != null) {
                    rit.valore = 'SI';
                    rit.messaggio = '';
                    rit.errore = false;

                    return rit;
                } else {
                    rit.valore = 'NO';
                    rit.messaggio = '';
                    rit.errore = false;

                    return rit;
                }
            }
            rit.valore = 'KO';
            rit.messaggio = 'Ulteriori Dettagli non trovato';
            rit.errore = true;

            return rit;
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_ApexCondizioni', 'checkDomiciliazione', '', e.getMessage(), 'Errore Grave', 'AQP_Log_RT');
            rit.valore = 'KO';
            rit.messaggio = e.getMessage();
            rit.errore = true;

            return rit;
        }
    }

    public static RitornoCond CreaUlterioriDettagliVuoto(String caseId) {
        RitornoCond rit = new RitornoCond();
        try {
            RitornoCond ritRastr = AQP_ApexCondizioni.gestioneRastrelliera(caseId);
            if (ritRastr.errore) {
                return ritRastr;
            }

            List<Case> caseList = [SELECT id, CaseNumber, AQP_Service_Point__c, Parent.AQP_Tassonomia__c, ParentId, AQP_Tassonomia__c FROM Case WHERE Id = :caseId];
            if (!caseList.isEmpty()) {
                Case caso = caseList[0];
                List<AQP_Tassonomia__c> tassonomia = [SELECT id, AQP_Record_Type_Ulteriori_Dettagli__c FROM AQP_Tassonomia__c WHERE Id = :caso.Parent.AQP_Tassonomia__c];
                if (tassonomia.size() > 0 && String.isNotBlank(tassonomia[0].AQP_Record_Type_Ulteriori_Dettagli__c)) {
                    Schema.RecordTypeInfo rti = Schema.SObjectType.AQP_Ulteriori_Dettagli__c.getRecordTypeInfosByDeveloperName().get(tassonomia[0].AQP_Record_Type_Ulteriori_Dettagli__c);
                    if (rti != null) {
                        AQP_Ulteriori_Dettagli__c udRecordPadre = new AQP_Ulteriori_Dettagli__c();
                        List<AQP_Ulteriori_Dettagli__c> lstUdPadre = [SELECT id, AQP_Tipo_Somministrazione__c, AQP_Desc_Tipo_Impianto__c FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c = :caso.ParentId LIMIT 1];
                        if (lstUdPadre.size() > 0) {
                            udRecordPadre = lstUdPadre[0];
                        }

                        AQP_Ulteriori_Dettagli__c udRecord = new AQP_Ulteriori_Dettagli__c();
                        List<AQP_Ulteriori_Dettagli__c> lstUdRecords = [SELECT id FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c = :caseId LIMIT 1];
                        if (lstUdRecords.size() > 0) {
                            udRecord.id = lstUdRecords[0].id;
                            // cancellare le ubicazioni create
                            List<AQP_Ubicazione_Impianto__c> lstUbic = [SELECT id FROM AQP_Ubicazione_Impianto__c WHERE AQP_Ulteriori_Dettagli__c = :lstUdRecords[0].id];
                            if (!lstUbic.isEmpty()) {
                                List<String> ubiToDelete = new List<String>();
                                for (AQP_Ubicazione_Impianto__c u : lstUbic) {
                                    u.AQP_Ulteriori_Dettagli__c = null;
                                    ubiToDelete.add(u.id);
                                }
                                update lstUbic;
                                AQP_Utility.deleteUbicazioni(ubiToDelete);
                            }
                        }
                        List<AQP_Appuntamento__c> lstEsitoAppunt = [
                            SELECT Id, AQP_TIPO_IMPIANTO__c, AQP_TIPO_ALLACCIO_DA_REALIZZARE__c, AQP_Request__c
                            FROM AQP_Appuntamento__c
                            WHERE AQP_Case__c = :caso.ParentId AND AQP_Stato__c = 'ATTIVITA CONCLUSA'
                            ORDER BY CreatedDate DESC
                            LIMIT 1
                        ];
                        udRecord.Name = caso.CaseNumber + ' - Ulteriori Dettagli';
                        udRecord.AQP_Impianto__c = '1';
                        udRecord.AQP_Tipo_Richiesta__c = 'Nuovo Contratto';
                        udRecord.AQP_Desc_Tipo_Impianto__c = lstEsitoAppunt[0].AQP_TIPO_IMPIANTO__c;
                        udRecord.AQP_Tipo_Somministrazione_Dipendente__c = AQP_Utility.getTipoSomministrazioneFromDescImpianto(udRecord.AQP_Desc_Tipo_Impianto__c); //LDRAGO 20240326
                        udRecord.AQP_Tipo_Somministrazione__c = udRecord.AQP_Tipo_Somministrazione_Dipendente__c;
                        if (!lstEsitoAppunt.isEmpty()) {
                            if (String.isNotEmpty(lstEsitoAppunt[0].AQP_TIPO_ALLACCIO_DA_REALIZZARE__c)) {
                                udRecord.AQP_Tipo_allaccio_da_realizzare_Dipend__c = lstEsitoAppunt[0].AQP_TIPO_ALLACCIO_DA_REALIZZARE__c;
                            } else if (String.isNotEmpty(udRecordPadre.AQP_Tipo_allaccio_da_realizzare__c)) {
                                udRecord.AQP_Tipo_allaccio_da_realizzare_Dipend__c = udRecordPadre.AQP_Tipo_allaccio_da_realizzare__c;
                            }
                        }
                        udRecord.AQP_Tipo_allaccio_da_realizzare__c = udRecord.AQP_Tipo_allaccio_da_realizzare_Dipend__c;
                        udRecord.AQP_Stato__c = 'Aperto';
                        udRecord.AQP_Case__c = caso.id;
                        udRecord.RecordTypeId = AQP_Constants.NUOVO_CONTRATTO_ULTERIORI_DETTAGLI_RECORDTYPEID;
                        upsert udRecord;
                        // crea ubicazioni
                        if (!lstEsitoAppunt.isEmpty() && String.isNotBlank(lstEsitoAppunt[0].AQP_Request__c)) {
                            List<AQP_Ubicazione_Impianto__c> ubicazioniNuoveList = getUbicazioniImpiantoDaEsitoAppuntamento(lstEsitoAppunt[0].AQP_Request__c);
                            if (!ubicazioniNuoveList.isEmpty()) {
                                for (AQP_Ubicazione_Impianto__c ub : ubicazioniNuoveList) {
                                    //ub.AQP_Appuntamento__c = esitoAppunt.id;
                                    ub.AQP_Ulteriori_Dettagli__c = udRecord.id;
                                }
                                insert ubicazioniNuoveList;
                            }
                        }
                        //*SMANTELLARE LOGICA RITORNI - DEVE TORNARE OK E SETTARE LO STATO DEL NUOVO CONTRATTO IN CORSO (SPOSTATO DA RASTRELLIERA);
                        vlocity_cmt__ServicePoint__c servPoint = new vlocity_cmt__ServicePoint__c();
                        servPoint.Id = caso.AQP_Service_Point__c;
                        servPoint.AQP_Stato__c = AQP_Constants.IMPIANTO_STATO_NUOVO_CONTRATTO_IN_CORSO;
                        update servPoint;

                        rit.valore = 'OK';
                        rit.messaggio = '';
                        rit.errore = false;

                        //return rit;
                        return ritRastr;
                    } else {
                        rit.valore = 'KO';
                        rit.messaggio = 'RecordType non trovato';
                        rit.errore = true;

                        return rit;
                    }
                } else {
                    rit.valore = 'KO';
                    rit.messaggio = 'Tassonomia non compilata correttamente';
                    rit.errore = true;

                    return rit;
                }
            } else {
                rit.valore = 'KO';
                rit.messaggio = 'Case ' + caseId + ' non trovato';
                rit.errore = true;

                return rit;
            }
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_ApexCondizioni', 'CreaUlterioriDettagliVuoto', '', e.getMessage(), 'Errore Grave', 'AQP_Log_RT');
            rit.valore = 'KO';
            rit.messaggio = e.getMessage();
            rit.errore = true;

            return rit;
        }
    }

    public static RitornoCond CreaUlterioriDettagliDaNuovoAllaccio(String caseId) {
        RitornoCond rit = new RitornoCond();
        Boolean isSecondoGiro = false;
        Savepoint sp = Database.setSavepoint();
        try {
            System.debug('inizio CreaUlterioriDettagliDaNuovoAllaccio');
            if (String.isNotBlank(caseId)) {
                RitornoCond ritRastr = AQP_ApexCondizioni.gestioneRastrelliera(caseId);
                if (ritRastr.errore) {
                    return ritRastr;
                }
                List<Case> caseList = [
                    SELECT id, CaseNumber, AQP_Tassonomia__c, AQP_Case_Nuovo_Allaccio__c, ParentId, AQP_Ticket_Esito_15__c, AccountId, Parent.AccountId, AQP_Case_creato_automaticamente__c, AQP_Service_Point__c
                    FROM Case
                    WHERE Id = :caseId
                    ORDER BY CreatedDate DESC
                    LIMIT 1
                ];

                Case caso = caseList[0];
                if (!caseList.isEmpty()) {
                    if (caso.ParentId != null) {
                        //*********ULTERIORI DETTAGLI */

                        //[START MOD RM 14/02/2024]  @Author:r.mauriello@almaviva.it @Description: CR Esito 15
                        String idTicketNuovoAllaccioEsitato = caso.AQP_Ticket_Esito_15__c == true ? caso.AQP_Case_Nuovo_Allaccio__c : caso.ParentId;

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
                                AQP_Ulteriori_Dettagli__c udRecord = new AQP_Ulteriori_Dettagli__c();
                                //udRecord = ultDettAllaccio.clone(false, true, false, false); 20240326 Commentato perche non devo piu prendere i dati dagli ulteriori dettagli del nuovo allaccio (parent Case)

                                //Esiste gia un ulteriori dettagli sul case di nuovo contratto - Causale Geocall o - START
                                List<AQP_Ulteriori_Dettagli__c> lstUdRecords = [SELECT id FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c = :caseId LIMIT 1];
                                if (!lstUdRecords.isEmpty()) {
                                    udRecord.id = lstUdRecords[0].id;
                                    List<AQP_Ubicazione_Impianto__c> lstUbic = [SELECT id FROM AQP_Ubicazione_Impianto__c WHERE AQP_Ulteriori_Dettagli__c = :lstUdRecords[0].id];
                                    if (!lstUbic.isEmpty()) {
                                        List<String> ubiToDelete = new List<String>();
                                        for (AQP_Ubicazione_Impianto__c u : lstUbic) {
                                            u.AQP_Ulteriori_Dettagli__c = null;
                                            ubiToDelete.add(u.id);
                                        }
                                        update lstUbic;
                                        AQP_Utility.deleteUbicazioni(ubiToDelete);
                                    }
                                    udRecord.AQP_Desc_Tipo_Impianto__c = esitoAppunt.AQP_TIPO_IMPIANTO__c != null ? esitoAppunt.AQP_TIPO_IMPIANTO__c : udRecord.AQP_Desc_Tipo_Impianto__c;
                                    udRecord.AQP_Tipo_Somministrazione_Dipendente__c = AQP_Utility.getTipoSomministrazioneFromDescImpianto(udRecord.AQP_Desc_Tipo_Impianto__c); //LDRAGO 20240326
                                    udRecord.AQP_Tipo_Somministrazione__c = udRecord.AQP_Tipo_Somministrazione_Dipendente__c;
                                    udRecord.AQP_Stato__c = 'Aperto';

                                    if (String.isNotBlank(esitoAppunt.AQP_Request__c)) {
                                        List<AQP_Ubicazione_Impianto__c> ubicazioniNuoveList = getUbicazioniImpiantoDaEsitoAppuntamento(esitoAppunt.AQP_Request__c);
                                        if (!ubicazioniNuoveList.isEmpty()) {
                                            for (AQP_Ubicazione_Impianto__c ub : ubicazioniNuoveList) {
                                                //ub.AQP_Appuntamento__c = esitoAppunt.id;
                                                ub.AQP_Ulteriori_Dettagli__c = udRecord.id;
                                            }
                                            insert ubicazioniNuoveList;
                                        }
                                    }

                                    if (!String.IsBlank(esitoAppunt.AQP_COMUNE_CATASTALE__c)) {
                                        udRecord.AQP_Comune__c = mappaComuniID.get(esitoAppunt.AQP_COMUNE_CATASTALE__c);
                                    }

                                    udRecord.AQP_Sezione_urbana__c = esitoAppunt.AQP_SEZIONE_URBANA__c != null ? esitoAppunt.AQP_SEZIONE_URBANA__c : udRecord.AQP_Sezione_urbana__c;
                                    udRecord.AQP_Foglio_di_mappa__c = esitoAppunt.AQP_FOGLIO__c != null ? esitoAppunt.AQP_FOGLIO__c : udRecord.AQP_Foglio_di_mappa__c;
                                    udRecord.AQP_Particella__c = esitoAppunt.AQP_PARTICELLA__c != null ? esitoAppunt.AQP_PARTICELLA__c : udRecord.AQP_Particella__c;
                                    udRecord.AQP_Subalterno_particella__c = esitoAppunt.AQP_SUB__c != null ? esitoAppunt.AQP_SUB__c : udRecord.AQP_Subalterno_particella__c;
                                    udRecord.AQP_Tipo_Edificio__c = esitoAppunt.AQP_TIPO_EDIFICIO__c != null ? esitoAppunt.AQP_TIPO_EDIFICIO__c : udRecord.AQP_Tipo_Edificio__c;

                                    if (!lstComplDati.isEmpty()) {
                                        AQP_Completamento_Dati__c complDati = lstComplDati[0];
                                        udRecord.AQP_Sezione_urbana__c = complDati.AQP_Sezione_Urbana__c != null ? complDati.AQP_Sezione_Urbana__c : udRecord.AQP_Sezione_urbana__c;
                                        udRecord.AQP_Foglio_di_mappa__c = complDati.AQP_Foglio__c != null ? complDati.AQP_Foglio__c : udRecord.AQP_Foglio_di_mappa__c;
                                        udRecord.AQP_Particella__c = complDati.AQP_Particella__c != null ? complDati.AQP_Particella__c : udRecord.AQP_Particella__c;
                                        udRecord.AQP_Subalterno_particella__c = complDati.AQP_Subalterno__c != null ? complDati.AQP_Subalterno__c : udRecord.AQP_Subalterno_particella__c;
                                    }
                                    udRecord.AQP_Desc_Tipo_Impianto__c = esitoAppunt.AQP_TIPO_IMPIANTO__c != null ? esitoAppunt.AQP_TIPO_IMPIANTO__c : udRecord.AQP_Desc_Tipo_Impianto__c;
                                    udRecord.AQP_Tipo_Somministrazione_Dipendente__c = AQP_Utility.getTipoSomministrazioneFromDescImpianto(udRecord.AQP_Desc_Tipo_Impianto__c); //LDRAGO 20240326
                                    udRecord.AQP_Tipo_Somministrazione__c = udRecord.AQP_Tipo_Somministrazione_Dipendente__c;

                                    update udRecord;
                                    //*SMANTELLARE LOGICA RITORNI - DEVE TORNARE OK E SETTARE LO STATO DEL NUOVO CONTRATTO IN CORSO (SPOSTATO DA RASTRELLIERA);
                                    vlocity_cmt__ServicePoint__c servPoint = new vlocity_cmt__ServicePoint__c();
                                    servPoint.Id = caso.AQP_Service_Point__c;
                                    servPoint.AQP_Stato__c = AQP_Constants.IMPIANTO_STATO_NUOVO_CONTRATTO_IN_CORSO;
                                    update servPoint;
                                    rit = condizioniReturnHandler('OK', 'Ulteriori dettagli aggiornato correttamente', false);
                                    return rit;
                                }
                                //Esiste gia un ulteriori dettagli sul case di nuovo contratto - Causale Geocall o - END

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
                                udRecord.Name = caso.CaseNumber + ' - Ulteriori Dettagli';
                                udRecord.AQP_Stato__c = caso.AQP_Case_creato_automaticamente__c ? 'Chiuso' : 'Aperto';
                                udRecord.AQP_Case__c = caso.Id;
                                udRecord.RecordTypeId = AQP_Constants.NUOVO_CONTRATTO_ULTERIORI_DETTAGLI_RECORDTYPEID;

                                // popolamento dall'esito appuntamento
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

                                /* LDRAGO 20240326 commento perchè non vanno più ereditati i consensi privacy
                                if (esitoAppunt.AQP_Societa_terzi__c != null) {
                                if (esitoAppunt.AQP_Societa_terzi__c == 'S') {
                                udRecord.AQP_Dati_Sensibili__c = true;
                                } else {
                                udRecord.AQP_Dati_Sensibili__c = false;
                                }
                                }

                                System.debug('CreaUlterioriDettagliDaNuovoAllaccio - inizio creazione record 5');
                                if (esitoAppunt.AQP_COMUNICAZIONE__c != null) {
                                if (esitoAppunt.AQP_COMUNICAZIONE__c == 'S') {
                                udRecord.AQP_Promo__c = true;
                                } else {
                                udRecord.AQP_Promo__c = false;
                                }
                                }

                                if (esitoAppunt.AQP_QUALITA__c != null) {
                                if (esitoAppunt.AQP_QUALITA__c == 'S') {
                                udRecord.AQP_Qualita__c = true;
                                } else {
                                udRecord.AQP_Qualita__c = false;
                                }
                                }*/

                                //************Completamento Dati

                                if (!lstComplDati.isEmpty()) {
                                    AQP_Completamento_Dati__c complDati = lstComplDati[0];
                                    // popolamento dal completamento dati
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

                                    /*if (complDati.AQP_Rilascio_Info__c != null) {
                                    Map<String, AQP_Rilascio_Info__mdt> mcsRilasciMap = AQP_Rilascio_Info__mdt.getAll();
                                    for (String s : mcsRilasciMap.keySet()) {
                                    if (mcsRilasciMap.get(s).AQP_RI__c == complDati.AQP_Rilascio_Info__c) {
                                    udRecord.AQP_Dati_Sensibili__c = mcsRilasciMap.get(s).AQP_Comunicazione__c == 'S' ? true : false;
                                    udRecord.AQP_Promo__c = mcsRilasciMap.get(s).AQP_Societa_terzi__c == 'S' ? true : false;
                                    udRecord.AQP_Qualita__c = mcsRilasciMap.get(s).AQP_Qualita__c == 'S' ? true : false;
                                    }
                                    }
                                    }*/
                                }
                                if (caso.AccountId != caso.Parent.AccountId && !caso.AQP_Case_creato_automaticamente__c) {
                                    udRecord.AQP_Causale_Non_disalimentabilita__c = null;
                                    udRecord.AQP_Codice_Ateco__c = null;
                                    udRecord.AQP_ComuneConcessione__c = null;
                                    udRecord.AQP_Dal_Comune__c = null;
                                    udRecord.AQP_Data_rilascio_AUA__c = null;
                                    udRecord.AQP_Data_rilascio_concessione__c = null;
                                    udRecord.AQP_Dati_Sensibili__c = 'NO';
                                    udRecord.AQP_Di_essere__c = null;
                                    udRecord.AQP_Dichiarazione_muro_del_contatore__c = null;
                                    udRecord.AQP_Essere_dal__c = null;
                                    udRecord.AQP_Immobile__c = null;
                                    udRecord.AQP_Moduli_Impegnativi_Contr_Nr__c = null;
                                    udRecord.AQP_Non_Accatastabile__c = false;
                                    udRecord.AQP_Non_Accatastato__c = false;
                                    udRecord.AQP_Non_Disalimentabile__c = null;
                                    udRecord.AQP_Nr_Autorizzazione_AUA__c = null;
                                    udRecord.AQP_Nr_Componenti_familiari__c = null;
                                    udRecord.AQP_Nr_Concessione_edilizia__c = null;
                                    udRecord.AQP_Numero_Moduli_Contrattuali__c = null;
                                    udRecord.AQP_Promo__c = 'NO';
                                    udRecord.AQP_Qualita__c = false;
                                    udRecord.AQP_Regime_IVA__c = null;
                                    udRecord.AQP_Tipo_allaccio_da_realizzare_Dipend__c = null;
                                    udRecord.AQP_Tipo_Allaccio_fogna__c = null;
                                    udRecord.AQP_Tipo_di_scarico__c = null;
                                    udRecord.AQP_Titolare__c = null;
                                    udRecord.AQP_Uso_Servizio__c = null;
                                    udRecord.AQP_Uso_Servizio_Dipendente__c = null;
                                }

                                //LDRAGO 20240926 Richiesta del BSN a Lucia durante i collaudi a Modugno START
                                if (udRecord.AQP_Tipo_fonte_idrica__c == '1' || udRecord.AQP_Tipo_fonte_idrica__c == '2' || udRecord.AQP_Tipo_fonte_idrica__c == '3' || udRecord.AQP_Tipo_fonte_idrica__c == '4') {
                                    udRecord.AQP_Disponibilita_Fonti_Idriche__c = 'Dispone';
                                } else if (udRecord.AQP_Tipo_fonte_idrica__c == '5') {
                                    udRecord.AQP_Disponibilita_Fonti_Idriche__c = 'Non Dispone';
                                } else if (udRecord.AQP_Tipo_fonte_idrica__c == null) {
                                    udRecord.AQP_Disponibilita_Fonti_Idriche__c = null;
                                }
                                //LDRAGO 20240926 Richiesta del BSN a Lucia durante i collaudi a Modugno END

                                upsert udRecord; //MOD d.basso@almaviva.it

                                //[START MOD RM 14/02/2024]  @Author:r.mauriello@almaviva.it @Description:Gestione Ub Impianto per esito 15 e tutti gli altri casi
                                if (caso.AQP_Ticket_Esito_15__c == true) {
                                    List<AQP_Appuntamento__c> esitoAppuntamentoOriginario = [
                                        SELECT Id, AQP_Titolo_di_possesso__c, AQP_Causale_Esito_Sopralluogo__c, AQP_Request__c, AQP_ALTRO_TITOLO__c, AQP_DATA_TITOLO_POSSESSO__c, AQP_Tipo_Concessione_Edilizia__c, AQP_Numero_Concessione_Edilizia__c, AQP_DATA_CONCESSIONE_EDILIZIA__c, AQP_COMUNE_CONCESSIONE_EDILIZIA__c, AQP_Fonti_idriche_alternative__c, AQP_COMPONENTI_NUCLEO__c, AQP_Proprieta_del_muro__c, AQP_NUMERO_AUTORIZZAZIONE_SCARICO__c, AQP_DATA_AUTORIZZAZIONE_SCARICO__c, AQP_COMUNE_AUTORIZZAZIONE_SCARICO__c, AQP_SEZIONE_URBANA__c, AQP_FOGLIO__c, AQP_PARTICELLA__c, AQP_SUB__c, AQP_NON_ACCATASTATO__c, AQP_Non_accatastabile__c, AQP_Tipo_allacciamento_fogna__c, AQP_TIPO_ALLACCIO_DA_REALIZZARE__c, AQP_TIPO_IMPIANTO__c, AQP_TIPO_SCARICO__c, AQP_TIPO_USO__c, AQP_N_MODULI_CONTRATTUALI__c, AQP_SETTORE_INDUSTRIALE__c, AQP_NON_DISALIMENTABILE__c, AQP_CAUSALE_NON_DISALIMENTABILITA__c, AQP_COMUNE_CATASTALE__c, AQP_CODICE_COMUNE_CATASTALE__c, AQP_TIPO_EDIFICIO__c, AQP_CLASSIFICAZIONE_FISCALE__c, AQP_Societa_terzi__c, AQP_COMUNICAZIONE__c, AQP_QUALITA__c
                                        FROM AQP_Appuntamento__c
                                        WHERE AQP_Case__c = :caso.ParentId AND AQP_Stato__c = 'ATTIVITA CONCLUSA'
                                        ORDER BY CreatedDate DESC
                                        LIMIT 1
                                    ];

                                    if (!esitoAppuntamentoOriginario.isEmpty()) {
                                        if (String.isNotBlank(esitoAppuntamentoOriginario[0].AQP_Request__c)) {
                                            List<AQP_Ubicazione_Impianto__c> ubicazioniList = getUbicazioniImpiantoDaEsitoAppuntamento(esitoAppuntamentoOriginario[0].AQP_Request__c);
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
                                        List<AQP_Ubicazione_Impianto__c> ubicazioniList = getUbicazioniImpiantoDaEsitoAppuntamento(esitoAppunt.AQP_Request__c);
                                        if (!ubicazioniList.isEmpty()) {
                                            for (AQP_Ubicazione_Impianto__c ub : ubicazioniList) {
                                                //ub.AQP_Appuntamento__c = esitoAppunt.id;
                                                ub.AQP_Ulteriori_Dettagli__c = udRecord.id;
                                            }
                                            insert ubicazioniList;
                                        }
                                        //12/02/2024 LDRAGO MOD per creare le ubicazioni impianto dall'esito dell'appuntamento END
                                    }
                                }
                            }
                            //*SMANTELLARE LOGICA RITORNI - DEVE TORNARE OK E SETTARE LO STATO DEL NUOVO CONTRATTO IN CORSO (SPOSTATO DA RASTRELLIERA);
                            vlocity_cmt__ServicePoint__c servPoint = new vlocity_cmt__ServicePoint__c();
                            servPoint.Id = caso.AQP_Service_Point__c;
                            servPoint.AQP_Stato__c = AQP_Constants.IMPIANTO_STATO_NUOVO_CONTRATTO_IN_CORSO;
                            update servPoint;
                            rit = condizioniReturnHandler('OK', 'Ulteriori dettagli ereditato correttamente', false);
                            return rit;
                        } else {
                            rit = condizioniReturnHandler('KO', 'Non è stato trovato alcun record di ulteriori dettagli da ereditare', true);
                            return rit;
                        }

                        //return rit;
                        // return ritRastr;
                    } else {
                        rit = condizioniReturnHandler('KO', 'Non è stato specificato un case di nuovo allaccio', true);
                        return rit;
                    }
                } else {
                    rit = condizioniReturnHandler('KO', 'Case ' + caseId + ' non trovato', true);
                    return rit;
                }
            } else {
                rit = condizioniReturnHandler('KO', 'Case Id non popolato', true);
                return rit;
            }
        } catch (Exception e) {
            System.debug('CreaUlterioriDettagliDaNuovoAllaccio - Errore: ' + e.getMessage());
            rit = condizioniReturnHandler('KO', e.getMessage(), true);
            Database.rollback(sp);
            AQP_ErrorLogUtility.createErrorLog('AQP_ApexCondizioni', 'CreaUlterioriDettagliDaNuovoAllaccio', '', e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            return rit;
        }
    }

    public static RitornoCond ContrattoRastrelliera(String caseId) {
        RitornoCond rit = new RitornoCond();
        Case c = [SELECT parentId FROM Case WHERE Id = :caseId LIMIT 1];
        Boolean isRastrelliera = AQP_Utility.isRastrelliera(c.ParentId);
        if (isRastrelliera) {
            rit.valore = 'SI';
            rit.messaggio = '';
            rit.errore = false;

            return rit;
        } else {
            rit.valore = 'NO';
            rit.messaggio = '';
            rit.errore = false;

            return rit;
        }
    }

    public static RitornoCond PostiLiberiRastrelliera(String caseId) {
        RitornoCond rit = new RitornoCond();
        Case c = [SELECT parentId FROM Case WHERE Id = :caseId LIMIT 1];
        Boolean postiLiberi = AQP_Utility.thereAreCanneDisponibili(c.parentId);
        if (postiLiberi) {
            rit.valore = 'SI';
            rit.messaggio = '';
            rit.errore = false;

            return rit;
        } else {
            rit.valore = 'NO';
            rit.messaggio = '';
            rit.errore = false;

            return rit;
        }
    }

    //[START MOD RM 07/03/2024]  @Author:r.mauriello@almaviva.it @Description: LOGICA RITORNI MODIFICATA - DEVE TORNARE OK E SETTARE LO STATO DEL NUOVO CONTRATTO IN CORSO
    //TODO ADEGUARE LA MATRICE DI NUOVO CONTRATTO PER I RITORNI OK/KO DEL METODO PRINCIPALE
    public static RitornoCond gestioneRastrelliera(string caseId) {
        RitornoCond rit = new RitornoCond();
        try {
            List<Case> cases = [SELECT Parent.AQP_Service_Point__c, AQP_Service_Point__c FROM Case WHERE Id = :caseId];
            if (cases.size() > 0 && cases[0].ParentId != null && cases[0].Parent.AQP_Service_Point__c != null) {
                List<vlocity_cmt__ServicePoint__c> servPointList = [
                    SELECT id, AQP_Impianto_Padre__c, AQP_Stato__c
                    FROM vlocity_cmt__ServicePoint__c
                    WHERE Id = :cases[0].Parent.AQP_Service_Point__c
                ];

                Case caso = cases[0];
                caso.AQP_Service_Point__c = caso.Parent.AQP_Service_Point__c;
                update cases;

                if (!servPointList.isEmpty() && (servPointList[0].AQP_Stato__c.equals(AQP_Constants.IMPIANTO_STATO_LIBERO) || (servPointList[0].AQP_Stato__c.equals(AQP_Constants.IMPIANTO_STATO_NUOVO_ALLACCIO_FIGLIO_IN_CORSO)))) {
                    rit = condizioniReturnHandler('OK', 'Stato impianto aggiornato correttamente', false);
                    return rit;
                } else {
                    rit = condizioniReturnHandler('KO', 'Service Point non Associato / In stato non Libero', true);
                    return rit;
                }
            }
            return rit;
        } catch (Exception ex) {
            AQP_ErrorLogUtility.createErrorLog('AQP_ApexCondizioni', 'gestioneRastrellieraRefactored', caseId, ex.getMessage(), String.valueOf(ex.getLineNumber()), 'AQP_Log_RT');
            rit = condizioniReturnHandler('KO', '', true);
            return rit;
        }
    }

    /*public static RitornoCond gestioneRastrelliera(string caseId) {
        //TODO SMANTELLARE LOGICA RITORNI - DEVE TORNARE OK E SETTARE LO STATO DEL NUOVO CONTRATTO IN CORSO
        //TODO IL LIBERO DEVE ESSERE GESTITO CON UNA VALIDAZIONE SUL NUOVO CONTRATTO
        //TODO NUOVO CONTRATTO A MANO PUO' ESSERE APERTO SOLO SU IMPIANTO PADRE
        //TODO ADEGUARE LA MATRICE DI NUOVO CONTRATTO PER I RITORNI OK/KO DEL METODO PRINCIPALE
        RitornoCond rit = new RitornoCond();
        List<Case> cases = [SELECT Parent.AQP_Service_Point__c, AQP_Service_Point__c FROM Case WHERE Id = :caseId];
        if (cases.size() > 0 && cases[0].Parent.AQP_Service_Point__c != null) {
            Case caso = cases[0];
            caso.AQP_Service_Point__c = caso.Parent.AQP_Service_Point__c;

            List<vlocity_cmt__ServicePoint__c> servPoints = [
                SELECT id, AQP_Impianto_Padre__c, AQP_Stato__c
                FROM vlocity_cmt__ServicePoint__c
                WHERE Id = :cases[0].Parent.AQP_Service_Point__c OR AQP_Impianto_Padre__c = :cases[0].Parent.AQP_Service_Point__c
            ];

            if (servPoints.size() == 0) {
                rit.valore = 'DEFAULT';
                rit.messaggio = 'Non ci sono impianti associati al case di nuovo allaccio selezionato';
                rit.errore = true;
            } else if (servPoints.size() == 1) {
                if (servPoints[0].AQP_Stato__c != AQP_Constants.IMPIANTO_STATO_LIBERO) {
                    rit.valore = 'DEFAULT';
                    rit.messaggio = 'L\' impianto selezionato non e\' libero';
                    rit.errore = true;
                } else {
                    rit.valore = 'NO';
                    rit.messaggio = '';
                    rit.errore = false;
                    vlocity_cmt__ServicePoint__c serv = servPoints[0];
                    serv.AQP_Stato__c = AQP_Constants.IMPIANTO_STATO_NUOVO_CONTRATTO_IN_CORSO;
                    update serv;
                }
            } else {
                rit.valore = 'OCCUPATO';
                rit.messaggio = '';
                rit.errore = true;
                for (vlocity_cmt__ServicePoint__c servPoint : servPoints) {
                    if (servPoint.AQP_Stato__c == AQP_Constants.IMPIANTO_STATO_LIBERO && servPoint.AQP_Impianto_Padre__c != null) {
                        rit.valore = 'LIBERO';
                        rit.errore = false;
                        vlocity_cmt__ServicePoint__c serv = servPoints[0];
                        serv.AQP_Stato__c = AQP_Constants.IMPIANTO_STATO_NUOVO_CONTRATTO_IN_CORSO;
                        update serv;
                        break;
                    }
                }
            }

            //            update caso;
        } else {
            rit.valore = 'DEFAULT';
            rit.messaggio = 'Non ci sono case associati';
            rit.errore = true;
        }

        return rit;
    }*/

    public static RitornoCond checkAccessibilita(String caseId) {
        RitornoCond rit = new RitornoCond();
        List<Case> caseList = [SELECT id, AQP_Contatore_Accessibile__c FROM Case WHERE Id = :caseId];
        if (!caseList.isEmpty()) {
            if (caseList[0].AQP_Contatore_Accessibile__c == 'Si') {
                rit.valore = 'Accessibile';
                rit.messaggio = '';
                rit.errore = false;

                return rit;
            } else {
                rit.valore = 'NonAccessibile';
                rit.messaggio = '';
                rit.errore = false;

                return rit;
            }
        }
        rit.valore = '';
        rit.messaggio = 'Contatore non trovato';
        rit.errore = true;

        return rit;
    }

    //[START MOD PP 01/12/2025] aggiunto check rateizzazione
    public static RitornoCond checkRateizzazione(String caseId) {
        RitornoCond rit = new RitornoCond();

        try {
            List<Case> cList = [SELECT Id, AQP_RateizzazioneAutomatica__c, AQP_EsitoAnalisiPDR_CodErr__c, AQP_Fatture_in_mora__c, Origin FROM Case WHERE Id = :caseId LIMIT 1];

            rit.valore = 'NonDeterminabile';
            rit.messaggio = 'Case del piano di rateizzazione non trovato';
            rit.errore = false;

            if (cList.size() > 0) {
                Case c = cList[0];
                List<Fattura__c> fatture = [SELECT Id, AQP_Tipo_PDR__c FROM Fattura__c WHERE Case__c = :c.Id AND AQP_CheckedPDR__c = TRUE];

                rit.valore = 'NonDeterminabile';
                rit.messaggio = 'Fatture del piano di rateizzazione non trovate';
                rit.errore = false;

                if (fatture.size() > 0) {
                    String codErr = c.AQP_EsitoAnalisiPDR_CodErr__c;
                    Set<String> codiciUnici = new Set<String>();
                    if (String.isNotBlank(codErr)) {
                        for (String cod : codErr.split(';')) {
                            String codTrimmed = cod?.trim();
                            if (String.isNotBlank(codTrimmed)) {
                                codiciUnici.add(codTrimmed);
                            }
                        }
                    }

                    List<AQP_ErroriSAP_AnalisPDR__mdt> listMsg = [
                        SELECT AQP_CodiceErrore__c, AQP_Origine__c, AQP_Messaggio__c, AQP_Bloccante__c
                        FROM AQP_ErroriSAP_AnalisPDR__mdt
                        WHERE AQP_Origine__c = :c.Origin AND AQP_CodiceErrore__c IN :codiciUnici AND AQP_Bloccante__c = TRUE
                        LIMIT 1
                    ];

                    //Boolean esitoPopolato = String.isNotBlank(c.AQP_EsitoAnalisiPDR_CodErr__c);
                    Boolean esitoPopolato = listMsg.size() > 0;
                    Boolean esisteAcconto = false;
                    Boolean tutteSenzaAcconto = true;
                    Boolean fattureInMora = c.AQP_Fatture_in_mora__c;

                    for (Fattura__c f : fatture) {
                        if (f.AQP_Tipo_PDR__c == 'Acconto')
                            esisteAcconto = true;
                        //check specifico per senza acconto per eventuali valorizzazioni aggiunte diverse da Acconto
                        if (f.AQP_Tipo_PDR__c != 'Senza Acconto')
                            tutteSenzaAcconto = false;
                    }

                    // STANDARD
                    if (esitoPopolato || esisteAcconto || fattureInMora) {
                        rit.valore = 'RateizzazioneStandard';
                        rit.messaggio = '';
                        rit.errore = false;
                    }
                    // AUTOMATICA
                    else if (tutteSenzaAcconto && !esitoPopolato) {
                        rit.valore = 'RateizzazioneAutomatica';
                        rit.messaggio = '';
                        rit.errore = false;
                        c.AQP_RateizzazioneAutomatica__c = true;
                        update c;
                    }
                    // NON DETERMINABILE
                    else {
                        rit.valore = 'NonDeterminabile';
                        rit.messaggio = 'Non è stato possibile determinare automaticamente il tipo di rateizzazione';
                        rit.errore = false;
                    }
                }
            }
        } catch (Exception e) {
            // KO - eventualmente si potrebbe creare log errore
            rit.valore = 'KO';
            rit.messaggio = e.getMessage();
            rit.errore = true;
        }

        return rit;
    }
    //[END MOD PP 01/12/2025] aggiunto check rateizzazione

    public static RitornoCond checkEsitoChiusuraAnticpata(String caseId) {
        RitornoCond rit = new RitornoCond();
        List<Case> caseList = [SELECT id, AQP_MAV_Scaduto__c, AQP_Preventivo_Scaduto__c FROM Case WHERE Id = :caseId];
        if (!caseList.isEmpty()) {
            if (caseList[0].AQP_MAV_Scaduto__c) {
                rit.valore = 'Mav_Fattura_Scaduta';
                rit.messaggio = '';
                rit.errore = false;
                return rit;
            }
            if (caseList[0].AQP_Preventivo_Scaduto__c) {
                rit.valore = 'PreventivoScaduto';
                rit.messaggio = '';
                rit.errore = false;
                return rit;
            }
            rit.valore = 'KO';
            rit.messaggio = 'Case presente, valore non determinato correttamente';
            rit.errore = false;
            return rit;
        }
        rit.valore = 'KO';
        rit.messaggio = 'Valore non determinato correttamente';
        rit.errore = false;
        return rit;
    }

    public static RitornoCond checkNuovoAllaccio(String caseId) {
        RitornoCond rit = new RitornoCond();
        try {
            List<AQP_Appuntamento__c> taskEsitiGeoCall = [
                SELECT Id, AQP_ImpiantoFiglio__c
                FROM AQP_Appuntamento__c
                WHERE AQP_Case__c = :caseId
                ORDER BY CreatedDate DESC
                LIMIT 1
            ];
            if (!taskEsitiGeoCall.isEmpty()) {
                if (taskEsitiGeoCall[0].AQP_ImpiantoFiglio__c) {
                    rit.valore = 'NuovoAllaccioFiglio';
                    rit.messaggio = '';
                    rit.errore = false;

                    return rit;
                } else {
                    rit.valore = 'NuovoAllaccio';
                    rit.messaggio = '';
                    rit.errore = false;

                    return rit;
                }
            }

            rit.valore = '';
            rit.messaggio = 'Esito Geocall non trovato';
            rit.errore = true;

            return rit;
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_ApexCondizioni', 'checkNuovoAllaccio', '', e.getMessage(), 'Errore Grave', 'AQP_Log_RT');
            rit.valore = '';
            rit.messaggio = e.getMessage();
            rit.errore = true;

            return rit;
        }
    }

    public static RitornoCond checkContrattoFirmato(String caseId) {
        try {
            Boolean contrattoFirmato = false;
            List<AQP_Appuntamento__c> appuntamentoCase = [SELECT id, AQP_Case__c, AQP_FirmaContratto__c FROM AQP_Appuntamento__c WHERE AQP_Case__c = :caseId AND AQP_Stato__c = 'ATTIVITA CONCLUSA' ORDER BY CreatedDate DESC LIMIT 1];
            List<AQP_Completamento_Dati__c> complDatiList = [SELECT Id, AQP_Contratto_firmato__c, AQP_Stato__c FROM AQP_Completamento_Dati__c WHERE AQP_Case__c = :caseId AND AQP_Stato__c = :AQP_Constants.COMPLETAMENTODATI_STATO_CHIUSO ORDER BY CreatedDate DESC LIMIT 1];
            if (!appuntamentoCase.isEmpty()) {
                if (appuntamentoCase[0].AQP_FirmaContratto__c.equalsIgnoreCase('SI')) {
                    contrattoFirmato = true;
                }
            }
            if (!complDatiList.isEmpty()) {
                if (complDatiList[0].AQP_Contratto_firmato__c) {
                    contrattoFirmato = true;
                }
            }
            if (contrattoFirmato) {
                return condizioniReturnHandler('OK', '', false);
            } else {
                return condizioniReturnHandler('KO', '', false);
            }
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_ApexCondizioni', 'checkContrattoFirmato', '', e.getMessage(), 'Errore Grave', 'AQP_Log_RT');
            return condizioniReturnHandler('default', '', true);
        }
    }

    public static RitornoCond controlloStatoImpianto(String caseId) {
        List<Case> caseList = [SELECT Id, AQP_Service_Point__r.vlocity_cmt__Status__c FROM Case WHERE Id = :caseId LIMIT 1];
        if (!caseList.isEmpty() && String.isNotEmpty(caseList[0].AQP_Service_Point__r.vlocity_cmt__Status__c)) {
            if (caseList[0].AQP_Service_Point__r.vlocity_cmt__Status__c.equalsIgnoreCase('00')) {
                return condizioniReturnHandler('Coerente', '', false);
            } else {
                return condizioniReturnHandler('Anomalo', '', false);
            }
        } else {
            return condizioniReturnHandler('KO', '', false);
        }
    }

    public static RitornoCond necessariaBonifica(String caseId) {
        RitornoCond rit = new RitornoCond();
        try {
            List<Case> caseList = [SELECT id, AQP_Necessaria_Bonifica_SAP__c FROM Case WHERE Id = :caseId];

            if (!caseList.isEmpty()) {
                if (caseList[0].AQP_Necessaria_Bonifica_SAP__c == true) {
                    rit.valore = 'SI';
                    rit.messaggio = '';
                    rit.errore = false;

                    return rit;
                } else {
                    rit.valore = 'NO';
                    rit.messaggio = '';
                    rit.errore = false;

                    return rit;
                }
            }
            rit.valore = '';
            rit.messaggio = 'Case non trovato';
            rit.errore = true;

            return rit;
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_ApexCondizioni', 'necessariaBonifica', '', e.getMessage(), 'Errore Grave', 'AQP_Log_RT');
            rit.valore = 'default';
            rit.messaggio = '';
            rit.errore = false;

            return rit;
        }
    }

    public static RitornoCond checkCaseCongiunto(String caseId) {
        RitornoCond rit = new RitornoCond();
        List<Case> caseList = [SELECT id, ParentId FROM Case WHERE Id = :caseId];
        if (!caseList.isEmpty()) {
            if (caseList[0].ParentId == null) {
                //*CASO CASE PADRE
                rit.valore = 'NonRiattivareCaseCongiunto';
                rit.messaggio = '';
                rit.errore = false;

                return rit;
            } else {
                //*CASO FIGLI
                List<Case> casePadreList = [SELECT Id, RecordTypeId, Status FROM Case WHERE Id = :caseList[0].ParentId];
                //NUOVO CONTRATTO IN ATTESA
                //NUOVO ALLACCIO > CREA CASE DI NUOVO CONTRATTO
                if (!casePadreList.isEmpty()) {
                    if (casePadreList[0].RecordTypeId.equals(AQP_Constants.NUOVO_CONTRATTO_RECORDTYPEID) && casePadreList[0].Status.equals(AQP_Constants.CASE_STATO_IN_ATTESA)) {
                        rit.valore = 'RiattivaCaseCongiunto';
                        rit.messaggio = '';
                        rit.errore = false;

                        return rit;
                    } /* else if (casePadreList[0].RecordTypeId.equals(AQP_Constants.NUOVO_ALLACCIO_RECORDTYPEID)) {
                        return 'CreaCase';
                    } */
                }
            }
        }
        rit.valore = 'KO';
        rit.messaggio = '';
        rit.errore = false;

        return rit;
    }

    //[START MOD RM 29/12/2023]  @Author:r.mauriello@almaviva.it @Description: Check Stato preventivo per l'avanzamento case migrato
    public static RitornoCond checkStatoPreventivo(String caseId) {
        RitornoCond rit = new RitornoCond();
        try {
            List<Case> caseList = [SELECT id, AQP_Stato_Preventivo__c, AQP_Ticket_Id__c, AQP_Nuovo_Allaccio_Figlio__c FROM Case WHERE Id = :caseId];
            if (!caseList.isEmpty()) {
                if (String.isNotBlank(caseList[0].AQP_Stato_Preventivo__c) && caseList[0].AQP_Stato_Preventivo__c.equalsIgnoreCase('ESTR')) {
                    rit = condizioniReturnHandler('ESTR', 'Preventivo in stato ESTR', false);
                } else if (String.isNotBlank(caseList[0].AQP_Stato_Preventivo__c) && caseList[0].AQP_Stato_Preventivo__c.equalsIgnoreCase('INGA')) {
                    rit = condizioniReturnHandler('INGA', 'Preventivo in stato INGA', false);
                } else {
                    //[START MOD RM 15/03/2024]  @Author:r.mauriello@almaviva.it @Description: Check Attesa Impianto Padre in corso
                    if (caseList[0].AQP_Ticket_Id__c != null) {
                        List<Info_Non_Migrata__c> infoNonMigrata = [
                            SELECT Id, AQP_Pending_on__c
                            FROM Info_Non_Migrata__c
                            WHERE AQP_CaseNumber__c = :caseList[0].AQP_Ticket_Id__c
                        ];

                        if (!infoNonMigrata.isEmpty() && String.isNotBlank(infoNonMigrata[0].AQP_Pending_on__c) && infoNonMigrata[0].AQP_Pending_on__c.equals(AQP_Constants.MIGRAZIONE_REALIZZAZIONE_IMPIANTO_PADRE)) {
                            caseList[0].AQP_Nuovo_Allaccio_Figlio__c = true;
                            update caseList;
                            rit = condizioniReturnHandler('PADRE', 'Impianto Padre in Realizzazione', false);
                            return rit;
                        }
                    }

                    rit = condizioniReturnHandler('KO', 'Stato preventivo non popolato oppure valore diverso da ESTR o INGA', false);
                }
            } else {
                rit = condizioniReturnHandler('', 'Case non trovato', true);
            }
            return rit;
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_ApexCondizioni', 'checkStatoPreventivo', '', e.getMessage(), 'Errore Grave', 'AQP_Log_RT');
            rit = condizioniReturnHandler('KO', e.getMessage(), true);
            return rit;
        }
    }
    //[END MOD RM 29/12/2023] @Author:r.mauriello@almaviva.it @Description: Check Stato preventivo per l'avanzamento case migrato

    //*[START MOD RM 18/03/2024]  @Author:r.mauriello@almaviva.it @Description:Comunicazione Rastrelliera Migrata
    public static RitornoCond checkComunicazioneRastrellieraMigrata(String caseId) {
        RitornoCond rit = new RitornoCond();
        try {
            List<Case> caseList = [SELECT id, AQP_Stato_Preventivo__c, AQP_Ticket_Id__c, AQP_Nuovo_Allaccio_Figlio__c FROM Case WHERE Id = :caseId];
            if (!caseList.isEmpty()) {
                //* SE IL TICKET E' FIGLIO NON DEVO INVIARE COMUNICAZIONE
                if (caseList[0].AQP_Nuovo_Allaccio_Figlio__c == true) {
                    return condizioniReturnHandler('FineProcesso', 'Fine Processo', false);
                }

                //*Cerco i case figli collegati
                List<Case> figliMigratiCaseList = [
                    SELECT Id
                    FROM Case
                    WHERE AQP_Migrato__c = TRUE AND AQP_Processo__c = 'NuovoAllaccioMigrato' AND Status != :AQP_Constants.CASE_STATO_CHIUSO AND AQP_Nuovo_Allaccio_Figlio__c = TRUE AND ParentId = :caseList[0].Id
                ];
                if (!figliMigratiCaseList.isEmpty()) {
                    return condizioniReturnHandler('InviaComunicazioneFigli', 'Case Figli In Attesa Trovati - Invio Comunicazione', false);
                } else {
                    return condizioniReturnHandler('FineProcesso', 'Fine Processo', false);
                }
            } else {
                rit = condizioniReturnHandler('', 'Case non trovato', true);
            }
            return rit;
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_ApexCondizioni', 'checkStatoPreventivo', '', e.getMessage(), 'Errore Grave', 'AQP_Log_RT');
            rit = condizioniReturnHandler('KO', e.getMessage(), true);
            return rit;
        }
    }

    //10/02/2024 LDRAGO: ottenere record di ubicazioni Impianto dall'esito appuntamento di geocall START
    public static List<AQP_Ubicazione_Impianto__c> getUbicazioniImpiantoDaEsitoAppuntamento(String jsonEsitoAppuntamento) {
        List<AQP_Ubicazione_Impianto__c> ubicazioniList = new List<AQP_Ubicazione_Impianto__c>();
        try {
            AQP_EsitoGeoCallWrapper parsedRequest = (AQP_EsitoGeoCallWrapper) JSON.deserialize(jsonEsitoAppuntamento, AQP_EsitoGeoCallWrapper.class);
            List<AQP_WFSap_AttivitaPreventivazione.Ubicazione_fogna> ubicazioniFogna = parsedRequest.UbicazioniFogna;

            //[START MOD RM 29/03/2024]  @Author:r.mauriello@almaviva.it @Description:BG-1003
            if (ubicazioniFogna != null && !ubicazioniFogna.isEmpty()) {
                Set<String> viaFognaList = new Set<String>();
                for (AQP_WFSap_AttivitaPreventivazione.Ubicazione_fogna ubicazioneWrapper : parsedRequest.UbicazioniFogna) {
                    viaFognaList.add(ubicazioneWrapper.via_fogna);
                }

                Set<String> comuni = new Set<String>();
                Map<String, AQP_Stradario__c> ubiStradMap = new Map<String, AQP_Stradario__c>();

                for (AQP_Stradario__c stradarioRecord : [SELECT Id, AQP_CITY_PART__c, AQP_CITYP_PART__c, AQP_ID_Codice_Tratto_Via__c, Name FROM AQP_Stradario__c WHERE AQP_ID_Codice_Tratto_Via__c IN :viaFognaList]) {
                    comuni.add(stradarioRecord.AQP_CITY_PART__c);
                    comuni.add(stradarioRecord.AQP_CITYP_PART__c);
                    ubiStradMap.put(stradarioRecord.AQP_ID_Codice_Tratto_Via__c, stradarioRecord);
                }

                Map<String, Id> mappaReparti = new Map<String, Id>();
                for (AQP_Reparti__c reparto : [SELECT Id, AQP_Comune__c FROM AQP_Reparti__c WHERE AQP_Comune__c IN :comuni]) {
                    mappaReparti.put(reparto.AQP_Comune__c, reparto.Id);
                }

                for (AQP_WFSap_AttivitaPreventivazione.Ubicazione_fogna ubicazione : ubicazioniFogna) {
                    AQP_Ubicazione_Impianto__c ubicazioneRecord = new AQP_Ubicazione_Impianto__c();

                    ubicazioneRecord.AQP_Via4__c = ubicazione.via4_fogna;
                    //ubicazioneRecord. = ubicazioniFogna.PROIEZIONE_MT_FOGNA;
                    //ubicazioneRecord. = ubicazioniFogna.FOGNA_CONSORTILE;
                    ubicazioneRecord.AQP_Fogna_Consortile_Ubicazione__c = ubicazione.fogna_consortile;
                    if (!Test.isRunningTest()) {
                        ubicazioneRecord.AQP_Stradario__c = ubiStradMap.get(ubicazione.via_fogna).Id;
                    }
                    ubicazioneRecord.AQP_Longitutine__c = ubicazione.longitudine;
                    ubicazioneRecord.AQP_Latitudine__c = ubicazione.latitudine;
                    ubicazioneRecord.AQP_Id_Ubicazione__c = ubicazione.id_ubicazione;
                    //ubicazioneRecord.AQP_Appuntamento__c = ubicazione.???;
                    ubicazioneRecord.Impianto__c = (ubicazione.da_ubicare_fogna == 'S') ? '1' : '0';
                    ubicazioneRecord.AQP_cod_ubicazione_apparecchiatura_SAP__c = ubicazione.cod_ubic_app_fogna;
                    ubicazioneRecord.Civico__c = ubicazione.civico_fogna;
                    ubicazioneRecord.Sotto_Civico__c = ubicazione.sottocivico_fogna;
                    ubicazioneRecord.AQP_Tipo_Impianto__c = 'Fognante';
                    if (!Test.isRunningTest()) {
                        String comune = ubiStradMap.get(ubicazione.via_fogna).AQP_CITYP_PART__c;
                        ubicazioneRecord.AQP_Reparto__c = mappaReparti.get(comune);
                    }

                    if (!Test.isRunningTest()) {
                        ubicazioneRecord.AQP_Via__c = ubiStradMap.get(ubicazione.via_fogna).Name;
                    }
                    ubicazioneRecord.RecordTypeId = AQP_Constants.UBICAZIONE_FOGNA_RECORDTYPEID;
                    ubicazioneRecord.AQP_Proiezione_MT_Fogna__c = ubicazione.proiezione_mt_fogna;
                    ubicazioneRecord.AQP_Fogna_Consortile_Ubicazione__c = ubicazione.fogna_consortile;
                    ubicazioneRecord.AQP_Cod_Ubic_App_Fogna__c = ubicazione.cod_ubic_app_fogna;
                    ubicazioneRecord.AQP_Id_Ubicazione__c = ubicazione.id_ubicazione;
                    //[END MOD RM 29/03/2024]  @Author:r.mauriello@almaviva.it @Description:BG-1003
                    ubicazioniList.add(ubicazioneRecord);
                }
            }
            //FORSE CREO LE FOGNE END

            //CREO L'UBICAZIONE IMPIANTO A PARTIRE DALL'ESITO APPUNTAMENTO START
            AQP_Ubicazione_Impianto__c ubicazioneAcqua = new AQP_Ubicazione_Impianto__c();
            AQP_Stradario__c stradarioRecord = new AQP_Stradario__c();
            AQP_Reparti__c repartoRecord = new AQP_Reparti__c();
            if (!Test.isRunningTest()) {
                stradarioRecord = [SELECT Id, AQP_CITY_PART__c, AQP_CITYP_PART__c, AQP_ID_Codice_Tratto_Via__c FROM AQP_Stradario__c WHERE AQP_ID_Codice_Tratto_Via__c = :parsedRequest.Appuntamento.VIA_ACQUA LIMIT 1];
                repartoRecord = [SELECT Id, AQP_Comune__c FROM AQP_Reparti__c WHERE AQP_Comune__c = :stradarioRecord.AQP_CITYP_PART__c LIMIT 1];
                List<AQP_Info_Manto_Stradale__c> infoMantList = [SELECT id FROM AQP_Info_Manto_Stradale__c WHERE AQP_Comune__c = :repartoRecord.AQP_Comune__c LIMIT 1];
                if (!infoMantList.isEmpty()) {
                    ubicazioneAcqua.AQP_Info_Manto_Stradale__c = infoMantList[0].Id;
                }
            }
            ubicazioneAcqua.AQP_Localita__c = repartoRecord.AQP_Comune__c;
            ubicazioneAcqua.AQP_Reparto__c = repartoRecord.Id;
            ubicazioneAcqua.AQP_Stradario__c = stradarioRecord.id;
            ubicazioneAcqua.AQP_Latitudine__c = parsedRequest.Appuntamento.LATITUDINE_ACQUA;
            ubicazioneAcqua.AQP_Longitutine__c = parsedRequest.Appuntamento.LONGITUDINE_ACQUA;

            ubicazioneAcqua.AQP_Tipo_Impianto__c = 'Idrico'; //Integrato, Idrico, Fognante, Tronco
            ubicazioneAcqua.AQP_Via4__c = parsedRequest.Appuntamento.VIA4_ACQUA;
            ubicazioneAcqua.Civico__c = parsedRequest.Appuntamento.CIVICO_ACQUA;
            ubicazioneAcqua.Impianto__c = parsedRequest.Appuntamento.DA_UBICARE_ACQUA; //(parsedRequest.Appuntamento.DA_UBICARE_ACQUA == 'S') ? '1' : '0';
            ubicazioneAcqua.Sotto_Civico__c = parsedRequest.Appuntamento.SOTTOCIVICO_ACQUA;
            ubicazioneAcqua.AQP_cod_ubicazione_apparecchiatura_SAP__c = parsedRequest.Appuntamento.COD_UBIC_APP;

            //ubicazioneAcqua.AQP_Via__c = parsedRequest.???;
            //ubicazioneAcqua.AQP_Numero_Canne_Disponibili__c = parsedRequest.???;
            //ubicazioneAcqua.AQP_Premise__c = parsedRequest.???;
            //ubicazioneAcqua.AQP_Provincia__c = parsedRequest.???;
            //ubicazioneAcqua.AQP_Quantita_Canne__c = parsedRequest.???;
            //ubicazioneAcqua.AQP_Rastrelliera__c = parsedRequest.???;
            //ubicazioneAcqua.AQP_Ulteriori_Dettagli__c = parsedRequest. lo lascio vuoto in questa fase, si aggiungerà dopo che il metodo avrà restituito la lista
            //ubicazioneAcqua.AQP_Impianto_multiplo__c = parsedRequest.???; //Geocall manda IMPMULTIPLO_DA_REALIZZARE e IMPMULTIPLO_DA_REALIZZARE

            //CREO L'UBICAZIONE IMPIANTO A PARTIRE DALL'ESITO APPUNTAMENTO END

            ubicazioniList.add(ubicazioneAcqua);

            System.debug('Le ubicazioni impianto signori ---> ' + ubicazioniList);
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_ApexCondizioni', 'getUbicazioniImpiantoDaEsitoAppuntamento', '', e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
        }

        return ubicazioniList;
    }
    //10/02/2024 LDRAGO: ottenere record di ubicazioni Impianto dall'esito appuntamento di geocall END

    public static RitornoCond esitoLivelloPressionePositivo(String caseId) {
        return esitoLivelloPressione(caseId, true);
    }

    public static RitornoCond esitoLivelloPressioneNegativo(String caseId) {
        return esitoLivelloPressione(caseId, false);
    }

    @testVisible
    private static RitornoCond esitoLivelloPressione(String caseId, Boolean esito) {
        System.debug('esitoLivelloPressione: ' + caseId + ' - esito: ' + esito);
        RitornoCond rit = new RitornoCond();
        try {
            List<Case> lstCase = [SELECT Id, AQP_EsitoLivelloPressione__c FROM CASE WHERE Id = :caseId LIMIT 1];
            if (lstCase.size() > 0) {
                lstCase[0].AQP_EsitoLivelloPressione__c = esito;
                update lstcase[0];

                rit.valore = 'OK';
                rit.messaggio = '';
                rit.errore = false;
            } else {
                rit.valore = 'KO';
                rit.messaggio = '';
                rit.errore = false;
            }
            return rit;
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_ApexCondizioni', 'esitoLivelloPressione', '', e.getMessage(), 'Errore Grave', 'AQP_Log_RT');
            rit.valore = 'KO';
            rit.messaggio = e.getMessage();
            rit.errore = true;

            return rit;
        }
    }

    public static RitornoCond VerbaleLettereAnomalieInLoco(String caseId) {
        return salvaTipoVerbaleContatore(caseId, 'LettereAnomalieInLoco');
    }

    public static RitornoCond VerbaleLettereAnomalieBancoProva(String caseId) {
        return salvaTipoVerbaleContatore(caseId, 'LettereAnomalieBancoProva');
    }

    public static RitornoCond VerbaleLettereRegolareF(String caseId) {
        return salvaTipoVerbaleContatore(caseId, 'LettereRegolareF');
    }

    public static RitornoCond VerbaleLettereNonRegolareF(String caseId) {
        return salvaTipoVerbaleContatore(caseId, 'LettereNonRegolareF');
    }

    @TestVisible
    private static RitornoCond salvaTipoVerbaleContatore(String caseId, String tipoVerbale) {
        System.debug('salvaTipoVerbaleContatore: ' + caseId + ' - tipoVerbale: ' + tipoVerbale);
        RitornoCond rit = new RitornoCond();
        try {
            List<Case> lstCase = [SELECT Id, AQP_Tipo_Verbale_Contatore__c FROM CASE WHERE Id = :caseId LIMIT 1];
            if (lstCase.size() > 0) {
                lstCase[0].AQP_Tipo_Verbale_Contatore__c = tipoVerbale;
                update lstcase[0];

                rit.valore = 'OK';
                rit.messaggio = '';
                rit.errore = false;
            } else {
                rit.valore = 'KO';
                rit.messaggio = '';
                rit.errore = false;
            }
            return rit;
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_ApexCondizioni', 'salvaTipoVerbaleContatore', '', e.getMessage(), 'Errore Grave', 'AQP_Log_RT');
            rit.valore = 'KO';
            rit.messaggio = e.getMessage();
            rit.errore = true;

            return rit;
        }
    }

    //[START MOD RM 15/02/2024]  @Author:r.mauriello@almaviva.it @Description: Check per Smistare Allaccio Figlio
    public static RitornoCond checkNuovoAllaccioFiglio(String caseId) {
        System.debug('checkNuovoAllaccioFiglio: ' + caseId);
        RitornoCond rit = new RitornoCond();
        try {
            List<String> valoriImpiantoMultiplo = new List<String>{ 'IDMA', 'IIMA' };
            List<Case> caseList = [SELECT Id, AQP_Nuovo_Allaccio_Figlio__c FROM Case WHERE Id = :caseId];
            if (!caseList.isEmpty()) {
                //Recupero il record di ulteriori dettagli
                List<AQP_Ulteriori_Dettagli__c> ulterioriDettagliAllaccio = [
                    SELECT Id, AQP_Desc_Tipo_Impianto__c, AQP_Case__r.ParentId, AQP_Case__r.Parent.AQP_Processo__c, AQP_Case__r.Parent.AQP_Service_Point__c
                    FROM AQP_Ulteriori_Dettagli__c
                    WHERE AQP_Case__c = :caseId
                ];
                if (!ulterioriDettagliAllaccio.isEmpty()) {
                    if (valoriImpiantoMultiplo.contains(ulterioriDettagliAllaccio[0].AQP_Desc_Tipo_Impianto__c)) {
                        rit = condizioniReturnHandler('NuovoAllaccioFiglio', 'Scenario Nuovo Allaccio Figlio', false);
                    } else {
                        //* Sto in Nuovo Allaccio Semplice
                        rit = condizioniReturnHandler('NuovoAllaccio', 'Scenario Nuovo Allaccio', false);
                    }
                }
                caseList[0].AQP_Nuovo_Allaccio_Figlio__c = false;
                update caseList[0];
            }
            return rit;
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_ApexCondizioni', 'checkNuovoAllaccioFiglio', '', e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            rit = condizioniReturnHandler('KO', e.getMessage(), true);
            return rit;
        }
    }

    //[START MOD RM 22/02/2024]  @Author:r.mauriello@almaviva.it @Description: CR BG-000799 Controllo Info Ricevute In Esito WF SAP
    public static RitornoCond controlloInfoEsitoWF(String caseId) {
        try {
            List<AQP_Checklist_Item__c> documentiConsegnatiList = [
                SELECT Id, AQP_Case__r.AQP_Numero_OdV__c, AQP_Acquisito__c
                FROM AQP_Checklist_Item__c
                WHERE AQP_Case__c = :caseId AND (AQP_Obbligatorio_per_l_esecuzione__c = 'Y' OR AQP_Obbligatorio_per_l_accettazione__c = 'Y')
            ];

            Boolean checkNumeroODV = true;
            Boolean checkDocumenti = true;
            if (!documentiConsegnatiList.isEmpty()) {
                //*CHECK ODV
                if (String.isBlank(documentiConsegnatiList[0].AQP_Case__r.AQP_Numero_OdV__c)) {
                    checkNumeroODV = false;
                }

                //*CHECK DOCUMENTI ACQUISITI
                for (AQP_Checklist_Item__c cI : documentiConsegnatiList) {
                    if (cI.AQP_Acquisito__c == false) {
                        checkDocumenti = false;
                        break;
                    }
                }

                if (checkNumeroODV == true && checkDocumenti == true) {
                    return condizioniReturnHandler('DirezioneLavori', 'I check esiti WF sono riusciti con successo', false);
                } else {
                    return condizioniReturnHandler('CEC', 'I check esiti WF non sono riusciti: Invio a CEC per completamento Dati', false);
                }
            } else {
                return condizioniReturnHandler('DirezioneLavori', 'Nessun Elemento oblligatorio Checklist Presente', false);
            }
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_ApexCondizioni', 'ControlloInfoEsitoWF', '', e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            return condizioniReturnHandler('KO', 'Ticket Non Trovato o Nessun Elemento Checklist Presente', true);
        }
    }

    public static RitornoCond checkAppuntamentoConcordato(String caseId) {
        List<AQP_Appuntamento__c> appuntamentiList = [
            SELECT Id, AQP_Concordato__c
            FROM AQP_Appuntamento__c
            WHERE AQP_Case__c = :caseId
            ORDER BY CreatedDate DESC
            LIMIT 1
        ];
        if (!appuntamentiList.isEmpty()) {
            if (String.isNotEmpty(appuntamentiList[0].AQP_Concordato__c)) {
                if (appuntamentiList[0].AQP_Concordato__c == '1') {
                    // ritorna SI
                    return condizioniReturnHandler('Concordato', '', false);
                } else if (appuntamentiList[0].AQP_Concordato__c == '0') {
                    // ritorna NO
                    return condizioniReturnHandler('NonConcordato', '', false);
                } else {
                    // non deducibile
                    return condizioniReturnHandler('default', 'Non è possibile determinare il controllo per il valore del dato', false);
                }
            } else {
                // non deducibile
                return condizioniReturnHandler('default', 'Non è possibile determinare il controllo per valore non valorizzato', false);
            }
        } else {
            // non deducibile
            return condizioniReturnHandler('default', 'Non è possibile determinare il controllo - appuntamento non trovato', false);
        }
    }

    public static RitornoCond condizioniReturnHandler(String valore, String messaggio, Boolean error) {
        RitornoCond rit = new RitornoCond();
        rit.valore = valore; //VALORE DA METTERE A MATRICE PER DIREZIONARE
        rit.messaggio = messaggio;
        rit.errore = error; // SE FALSE IL MOTORE VA AVANTI - SE TRUE VA IN GESTIONE ERRORE (DEFAULT)
        return rit;
    }

    /* START MOD 22/02/2024 Author:a.musto@almaviva.it BG-001025*/
    public static RitornoCond checkEseguitaVerificaAlBanco(String caseId) {
        System.debug('checkEseguitaVerificaAlBanco: ' + caseId);
        RitornoCond rit = new RitornoCond();
        try {
            List<AQP_Verbale_Verifica_Contatore__c> lstVerbali = [SELECT Id, AQP_Eseguita_Verifica_albanco__c FROM AQP_Verbale_Verifica_Contatore__c WHERE AQP_Case__c = :caseId];

            if (lstVerbali.isEmpty()) {
                return condizioniReturnHandler('KO', 'Verbale non trovato', true);
            }

            AQP_Verbale_Verifica_Contatore__c verb = lstVerbali[0];
            if (verb.AQP_Eseguita_Verifica_albanco__c != null) {
                return condizioniReturnHandler('ESEGUITA', '', false);
            } else {
                return condizioniReturnHandler('NON ESEGUITA', '', false);
            }
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_ApexCondizioni', 'checkEseguitaVerificaAlBanco', '', e.getMessage(), 'Errore Grave', 'AQP_Log_RT');

            return condizioniReturnHandler('KO', e.getMessage(), true);
        }
    }
    /* END MOD 22/02/2024 Author:a.musto@almaviva.it BG-001025*/

    /* START MOD 20/03/2024 Author:a.musto@almaviva.it BG-000681*/
    public static RitornoCond checkEsitoInterventoInLoco(String caseId) {
        System.debug('checkEsitoInterventoInLoco: ' + caseId);
        RitornoCond rit = new RitornoCond();
        List<Case> caseList = [SELECT Id, AQP_Processo__c, AQP_Fase__c, AQP_OrdineOperazione__c, AQP_Fase_Successiva__c, AQP_Operazione_Successiva__c FROM Case WHERE Id = :caseId];
        if (caseList.size() == 0) {
            return condizioniReturnHandler('KO', 'Case non trovato!', true);
        }

        Case c = caseList[0];
        String processo = c.AQP_Processo__c;
        String fase = c.AQP_Fase_Successiva__c;
        String operazione = c.AQP_Operazione_Successiva__c;

        try {
            List<AQP_Verbale_Verifica_Contatore__c> lstVerbali = [SELECT Id, AQP_Esito_Intervento_Inloco__c FROM AQP_Verbale_Verifica_Contatore__c WHERE AQP_Case__c = :caseId];

            if (lstVerbali.isEmpty()) {
                return condizioniReturnHandler('KO', 'Verbale non trovato', true);
            }

            AQP_Verbale_Verifica_Contatore__c verb = lstVerbali[0];
            if (verb.AQP_Esito_Intervento_Inloco__c != null && verb.AQP_Esito_Intervento_Inloco__c == '0') {
                fase = fase.split('#')[1];
                operazione = operazione.split('#')[1];
                generaMilestone(c, 'IA29PA', processo, fase, operazione);
                return condizioniReturnHandler('TRASF.VER.', '', false);
            } else {
                fase = fase.split('#')[2];
                operazione = operazione.split('#')[2];
                generaMilestone(c, 'IA29PU', processo, fase, operazione);
                return condizioniReturnHandler('NON TRASF.VER.', '', false);
            }
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_ApexCondizioni', 'checkEsitoInterventoInLoco', '', e.getMessage(), 'Errore Grave', 'AQP_Log_RT');

            return condizioniReturnHandler('KO', e.getMessage(), true);
        }
    }

    public static void generaMilestone(Case c, String nomeIA, String processo, String fase, String operazione) {
        Map<String, Object> input = new Map<String, Object>();
        Map<String, Object> output = new Map<String, Object>();
        Map<String, Object> options = new Map<String, Object>();
        input.put('CaseId', c.Id);
        input.put('Fase', fase);
        input.put('Operazione', operazione);
        input.put('Processo', processo);
        input.put('Indicatore', nomeIA);

        List<AQP_AreraMilestoneItem__c> confList = getConfigurazioniMil(input, output, options);
        if (confList.size() == 0) {
            return;
        }
        insert confList;
        return;
    }

    public static List<AQP_AreraMilestoneItem__c> getConfigurazioniMil(Map<String, Object> input, Map<String, Object> outMap, Map<String, Object> options) {
        String fase = String.valueOf(input.get('Fase'));
        String caseId = String.valueOf(input.get('CaseId'));
        String operazione = String.valueOf(input.get('Operazione'));
        String processo = String.valueOf(input.get('Processo'));
        String nomeIndicatore = String.valueOf(input.get('Indicatore'));
        System.debug('fase: ' + fase);
        System.debug('caseId: ' + caseId);
        System.debug('operazione: ' + operazione);
        System.debug('processo: ' + processo);

        List<AQP_AreraMilestoneItem__c> indicatoriAreraByCase = [
            SELECT id, Active__c, Indicatore_Arera__c, Case__c
            FROM AQP_AreraMilestoneItem__c
            WHERE Active__c = TRUE AND Case__c = :caseId
        ];

        System.debug('indicatoriAreraByCase--------' + indicatoriAreraByCase);
        List<Configurazione_Milestone__c> configMileList = new List<Configurazione_Milestone__c>();
        if (!indicatoriAreraByCase.isEmpty()) {
            Set<String> indicatoriAreraIdSet = new Set<String>();
            for (AQP_AreraMilestoneItem__c ami : indicatoriAreraByCase) {
                indicatoriAreraIdSet.add(ami.Indicatore_Arera__c);
            }

            configMileList = [
                SELECT id, Indicatore_Arera__c
                FROM Configurazione_Milestone__c
                WHERE Fase__c = :fase AND Operazione__c = :operazione AND Processo__c = :processo AND Indicatore_Arera__r.Name = :nomeIndicatore AND Indicatore_Arera__c NOT IN :indicatoriAreraIdSet
            ];
        } else {
            configMileList = [
                SELECT id, Indicatore_Arera__c
                FROM Configurazione_Milestone__c
                WHERE Fase__c = :fase AND Operazione__c = :operazione AND Processo__c = :processo AND Indicatore_Arera__r.Name = :nomeIndicatore
            ];
        }

        //        Map<String, Object> configMapVlocity = new Map<String, Object>();
        System.debug('configMileList--------' + configMileList);
        List<AQP_AreraMilestoneItem__c> listValori = new List<AQP_AreraMilestoneItem__c>();
        for (Configurazione_Milestone__c cm : configMileList) {
            AQP_AreraMilestoneItem__c temp = new AQP_AreraMilestoneItem__c();
            temp.Indicatore_Arera__c = cm.Indicatore_Arera__c;
            temp.Case__c = caseId;
            temp.Data_Partenza__c = System.now();
            temp.Active__c = true;
            listValori.add(temp);
        }

        return listValori;
    }
    /* END MOD 20/03/2024 Author:a.musto@almaviva.it BG-000681*/
    /**
     * [START MOD FI 30/05/2024-09:54]  @Author:f.irrissuto@almaviva.it @Description: BG-001346
     *
     * @param caseId
     *
     * @return
     **/
    public static RitornoCond checkGenerazioneVerbaleUltimazioneLavori(String caseId) {
        try {
            List<Case> caseList = [SELECT Id, ParentId, AQP_Scenario_Verbale_Ultimazione_Lavori__c FROM Case WHERE Id = :caseId];
            if (!caseList.isEmpty()) {
                if (caseList[0].ParentId != null) {
                    List<Case> caseAllaccioFiglioList = [SELECT Id, AQP_Processo__c, AQP_Nuovo_Allaccio_Figlio__c FROM Case WHERE Id = :caseList[0].ParentId AND AQP_Processo__c = :AQP_Constants.NOME_PROCESSO_NUOVO_ALLACCIO AND AQP_Nuovo_Allaccio_Figlio__c = TRUE AND Status = :AQP_Constants.CASE_STATO_CHIUSO];
                    if (!caseAllaccioFiglioList.isEmpty()) {
                        List<AQP_Appuntamento__c> appList = [SELECT id, AQP_STATO_APPUNTAMENTO__c, AQP_TIPO_USO__c, AQP_Contatore_Aggiuntivo__c, AQP_TIPO_IMPIANTO__c, AQP_TIPO_ALLACCIO_DA_REALIZZARE__c, AQP_Case__c, (SELECT Id, AQP_Appuntamento__c, AQP_Fogna_Consortile_Ubicazione__c FROM Ubicazione_Impianti__r) FROM AQP_Appuntamento__c WHERE AQP_Case__c = :caseList[0].ParentId AND AQP_STATO_APPUNTAMENTO__c = :AQP_Constants.APPUNTAMENTO_STATO_ATTIVITA_CONCLUSA ORDER BY CreatedDate DESC LIMIT 1];
                        if (!appList.isEmpty()) {
                            if (String.isNotEmpty(appList[0].AQP_TIPO_IMPIANTO__c)) {
                                List<AQP_Verbale_Ultimazione_Lavori__mdt> mdtVerbaleList = [SELECT Id, AQP_Tipo_Impianto__c FROM AQP_Verbale_Ultimazione_Lavori__mdt WHERE AQP_Tipo_Impianto__c = :appList[0].AQP_TIPO_IMPIANTO__c];
                                if (!mdtVerbaleList.isEmpty()) {
                                    if (appList[0].AQP_TIPO_IMPIANTO__c == 'IIMA') {
                                        List<AQP_Ubicazione_Impianto__c> ubiList = appList[0].Ubicazione_Impianti__r;
                                        if (!ubiList.isEmpty()) {
                                            String resultCheck = verificaFognaConsortile(ubiList);
                                            if (String.isNotEmpty(resultCheck)) {
                                                if (resultCheck.equalsIgnoreCase('N')) {
                                                    caseList[0].AQP_Scenario_Verbale_Ultimazione_Lavori__c = 2;
                                                } else {
                                                    // S o X
                                                    caseList[0].AQP_Scenario_Verbale_Ultimazione_Lavori__c = 1;
                                                }
                                                update caseList[0];
                                            } else {
                                                AQP_ErrorLogUtility.createErrorLogForCase('AQP_ApexCondizioni', 'checkGenerazioneVerbaleUltimazioneLavori', '', 'verificaFognaConsortile fallita - VERBALE ULTIMAZIONE LAVORI ALLACCIO IDRICO SEMPLICE non generato', 'Errore checkGenerazioneVerbaleUltimazioneLavori', caseId, 'AQP_Log_RT');
                                                return condizioniReturnHandler('NonGenerareDoc', 'verificaFognaConsortile fallita - non è possibile determinare il valore del parametro “Data Richiesta Prestazione” del verbale', false);
                                            }
                                        } else {
                                            AQP_ErrorLogUtility.createErrorLogForCase('AQP_ApexCondizioni', 'checkGenerazioneVerbaleUltimazioneLavori', '', 'Ubicazioni collegate all appuntamento non trovate nel case correlato - VERBALE ULTIMAZIONE LAVORI ALLACCIO IDRICO SEMPLICE non generato', 'Errore checkGenerazioneVerbaleUltimazioneLavori', caseId, 'AQP_Log_RT');
                                            return condizioniReturnHandler('NonGenerareDoc', 'Ubicazioni case correlato non trovate - non è possibile determinare il valore del parametro “Data Richiesta Prestazione” del verbale', false);
                                        }
                                        return condizioniReturnHandler('GeneraDoc', '', false);
                                    } else {
                                        caseList[0].AQP_Scenario_Verbale_Ultimazione_Lavori__c = 1;
                                        update caseList[0];
                                        return condizioniReturnHandler('GeneraDoc', '', false);
                                    }
                                } else {
                                    return condizioniReturnHandler('NonGenerareDoc', 'Tipo impianto non considerato per la generazione del verbale', false);
                                }
                            } else {
                                AQP_ErrorLogUtility.createErrorLogForCase('AQP_ApexCondizioni', 'checkGenerazioneVerbaleUltimazioneLavori', '', 'Non è possibile determinare il tipo impianto - VERBALE ULTIMAZIONE LAVORI ALLACCIO IDRICO SEMPLICE non generato', 'Errore checkGenerazioneVerbaleUltimazioneLavori', caseId, 'AQP_Log_RT');
                                return condizioniReturnHandler('NonGenerareDoc', 'Non è possibile determinare il tipo Impianto', false);
                            }
                        } else {
                            AQP_ErrorLogUtility.createErrorLogForCase('AQP_ApexCondizioni', 'checkGenerazioneVerbaleUltimazioneLavori', '', 'Appuntamento non trovato del case correlato - VERBALE ULTIMAZIONE LAVORI ALLACCIO IDRICO SEMPLICE non generato', 'Errore checkGenerazioneVerbaleUltimazioneLavori', caseId, 'AQP_Log_RT');
                            return condizioniReturnHandler('NonGenerareDoc', 'Appuntamento case correlato non trovato', false);
                        }
                    } else {
                        return condizioniReturnHandler('NonGenerareDoc', '', false);
                    }
                } else {
                    AQP_ErrorLogUtility.createErrorLogForCase('AQP_ApexCondizioni', 'checkGenerazioneVerbaleUltimazioneLavori', '', 'ParentId null', 'Errore checkGenerazioneVerbaleUltimazioneLavori', caseId, 'AQP_Log_RT');
                    return condizioniReturnHandler('KO', 'ParentId null', true);
                }
            } else {
                AQP_ErrorLogUtility.createErrorLogForCase('AQP_ApexCondizioni', 'checkGenerazioneVerbaleUltimazioneLavori', '', 'Case non trovato', 'Errore checkGenerazioneVerbaleUltimazioneLavori', caseId, 'AQP_Log_RT');
                return condizioniReturnHandler('KO', 'Case non trovato', true);
            }
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLogForCase('AQP_ApexCondizioni', 'checkGenerazioneVerbaleUltimazioneLavori', '', e.getMessage(), 'Errore checkGenerazioneVerbaleUltimazioneLavori', caseId, 'AQP_Log_RT');
            return condizioniReturnHandler('KO', e.getMessage(), true);
        }
    }
    /**
     * [START MOD FI 31/05/2024-10:40]
     *
     * @param ubicazioniImpList
     *
     * @return -Ritorna S se tutte le fogne hanno il campo AQP_Fogna_Consortile_Ubicazione__c S
     * -Ritorna N se almeno una delle fogne ha il campo AQP_Fogna_Consortile_Ubicazione__c N
     * -Ritorna X quando non tutte le fogne sono S e non esiste neanche una fogna N
     **/
    private static String verificaFognaConsortile(List<AQP_Ubicazione_Impianto__c> ubicazioniImpList) {
        String fognaConsortileResult;
        Integer counter_S = 0;
        for (AQP_Ubicazione_Impianto__c ubi : ubicazioniImpList) {
            if (ubi.AQP_Fogna_Consortile_Ubicazione__c != null) {
                if (ubi.AQP_Fogna_Consortile_Ubicazione__c == 'S') {
                    counter_S++;
                } else if (ubi.AQP_Fogna_Consortile_Ubicazione__c == 'N') {
                    fognaConsortileResult = 'N';
                    return fognaConsortileResult;
                }
            }
        }
        if (counter_S == ubicazioniImpList.size()) {
            fognaConsortileResult = 'S';
        } else {
            fognaConsortileResult = 'X';
        }
        return fognaConsortileResult;
    }

    /** [END MOD FI]  @Author:f.irrissuto@almaviva.it @Description: BG-001346 **/
    /**
     * [START MOD FI 17/04/2024-14:34]  @Author:f.irrissuto@almaviva.it @Description: BG-001132
     *
     * @param caseId
     *
     * @return
     **/
    public static RitornoCond checkInvioEmailAttesaDocumentazione(String caseId) {
        try {
            List<AQP_Appuntamento__c> appList = [SELECT Id, AQP_CausaleEsitoAppuntamento__c, AQP_FirmaPreventivo__c, AQP_DocVincolante__c FROM AQP_Appuntamento__c WHERE AQP_Case__c = :caseId AND AQP_Stato__c = 'ATTIVITA CONCLUSA' ORDER BY CreatedDate DESC LIMIT 1];
            if (!appList.isEmpty()) {
                if (String.isNotEmpty(appList[0].AQP_CausaleEsitoAppuntamento__c) && String.isNotEmpty(appList[0].AQP_FirmaPreventivo__c) && String.isNotEmpty(appList[0].AQP_DocVincolante__c)) {
                    if (((appList[0].AQP_CausaleEsitoAppuntamento__c == '1' || appList[0].AQP_CausaleEsitoAppuntamento__c == '6' || appList[0].AQP_CausaleEsitoAppuntamento__c == '7')) && appList[0].AQP_DocVincolante__c == 'NO') {
                        if (appList[0].AQP_FirmaPreventivo__c == 'NO') {
                            AQP_esitoAppuntamento.invioComunicazioneSMSPEC(caseId, (String) appList[0].Id, false);
                            return condizioniReturnHandler('OK', 'Invio Email - Firma Preventivo NO e Doc vincolante NO', false);
                        } else if (appList[0].AQP_FirmaPreventivo__c == 'SI') {
                            AQP_esitoAppuntamento.invioComunicazioneSMSPEC(caseId, (String) appList[0].Id, false);
                            return condizioniReturnHandler('OK', 'Invio Email - Firma Preventivo SI e Doc vincolante NO', false);
                        } else {
                            return condizioniReturnHandler('OK', 'Scenario non coinvolto nell invio della documentazione', false);
                        }
                    } else {
                        return condizioniReturnHandler('OK', 'Scenario non coinvolto nell invio della documentazione', false);
                    }
                } else {
                    return condizioniReturnHandler('OK', 'Non è possibile determinare il check per l invio della documentazione', false);
                }
            } else {
                return condizioniReturnHandler('KO', 'Appuntamento non trovato', true);
            }
        } catch (Exception e) {
            return condizioniReturnHandler('KO', e.getMessage(), true);
        }
    }
    /** [END MOD FI]  @Author:f.irrissuto@almaviva.it @Description: BG-001132 **/

    public static RitornoCond checkDisassocia(String caseId) {
        System.debug('checkEseguitaVerificaAlBanco: ' + caseId);
        RitornoCond rit = new RitornoCond();
        try {
            List<Case> cases = [SELECT Id, AQP_Testo_Tassonomia__c, Esito__c FROM case WHERE id = :caseId];
            if (cases.isEmpty()) {
                return condizioniReturnHandler('OK', 'Case non trovato - checkDisassocia non bloccante', false);
            }
            String tassonomia = String.isBlank(cases[0].AQP_Testo_Tassonomia__c) ? '' : cases[0].AQP_Testo_Tassonomia__c;
            if (cases[0].Esito__c == AQP_Constants.CASE_ESITO_NEGATIVO || tassonomia.indexOf('Assegnazione Codice Cliente') >= 0) {
                return condizioniReturnHandler('CHIUDI', '', false);
            }
            if (tassonomia.indexOf('Contestazione') >= 0) {
                return condizioniReturnHandler('OK', '', false);
            } else {
                return condizioniReturnHandler('OK', 'Nessun elemento da disassociare', false);
            }
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_ApexCondizioni', 'checkDisassocia', '', e.getMessage(), 'Errore Grave', 'AQP_Log_RT');

            return condizioniReturnHandler('KO', e.getMessage(), true);
        }
    }
}