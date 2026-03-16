/**
 * Created by A.Musto on 22/03/2024.
 */

public without sharing class AQP_StampaRicevutaController {
    @AuraEnabled
    public static Boolean stampaRicevuta(String caseId, String docTemplateName) {
        List<Case> caseList = [SELECT AQP_TICKET_ID__c FROM Case WHERE Id = :caseId];
        System.debug('caseList: ' + caseList);
        if (caseList.isEmpty()) {
            AQP_ErrorLogUtility.createErrorLog('AQP_StampaRicevutaController', 'stampaRicevuta', 'caseId = ' + caseId + '; docTemplateName = ' + docTemplateName, 'Nessun Case trovato con il seguente Id', '12', 'AQP_Log_RT');
            return false;
        }
        Case c = caseList[0];
        String titoloFile = 'Ricevuta per il ticket - ' + c.AQP_TICKET_ID__c;
        List<vlocity_cmt__DocumentTemplate__c> tempList = [SELECT Id FROM vlocity_cmt__DocumentTemplate__c WHERE Name = :docTemplateName LIMIT 1];
        System.debug('tempList: ' + tempList);
        if (tempList.isEmpty()) {
            AQP_ErrorLogUtility.createErrorLog('AQP_StampaRicevutaController', 'stampaRicevuta', 'caseId = ' + caseId + '; docTemplateName = ' + docTemplateName, 'Nessun Template trovato con il seguente Nome : ' + docTemplateName, '20', 'AQP_Log_RT');
            return false;
        }
        vlocity_cmt__DocumentTemplate__c template = tempList[0];
        System.debug('Prima di chiamare IP');
        Map<String, Object> response = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService('DocumentServiceGateway_DocGeneration', new Map<String, Object>{ 'keepIntermediate' => false, 'objectId' => c.Id, 'returnAsPdf' => false, 'templateId' => template.Id, 'title' => titoloFile, 'outputFileFormat' => 'docx', 'contextId' => c.Id }, new Map<String, Object>());
        System.debug('response: ' + response);
        System.debug('Dopo di chiamare IP');
        if ((Boolean) response.get('isSuccessfulTransaction') == false) {
            AQP_ErrorLogUtility.createErrorLog('AQP_StampaRicevutaController', 'stampaRicevuta', 'caseId = ' + caseId + '; docTemplateName = ' + docTemplateName, 'Errore nell\'Integration Procedure DocumentServiceGateway_DocGeneration', '24', 'AQP_Log_RT');
            return false;
        } else {
            AQP_DettagliDocumentGeneration__c dettagli = new AQP_DettagliDocumentGeneration__c(Reference_Object__c = c.Id, Title__c = titoloFile, ContextId__c = c.Id, Job_Id__c = (String) response.get('jobId'), TemplateId__c = template.Id);
            insert dettagli;
        }
        return true;
    }

    @AuraEnabled
    public static String getRicevutaContentDocumentId(String caseId) {
        List<Case> caseList = [SELECT AQP_TICKET_ID__c FROM Case WHERE Id = :caseId];
        System.debug('caseList: ' + caseList);
        if (caseList.isEmpty()) {
            AQP_ErrorLogUtility.createErrorLog('AQP_StampaRicevutaController', 'getRicevutaContentDocumentId', 'caseId = ' + caseId, 'Nessun Case trovato con il seguente Id', '46', 'AQP_Log_RT');
            return 'error';
        }

        Case c = caseList[0];
        String titoloFile = 'Ricevuta per il ticket - ' + c.AQP_TICKET_ID__c;

        List<ContentDocument> cdList = [SELECT Id FROM ContentDocument WHERE Title = :titoloFile ORDER BY LastModifiedDate DESC LIMIT 1];
        if (cdList.isEmpty()) {
            AQP_ErrorLogUtility.createErrorLog('AQP_StampaRicevutaController', 'getRicevutaContentDocumentId', 'caseId = ' + caseId, 'Nessun File trovato con il seguente titolo: ' + titoloFile, '56', 'AQP_Log_RT');
            return 'error';
        }

        return cdList[0].Id;
    }
}