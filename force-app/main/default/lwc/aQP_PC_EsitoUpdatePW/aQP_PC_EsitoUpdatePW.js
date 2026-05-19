import { LightningElement } from "lwc";
import { withBasePath } from "c/aQP_urlUtils";
import LABEL_OUTCOME from "@salesforce/label/c.AQP_PC_RecordDetail_Label_Outcome";
import LABEL_ESITOUPDATEPW_SUCCESS from "@salesforce/label/c.AQP_PC_EsitoUpdatePW_Success_Title";
import LABEL_ESITOUPDATEPW_INFO from "@salesforce/label/c.AQP_PC_EsitoUpdatePW_Info_Text";
import LABEL_ESITOREG_ACCESS_AREA from "@salesforce/label/c.AQP_PC_EsitoReg_AccessArea_Title";
import LABEL_ESITOREG_PRIVATE_AREA from "@salesforce/label/c.AQP_PC_EsitoReg_PrivateArea_Button";

export default class AQP_PC_EsitoUpdatePW extends LightningElement {
    labels = {
        outcomeTitle: LABEL_OUTCOME,
        successTitle: LABEL_ESITOUPDATEPW_SUCCESS,
        infoText: LABEL_ESITOUPDATEPW_INFO,
        accessAreaTitle: LABEL_ESITOREG_ACCESS_AREA,
        privateAreaButton: LABEL_ESITOREG_PRIVATE_AREA
    };

    reservedArea() {
        console.log("Accedi al login click");
        window.location.href = withBasePath("/it/login");
    }
}