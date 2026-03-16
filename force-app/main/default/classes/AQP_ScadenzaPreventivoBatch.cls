public with sharing class AQP_ScadenzaPreventivoBatch implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts {
    public class Comunicazione {
        Case caso { get; set; }
        String subject { get; set; }
        String body { get; set; }
    }
    public class InformazioniTicket {
        String caseId { get; set; }
        List<VariabileTemplate> varTemplList { get; set; }
    }
    public class VariabileTemplate {
        String label { get; set; }
        String value { get; set; }
    }
    public class InformazioniIndirizzi {
        Map<String, AQP_Stradario__c> codTrattoViaStradarioMap { get; set; }
        Map<String, String> comuneProvinciaMap { get; set; }
    }

    public static Date dataRimozione;
    public static Date dataRimozioneUpperLimit;
    public static String caseStatus;
    public static String nuovoAllaccioId;
    public static String innovazionePreventivoId;
    public static String volturaInnovazionePreventivoId;
    List<Case> caseToClose = new List<Case>();
    List<Case> caseDaInstradareList = new List<Case>();

    public Database.QueryLocator start(Database.BatchableContext BC) {
        nuovoAllaccioId = AQP_Constants.NUOVO_ALLACCIO_RECORDTYPEID;
        innovazionePreventivoId = AQP_Constants.INNOVAZIONE_CON_PREVENTIVO_RECORDTYPEID;
        volturaInnovazionePreventivoId = AQP_Constants.INNOVAZIONE_CON_VOLTURA_RECORDTYPEID;

        List<String> recordTypeList = new List<String>();
        recordTypeList.add(nuovoAllaccioId);
        recordTypeList.add(innovazionePreventivoId);
        recordTypeList.add(volturaInnovazionePreventivoId);

        caseStatus = 'Chiuso';
        String fields = 'Id,AQP_Step__c,RecordTypeId,AQP_ModificaImpianto__c,ParentId,AQP_ChiusuraSAP__c,AQP_Notifica_Scadenza_Preventivo__c,AQP_Service_Point__r.AQP_Codice_Impianto__c,AQP_TICKET_ID__c,Status,AQP_Email_Ricontatto__c,AQP_Fase__c,AQP_OrdineOperazione__c,AQP_Numero_Preventivo__c, AQP_Data_Invio_Preventivo__c,AQP_Data_Scadenza_Preventivo__c,AQP_Processo__c,AQP_Tipologia__c, AQP_Sottocategoria__c, AQP_Categoria__c,AQP_Preventivo_Scaduto__c,ClosedDate,Account.Name,AQP_Service_Point__r.vlocity_cmt__InstallationType__c,';
        String fields2='(SELECT Id,AQP_TIPO_ALLACCIO_DA_REALIZZARE__c,AQP_VIA_ACQUA__c,AQP_TIPO_USO__c,AQP_Case__c,AQP_Id_Appuntamento__c,AQP_TIPO_LAVORO_IDRICO__c,AQP_TIPO_LAVORO_FOGNA__c,AQP_Case__r.AQP_Ticket_Id__c,AQP_Via_edificio__c,AQP_Via4_edificio__c,AQP_Civico_edificio__c,AQP_DATA_ESITO_SOPRALLUOGO__c,AQP_TIPO_IMPIANTO__c FROM Appuntamenti__r WHERE AQP_Stato__c =\'ATTIVITA CONCLUSA\' ORDER BY CreatedDate DESC LIMIT 1)';
        String filters = 'FROM Case WHERE RecordTypeId IN :recordTypeList AND Status!=:caseStatus AND AQP_Check_Scadenza_Preventivo__c=true AND AQP_Preventivo_Scaduto__c=false';
        String query = 'Select' + ' ' + fields + ' ' + fields2 + ' '+ filters;

        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext BC, List<Case> caseList) {
        volturaInnovazionePreventivoId = AQP_Constants.INNOVAZIONE_CON_VOLTURA_RECORDTYPEID;
        AQP_Scadenza_Preventivo__mdt configBatch = AQP_Scadenza_Preventivo__mdt.getInstance('ScadenzaPreventivo');
        if (configBatch != null && configBatch.Giorni_Scadenza_Preventivo__c != null && configBatch.Giorni_invio_notifica__c != null) {
            List<AQP_Comunicazioni__c> comunicazioniToInsertList = new List<AQP_Comunicazioni__c>();
            List<EmailTemplate> emailTempListPEC = [SELECT Id, DeveloperName, Subject, Body FROM EmailTemplate WHERE DeveloperName = 'AQP_Ulteriore_comunicazione_al_cliente_X_giorni_prima_della_scadenza_del_prev' LIMIT 1];
            List<String> caseNonProcessabili = new List<String>();
            List<Case> caseDaProcessareList = new List<Case>();
            List<Comunicazione> comunicazionePECList = new List<Comunicazione>();
            for (Case c : caseList) {
                if (c.AQP_Data_Scadenza_Preventivo__c <= Date.today()) {
                    Boolean checkModificaImpianto = false;
                    if (c.RecordTypeId == volturaInnovazionePreventivoId) {
                        checkModificaImpianto=AQP_Utility.checkModificaImpianto(c);
                    }
                    if (checkModificaImpianto) {
                        caseDaInstradareList.add(c);
                    }else{
                        c.AQP_Preventivo_Scaduto__c = true;
                        c.AQP_ChiusuraSAP__c = true;
                        caseToClose.add(c);
                    }
                } else if (c.AQP_Data_Invio_Preventivo__c != null && c.AQP_Data_Invio_Preventivo__c.addDays(Integer.valueOf(configBatch.Giorni_invio_notifica__c)) <= Date.today() && c.AQP_Notifica_Scadenza_Preventivo__c == false) {
                    if (!emailTempListPEC.isEmpty()){
                        if (String.isNotBlank(c.AQP_Email_Ricontatto__c)) {
                            Comunicazione com = new Comunicazione();
                            com.caso = c;
                            com.subject = emailTempListPEC[0].Subject;
                            com.body = emailTempListPEC[0].Body;
                            comunicazionePECList.add(com);
                            //c.AQP_Data_Mail_Ricontrattualizzazione__c = Date.today();
                            c.AQP_Notifica_Scadenza_Preventivo__c = true;
                            caseDaProcessareList.add(c);
                        } else {
                            caseNonProcessabili.add(c.Id);
                        }
                    }
                }
            }
            if (!caseToClose.isEmpty()) {
                update caseToClose;
            }
            if(!caseDaInstradareList.isEmpty()){
                chiudiTask(caseDaInstradareList);
                instradaMotore(caseDaInstradareList);
            }
            if (!caseDaProcessareList.isEmpty()) {
                List<InformazioniTicket> infoTickList = retriveInfoTickets(caseDaProcessareList); //recupero le informazioni relativa ai case da processare
                if (!infoTickList.isEmpty()) {
                    Map<Id, InformazioniTicket> caseIdInfoTicketMap = new Map<Id, InformazioniTicket>();
                    for (InformazioniTicket info : infoTickList) {
                        caseIdInfoTicketMap.put(info.caseId, info);
                    }
                    List<Comunicazione> comunicazioniPECProcessate = replaceValueTemplates(comunicazionePECList, caseIdInfoTicketMap);
                    if (!comunicazioniPECProcessate.isEmpty()) {
                        for (Comunicazione comPEC : comunicazioniPECProcessate) {
                            AQP_Comunicazioni__c cPEC = new AQP_Comunicazioni__c();
                            cPEC.AQP_Oggetto_PEC__c = comPEC.subject;
                            cPEC.AQP_Body__c = comPEC.body;
                            cPEC.RecordTypeId = AQP_Constants.COMUNICAZIONI_PEC_RECORDTYPEID;
                            cPEC.AQP_EmailTo__c = comPEC.caso.AQP_Email_Ricontatto__c;
                            cPEC.AQP_Case__c = comPEC.caso.Id;
                            cPEC.AQP_Stato__c = 'Da Inviare';
                            cPEC.AQP_EmailFrom__c = 'TBD@noreplyAQP.it';
                            comunicazioniToInsertList.add(cPEC);
                        }
                    }
                    if (!comunicazioniToInsertList.isEmpty()) {
                        try {
                            insert comunicazioniToInsertList;
                            update caseDaProcessareList;
                        } catch (Exception ex) {
                            AQP_ErrorLogUtility.createErrorLog('AQP_ScadenzaPreventivoBatch', 'execute----Errore insert comunicazioni', JSON.serialize(caseList), ex.getMessage(), String.valueOf(ex.getLineNumber()), 'AQP_Log_RT');
                        }
                    }
                }
            }
            if (!caseNonProcessabili.isEmpty()) {
                AQP_ErrorLogUtility.createErrorLog('AQP_ScadenzaPreventivoBatch', 'execute----', JSON.serialize(caseList), 'caseNonProcessabili: ' + caseNonProcessabili, '0', 'AQP_Log_RT');
            }
            System.debug('CaseToClose: ' + caseToClose);
        }
    }

    public void finish(Database.BatchableContext BC) {
        //Eseguo batch di chiusura anticipata sap preventivo
        String tipoDocumento = 'P';
        Id batchJobId = Database.executeBatch(new AQP_ChiusuraSapBatch(tipoDocumento), 1);
    }

    public static List<InformazioniTicket> retriveInfoTickets(List<Case> caseList) {
        List<InformazioniTicket> infoTickList = new List<InformazioniTicket>(); // struttura di ritorno contenente le informazioni dei case coinvolti
        if (!caseList.isEmpty()) {
            List<AQP_Appuntamento__c> appList = new List<AQP_Appuntamento__c>(); //Lista di appuntamenti per recuperare alcune informazioni
            Map<Id, String> caseIdTipoAllaccioMap = new Map<Id, String>(); //Mappa per recupero info -{%%TipoAllaccio%%}
            Map<Id, String> caseIdTipoUsoMap = new Map<Id, String>(); //Mappa per recupero info -{%%SottoTipologiaUso%%}
            Map<String, String> keyStradarioNameMap = new Map<String, String>(); // Mappa per gestione Stradario
            Map<Id, String> caseIdKeyStradarioMap = new Map<Id, String>(); // mappa per gestione stradario
            Map<Id, String> caseIdIdAppuntamento = new Map<Id, String>(); // mappa per recupero info - {%%NumeroPreventivo%%}
            Map<Id, String> caseIdIndicatoreDinamicoMap = new Map<Id, String>(); // mappa per recupero info - {%%IndicatoreDinamico%%}
            Map<Id,String> caseIdIndirizzoResultMap = new Map<Id,String>(); //Mappa per recupero info - {%%IndirizzoUbicazione%%}
            Map<Id,String> caseIdDataAppuntamento = new Map<Id,String>(); //Mappa per recupero info - {%%DataAppuntamentoConcordato%%}
            Map<Id,String> caseIdDataScadenzaPreventivo = new Map<Id,String>(); //Mappa per recupero info - {%%DataScadenzaPreventivo%%}
            for (Case c : caseList) {
                appList.add(c.Appuntamenti__r);
            }
            if (!appList.isEmpty()) {
                // recupero info dall'appuntamento
                Map<Id, AQP_Appuntamento__c> caseIdAppMap = new Map<Id, AQP_Appuntamento__c>(); // mappa per gestione indirizzo
                Map<String, String> picklistEntriesTipoAllaccioDaRealMap = new Map<String, String>(); // mappa per recupero label di AQP_Tipo_allaccio_da_realizzare__c da ulteriori dettagli
                Map<String, String> picklistEntriesTipoUsoMap = new Map<String, String>(); // mappa per recupero label da di AQP_Uso_Servizio__culteriori dettagli
                List<Schema.PicklistEntry> picklistEntriesTipoAllaccio = Schema.SObjectType.AQP_Ulteriori_Dettagli__c.fields.AQP_Tipo_allaccio_da_realizzare__c.getPicklistValues();
                List<Schema.PicklistEntry> picklistEntriesTipoUso = Schema.SObjectType.AQP_Ulteriori_Dettagli__c.fields.AQP_Uso_Servizio__c.getPicklistValues();
                for (Schema.PicklistEntry ple : picklistEntriesTipoAllaccio) {
                    picklistEntriesTipoAllaccioDaRealMap.put(ple.getValue(), ple.getLabel());
                }
                for (Schema.PicklistEntry ple : picklistEntriesTipoUso) {
                    picklistEntriesTipoUsoMap.put(ple.getValue(), ple.getLabel());
                }
                for (AQP_Appuntamento__c app : appList) {
                    //Recupero info -{%%TipoAllaccio%%}
                    if (String.isNotEmpty(app.AQP_TIPO_ALLACCIO_DA_REALIZZARE__c) && picklistEntriesTipoAllaccioDaRealMap.containsKey(app.AQP_TIPO_ALLACCIO_DA_REALIZZARE__c)) {
                        caseIdTipoAllaccioMap.put(app.AQP_Case__c, picklistEntriesTipoAllaccioDaRealMap.get(app.AQP_TIPO_ALLACCIO_DA_REALIZZARE__c));
                    }
                    //Recupero info -{%%SottoTipologiaUso%%}
                    if (String.isNotEmpty(app.AQP_TIPO_USO__c) && picklistEntriesTipoUsoMap.containsKey(app.AQP_TIPO_USO__c)) {
                        caseIdTipoUsoMap.put(app.AQP_Case__c, picklistEntriesTipoUsoMap.get(app.AQP_TIPO_USO__c));
                        System.debug('***caseIdTipoUsoMap: ' + caseIdTipoUsoMap);
                    }
                    //Recupero info preliminare per -> {%%IndirizzoUbicazione%%}
                    caseIdAppMap.put(app.AQP_Case__c, app);
                    //Recupero info idAppuntamento per ->{%%NumeroPreventivo%%}
                    if(String.isNotEmpty(app.AQP_Id_Appuntamento__c)){
                        caseIdIdAppuntamento.put(app.AQP_Case__c, app.AQP_Id_Appuntamento__c);
                    }
                    //Recupero info -{%%DataAppuntamentoConcordato%%}
                    if (String.isNotEmpty(app.AQP_Data_Esito_Sopralluogo__c)) {
                        caseIdDataAppuntamento.put(app.AQP_Case__c,String.valueOf(AQP_Utility.da8a10(app.AQP_Data_Esito_Sopralluogo__c).format()));
                    }
                    //Recupero info idAppuntamento per ->{%%IndicatoreDinamico%%}
                    if(String.isNotEmpty(app.AQP_TIPO_LAVORO_IDRICO__c) && app.AQP_TIPO_LAVORO_IDRICO__c.equalsIgnoreCase('SEMPLICE')){
                        caseIdIndicatoreDinamicoMap.put(app.AQP_Case__c,'IA08LS_' + app.AQP_Case__r.AQP_Ticket_Id__c);
                    }else if(String.isNotEmpty(app.AQP_TIPO_LAVORO_IDRICO__c) && app.AQP_TIPO_LAVORO_IDRICO__c.equalsIgnoreCase('COMPLESSO')){
                        caseIdIndicatoreDinamicoMap.put(app.AQP_Case__c,'IA08LC_' + app.AQP_Case__r.AQP_Ticket_Id__c);
                    }else if(String.isNotEmpty(app.AQP_TIPO_LAVORO_FOGNA__c) && app.AQP_TIPO_LAVORO_FOGNA__c.equalsIgnoreCase('COMPLESSO')){
                        caseIdIndicatoreDinamicoMap.put(app.AQP_Case__c,'IA09LC_' + app.AQP_Case__r.AQP_Ticket_Id__c);
                    }
                }
                //Inizio recupero info -{%%IndirizzoUbicazione%%}
                if (!caseIdAppMap.isEmpty()) {
                    Set<String> codiciTrattoViaSet = new Set<String>();
                    for(Id caseId: caseIdAppMap.keySet()){
                        if(String.isNotEmpty(caseIdAppMap.get(caseId).AQP_Via_edificio__c) && !codiciTrattoViaSet.contains(caseIdAppMap.get(caseId).AQP_Via_edificio__c)){
                            codiciTrattoViaSet.add(caseIdAppMap.get(caseId).AQP_Via_edificio__c);
                        }
                    }
                    if(!codiciTrattoViaSet.isEmpty()){
                        InformazioniIndirizzi infoAdd = new InformazioniIndirizzi();
                        infoAdd = getStradariFromCodiciTrattoVia(codiciTrattoViaSet);
                        for(Id idTicket: caseIdAppMap.keySet()){
                            String indirizzoReturn = '';
                            String civicoIndirizzo = '';
                            if(String.isNotEmpty(caseIdAppMap.get(idTicket).AQP_Via_edificio__c)){
                                indirizzoReturn = caseIdAppMap.get(idTicket).AQP_Via_edificio__c;
                            }
                            if(String.isNotEmpty(caseIdAppMap.get(idTicket).AQP_Civico_edificio__c)){
                                civicoIndirizzo = caseIdAppMap.get(idTicket).AQP_Civico_edificio__c == '9999999' ? 'SNC' : caseIdAppMap.get(idTicket).AQP_Civico_edificio__c; // controllo !=null?
                            }
                            if (String.isNotEmpty(caseIdAppMap.get(idTicket).AQP_Via_edificio__c) && infoAdd.codTrattoViaStradarioMap.get(caseIdAppMap.get(idTicket).AQP_Via_edificio__c).Id != null && String.isNotEmpty(caseIdAppMap.get(idTicket).AQP_Via4_edificio__c)) {
                                // presente sia viaEdificio che via4Edificio
                                if (infoAdd.codTrattoViaStradarioMap.get(caseIdAppMap.get(idTicket).AQP_Via_edificio__c).Name.containsIgnoreCase('DA DENOMINARSI')) {
                                    //l'indirizzo contiene strada da denominarsi aggiungo la strada via4Edificio
                                    indirizzoReturn = caseIdAppMap.get(idTicket).AQP_Via4_edificio__c + ' ' + civicoIndirizzo + ' - ' + infoAdd.codTrattoViaStradarioMap.get(caseIdAppMap.get(idTicket).AQP_Via_edificio__c).AQP_CITY_PART__c + ' - ' + infoAdd.codTrattoViaStradarioMap.get(caseIdAppMap.get(idTicket).AQP_Via_edificio__c).AQP_POST_CODE__c + ' - ' + infoAdd.comuneProvinciaMap.get(infoAdd.codTrattoViaStradarioMap.get(caseIdAppMap.get(idTicket).AQP_Via_edificio__c).AQP_CITY_PART__c);
                                } else {
                                    // costruisco l'indirizzo classico come da requisito
                                    indirizzoReturn = infoAdd.codTrattoViaStradarioMap.get(caseIdAppMap.get(idTicket).AQP_Via_edificio__c).AQP_STREET__c + ' ' + civicoIndirizzo + ' - ' + ' ' + caseIdAppMap.get(idTicket).AQP_Via4_edificio__c + ' - ' + infoAdd.codTrattoViaStradarioMap.get(caseIdAppMap.get(idTicket).AQP_Via_edificio__c).AQP_CITY_PART__c + ' - ' + infoAdd.codTrattoViaStradarioMap.get(caseIdAppMap.get(idTicket).AQP_Via_edificio__c).AQP_POST_CODE__c + ' - ' + infoAdd.comuneProvinciaMap.get(infoAdd.codTrattoViaStradarioMap.get(caseIdAppMap.get(idTicket).AQP_Via_edificio__c).AQP_CITY_PART__c);
                                }
                            } else if (String.isNotEmpty(caseIdAppMap.get(idTicket).AQP_Via_edificio__c) && infoAdd.codTrattoViaStradarioMap.get(caseIdAppMap.get(idTicket).AQP_Via_edificio__c).Id != null && String.isEmpty(caseIdAppMap.get(idTicket).AQP_Via4_edificio__c)) {
                                // presente viaEdificio
                                indirizzoReturn = infoAdd.codTrattoViaStradarioMap.get(caseIdAppMap.get(idTicket).AQP_Via_edificio__c).AQP_STREET__c + ' ' + civicoIndirizzo + ' - ' + infoAdd.codTrattoViaStradarioMap.get(caseIdAppMap.get(idTicket).AQP_Via_edificio__c).AQP_CITY_PART__c + ' - ' + infoAdd.codTrattoViaStradarioMap.get(caseIdAppMap.get(idTicket).AQP_Via_edificio__c).AQP_POST_CODE__c + ' - ' + infoAdd.comuneProvinciaMap.get(infoAdd.codTrattoViaStradarioMap.get(caseIdAppMap.get(idTicket).AQP_Via_edificio__c).AQP_CITY_PART__c);
                            }
                            caseIdIndirizzoResultMap.put(idTicket,indirizzoReturn);
                        }
                    }
                }
                //Fine recupero info -{%%IndirizzoUbicazione%%}
            }
            //Inizio costruzione struttura dell'informazioni dei ticket
            for (Case c : caseList) {
                InformazioniTicket i = new InformazioniTicket();
                List<VariabileTemplate> tempList = new List<VariabileTemplate>();
                i.varTemplList = tempList;
                i.caseId = c.Id;
                //recupero info -{%%NumeroPreventivo%%}
                if (caseIdIdAppuntamento.containsKey(c.Id)) {
                    VariabileTemplate numeroPreventivo = new VariabileTemplate();
                    numeroPreventivo.label = '{%%NumeroPreventivo%%}';
                    numeroPreventivo.value = caseIdIdAppuntamento.get(c.Id);
                    i.varTemplList.add(numeroPreventivo);
                }
                //recupero info -{%%DataAppuntamentoConcordato%%}
                if (caseIdDataAppuntamento.containsKey(c.Id)) {
                    VariabileTemplate dataAppuntamentoConcordato = new VariabileTemplate();
                    dataAppuntamentoConcordato.label = '{%%DataAppuntamentoConcordato%%}';
                    dataAppuntamentoConcordato.value = caseIdDataAppuntamento.get(c.Id);
                    i.varTemplList.add(dataAppuntamentoConcordato);
                }
                //recupero info -{%%DataInvioPreventivo%%}
                if (c.AQP_Data_Invio_Preventivo__c != null) {
                    VariabileTemplate dataInvioPreventivo = new VariabileTemplate();
                    dataInvioPreventivo.label = '{%%DataInvioPreventivo%%}';
                    dataInvioPreventivo.value = String.valueOf(c.AQP_Data_Invio_Preventivo__c.format());
                    i.varTemplList.add(dataInvioPreventivo);
                }
                //recupero info -{%%TipoAllaccio%%}
                if (caseIdTipoAllaccioMap.containsKey(c.Id)) {
                    VariabileTemplate tipoAllaccio = new VariabileTemplate();
                    tipoAllaccio.label = '{%%TipoAllaccio%%}';
                    tipoAllaccio.value = caseIdTipoAllaccioMap.get(c.Id);
                    i.varTemplList.add(tipoAllaccio);
                }
                //recupero info -{%%IndirizzoUbicazione%%}
                if (!caseIdIndirizzoResultMap.isEmpty()) {
                    if (caseIdIndirizzoResultMap.containsKey(c.Id)) {
                        VariabileTemplate indirizzoUbicazione = new VariabileTemplate();
                        indirizzoUbicazione.label = '{%%IndirizzoUbicazione%%}';
                        indirizzoUbicazione.value = caseIdIndirizzoResultMap.get(c.Id);
                        i.varTemplList.add(indirizzoUbicazione);
                    }
                }
                //recupero info -{%%SottoTipologiaUso%%}
                if (caseIdTipoUsoMap.containsKey(c.Id)) {
                    VariabileTemplate sottoTipologiaUso = new VariabileTemplate();
                    sottoTipologiaUso.label = '{%%SottoTipologiaUso%%}';
                    sottoTipologiaUso.value = caseIdTipoUsoMap.get(c.Id);
                    i.varTemplList.add(sottoTipologiaUso);
                }
                //recupero info -{%%DataUltimazionePreventivo%%}
                if (c.ClosedDate != null) {
                    VariabileTemplate dataUltimazionePreventivo = new VariabileTemplate();
                    dataUltimazionePreventivo.label = '{%%DataUltimazionePreventivo%%}';
                    dataUltimazionePreventivo.value = String.valueOf(c.ClosedDate.format('dd-MM-yyyy'));
                    i.varTemplList.add(dataUltimazionePreventivo);
                }
                //recupero info -{%%TkCase%%}
                if (c.AQP_TICKET_ID__c != null) {
                    VariabileTemplate ticketCaseNumber = new VariabileTemplate();
                    ticketCaseNumber.label = '{%%TkCase%%}';
                    ticketCaseNumber.value = c.AQP_TICKET_ID__c;
                    i.varTemplList.add(ticketCaseNumber);
                }
                //recupero info - {%%DataScadenzaPreventivo%%}
                if (c.AQP_Data_Scadenza_Preventivo__c != null) {
                    VariabileTemplate dataScadenzaPreventivo = new VariabileTemplate();
                    dataScadenzaPreventivo.label = '{%%DataScadenzaPreventivo%%}';
                    dataScadenzaPreventivo.value = String.valueOf(c.AQP_Data_Scadenza_Preventivo__c.format());
                    i.varTemplList.add(dataScadenzaPreventivo);
                }
                //recupero info -{%%Nominativo%%}
                if (c.Account.Name != null) {
                    VariabileTemplate nominativo = new VariabileTemplate();
                    nominativo.label = '{%%Nominativo%%}';
                    nominativo.value = c.Account.Name;
                    i.varTemplList.add(nominativo);
                }
                //recupero info -{%%IndicatoreDinamico%%}
                if (caseIdIndicatoreDinamicoMap.containsKey(c.Id)) {
                    VariabileTemplate indicatoreDinamico = new VariabileTemplate();
                    indicatoreDinamico.label = '{%%IndicatoreDinamico%%}';
                    indicatoreDinamico.value = caseIdIndicatoreDinamicoMap.get(c.Id);
                    i.varTemplList.add(indicatoreDinamico);
                }
                infoTickList.add(i);
            }
            //Fine costruzione struttura dell'informazioni dei ticket
        }
        return infoTickList;
    }
    private static InformazioniIndirizzi getStradariFromCodiciTrattoVia(Set<String> codiciTrattoViaSet) {
        InformazioniIndirizzi infoIndirizzi = new InformazioniIndirizzi();
        Set<String> keySetStradario = new Set<String>(); // Set per gestione stradario.
        Map<String,AQP_Stradario__c> codiceTrattoViaStradarioMap = new Map<String,AQP_Stradario__c>();
        Map<String,String> cityPartProvinciaMap = new Map<String,String>();
        for (String cod : codiciTrattoViaSet) {
            List<String> codiceTrattoViaListSplit = cod.split(' ');
            if (!codiceTrattoViaListSplit.isEmpty()) {
                List<String> codiceTrattoViaKeyList = new List<String>();
                for (String s : codiceTrattoViaListSplit) {
                    if (String.isNotEmpty(s)) {
                        codiceTrattoViaKeyList.add(s);
                    }
                }
                if (!codiceTrattoViaKeyList.isEmpty()) {
                    String keyCodiceTrattoVia;
                    if(codiceTrattoViaKeyList.size() == 3){
                        keyCodiceTrattoVia = codiceTrattoViaKeyList[0] + codiceTrattoViaKeyList[1];
                    }else if(codiceTrattoViaKeyList.size() ==2 && codiceTrattoViaKeyList[1].containsIgnoreCase('ZZZZ')){
                        keyCodiceTrattoVia = codiceTrattoViaKeyList[0] + codiceTrattoViaKeyList[1].left(10);
                    }
                    if (String.isNotEmpty(keyCodiceTrattoVia)) {
                        if (!keySetStradario.contains(keyCodiceTrattoVia)) {
                            keySetStradario.add(keyCodiceTrattoVia);
                        }
                    }
                }
            }
        }
        if (!keySetStradario.isEmpty()) {
            List<AQP_Stradario__c> stradarioList = [SELECT Id,AQP_ID_Codice_Tratto_Via__c,AQP_key_MS__c, Name,AQP_CITY_PART__c,AQP_STREET__c, AQP_POST_CODE__c FROM AQP_Stradario__c WHERE AQP_key_MS__c IN :keySetStradario];
            Set<String> comuniSet = new Set<String>();
            if (!stradarioList.isEmpty()) {
                for (AQP_Stradario__c strad : stradarioList) {
                    codiceTrattoViaStradarioMap.put(strad.AQP_ID_Codice_Tratto_Via__c,strad);
                    if(!comuniSet.contains(strad.AQP_CITY_PART__c)){
                        comuniSet.add(strad.AQP_CITY_PART__c);
                    }
                }
                if(!comuniSet.isEmpty()) {
                    List<AQP_Reparti__c> repList = [SELECT Id, AQP_Provincia__c,AQP_Comune__c FROM AQP_Reparti__c WHERE AQP_Comune__c IN:comuniSet];
                    if (!repList.isEmpty()) {
                        for(AQP_Reparti__c rep: repList) {
                            cityPartProvinciaMap.put(rep.AQP_Comune__c, rep.AQP_Provincia__c);
                        }
                    }
                }
            }
        }
        if(!codiceTrattoViaStradarioMap.isEmpty()) {
            infoIndirizzi.codTrattoViaStradarioMap=codiceTrattoViaStradarioMap;
        }
        if(!cityPartProvinciaMap.isEmpty()) {
            infoIndirizzi.comuneProvinciaMap=cityPartProvinciaMap;
        }
        return infoIndirizzi;
    }
    public static List<Comunicazione> replaceValueTemplates(List<Comunicazione> comunicazioniList, Map<Id, InformazioniTicket> caseIdInfoMap) {
        List<Comunicazione> comunicazioniUpList = new List<Comunicazione>();
        for (Comunicazione com : comunicazioniList) {
            Comunicazione comUpdate = new Comunicazione();
            if (com.subject.contains('{%%') || com.body.contains('{%%')) {
                comUpdate.caso = com.caso;
                String subjectRepl = com.subject;
                String bodyRepl = com.body;
                for (Integer i = 0; i < caseIdInfoMap.get(comUpdate.caso.Id).varTemplList.size(); i++) {
                    if (subjectRepl.contains(caseIdInfoMap.get(comUpdate.caso.Id).varTemplList[i].label)) {
                        System.debug('***ValueSUB: ' + caseIdInfoMap.get(comUpdate.caso.Id).varTemplList[i].value);
                        System.debug('***LabelSUB: ' + caseIdInfoMap.get(comUpdate.caso.Id).varTemplList[i].label);
                        subjectRepl = subjectRepl.replace(caseIdInfoMap.get(comUpdate.caso.Id).varTemplList[i].label, caseIdInfoMap.get(comUpdate.caso.Id).varTemplList[i].value);
                    }
                    if (bodyRepl.contains(caseIdInfoMap.get(comUpdate.caso.Id).varTemplList[i].label)) {
                        System.debug('***Value: ' + caseIdInfoMap.get(comUpdate.caso.Id).varTemplList[i].value);
                        System.debug('***Label: ' + caseIdInfoMap.get(comUpdate.caso.Id).varTemplList[i].label);
                        bodyRepl = bodyRepl.replace(caseIdInfoMap.get(comUpdate.caso.Id).varTemplList[i].label, caseIdInfoMap.get(comUpdate.caso.Id).varTemplList[i].value);
                    }
                }
                comUpdate.subject = subjectRepl;
                comUpdate.body = bodyRepl;
            } else {
                comUpdate = com;
            }
            comunicazioniUpList.add(comUpdate);
        }
        return comunicazioniUpList;
    }
    public static void chiudiTask(List<Case> casesList) {
        List<Task> taskList = [SELECT Id, WhatId, Status FROM Task WHERE WhatId IN :casesList AND Status = 'Open'];
        if (!taskList.isEmpty()) {
            for (Task t : taskList) {
                t.Status = 'Completed';
            }
            update taskList;
        }
    }
    public static void instradaMotore(List<Case> cList)  {
        List<Task> taskToInsert = new List<Task>();
        List<Case> caseToUpdate = new List<Case>();
        for (Case c : cList) {
            Task t = new Task();
            t.AQP_Azione__c = 'SceltaAzione';
            t.AQP_Fase__c = '8';
            t.AQP_OrdineOperazione__c = '5';
            t.AQP_Fase_Successiva__c = '8';
            t.AQP_Operazione_Successiva__c = '6';
            t.AQP_Parametri__c = 'Chiudi Case';
            t.Status = 'Open';
            t.AQP_Tipo_Azione__c = 'Manuale';
            t.Subject = 'Prossima Azione';
            t.WhatId=c.Id;
            c.AQP_Azione_corrente__c = t.AQP_Azione__c;
            c.AQP_Fase__c = '8';
            c.AQP_OrdineOperazione__c = '5';
            c.AQP_Fase_Successiva__c = '8';
            c.AQP_Operazione_Successiva__c = '6';
            c.AQP_Step__c = 8;
            c.AQP_Preventivo_Scaduto__c = true;
            c.AQP_ChiusuraSAP__c = true;
            c.AQP_ChiusuraSapAvvenuta__c = true;
            List<Group> queueBack = [SELECT Id, DeveloperName FROM Group WHERE Type = 'Queue' AND DeveloperName = 'Compartimento_BackOffice'];
            if(!queueBack.isEmpty()){
                c.OwnerId=queueBack[0].Id;
                c.AQP_Skill_Territory__c='Compartimento';
                c.Status=AQP_Constants.CASE_STATO_ASSEGNATO;
            }
            taskToInsert.add(t);
            caseToUpdate.add(c);
        }
        if (!taskToInsert.isEmpty()) {
            insert taskToInsert;
        }
        if (!caseToUpdate.isEmpty()) {
            update caseToUpdate;
        }
    }
}