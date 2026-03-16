public with sharing class AQP_ReadCsvMotoreController {
    public class OperationRow {
        //* IN
        @AuraEnabled
        public String Processo;
        @AuraEnabled
        public String CanaleIngresso;
        @AuraEnabled
        public String Fase;
        @AuraEnabled
        public String OrdineOperazione;

        //*OUT
        @AuraEnabled
        public String LabelAzione;
        @AuraEnabled
        public String Azione;
        @AuraEnabled
        public String Parametri;
        @AuraEnabled
        public String TipoAzione;
        @AuraEnabled
        public String FaseSuccessiva;
        @AuraEnabled
        public String OperazioneSuccessiva;
        @AuraEnabled
        public String Step;
        @AuraEnabled
        public String IndicatoreArera;
    }

    @AuraEnabled
    public static Boolean goBackOperation(String engineRow, String caseNumberInput) {
        OperationRow op = (OperationRow) JSON.deserialize(engineRow, OperationRow.class);
        System.debug('Op: ' + op);
        System.debug('Fase: ' + op.Fase);

        //START SCRIPT
        String caseNumber = caseNumberInput;
        String fase = op.Fase;
        String ordineOperazione = op.OrdineOperazione;
        String faseSuccessiva = op.FaseSuccessiva;
        String operazioneSuccessiva = op.OperazioneSuccessiva;
        String parametri = op.Parametri;
        Decimal Step = Integer.valueOf(op.Step);
        Case c = [
            SELECT Id, CaseNumber, AQP_Fase__c, AQP_Fase_Successiva__c, AQP_OrdineOperazione__c, AQP_Operazione_Successiva__c, AQP_Step__c, AQP_Azione_corrente__c
            FROM Case
            WHERE CaseNumber = :caseNumber
        ];

        c.AQP_Fase__c = fase;
        c.AQP_OrdineOperazione__c = ordineOperazione;
        c.AQP_Fase_Successiva__c = faseSuccessiva;
        c.AQP_Operazione_Successiva__c = operazioneSuccessiva;
        c.AQP_Step__c = step;

        List<Task> tList = [
            SELECT Id, AQP_Fase__c, AQP_OrdineOperazione__c, AQP_Fase_Successiva__c, AQP_Operazione_Successiva__c, AQP_Tipo_Azione__c, CreatedDate, AQP_Azione__c
            FROM Task
            WHERE WhatId = :c.Id
            ORDER BY CreatedDate DESC
        ];

        List<Task> taskDaEliminare = new List<Task>();
        List<Task> taskDaAggiornare = new List<Task>();
        Boolean operazioneAuto = false;
        Boolean foundTask = false;
        for (Task t : tList) {
            if (Integer.valueOf(t.AQP_Fase__c) == Integer.valueOf(fase) && Integer.valueOf(t.AQP_OrdineOperazione__c) == integer.valueOf(ordineOperazione)) {
                t.Status = 'Open';
                t.AQP_Fase_Successiva__c = faseSuccessiva;
                t.AQP_Operazione_Successiva__c = operazioneSuccessiva;
                t.AQP_Parametri__c = parametri;
                c.AQP_Azione_corrente__c = t.AQP_Azione__c;
                taskDaAggiornare.add(t);
                if (t.AQP_Tipo_Azione__c == 'Automatico') {
                    operazioneAuto = true;
                }
                foundTask = true;
                break;
            } else {
                taskDaEliminare.add(t);
            }
        }
        if (foundTask) {
            update c;
            update taskDaAggiornare;
            delete taskDaEliminare;

            if (operazioneAuto) {
                String procedureNameMotoreAuto = 'AQP_Motore_Automatico';
                Map<String, Object> ipInputAuto = new Map<String, Object>();
                Map<String, Object> ipOutputAuto = new Map<String, Object>();
                Map<String, Object> ipOptions = new Map<String, Object>();
                ipInputAuto.put('caseId', c.Id);
                ipOutputAuto = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService(procedureNameMotoreAuto, ipInputAuto, ipOptions);
            }

            System.debug('CASE RIPRISTINATO');

            return true;
        } else {
            return false;
        }
    }

    @AuraEnabled
    public static List<String> getProcessiPicklist() {
        try {
            Schema.DescribeFieldResult fieldResult = AQP_Tassonomia__c.Processo_picklist__c.getDescribe();
            system.debug('****** fieldResult: ' + fieldResult);
            List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
            system.debug('PLE: ' + ple);
            List<String> picklistValueList = new List<String>();
            for (Schema.PicklistEntry pValue : ple) {
                picklistValueList.add(pValue.getValue());
            }
            return picklistValueList;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static Boolean goForwardOperation(String engineRow, String caseNumberInput) {
        OperationRow op = (OperationRow) JSON.deserialize(engineRow, OperationRow.class);
        System.debug('Op: ' + op);
        System.debug('Fase: ' + op.Fase);

        //START SCRIPT
        String caseNumber = caseNumberInput;
        String fase = op.Fase;
        String ordineOperazione = op.OrdineOperazione;
        String faseSuccessiva = op.FaseSuccessiva;
        String operazioneSuccessiva = op.OperazioneSuccessiva;
        String parametri = op.Parametri;
        Decimal Step = Integer.valueOf(op.Step);
        String azione = op.Azione;
        String tipoAzione = op.TipoAzione;
        Case c = [
            SELECT Id, CaseNumber, AQP_Fase__c, AQP_Fase_Successiva__c, AQP_OrdineOperazione__c, AQP_Operazione_Successiva__c, AQP_Step__c
            FROM Case
            WHERE CaseNumber = :caseNumber
        ];

        c.AQP_Fase__c = fase;
        c.AQP_OrdineOperazione__c = ordineOperazione;
        c.AQP_Fase_Successiva__c = faseSuccessiva;
        c.AQP_Operazione_Successiva__c = operazioneSuccessiva;
        c.AQP_Step__c = step;
        update c;

        List<Task> tList = [
            SELECT Id, AQP_Fase__c, AQP_OrdineOperazione__c, AQP_Fase_Successiva__c, AQP_Operazione_Successiva__c, AQP_Tipo_Azione__c, CreatedDate
            FROM Task
            WHERE WhatId = :c.Id
            ORDER BY CreatedDate DESC
        ];

        //*Creo il task dell'operazione da eseguire
        List<Task> taskDaCreareList = new List<Task>();
        Task t = new Task();
        t.Status = 'Open';
        t.AQP_Fase_Successiva__c = faseSuccessiva;
        t.AQP_Operazione_Successiva__c = operazioneSuccessiva;
        t.AQP_Fase__c = fase;
        t.AQP_OrdineOperazione__c = ordineOperazione;
        t.AQP_Parametri__c = parametri;
        t.AQP_Azione__c = azione;
        t.AQP_Tipo_Azione__c = TipoAzione;
        t.WhatId = c.Id;
        t.RecordTypeId = Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get('AQP_Task_Motore').getRecordTypeId();
        taskDaCreareList.add(t);
        insert taskDaCreareList;

        /* Map<String, Object> ipInputAuto = new Map<String, Object>();
        Map<String, Object> ipOptions = new Map<String, Object>();
        ipInputAuto.put('caseId', c.Id);
        Map<String, Object> ipOutputAuto = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService('AQP_Motore_Automatico', ipInputAuto, ipOptions);
*/

        Map<String, Object> ipOptions = new Map<String, Object>();
        Map<String, Object> ipInput = new Map<String, Object>();
        ipInput.put('caseId', c.Id);
        ipInput.put('FaseNuova', fase);
        ipInput.put('OperazioneNuova', ordineOperazione); //Operazione da stabilire nell'Operation Matrix
        ipInput.put('CanaleIngresso', 'Compartimento Front Office');
        System.debug('creaCase - AQP_Motore_CasePosizionato');
        Map<String, Object> ipOutput = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService('AQP_Motore_CasePosizionato', ipInput, ipOptions);

        return true;
    }

    @AuraEnabled
    public static Boolean createTechChain(String caseNumberInput) {
        try {
            Case c = [
                SELECT Id, CaseNumber, AQP_Fase__c, AQP_Fase_Successiva__c, AQP_OrdineOperazione__c, AQP_Operazione_Successiva__c, AQP_Step__c
                FROM Case
                WHERE CaseNumber = :caseNumberInput
            ];

            List<AQP_Ulteriori_Dettagli__c> udettagliList = new List<AQP_Ulteriori_Dettagli__c>();
            List<AQP_Ubicazione_Impianto__c> ubList = new List<AQP_Ubicazione_Impianto__c>();

            List<AQP_Ulteriori_Dettagli__c> ultDettList = [SELECT Id, AQP_Case__c, AQP_Case__r.AQP_Step__c, AQP_Desc_Tipo_Impianto__c, AQP_Immobile__c, AQP_Impianto__c, AQP_Potabile__c, AQP_Stato__c, AQP_Tipo_allaccio_da_realizzare__c, AQP_Tipo_di_scarico__c, AQP_Tipo_Richiesta__c, AQP_Tipo_Somministrazione__c FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c = :c.Id];
            List<AQP_Comune_Catastale__c> comuneList = [SELECT id, Name FROM AQP_Comune_Catastale__c WHERE NAME = 'COPERTINO'];
            List<AQP_Codici_Ateco__c> codiceAtecoList = [SELECT id, Name FROM AQP_Codici_Ateco__c LIMIT 1];
            if (!ultDettList.isEmpty()) {
                System.debug('***************************** ' + ultDettList[0].AQP_Case__r.AQP_Step__c);
                ultDettList[0].AQP_Desc_Tipo_Impianto__c = 'IDMA';
                ultDettList[0].AQP_Codice__c = 'C978';
                ultDettList[0].AQP_Comune__c = comuneList[0].Id;
                ultDettList[0].AQP_ComuneConcessione__c = comuneList[0].Id;
                ultDettList[0].AQP_Dal_Comune__c = comuneList[0].Id;
                ultDettList[0].AQP_Data_rilascio_AUA__c = Date.valueOf('2023-08-07');
                ultDettList[0].AQP_Data_rilascio_concessione__c = Date.valueOf('2023-08-07');
                ultDettList[0].AQP_Dettaglio_Uso_Domestico__c = '010_DOMESTICO';
                ultDettList[0].AQP_Di_essere__c = '1';
                ultDettList[0].AQP_Essere_dal__c = Date.valueOf('2023-09-04');
                ultDettList[0].AQP_Foglio_di_mappa__c = '4';
                ultDettList[0].AQP_Il__c = Date.valueOf('2023-08-07');
                ultDettList[0].AQP_Immobile__c = '2';
                ultDettList[0].AQP_Moduli_Impegnativi_Contr_Nr__c = 1;
                ultDettList[0].AQP_Non_Disalimentabile__c = 'NO';
                ultDettList[0].AQP_Nr_Autorizzazione__c = '5788';
                ultDettList[0].AQP_Nr_Autorizzazione_AUA__c = '890';
                ultDettList[0].AQP_Nr_Componenti_familiari__c = 4;
                ultDettList[0].AQP_Nr_Concessione_edilizia__c = '45566';
                ultDettList[0].AQP_Particella__c = '6';
                ultDettList[0].AQP_Sezione_urbana__c = 'U';
                ultDettList[0].AQP_Stato__c = 'Chiuso';
                ultDettList[0].AQP_Subalterno_particella__c = '8';
                ultDettList[0].AQP_Tipo_allaccio_da_realizzare__c = comuneList[0].Id;
                ultDettList[0].AQP_Tipo_Richiesta__c = 'Nuovo Allaccio';
                ultDettList[0].AQP_Uso_Servizio__c = '010_DOMESTICO';
                ultDettList[0].AQP_Impianto__c = '0';
                ultDettList[0].AQP_Tipo_allaccio_da_realizzare__c = 'A';
                ultDettList[0].AQP_Tipo_Somministrazione__c = '1';
                update ultDettList;
            }

            List<AQP_Reparti__c> repartoList = [SELECT Id FROM AQP_Reparti__c WHERE AQP_Comune__c = :comuneList[0].Name];
            for (AQP_Ulteriori_Dettagli__c udRecord : ultDettList) {
                AQP_Ubicazione_Impianto__c ubi = new AQP_Ubicazione_Impianto__c();
                ubi.AQP_Ulteriori_Dettagli__c = ultDettList[0].Id;
                ubi.AQP_Indirizzo_Sit_Ricercato__c = 'mazzini,COPERTINO';
                ubi.AQP_Indirizzo_Stradario_Ricercato__c = 'mazzini 15,COPERTINO';
                ubi.AQP_Info_Manto_Stradale__c = 'a6a3O000000RhyvQAC';
                ubi.AQP_Latitudine__c = '40.27328';
                ubi.AQP_Longitutine__c = '18.04844';
                ubi.AQP_Reparto__c = 'a6h3O0000004vaZQAQ';
                ubi.AQP_Stradario__c = 'a739O000000JzZZQA0';
                ubi.AQP_Tipo_Impianto__c = 'Idrico';
                ubi.AQP_Via__c = 'mazzini';
                ubi.Civico__c = '15';
                ubi.Impianto__c = '1';
                ubList.add(ubi);
            }
            insert ubList;

            return true;
        } catch (Exception e) {
            return false;
        }
    }

    @AuraEnabled
    public static Boolean getActiveMatrix() {
        List<CalculationMatrixRow> matrixRowList = [SELECT Id, CalculationMatrixVersion.CalculationMatrix.Name, CalculationMatrixVersion.IsEnabled, InputData, OutputData FROM CalculationMatrixRow WHERE CalculationMatrixVersion.IsEnabled = TRUE AND CalculationMatrixVersion.CalculationMatrix.Name = 'AQP Operation Matrix'];
        if (matrixRowList.isEmpty()) {
            return false;
        }
        return true;
    }

    @AuraEnabled
    public static List<OperationRowMatrix> getProcessoMatrixRows(String processoName) {
        List<CalculationMatrixRow> matrixRowList = [SELECT Id, CalculationMatrixVersion.CalculationMatrix.Name, CalculationMatrixVersion.IsEnabled, InputData, OutputData FROM CalculationMatrixRow WHERE CalculationMatrixVersion.IsEnabled = TRUE AND CalculationMatrixVersion.CalculationMatrix.Name = 'AQP Operation Matrix'];
        List<OperationRowMatrix> opRowList = new List<OperationRowMatrix>();
        for (CalculationMatrixRow row : matrixRowList) {
            OperationRowInput inputSerialize = (OperationRowInput) JSON.deserialize(row.InputData, OperationRowInput.class);
            if (inputSerialize.Processo.equalsIgnoreCase(processoName)) {
                OperationRowOutput outputSerialize = (OperationRowOutput) JSON.deserialize(row.OutputData, OperationRowOutput.class);
                OperationRowMatrix opRow = new OperationRowMatrix();
                opRow.rowId = row.Id;
                opRow.inputData = inputSerialize;
                opRow.outputData = outputSerialize;
                opRowList.add(opRow);
            }
        }
        return opRowList;
    }

    @AuraEnabled
    public static String createMigrationCase(String engineRow, Boolean creaMigrato, Boolean creaUlterioriDettagli, Boolean associaAccount) {
        OperationRow op = (OperationRow) JSON.deserialize(engineRow, OperationRow.class);

        //START SCRIPT
        String processo = op.Processo;
        String fase = op.Fase;
        String ordineOperazione = op.OrdineOperazione;
        String faseSuccessiva = op.FaseSuccessiva;
        String operazioneSuccessiva = op.OperazioneSuccessiva;
        String parametri = op.Parametri;
        Decimal Step = Integer.valueOf(op.Step);
        String azione = op.Azione;
        String tipoAzione = op.TipoAzione;

        List<AQP_Tassonomia__c> taxList = [SELECT id, AQP_Macrocategoria__c, AQP_Categoria__c, AQP_Sottocategoria__c FROM AQP_Tassonomia__c WHERE Processo__c = :processo];

        if (!taxList.isEmpty()) {
            Case c = new Case();
            c.AQP_Macrocategoria__c = taxList[0].AQP_Macrocategoria__c;
            c.AQP_Categoria__c = taxList[0].AQP_Categoria__c;
            c.AQP_Sottocategoria__c = taxList[0].AQP_Sottocategoria__c;
            c.AQP_Processo__c = processo;
            c.AQP_Fase__c = fase;
            c.AQP_OrdineOperazione__c = ordineOperazione;
            c.AQP_Fase_Successiva__c = faseSuccessiva;
            c.AQP_Operazione_Successiva__c = operazioneSuccessiva;
            c.AQP_Step__c = Step;
            c.Status = 'Creato';
            c.AQP_Migrato__c = creaMigrato;
            //c.AQP_Firma_Contratto_Geocall__c = 'SI';

            if (associaAccount == true) {
                List<Account> randomAccount = [SELECT id, AQP_Business_Partner__c FROM account WHERE AQP_Business_Partner__c != NULL LIMIT 11];
                if (!randomAccount.isEmpty()) {
                    Integer randomNumber = Integer.valueof((Math.random() * 10));
                    c.AccountId = randomAccount[randomNumber].Id;
                    List<Account> caAccount = [SELECT id, AQP_Business_Partner__c FROM account WHERE ParentId = :randomAccount[randomNumber].Id];
                    if (!caAccount.isEmpty()) {
                        c.AQP_BillingAccount__c = caAccount[0].Id;
                    }

                    List<Contact> contactList = [SELECT Id FROM Contact WHERE AccountId = :randomAccount[randomNumber].Id];
                    if (!contactList.isEmpty()) {
                        c.ContactId = contactList[0].Id;
                    }
                }
            }

            insert c;

            Task t = new Task();
            t.AQP_Azione__c = azione;
            t.AQP_Fase__c = fase;
            t.AQP_Fase_Successiva__c = faseSuccessiva;
            t.AQP_OrdineOperazione__c = ordineOperazione;
            t.AQP_Operazione_Successiva__c = operazioneSuccessiva;
            t.AQP_Parametri__c = parametri;
            t.AQP_Tipo_Azione__c = tipoAzione;
            t.WhatId = c.Id;
            t.RecordTypeId = Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get('AQP_Task_Motore').getRecordTypeId();
            t.Subject = azione;

            insert t;

            if (creaUlterioriDettagli == true) {
                List<AQP_Ulteriori_Dettagli__c> udList = [SELECT Id FROM AQP_Ulteriori_Dettagli__c WHERE AQP_Case__c = :c.Id];
                if (!udList.isEmpty()) {
                    List<AQP_Reparti__c> reparto = [SELECT Id FROM AQP_Reparti__c WHERE AQP_Comune__c = :'COPERTINO'];
                    List<AQP_Comune_Catastale__c> comuneCatastale = [SELECT Id FROM AQP_Comune_Catastale__c WHERE Name = :'COPERTINO'];

                    AQP_Ulteriori_Dettagli__c udRecord = udList[0];
                    udRecord.AQP_Desc_Tipo_Impianto__c = 'IDSE';
                    udRecord.AQP_Codice__c = 'C978';
                    udRecord.AQP_Comune__c = comuneCatastale[0].Id;
                    //udRecord.AQP_ComuneConcessione__c = 'a7H7a000000Rx4zEAC';
                    //udRecord.AQP_Dal_Comune__c = 'a7H7a000000Rx4zEAC';
                    //udRecord.AQP_Data_rilascio_AUA__c = Date.valueOf('2023-08-07');
                    udRecord.AQP_Data_rilascio_concessione__c = Date.valueOf('2023-08-07');
                    udRecord.AQP_Dettaglio_Uso_Domestico__c = '010_DOMESTICO';
                    udRecord.AQP_Di_essere__c = '1';
                    udRecord.AQP_Essere_dal__c = Date.valueOf('2023-09-04');
                    udRecord.AQP_Foglio_di_mappa__c = '4';
                    udRecord.AQP_Il__c = Date.valueOf('2023-08-07');
                    udRecord.AQP_Immobile__c = '2';
                    udRecord.AQP_Moduli_Impegnativi_Contr_Nr__c = 1;
                    udRecord.AQP_Non_Disalimentabile__c = 'NO';
                    udRecord.AQP_Nr_Autorizzazione__c = '5788';
                    //udRecord.AQP_Nr_Autorizzazione_AUA__c = '890';
                    udRecord.AQP_Nr_Componenti_familiari__c = 4;
                    udRecord.AQP_Nr_Concessione_edilizia__c = '45566';
                    udRecord.AQP_Particella__c = '6';
                    udRecord.AQP_Sezione_urbana__c = 'U';
                    udRecord.AQP_Stato__c = 'Chiuso';
                    udRecord.AQP_Subalterno_particella__c = '8';
                    udRecord.AQP_Tipo_allaccio_da_realizzare__c = reparto[0].Id;
                    udRecord.AQP_Tipo_Richiesta__c = '2';
                    udRecord.AQP_Uso_Servizio__c = '010_DOMESTICO';
                    udRecord.AQP_Impianto__c = '1';
                    udRecord.AQP_Tipo_allaccio_da_realizzare__c = 'I';
                    //udRecord.AQP_Tipo_Impianto__c = 'Idrico';

                    update udRecord;

                    AQP_Ubicazione_Impianto__c ubImpianto = new AQP_Ubicazione_Impianto__c();
                    ubImpianto.AQP_Ulteriori_Dettagli__c = udRecord.Id;
                    ubImpianto.AQP_Reparto__c = reparto[0].Id;
                    ubImpianto.AQP_Longitutine__c = '18.050952';
                    ubImpianto.AQP_Latitudine__c = '40.266657';
                    ubImpianto.AQP_Tipo_Impianto__c = 'Idrico';
                    insert ubImpianto;
                }
            }

            Map<String, Object> ipInputAuto = new Map<String, Object>();
            Map<String, Object> ipOptions = new Map<String, Object>();
            ipInputAuto.put('caseId', c.Id);
            Map<String, Object> ipOutputAuto = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService('AQP_Motore_Automatico', ipInputAuto, ipOptions);

            return c.Id;
        }

        return 'KO';
    }

    @AuraEnabled
    public static Boolean invokeValidation(String caseNumberInput) {
        Boolean success = true;
        try {
            List<Case> caseList = [
                SELECT Id, AQP_Processo__c, AQP_Fase__c, AQP_OrdineOperazione__c, AQP_Validazioni_Migrazione__c, AQP_Warning_Migrazione__c
                FROM Case
                WHERE AQP_Ticket_Id__c = :caseNumberInput
            ];

            if (!caseList.isEmpty()) {
                Case c = caseList[0];

                System.debug('Fase: ' + c.AQP_Fase__c);
                System.debug('Ordine: ' + c.AQP_OrdineOperazione__c);
                System.debug('Processo: ' + c.AQP_Processo__c);

                List<Validazione__c> validationList = [
                    SELECT Id, Fase__c, Operazione__c, Parametri__c, Validazione__c, FaseSuccessiva__c, OperazioneSuccessiva__c, AQP_Processo__c, AQP_Sequenza__c
                    FROM Validazione__c
                    WHERE AQP_Processo__c = :c.AQP_Processo__c AND Fase__c <= :c.AQP_Fase__c
                ];
                System.debug('ListaValidazioni: ' + validationList);
                if (!validationList.isEmpty()) {
                    List<AQP_ApexEngineValidation.Validazione> validationObjectList = new List<AQP_ApexEngineValidation.Validazione>();
                    for (Validazione__c val : validationList) {
                        AQP_ApexEngineValidation.Validazione tempVal = new AQP_ApexEngineValidation.Validazione();
                        tempVal.Validazione = val.Validazione__c;
                        tempVal.Processo = val.AQP_Processo__c;
                        tempVal.Fase = val.Fase__c;
                        tempVal.Operazione = val.Operazione__c;
                        tempVal.Parametri = val.Parametri__c;
                        tempVal.Id = val.Id;
                        validationObjectList.add(tempVal);
                    }

                    String methodName = 'BatchValidazioni';
                    Map<String, Object> inputs = new Map<String, Object>();
                    inputs.put('caseId', c.Id);
                    inputs.put('ListaValidazioni', (validationObjectList));
                    Map<String, Object> output = new Map<String, Object>();
                    Map<String, Object> options = new Map<String, Object>();

                    AQP_ApexEngineValidation buildClass = new AQP_ApexEngineValidation();
                    buildClass.invokeMethod(methodName, inputs, output, options);
                    String validationString = '';
                    if (output.containsKey('risultato')) {
                        List<Map<String, Object>> risultati = (List<Map<String, Object>>) output.get('risultato');
                        for (Map<String, Object> mapResult : risultati) {
                            if (mapResult.containsKey('DescrErrore')) {
                                validationString += '\u2022' + 'Validazione: ' + mapResult.get('DescrErrore') + ';';
                            }
                        }
                    }
                    if (String.isNotBlank(validationString)) {
                        String validationStringSenzaCapo = validationString.replaceAll('\\r?\\n', '');
                        String validationFormatatta = validationStringSenzaCapo.replaceAll(';', '\n');
                        System.debug('ValidationString: ' + validationFormatatta);
                        c.AQP_Validazioni_Migrazione__c = validationFormatatta;
                        c.AQP_Warning_Migrazione__c = true;
                    } else if (c.AQP_Warning_Migrazione__c == true) {
                        c.AQP_Validazioni_Migrazione__c = null;
                        c.AQP_Warning_Migrazione__c = false;
                    }
                    update caseList;
                }
            }
        } catch (Exception ex) {
            System.debug('Exception : ' + ex.getMessage() + ' at line : ' + ex.getLineNumber());
            success = false;
        }
        return success;
    }

    public class OperationRowInput {
        //* IN
        @AuraEnabled
        public String Processo;
        @AuraEnabled
        public String CanaleIngresso;
        @AuraEnabled
        public String Fase;
        @AuraEnabled
        public String OrdineOperazione;
    }

    public class OperationRowOutput {
        //*OUT
        @AuraEnabled
        public String LabelAzione;
        @AuraEnabled
        public String Azione;
        @AuraEnabled
        public String Parametri;
        @AuraEnabled
        public String TipoAzione;
        @AuraEnabled
        public String FaseSuccessiva;
        @AuraEnabled
        public String OperazioneSuccessiva;
        @AuraEnabled
        public String Step;
        @AuraEnabled
        public String IndicatoreArera;
    }

    public class OperationRowMatrix {
        @AuraEnabled
        public String rowId;
        @AuraEnabled
        public OperationRowInput inputData;
        @AuraEnabled
        public OperationRowOutput outputData;
    }
}