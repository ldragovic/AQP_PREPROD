/**************
 *
 *
 *    *Authors: Team AQP Almaviva
 *    *Description: Classe per la gestione delle azioni del motore
 *      *Azioni del motore:
 *      * sospendiMilestone
 *      * completaMilestone
 *      * sbloccaMilestone
 *      *
 *    *Data: 03/2023
 *    *TestClass
 *
 *
 *************/

public with sharing class AQP_ApexEngineCallable implements Callable {
    public AQP_ApexEngineCallable() {
    }

    public class IntegrationException extends Exception {
    }

    public class Engine {
        public String Azione;
        public String Parametri;
        public String ContextId;
        public String FaseSuccessiva;
        public String OperazioneSuccessiva;
        public String TipoAzione;
        public String Fase;
        public String OrdineOperazione;
    }

    public RitornoOper assignToQueue(Map<String, Object> input) {
        RitornoOper ritorno = new RitornoOper();
        Engine engInput = parseEngine(input);
        //[START MOD A.A. 15/01/2024]  @Author:a.alberini@almaviva.it @Description:
        list<String> parameters = engInput.Parametri.split('#');
        String gruppoAssegnazione = parameters[0];
        string territory = null;
        if (parameters.size() > 1) {
            territory = parameters[1];
        }
        //[END MOD A.A. 15/01/2024] @Author:a.alberini@almaviva.it @Description:
        System.debug('GruppoAssegnazione-FAB: ' + gruppoAssegnazione);
        String caseId = engInput.ContextId;

        List<Case> caseList = [SELECT Id, OwnerId, AQP_Step__c, Data_Scadenza_Indicatore__c, AQP_Fase__c, AQP_Gruppo_Lavorazione__c, AQP_OrdineOperazione__c, AQP_OwnerId_Precedente__c FROM Case WHERE Id = :caseId];
        List<Group> queueList = [SELECT Id, DeveloperName, Name FROM Group WHERE DeveloperName = :gruppoAssegnazione AND Type = 'Queue'];
        string skillName = 'GRUPPO_' + gruppoAssegnazione;
        List<Skill> skills = [SELECT id FROM Skill WHERE DeveloperName = :skillName LIMIT 1];
        List<ServiceResource> sr = [SELECT Id, IsActive FROM ServiceResource WHERE RelatedRecordId = :UserInfo.getUserId() AND IsActive = TRUE];
        List<ServiceResourceSkill> srSkills = new List<ServiceResourceSkill>();
        if (skills.size() > 0 && sr.size() > 0) {
            srSkills = [SELECT Id, ServiceResourceId, SkillId FROM ServiceResourceSkill WHERE ServiceResourceId = :sr[0].Id AND SkillId = :skills[0].Id];
        }

        if (!caseList.isEmpty() && !queueList.isEmpty()) {
            System.debug('vecchio ownerId:' + caseList[0].OwnerId);
            caseList[0].AQP_OwnerId_Precedente__c = caseList[0].OwnerId;
            if (!(srSkills.size() > 0)) {
                caseList[0].AQP_OwnerTemp__c = queueList[0].Id;
            }
            /* START MOD 06/11/2023 Author:a.musto@almaviva.it CR => Adattamento Causali d'attesa*/
            caseList[0].AQP_Gruppo_di_Lavorazione_Precedente__c = caseList[0].AQP_Gruppo_Lavorazione__c;
            caseList[0].AQP_Gruppo_Lavorazione__c = queueList[0].Name;
            DateTime dtIndicatore = caseList[0].Data_Scadenza_Indicatore__c;
            if (dtIndicatore == null) {
                caseList[0].Priority = 'Nulla';
            } else {
                DateTime now = DateTime.now();
                // Calcola la differenza in giorni
                Integer daysDiff = now.date().daysBetween(dtIndicatore.date());
                if (daysDiff <= 2) {
                    caseList[0].Priority = 'Urgente';
                } else if (daysDiff <= 5) {
                    caseList[0].Priority = 'High';
                } else if (daysDiff <= 15) {
                    caseList[0].Priority = 'Medium';
                } else {
                    caseList[0].Priority = 'Low';
                }
            }

            /* END MOD 06/11/2023 Author:a.musto@almaviva.it CR => Adattamento Causali d'attesa*/
            //[START MOD A.A. 15/01/2024]  @Author:a.alberini@almaviva.it @Description:
            caseList[0].AQP_Skill_Territory__c = territory;
            //[END MOD A.A. 15/01/2024] @Author:a.alberini@almaviva.it @Description:
            System.debug('Utente che lancia IP_OperAutomatica => ' + UserInfo.getUserId());
            System.debug('nuovo ownerId:' + queueList[0].Id + ';' + queueList[0].DeveloperName);

            update caseList;
            ritorno.Stato = true;
            return ritorno;
        }
        ritorno.Messaggio = 'Case o Coda/Utente non trovato';
        ritorno.Stato = false;
        return ritorno;
    }
    public RitornoOper assegnaOwnerPrecedente(Map<String, Object> input) {
        RitornoOper ritorno = new RitornoOper();
        Engine engInput = parseEngine(input);
        //        String gruppoAssegnazione = engInput.Parametri;
        //        System.debug('GruppoAssegnazione-FAB: ' + gruppoAssegnazione);
        String caseId = engInput.ContextId;

        List<Case> caseList = [SELECT Id, OwnerId, AQP_Step__c, AQP_Fase__c, AQP_OrdineOperazione__c, AQP_OwnerId_Precedente__c FROM Case WHERE Id = :caseId];
        //        List<Group> queueList = [SELECT Id, DeveloperName FROM Group WHERE DeveloperName = :gruppoAssegnazione AND Type = 'Queue'];

        //      if (!caseList.isEmpty() && !queueList.isEmpty()) {
        if (!caseList.isEmpty()) {
            System.debug('vecchio ownerId:' + caseList[0].OwnerId);
            String ownerAppo = caseList[0].AQP_OwnerId_Precedente__c;
            caseList[0].AQP_OwnerId_Precedente__c = caseList[0].OwnerId;
            caseList[0].OwnerId = ownerAppo;
            System.debug('nuovo ownerId:' + caseList[0].OwnerId);

            update caseList;
            ritorno.Stato = true;
            return ritorno;
        }
        ritorno.Messaggio = 'Case o Coda/Utente non trovato';
        ritorno.Stato = false;
        return ritorno;
    }

    public RitornoOper assegnaParere(Map<String, Object> input) {
        RitornoOper ritorno = new RitornoOper();
        System.debug('assegnaParereMethod');
        List<SObject> sobjList = new List<SObject>();
        Engine engInput = parseEngine(input);
        String gruppoAssegnazione = engInput.Parametri;
        String caseId = engInput.ContextId;
        map<String, String> queueParereMap = new Map<String, String>();
        List<AQP_Parere_Queue_Setting__mdt> parereMdtList = [SELECT id, AQP_Queue__c, AQP_objectName__c FROM AQP_Parere_Queue_Setting__mdt];
        if (!parereMdtList.isEmpty()) {
            for (AQP_Parere_Queue_Setting__mdt parereQueue : parereMdtList) {
                queueParereMap.put(parereQueue.AQP_Queue__c, parereQueue.AQP_objectName__c);
            }
            List<Case> caseList = [SELECT Id, RecordTypeId, OwnerId, AQP_Step__c, AQP_Fase__c, AQP_OrdineOperazione__c, CaseNumber, AQP_Data_scadenza_AET__c FROM Case WHERE Id = :caseId];
            List<Group> queueList = [SELECT Id, DeveloperName FROM Group WHERE DeveloperName = :gruppoAssegnazione AND Type = 'Queue'];
            String queryString = 'SELECT Id,OwnerId FROM ' + queueParereMap.get(gruppoAssegnazione) + ' WHERE AQP_Case__c=:caseId LIMIT 1';
            try {
                sobjList = Database.query(queryString);
            } catch (QueryException qrEx) {
                AQP_ErrorLogUtility.createErrorLog('AQP_ApexEngineCallable', 'assegnaParere', JSON.serialize(input), qrEx.getMessage(), String.valueOf(qrEx.getLineNumber()), 'AQP_Log_RT');
                ritorno.Stato = false;
                ritorno.Messaggio = qrEx.getMessage();
                return ritorno;
            }
            if (!sobjList.isEmpty()) {
                //parere già presente
                if (!queueList.isEmpty() && !caseList.isEmpty()) {
                    try {
                        //aggiorno e riassegno il parere
                        sobjList[0].put('OwnerId', sobjList[0].get('OwnerId'));
                        sobjList[0].put('AQP_Stato__c', AQP_Constants.PARERE_STATO_ASSEGNATO);
                        update sobjList[0];
                        ritorno.Stato = true;
                        return ritorno;
                    } catch (Exception e) {
                        AQP_ErrorLogUtility.createErrorLog('AQP_ApexEngineCallable', 'assegnaParere', JSON.serialize(input), e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
                        ritorno.Stato = false;
                        ritorno.Messaggio = e.getMessage();
                        return ritorno;
                    }
                } else {
                    AQP_Log__c errorLog = new AQP_Log__c();
                    errorLog.className__c = 'AQP_ApexEngineCallable';
                    errorLog.methodName__c = 'assegnaParere';
                    errorLog.payload__c = JSON.serialize(input);
                    errorLog.cause__c = 'queueList.isEmpty e caseList.isEmpty';
                    insert errorLog;
                    ritorno.Stato = false;
                    ritorno.Messaggio = 'queueList.isEmpty e caseList.isEmpty';
                    return ritorno;
                }
            } else {
                // creo il parere e lo assegno
                if (!queueList.isEmpty() && !caseList.isEmpty()) {
                    try {
                        //Creating a new sObject
                        sObject sObj = Schema.getGlobalDescribe().get(queueParereMap.get(gruppoAssegnazione)).newSObject();
                        //sObj.put('Name', 'Parere - Caso numero: '+caseList[0].CaseNumber);
                        sObj.put('OwnerId', queueList[0].Id);
                        sObj.put('AQP_Stato__c', AQP_Constants.PARERE_STATO_ASSEGNATO);
                        sObj.put('AQP_Case__c', caseList[0].Id);
                        if (caseList[0].RecordTypeId == AQP_Constants.autorizzazioneAlloScarico_SenzaIndicatore_RecordTypeID) {
                            sObj.put('RecordTypeId', AQP_Constants.getRecordTypeIdParere(queueParereMap.get(gruppoAssegnazione), false));
                        } else if (caseList[0].RecordTypeId == AQP_Constants.autorizzazioneAlloScarico_ConIndicatore_RecordTypeID) {
                            sObj.put('RecordTypeId', AQP_Constants.getRecordTypeIdParere(queueParereMap.get(gruppoAssegnazione), true));
                        }
                        insert sObj;
                        /* caseList[0].Status = AQP_Constants.CASE_STATO_IN_ATTESA;
                         //caseList[0].AQP_Fase__c = engInput.FaseSuccessiva;
                         //caseList[0].AQP_OrdineOperazione__c = engInput.OperazioneSuccessiva;
                         update caseList[0];*/
                        ritorno.Stato = true;
                        return ritorno;
                    } catch (Exception ex) {
                        AQP_ErrorLogUtility.createErrorLog('AQP_ApexEngineCallable', 'assegnaParere', JSON.serialize(input), ex.getMessage(), String.valueOf(ex.getLineNumber()), 'AQP_Log_RT');
                        ritorno.Stato = false;
                        ritorno.Messaggio = ex.getMessage();
                        return ritorno;
                    }
                } else {
                    AQP_Log__c logErr = new AQP_Log__c();
                    logErr.className__c = 'AQP_ApexEngineCallable';
                    logErr.methodName__c = 'assegnaParere';
                    logErr.payload__c = JSON.serialize(input);
                    logErr.cause__c = 'queueList.isEmpty e caseList.isEmpty';
                    insert logErr;
                    ritorno.Messaggio = 'queueList.isEmpty e caseList.isEmpty';
                    ritorno.Stato = false;
                    return ritorno;
                }
            }
        } else {
            AQP_Log__c logErrore = new AQP_Log__c();
            logErrore.className__c = 'AQP_ApexEngineCallable';
            logErrore.methodName__c = 'assegnaParere';
            logErrore.payload__c = JSON.serialize(input);
            logErrore.cause__c = 'parereMdtList.isEmpty';
            insert logErrore;
            ritorno.Messaggio = 'parereMdtList.isEmpty';
            ritorno.Stato = false;
            return ritorno;
        }
    }

    //* 21/07/2023 Commentata da Dario Basso
    /*
    Boolean integrazioneSAP(Map<String, Object> input) {
        Integer faseSuccessiva = (Integer) input.get('FaseSuccessiva');
        String caseId = (String) input.get('ContextId');
        String tipoAzione = (String) input.get('TipoAzione');

        List<Case> caseList = [SELECT Id, OwnerId, AQP_Step__c FROM Case WHERE Id = :caseId];
        // System.debug('RAF PRE FUTURE: ' + caseList[0].AQP_OrdineOperazione__c);
        if (!caseList.isEmpty()) {
            Task tsk = new Task();
            tsk.WhatId = caseId;
            tsk.Subject = 'integrazioneSAP';
            tsk.AQP_RunEngine__c = false;
            insert tsk;
            getIntegrationReturn(faseSuccessiva, caseId, tipoAzione, tsk.Id);
            return true;
        }

        ritorno.Messaggio = 'Case non trovato';
        return false;
    }
    */

    //* 21/07/2023 Commentata da Dario Basso
    /*
    @Future(Callout=true)
    static void getIntegrationReturn(Integer faseSuccessiva, String caseId, String tipoAzione, String taskId) {
        // Instantiate a new Http object
        System.debug('RAF ' + faseSuccessiva);
        System.debug('RAF ' + caseId);
        System.debug('RAF ' + tipoAzione);
        System.debug('RAF ' + taskId);

        Http h = new Http();

        // Instantiate a new HTTP request, specify the method (GET) as well as the endpoint
        HttpRequest req = new HttpRequest();
        req.setEndpoint('https://dog.ceo/api/breeds/list/all');
        req.setMethod('GET');

        // Send the request, and return a response
        HttpResponse res = h.send(req);
        String dogReturn = res.getBody();
        Map<String, Object> dogReturnParsed = (Map<String, Object>) JSON.deserializeUntyped(dogReturn);

        Task tsk = [SELECT Id, Status, WhatId FROM Task WHERE Id = :taskId];

        List<Case> caseList = [SELECT Id, OwnerId, AQP_Step__c, Description FROM Case WHERE Id = :tsk.WhatId];
        // System.debug('RAF Post FUTURE: ' + caseList[0].AQP_OrdineOperazione__c);
        caseList[0].Description = dogReturn;
        if (caseList[0].AQP_Step__c == faseSuccessiva) {
            //   caseList[0].AQP_OrdineOperazione__c++;
        } else {
            caseList[0].AQP_Step__c++;
        }

        update caseList;
        System.debug('RAF:  ' + caseList);
        tsk.Status = 'Completed';
        tsk.AQP_TipoAzione__c = true;
        update tsk;
    }
    */

    //* 21/07/2023 Commentata da Dario Basso
    /*
    Boolean avanzaFase(Map<String, Object> input) {
        System.debug('RAF-FAB Ingresso AvanzaFase: ');
        Engine engInput = parseEngine(input);

        List<Case> caseList = [SELECT Id, OwnerId, AQP_Step__c, AQP_Fase__c, AQP_OrdineOperazione__c FROM Case WHERE Id = :engInput.ContextId];
        if (!caseList.isEmpty()) {
            caseList[0].AQP_Fase__c = engInput.FaseSuccessiva;
            caseList[0].AQP_OrdineOperazione__c = engInput.OperazioneSuccessiva;

            update caseList;
            // completeTask(engInput.ContextId, engInput.Azione, engInput.Fase, engInput.OrdineOperazione);
            // createTask(engInput.ContextId, engInput.TipoAzione, engInput.Azione, engInput.Fase, engInput.OrdineOperazione, engInput.FaseSuccessiva, engInput.OperazioneSuccessiva);
            System.debug('RAF-FAB Uscita AvanzaFase: ');
            return true;
        }

        return false;
    }
    */

    //* 21/07/2023 Commentata da Dario Basso
    /*
    public void createTask(String caseId, String tipoAzione, String azione, String Fase, String ordineOperazione, String faseSuccessiva, String operazioneSuccessiva) {
        try {
            Task tsk = new Task();

            //*Informazioni Task
            tsk.WhatId = caseId;
            tsk.Subject = azione;

            //tsk.Description ;

            //*Informazioni Engine
            tsk.AQP_Fase__c = Fase;
            tsk.AQP_OrdineOperazione__c = ordineOperazione;
            tsk.AQP_Fase_Successiva__c = faseSuccessiva;
            tsk.AQP_Operazione_Successiva__c = operazioneSuccessiva;
            tsk.AQP_Tipo_Azione__c = tipoAzione;
            tsk.AQP_Azione__c = azione;

            List<Task> taskList = [SELECT Id FROM Task WHERE WhatId = :caseId AND Status = 'Completed' ORDER BY LastModifiedDate DESC LIMIT 1];
            if (!taskList.isEmpty()) {
                tsk.AQP_Task_Prec__c = taskList[0].Id;
            }

            tsk.AQP_RunEngine__c = true;
            if (tipoAzione.equals('Manuale')) {
                tsk.AQP_RunEngine__c = false;
            } else {
                tsk.Status = 'Completed';
            }

            //tsk.Description = tipoAzione;
            insert tsk;
        } catch (Exception e) {
            // aggiungere log
        }
    }
    */

    public RitornoOper chiudiCase(Map<String, Object> input) {
        RitornoOper ritorno = new RitornoOper();
        ritorno.Stato = true;
        return ritorno;
    }

    public RitornoOper ripristinaStatoImpiantoAllaccioFiglio(Map<String, Object> input) {
        RitornoOper ritorno = new RitornoOper();
        try {
            Engine engInput = parseEngine(input);
            String caseId = engInput.ContextId;
            ritorno.Stato = true;
            List<Case> caseList = [SELECT Id, AQP_Nuovo_Allaccio_Figlio__c, AQP_Service_Point__c FROM Case WHERE Id = :caseId AND AQP_Nuovo_Allaccio_Figlio__c = TRUE LIMIT 1];
            if (!caseList.isEmpty()) {
                if (String.isNotEmpty(caseList[0].AQP_Service_Point__c)) {
                    List<vlocity_cmt__ServicePoint__c> impiantiFigliList = [
                        SELECT id, AQP_Stato__c
                        FROM vlocity_cmt__ServicePoint__c
                        WHERE Id = :caseList[0].AQP_Service_Point__c AND AQP_Stato__c = :AQP_Constants.IMPIANTO_STATO_NUOVO_ALLACCIO_FIGLIO_IN_CORSO
                    ];
                    if (!impiantiFigliList.isEmpty()) {
                        impiantiFigliList[0].AQP_Stato__c = AQP_Constants.IMPIANTO_STATO_LIBERO;
                        update impiantiFigliList;
                        ritorno.Stato = true;
                        return ritorno;
                    }
                }
            }
            return ritorno;
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_ApexEngineCallable', 'ripristinaStatoImpiantoAllaccioFiglio', JSON.serialize(input), String.valueOf(e.getCause()), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            ritorno.Messaggio = 'Errore azione ripristina stato impianto in Allaccio Figlio';
            ritorno.Stato = false;
            return ritorno;
        }
    }

    public RitornoOper chiudiCaseConEsito(Map<String, Object> input) {
        RitornoOper ritorno = new RitornoOper();
        Engine engInput = parseEngine(input);
        String caseId = engInput.ContextId;
        String parametri = engInput.Parametri;
        try {
            List<Case> caseList = [SELECT Id, Esito__c, Causale_chiusura__c FROM Case WHERE Id = :caseId LIMIT 1];
            if (!caseList.isEmpty()) {
                List<String> parametriList = parametri.split('#');
                String esito;
                String causale;
                if (!parametriList.isEmpty()) {
                    if (parametriList.size() >= 1) {
                        //caso solo esito da storicizzare
                        caseList[0].Esito__c = parametriList[0];
                        //caseList[0].Status = AQP_Constants.CASE_STATO_CHIUSO;
                        //caseList[0].AQP_Fase__c = '0';
                        //caseList[0].AQP_OrdineOperazione__c = '0';
                        caseList[0].AQP_TechSkip__c = true;
                    } else {
                        AQP_ErrorLogUtility.createErrorLog('AQP_ApexEngineCallable', 'chiudiCaseConEsito', JSON.serialize(input), 'Errore configurazione in Azione automatica chiudi case con esito', 'Errore configurazione in azione auto chiudi case con esito ', 'AQP_Log_RT');
                        ritorno.Messaggio = 'Errore configurazione in azione auto chiudi case con esito';
                        ritorno.Stato = false;
                        return ritorno;
                    }
                    if (parametriList.size() == 2) {
                        //Causale chiusura da storicizzare
                        caseList[0].Causale_chiusura__c = parametriList[1];
                    }
                    update caseList;
                    ritorno.Messaggio = 'TODOBIEN';
                    ritorno.Stato = true;
                    return ritorno;
                } else {
                    ritorno.Messaggio = 'Errore configurazione in azione auto chiudi case con esito';
                    ritorno.Stato = false;
                    return ritorno;
                }
            } else {
                AQP_ErrorLogUtility.createErrorLog('AQP_ApexEngineCallable', 'chiudiCaseConEsito', JSON.serialize(input), 'Azione automatica chiudi case con esito', 'Errore azione auto chiudi case con esito', 'AQP_Log_RT');
                ritorno.Messaggio = 'Errore azione auto chiudi case con esito';
                ritorno.Stato = false;
                return ritorno;
            }
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_ApexEngineCallable', 'chiudiCaseConEsito', JSON.serialize(input), String.valueOf(e.getCause()), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            ritorno.Messaggio = 'Errore azione auto chiudi case con esito';
            ritorno.Stato = false;
            return ritorno;
        }
    }

    //azione automatica che setta lo stato del case in attesa, e crea, se opportunamente configurata, la causale d'attesa
    public RitornoOper attesaCase(Map<String, Object> input) {
        RitornoOper ritorno = new RitornoOper();
        Engine engInput = parseEngine(input);
        String caseId = engInput.ContextId;
        String parametri = engInput.Parametri;
        List<String> parametriList = parametri.split('#');
        String causale = parametriList[0];
        String resp = parametriList[1];
        List<Case> caseList = [SELECT Id, AQP_Tassonomia__c, AQP_Gruppo_Lavorazione__c, AQP_Step__c, Status FROM Case WHERE Id = :caseId LIMIT 1];

        if (!caseList.isEmpty()) {
            //            caseList[0].Status = AQP_Constants.CASE_STATO_IN_ATTESA;
            if (!parametriList.isEmpty()) {
                List<AQP_Motivo_Attesa__c> motAttList = [
                    SELECT Id, AQP_Tassonomia__c, AQP_Stato__c, AQP_Causale__c, AQP_Responsabilit__c, AQP_Blocca_Mailestone__c, AQP_Attesa_non_operativa__c
                    FROM AQP_Motivo_Attesa__c
                    WHERE AQP_Tassonomia__c = :caseList[0].AQP_Tassonomia__c AND AQP_Stato__c = :AQP_Constants.MOTIVO_ATTESA_STATO_ATTIVO AND AQP_Causale__c = :causale AND AQP_Responsabilit__c = :resp
                    LIMIT 1
                ];
                if (!motAttList.isEmpty()) {
                    AQP_Causale_d_attesa__c caus = new AQP_Causale_d_attesa__c();
                    caus.AQP_Case__c = caseList[0].Id;
                    caus.AQP_Motivo_Attesa__c = motAttList[0].Id;
                    caus.AQP_Blocca_Milestone__c = motAttList[0].AQP_Blocca_Mailestone__c;
                    /* START MOD 06/11/2023 Author:a.musto@almaviva.it CR => Adattamento Causali d'attesa*/
                    caus.AQP_Stato_Case__c = caseList[0].Status;
                    caus.AQP_Step_avanzamento__c = String.valueOf(caseList[0].AQP_Step__c);
                    caus.AQP_Gruppo__c = caseList[0].AQP_Gruppo_Lavorazione__c;
                    /* END MOD 06/11/2023 Author:a.musto@almaviva.it CR => Adattamento Causali d'attesa*/
                    try {
                        insert caus;
                                        if (!motAttList[0].AQP_Attesa_non_operativa__c) {
                                            caseList[0].Status = AQP_Constants.CASE_STATO_IN_ATTESA;
                                            update caseList[0];
                                        }
                        //ritorno.MotivoAttesa = motAttList[0].Id;
                        ritorno.Stato = true;
                        return ritorno;
                    } catch (Exception e) {
                        System.debug('##Errore attesa Case => ' + e);
                        AQP_ErrorLogUtility.createErrorLog('AQP_ApexEngineCallable', 'attesaCase', JSON.serialize(input), e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
                        ritorno.Messaggio = '##Errore attesa Case => ' + e.getMessage();
                        ritorno.Stato = false;
                        return ritorno;
                    }
                }
            } else {
                ritorno.Messaggio = 'Parametri errati';
                ritorno.Stato = false;
                return ritorno;
            }
        }
        ritorno.Messaggio = '';
        ritorno.Stato = false;
        return ritorno;
    }

    public RitornoOper chiusuraCausaleAttesa(Map<String, Object> input) {
        RitornoOper ritorno = new RitornoOper();
        Engine engInput = parseEngine(input);
        String caseId = engInput.ContextId;
        String parametri = engInput.Parametri;
        List<String> parametriList = parametri.split('#');
        String causale = parametriList[0];
        String resp = parametriList[1];
        List<Case> caseList = [SELECT Id, AQP_Tassonomia__c FROM Case WHERE Id = :caseId LIMIT 1];
        if (!caseList.isEmpty()) {
            if (!parametriList.isEmpty()) {
                List<AQP_Causale_d_attesa__c> causAttList = [
                    SELECT Id, AQP_Causale__c, AQP_Stato_Causale__c, AQP_Responsabilit__c, AQP_Data_Chiusura__c, AQP_Case__c, AQP_chiusura_automatica__c, CreatedDate
                    FROM AQP_Causale_d_attesa__c
                    WHERE AQP_Case__c = :caseId AND AQP_Causale__c = :causale AND AQP_Responsabilit__c = :resp AND AQP_Stato_Causale__c = :AQP_Constants.CAUSALE_ATTESA_STATO_APERTA
                    ORDER BY CreatedDate DESC
                    LIMIT 1
                ];
                if (!causAttList.isEmpty()) {
                    causAttList[0].AQP_Data_Chiusura__c = Datetime.now();
                    causAttList[0].AQP_chiusura_automatica__c = true;
                    /* START MOD 06/11/2023 Author:a.musto@almaviva.it CR => Adattamento Causali d'attesa*/
                    causAttList[0].AQP_Stato_Causale__c = AQP_Constants.CAUSALE_ATTESA_STATO_CHIUSA;
                    /* END MOD 06/11/2023 Author:a.musto@almaviva.it CR => Adattamento Causali d'attesa*/
                    update causAttList[0];
                    ritorno.Stato = true;
                    return ritorno;
                } else {
                    ritorno.Messaggio = '';
                    ritorno.Stato = false;
                    return ritorno;
                }
            } else {
                ritorno.Messaggio = 'Parametri errati';
                ritorno.Stato = false;
                return ritorno;
            }
        } else {
            ritorno.Messaggio = 'Case non trovato';
            ritorno.Stato = false;
            return ritorno;
        }
    }

    public RitornoOper creaCompletamentoDati(Map<String, Object> input) {
        RitornoOper ritorno = new RitornoOper();
        Engine engInput = parseEngine(input);
        String caseId = engInput.ContextId;
        List<AQP_Completamento_Dati__c> complDatiList = [SELECT Id, AQP_Stato__c, AQP_Inviato_SAP__c FROM AQP_Completamento_Dati__c WHERE AQP_Case__c = :caseId AND AQP_Stato__c = :AQP_Constants.COMPLETAMENTODATI_STATO_CHIUSO LIMIT 1];
        if (!complDatiList.isEmpty()) {
            // verifico se esiste già un record Completamento dati con stato chiuso legato al case
            //esiste -> riapertura
            complDatiList[0].AQP_Stato__c = AQP_Constants.COMPLETAMENTODATI_STATO_APERTO;
            complDatiList[0].AQP_Inviato_SAP__c = false;
            update complDatiList[0];
            ritorno.Stato = true;
            return ritorno;
        } else {
            // non esiste > creazione
            List<AQP_Appuntamento__c> taskEsitoGeocallList = [
                SELECT Id, AQP_Case__c, CreatedDate, AQP_Titolo_di_possesso__c, AQP_Altro_Titolo__c, AQP_Data_Titolo_Possesso__c, AQP_Tipo_Concessione_Edilizia__c, AQP_Numero_Concessione_Edilizia__c, AQP_Data_Concessione_Edilizia__c, AQP_Comune_Concessione_Edilizia__c, AQP_Fonti_idriche_alternative__c, AQP_Componenti_Nucleo__c, AQP_Proprieta_del_muro__c, AQP_Autorizzazione_Scarico__c, AQP_NUMERO_AUTORIZZAZIONE_SCARICO__c, AQP_Data_autorizzazione_scarico__c, AQP_Comune_autorizzazione_scarico__c, AQP_Sezione_Urbana__c, AQP_Foglio__c, AQP_Particella__c, AQP_Sub__c, AQP_Non_accatastato__c, AQP_Non_accatastabile__c, AQP_Tipo_allacciamento_fogna__c, AQP_Qualita__c, AQP_Comunicazione__c, AQP_Societa_terzi__c, AQP_IdCallout__c, AQP_MODALITA_DI_PAGAMENTO__c, AQP_FirmaPreventivo__c, AQP_FirmaContratto__c
                FROM AQP_Appuntamento__c
                WHERE AQP_Case__c = :caseId AND AQP_Stato__c = :AQP_Constants.APPUNTAMENTO_STATO_ATTIVITA_CONCLUSA
                ORDER BY CreatedDate DESC
                LIMIT 1
            ];
            Set<String> comuniSet = new Set<String>();
            if (!taskEsitoGeocallList.isEmpty()) {
                AQP_Completamento_Dati__c complDatiInstance = new AQP_Completamento_Dati__c();
                complDatiInstance.AQP_Case__c = caseId;
                //complDatiInstance.AQP_Id_Callout__c = taskEsitoGeocallList[0].AQP_IdCallout__c;
                complDatiInstance.AQP_Di_essere__c = taskEsitoGeocallList[0].AQP_Titolo_di_possesso__c;
                complDatiInstance.AQP_Titolare__c = taskEsitoGeocallList[0].AQP_Altro_Titolo__c;
                complDatiInstance.AQP_Essere_dal__c = taskEsitoGeocallList[0].AQP_Data_Titolo_Possesso__c;
                complDatiInstance.AQP_Immobile__c = taskEsitoGeocallList[0].AQP_Tipo_Concessione_Edilizia__c;
                complDatiInstance.AQP_Numero_Concessione__c = taskEsitoGeocallList[0].AQP_Numero_Concessione_Edilizia__c;
                complDatiInstance.AQP_Data_concessione__c = taskEsitoGeocallList[0].AQP_Data_Concessione_Edilizia__c;
                complDatiInstance.AQP_Fonti_alternative__c = taskEsitoGeocallList[0].AQP_Fonti_idriche_alternative__c;
                complDatiInstance.AQP_Numero_componenti__c = taskEsitoGeocallList[0].AQP_Componenti_Nucleo__c;
                complDatiInstance.AQP_Propriet_del_muro__c = taskEsitoGeocallList[0].AQP_Proprieta_del_muro__c;
                complDatiInstance.AQP_Allaccio_Fogna__c = taskEsitoGeocallList[0].AQP_Tipo_allacciamento_fogna__c;
                complDatiInstance.AQP_Numero_alla_fogna__c = taskEsitoGeocallList[0].AQP_Numero_autorizzazione_scarico__c;
                complDatiInstance.AQP_Data_alla_fogna__c = taskEsitoGeocallList[0].AQP_Data_autorizzazione_scarico__c;
                complDatiInstance.AQP_Sezione_Urbana__c = taskEsitoGeocallList[0].AQP_Sezione_Urbana__c;
                complDatiInstance.AQP_Foglio__c = taskEsitoGeocallList[0].AQP_Foglio__c;
                complDatiInstance.AQP_Particella__c = taskEsitoGeocallList[0].AQP_Particella__c;
                complDatiInstance.AQP_Subalterno__c = taskEsitoGeocallList[0].AQP_Sub__c;
                complDatiInstance.AQP_No_Accatastato__c = taskEsitoGeocallList[0].AQP_Non_accatastato__c == 'S' ? true : false;
                complDatiInstance.AQP_Non_accatastabile__c = taskEsitoGeocallList[0].AQP_Non_accatastabile__c == 'S' ? true : false;
                //complDatiInstance.AQP_Modalit_Pagamento__c = taskEsitoGeocallList[0].AQP_MODALITA_DI_PAGAMENTO__c;
                complDatiInstance.AQP_Preventivo_firmato__c = taskEsitoGeocallList[0].AQP_FirmaPreventivo__c == 'SI' ? true : false;
                complDatiInstance.AQP_Contratto_firmato__c = taskEsitoGeocallList[0].AQP_FirmaContratto__c == 'SI' ? true : false;
                complDatiInstance.AQP_Promo__c = taskEsitoGeocallList[0].AQP_Comunicazione__c;
                complDatiInstance.AQP_Dati_Sensibili__c = taskEsitoGeocallList[0].AQP_Societa_terzi__c;
                String RIToPass;
                Map<String, AQP_Rilascio_Info__mdt> mcsRilasciMap = AQP_Rilascio_Info__mdt.getAll();
                for (String s : mcsRilasciMap.keySet()) {
                    if (mcsRilasciMap.get(s).AQP_Qualita__c == taskEsitoGeocallList[0].AQP_Qualita__c && mcsRilasciMap.get(s).AQP_Comunicazione__c == taskEsitoGeocallList[0].AQP_Comunicazione__c && mcsRilasciMap.get(s).AQP_Societa_terzi__c == taskEsitoGeocallList[0].AQP_Societa_terzi__c) {
                        RIToPass = mcsRilasciMap.get(s).AQP_RI__c;
                    }
                }
                complDatiInstance.AQP_Rilascio_Info__c = RIToPass;
                if (taskEsitoGeocallList[0].AQP_Comune_Concessione_Edilizia__c != null) {
                    comuniSet.add(taskEsitoGeocallList[0].AQP_Comune_Concessione_Edilizia__c.toUpperCase());
                }
                if (taskEsitoGeocallList[0].AQP_Comune_autorizzazione_scarico__c != null) {
                    if (!comuniSet.contains(taskEsitoGeocallList[0].AQP_Comune_autorizzazione_scarico__c)) {
                        comuniSet.add(taskEsitoGeocallList[0].AQP_Comune_autorizzazione_scarico__c.toUpperCase());
                    }
                }
                if (!comuniSet.isEmpty()) {
                    Map<String, Id> comuniCatMap = new Map<String, Id>();
                    List<AQP_Comune_Catastale__c> comuniCatList = [SELECT Id, AQP_COMUNE__c, AQP_ID_COMUNE__c FROM AQP_Comune_Catastale__c WHERE AQP_COMUNE__c IN :comuniSet];
                    if (!comuniCatList.isEmpty()) {
                        for (AQP_Comune_Catastale__c c : comuniCatList) {
                            if (!comuniCatMap.containsKey(c.AQP_COMUNE__c.toUpperCase())) {
                                comuniCatMap.put(c.AQP_COMUNE__c.toUpperCase(), c.Id);
                            }
                        }
                        if (taskEsitoGeocallList[0].AQP_Comune_Concessione_Edilizia__c != null && comuniCatMap.containsKey(taskEsitoGeocallList[0].AQP_Comune_Concessione_Edilizia__c.toUpperCase())) {
                            complDatiInstance.AQP_Comune_concessione__c = comuniCatMap.get(taskEsitoGeocallList[0].AQP_Comune_Concessione_Edilizia__c.toUpperCase());
                        }
                        if (taskEsitoGeocallList[0].AQP_Comune_autorizzazione_scarico__c != null && comuniCatMap.containsKey(taskEsitoGeocallList[0].AQP_Comune_autorizzazione_scarico__c.toUpperCase())) {
                            complDatiInstance.AQP_Comune_alla_fogna__c = comuniCatMap.get(taskEsitoGeocallList[0].AQP_Comune_autorizzazione_scarico__c.toUpperCase());
                        }
                    }
                }
                insert complDatiInstance;
                ritorno.Stato = true;
                return ritorno;
            } else {
                AQP_ErrorLogUtility.createErrorLog('AQP_ApexEngineCallable', 'creaCompletamentoDati', '', 'Record AQP_Appuntamento__c non trovato', '', AQP_Constants.AQP_LOG_EXCEPTION_RT);
                ritorno.Messaggio = 'Task esito geocall non trovato';
                ritorno.Stato = false;
                return ritorno;
            }
        }
    }

    public RitornoOper riattivaCase(Map<String, Object> input) {
        RitornoOper ritorno = new RitornoOper();
        ritorno.Stato = true;
        return ritorno;
    }

    //[START MOD RM 04/07/2023]  @Author:r.mauriello@almaviva.it @Description:Metodo per bloccare le milestone
    public RitornoOper sospendiMilestone(Map<String, Object> input) {
        RitornoOper ritorno = new RitornoOper();
        try {
            Engine engInput = parseEngine(input);
            String caseId = engInput.ContextId;
            String parametri = engInput.Parametri;
            String indicatore;
            String causale;

            //Gestiamo il caso in cui la sospensione della milestone sia condizionata alla presenza di una causale di attesa
            if (parametri.contains('#')) {
                List<String> parametriList = parametri.split('#');
                indicatore = parametriList[0];
                causale = parametriList[1];
            } else {
                indicatore = parametri;
            }

            List<Case> caseList = [SELECT id, AQP_Tassonomia__c FROM Case WHERE Id = :caseId];
            if (!caseList.isEmpty()) {
                List<AQP_Motivo_Attesa__c> motAttList = [
                    SELECT Id, AQP_Tassonomia__c, AQP_Stato__c, AQP_Causale__c, AQP_Responsabilit__c
                    FROM AQP_Motivo_Attesa__c
                    WHERE AQP_Tassonomia__c = :caseList[0].AQP_Tassonomia__c AND AQP_Stato__c = :AQP_Constants.MOTIVO_ATTESA_STATO_ATTIVO AND AQP_Causale__c = :causale
                    LIMIT 1
                ];

                List<AQP_Indicatore_Arera__c> indicatoreAreraList = [SELECT id FROM AQP_Indicatore_Arera__c WHERE Name = :indicatore];
                if (!indicatoreAreraList.isEmpty()) {
                    if (String.isBlank(causale) || (!motAttList.isEmpty() && causale.equalsIgnoreCase(motAttList[0].AQP_Causale__c))) {
                        List<AQP_AreraMilestoneItem__c> amilItemList = [
                            SELECT Id, AQP_Suspended__c, Active__c
                            FROM AQP_AreraMilestoneItem__c
                            WHERE Case__c = :caseId AND Indicatore_Arera__c = :indicatoreAreraList[0].Id
                        ];
                        for (AQP_AreraMilestoneItem__c amil : amilItemList) {
                            amil.AQP_Suspended__c = true;
                            amil.Active__c = false;
                            amil.AQP_Data_Sospensione__c = System.now();
                        }

                        update amilItemList;
                        ritorno.Stato = true;
                        return ritorno;
                    }
                }
            }
            ritorno.Stato = false;
            return ritorno;
        } catch (Exception e) {
            System.debug('Exception : ' + e.getMessage() + ' at line : ' + e.getLineNumber());
            AQP_ErrorLogUtility.createErrorLog('AQP_ApexEngineCallable', 'sospendiMilestone', JSON.serialize(input), e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            ritorno.Stato = false;
            ritorno.Messaggio = e.getMessage();
            return ritorno;
        }
    }
    //[END MOD RM 04/07/2023] @Author:r.mauriello@almaviva.it @Description: Metodo per bloccare le milestone

    //[START MOD RM 04/07/2023]  @Author:r.mauriello@almaviva.it @Description:Metodo per sbloccare le milestone.Nella Operation Matrix va indicato il nome dell'indicatore singolo da bloccare
    public RitornoOper sbloccaMilestone(Map<String, Object> input) {
        RitornoOper ritorno = new RitornoOper();
        try {
            Engine engInput = parseEngine(input);
            String caseId = engInput.ContextId;
            String indicatore = engInput.Parametri;
            List<Case> caseList = [SELECT id, AQP_Tassonomia__c FROM Case WHERE Id = :caseId];
            if (!caseList.isEmpty()) {
                List<AQP_Indicatore_Arera__c> indicatoreAreraList = [SELECT id, Durata__c, AQP_Business_Hours__c, Unita_di_tempo__c FROM AQP_Indicatore_Arera__c WHERE Name = :indicatore];
                if (!indicatoreAreraList.isEmpty()) {
                    List<AQP_AreraMilestoneItem__c> amilItemList = [
                        SELECT Id, AQP_Suspended__c, AQP_Data_Sospensione__c, Data_Scadenza__c, Active__c
                        FROM AQP_AreraMilestoneItem__c
                        WHERE Case__c = :caseId AND Indicatore_Arera__c = :indicatoreAreraList[0].Id
                    ];

                    Id busHourId = indicatoreAreraList[0].AQP_Business_Hours__c;
                    String unitaTempo = indicatoreAreraList[0].Unita_di_tempo__c;
                    Decimal dayToAdd = 1;
                    for (AQP_AreraMilestoneItem__c amil : amilItemList) {
                        amil.AQP_Suspended__c = false;
                        amil.Data_Scadenza__c = AQP_AreraMilestoneBusinessUtility.calcolaTempoSospensione(amil, busHourId);
                        amil.AQP_Data_Sospensione__c = null;
                        amil.Active__c = true;
                    }

                    update amilItemList;
                    ritorno.Stato = true;
                    return ritorno;
                }
            }

            ritorno.Stato = false;
            return ritorno;
        } catch (Exception e) {
            System.debug('Exception : ' + e.getMessage() + ' at line : ' + e.getLineNumber());
            AQP_ErrorLogUtility.createErrorLog('AQP_ApexEngineCallable', 'sospendiMilestone', JSON.serialize(input), e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            ritorno.Messaggio = e.getMessage();
            ritorno.Stato = false;
            return ritorno;
        }
    }
    //[END MOD RM 04/07/2023] @Author:r.mauriello@almaviva.it @Description: Metodo per sbloccare le milestone

    //[START MOD RM 06/07/2023]  @Author:r.mauriello@almaviva.it @Description: Metodo per lo sblocco singolo della milestone indicata nel campo parametri
    public RitornoOper completaMilestone(Map<String, Object> input) {
        RitornoOper ritorno = new RitornoOper();
        try {
            Engine engInput = parseEngine(input);
            String caseId = engInput.ContextId;
            String indicatore = engInput.Parametri;
            List<Case> caseList = [SELECT id, AQP_Tassonomia__c FROM Case WHERE Id = :caseId];
            if (!caseList.isEmpty()) {
                List<AQP_Indicatore_Arera__c> indicatoreAreraList = [
                    SELECT id, Durata__c, AQP_Business_Hours__c, Unita_di_tempo__c
                    FROM AQP_Indicatore_Arera__c
                    WHERE Name = :indicatore
                ];
                if (!indicatoreAreraList.isEmpty()) {
                    List<AQP_AreraMilestoneItem__c> amilItemList = [
                        SELECT Id, AQP_Suspended__c, AQP_Is_Completed__c, Active__c, AQP_Data_Completamento__c
                        FROM AQP_AreraMilestoneItem__c
                        WHERE Case__c = :caseId AND Indicatore_Arera__c = :indicatoreAreraList[0].Id
                    ];

                    for (AQP_AreraMilestoneItem__c amil : amilItemList) {
                        amil.AQP_Is_Completed__c = true;
                        amil.AQP_Suspended__c = false;
                        amil.Active__c = false;
                        amil.AQP_Data_Completamento__c = System.now();
                    }
                    update amilItemList;
                    ritorno.Stato = true;
                    return ritorno;
                }
            }
            ritorno.Stato = false;
            return ritorno;
        } catch (Exception e) {
            System.debug('Exception : ' + e.getMessage() + ' at line : ' + e.getLineNumber());
            AQP_ErrorLogUtility.createErrorLog('AQP_ApexEngineCallable', 'sospendiMilestone', JSON.serialize(input), e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            ritorno.Messaggio = e.getMessage();
            ritorno.Stato = false;
            return ritorno;
        }
    }

    //[END MOD RM 06/07/2023] @Author:r.mauriello@almaviva.it @Description: Metodo per lo sblocco singolo della milestone indicata nel campo parametri
    public Engine parseEngine(Map<String, Object> input) {
        //        System.debug('Engine Input: ' + JSON.serializePretty(input));
        String jsonInput = JSON.serialize(input);
        Engine engInput = (Engine) JSON.deserialize(jsonInput, Engine.class);
        return engInput;
    }

    /* public Boolean publishEvent(Map<String, Object> input, String operazione) {
        Engine engInput = parseEngine(input);
        String caseId = engInput.ContextId;
        AQP_Case_Engine_Update__e event = new AQP_Case_Engine_Update__e();
        event.caseId__c = caseId;
        event.Operazione__c = operazione;
        EventBus.publish(event);
        System.debug('HO CHIAMATO IL PUBLISH EVENT');
        return true;
    }*/

    //* 21/07/2023 Commentata da Dario Basso
    /*
    public Boolean createTaskHandler(Map<String, Object> input) {
        Engine engInput = parseEngine(input);
        createTask(engInput.ContextId, engInput.TipoAzione, engInput.Azione, engInput.Fase, engInput.OrdineOperazione, engInput.FaseSuccessiva, engInput.OperazioneSuccessiva);
        return true;
    }
    */

    //* 21/07/2023 Commentata da Dario Basso
    /*
    public Boolean chiamaIntegrationProcedure(Map<String, Object> input) {
        Engine engInput = parseEngine(input);

        String caseId = engInput.ContextId;
        System.debug('chiamaIntegrationProcedure: ' + caseId);

        String procedureName = 'AQP_Motore_AQP_Motore';
        Map<String, Object> ipInput = new Map<String, Object>();
        Map<String, Object> ipOutput = new Map<String, Object>();
        Map<String, Object> ipOptions = new Map<String, Object>();

        // Populating input map for an Integration Procedure. Follow whatever structure your VIP expects 
        ipInput.put('caseId', caseId);

        // Call the IP via runIntegrationService, and save the output to ipOutput 
        ipOutput = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(procedureName, ipInput, ipOptions);

        System.debug('IP Output: ' + ipOutput);
        return true;
    }
    */

    //[START MOD RM 28/06/2023]  @Author:r.mauriello@almaviva.it @Description: Metodo per richiamare l'ip che gestisce la creazione delle Milestone
    public Boolean chiamaIPMilestone(Map<String, Object> input) {
        Engine engInput = parseEngine(input);

        String caseId = engInput.ContextId;
        System.debug('chiamaIPMilestone: ' + caseId);

        String procedureName = 'AQP_Gestione_Milestone';
        Map<String, Object> ipInput = new Map<String, Object>();
        Map<String, Object> ipOutput = new Map<String, Object>();
        Map<String, Object> ipOptions = new Map<String, Object>();

        /* Populating input map for an Integration Procedure. Follow whatever structure your VIP expects */
        ipInput.put('ContextId', caseId);

        /* Call the IP via runIntegrationService, and save the output to ipOutput */
        ipOutput = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(procedureName, ipInput, ipOptions);

        System.debug('IP Output: ' + ipOutput);
        return true;
    }

    public RitornoOper chiamaIntegrazione(Map<String, Object> input) {
        System.debug('chiamaIntegrazione: ' + input);

        RitornoOper ritorno = new RitornoOper();
        Engine engInput = parseEngine(input);
        String caseId = engInput.ContextId;

        List<String> parametriList = engInput.Parametri.split('#');
        System.debug('chiamaIntegrazione - parametriList: ' + parametriList);
        if (parametriList.size() < 2) {
            ritorno.Stato = false;
            ritorno.Messaggio = 'Parametri errati';
            return ritorno;
        } else {
            String nomeIntegrazione = parametriList[0];

            if (nomeIntegrazione.equalsIgnoreCase('creaLavoroAQPTech')) {
                AQP_ApexIntegrazioni.getCreazioneLavoroReturn(caseId);
            }
            //# Raffaele Granato: Processo: Domiciliazione - Fase: Chisura Case
            else if ('chiusuraCaseDomiciliazione'.equalsIgnoreCase(nomeIntegrazione)) {
                DateTime now = DateTime.now();
                DateTime minutiAft = now.addMinutes(1);
                string formato = 0 + ' ' + minutiAft.minute() + ' ' + minutiAft.Hour() + ' ' + minutiAft.day() + ' ' + minutiAft.month() + ' ? ' + minutiAft.year();
                AQP_SchedulableAction s = new AQP_SchedulableAction(caseId, 'chiusuraCaseDomiciliazioneInvoke');
                System.schedule('Job Started At ' + String.valueOf(Datetime.now()), formato, s);
                //AQP_ApexIntegrazioni.chiusuraCaseDomiciliazioneInvoke(caseId);
            }
            //# Raffaele Granato: Processo: Domiciliazione - Fase: Chisura Case

            else if ('integrazioneLettere'.equalsIgnoreCase(nomeIntegrazione)) {
                AQP_ApexIntegrazioni.getIntegrazioneLettereReturn(caseId);
            }
            //[START MOD FI 12/09/2023]  @Author:f.irrissuto@almaviva.it @Description: CompletamentoDati
            else if ('completamentoDati'.equalsIgnoreCase(nomeIntegrazione)) {
                AQP_ApexIntegrazioni.completamentoDatiReturn(caseId);
            } else if ('annullamentoLavoriAQPTech'.equalsIgnoreCase(nomeIntegrazione)) {
                AQP_ApexIntegrazioni.annullamentoLavoriAQPTechReturn(caseId);
            }
            //Check Lettura
            else if ('checkLettura'.equalsIgnoreCase(nomeIntegrazione)) {
                AQP_ApexIntegrazioni.getCheckLetturaReturn(caseId);
            }
            //Esegui Voltura
            else if ('WfSapVoltura'.equalsIgnoreCase(nomeIntegrazione)) {
                AQP_ApexIntegrazioni.getEseguiVolturaReturn(caseId);
            }else if ('RegistrazionePdr'.equalsIgnoreCase(nomeIntegrazione)) {
                AQP_ApexIntegrazioni.getRegistrazionePdRReturn(caseId);
            }
            else if ('StampaPDR'.equalsIgnoreCase(nomeIntegrazione)) {
                AQP_ApexIntegrazioni.getStampaPdRReturn(caseId);
            }
            //[END MOD FI 12/09/2023]  @Author:f.irrissuto@almaviva.it @Description: CompletamentoDati
            //[START MOD FI 14/09/2023]  @Author:Carmine O'Producer @Description: WFSAP
            else if (nomeIntegrazione.containsIgnoreCase('wfsap')) {
                AQP_ApexIntegrazioni.invokeWfSAPCallout(caseId, nomeIntegrazione);
            }
            //[END MOD FI 14/09/2023]  @Author:Carmine O'Producer @Description: WFSAP
            if (nomeIntegrazione.equalsIgnoreCase('ConfermaAppuntamento')) {
                Map<String, Object> ipOutputErr = new Map<String, Object>();
                input = new Map<String, Object>();
                Case c = [SELECT AQP_ChiusuraDaAppuntamento__c FROM Case WHERE Id = :caseId];
                if (c.AQP_ChiusuraDaAppuntamento__c) {
                    input.put('caseId', caseId);
                    input.put('ritorno', 'CHIUDI CASE');
                    ipOutputErr = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService('AQP_Motore_Ritorno_Integrazione', input, new Map<String, Object>());
                } else {
                    AQP_ApexIntegrazioni.ConfermaAppuntamento(caseId);
                }
            }
            if (nomeIntegrazione.equalsIgnoreCase('AppuntamentoAutomatico')) {
                AQP_ApexIntegrazioni.AppuntamentoAutomatico(caseId);
            }
            if (nomeIntegrazione.equalsIgnoreCase('chiusuraAnticipataSAP')) {
                AQP_ApexIntegrazioni.chiusuraAnticipataSAP(caseId);
            }
            if (nomeIntegrazione.equalsIgnoreCase('creaCaseNuovoAllaccioFiglio')) {
                AQP_ApexIntegrazioni.creaCaseNuovoAllaccioFiglio(caseId);
            }
            if (nomeIntegrazione.equalsIgnoreCase('chiusuraVoltura')) {
                //ID jobID = System.enqueueJob(new AQP_ApexIntegrazioni.QueueableConfermaAppuntamento(caseId, 'chiusuraVoltura'));
                DateTime now = DateTime.now();
                DateTime minutiAft = now.addMinutes(1);
                string formato = 0 + ' ' + minutiAft.minute() + ' ' + minutiAft.Hour() + ' ' + minutiAft.day() + ' ' + minutiAft.month() + ' ? ' + minutiAft.year();
                AQP_SchedulableAction s = new AQP_SchedulableAction(caseId, 'chiusuraVoltura');
                System.schedule('Job Started At ' + String.valueOf(Datetime.now()), formato, s);
            }
            if (nomeIntegrazione.equalsIgnoreCase('appuntamentoManualeAutomatico')) {
                DateTime now = DateTime.now();
                DateTime minutiAft = now.addMinutes(1);
                string formato = 0 + ' ' + minutiAft.minute() + ' ' + minutiAft.Hour() + ' ' + minutiAft.day() + ' ' + minutiAft.month() + ' ? ' + minutiAft.year();
                AQP_SchedulableAction s = new AQP_SchedulableAction(caseId, 'appuntamentoManualeAutomatico');
                System.schedule('Job Started At ' + String.valueOf(Datetime.now()), formato, s);
            }
            //SIMONE PICCINELLI VERIFICA CONTATORE
        }

        ritorno.Stato = true;
        return ritorno;
    }

    public RitornoOper condizione(Map<String, Object> input) {
        System.debug('condizione: ' + input);

        RitornoOper ritorno = new RitornoOper();
        //        ritorno.valore = '0#0';

        Engine engInput = parseEngine(input);
        String caseId = engInput.ContextId;
        ritorno.valore = engInput.FaseSuccessiva.split('#')[0] + '#' + engInput.OperazioneSuccessiva.split('#')[0];
        AQP_ApexCondizioni.RitornoCond ritornoCond = new AQP_ApexCondizioni.RitornoCond();
        List<String> parametriList = engInput.Parametri.split('#');
        System.debug('condizione - parametriList: ' + parametriList);
        if (parametriList.size() < 1) {
            ritorno.Stato = false;
            ritorno.Messaggio = 'Parametri errati';
            return ritorno;
        } else {
            String nomeIntegrazione = parametriList[0];
            AQP_ApexEngineFunctions funzioni = new AQP_ApexEngineFunctions();

            //[START MOD RM 26/09/2023]  @Author:r.mauriello@almaviva.it @Description: Modifica per il processo di recesso
            if ('checkAcc'.equalsIgnoreCase(nomeIntegrazione)) {
                ritornoCond = AQP_ApexCondizioni.checkAccessibilita(caseId);
            } else if ('RecuperaEsito'.equalsIgnoreCase(nomeIntegrazione)) {
                //ritornoCond = AQP_ApexCondizioni.recuperaEsito(caseId);
            } else if ('checkCaseCongiunto'.equalsIgnoreCase(nomeIntegrazione)) {
                ritornoCond = AQP_ApexCondizioni.checkCaseCongiunto(caseId);
            } else if ('checkNuovoAllaccio'.equalsIgnoreCase(nomeIntegrazione)) {
                ritornoCond = AQP_ApexCondizioni.checkNuovoAllaccio(caseId);
            } else if ('checkContrattoFirmato'.equalsIgnoreCase(nomeIntegrazione)) {
                ritornoCond = AQP_ApexCondizioni.checkContrattoFirmato(caseId);
            } else if ('CreaUlterioriDettagliVuoto'.equalsIgnoreCase(nomeIntegrazione)) {
                ritornoCond = AQP_ApexCondizioni.CreaUlterioriDettagliVuoto(caseId);
            } else if ('CreaUlterioriDettagliDaNuovoAllaccio'.equalsIgnoreCase(nomeIntegrazione)) {
                ritornoCond = AQP_ApexCondizioni.CreaUlterioriDettagliDaNuovoAllaccio(caseId);
            } else if ('PostiLiberiRastrelliera'.equalsIgnoreCase(nomeIntegrazione)) {
                ritornoCond = AQP_ApexCondizioni.PostiLiberiRastrelliera(caseId);
            } else if ('ContrattoRastrelliera'.equalsIgnoreCase(nomeIntegrazione)) {
                ritornoCond = AQP_ApexCondizioni.ContrattoRastrelliera(caseId);
            } else if ('gestioneRastrelliera'.equalsIgnoreCase(nomeIntegrazione)) {
                ritornoCond = AQP_ApexCondizioni.gestioneRastrelliera(caseId);
            } else if ('checkDomiciliazione'.equalsIgnoreCase(nomeIntegrazione)) {
                ritornoCond = AQP_ApexCondizioni.checkDomiciliazione(caseId);
            } else if ('necessariaBonifica'.equalsIgnoreCase(nomeIntegrazione)) {
                ritornoCond = AQP_ApexCondizioni.necessariaBonifica(caseId);
            } else if ('checkEsitoChiusuraAnticpata'.equalsIgnoreCase(nomeIntegrazione)) {
                ritornoCond = AQP_ApexCondizioni.checkEsitoChiusuraAnticpata(caseId);
            }else if ('controlloStatoImpianto'.equalsIgnoreCase(nomeIntegrazione)) {
                ritornoCond = AQP_ApexCondizioni.controlloStatoImpianto(caseId);
            }
            //[START MOD RM 29/12/2023]  @Author:r.mauriello@almaviva.it @Description: Aggiunta condizione CheckPreventivo
            else if ('checkStatoPreventivo'.equalsIgnoreCase(nomeIntegrazione)) {
                ritornoCond = AQP_ApexCondizioni.checkStatoPreventivo(caseId);
            } else if ('esitoLivelloPressionePositivo'.equalsIgnoreCase(nomeIntegrazione)) {
                ritornoCond = AQP_ApexCondizioni.esitoLivelloPressionePositivo(caseId);
            } else if ('esitoLivelloPressioneNegativo'.equalsIgnoreCase(nomeIntegrazione)) {
                ritornoCond = AQP_ApexCondizioni.esitoLivelloPressioneNegativo(caseId);
            }
            //[START MOD RM 15/02/2024]  @Author:r.mauriello@almaviva.it @Description: Check UlterioriDettagli Allaccio Figlio
            else if ('checkNuovoAllaccioFiglio'.equalsIgnoreCase(nomeIntegrazione)) {
                ritornoCond = AQP_ApexCondizioni.checkNuovoAllaccioFiglio(caseId);
            }
            /* START MOD 22/02/2024 Author:a.musto@almaviva.it BG-001025*/
            else if ('checkEseguitaVerificaAlBanco'.equalsIgnoreCase(nomeIntegrazione)) {
                ritornoCond = AQP_ApexCondizioni.checkEseguitaVerificaAlBanco(caseId);
            }
            /* END MOD 22/02/2024 Author:a.musto@almaviva.it BG-001025*/
            //[START MOD RM 22/02/2024]  @Author:r.mauriello@almaviva.it @Description: CR BG-000799 Controllo Info Ricevute In Esito WF SAP
            else if ('controlloInfoEsitoWF'.equalsIgnoreCase(nomeIntegrazione)) {
                ritornoCond = AQP_ApexCondizioni.controlloInfoEsitoWF(caseId);
            } else if ('checkAppuntamentoConcordato'.equalsIgnoreCase(nomeIntegrazione)) {
                ritornoCond = AQP_ApexCondizioni.checkAppuntamentoConcordato(caseId);
            }
            /* START MOD 20/03/2024 Author:a.musto@almaviva.it BG-000681*/
            else if ('checkEsitoInterventoInLoco'.equalsIgnoreCase(nomeIntegrazione)) {
                ritornoCond = AQP_ApexCondizioni.checkEsitoInterventoInLoco(caseId);
            }
            /* END MOD 20/03/2024 Author:a.musto@almaviva.it BG-000681*/
            //[START MOD RM 18/03/2024]  @Author:r.mauriello@almaviva.it @Description: CR Gestione Rastrelliere
            else if ('checkComunicazioneRastrellieraMigrata'.equalsIgnoreCase(nomeIntegrazione)) {
                ritornoCond = AQP_ApexCondizioni.checkComunicazioneRastrellieraMigrata(caseId);
            } else if ('checkGenerazioneVerbaleUltimazioneLavori'.equalsIgnoreCase(nomeIntegrazione)) {
                ritornoCond = AQP_ApexCondizioni.checkGenerazioneVerbaleUltimazioneLavori(caseId);
            } else if ('checkInvioEmailAttesaDocumentazione'.equalsIgnoreCase(nomeIntegrazione)) {
                ritornoCond = AQP_ApexCondizioni.checkInvioEmailAttesaDocumentazione(caseId);
            } else if ('checkIA66'.equalsIgnoreCase(nomeIntegrazione)) {
                ritornoCond = AQP_ApexCondizioni.checkIA66(caseId);
            } else if ('aggiornaUbicazioneImpiantoFiglio'.equalsIgnoreCase(nomeIntegrazione)) {
                ritornoCond = AQP_ApexCondizioni.aggiornaUbicazioneImpiantoFiglio(caseId);
            }
            //[START MOD PP 01/12/2025] aggiunto check rateizzazione
            else if ('checkRateizzazione'.equalsIgnoreCase(nomeIntegrazione)) {
                ritornoCond = AQP_ApexCondizioni.checkRateizzazione(caseId);
                //[END MOD PP 01/12/2025] aggiunto check rateizzazione
            } else if ('checkDisassocia'.equalsIgnoreCase(nomeIntegrazione)) {
                ritornoCond = AQP_ApexCondizioni.checkDisassocia(caseId);
            }

            if (ritornoCond != null) {
                if (!ritornoCond.errore) {
                    System.debug('ritornoCond :  ' + ritornoCond);
                    String faseSuccessiva = funzioni.sceltaFase(ritornoCond.valore, engInput.parametri, engInput.FaseSuccessiva, engInput.OperazioneSuccessiva);
                    System.debug('faseSuccessiva :  ' + faseSuccessiva);
                    String operSuccessiva = funzioni.sceltaOperazione(ritornoCond.valore, engInput.parametri, engInput.FaseSuccessiva, engInput.OperazioneSuccessiva);
                    System.debug('operSuccessiva :  ' + operSuccessiva);
                    ritorno.valore = faseSuccessiva + '#' + operSuccessiva;
                    System.debug('ritorno.valore :  ' + ritorno.valore);
                    ritorno.stato = true;
                    ritorno.messaggio = '';
                } else {
                    ritorno.stato = false;
                    ritorno.messaggio = ritornoCond.messaggio;
                }
            } else {
                ritorno.stato = false;
                ritorno.messaggio = ritornoCond.messaggio;
            }
        }

        //        ritorno.Stato = true;
        return ritorno;
    }

    /* START MOD 05/07/2023 Author:a.musto@almaviva.it TSK: CROSS - Blocco Sblocco*/
    static void asyncCallOutSAP(String caseId, String fase, String ordineOperazione, String processo, String canaleIngresso, String tipoOperazione, String parametri, String nomeMetodo, String recordNumber, String recordId) {
        Datetime start = System.now();
        System.debug('##Dentro asyncCallOutSAP => ' + start);
        return;
        /*List<String> pList = parametri.split('#');

        String motivoBlocco = pList[0];
        String objType = pList[1];
        String processCode = pList[2];

        while (System.now() < start.addSeconds(10)) {
            //SLEEP Function
        }
        String response = '';

        switch on nomeMetodo {
            when 'bloccoContratto' {
                response = AQP_BloccoSbloccoSAP.bloccoContratto(recordNumber, motivoBlocco);

                if (!response.equalsIgnoreCase('Error')) {
                    String jsonBody = '{"Id":"' + recordId + '","AQP_bloccato__c":true}';
                    Id jobID = System.enqueueJob(new AQP_BloccoSbloccoQueueable(jsonBody, Contract.class, false));
                }
            }
            when 'sbloccoContratto' {
                response = AQP_BloccoSbloccoSAP.sbloccoContratto(recordNumber);

                if (!response.equalsIgnoreCase('Error')) {
                    String jsonBody = '{"Id":"' + recordId + '","AQP_bloccato__c":false}';
                    Id jobID = System.enqueueJob(new AQP_BloccoSbloccoQueueable(jsonBody, Contract.class, false));
                }
            }
            when 'bloccoContoContrattuale' {
                response = AQP_BloccoSbloccoSAP.bloccoContoContrattuale(objType, processCode, motivoBlocco, recordNumber);

                if (!response.equalsIgnoreCase('Error')) {
                    String jsonBody = '{"Id":"' + recordId + '","AQP_bloccato__c":true}';
                    Id jobID = System.enqueueJob(new AQP_BloccoSbloccoQueueable(jsonBody, Account.class, false));
                }
            }
            when 'sbloccoContoContrattuale' {
                response = AQP_BloccoSbloccoSAP.sbloccoContoContrattuale(objType, processCode, recordNumber);

                if (!response.equalsIgnoreCase('Error')) {
                    String jsonBody = '{"Id":"' + recordId + '","AQP_bloccato__c":false}';
                    Id jobID = System.enqueueJob(new AQP_BloccoSbloccoQueueable(jsonBody, Account.class, false));
                }
            }
            when 'bloccoFatturazione' {
                //List<String> numFattList = (List<String>) JSON.deserialize(recordNumber, List<String>.class);
                response = AQP_BloccoSbloccoSAP.bloccoFatturazione(objType, processCode, motivoBlocco, recordNumber);

                if (!response.equalsIgnoreCase('Error')) {
                    String jsonBody = recordId;
                    Id jobID = System.enqueueJob(new AQP_BloccoSbloccoQueueable(jsonBody, List<Fattura__c>.class, true));
                }
            }
            when 'sbloccoFatturazione' {
                //List<String> numFattList = (List<String>) JSON.deserialize(recordNumber, List<String>.class);
                response = AQP_BloccoSbloccoSAP.sbloccoFatturazione(objType, processCode, recordNumber);

                if (!response.equalsIgnoreCase('Error')) {
                    String jsonBody = recordId;
                    Id jobID = System.enqueueJob(new AQP_BloccoSbloccoQueueable(jsonBody, List<Fattura__c>.class, true));
                }
            }
            when else {
            }
        }

        Map<String, Object> input = new Map<String, Object>();
        String resultIntegration = '';
        if (response.equalsIgnoreCase('Error')) {
            input.put('errorIntegration', 1);
            input.put('errorMessage', 'Errore durante il tentativo di raggiungere il servizio di Blocco/Sblocco SAP!');
            resultIntegration = 'KO';
        } else {
            resultIntegration = 'OK';
        }

        input.put('caseId', caseId);
        input.put('ritorno', resultIntegration);

        Map<String, Object> ipOutputErr = new Map<String, Object>();
        ipOutputErr = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService('AQP_Riattiva_Motore', input, new Map<String, Object>());*/
    }

    //# Raffaele Granato: Processo: Domiciliazione - Fase: Chisura Case
    //@future(callout=true)
    //static void chiusuraCaseDomiciliazioneInvoke(String caseId) {
    //    String response = AQP_sendCaseToAQPTech.makePostRequest(caseId);
    //}
    //# Raffaele Granato: Processo: Domiciliazione - Fase: Chisura Case

    public RitornoOper bloccoContratto(Map<String, Object> input) {
        RitornoOper ritorno = new RitornoOper();
        Engine engInput = parseEngine(input);
        String caseId = engInput.ContextId;
        String parametri = engInput.Parametri;

        List<Case> cList = [SELECT Id, AQP_Contract__c, AQP_Contract__r.AQP_Numero_Contratto__c, AQP_Processo__c, AQP_Canale_di_ingresso__c FROM Case WHERE Id = :caseId LIMIT 1];

        if (cList.isEmpty()) {
            ritorno.Stato = true;
            return ritorno;
        }

        String contractId = cList[0].AQP_Contract__c;
        String contractNumber = cList[0].AQP_Contract__r.AQP_Numero_Contratto__c;
        String processo = cList[0].AQP_Processo__c;
        String canIngresso = cList[0].AQP_Canale_di_ingresso__c;

        try {
            asyncCalloutSAP(caseId, engInput.FaseSuccessiva, engInput.OperazioneSuccessiva, processo, canIngresso, engInput.TipoAzione, parametri, 'bloccoContratto', contractNumber, contractId);
        } catch (Exception e) {
            System.debug('##Errore bloccoContratto => ' + e);
            throw new IntegrationException('Errore durante il tentativo di raggiungere il servizio di blocco contratto!');
        }
        ritorno.Stato = true;
        return ritorno;
    }

    public RitornoOper sbloccoContratto(Map<String, Object> input) {
        RitornoOper ritorno = new RitornoOper();
        Engine engInput = parseEngine(input);
        String caseId = engInput.ContextId;
        String parametri = engInput.Parametri;

        List<Case> cList = [SELECT Id, AQP_Contract__c, AQP_Contract__r.AQP_Numero_Contratto__c, AQP_Processo__c, AQP_Canale_di_ingresso__c FROM Case WHERE Id = :caseId LIMIT 1];

        if (cList.isEmpty()) {
            ritorno.Stato = true;
            return ritorno;
        }

        String contractId = cList[0].AQP_Contract__c;
        String contractNumber = cList[0].AQP_Contract__r.AQP_Numero_Contratto__c;
        String processo = cList[0].AQP_Processo__c;
        String canIngresso = cList[0].AQP_Canale_di_ingresso__c;

        try {
            asyncCalloutSAP(caseId, engInput.FaseSuccessiva, engInput.OperazioneSuccessiva, processo, canIngresso, engInput.TipoAzione, parametri, 'sbloccoContratto', contractNumber, contractId);
        } catch (Exception e) {
            System.debug('##Errore sbloccoContratto => ' + e);
            throw new IntegrationException('Errore durante il tentativo di raggiungere il servizio di sblocco contratto!');
        }

        ritorno.Stato = true;
        return ritorno;
    }

    public RitornoOper bloccoFattura(Map<String, Object> input) {
        System.debug('##Dentro bloccoFattura');
        RitornoOper ritorno = new RitornoOper();
        Engine engInput = parseEngine(input);
        String caseId = engInput.ContextId;
        String result = '';
        String parametri = engInput.Parametri;
        if (ritorno != null && !Test.isRunningTest()) {
            ritorno.Stato = true;
            return ritorno;
        }

        List<Case> caseList = [
            SELECT Id, AQP_Tipologia__c, AQP_BillingAccount__c, AQP_Processo__c, AQP_Canale_di_ingresso__c, AQP_BillingAccount__r.AQP_Conto_Contrattuale__c
            FROM Case
            WHERE Id = :caseId
            LIMIT 1
        ];
        if (caseList.isEmpty()) {
            ritorno.Stato = true;
            return ritorno;
        }
        String processo = caseList[0].AQP_Processo__c;
        String canIngresso = caseList[0].AQP_Canale_di_ingresso__c;
        String caCode = caseList[0].AQP_BillingAccount__r.AQP_Conto_Contrattuale__c;
        String caId = caseList[0].AQP_BillingAccount__c;

        List<Fattura__c> fattureList = [SELECT Id, AQP_Numero_Fattura__c FROM Fattura__c WHERE Case__c = :caseId];

        Case c = caseList[0];

        if (fattureList.isEmpty() && c.AQP_Tipologia__c != null && !c.AQP_Tipologia__c.equalsIgnoreCase('Dilazione')) {
            ritorno.Stato = true;
            return ritorno;
        }

        //TODO: Per fabrizio e dario scommentare questo e commentare quello sopra per far scattare l'errore

        /**
         * if (fattureList.isEmpty() && !c.AQP_Tipologia__c.equalsIgnoreCase('Dilazione')) {
            ritorno.Stato = true;
            return ritorno;
        }
*/

        //SOLUZIONE 1: MuleSoft accetta in input lista di numero fatture
        /* START MOD 06/10/2023 Author:a.musto@almaviva.it - SOLUZIONE MS accetta input lista bocciata, CR*/

        //List<String> numFattList = new List<String>();
        /*List<Fattura__c> fattToUpdateList = new List<Fattura__c>();
        for (Fattura__c f : fattureList) {
            numFattList.add(f.AQP_Numero_Fattura__c);
            fattToUpdateList.add(new Fattura__c(Id = f.Id, AQP_bloccato__c = true));
        }*/

        //Settato il 4 parametro per verificare se c'è bisogno di switchare in base alla tipologia o meno
        List<String> pList = parametri.split('#');
        String isSwitchTipologia = '';
        if (pList.size() > 3) {
            isSwitchTipologia = pList[3];
        } else {
            isSwitchTipologia = '0';
        }

        /*if (isSwitchTipologia == '0') {
            try {
                asyncCalloutSAP(caseId, engInput.FaseSuccessiva, engInput.OperazioneSuccessiva, processo, canIngresso, engInput.TipoAzione, parametri, 'bloccoFatturazione', JSON.serialize(numFattList), JSON.serialize(fattToUpdateList));
            } catch (Exception e) {
                System.debug('##Errore bloccoFattura => ' + e);
                System.debug('##Errore bloccoFattura linea => ' + e.getLineNumber());
                throw e;
            }
            ritorno.Stato = true;
            return ritorno;
        }*/

        if (isSwitchTipologia == '0') {
            List<Fattura__c> fattToUpdateList = new List<Fattura__c>();
            try {
                for (Fattura__c f : fattureList) {
                    fattToUpdateList.add(new Fattura__c(Id = f.Id, AQP_bloccato__c = true));

                    asyncCalloutSAP(caseId, engInput.FaseSuccessiva, engInput.OperazioneSuccessiva, processo, canIngresso, engInput.TipoAzione, parametri, 'bloccoFatturazione', f.AQP_Numero_Fattura__c, JSON.serialize(fattToUpdateList));
                }
                ritorno.Stato = true;
                return ritorno;
            } catch (Exception e) {
                System.debug('##Errore bloccoFattura => ' + e);
                System.debug('##Errore bloccoFattura linea => ' + e.getLineNumber());
                throw e;
            }
        }

        /* START MOD 09/10/2023 Author:a.musto@almaviva.it - Aggiunto caso solo Blocco Conto Contrattuale*/
        if (isSwitchTipologia == '2') {
            try {
                asyncCalloutSAP(caseId, engInput.FaseSuccessiva, engInput.OperazioneSuccessiva, processo, canIngresso, engInput.TipoAzione, parametri, 'bloccoContoContrattuale', caCode, caId);
            } catch (Exception e) {
                System.debug('##Errore bloccoFattura => ' + e);
                System.debug('##Errore bloccoFattura linea => ' + e.getLineNumber());
                throw e;
            }
            ritorno.Stato = true;
            return ritorno;
        }
        /* END MOD 09/10/2023 Author:a.musto@almaviva.it */

        try {
            /*if (c.AQP_Tipologia__c.equalsIgnoreCase('Rateizzazione')) {
                asyncCalloutSAP(caseId, engInput.FaseSuccessiva, engInput.OperazioneSuccessiva, processo, canIngresso, engInput.TipoAzione, parametri, 'bloccoFatturazione', JSON.serialize(numFattList), JSON.serialize(fattToUpdateList));
            } else if (c.AQP_Tipologia__c.equalsIgnoreCase('Dilazione')) {
                asyncCalloutSAP(caseId, engInput.FaseSuccessiva, engInput.OperazioneSuccessiva, processo, canIngresso, engInput.TipoAzione, parametri, 'bloccoContoContrattuale', caCode, caId);
            }*/

            List<Fattura__c> fattToUpdateList = new List<Fattura__c>();
            for (Fattura__c f : fattureList) {
                fattToUpdateList.add(new Fattura__c(Id = f.Id, AQP_bloccato__c = true));
                if (c.AQP_Tipologia__c.equalsIgnoreCase('Rateizzazione')) {
                    asyncCalloutSAP(caseId, engInput.FaseSuccessiva, engInput.OperazioneSuccessiva, processo, canIngresso, engInput.TipoAzione, parametri, 'bloccoFatturazione', f.AQP_Numero_Fattura__c, JSON.serialize(fattToUpdateList));
                } else if (c.AQP_Tipologia__c.equalsIgnoreCase('Dilazione')) {
                    asyncCalloutSAP(caseId, engInput.FaseSuccessiva, engInput.OperazioneSuccessiva, processo, canIngresso, engInput.TipoAzione, parametri, 'bloccoContoContrattuale', caCode, caId);
                }
            }
            /* END MOD 06/10/2023 Author:a.musto@almaviva.it - SOLUZIONE MS accetta input lista bocciata, CR */
        } catch (Exception e) {
            System.debug('##Errore bloccoFattura => ' + e);
            System.debug('##Errore bloccoFattura linea => ' + e.getLineNumber());
            throw e;
        }
        ritorno.Stato = true;
        return ritorno;
    }

    public RitornoOper sbloccoFattura(Map<String, Object> input) {
        RitornoOper ritorno = new RitornoOper();
        Engine engInput = parseEngine(input);
        String caseId = engInput.ContextId;
        String parametri = engInput.Parametri;

        if (ritorno != null && !Test.isRunningTest()) {
            ritorno.Stato = true;
            return ritorno;
        }

        List<Case> caseList = [
            SELECT Id, AQP_Tipologia__c, AQP_BillingAccount__c, AQP_Processo__c, AQP_Canale_di_ingresso__c, AQP_BillingAccount__r.AQP_Conto_Contrattuale__c
            FROM Case
            WHERE Id = :caseId
            LIMIT 1
        ];
        if (caseList.isEmpty()) {
            ritorno.Stato = true;
            return ritorno;
        }
        String processo = caseList[0].AQP_Processo__c;
        String canIngresso = caseList[0].AQP_Canale_di_ingresso__c;
        String caCode = caseList[0].AQP_BillingAccount__r.AQP_Conto_Contrattuale__c;
        String caId = caseList[0].AQP_BillingAccount__c;

        List<Fattura__c> fattureList = [SELECT Id, AQP_Numero_Fattura__c FROM Fattura__c WHERE Case__c = :caseId];

        Case c = caseList[0];
        if (fattureList.isEmpty() && c.AQP_Tipologia__c != null && !c.AQP_Tipologia__c.equalsIgnoreCase('Dilazione')) {
            ritorno.Stato = true;
            return ritorno;
        }

        //SOLUZIONE 1: MuleSoft accetta in input lista di numero fatture
        /* START MOD 06/10/2023 Author:a.musto@almaviva.it - SOLUZIONE MS accetta input lista bocciata, CR*/

        //List<String> numFattList = new List<String>();
        /* List<Fattura__c> fattToUpdateList = new List<Fattura__c>();
        for (Fattura__c f : fattureList) {
            numFattList.add(f.AQP_Numero_Fattura__c);
            fattToUpdateList.add(new Fattura__c(Id = f.Id, AQP_bloccato__c = false));
        }*/

        //Settato il 4 parametro per verificare se c'è bisogno di switchare in base alla tipologia o meno
        List<String> pList = parametri.split('#');
        String isSwitchTipologia = '';
        if (pList.size() > 3) {
            isSwitchTipologia = pList[3];
        } else {
            isSwitchTipologia = '0';
        }

        /*if (isSwitchTipologia == '0') {
            try {
                asyncCalloutSAP(caseId, engInput.FaseSuccessiva, engInput.OperazioneSuccessiva, processo, canIngresso, engInput.TipoAzione, parametri, 'sbloccoFatturazione', JSON.serialize(numFattList), JSON.serialize(fattToUpdateList));
            } catch (Exception e) {
                System.debug('##Errore sbloccoFattura => ' + e);
                System.debug('##Errore sbloccoFattura linea => ' + e.getLineNumber());
                throw e;
            }
            ritorno.Stato = true;
            return ritorno;
        }*/

        if (isSwitchTipologia == '0') {
            List<Fattura__c> fattToUpdateList = new List<Fattura__c>();
            try {
                for (Fattura__c f : fattureList) {
                    fattToUpdateList.add(new Fattura__c(Id = f.Id, AQP_bloccato__c = false));

                    asyncCalloutSAP(caseId, engInput.FaseSuccessiva, engInput.OperazioneSuccessiva, processo, canIngresso, engInput.TipoAzione, parametri, 'sbloccoFatturazione', f.AQP_Numero_Fattura__c, JSON.serialize(fattToUpdateList));
                }
                ritorno.Stato = true;
                return ritorno;
            } catch (Exception e) {
                System.debug('##Errore sbloccoFattura => ' + e);
                System.debug('##Errore sbloccoFattura linea => ' + e.getLineNumber());
                throw e;
            }
        }

        /* START MOD 09/10/2023 Author:a.musto@almaviva.it - Aggiunto caso solo Sblocco Conto Contrattuale*/
        if (isSwitchTipologia == '2') {
            try {
                asyncCalloutSAP(caseId, engInput.FaseSuccessiva, engInput.OperazioneSuccessiva, processo, canIngresso, engInput.TipoAzione, parametri, 'sbloccoContoContrattuale', caCode, caId);
            } catch (Exception e) {
                System.debug('##Errore sbloccoFattura => ' + e);
                System.debug('##Errore sbloccoFattura linea => ' + e.getLineNumber());
                throw e;
            }
            ritorno.Stato = true;
            return ritorno;
        }
        /* END MOD 09/10/2023 Author:a.musto@almaviva.it */

        try {
            /*if (c.AQP_Tipologia__c.equalsIgnoreCase('Rateizzazione')) {
                asyncCalloutSAP(caseId, engInput.FaseSuccessiva, engInput.OperazioneSuccessiva, processo, canIngresso, engInput.TipoAzione, parametri, 'sbloccoFatturazione', JSON.serialize(numFattList), JSON.serialize(fattToUpdateList));
            } else if (c.AQP_Tipologia__c.equalsIgnoreCase('Dilazione')) {
                asyncCalloutSAP(caseId, engInput.FaseSuccessiva, engInput.OperazioneSuccessiva, processo, canIngresso, engInput.TipoAzione, parametri, 'sbloccoContoContrattuale', caCode, caId);
            }*/

            List<Fattura__c> fattToUpdateList = new List<Fattura__c>();
            for (Fattura__c f : fattureList) {
                fattToUpdateList.add(new Fattura__c(Id = f.Id, AQP_bloccato__c = false));
                if (c.AQP_Tipologia__c.equalsIgnoreCase('Rateizzazione')) {
                    asyncCalloutSAP(caseId, engInput.FaseSuccessiva, engInput.OperazioneSuccessiva, processo, canIngresso, engInput.TipoAzione, parametri, 'sbloccoFatturazione', f.AQP_Numero_Fattura__c, JSON.serialize(fattToUpdateList));
                } else if (c.AQP_Tipologia__c.equalsIgnoreCase('Dilazione')) {
                    asyncCalloutSAP(caseId, engInput.FaseSuccessiva, engInput.OperazioneSuccessiva, processo, canIngresso, engInput.TipoAzione, parametri, 'sbloccoContoContrattuale', caCode, caId);
                }
            }
            /* END MOD 06/10/2023 Author:a.musto@almaviva.it - SOLUZIONE MS accetta input lista bocciata, CR */
        } catch (Exception e) {
            System.debug('##Errore sbloccoFattura => ' + e);
            System.debug('##Errore sbloccoFattura linea => ' + e.getLineNumber());
            throw e;
        }
        ritorno.Stato = true;
        return ritorno;
    }

    // Modifica il case aggiungendo le informazioni sull'ultimo case manuale eseguito, per permettere il
    // ritorno automatico in caso d'errore

    public void updateManualCaseInfo(Map<String, Object> input) {
        Engine engInput = parseEngine(input);

        String caseId = engInput.ContextId;
        String operazione = engInput.OrdineOperazione;
        String fase = engInput.Fase;
        /* START MOD 20/11/2023 Author:a.musto@almaviva.it CR Blocco Sblocco*/
        String opSucc = engInput.OperazioneSuccessiva;
        String fasSucc = engInput.FaseSuccessiva;
        String azioneInp = engInput.Azione;
        /* END MOD 20/11/2023 Author:a.musto@almaviva.it */

        List<Case> caseList = [SELECT Id, OwnerId, Owner.Email, AQP_Step__c, AQP_Fase__c, AQP_OwnerTemp__c, AQP_OrdineOperazione__c, AQP_OwnerId_Precedente__c, AQP_Fase_Successiva__c, AQP_Operazione_Successiva__c FROM Case WHERE Id = :caseId];

        if (caseList.isEmpty()) {
            return;
        }

        Case c = caseList[0];

        List<User> uList = [SELECT Id, Email, Manager.Email FROM User WHERE Id = :c.OwnerId];

        if (!uList.isEmpty()) {
            User u = uList[0];
            String mailAddress = String.isBlank(u.Manager.Email) ? u.Email : u.Email + '###' + u.Manager.Email;
            c.AQP_Ultima_mailAddress_Manuale__c = mailAddress;
        }

        c.AQP_Ultima_Fase_Manuale__c = fase;
        c.AQP_Ultima_Operazione_Manuale__c = operazione;
        /* START MOD 20/11/2023 Author:a.musto@almaviva.it CR Blocco Sblocco*/
        c.AQP_Ultima_FaseSucc_Manuale__c = fasSucc;
        c.AQP_Ultima_OperazioneSucc_Manuale__c = opSucc;
        c.AQP_Ultima_Subject_Manuale__c = azioneInp;
        /* END MOD 20/11/2023 Author:a.musto@almaviva.it */
        c.AQP_TechSkip__c = true;

        update c;
    }
    /* END MOD 05/07/2023 Author:a.musto@almaviva.it TSK: CROSS - Blocco Sblocco*/

    /*START 27/07/2023 Author:a.alberini@almaviva.it TSK : Estensione Scadenza Milestone*/
    public RitornoOper EstensioneMilestone(Map<String, Object> input) {
        RitornoOper ritorno = new RitornoOper();
        Engine engInput = parseEngine(input);
        String caseId = engInput.ContextId;
        System.debug('EstensioneMilestone - parametri: ' + engInput.Parametri);
        List<String> parametriList = engInput.Parametri.split('#');
        if (parametriList.size() >= 2) {
            string milestoneName = parametriList[0];
            integer estensioneGiorni = Integer.valueOf(parametriList[1]);
            List<AQP_Indicatore_Arera__c> indicatoreAreraList = [SELECT id, Durata__c, AQP_Business_Hours__c, Unita_di_tempo__c FROM AQP_Indicatore_Arera__c WHERE Name = :milestoneName];
            if (!indicatoreAreraList.isEmpty()) {
                List<AQP_AreraMilestoneItem__c> amilItemList = [
                    SELECT Id, AQP_Suspended__c, AQP_Data_Sospensione__c, Data_Scadenza__c, Active__c, Data_Partenza__c
                    FROM AQP_AreraMilestoneItem__c
                    WHERE Case__c = :caseId AND Indicatore_Arera__c = :indicatoreAreraList[0].Id
                ];
                Id busHourId = indicatoreAreraList[0].AQP_Business_Hours__c;
                String unitaTempo = indicatoreAreraList[0].Unita_di_tempo__c;
                for (AQP_AreraMilestoneItem__c amil : amilItemList) {
                    amil.Data_Scadenza__c = AQP_AreraMilestoneBusinessUtility.calcolaDataScadenza(amil, busHourId, (estensioneGiorni + indicatoreAreraList[0].Durata__c), unitaTempo);
                    amil.AQP_Tempo_rimanente__c = AQP_AreraMilestoneBusinessUtility.calcolaTempoRimanente(amil, busHourId, amil.Data_Scadenza__c, unitaTempo);
                }
                update amilItemList;
                ritorno.Stato = true;
                return ritorno;
            }
        } else {
            ritorno.Stato = false;
            ritorno.Messaggio = 'Parametri errati';
            return ritorno;
        }

        ritorno.Stato = true;
        return ritorno;
    }
    /*END 27/07/2023 Author:a.alberini@almaviva.it TSK : Estensione Scadenza Milestone*/

    public RitornoOper creaDocumento(Map<String, Object> input) {
        System.debug('creaDocumento - input: ' + input);
        RitornoOper ritorno = new RitornoOper();
        Engine engInput = parseEngine(input);
        String caseId = engInput.ContextId;
        System.debug('creaDocumento - parametri: ' + engInput.Parametri);
        if (engInput.Parametri != '' && engInput.Parametri == 'stampaLetteraDinamico') {
            Case c = [SELECT id, AQP_Template_Dinamico__c FROM Case WHERE id = :caseId LIMIT 1];
            Id documentTemplateIdSingle = [SELECT Id FROM vlocity_cmt__DocumentTemplate__c WHERE Name = :c.AQP_Template_Dinamico__c].Id;

            Map<String, Object> response = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService('DocumentServiceGateway_DocGeneration', new Map<String, Object>{ 'keepIntermediate' => false, 'objectId' => caseId, 'returnAsPdf' => false, 'templateId' => documentTemplateIdSingle, 'title' => 'Lettera: ' + c.AQP_Template_Dinamico__c, 'outputFileFormat' => 'pdf', 'contextId' => caseId }, new Map<String, Object>());

            AQP_DettagliDocumentGeneration__c dettagli = new AQP_DettagliDocumentGeneration__c(Reference_Object__c = caseId, Title__c = 'Lettera: ' + c.AQP_Template_Dinamico__c, ContextId__c = caseId, Job_Id__c = (String) response.get('jobId'), TemplateId__c = documentTemplateIdSingle);
            insert dettagli;
        } else if (engInput.Parametri != '') {
            Id documentTemplateIdSingle = [SELECT Id FROM vlocity_cmt__DocumentTemplate__c WHERE Name = :engInput.Parametri].Id;
            System.debug('documentTemplateIdSingle: ' + documentTemplateIdSingle);
            Map<String, Object> response = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService('DocumentServiceGateway_DocGeneration', new Map<String, Object>{ 'keepIntermediate' => false, 'objectId' => caseId, 'returnAsPdf' => false, 'templateId' => documentTemplateIdSingle, 'title' => 'Lettera: ' + engInput.Parametri, 'outputFileFormat' => 'pdf', 'contextId' => caseId }, new Map<String, Object>());

            AQP_DettagliDocumentGeneration__c dettagli = new AQP_DettagliDocumentGeneration__c(Reference_Object__c = caseId, Title__c = 'Lettera: ' + engInput.Parametri, ContextId__c = caseId, Job_Id__c = (String) response.get('jobId'), TemplateId__c = documentTemplateIdSingle);
            insert dettagli;

            System.debug('creaDocumento - response: ' + response);
        } else {
            ritorno.Stato = false;
            ritorno.Messaggio = 'Paramtri errati';
            return ritorno;
        }

        ritorno.Stato = true;
        return ritorno;
    }
    /**
     * [START MOD FI 22/03/2024-11:33]  @Author:f.irrissuto@almaviva.it @Descrition:
     * Azione generaDocumento BG-001061 - Parametri Azione : NameDocumentTemplate#Titolo Documento
     *
     * @param input
     *
     * @return
     **/
    public RitornoOper generaDocumento(Map<String, Object> input) {
        System.debug('generaDocumento - input: ' + input);
        RitornoOper ritorno = new RitornoOper();
        Engine engInput = parseEngine(input);
        String caseId = engInput.ContextId;
        List<Case> caseList = [SELECT Id, CaseNumber FROM Case WHERE Id = :caseId LIMIT 1];
        if (!caseList.isEmpty()) {
            List<String> parametriList = engInput.Parametri.split('#');
            if (parametriList.size() == 2) {
                String documentTemplateName = parametriList[0];
                String titoloDocumento = parametriList[1];
                if (String.isNotEmpty(documentTemplateName)) {
                    List<vlocity_cmt__DocumentTemplate__c> documentTemplateList = [SELECT Id, Name FROM vlocity_cmt__DocumentTemplate__c WHERE Name = :documentTemplateName LIMIT 1];
                    if (!documentTemplateList.isEmpty()) {
                        Map<String, Object> responseMap = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService('DocumentServiceGateway_DocGeneration', new Map<String, Object>{ 'keepIntermediate' => false, 'objectId' => caseId, 'returnAsPdf' => false, 'templateId' => documentTemplateList[0].Id, 'title' => titoloDocumento + ' - ' + caseList[0].CaseNumber, 'outputFileFormat' => 'pdf', 'contextId' => caseId }, new Map<String, Object>());
                        if (Test.isRunningTest()) {
                            responseMap = new Map<String, Object>();
                            responseMap.put('isSuccessfulTransaction', true);
                        }
                        if (responseMap.containsKey('isSuccessfulTransaction')) {
                            if ((Boolean) responseMap.get('isSuccessfulTransaction')) {
                                ritorno.Stato = true;
                                List<AQP_Archiviazione_Arco__mdt> archiviazioneArcoList = [SELECT AQP_Nome__c, AQP_Upload_ARCO__c, AQP_IdTitolo__c, AQP_IdClasse__c FROM AQP_Archiviazione_Arco__mdt WHERE AQP_Nome__c = :documentTemplateName LIMIT 1];
                                if (!archiviazioneArcoList.isEmpty()) {
                                    if (archiviazioneArcoList[0].AQP_Upload_ARCO__c) {
                                        AQP_DettagliDocumentGeneration__c dettagliDocGenInstance = new AQP_DettagliDocumentGeneration__c();
                                        dettagliDocGenInstance.Reference_Object__c = caseId;
                                        dettagliDocGenInstance.Title__c = titoloDocumento + ' - ' + caseList[0].CaseNumber;
                                        dettagliDocGenInstance.ContextId__c = caseId;
                                        dettagliDocGenInstance.Job_Id__c = (String) responseMap.get('jobId');
                                        dettagliDocGenInstance.TemplateId__c = documentTemplateList[0].Id;
                                        dettagliDocGenInstance.AQP_Stato__c = 'Da Processare';
                                        dettagliDocGenInstance.Type__c = 'UPLOAD_DOC_ARCO';
                                        dettagliDocGenInstance.AQP_IdClasse__c = archiviazioneArcoList[0].AQP_IdClasse__c;
                                        dettagliDocGenInstance.AQP_IdTitolo__c = archiviazioneArcoList[0].AQP_IdTitolo__c;
                                        insert dettagliDocGenInstance;
                                        return ritorno;
                                    } else {
                                        return ritorno;
                                    }
                                } else {
                                    return ritorno;
                                }
                            } else {
                                AQP_ErrorLogUtility.createErrorLogForCase('AQP_ApexEngineCallable', 'generaDocumento', '', 'generazione non riuscita ( - Errore Message' + responseMap.get('errorMessage') + ') - VERBALE ULTIMAZIONE LAVORI ALLACCIO IDRICO SEMPLICE non generato', 'Errore generaDocumento', caseId, 'AQP_Log_RT');
                                ritorno.Messaggio = 'isSuccessfulTransaction ' + responseMap.get('isSuccessfulTransaction');
                            }
                        } else {
                            AQP_ErrorLogUtility.createErrorLogForCase('AQP_ApexEngineCallable', 'generaDocumento', '', 'isSuccessfulTransaction in responseMap non trovato - VERBALE ULTIMAZIONE LAVORI ALLACCIO IDRICO SEMPLICE non generato', 'Errore generaDocumento', caseId, 'AQP_Log_RT');
                            ritorno.Messaggio = 'isSuccessfulTransaction in responseMap non trovato';
                        }
                    } else {
                        AQP_ErrorLogUtility.createErrorLogForCase('AQP_ApexEngineCallable', 'generaDocumento', '', 'vlocity_cmt__DocumentTemplate__c non trovato - VERBALE ULTIMAZIONE LAVORI ALLACCIO IDRICO SEMPLICE non generato', 'Errore generaDocumento', caseId, 'AQP_Log_RT');
                        ritorno.Messaggio = 'vlocity_cmt__DocumentTemplate__c non trovato';
                    }
                } else {
                    AQP_ErrorLogUtility.createErrorLogForCase('AQP_ApexEngineCallable', 'generaDocumento', '', 'documentTemplateName vuoto - VERBALE ULTIMAZIONE LAVORI ALLACCIO IDRICO SEMPLICE non generato', 'Errore generaDocumento', caseId, 'AQP_Log_RT');
                    ritorno.Messaggio = 'documentTemplateName vuoto';
                }
            } else {
                AQP_ErrorLogUtility.createErrorLogForCase('AQP_ApexEngineCallable', 'generaDocumento', '', 'parametri azione non configurati correttamente - VERBALE ULTIMAZIONE LAVORI ALLACCIO IDRICO SEMPLICE non generato', 'Errore generaDocumento', caseId, 'AQP_Log_RT');
                ritorno.Messaggio = 'parametri azione non configurati correttamente';
            }
        } else {
            AQP_ErrorLogUtility.createErrorLogForCase('AQP_ApexEngineCallable', 'generaDocumento', '', 'case non trovato - VERBALE ULTIMAZIONE LAVORI ALLACCIO IDRICO SEMPLICE non generato', 'Errore generaDocumento', caseId, 'AQP_Log_RT');
            ritorno.Messaggio = 'case non trovato';
        }
        ritorno.Stato = false;
        return ritorno;
    }

    //metodo di prova per la nuova versione del motore
    public Map<String, Object> call(String action, Map<String, Object> args) {
        String tipoAzione = (String) args.get('TipoAzione');
        System.debug('call: ' + action + ';' + tipoAzione);
        //*ORCHESTRATORE AZIONI MANUALI

        string azioneInp = (String) args.get('Azione');
        string faseSuccessivaInp = (String) args.get('FaseSuccessiva');
        string operazioneSuccessivaInp = (String) args.get('OperazioneSuccessiva');
        string parametriInp = (String) args.get('Parametri');
        String tipoAzioneInp = (String) args.get('TipoAzione');
        String contextIdInp = (String) args.get('ContextId');
        String faseInp = (String) args.get('Fase');
        String ordineOperazioneInp = (String) args.get('OrdineOperazione');
        string canaleIngresso = (String) args.get('CanaleIngresso');
        System.debug('parametriInp: ' + parametriInp);

        if (tipoAzione.equalsIgnoreCase('Automatico')) {
            //!ORCHESTRATORE AZIONI AUTOMATICHE
            Map<String, Object> ritornoJson = new Map<String, Object>();

            RitornoOper ritorno;
            switch on action.toUpperCase() {
                when 'ASSEGNACODA' {
                    ritorno = this.assignToQueue(args);
                    ritorno.StatoCase = AQP_Constants.CASE_STATO_ASSEGNATO;
                }
                when 'CHIUDICASE' {
                    ritorno = this.chiudiCase(args);
                    ritorno.StatoCase = AQP_Constants.CASE_STATO_CHIUSO;
                }
                when 'CHIAMAINTEGRAZIONE' {
                    ritorno = this.chiamaIntegrazione(args);
                    //ritorno.StatoCase = AQP_Constants.CASE_STATO_IN_ATTESA;
                }
                when 'CONDIZIONE' {
                    ritorno = this.condizione(args);
                    System.debug('Azione CONDIZIONI' + ritorno);
                    faseSuccessivaInp = ritorno.valore.split('#')[0];
                    operazioneSuccessivaInp = ritorno.valore.split('#')[1];
                    //ritorno.StatoCase = AQP_Constants.CASE_STATO_IN_ATTESA;
                }
                when 'ATTESACASE' {
                    ritorno = this.attesaCase(args);
                    //ritorno.StatoCase = AQP_Constants.CASE_STATO_IN_ATTESA;
                }
                when 'CHIUSURACAUSALEATTESA' {
                    ritorno = this.chiusuraCausaleAttesa(args);
                    ritorno.StatoCase = AQP_Constants.CASE_STATO_ASSEGNATO;
                }
                when 'AVANZAATTESA' {
                    ritorno = new RitornoOper();
                    ritorno.StatoCase = AQP_Constants.CASE_STATO_ASSEGNATO;
                }
                when 'ASSEGNAPARERE' {
                    ritorno = this.assegnaParere(args);
                    //ritorno.StatoCase = AQP_Constants.CASE_STATO_ASSEGNATO;
                }
                when 'RIPRISTINASTATOIMPIANTOALLACCIOFIGLIO' {
                    ritorno = this.ripristinaStatoImpiantoAllaccioFiglio(args);
                    //ritorno.StatoCase = AQP_Constants.CASE_STATO_ASSEGNATO;
                }
                when 'BLOCCOCONTRATTO' {
                    //BloccoContratto
                    ritorno = this.bloccoContratto(args);
                    //ritorno.StatoCase = null;
                }
                when 'SBLOCCOCONTRATTO' {
                    //SbloccoContratto
                    ritorno = this.sbloccoContratto(args);
                    //ritorno.StatoCase = null;
                }
                when 'BLOCCOFATTURA' {
                    //BloccoFattura
                    ritorno = this.bloccoFattura(args);
                    //ritorno.StatoCase = null;
                    //                    return ritorno;
                }
                when 'SBLOCCOFATTURA' {
                    //SbloccoFattura
                    ritorno = this.sbloccoFattura(args);
                    //ritorno.StatoCase = null;
                    //                    return ritorno;
                }
                when 'SOSPENDIMILESTONE' {
                    ritorno = this.sospendiMilestone(args);
                    //ritorno.StatoCase = AQP_Constants.CASE_STATO_ASSEGNATO;
                    //                    return ritorno;
                }
                when 'SBLOCCAMILESTONE' {
                    ritorno = this.sbloccaMilestone(args);
                    //ritorno.StatoCase = AQP_Constants.CASE_STATO_ASSEGNATO;
                    //                    return ritorno;
                }
                when 'COMPLETAMILESTONE' {
                    ritorno = this.completaMilestone(args);
                    //ritorno.StatoCase = AQP_Constants.CASE_STATO_ASSEGNATO;
                    //                    return ritorno;
                }
                when 'RIATTIVACASE' {
                    ritorno = this.riattivaCase(args);
                    //ritorno.StatoCase = AQP_Constants.CASE_STATO_ASSEGNATO;
                    //                    return ritorno;
                }
                when 'CREADOCUMENTO' {
                    ritorno = this.creaDocumento(args);
                    //ritorno.StatoCase = AQP_Constants.CASE_STATO_ASSEGNATO;
                    //                    return ritorno;
                }
                when 'ESTENSIONEMILESTONE' {
                    ritorno = this.EstensioneMilestone(args);
                    //ritorno.StatoCase = AQP_Constants.CASE_STATO_ASSEGNATO;
                }
                when 'ASSEGNACODAPRECEDENTE' {
                    ritorno = this.assegnaOwnerPrecedente(args);
                    ritorno.StatoCase = AQP_Constants.CASE_STATO_ASSEGNATO;
                }
                when 'CREACOMPLETAMENTODATI' {
                    ritorno = this.creaCompletamentoDati(args);
                    //ritorno.StatoCase = AQP_Constants.CASE_STATO_ASSEGNATO;
                }
                when 'RICLASSIFICACASE' {
                    ritorno = this.riclassificaCase(args);
                    ritorno.StatoCase = AQP_Constants.CASE_STATO_ASSEGNATO;
                }
                when 'CHIUDICASECONESITO' {
                    ritorno = this.chiudiCaseConEsito(args);
                    ritorno.StatoCase = AQP_Constants.CASE_STATO_CHIUSO;
                }
                when 'RICLASSIFICACASECONGIUNTO' {
                    ritorno = this.riclassificaCaseCongiunto(args);
                    ritorno.StatoCase = AQP_Constants.CASE_STATO_ASSEGNATO;
                }
                when 'RIATTIVACASECONGIUNTO' {
                    ritorno = this.RiattivaCaseCongiunto(args);
                    //ritorno.StatoCase = AQP_Constants.CASE_STATO_ASSEGNATO;
                }
                when 'CREACASE' {
                    ritorno = this.creaCase(args);
                    ritorno.StatoCase = AQP_Constants.CASE_STATO_ASSEGNATO;
                }
                when 'CREACASEESITOGEOCALL' {
                    ritorno = this.creaCaseEsitoGeocall(args);
                    ritorno.StatoCase = AQP_Constants.CASE_STATO_ASSEGNATO;
                }
                when 'ASYNCCHIAMAINTEGRAZIONE' {
                    Engine engInput = this.parseEngine(args);
                    String caseId = engInput.ContextId;
                    Integer sec = Integer.valueOf(parametriInp);

                    Datetime sysTime = System.now().addSeconds(sec);

                    String chronExpression = '' + sysTime.second() + ' ' + sysTime.minute() + ' ' + sysTime.hour() + ' ' + sysTime.day() + ' ' + sysTime.month() + ' ? ' + sysTime.year();

                    System.schedule('Scheduled Apex ' + sysTime, chronExpression, new AsyncChiamaIntegrazioneClass(caseId));
                    ritorno = new RitornoOper();
                    ritorno.Stato = true;
                }
                //[START MOD 07/11/2023] @Author:do.migliaccio@almaviva.it @Description: Aggiunta azione Invio Comunicazione
                when 'INVIOCOMUNICAZIONE' {
                    ritorno = this.invioComunicazioneSMSPEC(args);
                    // Aggiungere lo stato case ?
                }
                when 'AGGIORNAUBICAZIONEIMPIANTOFIGLIO' {
                    ritorno = this.AggiornaUbicazioneImpiantoFiglio(args);
                }
                when 'ASSOCIAIMPIANTOFIGLIO' {
                    ritorno = this.AssociaImpiantoFiglio(args);
                }
                when 'GENERADOCUMENTO' {
                    ritorno = this.generaDocumento(args);
                }
                //[END MOD 07/11/2023] @Author:do.migliaccio@almaviva.it @Description: Aggiunta azione Invio Comunicazione
                //[START MOD RM 18/03/2024]  @Author:r.mauriello@almaviva.it @Description: Invio Comunicazione Nuovo Allaccio Migrato Figlio
                when 'INVIACOMUNICAZIONEFIGLIO' {
                    ritorno = this.InviaComunicazioneFiglio(args);
                }
                //[END MOD 07/11/2023] @Author:do.migliaccio@almaviva.it @Description: Aggiunta azione Invio Comunicazione
                /* START MOD 21/03/2024 Author:a.musto@almaviva.it BG-000681*/
                when 'AVANZAMOTORE' {
                    ritorno = this.AvanzaMotore(args);
                }
                when 'POPOLALETTERA' {
                    ritorno = this.popolaLettera(args);
                }
                /* END MOD 21/03/2024 Author:a.musto@almaviva.it BG-000681*/
                /* [START MOD] 26/02/2025 Author:f.citro@almaviva.it - Azione aggiorna campo ed archiviazione allegati*/
                when 'AGGIORNACAMPO' {
                    ritorno = this.aggiornaCampo(args);
                }
                when 'AGGIORNACANALEINGRESSOIDRO' {
                    ritorno = this.AGGIORNACANALEINGRESSOIDRO(args);
                }
                when 'ARCHIVIAZIONEARCO' {
                    ritorno = this.archiviazioneARCO(args);
                }
                when 'RIATTIVAINNOVAZIONEDAVOLTURA' {
                    ritorno = this.riattivaInnovazioneDaVoltura(args);
                }
                when 'ASSOCIABP' {
                    ritorno = this.PC_AssociaBP(args);
                }
                when 'DISASSOCIABP' {
                    ritorno = this.PC_DisassociaBP(args);
                }
                /* [END MOD] 26/02/2025 Author:f.citro@almaviva.it - Azione aggiorna campo ed archiviazione allegati*/
                when else {
                    //  throw new ExtensionMalformedCallException('Method not implemented');
                    //                   return null;
                    System.debug('Operazione non definita');
                    ritorno = new RitornoOper();
                    ritorno.Messaggio = 'Operazione non definita';
                    ritorno.StatoCase = null;
                    ritorno.Stato = false;
                }
            }

            System.debug('FaseSuccessivaOut: ' + faseSuccessivaInp);

            ritornoJson.put('Azione', azioneInp);
            System.debug('Azione CONDIZIONI: faseSuccessivaInp ' + faseSuccessivaInp);
            ritornoJson.put('FaseSuccessiva', faseSuccessivaInp);
            System.debug('Azione CONDIZIONI: operazioneSuccessivaInp ' + operazioneSuccessivaInp);
            ritornoJson.put('OperazioneSuccessiva', operazioneSuccessivaInp);
            ritornoJson.put('Parametri', parametriInp);
            ritornoJson.put('TipoAzione', tipoAzioneInp);
            ritornoJson.put('ContextId', contextIdInp);
            ritornoJson.put('Fase', faseInp);
            ritornoJson.put('OrdineOperazione', ordineOperazioneInp);

            ritornoJson.put('Messaggio', ritorno.Messaggio);
            ritornoJson.put('StatoCase', ritorno.StatoCase);
            System.debug('StatoCase => ' + ritorno.StatoCase);
            ritornoJson.put('Stato', ritorno.Stato);
            ritornoJson.put('MotivoAttesa', ritorno.MotivoAttesa);

            if (azioneInp != 'aggiornaCanaleIngressoIdro') {
                ritornoJson.put('CanaleIngresso', canaleIngresso);
            } else {
                ritornoJson.put('CanaleIngresso', 'Compartimento Front Office');
            }

            return ritornoJson;
        } else {
            Map<String, Object> ritornoJson = new Map<String, Object>();
            RitornoOper ritorno;
            switch on action.toUpperCase() {
                when 'ASSEGNACODA' {
                    ritorno = this.assignToQueue(args);
                    ritorno.StatoCase = AQP_Constants.CASE_STATO_ASSEGNATO;
                }
                when 'CHIUDICASE' {
                    ritorno = this.chiudiCase(args);
                    ritorno.StatoCase = AQP_Constants.CASE_STATO_CHIUSO;
                }
                when 'SCELTAAZIONE' {
                    ritorno = new RitornoOper();
                    //ritorno.StatoCase = AQP_Constants.CASE_STATO_ASSEGNATO;
                }
                when 'ATTESACASE' {
                    ritorno = this.attesaCase(args);
                    //ritorno.StatoCase = AQP_Constants.CASE_STATO_IN_ATTESA;
                }
                when 'RIATTIVACASE' {
                    ritorno = this.riattivaCase(args);
                    //ritorno.StatoCase = AQP_Constants.CASE_STATO_ASSEGNATO;
                    //                    return ritorno;
                }
                when 'ASSEGNAPARERE' {
                    ritorno = this.assegnaParere(args);
                    //ritorno.StatoCase = AQP_Constants.CASE_STATO_ASSEGNATO;
                }
                when 'ASYNCCHIAMAINTEGRAZIONE' {
                    Engine engInput = this.parseEngine(args);
                    String caseId = engInput.ContextId;
                    Integer sec = Integer.valueOf(parametriInp);

                    Datetime sysTime = System.now().addSeconds(sec);

                    String chronExpression = '' + sysTime.second() + ' ' + sysTime.minute() + ' ' + sysTime.hour() + ' ' + sysTime.day() + ' ' + sysTime.month() + ' ? ' + sysTime.year();

                    System.schedule('Scheduled Apex ' + sysTime, chronExpression, new AsyncChiamaIntegrazioneClass(caseId));
                    ritorno = new RitornoOper();
                    ritorno.Stato = true;
                }
                //[START MOD 07/11/2023] @Author:do.migliaccio@almaviva.it @Description: Aggiunta azione Invio Comunicazione
                when 'INVIOCOMUNICAZIONE' {
                    ritorno = this.invioComunicazioneSMSPEC(args);
                    // Aggiungere lo stato case ?
                }
                //[END MOD 07/11/2023] @Author:do.migliaccio@almaviva.it @Description: Aggiunta azione Invio Comunicazione
                //[START MOD 15/11/2023] @Author:A.A. @Description: Aggiunta azione Invio Comunicazione
                when 'APPROVAZIONELETTERA' {
                    ritorno = new RitornoOper();
                    ritorno.Stato = true;
                }
                //[END MOD 15/11/2023] @Author:A.A. @Description: Aggiunta azione Invio Comunicazione
                /* START MOD 21/03/2024 Author:a.musto@almaviva.it BG-000681*/
                when 'AVANZAMOTORE' {
                    ritorno = this.AvanzaMotore(args);
                }
                when 'GESTIONECONTATORE' {
                    ritorno = this.AvanzaMotore(args);
                }
                /* END MOD 21/03/2024 Author:a.musto@almaviva.it BG-000681*/

                when else {
                    //  throw new ExtensionMalformedCallException('Method not implemented');
                    ritorno = new RitornoOper();
                    ritorno.Messaggio = 'Operazione non definita';
                    //ritorno.StatoCase = null;
                }
            }
            this.updateManualCaseInfo(args);
            ritornoJson.put('Azione', azioneInp);
            ritornoJson.put('FaseSuccessiva', faseSuccessivaInp);
            ritornoJson.put('OperazioneSuccessiva', operazioneSuccessivaInp);
            ritornoJson.put('Parametri', parametriInp);
            ritornoJson.put('TipoAzione', tipoAzioneInp);
            ritornoJson.put('ContextId', contextIdInp);
            ritornoJson.put('Fase', faseInp);
            ritornoJson.put('OrdineOperazione', ordineOperazioneInp);

            ritornoJson.put('Messaggio', ritorno.Messaggio);
            ritornoJson.put('StatoCase', ritorno.StatoCase);
            System.debug('StatoCase => ' + ritorno.StatoCase);
            ritornoJson.put('Stato', ritorno.Stato);
            ritornoJson.put('MotivoAttesa', ritorno.MotivoAttesa);
            if (azioneInp != 'aggiornaCanaleIngressoIdro') {
                ritornoJson.put('CanaleIngresso', canaleIngresso);
            } else {
                ritornoJson.put('CanaleIngresso', 'Compartimento Front Office');
            }
            return ritornoJson;
        }
    }

    //[START MOD RM 01/09/2023]  @Author:r.mauriello@almaviva.it @Description: Metodo per cambio tassonomia dei case
    public RitornoOper riclassificaCase(Map<String, Object> input) {
        RitornoOper ritorno = new RitornoOper();
        Engine engInput = parseEngine(input);
        String caseId = engInput.ContextId;
        String parametri = engInput.parametri;

        //* Parametri contiene 5 informazioni : Macrocategoria#Categoria#Sottocategoria#Fase#OrdineOperazione
        if (parametri.contains('#')) {
            List<String> parametriRiclassificazione = parametri.split('#');
            if (parametriRiclassificazione.size() == 5) {
                String macroCat = parametriRiclassificazione[0];
                String cat = parametriRiclassificazione[1];
                String sottoCat = parametriRiclassificazione[2];
                String faseOp = parametriRiclassificazione[3];
                String ordineOp = parametriRiclassificazione[4];

                if (String.isNotBlank(macroCat) && String.isNotBlank(cat) && String.isNotBlank(sottoCat) && String.isNotBlank(faseOp) && String.isNotBlank(ordineOp)) {
                    //*Verifico che la tassonomia esiste
                    List<AQP_Tassonomia__c> tassonomiaList = [SELECT id FROM AQP_Tassonomia__c WHERE AQP_Macrocategoria__c = :macroCat AND AQP_Categoria__c = :cat AND AQP_Sottocategoria__c = :sottoCat];
                    if (!tassonomiaList.isEmpty()) {
                        List<Case> caseList = [
                            SELECT Id, AQP_Macrocategoria__c, AQP_Categoria__c, AQP_Sottocategoria__c, AQP_Fase__c, AQP_OrdineOperazione__c, AQP_Tipologia__c, AQP_BillingAccount__c, AQP_Processo__c, AQP_Canale_di_ingresso__c, AQP_BillingAccount__r.AQP_Conto_Contrattuale__c
                            FROM Case
                            WHERE Id = :caseId
                            LIMIT 1
                        ];
                        if (!caseList.isEmpty()) {
                            caseList[0].AQP_Macrocategoria__c = macroCat;
                            caseList[0].AQP_Categoria__c = cat;
                            caseList[0].AQP_Sottocategoria__c = sottoCat;
                            caseList[0].AQP_Fase__c = faseOp;
                            caseList[0].AQP_OrdineOperazione__c = ordineOp;
                            update caseList;
                            ritorno.Stato = true;
                            return ritorno;
                        }
                    }
                }
            }
        }
        ritorno.Stato = false;
        return ritorno;
    }
    //[END MOD RM 01/09/2023] @Author:r.mauriello@almaviva.it @Description:  Metodo per cambio tassonomia dei case

    //[START MOD RM 25/09/2023]  @Author:r.mauriello@almaviva.it @Description: Metodo per cambio tassonomia dei case congiunti
    public RitornoOper riclassificaCaseCongiunto(Map<String, Object> input) {
        RitornoOper ritorno = new RitornoOper();
        Engine engInput = parseEngine(input);
        String caseId = engInput.ContextId;
        String parametri = engInput.parametri;

        //* Parametri contiene 5 informazioni : Macrocategoria#Categoria#Sottocategoria#Fase#OrdineOperazione
        if (parametri.contains('#')) {
            List<String> parametriRiclassificazione = parametri.split('#');
            if (parametriRiclassificazione.size() == 5) {
                String macroCat = parametriRiclassificazione[0];
                String cat = parametriRiclassificazione[1];
                String sottoCat = parametriRiclassificazione[2];
                String faseOp = parametriRiclassificazione[3];
                String ordineOp = parametriRiclassificazione[4];

                if (String.isNotBlank(macroCat) && String.isNotBlank(cat) && String.isNotBlank(sottoCat) && String.isNotBlank(faseOp) && String.isNotBlank(ordineOp)) {
                    //*Verifico che la tassonomia esiste
                    List<AQP_Tassonomia__c> tassonomiaList = [SELECT id FROM AQP_Tassonomia__c WHERE AQP_Macrocategoria__c = :macroCat AND AQP_Categoria__c = :cat AND AQP_Sottocategoria__c = :sottoCat];
                    if (!tassonomiaList.isEmpty()) {
                        List<Case> caseList = [
                            SELECT Id, AQP_Macrocategoria__c, AQP_Categoria__c, AQP_Sottocategoria__c, AQP_Fase__c, AQP_OrdineOperazione__c, AQP_Tipologia__c, AQP_BillingAccount__c, AQP_Processo__c, AQP_Canale_di_ingresso__c, AQP_BillingAccount__r.AQP_Conto_Contrattuale__c
                            FROM Case
                            WHERE ParentId = :caseId
                            LIMIT 1
                        ];
                        if (!caseList.isEmpty()) {
                            caseList[0].AQP_Macrocategoria__c = macroCat;
                            caseList[0].AQP_Categoria__c = cat;
                            caseList[0].AQP_Sottocategoria__c = sottoCat;
                            caseList[0].AQP_Fase__c = faseOp;
                            caseList[0].AQP_OrdineOperazione__c = ordineOp;
                            update caseList;
                            ritorno.Stato = true;
                            return ritorno;
                        }
                    }
                }
            }
        }
        ritorno.Stato = false;
        return ritorno;
    }
    //[END MOD RM 25/09/2023] @Author:r.mauriello@almaviva.it @Description:  Metodo per cambio tassonomia dei case

    //[START MOD RM 22/09/2023]  @Author:r.mauriello@almaviva.it @Description: Metodo per creare Case
    public RitornoOper creaCase(Map<String, Object> input) {
        RitornoOper ritorno = new RitornoOper();
        ritorno.stato = false;
        Engine engInput = parseEngine(input);
        String caseId = engInput.ContextId;
        String parametri = engInput.parametri;

        //* Parametri contiene 3 informazioni : Macrocategoria#Categoria#Sottocategoria#Fase#OrdineOperazione#CasePadre/CaseFiglio
        if (parametri.contains('#')) {
            List<String> parametriRiclassificazione = parametri.split('#');
            if (parametriRiclassificazione.size() == 6) {
                List<Case> caseNA = [
                    SELECT Id, AQP_Data_richiesta__c, AQP_Service_Point__c, AQP_Processo__c, Origin, AccountId, AQP_Contract__c, AQP_Contract__r.AQP_CustomerAccount__c, AQP_Contract__r.Account.Id, AQP_BillingAccount__c, ContactId, ParentId, AQP_Numero_Ricontatto__c, AQP_Email_Ricontatto__c, AQP_Email_di_ricontatto_non_disponibile__c, AQP_Migrato__c, AQP_Data_Preventivo_Ulti__c, Description, AQP_Data_chiusura_Lavori__c, AQP_Abitato__c
                    FROM Case
                    WHERE Id = :caseId
                ];
                if (!caseNA.isEmpty()) {
                    String macroCat = parametriRiclassificazione[0];
                    String cat = parametriRiclassificazione[1];
                    String sottoCat = parametriRiclassificazione[2];
                    String casePadreFiglio = parametriRiclassificazione[5];
                    Case c = new Case();
                    c.AQP_Macrocategoria__c = macroCat;
                    c.AQP_Categoria__c = cat;
                    c.AQP_Sottocategoria__c = sottoCat;
                    c.Origin = caseNA[0].Origin;
                    c.AccountId = caseNA[0].AccountId;
                    c.AQP_BillingAccount__c = caseNA[0].AQP_BillingAccount__c;

                    //*[START MOD RM 18/04/2024]  @Author:r.mauriello@almaviva.it @Description: Gestione Innovazione Con Voltura
                    if (String.isNotBlank(caseNA[0].AQP_Processo__c) && caseNA[0].AQP_Processo__c.equals(AQP_Constants.NOME_PROCESSO_INNOVAZIONE_VOLTURA)) {
                        c.AQP_Contract__c = caseNA[0].AQP_Contract__c;
                        c.AQP_BP_Uscente__c = caseNA[0].AQP_Contract__r.AQP_CustomerAccount__c;
                        c.AQP_CA_Uscente__c = caseNA[0].AQP_Contract__r.Account.Id;
                        //*[START MOD RM 16/05/2024]  @Author:r.mauriello@almaviva.it @Description: BG-001287
                        c.AQP_Data_richiesta__c = caseNa[0].AQP_Data_richiesta__c;
                        //*[END MOD RM 16/05/2024]  @Author:r.mauriello@almaviva.it @Description: BG-001287
                        //*[START MOD RM 16/05/2024]  @Author:r.mauriello@almaviva.it @Description: BG-001292
                        c.AQP_SkipCreaUltDett__c = false;
                        //*[END MOD RM 16/05/2024]  @Author:r.mauriello@almaviva.it @Description: BG-001292
                    }
                    //*[END MOD RM 18/04/2024] @Author:r.mauriello@almaviva.it @Description: Gestione Innovazione Con Voltura

                    c.ContactId = caseNA[0].ContactId;
                    c.AQP_Numero_Ricontatto__c = caseNA[0].AQP_Numero_Ricontatto__c;
                    c.AQP_Email_Ricontatto__c = caseNA[0].AQP_Email_Ricontatto__c;
                    c.AQP_Email_di_ricontatto_non_disponibile__c = caseNA[0].AQP_Email_di_ricontatto_non_disponibile__c;
                    c.Description = caseNA[0].Description;
                    c.AQP_Case_creato_automaticamente__c = true;

                    if (macroCat == 'Domiciliazione') {
                        List<AQP_Ulteriori_Dettagli__c> lstUltDett = [SELECT id, AQP_Domiciliazione_bancaria__c FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c = :caseId];
                        if (lstUltDett.size() > 0) {
                            c.AQP_Iban__c = lstUltDett[0].AQP_Domiciliazione_bancaria__c;
                        }
                    }
                    System.debug('creaCase - contact id:' + c.ContactId);
                    if (casePadreFiglio.equalsIgnoreCase('CASEFIGLIO')) {
                        c.ParentId = caseId;
                        c.AQP_Skip_Engine__c = true;
                        if (c.AQP_Macrocategoria__c.equalsIgnoreCase('Contrattualistica') && c.AQP_Categoria__c.equalsIgnoreCase('Voltura') && c.AQP_Sottocategoria__c.equalsIgnoreCase('Servizio') && caseNA[0].AQP_Processo__c.equalsIgnoreCase('InnovazioneVoltura')) {
                            c.AQP_SkipTrigger__c = true;
                            c.AQP_Service_Point__c = caseNA[0].AQP_Service_Point__c;
                        }
                        if (caseNA[0].AQP_Processo__c.equalsIgnoreCase(AQP_Constants.NOME_PROCESSO_NUOVO_ALLACCIO_MIGRATO) && String.isNotEmpty(caseNA[0].AQP_Abitato__c)) {
                            c.AQP_Abitato__c = caseNA[0].AQP_Abitato__c;
                        }
                    } else if (casePadreFiglio.equalsIgnoreCase('CASEPADRE')) {
                        c.ParentId = caseNA[0].ParentId;
                        c.AQP_SkipCreaUltDett__c = true; // MOD 12/01/2024 Author:d.basso@almaviva.it

                        System.debug('creaCase - parentid:' + c.ParentId);
                    }
                    c.AQP_Fase__c = parametriRiclassificazione[3];
                    c.AQP_OrdineOperazione__c = parametriRiclassificazione[4];

                    //*[START MOD RM 04/01/2024]  @Author:r.mauriello@almaviva.it @Description:Gestione Case Migrati Nuovo Allaccio - Nuovo Contratto
                    if (caseNA[0].AQP_Migrato__c == true) {
                        c.AQP_Data_richiesta__c = caseNa[0].AQP_Data_chiusura_Lavori__c != null ? caseNa[0].AQP_Data_chiusura_Lavori__c : System.now();
                        c.Description = 'Generato dalla migrazione';
                    }
                    //*[END MOD RM 04/01/2024] @Author:r.mauriello@almaviva.it @Description: Gestione Case Migrati Nuovo Allaccio - Nuovo Contratto

                    List<Case> caseList = new List<Case>();
                    caseList.add(c);
                    insert caseList;

                    /*if (caseNA[0].AQP_Migrato__c == true && parametriRiclassificazione[3] != '1' && parametriRiclassificazione[4] != '1') {
                        List<AQP_Ulteriori_Dettagli__c> lstUltDettAllaccio = [
                            SELECT id, AQP_Di_essere__c, AQP_Titolare__c, AQP_Essere_dal__c, AQP_Immobile__c, AQP_Nr_Concessione_edilizia__c, AQP_Data_rilascio_concessione__c, AQP_ComuneConcessione__c, AQP_Disponibilita_Fonti_Idriche__c, AQP_Nr_Componenti_familiari__c, AQP_Dichiarazione_muro_del_contatore__c, AQP_Nr_Autorizzazione_AUA__c, AQP_Data_rilascio_AUA__c, AQP_Dal_Comune__c, AQP_Sezione_urbana__c, AQP_Foglio_di_mappa__c, AQP_Particella__c, AQP_Subalterno_particella__c, AQP_Non_Accatastato__c, AQP_Non_Accatastabile__c, AQP_Tipo_Allaccio_fogna__c, AQP_Tipo_Somministrazione__c, AQP_Tipo_Richiesta__c, AQP_Tipo_allaccio_da_realizzare__c, AQP_Desc_Tipo_Impianto__c, AQP_Impianto__c, AQP_Tipo_di_scarico__c, AQP_Uso_Servizio__c, AQP_Numero_Moduli_Contrattuali__c, AQP_Codice_Ateco__c, AQP_Descrizione__c, AQP_Non_Disalimentabile__c, AQP_Causale_Non_disalimentabilita__c, AQP_Categoria_Attivita__c, AQP_Descrizione_Categoria_Attivita__c, AQP_Documenti_Aggiuntivi__c, AQP_Domanda_in_Sanatoria_presentata_a__c, AQP_Nr_Domanda_Sanatoria__c, AQP_In_Data__c, AQP_Commerciale_Nr__c, AQP_Pubblico_Nr__c, AQP_Abitativo_Nr__c, AQP_Artig_Agric_Ind_Nr__c, AQP_Presenze_stabili__c, AQP_Fontanine_Idranti_Nr__c, AQP_Nr_Contratto_Affitto__c, AQP_Registrato_il__c, AQP_Tipo_fonte_idrica__c, AQP_Gestore__c, AQP_Altro__c, AQP_Disponibilita_servizi_AQP__c, AQP_Comune__c, AQP_Codice__c, AQP_Tipo_Edificio__c, AQP_Nr_Iscrizione__c, AQP_Data_Iscrizione__c, AQP_Regime_IVA__c, AQP_Nr_Autorizzazione__c, AQP_Il__c, AQP_CUP__c, AQP_CUU__c, AQP_CIG__c, AQP_Data_Determina__c, AQP_Determina_Dirigenziale__c, AQP_Codice_Destinatario__c, AQP_Domiciliazione_bancaria__c, AQP_BIC_SWIFT__c, AQP_Dati_Sensibili__c, AQP_Promo__c, RecordTypeId
                            FROM AQP_Ulteriori_Dettagli__c
                            WHERE AQP_Case__c = :caseId
                            ORDER BY CreatedDate DESC
                            LIMIT 1
                        ];
                        AQP_Ulteriori_Dettagli__c udRecord = new AQP_Ulteriori_Dettagli__c();
                        if (!lstUltDettAllaccio.isEmpty()) {
                            udRecord = lstUltDettAllaccio[0].clone();
                            udRecord.AQP_Case__c = caseList[0].Id;
                            insert udRecord;
                        }
                    }*/

                    // INIZIO MOD 12/01/2024 Author:d.basso@almaviva.it
                    System.debug('c.AQP_SkipCreaUltDett__c: ' + c.AQP_SkipCreaUltDett__c + ' - ' + caseId + ' - ' + c.ParentId);
                    if (c.AQP_SkipCreaUltDett__c) {
                        //*[START MOD RM 18/04/2024]  @Author:r.mauriello@almaviva.it @Description: Richiesta di ereditare dati Ulteriori Dettagli da Ticket di Innovazione
                        if (String.isNotBlank(caseNA[0].AQP_Processo__c) && caseNA[0].AQP_Processo__c.equals(AQP_Constants.NOME_PROCESSO_INNOVAZIONE_VOLTURA)) {
                            //*[START MOD RM 16/05/2024]  @Author:r.mauriello@almaviva.it @Description: BG-001292 Richiesto di non ereditare i dati Ulteriori Dettagli da Ticket di Innovazione
                            /*List<AQP_Ulteriori_Dettagli__c> lstUltDettInnovazione = [
                                SELECT id, AQP_Dettaglio_Uso_Domestico__c, AQP_Moduli_Impegnativi_Contr_Nr__c, AQP_Di_essere__c, AQP_Titolare__c, AQP_Essere_dal__c, AQP_Immobile__c, AQP_Nr_Concessione_edilizia__c, AQP_Data_rilascio_concessione__c, AQP_ComuneConcessione__c, AQP_Disponibilita_Fonti_Idriche__c, AQP_Nr_Componenti_familiari__c, AQP_Dichiarazione_muro_del_contatore__c, AQP_Nr_Autorizzazione_AUA__c, AQP_Data_rilascio_AUA__c, AQP_Dal_Comune__c, AQP_Sezione_urbana__c, AQP_Foglio_di_mappa__c, AQP_Particella__c, AQP_Subalterno_particella__c, AQP_Non_Accatastato__c, AQP_Non_Accatastabile__c, AQP_Tipo_Allaccio_fogna__c, AQP_Tipo_Somministrazione__c, AQP_Tipo_Richiesta__c, AQP_Tipo_allaccio_da_realizzare__c, AQP_Desc_Tipo_Impianto__c, AQP_Impianto__c, AQP_Tipo_di_scarico__c, AQP_Uso_Servizio__c, AQP_Numero_Moduli_Contrattuali__c, AQP_Codice_Ateco__c, AQP_Descrizione__c, AQP_Non_Disalimentabile__c, AQP_Causale_Non_disalimentabilita__c, AQP_Categoria_Attivita__c, AQP_Descrizione_Categoria_Attivita__c, AQP_Documenti_Aggiuntivi__c, AQP_Domanda_in_Sanatoria_presentata_a__c, AQP_Nr_Domanda_Sanatoria__c, AQP_In_Data__c, AQP_Commerciale_Nr__c, AQP_Pubblico_Nr__c, AQP_Abitativo_Nr__c, AQP_Artig_Agric_Ind_Nr__c, AQP_Presenze_stabili__c, AQP_Fontanine_Idranti_Nr__c, AQP_Nr_Contratto_Affitto__c, AQP_Registrato_il__c, AQP_Tipo_fonte_idrica__c, AQP_Gestore__c, AQP_Altro__c, AQP_Disponibilita_servizi_AQP__c, AQP_Comune__c, AQP_Codice__c, AQP_Tipo_Edificio__c, AQP_Nr_Iscrizione__c, AQP_Data_Iscrizione__c, AQP_Regime_IVA__c, AQP_Nr_Autorizzazione__c, AQP_Il__c, AQP_CUP__c, AQP_CUU__c, AQP_CIG__c, AQP_Data_Determina__c, AQP_Determina_Dirigenziale__c, AQP_Codice_Destinatario__c, AQP_Dati_Sensibili__c, AQP_Promo__c, RecordTypeId
                                FROM AQP_Ulteriori_Dettagli__c
                                WHERE AQP_Case__c = :caseId
                                ORDER BY CreatedDate DESC
                                LIMIT 1
                            ];
                            AQP_Ulteriori_Dettagli__c udRecord = new AQP_Ulteriori_Dettagli__c();
                            if (!lstUltDettInnovazione.isEmpty()) {
                                udRecord = lstUltDettInnovazione[0].clone(false, true, false, false);
                                udRecord.AQP_Case__c = caseList[0].Id;
                                List<Case> caseInserted = [SELECT id, CaseNumber FROM Case WHERE Id = :caseList[0].Id];
                                if (!caseInserted.isEmpty()) {
                                    udRecord.Name = caseInserted[0].CaseNumber + ' - Ulteriori Dettagli';
                                }
                                udRecord.RecordTypeId = AQP_Constants.VOLTURA_ULTERIORI_DETTAGLI_RECORDTYPEID;
                                System.debug('creo ulteriori dettagli clonandolo da innovazione con voltura');
                                insert udRecord;
                                System.debug('dopo aver clonato');
                            }*/
                            System.debug('Innovazione Voltura - Non ereditiamo più ult dettagli');
                        }
                        //*[END MOD RM 18/04/2024] @Author:r.mauriello@almaviva.it @Description:
                        else {
                            List<AQP_Ulteriori_Dettagli__c> lstUltDettAllaccio = [
                                SELECT id, AQP_Di_essere__c, AQP_Titolare__c, AQP_Essere_dal__c, AQP_Immobile__c, AQP_Nr_Concessione_edilizia__c, AQP_Data_rilascio_concessione__c, AQP_ComuneConcessione__c, AQP_Disponibilita_Fonti_Idriche__c, AQP_Nr_Componenti_familiari__c, AQP_Dichiarazione_muro_del_contatore__c, AQP_Nr_Autorizzazione_AUA__c, AQP_Data_rilascio_AUA__c, AQP_Dal_Comune__c, AQP_Sezione_urbana__c, AQP_Foglio_di_mappa__c, AQP_Particella__c, AQP_Subalterno_particella__c, AQP_Non_Accatastato__c, AQP_Non_Accatastabile__c, AQP_Tipo_Allaccio_fogna__c, AQP_Tipo_Somministrazione__c, AQP_Tipo_Richiesta__c, AQP_Tipo_allaccio_da_realizzare__c, AQP_Desc_Tipo_Impianto__c, AQP_Impianto__c, AQP_Tipo_di_scarico__c, AQP_Uso_Servizio__c, AQP_Numero_Moduli_Contrattuali__c, AQP_Codice_Ateco__c, AQP_Descrizione__c, AQP_Non_Disalimentabile__c, AQP_Causale_Non_disalimentabilita__c, AQP_Categoria_Attivita__c, AQP_Descrizione_Categoria_Attivita__c, AQP_Documenti_Aggiuntivi__c, AQP_Domanda_in_Sanatoria_presentata_a__c, AQP_Nr_Domanda_Sanatoria__c, AQP_In_Data__c, AQP_Commerciale_Nr__c, AQP_Pubblico_Nr__c, AQP_Abitativo_Nr__c, AQP_Artig_Agric_Ind_Nr__c, AQP_Presenze_stabili__c, AQP_Fontanine_Idranti_Nr__c, AQP_Nr_Contratto_Affitto__c, AQP_Registrato_il__c, AQP_Tipo_fonte_idrica__c, AQP_Gestore__c, AQP_Altro__c, AQP_Disponibilita_servizi_AQP__c, AQP_Comune__c, AQP_Codice__c, AQP_Tipo_Edificio__c, AQP_Nr_Iscrizione__c, AQP_Data_Iscrizione__c, AQP_Regime_IVA__c, AQP_Nr_Autorizzazione__c, AQP_Il__c, AQP_CUP__c, AQP_CUU__c, AQP_CIG__c, AQP_Data_Determina__c, AQP_Determina_Dirigenziale__c, AQP_Codice_Destinatario__c, AQP_Domiciliazione_bancaria__c, AQP_BIC_SWIFT__c, AQP_Dati_Sensibili__c, AQP_Promo__c, RecordTypeId
                                FROM AQP_Ulteriori_Dettagli__c
                                WHERE AQP_Case__c = :caseId
                                ORDER BY CreatedDate DESC
                                LIMIT 1
                            ];
                            AQP_Ulteriori_Dettagli__c udRecord = new AQP_Ulteriori_Dettagli__c();
                            if (!lstUltDettAllaccio.isEmpty()) {
                                if (caseList[0].AQP_Macrocategoria__c.equalsIgnoreCase('Contrattualistica') && caseList[0].AQP_Categoria__c.equalsIgnoreCase('Voltura') && caseList[0].AQP_Sottocategoria__c.equalsIgnoreCase('Servizio') && caseNA[0].AQP_Processo__c.equalsIgnoreCase('InnovazioneVoltura')) {
                                    udRecord.Name = c.CaseNumber + ' - Ulteriori Dettagli';
                                    udRecord.AQP_Stato__c = 'Aperto';
                                    udRecord.AQP_Case__c = caseList[0].Id;
                                    udRecord.RecordTypeId = AQP_Constants.VOLTURA_ULTERIORI_DETTAGLI_RECORDTYPEID;
                                    insert udRecord;
                                    Boolean isUpdate = false;
                                    if (c.AQP_Contract__c != null || c.AQP_ContrattoOriginario__c != null) {
                                        isUpdate = true;
                                        udRecord = AQP_CaseTriggerHandler.popolaUlterioriDettagliContract(caseList[0], udRecord);
                                    }
                                    if (c.AQP_Service_point__c != null) {
                                        isUpdate = true;
                                        udRecord = AQP_CaseTriggerHandler.prepopolaUlterioriDettagliSP(caseList[0], udRecord);
                                    }
                                    udRecord = AQP_CaseTriggerHandler.recuperaDatiDaParent(caseList[0], udRecord);
                                    if (isUpdate) {
                                        udRecord.AQP_Skip_Validation__c = true;
                                        update udRecord;
                                    }
                                } else {
                                    udRecord = lstUltDettAllaccio[0].clone(false, true, false, false);
                                    udRecord.AQP_Case__c = caseList[0].Id;
                                    System.debug('creo ulteriori dettagli clonandolo dal nuovo allaccio');
                                    insert udRecord;
                                    System.debug('dopo aver clonato');
                                    List<AQP_Ubicazione_Impianto__c> lstUbiImp = [
                                        SELECT id, Name, AQP_Ulteriori_Dettagli__c, AQP_Tipo_Impianto__c, Impianto__c, AQP_Latitudine__c, AQP_Longitutine__c, AQP_Impianto_multiplo__c, AQP_Provincia__c, AQP_Localita__c, AQP_CAP__c, AQP_Via__c, Civico__c, Sotto_Civico__c, AQP_Via4__c, AQP_Premise__c, AQP_Info_Manto_Stradale__c, AQP_Quantita_Canne__c, AQP_Rastrelliera__c, AQP_Numero_Canne_Disponibili__c, AQP_Stradario__c, AQP_Indirizzo_Stradario_Ricercato__c, AQP_Indirizzo_Sit_Ricercato__c, AQP_Reparto__c, AQP_Localita_Abitato__c, AQP_Provincia_Reparto__c, AQP_Cap_Reparto__c, AQP_Appuntamento__c
                                        FROM AQP_Ubicazione_Impianto__c
                                        WHERE AQP_Ulteriori_Dettagli__c = :lstUltDettAllaccio[0].Id
                                        LIMIT 1
                                    ];

                                    System.debug('creazione ubicazione impianto: ' + lstUbiImp);
                                    if (!lstUbiImp.isEmpty()) {
                                        AQP_Ubicazione_Impianto__c ubiImp = lstUbiImp[0];
                                        AQP_Ubicazione_Impianto__c ubiImpClone = ubiImp.clone(false, true, false, false);
                                        ubiImpClone.AQP_Ulteriori_Dettagli__c = udRecord.Id;
                                        insert ubiImpClone;
                                    }
                                }
                            }
                        }
                    }
                    // FINE MOD 12/01/2024 Author:d.basso@almaviva.it

                    if (casePadreFiglio.equalsIgnoreCase('CASEPADRE')) {
                        List<Case> lstCaseUpdate = new List<Case>();
                        caseNA[0].ParentId = caseList[0].id;
                        lstCaseUpdate.add(caseNA[0]);
                        System.debug('creaCase - caseNA[0].ParentId:' + caseNA[0].ParentId);
                        update lstCaseUpdate;
                        System.debug('creaCase - dopo update');
                    }

                    ritorno.stato = true;
                    //ritorno.Messaggio = 'Case creato';

                    Map<String, Object> ipOptions = new Map<String, Object>();
                    Map<String, Object> ipInput = new Map<String, Object>();
                    ipInput.put('caseId', caseList[0].Id);
                    ipInput.put('FaseNuova', parametriRiclassificazione[3]);
                    ipInput.put('OperazioneNuova', parametriRiclassificazione[4]);
                    ipInput.put('CanaleIngresso', 'Compartimento Front Office');
                    System.debug('creaCase - AQP_Motore_CasePosizionato');

                    Map<String, Object> ipOutput = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService('AQP_Motore_CasePosizionato', ipInput, ipOptions);
                }
            } else {
                System.debug('creaCase - Numero errato di parametri');
                ritorno.Messaggio = 'Numero errato di parametri';
            }
        } else {
            System.debug('creaCase - Numero errato di parametri');
            ritorno.Messaggio = 'Numero errato di parametri';
        }

        return ritorno;
    }

    /**
     * [START MOD FI 15/11/2023-12:19]  @Author:f.irrissuto@almaviva.it @Descrition: Azione Riattiva Case Congiunto
     *
     * @param input Parametri azione : Fase#OrdineOperazione di destinazione
     *
     * @return
     **/
    public RitornoOper RiattivaCaseCongiunto(Map<String, Object> input) {
        RitornoOper ritorno = new RitornoOper();
        ritorno.stato = false;
        Engine engInput = parseEngine(input);
        String caseId = engInput.ContextId;
        String parametri = engInput.parametri;
        List<Case> caseList = [SELECT id, ParentId FROM Case WHERE Id = :caseId];
        if (!caseList.isEmpty()) {
            if (caseList[0].ParentId != null) {
                if (parametri.contains('#')) {
                    List<String> parametriRiattivazione = parametri.split('#');
                    if (parametriRiattivazione.size() == 2) {
                        List<Case> caseDaRiattivareList = [SELECT Id, RecordTypeId, Status FROM Case WHERE Id = :caseList[0].ParentId AND RecordTypeId = :AQP_Constants.NUOVO_CONTRATTO_RECORDTYPEID AND Status = :AQP_Constants.CASE_STATO_IN_ATTESA];
                        if (!caseDaRiattivareList.isEmpty()) {
                            Map<String, Object> ipOptions = new Map<String, Object>();
                            Map<String, Object> ipInput = new Map<String, Object>();
                            ipInput.put('caseId', caseDaRiattivareList[0].Id);
                            ipInput.put('FaseNuova', parametriRiattivazione[0]);
                            ipInput.put('OperazioneNuova', parametriRiattivazione[1]);
                            ipInput.put('CanaleIngresso', 'Compartimento Front Office');
                            System.debug('RiattivaCaseCongiuntoNuovoContratto - AQP_Motore_CasePosizionato');
                            Map<String, Object> ipOutput = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService('AQP_Motore_CasePosizionato', ipInput, ipOptions);
                            ritorno.Stato = true;
                            return ritorno;
                        } else {
                            ritorno.Messaggio = 'Case di nuovo contratto da riattivare non trovato ';
                        }
                    } else {
                        ritorno.Messaggio = 'Numero di parametri errati';
                    }
                } else {
                    ritorno.Messaggio = 'Azione non configurata correttamente';
                }
            } else {
                ritorno.Messaggio = 'Parent Id null';
            }
        }
        return ritorno;
    }

    //[START MOD RM 28/09/2023]  @Author:r.mauriello@almaviva.it @Description: Metodo per creare Case congiunti con il ticket ricevuto da Geocall. Utilizzato per la gestione dello Scenario 8
    public RitornoOper creaCaseEsitoGeocall(Map<String, Object> input) {
        RitornoOper ritorno = new RitornoOper();
        ritorno.stato = false;
        Engine engInput = parseEngine(input);
        String caseId = engInput.ContextId;
        String parametri = engInput.parametri;
        if (parametri.contains('#')) {
            List<String> parametriRiclassificazione = parametri.split('#');
            if (parametriRiclassificazione.size() == 6) {
                List<Case> caseNA = [SELECT Id, Origin, AccountId, AQP_BillingAccount__c, ContactId, ParentId, AQP_Numero_Ricontatto__c, AQP_Email_Ricontatto__c, AQP_Email_di_ricontatto_non_disponibile__c, Description FROM Case WHERE Id = :caseId];
                if (!caseNA.isEmpty()) {
                    List<AQP_Appuntamento__c> taskEsitoJoeColeList = [
                        SELECT id, AQP_DataEsecuzioneAppuntamento__c, AQP_DATA_ESECUZIONE_APPUNTAMENTO__c, AQP_DATA_TICKET_ACS__c, AQP_IdTicketOriginario__c, AQP_Configurazione_Esito_GeoCall__r.AQP_Causale__c, AQP_Configurazione_Esito_GeoCall__r.AQP_Esito_Esistenza__c, AQP_TICKET_IMPIANTO_PADRE__c, AQP_ImpiantoFiglio__c
                        FROM AQP_Appuntamento__c
                        WHERE AQP_Case__c = :caseId
                        ORDER BY createdDate DESC
                        LIMIT 1
                    ];
                    if (!taskEsitoJoeColeList.isEmpty()) {
                        String macroCat = parametriRiclassificazione[0];
                        String cat = parametriRiclassificazione[1];
                        String sottoCat = parametriRiclassificazione[2];

                        Case c = new Case();
                        c.AQP_Macrocategoria__c = macroCat;
                        c.AQP_Categoria__c = cat;
                        c.AQP_Sottocategoria__c = sottoCat;
                        c.AQP_Fase__c = parametriRiclassificazione[3];
                        c.AQP_OrdineOperazione__c = parametriRiclassificazione[4];
                        c.AQP_Skip_Engine__c = true;
                        c.Origin = caseNA[0].Origin;
                        c.AccountId = caseNA[0].AccountId;
                        c.AQP_BillingAccount__c = caseNA[0].AQP_BillingAccount__c;
                        c.ContactId = caseNA[0].ContactId != null ? caseNA[0].ContactId : null;
                        c.AQP_Numero_Ricontatto__c = caseNA[0].AQP_Numero_Ricontatto__c;
                        c.AQP_Email_Ricontatto__c = caseNA[0].AQP_Email_Ricontatto__c;
                        c.AQP_Email_di_ricontatto_non_disponibile__c = caseNA[0].AQP_Email_di_ricontatto_non_disponibile__c;
                        c.AQP_Case_creato_automaticamente__c = true;
                        c.Description = caseNA[0].Description;
                        //[START MOD RM 15/11/2023]  @Author:r.mauriello@almaviva.it @Description: Refactor Impianto figlio
                        String caseGeocallDaControllareDB = taskEsitoJoeColeList[0].AQP_IdTicketOriginario__c != null ? taskEsitoJoeColeList[0].AQP_IdTicketOriginario__c : taskEsitoJoeColeList[0].AQP_TICKET_IMPIANTO_PADRE__c;

                        List<Case> caseOriginarioList = [SELECT Id FROM Case WHERE AQP_TICKET_ID__c = :caseGeocallDaControllareDB AND AQP_TICKET_ID__c != NULL];
                        if (!caseOriginarioList.isEmpty()) {
                            if (taskEsitoJoeColeList[0].AQP_ImpiantoFiglio__c) {
                                //Nuovo Allaccio Figlio
                                c.ParentId = caseOriginarioList[0].Id;
                                //TODO c.AQP_Data_richiesta__c = taskEsitoJoeColeList[0].AQP_DATA_TICKET_ACS__c; capire se corretto
                            } else {
                                //Nuovo Allaccio
                                //*[START MOD RM 14/02/2024]  @Author:r.mauriello@almaviva.it @Description: Modifiche CR ESITO 15
                                c.ParentId = caseOriginarioList[0].Id;
                                c.AQP_Case_Nuovo_Allaccio__c = caseId;
                                c.AQP_Ticket_Esito_15__c = true;
                                //[START MOD RM 23/04/2024]  @Author:r.mauriello@almaviva.it @Description:Fix DataEsecuzioneAppuntamento
                                /*if (String.isNotBLank(taskEsitoJoeColeList[0].AQP_DATA_ESECUZIONE_APPUNTAMENTO__c)) {
                                    c.AQP_Data_richiesta__c = Date.newInstance(Integer.valueOf(taskEsitoJoeColeList[0].AQP_DATA_ESECUZIONE_APPUNTAMENTO__c.substring(0, 4)), Integer.valueOf(taskEsitoJoeColeList[0].AQP_DATA_ESECUZIONE_APPUNTAMENTO__c.substring(4, 6)), Integer.valueOf(taskEsitoJoeColeList[0].AQP_DATA_ESECUZIONE_APPUNTAMENTO__c.substring(6, 8)));
                                }*/
                                if (taskEsitoJoeColeList[0].AQP_DataEsecuzioneAppuntamento__c != null) {
                                    String dataEsecuzione = taskEsitoJoeColeList[0].AQP_DataEsecuzioneAppuntamento__c.replace('T', ' ');
                                    c.AQP_Data_richiesta__c = Datetime.valueOf(dataEsecuzione);
                                }
                            }
                        }

                        //*DML
                        List<Case> caseList = new List<Case>();
                        caseList.add(c);
                        insert caseList;
                        ritorno.stato = true;
                        ritorno.Messaggio = 'Creato Case Congiunto';

                        if (taskEsitoJoeColeList[0].AQP_ImpiantoFiglio__c) {
                            caseNA[0].ParentId = c.Id;
                            update caseNA[0];
                        }

                        String operazioneAsync = parametriRiclassificazione[5]; //PARAMETRO CHE INDICA SE FUTURE O NOFUTURE SYNC/ASYNC
                        if (operazioneAsync.equalsIgnoreCase('SYNC')) {
                            //* RICHIAMO IL MOTORE IN MANIERA SINCRONA
                            Map<String, Object> ipOptions = new Map<String, Object>();
                            Map<String, Object> ipInput = new Map<String, Object>();
                            ipInput.put('caseId', caseList[0].Id);
                            ipInput.put('FaseNuova', parametriRiclassificazione[3]);
                            ipInput.put('OperazioneNuova', parametriRiclassificazione[4]);
                            ipInput.put('CanaleIngresso', 'Compartimento Front Office');
                            System.debug('creaCase - AQP_Motore_CasePosizionato');
                            Map<String, Object> ipOutput = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService('AQP_Motore_CasePosizionato', ipInput, ipOptions);
                            return ritorno;
                        } else if (operazioneAsync.equalsIgnoreCase('ASYNC')) {
                            motoreCasePosizionatoFuture(caseList[0].Id, parametriRiclassificazione[3], parametriRiclassificazione[4]);
                            return ritorno;
                        } else {
                            ritorno.Messaggio = 'Non è stato configurato correttamente il tipo di operazione da eseguire: verificare i parametri SYNC/ASYNC a matrice';
                        }
                    }
                }
            } else {
                ritorno.Messaggio = 'Numero di parametri errati';
            }
        } else {
            ritorno.Messaggio = 'Configurazione parametri errata';
        }
        return ritorno;
    }

    //[START MOD RM 29/02/2024]  @Author:r.mauriello@almaviva.it @Description: Future spezza transazione
    @future(callout=true)
    public static void motoreCasePosizionatoFuture(String caseId, String fase, String operazione) {
        Map<String, Object> ipOptions = new Map<String, Object>();
        Map<String, Object> ipInput = new Map<String, Object>();
        ipInput.put('caseId', caseId);
        ipInput.put('FaseNuova', fase);
        ipInput.put('OperazioneNuova', operazione);
        ipInput.put('CanaleIngresso', 'Compartimento Front Office');
        System.debug('creaCase - AQP_Motore_CasePosizionato');

        Map<String, Object> ipOutput = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService('AQP_Motore_CasePosizionato', ipInput, ipOptions);
    }

    //[START MOD 06/11/2023] @Author:do.migliaccio@almaviva.it @Description: Azione Di invio comunicazione o creazione record Comunicazione
    public RitornoOper invioComunicazioneSMSPEC(Map<String, Object> input) {
        RitornoOper ritorno = new RitornoOper();
        Engine engInput = parseEngine(input);
        String caseId = engInput.ContextId;
        String parametri = engInput.parametri;

        List<Case> casesList = [SELECT Id, ContactId, AQP_Numero_Ricontatto__c, AQP_Email_Ricontatto__c, AQP_Tassonomia__c FROM Case WHERE Id = :caseId AND (AQP_Email_Ricontatto__c != '' OR AQP_Numero_Ricontatto__c != '') LIMIT 1];
        if (!casesList.isEmpty()) {
            Case caseToWork = casesList.get(0);
            Id tassonomiaCaseId = caseToWork.AQP_Tassonomia__c;

            //Essendo un'azione che può essere chiamata durante il processo, e non alla chiusura, si suppone che l'esito non sia compilato.
            List<AQP_Configurazione_Template_Email_SMS__c> configurazioniList = new List<AQP_Configurazione_Template_Email_SMS__c>();
            if (parametri != '' && parametri != '0') {
                configurazioniList = [SELECT AQP_Template_Name__c, AQP_Template_Name_SMS__c FROM AQP_Configurazione_Template_Email_SMS__c WHERE AQP_Tassonomia__c = :tassonomiaCaseId AND AQP_Durante_Processo__c = TRUE AND AQP_Template_Name__c = :parametri LIMIT 1];
            } else {
                configurazioniList = [SELECT AQP_Template_Name__c, AQP_Template_Name_SMS__c FROM AQP_Configurazione_Template_Email_SMS__c WHERE AQP_Tassonomia__c = :tassonomiaCaseId AND AQP_Durante_Processo__c = TRUE LIMIT 1];
            }
            if (!configurazioniList.isEmpty()) {
                AQP_Configurazione_Template_Email_SMS__c configurazione = configurazioniList.get(0);
                //List<EmailTemplate> emailTemplateList = [SELECT Id FROM EmailTemplate WHERE DeveloperName = :configurazione.AQP_Template_Name__c LIMIT 1];
                List<EmailTemplate> emailTemplateList = new List<EmailTemplate>();
                if (String.isNotBlank(caseToWork.AQP_Email_Ricontatto__c)) {
                    emailTemplateList = [SELECT Id FROM EmailTemplate WHERE DeveloperName = :configurazione.AQP_Template_Name__c LIMIT 1];
                } else if (String.isNotBlank(caseToWork.AQP_Numero_Ricontatto__c)) {
                    emailTemplateList = [SELECT Id FROM EmailTemplate WHERE DeveloperName = :configurazione.AQP_Template_Name_SMS__c LIMIT 1];
                }
                if (!emailTemplateList.isEmpty()) {
                    EmailTemplate et = emailTemplateList.get(0);
                    //Creo i parametri di ingresso per richiamare il metood che fa il merge dei campi all'email template.
                    List<String> listInputForMerge = new List<String>();
                    //Per ritornare una lista di valori al flow bisonga usare list<list<string>> quindi per riutilizzare il metodo ci adeguiamo.
                    List<List<String>> collectionOutput = new List<List<String>>();
                    //Popoliamo la lista di input con stringa: TemplateId##whoId##whatId
                    String whoId = (caseToWork.ContactId == null) ? '' : caseToWork.ContactId;
                    String idConcatenati = et.Id + '##' + whoId + '##' + caseId;
                    listInputForMerge.add(idConcatenati);
                    //collectionOutput = AQP_ComunicazioneChiusuraHelper.mergeTemplateFields(listInputForMerge);
                    //List<String> listaInputForFlow = collectionOutput.get(0); //Collection conterrà sempre una sola lista
                    List<AQP_Comunicazioni__c> comunicazioniList = new List<AQP_Comunicazioni__c>();
                    comunicazioniList = AQP_ComunicazioneChiusuraHelper.mergeTemplateFields(listInputForMerge);
                    if (!comunicazioniList.isEmpty()) {
                        ritorno.Stato = true;
                        ritorno.Messaggio = '';
                        //GESTIONE SMS ORA TRAMITE BATCH
                    } else {
                        ritorno.Stato = false;
                        ritorno.Messaggio = 'Compilazione Email Template non eseguita correttamente.';
                    }
                } else {
                    ritorno.Stato = false;
                    ritorno.Messaggio = 'Email Template PEC SMS non trovata.';
                }
            } else {
                ritorno.Stato = false;
                ritorno.Messaggio = 'Configurazione Template PEC SMS non trovata.';
            }
        } else {
            ritorno.Stato = false;
            ritorno.Messaggio = 'Case non trovato.';
        }
        return ritorno;
    }
    //[END MOD 06/11/2023] @Author:do.migliaccio@almaviva.it @Description: Azione Di invio comunicazione o creazione record Comunicazione

    //[START MOD RM 15/02/2024]  @Author:r.mauriello@almaviva.it @Description: AggiornaUbicazioneImpiantoFiglio
    public RitornoOper AggiornaUbicazioneImpiantoFiglio(Map<String, Object> input) {
        RitornoOper ritorno = new RitornoOper();
        Engine engInput = parseEngine(input);
        String caseId = engInput.ContextId;
        String parametri = engInput.parametri;

        // List<Case> caseList = [SELECT Id, ParentId FROM Case WHERE Id = :caseId];
        List<AQP_Ulteriori_Dettagli__c> ultDettagliCaseFiglio = [
            SELECT id, AQP_Case__r.ParentId, AQP_Case__r.AQP_Nuovo_Allaccio_Figlio__c
            FROM AQP_Ulteriori_Dettagli__c
            WHERE AQP_Case__c = :caseId
        ];

        if (!ultDettagliCaseFiglio.isEmpty()) {
            String ParentId = ultDettagliCaseFiglio[0].AQP_Case__r.ParentId;
            if (String.isNotBlank(ParentId)) {
                List<AQP_Ubicazione_Impianto__c> ubImpiantoCasePadreList = [
                    SELECT id, AQP_Ulteriori_Dettagli__r.AQP_Case__r.AQP_Service_Point__c, AQP_Ulteriori_Dettagli__r.AQP_Case__r.AQP_Service_Point__r.AQP_Longitudine__c, AQP_Ulteriori_Dettagli__r.AQP_Case__r.AQP_Service_Point__r.AQP_Latitiudine__c, AQP_Ulteriori_Dettagli__c, AQP_Tipo_Impianto__c, Impianto__c, AQP_Latitudine__c, AQP_Longitutine__c, AQP_Impianto_multiplo__c, AQP_Provincia__c, AQP_Localita__c, AQP_CAP__c, AQP_Via__c, Civico__c, Sotto_Civico__c, AQP_Via4__c, AQP_Premise__c, AQP_Info_Manto_Stradale__c, AQP_Quantita_Canne__c, AQP_Rastrelliera__c, AQP_Numero_Canne_Disponibili__c, AQP_Stradario__c, AQP_Indirizzo_Stradario_Ricercato__c, AQP_Indirizzo_Sit_Ricercato__c, AQP_Reparto__c, AQP_Localita_Abitato__c, AQP_Provincia_Reparto__c, AQP_Cap_Reparto__c, AQP_Appuntamento__c, AQP_Id_Ubicazione__c, AQP_Data_Attivazione_Allacciamento__c, AQP_Cod_Ubic_App_Fogna__c, AQP_cod_ubicazione_apparecchiatura_SAP__c
                    FROM AQP_Ubicazione_Impianto__c
                    WHERE AQP_Ulteriori_Dettagli__r.AQP_Case__c = :ParentId AND (AQP_Tipo_Impianto__c = :'Idrico' OR AQP_Tipo_Impianto__c = :'Integrato')
                ];

                if (!ubImpiantoCasePadreList.isEmpty()) {
                    List<AQP_Ubicazione_Impianto__c> ubImpiantoList = [
                        SELECT id, AQP_Ulteriori_Dettagli__r.AQP_Case__r.AQP_Service_Point__c, AQP_Ulteriori_Dettagli__r.AQP_Case__r.AQP_Service_Point__r.AQP_Longitudine__c, AQP_Ulteriori_Dettagli__r.AQP_Case__r.AQP_Service_Point__r.AQP_Latitiudine__c, AQP_Ulteriori_Dettagli__c, AQP_Tipo_Impianto__c, Impianto__c, AQP_Latitudine__c, AQP_Longitutine__c, AQP_Impianto_multiplo__c, AQP_Provincia__c, AQP_Localita__c, AQP_CAP__c, AQP_Via__c, Civico__c, Sotto_Civico__c, AQP_Via4__c, AQP_Premise__c, AQP_Info_Manto_Stradale__c, AQP_Quantita_Canne__c, AQP_Rastrelliera__c, AQP_Numero_Canne_Disponibili__c, AQP_Stradario__c, AQP_Indirizzo_Stradario_Ricercato__c, AQP_Indirizzo_Sit_Ricercato__c, AQP_Reparto__c, AQP_Localita_Abitato__c, AQP_Provincia_Reparto__c, AQP_Cap_Reparto__c, AQP_Appuntamento__c, AQP_Id_Ubicazione__c, AQP_Data_Attivazione_Allacciamento__c, AQP_Cod_Ubic_App_Fogna__c, AQP_cod_ubicazione_apparecchiatura_SAP__c
                        FROM AQP_Ubicazione_Impianto__c
                        WHERE AQP_Ulteriori_Dettagli__r.AQP_Case__c = :caseId AND (AQP_Tipo_Impianto__c = :'Idrico' OR AQP_Tipo_Impianto__c = :'Integrato')
                    ];

                    AQP_Ubicazione_Impianto__c ubAggiornato = new AQP_Ubicazione_Impianto__c();
                    ubAggiornato = ubImpiantoCasePadreList[0].clone(); //Clono i dati da ubicazione impianto padre

                    //Prendo le informazioni di lat e long dall'impianto sul case padre
                    if (ubImpiantoCasePadreList[0].AQP_Ulteriori_Dettagli__r.AQP_Case__r.AQP_Service_Point__c != null && ubImpiantoCasePadreList[0].AQP_Ulteriori_Dettagli__r.AQP_Case__r.AQP_Service_Point__r.AQP_Longitudine__c != null && ubImpiantoCasePadreList[0].AQP_Ulteriori_Dettagli__r.AQP_Case__r.AQP_Service_Point__r.AQP_Latitiudine__c != null) {
                        ubAggiornato.AQP_Latitudine__c = ubImpiantoCasePadreList[0].AQP_Ulteriori_Dettagli__r.AQP_Case__r.AQP_Service_Point__r.AQP_Latitiudine__c;
                        ubAggiornato.AQP_Longitutine__c = ubImpiantoCasePadreList[0].AQP_Ulteriori_Dettagli__r.AQP_Case__r.AQP_Service_Point__r.AQP_Longitudine__c;
                    }
                    ubAggiornato.AQP_Ulteriori_Dettagli__c = ultDettagliCaseFiglio[0].Id;
                    if (!ubImpiantoList.isEmpty()) {
                        ubAggiornato.Id = ubImpiantoList[0].Id;
                    }

                    upsert ubAggiornato;

                    //Leghiamo un service point figlio libero al case e lo settiamo in stato nuovo allaccio figlio in corso
                    List<vlocity_cmt__ServicePoint__c> impiantiFigliList = [
                        SELECT id, AQP_Stato__c
                        FROM vlocity_cmt__ServicePoint__c
                        WHERE AQP_Impianto_Padre__c = :ubImpiantoCasePadreList[0].AQP_Ulteriori_Dettagli__r.AQP_Case__r.AQP_Service_Point__c AND AQP_Stato__c = :AQP_Constants.IMPIANTO_STATO_LIBERO
                    ];

                    if (!impiantiFigliList.isEmpty()) {
                        impiantiFigliList[0].AQP_Stato__c = AQP_Constants.IMPIANTO_STATO_NUOVO_ALLACCIO_FIGLIO_IN_CORSO;
                        update impiantiFigliList;

                        Case c = new Case();
                        c.Id = caseId;
                        c.AQP_Service_Point__c = impiantiFigliList[0].Id;
                        c.AQP_Nuovo_Allaccio_Figlio__c = true;
                        update c;

                        ritorno.Stato = true;
                        return ritorno;
                    } else {
                        //* NON CI SONO IMPIANTI FIGLI LIBERI CHE FARE? --> DEFAULT
                        ritorno.Stato = false;
                        return ritorno;
                    }
                }

                ritorno.Stato = true;
                return ritorno;
            }
        }
        ritorno.Stato = false;
        return ritorno;
    }

    //[START MOD RM 15/02/2024]  @Author:r.mauriello@almaviva.it @Description: AssociaImpianto Figlio e catena tecnica allo step 5
    public RitornoOper AssociaImpiantoFiglio(Map<String, Object> input) {
        RitornoOper ritorno = new RitornoOper();
        Engine engInput = parseEngine(input);
        String caseId = engInput.ContextId;
        String parametri = engInput.parametri;

        List<Case> caseList = [SELECT Id, ParentId, Parent.AQP_Service_Point__c FROM Case WHERE Id = :caseId];

        if (!caseList.isEmpty() && caseList[0].ParentId != null && caseList[0].Parent.AQP_Service_Point__c != null) {
            //Leghiamo un service point figlio libero al case e lo settiamo in stato nuovo allaccio figlio in corso
            List<vlocity_cmt__ServicePoint__c> impiantiFigliList = [
                SELECT id, AQP_Stato__c
                FROM vlocity_cmt__ServicePoint__c
                WHERE AQP_Impianto_Padre__c = :caseList[0].Parent.AQP_Service_Point__c AND AQP_Stato__c = :AQP_Constants.IMPIANTO_STATO_LIBERO
            ];

            if (!impiantiFigliList.isEmpty()) {
                impiantiFigliList[0].AQP_Stato__c = AQP_Constants.IMPIANTO_STATO_NUOVO_ALLACCIO_FIGLIO_IN_CORSO;
                update impiantiFigliList;

                Case c = new Case();
                c.Id = caseId;
                c.AQP_Service_Point__c = impiantiFigliList[0].Id;
                c.AQP_Nuovo_Allaccio_Figlio__c = true;
                update c;

                ritorno.Stato = true;
                return ritorno;
            } else {
                Case c = new Case();
                c.Id = caseId;
                c.AQP_Impianto_Padre__c = caseList[0].Parent.AQP_Service_Point__c;
                update c;
                ritorno.Stato = false;
                return ritorno;
            }
        }

        ritorno.Stato = false;
        return ritorno;
    }
    //[END MOD RM 19/02/2024] @Author:r.mauriello@almaviva.it @Description:

    //[START MOD RM 18/03/2024]  @Author:r.mauriello@almaviva.it @Description:Invio Comunicazioni Figli Migrati
    public RitornoOper InviaComunicazioneFiglio(Map<String, Object> input) {
        RitornoOper ritorno = new RitornoOper();
        Engine engInput = parseEngine(input);
        String caseId = engInput.ContextId;
        String parametri = engInput.parametri;

        List<Case> caseList = [SELECT Id, AQP_Ticket_Id__c, AQP_Abitato__c, AQP_Abitato__r.AQP_Provincia__c FROM Case WHERE Id = :caseId];

        List<Case> figliMigratiCaseList = [
            SELECT Id, CaseNumber, AQP_Ticket_Id__c
            FROM Case
            WHERE AQP_Migrato__c = TRUE AND AQP_Processo__c = 'NuovoAllaccioMigrato' AND Status != :AQP_Constants.CASE_STATO_CHIUSO AND AQP_Nuovo_Allaccio_Figlio__c = TRUE AND ParentId = :caseId
        ];

        if (!figliMigratiCaseList.isEmpty() && !caseList.isEmpty() && caseList[0].AQP_Abitato__c != null && String.isNotBlank(caseList[0].AQP_Abitato__r.AQP_Provincia__c)) {
            //INVIO EMAIL AGLI AMMINISTRATIVI
            //Recupero il metadata email amministrativi
            List<Email_Amministrativi_Per_Abitato__mdt> emailSetting = [SELECT Id, DeveloperName, Indirizzi_Email__c, Oggetto_Email__c, Corpo_Email__c, Indirizzo_Copia_Conoscenza__c FROM Email_Amministrativi_Per_Abitato__mdt WHERE DeveloperName LIKE :caseList[0].AQP_Abitato__r.AQP_Provincia__c];

            if (!emailSetting.isEmpty()) {
                Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                List<Messaging.SingleEmailMessage> emailList = new List<Messaging.SingleEmailMessage>();
                String caseMigratiDaLavorare = ' ';
                String ticketPadre = caseList[0].AQP_Ticket_Id__c != null ? caseList[0].AQP_Ticket_Id__c : '';
                for (Case c : figliMigratiCaseList) {
                    caseMigratiDaLavorare = caseMigratiDaLavorare + c.AQP_Ticket_Id__c + ' , ';
                }
                //Subject Email
                String oggettoMail = emailSetting[0].Oggetto_Email__c != null ? emailSetting[0].Oggetto_Email__c : 'Ticket di nuovo allaccio padre {%%ticketPadre%%} completato';
                oggettoMail = oggettoMail.replace('{%%ticketPadre%%}', ticketPadre);
                email.setSubject(oggettoMail);
                //Body Email
                String corpoMail = emailSetting[0].Corpo_Email__c != null ? emailSetting[0].Corpo_Email__c : 'Il ticket di nuovo allaccio padre {%%ticketPadre%%} è stato chiuso con successo.I ticket {%%caseMigratiDaLavorare%%} possono ora essere lavorati.';
                corpoMail = corpoMail.replace('{%%ticketPadre%%}', ticketPadre);
                corpoMail = corpoMail.replace('{%%caseMigratiDaLavorare%%}', caseMigratiDaLavorare);

                email.setPlainTextBody(corpoMail);
                email.setHtmlBody(corpoMail);

                //Indirizzi email
                List<String> addressesTo = new List<String>();
                if (emailSetting[0].Indirizzi_Email__c != null) {
                    addressesTo = emailSetting[0].Indirizzi_Email__c.split(';');
                    email.setToAddresses(addressesTo);

                    if (emailSetting[0].Indirizzo_Copia_Conoscenza__c != null) {
                        List<String> addressesCc = new List<String>();
                        addressesCc = emailSetting[0].Indirizzo_Copia_Conoscenza__c.split(';');
                        email.setCcAddresses(addressesTo);
                    }

                    emailList.add(email);
                    if (!Test.isRunningTest()) {
                        Messaging.sendEmail(emailList, true);
                    }
                } else {
                    ritorno.Stato = false;
                    return ritorno;
                }
            }
        }

        ritorno.Stato = true;
        return ritorno;
    }

    public class RitornoOper {
        public String StatoCase;
        public Boolean Stato;
        public Id MotivoAttesa;
        public String Messaggio;
        public String valore;
    }

    public class AsyncChiamaIntegrazioneClass implements Schedulable {
        public string caseId { get; set; }
        public AsyncChiamaIntegrazioneClass(string casoId) {
            this.caseId = casoId;
        }
        public void execute(SchedulableContext SC) {
            Map<String, Object> ipOptions = new Map<String, Object>();
            Map<String, Object> ipInput = new Map<String, Object>();
            ipInput.put('caseId', caseId);
            Map<String, Object> ipOutput = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService('AQP_Motore_Operazione', ipInput, ipOptions);
        }
    }

    /* START MOD 21/03/2024 Author:a.musto@almaviva.it BG-000681*/
    public RitornoOper AvanzaMotore(Map<String, Object> input) {
        RitornoOper ritorno = new RitornoOper();
        ritorno.Stato = true;
        return ritorno;
    }
    /* END MOD 21/03/2024 Author:a.musto@almaviva.it BG-000681*/

    public RitornoOper popolaLettera(Map<String, Object> input) {
        RitornoOper ritorno = new RitornoOper();
        Engine engInput = parseEngine(input);
        String caseId = engInput.ContextId;
        String parametri = engInput.parametri;
        Case c = [SELECT id, AQP_Data_richiesta__c, AQP_Categoria_Tariffa__c, AQP_tipoconsumo__c, AQP_Contract__c, AQP_MCubi__c FROM Case WHERE id = :caseId LIMIT 1];
        Contract ctr = [SELECT id, AQP_Operando_AQ_CONSANN__c FROM Contract WHERE Id = :c.AQP_Contract__c];
        AQP_Verbale_Verifica_Contatore__c verb = [SELECT id, AQP_Altro__c, AQP_Motivazioni_non_eseguita_verifica__c, AQP_Esito_Intervento_Inloco__c, AQP_Lettura_Mcubi__c, AQP_Tipo_Intervento_Verbale__c, AQP_Importo_da_addebitare__c, AQP_cliente_Presente_Bancoprova__c, AQP_Funzionamento_Contatore__c, AQP_Data_Eseguita_Verifica__c, AQP_Ricalcolo_Consumi_Dal__c, AQP_Ricalcolo_Consumi_Al__c FROM AQP_Verbale_Verifica_Contatore__c WHERE AQP_Case__c = :c.Id AND AQP_Stato__c = 'Aperto' LIMIT 1];
        String risultato = '';
        if (parametri == 'docLettereRegolariF') {
            String tipoIntervento = verb.AQP_Tipo_Intervento_Verbale__c;
            DateTime dataRichiesta = c.AQP_Data_richiesta__c;

            if (tipoIntervento == '0') {    risultato = risultato + 'con riferimento all’oggetto ed alla Sua richiesta del ' + dataRichiesta.format('dd-MM-yyyy');
            } else if (tipoIntervento == '1') {            risultato = risultato + 'facendo seguito alla comunicazione del ' + dataRichiesta.format('dd-MM-yyyy') + ' e con riferimento all’oggetto';
            } else {          risultato = risultato + '';         }
            risultato = risultato + ', ';
            String clientePresente = verb.AQP_cliente_Presente_Bancoprova__c;
            DateTime dataVerifica = verb.AQP_Data_Eseguita_Verifica__c;

            if (clientePresente == '0') {           risultato = risultato + 'abbiamo provveduto in Sua presenza ad eseguire la verifica del misuratore in data ' + dataVerifica?.format('dd-MM-yyyy') + '.';
            } else if (clientePresente == '1') {              risultato = risultato + 'abbiamo provveduto in Sua assenza ad eseguire la verifica del misuratore in data ' + dataVerifica?.format('dd-MM-yyyy') + '.';
            } else {                risultato = risultato + '';            }
            risultato = risultato + '\nIl misuratore è risultato di regolare funzionamento, come si evince dal Verbale di verifica allegato alla presente.  \n';
            Decimal importoAddebitare = verb.AQP_Importo_da_addebitare__c;
            if (tipoIntervento == '0') {                risultato = risultato + 'Il relativo addebito, pari a ' + String.valueOf(importoAddebitare) + ' euro, iva inclusa, come indicato negli Allegati del Regolamento del Servizio Idrico Integrato in base al calibro del misuratore e dagli aggiornamenti tariffari successivi, sarà incluso nella prossima fattura.';
            } else if (tipoIntervento == '1') {                risultato = risultato + 'Le comunichiamo che ai sensi dell’art. 28 comma 6 del Regolamento del Servizio Idrico Integrato le spese di verifica sono a carico AQP.';
            } else {                risultato = risultato + '.';            }
        } else if (parametri == 'docLettereNonRegolariF') {
            String tipoIntervento = verb.AQP_Tipo_Intervento_Verbale__c;
            DateTime dataRichiesta = c.AQP_Data_richiesta__c;
            if (tipoIntervento == '0') {                risultato = risultato + 'con riferimento all’oggetto ed alla Sua richiesta del ' + dataRichiesta.format('dd-MM-yyyy');
            } else if (tipoIntervento == '1') {                risultato = risultato + 'facendo seguito alla comunicazione del ' + dataRichiesta.format('dd-MM-yyyy') + ' e con riferimento all’oggetto';
            } else {                risultato = risultato + '';            }
            risultato = risultato + ', ';
            String funzionamentoContatore = verb.AQP_Funzionamento_Contatore__c;
            String clientePresente = verb.AQP_cliente_Presente_Bancoprova__c;
            DateTime dataVerifica = verb.AQP_Data_Eseguita_Verifica__c;
            if (funzionamentoContatore == '1') {
                if (clientePresente == '0') {
                    risultato = risultato + 'Il misuratore è risultato di funzionamento non regolare a seguito della verifica eseguita in Sua presenza presso il laboratorio in data ' + dataVerifica?.format('dd-MM-yyyy') + ', vedi verbale allegato.';
                } else if (clientePresente == '1') {
                    risultato = risultato + 'Il misuratore è risultato di funzionamento non regolare a seguito della verifica eseguita in Sua assenza presso il laboratorio in data ' + dataVerifica?.format('dd-MM-yyyy') + ', vedi verbale allegato.';
                } else {
                    risultato = risultato + 'Il misuratore è risultato di funzionamento non regolare a seguito della verifica eseguita in Sua assenza/presenza presso il laboratorio in data ' + dataVerifica?.format('dd-MM-yyyy') + ', vedi verbale allegato.';
                }
            } else {
                risultato = risultato + '';
            }
            DateTime dataRicalcolo = verb.AQP_Ricalcolo_Consumi_Dal__c;
            String dataFormattata = dataRicalcolo != null ? dataRicalcolo.format('dd-MM-yyyy') : '';
            DateTime dataRicalcoloAl = verb.AQP_Ricalcolo_Consumi_Al__c;
            String dataFormattata2 = (dataRicalcoloAl != null) ? dataRicalcoloAl.format('dd-MM-yyyy') : '';

            risultato = risultato + '\nPertanto, per il periodo dal ' + dataFormattata + ' al ' + dataFormattata2 + ' abbiamo provveduto alla ricostruzione dei consumi non correttamente misurati, in base a quanto previsto da ARERA (Autorità di Regolazione per Energia Reti e Ambiente) e dalla Carta del Servizio Idrico Integrato in vigore, adottando come consumo di riferimento il consumo medio annuo (Ca) ';
            String tipoConsumo = c.AQP_tipoconsumo__c;
            String categoriaTariffa = c.AQP_Categoria_Tariffa__c;
            Decimal consumoAnnuale = Decimal.valueOf(ctr.AQP_Operando_AQ_CONSANN__c);
            Integer consumoMCubi = Math.round(consumoAnnuale);                Integer consumoLitriGiorno = Math.round((consumoAnnuale / 365) * 1000);
            String letturaMcubi = verb.AQP_Lettura_Mcubi__c != null ? String.valueOf((Integer)Math.round(verb.AQP_Lettura_Mcubi__c)) : '';
            if (tipoConsumo == '1') {                    risultato = risultato + 'calcolato per l’anno corrente pari a metri cubi ' + consumoMCubi + ' ovvero ' + consumoLitriGiorno + ' litri/giorno';
            } else if (tipoConsumo == '0') {
                if (categoriaTariffa == 'APD2_NR') {
                    risultato = risultato + 'della tipologia d’utenza di appartenenza (uso domestico) pari a metri cubi ' + consumoMCubi + ' ovvero ' + consumoLitriGiorno + ' litri/giorno per modulo contrattuale';
                } else {
                    risultato = risultato + 'della tipologia d’utenza di appartenenza (uso domestico) pari a metri cubi ' + consumoMCubi + ' ovvero ' + consumoLitriGiorno + ' litri/giorno per ogni componente del nucleo familiare';
                }
            } else if (tipoConsumo == '2') {                risultato = risultato + 'della tipologia d’utenza di appartenenza (uso COMMERCIALE) pari a metri cubi ' + consumoMCubi + ' ovvero ' + consumoLitriGiorno + ' litri/giorno per ogni modulo contrattuale';
            } else {                risultato = risultato + '';            }
            risultato = risultato + ' Ciò ha determinato il riposizionamento della lettura di sostituzione del contatore da ' + c.AQP_MCubi__c + ' metri cubi a ' + letturaMcubi + ' metri cubi.\n';
            risultato = risultato + 'Gli importi calcolati sulla base della ricostruzione effettuata saranno considerati nella prossima fattura utile.';
        } else if (parametri == 'docLettereAnomalieInLoco') {
            String tipoIntervento = verb.AQP_Tipo_Intervento_Verbale__c;
            DateTime dataRichiesta = c.AQP_Data_richiesta__c;
            if (tipoIntervento == '0') {                risultato = risultato + 'con riferimento all’oggetto ed alla Sua richiesta del ' + dataRichiesta.format('dd-MM-yyyy');
            } else if (tipoIntervento == '1') {            risultato = risultato + 'facendo seguito alla comunicazione del ' + dataRichiesta.format('dd-MM-yyyy') + ' e con riferimento all’oggetto';
            } else {                risultato = risultato + '';            }
            risultato = risultato + ', non è stato possibile effettuare la verifica del misuratore presso il Banco Prova ';

            String esitoIntervento = verb.AQP_Esito_Intervento_Inloco__c;
            if (esitoIntervento == '1') {                risultato += ' perchè in fase di sostituzione il misuratore è risultato fermo';
            } else if (esitoIntervento == '3') {                risultato += ' perchè in fase di sostituzione è stato riscontrato il sigillo testa a vite/testata rotto';            }
            // Dichiarazione delle variabili
            Date ricalcoloConsumiDal = verb.AQP_Ricalcolo_Consumi_Dal__c;
            String ricalcoloConsumiDalStr = ricalcoloConsumiDal != null ? ricalcoloConsumiDal.format() : '';
            Date ricalcoloConsumiAl = verb.AQP_Ricalcolo_Consumi_Al__c;
            String ricalcoloConsumiAlStr = ricalcoloConsumiAl != null ? ricalcoloConsumiAl.format() : '';
            // Dichiarazione delle variabili
            String tipoConsumo = c.AQP_tipoconsumo__c;
            String categoriaTariffa = c.AQP_Categoria_Tariffa__c;
            Decimal consumoAnnuale = 0;
            String consumoAnnualeStr = ctr.AQP_Operando_AQ_CONSANN__c;
            String letturaMcubi = verb.AQP_Lettura_Mcubi__c != null ? String.valueOf((Integer)Math.round(verb.AQP_Lettura_Mcubi__c)) : '';
            if (String.isNotBlank(consumoAnnualeStr)) {
                try {
                    consumoAnnuale = Decimal.valueOf(consumoAnnualeStr);
                } catch (Exception e) {
                    System.debug('Errore nella conversione del consumo annuale: ' + e.getMessage());
                }
            }
            String fraseTipoConsumo = '';

            // Logica per determinare la frase del tipo di consumo
            if (tipoConsumo == '1') {
                fraseTipoConsumo = 'calcolato per l’anno corrente pari a metri cubi ' + Math.round(consumoAnnuale) + ' ovvero ' + Math.round((consumoAnnuale / 365) * 1000) + ' litri/giorno';
            } else if (tipoConsumo == '0') {
                if (categoriaTariffa == 'APD2_NR') {
                    fraseTipoConsumo = 'della tipologia d’utenza di appartenenza (uso domestico) pari a metri cubi ' + Math.round(consumoAnnuale) + ' ovvero ' + Math.round((consumoAnnuale / 365) * 1000) + ' litri/giorno per modulo contrattuale';
                } else {
                    fraseTipoConsumo = 'della tipologia d’utenza di appartenenza (uso domestico) pari a metri cubi ' + Math.round(consumoAnnuale) + ' ovvero ' + Math.round((consumoAnnuale / 365) * 1000) + ' litri/giorno per ogni componente del nucleo familiare';
                }
            } else if (tipoConsumo == '2') {
                fraseTipoConsumo = 'della tipologia d’utenza di appartenenza (uso COMMERCIALE) pari a metri cubi ' + Math.round(consumoAnnuale) + ' ovvero ' + Math.round((consumoAnnuale / 365) * 1000) + ' litri/giorno per ogni modulo contrattuale';
            }

            // Costruzione del testo
            risultato += '\nPertanto, al fine di procedere ad un corretto addebito di quanto di Sua pertinenza, ' + 'si comunica che il contatore verrà considerato di non regolare funzionamento ai sensi del vigente regolamento. ' + 'Di conseguenza, per il periodo dal ' + ricalcoloConsumiDalStr + ' al ' + ricalcoloConsumiAlStr + ' abbiamo provveduto alla ricostruzione dei consumi non correttamente misurati, in base a quanto previsto da ' + 'ARERA (Autorità di Regolazione per Energia Reti e Ambiente) e dalla Carta del Servizio Idrico Integrato in vigore, ' + 'adottando come consumo di riferimento il consumo medio annuo (Ca) ' + fraseTipoConsumo + '.';
            
            risultato = risultato + ' Ciò ha determinato il riposizionamento della lettura di sostituzione del contatore da ' + c.AQP_MCubi__c + ' metri cubi a ' + letturaMcubi + ' metri cubi.\n';
            risultato = risultato + 'Gli importi calcolati sulla base della ricostruzione effettuata saranno considerati nella prossima fattura.';
        } else if (parametri == 'docLettereAnomialieBancoProva') {
            String tipoIntervento = verb.AQP_Tipo_Intervento_Verbale__c;
            DateTime dataRichiesta = c.AQP_Data_richiesta__c;
            String dataEseguitaVerifica = verb.AQP_Data_Eseguita_Verifica__c != null ? verb.AQP_Data_Eseguita_Verifica__c.format('dd-MM-yyyy') : '';
            String motivazioniNonEseguitaVerifica = '';
            String tipoConsumo = '';
            String fraseTipoConsumo = '';
            Date ricalcoloConsumiDal = verb.AQP_Ricalcolo_Consumi_Dal__c;
            String ricalcoloConsumiDalStr = ricalcoloConsumiDal != null ? ricalcoloConsumiDal.format() : '';
            Date ricalcoloConsumiAl = verb.AQP_Ricalcolo_Consumi_Al__c;
            String ricalcoloConsumiAlStr = ricalcoloConsumiAl != null ? ricalcoloConsumiAl.format() : '';
            String letturaMcubi = verb.AQP_Lettura_Mcubi__c != null ? String.valueOf((Integer)Math.round(verb.AQP_Lettura_Mcubi__c)) : '';
            if (tipoIntervento == '0') {                risultato = risultato + 'con riferimento all’oggetto ed alla Sua richiesta del ' + dataRichiesta.format('dd-MM-yyyy');
            } else if (tipoIntervento == '1') {                risultato = risultato + 'facendo seguito alla comunicazione del ' + dataRichiesta.format('dd-MM-yyyy') + ' e con riferimento all’oggetto';
            } else {                risultato = risultato + '';            }

            // Logica per la motivazione della verifica non eseguita
            if (verb.AQP_Motivazioni_non_eseguita_verifica__c == '0') {                motivazioniNonEseguitaVerifica = 'il misuratore è risultato fermo';
            } else if (verb.AQP_Motivazioni_non_eseguita_verifica__c == '1') {                motivazioniNonEseguitaVerifica = 'perchè il misuratore è risultato privo dell’indice dei litri';
            } else if (verb.AQP_Motivazioni_non_eseguita_verifica__c == '3') {                motivazioniNonEseguitaVerifica = 'perchè il sigillo di fabbrica è risultato rotto';
            } else if (verb.AQP_Motivazioni_non_eseguita_verifica__c == '2') {                motivazioniNonEseguitaVerifica = 'perchè il sigillo di fabbrica è risultato mancante';
            } else if (verb.AQP_Altro__c != null) {                motivazioniNonEseguitaVerifica = verb.AQP_Altro__c;
            }

            // Logica per il tipo di consumo
                Double operandoConsumi = Double.valueOf(ctr.AQP_Operando_AQ_CONSANN__c);
            if (c.AQP_tipoconsumo__c == '1') {                   tipoConsumo = 'calcolato per l’anno corrente pari a metri cubi ' + String.valueOf(Math.round(operandoConsumi)) + ' ovvero ' + String.valueOf(Math.round(((operandoConsumi / 365) * 1000))) + ' litri/giorno';
            } else if (c.AQP_tipoconsumo__c == '0') {
                if (c.AQP_Categoria_Tariffa__c == 'APD2_NR') {
                    tipoConsumo = 'della tipologia d’utenza di appartenenza (uso domestico) pari a metri cubi ' + String.valueOf(Math.round(operandoConsumi)) + ' ovvero ' + String.valueOf(Math.round(((operandoConsumi / 365) * 1000))) + ' litri/giorno per modulo contrattuale';
                } else {
                    tipoConsumo = 'della tipologia d’utenza di appartenenza (uso domestico) pari a metri cubi ' + String.valueOf(Math.round(operandoConsumi)) + ' ovvero ' + String.valueOf(Math.round(((operandoConsumi / 365) * 1000))) + ' litri/giorno per ogni componente del nucleo familiare';
                }
            } else if (c.AQP_tipoconsumo__c == '2') {
                tipoConsumo = 'della tipologia d’utenza di appartenenza (uso COMMERCIALE) pari a metri cubi ' + String.valueOf(Math.round(operandoConsumi)) + ' ovvero ' + String.valueOf(Math.round(((operandoConsumi / 365) * 1000))) + ' litri/giorno per ogni modulo contrattuale';
            }

            // Costruzione del risultato finale
            risultato += 'non è stato possibile effettuare la verifica del misuratore presso il Banco Prova in data ' + dataEseguitaVerifica + ' ' + motivazioniNonEseguitaVerifica + ', come si evince dal Verbale di verifica allegato alla presente.\n' + 'Pertanto, al fine di procedere ad un corretto addebito di quanto di Sua pertinenza, si comunica che il contatore verrà considerato di non regolare funzionamento ai sensi del vigente regolamento. \n' + 'Di conseguenza, per il periodo dal ' + ricalcoloConsumiDalStr + ' al ' + ricalcoloConsumiAlStr + ' abbiamo provveduto alla ricostruzione dei consumi non correttamente misurati, in base a quanto previsto da ARERA (Autorità di Regolazione per Energia Reti e Ambiente) e dalla Carta del Servizio Idrico Integrato in vigore, ' + 'adottando come consumo di riferimento il consumo medio annuo (Ca) ' + tipoConsumo + '.';
            
            risultato = risultato + ' Ciò ha determinato il riposizionamento della lettura di sostituzione del contatore da ' + c.AQP_MCubi__c + ' metri cubi a ' + letturaMcubi + ' metri cubi.\n';
            risultato = risultato + 'Gli importi calcolati sulla base della ricostruzione effettuata saranno considerati nella prossima fattura utile.';
        }
        c.AQP_Testo_Lettera__c = risultato;
        c.AQP_Template_Dinamico__c = parametri;
        update c;
        ritorno.Stato = true;
        return ritorno;
    }
    public RitornoOper aggiornaCampo(Map<String, Object> input) {
        System.debug('AQP_ApexEngineCallable.aggiornaValoreField - INIT');
        RitornoOper ritorno = new RitornoOper();

        // Parsing dell'input
        Engine engInput = parseEngine(input);
        Id sobjectId = engInput.ContextId;
        List<String> parametriList = engInput.Parametri != null ? engInput.Parametri.split('#') : null;

        if (parametriList == null || parametriList.size() != 2) {
            ritorno.Stato = false;
            ritorno.Messaggio = 'Parametri non trovati';
            return ritorno;
        }

        String field = parametriList[0];
        String valore = parametriList[1];

        try {
            Schema.SObjectType sObjectType = sobjectId.getSObjectType();
            String objectName = sObjectType.getDescribe().getName();
            System.debug('Oggetto: ' + objectName);

            String queryString = 'SELECT Id, ' + field + ' FROM ' + objectName + ' WHERE Id = :sobjectId';
            System.debug('Query: ' + queryString);

            List<SObject> sobjectList = Database.query(queryString);

            if (sobjectList.isEmpty()) {
                /*AQP_ErrorLogUtility.createErrorLogForCase('AQP_ApexEngineCallable', 'generaDocumento', '', 'case non trovato - VERBALE ULTIMAZIONE LAVORI ALLACCIO IDRICO SEMPLICE non generato', 'Errore generaDocumento', caseId, 'AQP_Log_RT');*/
                ritorno.Stato = false;
                ritorno.Messaggio = 'Case non trovato';
                return ritorno;
            }

            Schema.DescribeFieldResult fieldDescribe = sObjectType.getDescribe().fields.getMap().get(field).getDescribe();
            Schema.DisplayType fieldType = fieldDescribe.getType();

            SObject record = sobjectList[0];
            if (String.isNotEmpty(valore)) {
                switch on valore.toLowerCase() {
                    when 'true' {
                        if (fieldType == Schema.DisplayType.Boolean) {
                            record.put(field, true);
                        } else {
                            throw new IllegalArgumentException('Il campo ' + field + ' non è di tipo Boolean.');
                        }
                    }
                    when 'false' {
                        if (fieldType == Schema.DisplayType.Boolean) {
                            record.put(field, false);
                        } else {
                            throw new IllegalArgumentException('Il campo ' + field + ' non è di tipo Boolean.');
                        }
                    }
                    when 'today' {
                        if (fieldType == Schema.DisplayType.Date) {
                            record.put(field, System.today());
                        } else {
                            throw new IllegalArgumentException('Il campo ' + field + ' non è di tipo Date.');
                        }
                    }
                    when 'now' {
                        if (fieldType == Schema.DisplayType.DateTime) {
                            record.put(field, System.now());
                        } else {
                            throw new IllegalArgumentException('Il campo ' + field + ' non è di tipo DateTime.');
                        }
                    }
                    when else {
                        // Assegna il valore direttamente per altri tipi
                        if (fieldType == Schema.DisplayType.String || fieldType == Schema.DisplayType.TEXTAREA || fieldType == Schema.DisplayType.PICKLIST) {
                            record.put(field, valore);
                        } else {
                            throw new IllegalArgumentException('Il tipo di valore non è compatibile con il campo.');
                        }
                    }
                }
            }

            // Aggiorno il record
            record.put('AQP_SkipTrigger__c', true);
            update record;
            ritorno.Stato = true;
            return ritorno;
        } catch (Exception e) {
            System.debug('Errore: ' + e.getMessage());
            /*AQP_ErrorLogUtility.createErrorLogForCase('AQP_ApexEngineCallable', 'generaDocumento', '', 'case non trovato - VERBALE ULTIMAZIONE LAVORI ALLACCIO IDRICO SEMPLICE non generato', 'Errore generaDocumento', caseId, 'AQP_Log_RT');*/
            ritorno.Stato = false;
            ritorno.Messaggio = 'Errore durante l\'aggiornamento del campo: ' + e.getMessage();
            return ritorno;
        }
    }

    /* [START MOD] 26/02/2025 Author:f.citro@almaviva.it - Azione aggiorna campo*/
    public RitornoOper archiviazioneARCO(Map<String, Object> input) {
        System.debug('AQP_ApexEngineCallable.archiviazioneARCO - INIT');
        RitornoOper ritorno = new RitornoOper();
        Engine engInput = parseEngine(input);
        Id sobjectId = engInput.ContextId;

        try {
            List<AQP_Allegato_Arco__c> allegatiArco = [
                SELECT Id, AQP_Stato_Invio_ARCO__c
                FROM AQP_Allegato_Arco__c
                WHERE AQP_Case__c = :sobjectId
            ];

            if (!allegatiArco.isEmpty()) {
                for (AQP_Allegato_Arco__c allegato : allegatiArco) {
                    allegato.AQP_Stato_Invio_ARCO__c = 'Da Inviare';
                }
                update allegatiArco;
            }
            ritorno.Stato = true;
            return ritorno;
        } catch (Exception e) {
            System.debug('Errore: ' + e.getMessage());
            /*AQP_ErrorLogUtility.createErrorLogForCase('AQP_ApexEngineCallable', 'generaDocumento', '', 'case non trovato - VERBALE ULTIMAZIONE LAVORI ALLACCIO IDRICO SEMPLICE non generato', 'Errore generaDocumento', caseId, 'AQP_Log_RT');*/
            ritorno.Stato = false;
            ritorno.Messaggio = 'Errore durante l\'aggiornamento degli allegati: ' + e.getMessage();
            return ritorno;
        }
    }
    /* [END MOD] 26/02/2025 Author:f.citro@almaviva.it - Azione aggiorna campo ed archiviazione allegati*/
    public RitornoOper aggiornaCanaleIngressoIdro(Map<String, Object> input) {
        RitornoOper ritorno = new RitornoOper();
        Engine engInput = parseEngine(input);
        String caseId = engInput.ContextId;
        List<Case> caseList = [SELECT Id, AQP_Canale_di_ingresso__c FROM Case WHERE Id = :caseId];
        if (!caseList.isEmpty()) {
            caseList[0].AQP_Canale_di_ingresso__c = 'Compartimento Front Office';
            update caseList[0];
            ritorno.Stato = true;
            return ritorno;
        }
        ritorno.Stato = false;
        ritorno.Messaggio = 'Case non trovato';
        return ritorno;
    }

    public RitornoOper riattivaInnovazioneDaVoltura(Map<String, Object> input) {
        RitornoOper ritorno = new RitornoOper();
        Engine engInput = parseEngine(input);
        String caseId = engInput.ContextId;
        List<Case> caseList = [SELECT Id, ParentId,Parent.RecordTypeId,AQP_Nuovo_Contratto__c,Esito__c,Parent.AQP_Processo__c,AccountId,AQP_BillingAccount__c FROM Case WHERE Id = :caseId];
        if (!caseList.isEmpty()) {
            Integer esitoPositivoCheckInnovazione = AQP_VolturaUtility.checkInnovazione(caseList[0]);
            System.debug('***Esito Check Innovazione: ' + esitoPositivoCheckInnovazione);
            if (esitoPositivoCheckInnovazione == -1) {
                AQP_ErrorLogUtility.createErrorLog('AQP_ApexEngineCallable', 'chiusuraVoltura', 'caseId: ' + caseId, 'Mancato sblocco del case di innovazione', 'check innovazione non andato a buon fine', 'AQP_Log_RT');
            }
            if(String.isNotEmpty(caseList[0].ParentId) && caseList[0].Parent.AQP_Processo__c =='InnovazioneVoltura'){
                Case caseInn = caseList[0].Parent;
                caseInn.AccountId=caseList[0].AccountId;
                caseInn.AQP_BillingAccount__c=caseList[0].AQP_BillingAccount__c;
                update caseInn;
            }
            ritorno.Stato = true;
            return ritorno;
        }
        ritorno.Stato = false;
        ritorno.Messaggio = 'Case non trovato';
        return ritorno;
    }

    public RitornoOper PC_AssociaBP(Map<String, Object> input) {
        RitornoOper ritorno = new RitornoOper();
        Engine engInput = parseEngine(input);
        String caseId = engInput.ContextId;
        List<Case> caseList = [SELECT Id, ContactId, AQP_PC_Input_Parameters__c, AccountId, AQP_Nuovo_Contratto__c, Esito__c FROM Case WHERE Id = :caseId];
        if (!caseList.isEmpty()) {
            Map<String, String> codiceAndProfilo = AQP_AssociaBPController.getCFadProfiloByBP(caseList[0].AccountId);
            if (codiceAndProfilo == null || String.isBlank(codiceAndProfilo.get('profilo'))) {
                ritorno.Stato = false;
                ritorno.Messaggio = 'Non è stato possibile ricavare la profilazione del BP selezionato';
                return ritorno;
            }
            //map<string, string> mapParams = (map<string, string>) JSON.deserializeUntyped(caseList[0].AQP_PC_Input_Parameters__c);
            string profilo = codiceAndProfilo.get('profilo');
            //string qualifica = codiceAndProfilo.get('qualifica');
            List<Account> accs = [
                SELECT Id, Name, RecordType.DeveloperName, AQP_Business_Partner__c, AQP_Partita_IVA__c, AQP_Codice_Fiscale__c, AQP_Classe_Contabile_BP__c
                FROM Account
                WHERE Id = :caseList[0].AccountId
                LIMIT 1
            ];
            AccountContactRelation acr = new AccountContactRelation();
            User u = [SELECT ContactId FROM User WHERE ContactId = :caseList[0].ContactId LIMIT 1];
            List<AccountContactRelation> acrWithAnagrafica = [
                SELECT AccountId, Account.AQP_Sesso__c, Account.AQP_Ragione_Sociale__c, Account.AQP_Codice_Fiscale__c, Account.AQP_Codice_Fiscale_Numerico__c, Account.AQP_Partita_IVA__c, Account.AQP_Data_di_nascita__c, Account.AQP_Luogo_di_nascita__c, Account.AQP_Cognome__c, Account.AQP_Nome__c, Account.AQP_Nazionalita__c
                FROM AccountContactRelation
                WHERE ContactId = :u.ContactId AND Account.RecordType.DeveloperName = :AQP_AssociaBPController.PROFILO_TO_RT_WEB.get(profilo)
                ORDER BY CreatedDate ASC
                LIMIT 2
            ];
            acr.AccountId = accs[0].Id;
            acr.ContactId = u.ContactId;
            //acr.AQP_As__c = AQP_AssociaBPController.QUALITA_FE_TO_BE.get(mapParams.get('qualifica'));
            acr.isActive = true;
            Contact contToUpdate = new Contact(Id = u.ContactId);
            Account AccToDelete = new Account();

            if (!acrWithAnagrafica.isEmpty()) {
                if (acrWithAnagrafica[0].Account.AQP_Codice_Fiscale__c != null) {
                    contToUpdate.AQP_Codice_Fiscale__c = acrWithAnagrafica[0].Account.AQP_Codice_Fiscale__c;
                }

                if (acrWithAnagrafica[0].Account.AQP_Codice_Fiscale_Numerico__c != null) {
                    contToUpdate.AQP_CF_dell_account__c = acrWithAnagrafica[0].Account.AQP_Codice_Fiscale_Numerico__c;
                }

                if (acrWithAnagrafica[0].Account.AQP_Ragione_Sociale__c != null) {
                    contToUpdate.AQP_Ragione_Sociale__c = acrWithAnagrafica[0].Account.AQP_Ragione_Sociale__c;
                }

                if (acrWithAnagrafica[0].Account.AQP_Partita_IVA__c != null) {
                    contToUpdate.AQP_Partita_IVA__c = acrWithAnagrafica[0].Account.AQP_Partita_IVA__c;
                }

                if (acrWithAnagrafica[0].Account.AQP_Nome__c != null) {
                    contToUpdate.FirstName = acrWithAnagrafica[0].Account.AQP_Nome__c;
                }

                if (acrWithAnagrafica[0].Account.AQP_Cognome__c != null) {
                    contToUpdate.LastName = acrWithAnagrafica[0].Account.AQP_Cognome__c;
                }

                if (acrWithAnagrafica[0].Account.AQP_Data_di_nascita__c != null) {
                    contToUpdate.AQP_Data_di_nascita__c = acrWithAnagrafica[0].Account.AQP_Data_di_nascita__c;
                }

                if (acrWithAnagrafica[0].Account.AQP_Sesso__c != null) {
                    contToUpdate.AQP_Sesso__c = acrWithAnagrafica[0].Account.AQP_Sesso__c;
                }

                if (acrWithAnagrafica[0].Account.AQP_Luogo_di_nascita__c != null) {
                    contToUpdate.AQP_Luogo_di_nascita__c = acrWithAnagrafica[0].Account.AQP_Luogo_di_nascita__c;
                }

                if (acrWithAnagrafica[0].Account.AQP_Nazionalita__c != null) {
                    contToUpdate.AQP_Nazionalita_account__c = acrWithAnagrafica[0].Account.AQP_Nazionalita__c;
                }

                contToUpdate.AccountId = accs[0].Id;
                AccToDelete.Id = acrWithAnagrafica[0].AccountId;
            }

            try {
                insert acr;
                if (!acrWithAnagrafica.isEmpty()) {
                    update contToUpdate;
                    AQP_AssociaBPController.deleteAccountWeb(AccToDelete.Id);
                }
            } catch (DmlException dmlEx) {
                if (dmlEx.getMessage().contains('Questo referente ha già una relazione con questo account')) {
                    ritorno.Stato = false;
                    ritorno.Messaggio = 'L\'utenza è già associata col BP inserito.';
                    return ritorno;
                } else {
                    Map<String, Object> inputMap = new Map<String, Object>{ 'bpCode' => caseList[0].AccountId, 'codice' => '', 'profilo' => profilo, 'qualifica' => '' };

                    AQP_ErrorLogUtility.createErrorLog('AQP_AssociaBPController', 'findBusinessPartner', JSON.serialize(inputMap), dmlEx.getMessage(), String.valueOf(dmlEx.getLineNumber()), 'AQP_Log_RT');

                    ritorno.Stato = false;
                    ritorno.Messaggio = 'C\'è stato un errore nell\'associazione della tua utena al Codice Cliente';
                    return ritorno;
                }
            } catch (Exception e) {
                Map<String, Object> inputMap = new Map<String, Object>{ 'bpCode' => caseList[0].AccountId, 'codice' => '', 'profilo' => profilo, 'qualifica' => '' };

                AQP_ErrorLogUtility.createErrorLog('AQP_AssociaBPController', 'findBusinessPartner', JSON.serialize(inputMap), e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');

                ritorno.Stato = false;
                ritorno.Messaggio = 'C\'è stato un errore nell\'associazione della tua utena al Codice Cliente';
                return ritorno;
            }
            ritorno.Stato = true;
            return ritorno;
        }
        ritorno.Stato = false;
        ritorno.Messaggio = 'Case non trovato';
        return ritorno;
    }

    public RitornoOper PC_DisassociaBP(Map<String, Object> input) {
        RitornoOper ritorno = new RitornoOper();
        Engine engInput = parseEngine(input);
        String caseId = engInput.ContextId;
        List<Case> caseList = [SELECT Id, ContactId, AQP_PC_Input_Parameters__c, AccountId, AQP_Nuovo_Contratto__c, Esito__c FROM Case WHERE Id = :caseId];
        if (caseList.size() > 0) {
            List<AccountContactRelation> acrList = [
                SELECT Id, Contact.Email, Contact.Phone, IsDirect, AccountId, ContactId, Account.AQP_Business_Partner__c
                FROM AccountContactRelation
                WHERE AccountId = :caseList[0].AccountId
            ];
            if (acrList.isEmpty()) {
                ritorno.Stato = true;
                ritorno.Messaggio = 'Nessuna relazione Account-Contact trovata: BP già disassociato';
                return ritorno;
            }
            list<string> contactIds = new List<String>();
            map<string, AccountContactRelation> acrMapContact = new Map<string, AccountContactRelation>();
            for (AccountContactRelation acr : acrList) {
                acrMapContact.put(acr.ContactId, acr);
                contactIds.add(acr.ContactId);
            }
            if (contactIds.isEmpty()) {
                ritorno.Stato = true;
                ritorno.Messaggio = 'Nessun contatto associato trovato: BP già disassociato';
                return ritorno;
            }
            // Data Richiesta: 20260410 - 20260410_Dettaglio_ISSUE_10042026.md - Item ID74
            List<User> users = [
                SELECT Id, ContactId, Name, LastName, FirstName, Contact.AQP_Forma_Giuridica__c, Contact.AQP_Codice_Fiscale__c, Contact.AQP_Partita_IVA__c, Contact.AQP_Nazionalita_account__c, Contact.AQP_Nazionalita__c, Contact.AQP_Ragione_Sociale__c, Contact.AQP_CF_dell_account__c, Contact.AccountId
                FROM User
                WHERE ContactId IN :contactIds
                LIMIT 1
            ];
            if (users.isEmpty()) {
                ritorno.Stato = true;
                ritorno.Messaggio = 'Nessun utente trovato: BP già disassociato';
                return ritorno;
            }
            User u = users[0];
            if (!acrMapContact.containsKey(u.ContactId)) {
                ritorno.Stato = true;
                ritorno.Messaggio = 'Nessuna relazione attiva per utente trovato: BP già disassociato';
                return ritorno;
            }

            acrList = new List<AccountContactRelation>();
            acrList.add(acrMapContact.get(u.ContactId));

            Map<String, String> codiceAndProfilo = AQP_AssociaBPController.getCFadProfiloByBP(caseList[0].AccountId);

            if (codiceAndProfilo == null) {
                ritorno.Stato = false;
                ritorno.Messaggio = 'Non è stato possibile ricavare la profilazione del BP selezionato';
                return ritorno;
            }

            try {
                // Data Richiesta: 20260410 - 20260410_Dettaglio_ISSUE_10042026.md - Item ID74
                // Disattivazione servizi prima della dissociazione: collect (solo query), poi callout, poi DML
                List<String> contractsToDeactivate = new List<String>();
                Map<Id, Account> billingAccountsToUpdate = new Map<Id, Account>();
                AQP_MyProfileController.collectBollettaMailAndFortiConsumiUpdates(u, contractsToDeactivate, billingAccountsToUpdate);
                if (!contractsToDeactivate.isEmpty()) {
                    try {
                        AQP_BollettaMailBatchUtil.ResponseWrapper bollResp = AQP_PC_BollettaMail_Controller.disattivazioneBollettaMailBatch(contractsToDeactivate);
                        if (!AQP_PC_BollettaMail_Controller.isResponseOk(bollResp)) {
                            AQP_ErrorLogUtility.createErrorLog('AQP_ApexEngineCallable', 'PC_DisassociaBP', JSON.serialize(new Map<String, Object>{ 'caseId' => caseId }), 'KO funzionale disattivazione BollettaMail per utente ' + u.Id, '0', 'AQP_Log_RT');
                        }
                    } catch (Exception exBoll) {
                        AQP_ErrorLogUtility.createErrorLog('AQP_ApexEngineCallable', 'PC_DisassociaBP', JSON.serialize(new Map<String, Object>{ 'caseId' => caseId }), 'Errore callout disattivazione BollettaMail: ' + exBoll.getMessage(), '0', 'AQP_Log_RT');
                    }
                }
                if (!billingAccountsToUpdate.isEmpty()) {
                    update billingAccountsToUpdate.values();
                }
                Map<String, Object> disassocRes = AQP_PC_AdminOpertaionsEngine.disassociateBPDirect(u, acrList[0], acrList[0].Account.AQP_Business_Partner__c, codiceAndProfilo.get('profilo'));
                Boolean disassocSuccess = (Boolean) disassocRes.get('operationSuccess');
                if (!disassocSuccess) {
                    ritorno.Stato = false;
                    ritorno.Messaggio = 'C\'è stato un errore nella disassociazione del BP.';
                    return ritorno;
                }
            } catch (Exception ex) {
                ritorno.Stato = false;
                ritorno.Messaggio = 'Errore: ' + ex.getMessage();
                return ritorno;
            }

            ritorno.Stato = true;
            return ritorno;
        }
        ritorno.Stato = false;
        ritorno.Messaggio = 'Case non trovato';
        return ritorno;
    }
}