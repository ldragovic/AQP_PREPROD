import { LightningElement, api } from "lwc";

export default class aQP_TL_customButtonDataTable extends LightningElement {
    @api row;
    @api column;

    get showAlert() {
        return !this.row.isInAlarm;
    }

    handleClick(event) {
        this.dispatchEvent(
            new CustomEvent("rowaction", {
                detail: { action: { name: event.target.name }, row: this.row }
            })
        );
    }
}