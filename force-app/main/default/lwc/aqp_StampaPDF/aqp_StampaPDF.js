/**
 * Created by Pi.Fiumara on 27/06/2023.
 */

import { api, LightningElement } from "lwc";
import { NavigationMixin } from "lightning/navigation";
import createPDFCase from "@salesforce/apex/CaseCreatePDFController.createPDFCase";
import getPDF from "@salesforce/apex/CaseCreatePDFController.getPDF";
import { ShowToastEvent } from "lightning/platformShowToastEvent";

export default class AqpStampaPdf extends NavigationMixin(LightningElement) {
    @api recordId;
    message = "";
    idPDF = null;

    async handleCreate() {
        console.log("Dentro Metodo Pulsante3");
        this.message = await this.callApex(createPDFCase, { caseId: this.recordId });
        /*
        createPDFCase({caseId:this.recordId})
            .then((result) => {
                console.log('Result'+result); 
                this.message = result;
            })
            .catch((error) => {
                this.error = error;
            });*/
        console.log("this.message" + this.message);
        if (this.message == "Successo") {
            this.showToastSuccess();
        } else {
            this.showErrorToast();
        }
    }

    showToastSuccess() {
        const event = new ShowToastEvent({
            title: "Generazione PDF",
            message: "PDF Generato con Successo",
            variant: "success",
            mode: "dismissable"
        });
        this.dispatchEvent(event);
    }

    showErrorToast() {
        const evt = new ShowToastEvent({
            title: "Errore Generazione PDF",
            message: this.message,
            variant: "error",
            mode: "dismissable"
        });
        this.dispatchEvent(evt);
    }

    async viewPdf() {
        this.idPDF = await this.callApex(getPDF, { caseId: this.recordId });
        console.log("ID PDF" + this.idPDF);
        if (this.idPDF != null) {
            this[NavigationMixin.Navigate]({
                type: "standard__namedPage",
                attributes: {
                    pageName: "filePreview"
                },
                state: {
                    recordIds: this.idPDF,
                    selectedRecordId: this.idPDF
                }
            });
        } else {
            const evt = new ShowToastEvent({
                title: "Generazione PDF Multiplo",
                message: "PDF non trovato, l'elemento è in fase di generazione o potrebbe essere stato eliminato. Riprova tra qualche minuto",
                variant: "error",
                mode: "dismissable"
            });
            this.dispatchEvent(evt);
        }
    }

    async callApex(method, parameters) {
        try {
            let res = await method(parameters);
            if (!res || res === "" || res === [] || res === {} || res === [{}]) {
                res = null;
            }
            console.log("Single Meth Result: " + res);
            return res;
        } catch (e) {
            let err = { cError: { ...e } };
            console.error(err);
            return err;
        }
    }
}