public class AQP_sendCaseToAQPTech {
    public class CaseWrapper {
        public String BP;
        public String CA;
        public String CDA_FONTESEGNALAZIONE;
        //public String CDAProvincia;
        //public String CDAUtenteINS;
        public Integer CDN_ABITATO;
        //public String CDNAmbito;
        public Integer CLASSIFICAZIONE_GUASTO_ORIG;
        public String CONTRATTO;
        //public String DesAbitato;
        public String DES_COGNOMECHIAMANTE;
        //public String DesComprensorio;
        public String DES_INDIRIZZO;
        //public String DesRegione;
        public String DES_SEGNALAZIONE;
        public String DES_TICKETSEGNALAZIONE;
        //public String DesUT;
        //public Datetime DTAInserimento;
        public Datetime DTA_SEGNALAZIONE;
        public String IMPIANTO;
        public Integer IND_CLASSEINTERVENTO;
        public Integer IND_SOTTOCLASSEINTERVENTO;
        public String IND_SERVIZIOINTERVENTO;
        //public String IndStatoIntervento;
        public Decimal LAT;
        public Decimal LNG;
        public String MEM_NOTE_SEGNALAZIONE;
        public String TEL_CHIAMANTE;
        public String ZTMPCONTATORE;
        //public String CAPAbitato;
        public String CDA_LAVORAZIONE;
        //public String DesLavorazione;
        public String FASCIA_DA;
        public String FASCIA_A;
        public Date DTA_APPUNTAMENTO;
        public Integer ID_APPUNTAMENTO;
        public String SEGNALAZIONE_PRECEDENTE;
        public String EMAIL_CHIAMANTE;
        //CR Voltura 26/11/2025
        public String TIPO_IMPIANTO;
        public String UBICAZIONE_IMPIANTO ;
        public String TIPOLOGIA_USO;
        public String SOTTOTIPOLOGIA_USO;
        public String TAXCODE;
        public String DENOMINAZIONE_RICHIEDENTE;
        public String CODFISCALE_RICHIEDENTE;
        public String TEL_RICHIEDENTE;
    }

    //# Raffaele Granato: Processo: Domiciliazione - Fase: Chisura Case
    public class CaseDomiciliazioneWrapper {
        public String BP; //Account BP
        public String VKONT; //Conto Contrattuale
        public String VERTRAG; //CONTRATTO
        public String IBAN; //IBAN
        public String FLAG_DIS; //Flag di disattivazione
        public Boolean mock;
    }
    //# Raffaele Granato: Processo: Domiciliazione - Fase: Chisura Case

    public class responseWrapper {
        public String Pro_Intervento;
        public String SquadraIntervento;
        public String IntegrationStatus;
        public String IntegrationMessage;
    }

    //# Raffaele Granato: Processo: Domiciliazione - Fase: Chisura Case
    public class responseDomiciliazioneWrapper {
        public String Esito;
        public String DescrizioneEsito;
        public String DESCRIZIONE_ESITO;
        public InfoMessage infoMessage;
    }

    public class InfoMessage {
        public String errorCode;
        public String errorDescription;
        public String errorType;
    }

    private static final Set<String> RESPONSE_SUCCESS_DOMICILIAZIONE = new Set<String>{
            'IBAN inserito con successo', 'Modifica CA effettuata correttamente', 'IBAN inserito con successo Modifica CA effettuata correttamente', 'IBAN già presente Modifica CA effettuata correttamente'
    };
    //# Raffaele Granato: Processo: Domiciliazione - Fase: Chisura Case

    public static String messageCustomError = 'Informazioni necessarie per la comunicazione con AQPTech non trovate';

