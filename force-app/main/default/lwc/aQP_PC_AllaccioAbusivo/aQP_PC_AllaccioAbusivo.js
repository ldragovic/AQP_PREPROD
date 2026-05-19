import { LightningElement, track, api } from "lwc";
import { withBasePath, withVfPagePath } from "c/aQP_urlUtils";
import { showLwrToast as showCentralizedToast } from "c/aQP_lwrToastService";
import { NavigationMixin } from "lightning/navigation";
import { getCaseOrigin } from "c/aqp_pc_platformdetector";
import createCaseDocument from "@salesforce/apex/AQP_PC_AllaccioAbusivoController.createCaseDocument";
import verifyRecaptcha from "@salesforce/apex/AQP_PC_ReCaptchaController.verifyRecaptcha";

import LABEL_TICKET_CREATE_SUCCESS from "@salesforce/label/c.AQP_PC_Ticket_Create_Success";
import LABEL_TICKET_CREATE_ERROR from "@salesforce/label/c.AQP_PC_Ticket_Create_Error";
import LABEL_TOAST_TITLE_ERROR from "@salesforce/label/c.AQP_PC_Toast_Title_Error";
import LABEL_TOAST_TITLE_SUCCESS from "@salesforce/label/c.AQP_PC_Toast_Title_Success";
import LABEL_LOADING from "@salesforce/label/c.AQP_PC_Loading";
import LABEL_PAGE_BADGE from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_PageBadge";
import LABEL_PAGE_SUBTITLE from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_PageSubtitle";
import LABEL_ADDRESS from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_AddressLabel";
import LABEL_DESCRIPTION from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_Description_Label";
import LABEL_ATTACH_PHOTO_NOTE from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_AttachPhotoNote";
import LABEL_ATTACH_PHOTO from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_AttachPhoto";
import LABEL_IMAGE_SELECTED_PREFIX from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_ImageSelectedPrefix";
import LABEL_NO_IMAGE from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_NoImage";
import LABEL_SUBMIT_BUTTON from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_Button_Submit";
import LABEL_ADDRESS_STREET from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_Address_Street";
import LABEL_ADDRESS_CITY from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_Address_City";
import LABEL_ADDRESS_COUNTRY from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_Address_Country";
import LABEL_ADDRESS_PROVINCE from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_Address_Province";
import LABEL_ADDRESS_POSTAL_CODE from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_Address_PostalCode";
import LABEL_STREET_NUMBER from "@salesforce/label/c.AQP_PC_StreetNumber";
import LABEL_RECAPTCHA_IN_PROGRESS from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_Recaptcha_InProgress";
import LABEL_RECAPTCHA_PASSED from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_Recaptcha_Passed";
import LABEL_RECAPTCHA_FAILED from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_Recaptcha_Failed";
import LABEL_RECAPTCHA_ERROR from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_Recaptcha_Error";

export default class AQP_PC_AllaccioAbusivo extends NavigationMixin(LightningElement) {
    labels = {
        ticketCreated: LABEL_TICKET_CREATE_SUCCESS,
        ticketCreateError: LABEL_TICKET_CREATE_ERROR,
        toastTitleSuccess: LABEL_TOAST_TITLE_SUCCESS,
        toastTitleError: LABEL_TOAST_TITLE_ERROR,
        loading: LABEL_LOADING,
        pageBadge: LABEL_PAGE_BADGE,
        pageSubtitle: LABEL_PAGE_SUBTITLE,
        addressLabel: LABEL_ADDRESS,
        descriptionLabel: LABEL_DESCRIPTION,
        attachPhotoNote: LABEL_ATTACH_PHOTO_NOTE,
        attachPhoto: LABEL_ATTACH_PHOTO,
        imageSelectedPrefix: LABEL_IMAGE_SELECTED_PREFIX,
        noImage: LABEL_NO_IMAGE,
        submitButton: LABEL_SUBMIT_BUTTON,
        streetLabel: LABEL_ADDRESS_STREET,
        streetNumberLabel: LABEL_STREET_NUMBER,
        cityLabel: LABEL_ADDRESS_CITY,
        countryLabel: LABEL_ADDRESS_COUNTRY,
        provinceLabel: LABEL_ADDRESS_PROVINCE,
        postalCodeLabel: LABEL_ADDRESS_POSTAL_CODE,
        recaptchaInProgress: LABEL_RECAPTCHA_IN_PROGRESS,
        recaptchaPassed: LABEL_RECAPTCHA_PASSED,
        recaptchaFailed: LABEL_RECAPTCHA_FAILED,
        recaptchaError: LABEL_RECAPTCHA_ERROR
    };

    startURL;

    field = {
        label: this.labels.addressLabel,
        name: "indirizzoSegnalazione",
        address: true,
        disabled: false,
        required: true,
        streetValue: "",
        streetLabel: this.labels.streetLabel,
        civicoValue: "",
        civicoLabel: this.labels.streetNumberLabel,
        cityValue: "",
        cityLabel: this.labels.cityLabel,
        countryValue: "",
        countryLabel: this.labels.countryLabel,
        provinceValue: "",
        provinceLabel: this.labels.provinceLabel,
        postalCodeValue: "",
        postalCodeLabel: this.labels.postalCodeLabel
    };

    message;
    token;
    vfPageUrl = withVfPagePath("AQP_PC_LoginReCaptchaV3_VP");

    @track descrizioneInput = "";
    @track indirizzoInput = "";
    @track tipoDocOptions = [];
    @track fileBase64 = null;
    @track fileName = null;
    @track selectedFile = null;
    @api createdCaseId;

    @track successMessage = "";
    @track docError = "";

    parametriToSendBE = [];

    @track isSendDisabledVerify = false;

