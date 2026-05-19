/**
 * Created by fabriziocitro on 30/07/25.
 */

import {LightningElement, track, api} from 'lwc';
import privacySave from "@salesforce/apex/AQP_MyProfileController.privacySave";
import getUserContactData from "@salesforce/apex/AQP_MyProfileController.getUserContactData";
import retrievePrivacyKnowledge from '@salesforce/apex/AQP_RegistrationWizardController.retrievePrivacyKnowledge';
import { showLwrToast as showCentralizedToast } from "c/aQP_lwrToastService";
import CONSENSO1_LABEL from '@salesforce/label/c.AQP_PC_consensoA_ArticleName';
import CONSENSO2_LABEL from '@salesforce/label/c.AQP_PC_consensoB_ArticleName';
import CONSENSO3_LABEL from '@salesforce/label/c.AQP_PC_consensoC_ArticleName';
import INFORMATIVA_LABEL from '@salesforce/label/c.AQP_PC_InformativaPrivacy_ArticleName';
import LABEL_LOADING from "@salesforce/label/c.AQP_PC_Loading";
import LABEL_PRIVACYCONSENTS_HEADER_TITLE from "@salesforce/label/c.AQP_PC_PrivacyConsents_Header_Title";
import LABEL_PRIVACYCONSENTS_HEADER_SUBTITLE from "@salesforce/label/c.AQP_PC_PrivacyConsents_Header_Subtitle";
import LABEL_PRIVACYCONSENTS_DATA_PROTECTION_TITLE from "@salesforce/label/c.AQP_PC_PrivacyConsents_DataProtection_Title";
import LABEL_PRIVACYCONSENTS_DATA_PROTECTION_INTRO from "@salesforce/label/c.AQP_PC_PrivacyConsents_DataProtection_Intro";
import LABEL_PRIVACYCONSENTS_CONSENT_DESC_DEL from "@salesforce/label/c.AQP_PC_PrivacyConsents_Consent_Description_Del";
import LABEL_PRIVACYCONSENTS_CONSENT_DESC_DELL from "@salesforce/label/c.AQP_PC_PrivacyConsents_Consent_Description_Dell";
import LABEL_PRIVACYCONSENTS_SAVE_SUCCESS from "@salesforce/label/c.AQP_PC_PrivacyConsents_SaveSuccessMessage";
import LABEL_PRIVACYCONSENTS_SAVE_ERROR from "@salesforce/label/c.AQP_PC_PrivacyConsents_SaveErrorMessage";
import LABEL_PRIVACYCONSENTS_SAVE_BUTTON from "@salesforce/label/c.AQP_PC_PrivacyConsents_SaveButton";
import LABEL_PRIVACYCONSENTS_NO_CONTACT from "@salesforce/label/c.AQP_PC_PrivacyConsents_NoContactAssociated";
import LABEL_PRIVACYCONSENTS_LOAD_DATA_ERROR from "@salesforce/label/c.AQP_PC_PrivacyConsents_LoadDataError";
import LABEL_PRIVACYCONSENTS_UPDATE_ERROR from "@salesforce/label/c.AQP_PC_PrivacyConsents_UpdateError";
import LABEL_READ_FULL_NOTICE from "@salesforce/label/c.AQP_PC_BollWeb_Link_Leggi_Informativa_Completa";
import LABEL_TOGGLE_ALT from "@salesforce/label/c.AQP_PC_BollWeb_Toggle_Espandi_Comprimi_Alt";
import LABEL_CONSENT_AGREE from "@salesforce/label/c.AQP_PC_PrivacyPolicy_Consent_Agree";
import LABEL_TOAST_TITLE_INFO from "@salesforce/label/c.AQP_PC_Toast_Title_Info";
import LABEL_TOAST_TITLE_ERROR from "@salesforce/label/c.AQP_PC_Toast_Title_Error";
import LABEL_TOAST_TITLE_SUCCESS from "@salesforce/label/c.AQP_PC_Toast_Title_Success";
import LABEL_PRIVACY_LOAD_ERROR from "@salesforce/label/c.AQP_PC_PrivacyPolicy_Load_Error";
import LABEL_UNKNOWN_ERROR from "@salesforce/label/c.AQP_PC_Documenti_Error_Unknown";

