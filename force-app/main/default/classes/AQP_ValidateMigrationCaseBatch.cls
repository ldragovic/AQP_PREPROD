public with sharing class AQP_ValidateMigrationCaseBatch implements Database.Batchable<sObject>, Database.Stateful, Database.AllowsCallouts {
    String query;
    Boolean allMigratedCase = false;
    String statoChiuso = AQP_Constants.CASE_STATO_CHIUSO;
    List<String> caseIdList = new List<String>();

    public AQP_ValidateMigrationCaseBatch(Boolean allCase) {
        allMigratedCase = allCase;
    }

    public Database.QueryLocator start(Database.BatchableContext BC) {
        if (allMigratedCase) {
            String faseDaEscludere = '1';
            query = 'SELECT Id,AQP_Processo__c,AQP_Fase__c,AQP_Validazioni_Migrazione__c, AQP_Warning_Migrazione__c FROM CASE WHERE AQP_Migrato__c=true AND Status!=:statoChiuso AND AQP_Fase__c!=:faseDaEscludere';
        } else if (!caseIdList.isEmpty()) {
            query = 'SELECT Id,AQP_Processo__c,AQP_Fase__c,AQP_Validazioni_Migrazione__c, AQP_Warning_Migrazione__c FROM CASE WHERE Id IN : caseIdList';
        }
        return Database.getQueryLocator(query);
    }

    public void execute(Database.BatchableContext BC, List<Case> scope) {
        List<String> validationToExclude = new List<String>{ 'chiusuraCase', 'emissioneFatturaRequired', 'checkPECLetteraOnClousure' };
        for (Case c : scope) {
            List<Validazione__c> validationList = [
                SELECT Id, Fase__c, Operazione__c, Parametri__c, Validazione__c, FaseSuccessiva__c, OperazioneSuccessiva__c, AQP_Processo__c, AQP_Sequenza__c
                FROM Validazione__c
                WHERE AQP_Processo__c = :c.AQP_Processo__c AND Fase__c <= :c.AQP_Fase__c AND Validazione__c NOT IN :validationToExclude
            ];
            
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
                            if (!validationString.contains('\u2022' + 'Validazione: ' + mapResult.get('DescrErrore') + ';')) {
                                validationString += '\u2022' + 'Validazione: ' + mapResult.get('DescrErrore') + ';';
                            }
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
            }
        }
        update scope;
    }

    public void finish(Database.BatchableContext BC) {
    }
}