/**
 * Created by fabriziocitro on 17/02/25.
 */

import { LightningElement, api, wire } from "lwc";
import { getRecord } from "lightning/uiRecordApi";
import USER_ID from "@salesforce/user/Id";
import OWNER_ID_FIELD from "@salesforce/schema/Case.OwnerId";
import STATUS_FIELD from "@salesforce/schema/Case.Status";

export default class AQP_ComponenteHandlerAllegatiArco extends LightningElement {
    @api recordId;
    isOwner = false;

    @wire(getRecord, { recordId: "$recordId", fields: [OWNER_ID_FIELD, STATUS_FIELD] })
    wiredCase({ error, data }) {
        if (data) {
            var flagStatus = data.fields.Status.value != "Chiuso";
            this.isOwner = data.fields.OwnerId.value === USER_ID && flagStatus;
        } else if (error) {
            console.error("Errore durante il recupero del record:", error);
        }
    }
}