    public static AQP_ApexIntegrazioni.wrpRitornoIntegrazioni makePostRequest(String caseId) {
        //    public static String makePostRequest(String caseId) {
        System.debug('sendCasePostRequest');
        AQP_ApexIntegrazioni.wrpRitornoIntegrazioni ritorno = new AQP_ApexIntegrazioni.wrpRitornoIntegrazioni();
        try {
            // String endpoint = 'https://ee440b9e-9341-4bec-86c2-d9a72430d1b4.mock.pstmn.io/aqptechPostMock';
            //String endpoint = 'https://aqp-aqptech-xapi-lk4oto.2ky31l-2.deu-c1.eu1.cloudhub.io/api/tickets';
            String endpoint = 'callout:AQPTech/tickets';
            //String endpoint = 'https://aqp-aqptech-sapi-lk4oto.2ky31l-1.deu-c1.eu1.cloudhub.io/api/tickets';
            //String endpoint = 'https://aqp-aqptech-xapi-lk4oto.2ky31l-2.deu-c1.eu1.cloudhub.io/api/tickets';
            AQP_authKeysAQPTech__c keySetting = AQP_authKeysAQPTech__c.getInstance();

            HttpRequest request = new HttpRequest();
            request.setEndpoint(endpoint);
            request.setTimeout(15000);
            request.setMethod('POST');
            request.setHeader('Content-Type', 'application/json');
            request.setHeader('Content-Length', '<calculated when request is sent>');
            request.setHeader('client_id', keySetting.client_id__c);
            request.setHeader('client_secret', keySetting.client_secret__c);

            // Aggiungi i dati da inviare nella richiesta
            Map<String, Object> caseRequest = new Map<String, Object>();
            List<CaseWrapper> caseList = new List<CaseWrapper>();
            CaseWrapper caseData = retriveWrapperInformation(caseId);

            if (caseData != null) {
                caseList.add(caseData);
                caseRequest.put('Case', caseList);
                //caseRequest.put('mock', true);

                String requestBody = JSON.serialize(caseRequest, true);
                System.debug('Body: ' + requestBody);
                request.setBody(requestBody);

                HttpResponse response = new Http().send(request);

                Map<String, Object> responseMap = new Map<String, Object>();
                responseMap = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
                System.debug('responseMap: ' + responseMap);

                //responseWrapper res = new responseWrapper();

                // Elabora la risposta
                if (response.getStatusCode() >= 200 && response.getStatusCode() < 300) {
                    // La chiamata POST è stata completata con successo
                    System.debug('La chiamata POST è stata completata con successo');
                    System.debug('Risposta: ' + response.getBody());
                    responseWrapper res = new responseWrapper();
                    if (responseMap.containsKey('Case')) {
                        System.debug('debug json serialize: ' + JSON.serialize(responseMap.get('Case')));
                        List<Object> resList = new List<Object>();
                        resList = (List<Object>) responseMap.get('Case');
                        System.debug('resList[0]: ' + resList[0]);
                        res.IntegrationStatus = (String) (((Map<String, Object>) resList[0]).get('integration_status'));
                        res.IntegrationMessage = (String) (((Map<String, Object>) resList[0]).get('integration_message'));
                    } else {
                        res.IntegrationStatus = (String) responseMap.get('integration_status');
                    }
                    AQP_ErrorLogUtility.createErrorLog('AQP_sendCaseToAQPTech', 'makePostRequest', requestBody, response.getBody(), '0', 'AQP_Integration_Log');
                    System.debug('res.IntegrationStatus finale: ' + res.IntegrationStatus);
                    ritorno.Stato = res.IntegrationStatus;
                    ritorno.Messaggio = res.IntegrationMessage;
                    return ritorno;
                } else {
                    // La chiamata POST ha restituito un errore
                    System.debug('Errore nella chiamata POST');
                    System.debug('Codice di stato: ' + response.getStatusCode());
                    System.debug('Messaggio di errore: ' + response.getStatus());
                    AQP_ErrorLogUtility.createErrorLog('AQP_sendCaseToAQPTech', 'makePostRequest', JSON.serialize(request.getBody()).remove('\\'), JSON.serialize(response.getBody()).remove('\\n').remove('\\'), '0', 'AQP_Integration_Log');
                    //                    return 'Errore nell\'integrazione con AQPTech';
                    ritorno.Stato = String.valueOf(response.getStatusCode());
                    ritorno.Messaggio = 'Errore nell\'integrazione con AQPTech';
                    return ritorno;
                }
            } else {
                //AQP_ErrorLogUtility.createErrorLog('AQP_sendCaseToAQPTech', 'makePostRequest', JSON.serialize(caseId), e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
                ritorno.Stato = 'KO';
                ritorno.Messaggio = messageCustomError;
                return ritorno;
            }
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_sendCaseToAQPTech', 'makePostRequest', JSON.serialize(caseId), e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            ritorno.Stato = 'KO';
            ritorno.Messaggio = 'Errore nell\'integrazione con AQPTech';
            return ritorno;
        }
    }

