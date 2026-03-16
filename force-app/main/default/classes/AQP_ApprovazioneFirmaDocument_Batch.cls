public class AQP_ApprovazioneFirmaDocument_Batch implements Database.Batchable<sObject> {
    public List<String> idCases { get; set; }

    public AQP_ApprovazioneFirmaDocument_Batch(List<String> caseIdReference) {
        idCases = caseIdReference;
    }

    public Database.QueryLocator start(Database.BatchableContext BC) {
        String idCase = idCases.get(0);
        //string query =
        //    'SELECT id, Reference_Object__c, TemplateId__c, ContextId__c, Title__c, ContentId__c, AQP_Stato__c FROM AQP_DettagliDocumentGeneration__c WHERE Reference_Object__c = \'' +
        //    idCase +
        //    '\' AND AQP_Stato__c = \'Da Processare\'';
        return Database.getQueryLocator(
            [
                SELECT id, Reference_Object__c, TemplateId__c, ContextId__c, Title__c, ContentId__c, AQP_Stato__c
                FROM AQP_DettagliDocumentGeneration__c
                WHERE Reference_Object__c = :idCase AND AQP_Stato__c = 'Da Processare'
            ]
        );
    }

    public void execute(Database.BatchableContext BC, List<AQP_DettagliDocumentGeneration__c> scope) {
        List<String> contentIdList = new List<String>();
        for (AQP_DettagliDocumentGeneration__c genInfo : scope) {
            contentIdList.add(genInfo.ContentId__c);
        }
        List<AQP_ApprovazioneLettera__c> appActiveOnCase = [
            SELECT id
            FROM AQP_ApprovazioneLettera__c
            WHERE AQP_Case__c = :idCases.get(0) AND AQP_Stato_Richiesta__c = 'Firma Documenti In Corso'
            LIMIT 1
        ];
        List<AQP_Allegati_Lettera__c> allegato = [
            SELECT id, AQP_idContentVersion__c, AQP_idDocumento__c, AQP_idFascicolo__c, AQP_ContentId__C
            FROM AQP_Allegati_Lettera__c
            WHERE AQP_Approvazione_Lettera__r.AQP_Case__c = :idCases.get(0) AND AQP_Approvazione_Lettera__c = :appActiveOnCase.get(0).Id
        ];

        Map<String, AQP_Allegati_Lettera__c> mapAllegati = new Map<String, AQP_Allegati_Lettera__c>();
        for (AQP_Allegati_Lettera__c a : allegato) {
            if (a.AQP_ContentId__c != null) {
                mapAllegati.put(a.AQP_ContentId__c, a);
            }
        }

        List<AQP_DettagliDocumentGeneration__c> deleteDettagliList = new List<AQP_DettagliDocumentGeneration__c>();
        List<AQP_DettagliDocumentGeneration__c> newDettagliList = new List<AQP_DettagliDocumentGeneration__c>();

        if (scope.size() == 0) {
            List<Case> casi = [SELECT Id, CaseNumber, AQP_Tassonomia__r.AQP_Template_Chiusura__r.name, AQP_Tassonomia__r.AQP_Template_Chiusura__r.id FROM Case WHERE Id = :idCases.get(0) LIMIT 1];
            if (casi.size() > 0) {
                Map<String, Object> response = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService('DocumentServiceGateway_DocGeneration', new Map<String, Object>{ 'keepIntermediate' => false, 'objectId' => casi[0].Id, 'returnAsPdf' => false, 'templateId' => casi[0].AQP_Tassonomia__r.AQP_Template_Chiusura__r.Id, 'title' => 'Lettera: ' + casi[0].AQP_Tassonomia__r.AQP_Template_Chiusura__r.Name, 'outputFileFormat' => 'pdf', 'contextId' => casi[0].Id }, new Map<String, Object>());
                System.debug('***** response: ' + response);
            }
        } else {
            for (AQP_DettagliDocumentGeneration__c genInfo : scope) {
                if (mapAllegati.containsKey(genInfo.ContentId__c)) {
                    Map<String, Object> response = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService('DocumentServiceGateway_DocGeneration', new Map<String, Object>{ 'keepIntermediate' => false, 'objectId' => genInfo.Reference_Object__c, 'returnAsPdf' => false, 'templateId' => genInfo.TemplateId__c, 'title' => genInfo.Title__c, 'outputFileFormat' => 'pdf', 'contextId' => genInfo.ContextId__c }, new Map<String, Object>());
                    System.debug('***** response: ' + response);
                    if (response.containsKey('isSuccessfulTransaction') && ((Boolean) response.get('isSuccessfulTransaction'))) {
                        AQP_DettagliDocumentGeneration__c newDettagli = new AQP_DettagliDocumentGeneration__c(ContentId_From_Allegati__c = mapAllegati.get(genInfo.ContentId__c).AQP_ContentId__C, Reference_Object__c = genInfo.Reference_Object__c, ContextId__c = genInfo.ContextId__c, Job_Id__c = (String) response.get('jobId'), TemplateId__c = genInfo.TemplateId__c, AQP_Stato__c = null);
                        System.debug(newDettagli);
                        genInfo.AQP_Stato__c = 'Processato';
                        newDettagliList.add(newDettagli);
                        newDettagliList.add(genInfo);
                    } else {
                        //roleback Logic
                    }
                } else {
                    deleteDettagliList.add(genInfo);
                }
            }
        }

        upsert newDettagliList;
        if (deleteDettagliList.size() > 0) {
            delete deleteDettagliList;
        }
    }

    public void finish(Database.BatchableContext BC) {
        String idCase = idCases.get(0);
        List<AQP_DettagliDocumentGeneration__c> retriveOtherDettagli = [SELECT id FROM AQP_DettagliDocumentGeneration__c WHERE Reference_Object__c = :idCase AND AQP_Stato__c = 'Da Processare'];

        if (retriveOtherDettagli.size() == 0) {
            idCases.remove(0);
            List<AQP_ApprovazioneLettera__c> lettera = [SELECT id FROM AQP_ApprovazioneLettera__c WHERE AQP_Case__c = :idCase AND AQP_Stato_Richiesta__c = 'Firma Documenti In Corso'];
            if (lettera.size() > 0) {
                List<AQP_Allegati_Lettera__c> allegatiFromARCO = [
                    SELECT id, AQP_idContentVersion__c, AQP_idDocumento__c, AQP_idFascicolo__c, AQP_ContentId__C
                    FROM AQP_Allegati_Lettera__c
                    WHERE AQP_Approvazione_Lettera__r.AQP_Case__c = :idCase AND AQP_Approvazione_Lettera__c = :lettera.get(0).Id
                ];
                List<AQP_Comunicazioni__c> newComunicazione = [SELECT id FROM AQP_Comunicazioni__c WHERE AQP_Case__c = :idCase AND AQP_Stato__c = 'Bozza' LIMIT 1];
                List<AQP_AllegatiComunicazioni__c> newAllegatiComunicazione = new List<AQP_AllegatiComunicazioni__c>();
                for (AQP_Allegati_Lettera__c l : allegatiFromARCO) {
                    AQP_AllegatiComunicazioni__c ac = new AQP_AllegatiComunicazioni__c(AQP_Comunicazioni__c = newComunicazione.get(0).Id, AQP_ContentVersion__c = l.AQP_idContentVersion__c, AQP_IdFascicolo__c = l.AQP_idFascicolo__c, AQP_IdDocumento__c = l.AQP_idDocumento__c);
                    newAllegatiComunicazione.add(ac);
                }
                insert newAllegatiComunicazione;
                newComunicazione[0].AQP_Stato__c= 'Da Inviare';
                update newComunicazione;
                List<AQP_ApprovazioneLettera__c> updateLetteraList = new List<AQP_ApprovazioneLettera__c>();
                for (AQP_ApprovazioneLettera__c l : lettera) {
                    l.AQP_Stato_Richiesta__c = 'Approvata';
                    updateLetteraList.add(l);
                }

                update updateLetteraList;
            }

            if (idCases.size() > 0) {
                Id batchInstanceId = Database.executeBatch(new AQP_ApprovazioneFirmaDocument_Batch(idCases), 200);
            }
        }
    }
}