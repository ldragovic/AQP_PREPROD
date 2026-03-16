@RestResource(urlMapping='/scanARCO') //LDRAGO 20231003
global with sharing class AQP_ScanARCO {
    @HttpPost
    global static ScanARCOResponse post() {
        RestRequest request = RestContext.request;
        ScanARCOResponse response = new ScanARCOResponse();
        ScanARCORequest sca = new ScanARCORequest();
        sca = (ScanARCORequest) JSON.deserialize(request.requestBody.toString(), ScanARCORequest.class);
        if (String.isBlank(sca.Ticket_ID)) {
            response.IntegrationStatus = 'KO';
            response.IntegrationMessage = 'Ticket_ID è obbligatorio';
            return response;
        }
        String IdOwnerEmail;
        String idAdmin = System.Label.AQP_Id_Admin_User_ScanARCO;
        String emailAdmin = [SELECT Email FROM user WHERE id = :idAdmin].Email;

        //LDRAGO 20240125 MOD per gestire la possibilità che in Numero_Preventivo siano passati 2 valori START
        //Si assume che il parametro Numero_Preventivo contenga Numero_Preventivo e Codice ZCOC separati da ";" e che la prima posizione sia riservata al Preventivo, la seconda alla ZCOC
        if (sca.Ticket_ID != null && sca.Ticket_ID.contains(';') && sca.Ticket_ID.length() >= 2) {
            List<String> slices = sca.Ticket_ID.split(';');
            sca.Ticket_ID = slices[0];
            if (slices.size() > 1) {
                sca.Operazione = slices[1];
            }
        }
        //LDRAGO 20240125 MOD per gestire la possibilità che in Numero_Preventivo siano passati 2 valori END
        try {
            //trovo la mail destinataria
            List<Case> caso = new List<Case>();
            caso = [SELECT owner.Email, owner.Name, ownerid FROM Case WHERE AQP_Ticket_ID__c = :sca.Ticket_ID LIMIT 1];
            if (caso.size() <= 0) {
                response.IntegrationStatus = 'KO';
                response.IntegrationMessage = 'Ticket_ID non presente a sistema';
                return response;
            }
            if (caso[0].Owner.Name == 'Coda Attesa CEC') {
                caso[0].OwnerId = [SELECT id FROM Group WHERE DeveloperName = 'CEC' LIMIT 1].Id;
                caso[0].Status = 'Assegnato';
                update caso;
                response.IntegrationStatus = 'OK';
                response.IntegrationMessage = 'Invio Notifica effettuato con successo';
                return response;
            }
            IdOwnerEmail = caso[0].ownerId;
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            OrgWideEmailAddress[] owea = [SELECT Id FROM OrgWideEmailAddress WHERE DisplayName = 'AQP NEW CRM'];
            if (owea.size() > 0) {
                email.setOrgWideEmailAddressId(owea.get(0).Id);
            }

            if (!String.isBlank(sca.Operazione) && sca.Operazione.equalsIgnoreCase('s')) {
                if (String.isBlank(caso[0].owner.Email)) {
                    //invio mail di notifica all'admin poiché la coda non ha una email assegnata
                    email.setTargetObjectId(idAdmin);
                    email.setReplyTo('ScanARCO@notifiche.it');
                    //email.setSenderDisplayName('SCAN ARCO');
                    email.setSubject('Email per la notifica di sollecito sul case ' + sca.Ticket_ID);
                    email.setPlainTextBody('Gentile Admin AQP,\n il cliente associato al case ' + sca.Ticket_ID + ' ha sollecitato l’avanzamento della pratica, ma non è stato possibile l’invio della notifica poiché non è associata alcuna mail alla coda ' + caso[0].owner.Name + ' attualmente owner del case.');
                    email.setSaveAsActivity(false);
                    if (!Test.isRunningTest()) {
                        Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{ email });
                    }

                    //Rispondo KO al chiamante
                    response.IntegrationStatus = 'OK';
                    response.IntegrationMessage = 'Titolare del case non associato ad una email. L\'amministratore è stato notificato all\'indirizzo ' + emailAdmin;
                    AQP_ErrorLogUtility.createErrorLog('AQP_ScanARCO', 'OK Sollecito, Missing owner email', JSON.serialize(sca), JSON.serialize(response), '', 'AQP_Log_RT');
                    return response;
                }

                //invio mail di notifica

                if (IdOwnerEmail.startsWith('00G')) {
                    email.setToAddresses(new List<String>{ caso[0].owner.Email });
                } else {
                    email.setTargetObjectId(IdOwnerEmail);
                }
                email.setReplyTo('ScanARCO@notifiche.it');
                //email.setSenderDisplayName('SCAN ARCO');
                email.setSubject('Sollecito per case #: ' + sca.Ticket_ID);
                email.setPlainTextBody('Gentile ' + caso[0].owner.Name + ', \n il cliente associato al case #: ' + sca.Ticket_ID + ' ha sollecitato l’avanzamento della pratica.');
                email.setSaveAsActivity(false);
                if (!Test.isRunningTest()) {
                    Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{ email });
                }

                //setto response OK
                response.IntegrationStatus = 'OK';
                response.IntegrationMessage = 'Notifica inviata a ' + caso[0].owner.Name + ' per il Ticket ID: ' + sca.Ticket_ID;
                response.Ticket_ID = sca.Ticket_ID;
                AQP_ErrorLogUtility.createErrorLog('AQP_ScanARCO', 'OK sollecito, OK owner email', JSON.serialize(sca), JSON.serialize(response), '', 'AQP_Log_RT');
                return response;
            } else {
                if (String.isBlank(caso[0].owner.Email)) {
                    //invio mail di notifica all'admin poiché la coda non ha una email assegnata
                    email.setTargetObjectId(idAdmin);
                    email.setReplyTo('ScanARCO@notifiche.it');
                    //email.setSenderDisplayName('SCAN ARCO');
                    email.setSubject('Email per la notifica di nuovi documenti sul case ' + sca.Ticket_ID + ' MANCANTE');
                    email.setPlainTextBody('Gentile Admin AQP,\n sono disponibili nuovi documenti associati al case ' + sca.Ticket_ID + ' assegnato alla coda ' + caso[0].owner.Name + ', ma non è stato possibile l’invio della notifica poiché non è associata alcuna mail alla coda ' + caso[0].owner.Name);
                    email.setSaveAsActivity(false);
                    if (!Test.isRunningTest()) {
                        Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{ email });
                    }

                    //Rispondo KO al chiamante
                    response.IntegrationStatus = 'OK';
                    response.IntegrationMessage = 'Titolare del case non associato ad una email. L\'amministratore è stato notificato all\'indirizzo ' + emailAdmin;
                    AQP_ErrorLogUtility.createErrorLog('AQP_ScanARCO', 'OK documenti, Missing owner email', JSON.serialize(sca), JSON.serialize(response), '', 'AQP_Log_RT');
                    return response;
                }

                //invio mail di notifica
                if (IdOwnerEmail.startsWith('00G')) {
                    email.setToAddresses(new List<String>{ caso[0].owner.Email });
                } else {
                    email.setTargetObjectId(IdOwnerEmail);
                }
                email.setReplyTo('ScanARCO@notifiche.it');
                //email.setSenderDisplayName('SCAN ARCO');
                email.setSubject('Notifica Nuovi Documenti per case #: ' + sca.Ticket_ID);
                email.setPlainTextBody('Gentile ' + caso[0].owner.Name + ', \n sono disponibili nuovi documenti associati al case #: ' + sca.Ticket_ID + ' a te assegnato.');
                email.setSaveAsActivity(false);
                if (!Test.isRunningTest()) {
                    Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{ email });
                }

                //setto response OK
                response.IntegrationStatus = 'OK';
                response.IntegrationMessage = 'Notifica inviata a ' + caso[0].owner.Name + ' per il Ticket ID: ' + sca.Ticket_ID;
                response.Ticket_ID = sca.Ticket_ID;
                AQP_ErrorLogUtility.createErrorLog('AQP_ScanARCO', 'OK documenti, OK owner email', JSON.serialize(sca), JSON.serialize(response), '', 'AQP_Log_RT');
            }
            return response;
        } catch (Exception e) {
            response.IntegrationStatus = 'KO';
            response.IntegrationMessage = 'Invio Notifica Fallito';
            AQP_ErrorLogUtility.createErrorLog('AQP_ScanARCO', 'post() - KO APEX', JSON.serialize(sca), e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            return response;
        }
    }

    global class ScanARCORequest {
        public String Ticket_ID;
        public String Operazione;
    }

    global class ScanARCOResponse {
        global String IntegrationStatus { get; set; }
        global String IntegrationMessage { get; set; }
        global String Ticket_ID { get; set; }
    }
}