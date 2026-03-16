/**************
 *
 *
 *    *Authors: Raffaele Mauriello
 *    *Description:
 *    *Data: 22/09/2023
 *    *TestClass
 *
 *
 *************/

public with sharing class AQP_ChiusuraAnticipataSapWS {
    public class chiusuraAnticipataRequest {
        public List<CaseInfo> caseList { get; set; }
    }

    public class caseInfo {
        public String CaseNumber { get; set; }
        public String TipoDocScaduto { get; set; } //P: preventivo  F:Fattura
        public String NumDocumento { get; set; }
        public String Impianto { get; set; } //Obbligatorio per nuovo allaccio padre
    }

    public class chiusuraResponse {
        public String ESITO { get; set; }
        public String ID_CALLOUT { get; set; }
        public String ID_OGGETTO { get; set; }
        public String CASENUMBER { get; set; }
        public List<T_MSG> T_MSG { get; set; }
    }

    public class T_MSG {
        public String CODESITO { get; set; }
        public String MSGNR { get; set; }
        public String TEXT { get; set; }
    }

    public class chiusuraAnticipataResponse {
        public List<ChiusuraResponse> ChiusuraResponse { get; set; }
    }

    //[START MOD RM 22/09/2023]  @Author:r.mauriello@almaviva.it @Description: Comunica a sap di chiudera la catena tecnica. In firma inviare P o F
    public static chiusuraAnticipataResponse chiusuraAnticipataSapBulk(List<Case> caseList, String tipoDocumento) {
        System.debug('$CURRENTFILE----------------START-------');
        chiusuraAnticipataResponse chiusuraRespList = new chiusuraAnticipataResponse();
        HttpRequest req = new HttpRequest();
        try {
            if (!caseList.isEmpty()) {
                Http h = new Http();
                AQP_Chiusura_Anticipata_WS__mdt chiusuraAnticipataSAP = AQP_Chiusura_Anticipata_WS__mdt.getInstance('ChiusuraAnticipata');
                if (chiusuraAnticipataSAP != null && String.isNotBlank(chiusuraAnticipataSAP.endpoint__c) && chiusuraAnticipataSAP.timeout__c != null) {
                    String endpoint = chiusuraAnticipataSAP.endpoint__c;
                    Integer timeout = Integer.valueOf(chiusuraAnticipataSAP.timeout__c);
                    req.setEndpoint(endpoint);
                    req.setTimeout(timeout);
                    req.setHeader('client_id', chiusuraAnticipataSAP.ClientId__c);
                    req.setHeader('client_secret', chiusuraAnticipataSAP.ClientSecret__c);
                    req.setHeader('Content-Type', 'application/json');
                    req.setMethod('POST');

                    //*Creo il body
                    chiusuraAnticipataRequest chiusReq = new chiusuraAnticipataRequest();
                    List<CaseInfo> cInfoList = new List<CaseInfo>();
                    for (Case c : caseList) {
                        CaseInfo cInfo = new CaseInfo();
                        cInfo.CaseNumber = c.AQP_TICKET_ID__c;
                        cInfo.TipoDocScaduto = tipoDocumento;
                        if (tipoDocumento.equals('P')) {
                            cInfo.NumDocumento = c.AQP_Numero_Preventivo__c;
                        } else if (!String.isBlank(c.AQP_Numero_Fattura__c)) {
                            cInfo.NumDocumento = c.AQP_Numero_Fattura__c;
                        } else {
                            cInfo.NumDocumento = c.AQP_Numero_Fattura_Unica__c;
                        }
                        //cInfo.NumDocumento = tipoDocumento.equals('P') ? c.AQP_Numero_Preventivo__c : c.AQP_Numero_Fattura__c;
                        //[START MOD RM 23/04/2024]  @Author:r.mauriello@almaviva.it @Description: BG-001275 Nel caso InnPreventivo non inviare impianto
                        if (!c.AQP_Processo__c.equalsIgnoreCase(AQP_Constants.NOME_PROCESSO_INNOVAZIONE_PREVENTIVO)) {
                            cInfo.Impianto = c.AQP_Service_Point__r.AQP_Codice_Impianto__c;
                        }

                        cInfoList.add(cInfo);
                    }
                    chiusReq.caseList = cInfoList;
                    System.debug('Request: ' + JSON.serialize(chiusReq));
                    req.setBody(JSON.serialize(chiusReq));

                    // Send the request, and return a response
                    HttpResponse res = h.send(req);
                    System.debug('Response ' + (res.getBody()));
                    System.debug('Code: ' + res.getStatus());
                    chiusuraRespList = (chiusuraAnticipataResponse) System.JSON.deserialize(res.getBody(), chiusuraAnticipataResponse.class);
                    AQP_ErrorLogUtility.createErrorLog('AQP_ChiusuraAnticipataSapWS', 'chiusuraAnticipataSapBulk', String.valueOf(req.getBody()), string.valueOf(res.getBody()), '81', 'AQP_Log_RT');
                    return chiusuraRespList;
                }
            }
            return chiusuraRespList;
        } catch (Exception e) {
            System.debug('Exception : ' + e.getMessage() + ' at line : ' + e.getLineNumber());
            AQP_ErrorLogUtility.createErrorLog('AQP_ChiusuraAnticipataSapWS', 'chiusuraAnticipataSapBulk', '', e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            return chiusuraRespList;
        }
    }

    //[START MOD RM 29/03/2024]  @Author:r.mauriello@almaviva.it @Description: Chiusura anticipata SAP per Nuovo Contratto - causale Geocall o START
    public static chiusuraAnticipataResponse chiusuraAnticipataSapNuovoContratto(List<Case> caseList, String tipoDocumento) {
        System.debug('chiusuraAnticipataSapNuovoContratto----------------START-------');
        chiusuraAnticipataResponse chiusuraRespList = new chiusuraAnticipataResponse();
        HttpRequest req = new HttpRequest();
        try {
            if (!caseList.isEmpty()) {
                Http h = new Http();
                AQP_Chiusura_Anticipata_WS__mdt chiusuraAnticipataSAP = AQP_Chiusura_Anticipata_WS__mdt.getInstance('ChiusuraAnticipata');
                if (chiusuraAnticipataSAP != null && String.isNotBlank(chiusuraAnticipataSAP.endpoint__c) && chiusuraAnticipataSAP.timeout__c != null) {
                    String endpoint = chiusuraAnticipataSAP.endpoint__c;
                    Integer timeout = Integer.valueOf(chiusuraAnticipataSAP.timeout__c);
                    req.setEndpoint(endpoint);
                    req.setTimeout(timeout);
                    req.setHeader('client_id', chiusuraAnticipataSAP.ClientId__c);
                    req.setHeader('client_secret', chiusuraAnticipataSAP.ClientSecret__c);
                    req.setHeader('Content-Type', 'application/json');
                    req.setMethod('POST');

                    //*Creo il body
                    chiusuraAnticipataRequest chiusReq = new chiusuraAnticipataRequest();
                    List<CaseInfo> cInfoList = new List<CaseInfo>();
                    //LDRAGO MOD 20242903 chiusura anticipata SAP per Nuovo Contratto - causale Geocall o START
                    for (Case c : caseList) {
                        CaseInfo cInfo = new CaseInfo();
                        cInfo.CaseNumber = c.AQP_TICKET_ID__c;
                        cInfo.TipoDocScaduto = tipoDocumento;
                        cInfoList.add(cInfo);
                    }

                    chiusReq.caseList = cInfoList;
                    System.debug('Request: ' + JSON.serialize(chiusReq));
                    req.setBody(JSON.serialize(chiusReq));

                    // Send the request, and return a response
                    HttpResponse res = h.send(req);
                    chiusuraRespList = (chiusuraAnticipataResponse) System.JSON.deserialize(res.getBody(), chiusuraAnticipataResponse.class);
                    if (chiusuraRespList != null && chiusuraRespList.ChiusuraResponse != null && chiusuraRespList.ChiusuraResponse[0].ESITO != null && chiusuraRespList.ChiusuraResponse[0].ESITO.equalsIgnoreCase('OK')) {
                        caseList[0].ParentId = null;
                        List<vlocity_cmt__ServicePoint__c> servP = [SELECT id, AQP_Stato__c FROM vlocity_cmt__ServicePoint__c WHERE id = :caseList[0].AQP_Service_Point__c LIMIT 1];
                        if (!servP.isEmpty()) {
                            servP[0].AQP_Stato__c = AQP_Constants.IMPIANTO_STATO_LIBERO;
                            update servP[0];
                        }
                        update caseList[0];
                    }
                    AQP_ErrorLogUtility.createErrorLog('AQP_ChiusuraAnticipataSapWS', 'chiusuraAnticipataSapBulk', String.valueOf(req.getBody()), string.valueOf(res.getBody()), '81', 'AQP_Log_RT');
                    return chiusuraRespList;
                }
            }
            return chiusuraRespList;
        } catch (Exception e) {
            System.debug('Exception : ' + e.getMessage() + ' at line : ' + e.getLineNumber());
            AQP_ErrorLogUtility.createErrorLog('AQP_ChiusuraAnticipataSapWS', 'chiusuraAnticipataSapBulk', '', e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            return chiusuraRespList;
        }
    }
}