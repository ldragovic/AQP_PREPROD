import { api, LightningElement, wire } from "lwc";
import { NavigationMixin } from "lightning/navigation";
import updateStatus from "@salesforce/apex/AQP_LayoutUlterioriDettagliNuovoAllaccio.updateStatus";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { CloseActionScreenEvent } from "lightning/actions";
import { CurrentPageReference } from "lightning/navigation";
import { updateRecord } from "lightning/uiRecordApi";
import { RefreshEvent } from "lightning/refresh";

export default class AQP_UpdateStatoUT extends NavigationMixin(LightningElement) {
    @api recordId;
    message = "";
    idPDF = null;
    showSpinner = true;
    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference) {
            if(this.recordId == null){
                this.recordId = currentPageReference.state.recordId;
            }
            this.initCallback();
        }
    }

    initCallback() {
        try {
            console.log('AQP_UpdateStatoUT.recordId: ', this.recordId);
            updateStatus({ id: this.recordId })
                .then((response) => {
                    this.showToastSuccess();
                    updateRecord({ fields: { Id: this.recordId } });
                    this.dispatchEvent(new CloseActionScreenEvent());
                    this.showSpinner = false;
                })
                .catch((error) => {
                    var errormessage = error.body.message;
                    if (errormessage.indexOf("FIELD_CUSTOM_VALIDATION_EXCEPTION,") >= 0) {
                        var tempErr = errormessage.split("FIELD_CUSTOM_VALIDATION_EXCEPTION,");

                        errormessage = tempErr[1].split(":")[0];
                        this.message = errormessage;
                    } else {
                        this.message = "Si è verificato un errore durante l'aggiornamento dello stato.";
                    }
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
            title: "",
            message: "Stato aggiornato con successo.",
            variant: "success",
            mode: "dismissable"
        });
        this.dispatchEvent(event);
    }

    showErrorToast() {
        const evt = new ShowToastEvent({
            title: "",
            message: this.message,
            variant: "error",
            mode: "dismissable"
        });
        this.dispatchEvent(evt);
    }
}