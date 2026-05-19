import { LightningElement, api } from "lwc";
import getBpList from "@salesforce/apex/AQP_PC_ProcessiController.getCustomerBpList";
import getContractList from "@salesforce/apex/AQP_PC_ProcessiController.getCustomerContractList";
import createCase from "@salesforce/apex/AQP_PC_ProcessiController.createWebCase";
import createDraftCase from "@salesforce/apex/AQP_PC_ProcessiController.createCaseBozza";
import updateDraftCase from "@salesforce/apex/AQP_PC_ProcessiController.updateCaseBozza";
import getDraftCaseList from "@salesforce/apex/AQP_PC_ProcessiController.getCaseBozza";
import getBozzaInfo from "@salesforce/apex/AQP_PC_ProcessiController.getCaseInfo";
import deleteCaseBozza from "@salesforce/apex/AQP_PC_ProcessiController.deleteDraft";
import deleteFile from "@salesforce/apex/AQP_PC_ProcessiController.deleteUploadedFile";
import handleUpload from "@salesforce/apex/AQP_PC_ProcessiController.restrictFileUpload";
import getCartaIdentitaApex from "@salesforce/apex/AQP_PC_ProcessiController.getDocumentoRiconoscimento";
import getAttachedFilesApex from "@salesforce/apex/AQP_PC_ProcessiController.getAttachedDocumentByChecklist";
import getUserContact from "@salesforce/apex/AQP_PC_ProcessiController.getUserMainContact";
import executeSendOTP from "@salesforce/apex/AQP_OTP_UtilityMethods.executeSendOTP";
import verifyOTP from "@salesforce/apex/AQP_OTP_UtilityMethods.verifyOTP";
import basePath from "@salesforce/community/basePath";
import USER_ID from "@salesforce/user/Id";
import { showLwrToast as showCentralizedToast } from "c/aQP_lwrToastService";
import { NavigationMixin } from "lightning/navigation";
import { getCaseOrigin } from "c/aqp_pc_platformdetector";

import LABEL_DRAFT_NUMBER from "@salesforce/label/c.AQP_PC_Bozza_Numero";
import LABEL_DRAFT_LAST_MODIFIED from "@salesforce/label/c.AQP_PC_Bozza_Ultima_Modifica";
import LABEL_DRAFT_SAVE_BUTTON from "@salesforce/label/c.AQP_PC_Button_Salva_Bozza";
import LABEL_CONTRACT_CHANGE_BUTTON from "@salesforce/label/c.AQP_PC_Button_Modifica_Contratto";
import LABEL_BACK_BUTTON from "@salesforce/label/c.AQP_PC_Button_Indietro";
import LABEL_NEXT_BUTTON from "@salesforce/label/c.AQP_PC_Button_Avanti";
import LABEL_SPINNER_TITLE from "@salesforce/label/c.AQP_PC_Spinner_Title";
import LABEL_SPINNER_MESSAGE from "@salesforce/label/c.AQP_PC_Spinner_Message";
import LABEL_TOAST_DRAFT_ERROR from "@salesforce/label/c.AQP_PC_Toast_Draft_Error";
import LABEL_TOAST_DRAFT_SUCCESS from "@salesforce/label/c.AQP_PC_Toast_Draft_Success";
import LABEL_TOAST_DRAFT_SELECT from "@salesforce/label/c.AQP_PC_Draft_Select";
import LABEL_TOAST_DRAFT_DELETE from "@salesforce/label/c.AQP_PC_TOAST_Draft_Delete";
import LABEL_TICKET_CREATE_SUCCESS from "@salesforce/label/c.AQP_PC_Ticket_Create_Success";
import LABEL_TICKET_CREATE_ERROR from "@salesforce/label/c.AQP_PC_Ticket_Create_Error";
import LABEL_TOAST_TITLE_ERROR from "@salesforce/label/c.AQP_PC_Toast_Title_Error";
import LABEL_TOAST_TITLE_SUCCESS from "@salesforce/label/c.AQP_PC_Toast_Title_Success";
import LABEL_TOAST_TITLE_WARNING from "@salesforce/label/c.AQP_PC_Toast_Title_Warning";
import LABEL_TOAST_SELECT_BP_WARNING from "@salesforce/label/c.AQP_PC_Select_BP_Message";
import LABEL_DATA_RECAP_TITLE from "@salesforce/label/c.AQP_PC_Data_Recap_Title";
import LABEL_BUTTON_CREATE_CASE from "@salesforce/label/c.AQP_PC_Button_Create_Ticket";
import LABEL_INFO_LAST_MODIFIED_DATE from "@salesforce/label/c.AQP_PC_Last_Modified_Date";
import LABEL_INFO_NO_BP from "@salesforce/label/c.AQP_PC_No_Bp_Message";
import LABEL_INFO_BP_ERROR from "@salesforce/label/c.AQP_PC_BP_Error";
import LABEL_INFO_NO_CONTRACT from "@salesforce/label/c.AQP_PC_No_Contract_Message";
import LABEL_INFO_CONTRACT_ERROR from "@salesforce/label/c.AQP_PC_Contract_Error";
import LABEL_ASSOCIA_BP_MESSAGE from "@salesforce/label/c.AQP_PC_Associa_BP_Message";
import LABEL_PROCESS_TITLE from "@salesforce/label/c.AQP_PC_Variazione_Dati_Anagrafici_Title";
import LABEL_STEP_PATH_1 from "@salesforce/label/c.AQP_PC_Dom_Step1_Title";
import LABEL_STEP_PATH_2 from "@salesforce/label/c.AQP_PC_Dom_Step2_Title";
import LABEL_STEP_PATH_3 from "@salesforce/label/c.AQP_PC_Dom_Step3_Title";
import LABEL_STEP_PATH_4 from "@salesforce/label/c.AQP_PC_Quietanza_Path_Step4";
import LABEL_STEP_TITLE_SELECT_CONTRACT from "@salesforce/label/c.AQP_PC_Dom_Step_Select_Contract";
import LABEL_STEP_TITLE_RECAP from "@salesforce/label/c.AQP_PC_Dom_Step4_Title";
import LABEL_STEP_TITLE_UPLOAD_DOCS from "@salesforce/label/c.AQP_PC_Quietanza_Step_UploadDocs";
import LABEL_NO_BP_FOUND from "@salesforce/label/c.AQP_PC_BollWeb_Message_No_BP_Trovato";
import LABEL_ASSOCIA_BP_BUTTON from "@salesforce/label/c.AQP_PC_Button_Associa_BP";
import LABEL_OPTION_SI from "@salesforce/label/c.AQP_PC_Option_Si";
import LABEL_OPTION_NO from "@salesforce/label/c.AQP_PC_Option_No";
import LABEL_RESEND_SMS from "@salesforce/label/c.AQP_PC_Button_Resend_Sms";
import LABEL_RESEND_EMAIL from "@salesforce/label/c.AQP_PC_Button_Resend_Email";
import LABEL_SEND_OTP from "@salesforce/label/c.AQP_PC_Button_Send_Otp";
import LABEL_CONFIRM_BUTTON from "@salesforce/label/c.AQP_PC_Button_Confirm";
import LABEL_OTP_INPUT from "@salesforce/label/c.AQP_PC_Label_Otp_Input";
import LABEL_EMAIL_ADDRESS from "@salesforce/label/c.AQP_PC_Email_Address";
import LABEL_PHONE_VALIDATED_MSG from "@salesforce/label/c.AQP_PC_Phone_Validated_Msg";
import LABEL_UPLOAD_ID_DOC from "@salesforce/label/c.AQP_PC_Label_Upload_Id_Doc";
import LABEL_CARTA_IDENTITA from "@salesforce/label/c.AQP_PC_Documento_Identita";
import LABEL_ID_DOC_MISSING_MSG from "@salesforce/label/c.AQP_PC_Id_Doc_Missing_Msg";
import LABEL_UPLOADED_ID_DOC from "@salesforce/label/c.AQP_PC_Label_Uploaded_Id_Doc";
import LABEL_CLICK_HERE from "@salesforce/label/c.AQP_PC_Click_Here_Label";
import LABEL_INFO_CHECKBOX from "@salesforce/label/c.AQP_PC_Label_Informativa_Checkbox";
import LABEL_DOC_UPLOADED_PREFIX from "@salesforce/label/c.AQP_PC_Documenti_Msg_UploadedFile_Prefix";
import LABEL_ALT_DELETE from "@salesforce/label/c.AQP_PC_Alt_Delete";
import LABEL_UPLOAD_TOO_LARGE from "@salesforce/label/c.AQP_PC_Upload_File_Too_Large";
import LABEL_DOC_UPLOAD_SUCCESS from "@salesforce/label/c.AQP_PC_Document_Upload_Success";
import LABEL_DOC_REMOVED_SUCCESS from "@salesforce/label/c.AQP_PC_documentRemovedSuccess";
import LABEL_DOC_REMOVED_ERROR from "@salesforce/label/c.AQP_PC_documentRemovedError";
import LABEL_PHONE_REQUIRED from "@salesforce/label/c.AQP_PC_Validation_Inserire_Numero_Telefono";
import LABEL_PHONE_INVALID from "@salesforce/label/c.AQP_PC_Validation_Inserire_Numero_Telefono_Valido";
import LABEL_PHONE_OTP_REQUIRED from "@salesforce/label/c.AQP_PC_Validation_Verificare_Telefono_OTP";
import LABEL_EMAIL_REQUIRED from "@salesforce/label/c.AQP_PC_BollWeb_Validation_Inserire_Email";
import LABEL_EMAIL_INVALID from "@salesforce/label/c.AQP_PC_Validation_Inserire_Indirizzo_Email_Valido";
import LABEL_OTP_SMS_REQUIRED from "@salesforce/label/c.AQP_PC_Validation_Inserire_OTP";
import LABEL_OTP_EMAIL_REQUIRED from "@salesforce/label/c.AQP_PC_Validation_Inserire_OTP_Email";
import LABEL_OTP_INVALID from "@salesforce/label/c.AQP_PC_OTP_Invalid_Error";
import LABEL_OTP_VERIFY_ERROR from "@salesforce/label/c.AQP_PC_OTP_Verify_Error";
import LABEL_AFCONS_OTP_SMS_SENT from "@salesforce/label/c.AQP_PC_AFCons_OtpSmsSent";
import LABEL_AFCONS_OTP_EMAIL_SENT from "@salesforce/label/c.AQP_PC_AFCons_OtpEmailSent";
import LABEL_AFCONS_OTP_SEND_ERROR from "@salesforce/label/c.AQP_PC_AFCons_OtpSendError";
import LABEL_AFCONS_OTP_MAX_ATTEMPTS from "@salesforce/label/c.AQP_PC_AFCons_OtpMaxAttempts";
import LABEL_AFCONS_PHONE_VERIFIED from "@salesforce/label/c.AQP_PC_AFCons_PhoneVerified";
import LABEL_AFCONS_EMAIL_VERIFIED from "@salesforce/label/c.AQP_PC_AFCons_EmailVerified";
import LABEL_AFCONS_BUTTON_CHANGE_EMAIL from "@salesforce/label/c.AQP_PC_AFCons_ButtonChangeEmail";
import LABEL_AFCONS_INPUT_EMAIL_INVALID from "@salesforce/label/c.AQP_PC_AFCons_InputEmailInvalid";
import LABEL_AFCONS_OTP_INPUT from "@salesforce/label/c.AQP_PC_Label_Otp_Input";
import LABEL_AFCONS_OTP_RESEND from "@salesforce/label/c.AQP_PC_AFCons_ButtonResendOtp";
import LABEL_AFCONS_CHANGE_PHONE from "@salesforce/label/c.AQP_PC_BollWeb_Validation_Validare_Cellulare";
import LABEL_RECESSO_TITLE from "@salesforce/label/c.AQP_PC_Recesso_Title";
import LABEL_RECESSO_STEP2_TITLE from "@salesforce/label/c.AQP_PC_Recesso_Step2_Title";
import LABEL_RECESSO_ACCESSIBILE_LABEL from "@salesforce/label/c.AQP_PC_Recesso_Accessibile_Label";
import LABEL_RECESSO_ACCESSIBILE_PLACEHOLDER from "@salesforce/label/c.AQP_PC_Recesso_Accessibile_Placeholder";
import LABEL_RECESSO_ACCESSIBILE_REQUIRED from "@salesforce/label/c.AQP_PC_Recesso_Accessibile_Required";
import LABEL_RECESSO_EMAIL_OTP_REQUIRED from "@salesforce/label/c.AQP_PC_Recesso_Email_Otp_Required";
import LABEL_RECESSO_INFO_MOROSITA_TEXT from "@salesforce/label/c.AQP_PC_Recesso_Informativa_Morosita_Text";
import LABEL_RECESSO_INFO_MOROSITA_CHECK from "@salesforce/label/c.AQP_PC_Recesso_Informativa_Morosita_Check";
import LABEL_RECESSO_AVVERTENZA_TEXT from "@salesforce/label/c.AQP_PC_Recesso_Avvertenza_Text";
import LABEL_RECESSO_AVVERTENZA_CHECK from "@salesforce/label/c.AQP_PC_Recesso_Avvertenza_Check";
import LABEL_RECESSO_UPLOAD_FISCAL_DOC from "@salesforce/label/c.AQP_PC_Recesso_Upload_Fiscal_Doc";
import LABEL_RECESSO_CONTATORE_INACCESSIBILE_MSG from "@salesforce/label/c.AQP_PC_Recesso_Contatore_Inaccessibile_msg"; // Data Richiesta: 20260409 - 20260409_Revisione Testi MyAQP_09042026.md - Item 15
import LABEL_RECESSO_CASE_SUBJECT from "@salesforce/label/c.AQP_PC_Recesso_Case_Subject";
import LABEL_RECESSO_DESC_PREFIX from "@salesforce/label/c.AQP_PC_Recesso_Case_Description_Prefix";
import LABEL_RECESSO_DESC_EMAIL_PREFIX from "@salesforce/label/c.AQP_PC_Recesso_Case_Description_Email_Prefix";
import LABEL_RECESSO_DESC_ACCESS_PREFIX from "@salesforce/label/c.AQP_PC_Recesso_Case_Description_Accessibile_Prefix";
import LABEL_RECESSO_INFO_REQUIRED from "@salesforce/label/c.AQP_PC_Recesso_Informativa_Required";
import LABEL_RECESSO_ALLEGATO_FISCALE from "@salesforce/label/c.AQP_PC_Recesso_Attached_Fiscal_Doc";
import LABEL_RECESSO_LOREM_INFO_TEXT from "@salesforce/label/c.AQP_PC_Recesso_Informativa_Generale_Text";
import LABEL_REQUIRED_DOCUMENT from "@salesforce/label/c.AQP_PC_Documento_Obbligatorio";
import LABEL_SELECT_BP from "@salesforce/label/c.AQP_PC_BPSelector";

