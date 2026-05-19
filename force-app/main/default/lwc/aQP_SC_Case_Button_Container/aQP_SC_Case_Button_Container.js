import { LightningElement, api, track, wire } from "lwc";
import { NavigationMixin } from "lightning/navigation";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { getRecordNotifyChange } from "lightning/uiRecordApi";
import { publish, MessageContext } from "lightning/messageService";
import { getRecord, getFieldValue } from 'lightning/uiRecordApi';

import stampaRicevuta from "@salesforce/apex/AQP_Sportello_Comnuale_Controller.stampaRicevuta";
import getRicevutaContentDocumentId from "@salesforce/apex/AQP_StampaRicevutaController.getRicevutaContentDocumentId";
import customAlertsChannel from "@salesforce/messageChannel/AQP_RefreshChannel__c";

const CASE_FIELDS = ['Case.RecordType.Name'];

export default class X extends NavigationMixin(LightningElement) {
    @api recordId;
    @track showSpinner = false;
    @track showError = false;
    @track errorMessage = "";
    @track isModalOpen = false;
    @track selectedFlow;

    @wire(getRecord, { recordId: '$recordId', fields: CASE_FIELDS })
    caseRecord;

    @wire(MessageContext)
    messageContext;

    get recordTypeName() {
        return getFieldValue(this.caseRecord.data, 'Case.RecordType.Name');
    }

    get isVoltura() {
        if(this.recordTypeName === 'Voltura' || this.recordTypeName === 'Innovazione Con Voltura'){
            return true;
        }else{
            return false;
        }
    }

    handleOnClick() {
        this.showSpinner = true;
        this.showError = false;

        stampaRicevuta({ caseId: this.recordId, docTemplateName: "stampaRicevutaSportelloComunale" })
            .then((res) => {
                if (res) {
                    this.showToast("Generazione in corso", "Generazione in corso del file. Sarà possibile visualizzarlo nel tab Allegati.", "success");
                    this.showSpinner = false;
                } else {
                    this.showToast("Errore!", "Non è stato possibile effettuare la stampa!", "error");
                    this.showSpinner = false;
                }
            })
            .catch((err) => {
                console.error("Errore stampaRicevuta =>", err);
                this.showToast("Errore!", "Non è stato possibile effettuare la stampa!", "error");
                this.showSpinner = false;
            });
    }
    
    handleGestioneAnagrafica() {
        if (this.recordTypeName === 'AQP_Nuovo_Contratto') {
            this.selectedFlow = 'Gestione_Anagrafica_Nuovo_Contratto';
        } else {
            this.selectedFlow = 'AQP_Wizard_Anagrafica_ScreenFlow';
        }
        this.isModalOpen = true;
    }

    handleContattoVoltura() {
        this.selectedFlow = 'AQP_Wizard_Voltura_Contratto';
        this.isModalOpen = true;
    }

    closeModal() {
        this.isModalOpen = false;
    }

    handleStatusChange(event) {
        if (event.detail.status === "FINISHED") {
            this.isModalOpen = false;

            // Forza refresh record-detail
            getRecordNotifyChange([{ recordId: this.recordId }]);

            // Pubblica messaggio su Event Bus
            publish(this.messageContext, customAlertsChannel, {
                recordId: this.recordId,
                actionToDo: "refreshTab",
                text: "Refresh"
            });
        }
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }

    get flowVariables() {
        return [{ name: "recordId", type: "String", value: this.recordId }];
    }
}