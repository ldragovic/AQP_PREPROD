import { LightningElement, track, api, wire } from "lwc";
import getLegalFormValues from "@salesforce/apex/AQP_RegistrationWizardController.getLegalFormValues";
import getNazionalita from "@salesforce/apex/AQP_RegistrationWizardController.getNazionalita";
//import REGISTRATION_REQ_LABEL from '@salesforce/label/c.AQP_PC_RegistrationReq';
import NATURAL_PERSON_LABEL from "@salesforce/label/c.AQP_PC_Persona_Fisica";
import BUSINESS_LABEL from "@salesforce/label/c.AQP_PC_Business";
import BUILDING_MANAGER_LABEL from "@salesforce/label/c.AQP_PC_BuildingManager";
import PERSONAL_DATA_LABEL from "@salesforce/label/c.AQP_PC_Personal_Data";
import NAME_LABEL from "@salesforce/label/c.AQP_PC_Name";
import LASTNAME_LABEL from "@salesforce/label/c.AQP_PC_Lastname";
import NATIONALITY_LABEL from "@salesforce/label/c.AQP_PC_Nationality";
import TAX_ID_LABEL from "@salesforce/label/c.AQP_PC_TaxIdCode";
import COMPANY_REG_LABEL from "@salesforce/label/c.AQP_PC_CompanyRegReport";
import LABEL_REG_ENTRY from "@salesforce/label/c.AQP_PC_RegisterEntry";
import LABEL_REA_NUMBER from "@salesforce/label/c.AQP_PC_REANumber";
import LABEL_REPORT_DATE from "@salesforce/label/c.AQP_PC_ReportDate";
import LABEL_LEGAL_FORM from "@salesforce/label/c.AQP_PC_LegalForm";
import LABEL_COMPETENT_CHAMBER from "@salesforce/label/c.AQP_PC_CompetentChamber";
import LABEL_INFORMATIONS_ACCURACY from "@salesforce/label/c.AQP_PC_InformationsAccuracy";
import LABEL_VAT_NUMBER from "@salesforce/label/c.AQP_PC_VAT_Number";
import LABEL_BUSINESS_NAME from "@salesforce/label/c.AQP_PC_BusinessName";
import LABEL_ACTING_AS from "@salesforce/label/c.AQP_PC_ActingAs";
import LABEL_LEGAL_REPRESENTATIVE from "@salesforce/label/c.AQP_AssociaBP_RappresentanteLegale";
import LABEL_SELECT_PROGRESS_PLACEHOLDER from "@salesforce/label/c.AQP_PC_Registration_Placeholder_Select_Progress";
import LABEL_ADDITIONAL_INFO from "@salesforce/label/c.AQP_PC_Registration_Additional_Info";
import LABEL_PA_SINGLE_PROFILE_NOTICE from "@salesforce/label/c.AQP_PC_Registration_PA_Single_Profile_Notice";
import LABEL_LEGAL_FORM_PLACEHOLDER from "@salesforce/label/c.AQP_PC_Registration_Legal_Form_Placeholder";
import LABEL_VISURA_DATE_NOT_FUTURE from "@salesforce/label/c.AQP_PC_Registration_Visura_Date_Not_Future";
import LABEL_DOCUMENT_TITLE from "@salesforce/label/c.AQP_PC_Registration_Document_Title";
import LABEL_OPTION_ITALIAN from "@salesforce/label/c.AQP_PC_Registration_Option_Italian";
import LABEL_OPTION_GERMAN from "@salesforce/label/c.AQP_PC_Registration_Option_German";
import LABEL_OPTION_SPANISH from "@salesforce/label/c.AQP_PC_Registration_Option_Spanish";
import LABEL_COUNTRY_ITALY from "@salesforce/label/c.AQP_PC_Registration_Country_Italy";

