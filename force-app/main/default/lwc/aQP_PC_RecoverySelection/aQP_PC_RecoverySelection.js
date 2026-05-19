import { LightningElement, api } from "lwc";
import LABEL_RECOVERY_INTRO from "@salesforce/label/c.AQP_PC_RecoverySelection_Intro";
import LABEL_CREDENTIAL_SELECTION from "@salesforce/label/c.AQP_PC_RecoverySelection_Title";
import LABEL_PASSWORD from "@salesforce/label/c.AQP_PC_Password";
import LABEL_EMAIL from "@salesforce/label/c.AQP_PC_RecoverySelection_Email";

export default class AQP_PC_RecoverySelection extends LightningElement {
    @api maxHeight;
    selectedRecovery = "";

    labels = {
        intro: LABEL_RECOVERY_INTRO,
        credentialSelection: LABEL_CREDENTIAL_SELECTION,
        password: LABEL_PASSWORD,
        email: LABEL_EMAIL
    };

    handleRecoveryChange(event) {
        this.selectedRecovery = event.target.value;

        // Invia evento al contenitore
        this.dispatchEvent(
            new CustomEvent("recoveryselected", {
                detail: this.selectedRecovery
            })
        );
    }

    handleWidgetSelect(event) {
        this.selectedRecovery = event.detail;

        // Invia evento al contenitore
        this.dispatchEvent(
            new CustomEvent("recoveryselected", {
                detail: this.selectedRecovery
            })
        );
    }

    dynamicVoices = [];

    profiliSelezionabili = [
        {
            dataId: "menu1",
            nomeMenu: this.labels.password,
            iconaMenu: "utility:reset_password",
            isClickable: false
        },
        {
            dataId: "menu2",
            nomeMenu: this.labels.email,
            iconaMenu: "utility:email",
            isClickable: false
        }
    ];

    connectedCallback() {
        this.dynamicVoices = this.profiliSelezionabili;
    }
}