    private static CaseWrapper retriveWrapperInformation(String caseId) {
        List<Case> caseList = [
                SELECT Account.AQP_Business_Partner__c, AQP_Service_Point__c, AQP_Service_Point__r.AQP_Latitiudine__c, AQP_Service_Point__r.AQP_Longitudine__c, AQP_Abitato__r.AQP_Abitato_ID__c, AQP_Abitato__r.AQP_Ambito__c, AQP_Abitato__r.AQP_CAP__c, AQP_Abitato__r.AQP_Comprensorio__c, AQP_Abitato__r.AQP_Comune__c, AQP_Service_Point__r.vlocity_cmt__PremisesId__r.AQP_Indirizzo__c, AQP_Service_Point__r.vlocity_cmt__ServicePointNumber__c, AQP_BillingAccount__r.AQP_Conto_Contrattuale__c, AQP_Contract__r.AQP_Numero_Contratto__c, Description, AQP_TICKET_ID__c, CreatedDate, AQP_Tipologia_Chiamante__c, AQP_Testo_Tassonomia__c, AQP_Tipo_Lavorazione__c, AQP_Indirizzo_Tronco_Text__c, CaseNumber, AQP_Chiamante__c, AQP_Numero_Ricontatto__c, AQP_Riferimento_Pratica_di_Sostituzione__c, AQP_Email_Ricontatto__c, AQP_Data_richiesta__c, AQP_Processo__c, AQP_Service_Point__r.AQP_transcodifica_InstallationType__c, AQP_Service_Point__r.vlocity_cmt__PremisesId__r.Name, AQP_BP_Uscente__r.AQP_Partita_IVA__c, AQP_BP_Uscente__r.AQP_Codice_Fiscale__c, Account.Name, Account.AQP_Partita_IVA__c, Account.AQP_Codice_Fiscale__c,AQP_BP_Uscente__r.AQP_Business_Partner__c,AQP_BP_Uscente__r.Name,AQP_BP_Uscente__r.AQP_Telefono__c
                FROM Case
                WHERE Id = :caseId
                LIMIT 1
        ];
        Case c = new Case();
        if (caseList.isEmpty()) {
            AQP_ErrorLogUtility.createErrorLog('AQP_sendCaseToAQPTech', 'retriveWrapperInformation', JSON.serialize(caseId), 'Case non trovato', '97', 'AQP_Log_RT');
            messageCustomError = 'Errore nella preparazione della chiamata con AQPTech: Case non trovato';
            return null;
        }
        c = caseList[0];
        Id spId = c.AQP_Service_Point__c;
        System.debug('Id SP: ' + spId);
        List<vlocity_cmt__InventoryItem__c> iList = new List<vlocity_cmt__InventoryItem__c>();
        if (spId != null) {
            iList = [
                    SELECT Id, AQP_Matricola_Contatore__c, vlocity_cmt__ServicePointId__c, vlocity_cmt__SerialNumber__c
                    FROM vlocity_cmt__InventoryItem__c
                    WHERE RecordTypeId = :AQP_Constants.CONTATORE_RT AND vlocity_cmt__Status__c = :AQP_Constants.CONTATORE_STATO_ATTIVO AND vlocity_cmt__ServicePointId__c = :spId
                    ORDER BY vlocity_cmt__InstallDate__c DESC
            ];
        }
        AQP_Appuntamento__c app = null;
        vlocity_cmt__InventoryItem__c i = new vlocity_cmt__InventoryItem__c();
        if (iList.isEmpty() && c.AQP_Testo_Tassonomia__c != AQP_Constants.TASSONOMIA_MAN_TRO) {
            AQP_ErrorLogUtility.createErrorLog('AQP_sendCaseToAQPTech', 'retriveWrapperInformation', JSON.serialize(caseId), 'IMPIANTO non trovato', '126', 'AQP_Log_RT');
            messageCustomError = 'Errore nella preparazione della chiamata con AQPTech: Impianto non trovato';
            return null;
        }

        if (c.AQP_Testo_Tassonomia__c != AQP_Constants.TASSONOMIA_MAN_IMP && c.AQP_Testo_Tassonomia__c != AQP_Constants.TASSONOMIA_MAN_TRO) {
            i = iList[0];
            System.debug('i: ' + i);
            /** [START MOD FI 24/01/2024-12:10]  @Author:f.irrissuto@almaviva.it @Description: BG-000813 **/
            if (c.AQP_Testo_Tassonomia__c != AQP_Constants.TASSONOMIA_VCS) {
                List<AQP_Appuntamento__c> appList = [
                        SELECT AQP_Data_Da__c, AQP_Data_A__c, AQP_Id_Appuntamento__c
                        FROM AQP_Appuntamento__c
                        WHERE AQP_Case__c = :c.Id AND AQP_Stato__c NOT IN (:AQP_Constants.APPUNTAMENTO_STATO_CHIUSO, :AQP_Constants.APPUNTAMENTO_STATO_ANNULLATO)
                        LIMIT 1
                ];

                app = new AQP_Appuntamento__c();
                if (appList.isEmpty()) {
                    AQP_ErrorLogUtility.createErrorLog('AQP_sendCaseToAQPTech', 'retriveWrapperInformation', JSON.serialize(caseId), 'Appuntamento non trovato', '141', 'AQP_Log_RT');
                    messageCustomError = 'Errore nella preparazione della chiamata con AQPTech: Appuntamento non trovato';
                    return null;
                }
                app = appList[0];

                System.debug('appIsnull: ' + app == null);
            }
            /** [END MOD FI]  @Author:f.irrissuto@almaviva.it @Description: BG-000813 **/
        }
        //ATTENDERE LEO PER CDA_LAVORAZIONE	DESLavorazione	FASCIA_DA FASCIA_A DTA_APPUNTAMENTO	ID_APPUNTAMENTO

        String via = null;
        if (AQP_Constants.TASSONOMIA_MAN_TRO.equalsIgnoreCase(c.AQP_Testo_Tassonomia__c)) {
            List<AQP_Ubicazione_Impianto__c> ubiImpiantoList = [SELECT AQP_Via__c, Civico__c FROM AQP_Ubicazione_Impianto__c WHERE AQP_Ulteriori_Dettagli__r.AQP_Case__c = :c.Id LIMIT 1];
            via = ubiImpiantoList.isEmpty() ? null : ubiImpiantoList.get(0).AQP_Via__c + ' n.' + ubiImpiantoList.get(0).Civico__c;
        }

        return populateWrapperFields(c, app, i, via);
    }

