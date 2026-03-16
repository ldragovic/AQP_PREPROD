public with sharing class AQP_ApprovazioneMassivaController {
    public boolean displayPopup { get; set; }
    public boolean displayErrorPopup { get; set; }
    public boolean isAlternativo { get; set; }
    public boolean isApprovatore { get; set; }
    public String errorModalMessagge { get; set; }
    public List<AQP_ApprovazioneLettera__c> selectedLettere { get; set; }
    List<AQP_ApprovazioneLettera__c> lettereToApprovare { get; set; }
    public String idListview { get; set; }

    public AQP_ApprovazioneMassivaController(ApexPages.StandardSetController stdController) {
        idListview = stdController.getFilterId();
        selectedLettere = (List<AQP_ApprovazioneLettera__c>) stdController.getSelected();

        if (selectedLettere.size() > 0) {
            displayErrorPopup = false;
            List<String> idOfRichiesteSelected = new List<String>();
            for (AQP_ApprovazioneLettera__c lettera : selectedLettere) {
                idOfRichiesteSelected.add(lettera.Id);
            }
            lettereToApprovare = [
                SELECT
                    id,
                    Name,
                    AQP_Approvatore_Alternativo__c,
                    AQP_Approvatore__c,
                    AQP_Operatore__c,
                    AQP_Stato_Richiesta__c,
                    AQP_Civico_Destinatario__c,
                    AQP_Nazione_Destinatario__c,
                    AQP_Via_Destinatario__c,
                    AQP_Destinatario__c,
                    AQP_CAP_Destinatario__c,
                    AQP_Citta_Destinatario__c,
                    AQP_Provincia_Destinatario__c,
                    AQP_Case__c,
                    AQP_Modalita_Invio_Allegati__c,
                    AQP_Indirizzo_Email_PEC__c,
                    AQP_Userthatsign__c
                FROM AQP_ApprovazioneLettera__c
                WHERE id = :idOfRichiesteSelected
            ];
            for (AQP_ApprovazioneLettera__c lettera : lettereToApprovare) {
                if (lettera.AQP_Approvatore_Alternativo__c == UserInfo.getUserId()) {
                    isAlternativo = true;
                } else if (lettera.AQP_Approvatore__c == UserInfo.getUserId()) {
                    isApprovatore = true;
                } else if (lettera.AQP_Approvatore__c != UserInfo.getUserId() && lettera.AQP_Approvatore_Alternativo__c != UserInfo.getUserId()) {
                    displayErrorPopup = true;
                    errorModalMessagge = 'Non sei un approvatore';
                } else {
                    isApprovatore = false;
                    isAlternativo = false;
                }
            }
            displayPopup = !displayErrorPopup;
        } else {
            errorModalMessagge = 'Errore Selezionare almeno una lettera da approvare per poter proseguire';
            displayPopup = false;
            displayErrorPopup = true;
        }
    }

    public Pagereference invia() {
        Boolean redirect = false;
        List<String> casesList = new List<String>();
        Boolean notApproved = false;
        // Pagereference pg = new Pagereference('/lightning/o/AQP_ApprovazioneLettera__c/list?filterName='+ idListview);
        List<AQP_ApprovazioneLettera__c> lettereToUpdate = new List<AQP_ApprovazioneLettera__c>();
        for (AQP_ApprovazioneLettera__c lettera : lettereToApprovare) {
            if (lettera.AQP_Stato_Richiesta__c != 'Approvata' && lettera.AQP_Stato_Richiesta__c != 'Da Inviare') {
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING, 'La lettera ' + lettera.Name + ' non è stata approvata'));
                redirect = false;
                // pg = null;
                notApproved = true;
                break;
            } else {
                //Generate the verable con la firma
                casesList.add(lettera.AQP_Case__c);
                lettera.AQP_Stato_Integrazione__c = '';
                lettera.AQP_Stato_Richiesta__c = 'Firma Documenti In Corso';
                lettera.AQP_Userthatsign__c = UserInfo.getUserId();
                redirect = true;
                lettereToUpdate.add(lettera);
            }
        }
        update lettereToUpdate;

        if (!notApproved) {
            startFirmaDocumenti(casesList);
        }

        if (redirect) {
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.CONFIRM, 'Firma Documenti in Corso'));
        }
        return redirectFunction(redirect);
    }

    public Pagereference approvaInvia() {
        System.debug('Approva e Invia');
        List<String> casesList = new List<String>();
        List<AQP_ApprovazioneLettera__c> lettereToUpdate = new List<AQP_ApprovazioneLettera__c>();
        for (AQP_ApprovazioneLettera__c lettera : lettereToApprovare) {
            //Genera verbale con la firma
            casesList.add(lettera.AQP_Case__c);
            lettera.AQP_Stato_Integrazione__c = '';
            lettera.AQP_Stato_Richiesta__c = 'Firma Documenti In Corso';
            lettera.AQP_Userthatsign__c = UserInfo.getUserId();
            lettereToUpdate.add(lettera);
        }
        update lettereToUpdate;

        startFirmaDocumenti(casesList);

        return redirectFunction(true);
    }

    public void startFirmaDocumenti(List<String> casesId) {
        /*List<Case> cases = [SELECT id, AQP_UrlFirma__c, AQP_isFirmed__c, AQP_Gruppo_Lavorazione__c FROM Case WHERE id = :casesId];
        List<Case> listOfCaseToUpdate = new List<Case>();

        List<RecordType> recList = [SELECT id, DeveloperName FROM RecordType WHERE DeveloperName = 'AQP_Postalizzatore' OR DeveloperName = 'AQP_PEC'];
        Map<String, String> recordTypeMap = new Map<String, String>();
        for (RecordType r : recList) {
            if (r.DeveloperName == 'AQP_Postalizzatore') {
                recordTypeMap.put('Postalizzatore', r.Id);
            } else { 
                recordTypeMap.put('PEC', r.Id);
            }
        }

        List<AQP_Comunicazioni__c> newComList = new List<AQP_Comunicazioni__c>();
        for (AQP_ApprovazioneLettera__c ap : lettereToApprovare) {
            AQP_Comunicazioni__c newComunicazione = new AQP_Comunicazioni__c(AQP_Destinatario__c = ap.AQP_Destinatario__c, AQP_CAP_Destinatario__c = ap.AQP_CAP_Destinatario__c, AQP_Citta_Destinatario__c = ap.AQP_Citta_Destinatario__c, AQP_Civico_Destinatario__c = ap.AQP_Civico_Destinatario__c, AQP_Case__c = ap.AQP_Case__c, RecordTypeId = recordTypeMap.get(ap.AQP_Modalita_Invio_Allegati__c), AQP_Nazione_Destinatario__c = ap.AQP_Nazione_Destinatario__c, AQP_Provincia_Destinatario__c = ap.AQP_Provincia_Destinatario__c, AQP_Stato__c = 'Da Inviare', AQP_Via_Destinatario__c = ap.AQP_Via_Destinatario__c, AQP_Email_Pec__c = ap.AQP_Indirizzo_Email_PEC__c);
            newComList.add(newComunicazione);
        }

        insert newComList;

        for (Case c : cases) {
            List<AQP_Approvatori__c> approvatori = [
                SELECT AQP_Primario__c, AQP_Alternativo__c, AQP_Provincia__c, AQP_Gruppo__c
                FROM AQP_Approvatori__c
                WHERE AQP_Gruppo__c = :c.AQP_Gruppo_Lavorazione__c AND (AQP_Primario__c = :UserInfo.getUserId() OR AQP_Alternativo__c = :UserInfo.getUserId())
            ];
            AQP_Approvatori__c approvatore = approvatori[0];
            String base = approvatore.AQP_Gruppo__c.replace(' ', '_');
            String compartimento = approvatore.AQP_Provincia__c.replace(',', '').replace(' ', '_');

            String urlFirma = base + (UserInfo.getUserId() == approvatore.AQP_Primario__c ? '' : '_ALT') + '-' + compartimento;

            c.AQP_isFirmed__c = true;
            c.AQP_UrlFirma__c = urlFirma;
            c.AQP_UrlFirma__c = urlFirma;
            c.AQP_TechSkip__c = true;
            listOfCaseToUpdate.add(c);
        }

        update listOfCaseToUpdate;

        Id batchInstanceId = Database.executeBatch(new AQP_ApprovazioneFirmaDocument_Batch(casesId), 200);*/
        Id batchInstanceId = Database.executeBatch(new AQP_ApprovazioneLetteraMassiva_Batch(casesId), 1);
    }

    public Pagereference approva() {
        List<AQP_ApprovazioneLettera__c> lettereToUpdate = new List<AQP_ApprovazioneLettera__c>();
        for (AQP_ApprovazioneLettera__c lettera : lettereToApprovare) {
            lettera.AQP_Stato_Integrazione__c = '';
            lettera.AQP_Stato_Richiesta__c = 'Da Inviare';
            lettereToUpdate.add(lettera);
        }
        update lettereToUpdate;
        return redirectFunction(true);
    }

    public Pagereference redirectFunction(Boolean redirect) {
        Pagereference pg = new Pagereference('/lightning/o/AQP_ApprovazioneLettera__c/list?filterName=' + idListview);
        pg.setRedirect(true);
        if (redirect == false) {
            pg = null;
        }
        return pg;
    }

    public Pagereference closePopup() {
        displayPopup = false;
        return redirectFunction(true);
    }
}