/**
 * Created by Pi.Fiumara on 27/06/2023.
 */

public with sharing class CaseCreatePDFController {
    @AuraEnabled
    public static String createPDFCase(Id caseId) {
        Id recordId = Id.valueOf(caseId);
        Schema.SObjectType objType = recordId.getSObjectType();
        if (objType == Case.SObjectType) {
            System.debug('È un Case!');
            List<Case> cList = [SELECT Id, CaseNumber, AQP_Tassonomia__r.AQP_PDF_Automatico__c FROM Case WHERE Id = :caseId AND PDF_Generato__c = FALSE];
            Id documentTemplateIdSingle = cList[0].AQP_Tassonomia__r.AQP_PDF_Automatico__c;
            if (!cList.isEmpty()) {
                Map<String, Object> response = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService('DocumentServiceGateway_DocGeneration', new Map<String, Object>{ 'keepIntermediate' => false, 'objectId' => cList[0].Id, 'returnAsPdf' => false, 'templateId' => documentTemplateIdSingle, 'title' => 'Lettera: ' + cList[0].CaseNumber, 'outputFileFormat' => 'pdf', 'contextId' => cList[0].Id }, new Map<String, Object>());
                if (response.get('isSuccessfulTransaction') == true) {
                    cList[0].AQP_TechSkip__c = true;
                    cList[0].PDF_Generato__c = true;
                    update cList[0];
                } else {
                    return (String) response.get('errorMessage');
                }
            }
        } else {
            Consumi_non_in_linea_case__c caseConsumi = [SELECT id FROM Consumi_non_in_linea_case__c WHERE id = :caseId];
            Id documentTemplateIdMulti = [SELECT Id FROM vlocity_cmt__DocumentTemplate__c WHERE Name = 'docTemplLettereManutenzioneContatoreMultiV3'][0].Id;
            Map<String, Object> responseMulti = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService('DocumentServiceGateway_DocGeneration', new Map<String, Object>{ 'keepIntermediate' => false, 'objectId' => caseConsumi.Id, 'returnAsPdf' => false, 'templateId' => documentTemplateIdMulti, 'title' => 'Consumi non in linea PDF', 'outputFileFormat' => 'pdf', 'contextId' => caseConsumi.Id }, new Map<String, Object>());
            if (responseMulti.get('isSuccessfulTransaction') != true) {
                return 'Errore nella generazione del PDF';
            }
        }
        return 'Successo';
    }

    @AuraEnabled
    public static String getPDF(Id caseId) {
        List<ContentDocumentLink> pdfIdList = new List<ContentDocumentLink>();
        Id pdfId = null;
        Id casePadreId = null;
        Id recordId = Id.valueOf(caseId);
        Schema.SObjectType objType = recordId.getSObjectType();
        if (objType == Case.SObjectType) {
            System.debug('DentrocreatePDFCase');
            List<Case> cList = [SELECT Consumi_non_in_linea_case__c FROM Case WHERE Id = :caseId];
            if (!cList.isEmpty() && cList?.size() > 0) {
                casePadreId = cList[0].Consumi_non_in_linea_case__c;
                if (casePadreId != null) {
                    pdfIdList = [SELECT Id, LinkedEntityId, ContentDocumentId, IsDeleted, SystemModstamp, ShareType, Visibility FROM ContentDocumentLink WHERE LinkedEntityId = :casePadreId];
                }
                if (!pdfIdList.isEmpty() && pdfIdList?.size() > 0) {
                    pdfId = pdfIdList[0].ContentDocumentId;
                }
            }
        } else {
            casePadreId = caseId;
            if (casePadreId != null) {
                pdfIdList = [SELECT Id, LinkedEntityId, ContentDocumentId, IsDeleted, SystemModstamp, ShareType, Visibility FROM ContentDocumentLink WHERE LinkedEntityId = :casePadreId];
            }
            if (!pdfIdList.isEmpty() && pdfIdList?.size() > 0) {
                pdfId = pdfIdList[0].ContentDocumentId;
            }
        }

        return pdfId;
    }
}