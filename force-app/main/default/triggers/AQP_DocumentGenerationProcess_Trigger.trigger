trigger AQP_DocumentGenerationProcess_Trigger on DocumentGenerationProcess(after update) {
    Skip_DocumentGenerationProcess_Trigger__c skip = [SELECT AQP_SkipTriggerBoolean__c FROM Skip_DocumentGenerationProcess_Trigger__c];

    if (skip != null && skip.AQP_SkipTriggerBoolean__c == false) {
        if (Trigger.isUpdate && Trigger.isAfter) {
            if (Trigger.old.get(0).ResponseText != Trigger.new.get(0).ResponseText) {
                Map<String, Object> mapResponse = (Map<String, Object>) JSON.deserializeUntyped(Trigger.new.get(0).RequestText);
                List<AQP_DettagliDocumentGeneration__c> dettagliList = [SELECT id, Title__c, Type__c, ContextId__c, AQP_IdClasse__c, AQP_IdTitolo__c FROM AQP_DettagliDocumentGeneration__c WHERE Job_Id__c = :Trigger.new.get(0).Id LIMIT 1];
                AQP_DettagliDocumentGeneration__c dettagli;
                if (dettagliList.size() > 0) {
                    dettagli = dettagliList.get(0);
                }
                if (dettagli != null) {
                    dettagli.Title__c = (String) mapResponse.get('title');
                    dettagli.ContentId__c = Trigger.new.get(0).ResponseText;
                    update dettagli;
                    List<ContentVersion> cv = [SELECT ContentDocumentId FROM ContentVersion WHERE id = :dettagli.ContentId__c];
                    if (cv.size() > 0) {
                        List<ContentDocumentLink> cdl = [SELECT Id FROM ContentDocumentLink WHERE LinkedEntityId = :dettagli.ContextId__c AND ContentDocumentId = :cv[0].ContentDocumentId LIMIT 1];
                        if (!cdl.isEmpty()) {
                            cdl[0].Visibility = 'AllUsers';
                            update cdl;
                        }
                    }

                    /** [START MOD FI 26/03/2024-14:28]  @Author:f.irrissuto@almaviva.it @Description: generaDocumento BG-001061  **/
                    if (dettagli.Type__c == 'UPLOAD_DOC_ARCO') {
                        AQP_Comunicazioni__c com = new AQP_Comunicazioni__c();
                        com.RecordTypeId = AQP_Constants.COMUNICAZIONI_ARCO_RECORDTYPEID;
                        com.AQP_Case__c = dettagli.ContextId__c;
                        com.AQP_Stato__c = AQP_Constants.COMUNICAZIONE_STATO_DA_INVIARE;
                        insert com;
                        AQP_AllegatiComunicazioni__c allcom = new AQP_AllegatiComunicazioni__c();
                        allcom.Name = dettagli.Title__c;
                        allcom.AQP_Comunicazioni__c = com.Id;
                        Id contVersionId = dettagli.ContentId__c;
                        allcom.AQP_ContentVersion__c = contVersionId;
                        allcom.AQP_IdClasse__c = dettagli.AQP_IdClasse__c;
                        allcom.AQP_IdTitolo__c = dettagli.AQP_IdTitolo__c;
                        insert allcom;
                    }
                    /** [END MOD FI]  @Author:f.irrissuto@almaviva.it @Description: generaDocumento BG-001061 **/
                }
            }
        }
    }

}