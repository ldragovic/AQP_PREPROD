import { LightningElement } from "lwc";
import { ShowToastEvent } from "lightning/platformShowToastEvent";

export default class AQP_DemoPortaleClienti extends LightningElement {
    showToast1() {
        const event = new ShowToastEvent({
            title: "Toast Event",
            message: "Esempio di Toast Event.",
            variant: "info"
        });
        this.dispatchEvent(event);
    }

    showToast2() {
        const event = new ShowToastEvent({
            title: "Toast Event",
            message: "Esempio di Toast Event di successo.",
            variant: "success"
        });
        this.dispatchEvent(event);
    }

    showToast3() {
        const event = new ShowToastEvent({
            title: "Toast Event",
            message: "Esempio di Toast Event di errore.",
            variant: "error"
        });
        this.dispatchEvent(event);
    }
}