const PROFILE_TYPES = Object.freeze({
  PRIVATE: "Persona Fisica",
  BUSINESS: "Impresa",
  BUILDING_MANAGER: "Amm. di Condominio",
  PUBLIC_ADMINISTRATION: "P.A."
});

export default class AQP_PC_RegistrationForm extends LightningElement {
  @api profileType;
  @api profileLabel;
  @api maxHeight;
  @api formData;
  @track allRequiredFieldsValid = false;
  @track attestatoDati = false;
  @track legalFormOptions = [];
  _cfPivaTouched = false;
  @track selectedLegalForm;

  naturalPersonLabel = NATURAL_PERSON_LABEL;
  businessLabel = BUSINESS_LABEL;
  buildingManagerLabel = BUILDING_MANAGER_LABEL;
  personalDataLabel = PERSONAL_DATA_LABEL;
  nameLabel = NAME_LABEL;
  lastNameLabel = LASTNAME_LABEL;
  nationalityLabel = NATIONALITY_LABEL;
  taxIdLabel = TAX_ID_LABEL;
  companyRegLabel = COMPANY_REG_LABEL;
  regEntryLabel = LABEL_REG_ENTRY;
  reaNumberLabel = LABEL_REA_NUMBER;
  reportDateLabel = LABEL_REPORT_DATE;
  legalFormLabel = LABEL_LEGAL_FORM;
  competentChamperLabel = LABEL_COMPETENT_CHAMBER;
  informationsAccuracyLabel = LABEL_INFORMATIONS_ACCURACY;
  vatNumberLabel = LABEL_VAT_NUMBER;
  businessNameLabel = LABEL_BUSINESS_NAME;
  actingAsLabel = LABEL_ACTING_AS;

  labels = {
    legalRepresentativeValue: LABEL_LEGAL_REPRESENTATIVE,
    placeholderSelectProgress: LABEL_SELECT_PROGRESS_PLACEHOLDER,
    additionalInfo: LABEL_ADDITIONAL_INFO,
    paSingleProfileNotice: LABEL_PA_SINGLE_PROFILE_NOTICE,
    legalFormPlaceholder: LABEL_LEGAL_FORM_PLACEHOLDER,
    visuraDateNotFuture: LABEL_VISURA_DATE_NOT_FUTURE,
    documentTitle: LABEL_DOCUMENT_TITLE,
    optionItalian: LABEL_OPTION_ITALIAN,
    optionGerman: LABEL_OPTION_GERMAN,
    optionSpanish: LABEL_OPTION_SPANISH,
    countryItaly: LABEL_COUNTRY_ITALY
  };
  companyTaxOrVatRequiredMessage =
    "Inserire Codice Fiscale Impresa oppure Partita IVA.";

  @wire(getLegalFormValues)
  wiredLegalForms({ data, error }) {
    if (data) {
      this.legalFormOptions = data.map((v) => ({
        label: v,
        value: v
      }));

      // Se nella lista è presente "None" (o "-Nessuno-") lo imposto come default
      const defaultOption = this.legalFormOptions.find(
        (opt) => opt.value === "None" || opt.label === "-Nessuno-"
      );

      if (defaultOption) {
        this.selectedLegalForm = defaultOption.value;
      }

      console.log(
        "Opzioni forma giuridica:",
        JSON.stringify(this.legalFormOptions)
      );
      console.log("Valore selezionato iniziale:", this.selectedLegalForm);
    } else if (error) {
      console.error("Errore caricamento picklist forma giuridica:", error);
    }
  }

  /*
    @wire(getLegalFormValues)
    wiredLegalForms({ data, error }) {
        if (data) {
            this.legalFormOptions = data.map(v => ({
                label: v,
                value: v
            }));
        } else if (error) {
            console.error('Errore caricamento picklist forma giuridica:', error);
        }
    }
    */

  options = [
    { label: this.labels.optionItalian, value: this.labels.optionItalian },
    { label: this.labels.optionGerman, value: this.labels.optionGerman },
    { label: this.labels.optionSpanish, value: this.labels.optionSpanish }
  ];

