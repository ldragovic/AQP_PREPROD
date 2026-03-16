/**************
 *
 *
 *    *Authors: Raffaele Mauriello
 *    *Description:
 *    *Data: 09/08/2023
 *    *TestClass
 *
 *
 *************/

public with sharing class AQP_SITRestIntegrationWS {
    public class coordinateInput {
        @AuraEnabled
        public String ID_Impianto_SAP { get; set; } //Da utilizzare per le chiamate automatiche e riottenere long e lat aggiornate
        @AuraEnabled
        public String Indirizzo { get; set; } //Obbligatorio
        @AuraEnabled
        public String Citta { get; set; } //Obbligatorio -->
        @AuraEnabled
        public Integer Maxcandidate { get; set; } //Obbligatorio
        @AuraEnabled
        public Integer MinimunScore { get; set; } //Obbligatorio
        @AuraEnabled
        public String Comune { get; set; } //Obbligatorio  E' la frazione
        @AuraEnabled
        public String BatchMode { get; set; }
        @AuraEnabled
        public String BatchRecordID { get; set; }
        @AuraEnabled
        public String CodIstatComune { get; set; }
        @AuraEnabled
        public String NormalizedMode { get; set; }
        @AuraEnabled
        public String SysRef { get; set; }
        @AuraEnabled
        public String Datum { get; set; }
    }

    public class Candidates {
        public String Indirizzo;
        public String NumeroCivico;
        public String Citta;
        public String Comune;
        public String Provincia;
        public String Cap;
        public String X;
        public String Y;
        public String CodiceIstat;
        public String InseritoDa;
        public String Frazione;
    }

    public class gpsResponse {
        public String ErrorMessage;
        public String Integrationmessage;
        public String BatchRecordID;
        public List<Candidates> Candidates;
    }

    private static String continuationLabel;

    @AuraEnabled
    public static gpsResponse GetGPSCoordinateBySP(String citta, String indirizzo) {
        try {
            Http h = new Http();
            HttpRequest req = new HttpRequest();
            AQP_SIT_Integration__mdt sitConfig = AQP_SIT_Integration__mdt.getInstance('SIT_Integration');
            if (sitConfig != null && String.isNotBlank(sitConfig.endpoint__c) && sitConfig.timeout__c != null && sitConfig.Client_Id__c != null && sitConfig.Client_Secret__c != null && sitConfig.Max_candidates__c != null && sitConfig.Minimum_Score__c != null) {
                Integer requestTimeout = 10;
                coordinateInput reqCoord = new coordinateInput();
                //[START MOD RM 15/04/2024]  @Author:r.mauriello@almaviva.it @Description:BG-001151
                List<AQP_Stradario__c> stradarioList = [SELECT Id, AQP_CITYP_PART__c, AQP_CITY_PART__c FROM AQP_Stradario__c WHERE AQP_CITYP_PART__c = :citta LIMIT 1];
                String frazione = citta;
                String comune = citta;
                if (!stradarioList.isEmpty()) {
                    frazione = String.isNotBlank(stradarioList[0].AQP_CITYP_PART__c) ? stradarioList[0].AQP_CITYP_PART__c : citta;
                    comune = String.isNotBlank(stradarioList[0].AQP_CITY_PART__c) ? stradarioList[0].AQP_CITY_PART__c : citta;
                }
                reqCoord.Citta = comune; //FRAZIONE
                reqCoord.Comune = frazione;
                //[END MOD RM 15/04/2024] @Author:r.mauriello@almaviva.it @Description:BG-001151

                reqCoord.Indirizzo = indirizzo;
                reqCoord.Maxcandidate = Integer.valueOf(sitConfig.Max_candidates__c);
                reqCoord.MinimunScore = Integer.valueOf(sitConfig.Minimum_Score__c);

                //*Creiamo le request
                req.setEndpoint(sitConfig.endpoint__c);
                req.setHeader('client_id', sitConfig.client_id__c);
                req.setHeader('client_secret', sitConfig.Client_Secret__c);
                req.setHeader('Content-Type', 'application/json');
                req.setMethod('POST');
                req.setBody(JSON.serialize(reqCoord));

                HttpResponse res = h.send(req);
                System.debug('Response ' + (res.getBody()));
                System.debug('Code: ' + res.getStatus());
                gpsResponse respGps = (gpsResponse) System.JSON.deserialize(res.getBody(), gpsResponse.class);
                return respGps;
            } else {
                AQP_ErrorLogUtility.createErrorLog('AQP_SITRestIntegrationWS', 'GetGPSCoordinate', '', 'Metadata SIT Integration non configurato', '', AQP_Constants.AQP_LOG_EXCEPTION_RT);
                return null;
            }
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_SITRestIntegrationWS', 'GetGPSCoordinateByIDImpianto', '', e.getMessage(), String.valueOf(e.getLineNumber()), AQP_Constants.AQP_LOG_EXCEPTION_RT);
            return null;
        }
    }

    @AuraEnabled(continuation=true)
    public static Object GetGPSCoordinate(String citta, String indirizzo) {
        try {
            AQP_SIT_Integration__mdt sitConfig = AQP_SIT_Integration__mdt.getInstance('SIT_Integration');
            if (sitConfig != null && String.isNotBlank(sitConfig.endpoint__c) && sitConfig.timeout__c != null && sitConfig.Client_Id__c != null && sitConfig.Client_Secret__c != null && sitConfig.Max_candidates__c != null && sitConfig.Minimum_Score__c != null) {
                Integer requestTimeout = (Integer) sitConfig.timeout__c;
                Continuation con = new Continuation(requestTimeout);
                con.continuationMethod = 'AsyncGetGPSCoordinate';

                coordinateInput reqCoord = new coordinateInput();

                //[START MOD RM 15/04/2024]  @Author:r.mauriello@almaviva.it @Description:BG-001151
                List<AQP_Stradario__c> stradarioList = [SELECT Id, AQP_CITYP_PART__c, AQP_CITY_PART__c FROM AQP_Stradario__c WHERE AQP_CITYP_PART__c = :citta LIMIT 1];
                String frazione = citta;
                String comune = citta;
                if (!stradarioList.isEmpty()) {
                    frazione = String.isNotBlank(stradarioList[0].AQP_CITYP_PART__c) ? stradarioList[0].AQP_CITYP_PART__c : citta;
                    comune = String.isNotBlank(stradarioList[0].AQP_CITY_PART__c) ? stradarioList[0].AQP_CITY_PART__c : citta;
                }
                reqCoord.Citta = comune;
                reqCoord.Comune = frazione; //FRAZIONE
                //[END MOD RM 15/04/2024] @Author:r.mauriello@almaviva.it @Description:BG-001151
                reqCoord.Indirizzo = indirizzo;
                reqCoord.Maxcandidate = Integer.valueOf(sitConfig.Max_candidates__c);
                reqCoord.MinimunScore = Integer.valueOf(sitConfig.Minimum_Score__c);

                //*Creiamo le request
                HttpRequest req = new HttpRequest();
                //req.setEndpoint('https://5680e540-b0d8-4002-b4cc-a51009f94fcc.mock.pstmn.io/GetGPSCoordinate'); // MOCK POSTMAN
                req.setEndpoint(sitConfig.endpoint__c);
                req.setHeader('client_id', sitConfig.client_id__c);
                req.setHeader('client_secret', sitConfig.Client_Secret__c);
                req.setHeader('Content-Type', 'application/json');
                req.setMethod('POST');
                req.setBody(JSON.serialize(reqCoord));

                //*Completiamo la continuation
                con.addHttpRequest(req);
                System.debug('LA request del sit: ' + req.getBody());
                con.state = 'test';
                continuationLabel = con.addHttpRequest(req);
                return con;
            } else {
                AQP_ErrorLogUtility.createErrorLog('AQP_SITRestIntegrationWS', 'GetGPSCoordinate', '', 'Metadata SIT Integration non configurato', '', AQP_Constants.AQP_LOG_EXCEPTION_RT);
                return null;
            }
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_SITRestIntegrationWS', 'GetGPSCoordinate', '', e.getMessage(), String.valueOf(e.getLineNumber()), AQP_Constants.AQP_LOG_EXCEPTION_RT);
            return null;
        }
    }

    //*[START MOD RM 21/09/2023]  @Author:r.mauriello@almaviva.it @Description: Ritorno Continuation
    @AuraEnabled
    public static String AsyncGetGPSCoordinate(List<String> labels, Object state) {
        HttpResponse res = Continuation.getResponse(labels[0]);
        System.debug('ResponseHTTP: ' + res.getBody());
        gpsResponse respGps = (gpsResponse) System.JSON.deserialize(res.getBody(), gpsResponse.class);
        System.debug('AsyncGetGPSCoordinateResponse:' + res);
        return JSON.serialize(respGps);
    }
    //[END MOD RM 21/09/2023] @Author:r.mauriello@almaviva.it @Description:Ritorno Continuation
}