@RestResource(urlMapping='/EsitoWf')
global with sharing class AQP_EsitoWFSapRestWS {
    global class EsitoRequest {
        public String CaseNumber { get; set; }
        public String IdCallout { get; set; }
        public String Numero_Preventivo { get; set; }
        public String Numero_OdV { get; set; }
        public String Numero_Fattura { get; set; }
        public String Numero_Fattura_Unica { get; set; }
        public String Codice_Impianto { get; set; }
        public String ADRNUMBER { get; set; }
        public List<UbicazioneApparecchiatura> Ubicazioni_Apparecchiature { get; set; }
        public String GruppoSAP { get; set; }
        public Date DataRegistrazioneFattura { get; set; }
        public String ContrattoAttivato { get; set; }
        public String ESITO { get; set; }
        public String CODESITO { get; set; }
        public String MESSAGGIO { get; set; }
        public String Codice_ZCOC { get; set; } //LDRAGO 20240125 MOD per gestire la possibilità che in Numero_Preventivo siano passati 2 valori
        public String BP { get; set; }
        public String CA { get; set; }
        public String FederationId { get; set; }
    }

    public class UbicazioneApparecchiatura {
        public String ID_Apparecchiatura { get; set; }
        public String ID_Ubicazione { get; set; }
    }
    global class EsitoResponse {
        public String ESITO { get; set; }
        public String CODESITO { get; set; }
        public String MESSAGGIO { get; set; }
    }
    public static Case caseToWork = new Case();
    private static Map<String, String> erroriMap;

    @HttpPost
    global static EsitoResponse post() {
        RestRequest RestCtxRequest = RestContext.request;
        EsitoRequest request = (EsitoRequest) JSON.deserialize(RestCtxRequest.requestBody.toString(), EsitoRequest.class);
        EsitoResponse resp = new EsitoResponse();

        try {
            if (request != null && request.ESITO != null) {
                resp.ESITO = 'OK';
                resp.CODESITO = request.IdCallout;
                resp.MESSAGGIO = 'Operazione eseguita correttamente';

                //LDRAGO 20240125 MOD per gestire la possibilità che in Numero_Preventivo siano passati 2 valori START
                //Si assume che il parametro Numero_Preventivo contenga Numero_Preventivo e Codice ZCOC separati da ";" e che la prima posizione sia riservata al Preventivo, la seconda alla ZCOC
                if (request.Numero_Preventivo != null && request.Numero_Preventivo.contains(';')) {
                    if (request.Numero_Preventivo.length() >= 2) {
                        List<String> slices = request.Numero_Preventivo.split(';');
                        request.Numero_Preventivo = slices[0];
                        if (slices.size() > 1) {
                            request.Codice_ZCOC = slices[1];
                        }
                    } else {
                        request.Numero_Preventivo = null;
                    }
                }
                //LDRAGO 20240125 MOD per gestire la possibilità che in Numero_Preventivo siano passati 2 valori END

                List<Case> caseList = [SELECT Id,AQP_Migrato__c,RecordTypeId, AQP_Contract__c, AQP_ContrattoOriginario__c, AQP_Impianto_Padre__c, AQP_Messaggio_WF_SAP__c, AQP_Service_Point__c, AQP_Data_Scadenza_MAV__c, ParentId, AccountId, Parent.AQP_Service_Point__c, AQP_Processo__c, AQP_BillingAccount__c, AQP_BillingAccount__r.AQP_CodiceCA__c,AQP_Abitato__c,AQP_Abitato__r.AQP_Conto_Terzi_Idrico__c,AQP_Abitato__r.AQP_Conto_Terzi_Fogna__c,Account.AQP_Record_Type_Bozza__c,Account.AQP_Business_Partner__c,AQP_BillingAccount__r.AQP_Record_Type_Bozza__c,AQP_Gruppo_Lavorazione__c,Account.RecordTypeId,AQP_BillingAccount__r.RecordTypeId,ContactId,Contact.AccountId,Parent.AQP_Processo__c,OwnerId FROM Case WHERE AQP_TICKET_ID__c = :request.CaseNumber];
                if (!caseList.isEmpty()) {
                    if(caseList[0].RecordTypeId == AQP_Constants.NUOVO_ALLACCIO_MIGRATO_RECORDTYPEID && caseList[0].AQP_Migrato__c == true){
                        List<Case> caseListWithStatus = [SELECT Id,Status,AQP_Migrato__c,RecordTypeId, AQP_Contract__c, AQP_ContrattoOriginario__c, AQP_Impianto_Padre__c, AQP_Messaggio_WF_SAP__c, AQP_Service_Point__c, AQP_Data_Scadenza_MAV__c, ParentId, AccountId, Parent.AQP_Service_Point__c, AQP_Processo__c, AQP_BillingAccount__c, AQP_BillingAccount__r.AQP_CodiceCA__c,AQP_Abitato__c,AQP_Abitato__r.AQP_Conto_Terzi_Idrico__c,AQP_Abitato__r.AQP_Conto_Terzi_Fogna__c FROM Case WHERE AQP_TICKET_ID__c = :request.CaseNumber];
                        if(!caseListWithStatus.isEmpty() && caseListWithStatus[0].Status==AQP_Constants.CASE_STATO_CHIUSO){
                        List<Case> caseNuovoContrattoList = [
                                SELECT Id, AQP_Contract__c, AQP_ContrattoOriginario__c, AQP_Impianto_Padre__c, AQP_Messaggio_WF_SAP__c, AQP_Service_Point__c, AQP_Data_Scadenza_MAV__c, ParentId, AccountId, Parent.AQP_Service_Point__c, AQP_Processo__c, AQP_BillingAccount__c, AQP_BillingAccount__r.AQP_CodiceCA__c,Parent.AQP_TICKET_ID__c,Status,AQP_Migrato__c,AQP_Abitato__c,AQP_Abitato__r.AQP_Conto_Terzi_Idrico__c,AQP_Abitato__r.AQP_Conto_Terzi_Fogna__c
                                FROM Case
                                WHERE Parent.AQP_TICKET_ID__c = :request.CaseNumber AND AQP_Processo__c =:AQP_Constants.NOME_PROCESSO_NUOVO_CONTRATTO AND Status !=: AQP_Constants.CASE_STATO_CHIUSO AND AQP_Migrato__c = TRUE
                                LIMIT 1
                        ];
                        if(!caseNuovoContrattoList.isEmpty()){
                            caseToWork = caseNuovoContrattoList[0];
                        }else{
                            resp.ESITO = 'KO';
                            resp.MESSAGGIO = 'Il sistema non è riuscito a recuperare nessun ticket di Nuovo Contratto associato al ticket: '+request.CaseNumber;
                            AQP_ErrorLogUtility.createErrorLog('AQP_EsitoWFSapRestWS', 'post', JSON.serialize(request), 'Il sistema non è riuscito a recuperare nessun ticket di Nuovo Contratto associato al ticket: '+request.CaseNumber, null, 'AQP_Log_RT');
                            return resp;
                        }
                        }else{
                            caseToWork = caseList[0];
                        }
                    }else{
                        caseToWork = caseList[0];
                    }
                    if(caseToWork.Id!=null){
                        List<Task_WFSAP__c> taskPadre = [SELECT id, AQP_Nome_WFSAP__c FROM Task_WFSAP__c WHERE AQP_idCallout__c = :request.IdCallout AND AQP_Case__c = :caseToWork.Id];
                        //TODO DIVIDERE NEI VARI RAMI - DA CONFERMARE LOGICA
                        //*RAMO  GESTIONE ESITO WF CEC/CONT
                        String esitoWfLavorato = request.ESITO;
                        if (request.ESITO == 'KO') {
                            //*CONTROLLIAMO SE IL SERVIZIO RICEVE IL GRUPPO SAP KO CEC/KO CONT
                            if (String.isNotEmpty(request.GruppoSAP)) {
                                if (request.GruppoSAP.equals(AQP_Constants.ESITO_WF_SAP_GRUPPO_SAP_CEC)) {
                                    esitoWfLavorato = AQP_Constants.ESITO_WF_SAP_KO_CEC;
                                } else if (request.GruppoSAP.equals(AQP_Constants.ESITO_WF_SAP_GRUPPO_SAP_CONT)) {
                                    esitoWfLavorato = AQP_Constants.ESITO_WF_SAP_KO_CONT;
                                }
                            } else {
                                esitoWfLavorato = 'KO';
                            }
                        }
                        if ((caseToWork.AQP_Processo__c == AQP_Constants.NOME_PROCESSO_NUOVO_CONTRATTO || caseToWork.AQP_Processo__c == AQP_Constants.NOME_PROCESSO_INNOVAZIONE_PREVENTIVO || caseToWork.AQP_Processo__c == AQP_Constants.NOME_PROCESSO_INNOVAZIONE_VOLTURA) && request.ESITO == 'OK' && !taskPadre.isEmpty() && taskPadre[0].AQP_Nome_WFSAP__c == 'AQP_InstalloEseguito') {
                            //taskPadre[0].AQP_Nome_WFSAP__c == 'wfSapContratto') {
                            if (String.isNotEmpty(request.ContrattoAttivato)) {
                                Contract c = new Contract();
                                c.AccountId = caseToWork.AQP_BillingAccount__c;
                                c.AQP_CA__c = caseToWork.AQP_BillingAccount__r.AQP_CodiceCA__c;
                                c.AQP_Numero_Contratto__c = request.ContrattoAttivato;
                                upsert c AQP_Numero_Contratto__c;
                                if (caseToWork.AQP_Processo__c == AQP_Constants.NOME_PROCESSO_NUOVO_CONTRATTO) {
                                    caseToWork.AQP_Contract__c = c.Id;
                                } else {
                                    caseToWork.AQP_Nuovo_Contratto__c = c.Id;
                                }
                                if (String.isNotEmpty(caseToWork.AQP_Abitato__c)) {
                                    if ((caseToWork.AQP_Abitato__r.AQP_Conto_Terzi_Idrico__c || caseToWork.AQP_Abitato__r.AQP_Conto_Terzi_Fogna__c)) {
                                        caseToWork.AQP_Data_Avvio_Indicatore_IA66__c = Datetime.now();
                                    }
                                }
                                //Impianto in stato installato START
                                vlocity_cmt__ServicePoint__c servP = [SELECT Id, AQP_Stato__c FROM vlocity_cmt__ServicePoint__c WHERE id = :caseToWork.AQP_Service_Point__c LIMIT 1];
                                servP.AQP_Stato__c = AQP_Constants.IMPIANTO_STATO_INSTALLATO;
                                update servP;
                                //Impianto in stato installato END
                            } else {
                                resp.ESITO = 'KO';
                                resp.MESSAGGIO = 'Errore: non è stato trovato il Contratto';
                                System.debug('Errore: non è stato trovato il Contratto');
                                AQP_ErrorLogUtility.createErrorLog('AQP_EsitoWFSapRestWS', 'post', JSON.serialize(request), 'Errore: non è stato trovato il Contratto', null, 'AQP_Log_RT');
                                return resp;
                            }
                        }

                        //*RAMO  CREAZIONE DELL'IMPIANTO
                        if (caseToWork.AQP_Service_Point__c == null && String.isNotEmpty(request.Codice_Impianto)) {
                            vlocity_cmt__ServicePoint__c imp = new vlocity_cmt__ServicePoint__c();
                            imp.Name = request.Codice_Impianto;
                            imp.AQP_Codice_Impianto__c = request.Codice_Impianto;
                            imp.vlocity_cmt__ServicePointNumber__c = request.Codice_Impianto;
                            imp.AQP_Stato__c = AQP_Constants.IMPIANTO_STATO_LIBERO;

                            if (caseToWork.AQP_Impianto_Padre__c != null) {
                                imp.AQP_Impianto_Padre__c = caseToWork.AQP_Impianto_Padre__c;
                                imp.AQP_Stato__c = AQP_Constants.IMPIANTO_STATO_NUOVO_ALLACCIO_FIGLIO_IN_CORSO;
                                caseToWork.AQP_Nuovo_Allaccio_Figlio__c=true;
                            }

                            if (request.ADRNUMBER != null) {
                                List<vlocity_cmt__Premises__c> premiseList = [
                                        SELECT id, vlocity_cmt__PremisesIdentifier__c
                                        FROM vlocity_cmt__Premises__c
                                        WHERE vlocity_cmt__PremisesIdentifier__c = :request.ADRNUMBER
                                        ORDER BY createdDate DESC
                                        LIMIT 1
                                ];

                                vlocity_cmt__Premises__c premiseToLink = new vlocity_cmt__Premises__c();
                                if (!premiseList.isEmpty()) {
                                    premiseToLink = premiseList[0];
                                } else {
                                    premiseToLink.vlocity_cmt__PremisesIdentifier__c = request.ADRNUMBER;
                                    premiseToLink.AQP_ADDRNUMBER__c = request.ADRNUMBER;
                                    insert premiseToLink;
                                }

                                imp.vlocity_cmt__PremisesId__c = premiseToLink.Id;
                                upsert imp AQP_Codice_Impianto__c;
                                caseToWork.AQP_Service_Point__c = imp.Id;
                                System.debug('Operazione effettuata correttamente');
                            } else {
                                resp.ESITO = 'KO';
                                resp.MESSAGGIO = 'Errore: non è stato trovato alcun Premise da associare al servicePoint';
                                System.debug('Errore: non è stato trovato alcun Premise da associare al servicePoint');
                                AQP_ErrorLogUtility.createErrorLog('AQP_EsitoWFSapRestWS', 'post', JSON.serialize(request), 'Errore: non è stato trovato alcun Premise da associare al servicePoint', null, 'AQP_Log_RT');
                                return resp;
                            }
                        }
                        //[START MOD RM 06/10/2023]  @Author:r.mauriello@almaviva.it @Description: GESTIONE GIORNI SCADENZA FATTURA
                        if (caseToWork.AQP_Data_Scadenza_MAV__c == null && request.DataRegistrazioneFattura != null) {
                            AQP_Scadenza_Preventivo__mdt configBatch = AQP_Scadenza_Preventivo__mdt.getInstance('ScadenzaFattura');
                            if (configBatch != null && configBatch.Giorni_Scadenza_Preventivo__c != null) {
                                Date dataRicezioneFattura = request.DataRegistrazioneFattura;
                                caseToWork.AQP_Data_Registrazione_Fattura__c = dataRicezioneFattura;
                                caseToWork.AQP_Data_Scadenza_MAV__c = dataRicezioneFattura.addDays(Integer.valueOf(configBatch.Giorni_Scadenza_Preventivo__c));
                            }
                        }
                        //[END MOD RM 06/10/2023] @Author:r.mauriello@almaviva.it @Description:GESTIONE GIORNI SCADENZA FATTURA

                        //[START MOD RM 12/10/2023]  @Author:r.mauriello@almaviva.it @Description:Ribaltamento campi integrazione sul case
                        if(String.isNotEmpty(request.Numero_Fattura_Unica)){
                            caseToWork.AQP_Numero_Fattura_Unica__c = request.Numero_Fattura_Unica;
                        }
                        if(String.isNotEmpty(request.Numero_OdV)){
                            caseToWork.AQP_Numero_OdV__c =request.Numero_OdV;
                        }
                        if(String.isNotEmpty(request.Numero_Fattura)){
                            caseToWork.AQP_Numero_Fattura__c = request.Numero_Fattura;
                        }
                        if(String.isNotEmpty(request.Numero_Preventivo)){
                            caseToWork.AQP_Numero_Preventivo__c = request.Numero_Preventivo;
                        }
                        if(String.isNotEmpty(request.Codice_ZCOC)){
                            caseToWork.AQP_Codice_ZCOC__c = request.Codice_ZCOC;
                        }
                        //[END MOD RM 12/10/2023] @Author:r.mauriello@almaviva.it @Description:GESTIONE GIORNI SCADENZA FATTURA
                        if(caseToWork.AQP_Processo__c == AQP_Constants.NOME_PROCESSO_VOLTURA){
                            if(request.ESITO == 'OK'){
                                List<Account> accountToUpd = new List<Account>();
                                List<Account> accountToDel = new List<Account>();
                                //Ramo -BP e Clonazione Contact
                                if(String.isNotEmpty(request.BP) && String.isNotEmpty(caseToWork.AccountId)){
                                    Account BPAccInstance = checkEsistenzaAccount(request.BP,'BP');
                                    if (BPAccInstance != null && BPAccInstance.Id != null) {
                                        Account accBozzaBPToDelete = caseToWork.Account;
                                        caseToWork.AccountId = BPAccInstance.Id;
                                        caseToWork.AQP_SkipTrigger__c=true;
                                        if(accBozzaBPToDelete.RecordTypeId.equals(AQP_Constants.bozzaAccountRecordTypeId)){
                                            accBozzaBPToDelete.AQP_Bozza_da_Eliminare__c = true;
                                            accountToDel.add(accBozzaBPToDelete);
                                        }
                                    }else{
                                        BPAccInstance = caseToWork.Account;
                                        BPAccInstance.AQP_Business_Partner__c = request.BP;
                                        if(String.isNotEmpty(caseToWork.Account.AQP_Record_Type_Bozza__c)){
                                            Id BPAccountRecId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get(caseToWork.Account.AQP_Record_Type_Bozza__c).getRecordTypeId();
                                            caseToWork.Account.RecordTypeId =BPAccountRecId;
                                        }
                                        accountToUpd.add(BPAccInstance);
                                    }
                                    //Gestione CONTACT
                                    if(String.isNotEmpty(caseToWork.ContactId) && String.isNotEmpty(BPAccInstance.Id)){
                                        Contact contactToUpd = caseToWork.Contact;
                                        contactToUpd.AccountId= BPAccInstance.Id;
                                        update contactToUpd;
                                    }
                                }
                                //Ramo -CA
                                if(String.isNotEmpty(request.CA) && String.isNotEmpty(caseToWork.AQP_BillingAccount__c)){
                                    Account CAAccInstance = checkEsistenzaAccount(request.CA,'CA');
                                    if (CAAccInstance != null && CAAccInstance.Id != null) {
                                        Account accBozzaCAToDelete = caseToWork.AQP_BillingAccount__r;
                                        caseToWork.AQP_BillingAccount__c = CAAccInstance.Id;
                                        caseToWork.AQP_SkipTrigger__c=true;
                                        if(accBozzaCAToDelete.RecordTypeId.equals(AQP_Constants.bozzaAccountRecordTypeId)){
                                            accBozzaCAToDelete.AQP_Bozza_da_Eliminare__c = true;
                                            accountToDel.add(accBozzaCAToDelete);
                                        }
                                    }else{
                                        CAAccInstance = caseToWork.AQP_BillingAccount__r;
                                        CAAccInstance.Name = request.CA;
                                        CAAccInstance.AQP_Conto_Contrattuale__c = request.CA;
                                        CAAccInstance.AQP_SkipTech__c = true;
                                        if(String.isNotEmpty(CAAccInstance.AQP_Record_Type_Bozza__c)){
                                            Id CAAccountRecId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get(CAAccInstance.AQP_Record_Type_Bozza__c).getRecordTypeId();
                                            CAAccInstance.RecordTypeId =CAAccountRecId;
                                        }
                                        accountToUpd.add(CAAccInstance);
                                    }
                                    // CONTRATTO
                                    if (String.isNotEmpty(request.ContrattoAttivato)) {
                                        Contract c = new Contract();
                                        c.AccountId = CAAccInstance.Id;
                                        c.AQP_CA__c = request.CA;
                                        c.AQP_Numero_Contratto__c = request.ContrattoAttivato;
                                        upsert c AQP_Numero_Contratto__c;
                                        caseToWork.AQP_Nuovo_Contratto__c = c.Id;
                                    }
                                }
                                if(!accountToUpd.isEmpty()){
                                    update accountToUpd;
                                }
                                update caseToWork;
                                //Gestione Eventuale Case Recupero Crediti Accollo e Innovazione Voltura
                                List<Case> caseCorrelatiToUpd = new List<Case>();
                                List<Case> caseAccollo = [SELECT Id,AccountId,AQP_BillingAccount__c,parent.AccountId,parent.AQP_BillingAccount__c from Case WHERE AQP_Processo__c = 'RecuperoCreditiAccollo' AND ParentId = :caseToWork.Id];
                                if(!caseAccollo.isEmpty()){
                                    caseAccollo[0].AccountId=caseAccollo[0].Parent.AccountId;
                                    caseAccollo[0].AQP_BillingAccount__c=caseAccollo[0].Parent.AQP_BillingAccount__c;
                                    caseCorrelatiToUpd.add(caseAccollo[0]);
                                }
                                if(String.isNotEmpty(caseToWork.ParentId) && caseToWork.Parent.AQP_Processo__c =='InnovazioneVoltura'){
                                    Case caseInn = caseToWork.Parent;
                                    caseInn.AccountId=caseToWork.AccountId;
                                    caseInn.AQP_BillingAccount__c=caseToWork.AQP_BillingAccount__c;
                                    caseCorrelatiToUpd.add(caseInn);
                                }
                                if(!caseCorrelatiToUpd.isEmpty()){
                                    update caseCorrelatiToUpd;
                                }
                                if(!accountToDel.isEmpty()){
                                    Set<Id> accToDeleteSet = new Set<Id>();
                                    update accountToDel;
                                    for(Account acc: accountToDel){
                                        accToDeleteSet.add(acc.Id);
                                    }
                                    if(!accToDeleteSet.isEmpty()){
                                        deleteBozzeAsync(accToDeleteSet);
                                    }
                                }
                            }else if(request.ESITO == 'KO'){
                                esitoWfLavorato = 'KO';
                                Boolean reassigned = false;
                                if (String.isNotEmpty(request.FederationId)) {
                                    List<User> userList = [SELECT Id, FederationIdentifier FROM User WHERE FederationIdentifier = :request.FederationId LIMIT 1];
                                    if (!userList.isEmpty()) {
                                        caseToWork.OwnerId = userList[0].Id;
                                        reassigned = true;
                                    }
                                }
                                if (!reassigned) {
                                    Boolean ownerSportelloFlag = false;
                                    List<User> userOwnList = [SELECT Id, UserType FROM User WHERE Id=:caseToWork.OwnerId];
                                    if(!userOwnList.isEmpty() && userOwnList[0].UserType == 'PowerPartner'){
                                        ownerSportelloFlag =true;
                                    }
                                    if (caseToWork.AQP_Gruppo_Lavorazione__c.equalsIgnoreCase('Compartimento SER') || caseToWork.AQP_Gruppo_Lavorazione__c.equalsIgnoreCase('SER') || caseToWork.AQP_Gruppo_Lavorazione__c.equalsIgnoreCase('AQP AMS CRM') || ownerSportelloFlag) {
                                        List<Group> queueList = [SELECT Id FROM Group WHERE DeveloperName = 'Compartimento_BackOffice' AND Type = 'Queue' LIMIT 1];
                                        if (!queueList.isEmpty()) {
                                            caseToWork.OwnerId = queueList[0].Id;
                                        }
                                    } else {
                                        caseToWork.Status = AQP_Constants.CASE_STATO_ASSEGNATO;
                                    }
                                }
                            }
                        }
                        if (caseToWork.AQP_Processo__c == AQP_Constants.NOME_PROCESSO_RECUPERO_CREDITI_ACCOLLO) {
                            if (request.ESITO == 'KO' && String.isNotEmpty(request.CODESITO)) {
                                String tipologiaErrore = recuperaTipologiaErrore(request.CODESITO);
                                if (tipologiaErrore == 'KO_UNKNOWN_CODE') {
                                    AQP_ErrorLogUtility.createErrorLog('AQP_EsitoWFSapRestWS', 'recuperaTipologiaErrore', JSON.serialize(request), 'Codice errore SAP non mappato: ' + request.CODESITO, null, 'AQP_Log_RT'); // aspetto sia sempre mappato
                                }
                                esitoWfLavorato = tipologiaErrore;
                            }
                        }
                        //[START MOD RM 06/11/2023]  @Author:r.mauriello@almaviva.it @Description: Messaggio di ritorno inviato da sap
                            caseToWork.AQP_Messaggio_WF_SAP__c = request.MESSAGGIO;
                        //[END MOD RM 06/11/2023] @Author:r.mauriello@almaviva.it @Description: Messaggio di ritorno inviato da sap
                        update caseToWork;
                        riattivaMotoreEsitoWF(caseToWork.Id, esitoWfLavorato, AQP_Constants.ESITO_WF_ATTESA);
                        createTaskEsitoWF(request, resp, caseToWork.Id);
                        /** [START MOD FI 13/10/2023-16:24]  @Author:f.irrissuto@almaviva.it @Description: chiusura causale **/
                        if (esitoWfLavorato == 'OK') {
                            chiusuraCausaleAttesa(caseToWork.Id);
                        }
                        /** [END MOD FI]  @Author:f.irrissuto@almaviva.it @Description: chiusura causale **/
                        AQP_ErrorLogUtility.createErrorLog('AQP_EsitoWFSapRestWS', 'post', JSON.serialize(request), JSON.serialize(resp), '151', 'AQP_Log_RT');
                        return resp;
                    }else{
                        resp.ESITO = 'KO';
                        resp.MESSAGGIO = 'Errore: il sistema non è riuscito a recuperare il ticket da elaborare  con numero: ' + request.CaseNumber;
                        System.debug('Errore: il sistema non è riuscito a recuperare il ticket da elaborare  con numero: ' + request.CaseNumber);
                        AQP_ErrorLogUtility.createErrorLog('AQP_EsitoWFSapRestWS', 'post', JSON.serialize(request), 'Errore: il sistema non è riuscito a recuperare il ticket da elaborare con numero: '+ request.CaseNumber, null, 'AQP_Log_RT');
                        return resp;
                    }
                } else {
                    resp.ESITO = 'KO';
                    resp.MESSAGGIO = 'Errore: non è stato trovato alcun case con numero ticket: '+request.CaseNumber;
                    System.debug('Errore: non è stato trovato alcun case con numero ticket:'+request.CaseNumber);
                    AQP_ErrorLogUtility.createErrorLog('AQP_EsitoWFSapRestWS', 'post', JSON.serialize(request), 'Errore: non è stato trovato alcun case con numero', null, 'AQP_Log_RT');
                    return resp;
                }
            } else {
                resp.ESITO = 'KO';
                resp.MESSAGGIO = 'Errore: non è stato inviato alcun valore di Esito';
                return resp;
            }
        } catch (Exception ex) {
            resp.ESITO = 'KO';
            resp.MESSAGGIO = 'KO: ' + ex.getMessage();
            AQP_ErrorLogUtility.createErrorLog('AQP_EsitoWFSapRestWS', 'post', JSON.serialize(request), ex.getMessage(), String.valueOf(ex.getLineNumber()), 'AQP_Log_RT');
        }
        return resp;
    }

    public static void createTaskEsitoWF(EsitoRequest request, EsitoResponse response, String caseId) {
        //TODO COLLEGARE IDCALLOUT PER COLLEGARE TASK ESITO WF CON IL TASK ESITO NUOVO
        //#Carmine O' Producer
        List<Task_WFSAP__c> taskPadre = [SELECT id FROM Task_WFSAP__c WHERE AQP_idCallout__c = :request.IdCallout AND AQP_Case__c = :caseId];

        List<Task_WFSAP__c> wfSapTaskList = new List<Task_WFSAP__c>();
        Task_WFSAP__c tskEsito = new Task_WFSAP__c();
        //#Carmine O' Producer
        if (taskPadre.size() > 0) {
            tskEsito.AQP_Task_Chiamata__c = taskPadre.get(0).Id;
        }
        //#Carmine O' Producer
        tskEsito.AQP_Nome_WFSAP__c = 'EsitoWfSap';
        tskEsito.AQP_Request__c = JSON.serialize(request);
        tskEsito.AQP_Response__c = JSON.serialize(response);
        tskEsito.AQP_idCallout__c = request.IdCallout;
        tskEsito.AQP_Case__c = caseId;
        tskEsito.AQP_Esito__c = response.ESITO;
        wfSapTaskList.add(tskEsito);
        insert wfSapTaskList;
    }

    /**
     * [START MOD FI 13/10/2023-14:54]  @Author:f.irrissuto@almaviva.it @Descrition: chiusura causale attesa esito WF
     *
     * @param caseId
     **/
    public static void chiusuraCausaleAttesa(Id caseId) {
        List<AQP_Causale_d_attesa__c> causAttList = [SELECT Id, AQP_Causale__c, AQP_Stato_Causale__c, AQP_Data_Chiusura__c, AQP_Case__c, CreatedDate FROM AQP_Causale_d_attesa__c WHERE AQP_Case__c = :caseId AND AQP_Stato_Causale__c = :AQP_Constants.CAUSALE_ATTESA_STATO_APERTA AND AQP_Causale__c LIKE '%WF SAP%' ORDER BY CreatedDate DESC];
        if (!causAttList.isEmpty()) {
            for (AQP_Causale_d_attesa__c c : causAttList) {
                c.AQP_Data_Chiusura__c = Datetime.now();
                c.AQP_chiusura_automatica__c = true;
                c.AQP_Stato_Causale__c = AQP_Constants.CAUSALE_ATTESA_STATO_CHIUSA;
            }
            try {
                update causAttList;
            } catch (Exception e) {
                AQP_ErrorLogUtility.createErrorLog('AQP_EsitoWFSapRestWS', 'chiusuraCausaleAttesa', 'caseId: ' + caseId, e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            }
        }
    }
    /** [END MOD FI]  @Author:f.irrissuto@almaviva.it @Description: chiusura causale attesa esito WF **/
    @future(callout=true)
    public static void riattivaMotoreEsitoWF(String caseId, String esito, String nomeInt) {
        Map<String, Object> ipOutput = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(AQP_Constants.AQP_RIATTIVA_MOTORE_IP, new Map<String, Object>{ 'caseId' => caseId, 'ritorno' => esito, 'nomeIntegrazione' => nomeInt }, new Map<String, Object>());
        if (ipOutput.containsKey('false') && ipOutput.get('false') == true) {
            system.debug('ERROR IN AQP_EsitoWFSapRestWS - AQP_Riattiva_Motore:' + ipOutput.get('result'));
            AQP_ErrorLogUtility.createErrorLogForCase('AQP_EsitoWFSapRestWS', 'riattivaMotoreEsitoWF', 'Case id: '+ caseId + ' *** Esito: '+esito+' *** nomeInt: '+nomeInt, JSON.serialize(ipOutput), '273', caseId, 'AQP_Log_RT');
        }
    }
    private static String recuperaTipologiaErrore(String codErrore) {
        String esitoReturn ='KO_UNKNOWN_CODE';
        List<AQP_Gestione_Errori_KO_WF_SAP_RecCred__mdt> gestioneErroriSAPList = [SELECT AQP_Tipologia_Errore__c, AQP_Descrizione__c ,AQP_Codice_Errore__c FROM AQP_Gestione_Errori_KO_WF_SAP_RecCred__mdt WHERE AQP_Codice_Errore__c = :codErrore LIMIT 1];
        if (!gestioneErroriSAPList.isEmpty()) {
            esitoReturn = gestioneErroriSAPList[0].AQP_Tipologia_Errore__c;
        }
        return esitoReturn;
    }

    private static Account checkEsistenzaAccount(String codiceAccount, String tipologiaAccount){
        List<Account> accToRetList = new List<Account>();
        if(tipologiaAccount == 'BP'){
            accToRetList = [SELECT Id,AQP_Business_Partner__c,RecordTypeId FROM Account WHERE AQP_Business_Partner__c=:codiceAccount LIMIT 1];
        }else if(tipologiaAccount =='CA'){
            accToRetList = [SELECT Id,AQP_Conto_Contrattuale__c,RecordTypeId,AQP_CodiceCA__c FROM Account WHERE AQP_Conto_Contrattuale__c=:codiceAccount LIMIT 1];
        }
        if (!accToRetList.isEmpty()) {
            return accToRetList[0];
        }
        return null;
    }
    @future
    public static void deleteBozzeAsync(Set<Id> accountIds) {
        try {
            if(!accountIds.isEmpty()){
                //Eliminazione Account Bozza
                List<Account> accountsToDelete = [SELECT Id,RecordTypeId,AQP_Bozza_da_Eliminare__c FROM Account WHERE RecordTypeId=:AQP_Constants.bozzaAccountRecordTypeId AND AQP_Bozza_da_Eliminare__c = TRUE AND Id IN :accountIds];
                if(!accountsToDelete.isEmpty()) {
                    delete accountsToDelete;
                    System.debug('Bozze Account eliminate: ' + accountsToDelete.size());
                }
            }
        } catch(DmlException e) {
            System.debug('Errore cancellazione asincrona bozza: ' + e.getMessage());
            AQP_ErrorLogUtility.createErrorLog('AQP_EsitoWFSapRestWS', 'deleteAccBozzeAsync',e.getStackTraceString(), e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
        }
    }
}