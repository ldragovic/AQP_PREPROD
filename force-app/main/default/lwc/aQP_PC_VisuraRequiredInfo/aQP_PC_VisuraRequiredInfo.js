import { LightningElement, track, wire } from "lwc";
import { withBasePath } from "c/aQP_urlUtils";
import updateContactRequiredInfo from "@salesforce/apex/AQP_RegistrationWizardController.updateContactRequiredInfo";
import getContactRequiredInfo from "@salesforce/apex/AQP_RegistrationWizardController.getContactRequiredInfo";
import getLegalFormValues from "@salesforce/apex/AQP_RegistrationWizardController.getLegalFormValues";
import { showLwrToast as showCentralizedToast } from "c/aQP_lwrToastService";

import LABEL_REQUIRED_INFO from "@salesforce/label/c.AQP_PC_RequiredCompanyInf";
import LABEL_COMPANY_REG from "@salesforce/label/c.AQP_PC_CompanyRegReport";
import LABEL_REG_ENTRY from "@salesforce/label/c.AQP_PC_RegisterEntry";
import LABEL_REA_NUMBER from "@salesforce/label/c.AQP_PC_REANumber";
import LABEL_REPORT_DATE from "@salesforce/label/c.AQP_PC_ReportDate";
import LABEL_LEGAL_FORM from "@salesforce/label/c.AQP_PC_LegalForm";
import LABEL_COMPETENT_CHAMBER from "@salesforce/label/c.AQP_PC_CompetentChamber";
import COMPANY_CONFIRM_DATA from "@salesforce/label/c.AQP_PC_ConfirmData";
import LABEL_INFORMATIONS_ACCURACY from "@salesforce/label/c.AQP_PC_InformationsAccuracy";
import LABEL_TOAST_TITLE_INFO from "@salesforce/label/c.AQP_PC_Toast_Title_Info";
import LABEL_TOAST_TITLE_ERROR from "@salesforce/label/c.AQP_PC_Toast_Title_Error";
import LABEL_TOAST_TITLE_SUCCESS from "@salesforce/label/c.AQP_PC_Toast_Title_Success";
import LABEL_NO_CONTACT_ASSOCIATED from "@salesforce/label/c.AQP_PC_PrivacyConsents_NoContactAssociated";
import LABEL_LOADING_ALT from "@salesforce/label/c.AQP_PC_Documenti_Common_Loading";
import LABEL_LEGAL_FORM_PLACEHOLDER from "@salesforce/label/c.AQP_PC_Registration_Legal_Form_Placeholder";
import LABEL_ERROR_LOAD_CONTACT_PREFIX from "@salesforce/label/c.AQP_PC_Visura_Error_LoadContact_Prefix";
import LABEL_SUCCESS_SAVE from "@salesforce/label/c.AQP_PC_Visura_Success_SaveData";
import LABEL_ERROR_UPDATE_GENERIC from "@salesforce/label/c.AQP_PC_Visura_Error_Update_Generic";
import LABEL_ERROR_SAVE_PREFIX from "@salesforce/label/c.AQP_PC_Visura_Error_Save_Prefix";

export default class AQP_PC_VisuraRequiredInfo extends LightningElement {
    labels = {
        requiredCompanyInfo: LABEL_REQUIRED_INFO,
        companyRegLabel: LABEL_COMPANY_REG,
        regEntryLabel: LABEL_REG_ENTRY,
        reaNumberLabel: LABEL_REA_NUMBER,
        reportDateLabel: LABEL_REPORT_DATE,
        legalFormLabel: LABEL_LEGAL_FORM,
        competentChamperLabel: LABEL_COMPETENT_CHAMBER,
        confirmDataLabel: COMPANY_CONFIRM_DATA,
        informationsAccuracyLabel: LABEL_INFORMATIONS_ACCURACY,
        toastTitleInfo: LABEL_TOAST_TITLE_INFO,
        toastTitleError: LABEL_TOAST_TITLE_ERROR,
        toastTitleSuccess: LABEL_TOAST_TITLE_SUCCESS,
        noContactAssociated: LABEL_NO_CONTACT_ASSOCIATED,
        spinnerAlt: LABEL_LOADING_ALT,
        legalFormPlaceholder: LABEL_LEGAL_FORM_PLACEHOLDER,
        errorLoadContactPrefix: LABEL_ERROR_LOAD_CONTACT_PREFIX,
        successSaveData: LABEL_SUCCESS_SAVE,
        errorUpdateGeneric: LABEL_ERROR_UPDATE_GENERIC,
        errorSavePrefix: LABEL_ERROR_SAVE_PREFIX
    };

