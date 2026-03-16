/**
 * Created by Pi.Fiumara on 27/06/2023.
 */

public with sharing class CaseCreatePDFController {
    @AuraEnabled
    public static String createPDFCase(Id caseId) {
        System.debug('DentrocreatePDFCase');
        List<Case> cList = [SELECT Id,CaseNumber FROM Case WHERE Id=:caseId AND PDF_Generato__c = FALSE];
        Id documentTemplateIdSingle = [Select Id from vlocity_cmt__DocumentTemplate__c where Name = 'docTemplLettereManutenzioneContatoreV4'].Id;
        System.debug('cList: '+cList);
        System.debug('cList: '+caseId);
        if (!cList.isEmpty()) {
            Map<String, Object> response = (Map<String, Object>)vlocity_cmt.IntegrationProcedureService.runIntegrationService('DocumentServiceGateway_DocGeneration',
                    new Map<String, Object>{
                            'keepIntermediate' => false,
                            'objectId' => cList[0].Id,
                            'returnAsPdf' => false,
                            'templateId' => documentTemplateIdSingle,
                            'title' => 'Lettera: '+cList[0].CaseNumber,
                            'outputFileFormat' => 'pdf',
                            'contextId' => cList[0].Id
                    }, new Map<String, Object>());
            System.debug('Response '+response);
            System.debug('Parameters '+cList[0].Id+' '+cList[0].CaseNumber+' '+documentTemplateIdSingle);
            if(response.get('isSuccessfulTransaction')==true){
                cList[0].AQP_TechSkip__c = true;
                cList[0].PDF_Generato__c = true;
                update cList[0];
            }
            else{
                return (String) response.get('errorMessage');
            }
    }
        System.debug('Return Successo');
        return 'Successo';
    }

    @AuraEnabled
    public static String getPDF(Id caseId) {
        List<ContentDocumentLink> pdfIdList = new List<ContentDocumentLink>();
        Id pdfId = null;
        Id casePadreId = null;
        System.debug('DentrocreatePDFCase');
        List<Case> cList = [SELECT Consumi_non_in_linea_case__c  FROM Case WHERE Id=:caseId];
        if(!cList.isEmpty() && cList?.size()>0){
            casePadreId = cList[0].Consumi_non_in_linea_case__c;
            if(casePadreId!=null){
            	pdfIdList = [Select Id, LinkedEntityId, ContentDocumentId, IsDeleted, SystemModstamp, ShareType, Visibility from ContentDocumentLink where LinkedEntityId =:casePadreId];
            }
            if(!pdfIdList.isEmpty() && pdfIdList?.size()>0){
                pdfId = pdfIdList[0].ContentDocumentId;
            }
        }
        return pdfId;
    }
}