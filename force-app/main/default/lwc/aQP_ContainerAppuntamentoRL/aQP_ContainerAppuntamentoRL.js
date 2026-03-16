import { LightningElement, api, wire } from "lwc";
import { getRecord } from "lightning/uiRecordApi";
import USER_ID from "@salesforce/user/Id";
import OWNER_ID_FIELD from "@salesforce/schema/Case.OwnerId";

export default class AQP_ContainerAppuntamentoRL extends LightningElement {
    @api recordId;

    show = false;

    @wire(getRecord, { recordId: "$recordId", fields: [OWNER_ID_FIELD] })
    wiredCase({ error, data }) {
        if (data) {
            this.show = true;
        } else if (error) {
            console.error("Errore durante il recupero del record:", error);
        }
    }
}