    @track isLoadingSegnalazione = false;
    tassonomiaRichiesta = "Verbale - Allacciamento - Abusivo";
    compilazioneForm = true;
    ticketResultMessage;
    isTicketSuccess = false;
    isTicketError = false;

    showRecDetail = false;

    get isSendDisabled() {
        return !this.isSendDisabledVerify;
    }

    handleIframeLoaded() {
        console.log("Iframe caricato");
    }

    connectedCallback() {
        const urlParams = new URLSearchParams(window.location.search);
        this.startURL = withBasePath("/");
        window.addEventListener("message", (event) => {
            if (event.data && event.data.action === "handleMessage") {
                this.handleMessage(event);
            }
        });
    }

    handleMessage(event) {
        if (event.data && event.data.recaptchaToken) {
            this.token = event.data.recaptchaToken;
            this.verifyToken();
        }
    }

    handleReq() {
        this.message = this.labels.recaptchaInProgress;
        const iframe = this.template.querySelector("iframe");
        if (iframe && iframe.contentWindow) {
            iframe.contentWindow.postMessage({ action: "executeCaptcha" }, "*");
        }
    }

    verifyToken() {
        verifyRecaptcha({ token: this.token })
            .then((result) => {
                const score = result.score;
                if (score >= 0.5) {
                    this.message = this.labels.recaptchaPassed;
                    console.log("Here the score > 0.5: ", score);
                    this.handleSave();
                } else {
                    this.message = this.labels.recaptchaFailed;
                    console.log("Here the score < 0.5: ", score);
                    this.showLwrToast(this.labels.toastTitleError, this.message, "error");
                }
                this.validateFields();
            })
            .catch(() => {
                this.message = this.labels.recaptchaError;
                console.log("Errore nella verifica del reCAPTCHA");
                this.showLwrToast(this.labels.toastTitleError, this.message, "error");
            });
    }

    handleNavigation(caseRecordId) {
        this[NavigationMixin.Navigate]({
            type: "standard__recordPage",
            attributes: {
                recordId: caseRecordId,
                objectApiName: "Case",
                actionName: "view"
            }
        });
    }

    goToHome() {
        this[NavigationMixin.Navigate]({
            type: "standard__webPage",
            attributes: { url: "/" }
        });
    }

    handleDescrizioneChange(event) {
        this.descrizioneInput = event.target.value;
        this.validateFields();
    }

    handleIndirizzoChange(event) {
        this.indirizzoInput = event.target.value;
        this.validateFields();
    }

    preventSubmit(event) {
        event.preventDefault();
    }

    handleChangeIndirizzo(event) {
        this.field.streetValue = event.target.street;
        this.field.cityValue = event.target.city;
        this.field.countryValue = event.target.country;
        this.field.provinceValue = event.target.province;
        this.field.postalCodeValue = event.target.postalCode;
    }

    validateFields() {
        const inputs = this.template.querySelectorAll("lightning-input, lightning-combobox, lightning-textarea");
        let isValid = true;

        inputs.forEach((input) => {
            const isRequired = input.required;
            const isDisabled = input.disabled;
            const value = input.value;

            if (isRequired && !isDisabled && (!value || value.trim() === "")) {
                isValid = false;
            }
        });

        console.log("All required fields valid:", isValid);
        const canProceed = isValid;
        this.isSendDisabledVerify = canProceed;
    }

    async handleSave() {
        console.log(JSON.stringify(this.field));
        try {
            this.isLoadingSegnalazione = true;

            const caseJson = {
                Case: {
                    Subject: "Segnalazione Allaccio Abusivo",
                    Description: "Allaccio Abusivo:\n Indirizzo segnalato:" + this.indirizzoInput + " \nDescrizione Violazione:" + this.descrizioneInput,
                    Origin: getCaseOrigin(),
                    AQP_PC_Input_Parameters__c: JSON.stringify({
                        Indirizzo: this.indirizzoInput,
                        Descrizione: this.descrizioneInput
                    })
                }
            };

            console.log("CASE JSON", JSON.stringify(caseJson));

            const result = await createCaseDocument({
                allFieldJson: JSON.stringify(caseJson),
                tassonomiaName: this.tassonomiaRichiesta,
                fileName: this.fileName,
                fileBody: this.fileBase64
            });

            if (result != null) {
                this.compilazioneForm = false;
                this.ticketResultMessage = this.labels.ticketCreated + result.Id;
                this.isTicketSuccess = true;
                this.createdCaseId = result.Id;
            } else {
                this.isTicketError = true;
                this.ticketResultMessage = this.labels.ticketCreateError;
                this.compilazioneForm = false;
                this.isLoadingSegnalazione = false;
                throw error;
            }
            this.isLoadingSegnalazione = false;
        } catch (error) {
            this.isTicketError = true;
            this.ticketResultMessage = this.labels.ticketCreateError;
            this.compilazioneForm = false;
            this.isLoadingSegnalazione = false;
            throw error;
        }
    }

    handleFileSelected(event) {
        const file = event.target.files[0];
        if (!file) return;

        this.selectedFile = file.name;
        this.fileName = "03-12 " + file.name;

        const reader = new FileReader();
        reader.onload = () => {
            const base64 = reader.result.split(",")[1];
            this.fileBase64 = base64;
            console.log("File caricato in Base64:", this.fileBase64?.substring(0, 50));
            this.validateFields();
        };
        reader.readAsDataURL(file);
    }

    async withLoading(fn) {
        this.isLoadingSegnalazione = true;
        try {
            return await fn();
        } catch (error) {
            console.error("withLoading error:", error);
            return undefined;
        } finally {
            this.isLoadingSegnalazione = false;
        }
    }
    showLwrToast() {
        showCentralizedToast(this, ...arguments);
        return;
    }
}