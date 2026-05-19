import { LightningElement, track, api } from "lwc";
import { showLwrToast as showCentralizedToast } from "c/aQP_lwrToastService";
import retrievePrivacyKnowledge from "@salesforce/apex/AQP_RegistrationWizardController.retrievePrivacyKnowledge";
import CONSENSO1_LABEL from "@salesforce/label/c.AQP_PC_consensoA_ArticleName";
import CONSENSO2_LABEL from "@salesforce/label/c.AQP_PC_consensoB_ArticleName";
import CONSENSO3_LABEL from "@salesforce/label/c.AQP_PC_consensoC_ArticleName";
import INFORMATIVA_LABEL from "@salesforce/label/c.AQP_PC_InformativaPrivacy_ArticleName";
import LABEL_LOADING from "@salesforce/label/c.AQP_PC_Loading";
import LABEL_TOGGLE_ALT from "@salesforce/label/c.AQP_PC_BollWeb_Toggle_Espandi_Comprimi_Alt";
import LABEL_READ_FULL_NOTICE from "@salesforce/label/c.AQP_PC_BollWeb_Link_Leggi_Informativa_Completa";
import LABEL_CHECKBOX_INFORMATIVA_VISTA from "@salesforce/label/c.AQP_PC_BollWeb_Checkbox_Informativa_Vista";
import LABEL_TOAST_TITLE_ERROR from "@salesforce/label/c.AQP_PC_Toast_Title_Error";
import LABEL_PRIVACY_INTRO_ACCOUNT from "@salesforce/label/c.AQP_PC_PrivacyPolicy_Intro_Account";
import LABEL_PRIVACY_NOTICE_TITLE from "@salesforce/label/c.AQP_PC_PrivacyPolicy_Notice_Title";
import LABEL_PRIVACY_DPO_CONTACT_INTRO from "@salesforce/label/c.AQP_PC_PrivacyPolicy_DPO_Contact_Intro";
import LABEL_PRIVACY_DPO_CONTACT_FORM from "@salesforce/label/c.AQP_PC_PrivacyPolicy_DPO_Contact_Form";
import LABEL_PRIVACY_DPO_CONTACT_EMAIL from "@salesforce/label/c.AQP_PC_PrivacyPolicy_DPO_Contact_Email";
import LABEL_PRIVACY_CONSENT_AGREE from "@salesforce/label/c.AQP_PC_PrivacyPolicy_Consent_Agree";
import LABEL_PRIVACY_CONSENT_DISAGREE from "@salesforce/label/c.AQP_PC_PrivacyPolicy_Consent_Disagree";
import LABEL_PRIVACY_LOAD_ERROR from "@salesforce/label/c.AQP_PC_PrivacyPolicy_Load_Error";

export default class AQP_PC_PrivacyPolicy extends LightningElement {
    labels = {
        loading: LABEL_LOADING,
        toggleAlt: LABEL_TOGGLE_ALT,
        readFullNotice: LABEL_READ_FULL_NOTICE,
        checkboxInformativaVista: LABEL_CHECKBOX_INFORMATIVA_VISTA,
        toastTitleError: LABEL_TOAST_TITLE_ERROR,
        introAccount: LABEL_PRIVACY_INTRO_ACCOUNT,
        noticeTitle: LABEL_PRIVACY_NOTICE_TITLE,
        dpoContactIntro: LABEL_PRIVACY_DPO_CONTACT_INTRO,
        dpoContactForm: LABEL_PRIVACY_DPO_CONTACT_FORM,
        dpoContactEmail: LABEL_PRIVACY_DPO_CONTACT_EMAIL,
        consentAgree: LABEL_PRIVACY_CONSENT_AGREE,
        consentDisagree: LABEL_PRIVACY_CONSENT_DISAGREE,
        privacyLoadError: LABEL_PRIVACY_LOAD_ERROR
    };

