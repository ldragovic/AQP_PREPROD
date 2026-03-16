/**
 * Created by F.Irrissuto on 19/06/2023.
 */

public without sharing class AQP_Utility {
    public static void sendCustomNotification(Id targetId, Set<String> recipientsIds, String title, String body) {
        //send custom notification
        // Get the Id for our custom notification type
        CustomNotificationType notificationType = [
            SELECT Id, DeveloperName
            FROM CustomNotificationType
            WHERE DeveloperName = 'AQP_CustomNotificationType'
        ];

        // Create a new custom notification
        Messaging.CustomNotification notification = new Messaging.CustomNotification();
        // Set the contents for the notification
        notification.setTitle(title);
        notification.setBody(body);
        // Set the notification type and target
        notification.setNotificationTypeId(notificationType.Id);
        notification.setTargetId(targetId);
        // Actually send the notification
        try {
            notification.send(recipientsIds);
        } catch (Exception e) {
            System.debug('Problem sending notification: ' + e.getMessage());
            AQP_ErrorLogUtility.createErrorLog('AQP_Utility', 'sendCustomNotification', title, String.valueOf(e.getMessage()), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
        }
    }

    @AuraEnabled
    public static Boolean chiudiCase(Id caseId, String faseSuccessiva, String operazioneSuccessiva) {
        Boolean result = false;
        String procedureNameMotorePosiziona = 'AQP_Motore_Posiziona';
        String procedureNameMotoreAuto = 'AQP_Motore_Automatico';
        Map<String, Object> ipOptions = new Map<String, Object>();
        Map<String, Object> ipInput = new Map<String, Object>();
        Map<String, Object> ipInputAuto = new Map<String, Object>();
        Map<String, Object> ipOutput = new Map<String, Object>();
        Map<String, Object> ipOutputAuto = new Map<String, Object>();
        ipInput.put('caseId', caseId);
        ipInput.put('FaseSucc', faseSuccessiva);
        ipInput.put('OperazioneSucc', operazioneSuccessiva);
        ipInputAuto.put('caseId', caseId);
        List<Case> caseList = [SELECT Id, Esito__c, Causale_chiusura__c FROM Case WHERE Id = :caseId];
        if (!caseList.isEmpty()) {
            if (caseList[0].Esito__c == 'Negativo' && caseList[0].Causale_chiusura__c != null) {
                ipOutput = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(procedureNameMotorePosiziona, ipInput, ipOptions);
                ipOutputAuto = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(procedureNameMotoreAuto, ipInputAuto, ipOptions);
                result = true;
                return result;
            }
        }
        return result;
    }

    @AuraEnabled
    public static Boolean chiudiCaseSCM(Id caseId) {
       try{
        Case c = new Case();
        c.Id = caseId;
        c.Status= 'Chiuso';
        update c;
       }catch(Exception e){
             throw new AuraHandledException(e.getMessage());
       }
        return true;
    }

    public static Boolean isRastrelliera(string caseId) {
        List<Case> cases = [SELECT AQP_Service_Point__c FROM Case WHERE id = :caseId];
        if (cases.size() > 0) {
            List<vlocity_cmt__ServicePoint__c> sp = [SELECT id FROM vlocity_cmt__ServicePoint__c WHERE (Id = :cases[0].AQP_Service_Point__c AND AQP_Impianto_Padre__c != NULL) OR AQP_Impianto_Padre__c = :cases[0].AQP_Service_Point__c];
            if (sp.size() > 0) {
                return true;
            } else {
                return false;
            }
        } else {
            return false;
        }
    }

    public static Boolean thereAreCanneDisponibili(string caseId) {
        List<Case> cases = [SELECT AQP_Service_Point__c FROM Case WHERE id = :caseId];
        if (cases.size() > 0) {
            List<vlocity_cmt__ServicePoint__c> sp = [SELECT id FROM vlocity_cmt__ServicePoint__c WHERE (Id = :cases[0].AQP_Service_Point__c OR AQP_Impianto_Padre__c = :cases[0].AQP_Service_Point__c) AND AQP_Stato__c = :AQP_Constants.IMPIANTO_STATO_LIBERO];
            if (sp.size() > 0) {
                return true;
            } else {
                return false;
            }
        } else {
            return false;
        }
    }

    //[START MOD 07/11/2023] @Author:do.migliaccio@almaviva.it @Description: metodo di ausilio per la creazione del record di Comunicazione
    public static Boolean creaRecordComunicazione(Case caseInput, String subjectInput, String bodyInput, Id recordType) {
        boolean esitoCreazione;
        try {
            AQP_Comunicazioni__c com = new AQP_Comunicazioni__c();
            com.AQP_Oggetto_PEC__c = subjectInput;
            com.AQP_Body__c = bodyInput;
            com.RecordTypeId = recordType;
            com.AQP_EmailTo__c = caseInput.AQP_Email_Ricontatto__c;
            com.AQP_Case__c = caseInput.Id;
            com.AQP_Stato__c = 'Da Inviare';
            com.AQP_EmailFrom__c = 'TBD@noreplyAQP.it';

            insert com;
            esitoCreazione = true;
        } catch (Exception e) {
            System.debug('[AQP_Utility.creaRecordComunicazione]: ' + e);
            esitoCreazione = false;
        }
        return esitoCreazione;
    }
    //[END MOD 07/11/2023] @Author:do.migliaccio@almaviva.it @Description: metodo di ausilio per la creazione del record di Comunicazione

    public static Date da8a10(string data) {
        String anno = data.substring(0, 4);
        String mese = data.substring(4, 6);
        String giorno = data.substring(6, 8);
        Date data10 = Date.valueOf(anno + '-' + mese + '-' + giorno);
        return data10;
    }

    public static String da10a8(Date data) {
        String dataString = String.valueOf(data);
        dataString = dataString.replace('-', '');
        return datastring;
    }
    public static String da10a8(Datetime data) {
        String dataString = String.valueOf(Date.valueof(data));
        dataString = dataString.replace('-', '');
        return datastring;
    }

    public static Boolean VerificaRegex(String stringaDaValidare, String regex) {
        Pattern MyPattern = Pattern.compile(regex);

        // Then instantiate a new Matcher object "MyMatcher"
        Matcher MyMatcher = MyPattern.matcher(stringaDaValidare);
        return MyMatcher.matches();
    }

    public static String dataConIPunti(String data) {
        if(String.isBlank(data)){
            return data;
        }
        List<String> dataSplit = data.split('-');

        Integer anno = Integer.valueOf(dataSplit[0]);
        Integer mese = Integer.valueOf(dataSplit[1]);
        Integer giorno = Integer.valueOf(dataSplit[2]);

        String strGiorno = (giorno < 10) ? '0' + String.valueOf(giorno) : String.valueOf(giorno);
        String strMese = (mese < 10) ? '0' + String.valueOf(mese) : String.valueOf(mese);
        String strAnno = String.valueOf(anno);

        return strGiorno + '.' + strMese + '.' + strAnno;
    }

    public static String replaceWithUnderscore(String input) {
        input = input.replaceAll('[\\s-]', '_');
        input = input.replace('__', '_');
        input = input.replace('\'', '');
        input = input.replace('__', '_');
        input = input.replace('.', '_');
        input = input.replace('__', '_');
        input = input.replace('(', '_');
        input = input.replace('__', '_');
        input = input.replace(')', '_');
        input = input.replace('__', '_');

        if (input.endsWith('_')) {
            input = input.substring(0, input.length() - 1);
        }

        return input;
    }

    
        public static ContentVersion createCSV(Case c) {
            String title = 'Mail_' + c.AQP_TICKET_ID__c;
            String headerRow = 'ID Richiesta,SOTTOCLASSE,ABITATO,CODICE CLIENTE NUOVO,CODICE CLIENTE ORIGINARIO,COGNOME E NOME,CONTRATTO,CONTRATTO ORIGINARIO,TIPOLOGIA D\'USO,UBICAZIONE IMPIANTO,DATA DI ATTIVAZIONE,DATA DI CESSAZIONE,N. MISURATORE,SERVIZIO' + '\n';
            String concantenatedStr = headerRow;
            Integer i = 0;
            concantenatedStr = concantenatedStr + c.AQP_TICKET_ID__c + ',';
            concantenatedStr = concantenatedStr + c.AQP_Sottocategoria__c + ',';
            concantenatedStr = concantenatedStr + c.AQP_Abitato__r?.AQP_Comune__c + ',';
            if(c.AQP_Processo__c == AQP_Constants.NOME_PROCESSO_NUOVO_CONTRATTO){
                concantenatedStr = concantenatedStr + c.AQP_Contract__r?.AQP_CustomerAccount__r?.AQP_Business_Partner__c + ',';
            }else if(c.AQP_Processo__c == AQP_Constants.NOME_PROCESSO_VOLTURA){
                concantenatedStr = concantenatedStr + c.AQP_Nuovo_Contratto__r?.AQP_CustomerAccount__r?.AQP_Business_Partner__c + ',';
            }else{
                concantenatedStr = concantenatedStr + c.AQP_Nuovo_Contratto__r?.AQP_CustomerAccount__r?.AQP_Business_Partner__c + ',';
            }
            concantenatedStr = concantenatedStr + c.AQP_Contract__r?.AQP_CustomerAccount__r?.AQP_Business_Partner__c + ',';
            concantenatedStr = concantenatedStr + c.Contact?.Name + ',';
            concantenatedStr = concantenatedStr + c.AQP_Contract__r?.AQP_Numero_Contratto__c + ',';
            concantenatedStr = concantenatedStr + c.AQP_ContrattoOriginario__r?.AQP_Numero_Contratto__c + ',';
            concantenatedStr = concantenatedStr + c.AQP_Contract__r?.AQP_Categoria_tariffa__c + ',';
            concantenatedStr = concantenatedStr + c.AQP_Service_Point__r?.vlocity_cmt__PremisesId__r?.Name + ',';
            concantenatedStr = concantenatedStr + c.AQP_Contract__r?.StartDate + ',';
            concantenatedStr = concantenatedStr + c.AQP_Contract__r?.EndDate + ',';
            //N.Misuratore start
            if(String.isNotEmpty(c.AQP_Service_Point__c)){
                List<vlocity_cmt__InventoryItem__c> contatoriList = [SELECT id, vlocity_cmt__ServicePointId__c,vlocity_cmt__SerialNumber__c  FROM vlocity_cmt__InventoryItem__c WHERE vlocity_cmt__ServicePointId__c =: c.AQP_Service_Point__c];
                if(!contatoriList.isEmpty() && String.isNotEmpty(contatoriList[0].vlocity_cmt__SerialNumber__c)){
                    concantenatedStr = concantenatedStr + contatoriList[0].vlocity_cmt__SerialNumber__c + ',';
                }else{
                    concantenatedStr = concantenatedStr + '' + ',';
                }
            }else{
                concantenatedStr = concantenatedStr + '' + ',';
            }
            //N.Misuratore end
            //Servizio start
            if(String.isNotEmpty(c.AQP_Service_Point__c)){
                if(String.isNotEmpty(c.AQP_Service_Point__r.vlocity_cmt__InstallationType__c)){
                    if(c.AQP_Service_Point__r.vlocity_cmt__InstallationType__c.equalsIgnoreCase('PZFB') ||c.AQP_Service_Point__r.vlocity_cmt__InstallationType__c.equalsIgnoreCase('PZFN') || c.AQP_Service_Point__r.vlocity_cmt__InstallationType__c.equalsIgnoreCase('PZLA')){
                        concantenatedStr = concantenatedStr + 'FOGNA' + '\n';
                    }else{
                        concantenatedStr = concantenatedStr + 'ACQUA' + '\n';
                    }
                }else{
                    concantenatedStr = concantenatedStr + '' + '\n';
                }
            }else{
                concantenatedStr = concantenatedStr + '' + '\n';
            }
            //Servizio end
            concantenatedStr.replaceAll('null', '');
            title += '.csv';
            return AQP_Utility.createFile(concantenatedStr, title);
        }

        public static ContentVersion createFile(String versionData, String title) {
            ContentVersion cv = new ContentVersion();
            cv.ContentLocation = 'S'; //denotes it resides on Salesforce
            cv.Title = title; //title of the file
            cv.PathOnClient = title; // full path within Salesforce this can just be the name of file to be in the library
            cv.VersionData = Blob.valueOf(versionData); //file data
            return cv;
        }

    
        public static String getTipoSomministrazioneFromDescImpianto(String descImpianto){
            String tipoSomm;
            Map<String, String> mappaTipoImpianto = new Map<String, String>{
                'BACM' => '1',
                'FOAL' => '0',
                'IIMA' => '0',
                'IIMP' => '0',
                'IDMA' => '1',
                'IDMP' => '1',
                'IISE' => '0',
                'IIDV' => '0',
                'IISM' => '0',
                'IDDV' => '1',
                'IDSE' => '1',
                'IDSM' => '1'
            };
            return tipoSomm = mappaTipoImpianto.get(descImpianto);
        }
    public class QueueableComunicazioneIA66 implements Queueable, Database.AllowsCallouts {
        public List<String> caseIds { get; set; }

        public QueueableComunicazioneIA66(List<String> casoIds) {
            this.caseIds = casoIds;
        }

        public void execute(QueueableContext context) {
            List<Case> cases = [
                SELECT Id, AQP_TICKET_ID__c,AQP_Processo__c, AQP_Sottocategoria__c,AQP_Abitato__r.AQP_Conto_Terzi_Idrico__c,AQP_Abitato__r.AQP_Conto_Terzi_Fogna__c,AQP_Abitato__r.AQP_PEC_Comunicazione_Idrico__c, AQP_Abitato__r.AQP_PEC_Comunicazione_Fogna__c,  AQP_Abitato__r.AQP_Comune__c, AQP_ContrattoOriginario__r.AQP_CustomerAccount__r.AQP_Business_Partner__c, AQP_Contract__r.AQP_CustomerAccount__r.AQP_Business_Partner__c, Contact.Name, AQP_Contract__r.AQP_Numero_Contratto__c, AQP_ContrattoOriginario__r.AQP_Numero_Contratto__c, toLabel(AQP_Contract__r.AQP_Categoria_tariffa__c), AQP_Service_Point__r.vlocity_cmt__PremisesId__r.Name, AQP_Contract__r.StartDate, AQP_Contract__r.EndDate,AQP_Email_Ricontatto__c,AQP_Nuovo_Contratto__r.AQP_CustomerAccount__r.AQP_Business_Partner__c
                FROM Case
                WHERE id = :this.caseIds
            ];
            List<ContentVersion> cvs = new List<ContentVersion>();
            map<string, case> mapCase = new Map<string, Case>();
            for (Case c : cases) {
                cvs.add(createCSV(c));
                mapCase.put(c.AQP_TICKET_ID__c, c);
            }
            EmailTemplate et = [SELECT Id, DeveloperName, Subject, Body FROM EmailTemplate WHERE DeveloperName = 'AQP_Email_IA66_Comune' LIMIT 1];
            insert cvs;
            List<string> cdId = new List<String>();
            List<string> cvId = new List<String>();
            map<string, string> caseToContentVersion = new Map<string, string>();
            for (ContentVersion cv : cvs) {
                System.debug(cv.Title);
                String ticketId = cv.title.split('_')[1].replaceAll('.csv', '');
                string idCase = mapCase.get(ticketId).Id;
                caseToContentVersion.put(idCase, cv.Id);
                cvId.add(cv.Id);
            }
            List<ContentVersion> contentVersionList = [SELECT id, ContentDocumentId FROM ContentVersion WHERE Id = :cvId];
            for (ContentVersion cv : contentVersionList) {
                cdId.add(cv.ContentDocumentId);
            }
            List<ContentDocument> contentDocuments = [SELECT id, Title FROM contentDocument WHERE id = :cdId];
            list<ContentDocumentLink> cdls = new List<ContentDocumentLink>();

            for (ContentDocument cdElement : contentDocuments) {
                ContentDocumentLink cDocLink = new ContentDocumentLink();
                cDocLink.ContentDocumentId = cdElement.Id;
                String ticketId = cdElement.title.split('_')[1].replaceAll('.csv', '');
                cDocLink.LinkedEntityId = mapCase.get(ticketId).Id;
                cDocLink.ShareType = 'I'; //V - Viewer permission. C - Collaborator permission. I - Inferred permission.
                cDocLink.Visibility = 'AllUsers'; //AllUsers, InternalUsers, SharedUsers
                cdls.add(cDocLink);
            }
            insert cdls;
            List<AQP_Comunicazioni__c> comToIns = new List<AQP_Comunicazioni__c>();
            for (Case c : cases) {
                AQP_Comunicazioni__c com = new AQP_Comunicazioni__c();
                com.AQP_Oggetto_PEC__c = et.Subject;
                com.AQP_Body__c = et.body;
                com.RecordTypeId = AQP_Constants.COMUNICAZIONI_PEC_RECORDTYPEID; 
                //com.AQP_EmailTo__c = c.AQP_Email_Ricontatto__c;
                string email = null;
                if(c.AQP_Abitato__r.AQP_Conto_Terzi_Idrico__c){
                    email = c.AQP_Abitato__r.AQP_PEC_Comunicazione_Idrico__c;
                }
                /*if(c.AQP_Abitato__r.AQP_Conto_Terzi_Idrico__c){
                    if(email!=null){
                        email = email + ';';
                    }
                    email = email + c.AQP_Abitato__r.AQP_PEC_Comunicazione_Fogna__c;
                }*/
                com.AQP_Comunicazione_IA66__c = true;
                com.AQP_Case__c = c.Id;
                com.AQP_Stato__c = 'Da Inviare';
                com.AQP_EmailFrom__c = 'TBD@noreplyAQP.it';
                com.AQP_EmailTo__c = email;
                comToIns.add(com);
                c.AQP_Data_Chiusura_Indicatore_IA66__c = System.today();
            }
            insert comToIns;
            List<AQP_AllegatiComunicazioni__c> newAllegatiComunicazione = new List<AQP_AllegatiComunicazioni__c>();
            for (AQP_Comunicazioni__c com : comToIns) {
                string idCV = caseToContentVersion.get(com.AQP_Case__c);
                AQP_AllegatiComunicazioni__c ac = new AQP_AllegatiComunicazioni__c();
                ac.AQP_Comunicazioni__c = com.Id;
                ac.AQP_ContentVersion__c = idCV;
                newAllegatiComunicazione.add(ac);
            }
            insert newAllegatiComunicazione;
            update cases;
        }
        public ContentVersion createCSV(Case c) {
            String title = 'Mail_' + c.AQP_TICKET_ID__c;
            String headerRow = 'ID Richiesta,SOTTOCLASSE,ABITATO,CODICE CLIENTE NUOVO,CODICE CLIENTE ORIGINARIO,COGNOME E NOME,CONTRATTO,CONTRATTO ORIGINARIO,TIPOLOGIA D\'USO,UBICAZIONE IMPIANTO,DATA DI ATTIVAZIONE,DATA DI CESSAZIONE,N. MISURATORE,SERVIZIO' + '\n';
            String concantenatedStr = headerRow;
            Integer i = 0;
            concantenatedStr = concantenatedStr + c.AQP_TICKET_ID__c + ',';
            concantenatedStr = concantenatedStr + c.AQP_Sottocategoria__c + ',';
            concantenatedStr = concantenatedStr + c.AQP_Abitato__r?.AQP_Comune__c + ',';
            if(c.AQP_Processo__c == AQP_Constants.NOME_PROCESSO_NUOVO_CONTRATTO){
                concantenatedStr = concantenatedStr + c.AQP_Contract__r?.AQP_CustomerAccount__r?.AQP_Business_Partner__c + ',';
            }else if(c.AQP_Processo__c == AQP_Constants.NOME_PROCESSO_VOLTURA){
                concantenatedStr = concantenatedStr + c.AQP_Nuovo_Contratto__r?.AQP_CustomerAccount__r?.AQP_Business_Partner__c + ',';
            }else{
                concantenatedStr = concantenatedStr + c.AQP_Contract__r?.AQP_CustomerAccount__r?.AQP_Business_Partner__c + ',';
            }
            concantenatedStr = concantenatedStr + c.AQP_Contract__r?.AQP_CustomerAccount__r?.AQP_Business_Partner__c + ',';
            concantenatedStr = concantenatedStr + c.Contact?.Name + ',';
            concantenatedStr = concantenatedStr + c.AQP_Contract__r?.AQP_Numero_Contratto__c + ',';
            concantenatedStr = concantenatedStr + c.AQP_ContrattoOriginario__r?.AQP_Numero_Contratto__c + ',';
            concantenatedStr = concantenatedStr + c.AQP_Contract__r?.AQP_Categoria_tariffa__c + ',';
            concantenatedStr = concantenatedStr + c.AQP_Service_Point__r?.vlocity_cmt__PremisesId__r?.Name + ',';
            concantenatedStr = concantenatedStr + c.AQP_Contract__r?.StartDate + ',';
            concantenatedStr = concantenatedStr + c.AQP_Contract__r?.EndDate + ',';
            concantenatedStr = concantenatedStr + '' + ',';
            concantenatedStr = concantenatedStr + '' + '\n';
            concantenatedStr.replaceAll('null', '');
            title += '.csv';
            return createFile(concantenatedStr, title);
        }

        public ContentVersion createFile(String versionData, String title) {
            ContentVersion cv = new ContentVersion();
            cv.ContentLocation = 'S'; //denotes it resides on Salesforce
            cv.Title = title; //title of the file
            cv.PathOnClient = title; // full path within Salesforce this can just be the name of file to be in the library
            cv.VersionData = Blob.valueOf(versionData); //file data
            return cv;
        }
    }
    @Future(Callout=true)
    public static void deleteUbicazioni(List<String> ubIds) {
        String AQP_DevNamedCredential = 'callout:AQP_DevNamedCredential';
        Http http = new Http();
        map<string, string> request = new Map<string, string>();
        request.put('ubicazioni', JSON.serialize(ubIds));

        HttpRequest req = new HttpRequest();
        req.setMethod('POST');
        req.setEndpoint(AQP_DevNamedCredential + '/services/apexrest/deleteUbicazioniAsAdmin');
        req.setBody(JSON.serialize(request));
        req.setHeader('Content-type', 'application/json;charset=UTF-8;');
        HttpResponse res = http.send(req);
        string esito = res.getBody();
    }
    @future (callout=true)
    public static void riattivaMotoreAdminCallout(String caseId,String esitoMotore,String nomeIntegrazione) {
        try {
            String AQP_DevNamedCredential = 'callout:AQP_DevNamedCredential';
            Http http = new Http();
            map<string, string> request = new Map<string, string>();
            request.put('cId', caseId);
            request.put('nomeIntegrazione', nomeIntegrazione);
            request.put('esito', esitoMotore);
            HttpRequest req = new HttpRequest();
            req.setMethod('POST');
            req.setTimeout(60000);
            req.setEndpoint(AQP_DevNamedCredential + '/services/apexrest/riattivaMotoreAdmin');
            req.setBody(JSON.serialize(request));
            req.setHeader('Content-type', 'application/json;charset=UTF-8;');
            HttpResponse res = http.send(req);
            System.debug('res.getStatusCode(): ' + res.getStatusCode());
            if (res.getStatusCode() != 200) {
                AQP_ErrorLogUtility.createErrorLog('AQP_Utility', 'riattivaMotoreAdminCallout', JSON.serialize(req), JSON.serialize(res.getBody()), '0', 'AQP_Log_RT');
            }
        }catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_Utility', 'riattivaMotoreAdminCallout', '', e.getMessage(), String.valueOf(e.getLineNumber()), AQP_Constants.AQP_LOG_EXCEPTION_RT);
        }
    }

    public static Boolean checkModificaImpianto(Case casetoWork) {
        Boolean modifica = false;
        List<AQP_Appuntamento__c> appList = [SELECT Id,AQP_Stato__c,AQP_Case__c,AQP_ContrattoObbligatorio__c,CreatedDate,AQP_TIPO_IMPIANTO__c FROM AQP_Appuntamento__c WHERE AQP_Case__c=: casetoWork.Id AND AQP_Stato__c = 'ATTIVITA CONCLUSA' ORDER BY CreatedDate DESC];
        if (!appList.isEmpty() && casetoWork.AQP_Service_Point__r.vlocity_cmt__InstallationType__c != null && appList[0].AQP_TIPO_IMPIANTO__c != null) {
            AQP_Mappa__c tipoImpiantoMappa = AQP_Mappa__c.getValues(casetoWork.AQP_Service_Point__r.vlocity_cmt__InstallationType__c);
            if (tipoImpiantoMappa != null) {
                String tipoImpiantoSP = tipoImpiantoMappa.AQP_Valore__c;
                AQP_Mappa__c tipoImpiantoMappa_2 = AQP_Mappa__c.getValues(appList[0].AQP_TIPO_IMPIANTO__c);
                if (tipoImpiantoMappa_2 != null) {
                    String tipoImpiantoApiFromApp = tipoImpiantoMappa_2.AQP_Valore__c;
                    if ((tipoImpiantoSP != tipoImpiantoApiFromApp) && tipoImpiantoSP == 'IDRICO' && tipoImpiantoApiFromApp == 'INTEGRATO') {
                        modifica = true;
                        return modifica;
                    }
                }
            }
        }
        return modifica;
    }
}