    public static CaseWrapper populateWrapperFields(Case c, AQP_Appuntamento__c app, vlocity_cmt__InventoryItem__c i, String via) {
        CaseWrapper caseData = new CaseWrapper();
        if (c != null) {
            caseData.BP = c.Account != null ? c.Account.AQP_Business_Partner__c : '';
            caseData.CA = c.AQP_BillingAccount__c != null ? c.AQP_BillingAccount__r.AQP_Conto_Contrattuale__c : '';
            if (c.AQP_Tipologia_Chiamante__c == 'Dipendente AQP') {
                caseData.CDA_FONTESEGNALAZIONE = 'CE';
            } else if (c.AQP_Tipologia_Chiamante__c == 'Appaltatore') {
                caseData.CDA_FONTESEGNALAZIONE = 'AF';
            } else {
                caseData.CDA_FONTESEGNALAZIONE = 'EST';
            }
            //caseData.CDAUtenteINS = 'ACS';
            caseData.CONTRATTO = c.AQP_Contract__c != null ? c.AQP_Contract__r.AQP_Numero_Contratto__c : '';
            caseData.DES_SEGNALAZIONE = c.Description != null ? c.Description : '';
            caseData.DES_TICKETSEGNALAZIONE = c.AQP_TICKET_ID__c != null ? c.AQP_TICKET_ID__c : c.CaseNumber;
            //caseData.DTAInserimento = System.now();
            if (c.AQP_Processo__c.equalsIgnoreCase(AQP_Constants.NOME_PROCESSO_VOLTURA)) {
                caseData.DTA_SEGNALAZIONE = c.AQP_Data_richiesta__c;
            } else {
                caseData.DTA_SEGNALAZIONE = c.CreatedDate;
            }
            /* START MOD 15/12/2023 Author:a.musto@almaviva.it Richiesta nome chiamante e email chiamante*/
            caseData.DES_COGNOMECHIAMANTE = c.AQP_Chiamante__c;
            caseData.TEL_CHIAMANTE = c.AQP_Numero_Ricontatto__c;
            /* END MOD 15/12/2023 Author:a.musto@almaviva.it */
            /** [START MOD FI 23/01/2024-16:51]  @Author:f.irrissuto@almaviva.it @Description: BG-000813  **/
            caseData.SEGNALAZIONE_PRECEDENTE = c.AQP_Riferimento_Pratica_di_Sostituzione__c;
            caseData.EMAIL_CHIAMANTE = c.AQP_Email_Ricontatto__c;
            /** [END MOD FI]  @Author:f.irrissuto@almaviva.it @Description: BG-00813 **/
            String noteSegnalazione = 'TASSONOMIA: ' + c.AQP_Testo_Tassonomia__c + '. - BP: ' + c.Account.AQP_Business_Partner__c + '. - CA: ' + c.AQP_BillingAccount__r.AQP_Conto_Contrattuale__c + '. - CONTRATTO: ' + c.AQP_Contract__r.AQP_Numero_Contratto__c + '. - MATRICOLA CONTATORE: ' + (i != null ? i.vlocity_cmt__SerialNumber__c : '') + '.';
            if (c.AQP_Abitato__r != null) {
                //caseData.DesAbitato = c.AQP_Abitato__r.AQP_Comune__c;
                caseData.CDN_ABITATO = Integer.valueOf(c.AQP_Abitato__r.AQP_Abitato_ID__c);
                //caseData.CDNAmbito = c.AQP_Abitato__r.AQP_Ambito__c;
                //caseData.DesComprensorio = c.AQP_Abitato__r.AQP_Comprensorio__c;
                //caseData.CAPAbitato = c.AQP_Abitato__r.AQP_CAP__c;
            }

            if (app != null) {
                caseData.FASCIA_DA = (String.valueOf(app.AQP_Data_Da__c.hour()).length() == 1 ? '0' + String.valueOf(app.AQP_Data_Da__c.hour()) : String.valueOf(app.AQP_Data_Da__c.hour())) + (String.valueOf(app.AQP_Data_Da__c.minute()).length() == 1 ? '0' + String.valueOf(app.AQP_Data_Da__c.minute()) : String.valueOf(app.AQP_Data_Da__c.minute()));
                caseData.FASCIA_A = (String.valueOf(app.AQP_Data_A__c.hour()).length() == 1 ? '0' + String.valueOf(app.AQP_Data_A__c.hour()) : String.valueOf(app.AQP_Data_A__c.hour())) + (String.valueOf(app.AQP_Data_A__c.minute()).length() == 1 ? '0' + String.valueOf(app.AQP_Data_A__c.minute()) : String.valueOf(app.AQP_Data_A__c.minute()));
                caseData.DTA_APPUNTAMENTO = app.AQP_Data_Da__c.date() /*String.valueOf(app.AQP_Data_Da__c.year()) + String.valueOf(app.AQP_Data_Da__c.month()) + String.valueOf(app.AQP_Data_Da__c.day())*/;
                caseData.ID_APPUNTAMENTO = Integer.valueOf(app.AQP_Id_Appuntamento__c);
            }

            if (noteSegnalazione.length() > 999) {
                caseData.MEM_NOTE_SEGNALAZIONE = noteSegnalazione.substring(0, 999);
            } else {
                caseData.MEM_NOTE_SEGNALAZIONE = noteSegnalazione;
            }

            caseData.IMPIANTO = c.AQP_Service_Point__r.vlocity_cmt__ServicePointNumber__c;
            if (i != null) {
                caseData.ZTMPCONTATORE = i.vlocity_cmt__SerialNumber__c;
            }

            if (c.AQP_Testo_Tassonomia__c == AQP_Constants.TASSONOMIA_VCM || c.AQP_Testo_Tassonomia__c == AQP_Constants.TASSONOMIA_VCS || c.AQP_Testo_Tassonomia__c == AQP_Constants.TASSONOMIA_VLP) {
                caseData.IND_CLASSEINTERVENTO = 4;
                /** [START MOD FI 23/01/2024-15:29]  @Author:f.irrissuto@almaviva.it @Description: BG-000813 **/
                if (c.AQP_Testo_Tassonomia__c == AQP_Constants.TASSONOMIA_VLP) {
                    caseData.IND_SOTTOCLASSEINTERVENTO = 0;
                } else if (c.AQP_Testo_Tassonomia__c == AQP_Constants.TASSONOMIA_VCS) {
                    caseData.IND_SOTTOCLASSEINTERVENTO = 5;
                } else {
                    caseData.IND_SOTTOCLASSEINTERVENTO = 3;
                }
                //caseData.IND_SOTTOCLASSEINTERVENTO = c.AQP_Testo_Tassonomia__c == AQP_Constants.TASSONOMIA_VLP ? 0 : 3;
                /** [END MOD FI]  @Author:f.irrissuto@almaviva.it @Description: BG-000813 **/
                caseData.IND_SERVIZIOINTERVENTO = 'A';
                //caseData.IndStatoIntervento = 'A';
                caseData.CLASSIFICAZIONE_GUASTO_ORIG = 57;
                caseData.CDA_LAVORAZIONE = 'CA00';
            }
            if (c.AQP_Testo_Tassonomia__c == AQP_Constants.TASSONOMIA_MAN_TRO) {
                //caseData.DES_INDIRIZZO = c.AQP_Indirizzo_Tronco_Text__c;
                caseData.DES_INDIRIZZO = via;
            } else {
                caseData.DES_INDIRIZZO = c.AQP_Service_Point__r.vlocity_cmt__PremisesId__r.AQP_Indirizzo__c;
                if (!String.isEmpty(c.AQP_Service_Point__r.AQP_Latitiudine__c)) {
                    caseData.LAT = Decimal.valueOf(c.AQP_Service_Point__r.AQP_Latitiudine__c);
                    caseData.LNG = Decimal.valueOf(c.AQP_Service_Point__r.AQP_Longitudine__c);
                }
            }
            if (c.AQP_Testo_Tassonomia__c == AQP_Constants.TASSONOMIA_MAN_IMP || c.AQP_Testo_Tassonomia__c == AQP_Constants.TASSONOMIA_MAN_TRO) {
                caseData.IND_CLASSEINTERVENTO = 0;
                caseData.IND_SOTTOCLASSEINTERVENTO = 0;
                caseData.IND_SERVIZIOINTERVENTO = 'I';
                //caseData.IndStatoIntervento = 'A';
                //caseData.DesLavorazione = c.AQP_Tipo_Lavorazione__c;
                String cdaString = [SELECT CDA_Lavorazione__c FROM Map_CDA_DES__mdt WHERE AQP_Tipo_Lavorazione__c = :c.AQP_Tipo_Lavorazione__c]?.CDA_Lavorazione__c;
                if (!String.isBlank(cdaString)) {
                    caseData.CDA_LAVORAZIONE = cdaString;
                }
                if (cdaString.substring(0, 2) == 'CA') {
                    caseData.CLASSIFICAZIONE_GUASTO_ORIG = 57;
                } else {
                    caseData.CLASSIFICAZIONE_GUASTO_ORIG = 65;
                }
            }
            if (c.AQP_Processo__c == AQP_Constants.NOME_PROCESSO_VOLTURA) {
                caseData.DES_SEGNALAZIONE = c.AQP_Testo_Tassonomia__c;
                if(String.isNotEmpty(c.Description)) {
                    caseData.DES_SEGNALAZIONE +=' - '+c.Description;
                }
                caseData.IND_CLASSEINTERVENTO = 4;
                caseData.IND_SOTTOCLASSEINTERVENTO = 6;
                caseData.IND_SERVIZIOINTERVENTO = 'A';
                caseData.CLASSIFICAZIONE_GUASTO_ORIG = 57;
                caseData.TIPO_IMPIANTO = c.AQP_Service_Point__r.AQP_transcodifica_InstallationType__c;
                caseData.UBICAZIONE_IMPIANTO = c.AQP_Service_Point__r.vlocity_cmt__PremisesId__r.Name;
                if (String.isNotEmpty(c.AQP_BP_Uscente__r.AQP_Codice_Fiscale__c)) {
                    caseData.TAXCODE = c.AQP_BP_Uscente__r.AQP_Codice_Fiscale__c;
                } else if (String.isNotEmpty(c.AQP_BP_Uscente__r.AQP_Partita_IVA__c)) {
                    caseData.TAXCODE = c.AQP_BP_Uscente__r.AQP_Partita_IVA__c;
                }
                caseData.DENOMINAZIONE_RICHIEDENTE = c.Account.Name;
                if (String.isNotEmpty(c.Account.AQP_Codice_Fiscale__c)) {
                    caseData.CODFISCALE_RICHIEDENTE = c.Account.AQP_Codice_Fiscale__c;
                } else if (String.isNotEmpty(c.Account.AQP_Partita_IVA__c)) {
                    caseData.CODFISCALE_RICHIEDENTE = c.Account.AQP_Partita_IVA__c;
                }
                caseData.TEL_RICHIEDENTE = c.AQP_Numero_Ricontatto__c;
                List<AQP_Ulteriori_Dettagli__c> udList = [SELECT Id, AQP_Uso_Servizio_Dipendente__c FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c = :c.Id AND AQP_Stato__c = 'Chiuso' LIMIT 1];
                if (!udList.isEmpty()) {
                    if (String.isNotEmpty(udList[0].AQP_Uso_Servizio_Dipendente__c)) {
                        Map<String, String> usoMap = getPicklistValueLabelMap(AQP_Ulteriori_Dettagli__c.SObjectType, 'AQP_Uso_Servizio_Dipendente__c');
                        if (usoMap.containsKey(udList[0].AQP_Uso_Servizio_Dipendente__c)) {
                            caseData.SOTTOTIPOLOGIA_USO = usoMap.get(udList[0].AQP_Uso_Servizio_Dipendente__c);
                        }
                        if (udList[0].AQP_Uso_Servizio_Dipendente__c == '010_DOMESTICO' || udList[0].AQP_Uso_Servizio_Dipendente__c == '011_DOMESTICO_NR' || udList[0].AQP_Uso_Servizio_Dipendente__c == '012_DOMESTICO_COND') {
                            caseData.TIPOLOGIA_USO = 'DOMESTICO';
                        } else {
                            caseData.TIPOLOGIA_USO = 'DIVERSO DAL DOMESTICO';
                        }
                    }
                }
                caseData.BP=c.AQP_BP_Uscente__r?.AQP_Business_Partner__c;
                caseData.DES_COGNOMECHIAMANTE=c.AQP_BP_Uscente__r?.Name;
                caseData.TEL_CHIAMANTE = c.AQP_BP_Uscente__r?.AQP_Telefono__c;
            }
        }

        return caseData;
    }

