public class AQP_schedeClienteMapping {
    //SIMONE PICCINELLI
    public static string errorMessage;
    private static List<Colonne_Scheda_Cliente_Map__mdt> getListaColonne(String nomeScheda) {
        return [SELECT Nome_Mulesoft__c, Label_Colonna__c, dataType__c, Ordine_Colonna__c FROM Colonne_Scheda_Cliente_Map__mdt WHERE Nome_Scheda__c = :nomeScheda];
    }

    /*private static List<Map<String, Object>> AQP_SAPUtility.convertToMapList(List<AQP_schedaClienteSchema.fattureResponse> fattureList) {
        List<Map<String, Object>> result = new List<Map<String, Object>>();
        
        for (AQP_schedaClienteSchema.fattureResponse fattura : fattureList) {
            String fatturaJson = JSON.serialize(fattura);
            Map<String, Object> fatturaMap = (Map<String, Object>) JSON.deserializeUntyped(fatturaJson);
            
            result.add(fatturaMap);
        }
        
        return result;
    }*/

    private static void calcolaImportoSaldato(List<Map<String, Object>> itemMappedList) {
        for (Map<String, Object> item : itemMappedList) {
            if (item.containsKey('BETRH') && item.containsKey('ZBETRH')) {
                Decimal importoSaldato = Decimal.valueOf(String.valueOf(item.get('BETRH'))) - Decimal.valueOf(String.valueOf(item.get('ZBETRH')));
                item.put('IMPSAL', importoSaldato);
            }
        }
    }

    private static AQP_schedaClienteSchema.Colonna generaColonna(Colonne_Scheda_Cliente_Map__mdt mtd) {
        //METODO CHE, DATO UN METADATO DI MAPPING, GENERA L'OGGETTO COLONNA DA USARE NEL JSON PER SCHEDA CLIENI
        AQP_schedaClienteSchema.Colonna colToReturn = new AQP_schedaClienteSchema.Colonna();
        colToReturn.Nome = mtd.Label_Colonna__c;
        colToReturn.devName = mtd.Nome_Mulesoft__c;
        colToReturn.dataType = mtd.dataType__c;
        colToReturn.order = mtd.Ordine_Colonna__c;

        return colToReturn;
    }

    private static String createJsonResponse(String nomeScheda, List<Map<String, Object>> dati, Set<AQP_schedaClienteSchema.Colonna> colonne, String esito) {
        //METODO CHE, DATO IL NOME DELLA SCHEDA, I DATI FILTRATI DAL RITORNO DELL'INTEGRAZIONE E LE COLONNE, CREA IL JSON ACCETTATO DALLA SCHEDA CLIENTE
        // Crea un oggetto JSON
        Map<String, Object> jsonResponse = new Map<String, Object>();

        // Imposta i valori desiderati nell'oggetto JSON
        jsonResponse.put('dati', dati);
        jsonResponse.put('colonne', colonne);
        jsonResponse.put('nomeScheda', nomeScheda);
        jsonResponse.put('esitoSF', esito);
        if (AQP_schedeClienteMapping.errorMessage != null) {
            jsonResponse.put('errorMessage', AQP_schedeClienteMapping.errorMessage);
        }

        // Serializza l'oggetto JSON in una stringa
        String jsonString = JSON.serializePretty(jsonResponse).replace('\"[', '[').replace(']\"', ']');

        return jsonString;
    }

