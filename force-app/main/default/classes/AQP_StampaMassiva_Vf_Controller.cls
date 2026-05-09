public with sharing class AQP_StampaMassiva_Vf_Controller {
    public boolean displayPopup { get; set; }
    public boolean displayErrorPopup { get; set; }
    public boolean isAlternativo { get; set; }
    public boolean isApprovatore { get; set; }
    public String errorModalMessagge { get; set; }
    public List<Case> selectedCase { get; set; }
    List<Case> caseStampa { get; set; }
    public String idListview { get; set; }

    public Consumi_non_in_linea_case__c caseConsumi { get; set; }

    public AQP_StampaMassiva_Vf_Controller(ApexPages.StandardSetController stdController) {
        try {
            idListview = stdController?.getFilterId();
            if (idListview != null) {
                // Query sulla tabella ListView per ottenere il nome della List View
                ListView lv = [SELECT Name FROM ListView WHERE Id = :idListview LIMIT 1];
                if (lv.Name != 'Man. Cont - Consumi non in linea - Tutti' && lv.Name != 'Man. Cont - Consumi non in linea - Oggi') {
                    errorModalMessagge = 'Non è possibile effettuare la stampa massiva nelle seguenti List View.<br/>Tale operazione è possibile soltanto nelle List View <b>Man. Cont - Consumi non in linea - Tutti</b> e <b>Man. Cont - Consumi non in linea - Oggi</b>';
                    displayPopup = false;
                    displayErrorPopup = true;
                    return;
                }
            }
            List<ServiceResourceSkill> ServiceResourceSkill = [
                SELECT Skill.DeveloperName, ServiceResource.RelatedRecord.Name, ServiceResource.RelatedRecordId
                FROM ServiceResourceSkill
                WHERE ServiceResource.RelatedRecordId = :UserInfo.getUserId() AND Skill.DeveloperName = 'GRUPPO_METCM'
            ];
            if (ServiceResourceSkill.isEmpty()) {
                errorModalMessagge = 'Solo gli utenti <B>METCM</B> possono effettuare la stampa massiva.';
                displayPopup = false;
                displayErrorPopup = true;
                return;
            }
            if (stdController != null && stdController.getSelected() != null) {
                selectedCase = (List<Case>) stdController?.getSelected();
            }
            if (Test.isRunningTest()) {
                selectedCase = [SELECT id FROM Case];
            }
            if (selectedCase.size() > 0) {
                displayErrorPopup = false;
                List<String> idOfRichiesteSelected = new List<String>();
                for (Case c : selectedCase) {
                    idOfRichiesteSelected.add(c.Id);
                }
                selectedCase = [SELECT id, Status, AQP_Tassonomia__r.Name, AQP_Tassonomia__r.AQP_PDF_Automatico__c, AQP_PDF_Automatico__c, AQP_TICKET_ID__c FROM case WHERE id = :idOfRichiesteSelected];
                for (Case x : selectedCase) {
                    if (x.Status != 'Chiuso') {
                        errorModalMessagge = 'Attenzione! Sono stati selezionati dei case ancora Aperti. Procedere alla compilazione dei case e riprovare.';
                        displayPopup = false;
                        displayErrorPopup = true;
                        return;
                    }
                }
                displayPopup = !displayErrorPopup;
            } else {
                errorModalMessagge = 'Selezionare almeno un case per procedere alla stampa massiva.';
                displayPopup = false;
                displayErrorPopup = true;
                return;
            }
        } catch (Exception e) {
            errorModalMessagge = 'Si è verificato un problema nella stampa massiva.';
            displayPopup = false;
            displayErrorPopup = true;
            return;
        }
    }

    public Pagereference redirectFunction(Boolean redirect, string caseId) {
        Pagereference pg = new Pagereference('/lightning/o/Case/list?filterName=' + idListview);
        if (caseId != '') {
            pg = new Pagereference('/' + caseId);
        }
        pg.setRedirect(true);
        return pg;
    }

    public Pagereference inviaStampa() {
        caseConsumi = new Consumi_non_in_linea_case__c();
        Datetime now = System.now();
        String pattern = 'dd/MM/yyyy HH:mm';
        String formatted = now.format(pattern);
        caseConsumi.Name = 'Richiesta Stampa Massiva - ' + formatted;
        insert caseConsumi;
        List<Case> listMultiUpdate = new List<Case>();
        for (Case caseSingleUpdate : selectedCase) {
            caseSingleUpdate.Consumi_non_in_linea_case__c = caseConsumi.id;

            listMultiUpdate.add(caseSingleUpdate);
        }
        update listMultiUpdate;
        listMultiUpdate = new List<Case>();
        Id documentTemplateIdMulti = [SELECT Id FROM vlocity_cmt__DocumentTemplate__c WHERE Name = 'docTemplLettereManutenzioneContatoreMultiV3'][0].Id;
        Map<String, Object> responseMulti = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService('DocumentServiceGateway_DocGeneration', new Map<String, Object>{ 'keepIntermediate' => false, 'objectId' => caseConsumi.Id, 'returnAsPdf' => false, 'templateId' => documentTemplateIdMulti, 'title' => 'Consumi non in linea PDF', 'outputFileFormat' => 'pdf', 'contextId' => caseConsumi.Id }, new Map<String, Object>());
        for (Case caseSingleUpdate : selectedCase) {
            if (Test.isRunningTest()) {
                responseMulti.put('isSuccessfulTransaction', true);
            }
            if (responseMulti.get('isSuccessfulTransaction') == true) {
                caseSingleUpdate.AQP_SkipTrigger__c = true;
                caseSingleUpdate.PDF_Generato__c = true;
                caseSingleUpdate.AQP_Multi_PDF__c = true;
                caseSingleUpdate.AQP_TechSkip__c = true;
                caseSingleUpdate.AQP_SkipTrigger__c = true;
                listMultiUpdate.add(caseSingleUpdate);
            }
        }
        if (listMultiUpdate.size() > 0) {
            update listMultiUpdate;
        }
        displayPopup = false;
        return redirectFunction(true, caseConsumi.Id);
    }

    public Pagereference closePopup() {
        displayPopup = false;
        return redirectFunction(true, '');
    }
}