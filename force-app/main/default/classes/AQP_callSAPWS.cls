/**
 * Created by A.Musto on 05/06/2023.
 */

global without sharing class AQP_callSAPWS implements vlocity_cmt.VlocityOpenInterface {
    global Boolean invokeMethod(String methodName, Map<String, Object> input, Map<String, Object> outMap, Map<String, Object> options) {
        Boolean b = true;

        if (methodName == 'createBP') {
            createBP(input, outMap, options);
        } else if (methodName == 'createCA') {
            createCA(input, outMap, options);
        } else if (methodName == 'createSingleCA') {
            createSingleCA(input, outMap, options);
        }
        /*else if(methodName=='lockBAPI'){
        lockBAPI(input,outMap,options);
        }else if(methodName=='unlockBAPI'){
        unlockBAPI(input,outMap,options);
        }*/
        return b;
    }

    /*public void lockBAPI(Map<String, Object> input, Map<String, Object> outMap, Map<String, Object> options){
    
    }
    
    public void unlockBAPI(Map<String, Object> input, Map<String, Object> outMap, Map<String, Object> options){
    
    }*/

    //[START MOD A.A. 04/06/2024]  @Author:a.alberini@almaviva.it @Description: wrapper ritorno errori funzionali front end
    public class wrapperChiamateSAP {
        @AuraEnabled
        public string esito { get; set; }
        @AuraEnabled
        public string errore { get; set; }
        @AuraEnabled
        public string bp { get; set; }
        @AuraEnabled
        public string ca { get; set; }
    }
    //[END MOD A.A. 04/06/2024] @Author:a.alberini@almaviva.it @Description:

    //[START MOD 11/12/2023] @Author:do.migliaccio@almaviva.it @Description:
    @AuraEnabled
    public static wrapperChiamateSAP createBPfromFlow(String input, string caseId) {
        wrapperChiamateSAP wrp = new wrapperChiamateSAP();
        String BPCode;
        try {
            List<Case> cases = [SELECT id, AQP_Processo__c FROM Case WHERE id = :caseId];
            if (cases.size() > 0) {
                if (cases[0].AQP_Processo__c == 'Voltura' || cases[0].AQP_Processo__c == 'InnovazioneVoltura') {
                    wrp.esito = cases[0].AQP_Processo__c;
                    return wrp;
                }
            }
            Map<String, Object> inputMap = new Map<String, Object>();
            inputMap = (Map<String, Object>) Json.deserializeUntyped(input);
            BPCode = callCreateBPWSSapStatic(inputMap); //input
            if (BPCode.containsIgnoreCase('error')) {
                String tbdBP = '"TBD_' + String.valueOf(Datetime.now()) + '"';
                wrp.esito = 'ERROR';
                wrp.bp = tbdBP;
                return wrp;
            }
            if (BPCode.containsIgnoreCase('chiamaUnfreezeBP')) {
                //String tbdBP = 'UnfreezeBP#"TBD_'+String.valueOf(Datetime.now())+'"';
                String tbdBP = 'UnfreezeBP';
                wrp.esito = 'UnfreezeBP';
                return wrp;
            }
            if (BPCode.indexOf('ERR') >= 0) {
                wrp.esito = 'KO';
                wrp.errore = BPCode.split('-')[1];
                return wrp;
            }
            wrp.bp = BPCode;
            wrp.esito = 'OK';
            return wrp;
        } catch (Exception e) {
            System.debug('##Error createBP => ' + e.getMessage());
            System.debug('##Error createBP - Line => ' + e.getLineNumber());
            Id jobID = System.enqueueJob(new AQP_LogQueueable('AQP_callSAPWS', 'createBP', '', e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Integration_Log'));
            wrp.esito = 'ERROR';
            wrp.bp = BPCode;
            return wrp;
        }
    }

    public static String callCreateBPWSSapStatic(Map<String, Object> input) {
        system.debug('callCreateBPWSSapStatic - input: ' + input);
        AQP_Integrazioni__c integrazione = AQP_Integrazioni__c.getValues('AQP_createBPCA');
        String endpoint = integrazione.AQP_Path__c;
        String clientId = integrazione.AQP_Client_Id__c;
        String clientSecret = integrazione.AQP_Client_Secret__c;
        String methodReq = integrazione.AQP_Method__c;
        Http h = new Http();
        HttpRequest req = new HttpRequest();
        HttpResponse res = new HttpResponse();
        try {
            //req.setEndpoint('https://4d147013-49ac-442a-8028-885408900592.mock.pstmn.io/CreateBP');
            req.setEndpoint(endpoint + '/api/CreaBusinessPartner');

            req.setHeader('Content-Type', 'application/json');
            req.setHeader('client_id', clientId);
            req.setHeader('client_secret', clientSecret);
            req.setMethod(methodReq);
            req.setTimeout(60000);
            System.debug('Endpoint: ' + req.getEndpoint());
            //Creo la Request Body
            SAPBPRequest bpReq = new SAPBPRequest();

            /* START MOD 21/12/2023 Author:a.musto@almaviva.it => se Indirizzo Residenza = Indirizzo Fatt inviare solo un indirizzo a SAP*/
            String isResidenzaDifferentFatturazione = input.get('isResidenzaDifferentFatturazione') == null ? 'N' : String.valueOf(input.get('isResidenzaDifferentFatturazione'));
            /* END MOD 21/12/2023 Author:a.musto@almaviva.it */

            IndirizzoResidenza ire = new IndirizzoResidenza();
            ire.VIA = String.valueOf(input.get('newAccResidenzaStreet'))?.toUpperCase();
            ire.NUMERO_CIVICO = String.valueOf(input.get('newAccresidenzaNcivico'))?.toUpperCase();
            ire.LOCALITA = String.valueOf(input.get('newAccResidenzaCity'))?.toUpperCase();
            ire.CAP = String.valueOf(input.get('newAccResidenzaPostalCode'))?.toUpperCase();
            ire.FRAZIONE = String.valueOf(input.get('newAccresidenzaLocalita'))?.toUpperCase();
            ire.PAESE = String.valueOf(input.get('newAccResidenzaCountry'))?.toUpperCase();
            ire.PROVINCIA = String.valueOf(input.get('newAccResidenzaProvince'))?.toUpperCase();

            IndirizzoFatturazione ifa = new IndirizzoFatturazione();
            ifa.VIA = String.valueOf(input.get('newAccFatturazioneStreet'))?.toUpperCase();
            ifa.NUMERO_CIVICO = String.valueOf(input.get('newAccfatturazioneNcivico'))?.toUpperCase();
            ifa.LOCALITA = String.valueOf(input.get('newAccFatturazioneCity'))?.toUpperCase();
            ifa.CAP = String.valueOf(input.get('newAccFatturazionePostalCode'))?.toUpperCase();
            ifa.FRAZIONE = String.valueOf(input.get('newAccfatturazioneLocalita'))?.toUpperCase();
            ifa.PAESE = String.valueOf(input.get('newAccFatturazioneCountry'))?.toUpperCase();
            ifa.PROVINCIA = String.valueOf(input.get('newAccFatturazioneProvince'))?.toUpperCase();
            ifa.PRESSO = String.valueOf(input.get('newAccFatturazionePresso'))?.toUpperCase();

            /* START MOD 21/12/2023 Author:a.musto@almaviva.it => se Indirizzo Residenza = Indirizzo Fatt inviare solo un indirizzo a SAP*/
            if (isResidenzaDifferentFatturazione.equalsIgnoreCase('N')) {
                ifa.VIA = '';
                ifa.NUMERO_CIVICO = '';
                ifa.LOCALITA = '';
                ifa.CAP = '';
                ifa.FRAZIONE = '';
                ifa.PAESE = '';
                ifa.PROVINCIA = '';
            }
            /* END MOD 21/12/2023 Author:a.musto@almaviva.it */

            bpReq.NOME = String.valueOf(input.get('newAccFirstName'))?.toUpperCase();
            bpReq.COGNOME = String.valueOf(input.get('newAccLastName'))?.toUpperCase();
            bpReq.SESSO = String.valueOf(input.get('newAccSesso'))?.toUpperCase();
            bpReq.CLASSE_MODELLO = String.valueOf(input.get('newAccIvaInUso'))?.toUpperCase();
            bpReq.EMAIL = String.valueOf(input.get('otp_newRefEmail'))?.toUpperCase();
            bpReq.CELLULARE = String.valueOf(input.get('otp_newRefMobilePhone'))?.toUpperCase();
            bpReq.TELEFONO = String.valueOf(input.get('newAccPhone'))?.toUpperCase();
            bpReq.NUMERO_ID_ISCRIZIONE = String.valueOf(input.get('newAccNumIdIscrizione'))?.toUpperCase();
            bpReq.TIPO_REGISTRO = String.valueOf(input.get('newAccTipoRegistro'))?.toUpperCase();
            bpReq.CODICE_FISCALE_PIVA = String.valueOf(input.get('newAccCF_PIVA'))?.toUpperCase();
            bpReq.CATEGORIA_BP = String.valueOf(input.get('newAccCategoria'))?.toUpperCase();
            bpReq.RAGIONE_SOCIALE = String.valueOf(input.get('newAccRagSoc'))?.toUpperCase();
            /* START MOD 18/03/2024 Author:a.musto@almaviva.it BG-001047*/
            //bpReq.LUOGO_NASCITA = String.valueOf(input.get('newAccLuogoNascita'))?.toUpperCase();
            bpReq.LUOGO_NASCITA = String.valueOf(input.get('newAccLuogoNascita'));
            /* END MOD 18/03/2024 Author:a.musto@almaviva.it BG-001047*/
            //bpReq.DATA_NASCITA = String.valueOf(input.get('newAccDataNascita'))?.toUpperCase();
            String dataNascita = String.valueOf(input.get('newAccDataNascita'))?.toUpperCase();
            bpReq.DATA_NASCITA = AQP_Utility.dataConIPunti(dataNascita);

            /* START MOD 20/10/2023 Author:a.musto@almaviva.it - FROM Residenza - Fatturazione to Standard - Recapito*/
            bpReq.INDIRIZZO_STANDARD = ire;
            bpReq.INDIRIZZO_RECAPITO = ifa;
            /* END MOD 20/10/2023 Author:a.musto@almaviva.it */
            /* START MOD 23/10/2023 Author:a.musto@almaviva.it */
            bpReq.TIPO_CF_PI = String.valueOf(input.get('newAccTipoCFPI'))?.toUpperCase();
            /* END MOD 23/10/2023 Author:a.musto@almaviva.it */
            /* START MOD 26/10/2023 Author:a.musto@almaviva.it */
            bpReq.CLASSE_CONTO = String.valueOf(input.get('newAccCategoria'))?.toUpperCase();
            /* END MOD 26/10/2023 Author:a.musto@almaviva.it */
            req.setBody(JSON.serialize(bpReq));
            System.debug('Request: ' + req.getBody());

            res = h.send(req);
            //TEST ALBERINI ERRORE TECNICO
            //string bodyTecError = '"Status_Code": "",  "Status_Message": {    "correlationId": "97c74520-1756-11ef-96e2-a08069804238",    "applicationName": "aqp-sap-sapi",    "applicationVersion": "4.4.0-20230123",    "timestamp": "2024-05-21T11:51:19.099+02:00",    "infoMessage": {      "errorCode": "500",      "errorDescription": "Initialization of repository destination e68825a5-e072-47f7-8120-eda6be13b1bd failed: Connect to message server on host aqps4sc1qas.aqp.it failed\r\n\tconnection parameters: TYPE=B DESTINATION=e68825a5-e072-47f7-8120-eda6be13b1bd MSHOST=aqps4sc1qas.aqp.it MSSERV=3601 R3NAME=QAS GROUP=AQP PCS=1\r\n\nERROR       hostname "aqps4sc1qas.aqp.it" unknown\nTIME        Tue May 21 11:43:43 2024\nRELEASE     753\nCOMPONENT   NI (network interface)\nVERSION     40\nRC          -2\nMODULE      D:/depot/bas/753_REL/src/base/ni/ninti.c\nLINE        898\nDETAIL      NiPGetHostByName: "aqps4sc1qas.aqp.it" not found\nSYSTEM CALL getaddrinfo\nCOUNTER     1\n",      "errorOn": "aqp-sap-sapi",      "errorType": "SAP:CONNECTIVITY"';
            //SAPBPResponse bpResponse = (SAPBPResponse) JSON.deserialize(bodyTecError, SAPBPResponse.class);

            SAPBPResponse bpResponse = (SAPBPResponse) JSON.deserialize(res.getBody(), SAPBPResponse.class);
            System.debug('Response: ' + res.getBody());

            if (!String.isEmpty(bpResponse.RISPOSTA)) {
                // Disabled success-log insert to avoid pending DML before subsequent admin callout
                // AQP_ErrorLogUtility.createErrorLog('AQP_callSAPWS', 'callCreateBPWSSapStatic - OK', req.getBody(), res.getBody(), '', 'AQP_Log_RT');
                return bpResponse.RISPOSTA;
            } else {
                //[START MOD 08/01/2024] @Author:do.migliaccio@almaviva.it @Description: Per richiamare UnfreezeBP, controllo risposta e descEsito
                String descEsito = bpResponse.DESCRIZIONE_ESITO;
                if (descEsito.containsIgnoreCase('esiste già un business partner')) {
                    //Restituisco l'errore e poi da FE chiamo l'unfreeze
                    return 'chiamaUnfreezeBP';
                    //[END MOD 08/01/2024] @Author:do.migliaccio@almaviva.it @Description: Per richiamare UnfreezeBP, controllo risposta e descEsito
                } else {
                    AQP_ErrorLogUtility.createErrorLog('AQP_callSAPWS', 'callCreateBPWSSapStatic - KO', req.getBody(), res.getBody(), '', 'AQP_Log_RT');
                    return 'ERR-' + bpResponse.DESCRIZIONE_ESITO;
                }
            }
        } catch (exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_callSAPWS', 'callCreateBPWSSapStatic - KO APEX', req.getBody(), res.getBody() + '*****' + e.getMessage(), '', 'AQP_Log_RT');
            return 'Error';
        }
    }

    @AuraEnabled
    public static wrapperChiamateSAP createCAFromFlow(String input, String BPCode, string caseId) {
        String CACode;
        wrapperChiamateSAP wrp = new wrapperChiamateSAP();
        try {
            List<Case> cases = [SELECT id, AQP_Processo__c FROM Case WHERE id = :caseId];
            if (cases.size() > 0) {
                if (cases[0].AQP_Processo__c == 'Voltura' || cases[0].AQP_Processo__c == 'InnovazioneVoltura') {
                    wrp.esito = cases[0].AQP_Processo__c;
                    return wrp;
                }
            }
            System.debug('camcbp => ' + BPCode);
            Map<String, Object> inputMap = new Map<String, Object>();
            inputMap = (Map<String, Object>) Json.deserializeUntyped(input);

            String consumerAccountBPCode = BPCode;
            String tbdCA = '"TBD_' + String.valueOf(Datetime.now()) + '"';

            if (consumerAccountBPCode.contains('TBD_')) {
                wrp.esito = 'ERROR';
                wrp.ca = tbdCA;
                return wrp;
            }

            CACode = callCreateCAWSSapStatic(inputMap, consumerAccountBPCode);
            if (CACode.containsIgnoreCase('error')) {
                wrp.esito = 'ERROR';
                wrp.ca = tbdCA;
                return wrp;
            }
            if (CACode.indexOf('ERR') >= 0) {
                wrp.esito = 'KO';
                wrp.errore = CACode.split('-')[1];
                return wrp;
            }
            wrp.ca = CACode;
            wrp.esito = 'OK';
            System.debug('CACreato Correttamente');
        } catch (Exception e) {
            System.debug('##Error createCA => ' + e.getMessage());
            Id jobID = System.enqueueJob(new AQP_LogQueueable('AQP_callSAPWS', 'createCA', '', e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Integration_Log'));
        }
        return wrp;
    }

    public static String callCreateCAWSSapStatic(Map<String, Object> input, String BPCode) {
        AQP_Integrazioni__c integrazione = AQP_Integrazioni__c.getValues('AQP_createBPCA');
        String endpoint = integrazione.AQP_Path__c;
        String clientId = integrazione.AQP_Client_Id__c;
        String clientSecret = integrazione.AQP_Client_Secret__c;
        String methodReq = integrazione.AQP_Method__c;

        /* START MOD 22/09/2023 Author:a.musto@almaviva.it CR: CreaCA - Address*/
        String sapAddressID = (String) input.get('newCA_SAP_AddressSelectId'); //TODO dove li setto?
        String sfAddressID = (String) input.get('newCA_SF_AddressSelectId'); //TODO dove li setto?
        vlocity_cmt__Premises__c prm = new vlocity_cmt__Premises__c();

        if (!String.isBlank(sfAddressID)) {
            prm = [SELECT Id, vlocity_cmt__StreetAddress__c, vlocity_cmt__UnitNumber__c, vlocity_cmt__PostalCode__c, vlocity_cmt__City__c, vlocity_cmt__Country__c, vlocity_cmt__State__c FROM vlocity_cmt__Premises__c WHERE Id = :sfAddressID LIMIT 1];
        }
        /* END MOD 22/09/2023 Author:a.musto@almaviva.it */

        Http h = new Http();
        HttpRequest req = new HttpRequest();
        HttpResponse res = new HttpResponse();
        try {
            //req.setEndpoint('https://4d147013-49ac-442a-8028-885408900592.mock.pstmn.io/CreateCA');
            req.setEndpoint(endpoint + '/api/CreaContoContrattuale');

            req.setHeader('Content-Type', 'application/json');
            req.setHeader('client_id', clientId);
            req.setHeader('client_secret', clientSecret);
            req.setMethod(methodReq);
            req.setTimeout(60000);
            //System.debug('Endpoint: ' + req.getEndpoint());
            //Creo la Request Body
            SAPCARequest caReq = new SAPCARequest();
            /* START MOD 22/09/2023 Author:a.musto@almaviva.it CR: CreaCA - Address*/
            if (!String.isBlank(sapAddressID) && !sapAddressID.startsWith('TBD_')) {
                caReq.ADRNUMBER = sapAddressID;
            } else {
                caReq.ADRNUMBER = '';
            }

            if (!String.isBlank(sfAddressID)) {
                caReq.VIA = prm.vlocity_cmt__StreetAddress__c;
                caReq.CIVICO = prm.vlocity_cmt__UnitNumber__c;
                caReq.CAP = prm.vlocity_cmt__PostalCode__c;
                caReq.LOCALITA = prm.vlocity_cmt__City__c;
                caReq.PAESE = prm.vlocity_cmt__Country__c;
                caReq.REGIONE = prm.vlocity_cmt__State__c;
            } else if (input.get('IndirizzoFatturazione') != null) {
                Map<String, Object> mapIndirizzoFatturazione = (Map<String, Object>) input.get('IndirizzoFatturazione');
                caReq.VIA = String.valueOf(mapIndirizzoFatturazione.get('street'))?.toUpperCase();
                caReq.CIVICO = String.valueOf(mapIndirizzoFatturazione.get('numCivico'))?.toUpperCase();
                caReq.CAP = String.valueOf(mapIndirizzoFatturazione.get('postalCode'))?.toUpperCase();
                caReq.LOCALITA = String.valueOf(mapIndirizzoFatturazione.get('city'))?.toUpperCase();
                caReq.PAESE = String.valueOf(mapIndirizzoFatturazione.get('country'))?.toUpperCase();
                caReq.REGIONE = String.valueOf(mapIndirizzoFatturazione.get('province'))?.toUpperCase();
                caReq.FrazioneCA = String.valueOf(mapIndirizzoFatturazione.get('localita'))?.toUpperCase();
            } else {
                caReq.VIA = String.valueOf(input.get('newAccFatturazioneStreet'))?.toUpperCase();
                caReq.CIVICO = String.valueOf(input.get('newAccfatturazioneNcivico'))?.toUpperCase();
                caReq.CAP = String.valueOf(input.get('newAccFatturazionePostalCode'))?.toUpperCase();
                caReq.LOCALITA = String.valueOf(input.get('newAccFatturazioneCity'))?.toUpperCase();
                caReq.PAESE = String.valueOf(input.get('newAccFatturazioneCountry'))?.toUpperCase();
                caReq.REGIONE = String.valueOf(input.get('newAccFatturazioneProvince'))?.toUpperCase();
                caReq.FrazioneCA = String.valueOf(input.get('newAccfatturazioneLocalita'))?.toUpperCase();
            }
            /* END MOD 22/09/2023 Author:a.musto@almaviva.it */
            caReq.BP = BPCode;
            //caReq.PROVINCIA_IMPIANTO=String.valueOf(input.get('newAccProvImpianto'));
            caReq.PROVINCIA_IMPIANTO = String.valueOf(input.get('newAccProvImpianto'))?.toUpperCase();

            // Data Richiesta: 20260409 - 20260409_Dettaglio_ISSUE_09042026.md - Item 60
            // String.valueOf(null) restituisce la stringa 'null': uso null-safe per campi facoltativi
            // Data Richiesta: 20260429 - Fix flusso PA Nuovo Allaccio: i campi PA arrivano dal LWC come stringa vuota
            // (non null), per cui il vecchio check != null lasciava passare DataDetermina:"" e Mule risponde 400
            // ("/DataDetermina expected: null, found: String"). Allineamento al payload OK di createCAFromFlow:
            // campi PA omessi (null) quando non valorizzati. Uso String.isNotBlank per coprire null e blank.
            caReq.CUP = String.isNotBlank((String) input.get('newAccCUP')) ? String.valueOf(input.get('newAccCUP')).toUpperCase() : null;
            caReq.CIG = String.isNotBlank((String) input.get('newAccCIG')) ? String.valueOf(input.get('newAccCIG')).toUpperCase() : null;
            caReq.IPA_B2B = String.isNotBlank((String) input.get('newAccIPA_B2B')) ? String.valueOf(input.get('newAccIPA_B2B')).toUpperCase() : null;
            caReq.IPA_B2G = String.isNotBlank((String) input.get('newAccIPA_B2G')) ? String.valueOf(input.get('newAccIPA_B2G')).toUpperCase() : null;
            caReq.DataDetermina = String.isNotBlank((String) input.get('newAcc_dataDetermina')) ? String.valueOf(input.get('newAcc_dataDetermina')) : null;
            caReq.NumeroDetermina = String.isNotBlank((String) input.get('newAcc_numeroDetermina')) ? String.valueOf(input.get('newAcc_numeroDetermina')) : null;

            caReq.DestSollAltern = null;
            caReq.SWIFT_BIC = null;
            caReq.IBAN = null;
            caReq.MODALITA_PAGAMENTO = null;
            caReq.Inizio_FEPA = String.valueOf(Datetime.now().format('yyyy-MM-dd'));
            // Data Richiesta: 20260420 - analisi-rework-segnalazioni-bsn.md - Item R13
            req.setBody(JSON.serialize(caReq, true));
            System.debug('Request: ' + req.getBody());

            res = h.send(req);

            //TEST ALBERINI ERRORE FUNZIONALE
            //string bodyTecError = '{  "ESITO": "KO",  "ID_CALLOUT": "",  "ID_OGGETTO": "",  "T_MSG": [    {      "CODESITO": "ZNPA_MSG",      "MSGNR": "013",      "TEXT": "ID Indirizzo 0000423619 non trovato per BP 1000002242"    }  ]}';
            //SAPCAResponse caResponse = (SAPCAResponse) JSON.deserialize(bodyTecError, SAPCAResponse.class);

            SAPCAResponse caResponse = (SAPCAResponse) JSON.deserialize(res.getBody(), SAPCAResponse.class);
            System.debug('Response: ' + res.getBody());

            if (!caResponse.ESITO.equalsIgnoreCase('KO')) {
                return caResponse.ID_OGGETTO;
            } else {
                AQP_ErrorLogUtility.createErrorLog('AQP_callSAPWS', 'callCreateCAWSSapStatic - KO', req.getBody(), res.getBody(), '', 'AQP_Log_RT');
                return 'ERR-' + caResponse?.T_MSG[0]?.TEXT;
            }
        } catch (exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_callSAPWS', 'callCreateCAWSSapStatic - KO APEX', req.getBody(), res.getBody() + '*****' + e.getMessage(), '', 'AQP_Log_RT');
            return 'Error';
        }
    }

    //[END MOD 11/12/2023] @Author:do.migliaccio@almaviva.it @Description:

    public void createBP(Map<String, Object> input, Map<String, Object> outMap, Map<String, Object> options) {
        try {
            String BPCode = callCreateBPWSSap(input);
            if (BPCode == 'error') {
                String tbdBP = '"TBD_' + String.valueOf(Datetime.now()) + '"';
                outMap.put('"BPCode"', tbdBP);
                return;
            }

            outMap.put('"BPCode"', '"' + BPCode + '"');
        } catch (Exception e) {
            System.debug('##Error createBP => ' + e.getMessage());
            System.debug('##Error createBP - Line => ' + e.getLineNumber());
            Id jobID = System.enqueueJob(new AQP_LogQueueable('AQP_callSAPWS', 'createBP', '', e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Integration_Log'));
        }
    }

    public String callCreateBPWSSap(Map<String, Object> input) {
        AQP_Integrazioni__c integrazione = AQP_Integrazioni__c.getValues('AQP_createBPCA');
        String endpoint = integrazione.AQP_Path__c;
        String clientId = integrazione.AQP_Client_Id__c;
        String clientSecret = integrazione.AQP_Client_Secret__c;
        String methodReq = integrazione.AQP_Method__c;
        Http h = new Http();
        HttpRequest req = new HttpRequest();
        HttpResponse res = new HttpResponse();
        try {
            //req.setEndpoint('https://4d147013-49ac-442a-8028-885408900592.mock.pstmn.io/CreateBP');
            req.setEndpoint(endpoint + '/api/CreaBusinessPartner');

            req.setHeader('Content-Type', 'application/json');
            req.setHeader('client_id', clientId);
            req.setHeader('client_secret', clientSecret);
            req.setMethod(methodReq);
            req.setTimeout(60000);
            System.debug('Endpoint: ' + req.getEndpoint());
            //Creo la Request Body
            SAPBPRequest bpReq = new SAPBPRequest();

            IndirizzoResidenza ire = new IndirizzoResidenza();

            ire.VIA = String.valueOf(input.get('newAccResidenzaStreet'));
            ire.NUMERO_CIVICO = String.valueOf(input.get('newAccresidenzaNcivico'));
            ire.LOCALITA = String.valueOf(input.get('newAccResidenzaCity'));
            ire.CAP = String.valueOf(input.get('newAccResidenzaPostalCode'));
            ire.FRAZIONE = String.valueOf(input.get('newAccresidenzaLocalita'));
            ire.PAESE = String.valueOf(input.get('newAccResidenzaCountry'));
            ire.PROVINCIA = String.valueOf(input.get('newAccResidenzaProvince'));

            IndirizzoFatturazione ifa = new IndirizzoFatturazione();

            ifa.VIA = String.valueOf(input.get('newAccFatturazioneStreet'));
            ifa.NUMERO_CIVICO = String.valueOf(input.get('newAccfatturazioneNcivico'));
            ifa.LOCALITA = String.valueOf(input.get('newAccFatturazioneCity'));
            ifa.CAP = String.valueOf(input.get('newAccFatturazionePostalCode'));
            ifa.FRAZIONE = String.valueOf(input.get('newAccfatturazioneLocalita'));
            ifa.PAESE = String.valueOf(input.get('newAccFatturazioneCountry'));
            ifa.PROVINCIA = String.valueOf(input.get('newAccFatturazioneProvince'));

            bpReq.NOME = String.valueOf(input.get('newAccFirstName'));
            bpReq.COGNOME = String.valueOf(input.get('newAccLastName'));
            bpReq.SESSO = String.valueOf(input.get('newAccSesso'));
            bpReq.CLASSE_MODELLO = String.valueOf(input.get('newAccIvaInUso'));
            bpReq.EMAIL = String.valueOf(input.get('otp_newRefEmail'));
            bpReq.CELLULARE = String.valueOf(input.get('otp_newRefMobilePhone'));
            bpReq.TELEFONO = String.valueOf(input.get('newAccPhone'));
            bpReq.NUMERO_ID_ISCRIZIONE = String.valueOf(input.get('newAccNumIdIscrizione'));
            bpReq.TIPO_REGISTRO = String.valueOf(input.get('newAccTipoRegistro'));
            bpReq.CODICE_FISCALE_PIVA = String.valueOf(input.get('newAccCF_PIVA'));
            bpReq.CATEGORIA_BP = String.valueOf(input.get('newAccCategoria'));
            bpReq.RAGIONE_SOCIALE = String.valueOf(input.get('newAccRagSoc'));
            bpReq.LUOGO_NASCITA = String.valueOf(input.get('newAccLuogoNascita'));
            //bpReq.DATA_NASCITA = String.valueOf(input.get('newAccDataNascita'))?.toUpperCase();
            String dataNascita = String.valueOf(input.get('newAccDataNascita'))?.toUpperCase();
            bpReq.DATA_NASCITA = AQP_Utility.dataConIPunti(dataNascita);
            /* START MOD 20/10/2023 Author:a.musto@almaviva.it - FROM Residenza - Fatturazione to Standard - Recapito*/
            bpReq.INDIRIZZO_STANDARD = ire;
            bpReq.INDIRIZZO_RECAPITO = ifa;
            /* END MOD 20/10/2023 Author:a.musto@almaviva.it */
            /* START MOD 23/10/2023 Author:a.musto@almaviva.it */
            bpReq.TIPO_CF_PI = String.valueOf(input.get('newAccTipoCFPI'));
            /* END MOD 23/10/2023 Author:a.musto@almaviva.it */
            /* START MOD 26/10/2023 Author:a.musto@almaviva.it */
            bpReq.CLASSE_CONTO = String.valueOf(input.get('newAccCategoria'));
            /* END MOD 26/10/2023 Author:a.musto@almaviva.it */
            req.setBody(JSON.serialize(bpReq));
            System.debug('Request: ' + req.getBody());

            res = h.send(req);
            SAPBPResponse bpResponse = (SAPBPResponse) JSON.deserialize(res.getBody(), SAPBPResponse.class);
            System.debug('Response: ' + res.getBody());

            if (!String.isEmpty(bpResponse.RISPOSTA)) {
                return bpResponse.RISPOSTA;
            } else {
                AQP_ErrorLogUtility.createErrorLog('AQP_callSAPWS', 'callCreateBPWSSap - KO', req.getBody(), res.getBody(), '', 'AQP_Log_RT');
                return 'Error';
            }
        } catch (exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_callSAPWS', 'callCreateBPWSSap - KO APEX', req.getBody(), res.getBody() + '*****' + e.getMessage(), '', 'AQP_Log_RT');
            return 'Error';
        }
    }

    public void createCA(Map<String, Object> input, Map<String, Object> outMap, Map<String, Object> options) {
        try {
            String callApexMethodCreateBPSapIntegration = String.valueOf(input.get('CallApexMethodCreateBPSapIntegration'));
            callApexMethodCreateBPSapIntegration = callApexMethodCreateBPSapIntegration.replace('=', ':');
            callApexMethodCreateBPSapIntegration = callApexMethodCreateBPSapIntegration.split(', error:')[0] + '}';

            System.debug('callApexMethod => ' + callApexMethodCreateBPSapIntegration);

            CallApexMethodCreateBPSapIntegration camcbp = (CallApexMethodCreateBPSapIntegration) JSON.deserialize(callApexMethodCreateBPSapIntegration, CallApexMethodCreateBPSapIntegration.class);

            System.debug('camcbp => ' + camcbp);

            String consumerAccountBPCode = camcbp.BPCode;
            String tbdCA = '"TBD_' + String.valueOf(Datetime.now()) + '"';

            if (consumerAccountBPCode.contains('TBD_')) {
                outMap.put('CACode', tbdCA);
                outMap.put('BPCode', consumerAccountBPCode);
            }

            if (String.isBlank(consumerAccountBPCode)) {
                System.debug('Errore non esiste Consumer Account (BP) creato!');
                //throw new AuraHandledException('Errore non esiste Consumer Account (BP) creato!');
            }

            String CACode = callCreateCAWSSap(input, consumerAccountBPCode);
            if (CACode == 'error') {
                outMap.put('CACode', tbdCA);
                outMap.put('BPCode', consumerAccountBPCode);
                return;
            }

            outMap.put('CACode', CACode);
            outMap.put('BPCode', consumerAccountBPCode);
            System.debug('CACreato Correttamente');
        } catch (Exception e) {
            System.debug('##Error createCA => ' + e.getMessage());
            Id jobID = System.enqueueJob(new AQP_LogQueueable('AQP_callSAPWS', 'createCA', '', e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Integration_Log'));
        }
    }

    public String callCreateCAWSSap(Map<String, Object> input, String BPCode) {
        AQP_Integrazioni__c integrazione = AQP_Integrazioni__c.getValues('AQP_createBPCA');
        String endpoint = integrazione.AQP_Path__c;
        String clientId = integrazione.AQP_Client_Id__c;
        String clientSecret = integrazione.AQP_Client_Secret__c;
        String methodReq = integrazione.AQP_Method__c;

        /* START MOD 22/09/2023 Author:a.musto@almaviva.it CR: CreaCA - Address*/
        String sapAddressID = (String) input.get('newCA_SAP_AddressSelectId');
        String sfAddressID = (String) input.get('newCA_SF_AddressSelectId');
        vlocity_cmt__Premises__c prm = new vlocity_cmt__Premises__c();

        if (!String.isBlank(sfAddressID)) {
            prm = [SELECT Id, vlocity_cmt__StreetAddress__c, vlocity_cmt__UnitNumber__c, vlocity_cmt__PostalCode__c, vlocity_cmt__City__c, vlocity_cmt__Country__c, vlocity_cmt__State__c FROM vlocity_cmt__Premises__c WHERE Id = :sfAddressID LIMIT 1];
        }
        /* END MOD 22/09/2023 Author:a.musto@almaviva.it */

        Http h = new Http();
        HttpRequest req = new HttpRequest();
        HttpResponse res = new HttpResponse();
        try {
            //req.setEndpoint('https://4d147013-49ac-442a-8028-885408900592.mock.pstmn.io/CreateCA');
            req.setEndpoint(endpoint + '/api/CreaContoContrattuale');

            req.setHeader('Content-Type', 'application/json');
            req.setHeader('client_id', clientId);
            req.setHeader('client_secret', clientSecret);
            req.setMethod(methodReq);
            req.setTimeout(60000);
            System.debug('Endpoint: ' + req.getEndpoint());
            //Creo la Request Body
            SAPCARequest caReq = new SAPCARequest();
            /* START MOD 22/09/2023 Author:a.musto@almaviva.it CR: CreaCA - Address*/
            if (!String.isBlank(sapAddressID)) {
                caReq.ADRNUMBER = sapAddressID;
            } else {
                caReq.ADRNUMBER = '';
            }

            if (!String.isBlank(sfAddressID)) {
                caReq.VIA = prm.vlocity_cmt__StreetAddress__c;
                caReq.CIVICO = prm.vlocity_cmt__UnitNumber__c;
                caReq.CAP = prm.vlocity_cmt__PostalCode__c;
                caReq.LOCALITA = prm.vlocity_cmt__City__c;
                caReq.PAESE = prm.vlocity_cmt__Country__c;
                caReq.REGIONE = prm.vlocity_cmt__State__c;
            } else {
                caReq.VIA = String.valueOf(input.get('newAccFatturazioneStreet'));
                caReq.CIVICO = String.valueOf(input.get('newAccfatturazioneNcivico'));
                caReq.CAP = String.valueOf(input.get('newAccFatturazionePostalCode'));
                caReq.LOCALITA = String.valueOf(input.get('newAccFatturazioneCity'));
                caReq.PAESE = String.valueOf(input.get('newAccFatturazioneCountry'));
                caReq.REGIONE = String.valueOf(input.get('newAccFatturazioneProvince'));
            }
            /* END MOD 22/09/2023 Author:a.musto@almaviva.it */
            caReq.BP = BPCode;
            caReq.PROVINCIA_IMPIANTO = String.valueOf(input.get('newAccProvImpianto'));
            caReq.CUP = String.valueOf(input.get('newAccCUP'));
            caReq.CIG = String.valueOf(input.get('newAccCIG'));
            caReq.IPA_B2B = String.valueOf(input.get('newAccIPA_B2B'));
            caReq.IPA_B2G = String.valueOf(input.get('newAccIPA_B2G'));
            caReq.DestSollAltern = null;
            caReq.SWIFT_BIC = null;
            caReq.IBAN = null;
            caReq.DataDetermina = String.valueOf(input.get('newAcc_dataDetermina'));
            caReq.NumeroDetermina = String.valueOf(input.get('newAcc_numeroDetermina'));
            caReq.MODALITA_PAGAMENTO = null;
            caReq.Inizio_FEPA = String.valueOf(Datetime.now().format('yyyy-MM-dd'));
            // Data Richiesta: 20260420 - analisi-rework-segnalazioni-bsn.md - Item R13
            req.setBody(JSON.serialize(caReq, true));
            System.debug('Request: ' + req.getBody());

            res = h.send(req);
            SAPCAResponse caResponse = (SAPCAResponse) JSON.deserialize(res.getBody(), SAPCAResponse.class);

            System.debug('Response: ' + res.getBody());
            if (!caResponse.ESITO.equalsIgnoreCase('KO')) {
                return caResponse.ID_OGGETTO;
            } else {
                AQP_ErrorLogUtility.createErrorLog('AQP_callSAPWS', 'callCreateCAWSSap - KO', req.getBody(), res.getBody(), '', 'AQP_Log_RT');
                return 'Error';
            }
        } catch (exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_callSAPWS', 'callCreateCAWSSap - KO APEX', req.getBody(), res.getBody() + '*****' + e.getMessage(), '', 'AQP_Log_RT');
            return 'Error';
        }
    }

    public void createSingleCA(Map<String, Object> input, Map<String, Object> outMap, Map<String, Object> options) {
        try {
            System.debug('## DENTRO createSingleCA');
            String costumerAccountId = (String) input.get('accountIdSelection');

            System.debug('## costumerAccountId => ' + costumerAccountId);

            String consumerAccountBPCode = [SELECT Id, AQP_Business_Partner__c FROM Account WHERE Id = :costumerAccountId].AQP_Business_Partner__c;

            /*String consumerAccountBPCode = 'wewe';*/

            if (String.isBlank(consumerAccountBPCode)) {
                System.debug('Errore non esiste Consumer Account (BP) creato!');
                //throw new AuraHandledException('Errore non esiste Consumer Account (BP) creato!');
            }

            String CACode = callCreateCAWSSap(input, consumerAccountBPCode);
            if (CACode == 'error') {
                return;
            }

            outMap.put('CACode', CACode);
            outMap.put('BPCode', consumerAccountBPCode);
            System.debug('CACreato Correttamente');
        } catch (Exception e) {
            System.debug('##Error createSingleCA => ' + e.getMessage());
            Id jobID = System.enqueueJob(new AQP_LogQueueable('AQP_callSAPWS', 'createSingleCA', '', e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Integration_Log'));
        }
    }

    public class SAPBPRequest {
        public String NOME;
        public String COGNOME;
        public String SESSO;
        public String CLASSE_MODELLO;
        public String EMAIL;
        public String CELLULARE;
        public String TELEFONO;
        public String NUMERO_ID_ISCRIZIONE;
        public String TIPO_REGISTRO;
        public String CODICE_FISCALE_PIVA;
        public String CATEGORIA_BP;
        public String RAGIONE_SOCIALE;
        public String LUOGO_NASCITA;
        public String DATA_NASCITA;
        /* START MOD 23/10/2023 Author:a.musto@almaviva.it => Nuovo campo Obbligatorio richiesta di Rossiello Francesco Paolo
         * Non presente su IA*/
        public String TIPO_CF_PI;
        /* END MOD 23/10/2023 Author:a.musto@almaviva.it */
        /* START MOD 26/10/2023 Author:a.musto@almaviva.it => Nuovo campo Obbligatorio richiesta di Rossiello Francesco Paolo
         * Non presente su IA*/
        public String CLASSE_CONTO;
        /* END MOD 26/10/2023 Author:a.musto@almaviva.it */
        public IndirizzoResidenza INDIRIZZO_STANDARD;
        public IndirizzoFatturazione INDIRIZZO_RECAPITO;
    }

    public class IndirizzoResidenza {
        public String VIA;
        public String NUMERO_CIVICO;
        public String LOCALITA;
        public String CAP;
        public String FRAZIONE;
        public String PAESE;
        public String PROVINCIA;
    }

    public class IndirizzoFatturazione {
        public String VIA;
        public String NUMERO_CIVICO;
        public String LOCALITA;
        public String CAP;
        public String FRAZIONE;
        public String PAESE;
        public String PROVINCIA;
        public String PRESSO;
    }

    public class SAPBPResponse {
        public String ESITO;
        public String DESCRIZIONE_ESITO;
        public String RISPOSTA;
    }

    public class SAPCARequest {
        public String BP;
        public String PROVINCIA_IMPIANTO;
        public String ADRNUMBER;
        public String VIA;
        public String CIVICO;
        public String CAP;
        public String LOCALITA;
        public String PAESE;
        public String REGIONE;
        public String CUP;
        public String CIG;
        public String IPA_B2B;
        public String IPA_B2G;
        public String DestSollAltern;
        public String SWIFT_BIC;
        public String IBAN;
        public String MODALITA_PAGAMENTO;
        public String Inizio_FEPA;
        public String DataDetermina;
        public String NumeroDetermina;
        public String FrazioneCA;
    }

    /* START MOD 07/11/2023 Author:a.musto@almaviva.it */
    /**
    * Modifica richiesta da Leo:
    * - Dobbiamo adeguarci alla response di MS poiché è stato sbagliato il mapping di output nell'IA
    {
    "ESITO": "OK",
    "ID_CALLOUT": "",
    "ID_OGGETTO": "200001087101",
    "T_MSG": [
    {
    "CODESITO": "ZNPA_MSG",
    "MSGNR": "009",
    "TEXT": "CA 200001087101 creato con successo."
    }
    ]
    }
    * */
    /*public class SAPCAResponse {
    public String STATUS;
    public String STATUS_MESSAGE;
    public String CA;
    }*/

    public class SAPCAResponse {
        public String ESITO;
        public String ID_OGGETTO;
        public List<SAPCAMsgResp> T_MSG;
    }

    public class SAPCAMsgResp {
        public String CODESITO;
        public String MSGNR;
        public String TEXT;
    }

    /* END MOD 07/11/2023 Author:a.musto@almaviva.it */

    //Class per analizzare i risultati dell outputMap
    public class CallApexMethodCreateBPSapIntegration {
        public String CACode;
        public String BPCode;
    }
}