export default class AQP_PC_Recesso extends NavigationMixin(LightningElement) {
    labels = {
        draftNumberTitle: LABEL_DRAFT_NUMBER,
        draftUltimaModificaTitle: LABEL_DRAFT_LAST_MODIFIED,
        draftSaveButton: LABEL_DRAFT_SAVE_BUTTON,
        changeContractButton: LABEL_CONTRACT_CHANGE_BUTTON,
        backButton: LABEL_BACK_BUTTON,
        nextButton: LABEL_NEXT_BUTTON,
        spinnerTitle: LABEL_SPINNER_TITLE,
        spinnerMessage: LABEL_SPINNER_MESSAGE,
        toastDraftSuccess: LABEL_TOAST_DRAFT_SUCCESS,
        toastDraftError: LABEL_TOAST_DRAFT_ERROR,
        toastDraftSelect: LABEL_TOAST_DRAFT_SELECT,
        toastDraftDelete: LABEL_TOAST_DRAFT_DELETE,
        ticketCreated: LABEL_TICKET_CREATE_SUCCESS,
        ticketCreateError: LABEL_TICKET_CREATE_ERROR,
        toastTitleSuccess: LABEL_TOAST_TITLE_SUCCESS,
        toastTitleError: LABEL_TOAST_TITLE_ERROR,
        toastTitleWarning: LABEL_TOAST_TITLE_WARNING,
        selectBpWarning: LABEL_TOAST_SELECT_BP_WARNING,
        dateRecapInfo: LABEL_DATA_RECAP_TITLE,
        buttonCreateCase: LABEL_BUTTON_CREATE_CASE,
        lastModifiedDateMessage: LABEL_INFO_LAST_MODIFIED_DATE,
        noBpMessage: LABEL_INFO_NO_BP,
        bpRetrieveError: LABEL_INFO_BP_ERROR,
        noContractMessage: LABEL_INFO_NO_CONTRACT,
        contractRetrieveError: LABEL_INFO_CONTRACT_ERROR,
        associaBpMessage: LABEL_ASSOCIA_BP_MESSAGE,
        variazioneDatiAnagrafici: LABEL_PROCESS_TITLE,
        stepPath1: LABEL_STEP_PATH_1,
        stepPath2: LABEL_STEP_PATH_2,
        stepPath3: LABEL_STEP_PATH_3,
        stepPath4: LABEL_STEP_PATH_4,
        stepTitleSelectContract: LABEL_STEP_TITLE_SELECT_CONTRACT,
        stepTitleStep2: LABEL_RECESSO_STEP2_TITLE,
        stepTitleUploadDocs: LABEL_STEP_TITLE_UPLOAD_DOCS,
        stepTitleRecap: LABEL_STEP_TITLE_RECAP,
        noBpFound: LABEL_NO_BP_FOUND,
        associaBpButton: LABEL_ASSOCIA_BP_BUTTON,
        optionSi: LABEL_OPTION_SI,
        optionNo: LABEL_OPTION_NO,
        resendSms: LABEL_RESEND_SMS,
        resendEmail: LABEL_RESEND_EMAIL,
        sendOtp: LABEL_SEND_OTP,
        confirmButton: LABEL_CONFIRM_BUTTON,
        otpInput: LABEL_OTP_INPUT,
        emailAddress: LABEL_EMAIL_ADDRESS,
        phoneValidatedMsg: LABEL_PHONE_VALIDATED_MSG,
        cartaIdentita: LABEL_CARTA_IDENTITA,
        uploadIdDoc: LABEL_UPLOAD_ID_DOC,
        idDocMissingMessage: LABEL_ID_DOC_MISSING_MSG,
        uploadedIdDoc: LABEL_UPLOADED_ID_DOC,
        clickHereButton: LABEL_CLICK_HERE,
        infoCheckbox: LABEL_INFO_CHECKBOX,
        docUploadedPrefix: LABEL_DOC_UPLOADED_PREFIX,
        altDelete: LABEL_ALT_DELETE,
        uploadTooLarge: LABEL_UPLOAD_TOO_LARGE,
        docUploadSuccess: LABEL_DOC_UPLOAD_SUCCESS,
        docRemovedSuccess: LABEL_DOC_REMOVED_SUCCESS,
        docRemovedError: LABEL_DOC_REMOVED_ERROR,
        validationPhoneRequired: LABEL_PHONE_REQUIRED,
        validationPhoneInvalid: LABEL_PHONE_INVALID,
        validationPhoneOtpRequired: LABEL_PHONE_OTP_REQUIRED,
        validationEmailRequired: LABEL_EMAIL_REQUIRED,
        validationEmailInvalid: LABEL_EMAIL_INVALID,
        validationOtpSmsRequired: LABEL_OTP_SMS_REQUIRED,
        validationOtpEmailRequired: LABEL_OTP_EMAIL_REQUIRED,
        otpInvalid: LABEL_OTP_INVALID,
        otpVerifyError: LABEL_OTP_VERIFY_ERROR,
        afconsOtpSmsSent: LABEL_AFCONS_OTP_SMS_SENT,
        afconsOtpEmailSent: LABEL_AFCONS_OTP_EMAIL_SENT,
        afconsOtpSendError: LABEL_AFCONS_OTP_SEND_ERROR,
        afconsOtpMaxAttempts: LABEL_AFCONS_OTP_MAX_ATTEMPTS,
        afconsPhoneVerified: LABEL_AFCONS_PHONE_VERIFIED,
        afconsEmailVerified: LABEL_AFCONS_EMAIL_VERIFIED,
        afconsButtonChangeEmail: LABEL_AFCONS_BUTTON_CHANGE_EMAIL,
        afconsInputEmailInvalid: LABEL_AFCONS_INPUT_EMAIL_INVALID,
        afconsOtpInput: LABEL_AFCONS_OTP_INPUT,
        afconsOtpResend: LABEL_AFCONS_OTP_RESEND,
        afconsChangePhone: LABEL_AFCONS_CHANGE_PHONE,
        formTitle: LABEL_RECESSO_TITLE,
        accessibileLabel: LABEL_RECESSO_ACCESSIBILE_LABEL,
        accessibilePlaceholder: LABEL_RECESSO_ACCESSIBILE_PLACEHOLDER,
        accessibileRequired: LABEL_RECESSO_ACCESSIBILE_REQUIRED,
        validationEmailOtpRequired: LABEL_RECESSO_EMAIL_OTP_REQUIRED,
        informativaMorositaText: LABEL_RECESSO_INFO_MOROSITA_TEXT,
        informativaMorositaCheck: LABEL_RECESSO_INFO_MOROSITA_CHECK,
        avvertenzaText: LABEL_RECESSO_AVVERTENZA_TEXT,
        avvertenzaCheck: LABEL_RECESSO_AVVERTENZA_CHECK,
        uploadFiscalDoc: LABEL_RECESSO_UPLOAD_FISCAL_DOC,
        contatoreInaccessibileMsg: LABEL_RECESSO_CONTATORE_INACCESSIBILE_MSG, // Data Richiesta: 20260409 - 20260409_Revisione Testi MyAQP_09042026.md - Item 15
        caseSubject: LABEL_RECESSO_CASE_SUBJECT,
        caseDescriptionPrefix: LABEL_RECESSO_DESC_PREFIX,
        caseDescriptionEmailPrefix: LABEL_RECESSO_DESC_EMAIL_PREFIX,
        caseDescriptionAccessPrefix: LABEL_RECESSO_DESC_ACCESS_PREFIX,
        infoRequired: LABEL_RECESSO_INFO_REQUIRED,
        allegatoFiscale: LABEL_RECESSO_ALLEGATO_FISCALE,
        informativaGeneraleText: LABEL_RECESSO_LOREM_INFO_TEXT,
        requiredDocument: LABEL_REQUIRED_DOCUMENT
    };

