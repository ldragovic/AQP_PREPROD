import { LightningElement, api } from "lwc";
import PROFILE_SELECTION_LABEL from "@salesforce/label/c.AQP_PC_ProfileSelection";
import PRIVATE_LABEL from "@salesforce/label/c.AQP_PC_Private";
import BUSINESS_LABEL from "@salesforce/label/c.AQP_PC_Business";
import BUILDING_MANAGER_LABEL from "@salesforce/label/c.AQP_PC_BuildingManager";
import NATURAL_PERSON_LABEL from "@salesforce/label/c.AQP_PC_Persona_Fisica";
import EMAIL_RECOVERY_INTRO_LABEL from "@salesforce/label/c.AQP_PC_EmailRecovery_Intro";
import EMAIL_RECOVERY_SELECTION_TITLE_LABEL from "@salesforce/label/c.AQP_PC_EmailRecovery_Selection_Title";
import EMAIL_RECOVERY_BUILDING_MANAGER_SHORT_LABEL from "@salesforce/label/c.AQP_PC_EmailRecovery_BuildingManager_Short";
import EMAIL_RECOVERY_PA_SHORT_LABEL from "@salesforce/label/c.AQP_PC_EmailRecovery_PA_Short";

const PROFILE_TYPES = Object.freeze({
    PRIVATE: "Persona Fisica",
    BUSINESS: "Impresa",
    BUILDING_MANAGER: "Amm. di Condominio",
    PUBLIC_ADMINISTRATION: "P.A."
});

export default class AQP_PC_EmailRecovery extends LightningElement {
    @api maxHeight;
    @api selectedProfile = "";

    labels = {
        intro: EMAIL_RECOVERY_INTRO_LABEL,
        profileSelectionTitle: EMAIL_RECOVERY_SELECTION_TITLE_LABEL,
        profileSelection: PROFILE_SELECTION_LABEL,
        private: PRIVATE_LABEL,
        business: BUSINESS_LABEL,
        buildingManager: BUILDING_MANAGER_LABEL,
        naturalPerson: NATURAL_PERSON_LABEL,
        buildingManagerShort: EMAIL_RECOVERY_BUILDING_MANAGER_SHORT_LABEL,
        paShort: EMAIL_RECOVERY_PA_SHORT_LABEL
    };

    profileSelectionLabel = this.labels.profileSelection;
    privateLabel = this.labels.private;
    businessLabel = this.labels.business;
    buildingManagerLabel = this.labels.buildingManager;
    /*
    handleProfileChange(event) {
        this.selectedProfile = event.target.value;

        // Invia evento al contenitore
        this.dispatchEvent(new CustomEvent('profileselected', {
            detail: this.selectedProfile
        }));
    }
    */
    handleWidgetSelect(event) {
        const selectedVoice = this.profiliSelezionabili.find((voice) => voice.nomeMenu === event.detail);
        this.selectedProfile = selectedVoice?.profileTypeCanonical || "";

        // Invia evento al contenitore
        this.dispatchEvent(
            new CustomEvent("profileselected", {
                detail: {
                    value: this.selectedProfile,
                    label: selectedVoice?.nomeMenu || ""
                }
            })
        );
    }

    dynamicVoices = [];

    profiliSelezionabili = [
        {
            dataId: "menu1",
            nomeMenu: this.labels.naturalPerson,
            // Valori tecnici cablati in italiano: il backend Apex li usa per le logiche (switch) e non deve ricevere label tradotte.
            profileTypeCanonical: PROFILE_TYPES.PRIVATE,
            iconaMenu: "utility:home",
            isClickable: false
        },
        {
            dataId: "menu2",
            nomeMenu: this.labels.business,
            profileTypeCanonical: PROFILE_TYPES.BUSINESS,
            iconaMenu: "utility:service_report",
            isClickable: false
        },
        {
            dataId: "menu3",
            nomeMenu: this.labels.buildingManagerShort,
            profileTypeCanonical: PROFILE_TYPES.BUILDING_MANAGER,
            iconaMenu: "utility:company",
            isClickable: false
        },
        {
            dataId: "menu4",
            nomeMenu: this.labels.paShort,
            profileTypeCanonical: PROFILE_TYPES.PUBLIC_ADMINISTRATION,
            iconaMenu: "utility:tax_policy",
            isClickable: false
        }
    ];

    connectedCallback() {
        this.dynamicVoices = this.profiliSelezionabili;
    }
}