  get currentProfile() {
    return this.currentStep.toString();
  }

  get isNotPersonaFisica() {
    return this.profileType !== PROFILE_TYPES.PRIVATE;
  }

  get isNotCondominio() {
    return this.profileType !== PROFILE_TYPES.BUILDING_MANAGER;
  }

  get isImpresa() {
    return this.profileType === PROFILE_TYPES.BUSINESS;
  }

  get isBusinessTaxCodeRequired() {
    return !this.isImpresa;
  }

  get isPA() {
    return this.profileType === PROFILE_TYPES.PUBLIC_ADMINISTRATION;
  }

  get isPrivato() {
    return this.profileType === PROFILE_TYPES.PRIVATE;
  }

  get isCondominio() {
    return this.profileType === PROFILE_TYPES.BUILDING_MANAGER;
  }

  get profileDisplayLabel() {
    return this.profileLabel || this.profileType;
  }

  //RM FIX DATA
  dataVisuraValue = new Date(Date.now() - 86400000).toISOString().split("T")[0];

  handleChange(event) {
    console.log(event.target.value);
    if (event.target.dataset.id === "formaGiuridica") {
      this.selectedLegalForm = event.target.value;
    }
    console.log("Cambio valore:", event.target.dataset.id, event.target.value);
  }

  handleDataVerify(event) {
    const isChecked = event.target.checked;
    this.attestatoDati = isChecked;
    console.log("Checkbox selezionata:", isChecked);
  }

  @api
  getRegistrationData() {
    const data = {};
    const inputs = this.template.querySelectorAll(
      "lightning-input, lightning-combobox"
    );

    inputs.forEach((input) => {
      console.log(
        "-> campo:",
        input.label,
        "data-id=",
        input.dataset.id,
        "value=",
        input.value
      );
      const field = input.dataset.id;
      const value = input.value;

      if (field && !input.disabled) {
        data[field] = value;
      }
    });

    //data.profileType = this.profileType;
    data.attestatoDati = this.attestatoDati;
    return data;
  }

  renderedCallback() {
    // Evito che venga settato più volte lo stesso observer
    if (!this._initialized) {
      this.addValidationListeners();
      this._initialized = true;
    }

    if (this.formData && !this._dataPopulated) {
      this.populateFields(this.formData);
      this.validateFields(); // forzo la validazione
      this._dataPopulated = true;
    }
  }

  populateFields(data) {
    const inputs = this.template.querySelectorAll(
      "lightning-input, lightning-combobox"
    );

    inputs.forEach((input) => {
      const field = input.dataset.id;
      if (field && data[field] !== undefined) {
        input.value = data[field];
      }
    });

    console.log("data.attestatoDati in populateFields:", data.attestatoDati);
    if (data.attestatoDati !== undefined) {
      this.attestatoDati = data.attestatoDati;
      const attestatoCheckbox = this.template.querySelector(
        '[data-id="attestatoDati"]'
      );
      if (attestatoCheckbox) {
        attestatoCheckbox.checked = data.attestatoDati;
      }
    }
    getNazionalita({})
      .then((res) => {
        var tempOpt = [];
        var objSkip = [];
        var objTemp = {};
        objTemp.label = "Italia";
        objTemp.value = "Italia";
        tempOpt.push(objTemp);
        for (var naz of res) {
          if (objSkip.includes(naz.Nome_Paese__c)) {
            continue;
          }
          objTemp = {};
          objTemp.label = naz.Nome_Paese__c;
          objTemp.value = naz.Nome_Paese__c;
          objSkip.push(naz.Nome_Paese__c);
          tempOpt.push(objTemp);
        }
        this.options = tempOpt;
      })
      .catch((error) => {
        console.error("Errore: ", error);
      });
  }