    //TITOLI E LABEL
    formTitle = this.labels.formTitle;
    pathStepOneLabel = this.labels.stepPath1;
    pathStepTwoLabel = this.labels.stepPath2;
    pathStepThreeLabel = this.labels.stepPath3;
    pathStepFourLabel = this.labels.stepPath4;

    //GESTIONE SCHERMATE
    compilazioneForm = true;
    ticketResultMessage;
    isTicketSuccess = false;
    isTicketError = false;
    showInfoContract = false;
    showFooterDetail = false;

    //GESTIONE BOZZE
    @api draftCaseId;
    draftCaseNumber;
    draftLastModifiedData;
    draftCaseList = [];
    showModalBozze = false;
    recordList = [];
    selectionMode = "bp";

    //CASE ED INPUTS
    tassonomiaRichiesta = "Contrattualistica - Recesso - Servizio";
    bpInput;
    bpId;
    contractInput;
    contractId;
    caId;
    phoneDisabled = true;
    emailDisabled = true;

    get optionsAccessibile() {
        return [
            { label: this.labels.optionSi, value: "Si" },
            { label: this.labels.optionNo, value: "No" }
        ];
    }

    handleAccessibileCheck(event) {
        this.accessibileValue = event.detail.value;
        // Data Richiesta: 20260409 - 20260409_Revisione Testi MyAQP_09042026.md - Item 15
        this.showAccessibileWarning = event.detail.value === "No";
    }

    bpSObjectList = [];
    contractSObjectList = [];

    //INPUT PROCESSO
    phoneValue;
    emailValue;
    //ubicazioneValue;
    accessibileValue = "Si";
    showAccessibileWarning = false; // Data Richiesta: 20260409 - 20260409_Revisione Testi MyAQP_09042026.md - Item 15
    informativaMorValue = false;
    avvertenzaValue = false;
    informativaValue = false;

    contactPhone;
    contactEmail;

    currentUserId = USER_ID;
    confermaInput;
    fieldInputMap = [];
    uploadedPhotoDocument = [];
    uploadedCartaIdentitaDocument = [];
    showMissingFiscalCodeDocument = false;

    // GESTIONE BP E CONTRATTO
    noRecordFound = false;
    noRecordMessage = this.labels.noBpFound;
    showAssociaOtherBp = false;
    associaBp = false;
    reselectBp = false;
    showAssociaBpModal = false;
    allegatoCaricato = "DOC_2_3";

    //SPINNER
    isLoading = false;

    get acceptedFormats() {
        return [".pdf", ".png"];
    }

    /*GET PER GLI STEPS*/
    currentStep = 1;
    lastStep = 5;
    get currentStepValue() {
        return String(this.currentStep);
    }

    get isBpSelectionMode() {
        return !this.showInfoContract && !this.bpId;
    }

    get isContractSelectionMode() {
        return !this.showInfoContract && !!this.bpId;
    }

    get canChangeContract() {
        if ((this.bpList?.length || 0) > 1) return true;
        if ((this.contractList?.length || 0) > 1) return true;
        return false;
    }

    get isFirstStep() {
        return this.currentStep === 1;
    }
    get isSecondStep() {
        return this.currentStep === 2;
    }
    get isThirdStep() {
        return this.currentStep === 3;
    }
    get isFourthStep() {
        return this.currentStep === 4;
    }
    get isLastStep() {
        return this.currentStep === this.lastStep;
    }

    get isCreateCaseStep() {
        return this.isFourthStep;
    }

    get stepTitle() {
        if (this.isFirstStep) return this.labels.stepTitleSelectContract;
        if (this.isSecondStep) return this.labels.stepTitleStep2;
        if (this.isThirdStep) return this.labels.stepTitleUploadDocs;
        if (this.isFourthStep) return this.labels.stepTitleRecap;
        return "";
    }

    modificaContratto() {
        this.showInfoContract = false;
        this.reselectBp = false;
        this.noRecordFound = false;
        this.contractId = null;
        this.contractInput = null;
        if ((this.bpList?.length || 0) === 1) {
            // Un solo BP: salta il selettore BP e torna direttamente alla scelta del contratto
            this.bpId = this.bpList[0].id;
            this.bpInput = this.bpList[0].id;
            this.selectionMode = "contract";
            this.showAssociaOtherBp = false;
        } else {
            // Più BP: torna al selettore BP
            this.bpId = null;
            this.bpInput = null;
            this.selectionMode = "bp";
            this.recordList = this.bpList;
            this.showAssociaOtherBp = true;
        }
    }