export default class AQP_PC_PrivacyEConsensi extends LightningElement {
    labels = {
        loading: LABEL_LOADING,
        headerTitle: LABEL_PRIVACYCONSENTS_HEADER_TITLE,
        headerSubtitle: LABEL_PRIVACYCONSENTS_HEADER_SUBTITLE,
        dataProtectionTitle: LABEL_PRIVACYCONSENTS_DATA_PROTECTION_TITLE,
        dataProtectionIntro: LABEL_PRIVACYCONSENTS_DATA_PROTECTION_INTRO,
        consentDescriptionDel: LABEL_PRIVACYCONSENTS_CONSENT_DESC_DEL,
        consentDescriptionDell: LABEL_PRIVACYCONSENTS_CONSENT_DESC_DELL,
        saveSuccessMessage: LABEL_PRIVACYCONSENTS_SAVE_SUCCESS,
        saveErrorMessage: LABEL_PRIVACYCONSENTS_SAVE_ERROR,
        saveButton: LABEL_PRIVACYCONSENTS_SAVE_BUTTON,
        noContactAssociated: LABEL_PRIVACYCONSENTS_NO_CONTACT,
        loadDataError: LABEL_PRIVACYCONSENTS_LOAD_DATA_ERROR,
        updateError: LABEL_PRIVACYCONSENTS_UPDATE_ERROR,
        readFullNotice: LABEL_READ_FULL_NOTICE,
        toggleAlt: LABEL_TOGGLE_ALT,
        consentAgree: LABEL_CONSENT_AGREE,
        toastTitleInfo: LABEL_TOAST_TITLE_INFO,
        toastTitleError: LABEL_TOAST_TITLE_ERROR,
        toastTitleSuccess: LABEL_TOAST_TITLE_SUCCESS,
        privacyLoadError: LABEL_PRIVACY_LOAD_ERROR,
        unknownError: LABEL_UNKNOWN_ERROR
    };

    @track consenso1 = false;
    @track consenso2 = false;
    @track consenso3 = false;
    @track saveSuccess = false;
    @track saveError = false;
    @track isLoadingPrivacy = true;
    @track saveDisabled = true;
    // WCAG 2.1 4.1.3 (PrivacyEConsensi): messaggi sintetici per annunciare stato accordion con riferimento esplicito
    @track accordionStatusMessage = "";
    @api privacyData;

    @track consensi = [];
    @track open = { privacy1: false, privacy2: false, privacy3: false, privacy4: false };
    @track consensiMap = {};

    consenso1Label =  CONSENSO1_LABEL;
    consenso2Label =  CONSENSO2_LABEL;
    consenso3Label =  CONSENSO3_LABEL;
    informativaLabel =  INFORMATIVA_LABEL;

    connectedCallback() {
        // WCAG 2.1 2.4.7 (PrivacyEConsensi): focus rinforzato solo durante navigazione da tastiera
        this._onKeyboardNav = (event) => this.handleKeyboardNavigationMode(event);
        this._onPointerNav = () => this.disableKeyboardNavigationMode();
        window.addEventListener("keydown", this._onKeyboardNav, true);
        window.addEventListener("mousedown", this._onPointerNav, true);
        window.addEventListener("touchstart", this._onPointerNav, true);

        if (this.privacyData && Object.keys(this.privacyData).length > 0) {
            this.setConsensi(this.privacyData);
            this.loadConsensi();
            this.isLoadingPrivacy = false;
        } else {
            this.loadContactData();
            this.loadConsensi();
        }
    }

