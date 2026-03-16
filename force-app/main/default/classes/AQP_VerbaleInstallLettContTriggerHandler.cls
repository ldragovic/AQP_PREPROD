/**
 * @description Utility class for AQP_VerbaleInstallLettCont__c after Trigger operations (AQP_VerbaleInstallLettCont)
 *              Test Class: AQP_VerbaleInstallLettContTriggHdlr_Test
 * @author      Raffaele Granato
 * @since       2023-07-14
 */
public class AQP_VerbaleInstallLettContTriggerHandler extends AQP_TriggerHandlerBase {
    private static AQP_VerbaleInstallLettContTriggerHandler singleton;
    public static AQP_VerbaleInstallLettContTriggerHandler instance {
        get {
            if (singleton == null) {
                singleton = new AQP_VerbaleInstallLettContTriggerHandler();
            }
            return singleton;
        }
    }

    protected override void handleBeforeInsert() {
        try {
            List<AQP_VerbaleInstallLettCont__c> triggerNew = Trigger.new;
            Set<Id> idCases = new Set<Id>();
            for (AQP_VerbaleInstallLettCont__c verbale : triggerNew) {
                idCases.add(verbale.AQP_Case__c);
            }
            List<AQP_VerbaleInstallLettCont__c> listCheckOtherVerbale = [
                SELECT Id, Name, AQP_Case__c, AQP_Case__r.CaseNumber
                FROM AQP_VerbaleInstallLettCont__c
                WHERE AQP_Case__c IN :idCases AND AQP_Status__c != 'Chiuso'
            ];
            //Map<Id, List<AQP_VerbaleInstallLettCont__c>> mapCasesWithVerbale = new Map<Id, List<AQP_VerbaleInstallLettCont__c>>();
            //for (AQP_VerbaleInstallLettCont__c verbale : listCheckOtherVerbale) {
            //    if (mapCasesWithVerbale.containsKey(verbale.AQP_Case__c)) {
            //        mapCasesWithVerbale.get(verbale.AQP_Case__c).add(verbale);
            //    } else {
            //        mapCasesWithVerbale.put(verbale.AQP_Case__c, new List<AQP_VerbaleInstallLettCont__c>{ verbale });
            //    }
            //}
            if (!listCheckOtherVerbale.isEmpty()) {
                for (AQP_VerbaleInstallLettCont__c verbale : triggerNew) {
                    verbale.addError('Non è possibile creare un nuovo verbale. Ci sono verbali ancora in stato Aperto.');
                }
                return;
            }
            Set<Id> setContentDocumentIds = new Set<Id>();
            for (ContentDocumentLink cdl : [SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId IN :idCases]) {
                setContentDocumentIds.add(cdl.ContentDocumentId);
            }
            delete [SELECT Id FROM ContentDocument WHERE Id IN :setContentDocumentIds];
        } catch (Exception ex) {
            AQP_ErrorLogUtility.createErrorLog('AQP_VerbaleInstallLettContTriggerHandler', 'beforeInsert', '', ex.getMessage(), String.valueOf(ex.getLineNumber()), 'AQP_Log_RT');
        }
    }

    protected override void handleAfterInsert() {
        try {
            List<AQP_VerbaleInstallLettCont__c> triggerNew = Trigger.new;
            List<AQP_VerbaleInstallLettCont__c> triggerGeneratePDF = new List<AQP_VerbaleInstallLettCont__c>();
            for (AQP_VerbaleInstallLettCont__c verbale : triggerNew) {
                if ('Chiuso'.equalsIgnoreCase(verbale.AQP_Status__c)) {
                    triggerGeneratePDF.add(verbale);
                }                
            }
            if (!triggerGeneratePDF.isEmpty()) {
                generatePDF(triggerGeneratePDF);
            }
        } catch(Exception ex) {

        }
    }

    protected override void handleAfterUpdate() {
        generatePDF(Trigger.new);
    }

    private static void generatePDF(List<AQP_VerbaleInstallLettCont__c> verbaleList) {
        try {
            List<AQP_VerbaleInstallLettCont__c> triggerNew = verbaleList;
            Id documentTemplateIdSingle = [
                SELECT Id
                FROM vlocity_cmt__DocumentTemplate__c
                WHERE Name = :AQP_Constants.TEMPLATE_VERBALE_INST_LETT_CONTA
            ]
            .Id;
            Set<Id> idCases = new Set<Id>();
            for (AQP_VerbaleInstallLettCont__c verbale : triggerNew) {
                idCases.add(verbale.AQP_Case__c);
            }
            Map<Id, Case> mapCases = new Map<Id, Case>(
                [
                    SELECT Id, AQP_Testo_Tassonomia__c, CaseNumber, RecordTypeId
                    FROM Case
                    WHERE Id IN :idCases
                ]
            );
            for (AQP_VerbaleInstallLettCont__c verbale : triggerNew) {
                if (mapCases.containsKey(verbale.AQP_Case__c) && (AQP_Constants.TASSONOMIA_LSRL.equalsIgnoreCase(mapCases.get(verbale.AQP_Case__c).AQP_Testo_Tassonomia__c) || AQP_Constants.TASSONOMIA_FORN_OCC.equalsIgnoreCase(mapCases.get(verbale.AQP_Case__c).AQP_Testo_Tassonomia__c)) && (AQP_Constants.letturazione_RecordTypeID.equals(mapCases.get(verbale.AQP_Case__c).RecordTypeId) || AQP_Constants.fornituraOccasionale_RecordTypeId.equals(mapCases.get(verbale.AQP_Case__c).RecordTypeId)) && 'Chiuso'.equalsIgnoreCase(verbale.AQP_Status__c)) {
                    Map<String, Object> response = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService('DocumentServiceGateway_DocGeneration', new Map<String, Object>{ 'keepIntermediate' => false, 'objectId' => verbale.AQP_Case__c, 'returnAsPdf' => false, 'templateId' => documentTemplateIdSingle, 'title' => 'Verbale Lettura Contatore: ' + mapCases.get(verbale.AQP_Case__c).CaseNumber, 'outputFileFormat' => 'pdf', 'contextId' => verbale.Id }, new Map<String, Object>());
                    if ((Boolean) response.get('isSuccessfulTransaction')) {
                        mapCases.get(verbale.AQP_Case__c).PDF_Generato__c = true;
                        // //Ribaltamento info per la generazione dei docomenti - Carmine Calvanese
                        // AQP_DettagliDocumentGeneration__c dettagli = new AQP_DettagliDocumentGeneration__c(Reference_Object__c = verbale.AQP_Case__c, ContextId__c = verbale.Id, Job_Id__c = (String) response.get('jobId'), TemplateId__c = documentTemplateIdSingle);
                        // insert dettagli;
                    } else {
                        mapCases.get(verbale.AQP_Case__c).PDF_Generato__c = false;
                        mapCases.get(verbale.AQP_Case__c).AQP_PDF_Generate_KO_Description__c = String.valueOf(response.get('errorMessage'));
                    }
                }
            }
            update mapCases.values();
        } catch (Exception ex) {
            AQP_ErrorLogUtility.createErrorLog('AQP_VerbaleInstallLettContTriggerHandler', 'generatePDF', '', ex.getMessage(), String.valueOf(ex.getLineNumber()), 'AQP_Log_RT');
        }
    }
}