    // NAV
    isNextDisabled = false;
    isPreviousDisabled = false;
    informativaAperturaCaseChecked = false;

    get buttonNextLabel() {
        return this.isCreateCaseStep ? this.labels.buttonCreateCase : this.labels.nextButton;
    }
    showPhoneOtpSection = false;
    showEmailOtpSection = false;
    phoneFirstSendOtpSection = false;
    emailFirstSendOtpSection = false;

    get isSubmitDisabled() {
        return (
            this.isNextDisabled ||
            (this.isCreateCaseStep && !this.informativaAperturaCaseChecked)
        );
    }

    handleInformativaAperturaCaseChange(event) {
        this.informativaAperturaCaseChecked = event.detail.checked;
    }

    scrollTopOfThePage() {
        window.scrollTo({ top: 0, behavior: "smooth" });
    }

    //--------------------UI METHODS E WIZARD NAVIGATION---------------------------
    async handleNext() {
        this.scrollTopOfThePage();

        if (this.getFormDataByStep() === true) {
            // SALVO BOZZA AD OGNI AVANTI
            if (this.isFourthStep === false) {
                await this.withLoading(async () => {
                    await this.saveDraft();
                });
            } else {
                await this.withLoading(async () => {
                    await this.createTicket();
                });
            }

            if (this.isSecondStep === true) {
                this.isPreviousDisabled = false;
            }

            this.currentStep = this.currentStep + 1;

            if (this.isFourthStep === true) {
                this.fieldInputMap = this.popolateDataRecap();
                console.log("Dati raccolti: ", JSON.stringify(this.fieldInputMap));
            } else if (this.isLastStep === true) {
                console.log("Sto a next del ultimo creazione");
            }
        }
    }

    handlePrevious() {
        this.scrollTopOfThePage();
        if (this.currentStep === 1) {
            this.isPreviousDisabled = true;
        } else {
            this.currentStep = this.currentStep - 1;
        }
        if (this.compilazioneForm === false) {
            this.compilazioneForm = true;
        }
    }

    async handleFooterSelect(event) {
        await this.withLoading(async () => {
            if (event.detail.selectedType == "BP") {
                this.bpInput = event.detail.id;
                this.bpId = event.detail.id;
                this.selectionMode = "contract";
                await this.getContractByBP(this.bpId);
                this.recordList = this.contractList;
            } else {
                this.showInfoContract = true;
                this.contractInput = event.detail.id;
                this.contractId = event.detail.id;
                //GESTIONE CA
                const selectedContract = this.contractFullList?.find((contract) => contract.Id === this.contractId);
                //RECUPERO IL CA DALLA LISTA
                if (selectedContract) {
                    this.caId = selectedContract.AccountId;
                }
            }
        });
    }

    //--------------------CONNECTED CALLBACK--------------------------
    async connectedCallback() {
        await this.withLoading(async () => {
            await this.getCaseBozza();
            await this.getBusinessPartnerInfo();
            await this.getContactApex();
            const returnDocument = await this.getCartaIdentitaUtente();
            console.log("REUTRN DOC: ", JSON.stringify(returnDocument));
        });
    }

    //-------------------METODI APEX (RIFATTI)-----------------------------------
    async createCaseApex(caseJson) {
        try {
            const result = await createCase({
                allFieldJson: JSON.stringify(caseJson),
                caseId: this.draftCaseId,
                tassonomiaName: this.tassonomiaRichiesta
            });

            this.draftCaseNumber = result.CaseNumber;
            this.draftCaseId = result.Id;
            this.compilazioneForm = false;
            this.currentStep = 4;
            this.ticketResultMessage = this.labels.ticketCreated + " " + this.draftCaseNumber; // Data Richiesta: 20260409 - 20260409_Revisione Testi MyAQP_09042026.md - Item 12
            this.isTicketSuccess = true;

            return result;
        } catch (error) {
            this.isTicketError = true;
            this.ticketResultMessage = this.labels.ticketCreateError;
            this.compilazioneForm = false;
            this.currentStep = 4;
            throw error;
        }
    }

    async getCaseBozza() {
        try {
            const result = await getDraftCaseList({
                tassonomia: this.tassonomiaRichiesta
            });

            const tempRecordList = (result || []).map((item) => {
                const objtemp = {};
                objtemp.id = item.Id;
                objtemp.title = item.CaseNumber;
                objtemp.shortDesc = this.labels.lastModifiedDateMessage + this.formatDate(item.LastModifiedDate);

                const descriptionInfo =
                    (item.Account != undefined ? item.Account.Name : "") + "  " + (item.AQP_Contract__r != undefined ? item.AQP_Contract__r.AQP_Numero_Contratto__c : "") + "  " + (item.AQP_BillingAccount__r != undefined ? item.AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.Name : "");
                objtemp.longDesc = descriptionInfo;
                objtemp.selectedItem = false;
                return objtemp;
            });

            this.draftCaseList = tempRecordList;
            this.showModalBozze = this.draftCaseList.length > 0;

            return this.draftCaseList;
        } catch (error) {
            console.log("Error getCaseBozza: ", error);
            this.showModalBozze = false;
            throw error;
        }
    }

    async getDraftInfo(fieldList, draftId) {
        try {
            const result = await getBozzaInfo({
                fieldList: fieldList,
                caseId: draftId
            });

            console.log("CASE : ", JSON.stringify(result));
            console.log("CASE Numer : ", JSON.stringify(result.CaseNumber));
            console.log("CASE Date: ", JSON.stringify(result.LastModifiedDate));
            console.log("CASE Parameter: ", JSON.stringify(result.AQP_PC_Input_Parameters__c));
            this.draftCaseNumber = result.CaseNumber;
            this.draftLastModifiedData = result.LastModifiedDate;

            if (result.AQP_PC_Input_Parameters__c) {
                let draftSavedData = JSON.parse(result?.AQP_PC_Input_Parameters__c);

                if (draftSavedData) {
                    if (draftSavedData.Bp && draftSavedData.Contract) {
                        this.bpInput = draftSavedData.Bp;
                        this.bpId = draftSavedData.Bp;

                        if (this.bpId) {
                            await this.getContractByBP(this.bpId); // MI SERVE PER POPOLARE LA LISTA DEI CONTRATTI
                        }

                        this.caId = draftSavedData.CA;
                        this.contractInput = draftSavedData.Contract;
                        this.contractId = draftSavedData.Contract;
                        this.showInfoContract = true;
                    }
                    this.phoneValue = draftSavedData.TelefonoRichiedente;
                    this.phoneValidated = draftSavedData.TelefonoValidato;
                    this.phoneDisabled = this.phoneValidated;
                    this.emailValue = draftSavedData.EmailRichiedente;
                    this.emailValidated = draftSavedData.EmailValidato;
                    this.emailDisabled = this.emailValidated;
                    //valutare add checkbox
                    this.informativaMorValue = draftSavedData.InformativaMor;
                    this.avvertenzaValue = draftSavedData.Avvertenza;
                    this.accessibileValue = draftSavedData.Accessibile;
                    //this.ubicazioneValue = draftSavedData.Ubicazione;
                    this.informativaValue = draftSavedData.Informativa;
                }
            }

            return result;
        } catch (error) {
            console.log("getDraftInfo error: ", error);
            throw error;
        }
    }

    async insertDraftCase(caseJson) {
        try {
            const result = await createDraftCase({
                allFieldJson: JSON.stringify(caseJson),
                tassonomiaName: this.tassonomiaRichiesta
            });

            this.draftCaseId = result.Id;
            this.draftCaseNumber = result.CaseNumber;
            this.draftLastModifiedData = result.LastModifiedDate;

            this.showLwrToast(this.labels.toastTitleSuccess, this.labels.toastDraftSuccess, "success");
            return result;
        } catch (error) {
            console.log(error?.message || error);
            this.showLwrToast(this.labels.toastTitleError, this.labels.toastDraftError, "error");
            throw error;
        }
    }

    async updateDraftCaseApex(caseJson) {
        try {
            const result = await updateDraftCase({
                allFieldJson: JSON.stringify(caseJson),
                caseId: this.draftCaseId
            });

            this.draftCaseNumber = result.CaseNumber;
            this.draftLastModifiedData = result.LastModifiedDate;
            this.showLwrToast(this.labels.toastTitleSuccess, this.labels.toastDraftSuccess, "success");
            return result;
        } catch (error) {
            console.log("updateDraftCaseApex error: ", error);
            this.showLwrToast(this.labels.toastTitleError, error.message || this.labels.toastTitleError, "error");
            throw error;
        }
    }

