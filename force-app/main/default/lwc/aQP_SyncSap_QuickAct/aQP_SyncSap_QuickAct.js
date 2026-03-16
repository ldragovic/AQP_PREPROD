import { LightningElement, api, wire } from "lwc";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { CurrentPageReference } from "lightning/navigation";
import { CloseActionScreenEvent } from "lightning/actions";
import getInfoSync from "@salesforce/apex/AQP_GetSynch_SAP.getInfoSync";
import callSync from "@salesforce/apexContinuation/AQP_GetSynch_SAP.async_createRequestGetSynchACS";

export default class AQP_SyncSap_QuickAct extends LightningElement {
    @api recordId;
    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.recordId = currentPageReference.state.recordId;
            this.initCallback();
        }
    }
    resultInfoSync;
    initCallback() {
        getInfoSync({ recordId: this.recordId })
            .then((result) => {
                debugger;
                if (result) {
                    this.resultInfoSync = result;
                    callSync({ ca: this.resultInfoSync.CA, impianto: this.resultInfoSync.IMPIANTO })
                        .then((result) => {
                            if (result) {
                                if (result.ESITO == "OK") {
                                    this.messageToShow = "Sincronizzazione effettuata con successo.";
                                    this.showToast("", this.messageToShow, "success");
                                } else {
                                    this.messageToShow = result.ESITO_MESSAGE;
                                    this.showToast("Error", this.messageToShow, "error");
                                }
                            } else {
                                this.messageToShow = "Si è virificato un problema durante la sincronizzazione dei dati di SAP.";
                                this.showToast("Error", this.messageToShow, "error");
                            }
                            this.dispatchEvent(new CloseActionScreenEvent());
                        })
                        .catch((error) => {
                            this.messageToShow = "Si è virificato un problema durante la sincronizzazione dei dati di SAP.";
                            this.showToast("Error", this.messageToShow, "error");
                            this.dispatchEvent(new CloseActionScreenEvent());
                        });
                } else {
                    this.messageToShow = "Questo record non può essere sincronizzato da SAP manualmente.";
                    this.showToast("Error", this.messageToShow, "error");
                    this.dispatchEvent(new CloseActionScreenEvent());
                }
            })
            .catch((error) => {
                this.messageToShow = "Si è virificato un problema durante la sincronizzazione dei dati di SAP.";
                this.showToast("Error", this.messageToShow, "error");
                this.dispatchEvent(new CloseActionScreenEvent());
            });
    }

    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({
                title: title,
                message: message,
                variant: variant,
                sticky: "sticky"
            })
        );
    }
}