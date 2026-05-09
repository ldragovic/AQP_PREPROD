/**
 * Created by F.Irrissuto on 08/09/2023.
 */

public with sharing class AQP_CompletamentoDatiWS {

    public class complDatiRequestWrapper {
        public completamentoDatiRequest complDatiRequest { get; set; }
        public AQP_Completamento_Dati__c complDatiRecord { get; set; }
        public Boolean esitoRecuperoInfo { get; set; }
    }

    public class completamentoDatiRequest {
        public String CaseNumber { get; set; }
        public String IdCallout { get; set; }
        public String ModPagamento { get; set; }
        public String Diessere { get; set; }
        public String Titolare { get; set; }
        public Date EssereDal { get; set; }
        public Integer Immobile { get; set; }
        public String NumConc { get; set; }
        public Date DataConc { get; set; }
        public String ComuneConc { get; set; }
        public String FontiAlternative { get; set; } 
        public Integer NumComponenti { get; set; }
        public String PropMuro { get; set; }
        public String AllaccioFogna { get; set; }
        public String NumAllaFo { get; set; }
        public Date DataAllaFo { get; set; }
        public String ComuneAllaFO { get; set; }
        public String SezUrbana { get; set; }
        public String Foglio { get; set; }
        public String Particella { get; set; }
        public String Subalterno { get; set; }
        public String NoAccatastato { get; set; }
        public String NoAccatastabile { get; set; }
        public String RilascioInfo { get; set; }
    }

    public class completamentoDatiResponse {
        public String ESITO { get; set; }
        public String ID_CALLOUT { get; set; }
        public String ID_OGGETTO { get; set; }
        public List<T_MSG> T_MSG { get; set; }
        public Boolean success { get; set; }
        public String message { get; set; }
    }

    public class T_MSG {
        public String CODESITO { get; set; }
        public String MSGNR { get; set; }
        public String TEXT { get; set; }
    }

    public static completamentoDatiResponse sendCompletamentoDati(Id caseId) {
        try {
            Http h = new Http();
            HttpRequest req = new HttpRequest();
            AQP_Completamento_Dati_WS__mdt completamentoDatiConfigurazione = AQP_Completamento_Dati_WS__mdt.getInstance('Completamento_Dati');
            if (completamentoDatiConfigurazione != null && String.isNotBlank(completamentoDatiConfigurazione.endpoint__c) && completamentoDatiConfigurazione.timeout__c != null) {
                String endpoint = completamentoDatiConfigurazione.endpoint__c;
                Integer timeout = Integer.valueOf(completamentoDatiConfigurazione.timeout__c);
                String clientId = completamentoDatiConfigurazione.clientId__c;
                String clientSecret = completamentoDatiConfigurazione.ClientSecret__c;
                req.setEndpoint(endpoint);
                req.setTimeout(timeout);
                req.setMethod('POST');
                req.setHeader('Content-Type', 'application/json');
                req.setHeader('client_id',clientId);
                req.setHeader('client_secret', clientSecret);
                complDatiRequestWrapper complDatiReqWrapper = createReqCompletamentoDati(caseId);
                if (complDatiReqWrapper.esitoRecuperoInfo) {
                    req.setBody(JSON.serialize(complDatiReqWrapper.complDatiRequest));
                    HttpResponse res = h.send(req);
                    if (res.getStatusCode() >= 200 && res.getStatusCode() <= 299) {
                        System.debug('AQP:Res.getBody(): '+res.getBody());
                        completamentoDatiResponse response = (completamentoDatiResponse) JSON.deserialize(res.getBody(), completamentoDatiResponse.class);
                        if(response.ESITO == 'OK'){
                            response.success = true;
                            AQP_ErrorLogUtility.createErrorLog('AQP_CompletamentoDatiWS', 'sendCompletamentoDati', JSON.serialize(complDatiReqWrapper.complDatiRequest), JSON.serialize(response), '0', 'AQP_Log_RT');
                            bloccaModificaCompletamentoDati(complDatiReqWrapper.complDatiRecord);
                            aggiornaInfoTicket(caseId);
                            return response;
                        }else{
                            completamentoDatiResponse responseError = new completamentoDatiResponse();
                            responseError.success = false;
                            responseError.message ='Errore integrazione completamento dati - StatusCode: '+res.getStatusCode() + 'ESITO: '+response.ESITO;
                            AQP_ErrorLogUtility.createErrorLog('AQP_CompletamentoDatiWS', 'sendCompletamentoDati', JSON.serialize(complDatiReqWrapper.complDatiRequest), JSON.serialize(response), '0', 'AQP_Log_RT');
                            return responseError;
                        }
                    } else {
                        completamentoDatiResponse responseError = new completamentoDatiResponse();
                        responseError.success = false;
                        responseError.message ='Errore integrazione completamento dati - StatusCode: '+res.getStatusCode();
                        AQP_ErrorLogUtility.createErrorLog('AQP_CompletamentoDatiWS', 'sendCompletamentoDati', JSON.serialize(complDatiReqWrapper.complDatiRequest), JSON.serialize(res.getBody()), '0', 'AQP_Log_RT');
                        return responseError;
                    }
                } else {
                    completamentoDatiResponse responseError = new completamentoDatiResponse();
                    responseError.success = false;
                    responseError.message ='Errore integrazione completamento dati: il sistema non è riuscito a recuperare correttamente il record di completamento dati o il record di completamento dati non è in stato "Chiuso"';
                    return responseError;
                }
            } else {
                AQP_ErrorLogUtility.createErrorLog('AQP_CompletamentoDatiWS', 'sendCompletamentoDati', '', 'Metadata CompletamentoDati WS non configurato', '', AQP_Constants.AQP_LOG_EXCEPTION_RT);
                completamentoDatiResponse responseError = new completamentoDatiResponse();
                responseError.success = false;
                responseError.message ='Errore integrazione completamento dati: il sistema non è riuscito a recuperare correttamente il metadata di configurazione della chiamata';
                return responseError;

            }
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_CompletamentoDatiWS', 'sendCompletamentoDati', '', e.getMessage(), String.valueOf(e.getLineNumber()), AQP_Constants.AQP_LOG_EXCEPTION_RT);
            completamentoDatiResponse responseErrorCt = new completamentoDatiResponse();
            responseErrorCt.success = false;
            responseErrorCt.message ='Errore imprevisto nell\'integrazione completamento dati';
            return responseErrorCt;
        }
    }


    public static complDatiRequestWrapper createReqCompletamentoDati(Id caseId) {
        complDatiRequestWrapper complDatiWr = new complDatiRequestWrapper();
        completamentoDatiRequest requestToSend = new completamentoDatiRequest();
        List<AQP_Completamento_Dati__c> complDatiDBList = [SELECT Id,AQP_Stato__c,AQP_Case__r.AQP_TICKET_ID__c, AQP_Modalit_Pagamento__c, AQP_Di_essere__c, AQP_Titolare__c, AQP_Essere_dal__c, AQP_Immobile__c, AQP_Numero_Concessione__c, AQP_Data_concessione__c, AQP_Comune_concessione__r.AQP_COMUNE__c, AQP_Fonti_alternative__c, AQP_Numero_componenti__c, AQP_Propriet_del_muro__c, AQP_Allaccio_Fogna__c,AQP_Numero_alla_fogna__c, AQP_Data_alla_fogna__c, AQP_Comune_alla_fogna__r.AQP_COMUNE__c, AQP_Sezione_Urbana__c, AQP_Foglio__c, AQP_Particella__c, AQP_Subalterno__c, AQP_No_Accatastato__c, AQP_Non_accatastabile__c, AQP_Rilascio_Info__c, AQP_Id_Callout__c FROM AQP_Completamento_Dati__c WHERE AQP_Case__c = :caseId AND AQP_Stato__c=:AQP_Constants.COMPLETAMENTODATI_STATO_CHIUSO LIMIT 1];

        if (!complDatiDBList.isEmpty()) {
            requestToSend.CaseNumber = complDatiDBList[0].AQP_Case__r.AQP_TICKET_ID__c;
            String idCallout = createIdCallout(complDatiDBList[0].AQP_Case__r.AQP_TICKET_ID__c);
            requestToSend.IdCallout = idCallout;
            requestToSend.ModPagamento = complDatiDBList[0].AQP_Modalit_Pagamento__c;
            requestToSend.Diessere = complDatiDBList[0].AQP_Di_essere__c;
            requestToSend.Titolare = complDatiDBList[0].AQP_Titolare__c;
            requestToSend.EssereDal = complDatiDBList[0].AQP_Essere_dal__c;
            requestToSend.Immobile = Integer.valueOf(complDatiDBList[0].AQP_Immobile__c);
            requestToSend.NumConc =String.valueOf(complDatiDBList[0].AQP_Numero_Concessione__c);
            requestToSend.DataConc = complDatiDBList[0].AQP_Data_concessione__c;
            requestToSend.ComuneConc = complDatiDBList[0].AQP_Comune_concessione__r.AQP_COMUNE__c;
            requestToSend.FontiAlternative = complDatiDBList[0].AQP_Fonti_alternative__c;
            requestToSend.NumComponenti = Integer.valueOf(complDatiDBList[0].AQP_Numero_componenti__c);
            requestToSend.PropMuro = complDatiDBList[0].AQP_Propriet_del_muro__c;
            requestToSend.AllaccioFogna = complDatiDBList[0].AQP_Allaccio_Fogna__c;
            requestToSend.NumAllaFo = complDatiDBList[0].AQP_Numero_alla_fogna__c;
            requestToSend.DataAllaFo = complDatiDBList[0].AQP_Data_alla_fogna__c;
            requestToSend.ComuneAllaFO = complDatiDBList[0].AQP_Comune_alla_fogna__r.AQP_COMUNE__c;
            requestToSend.SezUrbana = complDatiDBList[0].AQP_Sezione_Urbana__c;
            requestToSend.Foglio = complDatiDBList[0].AQP_Foglio__c;
            requestToSend.Particella = complDatiDBList[0].AQP_Particella__c;
            requestToSend.Subalterno = complDatiDBList[0].AQP_Subalterno__c;
            requestToSend.NoAccatastato = complDatiDBList[0].AQP_No_Accatastato__c? 'S':'N';
            requestToSend.NoAccatastabile = complDatiDBList[0].AQP_Non_accatastabile__c? 'S':'N';
            requestToSend.RilascioInfo = complDatiDBList[0].AQP_Rilascio_Info__c;
            complDatiWr.complDatiRequest = requestToSend;
            complDatiWr.complDatiRecord = complDatiDBList[0];
            complDatiWr.esitoRecuperoInfo = true;

        } else {
            AQP_ErrorLogUtility.createErrorLog('AQP_CompletamentoDatiWS', 'createResponseCompletamentoDati', '', 'Record di completamento dati non trovato', 'CaseId: ' + caseId, AQP_Constants.AQP_LOG_EXCEPTION_RT);
            complDatiWr.esitoRecuperoInfo = false;
        }
        return complDatiWr;
    }

    public static String createIdCallout(String ticketId) {
        String idCallout;
        Blob b = Crypto.GenerateAESKey(128);
        String h = EncodingUtil.ConvertTohex(b);
        idCallout=ticketId+h.substring(0, 10);
        return idCallout;
    }

    public static void bloccaModificaCompletamentoDati(AQP_Completamento_Dati__c cmdRec){
            cmdRec.AQP_Inviato_SAP__c=true;
            update cmdRec;
    }
    public static void aggiornaInfoTicket(Id caseId){
        List<Case> caseList = [SELECT Id FROM Case WHERE Id=:caseId LIMIT 1];
        if(!caseList.isEmpty()){
            caseList[0].AQP_Data_Completamento_Plico__c=System.today();
            caseList[0].AQP_Check_Scadenza_Preventivo__c = false;
            update caseList[0];
        }
    }
}