    //# Raffaele Granato: Processo: Domiciliazione - Fase: Chisura Case
    public static responseDomiciliazioneWrapper createRequestChiusuraDomiciliazione(String idCase) {
        responseDomiciliazioneWrapper res = new responseDomiciliazioneWrapper();
        HttpRequest request = new HttpRequest();
        String requestBody;
        try {
            AQP_Integrazioni__c settings = AQP_Integrazioni__c.getInstance('AQP_Domiciliazione');
            String endpoint = 'callout:AQPTech_SAP/' + settings.AQP_Path__c;
            request.setEndpoint(endpoint);
            request.setTimeout(Integer.valueOf(settings.AQP_Timeout__c));
            request.setMethod(settings.AQP_Method__c);
            request.setHeader('Content-Type', 'application/json');
            request.setHeader('client_id', settings.AQP_Client_Id__c);
            request.setHeader('client_secret', settings.AQP_Client_Secret__c);
            System.debug('endpoint: ' + request.getEndpoint());
            List<CaseDomiciliazioneWrapper> caseList = retrieveData(idCase);
            if (!caseList.isEmpty()) {
                requestBody = JSON.serialize(caseList.get(0));
                System.debug('Body: ' + requestBody);
                request.setBody(requestBody);
                HttpResponse response = new Http().send(request);
                System.debug('response: ' + response);
                System.debug('responseBody: ' + response.getBody());
                res = (responseDomiciliazioneWrapper) JSON.deserialize(response.getBody(), responseDomiciliazioneWrapper.class);
                // Elabora la risposta
                //if (response.getStatusCode() >= 200 && response.getStatusCode() <= 300) {
                if (RESPONSE_SUCCESS_DOMICILIAZIONE.contains(res.DESCRIZIONE_ESITO)) {
                    // La chiamata PATCH è stata completata con successo
                    System.debug('La chiamata PATCH è stata completata con successo');
                    System.debug('Risposta: ' + response.getBody());
                    res.Esito = 'OK';
                    //STAMPA per UAT START
                    AQP_ErrorLogUtility.createErrorLog('AQP_sendCaseToAQPTech', 'createRequestChiusuraDomiciliazione - OK', requestBody, response.getBody(), '', 'AQP_Log_RT');
                    //STAMPA per UAT END
                    return res;
                } else {
                    // La chiamata PATCH ha restituito un errore
                    System.debug('Errore nella chiamata PATCH');
                    System.debug('Codice di stato: ' + response.getStatusCode());
                    System.debug('Messaggio di errore: ' + response.getStatus());
                    res.Esito = 'KO';
                    res.DescrizioneEsito = res.DESCRIZIONE_ESITO;
                    //STAMPA per UAT START
                    AQP_ErrorLogUtility.createErrorLog('AQP_sendCaseToAQPTech', 'createRequestChiusuraDomiciliazione - KO', requestBody, response.getBody(), '', 'AQP_Log_RT');
                    //STAMPA per UAT END
                    return res;
                    //return String.isEmpty(res.DescrizioneEsito) ? res.InfoMessage.errorDescription : res.DescrizioneEsito;
                }
            } else {
                res.Esito = 'KO';
                res.DescrizioneEsito = 'Si è verificato un errore';
                return res;
                //return 'Error';
            }
        } catch (Exception ex) {
            System.debug('Exception: ' + ex.getMessage());
            System.debug('Exception: ' + ex.getStackTraceString());
            AQP_ErrorLogUtility.createErrorLog('AQP_sendCaseToAQPTech', 'createRequestChiusuraDomiciliazione - Catch', requestBody, ex.getMessage(), String.valueOf(ex.getLineNumber()), 'AQP_Log_RT');
            res.Esito = 'KO';
            res.DescrizioneEsito = 'Error';
            return res;
            //return 'Error';
        }
    }
    //# Raffaele Granato: Processo: Domiciliazione - Fase: Chisura Case

