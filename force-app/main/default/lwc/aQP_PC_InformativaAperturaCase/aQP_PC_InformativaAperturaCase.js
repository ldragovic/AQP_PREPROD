import { LightningElement, api } from "lwc";
import LABEL_INFORMATIVA_APERTURA_CASE from "@salesforce/label/c.AQP_PC_Informativa_Apertura_Case";

const PRIVACY_INFO_URL =
    "https://www.aqp.it/privacy-cookie/informativa-sensi-gdpr";

export default class AQP_PC_InformativaAperturaCase extends LightningElement {
    @api checked = false;

    labels = {
        informativaAperturaCase: LABEL_INFORMATIVA_APERTURA_CASE
    };

    privacyInfoUrl = PRIVACY_INFO_URL;

    handleChange(event) {
        this.dispatchEvent(
            new CustomEvent("privacychange", {
                detail: { checked: event.target.checked }
            })
        );
    }
}