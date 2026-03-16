/**
 * Created by Do.Migliaccio on 04/10/2023.
 */

public without sharing class AQP_VerificaIncassiController {
    //Struttura che poi ritorno al JS dopo fatto i controlli
    public class controlloDati {
        @AuraEnabled
        public Boolean esitoControllo;
        @AuraEnabled
        public String messaggio;
        @AuraEnabled
        public String variant;
        @AuraEnabled
        public String title;
    }

    @AuraEnabled
    public static controlloDati checkDataBeforeRequest(Id verificaIncassiId) {
        controlloDati cd = new controlloDati();
        cd.esitoControllo = true;
        cd.messaggio = 'Campi non compilati: ';
        Map<String, Schema.SObjectField> mfields = Schema.AQP_Verifica_Incassi__c.SObjectType.getDescribe().fields.getMap();

        AQP_Verifica_Incassi__c vri = [SELECT AQP_CaseId__r.OwnerId, AQP_CaseId__r.Status, AQP_Canale_Pagamento__c, AQP_Tipologia_Pagamento__c, AQP_Importo_Pagato__c, AQP_Data_Pagamento__c, AQP_Numero_MAV__c, AQP_Progressivo__c, AQP_Sportello__c, AQP_MAV_SAP__c, AQP_Sezione__c, AQP_CaseId__c, AQP_Status__c, AQP_Appoprovincia__c FROM AQP_Verifica_Incassi__c WHERE Id = :verificaIncassiId LIMIT 1];

        if (vri != null) {
            // 1 - Controllo ownership del case - Start
            if (UserInfo.getUserId() != vri.AQP_CaseId__r.OwnerId) {
                cd.esitoControllo = false;
                cd.messaggio = 'Non sei il titolare del caso.';
                cd.variant = 'error';
                cd.title = 'Errore Verifica Incasso';
                return cd;
            }
            // 1 - Controllo ownership del case - End
            // 2 - Controllo Stato Case: Se chiuso non puoi re-inviare - Start
            if (vri.AQP_CaseId__r.Status == AQP_Constants.CASE_STATO_CHIUSO) {
                cd.esitoControllo = false;
                cd.messaggio = 'Caso in stato Chiuso.';
                cd.variant = 'error';
                cd.title = 'Errore Verifica Incasso';
                return cd;
            }
            // 2 - Controllo Stato Case: Se chiuso non puoi re-inviare - End
            // 3 - Controllo Stato VerificaIncassi: Se chiuso non puoi re-inviare - Start
            if (vri.AQP_Status__c == AQP_Constants.VERIFICA_INCASSO_STATO_CHIUSO) {
                cd.esitoControllo = false;
                cd.messaggio = 'Verifica Incassi in stato Chiuso.';
                cd.variant = 'error';
                cd.title = 'Errore Verifica Incasso';
                return cd;
            }
            // 3 - Controllo Stato Case: Se chiuso non puoi re-inviare - End

            // 4 - Controllo sulla presenza dei dati necessari - Start
            // 4.1 - Controlliamo l'obbligatorietà dei campi in caso di Bollettino Postale - Start
            if (vri.AQP_Canale_Pagamento__c != null && vri.AQP_Canale_Pagamento__c.equalsIgnoreCase('Bollettino Postale')) {
                Boolean checkError = false;
                if (vri.AQP_Progressivo__c == null) {
                    cd.esitoControllo = false;
                    cd.messaggio = cd.messaggio + mfields.get('AQP_Progressivo__c').getDescribe().getLabel() + ', ';
                    checkError = true;
                }
                if (vri.AQP_Sportello__c == null) {
                    cd.esitoControllo = false;
                    cd.messaggio = cd.messaggio + mfields.get('AQP_Sportello__c').getDescribe().getLabel() + ', ';
                    checkError = true;
                }
                if (vri.AQP_Sezione__c == null) {
                    cd.esitoControllo = false;
                    cd.messaggio = cd.messaggio + mfields.get('AQP_Sezione__c').getDescribe().getLabel() + ', ';
                    checkError = true;
                }
                /*if (vri.AQP_Appoprovincia__c == null) {
                    cd.esitoControllo = false;
                    cd.messaggio = cd.messaggio + mfields.get('AQP_Appoprovincia__c').getDescribe().getLabel() + ', ';
                    checkError = true;
                }*/

                if (checkError) {
                    cd.variant = 'error';
                    cd.title = 'Errore Verifica Incasso';
                    cd.messaggio = cd.messaggio.removeEnd(', ');
                    return cd;
                }
            }
            // 4.1 - Controlliamo l'obbligatorietà dei campi in caso di Bollettino Postale - End
            // 4.2 - Controlliamo l'obbligatorietà dei campi in caso di MAV - Start
            if (vri.AQP_Canale_Pagamento__c != null && vri.AQP_Canale_Pagamento__c.equalsIgnoreCase('MAV')) {
                Boolean checkError = false;
                if (vri.AQP_MAV_SAP__c == null) {
                    cd.esitoControllo = false;
                    cd.messaggio = cd.messaggio + mfields.get('AQP_MAV_SAP__c').getDescribe().getLabel() + ', ';
                    checkError = true;
                }
                if (checkError) {
                    cd.variant = 'error';
                    cd.title = 'Errore Verifica Incasso';
                    cd.messaggio = cd.messaggio.removeEnd(', ');
                    return cd;
                }
            }

            if (vri.AQP_Canale_Pagamento__c != null && vri.AQP_Canale_Pagamento__c.equalsIgnoreCase('MAV') && vri.AQP_Sezione__c != null) {
                Boolean checkError = false;
                /*if (vri.AQP_Appoprovincia__c == null) {
                    cd.esitoControllo = false;
                    cd.messaggio = cd.messaggio + mfields.get('AQP_Appoprovincia__c').getDescribe().getLabel() + ', ';
                    checkError = true;
                }*/
                if (vri.AQP_Sportello__c == null) {
                    cd.esitoControllo = false;
                    cd.messaggio = cd.messaggio + mfields.get('AQP_Sportello__c').getDescribe().getLabel() + ', ';
                    checkError = true;
                }
                if (checkError) {
                    cd.variant = 'error';
                    cd.title = 'Errore Verifica Incasso';
                    cd.messaggio = cd.messaggio.removeEnd(', ');
                    return cd;
                }
            }
            // 4.2 - Controlliamo l'obbligatorietà dei campi in caso di MAV - End
            // 4.3 - Controlliamo esistenza di Fatture legate al case - Start
            //Se non esiste alcun record di Fattura, aggiornare il case con Esito Parzialmente Verificato.
            Boolean existFattura = checkEsistenzaFattura(vri.AQP_CaseId__c);
            if (!existFattura) {
                cd.esitoControllo = false;
                cd.messaggio = 'Fattura Mancante, Esito Parzialmente Verificato';
                cd.variant = 'warning';
                cd.title = 'Errore Verifica Incasso';
                vri.AQP_Verifica_Incasso__c = AQP_Constants.VERIFICA_INCASSO_PARZIALMENTE_VERIFICATO;
                try {
                    update vri;
                } catch (Exception e) {
                    cd.variant = 'error';
                    cd.title = 'Errore Verifica Incasso';
                    cd.messaggio = 'Errore aggiornamento record: ' + e.getMessage();
                    return cd;
                }
                return cd;
            }
            // 4.3 - Controlliamo esistenza di Fatture legate al case - End
            // 4 - Controllo sulla presenza dei dati necessari - End
        }
        // Ritorno esito e messaggio a FrontEnd - Dove poi viene lanciato il metodo che fa la chiamata BAPI
        if (cd.esitoControllo == true) {
            cd.messaggio = 'Tutti i campi sono compilati';
            cd.variant = 'success';
            cd.title = 'Successo';
        }

        return cd;
    }
    //Tutti questi dati che si ottengono dopo la manipolazione dei dati, vanno poi salvati in appositi campi tecnici del record.
    //Dopo controllato i valori -> deve partire anche la funzione per il calcolo del codice di pagamento "Equitalia_codpagamento"
    public static String calcoloCodicePagamento(AQP_Verifica_Incassi__c vri) {
        //CodicePagamento = DataPagamento (trasformata in data Giuliana)+Sportello+Sezione+Progressivo.
        String dataGiuliana = dateToJulian(vri.AQP_Data_Pagamento__c);
        String appoAnno = getAppoAnno(vri.AQP_Data_Pagamento__c);
        String sportello = vri.AQP_Sportello__c != null ? vri.AQP_Sportello__c : '0';
        String sezione = vri.AQP_Sezione__c != null ? vri.AQP_Sezione__c : '0';
        String progressivo = vri.AQP_Progressivo__c != null ? vri.AQP_Progressivo__c : '0';
        /* START MOD 19/12/2023 Author:a.musto@almaviva.it BUGFIX */
        //String codicePagamento = String.valueOf(Integer.valueOf(dataGiuliana)) + sportello + sezione + progressivo;
        String codicePagamento = appoAnno + dataGiuliana + '0' + sportello + sezione + progressivo;
        /* END MOD 19/12/2023 Author:a.musto@almaviva.it */
        return codicePagamento;
    }

    /* START MOD 19/12/2023 Author:a.musto@almaviva.it BUGFIX => Anche se sul documento c'è scritto la data in juliana in realtà loro
     * vogliono il giorno nell'anno ad es: 29-09-2023 sarebbe il 272-esimo giorno dell'anno
     * */
    /*public static Decimal dateToJulian(Date dataInput){
     */ /*La data in formato giuliano può essere ottenuta partendo da un DateTime o da un Date.
     * se il tipo di partenza è datetime va calcolto anche il 'punto del giorno' ma nel nostro caso non è necessario
     * dato che il tipo di DataPagamento è Date.
     * */ /*
        //Datetime data = (DateTime) dataInput;   //aaaa-mm-dd 00:00:00
        Date data = dataInput;
        Integer anno = data.year();
        Integer mese = data.month();
        Integer giorno  = data.day();

        if(mese == 1 || mese == 2){
            anno = anno-1;
            mese = mese+12;
        }
        Integer a = Integer.valueOf(anno/100);
        Integer b = 2 - a +  Integer.valueOf(a/4);
        Integer c = Integer.valueOf(365.25*anno);
        Integer d = Integer.valueOf(30.6001 * ( mese + 1 ));

        Decimal dataGiuliana =(Decimal) b + c + d + giorno + 1720994.50;        //TODO -> il codicePagamento può avere valori decimali?
        return dataGiuliana;
    }*/
    public static String dateToJulian(Date dataInput) {
        String dateStr = String.valueOf(dataInput.dayOfYear());
        if (dateStr.length() == 1) {
            dateStr = '00' + dateStr;
        } else if (dateStr.length() == 2) {
            dateStr = '0' + dateStr;
        }
        return dateStr;
    }

    public static String getAppoAnno(Date dataInput) {
        String dateStr = String.valueOf(dataInput.year());

        return dateStr.right(1);
    }

    /* END MOD 19/12/2023 Author:a.musto@almaviva.it */

    private static Boolean checkEsistenzaFattura(Id viCaseId) {
        //Metodo per controllare se esiste la fattura legata al case.
        //Cerco i record di fatture che hanno come caseId quello usato dal record in ingresso.
        Boolean checkFattura = false;
        List<Fattura__c> fattureDBList = new List<Fattura__c>();
        fattureDBList = [SELECT Id, Case__c, Case__r.CaseNumber, AQP_Numero_Fattura__c FROM Fattura__c WHERE Case__c = :viCaseId LIMIT 1];
        System.debug('fattureDBList: ' + fattureDBList);

        if (!fattureDBList.isEmpty()) {
            //Allora esiste almeno una Fattura legata a questo case => ritorna true
            checkFattura = true;
        }
        return checkFattura;
    }

    /* START MOD 09/10/2023 Author:a.musto@almaviva.it */
    @AuraEnabled
    public static verificaIncassoResponse sendVerificaIncassi(String recordId, Boolean isBatch) {
        AQP_Verifica_Incassi__c record = [SELECT AQP_Importo_Pagato__c, AQP_Data_Pagamento__c, AQP_Convertito__c, AQP_Canale_Pagamento__c, AQP_ID_Richiesta__c, AQP_Lotto__c, AQP_MAV_SAP__c, AQP_Codice_di_Pagamento__c, AQP_Appoprovincia__c, AQP_Apposportello__c, AQP_Progressivo__c, AQP_Sportello__c, AQP_Sezione__c, AQP_Numero_Fattura__c, AQP_Divisa__c FROM AQP_Verifica_Incassi__c WHERE Id = :recordId LIMIT 1];

        String canalePagamento = record.AQP_Canale_Pagamento__c;
        String zTmpAppoDataIniBapi = String.valueOf(record.AQP_Data_Pagamento__c.addDays(-10));
        String zTmpAppoDataFineBapi = String.valueOf(record.AQP_Data_Pagamento__c.addDays(15));
        String codicePagamento = '';

        AQP_Integrazioni__c integrazione = AQP_Integrazioni__c.getValues('AQP_verificaIncassi');
        String endpointCS = integrazione.AQP_Path__c;
        String clientId = integrazione.AQP_Client_Id__c;
        String clientSecret = integrazione.AQP_Client_Secret__c;
        String methodReq = integrazione.AQP_Method__c;

        Http h = new Http();
        HttpRequest req = new HttpRequest();

        //String endpoint = 'https://4d147013-49ac-442a-8028-885408900592.mock.pstmn.io/verificaIncassi';
        String endpoint = endpointCS + '/api/Z_BAPI_VERIFICA_INCASSO';
        req.setEndpoint(endpoint);

        req.setHeader('Content-Type', 'application/json');
        req.setHeader('client_id', clientId);
        req.setHeader('client_secret', clientSecret);
        req.setMethod(methodReq);
        req.setTimeout(60000);
        System.debug('Endpoint: ' + req.getEndpoint());

        //Creo la Request Body
        verificaIncassoBody reqBody = new verificaIncassoBody();
        reqBody.I_DIVISA = record.AQP_Divisa__c;
        reqBody.I_IMPORTO = record.AQP_Importo_Pagato__c;
        reqBody.I_DADATA = zTmpAppoDataIniBapi.replace('-', '');
        reqBody.I_ADATA = zTmpAppoDataFineBapi.replace('-', '');
        reqBody.I_LOTTO = '';
        reqBody.I_ID_BOLLETTINO = 0;
        reqBody.I_MAV = 0;
        reqBody.I_PROVINCIA = 0;
        reqBody.I_UFFICIO = 0;

        //IF Bonifico/Assegno/Bollettino Postale/MAV
        if (canalePagamento == 'Bonifico' || canalePagamento == 'Assegno' || canalePagamento == 'Bollettino Postale' || (canalePagamento == 'MAV' && record.AQP_Sezione__c != null)) {
            reqBody.I_LOTTO = String.isNotBlank(record.AQP_Lotto__c) ? record.AQP_Lotto__c : '';
        }

        //IF MAV
        if (canalePagamento == 'MAV') {
            reqBody.I_MAV = Integer.valueOf(record.AQP_MAV_SAP__c);
        }

        //IF Bollettino Postale
        //Codice Pagamento
        //DataPagamento (trasformata in data Giuliana)+Sportello+Sezione+Progressivo
        if (canalePagamento == 'Bollettino Postale') {
            codicePagamento = calcoloCodicePagamento(record);
            reqBody.I_ID_BOLLETTINO = Long.valueOf(codicePagamento);
        }

        //IF Bollettino Postale/MAV
        if (canalePagamento == 'Bollettino Postale' || (canalePagamento == 'MAV' && record.AQP_Sezione__c != null)) {
            if (String.isNotEmpty(record.AQP_Sportello__c) && record.AQP_Sportello__c.length() == 5) {
                reqBody.I_PROVINCIA = Integer.valueOf(record.AQP_Sportello__c.left(2));
                reqBody.I_UFFICIO = Integer.valueOf(record.AQP_Sportello__c.right(3));
            }
        }

        reqBody.I_DIVISA = reqBody.I_DIVISA == '0' ? 'EUR' : 'Lira';

        req.setBody(JSON.serialize(reqBody));
        System.debug('Request: ' + req.getBody());

        HttpResponse res = h.send(req);
        System.debug(res.getStatusCode());
        System.debug(res.getStatus());
        System.debug(res.getBody());

        if (res.getStatusCode() >= 200 && res.getStatusCode() <= 299) {
            System.debug('OK Result: ' + res.getBody());
            verificaIncassoResponse verResponse = (verificaIncassoResponse) JSON.deserialize(res.getBody(), verificaIncassoResponse.class);
            verResponse.codicePagamento = codicePagamento;
            System.debug(verResponse);

            if (!isBatch) {
                updateRecordVeri(recordId, verResponse, req.getBody());
            }

            return verResponse;
        } else {
            System.debug('KO Result: ' + res.getBody());
            Id jobID = System.enqueueJob(new AQP_LogQueueable('AQP_VerificaIncassiController', 'sendVerificaIncassi', 'recordId => ' + recordId, res.getBody(), String.valueOf(res.getStatusCode()), 'AQP_Integration_Log'));
            verificaIncassoResponse verResponse = new verificaIncassoResponse();
            verResponse.MESSAGE = 'Error';
            return verResponse;
        }
    }

    public class verificaIncassoBody {
        public String I_DIVISA;
        public Decimal I_IMPORTO;
        public String I_DADATA;
        public String I_ADATA;
        public String I_LOTTO;
        public Integer I_MAV;
        public Long I_ID_BOLLETTINO;
        public Integer I_PROVINCIA;
        public Integer I_UFFICIO;
    }

    public class verificaIncassoResponse {
        @AuraEnabled
        public String MESSAGE;
        @AuraEnabled
        public List<responseStructure> T_OUTPUT;
        @AuraEnabled
        public String codicePagamento;
    }

    public class responseStructure {
        @AuraEnabled
        public String GPART;
        @AuraEnabled
        public String VKONT;
        @AuraEnabled
        public String KEYZ1;
        @AuraEnabled
        public Integer POSZA;
        @AuraEnabled
        public String XBLNR;
        @AuraEnabled
        public String AUGBL;
    }

    @AuraEnabled
    public static void updateRecordVeri(String recordId, verificaIncassoResponse verResp, String verReq) {
        AQP_Verifica_Incassi__c verToRet = new AQP_Verifica_Incassi__c();
        AQP_Verifica_Incassi__c vi = [SELECT AQP_Numero_Fattura__c, AQP_CaseId__c, AQP_CaseId__r.CaseNumber FROM AQP_Verifica_Incassi__c WHERE Id = :recordId LIMIT 1];

        String esitoVI = '';
        String stato = '';
        String viCaseId = vi.AQP_CaseId__c;

        List<Fattura__c> fattureList = [SELECT Id, Case__c, Case__r.CaseNumber, AQP_Numero_Fattura__c FROM Fattura__c WHERE Case__c = :viCaseId];

        List<String> numFattList = new List<String>();
        Map<String, String> mapFatt = new Map<String, String>();

        for (Fattura__c f : fattureList) {
            mapFatt.put(f.AQP_Numero_Fattura__c.toUpperCase(), 'no');
            numFattList.add(f.AQP_Numero_Fattura__c.toUpperCase());
        }

        if (verResp.MESSAGE.equalsIgnoreCase('KO')) {
            Id jobID = System.enqueueJob(new AQP_LogQueueable('AQP_VerificaIncassiController', 'updateRecordVeri', 'recordId => ' + recordId + '; verReq => ' + verReq + '; verResp => ' + String.valueOf(verResp), verResp.MESSAGE, '', 'AQP_Integration_Log'));
            esitoVI = 'Negativo';
            stato = 'Aperto';
            //sendEmailKO(vi.AQP_CaseId__r.CaseNumber);
        } else if (verResp.T_OUTPUT.size() == 0) {
            esitoVI = 'Negativo';
            stato = 'Aperto';
            //sendEmailKO(vi.AQP_CaseId__r.CaseNumber);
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
                /* START MOD 11/01/2024 Author:a.musto@almaviva.it CR => BG-000644*/
                updateRelatedCase(viCaseId);
                /* END MOD 11/01/2024 Author:a.musto@almaviva.it CR => BG-000644*/
                esitoVI = 'Positivo';
                stato = 'Chiuso';
            }
        }

        verToRet.Id = recordId;
        verToRet.AQP_Verifica_Incasso__c = esitoVI;
        verToRet.AQP_Codice_di_Pagamento__c = verResp.codicePagamento;
        verToRet.AQP_Status__c = stato;

        update verToRet;
    }

    public static void sendEmailKO(String caseNumber) {
        List<ServiceResourceSkill> srsList = [SELECT Id, ServiceResourceId, ServiceResource.RelatedRecord.Email, SkillId, SkillLevel, EffectiveStartDate, EffectiveEndDate FROM ServiceResourceSkill WHERE Skill.MasterLabel = 'GRUPPO_AQP_BILCO'];

        if (srsList.size() == 0) {
            return;
        }

        List<String> emailList = new List<String>();
        for (ServiceResourceSkill srs : srsList) {
            emailList.add(srs.ServiceResource.RelatedRecord.Email);
        }

        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setToAddresses(emailList);
        String orgWideEmailAddressId = [SELECT Id, DisplayName FROM OrgWideEmailAddress WHERE DisplayName = 'aqp.it' LIMIT 1]?.Id;
        mail.setOrgWideEmailAddressId(orgWideEmailAddressId);
        mail.setSubject('Esito Verifica Incassi: ' + caseNumber);

        mail.setHtmlBody('"Il Job per la Verifica degli incassi ha individuato il ticket:"' + caseNumber + '" con Incasso Non Verificato!"');

        if (!Test.isRunningTest()) {
            Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{ mail });
        }
    }

    public static void sendEmailOK(String caseNumber) {
        List<ServiceResourceSkill> srsList = [SELECT Id, ServiceResourceId, ServiceResource.RelatedRecord.Email, SkillId, SkillLevel, EffectiveStartDate, EffectiveEndDate FROM ServiceResourceSkill WHERE Skill.MasterLabel = 'GRUPPO_AQP_BILCO'];

        if (srsList.size() == 0) {
            return;
        }

        List<String> emailList = new List<String>();
        for (ServiceResourceSkill srs : srsList) {
            emailList.add(srs.ServiceResource.RelatedRecord.Email);
        }

        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setToAddresses(emailList);
        String orgWideEmailAddressId = [SELECT Id, DisplayName FROM OrgWideEmailAddress WHERE DisplayName = 'aqp.it' LIMIT 1]?.Id;
        mail.setOrgWideEmailAddressId(orgWideEmailAddressId);
        mail.setSubject('Esito Verifica Incassi: ' + caseNumber);

        mail.setHtmlBody('"La Verifica degli incassi per il ticket:"' + caseNumber + '" è stato chiuso con esito Positivo!"');

        if (!Test.isRunningTest()) {
            Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{ mail });
        }
    }

    public static void sendEmail15days(String caseNumber) {
        List<ServiceResourceSkill> srsList = [SELECT Id, ServiceResourceId, ServiceResource.RelatedRecord.Email, SkillId, SkillLevel, ServiceResource.RelatedRecordId, EffectiveStartDate, EffectiveEndDate FROM ServiceResourceSkill WHERE Skill.MasterLabel = 'GRUPPO_AQP_BILCO' AND ServiceResource.RelatedRecord.IsActive = TRUE];

        if (srsList.size() == 0) {
            return;
        }
        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
        List<String> emailList = new List<String>();
        for (ServiceResourceSkill srs : srsList) {
            emailList.add(srs.ServiceResource.RelatedRecord.Email);
        }

        for (ServiceResourceSkill srs : srsList) {
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setTargetObjectId(srs.ServiceResource.RelatedRecordId);
            String orgWideEmailAddressId = [SELECT Id, DisplayName FROM OrgWideEmailAddress WHERE DisplayName = 'aqp.it' LIMIT 1]?.Id;
            mail.setOrgWideEmailAddressId(orgWideEmailAddressId);
            mail.setSubject('Esito Verifica Incassi: ' + caseNumber);
            mail.setSaveAsActivity(false);
            mail.setHtmlBody('"Il Caso:"' + caseNumber + '" può essere lavorato da un operatore in quanto sono trascorsi 15 giorni dalla data di pagamento."');
            emails.add(mail);
        }

        if (!Test.isRunningTest()) {
            Messaging.sendEmail(emails);
        }
    }

    /* END MOD 09/10/2023 Author:a.musto@almaviva.it */

    /* START MOD 11/01/2024 Author:a.musto@almaviva.it CR => BG-000644*/
    @Future
    public static void updateRelatedCase(String caseId) {
        Case c = new Case();
        c.Id = caseId;
        c.AQP_TechSkip__c = true;
        c.Status = AQP_Constants.CASE_STATO_CHIUSO;
        c.Esito__c = AQP_Constants.CASE_ESITO_POSITIVO;
        c.AQP_Fase__c = '0';
        c.AQP_OrdineOperazione__c = '0';

        update c;
    }
    /* END MOD 11/01/2024 Author:a.musto@almaviva.it CR => BG-000644*/
}