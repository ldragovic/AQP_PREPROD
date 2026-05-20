public without sharing class AQP_PC_AutoLettura_Controller {
    public class wrapperEsitoAutolettura {
        @AuraEnabled
        public String response { get; set; }
        @AuraEnabled
        public String esito { get; set; }
        @AuraEnabled
        public String messaggio { get; set; }
    }

    public class WrapperAutolettura {
        @AuraEnabled
        public Boolean userAutenticato { get; set; }
        @AuraEnabled
        public Map<String, String> mapIdAccToBP { get; set; }
        @AuraEnabled
        public Map<String, String> mapBPToName { get; set; }
        @AuraEnabled
        public Map<String, String> mapCtrToMatr { get; set; }
        @AuraEnabled
        public Map<String, String> mapCtrToAccId { get; set; }
        @AuraEnabled
        public Map<String, String> mapCtrToNumContr { get; set; }
        @AuraEnabled
        public Map<String, String> mapCtrToIndirizzo { get; set; }
    }
    
    public class UnautenticadLetturaWrapper {
        @AuraEnabled 
        public Boolean esito { get; set; }
        @AuraEnabled 
        public String messaggio { get; set; }
        @AuraEnabled 
        public String numeroContratto { get; set; }
        @AuraEnabled 
        public String indirizzoFornitura { get; set; }
    }

    @AuraEnabled
    public static WrapperAutolettura getWrapperAutolettura() {
        try {
            Set<Id> accountIdSet = new Set<Id>();
            Id currentUserId = UserInfo.getUserId();
            List<Contract> contractList = new List<Contract>();
            User u = [SELECT Id, Profile.Name, ContactId FROM User WHERE Id = :currentUserId];
            WrapperAutolettura w = new WrapperAutolettura();
            List<String> acceptableRecordTypes = new List<String>{
                    'AQP_Privato', 'AQP_PA', 'AQP_Impresa', 'AQP_Condominio'
            };
            if (u.Profile.Name == 'AQP Portale Cliente Profile') {
                w.userAutenticato = true;
                List<AccountContactRelation> accountContactRelationList = [
                        SELECT AccountId
                        FROM AccountContactRelation
                        WHERE ContactId = :u.ContactId
                ];
                List<Account> accountList = new List<Account>();
                for (AccountContactRelation acr : accountContactRelationList) {
                    accountIdSet.add(acr.AccountId);
                }

                System.debug('BP ID : ' + accountIdSet);
                List<Account> accBP = [
                        SELECT Id, Name, AQP_Business_Partner__c, AQP_Ragione_Sociale__c, AQP_Codice_Fiscale__c, AQP_Partita_IVA__c, vlocity_cmt__PremisesId__r.Name, AQP_Nome__c, AQP_Cognome__c, RecordType.DeveloperName
                        FROM Account
                        WHERE Id IN :accountIdSet AND RecordType.DeveloperName IN :acceptableRecordTypes
                ];
                w.mapIdAccToBP = new Map<String, String>();
                w.mapBPToName = new Map<String, String>();
                for (Account a : accBP) {
                    w.mapIdAccToBP.put(a.AQP_Business_Partner__c, a.Id);
                    w.mapBPToName.put(a.AQP_Business_Partner__c, a.Name);
                }
                contractList = [
                        SELECT Id, AQP_Numero_Contratto__c, AQP_CustomerAccount__c, AccountId, Account.AQP_Conto_Contrattuale__c, AQP_CustomerAccount__r.AQP_Business_Partner__c, AQP_CustomerAccount__r.AQP_Codice_Fiscale__c, AQP_CustomerAccount__r.AQP_Partita_IVA__c, AQP_Asset__r.vlocity_cmt__ServicePointId__c, AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__MeterId__r.vlocity_cmt__SerialNumber__c, AQP_Asset__r.vlocity_cmt__ServicePointId__r.AQP_Categoria_Tariffaria__c, AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__InstallationType__c, AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__PremisesId__r.Name
                        FROM Contract
                        WHERE AQP_CustomerAccount__c IN :accountIdSet AND AQP_Stato_Contratto__c != '05'
                ];
                if (!contractList.isEmpty()) {
                    Set<Id> spIdsSet = new Set<Id>();
                    w.mapCtrToAccId = new Map<String, String>();
                    Map<String, String> mapCtrToServicePoint = new Map<String, String>();
                    w.mapCtrToNumContr = new Map<String, String>();
                    w.mapCtrToIndirizzo = new Map<String, String>();

                    for (Contract c : contractList) {
                        spIdsSet.add(c.AQP_Asset__r.vlocity_cmt__ServicePointId__c);
                        mapCtrToServicePoint.put(c.AQP_Asset__r.vlocity_cmt__ServicePointId__c, c.Id);
                        w.mapCtrToAccId.put(c.Id, c.AQP_CustomerAccount__c);
                        w.mapCtrToNumContr.put(c.Id, c.AQP_Numero_Contratto__c);
                        w.mapCtrToIndirizzo.put(
                            c.Id,
                            c.AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__PremisesId__r.Name
                        );
                    }
                    List<vlocity_cmt__InventoryItem__c> listaContatori = [
                            SELECT vlocity_cmt__SerialNumber__c, vlocity_cmt__ServicePointId__c
                            FROM vlocity_cmt__InventoryItem__c
                            WHERE vlocity_cmt__ServicePointId__c IN :spIdsSet AND RecordTypeId = :AQP_Constants.CONTATORE_RT
                            //START 26/11/2025 AM - U52
                            AND vlocity_cmt__Status__c = :AQP_Constants.CONTATORE_STATO_ATTIVO
                            //END 26/11/2025 AM - U52
                    ];
                    w.mapCtrToMatr = new Map<String, String>();
                    for (vlocity_cmt__InventoryItem__c meter : listaContatori) {
                        w.mapCtrToMatr.put(mapCtrToServicePoint.get(meter.vlocity_cmt__ServicePointId__c), meter.vlocity_cmt__SerialNumber__c);
                    }
                }
            } else {
                w.userAutenticato = false;
            }
            return w;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static wrapperEsitoAutolettura callAutoLettura(String codiceBP, String matrCont, Integer lettura, String numeroContratto) {
        wrapperEsitoAutolettura response = new wrapperEsitoAutolettura();

        HttpResponse res;
        Integer statusCode;
        String statusText;
        String resBody;
        String requestJson = null;

        try {
            Datetime now = System.now();
            String formatted = now.format('dd/MM/yyyy HH:mm:ss');

            // Corpo richiesta
            String requestID = String.valueOf(UUID.randomUUID());
            Map<String, Object> reqBody = new Map<String, Object>();
            reqBody.put('requestId', requestID);
            reqBody.put('distributionCompany', Label.AQP_PIVA);
            reqBody.put('requestDate', formatted);
            reqBody.put('ciu', '');
            reqBody.put('clientCode', codiceBP);
            reqBody.put('contractCode', numeroContratto);
            reqBody.put('serialNumberMeter', matrCont);
            reqBody.put('producerCodeMeter', '');
            reqBody.put('readingType', '04');
            reqBody.put('readingDate', formatted);
            reqBody.put('reading', lettura);
            reqBody.put('systemOrigin', 'AQPFacile');
            reqBody.put('acquisitionMode', 'Autolettura');

            List<Map<String, Object>> wrapperList = new List<Map<String, Object>>();
            wrapperList.add(reqBody);
            requestJson = JSON.serialize(wrapperList);

            // Configurazione integrazione
            HttpRequest req = new HttpRequest();
            req.setEndpoint('callout:AQP_MuleSoft/api/acquisizione-autolettura');
            req.setMethod('POST');
            req.setHeader('Content-Type', 'application/json');
            req.setTimeout(60000);
            req.setBody(requestJson);

            Http h = new Http();
            res = h.send(req);

            statusCode = res.getStatusCode();
            statusText = res.getStatus();
            resBody = res.getBody();

            if (statusCode >= 200 && statusCode < 300) {
                    List<Object> parsedList = (List<Object>) JSON.deserializeUntyped(resBody);
                    Map<String, Object> firstItem;
                    firstItem = (Map<String, Object>) parsedList[0];

                    String status = (String) firstItem.get('status');
                    String errorMessage = (String) firstItem.get('errorMessage');
                    String errorCode = (String) firstItem.get('errorCode');
                    response.response = resBody;

                    if (status == 'OK') {
                        response.esito = 'OK';
                        //AQP_ErrorLogUtility.createErrorLog('AQP_PC_AutoLettura_Controller', 'callAutoLettura [RESPONSE_OK]', requestJson, 'OK', '0', 'AQP_Log_RT', JSON.serialize(resBody));
                    } else {
                        response.esito = 'KO';
                        response.messaggio = String.isNotBlank(errorMessage)
                            ? errorMessage
                            : 'Si è verificato un errore durante l\'elaborazione della risposta al servizio autolettura';
                        //AQP_ErrorLogUtility.createErrorLog('AQP_PC_AutoLettura_Controller', 'callAutoLettura [CALLOUT_OK_ESITO_KO]', requestJson, 'OK', '0', 'AQP_Log_RT', JSON.serialize(resBody));

                    }
            }else {
                // Esito HTTP KO
                String errMsg = 'HTTP ' + String.valueOf(statusCode) + ' - ' + statusText;
                response.esito = 'KO';
                response.messaggio = 'Si è verificato un errore';

                /*AQP_ErrorLogUtility.createErrorLog(
                    'AQP_PC_AutoLettura_Controller',
                    'callAutoLettura [RESPONSE_KO]',
                    requestJson,
                    errMsg,
                    '0',
                    'AQP_Log_RT',
                    JSON.serialize(resBody)
                );*/
            }

        } catch (Exception e) {
            // Errore di richiesta / runtime
            response.esito = 'KO';
            response.messaggio = e.getMessage();

            /*AQP_ErrorLogUtility.createErrorLog(
                'AQP_PC_AutoLettura_Controller',
                'callAutoLettura [REQUEST_ERROR]',
                requestJson,
                e.getMessage(),
                String.valueOf(e.getLineNumber()),
                'AQP_Log_RT',
                null
            );*/
        }

        return response;
    }

    @AuraEnabled
    public static UnautenticadLetturaWrapper verificaDatiAutoletturaGuest(String codiceBP, String matricolaContatore) {
        UnautenticadLetturaWrapper result = new UnautenticadLetturaWrapper();
        result.esito = false;

            try {
                List<vlocity_cmt__InventoryItem__c> contatori = [
                    SELECT Id,
                        vlocity_cmt__ServicePointId__c,
                        vlocity_cmt__SerialNumber__c,
                        AQP_Matricola_Contatore_Cliente__c,
                        vlocity_cmt__Status__c
                    FROM vlocity_cmt__InventoryItem__c
                    WHERE vlocity_cmt__Status__c = :AQP_Constants.CONTATORE_STATO_ATTIVO
                    AND (
                            vlocity_cmt__SerialNumber__c = :matricolaContatore
                        OR AQP_Matricola_Contatore_Cliente__c = :matricolaContatore
                    )
                ];

                if (contatori.isEmpty()) {
                    result.messaggio = 'Nessun contatore attivo trovato per la matricola inserita.';
                    return result;
                }
                Set<Id> spIds = new Set<Id>();
                for (vlocity_cmt__InventoryItem__c inv : contatori) {
                    if (inv.vlocity_cmt__ServicePointId__c != null) {
                        spIds.add(inv.vlocity_cmt__ServicePointId__c);
                    }
                }

                if (spIds.isEmpty()) {
                    result.messaggio = 'La matricola inserita non risulta associata ad alcun punto di fornitura.';
                    return result;
                }

                List<Contract> contratti = [
                    SELECT Id,
                        AQP_Numero_Contratto__c,
                        AQP_CustomerAccount__r.AQP_Business_Partner__c,
                        AQP_Asset__r.vlocity_cmt__ServicePointId__c,
                        AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__PremisesId__r.Name
                    FROM Contract
                    WHERE AQP_CustomerAccount__r.AQP_Business_Partner__c = :codiceBP
                    AND AQP_Stato_Contratto__c != '05'
                    AND AQP_Asset__r.vlocity_cmt__ServicePointId__c IN :spIds
                ];

                if (contratti.isEmpty()) {
                    result.messaggio = 'Nessun contratto trovato per il codice cliente e la matricola inseriti.';
                    return result;
                }

                Contract c = contratti[0];
                
                result.esito = true;
                result.numeroContratto = c.AQP_Numero_Contratto__c;
                result.indirizzoFornitura =
                    c.AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__PremisesId__r.Name;
                result.messaggio = 'Dati validati correttamente.';

                return result;

            } catch (Exception e) {
                result.esito = false;
                result.messaggio = 'Errore durante la verifica dei dati: ' + e.getMessage();
                return result;
            }
        }


}