import { LightningElement, wire, api } from "lwc";
import { CurrentPageReference } from "lightning/navigation";
import { CloseActionScreenEvent } from "lightning/actions";
import { updateRecord } from "lightning/uiRecordApi";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import oscuramentoDati from "@salesforce/apex/AQP_OscuramentoDatiClass.oscuramentoDatiInAzione";

export default class AQP_OscuramentoDati extends LightningElement {
    @api recordId;
    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.recordId = currentPageReference.state.recordId;
            this.initCallback();
        }
    }

    initCallback() {
        oscuramentoDati({ caseId: this.recordId })
            .then((res) => {
                if (res == "OK") {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: "",
                            message: "Oscuramento Dati avvenuto con successo",
                            variant: "success"
                        })
                    );
                    updateRecord({ fields: { Id: this.recordId } });
                } else if (res == "KO") {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: "",
                            message: "Si è verificato un problema durante l'oscuramento dei dati.",
                            variant: "error"
                        })
                    );
                }
                this.dispatchEvent(new CloseActionScreenEvent());
            })
            .catch((error) => {
                debugger;
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: "Errore",
                        message: "Si è verificato un problema durante l'oscuramento dei dati",
                        variant: "error"
                    })
                );
                this.dispatchEvent(new CloseActionScreenEvent());
            });
    }
}