    public static String jsonSetup(List<Colonne_Scheda_Cliente_Map__mdt> listaMtd, List<Map<String, Object>> objList, String nomeScheda, String esito) {
        //METODO CHE DATI I METADATI DELLE COLONNE IN INPUT, IL NOME DELLA SCHEDA E IL RITORNO DELL'INTEGRAZIONE, CREA GLI OGGETTI NECESSARI A CREARE IL JSON ACCETTATO DALLA SCHEDA CLIENTI

        List<AQP_schedaClienteSchema.Colonna> colonneList = new List<AQP_schedaClienteSchema.Colonna>();

        List<Map<String, Object>> objMapped = AQP_SAPUtility.convertToMapList(objList);
        Set<AQP_schedaClienteSchema.Colonna> colonne = new Set<AQP_schedaClienteSchema.Colonna>();
        Set<String> colonneDevNames = new Set<String>();
        List<Map<String, Object>> objFiltrate = new List<Map<String, Object>>();

        //ESTRAGGO I NOMI DELLE COLONNE DAL METADATO
        for (Colonne_Scheda_Cliente_Map__mdt mtd : listaMtd) {
            colonne.add(generaColonna(mtd));
            colonneDevNames.add(mtd.Nome_Mulesoft__c);
        }

        //RIMUOVO DAL RITORNO DELL'INTEGRAZIONE I VALORI NON RICHIESTI DAL METADATO
        for (Map<String, Object> obj : objMapped) {
            Map<String, Object> objFiltrata = new Map<String, Object>();
            for (String objKey : obj.keySet()) {
                if (colonneDevNames.contains(objKey)) {
                    Object temp = obj.get(objKey) != null ? obj.get(objKey) : '';
                    if (temp.toString().contains('"')) {
                        temp = temp.toString().replace('"', '');
                    }
                    objFiltrata.put(objKey, temp);
                }
            }
            if (!objFiltrata.isEmpty())
                objFiltrate.add(objFiltrata);
        }
        System.debug('objMapped: ' + objMapped);
        System.debug('objFiltrate: ' + JSON.serialize(objFiltrate));
        System.debug('colonne: ' + JSON.serialize(colonne));
        //System.debug('Json totale: ' + createJsonResponse(nomeScheda, JSON.serialize(objFiltrate), JSON.serialize(colonne)));
        System.debug('Json totale: ' + createJsonResponse(nomeScheda, objFiltrate, colonne, esito));

        /*AQP_Log__c log = new AQP_Log__c(response__c = createJsonResponse(nomeScheda, objFiltrate, colonne, esito).replace('\\', ''));
        insert log;
        */
        return createJsonResponse(nomeScheda, objFiltrate, colonne, esito).replace('\\', '');
    }

