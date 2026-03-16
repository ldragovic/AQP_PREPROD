/**
 * Created by Pi.Fiumara on 26/07/2023.
 */

public with sharing class AQP_ManutenzioneConsumiBatch implements Database.Batchable<Case>, Database.Stateful {
    private String templateSingle;
    private List<Case> inputCase;
    private List<Case> casesToUpdate = new List<Case>();
    public Integer counter;
    public Integer size;
    private String templateMulti;
    private Consumi_non_in_linea_case__c casepadre;
    public Integer contatore;

    public AQP_ManutenzioneConsumiBatch(String templateSingle, List<Case> inputCase, Integer counter, Integer size, String templateMulti, Consumi_non_in_linea_case__c casepadre) {
        this.templateSingle = templateSingle;
        this.inputCase = inputCase;
        this.counter = counter;
        this.size = size;
        this.templateMulti = templateMulti;
        this.casepadre = casepadre;
        contatore = 0;
    }

    public Iterable<Case> start(Database.BatchableContext context) {
        // Nessuna operazione iniziale richiesta, puoi restituire semplicemente null o una lista vuota
        return this.inputCase;
    }
    /**
     * Metodo per la generazione del PDF. Dato la lista di case viene richiamata la Integration Procedure IntegrationProcedureService DocumentServiceGateway_DocGeneration dato il case da collegare e il template, genera il pdf.
     *
     * @param context
     * @param scope Lista di case per la creazione del singolo PDF
     *
     * @author :pi.fiumara@almaviva.it
     **/
    public void execute(Database.BatchableContext context, List<Case> scope) {
        Skip_DocumentGenerationProcess_Trigger__c skip = [SELECT AQP_SkipTriggerBoolean__c FROM Skip_DocumentGenerationProcess_Trigger__c FOR UPDATE];
        if (skip != null && skip.AQP_SkipTriggerBoolean__c == false) {
            skip.AQP_SkipTriggerBoolean__c = true;
            update skip;
        }
        List<Case> cList = scope;
        for (Case c : cList) {
            if (c.RecordTypeId == AQP_Constants.manutenzioneContatore_RecordTypeId && !c.AQP_Multi_PDF__c && c.AQP_Macrocategoria__c == 'Manutenzione' && c.AQP_Categoria__c == 'Contatore' && c.AQP_Sottocategoria__c == 'Consumi non in linea') {
                Map<String, Object> response = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService('DocumentServiceGateway_DocGeneration', new Map<String, Object>{ 'keepIntermediate' => false, 'objectId' => c.Id, 'returnAsPdf' => false, 'templateId' => this.templateSingle, 'title' => 'Lettera: ' + c.CaseNumber, 'outputFileFormat' => 'pdf', 'contextId' => c.Id }, new Map<String, Object>());
                System.debug('Response: ' + response);
                if (response.get('isSuccessfulTransaction') == true) {
                    c.PDF_Generato__c = true;
                } else {
                    c.PDF_Generato__c = false;
                    c.AQP_PDF_Generate_KO_Description__c = (String) response.get('errorMessage');
                }

                c.AQP_PDFReadyToMulti__c = true;
                c.AQP_Service_Point__c = c.AQP_Contract__r.AQP_Asset__r.vlocity_cmt__ServicePointId__c;
                c.AQP_Ticket_ID__c = c.CaseNumber;
                system.debug('labitato prima è****' + c.AQP_Abitato__c);
                c.AQP_TechSkip__c = true;
                /*List<AQP_Reparti__c> abitatoList = [SELECT Id FROM AQP_Reparti__c WHERE AQP_Comune__c=:c.AQP_Service_Point__r.vlocity_cmt__PremisesId__r.vlocity_cmt__City__c LIMIT 1];
                system.debug('labitato è****' + abitatoList[0]);
                if(abitatoList.size()>0){
                    c.AQP_Abitato__c = abitatoList[0].Id;
                }*/
                casesToUpdate.add(c);
                System.debug('Execute BatchDoc');
            }
        }
        if (skip != null && skip.AQP_SkipTriggerBoolean__c == true) {
            skip.AQP_SkipTriggerBoolean__c = false;
            update skip;
        }
        if (casesToUpdate.size() > 0) {
            update casesToUpdate;
        }
    }
    /**
     * Dopo aver generato tutti i singoli pdf per ogni case, in base al risultato del singolo PDF, dovrà essere generato un PDF unico con tutti i case caricati nei diversi batch
     *
     * @param context
     *
     * @author :pi.fiumara@almaviva.it
     **/
    public void finish(Database.BatchableContext context) {
        List<Case> listMultiUpdate = new List<Case>();
        List<Case> caseListCheck = [SELECT ID FROM Case WHERE Id IN :this.inputCase AND AQP_PDFReadyToMulti__c = TRUE FOR UPDATE];
        if (caseListCheck.size() == this.size) {
            Map<String, Object> responseMulti = (Map<String, Object>) vlocity_cmt.IntegrationProcedureService.runIntegrationService('DocumentServiceGateway_DocGeneration', new Map<String, Object>{ 'keepIntermediate' => false, 'objectId' => casepadre.Id, 'returnAsPdf' => false, 'templateId' => this.templateMulti, 'title' => 'Consumi non in linea PDF', 'outputFileFormat' => 'pdf', 'contextId' => casepadre.Id }, new Map<String, Object>());
            System.debug('Response Create PDF ' + responseMulti);
            System.debug('Response Create PDF ' + responseMulti.get('errorMessage'));
            for (Case caseSingleUpdate : caseListCheck) {
                if (responseMulti.get('isSuccessfulTransaction') == true) {
                    caseSingleUpdate.PDF_Generato__c = true;
                    caseSingleUpdate.AQP_Multi_PDF__c = true;
                    caseSingleUpdate.Consumi_non_in_linea_case__c = casepadre.Id;
                    caseSingleUpdate.AQP_TechSkip__c = true;
                    listMultiUpdate.add(caseSingleUpdate);
                }
            }
            if (listMultiUpdate.size() > 0) {
                update listMultiUpdate;
            }
            /*//Retriva le info del job del batch
            AsyncApexJob apexJob = [SELECT Id, Status, NumberOfErrors, JobItemsProcessed, TotalJobItems, CreatedBy.Email
            FROM AsyncApexJob WHERE Id =: context.getJobId()];

            //Mandi una mail quando il job di email è terminato
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            String[] toAddress = new String[] {apexJob.CreatedBy.Email};
            System.debug('apexJob.CreatedBy.Email : '+apexJob.CreatedBy.Email);
            mail.setToAddresses(toAddress);
            mail.setSubject('Caricamento massivo Email ' + apexJob.Status);
            mail.setPlainTextBody('Sono stati caricati ' + caseListCheck.size() + ' case ');
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });*/
        }

        System.debug('Finish BatchDoc');
    }
}