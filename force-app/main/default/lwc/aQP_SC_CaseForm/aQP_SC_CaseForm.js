import { LightningElement, track } from "lwc";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { createRecord } from "lightning/uiRecordApi";
import createCase from "@salesforce/apex/AQP_Sportello_Comnuale_Controller.createCase";

// Schema imports
import CASE_OBJECT from "@salesforce/schema/Case";
import DATE_FIELD from "@salesforce/schema/Case.AQP_Data_richiesta__c";
import DESC_FIELD from "@salesforce/schema/Case.Description";
import TAX_FIELD from "@salesforce/schema/Case.AQP_Tassonomia__c";

export default class AQP_SC_CaseForm extends LightningElement {
    @track tassonomiaId;
    @track showSpinner = false;

    handleLookupSelection(event) {
        this.tassonomiaId = event.detail.selectedId;
    }

    connectedCallback() {
        // Preimposto data e ora locale in formato ISO per datetime-local
        const now = new Date();
        const offset = now.getTimezoneOffset();
        const local = new Date(now.getTime() - offset * 60000).toISOString().slice(0, 19);
        this.dateRequest = local;
    }

    handleSubmit(event) {
        // intercetta submit per aggiungere tassonomia
        this.showSpinner = true;
        event.preventDefault();
        const fields = event.detail.fields;
        if (!this.tassonomiaId) {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: "Errore",
                    message: "Seleziona una tassonomia valida.",
                    variant: "error"
                })
            );
            this.showSpinner = false;
            return;
        }
        // assegna il valore del lookup custom
        fields["AQP_Tassonomia__c"] = this.tassonomiaId;
        fields["AccountId"] = "";
        fields["ContactId"] = "";
        // invia il form con tutti i campi
        this.template.querySelector("lightning-record-edit-form").submit(fields);
    }

    handleSuccess(event, caso) {
        this.dispatchEvent(
            new ShowToastEvent({
                title: "Case creato",
                message: `Record creato con successo.`,
                variant: "success"
            })
        );
        var url = "/s/case/" + caso + "/detail";
        window.location.href = url;
        this.showSpinner = false;
    }

    @track dateRequest = "";
    @track description = "";
    @track ownerId = "";
    @track tassonomiaId;

    handleDateChange(evt) {
        this.dateRequest = evt.target.value;
    }
    handleDescChange(evt) {
        this.description = evt.target.value;
    }
    handleOwnerChange(evt) {
        this.ownerId = evt.target.value;
    }
    handleLookupSelection(evt) {
        this.tassonomiaId = evt.detail.selectedId;
    }

    handleSave() {
        this.showSpinner = true;
        // Validazioni
        if (!this.dateRequest) {
            this.showSpinner = false;
            return this.showError("Inserisci la data richiesta.");
        }
        if (!this.tassonomiaId) {
            this.showSpinner = false;
            return this.showError("Seleziona una tassonomia.");
        }

        // Costruisco l'oggetto fields
        const fields = {};
        fields[DATE_FIELD.fieldApiName] = new Date(this.dateRequest).toISOString();
        fields[DESC_FIELD.fieldApiName] = this.description;
        fields[TAX_FIELD.fieldApiName] = this.tassonomiaId;

        const recordInput = {
            apiName: CASE_OBJECT.objectApiName,
            fields
        };
        const dt = new Date(this.dateRequest).toISOString();
        createCase({
            dataRichiesta: dt,
            description: this.description,
            tassonomiaId: this.tassonomiaId
        })
            .then((caseRec) => {
                this.handleSuccess(null, caseRec);
            })
            .catch((error) => {
                this.showError(error.body.message);
                this.showSpinner = false;
            });
    }

    showError(message) {
        this.dispatchEvent(
            new ShowToastEvent({
                title: "Errore",
                message,
                variant: "error"
            })
        );
    }
}