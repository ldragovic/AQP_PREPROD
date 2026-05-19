import { LightningElement, api } from "lwc";
import PROFILE_SELECTION_LABEL from "@salesforce/label/c.AQP_PC_ProfileSelection";
import PRIVATE_LABEL from "@salesforce/label/c.AQP_PC_Private";
import BUSINESS_LABEL from "@salesforce/label/c.AQP_PC_Business";
import BUILDING_MANAGER_LABEL from "@salesforce/label/c.AQP_PC_BuildingManager";
import PA_SHORT_LABEL from "@salesforce/label/c.AQP_PC_EmailRecovery_PA_Short";
import PRIVATE_DESCRIPTION_LABEL from "@salesforce/label/c.AQP_PC_Registrazione_Descrizione_Privato";
import BUSINESS_DESCRIPTION_LABEL from "@salesforce/label/c.AQP_PC_Registrazione_Descrizione_Azienda";
import BUILDING_MANAGER_DESCRIPTION_LABEL from "@salesforce/label/c.AQP_PC_Registrazione_Descrizione_Condominio";
import PA_DESCRIPTION_LABEL from "@salesforce/label/c.AQP_PC_Registrazione_Descrizione_PA";

const PROFILE_TYPES = Object.freeze({
  PRIVATE: "Persona Fisica",
  BUSINESS: "Impresa",
  BUILDING_MANAGER: "Amm. di Condominio",
  PUBLIC_ADMINISTRATION: "P.A."
});

export default class AQP_PC_ProfileSelection extends LightningElement {
  @api maxHeight;
  selectedProfileType = "";

  labels = {
    credentialSelection: PROFILE_SELECTION_LABEL,
    private: PRIVATE_LABEL,
    business: BUSINESS_LABEL,
    buildingManager: BUILDING_MANAGER_LABEL,
    paShort: PA_SHORT_LABEL,
    privateDescription: PRIVATE_DESCRIPTION_LABEL,
    businessDescription: BUSINESS_DESCRIPTION_LABEL,
    buildingManagerDescription: BUILDING_MANAGER_DESCRIPTION_LABEL,
    paDescription: PA_DESCRIPTION_LABEL
  };

  handleWidgetSelect(event) {
    const selectedVoice = this.profiliSelezionabili.find(
      (voice) =>
        voice.emittedValue === event.detail || voice.nomeMenu === event.detail
    );
    this.selectedProfileType = selectedVoice?.emittedValue || "";

    // Invia evento al contenitore
    this.dispatchEvent(
      new CustomEvent("profileselected", {
        detail: {
          value: this.selectedProfileType,
          label: selectedVoice?.nomeMenu || ""
        }
      })
    );
  }

  dynamicVoices = [];

  // Data Richiesta: 20260401 - 20260401_Revisione Testi MyAqp_01042026.md - Item 4
  get profileIntroItems() {
    return [
      {
        key: "private",
        title: this.labels.private,
        description: this.labels.privateDescription
      },
      {
        key: "business",
        title: this.labels.business,
        description: this.labels.businessDescription
      },
      {
        key: "buildingManager",
        title: this.labels.buildingManager,
        description: this.labels.buildingManagerDescription
      },
      {
        key: "pa",
        title: this.labels.paShort,
        description: this.labels.paDescription
      }
    ];
  }

  profiliSelezionabili = [
    {
      dataId: "menu1",
      nomeMenu: this.labels.private,
      // Valori tecnici cablati in italiano: il backend Apex li usa per le logiche e non deve ricevere label tradotte.
      emittedValue: PROFILE_TYPES.PRIVATE,
      descrizioneMenu: "",
      iconaMenu: "utility:home",
      sizeIcona: "large",
      isClickable: false
    },
    {
      dataId: "menu2",
      nomeMenu: this.labels.business,
      emittedValue: PROFILE_TYPES.BUSINESS,
      descrizioneMenu: "",
      iconaMenu: "utility:service_report",
      sizeIcona: "large",
      isClickable: false
    },
    {
      dataId: "menu3",
      nomeMenu: this.labels.buildingManager,
      emittedValue: PROFILE_TYPES.BUILDING_MANAGER,
      descrizioneMenu: "",
      iconaMenu: "utility:company",
      sizeIcona: "large",
      isClickable: false
    },
    {
      dataId: "menu4",
      nomeMenu: this.labels.paShort,
      emittedValue: PROFILE_TYPES.PUBLIC_ADMINISTRATION,
      descrizioneMenu: "",
      iconaMenu: "utility:tax_policy",
      sizeIcona: "large",
      isClickable: false
    }
  ];

  connectedCallback() {
    this.dynamicVoices = this.profiliSelezionabili;
  }
}