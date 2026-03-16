/**
 * Created by A.Musto on 03/07/2023.
 */

public without sharing class AQP_BloccoSbloccoSAP {
    /**
     * BLOCCO - SBLOCCO FATTURA
     */

    public static List<AQP_Log__c> logList = new List<AQP_Log__c>();

    public AQP_BloccoSbloccoSAP() {
        logList = new List<AQP_Log__c>();
    }

    public static AQP_Log__c setLog(String nomeClasse, String nomeMetodo, String variabiliIngresso, String causaErrore, String lineaErrore, String recordTypeDevName) {
        AQP_Log__c catchError = new AQP_Log__c();
        catchError.className__c = nomeClasse;
        catchError.methodName__c = nomeMetodo;
        catchError.payload__c = variabiliIngresso;
        catchError.cause__c = causaErrore;
        catchError.line__c = lineaErrore;
        catchError.RecordTypeId = Schema.SObjectType.AQP_Log__c.getRecordTypeInfosByDeveloperName().get(recordTypeDevName).getRecordTypeId();
        catchError.response__c = '****Errore: ' + causaErrore + ' ****alla linea**** ' + lineaErrore + ' **** nel Metodo **** ' + nomeMetodo + ' **** della classe **** ' + nomeClasse;

        return catchError;
    }

    public static String bloccoFatturazione(String objType, String processCode, String motivoBlocco, String numFattura) {
        /**
        -	objType:         Tipo dell'oggetto di blocco
        -	processCode:    Codice processo (ad es. sollecito, pagamento)
        -	motivoBlocco:   Motivo del blocco
        -   numFattura:     Numero doc. Ufficiale
        */

        AQP_Integrazioni__c integrazione = AQP_Integrazioni__c.getValues('AQP_bloccoSbloccoFatt');
        String endpointCS = integrazione.AQP_Path__c;
        String clientId = integrazione.AQP_Client_Id__c;
        String clientSecret = integrazione.AQP_Client_Secret__c;
        String methodReq = integrazione.AQP_Method__c;

        Http h = new Http();
        HttpRequest req = new HttpRequest();

        //String endpoint = 'https://4d147013-49ac-442a-8028-885408900592.mock.pstmn.io/lockFattura';
        String endpoint = endpointCS + '/api/Z_BAPI_BS_FATT_MOI';
        req.setEndpoint(endpoint);

        req.setHeader('Content-Type', 'application/json');
        req.setHeader('client_id', clientId);
        req.setHeader('client_secret', clientSecret);
        req.setMethod(methodReq);
        req.setTimeout(60000);
        System.debug('Endpoint: ' + req.getEndpoint());

        //Creo la Request Body
        bsFatturaBody bsReq = new bsFatturaBody();
        bsReq.LOTYP = objType;
        bsReq.LOCKR = motivoBlocco;
        bsReq.PROID = processCode;
        bsReq.FLAG_BS = 'B';
        bsReq.FATTURA = numFattura;

        req.setBody(JSON.serialize(bsReq));
        System.debug('Request: ' + req.getBody());

        HttpResponse res = h.send(req);
        System.debug(res.getStatusCode());
        System.debug(res.getStatus());
        System.debug(res.getBody());

        if (res.getStatusCode() >= 200 && res.getStatusCode() <= 299) {
            System.debug('OK Result: ' + res.getBody());
            String bodyResp = res.getBody().replace('"System "', '"System_resp"').replace('"NUMBER"', '"NUMBER_resp"');
            bsFatturaResponse bsResponse = (bsFatturaResponse) JSON.deserialize(bodyResp, bsFatturaResponse.class);
            System.debug(bsResponse);
            if (bsResponse.ESITO == 'N') {
                System.debug('KO Result: ' + res.getBody());
                /*Id jobID = System.enqueueJob(new AQP_LogQueueable('AQP_BloccoSbloccoSAP', 'bloccoFatturazione', JSON.serialize(bsReq), res.getBody(), String.valueOf(res.getStatusCode()), 'AQP_Integration_Log'));*/
                logList.add(setLog('AQP_BloccoSbloccoSAP', 'bloccoFatturazione', JSON.serialize(bsReq), res.getBody(), String.valueOf(res.getStatusCode()), 'AQP_Integration_Log'));
                return 'Error#*#Esito di integrazione "NO", riprovare!\nSe l\'errore persiste contattare un amministratore';
            }
            if (bsResponse.MESSAGES != null && bsResponse.MESSAGES != null && bsResponse.MESSAGES.size() > 0 && bsResponse.MESSAGES[0].TYPE == 'E') {
                System.debug('KO Result: ' + res.getBody());
                /*Id jobID = System.enqueueJob(new AQP_LogQueueable('AQP_BloccoSbloccoSAP', 'bloccoFatturazione', JSON.serialize(bsReq), res.getBody(), String.valueOf(res.getStatusCode()), 'AQP_Integration_Log'));*/
                logList.add(setLog('AQP_BloccoSbloccoSAP', 'bloccoFatturazione', JSON.serialize(bsReq), res.getBody(), String.valueOf(res.getStatusCode()), 'AQP_Integration_Log'));
                return 'Error#*#Errore del sistema di Blocco Fatturazione: ' + bsResponse.MESSAGES[0].MESSAGE;
            }
            return bsResponse.ESITO;
        } else {
            System.debug('KO Result: ' + res.getBody());
            /*Id jobID = System.enqueueJob(new AQP_LogQueueable('AQP_BloccoSbloccoSAP','bloccoFatturazione',JSON.serialize(bsReq),res.getBody(),String.valueOf(res.getStatusCode()),'AQP_Integration_Log'));*/
            logList.add(setLog('AQP_BloccoSbloccoSAP', 'bloccoFatturazione', JSON.serialize(bsReq), res.getBody(), String.valueOf(res.getStatusCode()), 'AQP_Integration_Log'));
            return 'Error#*#Errore di comunicazione con stato: ' + res.getStatusCode() + ' - ' + res.getStatus();
        }
    }

    public static String sbloccoFatturazione(String objType, String processCode, String motivoBlocco, String numFattura) {
        /**
        -	objType:         Tipo dell'oggetto di sblocco
        -	processCode:    Codice processo (ad es. sollecito, pagamento)
        -   numFattura:     Numero doc. Ufficiale
        */

        AQP_Integrazioni__c integrazione = AQP_Integrazioni__c.getValues('AQP_bloccoSbloccoFatt');
        String endpointCS = integrazione.AQP_Path__c;
        String clientId = integrazione.AQP_Client_Id__c;
        String clientSecret = integrazione.AQP_Client_Secret__c;
        String methodReq = integrazione.AQP_Method__c;

        Http h = new Http();
        HttpRequest req = new HttpRequest();

        //String endpoint = 'https://4d147013-49ac-442a-8028-885408900592.mock.pstmn.io/unlockFattura';
        String endpoint = endpointCS + '/api/Z_BAPI_BS_FATT_MOI';
        req.setEndpoint(endpoint);

        req.setHeader('Content-Type', 'application/json');
        req.setHeader('client_id', clientId);
        req.setHeader('client_secret', clientSecret);
        req.setMethod(methodReq);
        req.setTimeout(60000);
        System.debug('Endpoint: ' + req.getEndpoint());

        //Creo la Request Body
        bsFatturaBody bsReq = new bsFatturaBody();
        bsReq.LOTYP = objType;
        bsReq.PROID = processCode;
        bsReq.FLAG_BS = 'S';
        bsReq.FATTURA = numFattura;
        bsReq.LOCKR = motivoBlocco;

        req.setBody(JSON.serialize(bsReq));
        System.debug('Request: ' + req.getBody());

        HttpResponse res = h.send(req);
        System.debug(res.getStatusCode());
        System.debug(res.getStatus());
        System.debug(res.getBody());

        if (res.getStatusCode() >= 200 && res.getStatusCode() <= 299) {
            System.debug('OK Result: ' + res.getBody());
            String bodyResp = res.getBody().replace('"System "', '"System_resp"').replace('"NUMBER"', '"NUMBER_resp"');
            bsFatturaResponse bsResponse = (bsFatturaResponse) JSON.deserialize(bodyResp, bsFatturaResponse.class);
            System.debug(bsResponse);
            if (bsResponse.ESITO == 'N') {
                System.debug('KO Result: ' + res.getBody());
                /*Id jobID = System.enqueueJob(new AQP_LogQueueable('AQP_BloccoSbloccoSAP', 'sbloccoFatturazione', JSON.serialize(bsReq), res.getBody(), String.valueOf(res.getStatusCode()), 'AQP_Integration_Log'));*/
                logList.add(setLog('AQP_BloccoSbloccoSAP', 'sbloccoFatturazione', JSON.serialize(bsReq), res.getBody(), String.valueOf(res.getStatusCode()), 'AQP_Integration_Log'));
                return 'Error#*#Esito di integrazione "NO", riprovare!\nSe l\'errore persiste contattare un amministratore';
            }
            if (bsResponse.MESSAGES != null && bsResponse.MESSAGES.size() > 0 && bsResponse.MESSAGES[0].TYPE == 'E') {
                System.debug('KO Result: ' + res.getBody());
                /*Id jobID = System.enqueueJob(new AQP_LogQueueable('AQP_BloccoSbloccoSAP', 'sbloccoFatturazione', JSON.serialize(bsReq), res.getBody(), String.valueOf(res.getStatusCode()), 'AQP_Integration_Log'));*/
                logList.add(setLog('AQP_BloccoSbloccoSAP', 'sbloccoFatturazione', JSON.serialize(bsReq), res.getBody(), String.valueOf(res.getStatusCode()), 'AQP_Integration_Log'));
                return 'Error#*#Errore del sistema di Sblocco Fatturazione: ' + bsResponse.MESSAGES[0].MESSAGE;
            }
            return bsResponse.ESITO;
        } else {
            System.debug('KO Result: ' + res.getBody());
            /*Id jobID = System.enqueueJob(new AQP_LogQueueable('AQP_BloccoSbloccoSAP','sbloccoFatturazione',JSON.serialize(bsReq),res.getBody(),String.valueOf(res.getStatusCode()),'AQP_Integration_Log'));*/
            logList.add(setLog('AQP_BloccoSbloccoSAP', 'sbloccoFatturazione', JSON.serialize(bsReq), res.getBody(), String.valueOf(res.getStatusCode()), 'AQP_Integration_Log'));
            return 'Error#*#Errore di comunicazione con stato: ' + res.getStatusCode() + ' - ' + res.getStatus();
        }
    }

    public class bsFatturaBody {
        public String LOCKR;
        public String FLAG_BS;
        public String PROID;
        public String LOTYP;
        public String FATTURA;
    }

    public class bsFatturaResponse {
        public String DOCUMENTOFATTURA;
        public String ESITO;
        public List<bsFatturaRespMESSAGES> MESSAGES;
    }

    public class bsFatturaRespMESSAGES {
        String TYPE;
        String ID;
        String MESSAGE;
        String LOG_NO;
        String LOG_MSG_NO;
        String Message_V1;
        String Message_V2;
        String Message_V3;
        String Message_V4;
        String PARAMETER;
        String ROW;
        String Field;
        String System_resp;
        String NUMBER_resp;
    }

    /**
     * BLOCCO - SBLOCCO CONTO CONTRATTUALE (CA)
     */

    public static String bloccoContoContrattuale(String objType, String processCode, String motivoBlocco, String contoContrattuale) {
        /**
         -	objType:            Tipo dell'oggetto di blocco
         -	processCode:        Codice processo (ad es. sollecito, pagamento)
         -	motivoBlocco:       Motivo del blocco
         -  contoContrattuale:  Numero conto contrattuale
         */

        AQP_Integrazioni__c integrazione = AQP_Integrazioni__c.getValues('AQP_bloccoSbloccoFatt');
        String endpointCS = integrazione.AQP_Path__c;
        String clientId = integrazione.AQP_Client_Id__c;
        String clientSecret = integrazione.AQP_Client_Secret__c;
        String methodReq = integrazione.AQP_Method__c;

        Http h = new Http();
        HttpRequest req = new HttpRequest();

        //String endpoint = 'https://4d147013-49ac-442a-8028-885408900592.mock.pstmn.io/lockCA';
        String endpoint = endpointCS + '/api/Z_BAPI_BS_FATT_MOI';
        req.setEndpoint(endpoint);

        req.setHeader('Content-Type', 'application/json');
        req.setHeader('client_id', clientId);
        req.setHeader('client_secret', clientSecret);
        req.setMethod(methodReq);
        req.setTimeout(60000);
        System.debug('Endpoint: ' + req.getEndpoint());

        //Creo la Request Body
        bsContoContrattualeBody bsReq = new bsContoContrattualeBody();
        bsReq.LOTYP = objType;
        bsReq.LOCKR = motivoBlocco;
        bsReq.PROID = processCode;
        bsReq.FLAG_BS = 'B';
        bsReq.ACCOUNT = contoContrattuale;

        req.setBody(JSON.serialize(bsReq));
        System.debug('Request: ' + req.getBody());

        HttpResponse res = h.send(req);
        System.debug(res.getStatusCode());
        System.debug(res.getStatus());
        System.debug(res.getBody());

        if (res.getStatusCode() >= 200 && res.getStatusCode() <= 299) {
            System.debug('OK Result: ' + res.getBody());
            String bodyResp = res.getBody().replace('"System "', '"System_resp"').replace('"NUMBER"', '"NUMBER_resp"');
            bsContoContrattualeResponse bsResponse = (bsContoContrattualeResponse) JSON.deserialize(bodyResp, bsContoContrattualeResponse.class);
            System.debug(bsResponse);
            if (bsResponse.ESITO == 'N') {
                System.debug('KO Result: ' + res.getBody());
                /*Id jobID = System.enqueueJob(new AQP_LogQueueable('AQP_BloccoSbloccoSAP', 'bloccoContoContrattuale', JSON.serialize(bsReq), res.getBody(), String.valueOf(res.getStatusCode()), 'AQP_Integration_Log'));*/
                logList.add(setLog('AQP_BloccoSbloccoSAP', 'bloccoContoContrattuale', JSON.serialize(bsReq), res.getBody(), String.valueOf(res.getStatusCode()), 'AQP_Integration_Log'));
                return 'Error#*#Esito di integrazione "NO", riprovare!\nSe l\'errore persiste contattare un amministratore';
            }
            if (bsResponse.MESSAGES != null && bsResponse.MESSAGES.size() > 0 && bsResponse.MESSAGES[0].TYPE == 'E') {
                System.debug('KO Result: ' + res.getBody());
                /*Id jobID = System.enqueueJob(new AQP_LogQueueable('AQP_BloccoSbloccoSAP', 'bloccoContoContrattuale', JSON.serialize(bsReq), res.getBody(), String.valueOf(res.getStatusCode()), 'AQP_Integration_Log'));*/
                logList.add(setLog('AQP_BloccoSbloccoSAP', 'bloccoContoContrattuale', JSON.serialize(bsReq), res.getBody(), String.valueOf(res.getStatusCode()), 'AQP_Integration_Log'));
                return 'Error#*#Errore del sistema di Blocco Conto Contrattuale: ' + bsResponse.MESSAGES[0].MESSAGE;
            }
            return bsResponse.ESITO;
        } else {
            System.debug('KO Result: ' + res.getBody());
            /*Id jobID = System.enqueueJob(new AQP_LogQueueable('AQP_BloccoSbloccoSAP', 'bloccoContoContrattuale', JSON.serialize(bsReq), res.getBody(), String.valueOf(res.getStatusCode()), 'AQP_Integration_Log'));*/
            logList.add(setLog('AQP_BloccoSbloccoSAP', 'bloccoContoContrattuale', JSON.serialize(bsReq), res.getBody(), String.valueOf(res.getStatusCode()), 'AQP_Integration_Log'));
            return 'Error#*#Errore di comunicazione con stato: ' + res.getStatusCode() + ' - ' + res.getStatus();
        }
    }

    public static String sbloccoContoContrattuale(String objType, String processCode, String motivoBlocco, String contoContrattuale) {
        /**
         -	objType:            Tipo dell'oggetto di blocco
         -	processCode:        Codice processo (ad es. sollecito, pagamento)
         -  contoContrattuale:  Numero conto contrattuale
         */

        AQP_Integrazioni__c integrazione = AQP_Integrazioni__c.getValues('AQP_bloccoSbloccoFatt');
        String endpointCS = integrazione.AQP_Path__c;
        String clientId = integrazione.AQP_Client_Id__c;
        String clientSecret = integrazione.AQP_Client_Secret__c;
        String methodReq = integrazione.AQP_Method__c;

        Http h = new Http();
        HttpRequest req = new HttpRequest();

        //String endpoint = 'https://4d147013-49ac-442a-8028-885408900592.mock.pstmn.io/unlockCA';
        String endpoint = endpointCS + '/api/Z_BAPI_BS_FATT_MOI';
        req.setEndpoint(endpoint);

        req.setHeader('Content-Type', 'application/json');
        req.setHeader('client_id', clientId);
        req.setHeader('client_secret', clientSecret);
        req.setMethod(methodReq);
        req.setTimeout(60000);
        System.debug('Endpoint: ' + req.getEndpoint());

        //Creo la Request Body
        bsContoContrattualeBody bsReq = new bsContoContrattualeBody();
        bsReq.LOTYP = objType;
        bsReq.PROID = processCode;
        bsReq.FLAG_BS = 'S';
        bsReq.ACCOUNT = contoContrattuale;
        bsReq.LOCKR = motivoBlocco;

        req.setBody(JSON.serialize(bsReq));
        System.debug('Request: ' + req.getBody());

        HttpResponse res = h.send(req);
        System.debug(res.getStatusCode());
        System.debug(res.getStatus());
        System.debug(res.getBody());

        if (res.getStatusCode() >= 200 && res.getStatusCode() <= 299) {
            System.debug('OK Result: ' + res.getBody());
            String bodyResp = res.getBody().replace('"System "', '"System_resp"').replace('"NUMBER"', '"NUMBER_resp"');
            bsContoContrattualeResponse bsResponse = (bsContoContrattualeResponse) JSON.deserialize(bodyResp, bsContoContrattualeResponse.class);
            System.debug(bsResponse);
            if (bsResponse.ESITO == 'N') {
                System.debug('KO Result: ' + res.getBody());
                /*Id jobID = System.enqueueJob(new AQP_LogQueueable('AQP_BloccoSbloccoSAP', 'sbloccoContoContrattuale', JSON.serialize(bsReq), res.getBody(), String.valueOf(res.getStatusCode()), 'AQP_Integration_Log'));*/
                logList.add(setLog('AQP_BloccoSbloccoSAP', 'sbloccoContoContrattuale', JSON.serialize(bsReq), res.getBody(), String.valueOf(res.getStatusCode()), 'AQP_Integration_Log'));
                return 'Error#*#Esito di integrazione "NO", riprovare!\nSe l\'errore persiste contattare un amministratore';
            }
            if (bsResponse.MESSAGES != null && bsResponse.MESSAGES.size() > 0 && bsResponse.MESSAGES[0].TYPE == 'E') {
                System.debug('KO Result: ' + res.getBody());
                /*Id jobID = System.enqueueJob(new AQP_LogQueueable('AQP_BloccoSbloccoSAP', 'sbloccoContoContrattuale', JSON.serialize(bsReq), res.getBody(), String.valueOf(res.getStatusCode()), 'AQP_Integration_Log'));*/
                logList.add(setLog('AQP_BloccoSbloccoSAP', 'sbloccoContoContrattuale', JSON.serialize(bsReq), res.getBody(), String.valueOf(res.getStatusCode()), 'AQP_Integration_Log'));
                return 'Error#*#Errore del sistema di Sblocco Conto Contrattuale: ' + bsResponse.MESSAGES[0].MESSAGE;
            }
            return bsResponse.ESITO;
        } else {
            System.debug('KO Result: ' + res.getBody());
            /*Id jobID = System.enqueueJob(new AQP_LogQueueable('AQP_BloccoSbloccoSAP', 'sbloccoContoContrattuale', JSON.serialize(bsReq), res.getBody(), String.valueOf(res.getStatusCode()), 'AQP_Integration_Log'));*/
            logList.add(setLog('AQP_BloccoSbloccoSAP', 'sbloccoContoContrattuale', JSON.serialize(bsReq), res.getBody(), String.valueOf(res.getStatusCode()), 'AQP_Integration_Log'));
            return 'Error#*#Errore di comunicazione con stato: ' + res.getStatusCode() + ' - ' + res.getStatus();
        }
    }

    public class bsContoContrattualeBody {
        public String LOCKR;
        public String FLAG_BS;
        public String PROID;
        public String LOTYP;
        public String ACCOUNT;
    }

    public class bsContoContrattualeResponse {
        public String CONTRACTACCOUNT;
        public String ESITO;
        public List<bsContoContrattualeRespMESSAGES> MESSAGES;
    }

    public class bsContoContrattualeRespMESSAGES {
        String TYPE;
        String ID;
        String MESSAGE;
        String LOG_NO;
        String LOG_MSG_NO;
        String Message_V1;
        String Message_V2;
        String Message_V3;
        String Message_V4;
        String PARAMETER;
        String ROW;
        String Field;
        String System_resp;
        String NUMBER_resp;
    }

    /**
     * BLOCCO - SBLOCCO CONTRATTO
     */

    public static String bloccoContratto(String contratto, String motivoBlocco) {
        /**
         * contratto = CHAR 10
         * motivoBlocco = CHAR 2 -> Codice di motivazione del blocco
         */

        AQP_Integrazioni__c integrazione = AQP_Integrazioni__c.getValues('AQP_bloccoSbloccoContratto');
        String endpointCS = integrazione.AQP_Path__c;
        String clientId = integrazione.AQP_Client_Id__c;
        String clientSecret = integrazione.AQP_Client_Secret__c;
        String methodReq = integrazione.AQP_Method__c;

        Http h = new Http();
        HttpRequest req = new HttpRequest();

        //String endpoint = 'https://4d147013-49ac-442a-8028-885408900592.mock.pstmn.io/lockContract';
        String endpoint = endpointCS + '/api/Z_BAPI_BS_CONTR_FATT';
        req.setEndpoint(endpoint);

        req.setHeader('Content-Type', 'application/json');
        req.setHeader('client_id', clientId);
        req.setHeader('client_secret', clientSecret);
        req.setMethod(methodReq);
        req.setTimeout(60000);
        System.debug('Endpoint: ' + req.getEndpoint());

        //Creo la Request Body
        bsContrattoBody bsReq = new bsContrattoBody();
        bsReq.VERTRAG = contratto;
        bsReq.FLAG_BS = 'B';
        bsReq.ABRSPERR = motivoBlocco;

        req.setBody(JSON.serialize(bsReq));
        System.debug('Request: ' + req.getBody());

        HttpResponse res = h.send(req);
        System.debug(res.getStatusCode());
        System.debug(res.getStatus());
        System.debug(res.getBody());

        if (res.getStatusCode() >= 200 && res.getStatusCode() <= 299) {
            System.debug('OK Result: ' + res.getBody());
            String bodyResp = res.getBody().replace('"System "', '"System_resp"').replace('"NUMBER"', '"NUMBER_resp"');
            bsContrattoResponse bsResponse = (bsContrattoResponse) JSON.deserialize(bodyResp, bsContrattoResponse.class);
            System.debug(bsResponse);
            if (bsResponse.ESITO == 'N') {
                System.debug('KO Result: ' + res.getBody());
                /*Id jobID = System.enqueueJob(new AQP_LogQueueable('AQP_BloccoSbloccoSAP', 'bloccoContratto', JSON.serialize(bsReq), res.getBody(), String.valueOf(res.getStatusCode()), 'AQP_Integration_Log'));*/
                logList.add(setLog('AQP_BloccoSbloccoSAP', 'bloccoContratto', JSON.serialize(bsReq), res.getBody(), String.valueOf(res.getStatusCode()), 'AQP_Integration_Log'));
                return 'Error#*#Esito di integrazione "NO", riprovare!\nSe l\'errore persiste contattare un amministratore';
            }
            if (bsResponse.MESSAGES != null && bsResponse.MESSAGES.size() > 0 && bsResponse.MESSAGES[0].TYPE == 'E') {
                System.debug('KO Result: ' + res.getBody());
                /*Id jobID = System.enqueueJob(new AQP_LogQueueable('AQP_BloccoSbloccoSAP', 'bloccoContratto', JSON.serialize(bsReq), res.getBody(), String.valueOf(res.getStatusCode()), 'AQP_Integration_Log'));*/
                logList.add(setLog('AQP_BloccoSbloccoSAP', 'bloccoContratto', JSON.serialize(bsReq), res.getBody(), String.valueOf(res.getStatusCode()), 'AQP_Integration_Log'));
                return 'Error#*#Errore del sistema di Blocco Contratto: ' + bsResponse.MESSAGES[0].MESSAGE;
            }
            return bsResponse.ESITO;
        } else {
            System.debug('KO Result: ' + res.getBody());
            /*Id jobID = System.enqueueJob(new AQP_LogQueueable('AQP_BloccoSbloccoSAP','bloccoContratto',JSON.serialize(bsReq),res.getBody(),String.valueOf(res.getStatusCode()),'AQP_Integration_Log'));*/
            logList.add(setLog('AQP_BloccoSbloccoSAP', 'bloccoContratto', JSON.serialize(bsReq), res.getBody(), String.valueOf(res.getStatusCode()), 'AQP_Integration_Log'));
            return 'Error#*#Errore di comunicazione con stato: ' + res.getStatusCode() + ' - ' + res.getStatus();
        }
    }

    public static String sbloccoContratto(String contratto, String motivoBlocco) {
        /**
         * contratto = CHAR 10
         */

        AQP_Integrazioni__c integrazione = AQP_Integrazioni__c.getValues('AQP_bloccoSbloccoContratto');
        String endpointCS = integrazione.AQP_Path__c;
        String clientId = integrazione.AQP_Client_Id__c;
        String clientSecret = integrazione.AQP_Client_Secret__c;
        String methodReq = integrazione.AQP_Method__c;

        Http h = new Http();
        HttpRequest req = new HttpRequest();

        //String endpoint = 'https://4d147013-49ac-442a-8028-885408900592.mock.pstmn.io/unlockContract';
        String endpoint = endpointCS + '/api/Z_BAPI_BS_CONTR_FATT';
        req.setEndpoint(endpoint);

        req.setHeader('Content-Type', 'application/json');
        req.setHeader('client_id', clientId);
        req.setHeader('client_secret', clientSecret);
        req.setMethod(methodReq);
        req.setTimeout(60000);
        System.debug('Endpoint: ' + req.getEndpoint());

        //Creo la Request Body
        bsContrattoBody bsReq = new bsContrattoBody();
        bsReq.VERTRAG = contratto;
        bsReq.FLAG_BS = 'S';
        bsReq.ABRSPERR = motivoBlocco;

        req.setBody(JSON.serialize(bsReq));
        System.debug('Request: ' + req.getBody());

        HttpResponse res = h.send(req);
        System.debug(res.getStatusCode());
        System.debug(res.getStatus());
        System.debug(res.getBody());

        if (res.getStatusCode() >= 200 && res.getStatusCode() <= 299) {
            System.debug('OK Result: ' + res.getBody());
            String bodyResp = res.getBody().replace('"System "', '"System_resp"').replace('"NUMBER"', '"NUMBER_resp"');
            bsContrattoResponse bsResponse = (bsContrattoResponse) JSON.deserialize(bodyResp, bsContrattoResponse.class);
            System.debug(bsResponse);
            if (bsResponse.ESITO == 'N') {
                System.debug('KO Result: ' + res.getBody());
                /*Id jobID = System.enqueueJob(new AQP_LogQueueable('AQP_BloccoSbloccoSAP', 'sbloccoContratto', JSON.serialize(bsReq), res.getBody(), String.valueOf(res.getStatusCode()), 'AQP_Integration_Log'));*/
                logList.add(setLog('AQP_BloccoSbloccoSAP', 'sbloccoContratto', JSON.serialize(bsReq), res.getBody(), String.valueOf(res.getStatusCode()), 'AQP_Integration_Log'));
                return 'Error#*#Esito di integrazione "NO", riprovare!\nSe l\'errore persiste contattare un amministratore';
            }
            if (bsResponse.MESSAGES != null && bsResponse.MESSAGES.size() > 0 && bsResponse.MESSAGES[0].TYPE == 'E') {
                System.debug('KO Result: ' + res.getBody());
                /*Id jobID = System.enqueueJob(new AQP_LogQueueable('AQP_BloccoSbloccoSAP', 'sbloccoContratto', JSON.serialize(bsReq), res.getBody(), String.valueOf(res.getStatusCode()), 'AQP_Integration_Log'));*/
                logList.add(setLog('AQP_BloccoSbloccoSAP', 'sbloccoContratto', JSON.serialize(bsReq), res.getBody(), String.valueOf(res.getStatusCode()), 'AQP_Integration_Log'));
                return 'Error#*#Errore del sistema di Sblocco Contratto: ' + bsResponse.MESSAGES[0].MESSAGE;
            }
            return bsResponse.ESITO;
        } else {
            System.debug('KO Result: ' + res.getBody());
            /*Id jobID = System.enqueueJob(new AQP_LogQueueable('AQP_BloccoSbloccoSAP','sbloccoContratto',JSON.serialize(bsReq),res.getBody(),String.valueOf(res.getStatusCode()),'AQP_Integration_Log'));*/
            logList.add(setLog('AQP_BloccoSbloccoSAP', 'sbloccoContratto', JSON.serialize(bsReq), res.getBody(), String.valueOf(res.getStatusCode()), 'AQP_Integration_Log'));
            return 'Error#*#Errore di comunicazione con stato: ' + res.getStatusCode() + ' - ' + res.getStatus();
        }
    }

    public class bsContrattoBody {
        public String VERTRAG;
        public String FLAG_BS;
        public String ABRSPERR;
    }

    public class bsContrattoResponse {
        public String Contratto;
        public String ESITO;
        public List<bsContrattoRespMESSAGES> MESSAGES;
    }

    public class bsContrattoRespMESSAGES {
        String TYPE;
        String ID;
        String MESSAGE;
        String LOG_NO;
        String LOG_MSG_NO;
        String Message_V1;
        String Message_V2;
        String Message_V3;
        String Message_V4;
        String PARAMETER;
        String ROW;
        String Field;
        String System_resp;
        String NUMBER_resp;
    }

    /**
     * Blocco/Sblocco Object Record
     */
    public static void setLockUnlockOnRecordObject(String jsonString, Type sObjectObjType) {
        SObject sobj = (SObject) JSON.deserialize(jsonString, sObjectObjType);

        try {
            update sobj;
        } catch (Exception e) {
            System.debug('##Error setBlockedOnRecordObject => ' + e.getMessage());
            Id jobID = System.enqueueJob(new AQP_LogQueueable('AQP_BloccoSbloccoSAP', 'setBlockedOnRecordObject', 'jsonString => ' + jsonString + '; sObjectObjType => ' + String.valueOf(sObjectObjType), e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Integration_Log'));
        }
    }

    public static void sendEmailKO(String recordNumber, String userEmail, String blockType, String objBlock, String caseNumber) {
        List<String> emailList = new List<String>();

        if (String.isBlank(userEmail)) {
            return;
        }

        if (userEmail.contains('###')) {
            emailList.addAll(userEmail.split('###'));
        } else {
            emailList.add(userEmail);
        }

        System.debug('Mail List : ' + emailList);

        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setToAddresses(emailList);
        String orgWideEmailAddressId = [SELECT Id, DisplayName FROM OrgWideEmailAddress WHERE DisplayName = 'aqp.it' LIMIT 1]?.Id;
        mail.setOrgWideEmailAddressId(orgWideEmailAddressId);
        mail.setSubject('Errore ' + blockType + '-' + objBlock + ': ' + recordNumber);

        mail.setHtmlBody('Per il Case: ' + caseNumber + ' L\'operazione di ' + blockType + ' per il seguente record di ' + objBlock + ': "' + recordNumber + '" è fallito!');

        //Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{ mail });

        System.debug('Email inviata : ' + mail);
    }

    @Future(Callout=true)
    public static void bsAsyncCallOutSAP(String processCode, String objType, String motivoBlocco, String nomeMetodo, String recordNumber, String recordId, String emailAddress, String caseNumber) {
        Datetime start = System.now();
        System.debug('##Dentro asyncCallOutSAP => ' + start);

        while (System.now() < start.addSeconds(10)) {
            //SLEEP Function
        }
        String response = '';

        switch on nomeMetodo {
            when 'bloccoContratto' {
                response = AQP_BloccoSbloccoSAP.bloccoContratto(recordNumber, motivoBlocco);

                if (!response.contains('Error#*#')) {
                    String jsonBody = '{"Id":"' + recordId + '","AQP_bloccato__c":true}';
                    Id jobID = System.enqueueJob(new AQP_BloccoSbloccoQueueable(jsonBody, Contract.class, false));
                } else {
                    sendEmailKO(recordNumber, emailAddress, 'Blocco', 'Contratto', caseNumber);
                }
            }
            when 'sbloccoContratto' {
                response = AQP_BloccoSbloccoSAP.sbloccoContratto(recordNumber, motivoBlocco);

                if (!response.contains('Error#*#')) {
                    String jsonBody = '{"Id":"' + recordId + '","AQP_bloccato__c":false}';
                    Id jobID = System.enqueueJob(new AQP_BloccoSbloccoQueueable(jsonBody, Contract.class, false));
                } else {
                    sendEmailKO(recordNumber, emailAddress, 'Sblocco', 'Contratto', caseNumber);
                }
            }
            when 'bloccoContoContrattuale' {
                response = AQP_BloccoSbloccoSAP.bloccoContoContrattuale(objType, processCode, motivoBlocco, recordNumber);

                if (!response.contains('Error#*#')) {
                    String jsonBody = '{"Id":"' + recordId + '","AQP_bloccato__c":true}';
                    Id jobID = System.enqueueJob(new AQP_BloccoSbloccoQueueable(jsonBody, Account.class, false));
                } else {
                    sendEmailKO(recordNumber, emailAddress, 'Blocco', 'Conto Contrattuale', caseNumber);
                }
            }
            when 'sbloccoContoContrattuale' {
                response = AQP_BloccoSbloccoSAP.sbloccoContoContrattuale(objType, processCode, motivoBlocco, recordNumber);

                if (!response.contains('Error#*#')) {
                    String jsonBody = '{"Id":"' + recordId + '","AQP_bloccato__c":false}';
                    Id jobID = System.enqueueJob(new AQP_BloccoSbloccoQueueable(jsonBody, Account.class, false));
                } else {
                    sendEmailKO(recordNumber, emailAddress, 'Sblocco', 'Conto Contrattuale', caseNumber);
                }
            }
            when 'bloccoFatturazione' {
                //List<String> numFattList = (List<String>) JSON.deserialize(recordNumber, List<String>.class);
                List<Fattura__c> fattToUpdate = (List<Fattura__c>) JSON.deserialize(recordId, List<Fattura__c>.class);
                List<Fattura__c> fattToUpdateList = new List<Fattura__c>();

                if (fattToUpdate == null) {
                    fattToUpdate = new List<Fattura__c>();
                }

                for (Fattura__c f : fattToUpdate) {
                    if (String.isBlank(f.AQP_Numero_Fattura__c)) {
                        continue;
                    }
                    response = AQP_BloccoSbloccoSAP.bloccoFatturazione(objType, processCode, motivoBlocco, f.AQP_Numero_Fattura__c);
                    if (!response.contains('Error#*#')) {
                        fattToUpdateList.add(new Fattura__c(Id = f.Id, AQP_bloccato__c = true));
                    } else {
                        sendEmailKO(f.AQP_Numero_Fattura__c, emailAddress, 'Blocco', 'Fattura', caseNumber);
                    }
                }
                String jsonBody = JSON.serialize(fattToUpdateList);
                Id jobID = System.enqueueJob(new AQP_BloccoSbloccoQueueable(jsonBody, List<Fattura__c>.class, true));
            }
            when 'sbloccoFatturazione' {
                //List<String> numFattList = (List<String>) JSON.deserialize(recordNumber, List<String>.class);
                /*response = AQP_BloccoSbloccoSAP.sbloccoFatturazione(objType, processCode, recordNumber);

                if (!response.contains('Error#*#')) {
                    String jsonBody = recordId;
                    Id jobID = System.enqueueJob(new AQP_BloccoSbloccoQueueable(jsonBody, List<Fattura__c>.class, true));
                }else{
                    sendEmailKO(recordNumber,emailAddress,'Sblocco','Fattura',caseNumber);
                }*/
                List<Fattura__c> fattToUpdate = (List<Fattura__c>) JSON.deserialize(recordId, List<Fattura__c>.class);
                List<Fattura__c> fattToUpdateList = new List<Fattura__c>();
                if (fattToUpdate == null) {
                    fattToUpdate = new List<Fattura__c>();
                }
                for (Fattura__c f : fattToUpdate) {
                    if (String.isBlank(f.AQP_Numero_Fattura__c)) {
                        continue;
                    }
                    response = AQP_BloccoSbloccoSAP.sbloccoFatturazione(objType, processCode, motivoBlocco, f.AQP_Numero_Fattura__c);
                    if (!response.contains('Error#*#')) {
                        fattToUpdateList.add(new Fattura__c(Id = f.Id, AQP_bloccato__c = false));
                    } else {
                        sendEmailKO(f.AQP_Numero_Fattura__c, emailAddress, 'Sblocco', 'Fattura', caseNumber);
                    }
                }
                String jsonBody = JSON.serialize(fattToUpdateList);
                System.debug('Prima di incodare');
                Id jobID = System.enqueueJob(new AQP_BloccoSbloccoQueueable(jsonBody, List<Fattura__c>.class, true));
            }
            when else {
            }
        }

        if (logList.size() > 0) {
            insert logList;
        }
    }
}