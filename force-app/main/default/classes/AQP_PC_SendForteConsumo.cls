@RestResource(urlMapping='/SendForteConsumo') //LDRAGO 20250929
global with sharing class AQP_PC_SendForteConsumo {
    public class MyException extends Exception {
    }
    public static Boolean isMock = false;

    @HttpPost
    global static ForteConsumoResponse post() {
        ForteConsumoResponse resp = new ForteConsumoResponse();
        RestRequest req = RestContext.request;

        ForteConsumoRequest inReq;
        try {
            inReq = (ForteConsumoRequest) JSON.deserialize(req.requestBody.toString(), ForteConsumoRequest.class);
        } catch (Exception e) {
            resp.Esito = 'KO';
            resp.Message = 'Payload non valido o non in formato JSON';
            AQP_ErrorLogUtility.createErrorLog('AQP_PC_SendForteConsumo', 'KO - JSON deserialize', JSON.serialize(req.requestBody), e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            return resp;
        }

        // Validazione input
        List<String> missing = new List<String>();
        if (String.isBlank(inReq.BP))
            missing.add('BP');
        if (String.isBlank(inReq.Contratto))
            missing.add('Contratto');
        if (String.isBlank(inReq.UltimaLettura))
            missing.add('UltimaLettura');
        if (String.isBlank(inReq.ConsumoAtteso))
            missing.add('ConsumoAtteso');
        if (String.isBlank(inReq.ConsumoEffettivo))
            missing.add('ConsumoEffettivo');
        if (String.isBlank(inReq.Timestamp))
            missing.add('Timestamp');

        if (!missing.isEmpty()) {
            resp.Esito = 'KO';
            resp.Message = 'Campi obbligatori mancanti: ' + String.join(missing, ', ');
            AQP_ErrorLogUtility.createErrorLog('AQP_PC_SendForteConsumo', 'KO - Missing fields', JSON.serialize(inReq), JSON.serialize(resp), '', 'AQP_Log_RT');
            return resp;
        }

        DateTime eventDt;
        try {
            eventDt = parseDdMmYyyy(inReq.Timestamp);
        } catch (Exception e) {
            resp.Esito = 'KO';
            resp.Message = 'Timestamp non valido. Formato atteso: GG-MM-AAAA HH:MM:SS';
            AQP_ErrorLogUtility.createErrorLog('AQP_PC_SendForteConsumo', 'KO - Bad timestamp', JSON.serialize(inReq), e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            return resp;
        }

        if (isMock) {
            return mockResponse();
        }

        try {
            //Verifica sottoscrizione attiva (
            List<Contract> cnL = [
                SELECT Id, AccountId, AQP_CustomerAccount__c, Account.AQP_Canale_Alert_Forti_Consumi__c, Account.AQP_Cellulare_Alert_Forti_Consumi__c, Account.AQP_Email_Alert_Forti_Consumi__c, Account.AQP_Stato_Alert_Forti_Consumi__c
                FROM Contract
                WHERE AQP_Numero_Contratto__c = :inReq.Contratto AND AQP_CustomerAccount__r.AQP_Business_Partner__c = :inReq.BP
                LIMIT 1
            ];

            if (cnL.size() == 0) {
                resp.Esito = 'KO';
                resp.Message = 'Contratto inesistente';
                AQP_ErrorLogUtility.createErrorLog('AQP_PC_SendForteConsumo', 'KO - Contract not found', JSON.serialize(inReq), JSON.serialize(resp), '', 'AQP_Log_RT');
                return resp;
            }
            Contract cn = cnL[0];

            Boolean isSubscribed = (cn.Account.AQP_Stato_Alert_Forti_Consumi__c == 'Attivo');

            if (!isSubscribed) {
                resp.Esito = 'OK';
                resp.Message = 'Nessuna sottoscrizione attiva per il contratto; non sarà inviata alcuna notifica.';
                AQP_ErrorLogUtility.createErrorLog('AQP_PC_SendForteConsumo', 'OK - Subscription not active', JSON.serialize(inReq), JSON.serialize(resp), '', 'AQP_Log_RT');
                return resp;
            }

            // Verifica canali sottoscritti Email/SMS
            Set<String> channels = new Set<String>();
            if (cn.Account.AQP_Canale_Alert_Forti_Consumi__c != null) {
                for (String token : cn.Account.AQP_Canale_Alert_Forti_Consumi__c.split(';')) {
                    channels.add(token.trim().toUpperCase());
                }
            }

            //Invio Notifica
            Integer sentCount = 0;
            List<String> sentVia = new List<String>();

            if (channels.contains('EMAIL') && cn.Account.AQP_Email_Alert_Forti_Consumi__c != null) {
                try {
                    Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                    OrgWideEmailAddress[] owea = [SELECT Id FROM OrgWideEmailAddress WHERE DisplayName = 'AQP NEW CRM' LIMIT 1];
                    if (!owea.isEmpty())
                        mail.setOrgWideEmailAddressId(owea[0].Id);
                    mail.setToAddresses(new List<String>{ cn.Account.AQP_Email_Alert_Forti_Consumi__c });
                    mail.setReplyTo('no-reply@aqp.it');
                    mail.setSubject('Alert forte consumo su contratto ' + inReq.Contratto);
                    mail.setPlainTextBody(buildEmailBody(inReq, eventDt));
                    mail.setSaveAsActivity(false);
                    if (!Test.isRunningTest())
                        Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{ mail });
                    sentCount++;
                    sentVia.add('Email');
                } catch (Exception em) {
                    AQP_ErrorLogUtility.createErrorLog('AQP_PC_SendForteConsumo', 'KO - Email send', JSON.serialize(inReq), em.getMessage(), String.valueOf(em.getLineNumber()), 'AQP_Log_RT');
                }
            }

            if (channels.contains('SMS') && cn.Account.AQP_Cellulare_Alert_Forti_Consumi__c != null) {
                try {
                    // TODO integrare con servizio SMS esistente
                    //RM 18/02/2026 FIX INVIO SMS
                    /*List<String> inputsFromFE = new List<String>();
                    Map<String, Object> inputs = new Map<String, Object>();
                    inputsFromFE.add('isSMS'); //INDICO AL FLOW DI SEGUIRE PATH SMS
                    inputsFromFE.add(cn.Account.AQP_Cellulare_Alert_Forti_Consumi__c); //INDICO AL FLOW IL NUMERO DI TELEFONO
                    String flowName = 'AQP_sendOTP_Email_SMS';
                    String sendEmailOrSMS = inputsFromFE.get(0);
                    if (sendEmailOrSMS.equalsIgnoreCase('isEmail')) {
                        inputs.put('isEmailFromApex', true);
                        inputs.put('isSMSFromApex', false);
                    } else if (sendEmailOrSMS.equalsIgnoreCase('isSMS')) {
                        inputs.put('isEmailFromApex', false);
                        inputs.put('isSMSFromApex', true);
                    }

                    String recipientAddress = inputsFromFE.get(1); // NUMERO DI TELEFONO
                    inputs.put('recipientAddressFromApex', recipientAddress);
                    String smsMessage = buildSmsBody(inReq, eventDt);
                    inputs.put('testoDaInviareInput', smsMessage);
                    Flow.Interview myFlow = Flow.Interview.createInterview(flowName, inputs);
                    myFlow.start();
                    String returnValue = String.valueOf(myFlow.getVariableValue('checkFlowExecution'));
                    */

                    AQP_Comunicazioni__c com = new AQP_Comunicazioni__c();
                    String smsMessage = buildSmsBody(inReq, eventDt);
                    com.AQP_Body__c = smsMessage;
                    com.AQP_Stato__c = 'Da Inviare';
                    com.RecordTypeId = AQP_Constants.COMUNICAZIONI_SMS_RECORDTYPEID;
                    com.AQP_EmailTo__c = cn.Account.AQP_Cellulare_Alert_Forti_Consumi__c;
                    insert com;

                    sentCount++;
                    sentVia.add('SMS');
                } catch (Exception sx) {
                    AQP_ErrorLogUtility.createErrorLog('AQP_PC_SendForteConsumo', 'KO - SMS send', JSON.serialize(inReq), sx.getMessage(), String.valueOf(sx.getLineNumber()), 'AQP_Log_RT');
                }
            }

            //Preparo response
            if (sentCount > 0) {
                resp.Esito = 'OK';
                resp.Message = 'Notifica inviata (' + String.join(sentVia, '+') + ') per contratto ' + inReq.Contratto;
                AQP_ErrorLogUtility.createErrorLog('AQP_PC_SendForteConsumo', 'OK - Notification sent', JSON.serialize(inReq), JSON.serialize(resp), '', 'AQP_Log_RT');
            } else {
                resp.Esito = 'KO';
                resp.Message = 'Nessun canale notificabile disponibile per il contratto.';
                AQP_ErrorLogUtility.createErrorLog('AQP_PC_SendForteConsumo', 'KO - No channel available', JSON.serialize(inReq), JSON.serialize(resp), '', 'AQP_Log_RT');
            }
            return resp;
        } catch (QueryException qe) {
            resp.Esito = 'KO';
            resp.Message = qe.getMessage();
            AQP_ErrorLogUtility.createErrorLog('AQP_PC_SendForteConsumo', 'KO - SOQL', JSON.serialize(inReq), qe.getMessage(), String.valueOf(qe.getLineNumber()), 'AQP_Log_RT');
            return resp;
        } catch (Exception e) {
            resp.Esito = 'KO';
            resp.Message = 'Errore imprevisto durante l’elaborazione';
            AQP_ErrorLogUtility.createErrorLog('AQP_PC_SendForteConsumo', 'KO - Unexpected', JSON.serialize(inReq), e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            return resp;
        }
    }

    // -------- Helpers --------

    private static ForteConsumoResponse mockResponse() {
        ForteConsumoResponse m = new ForteConsumoResponse();
        m.Esito = 'OK';
        m.Message = 'MOCK attivo: evento forte consumo ricevuto; nessuna notifica inviata.';
        return m;
    }

    private static String buildEmailBody(ForteConsumoRequest r, DateTime whenDt) {
        Account bp = [SELECT Name FROM Account WHERE AQP_Business_Partner__c = :r.BP LIMIT 1];
        String indirizzoImpianto = [
            SELECT AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__PremisesId__r.Name
            FROM Contract
            WHERE AQP_Numero_Contratto__c = :r.Contratto
            LIMIT 1
        ]
        .AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__PremisesId__r.Name;

        String ts = whenDt.format('dd/MM/yyyy HH:mm:ss');

        return String.format(System.Label.AQP_PC_Template_Forti_Consumi, new List<String>{ bp.Name, r.BP, r.Contratto, ts, r.UltimaLettura, indirizzoImpianto });
    }

    private static String buildSmsBody(ForteConsumoRequest r, DateTime whenDt) {
        String ts = whenDt.format('dd/MM/yyyy HH:mm:ss');
        return String.format(System.Label.AQP_PC_Template_SMS_Forti_Consumi, new List<String>{ r.BP, r.Contratto, r.UltimaLettura, ts });
    }

    // Parser formato "GG-MM-AAAA HH:MM:SS" → DateTime (timezone default org)
    private static DateTime parseDdMmYyyy(String s) {
        if (String.isBlank(s) || s.length() < 19) {
            throw new MyException('Formato non valido');
        }
        List<String> parts = s.split(' ');
        if (parts.size() < 2)
            throw new MyException('Formato non valido');
        List<String> dmy = parts[0].split('-');
        List<String> hms = parts[1].split(':');
        if (dmy.size() != 3 || hms.size() != 3)
            throw new MyException('Formato non valido');

        Integer dd = Integer.valueOf(dmy[0]);
        Integer mm = Integer.valueOf(dmy[1]);
        Integer yyyy = Integer.valueOf(dmy[2]);
        Integer HH = Integer.valueOf(hms[0]);
        Integer MI = Integer.valueOf(hms[1]);
        Integer SS = Integer.valueOf(hms[2]);

        Date d = Date.newInstance(yyyy, mm, dd);
        Time t = Time.newInstance(HH, MI, SS, 0);
        return DateTime.newInstance(d, t);
    }

    global class ForteConsumoRequest {
        public String BP;
        public String Contratto;
        public String UltimaLettura;
        public String ConsumoAtteso;
        public String ConsumoEffettivo;
        public String Timestamp;
        // eventuali altri campi tecnici OP_5
    }

    global class ForteConsumoResponse {
        global String Esito { get; set; }
        global String Message { get; set; }
    }
}