    @track formData = {};
    @track allRequiredFieldsValid = false;
    @track attestatoDati = false;
    @track isConfirmDisabled = true;
    @track isLoadingInfo = true;
    @track selectedLegalForm;
    @track legalFormOptions = [];

    @wire(getLegalFormValues)
    wiredLegalForms({ data, error }) {
        if (data) {
            this.legalFormOptions = data.map((v) => ({
                label: v,
                value: v
            }));

            // Se nella lista è presente "None" (o "-Nessuno-") lo imposto come default
            const defaultOption = this.legalFormOptions.find((opt) => opt.value === "None" || opt.label === "-Nessuno-");
            if (defaultOption) {
                this.selectedLegalForm = defaultOption.value;
            }

            console.log("Opzioni forma giuridica:", JSON.stringify(this.legalFormOptions));
            console.log("Valore selezionato iniziale:", this.selectedLegalForm);
        } else if (error) {
            console.error("Errore caricamento picklist forma giuridica:", error);
        }
    }

    connectedCallback() {
        this.isLoadingInfo = true;
        this.loadContactDataToVerify();
    }

    formatLabelWithSingleParam(template, value) {
        return (template || "").replace("{0}", value || "");
    }

    loadContactDataToVerify() {
        getContactRequiredInfo()
            .then((contact) => {
                if (contact) {
                    const allFieldsPresent =
                        contact.AQP_Iscr_Registro_Imprese__c &&
                        contact.AQP_Numero_REA__c &&
                        contact.AQP_Data_Visura__c &&
                        contact.AQP_Forma_Giuridica__c &&
                        contact.AQP_Camera_Commercio__c;

                    const accountRecordType = contact.Account?.RecordType?.DeveloperName;
                    const redirectByRecordType = accountRecordType !== 'AQP_Impresa_WEB' && accountRecordType !== 'AQP_Impresa';
                    console.log('accountRecordType:', accountRecordType);
                    console.log('redirectByRecordType:', redirectByRecordType);
                    console.log('allFieldsPresent:', allFieldsPresent);
                    if (redirectByRecordType || allFieldsPresent) {
                        this.isLoadingInfo = false;
                        window.location.href = withBasePath("/");
                        return;
                    }

                    this.formData = {
                        iscrizioneRegistro: contact.AQP_Iscr_Registro_Imprese__c,
                        numeroREA: contact.AQP_Numero_REA__c,
                        dataVisura: this.formatDate(contact.AQP_Data_Visura__c),
                        formaGiuridica: contact.AQP_Forma_Giuridica__c,
                        cameraCommercio: contact.AQP_Camera_Commercio__c,
                        attestatoDati: false
                    };
                    this.populateFields(this.formData);
                    this.isLoadingInfo = false;
                } else {
                    console.error('Nessun contatto associato all\'utente corrente');
                    this.isLoadingInfo = false;
                    this.showLwrToast(this.labels.toastTitleInfo, this.labels.noContactAssociated, "info");
                }
            })
            .catch(error => {
                console.error('Errore caricamento dati contatto:', error);
                const msg = error?.body?.message || error?.message || 'Errore sconosciuto';
                this.isLoadingInfo = false;
                this.showLwrToast(this.labels.toastTitleError, this.formatLabelWithSingleParam(this.labels.errorLoadContactPrefix, msg), "error");
            });
    }