    public static String estrattoContoMapping(List<Map<String, Object>> ecs, Integer statusCode, String nomeScheda, String contesto, String req) {
        //List<AQP_schedaClienteSchema.estrattoContoItem> itemList = new List<AQP_schedaClienteSchema.estrattoContoItem>();
        //String nomeScheda = AQP_Constants.ESTRATTOCONTO;
        String esito = 'OK';

        List<Colonne_Scheda_Cliente_Map__mdt> listaMtd = getListaColonne(nomeScheda);
        if (statusCode < 200 || statusCode >= 300) {
            AQP_ErrorLogUtility.createErrorLog('AQP_schedeClienteMapping', 'estrattoContoMapping', req, 'status code error: ' + String.valueOf(statusCode), '0', 'AQP_Integration_Log', JSON.serializePretty(ecs));
            esito = 'KO';
            return jsonSetup(listaMtd, null, nomeScheda, esito);
        }
        if (ecs == null) {
            esito = 'KO';
            AQP_ErrorLogUtility.createErrorLog('AQP_schedeClienteMapping', 'estrattoContoMapping', 'null', 'resList null', '0', 'AQP_Integration_Log');
            return jsonSetup(listaMtd, null, nomeScheda, esito);
        }
        List<Map<String, Object>> itemMappedList = new List<Map<String, Object>>();
        for (Map<String, Object> ec : ecs) {
            //start gestione errori
            if (!(ec.containsKey('E_MSG') && ec.containsKey('E_ESITO'))) {
                esito = 'KO';
                //questo insert in un for lo faccio solo perchè immediatamente seguito da un return, qundi viene eseguito una sola volta
                AQP_ErrorLogUtility.createErrorLog('AQP_schedeClienteMapping', 'estrattoContoMapping', JSON.serialize(req), 'La struttura nella response è diversa da quella attesa', '0', 'AQP_Integration_Log', JSON.serialize(ecs));
                return jsonSetup(listaMtd, itemMappedList, nomeScheda, esito);
            }

            if ((String) ec.get('E_ESITO') == 'KO') {
                esito = 'KO';
                //questo insert in un for lo faccio solo perchè immediatamente seguito da un return, qundi viene eseguito una sola volta
                AQP_ErrorLogUtility.createErrorLog('AQP_schedeClienteMapping', 'estrattoContoMapping', JSON.serialize(req), (String) ec.get('E_MSG'), '0', 'AQP_Integration_Log', JSON.serialize(ecs));
                return jsonSetup(listaMtd, itemMappedList, nomeScheda, esito);
            }

            if (!ec.containsKey('T_EC_ITEMS')) {
                esito = 'KO';
                //questo insert in un for lo faccio solo perchè immediatamente seguito da un return, qundi viene eseguito una sola volta
                AQP_ErrorLogUtility.createErrorLog('AQP_schedeClienteMapping', 'estrattoContoMapping', JSON.serialize(req), 'La struttura nella response è diversa da quella attesa', '0', 'AQP_Integration_Log', JSON.serialize(ecs));
                return jsonSetup(listaMtd, itemMappedList, nomeScheda, esito);
            }
            //fine gestione errori
            //inserimento ec nella lista da elaborare
            Object itemNode = ec.get('T_EC_ITEMS');
            if (itemNode instanceof Map<String, Object>) {
                itemMappedList.add((Map<String, Object>) itemNode);
            } else if (itemNode instanceof List<Object>) {
                itemMappedList.addAll(AQP_SAPUtility.convertToMapList((List<Object>) itemNode));
            }
        }
        calcolaImportoSaldato(itemMappedList);
        System.debug('itemMappedList: ' + itemMappedList);
        return jsonSetup(listaMtd, itemMappedList, nomeScheda, esito);
    }

    //[START MOD 29/11/2023] @Author: Carmine Calvanese @Description:Metodo di Mapping del ticket ACS
    public static String ticketACSMapping(List<Map<String, Object>> ticketsListMap, Integer statusCode, String nomeScheda, String contesto, String req) {
        List<Colonne_Scheda_Cliente_Map__mdt> listaMtd = getListaColonne(nomeScheda);
        String esito = 'OK';

        Map<String, Object> tickets;
        if (!ticketsListMap.isEmpty() && ticketsListMap.size() == 1) {
            tickets = ticketsListMap[0];
        } else {
            esito = 'KO';
            AQP_ErrorLogUtility.createErrorLog('AQP_schedeClienteMapping', 'ticketACSMapping', 'null', 'Response errata', '0', 'AQP_Integration_Log');
            return jsonSetup(listaMtd, null, nomeScheda, esito);
        }

        if (tickets == null) {
            esito = 'KO';
            AQP_ErrorLogUtility.createErrorLog('AQP_schedeClienteMapping', 'ticketACSMapping', 'null', 'resList null', '0', 'AQP_Integration_Log');
            return jsonSetup(listaMtd, null, nomeScheda, esito);
        }
        if (statusCode < 200 || statusCode >= 300) {
            esito = 'KO';
            AQP_ErrorLogUtility.createErrorLog('AQP_schedeClienteMapping', 'ticketACSMapping', req, 'status code error: ' + String.valueOf(statusCode), '0', 'AQP_Integration_Log', JSON.serializePretty(tickets));
            return jsonSetup(listaMtd, null, nomeScheda, esito);
        }

        if (tickets.get('Esito') == 'KO' || tickets.get('IntegrationStatus') == 'KO') {
            esito = 'KO';
            AQP_schedeClienteMapping.errorMessage = (string) tickets.get('IntegrationMessage');
            AQP_ErrorLogUtility.createErrorLog('AQP_schedeClienteMapping', 'ticketACSMapping', 'null', (String) tickets.get('Messaggio'), '0', 'AQP_Integration_Log');
            return jsonSetup(listaMtd, null, nomeScheda, esito);
        }

        System.debug('Lista Case ===> ' + tickets.get(System.Label.AQP_NomeJsonListaTicket));
        if (!tickets.containsKey(System.Label.AQP_NomeJsonListaTicket)) {
            esito = 'KO';
            AQP_ErrorLogUtility.createErrorLog('AQP_schedeClienteMapping', 'ticketACSMapping', 'null', 'Lista di case null', '0', 'AQP_Integration_Log');
            return jsonSetup(listaMtd, null, nomeScheda, esito);
        }

        List<Map<String, Object>> ticketOfficialList = new List<Map<String, Object>>();
        if (tickets.get(System.Label.AQP_NomeJsonListaTicket) instanceof List<Object>) {
            for (Object t : (List<Object>) tickets.get(System.Label.AQP_NomeJsonListaTicket)) {
                ticketOfficialList.add((Map<String, Object>) t);
            }
        } else {
            esito = 'KO';
            AQP_ErrorLogUtility.createErrorLog('AQP_schedeClienteMapping', 'ticketACSMapping', 'null', 'Response errata', '0', 'AQP_Integration_Log');
            return jsonSetup(listaMtd, null, nomeScheda, esito);
        }

        return jsonSetup(listaMtd, ticketOfficialList, nomeScheda, esito);
    }
    //[END MOD 29/11/2023] @Author: Carmine Calvanese @Description:Metodo di Mapping del ticket ACS