    //# Raffaele Granato: Processo: Domiciliazione - Fase: Chisura Case
    static List<CaseDomiciliazioneWrapper> retrieveData(String idCase) {
        List<Case> listCase = [SELECT Id, AQP_BillingAccount__r.AQP_Conto_Contrattuale__c, AQP_Contract__r.AQP_Numero_Contratto__c, Account.AQP_Business_Partner__c, AQP_Iban__c, AQP_Tassonomia__r.AQP_Flag_Dis__c, AQP_Processo__c FROM Case WHERE Id = :idCase];
        if (listCase.isEmpty()) {
            return new List<CaseDomiciliazioneWrapper>();
        }

        return new List<CaseDomiciliazioneWrapper>{
                buildCaseDomiciliazioneWrapper(listCase.get(0))
        };
    }

    static CaseDomiciliazioneWrapper buildCaseDomiciliazioneWrapper(Case caseDomiciliazione) {
        CaseDomiciliazioneWrapper wrp = new CaseDomiciliazioneWrapper();
        wrp.BP = caseDomiciliazione.Account?.AQP_Business_Partner__c;
        wrp.VKONT = caseDomiciliazione.AQP_BillingAccount__r?.AQP_Conto_Contrattuale__c;
        wrp.VERTRAG = caseDomiciliazione.AQP_Contract__r?.AQP_Numero_Contratto__c;
        wrp.FLAG_DIS = caseDomiciliazione.AQP_Tassonomia__r?.AQP_Flag_Dis__c ? 'X' : '';

        //MOD 2024/03/25 per recuperare iban da ulteriori dettagli LDRAGO START
        if (caseDomiciliazione.AQP_Processo__c == AQP_CONSTANTS.NOME_PROCESSO_NUOVO_CONTRATTO || caseDomiciliazione.AQP_Processo__c == AQP_CONSTANTS.NOME_PROCESSO_INNOVAZIONE_PREVENTIVO) {
            List<AQP_Ulteriori_Dettagli__c> ultDettList = [SELECT Id, AQP_Domiciliazione_bancaria__c FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c = :caseDomiciliazione.id LIMIT 1];
            if (!ultDettList.IsEmpty()) {
                wrp.IBAN = ultDettList[0].AQP_Domiciliazione_bancaria__c != null ? ultDettList[0].AQP_Domiciliazione_bancaria__c.toUpperCase() : null;
            }
        } else {
            wrp.IBAN = caseDomiciliazione.AQP_Iban__c != null ? caseDomiciliazione.AQP_Iban__c.toUpperCase() : null;
        }
        //MOD 2024/03/25 per recuperare iban da ulteriori dettagli LDRAGO END
        //wrp.mock = true;
        return wrp;
    }
    //# Raffaele Granato: Processo: Domiciliazione - Fase: Chisura Case
    public static Map<String, String> getPicklistValueLabelMap(SObjectType objType, String fieldApiName) {
        Map<String, Schema.SObjectField> fieldMap = objType.getDescribe().fields.getMap();
        Schema.DescribeFieldResult dfr = fieldMap.get(fieldApiName).getDescribe();
        Map<String, String> valueLabelMap = new Map<String, String>();
        for (Schema.PicklistEntry pe : dfr.getPicklistValues()) {
            valueLabelMap.put(pe.getValue(), pe.getLabel());
        }
        return valueLabelMap;
    }
}