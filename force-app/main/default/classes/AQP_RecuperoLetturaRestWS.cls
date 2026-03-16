/**************
 *
 *
 *    *Authors: Raffaele Mauriello
 *    *Description: Classe per recuperare la lettura del contatore. SAP_WS_LETT_CONT
 *    *Data: 26/07/2023
 *    *TestClass
 *
 *
 *************/
public with sharing class AQP_RecuperoLetturaRestWS {
    public class letturaRequest {
        @AuraEnabled
        public String NUMERO_CONTRATTO { get; set; } //* Number or String
        @AuraEnabled
        public String DATA_FINE_VALIDITA { get; set; } //*Date or String?
        @AuraEnabled
        public String OPERATORE { get; set; } //*Cosa serve dell'operatore?
    }

    public class letturaObj {
        @AuraEnabled
        public String v_zwstand { get; set; } //* Number or String
        @AuraEnabled
        public String adat { get; set; } //* Number or String
        @AuraEnabled
        public String Motivazione { get; set; }
    }
    public class letturaResponse {
        @AuraEnabled
        public List<letturaObj> Lettura { get; set; }
        @AuraEnabled
        public Boolean success { get; set; }
    }

    @AuraEnabled
    public static letturaResponse getLetturaContatore(String contractNumber, String contractEndDate, String caseId) {
        try {
            Http h = new Http();
            HttpRequest req = new HttpRequest();
            AQP_Ultima_Lettura_WS__mdt ultimaLettConfig = AQP_Ultima_Lettura_WS__mdt.getInstance('UltimaLettura');
            if (ultimaLettConfig != null && String.isNotBlank(ultimaLettConfig.endpoint__c) && ultimaLettConfig.timeout__c != null) {
                String endpoint = ultimaLettConfig.endpoint__c;
                Integer timeout = Integer.valueOf(ultimaLettConfig.timeout__c);
                req.setEndpoint(endpoint + '/LetturaContatore');
                req.setTimeout(timeout);
                req.setMethod('POST');

                letturaRequest reqBodyLettura = new letturaRequest();
                reqBodyLettura.NUMERO_CONTRATTO = contractNumber;
                reqBodyLettura.DATA_FINE_VALIDITA = contractEndDate;
                reqBodyLettura.OPERATORE = UserInfo.getUserId();
                req.setBody(JSON.serialize(reqBodyLettura));

                HttpResponse res = h.send(req);
                System.debug('Response ' + (res.getBody()));
                System.debug('Code: ' + res.getStatus());
                if (res.getStatusCode() == 200) {
                    letturaResponse response = (letturaResponse) JSON.deserialize(res.getBody(), letturaResponse.class);
                    response.success = true;
                    return response;
                } else {
                    letturaResponse responseError = new letturaResponse();
                    responseError.success = false;
                    return responseError;
                }
            } else {
                AQP_ErrorLogUtility.createErrorLog('AQP_RecuperoLetturaRestWS', 'getLetturaContatore', '', 'Metadata UltimaLettura WS non configurato', '', AQP_Constants.AQP_LOG_EXCEPTION_RT);
                return null;
                //  throw new AuraHandledException('Errore: processo non configurato correttamente. Contattare l\'amministratore di sistema');
            }
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_RecuperoLetturaRestWS', 'getLetturaContatore', '', e.getMessage(), String.valueOf(e.getLineNumber()), AQP_Constants.AQP_LOG_EXCEPTION_RT);
            return null;
            // throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static letturaRequest getContractInfo(String caseId) {
        try {
            if (!String.isBlank(caseId)) {
                List<Case> caseList = [SELECT id, AQP_Contract__c, AQP_Contract__r.EndDate FROM Case WHERE Id = :caseId];
                if (!caseList.isEmpty()) {
                    letturaRequest datiContratto = new letturaRequest();
                    datiContratto.NUMERO_CONTRATTO = caseList[0].AQP_Contract__c;
                    datiContratto.DATA_FINE_VALIDITA = String.valueOf(caseList[0].AQP_Contract__r.EndDate);
                    return datiContratto;
                }
            }
            return null;
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_RecuperoLetturaRestWS', 'getContractInfo', '', e.getMessage(), String.valueOf(e.getLineNumber()), AQP_Constants.AQP_LOG_EXCEPTION_RT);
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static void updateCaseLettura(String caseId, String valoreLettura, String dataLettura, String motivazione) {
        try {
            if (!String.isBlank(caseId) && !String.isBlank(valoreLettura) && !String.isBlank(dataLettura)) {
                List<Case> caseList = [SELECT id, AQP_Lettura_Contatore__c, AQP_Data_Ultima_Lettura_Contatore__c FROM Case WHERE Id = :caseId];
                for (Case c : caseList) {
                    c.AQP_Lettura_contatore_SAP__c = Decimal.valueOf(valoreLettura);
                    c.AQP_Data_Ultima_lettura_SAP__c = Date.valueOf(dataLettura);
                    c.AQP_Motivazione_Lettura__c = motivazione;
                }
                update caseList;
            }
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_RecuperoLetturaRestWS', 'updateCaseLettura', '', e.getMessage(), String.valueOf(e.getLineNumber()), AQP_Constants.AQP_LOG_EXCEPTION_RT);
            throw new AuraHandledException(e.getMessage());
        }
    }
}