    async deleteDraftCase(draftCaseId) {
        try {
            const result = await deleteCaseBozza({ caseId: draftCaseId });
            this.showLwrToast(this.labels.toastTitleSuccess, this.labels.toastDraftDelete, "success");
            await this.getCaseBozza(); // riallinea UI
            return result;
        } catch (error) {
            this.showLwrToast(this.labels.toastTitleWarning, this.labels.toastDraftError, "error");
            await this.getCaseBozza();
            throw error;
        }
    }

    //-----------------------------------UI OPERATIONS HANDLERS-----------------------------
    async createTicket() {
        const caseJson = {
            Case: {
                //Subject: this.labels.caseSubject,
                Subject: "Richiesta Recesso",
                Origin: getCaseOrigin(),
                AccountId: this.bpId,
                AQP_Contract__c: this.contractId,
                AQP_BillingAccount__c: this.caId,
                AQP_Contatore_Accessibile__c: this.accessibileValue,
                ContactEmail: this.contactEmail,
                ContactPhone: this.contactPhone,
                AQP_Numero_Ricontatto__c: this.phoneValue,
                AQP_Email_Ricontatto__c: this.emailValue,
                Description: this.buildCaseDescription(),
                /*
                    " \nAccettata informativa morosità " +
                    this.informativaMorValue +
                    " \nAccettata avvertenza rimozione impianto " +
                    this.avvertenzaValue + 
                    " \nAccettata informativa ",
                    this.informativaValue,
                    */
                //    Description:
                //        this.labels.caseDescriptionPrefix +
                //        this.phoneValue +
                //        this.labels.caseDescriptionEmailPrefix +
                //        this.emailValue +
                /*
                    " \nUbicazione:" +
                    this.ubicazioneValue +
                    */
                //        this.labels.caseDescriptionAccessPrefix +
                //        this.accessibileValue,
                /*
                    " \nAccettata informativa morosità " +
                    this.informativaMorValue +
                    " \nAccettata avvertenza rimozione impianto " +
                    this.avvertenzaValue + 
                    " \nAccettata informativa ",
                    this.informativaValue,
                    */
                AQP_PC_Input_Parameters__c: JSON.stringify({
                    Bp: this.bpId,
                    CA: this.caId,
                    Contract: this.contractId,
                    TelefonoRichiedente: this.phoneValue,
                    EmailRichiedente: this.emailValue,
                    Accessibile: this.accessibileValue,
                    //Ubicazione: this.ubicazioneValue,
                    InformativaMor: this.informativaMorValue,
                    Avvertenza: this.avvertenzaValue,
                    Informativa: this.informativaValue
                })
            }
        };
        await this.createCaseApex(caseJson);
    }

    popolateDataRecap() {
        const selectedContract = this.contractList.find((contract) => contract.id === this.contractId);

        const selectedBusinessPartner = this.bpList.find((businessPartner) => businessPartner.id === this.bpInput);

        //valutare informativa e avvertenza
        let recapData = [
            {
                sectionName: { label: this.labels.dateRecapInfo },
                sectionFields: [
                    { label: "Tassonomia", value: this.tassonomiaRichiesta },
                    {
                        label: "CODICE CLIENTE", // Data Richiesta: 20260409 - 20260409_Revisione Testi MyAQP_09042026.md - Item 17
                        value: selectedBusinessPartner.recordTitle.value
                    },
                    { label: "CONTRATTO", value: selectedContract.recordTitle.value }, // Data Richiesta: 20260409 - 20260409_Revisione Testi MyAQP_09042026.md - Item 17
                    {
                        label: "Telefono",
                        value: this.phoneValue
                    },
                    {
                        label: "Email",
                        value: this.emailValue
                    },
                    /*
                    {
                        label: "Ubicazione",
                        value: this.ubicazioneValue
                    },
                    */
                    {
                        label: "Contatore accessibile", // Data Richiesta: 20260409 - 20260409_Revisione Testi MyAQP_09042026.md - Item 17
                        value: this.accessibileValue
                    }
                ]
            }
        ];

        return recapData;
    }

    async getBusinessPartnerInfo() {
        this.noRecordFound = false;
        try {
            const result = await getBpList({});
            this.bpSObjectList = result;

            if ((result?.length || 0) > 0) {
                const tempAccountList = [];
                result.forEach((acc) => {
                    const tempBp = {
                        id: acc.Id,
                        recordTitle: {
                            label: "Codice BP",
                            value: acc.AQP_Business_Partner__c
                        },
                        recordSubTitle: { label: "Nome", value: acc.Name },
                        recordFields: [
                            {
                                label: "Indirizzo di Residenza/Sede Legale",
                                value: this.checkIsNullField(acc.vlocity_cmt__PremisesId__r?.Name) === true ? "No indirizzo di residenza" : acc?.vlocity_cmt__PremisesId__r?.Name
                            },
                            {
                                label: "Codice Fiscale",
                                value: acc.AQP_Codice_Fiscale__c
                            },
                            {
                                label: "Partita IVA",
                                value: acc.AQP_Partita_Iva__c
                            }
                        ],
                        showFooter: true,
                        footer: { label: LABEL_SELECT_BP, value: acc.Id }
                    };
                    tempAccountList.push(tempBp);
                });

                this.bpList = tempAccountList;
                if (this.bpList.length === 1) {
                    this.bpInput = this.bpList[0].id;
                    this.bpId = this.bpList[0].id;
                    this.selectionMode = "contract";
                    await this.getContractByBP(this.bpInput);
                } else {
                    this.selectionMode = "bp";
                    this.recordList = tempAccountList;
                }
                this.showAssociaOtherBp = true;
            } else {
                this.noRecordFound = true;
                this.noRecordMessage = this.labels.noBpMessage;
                this.associaBp = true;
                this.showAssociaOtherBp = false;
            }

            return this.bpList;
        } catch (error) {
            console.log("Error getBusinessPartnerInfo: ", error);
            this.noRecordFound = true;
            this.noRecordMessage = this.labels.bpRetrieveError;
            this.showAssociaOtherBp = false;
            throw error;
        }
    }

    //GESTIONE CA
    contractFullList = [];

    async getContractByBP(businessPartnerId) {
        this.reselectBp = false;
        this.noRecordFound = false;
        this.showAssociaOtherBp = false;

        try {
            const result = await getContractList({
                accountId: businessPartnerId
            });

            if ((result?.length || 0) > 0) {
                //GESTIONE CA
                this.contractFullList = result;
                const tempContractList = [];
                result.forEach((contract) => {
                    const tempContract = {
                        id: contract.Id,
                        recordTitle: {
                            label: "Contratto",
                            value: contract?.AQP_Numero_Contratto__c
                        },
                        recordSubTitle: {
                            label: "Nome",
                            value: contract?.Account?.Parent?.Name
                        },
                        /*recordFields: [
                            { label: "CA", value: contract?.Account?.Name },
                            {
                                label: "Data partenza",
                                value: contract?.StartDate
                            }
                        ],*/
                        showFooter: true,
                        footer: {
                            label: "Seleziona il Contratto",
                            value: contract?.Id
                        }
                    };
                    tempContractList.push(tempContract);
                });

                this.contractList = tempContractList;
                if (this.contractList.length === 1) {
                    this.contractInput = tempContractList[0].id;
                    this.contractId = tempContractList[0].id;
                    this.showInfoContract = true;
                    //GESTIONE CA
                    this.caId = this.contractFullList[0].AccountId;
                } else {
                    this.recordList = tempContractList;
                }
            } else {
                this.noRecordFound = true;
                this.noRecordMessage = this.labels.noContractMessage;
                this.reselectBp = true;
            }

            return this.contractList;
        } catch (error) {
            this.reselectBp = true;
            this.noRecordFound = true;
            this.noRecordMessage = this.labels.contractRetrieveError;
            throw error;
        }
    }

    //--------------------------------VALIDATION METHODS---------------------------------------
    checkIsNullField(fieldValue) {
        return fieldValue === null || fieldValue === undefined || fieldValue === "";
    }

    validateStepOne() {
        console.log("BP : ", JSON.stringify(this.bpInput));
        console.log("Contract : ", JSON.stringify(this.contractInput));
        if (!this.bpInput || !this.contractInput) {
            this.showLwrToast(this.labels.toastTitleWarning, this.labels.selectBpWarning, "warning");
            return false;
        }
        return true;
    }