    public static String preventiviMapping(List<Map<String, Object>> preventivi, Integer statusCode, String nomeScheda, String contesto, String req) {
        //String nomeScheda = AQP_Constants.PREVENTIVI;
        String esito = 'OK';

        List<Colonne_Scheda_Cliente_Map__mdt> listaMtd = getListaColonne(nomeScheda);
        if (statusCode < 200 || statusCode >= 300) {
            esito = 'KO';
            AQP_ErrorLogUtility.createErrorLog('AQP_schedeClienteMapping', 'preventiviMapping', req, 'status code error: ' + String.valueOf(statusCode), '0', 'AQP_Integration_Log', JSON.serializePretty(preventivi));
            return jsonSetup(listaMtd, null, nomeScheda, esito);
        }
        if (preventivi == null) {
            esito = 'KO';
            AQP_ErrorLogUtility.createErrorLog('AQP_schedeClienteMapping', 'preventiviMapping', 'null', 'resList null', '0', 'AQP_Integration_Log');
            return jsonSetup(listaMtd, null, nomeScheda, esito);
        }
        for (Map<String, Object> preventivo : preventivi) {
            //gestione degli errori
            if (!preventivo.containsKey('ESITO')) {
                esito = 'KO';
                return jsonSetup(listaMtd, null, nomeScheda, esito);
            }
            if ((String) preventivo.get('ESITO') == 'KO') {
                esito = 'KO';
                return jsonSetup(listaMtd, null, nomeScheda, esito);
            }
        }

        return jsonSetup(listaMtd, preventivi, nomeScheda, esito);
    }

