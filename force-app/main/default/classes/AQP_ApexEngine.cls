global without sharing class AQP_ApexEngine implements vlocity_cmt.VlocityOpenInterface {
    global Boolean invokeMethod(String methodName, Map<String, Object> input, Map<String, Object> outMap, Map<String, Object> options) {
        Boolean b = true;
        //    System.debug('invokeMethod methodName: ' + methodName);
        //    System.debug('invokeMethod input: ' + JSON.serializePretty(input));
        //    System.debug('invokeMethod outMap: ' + outMap);
        //    System.debug('invokeMethod options: ' + JSON.serializePretty(options));
        if (methodName.equalsIgnoreCase('assignToQueue')) {
            //  assignToQueue(input, outMap, options);
        } else if (methodName.equalsIgnoreCase('apexOrchestrator')) {
            apexOrchestrator(input, outMap, options);
        } else if (methodName.equalsIgnoreCase('IP_OperAutomatica')) {
            IP_OperAutomatica(input, outMap, options);
        } else if (methodName.equalsIgnoreCase('chiamaIPMilestone')) {
            chiamaIPMilestone(input, outMap, options); 
        } else if (methodName.equalsIgnoreCase('AggiornaTaskRitorno')) {
            AggiornaTaskRitorno(input, outMap, options);
        } else if (methodName.equalsIgnoreCase('RecuperaEsito')) {
            RecuperaEsito(input, outMap, options);
        } else if (methodName.equalsIgnoreCase('getConfigurazioniMil')) {
            getConfigurazioniMil(input, outMap, options);
        }
        /* START MOD 17/11/2023 Author:a.musto@almaviva.it CR Blocco Sblocco*/
        else if (methodName.equalsIgnoreCase('getBloccoSbloccoConf')) {
            getBloccoSbloccoConf(input, outMap, options);
        } else if (methodName.equalsIgnoreCase('updateOwner')) {
            UpdateOwner(input, outMap, options);
        } /*else if (methodName.equalsIgnoreCase('returnLastManualAction')) {
            returnLastManualAction(input, outMap, options);
        }*/
        /* END MOD 17/11/2023 Author:a.musto@almaviva.it */

        return b;
    }
    global Boolean ErrorMethod(String methodName, Map<String, Object> input, Map<String, Object> outMap, Map<String, Object> options) {
        System.debug('ErrorMethod*****************' + input);
        return false;
    }

    public Boolean UpdateOwner(Map<String, Object> input, Map<String, Object> outMap, Map<String, Object> options) {
        String contextId = (String) input.get('ContextId');
        Case c = [SELECT id, AQP_OwnerTemp__c, Status, OwnerId FROM Case WHERE id = :contextId];
        if (c.AQP_OwnerTemp__c != null) {
            c.OwnerId = c.AQP_OwnerTemp__c;
            c.AQP_OwnerTemp__c = null;
        }
        c.AQP_SkipTrigger__c = false;
        if (c.OwnerId == UserInfo.getUserId() && c.Status != 'Chiuso') {
            update c;
        }
        return true;
    }

    /*public void assignToQueue(Map<String, Object> input, Map<String, Object> outMap, Map<String, Object> options) {
        String gruppoAssegnazione = (String) options.get('Gruppo');
        String caseId = (String) options.get('caseId');
        List<Case> caseList = [SELECT id, OwnerId FROM Case WHERE Id = :caseId];
        List<Group> queueList = [SELECT Id, DeveloperName FROM Group WHERE Name = :gruppoAssegnazione AND Type = 'Queue'];

        if (!caseList.isEmpty() && !queueList.isEmpty()) {
            caseList[0].ownerId = queueList[0].Id;
            update caseList;
            outMap.put('Risultato Assegnazione', true);
            outMap.put('Gruppo Assegnazione', queueList[0].DeveloperName);
            return;
        }

        outMap.put('Risultato Assegnazione', false);
    }*/

    //    public void chiamaIntegrazione(Map<String, Object> input, Map<String, Object> outMap, Map<String, Object> options) {
    //        outMap.put('chiamaIntegrazione', 'WOOOOOOOOOOW');
    //        String apexMethod = (String) input.get('Azione');
    //        AQP_ApexEngineCallable orchClass = new AQP_ApexEngineCallable();
    //        Map<String, Object> ritorno = orchClass.chiamaIntegrazione(input);
    //        outMap.put('ritorno', ritorno);
    //    }

    public void apexOrchestrator(Map<String, Object> input, Map<String, Object> outMap, Map<String, Object> options) {
        outMap.put('Orchestrator', 'WOOOOOOOOOOW');
        String apexMethod = (String) input.get('Azione');
        AQP_ApexEngineCallable orchClass = new AQP_ApexEngineCallable();
        Map<String, Object> ritorno = orchClass.call(apexMethod, input);
        outMap.put('ritorno', ritorno);
    }

    public Boolean chiamaIPMilestone(Map<String, Object> input, Map<String, Object> outMap, Map<String, Object> options) {
        String procedureName = 'AQP_Gestione_Milestone';
        Map<String, Object> ipInput = new Map<String, Object>();
        Map<String, Object> ipOutput = new Map<String, Object>();
        Map<String, Object> ipOptions = new Map<String, Object>();

        /* Populating input map for an Integration Procedure. Follow whatever structure your VIP expects */
        String contextId = (String) input.get('ContextId');
        ipInput.put('ContextId', contextId);

        /* Call the IP via runIntegrationService, and save the output to ipOutput */
        ipOutput = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(procedureName, ipInput, ipOptions);

        System.debug('IP Output: ' + ipOutput);
        return true;
    }

    public Boolean IP_OperAutomatica(Map<String, Object> input, Map<String, Object> outMap, Map<String, Object> options) {
        List<Map<String, Object>> lstOutput = new List<Map<String, Object>>();

        Map<String, Object> prossOper = (Map<String, Object>) input.get('prossimaOperazione');
        System.debug('IP_OperAutomatica: ' + prossOper);
        System.debug('prossOper: ' + prossOper);
        OperAuto operAuto = parseOperAuto(prossOper);
        operAuto.Stato = true;
        //try {
        System.debug('IP_OperAutomatica: ' + operAuto.caseId + ';' + operAuto.TipoOper);

        Map<String, Object> ritorno = operazioneSuccessiva(operAuto);
        Map<String, Object> operSuccessiva = (Map<String, Object>) ritorno.get('ProssimaOperazione');
        System.debug('Operazione da eseguire:' + operSuccessiva);
        Integer contaOper = 0;
        String procedureName = 'AQP_Motore_Operazione';
        System.debug('operSuccessiva.get("TipoAzione"): ' + operSuccessiva.get('TipoAzione'));
        System.debug('operSuccessiva.get("Azione"): ' + operSuccessiva.get('Azione'));

        Boolean globalSuccess = true;
        while ((operSuccessiva.get('TipoAzione') == 'Automatico' && operSuccessiva.get('Azione') != 'chiamaIntegrazione' && operAuto.Fase != '0' && operAuto.OrdineOperazione != '0') || !operAuto.Stato) {
            System.debug('-----------------------------------');
            Map<String, Object> ipInput = new Map<String, Object>();
            Map<String, Object> ipOutput = new Map<String, Object>();
            Map<String, Object> ipOptions = new Map<String, Object>();

            System.debug('IP_OperAutomatica-Processo: ' + operAuto.Processo);
            System.debug('IP_OperAutomatica-CanaleIngresso: ' + operAuto.CanaleIngresso);
            System.debug('IP_OperAutomatica-Fase: ' + operAuto.Fase);
            System.debug('IP_OperAutomatica-OrdineOperazione: ' + operAuto.OrdineOperazione);
            System.debug('IP_OperAutomatica-FaseSuccessiva: ' + operSuccessiva.get('FaseSuccessiva'));
            System.debug('IP_OperAutomatica-OperazioneSuccessiva: ' + operSuccessiva.get('OperazioneSuccessiva'));
            System.debug('IP_OperAutomatica-TipoAzione: ' + operSuccessiva.get('TipoAzione'));

            ipInput.put('caseId', operAuto.caseId);
            System.debug('IP_OperAutomatica-ipInput: ' + ipInput);

            ipOutput = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(procedureName, ipInput, ipOptions);

            //[START MOD RM 20/05/2024]  @Author:r.mauriello@almaviva.it @Description: Gestione Errore IP_OperAutomatica
            System.debug('IP_OperAutomatica-ipOutput: ' + JSON.serialize(ipOutput));
            System.debug('SUCCESSO???: ' + ipOutput.get('success'));

            if (ipOutput.containsKey('success') && ipOutput.get('success') == true) {
                Map<String, Object> operazioneEseguita = new Map<String, Object>();
                contaOper++;
                operazioneEseguita.put('Operazione Automatica ' + contaOper, ipOutput);

                lstOutput.add(operazioneEseguita);
                System.debug('operSuccessiva-dopo lstOutput');

                OperAuto postOperAuto = parseOperAuto(ipOutput);
                System.debug('operSuccessiva-postOperAuto:' + postOperAuto);
                // INIZIO - modifica per gestire il ritorno di fase e operazione passato in output dall'IP AQP_MOTORE_OPERAZIONE
                //operAuto.Fase = (String) operSuccessiva.get('FaseSuccessiva');
                //operAuto.OrdineOperazione = (String) operSuccessiva.get('OperazioneSuccessiva');
                operAuto.Fase = postOperAuto.Fase;
                System.debug('operSuccessiva-operAuto.Fase:' + operAuto.Fase);

                operAuto.OrdineOperazione = postOperAuto.OrdineOperazione;
                System.debug('operSuccessiva-operAuto.OrdineOperazione:' + operAuto.OrdineOperazione);
                // FINE - modifica per gestire il ritorno di fase e operazione passato in output dall'IP AQP_MOTORE_OPERAZIONE
                operAuto.TipoOper = (String) operSuccessiva.get('TipoAzione');
                operAuto.Azione = (String) operSuccessiva.get('Azione');
                if (operSuccessiva.get('Azione') == 'aggiornaCanaleIngressoIdro') {
                    operAuto.CanaleIngresso = 'Compartimento Front Office';
                }
                ritorno = operazioneSuccessiva(operAuto);
                operSuccessiva = (Map<String, Object>) ritorno.get('ProssimaOperazione');

                System.debug('operSuccessiva-fine:' + operSuccessiva);
                System.debug('operSuccessiva-fine-Tipo azione:' + operSuccessiva.get('TipoAzione'));
                outMap = ipOutput;
            } else {
                system.debug('ERROR IN IP AUTOMATICA:' + ipOutput.get('result'));
                AQP_ErrorLogUtility.createErrorLogForCase('AQP_ApexEngine', 'IP_OperAutomatica', JSON.serialize(input), JSON.serialize(ipOutput), '177', operAuto.caseId, 'AQP_Log_RT');
                operAuto.Stato = true;
                break;
            }
        }
        return true;
    }

    public Boolean RecuperaEsito(Map<String, Object> input, Map<String, Object> outMap, Map<String, Object> options) {
        try {
            String processo = (String) input.get('Processo');
            String esito = (String) String.valueOf(input.get('Esito'));
            String nomeIntegrazione = (String) input.get('nomeIntegrazione');
            String caseId = (String) input.get('caseId');
            Map<String, Object> dr_Gestisci_Task = (Map<String, Object>) input.get('DR_Gestisci_Task');
            Map<String, Object> taskMap = (Map<String, Object>) dr_Gestisci_Task.get('task');
            String integrazioneDaParametro;
            if (taskMap.containsKey('AQP_Parametri__c')) {
                String paramtriString = (String) taskMap.get('AQP_Parametri__c');
                integrazioneDaParametro = paramtriString.split('#')[0];
            }
            if (nomeIntegrazione != null && !integrazioneDaParametro.equalsIgnoreCase('default') && !nomeIntegrazione.equalsIgnoreCase('default') && integrazioneDaParametro != nomeIntegrazione) {
                AQP_ErrorLogUtility.createErrorLog('AQP_ApexEngine', 'RiattivaCase', JSON.serialize(input), 'Integrazione non consentita - il case non è in attesa del servizio ' + nomeIntegrazione + ', è in attesa della chiamata ' + integrazioneDaParametro, '', 'AQP_Log_RT');
                outMap.put('success', false);
                Map<String, Object> ritorno = new Map<String, Object>();
                ritorno.put('error', 'Errore integrazioneDaParametro diverso da nomeIntegrazione');
                outMap.put('return', ritorno);
                return false;
            }
            outMap.put('ritorno', AQP_ApexIntegrazioni.EsitoInParametro(processo, esito, caseId, nomeIntegrazione));
            System.debug('RecuperaEsito - outmap: ' + outMap);
            outMap.put('success', true);
            System.debug('outmap:' + outmap);
            return true;
        } catch (Exception e) {
            System.debug('##Errore RecuperaEsito => ' + e);
            AQP_ErrorLogUtility.createErrorLog('AQP_ApexEngineCallable', 'RiattivaCase', JSON.serialize(input), e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            outMap.put('success', false);
            Map<String, Object> ritorno = new Map<String, Object>();
            ritorno.put('error', e.getMessage());
            outMap.put('return', ritorno);

            return false;
        }
    }

    public Boolean AggiornaTaskRitorno(Map<String, Object> input, Map<String, Object> outMap, Map<String, Object> options) {
        try {
            System.debug('AggiornaTaskRitorno - input: ' + input);
            AQP_ApexEngineCallable engCall = new AQP_ApexEngineCallable();
            AQP_ApexEngineCallable.Engine engInput = engCall.parseEngine(input);
            String ritorno = String.valueOf(input.get('ritorno'));
            String messaggio = (String) input.get('messaggio');
            System.debug('AggiornaTaskRitorno - engInput: ' + engInput);
            System.debug('AggiornaTaskRitorno - caseId: ' + engInput.ContextId);
            System.debug('AggiornaTaskRitorno - ritorno: ' + ritorno);
            System.debug('AggiornaTaskRitorno - messaggio: ' + messaggio);
            System.debug('AggiornaTaskRitorno - Parametri: ' + engInput.Parametri);

            List<Task> taskList = [
                SELECT Id, AQP_Fase_Successiva__c, AQP_Operazione_Successiva__c, AQP_Tipo_Azione__c, AQP_Parametri__c, AQP_Motivo_Attesa__c
                FROM Task
                WHERE WhatId = :engInput.ContextId AND Status = 'Open'
                ORDER BY CreatedDate DESC
                LIMIT 1
            ];
            Task task = taskList[0];

            System.debug('AggiornaTaskRitorno - task ' + task.AQP_Parametri__c);
            List<Case> caseList = [SELECT Id, AQP_Processo__c, AQP_Canale_di_ingresso__c FROM Case WHERE Id = :engInput.ContextId LIMIT 1];
            Case caseAttuale = caseList[0];

            System.debug('AggiornaTaskRitorno - task 2');
            AQP_ApexEngineFunctions funzioni = new AQP_ApexEngineFunctions();

            //String ritornoTask = task.AQP_Ritorno__c;
            System.debug('AggiornaTaskRitorno - task 3');
            List<String> parametri = task.AQP_Parametri__c.split('#');
            String azioneDefault;
            System.debug('AggiornaTaskRitorno - parametri2: ' + parametri);
            // se l'azione di provenienza non è riattivacase, deve essere tolto il primo parametro in quanto è il nome del metodo
            // usato nella chiamaIntegrazione
            if (engInput.Azione.toLowerCase() == 'riattivacase') {
                azioneDefault = parametri[0];
            } else if (engInput.Azione.toLowerCase() == 'chiamaintegrazione') {
                azioneDefault = parametri[0];
            }
            String param = String.join(parametri, '#');

            System.debug('AggiornaTaskRitorno - parametri3: ' + param);

            String faseSuccessiva = funzioni.sceltaFase(ritorno, param, task.AQP_Fase_Successiva__c, task.AQP_Operazione_Successiva__c);
            String operSuccessiva = funzioni.sceltaOperazione(ritorno, param, task.AQP_Fase_Successiva__c, task.AQP_Operazione_Successiva__c);
            System.debug('AggiornaTaskRitorno - prima calcolo fase e operazioni');

            //se sceltaFase ritorna più di un valore, vuol dire che è andato in errore e il secondo valore è il messaggio d'errore
            if (faseSuccessiva.split('#').size() > 1) {
                outMap.put('messaggio', faseSuccessiva.split('#')[1]);
                outMap.put('ritorno', azioneDefault);
                outMap.put('success', false);
                return true;
            }

            //se sceltaOperazione ritorna più di un valore, vuol dire che è andato in errore e il secondo valore è il messaggio d'errore
            if (operSuccessiva.split('#').size() > 1) {
                outMap.put('messaggio', operSuccessiva.split('#')[1]);
                outMap.put('ritorno', azioneDefault);
                outMap.put('success', false);
                return true;
            }

            if (faseSuccessiva == '' || operSuccessiva == '') {
                //                if (engInput.Azione.toLowerCase() == 'chiamaintegrazione') {
                System.debug('AggiornaTaskRitorno - dopo calcolo fase e operazioni - fase');
                faseSuccessiva = funzioni.sceltaFase(azioneDefault, param, task.AQP_Fase_Successiva__c, task.AQP_Operazione_Successiva__c);
                System.debug('AggiornaTaskRitorno - dopo calcolo fase e operazioni - operazione');
                operSuccessiva = funzioni.sceltaOperazione(azioneDefault, param, task.AQP_Fase_Successiva__c, task.AQP_Operazione_Successiva__c);
                System.debug('AggiornaTaskRitorno - dopo calcolo fase e operazioni');
                //                } else if (engInput.Azione.toLowerCase() == 'riattivacase') {
                //                    faseSuccessiva = funzioni.sceltaFase(azioneDefault, param, task.AQP_Fase_Successiva__c, task.AQP_Operazione_Successiva__c);
                //                    operSuccessiva = funzioni.sceltaOperazione(azioneDefault, param, task.AQP_Fase_Successiva__c, task.AQP_Operazione_Successiva__c);
                //                }
            }

            task.AQP_Fase_Successiva__c = faseSuccessiva;
            task.AQP_Operazione_Successiva__c = operSuccessiva;
            update task;
            /*System.debug('AggiornaTaskRitorno - dopoUpdate: ' + task.AQP_Motivo_Attesa__c);

            if (task.AQP_Motivo_Attesa__c != null) {
                List<AQP_Causale_d_attesa__c> motAttList = [
                    SELECT Id
                    FROM AQP_Causale_d_attesa__c
                    WHERE AQP_Motivo_Attesa__c = :task.AQP_Motivo_Attesa__c AND AQP_Case__c = :engInput.ContextId
                    LIMIT 1
                ];

                System.debug('AggiornaTaskRitorno - dopo select attesa ');
                if (!motAttList.isEmpty()) {
                    motAttList[0].AQP_Data_Chiusura__c = System.today();
                    try {
                        update motAttList;
                        System.debug('AggiornaTaskRitorno - dopo update attesa ');
                    } catch (Exception e) {
                        System.debug('##Errore attesa Case => ' + e);
                        AQP_ErrorLogUtility.createErrorLog('AQP_ApexEngineCallable', 'attesaCase', JSON.serialize(input), e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
                    }
                }
            }
            System.debug('AggiornaTaskRitorno - dopo motivo attesa ');*/

            outMap.put('messaggio', messaggio);
            outMap.put('ritorno', ritorno);
            outMap.put('success', true);
            return true;
        } catch (Exception e) {
            System.debug('##Errore RiattivaCase => ' + e);
            AQP_ErrorLogUtility.createErrorLog('AQP_ApexEngineCallable', 'RiattivaCase', JSON.serialize(input), e.getMessage(), String.valueOf(e.getLineNumber()), 'AQP_Log_RT');
            outMap.put('success', false);
            Map<String, Object> ritorno = new Map<String, Object>();
            ritorno.put('error', e.getMessage());
            outMap.put('return', ritorno);

            return false;
        }
    }

    public Map<String, Object> operazioneSuccessiva(OperAuto operazione) {
        /* Populating input map for an Integration Procedure. Follow whatever structure your VIP expects */
        Map<String, Object> ipInput = new Map<String, Object>();
        Map<String, Object> ritorno = new Map<String, Object>();
        ipInput.put('OrdineOperazione', operazione.OrdineOperazione);
        ipInput.put('Fase', operazione.Fase);
        ipInput.put('Processo', operazione.Processo);
        ipInput.put('CanaleIngresso', operazione.CanaleIngresso);

        System.debug('ipInput: ' + ipInput);
        System.debug('operazioneSuccessiva-Processo: ' + operazione.Processo);
        System.debug('operazioneSuccessiva-CanaleIngresso: ' + operazione.CanaleIngresso);
        System.debug('operazioneSuccessiva-Fase: ' + operazione.Fase);
        System.debug('operazioneSuccessiva-OrdineOperazione: ' + operazione.OrdineOperazione);

        Map<String, Object> ipOptions = new Map<String, Object>();
        Map<String, Object> ipOutput = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService('AQP_IP_ProssimaAzione_Automatica', ipInput, ipOptions);
        //operAuto = parseOperAuto(ipOutput);
        System.debug('ipOutput1926: ' + ipOutput);
        /*Map<String, Object> ipOutputPross = (Map<String, Object>) ipOutput.get('ProssimaOperazione');
        System.debug('-----post-operazioneSuccessiva: ' + ipOutputPross);
        System.debug('-----post-operazioneSuccessiva-Processo: ' + operazione.Processo);
        System.debug('-----post-operazioneSuccessiva-CanaleIngresso: ' + operazione.CanaleIngresso);
        System.debug('-----post-operazioneSuccessiva-Fase: ' + ipOutputPross.get('FaseSuccessiva'));
        System.debug('-----post-operazioneSuccessiva-OrdineOperazione: ' + ipOutputPross.get('OperazioneSuccessiva'));*/
        if (Test.isRunningTest() && (ipOutput == null || ipOutput.get('ProssimaOperazione') == null)) {
            ipOutput = new Map<String, Object>{ 'ProssimaOperazione' => new Map<String, Object>{ 'FaseSuccessiva' => '', 'OperazioneSuccessiva' => '', 'TipoAzione' => '' } };
        }

        return ipOutput;
    }

    public OperAuto parseOperAuto(Map<String, Object> input) {
        //        System.debug('Engine Input: ' + JSON.serializePretty(input));
        String jsonInput = JSON.serialize(input);
        OperAuto operAuto = (OperAuto) JSON.deserialize(jsonInput, OperAuto.class);
        return OperAuto;
    }

    public class OperAuto {
        public String OrdineOperazione;
        public String Fase;
        public String Processo;
        public String CanaleIngresso;
        public String caseId;
        public String TipoOper;
        public String result;
        public String success;
        public String Azione;
        public Boolean Stato;
    }

    global Boolean getConfigurazioniMil(Map<String, Object> input, Map<String, Object> outMap, Map<String, Object> options) {
        System.debug('getConfigurazioniMil----------------START-------');
        String fase = String.valueOf(input.get('Fase'));
        String caseId = String.valueOf(input.get('CaseId'));
        String operazione = String.valueOf(input.get('Operazione'));
        String processo = String.valueOf(input.get('Processo'));
        System.debug('fase: ' + fase);
        System.debug('caseId: ' + caseId);
        System.debug('operazione: ' + operazione);
        System.debug('processo: ' + processo);

        List<AQP_AreraMilestoneItem__c> indicatoriAreraByCase = [
            SELECT id, Active__c, Indicatore_Arera__c, Case__c
            FROM AQP_AreraMilestoneItem__c
            WHERE Active__c = TRUE AND Case__c = :caseId
        ];

        System.debug('indicatoriAreraByCase--------' + indicatoriAreraByCase);
        List<Configurazione_Milestone__c> configMileList = new List<Configurazione_Milestone__c>();
        if (!indicatoriAreraByCase.isEmpty()) {
            Set<String> indicatoriAreraIdSet = new Set<String>();
            for (AQP_AreraMilestoneItem__c ami : indicatoriAreraByCase) {
                indicatoriAreraIdSet.add(ami.Indicatore_Arera__c);
            }

            configMileList = [
                SELECT id, Indicatore_Arera__c
                FROM Configurazione_Milestone__c
                WHERE Fase__c = :fase AND Operazione__c = :operazione AND Processo__c = :processo AND Indicatore_Arera__c NOT IN :indicatoriAreraIdSet
            ];
        } else {
            configMileList = [
                SELECT id, Indicatore_Arera__c
                FROM Configurazione_Milestone__c
                WHERE Fase__c = :fase AND Operazione__c = :operazione AND Processo__c = :processo
            ];
        }

        //        Map<String, Object> configMapVlocity = new Map<String, Object>();
        System.debug('configMileList--------' + configMileList);
        List<Object> listValori = new List<Object>();
        for (Configurazione_Milestone__c cm : configMileList) {
            Map<String, Object> temp = new Map<String, Object>();
            temp.put('Id', cm.Id);
            temp.put('Indicatore_Arera__c', cm.Indicatore_Arera__c);
            listValori.add(temp);
        }
        outMap.put('ConfigurazioneMilestone', listValori);

        System.debug('getConfigurazioniMil----------------END-------');
        return true;
    }

    /* START MOD 17/11/2023 Author:a.musto@almaviva.it CR Blocco Sblocco*/
    global Boolean getBloccoSbloccoConf(Map<String, Object> input, Map<String, Object> outMap, Map<String, Object> options) {
        System.debug('getBloccoSbloccoConf----------------START-------');
        String faseSucc = String.valueOf(input.get('Fase'));
        String caseId = String.valueOf(input.get('CaseId'));
        String operazione = String.valueOf(input.get('Operazione'));
        String processo = String.valueOf(input.get('Processo'));
        System.debug('faseSucc: ' + faseSucc);
        System.debug('caseId: ' + caseId);
        System.debug('operazione: ' + operazione);
        System.debug('processo: ' + processo);

        /*outMap.put('IntegrationResponse','KO');
        outMap.put('IntegrationMessage','ERRORS!!');
        return true;*/

        Case c = [SELECT Id, CaseNumber, AQP_Tassonomia__c, Steps__c, AQP_Contract__c, AQP_Contract__r.AQP_Numero_Contratto__c, AQP_BillingAccount__c, AQP_BillingAccount__r.AQP_Conto_Contrattuale__c, AQP_Ultima_mailAddress_Manuale__c, AQP_isSubmittedToLock__c, AQP_Ultima_Fase_Manuale__c, AQP_Tipologia__c, AQP_Gruppo_Lavorazione__c,AQP_Processo__c FROM Case WHERE Id = :caseId LIMIT 1];
        System.debug('c.AQP_Ultima_Fase_Manuale__c => ' + c.AQP_Ultima_Fase_Manuale__c);
        c.AQP_isSubmittedToLock__c = (c.AQP_Ultima_Fase_Manuale__c == faseSucc || c.AQP_Ultima_Fase_Manuale__c==null);
        System.debug('c.AQP_isSubmittedToLock__c => ' + c.AQP_isSubmittedToLock__c);

        if (c.AQP_isSubmittedToLock__c) {
            System.debug('getBloccoSbloccoConf----------------ALREADY LOCKED-------'); 
            System.debug('getBloccoSbloccoConf----------------END-------');
            return true;
        }
        List<Fattura__c> fList = new List<Fattura__c>();
        if(c.AQP_Processo__c.equalsIgnoreCase('Fattura Rateizzazione')){
            fList = [SELECT Id, AQP_Numero_Fattura__c, Case__c,RecordTypeId,AQP_CheckedPDR__c FROM Fattura__c WHERE Case__c = :caseId AND RecordTypeId=: AQP_Constants.FATTURE_RATEIZZAZIONE_RECORDTYPEID AND AQP_CheckedPDR__c =TRUE];
        }else{
            fList = [SELECT Id, AQP_Numero_Fattura__c, Case__c FROM Fattura__c WHERE Case__c = :caseId];
        }
        Map<String, List<Fattura__c>> mapFattCase = new Map<String, List<Fattura__c>>();

        for (Fattura__c f : fList) {
            List<Fattura__c> fListTemp = new List<Fattura__c>();
            if (mapFattCase.get(f.Case__c) != null) {
                fListTemp = mapFattCase.get(f.Case__c);
            }

            fListTemp.add(f);
            mapFattCase.put(f.Case__c, fListTemp);
        }

        String tassonomiaCode = c.AQP_Tassonomia__c;
        String emailAddress = c.AQP_Ultima_mailAddress_Manuale__c;

        //Raccolta dati per Blocco Contratto
        String contractId = c.AQP_Contract__c;
        String contractNumber = !String.isBlank(contractId) ? c.AQP_Contract__r.AQP_Numero_Contratto__c : '';

        //Raccolta dati per Blocco Conto Contrattuale
        String accountId = c.AQP_BillingAccount__c;
        String caNumber = !String.isBlank(accountId) ? c.AQP_BillingAccount__r.AQP_Conto_Contrattuale__c : '';

        String caseNumber = c.CaseNumber;

        String tipologiaCase = String.isNotBlank(c.AQP_Tipologia__c) ? c.AQP_Tipologia__c : '';
        String gruppoLavoraz = String.isNotBlank(c.AQP_Gruppo_Lavorazione__c) ? c.AQP_Gruppo_Lavorazione__c : '';
        System.debug('Gruppo Lavoraz => ' + gruppoLavoraz);
        System.debug('Case c => ' + c);

        List<AQP_Blocco_Sblocco__c> bsList = [SELECT Id, RecordType.Name, AQP_Codice_Processo_Sosp__c, AQP_Codice_Tipo_Sosp__c, AQP_Motivo_Sospensione__c, AQP_Tipo_Sosp__c, AQP_Tipologia__c FROM AQP_Blocco_Sblocco__c WHERE AQP_Tassonomia__c = :tassonomiaCode AND AQP_Step_Avanzamento__c = :faseSucc AND AQP_Gruppo__c = :gruppoLavoraz AND AQP_Tipologia__c = :tipologiaCase];
        /*List<AQP_Blocco_Sblocco__c> bsList = [SELECT Id, RecordType.Name, AQP_Codice_Processo_Sosp__c, AQP_Codice_Tipo_Sosp__c, AQP_Motivo_Sospensione__c, AQP_Tipo_Sosp__c, AQP_Tipologia__c FROM AQP_Blocco_Sblocco__c WHERE AQP_Tassonomia__c =: tassonomiaCode AND AQP_Step_Avanzamento__c =: faseSucc AND AQP_Tipologia__c =: tipologiaCase];*/

        System.debug('SELECT Id, RecordType.Name, AQP_Codice_Processo_Sosp__c, AQP_Codice_Tipo_Sosp__c, AQP_Motivo_Sospensione__c, AQP_Tipo_Sosp__c FROM AQP_Blocco_Sblocco__c WHERE AQP_Tassonomia__c =' + tassonomiaCode + ' AND AQP_Step_Avanzamento__c =' + faseSucc);
        System.debug('##bsList => ' + bsList);

        if (bsList.size() == 0) {
            return true;
        }

        Id jobId = System.enqueueJob(new AQP_BSBatchQueueable(c, bsList, mapFattCase, 'Blocco'));
        c.AQP_isSubmittedToLock__c = true;
        update c;

        /*for(AQP_Blocco_Sblocco__c bs : bsList){
            String motivo = bs.AQP_Motivo_Sospensione__c;
            String codiceProc = bs.AQP_Codice_Processo_Sosp__c;
            String codiceTipo = bs.AQP_Codice_Tipo_Sosp__c;
            String tipoSosp = bs.AQP_Tipo_Sosp__c;
            String rtName = bs.RecordType.Name;

            if(!rtName.equalsIgnoreCase('Blocco')){
                continue;
            }

            if(tipoSosp.equalsIgnoreCase('Per Contratto')){
                //call BAPI BS_CONTRATTO
                if(String.isBlank(contractNumber)){
                    continue;
                }
                //String resp = AQP_BloccoSbloccoSAP.bloccoContratto(contractNumber,motivo);
                AQP_BloccoSbloccoSAP.bsAsyncCallOutSAP(codiceProc,codiceTipo,motivo,'bloccoContratto',contractNumber,contractId,emailAddress,caseNumber);
                */ /*if(resp.contains('Error#*#')){
                    outMap.put('IntegrationResponse','KO');
                    outMap.put('IntegrationMessage',resp.replace('Error#*#',''));
                    AQP_BloccoSbloccoSAP.sendEmailKO(contractNumber,emailAddress,'Blocco','Contratto');
                }else{
                    outMap.put('IntegrationResponse','OK');
                }*/ /*
            }else if(tipoSosp.equalsIgnoreCase('Per Fattura')){
                //call BAPI FATT_MOI

                AQP_BloccoSbloccoSAP.bsAsyncCallOutSAP(codiceProc,codiceTipo,motivo,'bloccoFatturazione','', JSON.serialize(fList),emailAddress,caseNumber);

                */ /*for(Fattura__c f : fList){
                    if(String.isBlank(f.AQP_Numero_Fattura__c)){
                        continue;
                    }
                    List<Fattura__c> fattToUpdateList = new List<Fattura__c>();
                    fattToUpdateList.add(new Fattura__c(Id = f.Id, AQP_bloccato__c = true));
                    AQP_BloccoSbloccoSAP.bsAsyncCallOutSAP(codiceProc,codiceTipo,motivo,'bloccoFatturazione',f.AQP_Numero_Fattura__c, JSON.serialize(fattToUpdateList),emailAddress,caseNumber);

                    //String resp = AQP_BloccoSbloccoSAP.bloccoFatturazione(codiceTipo,codiceProc,motivo,f.AQP_Numero_Fattura__c);
                    */ /**/ /*if(resp.contains('Error#*#')){
                        isError = true;
                        AQP_BloccoSbloccoSAP.sendEmailKO(f.AQP_Numero_Fattura__c,emailAddress,'Blocco','Fattura');
                        numFattList.add(f.AQP_Numero_Fattura__c);
                        outMap.put('IntegrationResponse','KO');
                        outMap.put('IntegrationMessage',resp.replace('Error#*#','')+'\nFatture in errore: '+String.valueOf(numFattList));
                    }else if(!isError){
                        outMap.put('IntegrationResponse','OK');
                    }*/ /**/ /*
         }*/ /*

            }else{
                //call BAPI FATT_MOI
                if(String.isBlank(caNumber)){
                    continue;
                }
                //String resp = AQP_BloccoSbloccoSAP.bloccoContoContrattuale(codiceTipo,codiceProc,motivo,caNumber);
                AQP_BloccoSbloccoSAP.bsAsyncCallOutSAP(codiceProc,codiceTipo,motivo,'bloccoContoContrattuale',caNumber,accountId,emailAddress,caseNumber);
                */ /*if(resp.contains('Error#*#')){
                    AQP_BloccoSbloccoSAP.sendEmailKO(caNumber,emailAddress,'Blocco','Conto Contrattuale');
                    outMap.put('IntegrationResponse','KO');
                    outMap.put('IntegrationMessage',resp.replace('Error#*#',''));
                }else{
                    outMap.put('IntegrationResponse','OK');
                }*/ /*
            }
        }*/

        System.debug('getBloccoSbloccoConf----------------END-------');
        return true;
    }

    /*global Boolean returnLastManualAction(Map<String, Object> input, Map<String, Object> outMap, Map<String, Object> options) {
        System.debug('returnLastManualAction----------------START-------');
        String caseId = String.valueOf(input.get('CaseId'));
        System.debug('caseId: ' + caseId);
        String errorMsg = String.valueOf(input.get('ErrorMessage'));
        System.debug('errorMsg => '+errorMsg);
        System.debug('input => '+input);

        Case c = [SELECT Id, AQP_Ultima_Fase_Manuale__c, AQP_Ultima_Operazione_Manuale__c, AQP_Ultima_FaseSucc_Manuale__c, AQP_Ultima_OperazioneSucc_Manuale__c, AQP_Ultima_Subject_Manuale__c FROM Case WHERE Id =: caseId LIMIT 1];
        List<Task> tList = [SELECT Id, Subject, Status FROM Task WHERE WhatId =: caseId AND Status = 'Open'];
        List<Task> tListToUpdate = new List<Task>();

        try{
            if(tList.size()>0){
                Task t = tList[0];
                t.Status = 'Completed';

                tListToUpdate.add(t);

                Task t2 = new Task();
                t2.WhatId = caseId;
                t2.AQP_Fase__c = c.AQP_Ultima_Fase_Manuale__c;
                t2.AQP_OrdineOperazione__c = c.AQP_Ultima_Operazione_Manuale__c;
                t2.AQP_Fase_Successiva__c = c.AQP_Ultima_FaseSucc_Manuale__c;
                t2.AQP_Operazione_Successiva__c = c.AQP_Ultima_OperazioneSucc_Manuale__c;
                t2.Subject = c.AQP_Ultima_Subject_Manuale__c;
                t2.AQP_Azione__c = c.AQP_Ultima_Subject_Manuale__c;
                t2.AQP_Tipo_Azione__c = 'Manuale';
                t2.Status = 'Open';
                t2.RecordTypeId = Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get('AQP_Task_Motore').getRecordTypeId();

                tListToUpdate.add(t2);
            }

            if(tListToUpdate.size()>0){
                upsert tListToUpdate;
            }

            c.AQP_Fase__c = c.AQP_Ultima_Fase_Manuale__c;
            c.AQP_OrdineOperazione__c = c.AQP_Ultima_Operazione_Manuale__c;
            c.AQP_Integration_Error_Message__c = errorMsg;

            update c;
        }catch (Exception e){
            System.debug('##Error returnLastManualAction => '+e);
            System.debug('##Error returnLastManualAction Line => '+e.getLineNumber());
        }

        System.debug('returnLastManualAction----------------END-------');
        return true;
    }*/

    /* END MOD 17/11/2023 Author:a.musto@almaviva.it */
}