    validateStepTwo() {
        let validationTwoPassed = true;
        this.resetValidations();

        const phoneInputCmp = this.template.querySelector("[data-id='phoneInput']");
        const phoneRegex = /^(\+39)?\s*\d{3}\s*\d{6,7}$/;

        const emailInputCmp = this.template.querySelector("[data-id='emailInput']");
        const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

        if (phoneInputCmp) {
            this.phoneValue = phoneInputCmp?.value;
            if (this.checkIsNullField(this.phoneValue)) {
                phoneInputCmp?.setCustomValidity(this.labels.validationPhoneRequired);
                phoneInputCmp?.reportValidity();
                validationTwoPassed = false;
            } else {
                const validPhone = phoneRegex.test(this.phoneValue);

                if (!validPhone) {
                    phoneInputCmp?.setCustomValidity(this.labels.validationPhoneInvalid);
                    phoneInputCmp?.reportValidity();
                    validationTwoPassed = false;
                } else if (!this.phoneValidated) {
                    if (this.phoneDisabled === false) {
                        phoneInputCmp?.setCustomValidity(this.labels.validationPhoneOtpRequired);
                        phoneInputCmp?.reportValidity();
                    } else {
                        this.showLwrToast(this.labels.toastTitleWarning, this.labels.validationPhoneOtpRequired, "warning");
                    }

                    validationTwoPassed = false;
                }
            }
        }

        if (emailInputCmp) {
            this.emailValue = emailInputCmp?.value;
            if (this.checkIsNullField(this.emailValue)) {
                emailInputCmp?.setCustomValidity(this.labels.validationEmailRequired);
                emailInputCmp?.reportValidity();
                validationTwoPassed = false;
            } else {
                const validEmail = emailRegex.test(this.emailValue);

                if (!validEmail) {
                    emailInputCmp?.setCustomValidity(this.labels.validationEmailInvalid);
                    emailInputCmp?.reportValidity();
                    validationTwoPassed = false;
                } else if (!this.emailValidated) {
                    if (this.emailDisabled === false) {
                        emailInputCmp?.setCustomValidity(this.labels.validationEmailOtpRequired);
                        emailInputCmp?.reportValidity();
                    } else {
                        this.showLwrToast(this.labels.toastTitleWarning, this.labels.validationEmailOtpRequired, "warning");
                    }

                    validationTwoPassed = false;
                }
            }
        }

        const accessibileInputCmp = this.template.querySelector("[data-id='accessibileInput']");
        if (accessibileInputCmp) {
            this.accessibileValue = accessibileInputCmp?.value;
            if (this.checkIsNullField(this.accessibileValue)) {
                accessibileInputCmp?.setCustomValidity(this.labels.accessibileRequired);
                accessibileInputCmp?.reportValidity();
                validationTwoPassed = false;
            }
        }

        /*
        const ubicazioneInputCmp = this.template.querySelector(
            "[data-id='ubicazioneInput']"
        );
        if (ubicazioneInputCmp) {
            this.ubicazioneValue = ubicazioneInputCmp?.value;
            if (this.checkIsNullField(this.ubicazioneValue)) {
                ubicazioneInputCmp?.setCustomValidity(
                    "Inserire l'ubicazione del contatore"
                );
                ubicazioneInputCmp?.reportValidity();
                validationTwoPassed = false;
            }
        }
        
        if (!this.informativaMorValue) {
            validationTwoPassed = false;
            this.showLwrToast(
                "Errore",
                "Per procedere all'invio della richiesta bisogna accettare l'informativa sulla morosità",
                "warning"
            );
        }

        if (!this.avvertenzaValue) {
            validationTwoPassed = false;
            this.showLwrToast(
                "Errore",
                "Per procedere all'invio della richiesta bisogna accettare l'avvertenza sulla rimozione impianto",
                "warning"
            );
        }

        */
        const informativaMorInputCmp = this.template.querySelector("[data-id='informativaMorInput']");

        if (informativaMorInputCmp) {
            this.informativaMorValue = informativaMorInputCmp?.checked;
            if (!this.informativaMorValue) {
                informativaMorInputCmp?.setCustomValidity(this.labels.informativaMorositaCheck);
                informativaMorInputCmp?.reportValidity();
                validationTwoPassed = false;
            }
        }

        const avvertenzaInputCmp = this.template.querySelector("[data-id='avvertenzaInput']");

        if (avvertenzaInputCmp) {
            this.avvertenzaValue = avvertenzaInputCmp?.checked;
            if (!this.avvertenzaValue) {
                avvertenzaInputCmp?.setCustomValidity(this.labels.avvertenzaCheck);
                avvertenzaInputCmp?.reportValidity();
                validationTwoPassed = false;
            }
        }

        return validationTwoPassed;
    }

    showMissingCartaIdentitaDocument = false;

    validateStepThree() {
        let validationThreePassed = true;
        this.showMissingCartaIdentitaDocument = false;
        this.showMissingFiscalCodeDocument = false;

        if (this.uploadedCartaIdentitaDocument.length === 0) {
            this.showMissingCartaIdentitaDocument = true;
            //validationThreePassed = false;
        }

        // Data Richiesta: 20260403 - 20260403_Dettaglio_ISSUE_03042026.md - Item 44
        if (this.uploadedPhotoDocument.length === 0) {
            this.showMissingFiscalCodeDocument = true;
            validationThreePassed = false;
        }

        // BSN: rimosso controllo informativa (Revisione Testi 2)
        // if (!this.informativaValue) {
        //     validationThreePassed = false;
        //     this.showLwrToast(this.labels.toastTitleError, this.labels.infoRequired, "warning");
        // }

        return validationThreePassed;
    }

    resetValidations() {
        this.template.querySelectorAll("lightning-input, lightning-textarea, lightning-combobox").forEach((inp) => {
            inp.setCustomValidity("");
            inp.reportValidity();
        });
    }

    getFormDataByStep() {
        let validationPassed = true;

        if (this.isFirstStep === true) {
            validationPassed = this.validateStepOne();
            if (validationPassed) {
                this.getDatiAnagraficiFromBp();
            }
        } else if (this.isSecondStep === true) {
            validationPassed = this.validateStepTwo();
        } else if (this.isThirdStep === true) {
            validationPassed = this.validateStepThree();
        }

        return validationPassed;
    }

    //------------------DRAFT OPERATION HANDLERS------------------//
    async saveDraft() {
        await this.withLoading(async () => {
            this.getFormDataByStep();
            const caseJson = {
                Case: {
                    Subject: "Richiesta Recesso",
                    Origin: getCaseOrigin(),

                    //Subject: this.labels.caseSubject,
                    AccountId: this.bpId,
                    AQP_Contract__c: this.contractId,
                    AQP_BillingAccount__c: this.caId,
                    AQP_Contatore_Accessibile__c: this.accessibileValue,
                    ContactEmail: this.contactEmail,
                    ContactPhone: this.contactPhone,
                    AQP_Numero_Ricontatto__c: this.phoneValue,
                    AQP_Email_Ricontatto__c: this.emailValue,
                    Description: this.buildCaseDescription(),
                    /*
                        " \nAccettata informativa sulla morosità " +
                        this.informativaMorValue + 
                        " \nAccettata avvertenza su rimozione impianto " +
                        this.avvertenzaValue + 
                        " \nAccettata informativa ",
                        this.informativaValue,
                        */
                    AQP_PC_Input_Parameters__c: JSON.stringify({
                        Bp: this.bpId,
                        CA: this.caId,
                        Contract: this.contractId,
                        TelefonoRichiedente: this.phoneValue,
                        TelefonoValidato: this.phoneValidated,
                        EmailRichiedente: this.emailValue,
                        EmailValidato: this.emailValidated,
                        //Ubicazione: this.ubicazioneValue,
                        Accessibile: this.accessibileValue,
                        InformativaMor: this.informativaMorValue,
                        Avvertenza: this.avvertenzaValue,
                        Informativa: this.informativaValue
                    })
                }
            };

            if (this.draftCaseId === null || this.draftCaseId === undefined) {
                await this.insertDraftCase(caseJson);
            } else {
                await this.updateDraftCaseApex(caseJson);
            }
        });
    }

    async handleBozzaSelect(event) {
        if (event.detail !== null && event.detail !== undefined) {
            this.draftCaseId = event.detail;
            const draftfieldList = ["CaseNumber", "LastModifiedDate", "AQP_PC_Input_Parameters__c"];
            await this.getDraftInfo(draftfieldList, this.draftCaseId);
            //RECUPERO I DOCUMENTI CHE MI SERVONO
            await this.getAttachedFile(this.draftCaseId);
        } else {
            this.showLwrToast(this.labels.toastTitleWarning, this.labels.toastDraftSelect, "info");
        }
    }

    async syncDraftCartaIdentita(draftIdentityDocument) {
        const profileIdentityDocumentId = this.uploadedCartaIdentitaDocument?.[0]?.documentId;
        const draftIdentityDocumentId = draftIdentityDocument?.ContentDocumentId;

        if (!this.draftCaseId || !profileIdentityDocumentId) {
            return;
        }

        if (draftIdentityDocumentId === profileIdentityDocumentId) {
            this.cartaIdentitaCaricata = true;
            return;
        }

        if (draftIdentityDocumentId) {
            await deleteFile({
                recordId: draftIdentityDocumentId,
                caseId: this.draftCaseId
            });
        }

        const uploadResult = await handleUpload({
            contentDocumentId: profileIdentityDocumentId,
            caseId: this.draftCaseId,
            documentType: "DOC_1_3"
        });

        this.cartaIdentitaCaricata = uploadResult === "OK";
    }

