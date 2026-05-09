public with sharing class AQP_CheckLetturaService {

    public class LetturaRequestWrapper {
        public CheckLetturaInput letturaRequest { get; set; }
        public Boolean esitoRecuperoInfo { get; set; }
    }

    public class CheckLetturaInput {
        public Date DataLettura { get; set; }
        public String Lettura { get; set; }
        public String Impianto { get; set; }
        public String Matricola { get; set; } 
    }

    public class CheckLetturaOutput {
        public String ESITO { get; set; }
        public String ID_CALLOUT { get; set; }
        public String ID_OGGETTO { get; set; }
        public List<T_MSG> T_MSG { get; set; }
        public String errorMessage { get; set; }
    }

    public class T_MSG {
        public String CODESITO { get; set; }
        public String MSGNR { get; set; }
        public String TEXT { get; set; }
    }

    @AuraEnabled
    public static CheckLetturaOutput SendLetturaDati(Id caseId) {
        LetturaRequestWrapper requestWrapper = createReqLettura(caseId);

        if (requestWrapper == null || requestWrapper.letturaRequest == null || !requestWrapper.esitoRecuperoInfo) {
            CheckLetturaOutput errorOutput = new CheckLetturaOutput();
            errorOutput.ESITO = 'KO';
            errorOutput.errorMessage = 'Informazioni per la chiamata Check Lettura incomplete o non disponibili.';
            return errorOutput;
        }

        HttpRequest req = new HttpRequest();
        AQP_Integrazioni__c settings = AQP_Integrazioni__c.getInstance('AQP_CheckLettura');
        String fullUrl = settings.AQP_Path__c +'?sap-client=600'+'&DataLettura=' + EncodingUtil.urlEncode(String.valueOf(requestWrapper.letturaRequest.DataLettura), 'UTF-8') + '&Lettura=' + EncodingUtil.urlEncode(requestWrapper.letturaRequest.Lettura, 'UTF-8')+ '&Impianto=' + EncodingUtil.urlEncode(requestWrapper.letturaRequest.Impianto, 'UTF-8')+ '&Matricola=' + EncodingUtil.urlEncode(requestWrapper.letturaRequest.Matricola, 'UTF-8');
        req.setEndpoint(fullUrl);
        req.setTimeout(Integer.valueOf(settings.AQP_Timeout__c));
        req.setMethod(settings.AQP_Method__c);
        if (settings.isMock__c) {
            req.setHeader('x-mock-response-name', settings.AQP_Client_Id__c);
        } else {
            req.setHeader('client_id', settings.AQP_Client_Id__c);
            req.setHeader('client_secret', settings.AQP_Client_Secret__c);
        }
        Http http = new Http();
        HttpResponse res;
        try {
            res = http.send(req);
        } catch (Exception e) {
            CheckLetturaOutput errorOutput = new CheckLetturaOutput();
            errorOutput.ESITO = 'KO';
            errorOutput.errorMessage = createTaskWFSAP(caseId,fullUrl,JSON.serialize(errorOutput),errorOutput);
            AQP_ErrorLogUtility.createErrorLog('AQP_CheckLetturaService', 'SendLetturaDati', '', e.getMessage(), String.valueOf(e.getLineNumber()), AQP_Constants.AQP_LOG_EXCEPTION_RT);
            return errorOutput;
        }
        if (res.getStatusCode() >= 200 && res.getStatusCode() <= 299) {
            CheckLetturaOutput output = (CheckLetturaOutput) JSON.deserialize(res.getBody(), CheckLetturaOutput.class);
            if(output.ESITO.endsWithIgnoreCase('OK')){
                output.ESITO = 'OK';
                output.errorMessage = createTaskWFSAP(caseId,fullUrl,JSON.serialize(output),output);
            }else if(output.ESITO.endsWithIgnoreCase('KO')){
                output.errorMessage = createTaskWFSAP(caseId,fullUrl,JSON.serialize(output),output);
                output.ESITO = 'LetturaKO';
            }else{
                output.ESITO = 'KO';
                output.errorMessage = output.errorMessage = createTaskWFSAP(caseId,fullUrl,JSON.serialize(output),output);
            }
            AQP_ErrorLogUtility.createErrorLog('AQP_CheckLetturaService', 'SendLetturaDati', JSON.serialize(requestWrapper.letturaRequest),res.getBody(), '0', 'AQP_Log_RT');
            return output;
        } else {
            CheckLetturaOutput errorOutput = new CheckLetturaOutput();
            errorOutput.ESITO = 'KO';
            errorOutput.errorMessage = createTaskWFSAP(caseId,fullUrl,JSON.serialize(errorOutput),errorOutput);
            String responseLog = 'StatusCode: ' + res.getStatusCode() + ' - Status: ' + res.getStatus() + ' - Body: ' + res.getBody();
            AQP_ErrorLogUtility.createErrorLog('AQP_CheckLetturaService', 'SendLetturaDati', JSON.serialize(requestWrapper.letturaRequest),responseLog, '0', 'AQP_Log_RT');
            return errorOutput;
        }
    }

    public static LetturaRequestWrapper createReqLettura(Id caseId) {
    LetturaRequestWrapper wrapper = new LetturaRequestWrapper();
    CheckLetturaInput input = new CheckLetturaInput();

    Case caso = [
        SELECT Id, AQP_Service_Point__r.AQP_Codice_Impianto__c,AQP_Lettura_Volt__c, AQP_Data_Lettura_Volturante__c, AQP_Service_Point__c,AQP_Matricola_Contatore_Volt__c
        FROM Case
        WHERE Id = :caseId
        LIMIT 1
    ];

    String servicePoint = caso.AQP_Service_Point__c;

    if (String.isNotBlank(servicePoint)) {
        input.DataLettura = caso.AQP_Data_Lettura_Volturante__c.addDays(-1);
        input.Lettura = String.valueOf(caso.AQP_Lettura_Volt__c);
        input.Impianto = (caso.AQP_Service_Point__r != null) ? caso.AQP_Service_Point__r.AQP_Codice_Impianto__c : '';
        input.Matricola = caso.AQP_Matricola_Contatore_Volt__c;

        Boolean allFieldsPresent =
            input.DataLettura != null &&
            String.isNotBlank(input.Lettura) &&
            String.isNotBlank(input.Impianto) &&
            String.isNotBlank(input.Matricola);

        if (allFieldsPresent) {
            wrapper.letturaRequest = input;
            wrapper.esitoRecuperoInfo = true;
        } else {
            wrapper.letturaRequest = null;
            wrapper.esitoRecuperoInfo = false;
        }
    } else {
        // In case servicePoint is blank
        wrapper.letturaRequest = null;
        wrapper.esitoRecuperoInfo = false;
    }

    return wrapper;
}

    public static String createTaskWFSAP(Id caseId,String req,String resp,CheckLetturaOutput respCheckLettura){
        String messageRet='';
        Task_WFSAP__c ts = new Task_WFSAP__c();
        ts.AQP_Request__c = req;
        ts.AQP_Response__c = resp;
        ts.AQP_idCallout__c = respCheckLettura.ID_CALLOUT;
        ts.AQP_Case__c = caseId;
        ts.AQP_Esito__c = respCheckLettura.ESITO;
        ts.AQP_Nome_WFSAP__c = 'Check Lettura';
        insert ts;
        if(respCheckLettura.ESITO.equalsIgnoreCase('KO') && respCheckLettura.T_MSG!=null){
            messageRet = 'Sono stati rilevati i seguenti errori:<br/><br/><ul>';
            for (T_MSG tmsg : respCheckLettura.T_MSG) {
                messageRet += '<li>' + tmsg.TEXT + '</li>';
            }
        }
        return messageRet;
    }
}