    public static String domiciliazionePagamentiMapping(List<Map<String, Object>> domPag, Integer statusCode, String nomeScheda, String contesto, String req) {
        //String nomeScheda = AQP_Constants.DOMPAG;
        String esito = 'OK';

        List<Colonne_Scheda_Cliente_Map__mdt> listaMtd = getListaColonne(nomeScheda);
        if (domPag == null) {
            esito = 'KO';
            AQP_ErrorLogUtility.createErrorLog('AQP_schedeClienteMapping', 'domiciliazionePagamentiMapping', 'null', 'resList null', '0', 'AQP_Integration_Log');
            return jsonSetup(listaMtd, null, nomeScheda, esito);
        }
        if (statusCode < 200 || statusCode >= 300) {
            esito = 'KO';
            AQP_ErrorLogUtility.createErrorLog('AQP_schedeClienteMapping', 'domiciliazionePagamentiMapping', req, 'status code error: ' + String.valueOf(statusCode), '0', 'AQP_Integration_Log', JSON.serializePretty(domPag));
            return jsonSetup(listaMtd, null, nomeScheda, esito);
        }
        AQP_SAPUtility.retWrapper isEsitoOK = AQP_SAPUtility.isWSResponseOK(domPag);
        if (isEsitoOK.esito == 'KO') {
            esito = 'KO';
            AQP_ErrorLogUtility.createErrorLog('AQP_schedeClienteMapping', 'domiciliazionePagamentiMapping', req, isEsitoOK.messaggio, '0', 'AQP_Integration_Log', JSON.serializePretty(domPag));
            return jsonSetup(listaMtd, null, nomeScheda, esito);
        }
        return jsonSetup(listaMtd, domPag, nomeScheda, esito);
    }

    public static String contatoriMapping(List<Map<String, Object>> contatori, Integer statusCode, String nomeScheda, String contesto, Date dataPartenzaLetture, String req) {
        //String nomeScheda = AQP_Constants.CONTATORI;
        String esito = 'OK';

        List<Colonne_Scheda_Cliente_Map__mdt> listaMtd = getListaColonne(nomeScheda);
        if (contatori == null) {
            esito = 'KO';
            AQP_ErrorLogUtility.createErrorLog('AQP_schedeClienteMapping', 'contatoriMapping', 'null', 'resList null', '0', 'AQP_Integration_Log');
            return jsonSetup(listaMtd, null, nomeScheda, esito);
        }
        if (statusCode < 200 || statusCode >= 300) {
            esito = 'KO';
            AQP_ErrorLogUtility.createErrorLog('AQP_schedeClienteMapping', 'contatoriMapping', req, 'status code error: ' + String.valueOf(statusCode), '0', 'AQP_Integration_Log', JSON.serializePretty(contatori));
            return jsonSetup(listaMtd, null, nomeScheda, esito);
        }
        AQP_SAPUtility.retWrapper isEsitoOK = AQP_SAPUtility.isWSResponseOK(contatori);
        if (isEsitoOK.esito == 'KO') {
            esito = 'KO';
            AQP_ErrorLogUtility.createErrorLog('AQP_schedeClienteMapping', 'contatoriMapping', req, isEsitoOK.messaggio, '0', 'AQP_Integration_Log', JSON.serializePretty(contatori));
            return jsonSetup(listaMtd, null, nomeScheda, esito);
        }
        List<Map<String, Object>> contatoriFiltered = new List<Map<String, Object>>();
        if (dataPartenzaLetture == null) {
            return jsonSetup(listaMtd, contatori, nomeScheda, esito);
        }
        List<Map<String, Object>> objMapped = AQP_SAPUtility.convertToMapList(contatori);
        for (Map<String, Object> cont : objMapped) {
            if (cont.containsKey('adat') && Date.valueOf((String) cont.get('adat')) > dataPartenzaLetture) {
                contatoriFiltered.add(cont);
            }
        }
        return jsonSetup(listaMtd, contatoriFiltered, nomeScheda, esito);
    }