    async getAttachedFile() {
        const attachmentList = await getAttachedFilesApex({
            caseId: this.draftCaseId
        });
        console.log("ATTACHMENT LIST: ", JSON.stringify(attachmentList));
        const draftIdentityDocument = attachmentList?.DOC_1_3;

        if (attachmentList != null && attachmentList != undefined) {
            const codiceFisc = attachmentList[this.allegatoCaricato];
            this.uploadedPhotoDocument = codiceFisc ? [{ name: codiceFisc.ContentDocument.Title, documentId: codiceFisc.ContentDocumentId }] : [];
        }

        await this.syncDraftCartaIdentita(draftIdentityDocument);
    }

    async handleBozzaDelete(event) {
        if (event.detail != null && event.detail != undefined) {
            this.showModalBozze = false;
            await this.withLoading(async () => {
                await this.deleteDraftCase(event.detail);
            });
        } else {
            this.showLwrToast(this.labels.toastTitleWarning, this.labels.toastDraftSelect, "info");
        }
    }

    //----------------------------------------UTILITY METHODS-------------------------------
    async withLoading(fn) {
        this.isLoading = true;
        try {
            return await fn();
        } catch (error) {
            console.error("withLoading error:", error);
            return undefined;
        } finally {
            this.isLoading = false;
        }
    }

    get draftContractNumber() {
        return (
            this.selectedContract?.AQP_Numero_Contratto__c ||
            this.contrattoObj?.AQP_Numero_Contratto__c ||
            this.contractFullList?.find((contract) => contract.Id === this.contractId)?.AQP_Numero_Contratto__c ||
            this.contractList?.find((contract) => contract.id === this.contractId)?.recordTitle?.value ||
            null
        );
    }

    get draftBpCode() {
        return (
            this.codiceBp ||
            this.bpCode ||
            this.contractFullList?.find((contract) => contract.Id === this.contractId)?.AQP_CustomerAccount__r?.AQP_Business_Partner__c ||
            this.contractFullList?.find((contract) => contract.Id === this.contractId)?.Account?.Parent?.AQP_Business_Partner__c ||
            this.bpSObjectList?.find((businessPartner) => businessPartner.Id === this.bpInput)?.AQP_Business_Partner__c ||
            this.bpList?.find((businessPartner) => businessPartner.id === this.bpInput)?.recordTitle?.value ||
            null
        );
    }

    formatDate(dateToFormat) {
        const date = new Date(dateToFormat);
        return date.toLocaleString("it-IT", {
            day: "2-digit",
            month: "2-digit",
            year: "numeric",
            hour: "2-digit",
            minute: "2-digit"
        });
    }

    buildCaseDescription() {
        const fiscalCode = this.bpOriginalFiscalCode || this.fiscalCodeValue || "";
        const partitaIva = this.bpOriginalPartitaIva || this.partitaIvaValue || "";

        return [`Telefono: ${this.phoneValue || ""}`, `Email: ${this.emailValue || ""}`, `Accessibile: ${this.accessibileValue || ""}`, `CF: ${fiscalCode}`, `P.IVA: ${partitaIva}`].join("\n");
    }

    showLwrToast() {
        showCentralizedToast(this, ...arguments);
        return;
    }

    //----------------------------------------NAVIGATION---------------------------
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

    goToAssociaBP() {
        this[NavigationMixin.Navigate]({
            type: "comm__namedPage",
            attributes: { name: "AQP_Associazione_BP__c" }
        });
    }

    goToRecordDetail() {
        this.handleNavigation(this.draftCaseId);
    }

    goToHome() {
        this[NavigationMixin.Navigate]({
            type: "standard__webPage",
            attributes: { url: "/" }
        });
    }

    goToMyAQP() {
        this[NavigationMixin.Navigate]({
            type: "comm__namedPage",
            attributes: { name: "myAqp__c" },
            state: {
                tab: "documenti"
            }
        });
    }

    //**************METODI SPECIFICI PROCESSO*************************

    async getContactApex() {
        try {
            const contactInfo = await getUserContact();
            if (contactInfo) {
                if (!this.checkIsNullField(contactInfo.Phone)) {
                    this.phoneValue = contactInfo.Phone;
                    this.contactPhone = contactInfo.Phone;
                    this.phoneValidated = true;
                    this.phoneDisabled = true;
                } else {
                    this.phoneValidated = false;
                    this.phoneDisabled = false;
                }
                if (!this.checkIsNullField(contactInfo.Email)) {
                    this.emailValue = contactInfo.Email;
                    this.contactEmail = contactInfo.Email;
                    this.emailValidated = true;
                    this.emailDisabled = true;
                } else {
                    this.emailValidated = false;
                    this.emailDisabled = false;
                }
            } else {
                this.phoneValidated = false;
                this.phoneDisabled = false;
                this.emailValidated = false;
                this.emailDisabled = false;
            }
        } catch (error) {
            console.log("ERROR: ", error);
        }
    }

    async getDatiAnagraficiFromBp() {
        try {
            const selectedBusinessPartner = this.bpSObjectList.find((businessPartner) => businessPartner.Id === this.bpInput);
            console.log("SelectedBusinessPartner: ", JSON.stringify(selectedBusinessPartner));

            if (selectedBusinessPartner) {
                if (selectedBusinessPartner.RecordType.DeveloperName === "AQP_Privato") {
                    this.isPersonaFisica = true;

                    if (!this.draftCaseId) {
                        this.nameValue = selectedBusinessPartner.AQP_Nome__c;
                        this.surnameValue = selectedBusinessPartner.AQP_Cognome__c;
                        this.fiscalCodeValue = selectedBusinessPartner.AQP_Codice_Fiscale__c;
                    }

                    this.bpOriginalFiscalCode = selectedBusinessPartner.AQP_Codice_Fiscale__c;
                } else {
                    this.isPersonaFisica = false;

                    if (!this.draftCaseId) {
                        this.ragioneSocialeValue = selectedBusinessPartner.AQP_Ragione_Sociale__c;
                        this.fiscalCodeValue = selectedBusinessPartner.AQP_Codice_Fiscale__c;
                        this.partitaIvaValue = selectedBusinessPartner.AQP_Partita_Iva__c;
                    }

                    this.bpOriginalRagioneSociale = selectedBusinessPartner.AQP_Ragione_Sociale__c;

                    this.bpOriginalFiscalCode = selectedBusinessPartner.AQP_Codice_Fiscale__c;

                    this.bpOriginalPartitaIva = selectedBusinessPartner.AQP_Partita_Iva__c;
                }
            }
        } catch (error) {
            console.log("ERRORONE : ", JSON.stringify(error.message));
        }
    }

    fiscalCodeDocumentId;
    cartaIdentitaDocumentId;

    async handleDocUpload(cDocumentId, tipologiaDocumento) {
        const upReturn = await handleUpload({
            contentDocumentId: cDocumentId,
            caseId: this.draftCaseId,
            documentType: tipologiaDocumento
        });

        return upReturn;
    }

    async getCartaIdentitaUtente() {
        try {
            const documentLink = await getCartaIdentitaApex();
            console.log("Document: ", JSON.stringify(documentLink));
            const documentObj = [
                {
                    name: documentLink.ContentDocument.Title,
                    documentId: documentLink.ContentDocumentId
                }
            ];
            this.uploadedCartaIdentitaDocument = documentObj;
            return true;
        } catch (error) {
            throw error;
        }
    }

    async handleUploadCartaIdentita() {
        if (this.uploadedCartaIdentitaDocument.length > 0) {
            const docCartaId = this.uploadedCartaIdentitaDocument[0].documentId;
            await handleUpload({
                contentDocumentId: docCartaId,
                caseId: this.draftCaseId,
                documentType: "DOC_1_3"
            });
            this.cartaIdentitaCaricata = true;
        }
    }

    async handleUploadCodiceFiscale(event) {
        const files = event.detail.files || [];
        const tipologiaDocumento = "DOC_2_3";
        await this.withLoading(async () => {
            const uploadReturn = await this.handleDocUpload(files[0]?.documentId, tipologiaDocumento);
            if (uploadReturn === "KO") {
                this.showLwrToast(this.labels.toastTitleError, this.labels.uploadTooLarge, "error");
                this.uploadedPhotoDocument = [];
            } else {
                this.uploadedPhotoDocument = [files[files.length - 1]];
                console.log("UPLOAD RETURN ", JSON.stringify(uploadReturn));
                this.showLwrToast(this.labels.toastTitleSuccess, this.labels.docUploadSuccess, "success");
                this.fiscalCodeDocumentId = files[0]?.documentId;
                this.showMissingFiscalCodeDocument = false;
            }
        });
    }

    async deleteDocument(fileRecordId) {
        try {
            const result = await deleteFile({
                recordId: fileRecordId,
                caseId: this.draftCaseId
            }); // Boolean da Apex
            this.showLwrToast(this.labels.toastTitleSuccess, this.labels.docRemovedSuccess, "success");
            return result === true;
        } catch (error) {
            console.log("deleteDocument ERROR : ", JSON.stringify(error));
            this.showLwrToast(this.labels.toastTitleError, this.labels.docRemovedError, "error");
            throw error;
        }
    }

