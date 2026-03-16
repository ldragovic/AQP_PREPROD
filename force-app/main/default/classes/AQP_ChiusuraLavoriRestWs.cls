@RestResource(urlMapping='/ChiusuraLavori')
global with sharing class AQP_ChiusuraLavoriRestWs {
    global class ChiusuraRequest {
        public String TicketNumber { get; set; }
        public String NumeroPreventivo { get; set; }
        public String NumeroFatturaSALDO { get; set; }
        public List<ImpiantoFiglio> Impianti_figli { get; set; }
    }

    public class ImpiantoFiglio {
        public String Cod_Impianto { get; set; }
        public String ID_UbicazioneOggAllac { get; set; } //LO ASSOCIO AL PREMISE?
    }

    global class ChiusuraResponse {
        public String ESITO { get; set; }
        public String CODESITO { get; set; }
        public String MESSAGGIO { get; set; }
    }
    public static List<vlocity_cmt__ServicePoint__c> spListUpToDB = new List<vlocity_cmt__ServicePoint__c>();
    public static List<vlocity_cmt__ServicePoint__c> spListInsToDB = new List<vlocity_cmt__ServicePoint__c>();

    @HttpPost
    global static ChiusuraResponse post() {
        RestRequest RestCtxRequest = RestContext.request;
        ChiusuraRequest request = (ChiusuraRequest) JSON.deserialize(RestCtxRequest.requestBody.toString(), ChiusuraRequest.class);

        ChiusuraResponse resp = new ChiusuraResponse();
        System.debug('Request: ' + request);
        try {
            resp.ESITO = 'KO';
            resp.CODESITO = '401';
            List<Case> caseList = [
                    SELECT Id, AQP_Numero_Fattura_Saldo__c, AQP_Numero_Preventivo__c, AQP_Numero_Fattura__c, AQP_Service_Point__c, AQP_Service_Point__r.vlocity_cmt__PremisesId__c, AQP_Stato_Preventivo__c,AQP_Service_Point__r.AQP_Codice_Impianto__c
                    FROM Case
                    WHERE AQP_TICKET_ID__c = :request.TicketNumber
            ];
            if (!caseList.isEmpty()) {
                caseList[0].AQP_Numero_Preventivo__c = request.NumeroPreventivo;
                caseList[0].AQP_Numero_Fattura_Saldo__c = request.NumeroFatturaSALDO.split(';')[0];
                caseList[0].AQP_Stato_Preventivo__c = 'ULTI';
                string dataString = request.NumeroFatturaSALDO.split(';')[1];
                if (String.isNotEmpty(dataString)) {
                    Date dataFattura = Date.valueOf(dataString.split(' ')[0]);
                    caseList[0].AQP_Data_chiusura_Lavori__c = dataFattura;
                } else {
                    caseList[0].AQP_Data_chiusura_Lavori__c = Date.today();
                }
                update caseList;
                if (request.Impianti_figli != null) {
                    // ho dei figli in ingresso
                    if (!request.Impianti_figli.isEmpty()) {
                        Map<String, ImpiantoFiglio> impiantiMap = new Map<String, ImpiantoFiglio>();
                        for (ImpiantoFiglio imp : request.Impianti_figli) {
                            impiantiMap.put(imp.Cod_Impianto, imp);
                        }
                        if (!impiantiMap.isEmpty()) {
                            List<vlocity_cmt__ServicePoint__c> spList = [SELECT Id,AQP_Codice_Impianto__c,vlocity_cmt__PremisesId__c FROM vlocity_cmt__ServicePoint__c WHERE AQP_Codice_Impianto__c IN :impiantiMap.keySet()];
                            if(!spList.isEmpty()){
                                // ho impianti a sistema
                                Map<String,vlocity_cmt__ServicePoint__c> spListMap = new Map<String,vlocity_cmt__ServicePoint__c>();
                                for(vlocity_cmt__ServicePoint__c sp: spList){
                                    spListMap.put(sp.AQP_Codice_Impianto__c,sp);
                                }
                                if (!spListMap.isEmpty() && spListMap.size() != impiantiMap.size()) {
                                    // ho impianti a sistema, ma non tutti presenti -> aggiorno quelli che ho e inserisco i nuovi
                                    for (String codImp : impiantiMap.keySet()) {
                                        if(spListMap.containsKey(codImp)){
                                            //esiste a sistema
                                            gestioneImpiantoFiglioHandl(impiantiMap.get(codImp),false,caseList[0],spListMap.get(codImp).Id);
                                        }else{
                                            // non esiste a sistema
                                            gestioneImpiantoFiglioHandl(impiantiMap.get(codImp),true,caseList[0],null);
                                        }
                                    }
                                } else if (!spListMap.isEmpty() && spListMap.size() == impiantiMap.size()) {
                                    // ho impianti a sistema -> li aggiorno ma non resetto lo stato
                                    for (String codImp : impiantiMap.keySet()) {
                                        gestioneImpiantoFiglioHandl(impiantiMap.get(codImp),false,caseList[0],spListMap.get(codImp).Id);
                                    }
                                }
                            }else{
                                // è vuota -> non ho alcun impianto a sistema, creali
                                for (String codImp : impiantiMap.keySet()) {
                                    gestioneImpiantoFiglioHandl(impiantiMap.get(codImp),true,caseList[0],null);
                                }
                            }
                            if(!spListInsToDB.isEmpty()){
                                insert spListInsToDB;
                            }
                            if(!spListUpToDB.isEmpty()){
                                update spListUpToDB;
                            }
                        }
                    }
                }
                resp.ESITO = 'OK';
                resp.CODESITO = '200';
                resp.MESSAGGIO = 'Operazione effettuata correttamente.';

                riattivaMotoreChiusuraLavori(caseList[0].Id);
            } else {
                resp.MESSAGGIO = 'Errore nessun ticket trovato con numero: ' + request.TicketNumber;
            }
        } catch (Exception e) {
            resp.Esito = 'KO';
            resp.MESSAGGIO = 'Errore. Operazione non riuscita a causa di: ' + e.getMessage();
        }
        AQP_ErrorLogUtility.createErrorLog('AQP_ChiusuraLavoriRestWs', 'post', JSON.serialize(request), JSON.serialize(resp), '82', 'AQP_Log_RT');
        return resp;
    }

    //TODO SPEZZARE TRANSAZIONI MOTORE
    @future(callout=true)
    public static void riattivaMotoreChiusuraLavori(String caseId) {
        String ritornoIp = 'OK';
        Map<String, Object> ipOutput = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(AQP_Constants.AQP_RIATTIVA_MOTORE_IP, new Map<String, Object>{
                'caseId' => caseId, 'ritorno' => ritornoIp, 'nomeIntegrazione' => AQP_Constants.ESITO_CHIUSURA_LAVORI
        }, new Map<String, Object>());
    }


    public static void gestioneImpiantoFiglioHandl(ImpiantoFiglio impFiglio,Boolean isIns, Case c, Id idImp){
        vlocity_cmt__ServicePoint__c sp = new vlocity_cmt__ServicePoint__c();
        sp.Name = impFiglio.Cod_Impianto;
        sp.AQP_Impianto_Padre__c = c.AQP_Service_Point__c;
        sp.AQP_Codice_Impianto__c = impFiglio.Cod_Impianto;
        sp.vlocity_cmt__ServicePointNumber__c = impFiglio.Cod_Impianto;
        sp.vlocity_cmt__PremisesId__c = c.AQP_Service_Point__r.vlocity_cmt__PremisesId__c;
        sp.AQP_Oggetto_Allacciamento__c = impFiglio.ID_UbicazioneOggAllac;
        if(isIns){
            sp.AQP_Stato__c = AQP_Constants.IMPIANTO_STATO_LIBERO;
            spListInsToDB.add(sp);
        }else{
            sp.Id=idImp;
            spListUpToDB.add(sp);
        }
    }
}