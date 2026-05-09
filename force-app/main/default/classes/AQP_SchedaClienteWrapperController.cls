public without sharing class AQP_SchedaClienteWrapperController {
    //SIMONE PICCINELI
    @TestVisible
    private static String continuationLabel;

    @AuraEnabled
    public static string getObjectType(Id recordId) {
        try {
            return AQP_SAPUtility.getObjectTypeFromId(recordId);
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled(continuation=true)
    public static Object getMashupData(String scheda, Id recordId, String contesto, Id selectedCA, Id selectedContract, String numFattura, String annoFattura, Date dataPartenzaLetture, String numCE, String numPreventivo, Boolean onlyBP) {
        /*System.debug('START CONTINUATION METHOD' + filtro1);
        System.debug('START CONTINUATION METHOD' + dateFrom);
        System.debug('START CONTINUATION METHOD' + dateTo);
        System.debug('START CONTINUATION METHOD' + filtro4);
        System.debug('START CONTINUATION METHOD' + filtro5);*/
        try {
            String numContratto = selectedContract != null ? getNumContrattoFromId(selectedContract) : null;
            String codiceCA = selectedCA != null ? getCodiceCAformId(selectedCA) : null;
            Integer requestTimeout = 10;
            Continuation con = new Continuation(requestTimeout);
            argsWrapper argWrapper = new argsWrapper();
            argWrapper.contesto = contesto;
            argWrapper.nomeScheda = scheda;

            System.debug('nomeScheda: ' + scheda);

            HttpRequest req = new HttpRequest();
            if (scheda == AQP_Constants.FATTURE || scheda == AQP_Constants.FATTUREDARATEIZZARE) {
                con.continuationMethod = 'asyncGetDataFatture';
                argWrapper.annoFattura = annoFattura;
                req = AQP_SchedaClienteRequestGenerator.fattureRequest(recordId, contesto, numFattura, numContratto, codiceCA);
            }
            if (scheda == AQP_Constants.NUMERATORI) {
                con.continuationMethod = 'asyncGetDataNumeratori';
                req = AQP_SchedaClienteRequestGenerator.numeratoriRequest(recordId, contesto, numContratto, null);
            }
            if (scheda == AQP_Constants.RIMBORSI) {
                con.continuationMethod = 'asyncGetDataRimborsi';
                req = AQP_SchedaClienteRequestGenerator.rimborsiRequest(recordId, contesto);
            }
            if (scheda == AQP_Constants.CONTATORI) {
                con.continuationMethod = 'asyncGetDataContatori';
                argWrapper.dataPartenzaLetture = dataPartenzaLetture;
                req = AQP_SchedaClienteRequestGenerator.lettureRequest(recordId, contesto, numContratto, null);
            }
            if (scheda == AQP_Constants.DOMPAG) {
                con.continuationMethod = 'asyncGetDataDomiciliazionePagamenti';
                req = AQP_SchedaClienteRequestGenerator.domiciliazioneRequest(recordId, contesto);
            }
            if (scheda == AQP_Constants.PREVENTIVI) {
                con.continuationMethod = 'asyncGetDataPreventivi';
                req = AQP_SchedaClienteRequestGenerator.preventivoRequest(recordId, contesto, numPreventivo, null, codiceCA);
            }
            //[START MOD] 3/07/25 f.citro - cambio api ESTRATTO_CONTO con FO_FATTURE
            //Ho separato la gestione tra Fatture di Rettifica ed Estratto Conto su base contesto "Fatture Reclamo" per non impattare il flusso della scheda clienti di Account
            if (scheda == AQP_Constants.ESTRATTOCONTO || scheda == AQP_Constants.ESTRATTOCONTO_MOR) {
                if(contesto == 'Fatture Reclamo'){
                    argWrapper.nomeScheda = 'Fatture di Rettifica Case';
                    con.continuationMethod = 'asyncGetDataFatture';
                    argWrapper.annoFattura = annoFattura;
                    req = AQP_SchedaClienteRequestGenerator.fattureRequest(recordId, contesto, numFattura, numContratto, codiceCA);
                }else{
                    con.continuationMethod = 'asyncGetDataEstrattoConto';
                    String faden = null;
                    if (scheda == AQP_Constants.ESTRATTOCONTO_MOR) {
                        faden = System.now().year() + '-' + System.now().month() + '-' + System.now().day();
                        AQP_SchedaClienteRequestGenerator.onlyBP = onlyBP;
                    }
                    req = AQP_SchedaClienteRequestGenerator.estrattoContoRequest(recordId, contesto, numCE, faden, null, null, null, null, null, null, codiceCA);
                }
            }
            //[END MOD] 3/07/25 f.citro - cambio api ESTRATTO_CONTO con FO_FATTURE

            //[END MOD 29/11/2023] @Author: Carmine Calvanese @Description:ASYNC METHOD GET TICKET ACS
            if (scheda == AQP_Constants.TICKET_ACS) {
                con.continuationMethod = 'asyncGetTicketACS';
                req = AQP_SchedaClienteRequestGenerator.ticketACSRequest(recordId, contesto);
            }
            //[END MOD 29/11/2023] @Author: Carmine Calvanese @Description:ASYNC METHOD GET TICKET ACS

            if (con.ContinuationMethod == null) {
                return asyncDefaultContinuationMethod();
            }
            argWrapper.req = req.getMethod() != 'GET' ? JSON.serializePretty(req.getBody()) : req.getEndpoint();
            System.debug('req: \n' + JSON.serializePretty(req.getBody()) + '#####' + req.getEndpoint());
            con.state = argWrapper;
            con.addHttpRequest(req);
            //For ApexTesting
            //continuationLabel = con.addHttpRequest(req);

            System.debug('con: ' + con);

            return con;
        } catch (Exception e) {
            System.debug('ERRORE: ' + e.getMessage());
            return asyncDefaultContinuationMethod();
            //throw new AuraHandledException(e.getMessage());
        }
    }

    //Metodo per gestire la response del servizio
    @AuraEnabled
    public static Object asyncDefaultContinuationMethod() {
        String result;
        System.debug('END CONTINUATION METHOD DEFAULT');
        Map<String, String> resultMap = new Map<String, String>();
        try {
            resultMap.put('esitoSF', 'KO');
            return JSON.serialize(resultMap);
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_SchedaClienteWrapperController', 'asyncDefaultContinuationMethod', '', e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            resultMap.put('esitoSF', 'KO');
            return JSON.serialize(resultMap);
            //throw new AuraHandledException(e.getMessage());
        }
    }

    //[START MOD 29/11/2023] @Author: Carmine Calvanese @Description:Cotinuation per getTicketACS
    @AuraEnabled
    public static Object asyncGetTicketACS(List<String> labels, Object state) {
        String result;
        System.debug('END CONTINUATION METHOD asyncGetTicketACS');
        argsWrapper args = (argsWrapper) state;
        try {
            List<Map<String, Object>> resList = AQP_SAPUtility.prepareResult(labels);
            result = AQP_schedeClienteMapping.ticketACSMapping(resList, AQP_SAPUtility.getStatusCode(labels), args.nomeScheda, args.contesto, args.req);
            return result;
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_SchedaClienteWrapperController', 'asyncGetTicketACS', '', e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            Map<String, String> resultMap = new Map<String, String>();
            resultMap.put('esitoSF', 'KO');
            return JSON.serialize(resultMap);
        }
    }
    //[END MOD 29/11/2023] @Author: Carmine Calvanese @Description:Cotinuation per getTicketACS

    @AuraEnabled
    public static Object asyncGetDataFatture(List<String> labels, Object state) {
        System.debug('END CONTINUATION METHOD FAT');
        argsWrapper args = (argsWrapper) state;

        String result;

        try {
            List<Map<String, Object>> resList = AQP_SAPUtility.prepareResult(labels);
            result = AQP_schedeClienteMapping.fattureMapping(resList, AQP_SAPUtility.getStatusCode(labels), args.nomeScheda, args.contesto, args.annoFattura, args.req);

            //[START MOD] 3/07/25 f.citro - cambio api ESTRATTO_CONTO con FO_FATTURE
            if(args.nomeScheda == 'Fatture di Rettifica Case' && args.contesto == 'Fatture Reclamo'){
                // Ricavo il contractAccount da inserire nei dati della tabella dalla request
                // Prendo solo la parte dopo il punto interrogativo
                String queryString = args.req.split('\\?').size() > 1 ? args.req.split('\\?')[1] : '';
                if (queryString.contains(',')) {
                    queryString = queryString.split(',')[0];
                }
                List<String> parametri = queryString.split('&');
                String contractAccount = null;
                for (String p : parametri) {
                    if (p.startsWith('I_CONTRACTACCOUNT=')) {
                        contractAccount = p.split('=')[1];
                        break;
                    }
                }
                System.debug('I_CONTRACTACCOUNT = ' + contractAccount);

                //Aggiungo ai dati elaborati dal metodo di mapping, anche il VKONT (in quanto non ritornato dalla response)
                Map<String, Object> jsonMap = (Map<String, Object>) JSON.deserializeUntyped(result);
                List<Object> datiList = (List<Object>) jsonMap.get('dati');
                for (Object item : datiList) {
                    Map<String, Object> record = (Map<String, Object>) item;
                    record.put('VKONT', contractAccount);
                }
                jsonMap.put('dati', datiList);
                result = JSON.serialize(jsonMap);
                System.debug('result aggiornato: ' + result);
            }
            //[END MOD] 3/07/25 f.citro - cambio api ESTRATTO_CONTO con FO_FATTURE
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_SchedaClienteWrapperController', 'asyncGetDataFatture', '', e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            System.debug('errore nella deserialize: ' + e.getMessage());
            Map<String, String> resultMap = new Map<String, String>();
            resultMap.put('esitoSF', 'KO');
            return JSON.serialize(resultMap);
        }

        return result;
    }

    @AuraEnabled
    public static Object asyncGetDataNumeratori(List<String> labels, Object state) {
        System.debug('END CONTINUATION METHOD NUM');
        argsWrapper args = (argsWrapper) state;

        String result;
        try {
            List<Map<String, Object>> resList = AQP_SAPUtility.prepareResult(labels);
            result = AQP_schedeClienteMapping.numeratoriMapping(resList, AQP_SAPUtility.getStatusCode(labels), args.nomeScheda, args.contesto, args.req);
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_SchedaClienteWrapperController', 'asyncGetDataNumeratori', '', e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            Map<String, String> resultMap = new Map<String, String>();
            System.debug('errore nella deserialize: ' + e.getMessage());
            resultMap.put('esitoSF', 'KO');
            return JSON.serialize(resultMap);
        }

        return result;
    }

    @AuraEnabled
    public static Object asyncGetDataRimborsi(List<String> labels, Object state) {
        System.debug('END CONTINUATION METHOD RIM');
        argsWrapper args = (argsWrapper) state;

        String result;
        try {
            List<Map<String, Object>> resList = AQP_SAPUtility.prepareResult(labels);
            result = AQP_schedeClienteMapping.rimborsiMapping(resList, AQP_SAPUtility.getStatusCode(labels), args.nomeScheda, args.contesto, args.req);
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_SchedaClienteWrapperController', 'asyncGetDataRimborsi', '', e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            Map<String, String> resultMap = new Map<String, String>();
            System.debug('errore nella deserialize: ' + e.getMessage());
            resultMap.put('esitoSF', 'KO');
            return JSON.serialize(resultMap);
        }

        return result;
    }

    @AuraEnabled
    public static Object asyncGetDataContatori(List<String> labels, Object state) {
        System.debug('END CONTINUATION METHOD CON');

        argsWrapper args = (argsWrapper) state;
        String result;
        try {
            List<Map<String, Object>> resList = AQP_SAPUtility.prepareResult(labels);
            result = AQP_schedeClienteMapping.contatoriMapping(resList, AQP_SAPUtility.getStatusCode(labels), args.nomeScheda, args.contesto, args.dataPartenzaLetture, args.req);
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_SchedaClienteWrapperController', 'asyncGetDataContatori', '', e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            Map<String, String> resultMap = new Map<String, String>();
            System.debug('errore nella deserialize: ' + e.getMessage());
            resultMap.put('esitoSF', 'KO');
            return JSON.serialize(resultMap);
        }

        return result;
    }

    @AuraEnabled
    public static Object asyncGetDataDomiciliazionePagamenti(List<String> labels, Object state) {
        System.debug('END CONTINUATION METHOD DOM');

        argsWrapper args = (argsWrapper) state;

        String result;
        try {
            List<Map<String, Object>> resList = AQP_SAPUtility.prepareResult(labels);
            result = AQP_schedeClienteMapping.domiciliazionePagamentiMapping(resList, AQP_SAPUtility.getStatusCode(labels), args.nomeScheda, args.contesto, args.req);
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_SchedaClienteWrapperController', 'asyncGetDataDomiciliazionePagamenti', '', e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            Map<String, String> resultMap = new Map<String, String>();
            System.debug('errore nella deserialize: ' + e.getMessage());
            resultMap.put('esitoSF', 'KO');
            return JSON.serialize(resultMap);
        }

        return result;
    }

    @AuraEnabled
    public static Object asyncGetDataPreventivi(List<String> labels, Object state) {
        System.debug('END CONTINUATION METHOD PRE');
        argsWrapper args = (argsWrapper) state;

        String result;
        try {
            List<Map<String, Object>> resList = AQP_SAPUtility.prepareResult(labels);
            result = AQP_schedeClienteMapping.preventiviMapping(resList, AQP_SAPUtility.getStatusCode(labels), args.nomeScheda, args.contesto, args.req);
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_SchedaClienteWrapperController', 'asyncGetDataPreventivi', '', e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            Map<String, String> resultMap = new Map<String, String>();
            System.debug('errore nella deserialize: ' + e.getMessage());
            resultMap.put('esitoSF', 'KO');
            return JSON.serialize(resultMap);
        }

        return result;
    }

    @AuraEnabled
    public static Object asyncGetDataEstrattoConto(List<String> labels, Object state) {
        System.debug('END CONTINUATION METHOD EC');
        argsWrapper args = (argsWrapper) state;

        String result;
        try {
            List<Map<String, Object>> resList = AQP_SAPUtility.prepareResult(labels);
            result = AQP_schedeClienteMapping.estrattoContoMapping(resList, AQP_SAPUtility.getStatusCode(labels), args.nomeScheda, args.contesto, args.req);
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_SchedaClienteWrapperController', 'asyncGetDataEstrattoConto', '', e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            System.debug('errore nella deserialize: ' + e.getMessage());
            Map<String, String> resultMap = new Map<String, String>();
            resultMap.put('esitoSF', 'KO');
            return JSON.serialize(resultMap);
        }

        return result;
    }

    @AuraEnabled(Continuation=true)
    public static Object scaricaFattura(Id recordId, String numeroFattura, String contesto, Id selectedContract, String dropdownCode) {
        //START INTEGRAZIONE CON CONTINUATION
        Map<String, Object> args = new Map<String, Object>();
        args.put('recordId', recordId);
        args.put('numeroFattura', numeroFattura);
        args.put('contesto', contesto);
        args.put('selectedContract', selectedContract);
        System.debug('args scaricaFattura: ' + args);
        try {
            Continuation con = new Continuation(10);
            argsWrapper argWrapper = new argsWrapper();
            argWrapper.contesto = contesto;
            argWrapper.recordId = recordId;
            argWrapper.selectedContract = selectedContract;
            /* START MOD 16/02/2024 Author:a.musto@almaviva.it */
            argWrapper.numeroFattura = numeroFattura;
            /* END MOD 16/02/2024 Author:a.musto@almaviva.it */
            con.state = argWrapper;

            HttpRequest req = new HttpRequest();
            if (dropdownCode == System.Label.dropdownCodeScaricaFattura) {
                con.ContinuationMethod = 'caricaFattura';
                req = AQP_SchedaClienteRequestGenerator.fattureRequest(recordId, contesto, numeroFattura, null, null);
            }
            if (dropdownCode == System.Label.dropdownCodeScaricaFatturaDiRettifica) {
                System.debug('ALLEGA FATTURA FABRY');
                //con.ContinuationMethod = 'caricaFatturaDiRettifica';
                con.ContinuationMethod = 'caricaFatturaDiRettifica2_0';
                //[START MOD] 3/07/25 f.citro - cambio api ESTRATTO_CONTO con FO_FATTURE
                //req = AQP_SchedaClienteRequestGenerator.estrattoContoRequest(recordId, contesto, numeroFattura, null, null, null, null, null, null, null, null);
                req = AQP_SchedaClienteRequestGenerator.fattureRequest(recordId, contesto, numeroFattura, null, null);
                //[END MOD] 3/07/25 f.citro - cambio api ESTRATTO_CONTO con FO_FATTURE
            }

            con.addHttpRequest(req);
            System.debug('continuation: ' + con);
            return con;
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_SchedaClienteWrapperController', 'scaricaFattura', JSON.serializePretty(args), e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Integration_Log');
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static Object caricaFatturaDiRettifica(List<String> labels, Object state) {
        System.debug('CONTINUATION Scarica Fattura');
        argsWrapper args = (argsWrapper) state;
        String contesto = args.contesto;
        String recordId = args.recordId;
        Id selectedContract = args.selectedContract;
        /* START MOD 15/02/2024 Author:a.musto@almaviva.it BG-000598*/
        String numeroFattura = args.numeroFattura;
        /* END MOD 15/02/2024 Author:a.musto@almaviva.it BG-000598*/
        /* START MOD 13/12/2023 Author:a.musto@almaviva.it BUG => BG-000594*/
        Integer numFatture = getNumFattureRettificaAllegate(recordId);
        Integer maxFatture = getMaxNumFatture(recordId);
        /* END MOD 13/12/2023 Author:a.musto@almaviva.it BUG => BG-000594*/

        System.debug('labels: ' + labels);
        List<Map<String, Object>> resList = AQP_SAPUtility.prepareResult(labels);
        Map<String, Object> returnMap = new Map<String, Object>();
        try {
            System.debug('resList Scarica Fattura: ' + JSON.serializePretty(resList));
            /* START MOD 13/12/2023 Author:a.musto@almaviva.it BUG => BG-000594*/
            if (maxFatture != null && numFatture >= maxFatture) {
                returnMap.put('esitoSF', 'KO');
                returnMap.put('messaggio', 'Il numero massimo di fatture di rettifica allegabili a questo caso è ' + maxFatture);
                return returnMap;
            }
            /* END MOD 13/12/2023 Author:a.musto@almaviva.it BUG => BG-000594*/
            //perchè ne è una sola
            Map<String, Object> result = resList[0];
            System.debug('result: ' + JSON.serializePretty(result));

            if (!result.containsKey('E_ESITO')) {
                returnMap.put('esitoSF', 'KO');
                returnMap.put('messaggio', 'Errore nel recupero della fattura');
                AQP_ErrorLogUtility.createErrorLog('AQP_SchedaClienteWrapperController', 'caricaFatturaDiRettifica', JSON.serializePretty(resList), 'ERRORE NELLA BAPI FATTURE', '0', 'AQP_Integration_Log');
                return returnMap;
            }
            if ((String) result.get('E_ESITO') == 'KO') {
                returnMap.put('esitoSF', 'KO');
                returnMap.put('messaggio', 'Errore nel recupero della fattura');
                if (result.containsKey('E_MSG')) {
                    AQP_ErrorLogUtility.createErrorLog('AQP_SchedaClienteWrapperController', 'caricaFatturaDiRettifica', JSON.serializePretty(resList), (String) result.get('E_MSG'), '0', 'AQP_Integration_Log');
                } else {
                    AQP_ErrorLogUtility.createErrorLog('AQP_SchedaClienteWrapperController', 'caricaFatturaDiRettifica', JSON.serializePretty(resList), 'ERRORE NELLA BAPI FATTURE', '0', 'AQP_Integration_Log');
                }
                return returnMap;
            }
            if (!result.containsKey('T_EC_ITEMS')) {
                returnMap.put('esitoSF', 'KO');
                returnMap.put('messaggio', 'Errore nel recupero della fattura');
                AQP_ErrorLogUtility.createErrorLog('AQP_SchedaClienteWrapperController', 'caricaFatturaDiRettifica', JSON.serializePretty(resList), 'ERRORE NELLA BAPI FATTURE', '0', 'AQP_Integration_Log');
                return returnMap;
            }

            Map<String, Object> fattura = new Map<String, Object>();
            Object fattureStruct = result.get('T_EC_ITEMS');
            Boolean instanceofMap = fattureStruct instanceof Map<String, Object>;
            Boolean instanceofList = fattureStruct instanceof List<Object>;
            System.debug('insance of map: ' + instanceofMap);
            System.debug('instance of List: ' + instanceofList);
            if (instanceofMap) {
                System.debug('RAMO INSTANCE OF MAP');
                fattura = (Map<String, Object>) result.get('T_EC_ITEMS');
            } else if (instanceofList) {
                System.debug('RAMO INSTANCE OF LIST');
                /* START MOD 16/02/2024 Author:a.musto@almaviva.it BG-000598*/
                //fattura = (Map<String, Object>) ((List<Object>) result.get('T_EC_ITEMS'))[0];
                fattura = getFatturaDiRettificaFromList((List<Object>) result.get('T_EC_ITEMS'), numeroFattura);
                /* END MOD 16/02/2024 Author:a.musto@almaviva.it BG-000598*/
            }
            System.debug('fattura in carica: ' + fattura);
            returnWrapper res = creaFatturaDiRettifica(fattura, recordId, contesto, selectedContract);
            returnMap.put('esitoSF', res.esito);
            returnMap.put('messaggio', res.messaggio);
            return returnMap;
        } catch (Exception e) {
            returnMap.put('esitoSF', 'KO');
            returnMap.put('messaggio', 'Errore nel recupero della fattura');
            AQP_ErrorLogUtility.createErrorLog('AQP_SchedaClienteWrapperController', 'caricaFatturaDiRettifica', JSON.serializePretty(resList), 'ERRORE NELLA BAPI FATTURE', '0', 'AQP_Integration_Log');
            return returnMap;
        }
    }

    //[START MOD] 3/07/25 f.citro - cambio api ESTRATTO_CONTO con FO_FATTURE
    @AuraEnabled
    public static Object caricaFatturaDiRettifica2_0(List<String> labels, Object state) {
        //END CONTINUATION
        System.debug('CONTINUATION Scarica Fattura');
        argsWrapper args = (argsWrapper) state;
        String contesto = args.contesto;
        String recordId = args.recordId;
        Id selectedContract = args.selectedContract;
        Integer numFatture = getNumFattureAllegate(recordId);
        Integer maxFatture = getMaxNumFatture(recordId);
        /* START MOD 14/02/2024 Author:a.musto@almaviva.it BG-000596*/
        Case c = [SELECT Id, AQP_Tassonomia__r.Processo_picklist__c, AQP_Step__c FROM Case WHERE Id = :recordId LIMIT 1];
        /* END MOD 14/02/2024 Author:a.musto@almaviva.it BG-000596*/
        System.debug('labels: ' + labels);
        List<Map<String, Object>> resList = AQP_SAPUtility.prepareResult(labels);
        Map<String, Object> returnMap = new Map<String, Object>();
        try {
            /* START MOD 14/02/2024 Author:a.musto@almaviva.it BG-000596*/
            if (AQP_Constants.LISTA_PROCESSI_RECLAMO_ANOMALIE.contains(c.AQP_Tassonomia__r.Processo_picklist__c) && c.AQP_Step__c != 1) {
                returnMap.put('esitoSF', 'KO');
                returnMap.put('messaggio', 'Per questo processo è possibile allegare Fatture solo al primo step!');
                return returnMap;
            }
            /* END MOD 14/02/2024 Author:a.musto@almaviva.it BG-000596*/
            if (maxFatture != null && numFatture >= maxFatture) {
                returnMap.put('esitoSF', 'KO');
                returnMap.put('messaggio', 'Il numero massimo di fatture allegabili a questo caso è ' + maxFatture);
                return returnMap;
            }
            System.debug('resList Scarica Fattura: ' + resList);
            //perchè ne è una sola
            Map<String, Object> result = resList[0];
            System.debug('result: ' + result);
            if (!result.containsKey('ES_RETURN')) {
                AQP_ErrorLogUtility.createErrorLog('AQP_SchedaClienteWrapperController', 'caricaFattura', JSON.serializePretty(resList), 'ERRORE NELLA BAPI FATTURE', '0', 'AQP_Integration_Log');
                returnMap.put('esitoSF', 'KO');
                returnMap.put('messaggio', 'Errore nel recupero della fattura');
                return returnMap;
            }
            Map<String, Object> resStatus = (Map<String, Object>) result.get('ES_RETURN');
            System.debug('resStatus: ' + resStatus);
            if (!resStatus.containsKey('TYPE')) {
                AQP_ErrorLogUtility.createErrorLog('AQP_SchedaClienteWrapperController', 'caricaFattura', JSON.serializePretty(resList), 'ERRORE NELLA BAPI FATTURE', '0', 'AQP_Integration_Log');
                returnMap.put('esitoSF', 'KO');
                returnMap.put('messaggio', 'Errore nel recupero della fattura');
                return returnMap;
            }
            System.debug('resStatus.TYPE: ' + resStatus.get('TYPE'));
            if ((String) resStatus.get('TYPE') == 'E') {
                System.debug('Erorre tipo E');
                AQP_ErrorLogUtility.createErrorLog('AQP_SchedaClienteWrapperController', 'caricaFattura', JSON.serializePretty(resList), 'ERRORE NELLA BAPI FATTURE', '0', 'AQP_Integration_Log');

                returnMap.put('esitoSF', 'KO');
                returnMap.put('messaggio', 'Errore nel recupero della fattura');
                return returnMap;
                //throw new AuraHandledException('Errore nel recupero della fattura');
            }
            Map<String, Object> fattura = new Map<String, Object>();
            if (!result.containsKey('ET_LINES_FATTURE')) {
                System.debug('RAMO NOT CONTAINS KEY');
                AQP_ErrorLogUtility.createErrorLog('AQP_SchedaClienteWrapperController', 'caricaFattura', JSON.serializePretty(resList), 'ERRORE NELLA BAPI FATTURE', '0', 'AQP_Integration_Log');
                returnMap.put('esitoSF', 'KO');
                returnMap.put('messaggio', 'Errore nel recupero della fattura');
                return returnMap;
                //throw new AuraHandledException('Errore nel recupero della fattura');
            }

            Object fattureStruct = result.get('ET_LINES_FATTURE');
            Boolean instanceofMap = fattureStruct instanceof Map<String, Object>;
            Boolean instanceofList = fattureStruct instanceof List<Object>;
            System.debug('insance of map: ' + instanceofMap);
            System.debug('instance of List: ' + instanceofList);
            if (instanceofMap) {
                System.debug('RAMO INSTANCE OF MAP');
                fattura = (Map<String, Object>) result.get('ET_LINES_FATTURE');
            } else if (instanceofList) {
                System.debug('RAMO INSTANCE OF LIST');
                fattura = (Map<String, Object>) ((List<Object>) result.get('ET_LINES_FATTURE'))[0];
            }
            System.debug('fattura in carica: ' + fattura);

            returnWrapper res = creaFatturaDiRettifica(fattura, recordId, contesto, selectedContract);
            /*if (res.esito == 'KO') {
                resStatus.put('esitoSF', 'KO');
                resStatus.put('messaggio', res.messaggio);
                return resStatus;
            }*/

            returnMap.put('esitoSF', res.esito);
            returnMap.put('messaggio', res.messaggio);
            return returnMap;
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_SchedaClienteWrapperController', 'caricaFattura', JSON.serializePretty(resList), e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Integration_Log');
            returnMap.put('esitoSF', 'KO');
            returnMap.put('messaggio', 'Errore nel recupero della fattura');
            return returnMap;
            //throw new AuraHandledException(e.getMessage());
        }
    }
    //[END MOD] 3/07/25 f.citro - cambio api ESTRATTO_CONTO con FO_FATTURE

    /* START MOD 16/02/2024 Author:a.musto@almaviva.it BG-000598*/
    public static Map<String, Object> getFatturaDiRettificaFromList(List<Object> fattList, String numeroFattura) {
        for (Object f : fattList) {
            Map<String, Object> fattMap = (Map<String, Object>) f;
            if (fattMap.get('XBLNR') == numeroFattura) {
                return fattMap;
            }
        }
        return (Map<String, Object>) fattList[0];
    }
    /* END MOD 16/02/2024 Author:a.musto@almaviva.it BG-000598*/

    @AuraEnabled
    public static Object caricaFattura(List<String> labels, Object state) {
        //END CONTINUATION
        System.debug('CONTINUATION Scarica Fattura');
        argsWrapper args = (argsWrapper) state;
        String contesto = args.contesto;
        String recordId = args.recordId;
        Id selectedContract = args.selectedContract;
        Integer numFatture = getNumFattureAllegate(recordId);
        Integer maxFatture = getMaxNumFatture(recordId);
        /* START MOD 14/02/2024 Author:a.musto@almaviva.it BG-000596*/
        Case c = [SELECT Id, AQP_Tassonomia__r.Processo_picklist__c, AQP_Step__c FROM Case WHERE Id = :recordId LIMIT 1];
        /* END MOD 14/02/2024 Author:a.musto@almaviva.it BG-000596*/
        System.debug('labels: ' + labels);
        List<Map<String, Object>> resList = AQP_SAPUtility.prepareResult(labels);
        Map<String, Object> returnMap = new Map<String, Object>();
        try {
            /* START MOD 14/02/2024 Author:a.musto@almaviva.it BG-000596*/
            if (AQP_Constants.LISTA_PROCESSI_RECLAMO_ANOMALIE.contains(c.AQP_Tassonomia__r.Processo_picklist__c) && c.AQP_Step__c != 1) {
                returnMap.put('esitoSF', 'KO');
                returnMap.put('messaggio', 'Per questo processo è possibile allegare Fatture solo al primo step!');
                return returnMap;
            }
            /* END MOD 14/02/2024 Author:a.musto@almaviva.it BG-000596*/
            if (maxFatture != null && numFatture >= maxFatture) {
                returnMap.put('esitoSF', 'KO');
                returnMap.put('messaggio', 'Il numero massimo di fatture allegabili a questo caso è ' + maxFatture);
                return returnMap;
            }
            System.debug('resList Scarica Fattura: ' + resList);
            //perchè ne è una sola
            Map<String, Object> result = resList[0];
            System.debug('result: ' + result);
            if (!result.containsKey('ES_RETURN')) {
                AQP_ErrorLogUtility.createErrorLog('AQP_SchedaClienteWrapperController', 'caricaFattura', JSON.serializePretty(resList), 'ERRORE NELLA BAPI FATTURE', '0', 'AQP_Integration_Log');
                returnMap.put('esitoSF', 'KO');
                returnMap.put('messaggio', 'Errore nel recupero della fattura');
                return returnMap;
            }
            Map<String, Object> resStatus = (Map<String, Object>) result.get('ES_RETURN');
            System.debug('resStatus: ' + resStatus);
            if (!resStatus.containsKey('TYPE')) {
                AQP_ErrorLogUtility.createErrorLog('AQP_SchedaClienteWrapperController', 'caricaFattura', JSON.serializePretty(resList), 'ERRORE NELLA BAPI FATTURE', '0', 'AQP_Integration_Log');
                returnMap.put('esitoSF', 'KO');
                returnMap.put('messaggio', 'Errore nel recupero della fattura');
                return returnMap;
            }
            System.debug('resStatus.TYPE: ' + resStatus.get('TYPE'));
            if ((String) resStatus.get('TYPE') == 'E') {
                System.debug('Erorre tipo E');
                AQP_ErrorLogUtility.createErrorLog('AQP_SchedaClienteWrapperController', 'caricaFattura', JSON.serializePretty(resList), 'ERRORE NELLA BAPI FATTURE', '0', 'AQP_Integration_Log');

                returnMap.put('esitoSF', 'KO');
                returnMap.put('messaggio', 'Errore nel recupero della fattura');
                return returnMap;
                //throw new AuraHandledException('Errore nel recupero della fattura');
            }
            Map<String, Object> fattura = new Map<String, Object>();
            if (!result.containsKey('ET_LINES_FATTURE')) {
                System.debug('RAMO NOT CONTAINS KEY');
                AQP_ErrorLogUtility.createErrorLog('AQP_SchedaClienteWrapperController', 'caricaFattura', JSON.serializePretty(resList), 'ERRORE NELLA BAPI FATTURE', '0', 'AQP_Integration_Log');
                returnMap.put('esitoSF', 'KO');
                returnMap.put('messaggio', 'Errore nel recupero della fattura');
                return returnMap;
                //throw new AuraHandledException('Errore nel recupero della fattura');
            }

            Object fattureStruct = result.get('ET_LINES_FATTURE');
            Boolean instanceofMap = fattureStruct instanceof Map<String, Object>;
            Boolean instanceofList = fattureStruct instanceof List<Object>;
            System.debug('insance of map: ' + instanceofMap);
            System.debug('instance of List: ' + instanceofList);
            if (instanceofMap) {
                System.debug('RAMO INSTANCE OF MAP');
                fattura = (Map<String, Object>) result.get('ET_LINES_FATTURE');
            } else if (instanceofList) {
                System.debug('RAMO INSTANCE OF LIST');
                fattura = (Map<String, Object>) ((List<Object>) result.get('ET_LINES_FATTURE'))[0];
            }
            System.debug('fattura in carica: ' + fattura);

            returnWrapper res = creaFattura(fattura, recordId, contesto, selectedContract);
            /*if (res.esito == 'KO') {
                resStatus.put('esitoSF', 'KO');
                resStatus.put('messaggio', res.messaggio);
                return resStatus;
            }*/

            returnMap.put('esitoSF', res.esito);
            returnMap.put('messaggio', res.messaggio);
            return returnMap;
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_SchedaClienteWrapperController', 'caricaFattura', JSON.serializePretty(resList), e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Integration_Log');
            returnMap.put('esitoSF', 'KO');
            returnMap.put('messaggio', 'Errore nel recupero della fattura');
            return returnMap;
            //throw new AuraHandledException(e.getMessage());
        }
    }

    public static returnWrapper creaFatturaDiRettifica(Map<String, Object> fattura, Id recordId, String contesto, Id selectedContract) {
        returnWrapper res = new returnWrapper();
        res.esito = 'OK';
        res.messaggio = System.Label.AQP_Fattura_Creata_con_Successo;
        List<Case> caseList = [SELECT Status FROM Case WHERE Id = :recordId LIMIT 1];
        if (caseList.isEmpty()) {
            res.esito = 'KO';
            res.messaggio = System.Label.AQP_Case_non_trovato;
            return res;
        }
        if (caseList[0].Status == AQP_Constants.CASE_STATO_CHIUSO) {
            res.esito = 'KO';
            res.messaggio = System.Label.AQP_Caso_Chiuso_Nuove_Fatture;
            return res;
        }
        System.debug('##Fattura => ' + fattura.get('BUDAT'));
        Integer importoCalcolabile = 0;
        AQP_Fattura_di_Rettifica__c fatturaToInsert = new AQP_Fattura_di_Rettifica__c();
        try {
            if (fattura.containsKey('BUDAT') && fattura.get('BUDAT') != null) {
                fatturaToInsert.AQP_Data_Emissione__c = Date.valueof((String) fattura.get('BUDAT'));
            }
            if (fattura.containsKey('FAEDN') && fattura.get('FAEDN') != null) {
                fatturaToInsert.AQP_Data_Scadenza__c = Date.valueof((String) fattura.get('FAEDN'));
            }
            if (fattura.containsKey('FL_RATA') && fattura.get('FL_RATA') != null) {
                fatturaToInsert.AQP_Flag_Rata__c = (String) fattura.get('FL_RATA');
            }
            if (fattura.containsKey('FL_SOLL') && fattura.get('FL_SOLL') != null) {
                fatturaToInsert.AQP_Flag_Sollecito__c = (String) fattura.get('FL_SOLL');
            }
            if (fattura.containsKey('OPBEL') && fattura.get('OPBEL') != null) {
                fatturaToInsert.AQP_N_Documento_DiStampa_Sap__c = (String) fattura.get('OPBEL');
            }
            /*if (fattura.containsKey('XBLNR') && fattura.get('XBLNR') != null) {
                fatturaToInsert.AQP_Numero_Fattura__c = (String) fattura.get('XBLNR');
            }*/
            if (fattura.containsKey('EXBEL') && fattura.get('EXBEL') != null) {
                fatturaToInsert.AQP_Numero_Fattura__c = (String) fattura.get('EXBEL');
            }
            /*if (fattura.containsKey('BLART') && fattura.get('BLART') != null) {
                fatturaToInsert.AQP_Ufficio_Emittente__c = (String) fattura.get('BLART');
            }*/
            fatturaToInsert.AQP_Ufficio_Emittente__c = 'BO';
            if (fattura.containsKey('ZBETRH') && fattura.get('ZBETRH') != null) {
                fatturaToInsert.AQP_Importo_Residuo__c = Decimal.valueOf(String.valueOf(fattura.get('ZBETRH')));
                importoCalcolabile++;
            }
            /*if (fattura.containsKey('BETRH') && fattura.get('BETRH') != null) {
                fatturaToInsert.AQP_Importo_Totale__c = Decimal.valueOf(String.valueOf(fattura.get('BETRH')));
                importoCalcolabile++;
            }*/
            if (fattura.containsKey('TOTAL_AMNT') && fattura.get('TOTAL_AMNT') != null) {
                fatturaToInsert.AQP_Importo_Totale__c = Decimal.valueOf(String.valueOf(fattura.get('TOTAL_AMNT')));
                importoCalcolabile++;
            }

            if (importoCalcolabile == 2) {
                fatturaToInsert.AQP_Importo_Saldata__c = fatturaToInsert.AQP_Importo_Totale__c - fatturaToInsert.AQP_Importo_Residuo__c;
            }

            if (AQP_SAPUtility.getObjectTypeFromId(recordId) == 'Case') {
                fatturaToInsert.AQP_Case__c = recordId;
            }

            fatturaToInsert.Name = 'Fattura ' + fatturaToInsert.AQP_Numero_Fattura__c;
            System.debug('fatturaToInsert:' + fatturaToInsert);

            /* START MOD 15/02/2024 Author:a.musto@almaviva.it BG-000598*/
            Case c = [SELECT Id, AQP_Tassonomia__r.Processo_picklist__c, AQP_Step__c, AQP_Data_richiesta__c, AQP_Gruppo_Lavorazione__c FROM Case WHERE Id = :recordId LIMIT 1];
            System.debug('Data ric. cliente => ' + c.AQP_Data_richiesta__c);
            System.debug('Data emissione fattura => ' + fatturaToInsert.AQP_Data_Emissione__c);
            System.debug('Data emissione fattura<Data ric. cliente => ' + (fatturaToInsert.AQP_Data_Emissione__c < c.AQP_Data_richiesta__c));
            Date d1 = Date.valueOf(fatturaToInsert.AQP_Data_Emissione__c);
            Date d2 = Date.valueOf(c.AQP_Data_richiesta__c);
            System.debug('Data ric. cliente => ' + d1);
            System.debug('Data emissione fattura => ' + d2);
            if (AQP_Constants.LISTA_PROCESSI_RECLAMO_ANOMALIE.contains(c.AQP_Tassonomia__r.Processo_picklist__c) && c.AQP_Data_richiesta__c != null && fatturaToInsert.AQP_Data_Emissione__c != null && d1 < d2) {
                res.esito = 'KO';
                res.messaggio = 'La "Data emissione fattura" deve essere uguale o maggiore della "Data ric.richiesta cliente".';
                return res;
            }
            /* END MOD 15/02/2024 Author:a.musto@almaviva.it BG-000598*/

            /* START MOD 20/02/2024 Author:a.musto@almaviva.it BG-000925*/
            if (AQP_Constants.LISTA_PROCESSI_FATT_RETT_3_STEP.contains(c.AQP_Tassonomia__r.Processo_picklist__c) && (c.AQP_Step__c != 3 || !c.AQP_Gruppo_Lavorazione__c.equalsIgnoreCase('Direzione Commerciale'))) {
                res.esito = 'KO';
                res.messaggio = 'Per questo processo è possibile allegare fatture di rettifica solo al 3 step da parte della Direzione Commerciale.';
                return res;
            }
            /* END MOD 20/02/2024 Author:a.musto@almaviva.it BG-000925*/

            insert fatturaToInsert;
            return res;
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_SchedaClienteWrapperController', 'creaFatturaDiRettifica', JSON.serializePretty(fattura), e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            res.esito = 'KO';
            res.messaggio = System.Label.AQP_Errore_nell_inserimento_della_fattura;
            return res;
        }
    }

    public static returnWrapper creaFattura(Map<String, Object> fattura, Id recordId, String contesto, Id selectedContract) {
        System.debug('CreaFattura');
        returnWrapper res = new returnWrapper();
        res.esito = 'OK';
        res.messaggio = System.Label.AQP_Fattura_Creata_con_Successo;
        /* START MOD 10/01/2024 Author:a.musto@almaviva.it BUG BG-000654*/
        //List<Case> caseList = [select Status from Case where Id = :recordId limit 1];
        List<Case> caseList = [SELECT Status, AQP_Digitare_fatture_SD__c, AQP_Testo_Tassonomia__c, AQP_Tassonomia__r.Processo_picklist__c, AQP_Tassonomia__c FROM Case WHERE Id = :recordId LIMIT 1];
        /* END MOD 10/01/2024 Author:a.musto@almaviva.it BUG BG-000654*/
        if (caseList.isEmpty()) {
            res.esito = 'KO';
            res.messaggio = System.Label.AQP_Case_non_trovato;
            return res;
        }
        if (caseList[0].Status == AQP_Constants.CASE_STATO_CHIUSO) {
            res.esito = 'KO';
            res.messaggio = System.Label.AQP_Caso_Chiuso_Nuove_Fatture;
            return res;
        }

        /* START MOD 10/01/2024 Author:a.musto@almaviva.it BUG BG-000654*/
        Case c = caseList[0];
        if (AQP_Constants.LISTA_PROCESSI_DIGITARE_FATTURE_SD.contains(c.AQP_Tassonomia__r.Processo_picklist__c) && String.isNotBlank(c.AQP_Digitare_fatture_SD__c)) {
            res.esito = 'KO';
            res.messaggio = 'Non è possibile allegare una fattura se il campo "Digitare fatture SD" è popolato.';
            return res;
        }
        /* END MOD 10/01/2024 Author:a.musto@almaviva.it BUG BG-000654*/

        Fattura__c fatturaToInsert = new Fattura__c();
        System.debug('fattura: ' + fattura);
        try {
            //Data Emissione ->BUDAT
            if (fattura.containsKey('GJAHR') && fattura.get('GJAHR') != null) {
                fatturaToInsert.AQP_Anno_Fattura__c = String.valueOf((Integer) fattura.get('GJAHR'));
            }

            if (fattura.containsKey('EXBEL') && fattura.get('EXBEL') != null) {
                fatturaToInsert.AQP_Numero_Fattura__c = (String) fattura.get('EXBEL');
            }

            if (fattura.containsKey('ERDAT') && fattura.get('ERDAT') != null) {
                fatturaToInsert.AQP_Data_Emissione__c = Date.valueOf((String) fattura.get('ERDAT'));
            }

            if (fattura.containsKey('FAEDN') && fattura.get('FAEDN') != null) {
                fatturaToInsert.AQP_Data_Scadenza__c = Date.valueOf((String) fattura.get('FAEDN'));
            }

            if (fattura.containsKey('TOTAL_AMNT') && fattura.get('TOTAL_AMNT') != null) {
                fatturaToInsert.AQP_Importo__c = Decimal.valueOf((String) fattura.get('TOTAL_AMNT'));
            }

            if (fattura.containsKey('REC_INDIRIZZO') && fattura.get('REC_INDIRIZZO') != null) {
                fatturaToInsert.AQP_Indirizzo__c = (String) fattura.get('REC_INDIRIZZO');
            }

            if (fattura.containsKey('REC_LOCALITA') && fattura.get('REC_LOCALITA') != null) {
                fatturaToInsert.AQP_Localita__c = (String) fattura.get('REC_LOCALITA');
            }

            if (fattura.containsKey('REC_PROVINCIA') && fattura.get('REC_PROVINCIA') != null) {
                fatturaToInsert.AQP_Provincia__c = (String) fattura.get('REC_PROVINCIA');
            }

            if (fattura.containsKey('TIPO_BOLLETTA') && fattura.get('TIPO_BOLLETTA') != null) {
                fatturaToInsert.AQP_Tipo_Fattura__c = Integer.valueOf((String) fattura.get('TIPO_BOLLETTA'));
            }

            if (fattura.containsKey('STOKZ') && fattura.get('STOKZ') != null) {
                fatturaToInsert.AQP_Stornata__c = (String) fattura.get('STOKZ');
            }

            if (fattura.containsKey('SALDATA') && fattura.get('SALDATA') != null) {
                fatturaToInsert.AQP_Flag_Saldata__c = (String) fattura.get('SALDATA');
            }

            if (fattura.containsKey('OPBEL') && fattura.get('OPBEL') != null) {
                fatturaToInsert.AQP_N_Documento_di_Stampa_SAP__c = (String) fattura.get('OPBEL');
            }

            if (fattura.containsKey('PORTION') && fattura.get('PORTION') != null) {
                fatturaToInsert.AQP_Raggruppamento_di_Contratti__c = (String) fattura.get('PORTION');
            }

            if (fattura.containsKey('BILLING_PERIOD') && fattura.get('BILLING_PERIOD') != null) {
                fatturaToInsert.AQP_Data_Calcolo__c = (String) fattura.get('BILLING_PERIOD');
            }

            if (fattura.containsKey('ZZIBOLL') && fattura.get('ZZIBOLL') != null) {
                fatturaToInsert.AQP_Importo_Bollettato__c = Decimal.valueOf((String) fattura.get('ZZIBOLL'));
            }

            if (fattura.containsKey('FATTURA_DI_SALDO') && fattura.get('FATTURA_DI_SALDO') != null) {
                fatturaToInsert.AQP_Fattura_di_Saldo__c = (String) fattura.get('FATTURA_DI_SALDO');
            }

            if (fattura.containsKey('FATTURA_DI_ACCONTO') && fattura.get('FATTURA_DI_ACCONTO') != null) {
                fatturaToInsert.AQP_Fattura_di_Accounto__c = (String) fattura.get('FATTURA_DI_ACCONTO');
            }

            if (fattura.containsKey('ZZIMORO') && fattura.get('ZZIMORO') != null) {
                fatturaToInsert.AQP_Importo_Morosita__c = Decimal.valueOf((String) fattura.get('ZZIMORO'));
            }

            if (fattura.containsKey('STO_BUDAT') && fattura.get('STO_BUDAT') != null && String.valueOf(fattura.get('STO_BUDAT')) != '0000-00-00') {
                fatturaToInsert.AQP_Data_Storno__c = Date.valueOf((String) fattura.get('STO_BUDAT'));
            }

            if (fattura.containsKey('FATTURA_SALDO_FINALE') && fattura.get('FATTURA_SALDO_FINALE') != null) {
                fatturaToInsert.AQP_Fattura_Saldo_Finale__c = (String) fattura.get('FATTURA_SALDO_FINALE');
            }

            if (fattura.containsKey('TRIMESTRE_FATTURAZIONE') && fattura.get('TRIMESTRE_FATTURAZIONE') != null) {
                fatturaToInsert.AQP_Trimestre_Fatturazione__c = (String) fattura.get('TRIMESTRE_FATTURAZIONE');
            }

            if (fattura.containsKey('INFO_TIPO_BOLLETTA') && fattura.get('INFO_TIPO_BOLLETTA') != null) {
                fatturaToInsert.AQP_Info_Tipo_Bolletta__c = (String) fattura.get('INFO_TIPO_BOLLETTA');
            }

            if (fattura.containsKey('INTOPBEL') && fattura.get('INTOPBEL') != null) {
                fatturaToInsert.AQP_N_Documento_di_Stampa_Storno__c = (String) fattura.get('INTOPBEL');
            }

            if (fattura.containsKey('STO_OPBEL') && fattura.get('STO_OPBEL') != null) {
                fatturaToInsert.AQP_N_Documento_Originale_Storno__c = (String) fattura.get('STO_OPBEL');
            }

            if (fattura.containsKey('ZZNRZAS') && fattura.get('ZZNRZAS') != null) {
                fatturaToInsert.AQP_N_Raccomandata__c = (String) fattura.get('ZZNRZAS');
            }

            if (fattura.containsKey('ZZRACC') && fattura.get('ZZRACC') != null) {
                fatturaToInsert.AQP_N_Modulo_Pagamento__c = (String) fattura.get('ZZRACC');
            }

            if (AQP_SAPUtility.getObjectTypeFromId(recordId) == 'Case') {
                fatturaToInsert.Case__c = recordId;
            }
            fatturaToInsert.Name = 'Fattura ' + fatturaToInsert.AQP_Numero_Fattura__c;
            System.debug('fatturaToInsert:' + fatturaToInsert);
            insert fatturaToInsert;
            return res;
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_SchedaClienteWrapperController', 'creaFattura', JSON.serializePretty(fattura), e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            res.esito = 'KO';
            res.messaggio = System.Label.AQP_Errore_nell_inserimento_della_fattura;
            return res;
        }
    }

    @AuraEnabled
    public static returnWrapper getCAComboboxList(Id recordId, String nomeScheda, String contesto, String tipoOggetto) {
        //METODO CHE, DATE LE VARIABILI DI CONTESTO, RICAVA I NOMI DEI CA DA MOSTRARE NEL FILTRO COMBOBOX DEL CONTO CONTRATTUALE
        try {
            returnWrapper result = new returnWrapper();
            result.esito = 'OK';
            result.messaggio = System.Label.AQP_Account_CA_trovati;
            Id bpId;
            Map<Id, Account> caMap = new Map<Id, Account>();
            //QUI FILTRO SUL CONTESTO PERCHE SU OGNI RT DA BP VIENE SEMPRE CALCOLATO "ACCOUNT" COME CONTESTO DAL METADATO
            if (contesto == 'Account') {
                System.debug('contesto: Account');
                bpId = recordId;
            }
            //POTENZIALMENTE MI POTREI TROVARE SUL CASE IN PIU CONTESTI, QUNDI FILTRO SUL TIPO DI OGGETTO
            else if (tipoOggetto == 'Case') {
                List<Case> caseList = [SELECT AccountId, AQP_BillingAccount__c FROM Case WHERE Id = :recordId];
                if (caseList.isEmpty()) {
                    result.esito = 'KO';
                    result.messaggio = System.Label.AQP_Case_non_trovato;
                    return result;
                }
                bpId = caseList[0].AccountId != null ? caseList[0].AccountId : null;
                if (caseList[0].AQP_BillingAccount__c != null) {
                    caMap = new Map<Id, Account>([SELECT Id, Name FROM Account WHERE Id = :caseList[0].AQP_BillingAccount__c AND RecordTypeId!= :AQP_Constants.bozzaAccountRecordTypeId]);
                }
                /* START MOD 18/04/2024 Author:a.musto@almaviva.it BG-001260*/
                else {
                    result.esito = 'KO';
                    result.messaggio = System.Label.AQP_CACase_non_trovato;
                    return result;
                }
                /* END MOD 18/04/2024 Author:a.musto@almaviva.it */
            }

            if (bpId == null) {
                result.esito = 'KO';
                result.messaggio = System.Label.AQP_BP_non_trovato;
                return result;
            }

            System.debug('bpId: ' + bpId);
            System.debug('caMap prima del controllo: ' + caMap);
            System.debug('caMap isEmpty: ' + caMap.isEmpty());

            if (caMap.isEmpty()) {
                caMap = new Map<Id, Account>([SELECT Id, Name FROM Account WHERE ParentId = :bpId AND RecordTypeId!= :AQP_Constants.bozzaAccountRecordTypeId]);
            }

            System.debug('caMap: ' + caMap);

            List<comboboxWrapper> combobox = new List<comboboxWrapper>();
            for (Id caId : caMap.keySet()) {
                comboboxWrapper cbItem = new comboboxWrapper();
                cbItem.label = caMap.get(caId).Name;
                cbItem.value = caId;
                combobox.add(cbItem);
            }

            if (combobox.isEmpty()) {
                result.esito = 'KO';
                result.messaggio = System.Label.AQP_CA_non_trovato;
                return result;
            }

            result.combobox = combobox;
            System.debug('result finale: ' + result);
            return result;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static returnWrapper getContractComboboxList(Id recordId, Id CAId, String nomeScheda, String contesto, String tipoOggetto) {
        try {
            List<comboboxWrapper> combobox = new List<comboboxWrapper>();
            returnWrapper result = new returnWrapper();
            result.esito = 'OK';
            Map<Id, Contract> contractMap = new Map<Id, Contract>();
            if (tipoOggetto == 'Case') {
                List<Case> caseList = [SELECT Id, AQP_Contract__c FROM Case WHERE Id = :recordId];
                if (caseList.isEmpty()) {
                    result.esito = 'KO';
                    result.messaggio = System.Label.AQP_Case_non_trovato;
                    return result;
                }
                Id contractId = caseList[0].AQP_Contract__c;
                /* START MOD 15/04/2024 Author:a.musto@almaviva.it Richiesta Magna mostrare AQP_Numero_Contratto__c al posto di ContractNumber*/
                //contractMap = new Map<Id, Contract>([SELECT Id, ContractNumber FROM Contract WHERE Id = :contractId]);
                contractMap = new Map<Id, Contract>([SELECT Id, AQP_Numero_Contratto__c FROM Contract WHERE Id = :contractId]);
                /* END MOD 15/04/2024 Author:a.musto@almaviva.it */
            }

            if (contractMap.isEmpty()) {
                /* START MOD 15/04/2024 Author:a.musto@almaviva.it Richiesta Magna mostrare AQP_Numero_Contratto__c al posto di ContractNumber*/
                //contractMap = new Map<Id, Contract>([SELECT Id, ContractNumber FROM Contract WHERE AccountId = :CAId]);
                contractMap = new Map<Id, Contract>([SELECT Id, AQP_Numero_Contratto__c FROM Contract WHERE AccountId = :CAId]);
                /* END MOD 15/04/2024 Author:a.musto@almaviva.it */
            }

            for (Id contractId : contractMap.keySet()) {
                comboboxWrapper cbItem = new comboboxWrapper();
                /* START MOD 15/04/2024 Author:a.musto@almaviva.it Richiesta Magna mostrare AQP_Numero_Contratto__c al posto di ContractNumber*/
                //cbItem.label = contractMap.get(contractId).ContractNumber;
                cbItem.label = contractMap.get(contractId).AQP_Numero_Contratto__c;
                /* END MOD 15/04/2024 Author:a.musto@almaviva.it */
                cbItem.value = contractId;
                combobox.add(cbItem);
            }

            if (combobox.isEmpty()) {
                result.esito = 'KO';
                result.messaggio = System.Label.AQP_Contratti_non_trovati;
                return result;
            }

            result.combobox = combobox;
            return result;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    private static String getNumContrattoFromId(Id contractId) {
        System.debug('START GET NUMERO CONTRATTO: ' + contractId);
        List<Contract> conList = [SELECT AQP_Numero_Contratto__c FROM Contract WHERE Id = :contractId];
        if (conList.isEmpty()) {
            return null;
        }
        System.debug('numero contratto: ' + conList[0].AQP_Numero_Contratto__c);
        return conList[0].AQP_Numero_Contratto__c;
    }

    private static String getCodiceCAformId(Id caId) {
        System.debug('START GET CODICE CA: ' + caId);
        List<Account> acList = [SELECT AQP_Conto_Contrattuale__c FROM Account WHERE Id = :caId];
        if (acList.isEmpty()) {
            return null;
        }
        System.debug('codice CA: ' + acList[0].AQP_Conto_Contrattuale__c);
        return acList[0].AQP_Conto_Contrattuale__c;
    }

    private static List<Validazione__c> getValidazioniNumFattureFromCaseId(Id recordId) {
        List<Case> caseList = [SELECT Id, AQP_Processo__c, AQP_Fase__c, AQP_OrdineOperazione__c FROM Case WHERE Id = :recordId];
        if (caseList.isEmpty()) {
            return null;
        }

        Case c = caseList[0];

        List<Validazione__c> validazioneList = [SELECT Id, Parametri__c, Validazione__c FROM Validazione__c WHERE AQP_Processo__c = :c.AQP_Processo__c AND Validazione__c = 'maxNumFattureRelatedToCase' AND Fase__c = :c.AQP_Fase__c AND Operazione__c = :c.AQP_OrdineOperazione__c];
        System.debug('DEBUG validazioneList: ' + validazioneList);
        return validazioneList;
    }

    private static Integer getMaxNumFatture(Id recordId) {
        System.debug('START getMaxNumFatture');
        List<Validazione__c> validazioneList = getValidazioniNumFattureFromCaseId(recordId);
        if (validazioneList.isEmpty()) {
            System.debug('END getMaxNumFatture (NULL)');
            return null;
        }
        Integer maxFatture = 0;
        for (Validazione__c val : validazioneList) {
            Integer maxTemp;
            try {
                maxTemp = Integer.valueOf(val.Parametri__c);
                if (maxTemp > maxFatture) {
                    maxFatture = maxTemp;
                }
            } catch (Exception ex) {
                System.debug('END getMaxNumFatture (EX)');
                return null;
            }
        }

        System.debug('END getMaxNumFatture (' + maxFatture + ')');
        return maxFatture;
    }

    public static Integer getNumFattureAllegate(Id recordId) {
        List<AggregateResult> groupedResults = [SELECT count(Id) numfatture FROM Fattura__c WHERE Case__c = :recordId];
        if (groupedResults.isEmpty()) {
            return 0;
        }
        AggregateResult ar = groupedResults[0];
        return Integer.valueOf(ar.get('numfatture'));
    }
    public static Integer getNumFattureRettificaAllegate(Id recordId) {
        List<AggregateResult> groupedResults = [SELECT count(Id) numfatture FROM AQP_Fattura_di_Rettifica__c WHERE AQP_Case__c = :recordId];
        if (groupedResults.isEmpty()) {
            return 0;
        }
        AggregateResult ar = groupedResults[0];
        return Integer.valueOf(ar.get('numfatture'));
    }

    @TestVisible
    private class argsWrapper {
        public Id recordId;
        public String contesto;
        public String nomeScheda;
        public String annoFattura;
        public Date dataPartenzaLetture;
        public Id selectedContract;
        public String req;
        /* START MOD 16/02/2024 Author:a.musto@almaviva.it */
        public String numeroFattura;
        /* END MOD 16/02/2024 Author:a.musto@almaviva.it */
    }

    public class returnWrapper {
        @AuraEnabled
        public String esito { get; set; }
        @AuraEnabled
        public String messaggio { get; set; }
        @AuraEnabled
        public List<comboboxWrapper> combobox { get; set; }
    }

    public class comboboxWrapper {
        @AuraEnabled
        public String label { get; set; }
        @AuraEnabled
        public String value { get; set; }
    }
}