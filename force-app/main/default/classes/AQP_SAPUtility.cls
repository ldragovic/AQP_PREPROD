public class AQP_SAPUtility {
    //SIMONE PICCINELLI
    public class retWrapper {
        @AuraEnabled
        public String esito { get; set; }
        @AuraEnabled
        public String messaggio { get; set; }
        @AuraEnabled
        public List<Map<String, Object>> body { get; set; }

        public retWrapper() {
            body = new List<Map<String, Object>>();
        }
    }

    public static String buildQueryString(Map<String, Object> params) {
        String queryString = '?';
        Integer i = 0;
        for (String key : params.keySet()) {
            Object value = params.get(key);

            if (value != null) {
                if (!String.isEmpty(queryString) && i != 0) {
                    queryString += '&';
                }
                i = i + 1;
                queryString += key + '=' + (String.valueOf(value));
            }
        }

        return queryString;
    }
    public static List<Map<String, Object>> convertToMapList(List<Object> objList) {
        //METODO CHE, DATA UNA LISTA DI OGETTI GENERICI, LA TRASOFRMA IN UNA LISTA LINEARE DI MAPPE
        List<Map<String, Object>> result = new List<Map<String, Object>>();
        try {
            for (Object obj : objList) {
                Map<String, Object> objMap = new Map<String, Object>();
                //SE L'INPUT NON E' GIA UNA LISTA DI MAPPE, LO SERIALIZZO
                if (!(obj instanceof Map<String, Object>)) {
                    String objJson = JSON.serialize(obj);
                    objMap = (Map<String, Object>) JSON.deserializeUntyped(objJson);
                } else {
                    objMap = (Map<String, Object>) obj;
                }

                //PER TUTTE LE ENTRY DELL'INPUT, AGGIUNGO ALLA MAPPA DA TORNARE LA ENTRY STESSA SE QUESTA E' UN OGGETTO SEMPLICE, MENTRE NEL CASO IN CUI L'ENTRY SIA A SUA VOLTA UNA MAPPA
                //AGGIUNGO ALLA MAPPA DA TORNARE TUTTE LE ENTRY DELLA MAPPA INNESTATA
                Map<String, Object> returnMap = new Map<String, Object>();
                for (String objKey : objMap.keySet()) {
                    Object o = objMap.get(objKey);
                    //SE A UNA CHIAVE CORRISPONDE UNA LISTA DI ENTRY PRENDO LA PRIMA ENTRY
                    if (o instanceof List<Object>) {
                        List<Object> oList = (List<Object>) o;
                        //o = oList[0];
                        result.addAll(convertToMapList(oList));
                    } else if (o instanceof Map<String, Object>) {
                        //CHIAMO RICORSIVAMENTE IL METODO IN MODO CHE NEL MALAUGURATO CASO DI MAPPE INNESTATE SU PIU DI DUE LIVELLI, L'ALGORIMTMO LINEARIZZI COMUNQUE
                        List<Object> tempList = new List<Object>();
                        tempList.add(o);
                        for (Map<String, Object> res : convertToMapList(tempList)) {
                            returnMap.putAll(res);
                        }
                    } else {
                        returnMap.put(objKey, o);
                    }
                }

                result.add(returnMap);
            }
        } catch (Exception e) {
            System.debug('Errore alla linea: ' + e.getLineNumber() + ': ' + e.getMessage());
        }

        System.debug('result convertToMapList: ' + result);
        return result;
    }

    public static retWrapper isWSResponseOK(List<Map<String, Object>> response) {
        retWrapper res = new retWrapper();
        res.esito = 'OK';
        for (Map<String, Object> resItem : response) {
            if (!resItem.containsKey('ESITO')) {
                res.esito = 'KO';
                res.messaggio = 'Struttura della response non corrispondente a quanto atteso';
                return res;
            }
            if (resItem.get('ESITO') == 'KO') {
                res.esito = 'KO';
                if (!resItem.containsKey('ESITO_MESSAGE')) {
                    res.messaggio = 'Struttura della response non corrispondente a quanto atteso';
                    return res;
                }
                res.messaggio = (String) resItem.get('ESITO_MESSAGE');
                return res;
            }
        }
        return res;
    }

    public static List<Map<String, Object>> prepareResult(List<String> labels) {
        HttpResponse res = Continuation.getResponse(labels[0]);
        return prepareResult(res);
    }

    public static List<Map<String, Object>> prepareResult(HttpResponse res) {
        System.debug(res.getBody());
        // Ottieni la risposta dal tuo oggetto HttpResponse (supponiamo che sia chiamata 'res')
        String responseBody = res.getBody();

        // Converte il corpo della risposta in una lista di oggetti non tipizzati
        try {
            List<Object> untypedList = new List<Object>();
            if (JSON.deserializeUntyped(responseBody) instanceof List<Object>) {
                untypedList = (List<Object>) JSON.deserializeUntyped(responseBody);
            } else {
                untypedList.add(JSON.deserializeUntyped(responseBody));
            }

            // converto la lista di oggetti non tipizzati in una lista di mappe tipizzate
            List<Map<String, Object>> resList = new List<Map<String, Object>>();

            for (Object obj : untypedList) {
                if (obj instanceof Map<String, Object>) {
                    resList.add((Map<String, Object>) obj);
                }
            }

            System.debug('resList: ' + resList);
            return resList;
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_SchedaClienteWrapperController', 'creaFattura', responseBody, e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Exception');
            return null;
        }
    }

    public static Integer getStatusCode(List<String> labels) {
        HttpResponse res = Continuation.getResponse(labels[0]);
        return res.getStatusCode();
    }

    public static String getObjectTypeFromId(Id recordId) {
        if (recordId != null) {
            Schema.SObjectType objType = recordId.getSObjectType();
            return objType.getDescribe().getName();
        }
        return 'Unknown';
    }

    public static Case getCaseFromId(Id recordId) {
        if (getObjectTypeFromId(recordId) != 'Case') {
            return null;
        }
        List<Case> caseList = [
            SELECT
                Id,
                CaseNumber,
                AQP_Processo__c,
                AQP_Ticket_ID_ACS__c,
                AQP_BillingAccount__r.AQP_Conto_Contrattuale__c,
                AQP_Contract__r.AQP_Numero_Contratto__c,
                AQP_ContrattoOriginario__r.AQP_Numero_Contratto__c,
                AQP_BP_Uscente__r.AQP_Business_Partner__c,
                AQP_CA_Uscente__r.AQP_Conto_Contrattuale__c,
                Account.AQP_Business_Partner__c
            FROM Case
            WHERE Id = :recordId
        ];
        return caseList.isEmpty() ? null : caseList[0];
    }

    public static String getNumeroContrattoFromRecordId(Id recordId) {
        if (getObjectTypeFromId(recordId) != 'Case') {
            return null;
        }
        Case c = getCaseFromId(recordId);
        return c != null ? c.AQP_Contract__r.AQP_Numero_Contratto__c : null;
    }

    public static Case getSPFieldsFromCaseId(Id recordId) {
        List<Case> caseList = [
            SELECT
                AQP_Service_Point__c,
                AQP_Contatore_in_verifica__r.AQP_Matricola_Contatore_Cliente__c,
                AQP_Service_Point__r.vlocity_cmt__ServicePointNumber__c,
                AQP_Service_Point__r.vlocity_cmt__PremisesId__r.vlocity_cmt__City__c,
                AQP_Abitato__r.AQP_Regione__c,
                AQP_Service_Point__r.vlocity_cmt__MeterId__r.vlocity_cmt__SerialNumber__c,
                AQP_BillingAccount__r.Name,
                Account.AQP_Business_Partner__c
            FROM Case
            WHERE Id = :recordId
        ];
        if (caseList.isEmpty()) {
            return null;
        }
        Case c = caseList[0];
        return c;
    }

    public static String getMatricolaFromServicePointId(String spId) {
        return getInventoryItemFromServicePointId(spId).AQP_Matricola_Contatore_Cliente__c;
    }

    public static vlocity_cmt__InventoryItem__c getInventoryItemFromServicePointId(Id spId) {
        if (spId == null) {
            return null;
        }
        List<vlocity_cmt__InventoryItem__c> iList = [
            SELECT Id, AQP_Matricola_Contatore__c, AQP_Matricola_Contatore_Cliente__c, vlocity_cmt__ServicePointId__c, vlocity_cmt__SerialNumber__c, AQP_Calibro__c
            FROM vlocity_cmt__InventoryItem__c
            WHERE RecordTypeId = :AQP_Constants.CONTATORE_RT AND vlocity_cmt__Status__c = :AQP_Constants.CONTATORE_STATO_ATTIVO AND vlocity_cmt__ServicePointId__c = :spId
            LIMIT 1
        ];

        if (iList.isEmpty()) {
            return null;
        }
        return iList[0];
    }

    // START d.basso@almaviva.it 11/12/2023
    public static AQP_Materiale_SAP__c getMaterialeSAP(String regione, Id spId) {
        List<vlocity_cmt__InventoryItem__c> itemList = [
            SELECT Id, AQP_Matricola_Contatore__c, vlocity_cmt__ServicePointId__c, vlocity_cmt__SerialNumber__c
            FROM vlocity_cmt__InventoryItem__c
            WHERE RecordTypeId = :AQP_Constants.CONTATORE_RT AND vlocity_cmt__Status__c = :AQP_Constants.CONTATORE_STATO_ATTIVO AND vlocity_cmt__ServicePointId__c = :spId
            ORDER BY vlocity_cmt__InstallDate__c DESC
            LIMIT 1
        ];

        vlocity_cmt__InventoryItem__c item;
        if (itemList.size() > 0) {
            item = itemList[0];
        }
        if (item == null) {
            return new AQP_Materiale_SAP__c();
        }
        String vtweg = (regione.equalsIgnoreCase('Puglia') ? 'ZZ' : '09');
        String serialNumberTerzoByte = item.vlocity_cmt__SerialNumber__c.mid(2, 1);

        List<AQP_Materiale_SAP__c> materialeList = [SELECT AQP_ATO__c, AQP_Descrizione__c, AQP_Materiale_SAP__c, AQP_Tipo__c, AQP_VTWEG__c FROM AQP_Materiale_SAP__c WHERE AQP_VTWEG__c = :vtweg AND AQP_Tipo__c = :serialNumberTerzoByte];
        if (materialeList.isEmpty()) {
            return new AQP_Materiale_SAP__c();
        }
        AQP_Materiale_SAP__c m = materialeList[0];
        return m;
    }
    // END d.basso@almaviva.it 11/12/2023
}