import { LightningElement, api } from "lwc";

import LABEL_DRAFT_NUMBER from "@salesforce/label/c.AQP_PC_Bozza_Numero";
import LABEL_DRAFT_LAST_MODIFIED from "@salesforce/label/c.AQP_PC_Bozza_Ultima_Modifica";
import LABEL_CONTRACT_NUMBER from "@salesforce/label/c.AQP_PC_BollWeb_Field_Numero_Contratto";
import LABEL_CUSTOMER_CODE from "@salesforce/label/c.AQP_PC_AFCons_CustomerCode";

export default class AQP_PC_InfoCaseBozza extends LightningElement {
    @api draftCaseNumber;
    @api draftLastModifiedDate;
    @api contractNumber;
    @api bpCode;

    labels = {
        draftCaseNumber: LABEL_DRAFT_NUMBER,
        draftLastModifiedDate: LABEL_DRAFT_LAST_MODIFIED,
        contractNumber: LABEL_CONTRACT_NUMBER,
        bpCode: LABEL_CUSTOMER_CODE
    };

    get hasInfo() {
        return this.infoItems.length > 0;
    }

    get infoItems() {
        const items = [
            {
                label: this.labels.draftCaseNumber,
                value: this.draftCaseNumber
            },
            {
                label: this.labels.draftLastModifiedDate,
                value: this.formattedDraftLastModifiedDate
            },
            {
                label: this.labels.contractNumber,
                value: this.contractNumber
            },
            {
                label: this.labels.bpCode,
                value: this.bpCode
            }
        ];

        return items.filter((item) => this.hasValue(item.value));
    }

    get formattedDraftLastModifiedDate() {
        if (!this.hasValue(this.draftLastModifiedDate)) {
            return null;
        }

        const parsedDate = new Date(this.draftLastModifiedDate);
        if (!Number.isNaN(parsedDate.getTime())) {
            return parsedDate
                .toLocaleString("it-IT", {
                    day: "2-digit",
                    month: "2-digit",
                    year: "numeric",
                    hour: "2-digit",
                    minute: "2-digit"
                })
                .replace(",", " -");
        }

        if (typeof this.draftLastModifiedDate === "string") {
            return this.draftLastModifiedDate.replace(",", " -");
        }

        return null;
    }

    hasValue(value) {
        return value !== null && value !== undefined && value !== "";
    }
}