    @api maxHeight;
    @api privacyData;
    @track allRequiredFieldsValid = false;
    @track presaVisione = false;
    @track informativaLoading = true;

    @track consensi = [];
    @track open = { privacy1: false, privacy2: false, privacy3: false, privacy4: false };
    @track consensiMap = {};

    consenso1Label = CONSENSO1_LABEL;
    consenso2Label = CONSENSO2_LABEL;
    consenso3Label = CONSENSO3_LABEL;
    informativaLabel = INFORMATIVA_LABEL;

    options = [
        { label: this.labels.consentAgree, value: "true" },
        { label: this.labels.consentDisagree, value: "false" }
    ];

    connectedCallback() {
        this.loadConsensi();
    }

    async loadConsensi() {
        try {
            const result = await retrievePrivacyKnowledge();
            this.consensi = result.map((articolo, index) => ({
                id: articolo.Id,
                title: articolo.Title,
                content: articolo.AQP_Content__c,
                urlName: articolo.UrlName,
                index: index + 1
            }));
            console.log("Articoli caricati:", JSON.stringify(this.consensi));

            this.consensiMap = this.consensi.reduce((map, art) => {
                map[art.urlName] = art;
                return map;
            }, {});

            this.informativaLoading = false;
        } catch (error) {
            console.error("Errore nel caricamento articoli privacy", error);
            this.informativaLoading = false;
            this.showLwrToast(this.labels.toastTitleError, this.labels.privacyLoadError, "error");
        }
    }

    renderedCallback() {
        // Evito che venga settato più volte lo stesso observer
        if (!this._initialized) {
            this.addValidationListeners();
            this._initialized = true;
        }

        if (this.privacyData && !this._dataPopulated) {
            this.populateFields(this.privacyData);
            this.validateFields(); // forzo la validazione
            this._dataPopulated = true;
        }

        /*
        if (this.consensi?.length) {
            this.consensi.forEach(c => {
                const el = this.template.querySelector(`#sec-privacy${c.index}`);
                if (el && el.innerHTML.trim() === "") {
                    el.innerHTML = c.content || "";
                }
            });
        }
        */
    }

    populateFields(data) {
        const inputs = this.template.querySelectorAll("lightning-input, lightning-combobox");

        inputs.forEach((input) => {
            const field = input.dataset.id;
            if (field && data[field] !== undefined) {
                input.value = data[field];
            }
        });

        console.log("data.presaVisione:", data.presaVisione);
        if (data.presaVisione !== undefined) {
            this.presaVisione = data.presaVisione;
            const presaVisioneCheckbox = this.template.querySelector('[data-id="presaVisione"]');
            presaVisioneCheckbox.checked = data.presaVisione;
        }
    }

    addValidationListeners() {
        const inputs = this.template.querySelectorAll("lightning-input, lightning-combobox");
        inputs.forEach((input) => {
            input.addEventListener("change", this.validateFields.bind(this));
            input.addEventListener("blur", this.validateFields.bind(this));
            input.addEventListener("keyup", this.validateFields.bind(this));
        });
    }

    handleCheckboxChange(event) {
        const isChecked = event.target.checked;
        this.presaVisione = isChecked;
        console.log("Checkbox selezionata:", isChecked);
        /*
        const verifyNext = new CustomEvent('nextverify', {
        detail: isChecked
        });
        this.dispatchEvent(verifyNext);
        */
        this.validateFields();
    }

    @api
    getPrivacyData() {
        const data = {};
        const inputs = this.template.querySelectorAll("lightning-input, lightning-combobox");

        inputs.forEach((input) => {
            console.log("→ campo:", input.label, "data-id=", input.dataset.id, "value=", input.value);
            const field = input.dataset.id;
            const value = input.value;

            if (field && !input.disabled) {
                data[field] = value;
            }
        });

        data.presaVisione = this.presaVisione;
        return data;
    }