  addValidationListeners() {
    const inputs = this.template.querySelectorAll(
      "lightning-input, lightning-combobox"
    );
    inputs.forEach((input) => {
      input.addEventListener("change", this.validateFields.bind(this));
      input.addEventListener("blur", this.handleBlurForValidation.bind(this));
      input.addEventListener("keyup", this.validateFields.bind(this));
    });
  }

  handleBlurForValidation(event) {
    const fieldId = event.target?.dataset?.id;
    if (fieldId === "codiceFiscaleBusiness" || fieldId === "partitaIVA") {
      this._cfPivaTouched = true;
    }
    this.validateFields();
  }

  validateFields() {
    const inputs = this.template.querySelectorAll(
      "lightning-input, lightning-combobox"
    );
    let isValid = true;

    inputs.forEach((input) => {
      const isRequired = input.required;
      const isDisabled = input.disabled;
      const value = input.value;

      if (
        isRequired &&
        !isDisabled &&
        (!value || value.trim() === "" || value === "-Nessuno-")
      ) {
        isValid = false;
      }

      //RM FIX DATA VISURA NON PUO ESSERE FUTURA
      if (input.dataset.id === "dataVisura") {
        input.setCustomValidity("");
        input.reportValidity();
        const dataVisuraValue = new Date(input.value);
        const today = new Date();
        if (dataVisuraValue > today) {
          input?.setCustomValidity(this.labels.visuraDateNotFuture);
          input?.reportValidity();
          isValid = false;
        }
      }
    });

    if (this.isImpresa) {
      const companyTaxInput = this.template.querySelector(
        '[data-id="codiceFiscaleBusiness"]'
      );
      const vatInput = this.template.querySelector('[data-id="partitaIVA"]');
      const companyTaxValue = (companyTaxInput?.value || "").trim();
      const vatValue = (vatInput?.value || "").trim();
      const hasCompanyTaxOrVat = Boolean(companyTaxValue || vatValue);

      if (this._cfPivaTouched) {
        if (companyTaxInput) {
          companyTaxInput.setCustomValidity(
            hasCompanyTaxOrVat ? "" : this.companyTaxOrVatRequiredMessage
          );
          companyTaxInput.reportValidity();
        }
        if (vatInput) {
          vatInput.setCustomValidity(
            hasCompanyTaxOrVat ? "" : this.companyTaxOrVatRequiredMessage
          );
          vatInput.reportValidity();
        }
      } else {
        if (companyTaxInput) {
          companyTaxInput.setCustomValidity("");
          companyTaxInput.reportValidity();
        }
        if (vatInput) {
          vatInput.setCustomValidity("");
          vatInput.reportValidity();
        }
      }

      if (!hasCompanyTaxOrVat) {
        isValid = false;
      }
    }

    // Verifico se la checkbox esiste nel DOM
    const attestatoCheckbox = this.template.querySelector(
      '[data-id="attestatoDati"]'
    );
    console.log("All required fields valid:", isValid);
    console.log("attestatoCheckbox:", !attestatoCheckbox);
    console.log("attestatoDati:", this.attestatoDati);
    //this.allRequiredFieldsValid = isValid && isValidCF && isValidCFBusiness && isValidPiva && (!attestatoCheckbox || this.attestatoDati);
    this.allRequiredFieldsValid =
      isValid && (!attestatoCheckbox || this.attestatoDati);

    console.log("All required fields valid:", this.allRequiredFieldsValid);
    const verifyNext = new CustomEvent("nextverify", {
      detail: this.allRequiredFieldsValid
    });
    this.dispatchEvent(verifyNext);
  }

  @api
  showFieldErrors(validationResults = {}) {
    Object.entries(validationResults).forEach(([key, { valid, message }]) => {
      const input = this.template.querySelector(`[data-id="${key}"]`);
      if (input) {
        input.setCustomValidity(valid ? "" : message);
        input.reportValidity();
      }
    });
  }

  connectedCallback() {
    document.title = this.labels.documentTitle;
  }
}