    public static String rimborsiMapping(List<Map<String, Object>> rimborsi, Integer statusCode, String nomeScheda, String contesto, String req) {
        //String nomeScheda = AQP_Constants.RIMBORSI;
        String esito = 'OK';

        List<Colonne_Scheda_Cliente_Map__mdt> listaMtd = getListaColonne(nomeScheda);

        if (rimborsi == null) {
            esito = 'KO';
            AQP_ErrorLogUtility.createErrorLog('AQP_schedeClienteMapping', 'rimborsiMapping', 'null', 'resList null', '0', 'AQP_Integration_Log');
            return jsonSetup(listaMtd, null, nomeScheda, esito);
        }
        if (statusCode < 200 || statusCode >= 300) {
            esito = 'KO';
            AQP_ErrorLogUtility.createErrorLog('AQP_schedeClienteMapping', 'rimborsiMapping', req, 'status code error: ' + String.valueOf(statusCode), '0', 'AQP_Integration_Log', JSON.serializePretty(rimborsi));
            return jsonSetup(listaMtd, null, nomeScheda, esito);
        }
        AQP_SAPUtility.retWrapper isEsitoOK = AQP_SAPUtility.isWSResponseOK(rimborsi);
        if (isEsitoOK.esito == 'KO') {
            esito = 'KO';
            AQP_ErrorLogUtility.createErrorLog('AQP_schedeClienteMapping', 'rimborsiMapping', req, isEsitoOK.messaggio, '0', 'AQP_Integration_Log', JSON.serializePretty(rimborsi));
            return jsonSetup(listaMtd, null, nomeScheda, esito);
        }
        return jsonSetup(listaMtd, rimborsi, nomeScheda, esito);
    }

    public static String numeratoriMapping(List<Map<String, Object>> numeratori, Integer statusCode, String nomeScheda, String contesto, String req) {
        String esito = 'OK';

        //String nomeScheda = AQP_Constants.NUMERATORI;
        List<Colonne_Scheda_Cliente_Map__mdt> listaMtd = getListaColonne(nomeScheda);
        if (numeratori == null) {
            esito = 'KO';
            AQP_ErrorLogUtility.createErrorLog('AQP_schedeClienteMapping', 'numeratoriMapping', 'null', 'resList null', '0', 'AQP_Integration_Log');
            return jsonSetup(listaMtd, null, nomeScheda, esito);
        }
        if (statusCode < 200 || statusCode >= 300) {
            AQP_ErrorLogUtility.createErrorLog('AQP_schedeClienteMapping', 'numeratoriMapping', req, 'status code error: ' + String.valueOf(statusCode), '0', 'AQP_Integration_Log', JSON.serializePretty(numeratori));
            esito = 'KO';
            return jsonSetup(listaMtd, null, nomeScheda, esito);
        }
        AQP_SAPUtility.retWrapper isEsitoOK = AQP_SAPUtility.isWSResponseOK(numeratori);
        if (isEsitoOK.esito == 'KO') {
            esito = 'KO';
            AQP_ErrorLogUtility.createErrorLog('AQP_schedeClienteMapping', 'domiciliazionePagamentiMapping', req, isEsitoOK.messaggio, '0', 'AQP_Integration_Log', JSON.serializePretty(numeratori));
            return jsonSetup(listaMtd, null, nomeScheda, esito);
        }
        return jsonSetup(listaMtd, numeratori, nomeScheda, esito);
    }