    handleDataVerify(event) {
        const isChecked = event.target.checked;
        this.attestatoDati = isChecked;
        console.log('Checkbox selezionata:', isChecked);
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
        const inputs = this.template.querySelectorAll('lightning-input, lightning-combobox');

        inputs.forEach(input => {
            const field = input.dataset.id;
            if (field && data[field] !== undefined) {
                input.value = data[field];
            }
        });

        console.log('data.attestatoDati in populateFields:', data.attestatoDati);
        if (data.attestatoDati !== undefined) {
            this.attestatoDati = data.attestatoDati;
            const attestatoCheckbox = this.template.querySelector('[data-id="attestatoDati"]');
            if (attestatoCheckbox) {
                attestatoCheckbox.checked = data.attestatoDati;
            }
        }
    }

    handleInputChange(event) {
        const field = event.target.dataset.id;
        const value = event.target.value;
        this.formData = {...this.formData, [field]: value};
        if (event.target.dataset.id === "formaGiuridica") {
            this.selectedLegalForm = event.target.value;
        }
        this.validateFields();
    }

    addValidationListeners() {
        const inputs = this.template.querySelectorAll('lightning-input, lightning-combobox');
        inputs.forEach(input => {
            input.addEventListener('change', this.validateFields.bind(this));
            input.addEventListener('blur', this.validateFields.bind(this));
            input.addEventListener('keyup', this.validateFields.bind(this));
        });
    }

    validateFields() {
        const inputs = this.template.querySelectorAll('lightning-input, lightning-combobox');
        let isValid = true;

        inputs.forEach(input => {
            const isRequired = input.required;
            const isDisabled = input.disabled;
            const value = input.value;
            if (isRequired && !isDisabled && (!value || value.trim() === "" || value === "-Nessuno-")) {
                isValid = false;
            }
        });

        console.log('All required fields valid:', isValid);
        console.log('attestatoDati:', this.attestatoDati);
        this.allRequiredFieldsValid = isValid && this.attestatoDati;
        this.isConfirmDisabled = !this.allRequiredFieldsValid;
        console.log('All required fields valid:', this.allRequiredFieldsValid);
        
    }

    handleConfirm() {
        this.isLoadingInfo = true;
        console.log('In HandleConfirm');
        try {
            const dataVisuraFormatted = this.formatDate(this.formData.dataVisura);
            const registrationData = {
                iscrizioneRegistro: this.formData.iscrizioneRegistro,
                numeroREA: this.formData.numeroREA,
                //dataVisura: this.userData.dataVisura,
                dataVisura: dataVisuraFormatted,
                formaGiuridica: this.formData.formaGiuridica,
                cameraCommercio: this.formData.cameraCommercio
            };

            updateContactRequiredInfo({ registrationData })
                .then(() => {
                    this.isLoadingInfo = false;
                    this.showLwrToast(this.labels.toastTitleSuccess, this.labels.successSaveData, "success");
                    setTimeout(() => {
                        window.location.href = withBasePath("/");
                    }, 2500);
                })
                .catch((error) => {
                    console.log("error registrationData:", registrationData);
                    let message = this.labels.errorUpdateGeneric;
                    if (error && error.body && error.body.message) {
                        message = error.body.message;
                    } else if (error && error.message) {
                        message = error.message;
                    }
                    this.isLoadingInfo = false;
                    this.showLwrToast(this.labels.toastTitleError, message, "error");
                });
        } catch (error) {
            this.isLoadingInfo = false;
            const message = error?.body?.message || error?.message || "";
            this.showLwrToast(this.labels.toastTitleError, this.formatLabelWithSingleParam(this.labels.errorSavePrefix, message), "error");
        }
    }

    formatDate(dateString) {
        if (!dateString) return "";
        const date = new Date(dateString);
        return date.toISOString().split("T")[0];
    }
    showLwrToast() {
        showCentralizedToast(this, ...arguments);
        return;
    }
}