    validateFields() {
        const inputs = this.template.querySelectorAll("lightning-input, lightning-combobox");
        let isValid = true;

        inputs.forEach((input) => {
            const isRequired = input.required;
            const isDisabled = input.disabled;
            const value = input.value;

            if (isRequired && !isDisabled && (!value || value.trim() === "")) {
                isValid = false;
            }
        });

        // Verifico se la checkbox esiste nel DOM
        console.log("All required fields valid:", isValid);
        console.log("presaVisione:", this.presaVisione);
        this.allRequiredFieldsValid = isValid && this.presaVisione;

        console.log("All required fields valid:", this.allRequiredFieldsValid);
        const verifyNext = new CustomEvent("nextverify", {
            detail: this.allRequiredFieldsValid
        });
        this.dispatchEvent(verifyNext);
    }

    toggleSection(event) {
        event.stopPropagation();

        // WCAG 2.1 2.4.3 (Registrazione Nuovo Utente): stato espansione governato in modo reattivo per DOM/focus coerenti.
        const key = event.currentTarget.dataset.section;
        this.open = {
            ...this.open,
            [key]: !this.open[key]
        };
    }

    /*
    @track open = { privacy: false };

    get privacyIcon() {
        return this.open.privacy ? "utility:close" : "utility:add";
    }
    */

    get privacy1Icon() {
        return this.open.privacy1 ? "utility:close" : "utility:add";
    }
    get privacy2Icon() {
        return this.open.privacy2 ? "utility:close" : "utility:add";
    }
    get privacy3Icon() {
        return this.open.privacy3 ? "utility:close" : "utility:add";
    }

    get privacy4Icon() {
        return this.open.privacy4 ? "utility:close" : "utility:add";
    }

    get isPrivacy1Open() {
        return this.open.privacy1;
    }

    get isPrivacy2Open() {
        return this.open.privacy2;
    }

    get isPrivacy4Open() {
        return this.open.privacy4;
    }

    // WCAG 2.1 2.4.3 (Registrazione Nuovo Utente): classe SLDS coerente con stato aperto/chiuso per rendere visibile il contenuto.
    get privacy1SectionClass() {
        return `slds-section slds-m-bottom_xxx-small section-privacy ${this.open.privacy1 ? "slds-is-open" : ""}`.trim();
    }

    get privacy2SectionClass() {
        return `slds-section slds-m-bottom_xxx-small section-privacy ${this.open.privacy2 ? "slds-is-open" : ""}`.trim();
    }

    get privacy4SectionClass() {
        return `slds-section slds-m-bottom_xxx-small section-privacy ${this.open.privacy4 ? "slds-is-open" : ""}`.trim();
    }

    /*
    get cons1() {
        return this.consensi[0] || {};
    }
    get cons2() {
        return this.consensi[1] || {};
    }
    get cons3() {
        return this.consensi[2] || {};
    }

    get cons4() {
        //console.log('informativa generale:', this.consensi[3].content);
        return this.consensi[3] || {};
    }
    */

    get consenso1() {
        return this.consensiMap?.[this.consenso1Label] || {};
    }
    get consenso2() {
        return this.consensiMap?.[this.consenso2Label] || {};
    }
   /* get consenso3() {
        return this.consensiMap?.[this.consenso3Label] || {};
    }*/
    get consenso4() {
        return this.consensiMap?.[this.informativaLabel] || {};
    }
    showLwrToast() {
        showCentralizedToast(this, ...arguments);
        return;
    }

    keyboardMode = false;
    handleKeyDown(event) {
        if (event.key === "Tab") {
            this.keyboardMode = true;
        }
    }

    handleMouseDown() {
        this.keyboardMode = false;
    }

    handleCheckboxFocus(event) {
        if (this.keyboardMode) {
            event.currentTarget.classList.add("is-focused");
        }
    }

    handleCheckboxBlur(event) {
        event.currentTarget.classList.remove("is-focused");
    }
}