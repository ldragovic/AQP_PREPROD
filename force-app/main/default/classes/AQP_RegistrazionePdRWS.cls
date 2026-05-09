public with sharing class AQP_RegistrazionePdRWS {

    public class RegistrazionePdRRequest {
        //OBBLIGATORI
        public String CaseNumber;
        public String IdCallout;
        public List<FatturaReq> FATTURE;
        public String Pdr;
        public Date DataInizio;
        public Date DataRichiesta;
        public String BP;
        public String CA;
        public String BloccoCA;
        public String Email;
        //FACOLTATIVI
        public String NRate;
        // Campi NON utilizzati
        public String CAPdestinatario;
        public String CAPintestatario;
        public String DenominazDest;
        public String IndDest;
        public String LocalitaDest;
        public String LocalitaInt;
        public String ProvDest;
        public String ProvInt;
    }
    public class RegistrazionePdRResponse {
        public String ESITO;
        public String ID_CALLOUT;
        public String ID_OGGETTO;
        public List<T_MSG> T_MSG;
        public Boolean success { get; set; }
        public String message { get; set; }
    }
    public class FatturaReq {
        public String Fattura;
    }

    public class T_MSG {
        public String CODESITO;
        public String MSGNR;
        public String TEXT;
    }
    public static List<String> missingFieldList;

    public static RegistrazionePdRResponse sendRegistrazionePdR(Id caseId) {
        RegistrazionePdRResponse response = new RegistrazionePdRResponse();
        RegistrazionePdRRequest request = createReqRegistrazionePdR(caseId);
        try {
            if (hasMissingRequiredFields(request)) {
                response.ESITO = 'KO';
                response.success = false;
                response.message = 'Informazioni per la chiamata Registrazione PdR incomplete o non disponibili ' + missingFieldList;
                return response;
            }
            HttpRequest httpRequest = new HttpRequest();
            Http http = new Http();
            AQP_Integrazioni__c settings = AQP_Integrazioni__c.getInstance('AQP_RegistrazionePdR');
            httpRequest.setEndpoint(settings.AQP_Path__c);
            httpRequest.setTimeout(Integer.valueOf(settings.AQP_Timeout__c));
            httpRequest.setMethod(settings.AQP_Method__c);
            if (settings.isMock__c) {
                httpRequest.setHeader('x-mock-response-name', settings.AQP_Client_Id__c);
            } else {
                httpRequest.setHeader('Content-Type', 'application/json');
                httpRequest.setHeader('client_id', settings.AQP_Client_Id__c);
                httpRequest.setHeader('client_secret', settings.AQP_Client_Secret__c);
            }
            httpRequest.setBody(JSON.serialize(request));
            HttpResponse res = http.send(httpRequest);
            if (res.getStatusCode() >= 200 && res.getStatusCode() <= 299) {
                String responseBody = res.getBody();
                RegistrazionePdRResponse responseApi = (RegistrazionePdRResponse) JSON.deserialize(responseBody, RegistrazionePdRResponse.class);
                if (responseApi.ESITO == 'OK') {
                    responseApi.success = true;
                    responseApi.message = createTaskWFSAP(caseId, JSON.serialize(request), JSON.serialize(responseApi), responseApi);
                    updateCaseDataInizio(caseId,request.DataInizio);
                    AQP_ErrorLogUtility.createErrorLog('AQP_RegistrazionePdRWS', 'sendRegistrazionePdR', JSON.serialize(request), JSON.serialize(responseApi), '0', 'AQP_Log_RT');
                    return responseApi;
                } else {
                    responseApi.success = false;
                    responseApi.message = createTaskWFSAP(caseId, JSON.serialize(request), JSON.serialize(responseApi), responseApi);
                    AQP_ErrorLogUtility.createErrorLog('AQP_RegistrazionePdRWS', 'sendRegistrazionePdR', JSON.serialize(request), JSON.serialize(responseApi), '0', 'AQP_Log_RT');
                    return responseApi;
                }
            } else {
                AQP_ErrorLogUtility.createErrorLog('AQP_RegistrazionePdRWS', 'sendRegistrazionePdR', JSON.serialize(request), res.getBody(), '', AQP_Constants.AQP_LOG_EXCEPTION_RT);
                RegistrazionePdRResponse responseError = new RegistrazionePdRResponse();
                responseError.ESITO = 'KO';
                responseError.success = false;
                responseError.message = createTaskWFSAP(caseId, JSON.serialize(request), res.getBody(), responseError);
                return responseError;
            }

        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_RegistrazionePdRWS', 'sendRegistrazionePdR', '', e.getMessage(), String.valueOf(e.getLineNumber()), AQP_Constants.AQP_LOG_EXCEPTION_RT);
            response.ESITO = 'KO';
            response.success = false;
            response.message = createTaskWFSAP(caseId, JSON.serialize(request), JSON.serialize(response), response);
            return response;
        }


    }

    private static RegistrazionePdRRequest createReqRegistrazionePdR(Id caseId) {
        RegistrazionePdRRequest req = new RegistrazionePdRRequest();
        List<Case> caseList = [SELECT Id, AQP_TICKET_ID__c, Account.AQP_Business_Partner__c, AQP_BillingAccount__r.AQP_Conto_Contrattuale__c, AQP_Fatture_in_mora__c, AQP_Data_richiesta__c, AQP_Email_Ricontatto__c, AQP_Data_Inizio__c,Origin FROM Case WHERE Id = :caseId];
        if (!caseList.isEmpty()) {
            req.CaseNumber = caseList[0].AQP_TICKET_ID__c;
            req.DataRichiesta = Date.valueOf(caseList[0].AQP_Data_richiesta__c);
            req.Email = caseList[0].AQP_Email_Ricontatto__c != null ? caseList[0].AQP_Email_Ricontatto__c : null;
            req.IdCallout = createIdCallout(caseId);
            req.BP = caseList[0].Account.AQP_Business_Partner__c != null ? caseList[0].Account.AQP_Business_Partner__c : null;
            req.CA = caseList[0].AQP_BillingAccount__r.AQP_Conto_Contrattuale__c != null ? caseList[0].AQP_BillingAccount__r.AQP_Conto_Contrattuale__c : null;
            req.BloccoCA = caseList[0].AQP_Fatture_in_mora__c ? 'X' : null;
            if (UserInfo.getUserType() == 'PowerPartner' || caseList[0].Origin == 'WEB' || caseList[0].Origin == 'APP') {
                List<BusinessHours> bhList = [SELECT Id, Name FROM BusinessHours WHERE Name = 'AQP_Giorni_Solari' LIMIT 1];
                if(!bhList.isEmpty()){
                    Long dayInMilliseconds = ((Long) 5) * (Long) 24 * 60 * 60 * 1000;
                    Datetime dt = BusinessHours.add(bhList[0].Id, System.now(), dayInMilliseconds);                    
                    req.DataInizio = dt.date();
                }
            }else{
                req.DataInizio = caseList[0].AQP_Data_Inizio__c != null ? caseList[0].AQP_Data_Inizio__c : null;
            }
            List<FatturaReq> fattureReqList = new List<FatturaReq>();
            List<Fattura__c> fattureList = [
                    SELECT Id, AQP_Numero_Rate__c, AQP_Data_Inizio_PDR__c, AQP_Numero_Fattura__c, AQP_Modello_PDR__c, recordTypeId, AQP_CheckedPDR__c
                    FROM Fattura__c
                    WHERE Case__c = :caseId AND RecordTypeId IN (
                            :AQP_Constants.FATTURE_RATEIZZAZIONE_RECORDTYPEID,
                            :AQP_Constants.PDR_RATEIZZAZIONE_RECORDTYPEID
                    )
            ];
            if (!fattureList.isEmpty()) {
                for (Fattura__c fatt : fattureList) {
                    if (fatt.recordTypeId == AQP_Constants.FATTURE_RATEIZZAZIONE_RECORDTYPEID && fatt.AQP_CheckedPDR__c) {
                        FatturaReq ftq = new FatturaReq();
                        ftq.FATTURA = fatt.AQP_Numero_Fattura__c;
                        fattureReqList.add(ftq);
                    } else if (fatt.recordTypeId == AQP_Constants.PDR_RATEIZZAZIONE_RECORDTYPEID) {
                        req.Pdr = fatt.AQP_Modello_PDR__c;
                        req.NRate = String.valueOf(fatt.AQP_Numero_Rate__c);
                    }
                }
            }
            req.FATTURE = fattureReqList;
        }
        return req;
    }
    public static Boolean hasMissingRequiredFields(RegistrazionePdRRequest req) {

        Map<String, Object> fieldsToCheck = new Map<String, Object>{
                'CaseNumber' => req.CaseNumber,
                'IdCallout' => req.IdCallout,
                'FATTURE' => req.FATTURE,
                'Pdr' => req.Pdr,
                'BP' => req.BP,
                'CA' => req.CA,
                'DataRichiesta' => req.DataRichiesta,
                'Email' => req.Email
        };
        List<String> missingFields = new List<String>();
        for (String fieldName : fieldsToCheck.keySet()) {
            Object val = fieldsToCheck.get(fieldName);
            if (val == null || (val instanceof String && String.isBlank((String) val))) {
                missingFields.add(fieldName);
            }
        }
        if (!missingFields.isEmpty()) {
            System.debug('Missing required fields: ' + missingFields);
            missingFieldList = missingFields;
            return true;
        } else {
            return false;
        }
    }

    public static String createTaskWFSAP(Id caseId, String req, String resp, RegistrazionePdRResponse respRegPdr) {
        String messageRet = '';
        Task_WFSAP__c ts = new Task_WFSAP__c();
        ts.AQP_Request__c = req;
        ts.AQP_Response__c = resp;
        ts.AQP_idCallout__c = respRegPdr.ID_CALLOUT != null ? respRegPdr.ID_CALLOUT : null;
        ts.AQP_Case__c = caseId;
        ts.AQP_Esito__c = respRegPdr.ESITO;
        ts.AQP_Nome_WFSAP__c = 'Registrazione PdR';
        insert ts;
        if (respRegPdr.ESITO.equalsIgnoreCase('KO') && respRegPdr.T_MSG != null) {
            messageRet = 'Sono stati rilevati i seguenti errori:<br/><br/><ul>';
            for (T_MSG tmsg : respRegPdr.T_MSG) {
                messageRet += '<li>' + tmsg.TEXT + '</li>';
            }
            messageRet += '</ul>';
        }
        return messageRet;
    }
    public static String createIdCallout(String ticketId) {
        String idCallout;
        Blob b = Crypto.GenerateAESKey(128);
        String h = EncodingUtil.ConvertTohex(b);
        idCallout = ticketId + h.substring(0, 10);
        return idCallout;
    }
    private static void updateCaseDataInizio(Id caseId, Date dataInizio) {
        if (dataInizio == null){
            return;
        }
        Case c = new Case(
                Id = caseId,
                AQP_Data_Inizio__c = dataInizio
        );

        update c;
    }
}