    disconnectedCallback() {
        window.removeEventListener("keydown", this._onKeyboardNav, true);
        window.removeEventListener("mousedown", this._onPointerNav, true);
        window.removeEventListener("touchstart", this._onPointerNav, true);
        window.clearTimeout(this._accordionA11yTimer);
    }

    // WCAG 2.1 2.4.7 (PrivacyEConsensi): attivo stile focus "forte" solo per input da tastiera
    handleKeyboardNavigationMode(event) {
        if (event.key === "Tab") {
            this.enableKeyboardNavigationMode();
        }
    }

    enableKeyboardNavigationMode() {
        this.template.host.classList.add("keyboard-nav");
    }

    disableKeyboardNavigationMode() {
        this.template.host.classList.remove("keyboard-nav");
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

    setConsensi(data) {
        this.consenso1 = data.AQP_Consenso_Privacy_1__c ?? data.consenso1 ?? false;
        this.consenso2 = data.AQP_Consenso_Privacy_2__c ?? data.consenso2 ?? false;
        //this.consenso3 = data.AQP_Consenso_Privacy_3__c ?? data.consenso3 ?? false;
    }

    async loadContactData() {
        try {
            const result = await getUserContactData();
            if (result) {
                /*
                this.consenso1 = result.AQP_Consenso_Privacy_1__c;
                this.consenso2 = result.AQP_Consenso_Privacy_2__c;
                this.consenso3 = result.AQP_Consenso_Privacy_3__c;
                */
                this.setConsensi(result);
                this.dispatchEvent(new CustomEvent('privacyupdated', { detail: result }));
            } else {
                this.showLwrToast(this.labels.toastTitleInfo, this.labels.noContactAssociated, 'info');
            }
            this.isLoadingPrivacy = false;
        } catch (error) {
            this.isLoadingPrivacy = false;
            console.error('Errore recupero contact:', error);
            const msg = error?.body?.message || error?.message || this.labels.unknownError;
            this.showLwrToast(this.labels.toastTitleError, this.labels.loadDataError.replace('{0}', msg), 'error');
        }
    }

    preventSubmit(event) {
        event.preventDefault();
    }

    markFormDirty() {
        this.saveDisabled = false;
        this.saveSuccess = false;
        this.saveError = false;
    }

    handleConsenso1Change(event) {
        this.consenso1 = event.target.checked;
        this.markFormDirty();
    }

    handleConsenso2Change(event) {
        this.consenso2 = event.target.checked;
        this.markFormDirty();
    }

    handleConsenso3Change(event) {
        this.consenso3 = event.target.checked;
        this.markFormDirty();
    }

    handleToggleKeyDown(event) {
        const key = event.key;
        if (key !== " " && key !== "Enter") {
            return;
        }

        const toggle = event.target;
        if (!toggle || toggle.disabled) {
            event.preventDefault();
            event.stopPropagation();
            return;
        }

        // WCAG 2.1 2.1.1/3.2.2: Enter/Space sul toggle cambia solo lo stato del toggle, senza submit del form.
        event.preventDefault();
        event.stopPropagation();

        const nextChecked = !toggle.checked;
        toggle.checked = nextChecked;

        if (toggle.dataset.id === "consenso1") {
            this.consenso1 = nextChecked;
            this.markFormDirty();
        } else if (toggle.dataset.id === "consenso2") {
            this.consenso2 = nextChecked;
            this.markFormDirty();
        } else if (toggle.dataset.id === "consenso3") {
            this.consenso3 = nextChecked;
            this.markFormDirty();
        }
    }

    async handleSave() {
        this.isLoadingPrivacy = true;
        this.saveSuccess = false;
        this.saveError = false;
        const privacyCheck = {
            consenso1: this.consenso1,
            consenso2: this.consenso2,
            //consenso3: this.consenso3
        };

        privacySave({ privacyData: privacyCheck })
            .then(() => {
                this.isLoadingPrivacy = false;
                this.showLwrToast(this.labels.toastTitleSuccess, this.labels.saveSuccessMessage, 'success');
                this.saveSuccess = true;
                this.saveDisabled = true;
                this.dispatchEvent(new CustomEvent('privacyupdated', { detail: privacyCheck }));
                //this.successMessage = 'Consensi aggiornati con successo!';
            })
            .catch(error => {
                this.isLoadingPrivacy = false;
                console.error("error privacy update", JSON.stringify(error));
                this.saveError = true;
                let message = this.labels.updateError;
                if (error?.body && error.body.message) {
                    message = error.body.message;
                } else if (error?.message) {
                    message = error.message;
                }
                this.showLwrToast(this.labels.toastTitleError, message, 'error');
            });
    }

    formatLabel(labelTemplate, value) {
        return (labelTemplate || "").replace('{0}', value || '');
    }

    buildToggleLabel(consentTitle) {
        if (consentTitle) {
            return `${this.labels.consentAgree}: ${consentTitle}`;
        }
        return this.labels.consentAgree;
    }

    get consenso0Description() {
        return this.formatLabel(this.labels.consentDescriptionDell, this.cons4?.title);
    }

    get consenso0ToggleLabel() {
        return this.buildToggleLabel(this.cons4?.title);
    }

    get consenso1Description() {
        return this.formatLabel(this.labels.consentDescriptionDel, this.cons1?.title);
    }

    get consenso1ToggleLabel() {
        return this.buildToggleLabel(this.cons1?.title);
    }

    get consenso2Description() {
        return this.formatLabel(this.labels.consentDescriptionDel, this.cons2?.title);
    }

    get consenso2ToggleLabel() {
        return this.buildToggleLabel(this.cons2?.title);
    }

    get consenso3Description() {
        return this.formatLabel(this.labels.consentDescriptionDel, this.cons3?.title);
    }

    toggleSection(event) {
        event.preventDefault();
        event.stopPropagation();

        const key = event.currentTarget.dataset.section;
        const sectionTitle = event.currentTarget.dataset.sectionTitle || this.getSectionTitleForKey(key);
        const wrap = this.template.querySelector(`[data-wrap="${key}"]`);
        if (!wrap) return;

        this.open[key] = !this.open[key];

        wrap.classList.toggle("slds-is-open", this.open[key]);
        this.announceAccordionState(sectionTitle, this.open[key]);
    }

    // WCAG 2.1 4.1.3 (PrivacyEConsensi): evita annunci ambigui indicando sempre quale sezione viene aperta/chiusa
    announceAccordionState(sectionTitle, isOpen) {
        const safeTitle = sectionTitle || this.labels.readFullNotice;
        const stateLabel = isOpen ? "espansa" : "chiusa";
        this.accordionStatusMessage = "";
        window.clearTimeout(this._accordionA11yTimer);
        this._accordionA11yTimer = window.setTimeout(() => {
            this.accordionStatusMessage = `Informativa ${safeTitle} ${stateLabel}.`;
        }, 0);
    }

    getSectionTitleForKey(key) {
        const sectionTitleMap = {
            privacy1: this.cons1?.title,
            privacy2: this.cons2?.title,
            privacy3: this.cons3?.title,
            privacy4: this.cons4?.title
        };
        return sectionTitleMap[key] || this.labels.readFullNotice;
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
        return this.open.privacy1 ? "true" : "false";
    }

    get isPrivacy2Open() {
        return this.open.privacy2 ? "true" : "false";
    }

    get isPrivacy4Open() {
        return this.open.privacy4 ? "true" : "false";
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

    get cons1() {
        return this.consensiMap?.[this.consenso1Label] || {};
    }
    get cons2() {
        return this.consensiMap?.[this.consenso2Label] || {};
    }
    get cons3() {
        return this.consensiMap?.[this.consenso3Label] || {};
    }
    get cons4() {
        return this.consensiMap?.[this.informativaLabel] || {};
    }

    showLwrToast() {
        showCentralizedToast(this, ...arguments);
        return;
    }
}