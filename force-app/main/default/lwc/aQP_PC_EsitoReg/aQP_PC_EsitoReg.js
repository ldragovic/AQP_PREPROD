import { LightningElement, api } from "lwc";
import { withBasePath } from "c/aQP_urlUtils";
import LABEL_ESITOREG_WELCOME from "@salesforce/label/c.AQP_PC_EsitoReg_Welcome_Title";
import LABEL_ESITOREG_SUCCESS from "@salesforce/label/c.AQP_PC_EsitoReg_Success_Title";
import LABEL_ESITOREG_INFO from "@salesforce/label/c.AQP_PC_EsitoReg_Info_Text";
import LABEL_ESITOREG_ACCESS_AREA from "@salesforce/label/c.AQP_PC_EsitoReg_AccessArea_Title";
import LABEL_ESITOREG_PRIVATE_AREA from "@salesforce/label/c.AQP_PC_EsitoReg_PrivateArea_Button";

export default class AQP_PC_EsitoReg extends LightningElement {
    @api maxHeight;

    labels = {
        welcomeTitle: LABEL_ESITOREG_WELCOME,
        successTitle: LABEL_ESITOREG_SUCCESS,
        infoText: LABEL_ESITOREG_INFO,
        accessAreaTitle: LABEL_ESITOREG_ACCESS_AREA,
        privateAreaButton: LABEL_ESITOREG_PRIVATE_AREA
    };

    reservedArea() {
        console.log("Accedi al login click");
        window.location.href = withBasePath("/it/login");
    }
}