import { api, LightningElement, wire } from "lwc";
import { NavigationMixin } from "lightning/navigation";
import createPDFCase from "@salesforce/apex/AQP_GeneraLetteraChiusura_Ctrl.createPDFCase";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { CloseActionScreenEvent } from "lightning/actions";
import { CurrentPageReference } from "lightning/navigation";
import { updateRecord } from "lightning/uiRecordApi";

export default class AQP_GeneraLetteraChiusura extends NavigationMixin(LightningElement) {
    @api recordId;
    message = "";
    idPDF = null;
    showSpinner = true;
    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.recordId = currentPageReference.state.recordId;
            this.initCallback();
        }
    }

    initCallback() {
        try {
            createPDFCase({ caseId: this.recordId })
                .then((response) => {
                    if (response == "OK") {
                        this.showToastSuccess();
                    } else {
                        this.message = response;
                        this.showErrorToast();
                    }
                    this.dispatchEvent(new CloseActionScreenEvent());
                    updateRecord({ fields: { Id: this.recordId } });
                    this.showSpinner = false;
                })
                .catch((error) => {
                    this.message = "Si è verificato un errore durante la generazione della Lettera.";
                    this.showErrorToast();
                    this.dispatchEvent(new CloseActionScreenEvent());
                    this.showSpinner = false;
                });
        } catch (e) {
            console.log(e);
        }
        this.showSpinner = false;
    }

    showToastSuccess() {
        const event = new ShowToastEvent({
            title: "Generazione Lettera",
            message: "Lettera di chiusura generato con Successo",
            variant: "success",
            mode: "dismissable"
        });
        this.dispatchEvent(event);
    }

    showErrorToast() {
        const evt = new ShowToastEvent({
            title: "Errore Generazione Lettera",
            message: this.message,
            variant: "error",
            mode: "dismissable"
        });
        this.dispatchEvent(evt);
    }
}