    public static String fattureMapping(List<Map<String, Object>> fatture, Integer statusCode, String nomeScheda, String contesto, String annoFattura, String req) {
        String esito = 'OK';
        //String nomeScheda = AQP_Constants.FATTURE;
        List<Colonne_Scheda_Cliente_Map__mdt> listaMtd = getListaColonne(nomeScheda);
        if (statusCode < 200 || statusCode >= 300) {
            esito = 'KO';
            AQP_ErrorLogUtility.createErrorLog('AQP_schedeClienteMapping', 'fattureMapping', req, 'status code error: ' + String.valueOf(statusCode), '0', 'AQP_Integration_Log', JSON.serializePretty(fatture));
            return jsonSetup(listaMtd, null, nomeScheda, esito);
        }

        List<Map<String, Object>> fattureToShow = new List<Map<String, Object>>();
        if (fatture == null) {
            esito = 'KO';
            AQP_ErrorLogUtility.createErrorLog('AQP_schedeClienteMapping', 'fattureMapping', 'null', 'resList null', '0', 'AQP_Integration_Log');
            return jsonSetup(listaMtd, null, nomeScheda, esito);
        }
        //GESTIONE CODICI ERRORE
        for (Map<String, Object> fattura : fatture) {
            if (!fattura.containsKey('ES_RETURN')) {
                esito = 'KO';
                //questo insert in un for lo faccio solo perchè immediatamente seguito da un return, qundi viene eseguito una sola volta
                AQP_ErrorLogUtility.createErrorLog('AQP_schedeClienteMapping', 'fattureMapping', JSON.serialize(req), 'La struttura nella response è diversa da quella attesa', '0', 'AQP_Integration_Log', JSON.serializePretty(fatture));
                return jsonSetup(listaMtd, null, nomeScheda, esito);
            }

            /*Boolean instaceofMap = fattura.get('ES_RETURN') instanceof Map<String,Object>;
             System.debug('FATTURE MAPPING RETURN INSTANCE OF MAP: ' + instaceofMap);*/

            if (fattura.get('ES_RETURN') instanceof Map<String, Object>) {
                System.debug('DEBUG IF INSTANCE OF');
                Map<String, Object> status = (Map<String, Object>) fattura.get('ES_RETURN');
                if (status.containsKey('TYPE')) {
                    System.debug('DEBUG IF CONTAINSKEY: ' + status.get('TYPE'));
                    if ((string) (status.get('TYPE')) == 'E') {
                        esito = 'KO';
                        //questo insert in un for lo faccio solo perchè immediatamente seguito da un return, qundi viene eseguito una sola volta
                        AQP_ErrorLogUtility.createErrorLog('AQP_schedeClienteMapping', 'fattureMapping', JSON.serialize(req), status.containsKey('MESSAGE') ? (String) (status.get('MESSAGE')) : 'KO nell\'integrazione non definito', '0', 'AQP_Integration_Log', JSON.serializePretty(fatture));
                        return jsonSetup(listaMtd, null, nomeScheda, esito);
                    }
                } else {
                    esito = 'KO';
                    //questo insert in un for lo faccio solo perchè immediatamente seguito da un return, qundi viene eseguito una sola volta
                    AQP_ErrorLogUtility.createErrorLog('AQP_schedeClienteMapping', 'fattureMapping', JSON.serialize(req), 'Impossibile riconoscere lo stato della response', '0', 'AQP_Integration_Log', JSON.serializePretty(fatture));
                    return jsonSetup(listaMtd, null, nomeScheda, esito);
                }
            }

            if (!fattura.containsKey('ET_LINES_FATTURE')) {
                esito = 'KO';
                //questo insert in un for lo faccio solo perchè immediatamente seguito da un return, qundi viene eseguito una sola volta
                AQP_ErrorLogUtility.createErrorLog('AQP_schedeClienteMapping', 'fattureMapping', JSON.serialize(req), 'La struttura nella response è diversa da quella attesa', '0', 'AQP_Integration_Log', JSON.serializePretty(fatture));
                return jsonSetup(listaMtd, null, nomeScheda, esito);
            }

            //FILTRAGGIO DELLEATTURE DA MOSTRARE IN BASE A UN EVENTUALE VALORE DI ANNO FATTURA
            if (fattura.get('ET_LINES_FATTURE') instanceof Map<String, Object>) {
                Map<String, Object> obj = ((Map<String, Object>) fattura.get('ET_LINES_FATTURE'));
                if (annoFattura != null) {
                    if (String.valueOf(obj.get('GJAHR')) == annoFattura) {
                        fattureToShow.add(obj);
                    }
                } else {
                    fattureToShow.add(obj);
                }
            } else if (fattura.get('ET_LINES_FATTURE') instanceof List<Object>) {
                for (Object obj : (List<Object>) fattura.get('ET_LINES_FATTURE')) {
                    if (annoFattura != null) {
                        if (String.valueOf(((Map<String, Object>) obj).get('GJAHR')) == annoFattura) {
                            fattureToShow.add((Map<String, Object>) obj);
                        }
                    } else {
                        fattureToShow.add((Map<String, Object>) obj);
                    }
                }
            }
        }

        return jsonSetup(listaMtd, fattureToShow, nomeScheda, esito);
    }
}