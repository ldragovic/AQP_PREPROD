public class AQP_SchedaClienteRequestGenerator {
    //SIMONE PICCINELLI
    public static Boolean onlyBP;
    public static HttpRequest fattureRequest(Id recordId, String contesto, String exbel, String numContratto, String codiceCA) {
        HttpRequest req = new HttpRequest();

        try {
            AQP_Integrazioni__c infoIntegrazione = AQP_Integrazioni__c.getInstance('AQP_SAP_Fatture');
            Account bp = getBPfromId(recordId);
            Case c = AQP_SAPUtility.getCaseFromId(recordId);
            //String codiceCA = null;
            if (codiceCA == null && c != null) {
                codiceCA = c.AQP_BillingAccount__r.AQP_Conto_Contrattuale__c != null ? c.AQP_BillingAccount__r.AQP_Conto_Contrattuale__c : null;
            }
            if (numContratto == null) {
                numContratto = AQP_SAPUtility.getNumeroContrattoFromRecordId(recordId);
            }

            req.setMethod(infoIntegrazione.AQP_Method__c);
            //req.setHeader('Content-Type', 'application/json');
            req.setHeader('client_id', infoIntegrazione.AQP_Client_Id__c);
            req.setHeader('client_secret', infoIntegrazione.AQP_Client_Secret__c);
            Map<String, String> reqBody = new Map<String, String>();
            reqBody.put('I_PARTNER', getCodiceCliente(bp)); //bp.AQP_Business_Partner__c
            //i tre di sotto probabilmente vengono dai filtri
            reqBody.put('I_CONTRACTACCOUNT', codiceCA); //CA?? c'è da capire se deve essere un filtro
            reqBody.put('I_CONTRACT', numContratto); //contract.AQP_Numero_Contratto__c
            reqBody.put('I_EXBEL', exbel);
            req.setEndpoint('callout:schedaClientiMS' + infoIntegrazione.AQP_Path__c + AQP_SAPUtility.buildQueryString(reqBody));
            System.debug('req: ' + req.getBody());
        } catch (Exception e) {
            System.debug('Errore nella fattureRequest alla linea ' + e.getLineNumber() + ': ' + e.getMessage());
            AQP_ErrorLogUtility.createErrorLog('AQP_SchedaClienteRequestGenerator', 'fattureRequest', JSON.serialize(recordId), e.getMessage(), String.valueOf(e.getLineNumber()), null);
        }

        return req;
    }

    public static HttpRequest domiciliazioneRequest(Id recordId, String contesto) {
        HttpRequest req = new HttpRequest();
        try {
            AQP_Integrazioni__c infoIntegrazione = AQP_Integrazioni__c.getInstance('AQP_SAP_Fatture');
            req.setMethod(infoIntegrazione.AQP_Method__c);
            req.setHeader('client_id', infoIntegrazione.AQP_Client_Id__c);
            req.setHeader('client_secret', infoIntegrazione.AQP_Client_Secret__c);
            Account bp = getBPfromId(recordId);
            //req.setEndpoint('callout:schedaClientiMock/Domiciliazione');
            req.setMethod('GET');
            req.setHeader('Content-Type', 'application/json');
            Map<String, String> reqBody = new Map<String, String>();
            reqBody.put('CODICE_CLIENTE', getCodiceCliente(bp));
            req.setEndpoint('callout:schedaClientiMS/SAP_WS_DOM_BANC' + AQP_SAPUtility.buildQueryString(reqBody));
            //System.debug('req: ' + req.getBody());
        } catch (Exception e) {
            System.debug('Errore nella fattureRequest alla linea ' + e.getLineNumber() + ': ' + e.getMessage());
            AQP_ErrorLogUtility.createErrorLog('AQP_SchedaClienteRequestGenerator', 'domiciliazioneRequest', JSON.serialize(recordId), e.getMessage(), String.valueOf(e.getLineNumber()), null);
        }

        return req;
    }

    //[START MOD 29/11/2023] @Author: Carmine Calvanese @Description:Creazione Request per getTicketACS
    public static HttpRequest ticketACSRequest(Id recordId, String contesto) {
        HttpRequest req = new HttpRequest();
        try {
            Account accountBP = getBPfromId(recordId);
            AQP_Integrazioni__c serviceInfo = AQP_Integrazioni__c.getValues('AQP_Ticket_ACS');
            req.setMethod(serviceInfo.AQP_Method__c);
            //req.setHeader('Content-Type', 'application/json');
            req.setHeader('client_id', serviceInfo.AQP_Client_Id__c);
            req.setHeader('client_secret', serviceInfo.AQP_Client_Secret__c);

            Map<String, String> reqBody = new Map<String, String>();
            reqBody.put('BusinessPartner', accountBP.AQP_Business_Partner__c);
            req.setEndpoint(serviceInfo.AQP_Path__c + AQP_SAPUtility.buildQueryString(reqBody));

            System.debug('##Req GET Ticket ACS => ' + req);
        } catch (Exception e) {
            System.debug('Errore nella ticketACSRequest alla linea ' + e.getLineNumber() + ': ' + e.getMessage());
            AQP_ErrorLogUtility.createErrorLog('AQP_SchedaClienteRequestGenerator', 'ticketACSRequest', JSON.serialize(recordId), e.getMessage(), String.valueOf(e.getLineNumber()), null);
        }

        return req;
    }
    //[END MOD 29/11/2023] @Author: Carmine Calvanese @Description:Creazione Request per getTicketACS

    public static HttpRequest numeratoriRequest(Id recordId, String contesto, String numContratto, Date dataFineValidita) {
        HttpRequest req = new HttpRequest();
        try {
            //req.setEndpoint('callout:schedaClientiMock/Numeratori');
            AQP_Integrazioni__c infoIntegrazione = AQP_Integrazioni__c.getInstance('AQP_SAP_Fatture');

            req.setMethod('GET');
            //            req.setHeader('Content-Type', 'application/json');

            req.setHeader('client_id', infoIntegrazione.AQP_Client_Id__c);
            req.setHeader('client_secret', infoIntegrazione.AQP_Client_Secret__c);

            Map<String, String> reqBody = new Map<String, String>();
            //penso siano tutti filtri
            reqBody.put('NUMERO_CONTRATTO', numContratto != null ? numContratto : AQP_SAPUtility.getNumeroContrattoFromRecordId(recordId));
            reqBody.put('DATA_FINE_VALIDITA_APP', String.valueOf(dataFineValidita)); //null da INTERFACE AGREEMENT SAP
            req.setEndpoint('callout:schedaClientiMS/SAP_WS_NUMERATORI' + AQP_SAPUtility.buildQueryString(reqBody));
            // req.setEndpoint('callout:schedaClientiMock/Numeratori' + AQP_SAPUtility.buildQueryString(reqBody));
            //System.debug('req: ' + req.getBody());
        } catch (Exception e) {
            System.debug('Errore nella fattureRequest alla linea ' + e.getLineNumber() + ': ' + e.getMessage());
            AQP_ErrorLogUtility.createErrorLog('AQP_SchedaClienteRequestGenerator', 'numeratoriRequest', JSON.serialize(recordId), e.getMessage(), String.valueOf(e.getLineNumber()), null);
        }

        return req;
    }

    public static HttpRequest rimborsiRequest(Id recordId, String contesto) {
        HttpRequest req = new HttpRequest();
        try {
            Account bp = getBPfromId(recordId);

            req.setMethod('GET');
            //LDRAGO FIX START
            AQP_Integrazioni__c infoIntegrazione = AQP_Integrazioni__c.getInstance('AQP_SAP_Fatture');
            req.setHeader('client_id', infoIntegrazione.AQP_Client_Id__c);
            req.setHeader('client_secret', infoIntegrazione.AQP_Client_Secret__c);
            //req.setHeader('Content-Type', 'application/json');
            //LDRAGO FIX END
            Map<String, String> reqBody = new Map<String, String>();
            reqBody.put('Codice_Cliente_CHR', getCodiceCliente(bp));
            req.setEndpoint('callout:schedaClientiMS/SAP_WS_RIMBORSI' + AQP_SAPUtility.buildQueryString(reqBody));
            //System.debug('req: ' + req.getBody());
        } catch (Exception e) {
            System.debug('Errore nella fattureRequest alla linea ' + e.getLineNumber() + ': ' + e.getMessage());
            AQP_ErrorLogUtility.createErrorLog('AQP_SchedaClienteRequestGenerator', 'rimborsiRequest', JSON.serialize(recordId), e.getMessage(), String.valueOf(e.getLineNumber()), null);
        }

        return req;
    }

    public static HttpRequest lettureRequest(Id recordId, String contesto, String numContratto, Date dataFineValidita) {
        HttpRequest req = new HttpRequest();

        try {
            AQP_Integrazioni__c infoIntegrazione = AQP_Integrazioni__c.getInstance('AQP_SAP_Letture');
            //            AQP_Integrazioni__c infoIntegrazione = AQP_Integrazioni__c.getInstance('AQP_SAP_Fatture');
            req.setMethod(infoIntegrazione.AQP_Method__c);
            //DB            req.setHeader('Content-Type', 'application/json');
            req.setHeader('client_id', infoIntegrazione.AQP_Client_Id__c);
            req.setHeader('client_secret', infoIntegrazione.AQP_Client_Secret__c);
            Map<String, String> reqBody = new Map<String, String>();
            //penso siano tutti filtri
            reqBody.put('NUMERO_CONTRATTO', numContratto != null ? numContratto : AQP_SAPUtility.getNumeroContrattoFromRecordId(recordId));
            reqBody.put('DATA_FINE_VALIDITA', String.valueOf(dataFineValidita)); //null da INTERFACE AGREEMENT SAP
            //DB            reqBody.put('DATA_FINE_VALIDITA_APP', String.valueOf(dataFineValidita)); //null da INTERFACE AGREEMENT SAP
            //DB            reqBody.put('OPERATORE', getAQP_Utente());
            req.setEndpoint('callout:schedaClientiMS' + infoIntegrazione.AQP_Path__c + AQP_SAPUtility.buildQueryString(reqBody));
            //req.setEndpoint('callout:schedaClientiMock/Letture' + AQP_SAPUtility.buildQueryString(reqBody));

            //System.debug('req: ' + req.getBody());
        } catch (Exception e) {
            System.debug('Errore nella fattureRequest alla linea ' + e.getLineNumber() + ': ' + e.getMessage());
            AQP_ErrorLogUtility.createErrorLog('AQP_SchedaClienteRequestGenerator', 'lettureRequest', JSON.serialize(recordId), e.getMessage(), String.valueOf(e.getLineNumber()), null);
        }

        return req;
    }

    public static HttpRequest preventivoRequest(Id recordId, String contesto, String numeroPreventivo, String statoPreventivo, String codiceCA) {
        HttpRequest req = new HttpRequest();

        try {
            AQP_Integrazioni__c infoIntegrazione = AQP_Integrazioni__c.getInstance('AQP_SAP_Preventivo');
            Account bp = getBPfromId(recordId);
            Case c = AQP_SAPUtility.getCaseFromId(recordId);
            System.debug('il case è : ' + c);
            req.setMethod(infoIntegrazione.AQP_Method__c);
            //req.setHeader('Content-Type', 'application/json');
            req.setHeader('client_id', infoIntegrazione.AQP_Client_Id__c);
            req.setHeader('client_secret', infoIntegrazione.AQP_Client_Secret__c);
            Map<String, String> reqBody = new Map<String, String>();
            if (codiceCA == null) {
                codiceCA = c != null ? c.AQP_BillingAccount__r.AQP_Conto_Contrattuale__c : null;
            }
            /* START MOD 18/04/2024 Author:a.musto@almaviva.it BG-001260*/
            //reqBody.put('I_TICKET_ACS', getTicketIdfromCase(c));
            /* END MOD 18/04/2024 Author:a.musto@almaviva.it */
            reqBody.put('PREVENTIVO', numeroPreventivo);
            reqBody.put('STATO_PREVENTIVO', statoPreventivo);
            /* START MOD 05/03/2024 Author:a.musto@almaviva.it => BUG SAP CA o BP in mutua esclusione*/
            //reqBody.put('BP', getCodiceCliente(bp));
            /* END MOD 05/03/2024 Author:a.musto@almaviva.it => BUG SAP CA o BP in mutua esclusione*/
            if (c != null) {
                reqBody.put('I_TICKET_ACS', getTicketIdfromCase(c));
            } else {
                reqBody.put('CA', codiceCA);
            }
            req.setEndpoint('callout:schedaClientiMS' + infoIntegrazione.AQP_Path__c + AQP_SAPUtility.buildQueryString(reqBody));
            //System.debug('req: ' + req.getBody());
        } catch (Exception e) {
            System.debug('Errore nella fattureRequest alla linea ' + e.getLineNumber() + ': ' + e.getMessage());
            AQP_ErrorLogUtility.createErrorLog('AQP_SchedaClienteRequestGenerator', 'preventivoRequest', JSON.serialize(recordId), e.getMessage(), String.valueOf(e.getLineNumber()), null);
        }

        return req;
    }

    public static HttpRequest estrattoContoRequest(Id recordId, String contesto, String nDocumento, String faden, String flagParite, String flagTipoPartite, String flagSolleciti, String flagRate, Decimal sogliaMin, Decimal sogliaMax, String codiceCA) {
        HttpRequest req = new HttpRequest();

        if (faden == null) {
            /* START MOD 15/11/2023 Author:a.musto@almaviva.it */
            /**
             * Modifica richiesta da Rossiello Francesco Paolo da Email : R: Errore Z_BAPI_ESTRATTO_CONTO
             * Cambio formato data da AAAA-MM-DD a DD.MM.AAAA
             * */
            faden = '9999-12-31';
            //faden = '31.12.9999';
            /* END MOD 15/11/2023 Author:a.musto@almaviva.it */
        }
        try {
            AQP_Integrazioni__c infoIntegrazione = AQP_Integrazioni__c.getInstance('AQP_SAP_EC');
            Account bp = getBPfromId(recordId);
            Case c = AQP_SAPUtility.getCaseFromId(recordId);
            //String codiceCA = null;
            if (codiceCA == null && c != null) {
                codiceCA = c.AQP_BillingAccount__r.AQP_Conto_Contrattuale__c != null ? c.AQP_BillingAccount__r.AQP_Conto_Contrattuale__c : null;
            }

            req.setMethod(infoIntegrazione.AQP_Method__c);
            req.setHeader('Content-Type', 'application/json');
            req.setHeader('client_id', infoIntegrazione.AQP_Client_Id__c);
            req.setHeader('client_secret', infoIntegrazione.AQP_Client_Secret__c);
            Map<String, String> reqBody = new Map<String, String>();
            if (c != null && c.AQP_Processo__c == AQP_Constants.NOME_PROCESSO_VOLTURA) {
                if (onlyBP) {
                    reqBody.put('I_GPART', c.Account.AQP_Business_Partner__c);
                    reqBody.put('I_VKONT', '');
                    reqBody.put('I_VERTRAG', '');
                } else {
                    reqBody.put('I_GPART', c.AQP_BP_Uscente__r.AQP_Business_Partner__c);
                    reqBody.put('I_VKONT', c.AQP_CA_Uscente__r.AQP_Conto_Contrattuale__c);
                    reqBody.put('I_VERTRAG', c.AQP_ContrattoOriginario__r.AQP_Numero_Contratto__c);
                }
            } else {
                reqBody.put('I_GPART', getCodiceCliente(bp));
                if (onlyBP == true) {
                    reqBody.put('I_VKONT', '');
                    reqBody.put('I_VERTRAG', '');
                } else {
                    reqBody.put('I_VKONT', codiceCA);
                    reqBody.put('I_VERTRAG', AQP_SAPUtility.getNumeroContrattoFromRecordId(recordId));
                }
            }

            //reqBody.put('I_XBLNR', nDocumento);
            reqBody.put('I_FAEDN', faden); //questo è obbligatorio quindi bisogna capire bene come popolarlo
            reqBody.put('I_PARTITE', flagParite != null ? flagParite : 'T');
            reqBody.put('I_TIPOPART', flagTipoPartite != null ? flagTipoPartite : 'T');
            reqBody.put('I_SOLL', flagSolleciti != null ? flagSolleciti : 'T');
            reqBody.put('I_RATE', flagRate != null ? flagRate : 'T');
            reqBody.put('I_SOGLIAMIN', String.valueOf(sogliaMin));
            reqBody.put('I_SOGLIAMAX', String.valueOf(sogliaMax));
            req.setBody(JSON.serializePretty(reqBody));
            req.setEndpoint('callout:schedaClientiMS' + infoIntegrazione.AQP_Path__c /*+AQP_SAPUtility.buildQueryString(reqBody)*/);

            req.setBody(JSON.serialize(reqBody, true));
            System.debug('##EstrattoConto Request => ' + req.getBody());
            //System.debug('req: ' + req.getBody());
        } catch (Exception e) {
            System.debug('Errore nella fattureRequest alla linea ' + e.getLineNumber() + ': ' + e.getMessage());
            AQP_ErrorLogUtility.createErrorLog('AQP_SchedaClienteRequestGenerator', 'fattureRequest', JSON.serialize(recordId), e.getMessage(), String.valueOf(e.getLineNumber()), null);
        }

        return req;
    }

    public static HttpRequest addebbitoLettereRequest(Id recordId) {
        System.debug('addebbitoLettereRequest');
        HttpRequest req = new HttpRequest();
        Case c = AQP_SAPUtility.getSPFieldsFromCaseId(recordId);
        System.debug('addebbitoLettereRequest - case:' + c);
        AQP_Materiale_SAP__c mat = AQP_SAPUtility.getMaterialeSAP(c.AQP_Abitato__r.AQP_Regione__c, c.AQP_Service_Point__c);
        System.debug('addebbitoLettereRequest - materiale:' + mat);
        //        vlocity_cmt__InventoryItem__c i = AQP_SAPUtility.getInventoryItemFromServicePointId(c.AQP_Service_Point__c);
        try {
            //dario basso 30/11/2023 inizio
            AQP_Integrazioni__c infoIntegrazione = AQP_Integrazioni__c.getInstance('AQP_SAP_Addebito');
            req.setMethod(infoIntegrazione.AQP_Method__c);
            req.setHeader('client_id', infoIntegrazione.AQP_Client_Id__c);
            req.setHeader('client_secret', infoIntegrazione.AQP_Client_Secret__c);
            //            req.setMethod('GET');
            //dario basso 30/11/2023 fine

            //            req.setHeader('Content-Type', 'application/json');
            Map<String, String> reqBody = new Map<String, String>();
            //            reqBody.put('Calibro_Contatore', i.AQP_Calibro__c);
            //            reqBody.put('Localit_Impianto', c.AQP_Service_Point__r.vlocity_cmt__PremisesId__r.vlocity_cmt__City__c);

            //reqBody.put('Calibro_Contatore', 'P_ALL_FOGNA;;1000000004');
            reqBody.put('Calibro_Contatore', EncodingUtil.urlEncode(mat.AQP_Materiale_SAP__c + ';;' + c.Account.AQP_Business_Partner__c, 'UTF-8'));
            reqBody.put('Localit_Impianto', mat.AQP_VTWEG__c);
            System.debug('addebbitoLettereRequest - reqBody:' + reqBody);

            //req.setEndpoint('callout:schedaClientiMock/Addebito' + AQP_SAPUtility.buildQueryString(reqBody));
            req.setEndpoint('callout:schedaClientiMS/' + infoIntegrazione.AQP_Path__c + AQP_SAPUtility.buildQueryString(reqBody));
        } catch (Exception e) {
            System.debug('catch addebbitoLettereRequest');
            System.debug('Errore nella fattureRequest alla linea ' + e.getLineNumber() + ': ' + e.getMessage());
            AQP_ErrorLogUtility.createErrorLog('AQP_SchedaClienteRequestGenerator', 'fattureRequest', JSON.serialize(recordId), e.getMessage(), String.valueOf(e.getLineNumber()), null);
        }

        return req;
    }

    public static Account getBPfromId(Id recordId) {
        //METODO CHE DATO L'ID DI UN CASE O DI UN BP RESTITUISCE IL RECORD CORRISPONDENTE AL BP
        //INIZIALIZZA L'ID DEL BP COL RECORDID
        Id bpId = recordId;
        //SE IN REALTA IL RECORD ID E' DI UN CASE, SOVRASCRIVI IL BPID CON L'ID DEL BP DEL CASE
        if (AQP_SAPUtility.getObjectTypeFromId(recordId) == 'Case') {
            List<Case> caseList = [SELECT Id, AccountId FROM Case WHERE Id = :recordId];
            //SE NON TROVI IL CASE NON PUOI NEANCHE TROVARE IL BP
            if (caseList.isEmpty()) {
                return null;
            }
            bpId = caseList[0].AccountId;
        }
        //SE L'ID NON E' NE DI CASE NE DI ACCOUNT TORNA NULL
        else if (AQP_SAPUtility.getObjectTypeFromId(recordId) != 'Account') {
            return null;
        }
        //CERCO IL BP E SE LO TROVO LO RESTITUISCO
        List<Account> accountList = [SELECT Id, AQP_Business_Partner__c FROM Account WHERE Id = :bpId];
        if (accountList.isEmpty()) {
            return null;
        }
        return accountList[0];
    }

    public static String getTicketIdfromCase(Case c) {
        if (c == null) {
            return null;
        }
        return c.AQP_Ticket_ID_ACS__c == null || c.AQP_Ticket_ID_ACS__c == '' ? c.CaseNumber : c.AQP_Ticket_ID_ACS__c;
    }

    public static String getCodiceCliente(Account bp) {
        String i_partner = '';
        if (bp != null) {
            i_partner = bp.AQP_Business_Partner__c != null ? bp.AQP_Business_Partner__c : i_partner;
        }
        return i_partner;
    }

    public static String getAQP_Utente() {
        // Ottieni l'ID dell'utente corrente
        Id currentUserId = UserInfo.getUserId();

        // Esegui una query per ottenere il campo AQP_Utente__c dell'utente corrente
        List<User> userList = [SELECT AQP_Utente__c FROM User WHERE Id = :currentUserId LIMIT 1];

        // Verifica se l'utente è stato trovato e se ha il campo AQP_Utente__c valorizzato
        if (userList.isEmpty()) {
            return null;
        }

        return userList[0].AQP_Utente__c;
    }
}