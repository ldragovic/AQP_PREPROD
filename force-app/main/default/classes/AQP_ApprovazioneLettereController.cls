public with sharing class AQP_ApprovazioneLettereController {
    public static boolean isMassiva = false;

    @Auraenabled(cacheable=false)
    public static GetDataWRP getData(String recordId, Boolean isNewRichiesta, String arcoJSON) {
        try {
            String userId = UserInfo.getUserId();
            User u = [SELECT Id, Name, ManagerId, Manager.Name FROM User WHERE Id = :userId LIMIT 1];
            GetDataWRP wrp = new GetDataWRP();
            List<AQP_ApprovazioneLettera__c> reqList = [
                SELECT id, Name, AQP_Stato_Richiesta__c, AQP_Case__c, AQP_Approvatore__c, AQP_Approvatore__r.Name, AQP_Approvatore_Alternativo__c, AQP_Approvatore_Alternativo__r.Name, AQP_Note_Approvatore__c, AQP_Note_Operatore__c, AQP_Userthatsign__c, AQP_Operatore__c, AQP_Operatore__r.Name, AQP_Modalita_Invio_Allegati__c, AQP_Destinatario__c, AQP_Via_Destinatario__c, AQP_Indirizzo_Email_PEC__c, AQP_Provincia_Destinatario__c, AQP_Civico_Destinatario__c, AQP_Nazione_Destinatario__c, AQP_CAP_Destinatario__c, AQP_Citta_Destinatario__c, AQP_EmailFrom__c, AQP_CC__c, AQP_Body__c
                FROM AQP_ApprovazioneLettera__c
                WHERE AQP_Case__c = :recordId
                ORDER BY Name
            ];

            System.debug('reqList:' + reqList);
            Case thisCase = [SELECT id, AccountId, AQP_Email_Ricontatto__c, AQP_Gruppo_Lavorazione__c, Status FROM Case WHERE id = :recordId LIMIT 1];
            // Task t = [SELECT id, AQP_Azione__c FROM Task WHERE WhatId = :thisCase.Id AND Status = 'Open' Limit 1];
            //[START MOD 12/12/2023] @Author: Carmine Calvanese @Description:

            List<Task> t = [SELECT id, AQP_Azione__c FROM Task WHERE WhatId = :thisCase.Id AND Status = 'Open' ORDER BY createddate DESC LIMIT 1];
            if (!t.isEmpty()) {
                if (t[0].AQP_Azione__c.equalsIgnoreCase('ApprovazioneLettera')) {
                    wrp.showApprovazione = true;
                } else {
                    wrp.showApprovazione = false;
                }
            } else if (thisCase.Status == AQP_Constants.CASE_STATO_CHIUSO) {
                wrp.showApprovazione = true;
            }

            if (thisCase.AQP_Gruppo_Lavorazione__c == 'Direzione_Commerciale') {
                wrp.isGruppoCommerciale = true;
            }
            //[END MOD 12/12/2023] @Author: Carmine Calvanese @Description:
            String approvazioneId = '';
            wrp.daInviare = false;
            if (reqList.size() > 0) {
                for (AQP_ApprovazioneLettera__c rql : reqList) {
                    System.debug('u.Id: ' + u.Id);
                    System.debug('rql.AQP_Approvatore_Alternativo__c: ' + rql.AQP_Approvatore_Alternativo__c);
                    System.debug('rql.AQP_Operatore__c: ' + rql.AQP_Operatore__c);
                    System.debug('rql.AQP_Approvatore__c: ' + rql.AQP_Approvatore__c);

                    if (u.Id == rql.AQP_Approvatore_Alternativo__c) {
                        wrp.isGuest = false;
                        wrp.isManager = false;
                        wrp.isApprovatoreAlternativo = true;
                    } else if (u.Id == rql.AQP_Approvatore__c) {
                        wrp.isManager = true;
                        wrp.isGuest = false;
                        wrp.isApprovatoreAlternativo = false;
                    } else if (u.Id == rql.AQP_Operatore__c) {
                        wrp.isGuest = false;
                        wrp.isManager = false;
                        wrp.isApprovatoreAlternativo = false;
                    } else {
                        wrp.isManager = false;
                        wrp.isGuest = true;
                        wrp.isApprovatoreAlternativo = false;
                    }

                    if (rql.AQP_Stato_Richiesta__c != 'Annullata' && rql.AQP_Stato_Richiesta__c != 'Approvata') {
                        approvazioneId = rql.Id;
                    }

                    if (rql.AQP_Stato_Richiesta__c == 'Da Inviare') {
                        wrp.daInviare = true;
                    }

                    //if (rql.AQP_Stato_Richiesta__c != 'Annullata' || rql.AQP_Stato_Richiesta__c == 'Approvata' || rql.AQP_Stato_Richiesta__c == 'Da Inviare') {
                    if (rql.AQP_Stato_Richiesta__c != 'Annullata') {
                        wrp.alredyOpen = true;
                        break;
                    } else if (rql.AQP_Stato_Richiesta__c == 'Annullata') {
                        wrp.alredyOpen = false;
                    }
                }
            }

            wrp.listOfRequest = reqList;
            wrp.currentUser = u;
            if (String.isNotBlank(approvazioneId)) {
                wrp.allegati = getAllegati(thisCase.Id, approvazioneId, arcoJSON);
            }
            return wrp;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @Auraenabled(cacheable=false)
    public static GetDataWRP managerController(String jsonApprovazione, String caseId, String type, String arcoJSON) {
        try {
            AQP_ApprovazioneLettera__c lettera = (AQP_ApprovazioneLettera__c) JSON.deserialize(jsonApprovazione, AQP_ApprovazioneLettera__c.class);
            String result = 'OK';
            // if(type == 'Invia' || type == 'Approva e Invia'){
            //     result = signDocumentGeneration(caseId, lettera);
            // }
            if (result == 'OK') {
                upsert lettera;
            }
            return getData(caseId, true, arcoJSON);
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @Auraenabled(cacheable=false)
    public static GetDataWRP deleteRichiesta(String caseId, String idRichiesta, String arcoJSON) {
        try {
            List<AQP_ApprovazioneLettera__c> listToDelete = [SELECT id FROM AQP_ApprovazioneLettera__c WHERE id = :idRichiesta];

            delete listToDelete;
            return getData(caseId, true, arcoJSON);
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @Auraenabled(cacheable=false)
    public static allegatiWRP getAllegati(String caseId, String approvazioneId, String arcoJSON) {
        try {
            allegatiWRP result = new allegatiWRP();

            Map<String, AQP_Whitelist_Doc_Approvazione_Lettera__c> formati = AQP_Whitelist_Doc_Approvazione_Lettera__c.getAll(); //MOD 06/02/2024 d.basso@almaviva.it gestione estensione file
            List<AQP_Allegati_Lettera__c> fileOfRichiesta = [SELECT id, Name, AQP_idContentVersion__c, AQP_idFascicolo__c, AQP_idDocumento__c, AQP_ContentId__c FROM AQP_Allegati_Lettera__c WHERE AQP_Approvazione_Lettera__c = :approvazioneId];
            result.allegatiInseriti = fileOfRichiesta;

            List<ContentDocumentLink> linkOfDocument = [
                SELECT id, ContentDocument.FileExtension, ContentDocument.Title, LinkedEntityId, ShareType, ContentDocumentId, ContentDocument.LatestPublishedVersionId, ContentDocument.LatestPublishedVersion.ContentId__c
                FROM ContentDocumentLink
                WHERE LinkedEntityId = :caseId
            ];
            List<aQP_DocumentiArcoController.Documento> allegatiARCO = new List<aQP_DocumentiArcoController.Documento>();
            if (String.isNotBlank(arcoJSON)) {
                allegatiARCO = (List<aQP_DocumentiArcoController.Documento>) JSON.deserialize(arcoJSON, List<aQP_DocumentiArcoController.Documento>.class);
            }

            result.allegatiNonInseriti = new List<AQP_Allegati_Lettera__c>();
            List<AQP_Allegati_Lettera__c> tuttiGliAllegati = new List<AQP_Allegati_Lettera__c>();

            /*if (allegatiARCO.size() > 0) {
                for (aQP_DocumentiArcoController.Documento d : allegatiARCO) {
                    for (AQP_Whitelist_Doc_Approvazione_Lettera__c formato : formati.values()) {
                        //MOD 06/02/2024 d.basso@almaviva.it gestione estensione file
                        //MOD 06/02/2024 d.basso@almaviva.it gestione estensione file
                        if (d.titoloDocumento.endsWithIgnoreCase(formato.name)) {
                            //MOD 06/02/2024 d.basso@almaviva.it gestione estensione file
                            AQP_Allegati_Lettera__c itemOfAllegatiList = new AQP_Allegati_Lettera__c(AQP_idFascicolo__c = d.idFascicolo, AQP_Approvazione_Lettera__c = approvazioneId, AQP_idDocumento__c = d.idDocumento, Name = d.titoloDocumento);
                            result.allegatiNonInseriti.add(itemOfAllegatiList);
                            tuttiGliAllegati.add(itemOfAllegatiList);
                        } //MOD 06/02/2024 d.basso@almaviva.it gestione estensione file
                    } //MOD 06/02/2024 d.basso@almaviva.it gestione estensione file
                }
            }*/

            //Gestione SFDC file
            for (ContentDocumentLink d : linkOfDocument) {
                for (AQP_Whitelist_Doc_Approvazione_Lettera__c formato : formati.values()) {
                    if (d.ContentDocument.FileExtension == formato.name) {
                        AQP_Allegati_Lettera__c itemOfAllegatiList = new AQP_Allegati_Lettera__c(AQP_Approvazione_Lettera__c = approvazioneId, AQP_idContentVersion__c = d.ContentDocument.LatestPublishedVersionId, AQP_ContentId__c = d.ContentDocument.LatestPublishedVersion.ContentId__c, Name = d.ContentDocument.Title);
                        result.allegatiNonInseriti.add(itemOfAllegatiList);
                        tuttiGliAllegati.add(itemOfAllegatiList);
                        break;
                    }
                }
            }

            if (fileOfRichiesta.size() > 0) {
                result.allegatiNonInseriti = new List<AQP_Allegati_Lettera__c>();

                for (AQP_Allegati_Lettera__c item : tuttiGliAllegati) {
                    Boolean isFind = false;
                    for (AQP_Allegati_Lettera__c insAllegati : fileOfRichiesta) {
                        if (item.AQP_idContentVersion__c == null && insAllegati.AQP_idDocumento__c == item.AQP_idDocumento__c && insAllegati.AQP_idFascicolo__c == item.AQP_idFascicolo__c) {
                            isFind = true;
                        } else if (item.AQP_idContentVersion__c != null && insAllegati.AQP_idContentVersion__c == item.AQP_idContentVersion__c) {
                            isFind = true;
                        }
                    }

                    if (!isFind) {
                        AQP_Allegati_Lettera__c itemNonInserito = new AQP_Allegati_Lettera__c(AQP_idFascicolo__c = item.AQP_idFascicolo__c, AQP_Approvazione_Lettera__c = item.AQP_Approvazione_Lettera__c, AQP_idDocumento__c = item.AQP_idDocumento__c, AQP_idContentVersion__c = item.AQP_idContentVersion__c, AQP_ContentId__c = item.AQP_ContentId__c, Name = item.Name);
                        result.allegatiNonInseriti.add(itemNonInserito);
                    }
                }
            }

            result.esito = 'OK';
            return result;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @Auraenabled(cacheable=false)
    public static GetDataWRP creaNuovaRichiesta(String recordId, String arcoJSON) {
        try {
            GetDataWRP wrp = new GetDataWRP();

            System.debug('creaNuovaRichiesta');

            String userId = UserInfo.getUserId();
            User operatore = [SELECT Id, Name, ManagerId, Manager.Name FROM User WHERE Id = :userId LIMIT 1];
            String orgWideEmailAddressId = [SELECT Id, DisplayName FROM OrgWideEmailAddress WHERE DisplayName = 'aqp.it' LIMIT 1]?.Id;

            List<AQP_ApprovazioneLettera__c> thereIsARequest = [
                SELECT id, AQP_Modalita_Invio_Allegati__c, AQP_Destinatario__c, AQP_Via_Destinatario__c, AQP_Provincia_Destinatario__c, AQP_Stato_Richiesta__c, AQP_Civico_Destinatario__c, AQP_Nazione_Destinatario__c, AQP_CAP_Destinatario__c, AQP_Citta_Destinatario__c, LastModifiedDate, AQP_Indirizzo_Email_PEC__c, AQP_CC__c, AQP_EmailFrom__c
                FROM AQP_ApprovazioneLettera__c
                WHERE AQP_Case__c = :recordId
            ];
            Case thisCase = new Case();
            /* START MOD 05/12/2023 Author:d.basso@almaviva.it approvazione lettera*/
            thisCase = [
                SELECT id, AccountId, AQP_Email_Ricontatto__c, AQP_Gruppo_Lavorazione__c, AQP_Abitato__r.AQP_Provincia__c, AQP_Abitato__r.AQP_Compartmento__c, AQP_Via_Destinatario_lettera_di_chiusura__c, AQP_Nome_Destinatario_lettera_di_chiusur__c, AQP_Provincia_Destinatario_lettera_di_ch__c, AQP_Nazione_Destinatario_lettera_di_chiu__c, AQP_CAP_Destinatario_lettera_di_chiusura__c, AQP_Citt_Destinatario_lettera_di_chiusur__c
                FROM Case
                WHERE id = :recordId
                LIMIT 1
            ];
            //thisCase = [SELECT id, AccountId, AQP_Email_Ricontatto__c, AQP_Gruppo_Lavorazione__c FROM Case WHERE id = :recordId LIMIT 1];
            List<AQP_Approvatori__c> approvatori = [
                SELECT AQP_Primario__c, AQP_Alternativo__c, AQP_Provincia__c
                FROM AQP_Approvatori__c
                WHERE AQP_Gruppo__c = :thisCase.AQP_Gruppo_Lavorazione__c
            ];
            AQP_Approvatori__c approvatore = new AQP_Approvatori__c();
            if (thisCase.AQP_Abitato__r.AQP_Provincia__c != null) {
                string provincia = '';
                switch on thisCase.AQP_Abitato__r.AQP_Provincia__c {
                    when 'BA' {
                        provincia = 'Bari';
                    }
                    when 'TA' {
                        provincia = 'Taranto';
                    }
                    when 'LE' {
                        provincia = 'Lecce';
                    }
                    when 'BR' {
                        provincia = 'Brindisi';
                    }
                    when 'AV' {
                        provincia = 'Calitri';
                    }
                    when 'BT' {
                        provincia = 'Trani';
                    }
                    when 'FG' {
                        provincia = 'Foggia';
                    }
                }
                for (AQP_Approvatori__c approv : approvatori) {
                    if (approv.AQP_Provincia__c.containsIgnoreCase(provincia)) {
                        approvatore = approv;
                        break;
                    }
                }
            }
            /* END MOD 05/12/2023 Author:d.basso@almaviva.it approvazione lettera*/

            List<Account> customersAQP = [
                SELECT Id, Name, AQP_Indirizzo_Residenza__City__s, AQP_Indirizzo_Residenza__CountryCode__s, AQP_Indirizzo_Residenza__PostalCode__s, AQP_Indirizzo_Residenza__StateCode__s, AQP_Indirizzo_Residenza__Street__s, AQP_Indirizzo_Residenza__GeocodeAccuracy__s
                FROM Account
                WHERE id = :thisCase.AccountId
                LIMIT 1
            ];

            Account customer = new Account();
            if (customersAQP.size() > 0) {
                customer = customersAQP.get(0);
            }

            AQP_ApprovazioneLettera__c prevalorizzazioneRichiesta = new AQP_ApprovazioneLettera__c();
            AQP_ApprovazioneLettera__c newRichiesta = new AQP_ApprovazioneLettera__c();
            if (thereIsARequest.size() > 0) {
                for (AQP_ApprovazioneLettera__c al : thereIsARequest) {
                    if (al.AQP_Stato_Richiesta__c == 'Annullata') {
                        if (prevalorizzazioneRichiesta.LastModifiedDate == null || prevalorizzazioneRichiesta.LastModifiedDate < al.LastModifiedDate) {
                            prevalorizzazioneRichiesta = al;
                        }
                    }
                }
            }

            System.debug(prevalorizzazioneRichiesta);

            newRichiesta.AQP_Case__c = thisCase.Id;
            newRichiesta.AQP_Operatore__c = operatore.Id;

            /* START MOD 05/12/2023 Author:d.basso@almaviva.it approvazione lettera*/
            //newRichiesta.AQP_Approvatore__c = operatore.ManagerId;
            if (approvatore != null) {
                newRichiesta.AQP_Approvatore__c = (approvatore.AQP_Primario__c != null ? approvatore.AQP_Primario__c : null);
                newRichiesta.AQP_Approvatore_Alternativo__c = (approvatore.AQP_Alternativo__c != null ? approvatore.AQP_Alternativo__c : null);
            }
            /* END MOD 05/12/2023 Author:d.basso@almaviva.it approvazione lettera*/

            /*newRichiesta.AQP_Via_Destinatario__c = prevalorizzazioneRichiesta.AQP_Via_Destinatario__c != null ? prevalorizzazioneRichiesta.AQP_Via_Destinatario__c : thisCase.AQP_Via_Destinatario_lettera_di_chiusura__c;
            newRichiesta.AQP_Destinatario__c = prevalorizzazioneRichiesta.AQP_Destinatario__c != null ? prevalorizzazioneRichiesta.AQP_Destinatario__c : thisCase.AQP_Nome_Destinatario_lettera_di_chiusur__c;
            newRichiesta.AQP_Provincia_Destinatario__c = prevalorizzazioneRichiesta.AQP_Provincia_Destinatario__c != null ? prevalorizzazioneRichiesta.AQP_Provincia_Destinatario__c : thisCase.AQP_Provincia_Destinatario_lettera_di_ch__c;
            newRichiesta.AQP_Nazione_Destinatario__c = prevalorizzazioneRichiesta.AQP_Nazione_Destinatario__c != null ? prevalorizzazioneRichiesta.AQP_Nazione_Destinatario__c : thisCase.AQP_Nazione_Destinatario_lettera_di_chiu__c;
            newRichiesta.AQP_CAP_Destinatario__c = prevalorizzazioneRichiesta.AQP_CAP_Destinatario__c != null ? prevalorizzazioneRichiesta.AQP_CAP_Destinatario__c : thisCase.AQP_CAP_Destinatario_lettera_di_chiusura__c;
            newRichiesta.AQP_Citta_Destinatario__c = prevalorizzazioneRichiesta.AQP_Citta_Destinatario__c != null ? prevalorizzazioneRichiesta.AQP_Citta_Destinatario__c : thisCase.AQP_Citt_Destinatario_lettera_di_chiusur__c;
            newRichiesta.AQP_Modalita_Invio_Allegati__c = prevalorizzazioneRichiesta.AQP_Modalita_Invio_Allegati__c != null ? prevalorizzazioneRichiesta.AQP_Modalita_Invio_Allegati__c : null;
            newRichiesta.AQP_Stato_Richiesta__c = 'Aperto';
            newRichiesta.AQP_Indirizzo_Email_PEC__c = thisCase.AQP_Email_Ricontatto__c == null ? prevalorizzazioneRichiesta.AQP_Indirizzo_Email_PEC__c : thisCase.AQP_Email_Ricontatto__c;
            newRichiesta.AQP_CC__c = prevalorizzazioneRichiesta.AQP_CC__c != null ? prevalorizzazioneRichiesta.AQP_CC__c : null;*/

            /*newRichiesta.AQP_Via_Destinatario__c = thisCase.AQP_Via_Destinatario_lettera_di_chiusura__c;
            newRichiesta.AQP_Destinatario__c = thisCase.AQP_Nome_Destinatario_lettera_di_chiusur__c;
            newRichiesta.AQP_Provincia_Destinatario__c = thisCase.AQP_Provincia_Destinatario_lettera_di_ch__c;
            newRichiesta.AQP_Nazione_Destinatario__c = thisCase.AQP_Nazione_Destinatario_lettera_di_chiu__c;
            newRichiesta.AQP_CAP_Destinatario__c = thisCase.AQP_CAP_Destinatario_lettera_di_chiusura__c;
            newRichiesta.AQP_Citta_Destinatario__c = thisCase.AQP_Citt_Destinatario_lettera_di_chiusur__c;*/
            newRichiesta.AQP_Modalita_Invio_Allegati__c = prevalorizzazioneRichiesta.AQP_Modalita_Invio_Allegati__c != null ? prevalorizzazioneRichiesta.AQP_Modalita_Invio_Allegati__c : null;
            newRichiesta.AQP_Stato_Richiesta__c = 'Aperto';
            newRichiesta.AQP_Indirizzo_Email_PEC__c = thisCase.AQP_Email_Ricontatto__c == null ? prevalorizzazioneRichiesta.AQP_Indirizzo_Email_PEC__c : thisCase.AQP_Email_Ricontatto__c;
            newRichiesta.AQP_CC__c = prevalorizzazioneRichiesta.AQP_CC__c != null ? prevalorizzazioneRichiesta.AQP_CC__c : null;

            // newRichiesta.AQP_EmailFrom__c = prevalorizzazioneRichiesta.AQP_EmailFrom__c != null ? prevalorizzazioneRichiesta.AQP_EmailFrom__c : null;
            newRichiesta.AQP_EmailFrom__c = orgWideEmailAddressId;

            /* START MOD 05/12/2023 Author:d.basso@almaviva.it approvazione lettera*/
            //if (thisCase.AQP_Gruppo_Lavorazione__c == 'Direzione_Commerciale') {
            //    newRichiesta.AQP_Approvatore_Alternativo__c = System.Label.AQP_idApprovatore_Direzione_Commerciale;
            //}
            /* END MOD 05/12/2023 Author:d.basso@almaviva.it approvazione lettera*/

            insert newRichiesta;
            wrp = getData(recordId, true, arcoJSON);
            wrp.newRichiesta = newRichiesta;

            return wrp;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @Auraenabled(cacheable=false)
    public static String save(String jsonApprovazione, String jsonAllegatiDelete, String jsonallegatiInsert, String operation) {
        try {
            String result = 'OK';

            AQP_ApprovazioneLettera__c lettera = (AQP_ApprovazioneLettera__c) JSON.deserialize(jsonApprovazione, AQP_ApprovazioneLettera__c.class);
            List<AQP_Allegati_Lettera__c> insertListAllegati = (List<AQP_Allegati_Lettera__c>) JSON.deserialize(jsonallegatiInsert, List<AQP_Allegati_Lettera__c>.class);
            List<AQP_Allegati_Lettera__c> deleteListAllegati = (List<AQP_Allegati_Lettera__c>) JSON.deserialize(jsonAllegatiDelete, List<AQP_Allegati_Lettera__c>.class);
            CustomNotificationType notificationType = [
                SELECT Id, DeveloperName
                FROM CustomNotificationType
                WHERE DeveloperName = 'AQP_CustomNotificationType'
            ];
            if (operation != null && lettera != null && operation == 'Non Approvare') {
                Case caseOfApprovazione = new Case();
                caseOfApprovazione.Id = lettera.AQP_Case__c;
                caseOfApprovazione.OwnerId = lettera.AQP_Operatore__c;
                caseOfApprovazione.AQP_TechSkip__c = true;
                caseOfApprovazione.AQP_Approvazione_in_corso__c = false;
                update caseOfApprovazione;
                AQP_ApprovazioneLettera__c lett = [SELECT id, AQP_Case__r.AQP_TICKET_ID__c, AQP_Approvatore__r.Name, AQP_Note_Approvatore__c FROM AQP_ApprovazioneLettera__c WHERE id = :lettera.Id];
                Set<String> users = new Set<String>();
                users.add(lettera.AQP_Operatore__c);
                String title = 'Approvazione non approvata - ' + lett.AQP_Case__r.AQP_TICKET_ID__c;
                string messageBody = 'Approvatore : ' + lett.AQP_Approvatore__r.Name + ' - Note Approvatore : ' + lett.AQP_Note_Approvatore__c;
                string idCase = lettera.AQP_Case__c;
                AQP_SendCustomNotificationUtility.notifyUsers(users, idCase, title, messageBody, notificationType.Id);
            } else if (operation != null && lettera != null && operation == 'Approva') {
                AQP_ApprovazioneLettera__c lett = [SELECT Id, AQP_Case__r.AQP_TICKET_ID__c, AQP_Approvatore__r.Name, AQP_Approvatore__c, AQP_Note_Approvatore__c, AQP_Approvatore_Alternativo__r.Name FROM AQP_ApprovazioneLettera__c WHERE id = :lettera.Id];
                Set<String> users = new Set<String>();
                users.add(lettera.AQP_Operatore__c);
                String title = 'Approvazione Lettera - ' + lett.AQP_Case__r.AQP_TICKET_ID__c;
                string messageBody = 'Da : ' + lett.AQP_Approvatore_Alternativo__r.Name + ' - Note Responsabile : ' + lett.AQP_Note_Approvatore__c;
                string idCase = lettera.AQP_Case__c;
                AQP_SendCustomNotificationUtility.notifyUsers(users, idCase, title, messageBody, notificationType.Id);
            }

            //System.debug(insertListAllegati[0].AQP_ContentId__c);

            upsert insertListAllegati;
            delete deleteListAllegati;
            update lettera;
            return result;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @Auraenabled(cacheable=false)
    public static GetDataWRP mandaInApprovazione(String recordId, String aprvLettera, String arcoJSON) {
        //        try {
        GetDataWRP wrp = new GetDataWRP();
        System.debug('mandaInApprovazione - 1');
        String userId = UserInfo.getUserId();
        User operatore = [SELECT Id, Name, ManagerId, Manager.Name FROM User WHERE Id = :userId LIMIT 1];

        AQP_ApprovazioneLettera__c letteraToSendInApprovazione = (AQP_ApprovazioneLettera__c) JSON.deserialize(aprvLettera, AQP_ApprovazioneLettera__c.class);
        System.debug('mandaInApprovazione - 2: ' + letteraToSendInApprovazione);

        Case thisCase = [SELECT id, OwnerId FROM Case WHERE id = :recordId];
        System.debug('mandaInApprovazione - 3: ' + operatore.Managerid + ';' + thisCase.OwnerId);
        // thisCase.OwnerId = thisCase.OwnerId != operatore.Managerid ? operatore.Managerid : thisCase.OwnerId;
        //letteraToSendInApprovazione.OwnerId = operatore.Managerid;
        thisCase.OwnerId = letteraToSendInApprovazione.AQP_Approvatore__c;

        letteraToSendInApprovazione.OwnerId = letteraToSendInApprovazione.AQP_Approvatore__c;
        System.debug('mandaInApprovazione - 4');

        letteraToSendInApprovazione.AQP_Stato_Richiesta__c = 'In Approvazione';
        thisCase.id = recordId;
        thisCase.AQP_Approvazione_in_corso__c = true;
        System.debug('mandaInApprovazione - 5');
        thisCase.AQP_TechSkip__c = true;
        thisCase.AQP_OwnerTemp__c = null;
        thisCase.AQP_SkipTrigger__c = true;
        update thisCase;
        System.debug('mandaInApprovazione - 6');
        //update thisCase;
        update letteraToSendInApprovazione;
        System.debug('mandaInApprovazione - 7');
        wrp = getData(recordId, true, arcoJSON);
        System.debug('mandaInApprovazione - 8');
        futureCaseShare(recordId);
        return wrp;
        //        } catch (Exception e) {
        //            throw new AuraHandledException(e.getMessage());
        //        }
    }

    @Future(Callout=true)
    public static void futureCaseShare(string cdId) {
        String AQP_DevNamedCredential = 'callout:AQP_DevNamedCredential';
        Http http = new Http();
        map<string, string> request = new Map<string, string>();
        request.put('caseId', cdId);

        HttpRequest req = new HttpRequest();
        req.setMethod('POST');
        req.setEndpoint(AQP_DevNamedCredential + '/services/apexrest/createCaseShare');
        req.setBody(JSON.serialize(request));
        req.setHeader('Content-type', 'application/json;charset=UTF-8;');
        HttpResponse res = http.send(req);
        string esito = res.getBody();
    }

    @Auraenabled(cacheable=false)
    public static GetDataWRP signDocumentGeneration(String caseId, String appId, String arcoJSON, String userThatSign) {
        try {
            System.debug('signDocumentGeneration');
            String result = 'OK';
            Case caseRecord = [SELECT id, AQP_Abitato__r.AQP_Provincia__c, AQP_Gruppo_Lavorazione__c, CaseNumber FROM Case WHERE id = :caseId];

            AQP_ApprovazioneLettera__c app = [
                SELECT id, Name, AQP_Stato_Richiesta__c, AQP_Case__c, AQP_Approvatore__c, AQP_Approvatore__r.Name, AQP_Approvatore_Alternativo__c, AQP_Approvatore_Alternativo__r.Name, AQP_Note_Approvatore__c, AQP_Note_Operatore__c, AQP_Userthatsign__c, AQP_Operatore__c, AQP_Operatore__r.Name, AQP_Modalita_Invio_Allegati__c, AQP_Destinatario__c, AQP_Via_Destinatario__c, AQP_Indirizzo_Email_PEC__c, AQP_Provincia_Destinatario__c, AQP_Civico_Destinatario__c, AQP_Nazione_Destinatario__c, AQP_CAP_Destinatario__c, AQP_Citta_Destinatario__c, AQP_Body__c, AQP_CC__c, AQP_EmailFrom__c
                FROM AQP_ApprovazioneLettera__c
                WHERE AQP_Case__c = :caseId AND id = :appId
                LIMIT 1
            ];
            System.debug('signDocumentGeneration - app:' + app);
            //Query per i file saLVATI SU arco
            // List<AQP_Allegati_Lettera__c> fileOfRichiesta = [SELECT id, Name, AQP_idContentVersion__c, AQP_idFascicolo__c, AQP_idDocumento__c, AQP_ContentId__c FROM AQP_Allegati_Lettera__c
            //                                                 WHERE AQP_Approvazione_Lettera__c =: app.Id AND AQP_idContentVersion__c = null];

            String nameRecordType = 'AQP_' + app.AQP_Modalita_Invio_Allegati__c;
            List<RecordType> rec = [SELECT id FROM RecordType WHERE DeveloperName = :nameRecordType LIMIT 1];

            System.debug('signDocumentGeneration - rec:' + rec);
            string body = 'Gentile Utente,\n' + 'in allegato forniamo il riscontro alla Sua istanza.\n\n' + 'Informiamo che quanto indicato e le eventuali attività svolte, sono conformi alle procedure previste, al Regolamento del Servizio Idrico Integrato, alla Carta del Servizio e dalle vigenti normative e delibere delle Autorità.\n' + 'Nel ringraziarLa si rimane a Sua disposizione, cordiali saluti\n\n' + 'Servizio Clienti\n' + 'Acquedotto Pugliese S.p.A. \n\n' + 'Numero Verde Servizio Assistenza Clienti: 800.085.853 Numero Verde Segnalazione Guasti e Pronto Intervento: 800.735.735 Numero Fax Commerciale: 080.231.3497 Numero verde automatico Autolettura: 800.903.851\n' + 'PEC: clienti@pec.aqp.it\n' + 'Sportello on line: www.aqpfacile.it\n' + 'APP: AQPfacile\n' + 'Portale web: www.aqp.it\n' + 'Prenotazione appuntamento presso Sportello di Assistenza Clienti: www.aqp.it ';
            string obj = 'Risposta alla Sua Richiesta ' + caseRecord.CaseNumber;
            AQP_Comunicazioni__c newComunicazione = new AQP_Comunicazioni__c(AQP_Oggetto_PEC__c = obj, AQP_Destinatario__c = app.AQP_Destinatario__c, AQP_CAP_Destinatario__c = app.AQP_CAP_Destinatario__c, AQP_Citta_Destinatario__c = app.AQP_Citta_Destinatario__c, AQP_Civico_Destinatario__c = app.AQP_Civico_Destinatario__c, AQP_Case__c = caseId, RecordTypeId = rec.get(0).Id, AQP_Nazione_Destinatario__c = app.AQP_Nazione_Destinatario__c, AQP_Provincia_Destinatario__c = app.AQP_Provincia_Destinatario__c, AQP_Stato__c = 'Bozza', AQP_Via_Destinatario__c = app.AQP_Via_Destinatario__c, AQP_Email_Pec__c = app.AQP_Indirizzo_Email_PEC__c, AQP_EmailTo__c = app.AQP_Indirizzo_Email_PEC__c, AQP_EmailFrom__c = app.AQP_EmailFrom__c, AQP_CC__c = app.AQP_CC__c, AQP_Body__c = body);

            System.debug('signDocumentGeneration - newComunicazione:' + newComunicazione);
            insert newComunicazione;

            System.debug('signDocumentGeneration - insert fatta');
            // List<AQP_AllegatiComunicazioni__c> newAllegatiComunicazione = new List<AQP_AllegatiComunicazioni__c>();
            // for(AQP_Allegati_Lettera__c l : fileOfRichiesta){
            //     AQP_AllegatiComunicazioni__c ac = new AQP_AllegatiComunicazioni__c(
            //         AQP_Comunicazioni__c = newComunicazione.Id,
            //         AQP_ContentVersion__c = l.AQP_idContentVersion__c,
            //         AQP_IdFascicolo__c = l.AQP_idFascicolo__c,
            //         AQP_IdDocumento__c = l.AQP_idDocumento__c
            //     );
            //     newAllegatiComunicazione.add(ac);
            // }

            // insert newAllegatiComunicazione;

            caseRecord.AQP_isFirmed__c = true;
            caseRecord.AQP_TechSkip__c = true;
            caseRecord.AQP_Approvazione_in_corso__c = false;
            caseRecord.AQP_checkPECLetteraAttached__c = true;
            caseRecord.AQP_DataRispostaScrittaSend__c = Datetime.now();
            string provincia = '';
            switch on caseRecord.AQP_Abitato__r.AQP_Provincia__c {
                when 'BA' {
                    provincia = 'Bari';
                }
                when 'TA' {
                    provincia = 'Taranto';
                }
                when 'LE' {
                    provincia = 'Lecce';
                }
                when 'FG' {
                    provincia = 'Foggia';
                }
                when 'BR' {
                    provincia = 'Brindisi';
                }
                when 'AV' {
                    provincia = 'Calitri';
                }
                when 'BT' {
                    provincia = 'Trani';
                }
            }
            // caseRecord.AQP_UrlFirma__c = 'AQP_' + UserInfo.LastName() + '_Signature';
            // caseRecord.AQP_UrlFirma__c = 'logoEngine';
            provincia = '%' + provincia + '%';
            //[START MOD 12/12/2023] @Author: Carmine Calvanese @Description:Nuova Logica per url Firma
            // caseRecord.AQP_UrlFirma__c = UserInfo.getFirstName() + ' ' + UserInfo.getLastName();
            List<AQP_Approvatori__c> approvatori = [
                SELECT AQP_Primario__c, AQP_Alternativo__c, AQP_Provincia__c, AQP_Gruppo__c
                FROM AQP_Approvatori__c
                WHERE AQP_Gruppo__c = :caseRecord.AQP_Gruppo_Lavorazione__c AND (AQP_Primario__c = :userThatSign OR AQP_Alternativo__c = :userThatSign) AND AQP_Provincia__c LIKE :provincia
            ];
            AQP_Approvatori__c approvatore = approvatori[0];

            String base = approvatore.AQP_Gruppo__c.replace(' ', '_');
            String compartimento = approvatore.AQP_Provincia__c.replace(',', '').replace(' ', '_');

            caseRecord.AQP_UrlFirma__c = base + (userThatSign == approvatore.AQP_Primario__c ? '' : '_ALT') + '-' + compartimento;
            //[END MOD 12/12/2023] @Author: Carmine Calvanese @Description:Nuova Logica per url Firma
            caseRecord.AQP_checkPECLetteraAttached__c = true; //MOD 07-02-2024 d.basso@almaviva.it

            System.debug('signDocumentGeneration - prima di update case');
            caseRecord.AQP_SkipTrigger__c = true;
            update caseRecord;

            System.debug('signDocumentGeneration - dopo di update case');
            //Avanzamento Motore
            Map<String, Object> ipOptions = new Map<String, Object>();
            Map<String, Object> ipInput = new Map<String, Object>();
            ipInput.put('caseId', caseRecord.Id);
            Map<String, Object> ipOutput = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService('AQP_Motore_Operazione', ipInput, ipOptions);
            ipInput = new Map<String, Object>();
            ipInput.put('caseId', caseRecord.Id);
            ipOutput = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService('AQP_Motore_Automatico', ipInput, ipOptions);

            List<String> casesId = new List<String>();
            casesId.add(caseId);
            if (!isMassiva) {
                Id batchInstanceId = Database.executeBatch(new AQP_ApprovazioneFirmaDocument_Batch(casesId), 200);
            }

            app.AQP_Userthatsign__c = userThatSign;
            app.AQP_Stato_Richiesta__c = 'Firma Documenti In Corso';
            update app;

            caseRecord.OwnerId = app.AQP_Operatore__c;
            caseRecord.AQP_OwnerTemp__c = null;
            caseRecord.AQP_SkipTrigger__c = true;
            update caseRecord;

            if (!isMassiva) {
                return getData(caseId, false, arcoJSON);
            } else {
                return new GetDataWRP();
            }
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_ApprovazioneLetteraMassiva_Batch', 'signDocumentGeneration', JSON.serialize(caseId), e.getMessage(), String.valueOf(e.getLineNumber()), null);
            return null;
        }
    }

    public class GetDataWRP {
        @AuraEnabled
        public List<AQP_ApprovazioneLettera__c> listOfRequest { get; set; }
        @AuraEnabled
        public AQP_ApprovazioneLettera__c newRichiesta { get; set; }

        //Allegati
        @AuraEnabled
        public allegatiWRP allegati { get; set; }
        @AuraEnabled
        public Object allegatiARCO { get; set; }

        @AuraEnabled
        public User currentUser { get; set; }
        @AuraEnabled
        public Account customer { get; set; }
        @AuraEnabled
        public Boolean alredyOpen { get; set; }
        @AuraEnabled
        public Boolean daInviare { get; set; }
        @AuraEnabled
        public Boolean isGruppoCommerciale { get; set; }
        @AuraEnabled
        public Boolean isManager { get; set; }
        @AuraEnabled
        public Boolean isApprovatoreAlternativo { get; set; }
        @AuraEnabled
        public Boolean isGuest { get; set; }
        @AuraEnabled
        public Boolean showApprovazione { get; set; }
    }

    public class allegatiWRP {
        @AuraEnabled
        public List<AQP_Allegati_Lettera__c> allegatiInseriti { get; set; }
        @AuraEnabled
        public List<AQP_Allegati_Lettera__c> allegatiNonInseriti { get; set; }
        @AuraEnabled
        public String esito { get; set; }
    }

    public class responseSave {
        @AuraEnabled
        public String esito { get; set; }
        @AuraEnabled
        public allegatiWRP resultSaveFile { get; set; }
        @AuraEnabled
        public GetDataWRP resultSaveAll { get; set; }
    }
}