global with sharing class AQP_SchedulableAction implements Database.Batchable<SObject>, Schedulable, Database.AllowsCallouts {
    public string caseId { get; set; }
    public string method { get; set; }
    public string nomeIntegrazione { get; set; }
    static String integrazioneRiattivaMotore = 'AQP_Motore_Ritorno_Integrazione';
    public static Set<String> idsRecordTypeForIA66 = new Set<String>{ AQP_Constants.VOLTURA_RECORDTYPEID, AQP_Constants.INNOVAZIONE_CON_VOLTURA_RECORDTYPEID, AQP_Constants.INNOVAZIONE_CON_PREVENTIVO_RECORDTYPEID, AQP_Constants.INNOVAZIONE_SENZA_PREVENTIVO_RECORDTYPEID, AQP_Constants.NUOVO_CONTRATTO_RECORDTYPEID, AQP_Constants.NUOVO_ALLACCIO_RECORDTYPEID, AQP_Constants.RECESSO_RECORDTYPEID };

    global AQP_SchedulableAction(string casoId, string method, string nomeIntegrazione) {
        this.caseId = casoId;
        this.method = method;
        this.nomeIntegrazione = nomeIntegrazione;
    }

    global AQP_SchedulableAction(string casoId, string method) {
        this.caseId = casoId;
        this.method = method; 
    }

    public Database.QueryLocator start(Database.BatchableContext btc) {
        return Database.getQueryLocator(
            [
                SELECT Id
                FROM Case
                WHERE Id = :caseId
            ]
        );
    }

    public void execute(Database.BatchableContext btc, List<Case> cases) {
        if (method == 'chiusuraVoltura') {
            chiusuraVoltura(caseId);
        } else if (method == 'chiusuraCaseDomiciliazioneInvoke') {
            chiusuraCaseDomiciliazioneInvoke(caseId);
        } else if (method == 'appuntamentoManualeAutomatico') {
            appuntamentoManualeAutomatico(caseId);
        }
    }

    global void execute(SchedulableContext sc) {
        Database.executeBatch(new AQP_SchedulableAction(caseId, method));
        List<AsyncApexJob> aList = [SELECT CronTriggerId FROM AsyncApexJob WHERE Id = :sc.getTriggerId()];
        for (AsyncApexJob a : aList) {
            system.abortJob(a.CronTriggerId);
        }
    }

    public void appuntamentoManualeAutomatico(String caseId) {
        List<Case> cases = [
            SELECT id, RecordTypeId, AQP_Appuntamento_Concordato__c, Account.AQP_Cognome__c, Account.AQP_Nome__c, AQP_Categoria__c, AQP_Service_Point__r.AQP_Longitudine__c, AQP_Service_Point__r.AQP_Latitiudine__c, AQP_Macrocategoria__c, AQP_BillingAccount__r.AQP_Conto_Contrattuale__c, AQP_Service_Point__c, AQP_Service_Point__r.vlocity_cmt__PremisesId__c, AQP_Processo__c, CaseNumber, AQP_TICKET_ID__c, Account.AQP_Business_Partner__c, AQP_Contract__c, AQP_Contract__r.AQP_CA__c, ParentId, Parent.AQP_TICKET_ID__c, AQP_Data_richiesta__c, AQP_Tassonomia__c, AQP_Tassonomia__r.AQP_Tipo_Allaccio__c, AQP_Tassonomia__r.AQP_Tipo_Lavoro__c, AQP_Tassonomia__r.AQP_Tipo_Servizio__c, Account.AQP_Ragione_Sociale__c, Account.AQP_Indirizzo_Residenza__c, Contact.FirstName, Contact.LastName, Account.RecordType.DeveloperName, Account.Name, Account.AQP_Sesso__c, Account.AQP_Luogo_di_nascita__c, Account.AQP_Data_di_nascita__c, Account.AQP_Numero_Identificativo_Iscrizione__c, Account.AQP_Codice_Fiscale__c, Account.AQP_Codice_Fiscale_Numerico__c, Contact.Phone, Contact.AQP_Codice_Fiscale__c, AQP_Service_Point__r.vlocity_cmt__ServicePointNumber__c, Account.AQP_Indirizzo_Residenza__StateCode__s, Account.AQP_Email__c, Account.Fax, Account.AQP_Indirizzo_Residenza__PostalCode__s, Account.AQP_Cellulare__c, Account.AQP_Telefono__c, Account.AQP_Indirizzo_Residenza__CountryCode__s, Account.AQP_Indirizzo_Residenza__Street__s, Account.AQP_Indirizzo_Residenza__City__s
            FROM Case
            WHERE Id = :caseId
        ];
        String esito = aQP_GestioneAppUtilityController.getFirstDateAppAuto(cases[0]);
        if (esito == 'KO') {
            Map<String, Object> input = new Map<String, Object>();
            input.put('caseId', caseId);
            input.put('ritorno', esito);
            input.put('messaggio', 'Si è verificato un errore durante la presa appuntamento.');
            Map<String, Object> ipOutputErr = new Map<String, Object>();
            ipOutputErr = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(integrazioneRiattivaMotore, input, new Map<String, Object>());
        } else {
            AQP_ApexIntegrazioni.ConfermaAppuntamento(caseId);
        }
    }

    public void chiusuraCaseDomiciliazioneInvoke(String caseId) {
        Map<String, Object> ipOutputErr = new Map<String, Object>();
        Map<String, Object> input = new Map<String, Object>();
        String esitoChiusura = [SELECT Esito__c FROM Case WHERE Id = :caseId]?.Esito__c;
        if ('Negativo'.equalsIgnoreCase(esitoChiusura)) {
            input.put('caseId', caseId);
            input.put('ritorno', 'OK');
            ipOutputErr = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(integrazioneRiattivaMotore, input, new Map<String, Object>());
            return;
        }
        AQP_sendCaseToAQPTech.responseDomiciliazioneWrapper response = AQP_sendCaseToAQPTech.createRequestChiusuraDomiciliazione(caseId);
        input.put('caseId', caseId);
        input.put('ritorno', response.Esito);
        input.put('messaggio', String.isEmpty(response.DescrizioneEsito) ? response.InfoMessage?.errorDescription : response.DescrizioneEsito);
        // operazione AQP_Riattiva_Motore
        System.debug('getCreazioneLavoroReturn - chiamaRiattivaMotore: ' + integrazioneRiattivaMotore);
        ipOutputErr = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(integrazioneRiattivaMotore, input, new Map<String, Object>());
    }

    public void chiusuraVoltura(string caseId) {
        Map<String, Object> ipOutputErr = new Map<String, Object>();
        List<Case> caseList = [
            SELECT Id, Esito__c, AQP_Processo__c, AQP_Contract__c, AQP_Iban__c,AQP_Nuovo_Contratto__c, AQP_ContrattoOriginario__c, AQP_AccolloDebitoria__c, RecordTypeId, AQP_Abitato__c, AQP_DataAccolloDebitoria__c, ParentId, Parent.RecordType.DeveloperName, AQP_BillingAccount__c, AQP_Service_Point__r.Name, AQP_Service_Point__c, AccountId, AQP_Abitato__r.AQP_Conto_Terzi_Fogna__c, AQP_Abitato__r.AQP_Conto_Terzi_Idrico__c, AQP_BillingAccount__r.AQP_Conto_Contrattuale__c, Account.AQP_Business_Partner__c
            FROM Case
            WHERE Id = :caseId
            LIMIT 1
        ];
        Map<String, Object> input = new Map<String, Object>();
        if (caseList.isEmpty()) {
            input.put('caseId', caseId);
            input.put('ritorno', 'KO');
            input.put('messaggio', 'Case non trovato.');
            ipOutputErr = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(integrazioneRiattivaMotore, input, new Map<String, Object>());
            return;
        } else {
            Case c = caseList[0];
            if ('Negativo'.equalsIgnoreCase(c.Esito__c)) {
                /** [START MOD FI 07/11/2023-16:29]  @Author:f.irrissuto@almaviva.it @Description: chiamata al checkInnovazione **/
                Integer esitoNegativoCheckInnovazione = AQP_VolturaUtility.checkInnovazione(c);
                if (esitoNegativoCheckInnovazione == -1) {
                    AQP_ErrorLogUtility.createErrorLog('AQP_ApexEngineCallable', 'chiusuraVoltura', 'caseId: ' + caseId, 'Mancato sblocco del case di innovazione', 'check innovazione non andato a buon fine', 'AQP_Log_RT');
                    input.put('caseId', caseId);
                    input.put('ritorno', 'KO');
                    input.put('messaggio', 'La riattivazione dell\'innovazione non è andata a buon fine. Riprovare');
                    ipOutputErr = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(integrazioneRiattivaMotore, input, new Map<String, Object>());
                    return;
                }
                input.put('caseId', caseId);
                input.put('ritorno', 'OK');
                ipOutputErr = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(integrazioneRiattivaMotore, input, new Map<String, Object>());
                return;
                /** [END MOD FI]  @Author:f.irrissuto@almaviva.it @Description: fine chiamata al checkInnovazione **/
            } else {
                System.debug('***Chiusura Voltura 1');
                AQP_VolturaUtility.responseGetContrattoByImpianto response_static = AQP_VolturaUtility.callContrattoAttivo(c);
                //Contract contrAttivo 
                Contract contrAttivo = null;
                if(response_static!=null) {
                    contrAttivo = response_static.ctr;
                }
                if (contrAttivo == null) {
                    System.debug('***Chiusura Voltura 2');
                    input.put('caseId', caseId);
                    input.put('ritorno', 'KO');
                    input.put('messaggio', 'Non è stato trovato il Contratto Attivo in SAP. Riprovare');
                    ipOutputErr = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(integrazioneRiattivaMotore, input, new Map<String, Object>());
                    return;
                }
                /*if (!String.isEmpty(c.AQP_Iban__c)) {
                        System.debug('***Chiusura Voltura 3');
                        string esitoDom = AQP_VolturaUtility.callDomiciliazione(c);
                        if (esitoDom == 'KO') {
                            System.debug('***Chiusura Voltura 4');
                            input.put('caseId', caseId);
                            input.put('ritorno', 'KO');
                            input.put('messaggio', 'Si è verificato un problema durante la Domiciliazione verso SAP. Riprovare');
                            ipOutputErr = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(integrazioneRiattivaMotore, input, new Map<String, Object>());
                            return;
                        }
                    }*/
                try {
                    List<Contract> contracts = [SELECT id FROM Contract WHERE AQP_Numero_Contratto__c = :contrAttivo.AQP_Numero_Contratto__c];
                    if (contracts.size() > 0) {
                        contrAttivo = contracts[0];
                    } else {
                        insert contrAttivo;
                    }
                    if (c.AQP_Processo__c == AQP_Constants.NOME_PROCESSO_INNOVAZIONE_VOLTURA) {
                        if (c.AQP_Contract__c != contrAttivo.Id) {
                            c.AQP_Nuovo_Contratto__c = contrAttivo.Id;
                        } else {
                            input.put('caseId', caseId);
                            input.put('ritorno', 'KO');
                            input.put('messaggio', 'Il contratto ricevuto da sap non può essere quello presente già sul Case.');
                            ipOutputErr = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(integrazioneRiattivaMotore, input, new Map<String, Object>());
                            return;
                        }
                        update c;
                    } else {
                        if (c.AQP_BillingAccount__r.AQP_Conto_Contrattuale__c != response_static.Codice_CA || c.Account.AQP_Business_Partner__c != response_static.Codice_BP) {
                            input.put('caseId', caseId);
                            input.put('ritorno', 'KO');
                            input.put('messaggio', 'Il codice BP/CA ricevuto non corrisponde con quello presente sul case..');
                            ipOutputErr = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(integrazioneRiattivaMotore, input, new Map<String, Object>());
                            return;
                        } else if (c.AQP_Contract__c != contrAttivo.Id) {
                            if (c.AQP_Processo__c == AQP_Constants.NOME_PROCESSO_VOLTURA || c.AQP_Processo__c == AQP_Constants.NOME_PROCESSO_INNOVAZIONE_SENZA_PREVENTIVO) {
                                //[START MOD RM 08/05/2024]  @Author:r.mauriello@almaviva.it @Description: SYNC Sap Review Voltura
                                c.AQP_Nuovo_Contratto__c = contrAttivo.Id;
                            }
                            if (idsRecordTypeForIA66.contains(c.RecordTypeId) && String.isNotEmpty(c.AQP_Abitato__c)) {
                                if ((c.AQP_Abitato__r.AQP_Conto_Terzi_Idrico__c || c.AQP_Abitato__r.AQP_Conto_Terzi_Fogna__c)) {
                                    //c.AQP_Data_Avvio_Indicatore_IA66__c = Datetime.now();
                                }
                            }
                            update c;
                        } else {
                            input.put('caseId', caseId);
                            input.put('ritorno', 'KO');
                            input.put('messaggio', 'Il contratto ricevuto da sap non può essere quello Originario.');
                            ipOutputErr = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(integrazioneRiattivaMotore, input, new Map<String, Object>());
                            return;
                        }
                    }
                } catch (Exception e) {
                    input.put('caseId', caseId);
                    input.put('ritorno', 'KO');
                    input.put('messaggio', 'Si è verificato un problema durante la creazione del nuovo contratto. Riprovare');
                    AQP_ErrorLogUtility.createErrorLog('AQP_ApexEngineCallable', 'chiusuraVoltura', 'caseId: ' + caseId + ' - Contratto da inserire : ' + JSON.serialize(contrAttivo), e.getMessage(), 'creazione Contratto Voltura', 'AQP_Log_RT');
                    ipOutputErr = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(integrazioneRiattivaMotore, input, new Map<String, Object>());
                    return;
                }
                if ('TOTALE'.equalsIgnoreCase(c.AQP_AccolloDebitoria__c)) {
                    string IdTicketRC = AQP_VolturaUtility.createTicketRecuperoCrediti(c);
                }
                /** [START MOD FI 07/11/2023-16:29]  @Author:f.irrissuto@almaviva.it @Description: chiamata al checkInnovazione **/
                Integer esitoPositivoCheckInnovazione = AQP_VolturaUtility.checkInnovazione(c);
                System.debug('***Esito Check Innovazione: ' + esitoPositivoCheckInnovazione);
                if (esitoPositivoCheckInnovazione == -1) {
                    AQP_ErrorLogUtility.createErrorLog('AQP_ApexEngineCallable', 'chiusuraVoltura', 'caseId: ' + caseId, 'Mancato sblocco del case di innovazione', 'check innovazione non andato a buon fine', 'AQP_Log_RT');
                }
                /** [END MOD FI]  @Author:f.irrissuto@almaviva.it @Description: fine chiamata al checkInnovazione **/
            }
            input.put('caseId', caseId);
            input.put('ritorno', 'OK');
            ipOutputErr = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(integrazioneRiattivaMotore, input, new Map<String, Object>());
        }
    }

    global void finish(Database.BatchableContext BC) {
        // Get the ID of the AsyncApexJob representing this batch job from Database.BatchableContext.
        // Query the AsyncApexJob object to retrieve the current job's information.
        //AsyncApexJob a = [SELECT Id FROM AsyncApexJob WHERE Id = :BC.getJobId()];

        //then use the active job id and abort it
        //system.abortJob(a.id);
    }
}