    async handleDeleteCodiceFiscale(event) {
        const id = event.currentTarget?.dataset?.id;
        if (!id) return;
        await this.withLoading(async () => {
            const ok = await this.deleteDocument(id);
            if (ok) this.uploadedPhotoDocument = [];
        });
    }

    async handleDeleteDocumentoIdentita(event) {
        const id = event.currentTarget?.dataset?.id;
        if (!id) return;
        await this.withLoading(async () => {
            const ok = await this.deleteDocument(id);
            if (ok) this.uploadedCartaIdentitaDocument = [];
        });
    }

    handleDownloadDocument(event) {
        const docId = event.currentTarget.dataset.documentId;
        console.log("CLICK", docId);
        const documentUrlDownload = basePath + "/sfc/servlet.shepherd/document/download/" + docId;
        window.open(documentUrlDownload, "_blank");
    }

    //-------------------------------GESTIONE OTP
    changePhone(event) {
        this.phoneValue = event?.detail?.value ?? event?.target?.value;
        const normalizedCurrent = (this.phoneValue || '').replace(/\s/g, '');
        const normalizedOriginal = (this.contactPhone || '').replace(/\s/g, '');
        if (normalizedOriginal && normalizedCurrent === normalizedOriginal) {
            this.phoneValidated = true;
            this.phoneFirstSendOtpSection = false;
            this.showPhoneOtpSection = false;
        } else {
            this.phoneValidated = false;
        }
    }

    changePhoneNumber(event) {
        const normalizedCurrent = (this.phoneValue || '').replace(/\s/g, '');
        const normalizedOriginal = (this.contactPhone || '').replace(/\s/g, '');
        const unchangedOriginalNumber = normalizedOriginal && normalizedCurrent === normalizedOriginal;

        // Always enable OTP flow on "Cambia", even if the number is unchanged
        this.phoneDisabled = false;
        this.phoneFirstSendOtpSection = true;
        this.showPhoneOtpSection = false;
        this.isOTPPhoneBTNDisabled = false;
        this.phoneValidated = false;
        this.otpPhoneError = null;
        this.phoneOtp = null;

        if (unchangedOriginalNumber) {
            this.phoneValue = this.contactPhone;
        }
    }

    changeEmailNumber(event) {
        this.emailDisabled = false;
        this.emailFirstSendOtpSection = true;
        this.showEmailOtpSection = false;
        //this.emailValue = null;
        this.isOTPEmailBTNDisabled = false;
        this.emailValidated = false;
    }

    isOTPPhoneBTNDisabled = false;
    isResend = false;
    otpPhoneError;
    phoneOtp;
    phoneValidated = false;

    isOTEmailBTNDisabled = false;
    isEmailResend = false;
    otpEmailError;
    emailOtp;
    emailValidated = false;
    emailError = "";

    async handleClickOtp(tipoInvio) {
        this.validateStepTwo(); //MI SALVO I DATI PER EVITARE CHE SI SBIANCHINO

        //const tipoInvio = "isSMS";
        let parametriToSendBE = [];

        parametriToSendBE[0] = tipoInvio;
        if (tipoInvio === "isSMS" && this.phoneValue) {
            parametriToSendBE[1] = this.phoneValue;
        } else if (tipoInvio === "isEmail" && this.emailValue) {
            parametriToSendBE[1] = this.emailValue;
        }

        await this.withLoading(async () => {
            try {
                const sendOtpResult = await executeSendOTP({
                    inputsFromFE: parametriToSendBE
                });

                if (sendOtpResult) {
                    if (tipoInvio === "isSMS") {
                        const otpMessage = this.labels.afconsOtpSmsSent;
                        this.isOTPPhoneBTNDisabled = true;
                        this.phoneDisabled = true;
                        this.showLwrToast(this.labels.toastTitleSuccess, otpMessage, "success");
                    } else if (tipoInvio === "isEmail") {
                        const otpMessage = this.labels.afconsOtpEmailSent;
                        this.isOTPEmailBTNDisabled = true;
                        this.emailDisabled = true;
                        this.showLwrToast(this.labels.toastTitleSuccess, otpMessage, "success");
                    }
                } else {
                    const otpErrorMessage = this.labels.afconsOtpSendError;
                    this.showLwrToast(this.labels.toastTitleError, otpErrorMessage, "error");
                }
            } catch (error) {
                console.log("handleClickOtp ERROR : ", JSON.stringify(error));
                this.showEmailOtpSection = false;
                this.showPhoneOtpSection = false;
                this.showLwrToast(this.labels.toastTitleError, this.labels.afconsOtpMaxAttempts, "error");
            }
        });
    }

    async verifyPhoneOtp() {
        const otpInputCmp = this.template.querySelector("[data-id='otpInput']");
        if (otpInputCmp) {
            this.phoneOtp = otpInputCmp?.value;
        }

        if (!this.phoneOtp || this.phoneOtp.length < 5) {
            this.otpPhoneError = this.labels.validationOtpSmsRequired;
            return;
        }

        try {
            const result = await verifyOTP({
                riferimento: this.phoneValue,
                otpInserito: this.phoneOtp
            });

            if (result === true) {
                this.successPhoneMessage = this.labels.afconsPhoneVerified;
                this.showPhoneOtpSection = false;
                this.phoneOtp = null;
                this.phoneOtpSentMsg = null;
                this.phoneValidated = true;
                await this.withLoading(async () => {
                    await this.saveDraft();
                });
            } else {
                this.otpPhoneError = this.labels.otpInvalid;
            }
        } catch (error) {
            this.otpPhoneError = this.labels.otpVerifyError;
        }
    }

    async verifyEmailOtp() {
        const otpEmailInputCmp = this.template.querySelector("[data-id='otpEmailInput']");
        if (otpEmailInputCmp) {
            this.emailOtp = otpEmailInputCmp?.value;
        }

        if (!this.emailOtp || this.emailOtp.length < 5) {
            this.otpEmailError = this.labels.validationOtpEmailRequired;
            return;
        }

        try {
            const result = await verifyOTP({
                riferimento: this.emailValue,
                otpInserito: this.emailOtp
            });

            if (result === true) {
                this.successEmailMessage = this.labels.afconsEmailVerified;
                this.showEmailOtpSection = false;
                this.emailOtp = null;
                this.emailOtpSentMsg = null;
                this.emailValidated = true;
                await this.withLoading(async () => {
                    await this.saveDraft();
                });
            } else {
                this.otpEmailError = this.labels.otpInvalid;
            }
        } catch (error) {
            this.otpEmailError = this.labels.otpVerifyError;
        }
    }

    sendPhoneOtp() {
        const phoneInputCmp = this.template.querySelector("[data-id='phoneInput']");
        const phoneRegex = /^(\+39)?\s*\d{3}\s*\d{6,7}$/;

        if (phoneInputCmp && !phoneRegex.test(phoneInputCmp?.value)) {
            phoneInputCmp?.setCustomValidity(this.labels.validationPhoneInvalid);
            phoneInputCmp?.reportValidity();
            return;
        }

        // Se il numero non è cambiato rispetto all'originale, auto-valida senza inviare OTP
        const normalizedCurrent = ((phoneInputCmp?.value || this.phoneValue) || '').replace(/\s/g, '');
        const normalizedOriginal = (this.contactPhone || '').replace(/\s/g, '');
        if (normalizedOriginal && normalizedCurrent === normalizedOriginal) {
            this.phoneValidated = true;
            this.phoneFirstSendOtpSection = false;
            this.showPhoneOtpSection = false;
            this.phoneDisabled = true;
            return;
        }

        this.showPhoneOtpSection = true;
        this.isResend = false;
        this.phoneOtp = null;
        this.handleClickOtp("isSMS");
    }

    sendEmailOtp() {
        const emailInputCmp = this.template.querySelector("[data-id='emailInput']");
        const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

        if (emailInputCmp && !emailRegex.test(emailInputCmp?.value)) {
            emailInputCmp?.setCustomValidity(this.labels.validationEmailInvalid);
            emailInputCmp?.reportValidity();
            return;
        }

        this.showEmailOtpSection = true;
        this.isEmailResend = false;
        this.emailOtp = null;
        this.handleClickOtp("isEmail");
    }

    reSendPhoneOtp() {
        this.showPhoneOtpSection = true;
        this.isResend = true;
        this.phoneOtp = null;
        this.handleClickOtp("isSMS");
    }

    reSendEmailOtp() {
        this.showEmailOtpSection = true;
        this.isEmailResend = true;
        this.emailOtp = null;
        this.handleClickOtp("isEmail");
    }

    handleInformativaMorCheck(event) {
        this.informativaMorValue = event.detail.checked;
        event.target.setCustomValidity("");
        event.target.reportValidity();
    }

    handleAvvertenzaCheck(event) {
        this.avvertenzaValue = event.detail.checked;
        event.target.setCustomValidity("");
        event.target.reportValidity();
    }

    handleInformativaCheck(event) {
        this.informativaValue = event.detail.checked;
    }
}