global without sharing class aQP_GestioneAppUtilityController {
    public static String continuationLabel;
    public static Case ticket;
    public static aQP_GeoCallSchemaController.requestConfermaAppuntamento requestConfApp = new aQP_GeoCallSchemaController.requestConfermaAppuntamento();
    public static list<String> tipoRichiestaUbicazione = new List<String>{
            'Contrattualistica'
    };
    public static Boolean isAuto = false;
    public static AQP_Appuntamento__c appDaConf = new AQP_Appuntamento__c();
    public static String tipoServizioStatic;

    public class wrapperGestioneApp {
        @auraEnabled
        public Case ticket { get; set; }
        @auraEnabled
        public List<AQP_Appuntamento__c> appuntamenti { get; set; }
        @auraEnabled
        public boolean allowGeoCall { get; set; }
        @auraEnabled
        public boolean existVerbale { get; set; }
        @auraEnabled
        public string coordinateGPSLat { get; set; }
        @auraEnabled
        public string coordinateGPSLong { get; set; }
        @auraEnabled
        public string esitoGeoCall { get; set; }
        @auraEnabled
        public string esitoRipianificazione { get; set; }
        @auraEnabled
        public vlocity_cmt__Premises__c indirizzoServicePoint { get; set; }
        @auraEnabled
        public Boolean errorSIT { get; set; }
    }

    @AuraEnabled
    public static wrapperGestioneApp getAppuntamenti(string caseId, Boolean flagRL) {
        try {
            wrapperGestioneApp wrp = new wrapperGestioneApp();
            wrp.errorSIT = false;
            List<Case> cases = [
                    SELECT id, RecordTypeId, AQP_Appuntamento_Concordato__c, Parent.AQP_Tassonomia__r.AQP_Tipo_Lavoro__c, AQP_Categoria__c, AQP_Service_Point__r.AQP_Longitudine__c, AQP_Service_Point__r.AQP_Latitiudine__c, AQP_Macrocategoria__c, Status, AQP_Migrato__c, Parent.RecordTypeId, Parent.Status, Parent.AQP_Migrato__c, AQP_BillingAccount__r.AQP_Conto_Contrattuale__c, AQP_Service_Point__c, AQP_Service_Point__r.vlocity_cmt__PremisesId__c, AQP_Processo__c, CaseNumber, AQP_TICKET_ID__c, Account.AQP_Business_Partner__c, AQP_Contract__c, AQP_Contract__r.AQP_CA__c, ParentId, Parent.AQP_TICKET_ID__c, AQP_Data_richiesta__c, AQP_Tassonomia__c, AQP_Tassonomia__r.AQP_Tipo_Allaccio__c, AQP_Tassonomia__r.AQP_Tipo_Lavoro__c, AQP_Tassonomia__r.AQP_Tipo_Servizio__c, Account.AQP_Ragione_Sociale__c, Account.AQP_Indirizzo_Residenza__c, Contact.FirstName, Contact.LastName, Account.RecordType.DeveloperName, Account.Name, Account.AQP_Sesso__c, Account.AQP_Luogo_di_nascita__c, Account.AQP_Data_di_nascita__c, Account.AQP_Numero_Identificativo_Iscrizione__c, Account.AQP_Codice_Fiscale__c, Account.AQP_Codice_Fiscale_Numerico__c, Contact.Phone, Contact.AQP_Codice_Fiscale__c, AQP_Service_Point__r.vlocity_cmt__ServicePointNumber__c, Account.AQP_Indirizzo_Residenza__StateCode__s, Account.AQP_Email__c, Account.Fax, Account.AQP_Indirizzo_Residenza__PostalCode__s, Account.AQP_Cellulare__c, Account.AQP_Telefono__c, Account.AQP_Indirizzo_Residenza__CountryCode__s, Account.AQP_Indirizzo_Residenza__Street__s, Account.AQP_Indirizzo_Residenza__City__s
                    FROM Case
                    WHERE Id = :caseId
            ];
            if (cases.size() == 0) {
                wrp.appuntamenti = new List<AQP_Appuntamento__c>();
                return wrp;
            } else {
                wrp.ticket = cases[0];
            }
            wrp.appuntamenti = [
                    SELECT Id, AQP_CAUSALE_ESITO_APT__c, AQP_Causale_Esito_Appuntamento__c, AQP_Concordato__c, AQP_Causale__c, Name, AQP_Id_Fascia__c, AQP_TIPO_SERVIZIO__c, AQP_Data_A__c, AQP_Data_Da__c, AQP_Id_Appuntamento__c, AQP_Stato__c, AQP_Riservato__c, AQP_Causale_Esito__c
                    FROM AQP_Appuntamento__c
                    WHERE AQP_Case__c = :caseId
                    ORDER BY AQP_Id_Appuntamento__c DESC
            ];
            List<AQP_Configurazione_GeoCall__mdt> confGeoCall = [SELECT AQP_Validazione__c FROM AQP_Configurazione_GeoCall__mdt WHERE AQP_Nome_Processo__c = :wrp.ticket.AQP_Processo__c];
            wrp.allowGeoCall = true;
            if (confGeoCall.size() > 0) {
                AQP_Configurazione_GeoCall__mdt configGeoCall = confGeoCall[0];
                if (configGeoCall.AQP_Validazione__c == 'CheckUlterioriDettagli') {
                    wrp.existVerbale = CheckUlterioriDettagli(wrp.ticket);
                } else if (configGeoCall.AQP_Validazione__c == 'CheckVerbaleVerificaContatore') {
                    wrp.existVerbale = CheckVerbaleVerificaContatore(wrp.ticket);
                } else if (configGeoCall.AQP_Validazione__c == 'CheckVerbaleLivelloPressione') {
                    wrp.existVerbale = CheckVerbaleLivelloPressione(wrp.ticket);
                }
            } else {
                wrp.allowGeoCall = false;
            }
            System.debug(wrp);
            if (flagRL == null || flagRL == false) {
                if (!(tipoRichiestaUbicazione.indexOf(wrp.ticket.AQP_Macrocategoria__c) >= 0) || wrp.ticket.AQP_Categoria__c == 'Innovazione' || wrp.ticket.AQP_Processo__c == 'Singolarizzazione' || wrp.ticket.AQP_Processo__c == 'Voltura' || wrp.ticket.AQP_Processo__c == 'InnovazioneVoltura') {
                    if (wrp.ticket.AQP_Service_Point__r.AQP_Latitiudine__c == null && wrp.ticket.AQP_Service_Point__r.AQP_Latitiudine__c == null && wrp.ticket.AQP_Service_Point__r.vlocity_cmt__PremisesId__c != null) {
                        wrp.indirizzoServicePoint = [SELECT id, vlocity_cmt__StreetAddress__c, vlocity_cmt__City__c FROM vlocity_cmt__Premises__c WHERE id = :wrp.ticket.AQP_Service_Point__r.vlocity_cmt__PremisesId__c LIMIT 1];
                        AQP_SITRestIntegrationWS.gpsResponse resp = AQP_SITRestIntegrationWS.GetGPSCoordinateBySP(wrp.indirizzoServicePoint.vlocity_cmt__City__c, wrp.indirizzoServicePoint.vlocity_cmt__StreetAddress__c);
                        AQP_SITRestIntegrationWS.Candidates coordinateGPS = resp.Candidates[0];
                        if (coordinateGPS != null) {
                            vlocity_cmt__ServicePoint__c sp = new vlocity_cmt__ServicePoint__c();
                            sp.id = wrp.ticket.AQP_Service_Point__c;
                            sp.AQP_Latitiudine__c = coordinateGPS.Y;
                            sp.AQP_Longitudine__c = coordinateGPS.X;
                            update sp;
                            List<AQP_Ulteriori_Dettagli__c> ulterioriDettagli = [
                                    SELECT id, AQP_Tipo_allaccio_da_realizzare__c, (SELECT id, AQP_Latitudine__c, AQP_Longitutine__c FROM Ubicazione_Impianti__r WHERE AQP_Tipo_Impianto__c = 'Integrato' OR AQP_Tipo_Impianto__c = 'Idrico')
                                    FROM AQP_Ulteriori_Dettagli__c
                                    WHERE AQP_Case__c = :wrp.ticket.Id AND AQP_Stato__c = 'Chiuso'
                            ];
                            if (ulterioriDettagli.size() > 0) {
                                List<AQP_Ubicazione_Impianto__c> ubicazioneImpianti = ulterioriDettagli[0].Ubicazione_Impianti__r;
                                if (ubicazioneImpianti.size() > 0) {
                                    ubicazioneImpianti[0].AQP_Latitudine__c = coordinateGPS.Y;
                                    ubicazioneImpianti[0].AQP_Longitutine__c = coordinateGPS.X;
                                    update ubicazioneImpianti;
                                }
                            }
                        } else {
                            /*List<AQP_Ulteriori_Dettagli__c> ulterioriDettagli = [
                            SELECT id, AQP_Tipo_allaccio_da_realizzare__c, (SELECT id, AQP_Latitudine__c, AQP_Longitutine__c, AQP_Reparto__r.AQP_Longitudine_Centroide__c, AQP_Reparto__r.AQP_Latitudine_Centroide__c FROM Ubicazione_Impianti__r WHERE AQP_Tipo_Impianto__c = 'Integrato' OR AQP_Tipo_Impianto__c = 'Idrico')
                            FROM AQP_Ulteriori_Dettagli__c
                            WHERE AQP_Case__c = :wrp.ticket.Id AND AQP_Stato__c = 'Chiuso'
                        ];
                        List<AQP_Ubicazione_Impianto__c> ubicazioneImpianti = ulterioriDettagli[0].Ubicazione_Impianti__r;

                        if (ubicazioneImpianti.size() > 0) {
                            ubicazioneImpianti[0].AQP_Latitudine__c = ubicazioneImpianti[0]?.AQP_Reparto__r?.AQP_Latitudine_Centroide__c;
                            ubicazioneImpianti[0].AQP_Longitutine__c = ubicazioneImpianti[0]?.AQP_Reparto__r?.AQP_Longitudine_Centroide__c;
                            update ubicazioneImpianti;
                        }*/
                            wrp.errorSIT = true;
                            return wrp;
                        }
                    }
                }
            }
            List<AQP_Appuntamento__c> esitoGeoCallT = [SELECT id, AQP_Causale_Esito_Appuntamento__c FROM AQP_Appuntamento__c WHERE AQP_Case__c = :wrp.ticket.Id ORDER BY CreatedDate DESC LIMIT 1];
            if (esitoGeoCallT.size() > 0) {
                wrp.esitoRipianificazione = esitoGeoCallT[0].AQP_Causale_Esito_Appuntamento__c;
            }
            return wrp;
        } catch (Exception e) {
            throw new AuraHandledException('Si è verificato un problema.');
        }
    }

    @AuraEnabled(continuation=true)
    public static Object getCalendarioDate(Case caso, DateTime dataUtile) {
        try {
            System.debug(dataUtile);
            Integer requestTimeout = 10;
            Continuation con = new Continuation(requestTimeout);
            con.continuationMethod = 'asyncGetCalendarioDate';
            // GESTIONE REQUEST GETSLOT
            System.debug('case : ' + caso);

            AQP_Appuntamento__c appAperto = [SELECT id, AQP_Id_Appuntamento__c FROM AQP_Appuntamento__c WHERE AQP_Case__c = :caso.Id AND AQP_Stato__c = 'RISERVATO' LIMIT 1];
            aQP_GeoCallSchemaController.requestGetCalendarioDate request = new aQP_GeoCallSchemaController.requestGetCalendarioDate();
            request.codiceSocieta = 'AQP';
            request.codiceCA = caso.AQP_BillingAccount__r.AQP_Conto_Contrattuale__c;
            request.codiceBP = caso.Account.AQP_Business_Partner__c;
            request.idTicket = caso.AQP_TICKET_ID__c;
            request.IdAppuntamentoAgenda = Integer.valueOf(appAperto.AQP_Id_Appuntamento__c);
            request.dataTicket = '' + caso.AQP_Data_richiesta__c.year() + addZeroDate(caso.AQP_Data_richiesta__c.month()) + addZeroDate(caso.AQP_Data_richiesta__c.day());
            request.ticketMultiploPadre = caso.ParentId != null ? caso.Parent.AQP_TICKET_ID__c : caso.AQP_TICKET_ID__c;
            List<AQP_Ulteriori_Dettagli__c> ulterioriDettagli = [
                    SELECT id, AQP_Tipo_allaccio_da_realizzare__c, (SELECT id, AQP_Latitudine__c, AQP_Longitutine__c FROM Ubicazione_Impianti__r WHERE AQP_Tipo_Impianto__c = 'Integrato' OR AQP_Tipo_Impianto__c = 'Idrico')
                    FROM AQP_Ulteriori_Dettagli__c
                    WHERE AQP_Case__c = :caso.Id AND AQP_Stato__c = 'Chiuso'
            ];
            if (tipoRichiestaUbicazione.indexOf(caso.AQP_Macrocategoria__c) >= 0 && caso.AQP_Processo__c != 'Singolarizzazione') {
                if (caso.AQP_Categoria__c != 'Innovazione') {
                    request.tipoServizio = caso.AQP_Tassonomia__r.AQP_Tipo_Servizio__c;
                } else {
                    if (aQP_GestioneAppUtilityController.isAuto) {
                        request.tipoServizio = 'I';
                    } else {
                        request.tipoServizio = 'P';
                    }
                }
                if (caso.ParentId != null && caso.RecordTypeId == AQP_Constants.NUOVO_CONTRATTO_RECORDTYPEID && caso.Status != AQP_Constants.CASE_STATO_CHIUSO && caso.AQP_Migrato__c == true && caso.Parent.RecordTypeId == AQP_Constants.NUOVO_ALLACCIO_MIGRATO_RECORDTYPEID && caso.Parent.Status == AQP_Constants.CASE_STATO_CHIUSO && caso.Parent.AQP_Migrato__c == true) {
                    request.tipoLavoro = caso.Parent.AQP_Tassonomia__r.AQP_Tipo_Lavoro__c;
                    request.idTicket = caso.Parent.AQP_TICKET_ID__c;
                } else {
                    request.tipoLavoro = caso.AQP_Tassonomia__r.AQP_Tipo_Lavoro__c;
                }
                //request.tipoLavoro = caso.AQP_Tassonomia__r.AQP_Tipo_Lavoro__c;
                request.tipoAllaccio = ulterioriDettagli[0].AQP_Tipo_allaccio_da_realizzare__c;
            } else {
                request.tipoServizio = caso.AQP_Tassonomia__r.AQP_Tipo_Servizio__c;
                request.tipoLavoro = caso.AQP_Tassonomia__r.AQP_Tipo_Lavoro__c;
                request.tipoAllaccio = caso.AQP_Tassonomia__r.AQP_Tipo_Allaccio__c;
            }
            if (tipoRichiestaUbicazione.indexOf(caso.AQP_Macrocategoria__c) >= 0) {
                if (ulterioriDettagli.size() > 0) {
                    List<AQP_Ubicazione_Impianto__c> ubicazioneImpianti = ulterioriDettagli[0].Ubicazione_Impianti__r;
                    if (ubicazioneImpianti.size() > 0 && caso.AQP_Categoria__c != 'Innovazione') {
                        request.longitudine = ubicazioneImpianti[0].AQP_Longitutine__c;
                        request.latitudine = ubicazioneImpianti[0].AQP_Latitudine__c;
                    } else {
                        request.longitudine = caso.AQP_Service_Point__r.AQP_Longitudine__c;
                        request.latitudine = caso.AQP_Service_Point__r.AQP_Latitiudine__c;
                    }
                }
            } else {
                request.longitudine = caso.AQP_Service_Point__r.AQP_Longitudine__c;
                request.latitudine = caso.AQP_Service_Point__r.AQP_Latitiudine__c;
            }

            request.CognomeIntestatario = caso.Account.AQP_Cognome__c;
            request.NomeIntestatario = caso.Account.AQP_Nome__c;
            request.ragSocialeIntestatario = caso.Account.AQP_Ragione_Sociale__c;
            if (dataUtile != null) {
                request.dataUtile = '' + dataUtile.year() + addZeroDate(dataUtile.month()) + addZeroDate(dataUtile.day());
                request.fasciaOrariaUtile = '' + addZeroDate(dataUtile.hour()) + addZeroDate(dataUtile.minute());
            } else {
                request.dataUtile = '';
                request.fasciaOrariaUtile = '';
            }
            System.debug('REQ : ' + JSON.serialize(request));
            HttpRequest req = new HttpRequest();
            AQP_Integrazioni__c settings = AQP_Integrazioni__c.getInstance('AQP_calendarioDate');
            req.setEndpoint(settings.AQP_Path__c);
            req.setTimeout(Integer.valueOf(settings.AQP_Timeout__c));
            req.setMethod(settings.AQP_Method__c);
            if (settings.isMock__c) {
                req.setHeader('x-mock-response-name', settings.AQP_Client_Id__c);
            } else {
                req.setHeader('Content-Type', 'application/json');
                req.setHeader('client_id', settings.AQP_Client_Id__c);
                req.setHeader('client_secret', settings.AQP_Client_Secret__c);
            }

            req.setBody(JSON.serialize(request));
            map<String, Object> stateConfermaApp = new Map<String, Object>();
            stateConfermaApp.put('caso', caso);
            stateConfermaApp.put('request', JSON.serialize(request));
            con.state = stateConfermaApp;
            continuationLabel = con.addHttpRequest(req);
            return con;
        } catch (Exception e) {
            System.debug(e.getStackTraceString());
            AQP_ErrorLogUtility.createErrorLog('aQP_GestioneAppUtilityController', 'asyncGetSlots', null, e.getStackTraceString(), '', 'AQP_Log_RT');
            aQP_GeoCallSchemaController.resposeGetSlot resp = new aQP_GeoCallSchemaController.resposeGetSlot();
            resp.result = new aQP_GeoCallSchemaController.Esito();
            resp.result.code = 'KO';
            resp.result.message = 'Si è verificato un problema.';
            return resp;
        }
    }

    //Metodo per gestire la response del servizio GetSlots
    @AuraEnabled
    public static Object asyncGetCalendarioDate(List<String> labels, Object state) {
        try {
            HttpResponse res = Continuation.getResponse(labels[0]);
            map<string, Object> stateObj = (map<string, Object>) state;
            aQP_GeoCallSchemaController.resposeGetSlot resp = (aQP_GeoCallSchemaController.resposeGetSlot) JSON.deserialize(res.getBody(), aQP_GeoCallSchemaController.resposeGetSlot.class);
            String req = (String) stateObj.get('request');
            System.debug('RESPONSE : ' + resp);
            Case caso = (Case) stateObj.get('caso');
            AQP_Appuntamento__c app = new AQP_Appuntamento__c();
            aQP_GeoCallSchemaController.FasciaOraria fasciaPrimaData = resp.fasciaPrimaData;
            if (resp.CodiceErrore != '000000') {
                AQP_ErrorLogUtility.createErrorLog('aQP_GestioneAppUtilityController', 'asyncGetSlots', req, JSON.serialize(resp), '', 'AQP_Log_RT');
            }
            system.debug('RESPONSE ASYNC : ' + res.getBody());
            return resp;
        } catch (Exception e) {
            throw new AuraHandledException('Si è verificato un problema');
        }
    }

    @AuraEnabled(continuation=true)
    public static Object getSlotAppuntamento(Case caso, DateTime dataUtile) {
        try {
            System.debug(dataUtile);
            Integer requestTimeout = 30;
            Continuation con = new Continuation(requestTimeout);
            con.continuationMethod = 'asyncGetSlots';
            // GESTIONE REQUEST GETSLOT
            System.debug('case : ' + caso);
            aQP_GeoCallSchemaController.requestGetSlot request = new aQP_GeoCallSchemaController.requestGetSlot();
            request.codiceSocieta = 'AQP';
            request.codiceCA = caso.AQP_BillingAccount__r.AQP_Conto_Contrattuale__c;
            request.codiceBP = caso.Account.AQP_Business_Partner__c;
            request.idTicket = caso.AQP_TICKET_ID__c;
            request.dataTicket = '' + caso.AQP_Data_richiesta__c.year() + addZeroDate(caso.AQP_Data_richiesta__c.month()) + addZeroDate(caso.AQP_Data_richiesta__c.day());
            request.ticketMultiploPadre = caso.ParentId != null ? caso.Parent.AQP_TICKET_ID__c : caso.AQP_TICKET_ID__c;
            /*request.tipoServizio = caso.AQP_Tassonomia__r.AQP_Tipo_Servizio__c;
            request.tipoLavoro = caso.AQP_Tassonomia__r.AQP_Tipo_Lavoro__c;
            request.tipoAllaccio = caso.AQP_Tassonomia__r.AQP_Tipo_Allaccio__c;*/
            List<AQP_Ulteriori_Dettagli__c> ulterioriDettagli = [
                    SELECT id, AQP_Tipo_allaccio_da_realizzare__c, (SELECT id, AQP_Latitudine__c, AQP_Longitutine__c FROM Ubicazione_Impianti__r WHERE AQP_Tipo_Impianto__c = 'Integrato' OR AQP_Tipo_Impianto__c = 'Idrico')
                    FROM AQP_Ulteriori_Dettagli__c
                    WHERE AQP_Case__c = :caso.Id AND AQP_Stato__c = 'Chiuso'
            ];
            if (tipoRichiestaUbicazione.indexOf(caso.AQP_Macrocategoria__c) >= 0 && caso.AQP_Processo__c != 'Singolarizzazione') {
                if (caso.AQP_Categoria__c != 'Innovazione') {
                    request.tipoServizio = caso.AQP_Tassonomia__r.AQP_Tipo_Servizio__c;
                } else {
                    if (aQP_GestioneAppUtilityController.isAuto) {
                        request.tipoServizio = 'I';
                    } else {
                        request.tipoServizio = 'P';
                    }
                }
                if (caso.ParentId != null && caso.RecordTypeId == AQP_Constants.NUOVO_CONTRATTO_RECORDTYPEID && caso.Status != AQP_Constants.CASE_STATO_CHIUSO && caso.AQP_Migrato__c == true && caso.Parent.RecordTypeId == AQP_Constants.NUOVO_ALLACCIO_MIGRATO_RECORDTYPEID && caso.Parent.Status == AQP_Constants.CASE_STATO_CHIUSO && caso.Parent.AQP_Migrato__c == true) {
                    request.tipoLavoro = caso.Parent.AQP_Tassonomia__r.AQP_Tipo_Lavoro__c;
                    request.idTicket = caso.Parent.AQP_TICKET_ID__c;
                } else {
                    request.tipoLavoro = caso.AQP_Tassonomia__r.AQP_Tipo_Lavoro__c;
                }
                //request.tipoLavoro = caso.AQP_Tassonomia__r.AQP_Tipo_Lavoro__c;
                request.tipoAllaccio = ulterioriDettagli[0].AQP_Tipo_allaccio_da_realizzare__c;
            } else {
                request.tipoServizio = caso.AQP_Tassonomia__r.AQP_Tipo_Servizio__c;
                request.tipoLavoro = caso.AQP_Tassonomia__r.AQP_Tipo_Lavoro__c;
                request.tipoAllaccio = caso.AQP_Tassonomia__r.AQP_Tipo_Allaccio__c;
            }
            if (tipoRichiestaUbicazione.indexOf(caso.AQP_Macrocategoria__c) >= 0) {
                if (ulterioriDettagli.size() > 0) {
                    List<AQP_Ubicazione_Impianto__c> ubicazioneImpianti = ulterioriDettagli[0].Ubicazione_Impianti__r;
                    if (ubicazioneImpianti.size() > 0 && caso.AQP_Categoria__c != 'Innovazione' && caso.AQP_Processo__c != 'Singolarizzazione') {
                        request.longitudine = ubicazioneImpianti[0].AQP_Longitutine__c;
                        request.latitudine = ubicazioneImpianti[0].AQP_Latitudine__c;
                    } else {
                        request.longitudine = caso.AQP_Service_Point__r.AQP_Longitudine__c;
                        request.latitudine = caso.AQP_Service_Point__r.AQP_Latitiudine__c;
                    }
                }
            } else {
                request.longitudine = caso.AQP_Service_Point__r.AQP_Longitudine__c;
                request.latitudine = caso.AQP_Service_Point__r.AQP_Latitiudine__c;
            }

            request.CognomeIntestatario = caso.Account.AQP_Cognome__c;
            request.NomeIntestatario = caso.Account.AQP_Nome__c;
            request.ragSocialeIntestatario = caso.Account.AQP_Ragione_Sociale__c;
            if (dataUtile != null) {
                request.dataUtile = '' + dataUtile.year() + addZeroDate(dataUtile.month()) + addZeroDate(dataUtile.day());
                request.fasciaOrariaUtile = '' + addZeroDate(dataUtile.hour()) + addZeroDate(dataUtile.minute());
            } else {
                request.dataUtile = '';
                request.fasciaOrariaUtile = '';
            }
            System.debug('REQ : ' + JSON.serialize(request));
            HttpRequest req = new HttpRequest();
            AQP_Integrazioni__c settings = AQP_Integrazioni__c.getInstance('AQP_getSlot');
            req.setEndpoint(settings.AQP_Path__c);
            req.setTimeout(Integer.valueOf(settings.AQP_Timeout__c));
            req.setMethod(settings.AQP_Method__c);
            if (settings.isMock__c) {
                req.setHeader('x-mock-response-name', settings.AQP_Client_Id__c);
            } else {
                req.setHeader('Content-Type', 'application/json');
                req.setHeader('client_id', settings.AQP_Client_Id__c);
                req.setHeader('client_secret', settings.AQP_Client_Secret__c);
            }

            req.setBody(JSON.serialize(request));
            map<String, Object> stateConfermaApp = new Map<String, Object>();
            stateConfermaApp.put('caso', caso);
            stateConfermaApp.put('request', JSON.serialize(request));
            con.state = stateConfermaApp;
            continuationLabel = con.addHttpRequest(req);
            return con;
        } catch (Exception e) {
            System.debug(e.getStackTraceString());
            aQP_GeoCallSchemaController.resposeGetSlot resp = new aQP_GeoCallSchemaController.resposeGetSlot();
            resp.result = new aQP_GeoCallSchemaController.Esito();
            resp.result.code = 'KO';
            resp.result.message = 'Si è verificato un problema.';
            return resp;
        }
    }

    public static aQP_GeoCallSchemaController.respMotoreAppAutomatico getAppuntamentoAutomatico(Case caso) {
        aQP_GeoCallSchemaController.respMotoreAppAutomatico respMotore = new aQP_GeoCallSchemaController.respMotoreAppAutomatico();
        HttpResponse response = new HttpResponse();
        try {
            System.debug('case : ' + caso);

            //Preparo la callout al primaData
            aQP_GeoCallSchemaController.requestGetPrimaData request = new aQP_GeoCallSchemaController.requestGetPrimaData();
            request.CodiceSocieta = 'AQP';
            request.CodiceCA = caso.AQP_BillingAccount__r.AQP_Conto_Contrattuale__c;
            if (String.isEmpty(caso.Account.AQP_Business_Partner__c) && caso.AQP_Processo__c.equalsIgnoreCase(AQP_Constants.NOME_PROCESSO_VOLTURA)) {
                request.CodiceBP = generateBPTempCode();
            } else {
                request.CodiceBP = caso.Account.AQP_Business_Partner__c;
            }
            request.IdTicket = caso.AQP_TICKET_ID__c;
            request.DataTicket = AQP_Utility.da10a8(caso.AQP_Data_richiesta__c);
            request.TicketMultiploPadre = caso.ParentId != null ? caso.Parent.AQP_TICKET_ID__c : caso.AQP_TICKET_ID__c;

            List<AQP_Ulteriori_Dettagli__c> ulterioriDettagli = [
                    SELECT id, AQP_Tipo_allaccio_da_realizzare__c, (SELECT id, AQP_Latitudine__c, AQP_Longitutine__c FROM Ubicazione_Impianti__r WHERE AQP_Tipo_Impianto__c = 'Integrato' OR AQP_Tipo_Impianto__c = 'Idrico')
                    FROM AQP_Ulteriori_Dettagli__c
                    WHERE AQP_Case__c = :caso.Id AND AQP_Stato__c = 'Chiuso'
            ];

            if (caso.AQP_Categoria__c.equalsIgnoreCase('Innovazione') || caso.AQP_Categoria__c.equalsIgnoreCase('Voltura con Innovazione') || caso.AQP_Categoria__c.equalsIgnoreCase('Subentro e Innovazione')) {
                request.TipoServizio = 'I';
                AQP_Appuntamento__c esitoAppunt = [
                        SELECT Id, AQP_Request__c, AQP_TIPO_ALLACCIO_DA_REALIZZARE__c, AQP_TIPO_IMPIANTO__c, AQP_N_MODULI_CONTRATTUALI__c, AQP_TIPO_SCARICO__c, AQP_TIPO_USO__c, AQP_Tipo_Concessione_Edilizia__c, AQP_Numero_Concessione_Edilizia__c, AQP_DATA_CONCESSIONE_EDILIZIA__c, AQP_COMUNE_CONCESSIONE_EDILIZIA__c, AQP_NUMERO_AUTORIZZAZIONE_SCARICO__c, AQP_DATA_AUTORIZZAZIONE_SCARICO__c, AQP_COMUNE_CATASTALE__c, AQP_CODICE_COMUNE_CATASTALE__c, AQP_SEZIONE_URBANA__c, AQP_FOGLIO__c, AQP_PARTICELLA__c, AQP_SUB__c, AQP_COMPONENTI_NUCLEO__c, AQP_COMUNE_AUTORIZZAZIONE_SCARICO__c, AQP_NON_ACCATASTATO__c, AQP_Non_accatastabile__c, AQP_SETTORE_INDUSTRIALE__c, AQP_LONGITUDINEBOOKING__c, AQP_LATITUDINEBOOKING__c, AQP_VIA_ACQUA__c, AQP_VIA4_ACQUA__c, AQP_CIVICO_ACQUA__c, AQP_SOTTOCIVICO_ACQUA__c, AQP_CLIENTE_STAGIONALE__c, AQP_da_ubicare_acqua__c, AQP_VIA_EDIFICIO__c, AQP_VIA4_EDIFICIO__c, AQP_CIVICO_EDIFICIO__c, AQP_SOTTOCIVICO_EDIFICIO__c, AQP_MANOMISSIONE_SEDE_STRADALE__c
                        FROM AQP_Appuntamento__c
                        WHERE AQP_Case__c = :caso.Id AND AQP_Stato__c = 'ATTIVITA CONCLUSA' AND AQP_TIPO_SERVIZIO__c = 'P'
                        ORDER BY CreatedDate DESC
                        LIMIT 1
                ];

                request.TipoAllaccio = esitoAppunt.AQP_TIPO_ALLACCIO_DA_REALIZZARE__c;
            } else {
                request.TipoServizio = caso.AQP_Tassonomia__r.AQP_Tipo_Servizio__c;
                if (caso.AQP_Processo__c.equalsIgnoreCase(AQP_Constants.NOME_PROCESSO_VOLTURA)) {
                    request.tipoAllaccio = caso.AQP_Tassonomia__r.AQP_Tipo_Allaccio__c;
                } else {
                    request.TipoAllaccio = ulterioriDettagli[0].AQP_Tipo_allaccio_da_realizzare__c;
                }
            }
            Case checkMigratoCase = [SELECT AQP_Sottocategoria__c, Parent.AQP_TICKET_ID__c, AQP_Migrato__c FROM Case WHERE id = :caso.id];
            if (checkMigratoCase.AQP_Migrato__c && checkMigratoCase.AQP_Sottocategoria__c == 'Nuovo Contratto') {
                //20241007
                request.IdTicket = checkMigratoCase.Parent.AQP_TICKET_ID__c;
                request.TipoLavoro = 'N';
            } else {
                request.TipoLavoro = caso.AQP_Tassonomia__r.AQP_Tipo_Lavoro__c;
            }
            if (ulterioriDettagli.size() > 0) {
                List<AQP_Ubicazione_Impianto__c> ubicazioneImpianti = ulterioriDettagli[0].Ubicazione_Impianti__r;
                if (ubicazioneImpianti.size() > 0 && caso.AQP_Categoria__c != 'Innovazione') {
                    request.Longitudine = ubicazioneImpianti[0].AQP_Longitutine__c;
                    request.Latitudine = ubicazioneImpianti[0].AQP_Latitudine__c;
                } else {
                    request.Longitudine = caso.AQP_Service_Point__r.AQP_Longitudine__c;
                    request.Latitudine = caso.AQP_Service_Point__r.AQP_Latitiudine__c;
                }
            }

            request.NomeIntestatario = caso.Account.AQP_Nome__c;
            request.CognomeIntestatario = caso.Account.AQP_Cognome__c;
            request.RagioneSocialeIntestatario = caso.Account.AQP_Ragione_Sociale__c;

            System.debug('REQ : ' + JSON.serialize(request));

            HttpRequest req = new HttpRequest();
            AQP_Integrazioni__c settings = AQP_Integrazioni__c.getInstance('AQP_primaData');
            req.setEndpoint(settings.AQP_Path__c);
            req.setTimeout(Integer.valueOf(settings.AQP_Timeout__c));
            req.setMethod(settings.AQP_Method__c);
            if (settings.isMock__c) {
                req.setHeader('x-mock-response-name', settings.AQP_Client_Id__c);
            } else {
                req.setHeader('Content-Type', 'application/json');
                req.setHeader('client_id', settings.AQP_Client_Id__c);
                req.setHeader('client_secret', settings.AQP_Client_Secret__c);
            }

            req.setBody(JSON.serialize(request));

            Http http = new Http();
            //Invoco il primaData
            response = http.send(req);
            System.debug('RES : ' + response.getBody());

            aQP_GeoCallSchemaController.responsePrimaData resp = (aQP_GeoCallSchemaController.responsePrimaData) JSON.deserialize(response.getBody(), aQP_GeoCallSchemaController.responsePrimaData.class);

            respMotore.respPrimaData = resp;
            if (resp.CodiceErrore != '000000') {
                respMotore.ESITO = 'KO';
                respMotore.MSG = 'PrimaData in KO';

                AQP_ErrorLogUtility.createErrorLog('aQP_GestioneAppUtilityController', 'getAppuntamentoAutomatico - primaData', JSON.serialize(request), response.getBody().replaceAll('\n', '').replaceAll('\r', ''), '', 'AQP_Log_RT');
                return respMotore;
            }

            aQP_GeoCallSchemaController.FasciaOraria fascia = new aQP_GeoCallSchemaController.FasciaOraria();
            fascia.idApp = resp.IdAppuntamentoAgenda;
            fascia.dataAppuntamento = resp.DataAppuntamento;
            fascia.fasciaDaApp = resp.FasciaDaAppuntamento;
            fascia.fasciaAApp = resp.FasciaAAppuntamento;

            Integer YYYY = Integer.valueOf(resp.DataAppuntamento.substring(0, 4));
            Integer MM = Integer.valueOf(resp.DataAppuntamento.substring(4, 6));
            Integer GG = Integer.valueOf(resp.DataAppuntamento.substring(6, 8));
            Integer HHA = Integer.valueOf(resp.FasciaAAppuntamento.substring(0, 2));
            Integer mmA = Integer.valueOf(resp.FasciaAAppuntamento.substring(2, 4));
            Integer HHDA = Integer.valueOf(resp.FasciaDaAppuntamento.substring(0, 2));
            Integer mmDA = Integer.valueOf(resp.FasciaDaAppuntamento.substring(2, 4));

            AQP_Appuntamento__c appuntamento = new AQP_Appuntamento__c(AQP_Case__c = caso.Id, AQP_Id_Appuntamento__c = resp.IdAppuntamentoAgenda, AQP_Stato__c = 'RISERVATO', AQP_Riservato__c = true, AQP_DATA_APPUNTAMENTO__c = resp.DataAppuntamento, AQP_FASCIA_A__c = resp.FasciaAAppuntamento, AQP_FASCIA_DA__c = resp.FasciaDaAppuntamento, AQP_Data_A__c = DateTime.newInstance(YYYY, MM, GG, HHA, mmA, 0), AQP_Data_Da__c = DateTime.newInstance(YYYY, MM, GG, HHDA, mmDA, 0), AQP_Concordato__c = '0');
            if (tipoRichiestaUbicazione.indexOf(caso.AQP_Macrocategoria__c) >= 0 && caso.AQP_Processo__c != 'Singolarizzazione') {
                if (caso.AQP_Categoria__c != 'Innovazione' && caso.AQP_Categoria__c != 'Voltura con Innovazione') {
                    appuntamento.AQP_TIPO_SERVIZIO__c = caso.AQP_Tassonomia__r.AQP_Tipo_Servizio__c;
                } else {
                    if (aQP_GestioneAppUtilityController.isAuto) {
                        appuntamento.AQP_TIPO_SERVIZIO__c = 'I';
                    } else {
                        appuntamento.AQP_TIPO_SERVIZIO__c = 'P';
                    }
                }
            } else {
                appuntamento.AQP_TIPO_SERVIZIO__c = caso.AQP_Tassonomia__r.AQP_Tipo_Servizio__c;
            }
            //Preparo la callout al confermaData con la response del primaData
            aQP_GeoCallSchemaController.requestConfermaAppuntamento bodyAppAuto = generaRequestConfermaAppuntamentoAutomatico(caso, fascia, appuntamento);

            HttpRequest reqAppAuto = new HttpRequest();
            AQP_Integrazioni__c settingsAppAuto = AQP_Integrazioni__c.getInstance('AQP_confermaData');
            reqAppAuto.setTimeout(Integer.valueOf(settingsAppAuto.AQP_Timeout__c));
            reqAppAuto.setMethod(settingsAppAuto.AQP_Method__c);
            if (settingsAppAuto.isMock__c) {
                reqAppAuto.setEndpoint(settingsAppAuto.MockEndpoint__c);
                reqAppAuto.setHeader('x-mock-response-name', settingsAppAuto.mockResponseName__c);
            } else {
                reqAppAuto.setEndpoint(settingsAppAuto.AQP_Path__c);
                reqAppAuto.setHeader('Content-Type', 'application/json');
                reqAppAuto.setHeader('client_id', settingsAppAuto.AQP_Client_Id__c);
                reqAppAuto.setHeader('client_secret', settingsAppAuto.AQP_Client_Secret__c);
            }

            reqAppAuto.setBody(JSON.serialize(bodyAppAuto));

            System.debug('REQ : ' + reqAppAuto.getBody());

            //Invoco il confermaData
            HttpResponse responseAppAuto = http.send(reqAppAuto);
            System.debug('RES : ' + responseAppAuto.getBody());
            aQP_GeoCallSchemaController.responseConfermaAppuntamento respAppAuto = (aQP_GeoCallSchemaController.responseConfermaAppuntamento) JSON.deserialize(responseAppAuto.getBody(), aQP_GeoCallSchemaController.responseConfermaAppuntamento.class);

            respMotore.respConfermaAppuntamento = respAppAuto;
            appuntamento.AQP_Stato__c = 'CONFERMATO';
            respMotore.ESITO = 'OK';
            if (respAppAuto.CodiceErrore != '000000') {
                appuntamento.AQP_Stato__c = 'KO CONFERMA DATA';

                respMotore.ESITO = 'KO';
                respMotore.MSG = 'ConfermaData in KO';

                AQP_ErrorLogUtility.createErrorLog('aQP_GestioneAppUtilityController', 'getAppuntamentoAutomatico - confermaData - KO', JSON.serialize(bodyAppAuto), responseAppAuto.getBody().replaceAll('\n', '').replaceAll('\r', ''), '', 'AQP_Log_RT');
            } else {
                AQP_ErrorLogUtility.createErrorLog('aQP_GestioneAppUtilityController', 'getAppuntamentoAutomatico - confermaData - OK', JSON.serialize(bodyAppAuto), responseAppAuto.getBody().replaceAll('\n', '').replaceAll('\r', ''), '', 'AQP_Log_RT');
            }
            insert appuntamento;
            return respMotore;
        } catch (Exception e) {
            System.debug(e.getMessage());
            respMotore.ESITO = 'KO';
            respMotore.MSG = e.getMessage();
            AQP_ErrorLogUtility.createErrorLog('aQP_GestioneAppUtilityController', 'getAppuntamentoAutomatico - KO APEX ', 'RESPONSE del PRIMA DATA --> ' + response.getBody().replaceAll('\n', '').replaceAll('\r', ''), 'APEX ERROR --> ' + e.getMessage(), String.valueof(e.getLineNumber()), 'AQP_Log_RT');
            return respMotore;
        }
    }
    //Metodo per gestire la response del servizio GetSlots
    @AuraEnabled
    public static Object asyncGetSlots(List<String> labels, Object state) {
        try {
            HttpResponse res = Continuation.getResponse(labels[0]);
            map<string, Object> stateObj = (map<string, Object>) state;
            aQP_GeoCallSchemaController.resposeGetSlot resp = (aQP_GeoCallSchemaController.resposeGetSlot) JSON.deserialize(res.getBody(), aQP_GeoCallSchemaController.resposeGetSlot.class);
            String req = (String) stateObj.get('request');
            System.debug('RESPONSE : ' + resp);
            Case caso = (Case) stateObj.get('caso');
            AQP_Appuntamento__c app = new AQP_Appuntamento__c();
            aQP_GeoCallSchemaController.FasciaOraria fasciaPrimaData = resp.fasciaPrimaData;
            if (fasciaPrimaData != null) {
                app.AQP_Id_Appuntamento__c = fasciaPrimaData.idApp;
                app.AQP_Case__c = caso.Id;
                Integer YYYY = Integer.valueOf(fasciaPrimaData.dataAppuntamento.substring(0, 4));
                Integer MM = Integer.valueOf(fasciaPrimaData.dataAppuntamento.substring(4, 6));
                Integer GG = Integer.valueOf(fasciaPrimaData.dataAppuntamento.substring(6, 8));
                Integer HHA = Integer.valueOf(fasciaPrimaData.fasciaAApp.substring(0, 2));
                Integer mmA = Integer.valueOf(fasciaPrimaData.fasciaAApp.substring(2, 4));
                Integer HHDA = Integer.valueOf(fasciaPrimaData.fasciaDaApp.substring(0, 2));
                Integer mmDA = Integer.valueOf(fasciaPrimaData.fasciaDaApp.substring(2, 4));
                app.AQP_Data_A__c = DateTime.newInstance(YYYY, MM, GG, HHA, mmA, 0);
                app.AQP_Data_Da__c = DateTime.newInstance(YYYY, MM, GG, HHDA, mmDA, 0);
                app.AQP_Stato__c = 'RISERVATO';
                app.AQP_Riservato__c = true;
                app.AQP_Id_Fascia__c = String.ValueOf(fasciaPrimaData.idFascia);
                if (tipoRichiestaUbicazione.indexOf(caso.AQP_Macrocategoria__c) >= 0 && caso.AQP_Processo__c != 'Singolarizzazione') {
                    if (caso.AQP_Categoria__c != 'Innovazione' && caso.AQP_Categoria__c != 'Voltura con Innovazione') {
                        app.AQP_TIPO_SERVIZIO__c = caso.AQP_Tassonomia__r.AQP_Tipo_Servizio__c;
                    } else {
                        if (aQP_GestioneAppUtilityController.isAuto) {
                            app.AQP_TIPO_SERVIZIO__c = 'I';
                        } else {
                            app.AQP_TIPO_SERVIZIO__c = 'P';
                        }
                    }
                } else {
                    app.AQP_TIPO_SERVIZIO__c = caso.AQP_Tassonomia__r.AQP_Tipo_Servizio__c;
                }
                insert app;
                caso.AQP_Data_proposta_gestore__c = Date.newInstance(YYYY, MM, GG);
                update caso;
            } else {
                AQP_ErrorLogUtility.createErrorLog('aQP_GestioneAppUtilityController', 'asyncGetSlots', req, JSON.serialize(resp), '', 'AQP_Log_RT');
            }
            system.debug('RESPONSE ASYNC : ' + res.getBody());
            return resp;
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('aQP_GestioneAppUtilityController', 'asyncGetSlots', null, e.getStackTraceString(), '', 'AQP_Log_RT');
            throw new AuraHandledException('Si è verificato un problema');
        }
    }

    public static string getFirstDateAppAuto(Case caso) {
        HttpRequest req = new HttpRequest();
        try {
            Integer requestTimeout = 10;
            aQP_GeoCallSchemaController.requestGetSlot request = new aQP_GeoCallSchemaController.requestGetSlot();
            request.codiceSocieta = 'AQP';
            request.codiceCA = caso.AQP_BillingAccount__r.AQP_Conto_Contrattuale__c;
            request.codiceBP = caso.Account.AQP_Business_Partner__c;
            request.idTicket = caso.AQP_TICKET_ID__c;
            request.dataTicket = '' + caso.AQP_Data_richiesta__c.year() + addZeroDate(caso.AQP_Data_richiesta__c.month()) + addZeroDate(caso.AQP_Data_richiesta__c.day());
            request.ticketMultiploPadre = caso.ParentId != null ? caso.Parent.AQP_TICKET_ID__c : caso.AQP_TICKET_ID__c;
            List<AQP_Ulteriori_Dettagli__c> ulterioriDettagli = [
                    SELECT id, AQP_Tipo_allaccio_da_realizzare__c, (SELECT id, AQP_Latitudine__c, AQP_Longitutine__c FROM Ubicazione_Impianti__r WHERE AQP_Tipo_Impianto__c = 'Integrato' OR AQP_Tipo_Impianto__c = 'Idrico')
                    FROM AQP_Ulteriori_Dettagli__c
                    WHERE AQP_Case__c = :caso.Id AND AQP_Stato__c = 'Chiuso'
            ];
            if (tipoRichiestaUbicazione.indexOf(caso.AQP_Macrocategoria__c) >= 0 && caso.AQP_Processo__c != 'Singolarizzazione') {
                if (caso.AQP_Categoria__c != 'Innovazione' && caso.AQP_Processo__c != AQP_Constants.NOME_PROCESSO_INNOVAZIONE_VOLTURA) {
                    request.tipoServizio = caso.AQP_Tassonomia__r.AQP_Tipo_Servizio__c;
                } else {
                    if (aQP_GestioneAppUtilityController.isAuto) {
                        request.tipoServizio = 'I';
                    } else {
                        request.tipoServizio = 'P';
                    }
                }
                request.tipoLavoro = caso.AQP_Tassonomia__r.AQP_Tipo_Lavoro__c;
                request.tipoAllaccio = ulterioriDettagli[0].AQP_Tipo_allaccio_da_realizzare__c;
            } else {
                request.tipoServizio = caso.AQP_Tassonomia__r.AQP_Tipo_Servizio__c;
                request.tipoLavoro = caso.AQP_Tassonomia__r.AQP_Tipo_Lavoro__c;
                request.tipoAllaccio = caso.AQP_Tassonomia__r.AQP_Tipo_Allaccio__c;
            }
            if (tipoRichiestaUbicazione.indexOf(caso.AQP_Macrocategoria__c) >= 0) {
                if (ulterioriDettagli.size() > 0) {
                    List<AQP_Ubicazione_Impianto__c> ubicazioneImpianti = ulterioriDettagli[0].Ubicazione_Impianti__r;
                    if (ubicazioneImpianti.size() > 0 && caso.AQP_Categoria__c != 'Innovazione' && caso.AQP_Processo__c != 'Singolarizzazione') {
                        request.longitudine = ubicazioneImpianti[0].AQP_Longitutine__c;
                        request.latitudine = ubicazioneImpianti[0].AQP_Latitudine__c;
                    } else {
                        request.longitudine = caso.AQP_Service_Point__r.AQP_Longitudine__c;
                        request.latitudine = caso.AQP_Service_Point__r.AQP_Latitiudine__c;
                    }
                }
            } else {
                request.longitudine = caso.AQP_Service_Point__r.AQP_Longitudine__c;
                request.latitudine = caso.AQP_Service_Point__r.AQP_Latitiudine__c;
            }

            request.CognomeIntestatario = caso.Account.AQP_Cognome__c;
            request.NomeIntestatario = caso.Account.AQP_Nome__c;
            request.ragSocialeIntestatario = caso.Account.AQP_Ragione_Sociale__c;
            request.dataUtile = '';
            request.fasciaOrariaUtile = '';
            AQP_Integrazioni__c settings = AQP_Integrazioni__c.getInstance('AQP_getSlot');
            req.setEndpoint(settings.AQP_Path__c);
            req.setTimeout(Integer.valueOf(settings.AQP_Timeout__c));
            req.setMethod(settings.AQP_Method__c);
            if (settings.isMock__c) {
                req.setHeader('x-mock-response-name', settings.AQP_Client_Id__c);
            } else {
                req.setHeader('Content-Type', 'application/json');
                req.setHeader('client_id', settings.AQP_Client_Id__c);
                req.setHeader('client_secret', settings.AQP_Client_Secret__c);
            }

            req.setBody(JSON.serialize(request));
            HTTP ht = new HTTP();
            HttpResponse response = ht.send(req);
            aQP_GeoCallSchemaController.resposeGetSlot resp = (aQP_GeoCallSchemaController.resposeGetSlot) JSON.deserialize(response.getBody(), aQP_GeoCallSchemaController.resposeGetSlot.class);
            AQP_Appuntamento__c app = new AQP_Appuntamento__c();
            aQP_GeoCallSchemaController.FasciaOraria fasciaPrimaData = resp.fasciaPrimaData;
            if (fasciaPrimaData != null) {
                app.AQP_Id_Appuntamento__c = fasciaPrimaData.idApp;
                app.AQP_Case__c = caso.Id;
                Integer YYYY_P = Integer.valueOf(fasciaPrimaData.dataAppuntamento.substring(0, 4));
                Integer MM_P = Integer.valueOf(fasciaPrimaData.dataAppuntamento.substring(4, 6));
                Integer GG_P = Integer.valueOf(fasciaPrimaData.dataAppuntamento.substring(6, 8));
                Integer HHA_P = Integer.valueOf(fasciaPrimaData.fasciaAApp.substring(0, 2));
                Integer mmA_P = Integer.valueOf(fasciaPrimaData.fasciaAApp.substring(2, 4));
                Integer HHDA_P = Integer.valueOf(fasciaPrimaData.fasciaDaApp.substring(0, 2));
                Integer mmDA_P = Integer.valueOf(fasciaPrimaData.fasciaDaApp.substring(2, 4));
                app.AQP_Data_A__c = DateTime.newInstance(YYYY_P, MM_P, GG_P, HHA_P, mmA_P, 0);
                app.AQP_Data_Da__c = DateTime.newInstance(YYYY_P, MM_P, GG_P, HHDA_P, mmDA_P, 0);
                app.AQP_Stato__c = 'RISERVATO';
                app.AQP_Riservato__c = true;
                app.AQP_Id_Fascia__c = String.ValueOf(fasciaPrimaData.idFascia);
                insert app;
                List<aQP_GeoCallSchemaController.FasciaOraria> elencoFasce = resp.elencoFasce;
                aQP_GeoCallSchemaController.FasciaOraria firstFasciaManuale = null;
                DateTime dateTimeFirstFasciaManuale = null;
                for (aQP_GeoCallSchemaController.FasciaOraria fo : elencoFasce) {
                    Integer YYYY = Integer.valueOf(fo.dataAppuntamento.substring(0, 4));
                    Integer MM = Integer.valueOf(fo.dataAppuntamento.substring(4, 6));
                    Integer GG = Integer.valueOf(fo.dataAppuntamento.substring(6, 8));
                    Integer HHA = Integer.valueOf(fo.fasciaAApp.substring(0, 2));
                    Integer mmA = Integer.valueOf(fo.fasciaAApp.substring(2, 4));
                    Integer HHDA = Integer.valueOf(fo.fasciaDaApp.substring(0, 2));
                    Integer mmDA = Integer.valueOf(fo.fasciaDaApp.substring(2, 4));
                    DateTime dtFascia = DateTime.newInstance(YYYY, MM, GG, HHA, mmA, 0);
                    Date dateFascia = dtFascia.date();
                    Date datePrimaData = app.AQP_Data_A__c.date().addDays(1);
                    if (dateFascia >= datePrimaData && (dtFascia < dateTimeFirstFasciaManuale || dateTimeFirstFasciaManuale == null)) {
                        dateTimeFirstFasciaManuale = dtFascia;
                        firstFasciaManuale = fo;
                    }
                }
                string dataprimafascia = YYYY_P + '' + addZeroDate(MM_P) + '' + addZeroDate(GG_P);
                string orarioDaPrima = addZeroDate(HHDA_P) + '' + addZeroDate(mmDA_P);
                string orarioAPrima = addZeroDate(HHA_P) + '' + addZeroDate(mmA_P);
                salvaAppuntamentoConfermaMotore(caso, firstFasciaManuale, app.AQP_Id_Fascia__c, dataprimafascia, orarioDaPrima, orarioAPrima, '0');
            } else {
                AQP_ErrorLogUtility.createErrorLog('aQP_GestioneAppUtilityController', 'asyncGetSlots', req.getBody(), JSON.serialize(resp), '', 'AQP_Log_RT');
            }
            return 'OK';
        } catch (Exception e) {
            aQP_GeoCallSchemaController.responseConfermaAppuntamento resp = new aQP_GeoCallSchemaController.responseConfermaAppuntamento();
            AQP_ErrorLogUtility.createErrorLog('AQP_GestioneAppUtilityController', 'ConfermaAppuntamento', req.getBody(), (e.getMessage()), 'Errore Grave', 'AQP_Log_RT');

            return 'KO';
        }
    }

    public static aQP_GeoCallSchemaController.responseConfermaAppuntamento ConfermaAppuntamentoSync(Case caso, aQP_GeoCallSchemaController.FasciaOraria fascia, AQP_Appuntamento__c appAperto, AQP_Appuntamento__c appDaConfermare) {
        try {
            Http http = new Http();
            // GESTIONE REQUEST CONFERMA-APPUNTAMENTO
            requestConfApp = generaRequestConfermaAppuntamento(caso, fascia, appAperto);

            HttpRequest req = new HttpRequest();
            AQP_Integrazioni__c settings = AQP_Integrazioni__c.getInstance('AQP_confermaData');
            req.setTimeout(Integer.valueOf(settings.AQP_Timeout__c));
            req.setMethod(settings.AQP_Method__c);
            if (settings.isMock__c) {
                req.setEndpoint(settings.MockEndpoint__c);
                req.setHeader('x-mock-response-name', settings.mockResponseName__c);
            } else {
                req.setEndpoint(settings.AQP_Path__c);
                req.setHeader('Content-Type', 'application/json');
                req.setHeader('client_id', settings.AQP_Client_Id__c);
                req.setHeader('client_secret', settings.AQP_Client_Secret__c);
            }
            req.setBody(JSON.serialize(requestConfApp));

            System.debug('REQ : ' + req.getBody());

            HttpResponse response = http.send(req);
            //GESTIONE RESPONSE
            System.debug('RES : ' + response.getBody());
            aQP_GeoCallSchemaController.responseConfermaAppuntamento resp = (aQP_GeoCallSchemaController.responseConfermaAppuntamento) JSON.deserialize(response.getBody(), aQP_GeoCallSchemaController.responseConfermaAppuntamento.class);

            if (resp.CodiceErrore == '000000') {
                List<AQP_Appuntamento__c> listaToUpsert = new List<AQP_Appuntamento__c>();
                Boolean flagPrimaData = appDaConfermare.AQP_Riservato__c;
                if (appAperto.Id != null) {
                    appAperto.AQP_Stato__c = 'ANNULLATO';
                    listaToUpsert.add(appAperto);
                }
                if (appDaConfermare.Id != null) {
                    appDaConfermare.AQP_Stato__c = 'CONFERMATO';
                    appDaConfermare.AQP_Causale_Esito__c = '';
                    appDaConfermare.AQP_Id_Appuntamento__c = resp.IdAppuntamento;
                    appDaConfermare.AQP_Riservato__c = false;
                    listaToUpsert.add(appDaConfermare);
                }
                System.debug(JSON.serialize(listaToUpsert));
                upsert listaToUpsert;
                if (fascia.idApp != null) {
                    if (tipoRichiestaUbicazione.indexOf(caso.AQP_Macrocategoria__c) >= 0) {
                        //List<AQP_AreraMilestoneItem__c> arera24 = [SELECT DataScadenzaIndicatore__c, Indicatore_Arera__r.Name FROM AQP_AreraMilestoneItem__c WHERE Indicatore_Arera__r.Name = 'IA24AP' LIMIT 1];
                        List<AQP_AreraMilestoneItem__c> arera0506 = [
                                SELECT DataScadenzaIndicatore__c, Indicatore_Arera__r.Name
                                FROM AQP_AreraMilestoneItem__c
                                WHERE (Indicatore_Arera__r.Name = 'IA05CS' OR Indicatore_Arera__r.Name = 'IA06CS' OR Indicatore_Arera__r.Name = 'IA05CS-IA06CS') AND Case__c = :caso.Id
                                LIMIT 1
                        ];
                        Integer YYYY = Integer.valueOf(appDaConfermare.AQP_Data_A__c.year());
                        Integer MM = Integer.valueOf(appDaConfermare.AQP_Data_A__c.month());
                        Integer GG = Integer.valueOf(appDaConfermare.AQP_Data_A__c.day());
                        Date dataApp = Date.newInstance(YYYY, MM, GG);
                        Date IA24Limit = Date.newInstance(caso.AQP_Data_richiesta__c.year(), caso.AQP_Data_richiesta__c.month(), caso.AQP_Data_richiesta__c.day());
                        String dayIA24 = System.Label.AQP_Giorni_IA24;
                        Integer dayIA24Dec;
                        if (dayIA24 != null) {
                            dayIA24Dec = Integer.valueOf(dayIA24);
                            IA24Limit.addDays(dayIA24Dec);
                        }
                        if (!flagPrimaData) {
                            if (dataApp.daysBetween(IA24Limit) < 0) {
                                caso.AQP_Escludi_IA24__c = true;
                                caso.AQP_Data_oltre_scadenza_gestore__c = false;
                                caso.AQP_Data_oltre_scadenza_cliente__c = true;
                            } else {
                                caso.AQP_Escludi_IA24__c = false;
                                caso.AQP_Data_oltre_scadenza_gestore__c = false;
                                caso.AQP_Data_oltre_scadenza_cliente__c = false;
                            }
                            if (arera0506.size() > 0 && dataApp.daysBetween(arera0506[0].DataScadenzaIndicatore__c) < 0) {
                                caso.AQP_Escludi_IA05_IA06__c = true;
                            } else {
                                caso.AQP_Escludi_IA05_IA06__c = false;
                            }
                        } else {
                            if (dataApp.daysBetween(IA24Limit) < 0) {
                                caso.AQP_Escludi_IA24__c = true;
                                caso.AQP_Data_oltre_scadenza_gestore__c = true;
                                caso.AQP_Data_oltre_scadenza_cliente__c = false;
                            } else {
                                caso.AQP_Escludi_IA24__c = false;
                                caso.AQP_Data_oltre_scadenza_gestore__c = false;
                                caso.AQP_Data_oltre_scadenza_cliente__c = false;
                            }
                        }
                    }
                }
                if (appDaConfermare != null && appDaConfermare.AQP_Data_A__c != null) {
                    caso.AQP_Data_Appuntamento_Riservato__c = appDaConfermare.AQP_Data_A__c.date();
                }
                update caso;
                AQP_ErrorLogUtility.createErrorLog('AQP_GestioneAppUtilityController', 'ConfermaAppuntamento', JSON.serialize(requestConfApp), JSON.serialize(resp), 'OK', 'AQP_Log_RT');
            } else {
                appDaConfermare.AQP_Stato__c = 'KO CONFERMA DATA';
                appDaConfermare.AQP_Causale_Esito__c = resp.DescrizioneErrore;
                update appDaConfermare;
                AQP_ErrorLogUtility.createErrorLog('AQP_GestioneAppUtilityController', 'ConfermaAppuntamento', JSON.serialize(requestConfApp), JSON.serialize(resp), 'Errore Grave', 'AQP_Log_RT');
                return resp;
            }

            return resp;
        } catch (Exception e) {
            System.debug(e.getStackTraceString());
            aQP_GeoCallSchemaController.responseConfermaAppuntamento resp = new aQP_GeoCallSchemaController.responseConfermaAppuntamento();
            AQP_ErrorLogUtility.createErrorLog('AQP_GestioneAppUtilityController', 'ConfermaAppuntamento', JSON.serialize(requestConfApp), (e.getMessage()), 'Errore Grave', 'AQP_Log_RT');

            //resp.result = new aQP_GeoCallSchemaController.Esito();
            resp.CodiceErrore = 'KO';
            resp.DescrizioneErrore = 'Si è verificato un problema.';
            return resp;
        }
    }

    @AuraEnabled
    public static string salvaAppuntamentoConfermaMotore(Case caso, aQP_GeoCallSchemaController.FasciaOraria fascia, string idapp, string dataPrimaData, string daPrimaData, string aPrimaData, string concordato) {
        try {
            AQP_Appuntamento__c app = salvaAppuntamento(caso, fascia, idapp, dataPrimaData, daPrimaData, aPrimaData, concordato);
            if (app.Id != null) {
                return 'OK';
            } else {
                return 'KO';
            }
        } catch (Exception e) {
            return 'KO';
        }
    }

    /*@AuraEnabled(Continuation=true)
    public static Object confermaAppuntamento(Case caso, aQP_GeoCallSchemaController.FasciaOraria fascia, string idapp, string dataPrimaData, string daPrimaData, string aPrimaData, string concordato) {
        AQP_Appuntamento__c appAperto = new AQP_Appuntamento__c();
        try {
            System.debug(fascia);
            Integer requestTimeout = 10;
            Continuation con = new Continuation(requestTimeout);
            con.continuationMethod = 'asyncConfermaApp';

            appAperto = [SELECT id, AQP_Concordato__c, AQP_Id_Appuntamento__c, AQP_Data_A__c, AQP_Data_Da__c, AQP_Stato__c, AQP_Id_Fascia__c, AQP_Fascia_da_App_Riservato__c, AQP_Fascia_A_App_Riservato__c, AQP_Data_Appuntamento_Riservato__c, AQP_Id_App_Prima_Data__c FROM AQP_Appuntamento__c WHERE AQP_Case__c = :caso.Id AND AQP_Stato__c = 'CONFERMATO' LIMIT 1];
            fascia.dataAppuntamento = '' + '' + appAperto.AQP_Data_A__c.year() + addZeroDate(appAperto.AQP_Data_A__c.month()) + addZeroDate(appAperto.AQP_Data_A__c.day());
            fascia.fasciaAApp = '' + addZeroDate(appAperto.AQP_Data_A__c.hour()) + addZeroDate(appAperto.AQP_Data_A__c.minute());
            fascia.fasciaDaApp = '' + addZeroDate(appAperto.AQP_Data_Da__c.hour()) + addZeroDate(appAperto.AQP_Data_Da__c.minute());
            fascia.idApp = appAperto.AQP_Id_Appuntamento__c;
            // GESTIONE REQUEST CONFERMA-APPUNTAMENTO
            requestConfApp = generaRequestConfermaAppuntamento(caso, fascia, appAperto);
            Http http = new Http();
            HttpRequest req = new HttpRequest();
            AQP_Integrazioni__c settings = AQP_Integrazioni__c.getInstance('AQP_confermaData');
            req.setEndpoint(settings.AQP_Path__c);
            req.setTimeout(Integer.valueOf(settings.AQP_Timeout__c));
            req.setMethod(settings.AQP_Method__c);
            if (settings.isMock__c) {
                req.setHeader('x-mock-response-name', settings.AQP_Client_Id__c);
            } else {
                req.setHeader('Content-Type', 'application/json');
                req.setHeader('client_id', settings.AQP_Client_Id__c);
                req.setHeader('client_secret', settings.AQP_Client_Secret__c);
            }
            req.setBody(JSON.serialize(requestConfApp));
            HttpResponse response = http.send(req);
            map<String, Object> stateConfermaApp = new Map<String, Object>();
            stateConfermaApp.put('req', requestConfApp);
            stateConfermaApp.put('caso', caso);
            con.state = stateConfermaApp;
            //con.state = JSON.serialize(requestConfApp);
            //For ApexTesting
            continuationLabel = con.addHttpRequest(req);
            return con;
        } catch (Exception e) {
            System.debug(e.getStackTraceString());
            aQP_GeoCallSchemaController.responseConfermaAppuntamento resp = new aQP_GeoCallSchemaController.responseConfermaAppuntamento();
            //resp.result = new aQP_GeoCallSchemaController.Esito();
            appAperto = [SELECT id, AQP_Id_Appuntamento__c FROM AQP_Appuntamento__c WHERE AQP_Case__c = :caso.Id AND AQP_Stato__c = 'DA CONFERMARE' LIMIT 1];
            if (appAperto.Id != null) {
                delete appAperto;
            }
            resp.CodiceErrore = 'KO';
            resp.DescrizioneErrore = 'Si è verificato un problema.';
            return resp;
        }
    }

    //Metodo per gestire la response del servizio Conferma Appuntamento
    @AuraEnabled
    public static Object asyncConfermaApp(List<String> labels, Object state) {
        AQP_Appuntamento__c appAperto = new AQP_Appuntamento__c();
        AQP_Appuntamento__c appdaConfermare = new AQP_Appuntamento__c();
        try {
            HttpResponse res = Continuation.getResponse(labels[0]);
            aQP_GeoCallSchemaController.responseConfermaAppuntamento resp = (aQP_GeoCallSchemaController.responseConfermaAppuntamento) JSON.deserialize(res.getBody(), aQP_GeoCallSchemaController.responseConfermaAppuntamento.class);
            //aQP_GeoCallSchemaController.requestConfermaAppuntamento req = (aQP_GeoCallSchemaController.requestConfermaAppuntamento) JSON.deserialize((string) state, aQP_GeoCallSchemaController.requestConfermaAppuntamento.class);
            map<string, Object> stateObj = (map<string, Object>) state;
            aQP_GeoCallSchemaController.requestConfermaAppuntamento req = (aQP_GeoCallSchemaController.requestConfermaAppuntamento) stateObj.get('req');
            Case caso = (Case) stateObj.get('caso');
            List<AQP_Appuntamento__c> appsAperti = [SELECT id, AQP_Concordato__c, AQP_Id_Appuntamento__c, AQP_Data_A__c, AQP_Data_Da__c, AQP_Stato__c, AQP_Id_Fascia__c, AQP_Fascia_da_App_Riservato__c, AQP_Fascia_A_App_Riservato__c, AQP_Data_Appuntamento_Riservato__c, AQP_Id_App_Prima_Data__c FROM AQP_Appuntamento__c WHERE AQP_Case__c = :caso.Id AND (AQP_Stato__c = 'CONFERMATO' OR AQP_Stato__c = 'DA CONFERMARE')];

            if (appsAperti.size() > 0) {
                for (AQP_Appuntamento__c app : appsAperti) {
                    if (app.AQP_Stato__c == 'CONFERMATO') {
                        appAperto = app;
                    } else if (app.AQP_Stato__c == 'DA CONFERMARE') {
                        appDaConfermare = app;
                    }
                }
            }
            System.debug(JSON.serialize(req));
            if (resp.CodiceErrore == '000000') {
                List<AQP_Appuntamento__c> listaToUpsert = new List<AQP_Appuntamento__c>();
                if (appAperto.Id != null) {
                    appAperto.AQP_Stato__c = 'ANNULLATO';
                    listaToUpsert.add(appAperto);
                }
                if (appDaConfermare.Id != null) {
                    appDaConfermare.AQP_Stato__c = 'CONFERMATO';
                    appDaConfermare.AQP_Id_Appuntamento__c = resp.IdAppuntamento;
                    listaToUpsert.add(appDaConfermare);
                }
                System.debug(JSON.serialize(listaToUpsert));
                upsert listaToUpsert;
            } else {
                if (appDaConfermare.AQP_Stato__c != 'RISERVATO') {
                    appDaConfermare.AQP_Stato__c = 'KO CONFERMA DATA';
                }
                update appDaConfermare;
                AQP_ErrorLogUtility.createErrorLog('AQP_GestioneAppUtilityController', 'ConfermaAppuntamento', JSON.serialize(req), JSON.serialize(resp), 'Errore Grave', 'AQP_Log_RT');
                return resp;
            }
            return resp;
        } catch (Exception e) {
            system.debug(e.getStackTraceString());
            if (appDaConfermare.Id != null) {
                delete appDaConfermare;
            }
            throw new AuraHandledException('Si è verificato un problema');
        }
    }
*/
    public static aQP_GeoCallSchemaController.requestConfermaAppuntamento generaRequestConfermaAppuntamento(Case caso, aQP_GeoCallSchemaController.FasciaOraria fascia, AQP_Appuntamento__c appAperto) {
        aQP_GeoCallSchemaController.requestConfermaAppuntamento req = new aQP_GeoCallSchemaController.requestConfermaAppuntamento();
        //INFO CONFERMA APP GENERICHE
        caso = [
                SELECT
                        id,
                        AQP_ID_Ticket_SOL__c,
                        AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.AQP_MobilePhone__c,
                        AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.AQP_Frazione__c,
                        AQP_Abitato__r.AQP_Divisione__c,
                        AQP_Abitato__r.AQP_Magazzino__c,
                        AQP_Contract__r.AQP_Operando_AF_CLI_STA__c,
                        AQP_Processo__c,
                        AQP_Categoria__c,
                        AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.AQP_Casella_Postale__c,
                        AQP_Tassonomia__r.AQP_Tipo_Servizio__c,
                        Account.AQP_Categoria__c,
                        Account.AQP_Codice_Fiscale_Numerico__c,
                        Account.Name,
                        Account.AQP_Cognome__c,
                        Account.AQP_Nome__c,
                        AQP_Email_Ricontatto__c,
                        AQP_Macrocategoria__c,
                        AQP_Tassonomia__r.AQP_Tipo_Allaccio__c,
                        AQP_Tassonomia__r.AQP_Tipo_Lavoro__c,
                        AQP_BillingAccount__r.name,
                        Account.AQP_Sesso__c,
                        Account.RecordType.DeveloperName,
                        Account.AQP_Luogo_di_nascita__c,
                        Account.AQP_Data_di_nascita__c,
                        Contact.lastname,
                        AQP_Numero_Ricontatto__c,
                        Contact.AQP_codice_fiscale__c,
                        ParentId,
                        Parent.AQP_TICKET_ID__c,
                        Parent.AQP_Service_Point__r.vlocity_cmt__ServicePointNumber__c,
                        AQP_Service_point__r.AQP_Posizione_Contatore__c,
                        description,
                        AQP_Service_point__r.vlocity_cmt__ServicePointNumber__c,
                        AQP_Contract__r.AQP_Numero_Contratto__c,
                        Contact.firstname,
                        Account.AQP_Tipo_di_tassa__c,
                        Account.AQP_Partita_IVA__c,
                        Account.AQP_Codice_Fiscale__c,
                        Account.AQP_Numero_Identificativo_Iscrizione_Di__c,
                        Account.AQP_Numero_Identificativo_Iscrizione__c,
                        Account.AQP_Ragione_Sociale__c,
                        AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.vlocity_cmt__StreetAddress__c,
                        AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.AQP_Phone__c,
                        AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.vlocity_cmt__UnitNumber__c,
                        AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.vlocity_cmt__Floor__c,
                        AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.AQP_Fax__c,
                        AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.vlocity_cmt__State__c,
                        AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.vlocity_cmt__Country__c,
                        AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.vlocity_cmt__PostalCode__c,
                        AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.AQP_Presso_c_o__c,
                        AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.vlocity_cmt__AlternateStreetAddress__c,
                        AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.vlocity_cmt__City__c,
                        Account.vlocity_cmt__PremisesId__r.vlocity_cmt__StreetAddress__c,
                        Account.vlocity_cmt__PremisesId__r.AQP_Phone__c,
                        Account.vlocity_cmt__PremisesId__r.vlocity_cmt__UnitNumber__c,
                        Account.vlocity_cmt__PremisesId__r.vlocity_cmt__Floor__c,
                        Account.vlocity_cmt__PremisesId__r.AQP_Fax__c,
                        Account.vlocity_cmt__PremisesId__r.vlocity_cmt__State__c,
                        Account.vlocity_cmt__PremisesId__r.vlocity_cmt__Country__c,
                        Account.vlocity_cmt__PremisesId__r.vlocity_cmt__PostalCode__c,
                        Account.vlocity_cmt__PremisesId__r.AQP_Presso_c_o__c,
                        Account.vlocity_cmt__PremisesId__r.vlocity_cmt__AlternateStreetAddress__c,
                        Account.vlocity_cmt__PremisesId__r.vlocity_cmt__City__c,
                        Account.AQP_Regime_IVA__c,
                        Account.AQP_business_partner__c,
                        AQP_ticket_id__c,
                        AQP_Data_Richiesta__c,
                        Account.vlocity_cmt__PremisesId__r.AQP_MobilePhone__c,
                        Account.vlocity_cmt__PremisesId__r.AQP_Frazione__c,
                        AQP_Contract__r.AQP_Comune_immobile_da_servire__c,
                        AQP_Contract__r.vlocity_cmt__ContractType__c,
                        AQP_Contract__r.AQP_Uso_Servizio__c,
                        AQP_Contract__r.AQP_Settore_Industriale__c,
                        AQP_Contract__r.AQP_Operando_AF_NUMCO__c,
                        AQP_Contract__r.AQP_Operando_AF_MODCO__c,
                        AQP_Contract__r.AQP_Operando_AR_QREFL__c,
                        AQP_Service_point__c,
                        AQP_Abitato__r.AQP_LIVELLOGESTIONESCARICOABITATO__c,
                        AQP_Service_Point__r.AQP_Oggetto_Allacciamento__c,
                        AQP_Nuovo_Allaccio_Figlio__c,
                        AQP_Service_Point__r.AQP_Sede_Allacciamento__c,
                        RecordTypeId,
                        Status,
                        AQP_Migrato__c,
                        Parent.RecordTypeId,
                        Parent.Status,
                        Parent.AQP_Migrato__c,
                        Parent.AQP_Tassonomia__r.AQP_Tipo_Lavoro__c, AQP_BillingAccount__r.AQP_Conto_Contrattuale__c
                FROM Case
                WHERE Id = :caso.Id
                LIMIT 1
        ];
        //,AQP_Indirizzo_Pec_CC__c
        List<AQP_Ulteriori_Dettagli__c> ulterioriDettagli = [
                SELECT
                        id,
                        AQP_Non_Accatastato__c,
                        AQP_ComuneConcessione__r.Name,
                        AQP_Uso_Servizio__c,
                        AQP_Non_Accatastabile__c,
                        AQP_Nr_Autorizzazione_AUA__c,
                        AQP_Data_rilascio_AUA__c,
                        AQP_Codice_Ateco__r.AQP_Codice_Ateco__c,
                        (
                                SELECT id, AQP_Info_Manto_Stradale__r.AQP_Altro__c, AQP_Reparto__r.AQP_Codice_Zona_Stagionale__c, AQP_Latitudine__c, AQP_Longitutine__c, impianto__c, AQP_Via4__c, AQP_Via__c, AQP_Localita__c, AQP_Provincia__c, Civico__c, Sotto_Civico__c, AQP_Stradario__r.AQP_ID_Codice_Tratto_Via__c
                                FROM Ubicazione_Impianti__r
                                WHERE AQP_Tipo_Impianto__c = 'Integrato' OR AQP_Tipo_Impianto__c = 'Idrico'
                        ),
                        AQP_Codice__c,
                        AQP_Foglio_di_mappa__c,
                        AQP_Il__c,
                        AQP_Nr_Componenti_familiari__c,
                        AQP_Nr_Autorizzazione__c,
                        AQP_Comune__r.Name,
                        AQP_Comune_concessione__c,
                        AQP_Data_rilascio_concessione__c,
                        AQP_Nr_Concessione_edilizia__c,
                        AQP_Subalterno_particella__c,
                        AQP_Particella__c,
                        AQP_Sezione_urbana__c,
                        AQP_Tipo_allaccio_da_realizzare__c,
                        AQP_Desc_Tipo_Impianto__c,
                        AQP_Moduli_Impegnativi_Contr_Nr__c,
                        AQP_Tipo_di_scarico__c,
                        AQP_Uso_AQP__c,
                        AQP_Immobile__c
                FROM AQP_Ulteriori_Dettagli__c
                WHERE AQP_Case__c = :caso.Id AND AQP_Stato__c = 'Chiuso'
        ];
        List<vlocity_cmt__ServicePoint__c> sp = [
                SELECT
                        id,
                        AQP_Accessibilita_Contatore__c,
                        AQP_Posizione_Contatore__c,
                        vlocity_cmt__ServicePointNumber__c,
                        (
                                SELECT id, vlocity_cmt__SerialNumber__c, AQP_Sede_Tecnica__c, vlocity_cmt__PremiseId__r.vlocity_cmt__Floor__c, vlocity_cmt__PremiseId__r.vlocity_cmt__UnitNumber__c, vlocity_cmt__PremiseId__r.vlocity_cmt__StreetAddress__c, vlocity_cmt__PremiseId__r.vlocity_cmt__City__c
                                FROM vlocity_cmt__InventoryItems__r
                                WHERE vlocity_cmt__Status__c = 'I0100' AND RecordType.DeveloperName = 'AQP_Contatore'
                        ),
                        vlocity_cmt__PremisesId__r.AQP_Frazione__c,
                        AQP_Subparticella_Subparticella__c,
                        AQP_Particella_Catastale__c,
                        AQP_Foglio_Catastale__c,
                        AQP_Sezione_Urbana__c,
                        AQP_Codice_Catastale_Ubicazione__c,
                        vlocity_cmt__InstallationType__c,
                        vlocity_cmt__PremisesId__r.vlocity_cmt__Floor__c,
                        vlocity_cmt__PremisesId__r.vlocity_cmt__UnitNumber__c,
                        vlocity_cmt__PremisesId__r.vlocity_cmt__StreetAddress__c,
                        vlocity_cmt__PremisesId__r.vlocity_cmt__City__c,
                        AQP_Latitiudine__c,
                        AQP_Longitudine__c
                FROM vlocity_cmt__ServicePoint__c
                WHERE Id = :caso.AQP_Service_point__c
        ];
        //AQP_Codice_Ateco__c,AQP_Tipo_lavoro__c,AQP_Tipo_servizio__c
        req.codiceSocieta = 'AQP';
        req.CodiceCA = caso.AQP_BillingAccount__r.AQP_Conto_Contrattuale__c;
        if (String.isEmpty(caso.Account.AQP_Business_Partner__c) && caso.AQP_Processo__c.equalsIgnoreCase(AQP_Constants.NOME_PROCESSO_VOLTURA)) {
            req.CodiceBP = generateBPTempCode();
        } else {
            req.CodiceBP = caso.Account.AQP_Business_Partner__c;
        }
        req.IdTicketACS = caso.AQP_TICKET_ID__c;
        req.IdTicketSOL = caso.AQP_ID_Ticket_SOL__c; //LDRAGO per OpCreate
        if (String.isNotBlank(caso.AQP_ID_Ticket_SOL__c)) {
            req.DataTicketSOL = AQP_Utility.da10a8(caso.AQP_Data_Richiesta__c);
        }
        req.DataTicketACS = '' + caso.AQP_Data_richiesta__c.year() + addZeroDate(caso.AQP_Data_richiesta__c.month()) + addZeroDate(caso.AQP_Data_richiesta__c.day());
        if (tipoRichiestaUbicazione.indexOf(caso.AQP_Macrocategoria__c) >= 0 && caso.AQP_Processo__c != 'Singolarizzazione') {
            req.ticketMultiploPadre = caso.ParentId != null ? caso.Parent.AQP_TICKET_ID__c : '';
            if (caso.AQP_Categoria__c != 'Innovazione') {
                req.tipoServizio = caso.AQP_Tassonomia__r.AQP_Tipo_Servizio__c;
            } else {
                if (aQP_GestioneAppUtilityController.isAuto) {
                    req.tipoServizio = 'I';
                } else {
                    req.tipoServizio = 'P';
                }
            }
            if (caso.ParentId != null && caso.RecordTypeId == AQP_Constants.NUOVO_CONTRATTO_RECORDTYPEID && caso.Status != AQP_Constants.CASE_STATO_CHIUSO && caso.AQP_Migrato__c == true && caso.Parent.RecordTypeId == AQP_Constants.NUOVO_ALLACCIO_MIGRATO_RECORDTYPEID && caso.Parent.Status == AQP_Constants.CASE_STATO_CHIUSO && caso.Parent.AQP_Migrato__c == true) {
                req.tipoLavoro = caso.Parent.AQP_Tassonomia__r.AQP_Tipo_Lavoro__c;
                req.idTicket = caso.Parent.AQP_TICKET_ID__c;
            } else {
                req.tipoLavoro = caso.AQP_Tassonomia__r.AQP_Tipo_Lavoro__c;
            }
            //req.tipoLavoro = caso.AQP_Tassonomia__r.AQP_Tipo_Lavoro__c;
            req.tipoAllaccio = ulterioriDettagli[0].AQP_Tipo_allaccio_da_realizzare__c;
        } else {
            req.tipoServizio = caso.AQP_Tassonomia__r.AQP_Tipo_Servizio__c;
            req.tipoLavoro = caso.AQP_Tassonomia__r.AQP_Tipo_Lavoro__c;
            req.tipoAllaccio = caso.AQP_Tassonomia__r.AQP_Tipo_Allaccio__c;
        }
        if (appAperto != null && appAperto.Id != null) {
            req.IdAppuntamentoAgenda = Integer.valueOf(appAperto.AQP_Id_Appuntamento__c);
        }
        if (fascia != null) {
            if (fascia.idApp != null) {
                req.IdAppuntamentoAgenda = Integer.valueOf(fascia.idApp); //LDRAGO
            }
            req.DataAppuntamento = fascia.dataAppuntamento;
            req.FasciaAAppuntamento = fascia.fasciaAApp;
            req.FasciaDaAppuntamento = fascia.fasciaDaApp;
            //req.IdFasciaGeocall = fascia.idFascia;
            if (fascia.idFascia != null) {
                req.IdFasciaGeocall = Integer.ValueOf(fascia.idFascia); //LDRAGO
            }
        }
        req.ConSopralluogo = req.TipoServizio == 'P' ? '1' : '0';
        if (appDaConf.id != null) {
            req.ConPresenzaCliente = appDaConf.AQP_Concordato__c;
        }
        DateTime dt = System.now();
        string dataoraNow = '' + dt.year() + addZeroDate(dt.month()) + addZeroDate(dt.day()) + addZeroDate(dt.hour()) + addZeroDate(dt.minute()) + addZeroDate(dt.second());
        req.DataOraRicezioneRichiesta = dataoraNow;

        //[START MOD RM 03/04/2024]  @Author:r.mauriello@almaviva.it @Description:BG-001118
        if (caso.AQP_Nuovo_Allaccio_Figlio__c == true && caso.AQP_Service_Point__c != null && caso.AQP_Service_Point__r.AQP_Sede_Allacciamento__c != null) {
            req.CodiceUbicazioneApparecchiaturaAcqua = caso.AQP_Service_Point__r.AQP_Sede_Allacciamento__c;
        }
        //[END MOD RM 03/04/2024] @Author:r.mauriello@almaviva.it @Description:BG-001118

        if (tipoRichiestaUbicazione.indexOf(caso.AQP_Macrocategoria__c) >= 0 && caso.AQP_Processo__c != 'Singolarizzazione') {
            if (ulterioriDettagli.size() > 0) {
                req.TipoImpianto = ulterioriDettagli[0].AQP_Desc_Tipo_Impianto__c; //vlocity_cmt__ServicePoint__c.vlocity_cmt__InstallationType__c
                req.NModuliContrattuali = String.valueOf(ulterioriDettagli[0].AQP_Moduli_Impegnativi_Contr_Nr__c); //Contratto .AQP_Operando_AF_NUMCO__c
                req.Tiposcarico = ulterioriDettagli[0].AQP_Tipo_di_scarico__c; //??
                req.UsoDelServizio = ulterioriDettagli[0].AQP_Uso_Servizio__c; //??f
                req.TipoConcessioneEdilizia = ulterioriDettagli[0].AQP_Immobile__c;
                req.NumeroConcessioneEdilizia = String.valueOf(ulterioriDettagli[0].AQP_Nr_Concessione_edilizia__c);
                if (ulterioriDettagli[0].AQP_Data_rilascio_concessione__c != null) {
                    req.DataConcessioneEdilizia = '' + ulterioriDettagli[0].AQP_Data_rilascio_concessione__c.year() + addZeroDate(ulterioriDettagli[0].AQP_Data_rilascio_concessione__c.month()) + addZeroDate(ulterioriDettagli[0].AQP_Data_rilascio_concessione__c.day());
                }
                req.ComuneConcessioneEdilizia = ulterioriDettagli[0].AQP_ComuneConcessione__r.Name;
                //[START MOD 20/12/2023] @Author: Carmine Calvanese @Description:BG-000688
                req.NumeroAutorizzazioneScarico = String.valueOf(ulterioriDettagli[0].AQP_Nr_Autorizzazione_AUA__c);
                if (ulterioriDettagli[0].AQP_Data_rilascio_AUA__c != null) {
                    req.DataAutorizzazioneScarico = AQP_Utility.Da10a8(ulterioriDettagli[0].AQP_Data_rilascio_AUA__c); //LDRAGO
                }
                //[END MOD 20/12/2023] @Author: Carmine Calvanese @Description:BG-000688
                req.ComuneCatastale = ulterioriDettagli[0].AQP_Comune__r.Name; //Query su Comuni Catastali
                req.CodiceComuneCatastale = ulterioriDettagli[0].AQP_Codice__c; //vlocity_cmt__ServicePoint__c.AQP_Codice_Catastale_Ubicazione__c
                req.SezioneUrbana = ulterioriDettagli[0].AQP_Sezione_urbana__c; //vlocity_cmt__ServicePoint__c.AQP_Sezione_Urbana__c
                req.Foglio = String.valueOf(ulterioriDettagli[0].AQP_Foglio_di_mappa__c); //vlocity_cmt__ServicePoint__c.AQP_Foglio_Catastale__c
                req.Particella = String.valueOf(ulterioriDettagli[0].AQP_Particella__c); //vlocity_cmt__ServicePoint__c.AQP_Particella_Catastale__c
                req.Sub = String.valueOf(ulterioriDettagli[0].AQP_Subalterno_particella__c); //vlocity_cmt__ServicePoint__c.AQP_Subparticella_Subparticella__c
                req.NComponentiNucleo = Integer.valueOf(ulterioriDettagli[0].AQP_Nr_Componenti_familiari__c);
                req.ComuneAmministrativo = '';
                req.ComuneAutorizzazioneScarico = null;
                req.NonAccatastato = ulterioriDettagli[0].AQP_Non_Accatastato__c ? 'S' : 'N';
                req.NonAccatastabile = ulterioriDettagli[0].AQP_Non_Accatastabile__c ? 'S' : 'N';
                req.SettoreIndustriale = ulterioriDettagli[0].AQP_Codice_Ateco__r.AQP_Codice_Ateco__c;
                List<AQP_Ubicazione_Impianto__c> ubicazioneImpianti = ulterioriDettagli[0].Ubicazione_Impianti__r;
                if (ubicazioneImpianti.size() > 0) {
                    req.LongitudineBooking = ubicazioneImpianti[0].AQP_Longitutine__c;
                    req.LatitudineBooking = ubicazioneImpianti[0].AQP_Latitudine__c;
                    req.IdtrattoUnviocoUbicazioneAcqua = ubicazioneImpianti[0].AQP_Stradario__r?.AQP_ID_Codice_Tratto_Via__c;
                    req.DescrizioneVia4UbicazioneAcqua = ubicazioneImpianti[0].AQP_Via4__c;
                    req.CivicoUbicazioneAcqua = ubicazioneImpianti[0].Civico__c;
                    req.SottocivicoUbicazioneAcqua = ubicazioneImpianti[0].Sotto_Civico__c;
                    req.LatitugineUbicazione = ubicazioneImpianti[0].AQP_Latitudine__c;
                    req.LongitudineUbicazione = ubicazioneImpianti[0].AQP_Longitutine__c;
                    //req.ClienteStagionale = ubicazioneImpianti[0].AQP_Reparto__r?.AQP_Codice_Zona_Stagionale__c != null ? 'S' : 'N';
                    req.DaubicareUbicato = ubicazioneImpianti[0].Impianto__c;

                    //[START MOD RM 22/05/2024]  @Author:r.mauriello@almaviva.it @Description:BG-001351
                    req.ManomissioneSedeStradale = ubicazioneImpianti[0].AQP_Info_Manto_Stradale__r?.AQP_Altro__c;

                    //[START MOD A.A. 24/11/2023]  @Author:a.alberini@almaviva.it @Description:
                    if (sp.size() > 0) {
                        req.CollocazioneContatore = sp[0].AQP_Posizione_Contatore__c;
                        List<AQP_Stradario__c> stradarioList = [
                                SELECT AQP_ID_Codice_Tratto_Via__c, AQP_HOUSENUM_L__c, AQP_HOUSENUM_H__c
                                FROM AQP_Stradario__c
                                WHERE AQP_STREET__c = :sp[0].vlocity_cmt__PremisesId__r.vlocity_cmt__StreetAddress__c AND AQP_CITYP_PART__c = :sp[0].vlocity_cmt__PremisesId__r.AQP_Frazione__c
                        ];
                        String civico = sp[0].vlocity_cmt__PremisesId__r.vlocity_cmt__UnitNumber__c;
                        if (!stradarioList.isEmpty()) {
                            for (AQP_Stradario__c str : stradarioList) {
                                if (civico != null && civico.isNumeric() && Integer.valueOf(civico) >= Integer.valueOf(str.AQP_HOUSENUM_L__c) && Integer.valueOf(civico) <= Integer.valueOf(str.AQP_HOUSENUM_H__c)) {
                                    req.IdUnivocoTrattoEdificio = str.AQP_ID_Codice_Tratto_Via__c;
                                    req.CivicoEdificio = sp[0].vlocity_cmt__PremisesId__r.vlocity_cmt__UnitNumber__c;
                                    req.SottocivicoEdificio = sp[0].vlocity_cmt__PremisesId__r.vlocity_cmt__Floor__c;
                                    break;
                                }
                            }
                        }
                    } else {
                        req.IdUnivocoTrattoEdificio = ubicazioneImpianti[0].AQP_Stradario__r?.AQP_ID_Codice_Tratto_Via__c;
                        req.DescrizioneVIa4Edificio = ubicazioneImpianti[0].AQP_Via4__c;
                        req.CivicoEdificio = ubicazioneImpianti[0].Civico__c;
                        req.SottocivicoEdificio = ubicazioneImpianti[0].Sotto_Civico__c;
                        req.NoteIndirizzoEdificio = '';
                        //[START MOD RM 22/05/2024]  @Author:r.mauriello@almaviva.it @Description:BG-001351
                        //req.ManomissioneSedeStradale = ubicazioneImpianti[0].AQP_Info_Manto_Stradale__r?.AQP_Altro__c;
                    }
                    //[END MOD A.A. 24/11/2023] @Author:a.alberini@almaviva.it @Description:
                }
            }
            if (caso.AQP_Categoria__c == 'Innovazione' || caso.AQP_Categoria__c == 'Voltura con Innovazione') {
                req.CollocazioneContatore = sp[0].AQP_Posizione_Contatore__c;
                List<vlocity_cmt__InventoryItem__c> IvIt = sp[0].vlocity_cmt__InventoryItems__r;
                if (IvIt.size() > 0) {
                    req.ContatoreDaSubentrareInnovare = IvIt[0].vlocity_cmt__SerialNumber__c;
                    req.CodiceUbicazioneApparecchiaturaAcqua = IvIt[0].AQP_Sede_Tecnica__c;
                }
            }
        } else {
            if (sp.size() > 0) {
                req.TipoImpianto = sp[0].vlocity_cmt__InstallationType__c;
                if (caso.AQP_Contract__r.AQP_Operando_AF_NUMCO__c != null) {
                    req.NModuliContrattuali = String.valueOf(Integer.valueOf(caso.AQP_Contract__r.AQP_Operando_AF_NUMCO__c));
                }
                if (caso.AQP_Contract__r.AQP_Operando_AF_MODCO__c != null) {
                    req.NComponentiNucleo = Integer.valueOf(caso.AQP_Contract__r.AQP_Operando_AF_MODCO__c);
                }
                req.CodiceComuneCatastale = sp[0].AQP_Codice_Catastale_Ubicazione__c;
                if (String.isNotBlank(sp[0].AQP_Codice_Catastale_Ubicazione__c)) {
                    List<AQP_Comune_Catastale__c> cs = [SELECT Name FROM AQP_Comune_Catastale__c WHERE AQP_CODICE_COMUNE__c = :sp[0].AQP_Codice_Catastale_Ubicazione__c];
                    if (cs.size() > 0) {
                        req.ComuneCatastale = cs[0].Name; //Query su Comuni Catastali
                    }
                }
                req.SezioneUrbana = sp[0].AQP_Sezione_Urbana__c;
                req.Foglio = sp[0].AQP_Foglio_Catastale__c;
                req.Particella = sp[0].AQP_Particella_Catastale__c;
                req.Sub = sp[0].AQP_Subparticella_Subparticella__c;
                req.LongitudineBooking = sp[0].AQP_Latitiudine__c;
                req.LatitudineBooking = sp[0].AQP_Longitudine__c;
                req.ComuneAmministrativo = caso.AQP_Contract__r?.AQP_Comune_immobile_da_servire__c;
                req.ComuneAutorizzazioneScarico = null;
                req.NonAccatastato = null;
                req.NonAccatastabile = null;
                req.TipoConcessioneEdilizia = caso.AQP_Contract__r?.vlocity_cmt__ContractType__c;
                string tipoScarico = caso.AQP_Contract__r?.AQP_Operando_AR_QREFL__c;
                if (tipoScarico == 'AT_RFDOM' || tipoScarico == 'AT_RFADM' || tipoScarico == 'AT_RFIND ') {
                    req.Tiposcarico = caso.AQP_Contract__r?.AQP_Operando_AR_QREFL__c;
                }
                req.UsoDelServizio = caso.AQP_Contract__r?.AQP_Uso_Servizio__c;
                req.CodiceImpianto = sp[0].vlocity_cmt__ServicePointNumber__c;
                //req.ClienteStagionale = caso.AQP_Contract__r != null && caso.AQP_Contract__r.AQP_Operando_AF_CLI_STA__c != null ? caso.AQP_Contract__r.AQP_Operando_AF_CLI_STA__c.substring(0, 1) : null;
                //req.ClienteStagionale = caso.AQP_Contract__r?.AQP_Operando_AF_CLI_STA__c;
                req.SettoreIndustriale = caso.AQP_Contract__r?.AQP_Settore_Industriale__c;
                req.CollocazioneContatore = sp[0].AQP_Posizione_Contatore__c;
                List<AQP_Stradario__c> stradarioList = [
                        SELECT AQP_ID_Codice_Tratto_Via__c, AQP_HOUSENUM_L__c, AQP_HOUSENUM_H__c
                        FROM AQP_Stradario__c
                        WHERE AQP_STREET__c = :sp[0].vlocity_cmt__PremisesId__r.vlocity_cmt__StreetAddress__c AND AQP_CITY_PART__c = :sp[0].vlocity_cmt__PremisesId__r.vlocity_cmt__City__c
                ];
                String civico = sp[0].vlocity_cmt__PremisesId__r.vlocity_cmt__UnitNumber__c;
                if (!stradarioList.isEmpty()) {
                    for (AQP_Stradario__c str : stradarioList) {
                        if (civico != null && civico.isNumeric() && Integer.valueOf(civico) >= Integer.valueOf(str.AQP_HOUSENUM_L__c) && Integer.valueOf(civico) <= Integer.valueOf(str.AQP_HOUSENUM_H__c)) {
                            req.IdUnivocoTrattoEdificio = str.AQP_ID_Codice_Tratto_Via__c;
                            req.CivicoEdificio = sp[0].vlocity_cmt__PremisesId__r.vlocity_cmt__UnitNumber__c;
                            req.SottocivicoEdificio = sp[0].vlocity_cmt__PremisesId__r.vlocity_cmt__Floor__c;
                            break;
                        }
                    }
                }
                List<vlocity_cmt__InventoryItem__c> IvIt = sp[0].vlocity_cmt__InventoryItems__r;
                if (IvIt.size() > 0) {
                    req.ContatoreDaSubentrareInnovare = IvIt[0].vlocity_cmt__SerialNumber__c;
                    req.CodiceUbicazioneApparecchiaturaAcqua = IvIt[0].AQP_Sede_Tecnica__c;
                    stradarioList = [SELECT AQP_ID_Codice_Tratto_Via__c, AQP_HOUSENUM_L__c, AQP_HOUSENUM_H__c FROM AQP_Stradario__c WHERE AQP_STREET__c = :IvIt[0].vlocity_cmt__PremiseId__r.vlocity_cmt__StreetAddress__c AND AQP_CITY_PART__c = :IvIt[0].vlocity_cmt__PremiseId__r.vlocity_cmt__City__c];
                    civico = IvIt[0].vlocity_cmt__PremiseId__r.vlocity_cmt__UnitNumber__c;
                    if (!stradarioList.isEmpty()) {
                        for (AQP_Stradario__c str : stradarioList) {
                            if (civico != null && civico.isNumeric() && Integer.valueOf(civico) >= Integer.valueOf(str.AQP_HOUSENUM_L__c) && Integer.valueOf(civico) <= Integer.valueOf(str.AQP_HOUSENUM_H__c)) {
                                req.IdtrattoUnviocoUbicazioneAcqua = str.AQP_ID_Codice_Tratto_Via__c;
                                req.CivicoUbicazioneAcqua = IvIt[0].vlocity_cmt__PremiseId__r.vlocity_cmt__UnitNumber__c;
                                req.SottocivicoUbicazioneAcqua = IvIt[0].vlocity_cmt__PremiseId__r.vlocity_cmt__Floor__c;
                                break;
                            }
                        }
                    }
                }
            }
        }

        //Map<String, String> idDocs = AQP_WFSap_AttivitaPreventivazione.retrieveChecklistItem(caso);
        //req.idDocumentiConsegnati = idDocs.get('documentiAcquisti');
        //[START MOD RM 28/12/2023]  @Author:r.mauriello@almaviva.it @Description: Nuova gestione Documenti checklistItems
        Map<String, String> idDocs = retrieveChecklistItem(caso);
        req.idDocumentiConsegnati = idDocs.get('documentiAcquisti');
        //[END MOD RM 28/12/2023] @Author:r.mauriello@almaviva.it @Description: Nuova gestione Documenti checklistItems
        //BP?
        req.ProvinciaDomicilioIntestatario = caso.Account?.vlocity_cmt__PremisesId__r?.vlocity_cmt__State__c;
        req.ComuneDomicilioIntestatario = caso.Account?.vlocity_cmt__PremisesId__r?.vlocity_cmt__City__c;
        req.FrazioneLocalitaDomicilioIntestatario = caso.Account?.vlocity_cmt__PremisesId__r?.AQP_Frazione__c;
        req.IndirizzoDomicilioIntestatario = caso.Account?.vlocity_cmt__PremisesId__r?.vlocity_cmt__StreetAddress__c;
        req.NazioneDomicilioIntestatario = caso.Account?.vlocity_cmt__PremisesId__r?.vlocity_cmt__Country__c;
        req.TelDomicilioIntestatario = caso.Account?.vlocity_cmt__PremisesId__r?.AQP_Phone__c;
        req.Tel2DomicilioIntestatario = caso.Account?.vlocity_cmt__PremisesId__r?.AQP_MobilePhone__c;
        req.CAPDomicilioIntestatario = caso.Account?.vlocity_cmt__PremisesId__r?.vlocity_cmt__PostalCode__c;
        req.CivicoDomicilioIntestatario = caso.Account?.vlocity_cmt__PremisesId__r?.vlocity_cmt__UnitNumber__c != null ? caso.Account?.vlocity_cmt__PremisesId__r?.vlocity_cmt__UnitNumber__c.left(5) : null;
        req.SottocivicoDomicilioIntestatario = caso.Account?.vlocity_cmt__PremisesId__r?.vlocity_cmt__Floor__c;
        req.FaxDomicilioIntestatario = caso.Account?.vlocity_cmt__PremisesId__r?.AQP_Fax__c;
        req.EMail = caso.AQP_Email_Ricontatto__c;
        //req.PEC = caso.AQP_Indirizzo_Pec_CC__c;

        //DOVE TROVIAMO LE INFO?
        req.ProvinciaRecapitoIntestatario = caso.AQP_BillingAccount__r?.vlocity_cmt__PremisesId__r?.vlocity_cmt__State__c;
        req.ComuneRecapitoIntestatario = caso.AQP_BillingAccount__r?.vlocity_cmt__PremisesId__r?.vlocity_cmt__City__c;
        req.FrazioneLocalitaRecapitoIntestatario = caso.AQP_BillingAccount__r?.vlocity_cmt__PremisesId__r?.AQP_Frazione__c;
        req.IndirizzoRecapitoIntestatario = caso.AQP_BillingAccount__r?.vlocity_cmt__PremisesId__r?.vlocity_cmt__StreetAddress__c;
        req.NazioneRecapitoIntestatario = caso.AQP_BillingAccount__r?.vlocity_cmt__PremisesId__r?.vlocity_cmt__Country__c;
        req.CAPRecapitoIntestatario = caso.AQP_BillingAccount__r?.vlocity_cmt__PremisesId__r?.vlocity_cmt__PostalCode__c;
        req.CivicoRecapitoIntestatario = caso.AQP_BillingAccount__r?.vlocity_cmt__PremisesId__r?.vlocity_cmt__UnitNumber__c != null ? caso.AQP_BillingAccount__r?.vlocity_cmt__PremisesId__r?.vlocity_cmt__UnitNumber__c.left(5) : null;
        req.SottocivicoRecapitoIntestatario = caso.AQP_BillingAccount__r?.vlocity_cmt__PremisesId__r?.vlocity_cmt__Floor__c;
        req.DenominazioneRecapitoBollettaCA = caso.Account.Name;
        req.PressoRecapitoIntestatario = caso.AQP_BillingAccount__r?.vlocity_cmt__PremisesId__r?.AQP_Presso_c_o__c;
        req.Via2RecapitoIntestatario = caso.AQP_BillingAccount__r?.vlocity_cmt__PremisesId__r?.vlocity_cmt__AlternateStreetAddress__c;
        req.CasellaPostaleRecapitoIntestatario = caso.AQP_BillingAccount__r?.vlocity_cmt__PremisesId__r?.AQP_Casella_Postale__c;

        //INTESTATARIO
        req.CognomeIntestatario = caso.Account.AQP_Cognome__c;
        req.NomeIntestatario = caso.Account.AQP_Nome__c;
        req.RagioneSocialeIntestatario = caso.Account.AQP_Ragione_Sociale__c;
        req.SessoIntestatario = caso.Account.AQP_Sesso__c;
        req.PrivatoOrganizzazioneIntestatario = caso.Account.recordType.DeveloperName == 'AQP_Privato' ? 1 : 2; //LDRAGO
        req.PersonaFisicaGiuridicaIntestatario = caso.Account.AQP_Categoria__c == 'Z010' ? 1 : 2; //LDRAGO
        req.LuogoNascitaInstestatario = caso.Account.AQP_Luogo_di_nascita__c;
        if (caso.Account.AQP_Data_di_nascita__c != null) {
            dt = caso.Account.AQP_Data_di_nascita__c;
            string dataDiNascita = '' + dt.year() + addZeroDate(dt.month()) + addZeroDate(dt.day());
            req.DatadinascitaPersonaFisicaIntestatario = dataDiNascita;
        }
        req.luogoRegistrazioneImpresaIntestatario = caso.Account.AQP_Numero_Identificativo_Iscrizione_Di__c;
        req.NumeroRegistroImpresaIntestatario = caso.Account.AQP_Numero_Identificativo_Iscrizione__c;
        req.CodiceFiscaleInstestatario = caso.Account.AQP_Codice_Fiscale__c;
        req.PIVAIntestatario = caso.Account.AQP_Partita_IVA__c;
        req.ClassificazioneFiscaleCliente = caso.Account.AQP_Regime_IVA__c;

        //RICHIEDENTE
        req.CognomeRichiedente = caso.Contact?.LastName;
        req.NomeRichiedente = caso.Contact?.FirstName;
        req.telefonoRichiedente = caso.AQP_Numero_Ricontatto__c;
        req.CFRichiedente = caso.Contact?.AQP_Codice_Fiscale__c;
        if (caso.AQP_Processo__c == 'Nuovo Contratto' || caso.AQP_Processo__c == AQP_Constants.NOME_PROCESSO_NUOVO_ALLACCIO) {
            req.CodiceImpiantoPadre = caso.Parent?.AQP_Service_Point__r?.vlocity_cmt__ServicePointNumber__c;
        }
        req.ContrattoDaSubentrareIinnovare = caso.AQP_contract__r?.AQP_Numero_Contratto__c;
        req.ContatoreDaSostituire = '';
        req.LivelloGestioneScaricoAbitato = caso.AQP_Abitato__r?.AQP_LIVELLOGESTIONESCARICOABITATO__c;
        req.DettaglioRichiestaACS = caso.description != null ? caso.description.left(299) : null;
        req.CodZCOC = null;
        req.CodiceImpianto = caso.AQP_Service_point__r?.vlocity_cmt__ServicePointNumber__c;
        req.Divisione = caso.AQP_Abitato__r.AQP_Divisione__c;
        req.Magazzino = caso.AQP_Abitato__r.AQP_Magazzino__c;

        //UBICAZIONE FOGNA
        ulterioriDettagli = [
                SELECT
                        id,
                        (
                                SELECT AQP_Info_Manto_Stradale__r.AQP_Altro__c, AQP_Cod_Ubic_App_Fogna__c, AQP_Latitudine__c, AQP_Longitutine__c, impianto__c, AQP_Via4__c, AQP_Via__c, AQP_Localita__c, AQP_Provincia__c, Civico__c, Sotto_Civico__c, AQP_Stradario__r.AQP_ID_Codice_Tratto_Via__c
                                FROM Ubicazione_Impianti__r
                                WHERE AQP_Tipo_Impianto__c = 'Fognante' OR AQP_Tipo_Impianto__c = 'Integrato'
                        )
                FROM AQP_Ulteriori_Dettagli__c
                WHERE AQP_Case__c = :caso.Id AND AQP_Stato__c = 'Chiuso'
        ];
        if (ulterioriDettagli.size() > 0) {
            List<AQP_Ubicazione_Impianto__c> ubicazioneImpianti = ulterioriDettagli[0].Ubicazione_Impianti__r;
            req.UbicazioneFogna = null;
            for (AQP_Ubicazione_Impianto__c ui : ubicazioneImpianti) {
                if (req.UbicazioneFogna == null) {
                    req.UbicazioneFogna = new List<aQP_GeoCallSchemaController.reqUbicazioneFogna>();
                }
                aQP_GeoCallSchemaController.reqUbicazioneFogna ubFogn = new aQP_GeoCallSchemaController.reqUbicazioneFogna();
                ubFogn.IdtrattoUnviocoUbicazioneFogna = ui.AQP_Stradario__r?.AQP_ID_Codice_Tratto_Via__c;
                ubFogn.Descrizionevia4UbicazioneFogna = ui.AQP_Via4__c;
                ubFogn.CivicoUbicazioneFogna = ui.Civico__c;
                ubFogn.SottocivicoUbicazioneFogna = ui.Sotto_Civico__c;
                ubFogn.CodiceUbicazioneApparecchiaturaFogna = ui.AQP_Cod_Ubic_App_Fogna__c;
                ubFogn.FognaConsortileUbicazione = ''; //LDRAGO da capire dove prenderla, manca requisito
                ubFogn.LatitudineUbicazioneFogna = ui.AQP_Latitudine__c;
                ubFogn.LongitudineUbicazioneFogna = ui.AQP_Longitutine__c;
                ubFogn.CollocazionePozzetto = null;
                ubFogn.DaubicareUbicatoFogna = ui.Impianto__c; //??
                req.UbicazioneFogna.add(ubFogn);
            }
        }
        return req;
    }

    @AuraEnabled
    public static string confermaAppuntamentoMotore(Case caso, aQP_GeoCallSchemaController.FasciaOraria fascia, string idapp, string dataPrimaData, string daPrimaData, string aPrimaData, string concordato) {
        salvaAppuntamento(caso, fascia, idapp, dataPrimaData, daPrimaData, aPrimaData, concordato);
        Map<String, Object> ipOptions = new Map<String, Object>();
        Map<String, Object> ipInput = new Map<String, Object>();
        ipInput.put('caseId', caso.Id);
        Map<String, Object> ipOutput = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService('AQP_Motore_Operazione', ipInput, ipOptions);
        return 'OK';
    }

    @AuraEnabled
    public static AQP_Appuntamento__c salvaAppuntamento(Case caso, aQP_GeoCallSchemaController.FasciaOraria fascia, string idapp, string dataPrimaData, string daPrimaData, string aPrimaData, string concordato) {
        AQP_Appuntamento__c app = new AQP_Appuntamento__c();
        try {
            List<AQP_Appuntamento__c> listaToUpsert = new List<AQP_Appuntamento__c>();
            aQP_GeoCallSchemaController.requestConfermaAppuntamento req = new aQP_GeoCallSchemaController.requestConfermaAppuntamento();
            if (idApp != null) {
                req.IdAppuntamentoAgenda = Integer.valueOf(idapp);
            }
            req.DataAppuntamento = fascia.dataAppuntamento;
            req.FasciaAAppuntamento = fascia.fasciaAApp;
            req.FasciaDaAppuntamento = fascia.fasciaDaApp;
            //req.IdFasciaGeocall = fascia.idFascia;
            if (fascia.idFascia != null) {
                req.IdFasciaGeocall = Integer.ValueOf(fascia.idFascia); //LDRAGO
            }
            app = creaObjAppuntamento(idapp, req, caso);
            app.AQP_Stato__c = 'DA CONFERMARE';
            app.AQP_Fascia_da_App_Riservato__c = daPrimaData;
            app.AQP_Fascia_A_App_Riservato__c = aPrimaData;
            app.AQP_Data_Appuntamento_Riservato__c = dataPrimaData;
            app.AQP_Id_App_Prima_Data__c = idapp;
            app.AQP_Concordato__c = concordato;
            if (tipoRichiestaUbicazione.indexOf(caso.AQP_Macrocategoria__c) >= 0 && caso.AQP_Processo__c != 'Singolarizzazione') {
                if (caso.AQP_Categoria__c != 'Innovazione' && caso.AQP_Categoria__c != 'Voltura con Innovazione') {
                    app.AQP_TIPO_SERVIZIO__c = caso.AQP_Tassonomia__r.AQP_Tipo_Servizio__c;
                } else {
                    if (aQP_GestioneAppUtilityController.isAuto) {
                        app.AQP_TIPO_SERVIZIO__c = 'I';
                    } else {
                        app.AQP_TIPO_SERVIZIO__c = 'P';
                    }
                }
            } else {
                app.AQP_TIPO_SERVIZIO__c = caso.AQP_Tassonomia__r.AQP_Tipo_Servizio__c;
            }
            if (String.isEmpty(fascia.idApp)) {
                app.AQP_Id_Appuntamento__c = null;
                insert app;
            } else {
                upsert app AQP_Id_Appuntamento__c;
            }
            caso.AQP_Appuntamento_Concordato__c = concordato;
            update caso;
        } catch (Exception e) {
            return app;
        }
        return app;
    }

    @AuraEnabled
    public static void chiudiCase(Case caso) {
        caso.AQP_ChiusuraDaAppuntamento__c = true;
        update caso;
        Map<String, Object> ipOptions = new Map<String, Object>();
        Map<String, Object> ipInput = new Map<String, Object>();
        ipInput.put('caseId', caso.Id);
        Map<String, Object> ipOutput = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService('AQP_Motore_Operazione', ipInput, ipOptions);
    }

    public static AQP_Appuntamento__c creaObjAppuntamento(string idApp, aQP_GeoCallSchemaController.requestConfermaAppuntamento req, Case caso) {
        system.debug(ticket);
        AQP_Appuntamento__c app = new AQP_Appuntamento__c();
        app.AQP_Id_Appuntamento__c = idApp;
        app.AQP_Case__c = caso.Id;
        Integer YYYY = Integer.valueOf(req.DataAppuntamento.substring(0, 4));
        Integer MM = Integer.valueOf(req.DataAppuntamento.substring(4, 6));
        Integer GG = Integer.valueOf(req.DataAppuntamento.substring(6, 8));
        Integer HHA = Integer.valueOf(req.FasciaAAppuntamento.substring(0, 2));
        Integer mmA = Integer.valueOf(req.FasciaAAppuntamento.substring(2, 4));
        Integer HHDA = Integer.valueOf(req.FasciaDaAppuntamento.substring(0, 2));
        Integer mmDA = Integer.valueOf(req.FasciaDaAppuntamento.substring(2, 4));
        app.AQP_Data_A__c = DateTime.newInstance(YYYY, MM, GG, HHA, mmA, 0);
        app.AQP_Data_Da__c = DateTime.newInstance(YYYY, MM, GG, HHDA, mmDA, 0);
        app.AQP_Stato__c = 'APERTO';
        //app.AQP_Id_Fascia__c = req.IdFasciaGeocall;
        app.AQP_Id_Fascia__c = String.ValueOf(req.IdFasciaGeocall); //LDRAGO
        return app;
    }

    @AuraEnabled(continuation=true)
    public static Object annullaAppuntamento(Case caso, string idApp, string causale) {
        try {
            Integer requestTimeout = 10;
            Continuation con = new Continuation(requestTimeout);
            con.continuationMethod = 'asyncAnnullaApp';
            // GESTIONE REQUEST ANNULLA-APP
            aQP_GeoCallSchemaController.requestAnnullaAppuntamento request = new aQP_GeoCallSchemaController.requestAnnullaAppuntamento();
            request.CodiceSocieta = 'AQP';
            if (idApp != null) {
                request.IdAppuntamento = idApp;
            }

            request.codiceCA = caso.AQP_BillingAccount__r.AQP_Conto_Contrattuale__c;
            request.CodiceBP = caso.Account.AQP_Business_Partner__c;
            DateTime dt = System.now();
            string dataoraNow = '' + dt.year() + addZeroDate(dt.month()) + addZeroDate(dt.day()) + addZeroDate(dt.hour()) + addZeroDate(dt.minute()) + addZeroDate(dt.second());
            request.dataRicezioneDisdetta = dataoraNow;
            request.causale = causale;

            HttpRequest req = new HttpRequest();
            AQP_Integrazioni__c settings = AQP_Integrazioni__c.getInstance('AQP_annullaData');
            req.setEndpoint(settings.AQP_Path__c);
            req.setTimeout(Integer.valueOf(settings.AQP_Timeout__c));
            req.setMethod(settings.AQP_Method__c);
            if (settings.isMock__c) {
                req.setHeader('x-mock-response-name', settings.AQP_Client_Id__c);
            } else {
                req.setHeader('Content-Type', 'application/json');
                req.setHeader('client_id', settings.AQP_Client_Id__c);
                req.setHeader('client_secret', settings.AQP_Client_Secret__c);
            }

            req.setBody(JSON.serialize(request));
            con.state = request;
            //For ApexTesting
            continuationLabel = con.addHttpRequest(req);
            return con;
        } catch (Exception e) {
            aQP_GeoCallSchemaController.responseAnnullaAppuntamento resp = new aQP_GeoCallSchemaController.responseAnnullaAppuntamento();
            resp.esito = 'KO';
            resp.descrizioneEsito = 'Si è verificato un problema.';
            return resp;
        }
    }

    //Metodo per gestire la response del servizio Annulla Appuntamento
    @AuraEnabled
    public static Object asyncAnnullaApp(List<String> labels, Object state) {
        try {
            HttpResponse res = Continuation.getResponse(labels[0]);
            aQP_GeoCallSchemaController.requestAnnullaAppuntamento req = (aQP_GeoCallSchemaController.requestAnnullaAppuntamento) state;
            System.debug('RES:' + res.getBody());
            aQP_GeoCallSchemaController.responseAnnullaAppuntamento resp = (aQP_GeoCallSchemaController.responseAnnullaAppuntamento) JSON.deserialize(res.getBody(), aQP_GeoCallSchemaController.responseAnnullaAppuntamento.class);
            System.debug('REQ:' + req);
            if (resp.esito == 'OK') {
                string idApp = String.valueOf(req.idAppuntamento);
                AQP_Appuntamento__c appToUpdate = [SELECT id, AQP_Case__c FROM AQP_Appuntamento__c WHERE AQP_Id_Appuntamento__c = :idApp LIMIT 1];
                appToUpdate.AQP_Stato__c = 'ANNULLATO';
                appToUpdate.AQP_Causale__c = req.causale;
                update appToUpdate;
                Case c = new Case();
                c.Id = appToUpdate.AQP_Case__c;
                c.AQP_SkipTrigger__c = true;
                c.OwnerId = UserInfo.getUserId();
                update c;
                Map<String, Object> ipOutput = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService('AQP_Riattiva_Motore', new Map<String, Object>{
                        'caseId' => appToUpdate.AQP_Case__c, 'ritorno' => 'ANNULLA', 'nomeIntegrazione' => 'default'
                }, new Map<String, Object>());
            }
            return resp;
        } catch (Exception e) {
            aQP_GeoCallSchemaController.responseAnnullaAppuntamento resp = new aQP_GeoCallSchemaController.responseAnnullaAppuntamento();
            resp.esito = 'KO';
            resp.descrizioneEsito = 'Si è verificato un problema.';
            return resp;
        }
    }

    @AuraEnabled(continuation=true)
    public static Object annullaAppuntamentoSync(Case caso, string idApp, string causale) {
        try {
            Integer requestTimeout = 10;
            Continuation con = new Continuation(requestTimeout);
            con.continuationMethod = 'asyncAnnullaAppSync';
            // GESTIONE REQUEST ANNULLA-APP
            aQP_GeoCallSchemaController.requestAnnullaAppuntamento request = new aQP_GeoCallSchemaController.requestAnnullaAppuntamento();
            request.codiceSocieta = 'AQP';
            if (idApp != null) {
                request.IdAppuntamento = idApp;
            }
            request.codiceCA = caso.AQP_Contract__r.AQP_CA__c;
            request.codiceBP = caso.Account.AQP_Business_Partner__c;
            DateTime dt = System.now();
            string dataoraNow = '' + dt.year() + addZeroDate(dt.month()) + addZeroDate(dt.day()) + addZeroDate(dt.hour()) + addZeroDate(dt.minute()) + addZeroDate(dt.second());
            request.dataRicezioneDisdetta = dataoraNow;
            request.causale = causale;

            HttpRequest req = new HttpRequest();
            AQP_Integrazioni__c settings = AQP_Integrazioni__c.getInstance('AQP_annullaData');
            req.setEndpoint(settings.AQP_Path__c);
            req.setTimeout(Integer.valueOf(settings.AQP_Timeout__c));
            req.setMethod(settings.AQP_Method__c);
            if (settings.isMock__c) {
                req.setHeader('x-mock-response-name', settings.AQP_Client_Id__c);
            } else {
                req.setHeader('Content-Type', 'application/json');
                req.setHeader('client_id', settings.AQP_Client_Id__c);
                req.setHeader('client_secret', settings.AQP_Client_Secret__c);
            }

            req.setBody(JSON.serialize(request));
            map<String, Object> stateConfermaApp = new Map<String, Object>();
            stateConfermaApp.put('req', request);
            stateConfermaApp.put('caso', caso);
            con.state = stateConfermaApp;
            //For ApexTesting
            continuationLabel = con.addHttpRequest(req);
            return con;
        } catch (Exception e) {
            aQP_GeoCallSchemaController.responseAnnullaAppuntamento resp = new aQP_GeoCallSchemaController.responseAnnullaAppuntamento();
            resp.esito = 'KO';
            resp.descrizioneEsito = 'Si è verificato un problema.';
            return resp;
        }
    }

    //Metodo per gestire la response del servizio Annulla Appuntamento
    @AuraEnabled
    public static Object asyncAnnullaAppSync(List<String> labels, Object state) {
        try {
            HttpResponse res = Continuation.getResponse(labels[0]);
            map<string, Object> stateObj = (map<string, Object>) state;
            System.debug('RES:' + res.getBody());
            aQP_GeoCallSchemaController.requestAnnullaAppuntamento req = (aQP_GeoCallSchemaController.requestAnnullaAppuntamento) stateObj.get('req');
            Case caso = (Case) stateObj.get('caso');
            aQP_GeoCallSchemaController.responseAnnullaAppuntamento resp = (aQP_GeoCallSchemaController.responseAnnullaAppuntamento) JSON.deserialize(res.getBody(), aQP_GeoCallSchemaController.responseAnnullaAppuntamento.class);
            System.debug(req);
            if (resp.esito == 'OK') {
                string idApp = String.valueOf(req.idAppuntamento);
                AQP_Appuntamento__c appToUpdate = [SELECT id, AQP_Case__c FROM AQP_Appuntamento__c WHERE AQP_Id_Appuntamento__c = :idApp AND AQP_Case__c = :caso.Id AND AQP_Stato__c != 'ANNULLATO' AND AQP_Stato__c != 'CONFERMATO' LIMIT 1];
                appToUpdate.AQP_Stato__c = 'ANNULLATO';
                appToUpdate.AQP_Causale__c = req.causale;
                update appToUpdate;
            }
            return resp;
        } catch (Exception e) {
            aQP_GeoCallSchemaController.responseAnnullaAppuntamento resp = new aQP_GeoCallSchemaController.responseAnnullaAppuntamento();
            resp.esito = 'KO';
            resp.descrizioneEsito = 'Si è verificato un problema.';
            return resp;
        }
    }

    public static boolean CheckUlterioriDettagli(Case c) {
        List<AQP_Ulteriori_Dettagli__c> ulterioriDettagli = [SELECT id FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c = :c.Id AND AQP_Stato__c = 'Chiuso'];
        if (ulterioriDettagli.size() == 0) {
            return false;
        } else {
            return true;
        }
    }

    public static boolean CheckVerbaleVerificaContatore(Case c) {
        List<AQP_Verbale_Verifica_Contatore__c> verbale = [SELECT id FROM AQP_Verbale_Verifica_Contatore__c WHERE AQP_Case__c = :c.Id AND AQP_Stato__c = 'Aperto'];
        if (verbale.size() == 0) {
            return false;
        } else {
            return true;
        }
    }

    public static boolean CheckVerbaleInstallLettCont(Case c) {
        List<AQP_VerbaleInstallLettCont__c> verbale = [SELECT id, AQP_Status__c FROM AQP_VerbaleInstallLettCont__c WHERE AQP_Case__c = :c.Id];
        boolean flagEsisteVerbaleAperto = false;
        for (AQP_VerbaleInstallLettCont__c verb : verbale) {
            if (verb.AQP_Status__c == 'Aperto') {
                flagEsisteVerbaleAperto = true;
                break;
            }
        }
        if (c.AQP_Processo__c == 'Fornitura Occasionale') {
            if (verbale.size() == 0 || !flagEsisteVerbaleAperto) {
                return true;
            } else {
                return false;
            }
        } else {
            if (verbale.size() > 0 && !flagEsisteVerbaleAperto) {
                return true;
            } else {
                return false;
            }
        }
    }

    public static boolean CheckVerbaleSRContatore(Case c) {
        List<AQP_Verbale_S_R_Contatore__c> verbale = [SELECT id FROM AQP_Verbale_S_R_Contatore__c WHERE AQP_Case__c = :c.Id];
        if (verbale.size() == 0) {
            return false;
        } else {
            return true;
        }
    }

    public static boolean CheckVerbaleLivelloPressione(Case c) {
        List<AQP_Verbale_Livello_Pressione__c> verbale = [SELECT id FROM AQP_Verbale_Livello_Pressione__c WHERE AQP_Case__c = :c.Id AND AQP_Status__c = 'Aperto'];
        if (verbale.size() == 0) {
            return false;
        } else {
            return true;
        }
    }

    public static string addZeroDate(Integer num) {
        num = Integer.valueOf(num);
        return num < 10 ? '0' + num : '' + num;
    }

    //20231206 Metodo per aggiornare con il AQP_TICKET_ID__C l'appuntamento che AQPFacile ha già fissato LDRAGO START
    public static aQP_GeoCallSchemaController.responseConfermaAppuntamento ConfermaAppuntamentoAQPFacile(Case caso, AQP_Appuntamento__c appOpCreateToBeConfirmed) {
        aQP_GeoCallSchemaController.requestConfermaAppuntamento body = new aQP_GeoCallSchemaController.requestConfermaAppuntamento();
        try {
            Http http = new Http();

            /************************************************************************************************

*CREO BODY PER AGGIORNARE L'APPUNTAMENTO CHE HA GIA PRESO AQPFACILE COL TICKET ID DEL CRM*

***********************************************************************************************/

            caso = [
                    SELECT id, Parent.AQP_Service_Point__r.vlocity_cmt__ServicePointNumber__c, AQP_Service_point__r.AQP_Posizione_Contatore__c, AQP_Nuovo_Allaccio_Figlio__c, AQP_Service_Point__c, AQP_Service_Point__r.AQP_Sede_Allacciamento__c, AQP_Service_Point__r.vlocity_cmt__ServicePointNumber__c, AQP_ID_Ticket_SOL__c, Parent.AQP_TICKET_ID__c, Account.AQP_business_partner__c, AQP_ticket_id__c, AQP_Data_Richiesta__c, AQP_BillingAccount__r.AQP_Conto_Contrattuale__c, AQP_Processo__c, AQP_Macrocategoria__c, AQP_Tassonomia__r.AQP_Tipo_Servizio__c, AQP_Tassonomia__r.AQP_Tipo_Lavoro__c, AQP_Tassonomia__r.AQP_Tipo_Allaccio__c, AQP_Data_chiusura_Lavori__c
                    FROM Case
                    WHERE Id = :caso.Id
                    LIMIT 1
            ];
            List<AQP_Ulteriori_Dettagli__c> ulterioriDettagli = [
                    SELECT id, AQP_Tipo_allaccio_da_realizzare__c
                    FROM AQP_Ulteriori_Dettagli__c
                    WHERE AQP_Case__c = :caso.Id AND AQP_Stato__c = 'Chiuso'
            ];
            List<AQP_Ubicazione_Impianto__c> ubicazioneImpianti = [SELECT id, AQP_Latitudine__c, AQP_Longitutine__c FROM AQP_Ubicazione_Impianto__c WHERE (AQP_Tipo_Impianto__c = 'Integrato' OR AQP_Tipo_Impianto__c = 'Idrico') AND AQP_Ulteriori_Dettagli__c = :ulterioriDettagli[0].id];

            body.codiceSocieta = 'AQP';
            body.CodiceCA = caso.AQP_BillingAccount__r.AQP_Conto_Contrattuale__c;
            body.CodiceBP = caso.Account.AQP_Business_Partner__c;
            body.IdTicketACS = caso.AQP_TICKET_ID__c;
            body.IdTicketSOL = caso.AQP_ID_Ticket_SOL__c;
            body.DataTicketACS = AQP_Utility.da10a8(caso.AQP_Data_Richiesta__c);
            body.IdAppuntamentoAgenda = Integer.valueOf(appOpCreateToBeConfirmed.AQP_Id_Appuntamento__c);
            body.DataAppuntamento = appOpCreateToBeConfirmed.AQP_Data_Appuntamento_Riservato__c;
            body.FasciaAAppuntamento = appOpCreateToBeConfirmed.AQP_Fascia_A_App_Riservato__c;
            body.FasciaDaAppuntamento = appOpCreateToBeConfirmed.AQP_Fascia_da_App_Riservato__c;
            body.DataTicketSOL = AQP_Utility.da10a8(caso.AQP_Data_Richiesta__c); //Da cambiare se AQPFacile me lo manda
            /* non devo passare la fascia quando chiama aqpfacile 20240105 modifica richiesta in call da IT AQP
            if (appOpCreateToBeConfirmed.AQP_Id_Fascia__c != null) {
                body.IdFasciaGeocall = Integer.ValueOf(appOpCreateToBeConfirmed.AQP_Id_Fascia__c);
            }
			*/
            body.tipoServizio = 'P';
            body.tipoLavoro = caso.AQP_Tassonomia__r.AQP_Tipo_Lavoro__c;
            body.tipoAllaccio = ulterioriDettagli[0].AQP_Tipo_allaccio_da_realizzare__c;
            body.LongitudineBooking = ubicazioneImpianti[0].AQP_Longitutine__c;
            body.LatitudineBooking = ubicazioneImpianti[0].AQP_Latitudine__c;

            //[START MOD LDRAGO 15/05/2024] ConfermaAppuntamento per Nuovo Allaccio FIGLIO
            if (caso.AQP_Nuovo_Allaccio_Figlio__c == true) {
                body.CodiceImpianto = caso.AQP_Service_point__r?.vlocity_cmt__ServicePointNumber__c;
                body.CollocazioneContatore = caso.AQP_Service_point__r?.AQP_Posizione_Contatore__c;
                body.CodiceImpiantoPadre = caso.Parent?.AQP_Service_Point__r?.vlocity_cmt__ServicePointNumber__c;
                if (caso.AQP_Service_Point__c != null && caso.AQP_Service_Point__r.AQP_Sede_Allacciamento__c != null) {
                    body.CodiceUbicazioneApparecchiaturaAcqua = caso.AQP_Service_Point__r.AQP_Sede_Allacciamento__c;
                }
            }
            //[END MOD LDRAGO 15/05/2024] ConfermaAppuntamento per Nuovo Allaccio FIGLIO

            /************************************************************************************************

*CHIAMO GEOCALL PER AGGIORNARE L'APPUNTAMENTO CHE HA GIA PRESO AQPFACILE COL TICKET ID DEL CRM*

***********************************************************************************************/
            HttpRequest req = new HttpRequest();
            AQP_Integrazioni__c settings = AQP_Integrazioni__c.getInstance('AQP_confermaData');
            req.setEndpoint(settings.AQP_Path__c);
            req.setTimeout(Integer.valueOf(settings.AQP_Timeout__c));
            req.setMethod(settings.AQP_Method__c);
            if (settings.isMock__c) {
                req.setHeader('x-mock-response-name', settings.AQP_Client_Id__c);
            } else {
                req.setHeader('Content-Type', 'application/json');
                req.setHeader('client_id', settings.AQP_Client_Id__c);
                req.setHeader('client_secret', settings.AQP_Client_Secret__c);
            }
            req.setBody(JSON.serialize(body));

            System.debug('REQ : ' + req.getBody());

            HttpResponse response = http.send(req);
            //GESTIONE RESPONSE
            System.debug('RES : ' + response.getBody());
            aQP_GeoCallSchemaController.responseConfermaAppuntamento resp = (aQP_GeoCallSchemaController.responseConfermaAppuntamento) JSON.deserialize(response.getBody(), aQP_GeoCallSchemaController.responseConfermaAppuntamento.class);

            if (resp.CodiceErrore == '000000') {
                appOpCreateToBeConfirmed.AQP_Stato__c = 'CONFERMATO';
                appOpCreateToBeConfirmed.AQP_Id_Appuntamento__c = resp.IdAppuntamento;
                if (appOpCreateToBeConfirmed.AQP_Id_Fascia__c != null) {
                    if (tipoRichiestaUbicazione.indexOf(caso.AQP_Macrocategoria__c) > 0) {
                        List<AQP_AreraMilestoneItem__c> arera24 = [SELECT DataScadenzaIndicatore__c, Indicatore_Arera__r.Name FROM AQP_AreraMilestoneItem__c WHERE Indicatore_Arera__r.Name = 'IA24AP' LIMIT 1];
                        List<AQP_AreraMilestoneItem__c> arera0506 = [SELECT DataScadenzaIndicatore__c, Indicatore_Arera__r.Name FROM AQP_AreraMilestoneItem__c WHERE Indicatore_Arera__r.Name = 'IA05CS' OR Indicatore_Arera__r.Name = 'IA06CS' LIMIT 1];
                        Integer YYYY = Integer.valueOf(body.DataAppuntamento.substring(0, 4));
                        Integer MM = Integer.valueOf(body.DataAppuntamento.substring(4, 6));
                        Integer GG = Integer.valueOf(body.DataAppuntamento.substring(6, 8));
                        Date primaData = Date.newInstance(YYYY, MM, GG);
                        if (arera24.size() > 0 && primaData.daysBetween(arera24[0].DataScadenzaIndicatore__c) >= 0) {
                            caso.AQP_Escludi_IA24__c = true;
                        } else {
                            caso.AQP_Escludi_IA24__c = false;
                        }
                        if (arera0506.size() > 0 && primaData.daysBetween(arera0506[0].DataScadenzaIndicatore__c) >= 0) {
                            caso.AQP_Escludi_IA05_IA06__c = true;
                        } else {
                            caso.AQP_Escludi_IA05_IA06__c = false;
                        }
                    }
                }
                AQP_ErrorLogUtility.createErrorLog('AQP_GestioneAppUtilityController', 'ConfermaAppuntamentoAQPFacile - OK', JSON.serialize(body), JSON.serialize(resp), '', 'AQP_Log_RT');
            } else {
                if (appOpCreateToBeConfirmed.AQP_Stato__c != 'RISERVATO') {
                    appOpCreateToBeConfirmed.AQP_Stato__c = 'KO CONFERMA DATA';
                }
                AQP_ErrorLogUtility.createErrorLog('AQP_GestioneAppUtilityController', 'ConfermaAppuntamentoAQPFacile', JSON.serialize(body), JSON.serialize(resp), 'Errore Grave', 'AQP_Log_RT');
                return resp;
            }
            update appOpCreateToBeConfirmed;

            return resp;
        } catch (Exception e) {
            System.debug(e.getStackTraceString());
            aQP_GeoCallSchemaController.responseConfermaAppuntamento resp = new aQP_GeoCallSchemaController.responseConfermaAppuntamento();
            AQP_ErrorLogUtility.createErrorLog('AQP_GestioneAppUtilityController', 'ConfermaAppuntamentoAQPFacile', JSON.serialize(body), (e.getMessage()), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            resp.CodiceErrore = 'KO';
            resp.DescrizioneErrore = 'Si è verificato un problema.';
            return resp;
        }
    }
    //20231206 Metodo per aggiornare con il AQP_TICKET_ID__C l'appuntamento che AQPFacile ha già fissato LDRAGO END

    //[START MOD RM 27/12/2023]  @Author:r.mauriello@almaviva.it @Description: Creazione di IdDocumentiConsegnati col nuovo formato
    public static Map<String, String> retrieveChecklistItem(Case caseInfo) {
        List<AQP_Checklist_Item__c> documentiCheckList = [
                SELECT Id, AQP_Codice_Documento__c, AQP_Acquisito__c, AQP_Obbligatorio_per_l_accettazione__c, AQP_Obbligatorio_per_l_esecuzione__c
                FROM AQP_Checklist_Item__c
                WHERE AQP_Case__c = :caseInfo.Id
        ];

        String documentiConsegnati = '';
        String documentiDaConsegnare = '';

        for (AQP_Checklist_Item__c item : documentiCheckList) {
            //*[START MOD RM 06/11/2023]  @Author:r.mauriello@almaviva.it @Description: Modifica Codice Checklist
            if (String.isNotEmpty(item.AQP_Codice_Documento__c)) {
                if (item.AQP_Acquisito__c) {
                    documentiConsegnati += item.AQP_Codice_Documento__c + ';';
                } else if ((item.AQP_Obbligatorio_per_l_accettazione__c == 'Y' || item.AQP_Obbligatorio_per_l_esecuzione__c == 'Y')) {
                    documentiDaConsegnare += item.AQP_Codice_Documento__c + ';';
                }
            }
            //*[END MOD RM 06/11/2023] @Author:r.mauriello@almaviva.it @Description: Modifica Codice Checklist
        }
        documentiConsegnati = documentiConsegnati.removeEnd(';');
        documentiDaConsegnare = documentiDaConsegnare.removeEnd(';');

        return new Map<String, String>{
                'documentiAcquisti' => documentiConsegnati, 'documentiDaConsegnare' => documentiDaConsegnare
        };
    }

    public static aQP_GeoCallSchemaController.requestConfermaAppuntamento getDefaultParamsForAppuntamentoAutomatico(Case caso, aQP_GeoCallSchemaController.FasciaOraria fascia, AQP_Appuntamento__c appAperto, String esitoAppGeoId, aQP_GeoCallSchemaController.requestConfermaAppuntamento req) {
        //aQP_GeoCallSchemaController.requestConfermaAppuntamento req = new aQP_GeoCallSchemaController.requestConfermaAppuntamento();
        List<vlocity_cmt__ServicePoint__c> sp = [
                SELECT
                        id,
                        AQP_Accessibilita_Contatore__c,
                        vlocity_cmt__ServicePointNumber__c,
                        (
                                SELECT id, vlocity_cmt__SerialNumber__c, AQP_Sede_Tecnica__c, vlocity_cmt__PremiseId__r.vlocity_cmt__Floor__c, vlocity_cmt__PremiseId__r.vlocity_cmt__UnitNumber__c, vlocity_cmt__PremiseId__r.vlocity_cmt__StreetAddress__c, vlocity_cmt__PremiseId__r.vlocity_cmt__City__c
                                FROM vlocity_cmt__InventoryItems__r
                                WHERE vlocity_cmt__Status__c = 'I0100' AND RecordType.DeveloperName = 'AQP_Contatore'
                        ),
                        AQP_Subparticella_Subparticella__c,
                        AQP_Particella_Catastale__c,
                        AQP_Foglio_Catastale__c,
                        AQP_Sezione_Urbana__c,
                        AQP_Codice_Catastale_Ubicazione__c,
                        vlocity_cmt__InstallationType__c,
                        vlocity_cmt__PremisesId__r.vlocity_cmt__Floor__c,
                        vlocity_cmt__PremisesId__r.vlocity_cmt__UnitNumber__c,
                        vlocity_cmt__PremisesId__r.vlocity_cmt__StreetAddress__c,
                        vlocity_cmt__PremisesId__r.vlocity_cmt__City__c,
                        AQP_Latitiudine__c,
                        AQP_Longitudine__c
                FROM vlocity_cmt__ServicePoint__c
                WHERE Id = :caso.AQP_Service_point__c
        ];

        req.codiceSocieta = 'AQP';
        req.CodiceCA = caso.AQP_BillingAccount__r.AQP_Conto_Contrattuale__c;
        if (String.isEmpty(caso.Account.AQP_Business_Partner__c) && caso.AQP_Processo__c.equalsIgnoreCase(AQP_Constants.NOME_PROCESSO_VOLTURA)) {
            req.CodiceBP = generateBPTempCode();
        } else {
            req.CodiceBP = caso.Account.AQP_Business_Partner__c;
        }
        req.IdTicketSOL = caso.AQP_ID_Ticket_SOL__c;
        req.tipoLavoro = caso.AQP_Tassonomia__r.AQP_Tipo_Lavoro__c;
        req.IdTicketACS = caso.AQP_TICKET_ID__c;
        if (String.isNotBlank(caso.AQP_ID_Ticket_SOL__c)) {
            req.DataTicketSOL = AQP_Utility.da10a8(caso.AQP_Data_Richiesta__c);
        }
        if (caso.AQP_Processo__c == AQP_Constants.NOME_PROCESSO_INNOVAZIONE_PREVENTIVO || caso.AQP_Processo__c == AQP_Constants.NOME_PROCESSO_INNOVAZIONE_VOLTURA) {
            if (caso.AQP_Data_chiusura_Lavori__c != null) {
                req.DataTicketACS = AQP_Utility.da10a8(caso.AQP_Data_chiusura_Lavori__c);
            } else {
                req.DataTicketACS = AQP_Utility.da10a8(caso.AQP_Data_richiesta__c);
            }
        } else {
            req.DataTicketACS = AQP_Utility.da10a8(caso.AQP_Data_richiesta__c);
        }
        req.idTicketNuovoAllaccio = caso.ParentId != null ? caso.Parent.AQP_TICKET_ID__c : '';
        req.ticketMultiploPadre = caso.Parent.ParentId != null ? caso.Parent.Parent.AQP_TICKET_ID__c : '';
        if (req.ticketMultiploPadre == '' && AQP_Utility.isRastrelliera(caso.Id)) {
            req.ticketMultiploPadre = caso.ParentId != null ? caso.Parent.AQP_TICKET_ID__c : '';
        }

        if (appAperto != null && appAperto.Id != null) {
            req.IdAppuntamentoAgenda = Integer.valueOf(appAperto.AQP_Id_Appuntamento__c);
        }
        if (fascia != null) {
            if (fascia.idApp != null) {
                req.IdAppuntamentoAgenda = Integer.valueOf(fascia.idApp); //LDRAGO
            }
            req.DataAppuntamento = fascia.dataAppuntamento;
            req.FasciaAAppuntamento = fascia.fasciaAApp;
            req.FasciaDaAppuntamento = fascia.fasciaDaApp;
            //req.IdFasciaGeocall = fascia.idFascia;
            if (fascia.idFascia != null) {
                req.IdFasciaGeocall = Integer.ValueOf(fascia.idFascia); //LDRAGO
            }
        }
        if (appDaConf.id != null) {
            req.ConPresenzaCliente = appDaConf.AQP_Concordato__c;
        }

        DateTime dt = System.now();
        String dataoraNow = '' + dt.year() + addZeroDate(dt.month()) + addZeroDate(dt.day()) + addZeroDate(dt.hour()) + addZeroDate(dt.minute()) + addZeroDate(dt.second());
        req.DataOraRicezioneRichiesta = dataoraNow;

        //BP?
        req.ProvinciaDomicilioIntestatario = caso.Account?.vlocity_cmt__PremisesId__r?.vlocity_cmt__State__c;
        req.ComuneDomicilioIntestatario = caso.Account?.vlocity_cmt__PremisesId__r?.vlocity_cmt__City__c;
        req.FrazioneLocalitaDomicilioIntestatario = caso.Account?.vlocity_cmt__PremisesId__r?.AQP_Frazione__c;
        req.IndirizzoDomicilioIntestatario = caso.Account?.vlocity_cmt__PremisesId__r?.vlocity_cmt__StreetAddress__c;
        req.NazioneDomicilioIntestatario = caso.Account?.vlocity_cmt__PremisesId__r?.vlocity_cmt__Country__c;
        req.TelDomicilioIntestatario = caso.Account?.vlocity_cmt__PremisesId__r?.AQP_Phone__c;
        req.Tel2DomicilioIntestatario = caso.Account?.vlocity_cmt__PremisesId__r?.AQP_MobilePhone__c;
        req.CAPDomicilioIntestatario = caso.Account?.vlocity_cmt__PremisesId__r?.vlocity_cmt__PostalCode__c;
        req.CivicoDomicilioIntestatario = caso.Account?.vlocity_cmt__PremisesId__r?.vlocity_cmt__UnitNumber__c != null ? caso.Account?.vlocity_cmt__PremisesId__r?.vlocity_cmt__UnitNumber__c.left(5) : null;
        req.SottocivicoDomicilioIntestatario = caso.Account?.vlocity_cmt__PremisesId__r?.vlocity_cmt__Floor__c;
        req.FaxDomicilioIntestatario = caso.Account?.vlocity_cmt__PremisesId__r?.AQP_Fax__c;
        req.EMail = caso.AQP_Email_Ricontatto__c;
        //req.PEC = caso.AQP_Indirizzo_Pec_CC__c;

        //DOVE TROVIAMO LE INFO?
        req.ProvinciaRecapitoIntestatario = caso.AQP_BillingAccount__r?.vlocity_cmt__PremisesId__r?.vlocity_cmt__State__c;
        req.ComuneRecapitoIntestatario = caso.AQP_BillingAccount__r?.vlocity_cmt__PremisesId__r?.vlocity_cmt__City__c;
        req.FrazioneLocalitaRecapitoIntestatario = caso.AQP_BillingAccount__r?.vlocity_cmt__PremisesId__r?.AQP_Frazione__c;
        req.IndirizzoRecapitoIntestatario = caso.AQP_BillingAccount__r?.vlocity_cmt__PremisesId__r?.vlocity_cmt__StreetAddress__c;
        req.NazioneRecapitoIntestatario = caso.AQP_BillingAccount__r?.vlocity_cmt__PremisesId__r?.vlocity_cmt__Country__c;
        req.CAPRecapitoIntestatario = caso.AQP_BillingAccount__r?.vlocity_cmt__PremisesId__r?.vlocity_cmt__PostalCode__c;
        req.CivicoRecapitoIntestatario = caso.AQP_BillingAccount__r?.vlocity_cmt__PremisesId__r?.vlocity_cmt__UnitNumber__c != null ? caso.AQP_BillingAccount__r?.vlocity_cmt__PremisesId__r?.vlocity_cmt__UnitNumber__c.left(5) : null;
        req.SottocivicoRecapitoIntestatario = caso.AQP_BillingAccount__r?.vlocity_cmt__PremisesId__r?.vlocity_cmt__Floor__c;
        req.DenominazioneRecapitoBollettaCA = caso.Account.Name;
        req.PressoRecapitoIntestatario = caso.AQP_BillingAccount__r?.vlocity_cmt__PremisesId__r?.AQP_Presso_c_o__c;
        req.Via2RecapitoIntestatario = caso.AQP_BillingAccount__r?.vlocity_cmt__PremisesId__r?.vlocity_cmt__AlternateStreetAddress__c;
        req.CasellaPostaleRecapitoIntestatario = caso.AQP_BillingAccount__r?.vlocity_cmt__PremisesId__r?.AQP_Casella_Postale__c;

        //INTESTATARIO
        req.CognomeIntestatario = caso.Account.AQP_Cognome__c;
        req.NomeIntestatario = caso.Account.AQP_Nome__c;
        req.RagioneSocialeIntestatario = caso.Account.AQP_Ragione_Sociale__c;
        req.SessoIntestatario = caso.Account.AQP_Sesso__c;
        req.PrivatoOrganizzazioneIntestatario = caso.Account.recordType.DeveloperName == 'AQP_Privato' ? 1 : 2;
        req.PersonaFisicaGiuridicaIntestatario = caso.Account.AQP_Categoria__c == 'Z010' ? 1 : 2; //LDRAGO
        req.LuogoNascitaInstestatario = caso.Account.AQP_Luogo_di_nascita__c;
        if (caso.Account.AQP_Data_di_nascita__c != null) {
            dt = caso.Account.AQP_Data_di_nascita__c;
            string dataDiNascita = '' + dt.year() + addZeroDate(dt.month()) + addZeroDate(dt.day());
            req.DatadinascitaPersonaFisicaIntestatario = dataDiNascita;
        }
        req.luogoRegistrazioneImpresaIntestatario = caso.Account.AQP_Numero_Identificativo_Iscrizione_Di__c;
        req.NumeroRegistroImpresaIntestatario = caso.Account.AQP_Numero_Identificativo_Iscrizione__c;
        req.CodiceFiscaleInstestatario = caso.Account.AQP_Codice_Fiscale__c;
        req.PIVAIntestatario = caso.Account.AQP_Partita_IVA__c;
        req.ClassificazioneFiscaleCliente = caso.Account.AQP_Regime_IVA__c;

        //RICHIEDENTE
        req.CognomeRichiedente = caso.Contact?.LastName;
        req.NomeRichiedente = caso.Contact?.FirstName;
        req.telefonoRichiedente = caso.AQP_Numero_Ricontatto__c;
        req.CFRichiedente = caso.Contact?.AQP_Codice_Fiscale__c;
        if (caso.AQP_Processo__c == AQP_Constants.NOME_PROCESSO_NUOVO_CONTRATTO || caso.AQP_Processo__c == AQP_Constants.NOME_PROCESSO_NUOVO_ALLACCIO) {
            req.CodiceImpiantoPadre = caso.AQP_Service_point__r?.AQP_Impianto_Padre__r?.vlocity_cmt__ServicePointNumber__c;
        }
        req.ContrattoDaSubentrareIinnovare = caso.AQP_contract__r?.AQP_Numero_Contratto__c;
        req.ContatoreDaSostituire = '';
        req.LivelloGestioneScaricoAbitato = caso.AQP_Abitato__r?.AQP_LIVELLOGESTIONESCARICOABITATO__c;
        req.DettaglioRichiestaACS = caso.description != null ? caso.description.left(299) : null;
        req.CodiceImpianto = caso.AQP_Service_point__r?.vlocity_cmt__ServicePointNumber__c;
        req.Divisione = caso.AQP_Abitato__r.AQP_Divisione__c;
        req.Magazzino = caso.AQP_Abitato__r.AQP_Magazzino__c;

        //[START MOD RM 28/12/2023]  @Author:r.mauriello@almaviva.it @Description: Nuova gestione Documenti checklistItems
        Map<String, String> idDocs = retrieveChecklistItem(caso);
        req.idDocumentiConsegnati = idDocs.get('documentiAcquisti');
        //[END MOD RM 28/12/2023] @Author:r.mauriello@almaviva.it @Description: Nuova gestione Documenti checklistItems

        AQP_EsitoWFSapRestWS.EsitoRequest esitoRequest = new AQP_EsitoWFSapRestWS.EsitoRequest();
        List<Task_WFSAP__c> taskWFSapPIEsito = [
                SELECT ID, AQP_idCallout__c, AQP_Request__c
                FROM Task_WFSAP__c
                WHERE AQP_Case__c = :caso.Id AND AQP_Nome_WFSAP__c = 'EsitoWfSap' //AND AQP_idCallout__c = :taskWFSapPI[0].AQP_idCallout__c
                ORDER BY CreatedDate DESC
                LIMIT 1
        ];
        if (taskWFSapPIEsito.size() > 0) {
            esitoRequest = (AQP_EsitoWFSapRestWS.EsitoRequest) JSON.deserialize(taskWFSapPIEsito[0].AQP_Request__c, AQP_EsitoWFSapRestWS.EsitoRequest.class);
            for (AQP_EsitoWFSapRestWS.UbicazioneApparecchiatura apparec : esitoRequest.Ubicazioni_Apparecchiature) {
                if (apparec.ID_Apparecchiatura.equalsIgnoreCase('Acqua')) {
                    req.CodiceUbicazioneApparecchiaturaAcqua = apparec.ID_Ubicazione;
                    break;
                }
            }
            req.CodZCOC = esitoRequest.Codice_ZCOC;

            List<AQP_EsitoWFSapRestWS.UbicazioneApparecchiatura> listaApparFogneSAP = esitoRequest.Ubicazioni_Apparecchiature;
            Integer i = 0;
            while (i < listaApparFogneSAP.size()) {
                if (listaApparFogneSAP[i].ID_Apparecchiatura.equalsIgnoreCase('ACQUA')) {
                    listaApparFogneSAP.remove(i);
                    break;
                }
                i++;
            }
        }

        //UBICAZIONI FOGNA START

        //20240212 LDRAGO per aggiungere le ubicazioniSAP alle fogne da passare a Geocall START
        //Integer x = 0;
        //20240212 LDRAGO per aggiungere le ubicazioniSAP alle fogne da passare a Geocall END
        /** [START MOD FI 16/07/2024-14:41]  @Author:f.irrissuto@almaviva.it @Description: Fix recupero ubicazioni dall'appuntamento **/
        /*List<AQP_Ubicazione_Impianto__c> listUbicazioniFognaDaEsitoAppGeocall = AQP_ApexCondizioni.getUbicazioniImpiantoDaEsitoAppuntamento(esitoAppGeo);
        i = 0;
        while (i < listUbicazioniFognaDaEsitoAppGeocall.size()) {
            if (listUbicazioniFognaDaEsitoAppGeocall[i].AQP_Tipo_Impianto__c.equalsIgnoreCase('Idrico')) {
                listUbicazioniFognaDaEsitoAppGeocall.remove(i);
                break;
            }
            i++;
        }*/
        if (esitoAppGeoId != null) {
            List<AQP_Ubicazione_Impianto__c> ubicazioneFognaList = [
                    SELECT Id, AQP_Stradario__r.AQP_ID_Codice_Tratto_Via__c, AQP_Via4__c, Civico__c, Sotto_Civico__c, AQP_Fogna_Consortile_Ubicazione__c, AQP_Latitudine__c, AQP_Longitutine__c, Impianto__c, AQP_Cod_Ubic_App_Fogna__c
                    FROM AQP_Ubicazione_Impianto__c
                    WHERE AQP_Appuntamento__c = :esitoAppGeoId AND RecordTypeId = :AQP_Constants.UBICAZIONE_FOGNA_RECORDTYPEID
            ];
            if (!ubicazioneFognaList.isEmpty()) {
                req.UbicazioneFogna = new List<aQP_GeoCallSchemaController.reqUbicazioneFogna>();
                for (AQP_Ubicazione_Impianto__c ui : ubicazioneFognaList) {
                    aQP_GeoCallSchemaController.reqUbicazioneFogna ubFogn = new aQP_GeoCallSchemaController.reqUbicazioneFogna();
                    ubFogn.IdtrattoUnviocoUbicazioneFogna = ui.AQP_Stradario__r.AQP_ID_Codice_Tratto_Via__c;
                    ubFogn.Descrizionevia4UbicazioneFogna = ui.AQP_Via4__c;
                    ubFogn.CivicoUbicazioneFogna = ui.Civico__c;
                    ubFogn.SottocivicoUbicazioneFogna = ui.Sotto_Civico__c;
                    ubFogn.FognaConsortileUbicazione = ui.AQP_Fogna_Consortile_Ubicazione__c;
                    ubFogn.LatitudineUbicazioneFogna = ui.AQP_Latitudine__c;
                    ubFogn.LongitudineUbicazioneFogna = ui.AQP_Longitutine__c;
                    ubFogn.CollocazionePozzetto = null;
                    ubFogn.DaubicareUbicatoFogna = ui.Impianto__c;
                    ubFogn.CodiceUbicazioneApparecchiaturaFogna = ui.AQP_Cod_Ubic_App_Fogna__c;
                    req.UbicazioneFogna.add(ubFogn);
                    //20240212 LDRAGO per aggiungere le ubicazioniSAP alle fogne da passare a Geocall START
                    //ubFogn.CodiceUbicazioneApparecchiaturaFogna = listaApparFogneSAP[x].ID_Ubicazione;
                    //x++;
                    //20240212 LDRAGO per aggiungere le ubicazioniSAP alle fogne da passare a Geocall END
                }
            }
        }

        if (caso.AQP_Migrato__c && caso.AQP_Sottocategoria__c == 'Nuovo Contratto') {
            //20241007
            req.tipoLavoro = 'N';
            req.CodZCOC = caso.AQP_CODICE_ZCOC__c;
            req.IdTicketACS = caso.Parent.AQP_TICKET_ID__c;
        }
        /** [END MOD FI]  @Author:f.irrissuto@almaviva.it @Description: Fix recupero ubicazioni dall'appuntamento **/
        //UBICAZIONI FOGNA END
        return req;
    }

    public static Case getInfoCase(Case caso) {
        caso = [
                SELECT
                        id,
                        AQP_Migrato__c,
                        AQP_CODICE_ZCOC__c,
                        Account.AQP_Categoria__c,
                        AQP_Service_point__c,
                        AQP_ID_Ticket_SOL__c,
                        AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.AQP_MobilePhone__c,
                        AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.AQP_Frazione__c,
                        AQP_Abitato__r.AQP_Divisione__c,
                        AQP_Abitato__r.AQP_Magazzino__c,
                        AQP_Contract__r.AQP_Operando_AF_CLI_STA__c,
                        AQP_Processo__c,
                        AQP_Categoria__c,
                        AQP_Sottocategoria__c,
                        AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.AQP_Casella_Postale__c,
                        AQP_Tassonomia__r.AQP_Tipo_Servizio__c,
                        Account.AQP_Codice_Fiscale_Numerico__c,
                        Account.Name,
                        Account.AQP_Cognome__c,
                        Account.AQP_Nome__c,
                        AQP_Email_Ricontatto__c,
                        AQP_Macrocategoria__c,
                        AQP_Tassonomia__r.AQP_Tipo_Allaccio__c,
                        AQP_Tassonomia__r.AQP_Tipo_Lavoro__c,
                        AQP_BillingAccount__r.name,
                        Account.AQP_Sesso__c,
                        Account.RecordType.DeveloperName,
                        Account.AQP_Luogo_di_nascita__c,
                        Account.AQP_Data_di_nascita__c,
                        Contact.lastname,
                        AQP_Numero_Ricontatto__c,
                        Contact.AQP_codice_fiscale__c,
                        ParentId,
                        Parent.AQP_TICKET_ID__c,
                        Parent.AQP_Service_Point__r.vlocity_cmt__ServicePointNumber__c,
                        description,
                        AQP_Service_point__r.vlocity_cmt__ServicePointNumber__c,
                        AQP_Service_point__r.AQP_Impianto_Padre__r.vlocity_cmt__ServicePointNumber__c,
                        AQP_Contract__r.AQP_Numero_Contratto__c,
                        Contact.firstname,
                        Account.AQP_Tipo_di_tassa__c,
                        Account.AQP_Partita_IVA__c,
                        Account.AQP_Codice_Fiscale__c,
                        Account.AQP_Numero_Identificativo_Iscrizione_Di__c,
                        Account.AQP_Numero_Identificativo_Iscrizione__c,
                        Account.AQP_Ragione_Sociale__c,
                        AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.vlocity_cmt__StreetAddress__c,
                        AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.AQP_Phone__c,
                        AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.vlocity_cmt__UnitNumber__c,
                        AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.vlocity_cmt__Floor__c,
                        AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.AQP_Fax__c,
                        AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.vlocity_cmt__State__c,
                        AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.vlocity_cmt__Country__c,
                        AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.vlocity_cmt__PostalCode__c,
                        AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.AQP_Presso_c_o__c,
                        AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.vlocity_cmt__AlternateStreetAddress__c,
                        AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.vlocity_cmt__City__c,
                        Account.vlocity_cmt__PremisesId__r.vlocity_cmt__StreetAddress__c,
                        Account.vlocity_cmt__PremisesId__r.AQP_Phone__c,
                        Account.vlocity_cmt__PremisesId__r.vlocity_cmt__UnitNumber__c,
                        Account.vlocity_cmt__PremisesId__r.vlocity_cmt__Floor__c,
                        Account.vlocity_cmt__PremisesId__r.AQP_Fax__c,
                        Account.vlocity_cmt__PremisesId__r.vlocity_cmt__State__c,
                        Account.vlocity_cmt__PremisesId__r.vlocity_cmt__Country__c,
                        Account.vlocity_cmt__PremisesId__r.vlocity_cmt__PostalCode__c,
                        Account.vlocity_cmt__PremisesId__r.AQP_Presso_c_o__c,
                        Account.vlocity_cmt__PremisesId__r.vlocity_cmt__AlternateStreetAddress__c,
                        Account.vlocity_cmt__PremisesId__r.vlocity_cmt__City__c,
                        Account.AQP_Regime_IVA__c,
                        Account.AQP_business_partner__c,
                        AQP_ticket_id__c,
                        AQP_Data_Richiesta__c,
                        Account.vlocity_cmt__PremisesId__r.AQP_MobilePhone__c,
                        Account.vlocity_cmt__PremisesId__r.AQP_Frazione__c,
                        AQP_Contract__r.AQP_Comune_immobile_da_servire__c,
                        AQP_Contract__r.vlocity_cmt__ContractType__c,
                        AQP_Contract__r.AQP_Uso_Servizio__c,
                        AQP_Contract__r.AQP_Settore_Industriale__c,
                        AQP_Contract__r.AQP_Operando_AF_NUMCO__c,
                        AQP_Contract__r.AQP_Operando_AF_MODCO__c,
                        AQP_Contract__r.AQP_Operando_AR_QREFL__c,
                        AQP_Abitato__r.AQP_LIVELLOGESTIONESCARICOABITATO__c,
                        AQP_Data_chiusura_Lavori__c,
                        Parent.Parent.AQP_TICKET_ID__c,
                        Parent.ParentId,
                        Parent.AQP_Processo__c,
                        Parent.AQP_Migrato__c,
                        AQP_Service_Point__r.AQP_Longitudine__c,
                        AQP_Service_Point__r.AQP_Latitiudine__c, AQP_BillingAccount__r.AQP_Conto_Contrattuale__c
                FROM Case
                WHERE Id = :caso.Id
                LIMIT 1
        ];

        return caso;
    }

    public static aQP_GeoCallSchemaController.requestConfermaAppuntamento generaRequestConfermaAppuntamentoAutomatico(Case caso, aQP_GeoCallSchemaController.FasciaOraria fascia, AQP_Appuntamento__c appAperto) {
        aQP_GeoCallSchemaController.requestConfermaAppuntamento req = new aQP_GeoCallSchemaController.requestConfermaAppuntamento();
        caso = getInfoCase(caso);
        AQP_Appuntamento__c esitoAppunt;
        List<vlocity_cmt__ServicePoint__c> sp = [
                SELECT
                        id,
                        AQP_Accessibilita_Contatore__c,
                        AQP_Posizione_Contatore__c,
                        vlocity_cmt__ServicePointNumber__c,
                        (
                                SELECT id, vlocity_cmt__SerialNumber__c, AQP_Sede_Tecnica__c, vlocity_cmt__PremiseId__r.vlocity_cmt__Floor__c, vlocity_cmt__PremiseId__r.vlocity_cmt__UnitNumber__c, vlocity_cmt__PremiseId__r.vlocity_cmt__StreetAddress__c, vlocity_cmt__PremiseId__r.vlocity_cmt__City__c
                                FROM vlocity_cmt__InventoryItems__r
                                WHERE vlocity_cmt__Status__c = 'I0100' AND RecordType.DeveloperName = 'AQP_Contatore'
                        ),
                        AQP_Subparticella_Subparticella__c,
                        AQP_Particella_Catastale__c,
                        AQP_Foglio_Catastale__c,
                        AQP_Sezione_Urbana__c,
                        AQP_Codice_Catastale_Ubicazione__c,
                        vlocity_cmt__InstallationType__c,
                        vlocity_cmt__PremisesId__r.vlocity_cmt__Floor__c,
                        vlocity_cmt__PremisesId__r.vlocity_cmt__UnitNumber__c,
                        vlocity_cmt__PremisesId__r.vlocity_cmt__StreetAddress__c,
                        vlocity_cmt__PremisesId__r.vlocity_cmt__City__c,
                        AQP_Latitiudine__c,
                        AQP_Longitudine__c
                FROM vlocity_cmt__ServicePoint__c
                WHERE Id = :caso.AQP_Service_point__c
        ];

        if (caso.AQP_Categoria__c != 'Innovazione' && caso.AQP_Categoria__c != 'Voltura con Innovazione' && caso.AQP_Categoria__c != 'Subentro e Innovazione') {
            //LOGICHE APPUNTAMENTO NUOVO CONTRATTO

            List<AQP_Appuntamento__c>esitoAppuntList = [
                    SELECT Id, AQP_Request__c, AQP_TIPO_ALLACCIO_DA_REALIZZARE__c, AQP_TIPO_IMPIANTO__c, AQP_N_MODULI_CONTRATTUALI__c, AQP_TIPO_SCARICO__c, AQP_TIPO_USO__c, AQP_Tipo_Concessione_Edilizia__c, AQP_Numero_Concessione_Edilizia__c, AQP_DATA_CONCESSIONE_EDILIZIA__c, AQP_COMUNE_CONCESSIONE_EDILIZIA__c, AQP_NUMERO_AUTORIZZAZIONE_SCARICO__c, AQP_DATA_AUTORIZZAZIONE_SCARICO__c, AQP_COMUNE_CATASTALE__c, AQP_CODICE_COMUNE_CATASTALE__c, AQP_SEZIONE_URBANA__c, AQP_FOGLIO__c, AQP_PARTICELLA__c, AQP_SUB__c, AQP_COMPONENTI_NUCLEO__c, AQP_COMUNE_AUTORIZZAZIONE_SCARICO__c, AQP_NON_ACCATASTATO__c, AQP_Non_accatastabile__c, AQP_SETTORE_INDUSTRIALE__c, AQP_LONGITUDINEBOOKING__c, AQP_LATITUDINEBOOKING__c, AQP_VIA_ACQUA__c, AQP_VIA4_ACQUA__c, AQP_CIVICO_ACQUA__c, AQP_SOTTOCIVICO_ACQUA__c, AQP_CLIENTE_STAGIONALE__c, AQP_da_ubicare_acqua__c, AQP_VIA_EDIFICIO__c, AQP_VIA4_EDIFICIO__c, AQP_CIVICO_EDIFICIO__c, AQP_SOTTOCIVICO_EDIFICIO__c, AQP_MANOMISSIONE_SEDE_STRADALE__c
                    FROM AQP_Appuntamento__c
                    WHERE AQP_Case__c = :caso.ParentId AND AQP_Stato__c = 'ATTIVITA CONCLUSA'
                    ORDER BY CreatedDate DESC
                    LIMIT 1
            ];
            if (!esitoAppuntList.isEmpty()) {
                esitoAppunt = esitoAppuntList[0];
            }
            List<AQP_Ulteriori_Dettagli__c> ulterioriDettagli = [
                    SELECT
                            id,
                            AQP_Non_Accatastato__c,
                            AQP_Uso_Servizio__c,
                            AQP_ComuneConcessione__r.Name,
                            AQP_Non_Accatastabile__c,
                            AQP_Nr_Autorizzazione_AUA__c,
                            AQP_Data_rilascio_AUA__c,
                            AQP_Codice_Ateco__r.AQP_Codice_Ateco__c,
                            (
                                    SELECT id, AQP_Info_Manto_Stradale__r.AQP_Altro__c, AQP_Reparto__r.AQP_Codice_Zona_Stagionale__c, AQP_Latitudine__c, AQP_Longitutine__c, impianto__c, AQP_Via4__c, AQP_Via__c, AQP_Localita__c, AQP_Provincia__c, Civico__c, Sotto_Civico__c, AQP_Stradario__r.AQP_ID_Codice_Tratto_Via__c
                                    FROM Ubicazione_Impianti__r
                                    WHERE AQP_Tipo_Impianto__c = 'Integrato' OR AQP_Tipo_Impianto__c = 'Idrico'
                            ),
                            AQP_Codice__c,
                            AQP_Foglio_di_mappa__c,
                            AQP_Il__c,
                            AQP_Nr_Componenti_familiari__c,
                            AQP_Nr_Autorizzazione__c,
                            AQP_Comune__r.Name,
                            AQP_Comune_concessione__c,
                            AQP_Data_rilascio_concessione__c,
                            AQP_Nr_Concessione_edilizia__c,
                            AQP_Subalterno_particella__c,
                            AQP_Particella__c,
                            AQP_Sezione_urbana__c,
                            AQP_Tipo_allaccio_da_realizzare__c,
                            AQP_Desc_Tipo_Impianto__c,
                            AQP_Moduli_Impegnativi_Contr_Nr__c,
                            AQP_Tipo_di_scarico__c,
                            AQP_Uso_AQP__c,
                            AQP_Immobile__c
                    FROM AQP_Ulteriori_Dettagli__c
                    WHERE AQP_Case__c = :caso.Id AND AQP_Stato__c = 'Chiuso'
            ];
            if (caso.AQP_Processo__c.equalsIgnoreCase(AQP_Constants.NOME_PROCESSO_VOLTURA)) {
                req.tipoAllaccio = caso.AQP_Tassonomia__r.AQP_Tipo_Allaccio__c;
            } else {
                req.TipoAllaccio = ulterioriDettagli[0].AQP_Tipo_allaccio_da_realizzare__c;
            }
            req.tipoServizio = 'I';
            req.TipoImpianto = ulterioriDettagli[0].AQP_Desc_Tipo_Impianto__c; //vlocity_cmt__ServicePoint__c.vlocity_cmt__InstallationType__c
            req.NModuliContrattuali = String.valueOf(Integer.valueof(ulterioriDettagli[0].AQP_Moduli_Impegnativi_Contr_Nr__c)); //Contratto .AQP_Operando_AF_NUMCO__c
            req.Tiposcarico = ulterioriDettagli[0].AQP_Tipo_di_scarico__c; //??
            req.UsoDelServizio = ulterioriDettagli[0].AQP_Uso_Servizio__c; //??f
            req.TipoConcessioneEdilizia = ulterioriDettagli[0].AQP_Immobile__c;
            req.NumeroConcessioneEdilizia = String.valueOf(ulterioriDettagli[0].AQP_Nr_Concessione_edilizia__c);
            if (ulterioriDettagli[0].AQP_Data_rilascio_concessione__c != null) {
                req.DataConcessioneEdilizia = '' + ulterioriDettagli[0].AQP_Data_rilascio_concessione__c.year() + addZeroDate(ulterioriDettagli[0].AQP_Data_rilascio_concessione__c.month()) + addZeroDate(ulterioriDettagli[0].AQP_Data_rilascio_concessione__c.day());
            }
            req.ComuneConcessioneEdilizia = ulterioriDettagli[0].AQP_ComuneConcessione__r.Name;
            //[START MOD 20/12/2023] @Author: Carmine Calvanese @Description:BG-000688
            req.NumeroAutorizzazioneScarico = String.valueOf(ulterioriDettagli[0].AQP_Nr_Autorizzazione_AUA__c);
            if (ulterioriDettagli[0].AQP_Data_rilascio_AUA__c != null) {
                req.DataAutorizzazioneScarico = AQP_Utility.Da10a8(ulterioriDettagli[0].AQP_Data_rilascio_AUA__c); //LDRAGO
            }
            //[END MOD 20/12/2023] @Author: Carmine Calvanese @Description:BG-000688
            req.ComuneCatastale = ulterioriDettagli[0].AQP_Comune__r.Name; //Query su Comuni Catastali
            req.CodiceComuneCatastale = ulterioriDettagli[0].AQP_Codice__c; //vlocity_cmt__ServicePoint__c.AQP_Codice_Catastale_Ubicazione__c
            req.SezioneUrbana = ulterioriDettagli[0].AQP_Sezione_urbana__c; //vlocity_cmt__ServicePoint__c.AQP_Sezione_Urbana__c
            req.Foglio = String.valueOf(ulterioriDettagli[0].AQP_Foglio_di_mappa__c); //vlocity_cmt__ServicePoint__c.AQP_Foglio_Catastale__c
            req.Particella = String.valueOf(ulterioriDettagli[0].AQP_Particella__c); //vlocity_cmt__ServicePoint__c.AQP_Particella_Catastale__c
            req.Sub = String.valueOf(ulterioriDettagli[0].AQP_Subalterno_particella__c); //vlocity_cmt__ServicePoint__c.AQP_Subparticella_Subparticella__c
            req.NComponentiNucleo = Integer.valueOf(ulterioriDettagli[0].AQP_Nr_Componenti_familiari__c);
            req.ComuneAmministrativo = '';
            req.ComuneAutorizzazioneScarico = null;
            req.NonAccatastato = ulterioriDettagli[0].AQP_Non_Accatastato__c ? 'S' : 'N';
            req.NonAccatastabile = ulterioriDettagli[0].AQP_Non_Accatastabile__c ? 'S' : 'N';
            req.SettoreIndustriale = ulterioriDettagli[0].AQP_Codice_Ateco__r.AQP_Codice_Ateco__c;
            List<AQP_Ubicazione_Impianto__c> ubicazioneImpianti = ulterioriDettagli[0].Ubicazione_Impianti__r;
            if (ubicazioneImpianti.isEmpty()) {
                List<AQP_Ulteriori_Dettagli__c> ulterioriDettagliPadre = [
                        SELECT
                                id,
                                AQP_Non_Accatastato__c,
                                AQP_Uso_Servizio__c,
                                AQP_Non_Accatastabile__c,
                                AQP_Nr_Autorizzazione_AUA__c,
                                AQP_Data_rilascio_AUA__c,
                                AQP_Codice_Ateco__r.AQP_Codice_Ateco__c,
                                (
                                        SELECT id, AQP_Info_Manto_Stradale__r.AQP_Altro__c, AQP_Reparto__r.AQP_Codice_Zona_Stagionale__c, AQP_Latitudine__c, AQP_Longitutine__c, impianto__c, AQP_Via4__c, AQP_Via__c, AQP_Localita__c, AQP_Provincia__c, Civico__c, Sotto_Civico__c, AQP_Stradario__r.AQP_ID_Codice_Tratto_Via__c
                                        FROM Ubicazione_Impianti__r
                                        WHERE AQP_Tipo_Impianto__c = 'Integrato' OR AQP_Tipo_Impianto__c = 'Idrico'
                                ),
                                AQP_Codice__c,
                                AQP_Foglio_di_mappa__c,
                                AQP_Il__c,
                                AQP_Nr_Componenti_familiari__c,
                                AQP_Nr_Autorizzazione__c,
                                AQP_Comune__r.Name,
                                AQP_Comune_concessione__c,
                                AQP_Data_rilascio_concessione__c,
                                AQP_Nr_Concessione_edilizia__c,
                                AQP_Subalterno_particella__c,
                                AQP_Particella__c,
                                AQP_Sezione_urbana__c,
                                AQP_Tipo_allaccio_da_realizzare__c,
                                AQP_Desc_Tipo_Impianto__c,
                                AQP_Moduli_Impegnativi_Contr_Nr__c,
                                AQP_Tipo_di_scarico__c,
                                AQP_Uso_AQP__c,
                                AQP_Immobile__c
                        FROM AQP_Ulteriori_Dettagli__c
                        WHERE AQP_Case__c = :caso.ParentId AND AQP_Stato__c = 'Chiuso'
                ];

                if (ulterioriDettagliPadre.size() > 0) {
                    ubicazioneImpianti = ulterioriDettagliPadre[0].Ubicazione_Impianti__r;
                }
            }

            if (!ubicazioneImpianti.isEmpty()) {
                req.LongitudineBooking = ubicazioneImpianti[0].AQP_Longitutine__c;
                req.LatitudineBooking = ubicazioneImpianti[0].AQP_Latitudine__c;
                req.IdtrattoUnviocoUbicazioneAcqua = ubicazioneImpianti[0].AQP_Stradario__r?.AQP_ID_Codice_Tratto_Via__c;
                req.DescrizioneVia4UbicazioneAcqua = ubicazioneImpianti[0].AQP_Via4__c;
                req.CivicoUbicazioneAcqua = ubicazioneImpianti[0].Civico__c;
                req.SottocivicoUbicazioneAcqua = ubicazioneImpianti[0].Sotto_Civico__c;
                req.LatitugineUbicazione = ubicazioneImpianti[0].AQP_Latitudine__c;
                req.LongitudineUbicazione = ubicazioneImpianti[0].AQP_Longitutine__c;
                //req.ClienteStagionale = ubicazioneImpianti[0].AQP_Reparto__r?.AQP_Codice_Zona_Stagionale__c != null ? 'S' : 'N';
                req.DaubicareUbicato = ubicazioneImpianti[0].Impianto__c;
                //[START MOD A.A. 24/11/2023]  @Author:a.alberini@almaviva.it @Description:
                if (sp.size() > 0) {
                    req.CollocazioneContatore = sp[0].AQP_Posizione_Contatore__c;
                    List<AQP_Stradario__c> stradarioList = [
                            SELECT AQP_ID_Codice_Tratto_Via__c, AQP_HOUSENUM_L__c, AQP_HOUSENUM_H__c
                            FROM AQP_Stradario__c
                            WHERE AQP_STREET__c = :sp[0].vlocity_cmt__PremisesId__r.vlocity_cmt__StreetAddress__c AND AQP_CITY_PART__c = :sp[0].vlocity_cmt__PremisesId__r.vlocity_cmt__City__c
                    ];
                    String civico = sp[0].vlocity_cmt__PremisesId__r.vlocity_cmt__UnitNumber__c;
                    if (!stradarioList.isEmpty()) {
                        for (AQP_Stradario__c str : stradarioList) {
                            if (civico != null && civico.isNumeric() && Integer.valueOf(civico) >= Integer.valueOf(str.AQP_HOUSENUM_L__c) && Integer.valueOf(civico) <= Integer.valueOf(str.AQP_HOUSENUM_H__c)) {
                                req.IdUnivocoTrattoEdificio = str.AQP_ID_Codice_Tratto_Via__c;
                                req.CivicoEdificio = sp[0].vlocity_cmt__PremisesId__r.vlocity_cmt__UnitNumber__c;
                                req.SottocivicoEdificio = sp[0].vlocity_cmt__PremisesId__r.vlocity_cmt__Floor__c;
                                break;
                            }
                        }
                    }
                } else {
                    req.IdUnivocoTrattoEdificio = ubicazioneImpianti[0].AQP_Stradario__r?.AQP_ID_Codice_Tratto_Via__c;
                    req.DescrizioneVIa4Edificio = ubicazioneImpianti[0].AQP_Via4__c;
                    req.CivicoEdificio = ubicazioneImpianti[0].Civico__c;
                    req.SottocivicoEdificio = ubicazioneImpianti[0].Sotto_Civico__c;
                    req.NoteIndirizzoEdificio = '';
                    req.ManomissioneSedeStradale = ubicazioneImpianti[0].AQP_Info_Manto_Stradale__r?.AQP_Altro__c;
                    //[END MOD A.A. 24/11/2023] @Author:a.alberini@almaviva.it @Description:
                }
            } else if (
                    (
                            caso.Parent != null &&
                                    caso.Parent.AQP_Processo__c.equalsIgnoreCase(AQP_Constants.NOME_PROCESSO_NUOVO_ALLACCIO_MIGRATO) &&
                                    caso.Parent.AQP_Migrato__c &&
                                    caso.AQP_Service_Point__r != null &&
                                    String.isNotEmpty(caso.AQP_Service_Point__r.AQP_Longitudine__c) &&
                                    String.isNotEmpty(caso.AQP_Service_Point__r.AQP_Latitiudine__c)
                    )
                            ||
                            (
                                    caso.AQP_Processo__c.equalsIgnoreCase(AQP_Constants.NOME_PROCESSO_VOLTURA) &&
                                            caso.AQP_Service_Point__r != null &&
                                            String.isNotEmpty(caso.AQP_Service_Point__r.AQP_Longitudine__c) &&
                                            String.isNotEmpty(caso.AQP_Service_Point__r.AQP_Latitiudine__c)
                            )
            ) {
                req.LongitudineBooking = caso.AQP_Service_Point__r.AQP_Longitudine__c;
                req.LatitudineBooking = caso.AQP_Service_Point__r.AQP_Latitiudine__c;
            }
        } else {
            //LOGICHE APPUNTAMENTO INNOVAZIONE
            esitoAppunt = [
                    SELECT Id, AQP_Request__c, AQP_COLLOCAZIONE_CONTATORE__c, AQP_LATITUDINE_ACQUA__c, AQP_CONTATORE_DA_SUB_INN__c, AQP_LONGITUDINE_ACQUA__c, AQP_TIPO_ALLACCIO_DA_REALIZZARE__c, AQP_TIPO_IMPIANTO__c, AQP_N_MODULI_CONTRATTUALI__c, AQP_TIPO_SCARICO__c, AQP_TIPO_USO__c, AQP_Tipo_Concessione_Edilizia__c, AQP_Numero_Concessione_Edilizia__c, AQP_DATA_CONCESSIONE_EDILIZIA__c, AQP_COMUNE_CONCESSIONE_EDILIZIA__c, AQP_NUMERO_AUTORIZZAZIONE_SCARICO__c, AQP_DATA_AUTORIZZAZIONE_SCARICO__c, AQP_COMUNE_CATASTALE__c, AQP_CODICE_COMUNE_CATASTALE__c, AQP_SEZIONE_URBANA__c, AQP_FOGLIO__c, AQP_PARTICELLA__c, AQP_SUB__c, AQP_COMPONENTI_NUCLEO__c, AQP_COMUNE_AUTORIZZAZIONE_SCARICO__c, AQP_NON_ACCATASTATO__c, AQP_Non_accatastabile__c, AQP_SETTORE_INDUSTRIALE__c, AQP_LONGITUDINEBOOKING__c, AQP_LATITUDINEBOOKING__c, AQP_VIA_ACQUA__c, AQP_VIA4_ACQUA__c, AQP_CIVICO_ACQUA__c, AQP_SOTTOCIVICO_ACQUA__c, AQP_CLIENTE_STAGIONALE__c, AQP_da_ubicare_acqua__c, AQP_VIA_EDIFICIO__c, AQP_VIA4_EDIFICIO__c, AQP_CIVICO_EDIFICIO__c, AQP_SOTTOCIVICO_EDIFICIO__c, AQP_MANOMISSIONE_SEDE_STRADALE__c
                    FROM AQP_Appuntamento__c
                    WHERE AQP_Case__c = :caso.Id AND AQP_Stato__c = 'ATTIVITA CONCLUSA' AND AQP_TIPO_SERVIZIO__c = 'P'
                    ORDER BY CreatedDate DESC
                    LIMIT 1
            ];

            req.CollocazioneContatore = sp[0].AQP_Posizione_Contatore__c;
            req.tipoAllaccio = esitoAppunt.AQP_TIPO_ALLACCIO_DA_REALIZZARE__c;
            req.TipoImpianto = esitoAppunt.AQP_TIPO_IMPIANTO__c;
            req.NModuliContrattuali = String.valueOf(Integer.Valueof(esitoAppunt.AQP_N_MODULI_CONTRATTUALI__c));
            req.Tiposcarico = esitoAppunt.AQP_TIPO_SCARICO__c;
            req.UsoDelServizio = esitoAppunt.AQP_TIPO_USO__c;
            req.TipoConcessioneEdilizia = esitoAppunt.AQP_Tipo_Concessione_Edilizia__c;
            req.NumeroConcessioneEdilizia = String.valueOf(esitoAppunt.AQP_Numero_Concessione_Edilizia__c);
            if (esitoAppunt.AQP_DATA_CONCESSIONE_EDILIZIA__c != null) {
                req.DataConcessioneEdilizia = AQP_Utility.da10a8(esitoAppunt.AQP_DATA_CONCESSIONE_EDILIZIA__c);
            }
            req.ComuneConcessioneEdilizia = esitoAppunt.AQP_COMUNE_CONCESSIONE_EDILIZIA__c;
            //[START MOD 20/12/2023] @Author: Carmine Calvanese @Description:BG-000688
            req.NumeroAutorizzazioneScarico = esitoAppunt.AQP_NUMERO_AUTORIZZAZIONE_SCARICO__c;
            if (esitoAppunt.AQP_DATA_AUTORIZZAZIONE_SCARICO__c != null) {
                req.DataAutorizzazioneScarico = AQP_Utility.Da10a8(esitoAppunt.AQP_DATA_AUTORIZZAZIONE_SCARICO__c);
            }
            //[END MOD 20/12/2023] @Author: Carmine Calvanese @Description:BG-000688
            req.ComuneCatastale = esitoAppunt.AQP_COMUNE_CATASTALE__c;
            req.CodiceComuneCatastale = esitoAppunt.AQP_CODICE_COMUNE_CATASTALE__c;
            req.SezioneUrbana = esitoAppunt.AQP_SEZIONE_URBANA__c;
            req.Foglio = esitoAppunt.AQP_FOGLIO__c;
            req.Particella = esitoAppunt.AQP_PARTICELLA__c;
            req.Sub = esitoAppunt.AQP_SUB__c;
            req.NComponentiNucleo = Integer.valueOf(esitoAppunt.AQP_COMPONENTI_NUCLEO__c);
            req.ComuneAmministrativo = '';
            req.ComuneAutorizzazioneScarico = esitoAppunt.AQP_COMUNE_AUTORIZZAZIONE_SCARICO__c;
            req.NonAccatastato = esitoAppunt.AQP_NON_ACCATASTATO__c;
            req.NonAccatastabile = esitoAppunt.AQP_Non_accatastabile__c;
            req.SettoreIndustriale = esitoAppunt.AQP_SETTORE_INDUSTRIALE__c;
            req.ContatoreDaSubentrareInnovare = esitoAppunt.AQP_CONTATORE_DA_SUB_INN__c;

            req.LongitudineBooking = esitoAppunt.AQP_LONGITUDINEBOOKING__c;
            req.LatitudineBooking = esitoAppunt.AQP_LATITUDINEBOOKING__c;
            req.LatitugineUbicazione = esitoAppunt.AQP_LATITUDINE_ACQUA__c;
            req.LongitudineUbicazione = esitoAppunt.AQP_LONGITUDINE_ACQUA__c;
            req.IdtrattoUnviocoUbicazioneAcqua = esitoAppunt.AQP_VIA_ACQUA__c;
            req.DescrizioneVia4UbicazioneAcqua = esitoAppunt.AQP_VIA4_ACQUA__c;
            req.CivicoUbicazioneAcqua = esitoAppunt.AQP_CIVICO_ACQUA__c;
            req.SottocivicoUbicazioneAcqua = esitoAppunt.AQP_SOTTOCIVICO_ACQUA__c;
            //req.ClienteStagionale = esitoAppunt.AQP_CLIENTE_STAGIONALE__c;
            req.DaubicareUbicato = esitoAppunt.AQP_da_ubicare_acqua__c;
            //[START MOD A.A. 24/11/2023]  @Author:a.alberini@almaviva.it @Description:
            if (sp.size() > 0) {
                List<AQP_Stradario__c> stradarioList = [
                        SELECT AQP_ID_Codice_Tratto_Via__c, AQP_HOUSENUM_L__c, AQP_HOUSENUM_H__c
                        FROM AQP_Stradario__c
                        WHERE AQP_STREET__c = :sp[0].vlocity_cmt__PremisesId__r.vlocity_cmt__StreetAddress__c AND AQP_CITY_PART__c = :sp[0].vlocity_cmt__PremisesId__r.vlocity_cmt__City__c
                ];
                String civico = sp[0].vlocity_cmt__PremisesId__r.vlocity_cmt__UnitNumber__c;
                if (!stradarioList.isEmpty()) {
                    for (AQP_Stradario__c str : stradarioList) {
                        if (civico != null && civico.isNumeric() && Integer.valueOf(civico) >= Integer.valueOf(str.AQP_HOUSENUM_L__c) && Integer.valueOf(civico) <= Integer.valueOf(str.AQP_HOUSENUM_H__c)) {
                            req.IdUnivocoTrattoEdificio = str.AQP_ID_Codice_Tratto_Via__c;
                            req.CivicoEdificio = sp[0].vlocity_cmt__PremisesId__r.vlocity_cmt__UnitNumber__c;
                            req.SottocivicoEdificio = sp[0].vlocity_cmt__PremisesId__r.vlocity_cmt__Floor__c;
                            break;
                        }
                    }
                }
            } else {
                req.IdUnivocoTrattoEdificio = esitoAppunt.AQP_VIA_EDIFICIO__c;
                req.DescrizioneVIa4Edificio = esitoAppunt.AQP_VIA4_EDIFICIO__c;
                req.CivicoEdificio = esitoAppunt.AQP_CIVICO_EDIFICIO__c;
                req.SottocivicoEdificio = esitoAppunt.AQP_SOTTOCIVICO_EDIFICIO__c;
                req.NoteIndirizzoEdificio = '';
                req.ManomissioneSedeStradale = esitoAppunt.AQP_MANOMISSIONE_SEDE_STRADALE__c;
            }
            req.tipoServizio = 'I';

            AQP_Completamento_Dati__c complDati;
            List<AQP_Completamento_Dati__c> complDatiS = [
                    SELECT AQP_Immobile__c, AQP_Comune_concessione__r.Name, AQP_Numero_Concessione__c, AQP_Data_concessione__c, AQP_Comune_concessione__c, AQP_Numero_alla_fogna__c, AQP_Data_alla_fogna__c, AQP_Sezione_Urbana__c, AQP_Foglio__c, AQP_Particella__c, AQP_Subalterno__c, AQP_Numero_componenti__c, AQP_No_Accatastato__c, AQP_Non_accatastabile__c
                    FROM AQP_Completamento_Dati__c
                    WHERE AQP_Case__c = :caso.ParentId
                    LIMIT 1
            ];

            if (complDatiS.size() > 0) {
                complDati = complDatiS[0];
                req.TipoConcessioneEdilizia = complDati.AQP_Immobile__c != null ? complDati.AQP_Immobile__c : req.TipoConcessioneEdilizia;
                req.NumeroConcessioneEdilizia = complDati.AQP_Numero_Concessione__c != null ? String.valueOf(complDati.AQP_Numero_Concessione__c) : req.NumeroConcessioneEdilizia;
                System.debug('*** controllo->' + complDati.AQP_Comune_concessione__c != null ? 'diversoNull' : 'Null');
                req.ComuneConcessioneEdilizia = complDati.AQP_Comune_concessione__r.Name != null ? complDati.AQP_Comune_concessione__r.Name : req.ComuneConcessioneEdilizia;
                if (complDati.AQP_Data_concessione__c != null) {
                    req.DataConcessioneEdilizia = complDati.AQP_Data_concessione__c != null ? AQP_Utility.da10a8(complDati.AQP_Data_concessione__c) : req.DataConcessioneEdilizia;
                }
                req.NumeroAutorizzazioneScarico = complDati.AQP_Numero_alla_fogna__c != null ? complDati.AQP_Numero_alla_fogna__c : req.NumeroAutorizzazioneScarico;
                if (complDati.AQP_Data_alla_fogna__c != null) {
                    req.DataAutorizzazioneScarico = complDati.AQP_Data_alla_fogna__c != null ? AQP_Utility.Da10a8(complDati.AQP_Data_alla_fogna__c) : req.DataAutorizzazioneScarico;
                }
                req.SezioneUrbana = complDati.AQP_Sezione_Urbana__c != null ? complDati.AQP_Sezione_Urbana__c : req.SezioneUrbana;
                req.Foglio = complDati.AQP_Foglio__c != null ? complDati.AQP_Foglio__c : req.Foglio;
                req.Particella = complDati.AQP_Particella__c != null ? complDati.AQP_Particella__c : req.Particella;
                req.Sub = complDati.AQP_Subalterno__c != null ? complDati.AQP_Subalterno__c : req.Sub;
                req.NComponentiNucleo = complDati.AQP_Numero_componenti__c != null ? Integer.valueOf(complDati.AQP_Numero_componenti__c) : req.NComponentiNucleo;
                req.NonAccatastato = complDati.AQP_No_Accatastato__c ? 'S' : 'N';
                req.NonAccatastabile = complDati.AQP_Non_accatastabile__c ? 'S' : 'N';
            }
        }
        if (esitoAppunt != null) {
            req = getDefaultParamsForAppuntamentoAutomatico(caso, fascia, appAperto, esitoAppunt.Id, req);
        } else {
            req = getDefaultParamsForAppuntamentoAutomatico(caso, fascia, appAperto, null, req);
        }


        req.ConSopralluogo = req.TipoServizio == 'P' ? '1' : '0';
        return req;
    }
    public static String generateBPTempCode() {
        String code;
        Blob b = Crypto.GenerateAESKey(128);
        String h = EncodingUtil.ConvertTohex(b);
        code = h.substring(0, 8);
        return 'T_' + code;
    }
}