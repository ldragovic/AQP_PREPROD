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

/* --- NEW label imports created from inline strings --- */
import LABEL_FORM_TITLE from "@salesforce/label/c.AQP_PC_Form_Title";
import LABEL_PATH_STEP1 from "@salesforce/label/c.AQP_PC_Path_Step1";
import LABEL_PATH_STEP2 from "@salesforce/label/c.AQP_PC_Path_Step2";
import LABEL_PATH_STEP3 from "@salesforce/label/c.AQP_PC_Path_Step3";
import LABEL_PATH_STEP4 from "@salesforce/label/c.AQP_PC_Path_Step4";

import LABEL_STEP_TITLE_1 from "@salesforce/label/c.AQP_PC_StepTitle_ChooseContract";
import LABEL_STEP_TITLE_2 from "@salesforce/label/c.AQP_PC_StepTitle_InsertData";
import LABEL_STEP_TITLE_3 from "@salesforce/label/c.AQP_PC_StepTitle_UploadDocs";
import LABEL_STEP_TITLE_4 from "@salesforce/label/c.AQP_PC_StepTitle_Recap";

import LABEL_BUTTON_ASSOCIA_BP from "@salesforce/label/c.AQP_PC_Button_Associa_BP";
import LABEL_BUTTON_CHANGE_CONTRACT from "@salesforce/label/c.AQP_PC_Button_Modifica_Contratto"; // reused existing
import LABEL_BUTTON_SEND_OTP from "@salesforce/label/c.AQP_PC_Button_Send_Otp";
import LABEL_BUTTON_CONFIRM from "@salesforce/label/c.AQP_PC_Button_Confirm";
import LABEL_BUTTON_RESEND_SMS from "@salesforce/label/c.AQP_PC_Button_Resend_Sms";
import LABEL_BUTTON_CHANGE_VALIDATE_PHONE from "@salesforce/label/c.AQP_PC_Button_ChangeValidate_Phone";

import LABEL_INPUT_DATE_APPOINTMENT from "@salesforce/label/c.AQP_PC_Label_DataProposta";
import LABEL_INPUT_PRESENCE from "@salesforce/label/c.AQP_PC_Label_PresenteAppuntamento";
import LABEL_PLACEHOLDER_PRESENCE from "@salesforce/label/c.AQP_PC_Placeholder_PresenteAppuntamento";
import LABEL_INPUT_REASON from "@salesforce/label/c.AQP_PC_Label_Motivazione";
import LABEL_INPUT_PHONE from "@salesforce/label/c.AQP_PC_Label_Phone";
import LABEL_TEXT_PHONE_VALIDATED from "@salesforce/label/c.AQP_PC_Text_PhoneValidated";
import LABEL_INPUT_ENTER_OTP from "@salesforce/label/c.AQP_PC_Label_EnterOtp";

import LABEL_UPLOAD_PHOTO_METER from "@salesforce/label/c.AQP_PC_Label_UploadPhotoMeter";
import LABEL_UPLOAD_ID_DOC from "@salesforce/label/c.AQP_PC_Label_UploadIdDoc";
import LABEL_CARTA_IDENTITA from "@salesforce/label/c.AQP_PC_Documento_Identita";
import LABEL_TITLE_PHOTO_UPLOADED from "@salesforce/label/c.AQP_PC_Title_PhotoUploaded";
import LABEL_TITLE_ID_UPLOADED from "@salesforce/label/c.AQP_PC_Title_IdUploaded";
import LABEL_MSG_ID_MISSING from "@salesforce/label/c.AQP_PC_Message_IdMissing";
import LABEL_LINK_CLICK_HERE from "@salesforce/label/c.AQP_PC_Link_ClickHere";

import LABEL_LOREM_IPSUM from "@salesforce/label/c.AQP_PC_Lorem_Ipsum";

import LABEL_CHECKBOX_ACCEPT_INFO from "@salesforce/label/c.AQP_PC_Label_AcceptInformativa";
import LABEL_RECAP_CA from "@salesforce/label/c.AQP_PC_Label_CA";

/* options */
import LABEL_OPTION_SI from "@salesforce/label/c.AQP_PC_Option_Si";
import LABEL_OPTION_NO from "@salesforce/label/c.AQP_PC_Option_No";

/* validations and toasts */
import LABEL_VALID_PHONE_REQUIRED from "@salesforce/label/c.AQP_PC_Validation_Phone_Required";
import LABEL_VALID_PHONE_INVALID from "@salesforce/label/c.AQP_PC_Validation_Phone_Invalid";
import LABEL_VALID_PHONE_VALIDATE_OTP from "@salesforce/label/c.AQP_PC_Validation_Phone_ValidateWithOtp";
import LABEL_TOAST_PHONE_VALIDATE_OTP from "@salesforce/label/c.AQP_PC_Toast_Phone_ValidateOtp_Message";
import LABEL_VALID_PRESENTE_REQUIRED from "@salesforce/label/c.AQP_PC_Validation_Presente_Required";
import LABEL_VALID_DATE_REQUIRED from "@salesforce/label/c.AQP_PC_Validation_Date_Required";
import LABEL_VALID_DATE_INVALID_RANGE from "@salesforce/label/c.AQP_PC_Validation_Date_InvalidRange";
import LABEL_VALID_MOTIVATION_REQUIRED from "@salesforce/label/c.AQP_PC_Validation_Motivazione_Required";
import LABEL_TOAST_ACCEPT_INFORMATIVA from "@salesforce/label/c.AQP_PC_Toast_Accept_Informativa_Message";

/* case subject/desc */
import LABEL_CASE_SUBJECT from "@salesforce/label/c.AQP_PC_Case_Subject";
import LABEL_CASE_DESC_HEADER from "@salesforce/label/c.AQP_PC_Case_Desc_Header";
import LABEL_CASE_DESC_PHONE from "@salesforce/label/c.AQP_PC_Case_Desc_Phone";
import LABEL_CASE_DESC_DATE from "@salesforce/label/c.AQP_PC_Case_Desc_Date";
import LABEL_CASE_DESC_PRESENCE from "@salesforce/label/c.AQP_PC_Case_Desc_Presence";
import LABEL_CASE_DESC_REASON from "@salesforce/label/c.AQP_PC_Case_Desc_Reason";
import LABEL_CASE_DESC_INFO_ACCEPTED from "@salesforce/label/c.AQP_PC_Case_Desc_InfoAccepted";
import LABEL_TASSONOMY_PRESSURE from "@salesforce/label/c.AQP_PC_Taxonomy_PressureLevel";

/* recap section labels */
import LABEL_RECAP_TASSONOMIA from "@salesforce/label/c.AQP_PC_Label_Tassonomia";
import LABEL_RECAP_BP from "@salesforce/label/c.AQP_PC_Label_BP";
import LABEL_RECAP_TELEFONO from "@salesforce/label/c.AQP_PC_Label_Telefono";
import LABEL_RECAP_MOTIVAZIONE from "@salesforce/label/c.AQP_PC_Label_Motivazione_Richiesta";
import LABEL_RECAP_DATA_PROPOSTA from "@salesforce/label/c.AQP_PC_Label_DataPropostaAppuntamento";
import LABEL_RECAP_RICHIEDENTE_PRESENTE from "@salesforce/label/c.AQP_PC_Label_RichiedentePresente";

/* record/list labels */
import LABEL_RECORD_CODICE_BP from "@salesforce/label/c.AQP_PC_Label_CodiceBP";
import LABEL_RECORD_NOME from "@salesforce/label/c.AQP_PC_Label_Nome";
import LABEL_RECORD_IN_QUALITA_DI from "@salesforce/label/c.AQP_PC_Label_InQualitaDi";
import LABEL_RECORD_INDIRIZZO from "@salesforce/label/c.AQP_PC_Label_Indirizzo";
import LABEL_RECORD_NO_INDIRIZZO from "@salesforce/label/c.AQP_PC_No_Indirizzo";
import LABEL_RECORD_RAGIONE_SOCIALE from "@salesforce/label/c.AQP_PC_Label_RagioneSociale";
import LABEL_RECORD_NO_RAGIONE from "@salesforce/label/c.AQP_PC_No_Ragione_Sociale";
import LABEL_RECORD_CODICE_FISCALE from "@salesforce/label/c.AQP_PC_Label_CodiceFiscale";
import LABEL_RECORD_PARTITA_IVA from "@salesforce/label/c.AQP_PC_Label_PartitaIVA";
import LABEL_FOOTER_SELECT_BP from "@salesforce/label/c.AQP_PC_BPSelector";

import LABEL_RECORD_CONTRATTO from "@salesforce/label/c.AQP_PC_Label_Contratto";
import LABEL_RECORD_CA from "@salesforce/label/c.AQP_PC_Label_CA";
import LABEL_RECORD_START_DATE from "@salesforce/label/c.AQP_PC_Label_StartDate";
import LABEL_FOOTER_SELECT_CONTRACT from "@salesforce/label/c.AQP_PC_Footer_Select_Contract";

/* file upload messages */
import LABEL_ERROR_FILE_SIZE from "@salesforce/label/c.AQP_PC_Error_FileSize";
import LABEL_SUCCESS_FILE_UPLOADED from "@salesforce/label/c.AQP_PC_Success_FileUploaded";
import LABEL_SUCCESS_FILE_REMOVED from "@salesforce/label/c.AQP_PC_Success_FileRemoved";
import LABEL_ERROR_FILE_REMOVE from "@salesforce/label/c.AQP_PC_Error_FileRemove";

/* OTP messages */
import LABEL_OTP_SENT from "@salesforce/label/c.AQP_PC_OTP_Sent_Message";
import LABEL_OTP_SEND_ERROR from "@salesforce/label/c.AQP_PC_OTP_Send_Error";
import LABEL_OTP_MAX_ATTEMPTS from "@salesforce/label/c.AQP_PC_Otp_MaxAttempts_Message";
import LABEL_VALID_OTP_REQUIRED from "@salesforce/label/c.AQP_PC_Validation_Otp_Required";
import LABEL_OTP_VERIFIED from "@salesforce/label/c.AQP_PC_OTP_Verified_Success";
import LABEL_OTP_INVALID from "@salesforce/label/c.AQP_PC_OTP_Invalid_Error";
import LABEL_OTP_VERIFY_ERROR from "@salesforce/label/c.AQP_PC_OTP_Verify_Error";
import LABEL_OPTION_YES from "@salesforce/label/c.AQP_PC_Option_Yes";
import LABEL_HELPTEXT_DATA_APPUNTAMENTO from "@salesforce/label/c.AQP_PC_HelpText_DataAppuntamento";
import LABEL_HELPTEXT_PRESENTE_APPUNTAMENTO from "@salesforce/label/c.AQP_PC_HelpText_PresenteAppuntamento";
import LABEL_VP_INFORMATIVA_COSTO from "@salesforce/label/c.AQP_PC_VerificaPressione_Informativa_Costo";

/* reuse existing variable names for backward compatibility */
export default class AQP_PC_VerificaPressione extends NavigationMixin(LightningElement) {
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

        /* new */
        formTitle: LABEL_FORM_TITLE,
        pathStepOneLabel: LABEL_PATH_STEP1,
        pathStepTwoLabel: LABEL_PATH_STEP2,
        pathStepThreeLabel: LABEL_PATH_STEP3,
        pathStepFourLabel: LABEL_PATH_STEP4,

        stepTitle1: LABEL_STEP_TITLE_1,
        stepTitle2: LABEL_STEP_TITLE_2,
        stepTitle3: LABEL_STEP_TITLE_3,
        stepTitle4: LABEL_STEP_TITLE_4,

        buttonAssociaBp: LABEL_BUTTON_ASSOCIA_BP,
        buttonChangeContract: LABEL_BUTTON_CHANGE_CONTRACT,
        buttonSendOtp: LABEL_BUTTON_SEND_OTP,
        buttonConfirm: LABEL_BUTTON_CONFIRM,
        buttonResendSms: LABEL_BUTTON_RESEND_SMS,
        buttonChangeValidatePhone: LABEL_BUTTON_CHANGE_VALIDATE_PHONE,

        labelDateProposta: LABEL_INPUT_DATE_APPOINTMENT,
        labelPresenteAppuntamento: LABEL_INPUT_PRESENCE,
        placeholderPresenteAppuntamento: LABEL_PLACEHOLDER_PRESENCE,
        helpTextDataAppuntamento: LABEL_HELPTEXT_DATA_APPUNTAMENTO,
        helpTextPresenteAppuntamento: LABEL_HELPTEXT_PRESENTE_APPUNTAMENTO,
        labelMotivazione: LABEL_INPUT_REASON,
        labelPhone: LABEL_INPUT_PHONE,
        textPhoneValidated: LABEL_TEXT_PHONE_VALIDATED,
        labelEnterOtp: LABEL_INPUT_ENTER_OTP,

        uploadPhotoMeter: LABEL_UPLOAD_PHOTO_METER,
        cartaIdentita: LABEL_CARTA_IDENTITA,
        uploadIdDoc: LABEL_UPLOAD_ID_DOC,
        titlePhotoUploaded: LABEL_TITLE_PHOTO_UPLOADED,
        titleIdUploaded: LABEL_TITLE_ID_UPLOADED,
        messageIdMissing: LABEL_MSG_ID_MISSING,
        linkClickHere: LABEL_LINK_CLICK_HERE,

        loremIpsum: LABEL_LOREM_IPSUM,
        informativaCosto: LABEL_VP_INFORMATIVA_COSTO,
        checkboxInformativa: LABEL_CHECKBOX_ACCEPT_INFO,

        optionSi: LABEL_OPTION_SI,
        optionNo: LABEL_OPTION_NO,

        validPhoneRequired: LABEL_VALID_PHONE_REQUIRED,
        validPhoneInvalid: LABEL_VALID_PHONE_INVALID,
        validPhoneValidateOtp: LABEL_VALID_PHONE_VALIDATE_OTP,
        toastPhoneValidateOtp: LABEL_TOAST_PHONE_VALIDATE_OTP,
        validPresenteRequired: LABEL_VALID_PRESENTE_REQUIRED,
        validDateRequired: LABEL_VALID_DATE_REQUIRED,
        validDateInvalidRange: LABEL_VALID_DATE_INVALID_RANGE,
        validMotivationRequired: LABEL_VALID_MOTIVATION_REQUIRED,
        toastAcceptInformativa: LABEL_TOAST_ACCEPT_INFORMATIVA,

        caseSubject: LABEL_CASE_SUBJECT,
        caseDescHeader: LABEL_CASE_DESC_HEADER,
        caseDescPhone: LABEL_CASE_DESC_PHONE,
        caseDescDate: LABEL_CASE_DESC_DATE,
        caseDescPresence: LABEL_CASE_DESC_PRESENCE,
        caseDescReason: LABEL_CASE_DESC_REASON,
        caseDescInfoAccepted: LABEL_CASE_DESC_INFO_ACCEPTED,
        taxonomyPressureLevel: LABEL_TASSONOMY_PRESSURE,

        recapTassonomia: LABEL_RECAP_TASSONOMIA,
        recapBP: LABEL_RECAP_BP,
        recapCA: LABEL_RECAP_CA,
        recapTelefono: LABEL_RECAP_TELEFONO,
        recapMotivazione: LABEL_RECAP_MOTIVAZIONE,
        recapDataProposta: LABEL_RECAP_DATA_PROPOSTA,
        recapRichiedentePresente: LABEL_RECAP_RICHIEDENTE_PRESENTE,

        recordCodiceBP: LABEL_RECORD_CODICE_BP,
        recordNome: LABEL_RECORD_NOME,
        recordInQualitaDi: LABEL_RECORD_IN_QUALITA_DI,
        recordIndirizzo: LABEL_RECORD_INDIRIZZO,
        recordNoIndirizzo: LABEL_RECORD_NO_INDIRIZZO,
        recordRagioneSociale: LABEL_RECORD_RAGIONE_SOCIALE,
        recordNoRagione: LABEL_RECORD_NO_RAGIONE,
        recordCodiceFiscale: LABEL_RECORD_CODICE_FISCALE,
        recordPartitaIva: LABEL_RECORD_PARTITA_IVA,
        footerSelectBP: LABEL_FOOTER_SELECT_BP,

        recordContratto: LABEL_RECORD_CONTRATTO,
        recordCA: LABEL_RECORD_CA,
        recordStartDate: LABEL_RECORD_START_DATE,
        footerSelectContract: LABEL_FOOTER_SELECT_CONTRACT,

        errorFileSize: LABEL_ERROR_FILE_SIZE,
        successFileUploaded: LABEL_SUCCESS_FILE_UPLOADED,
        successFileRemoved: LABEL_SUCCESS_FILE_REMOVED,
        errorFileRemove: LABEL_ERROR_FILE_REMOVE,

        otpSentMsg: LABEL_OTP_SENT,
        otpSendError: LABEL_OTP_SEND_ERROR,
        otpMaxAttemptsMsg: LABEL_OTP_MAX_ATTEMPTS,
        validOtpRequired: LABEL_VALID_OTP_REQUIRED,
        otpVerifiedSuccess: LABEL_OTP_VERIFIED,
        otpVerifyError: LABEL_OTP_VERIFY_ERROR,
        otpInvalid: LABEL_OTP_INVALID,
        optionYes: LABEL_OPTION_YES,
        optionNo: LABEL_OPTION_NO
    };

    //TITOLI E LABEL
    formTitle = this.labels.formTitle;
    pathStepOneLabel = this.labels.pathStepOneLabel;
    pathStepTwoLabel = this.labels.pathStepTwoLabel;
    pathStepThreeLabel = this.labels.pathStepThreeLabel;
    pathStepFourLabel = this.labels.pathStepFourLabel;

    //GESTIONE SCHERMATE
    compilazioneForm = true;
    ticketResultMessage;
    isTicketSuccess = false;
    isTicketError = false;
    showInfoContract = false;
    showFooterDetail = false;
    cartaIdentitaCaricata = false;

    //GESTIONE BOZZE
    @api draftCaseId;
    draftCaseNumber;
    draftLastModifiedData;
    draftCaseList = [];
    showModalBozze = false;
    recordList = [];
    selectionMode = "bp";

    //CASE ED INPUTS
    tassonomiaRichiesta = "Verifica - Livello - Pressione";
    bpInput;
    bpId;
    contractInput;
    contractId;
    caId;
    phoneDisabled = true;

    get optionsAppuntamento() {
        return [
            { label: this.labels.optionSi, value: this.labels.optionSi },
            { label: this.labels.optionNo, value: this.labels.optionNo }
        ];
    }

    get minDataAppuntamento() {
        let date = new Date();
        date.setDate(date.getDate() + 1);
        let day = date.getDay();

        if (day === 6) date.setDate(date.getDate() + 2);
        if (day === 0) date.setDate(date.getDate() + 1);

        const yyyy = date.getFullYear();
        const mm = String(date.getMonth() + 1).padStart(2, "0");
        const dd = String(date.getDate()).padStart(2, "0");
        return `${yyyy}-${mm}-${dd}`;
    }

    get maxDataAppuntamento() {
        let date = new Date();
        date.setDate(date.getDate() + 1);
        let day = date.getDay();
        if (day === 6) date.setDate(date.getDate() + 2);
        if (day === 0) date.setDate(date.getDate() + 1);

        let added = 0;
        while (added < 10) {
            date.setDate(date.getDate() + 1);
            const d = date.getDay();
            if (d !== 0 && d !== 6) added++;
        }

        const yyyy = date.getFullYear();
        const mm = String(date.getMonth() + 1).padStart(2, "0");
        const dd = String(date.getDate()).padStart(2, "0");
        return `${yyyy}-${mm}-${dd}`;
    }

    handleIntestatarioCheck(event) {
        this.presenteAppuntamentoValue = event.detail.value;
    }

    bpSObjectList = [];
    contractSObjectList = [];

    //INPUT PROCESSO
    phoneValue;
    originalPhoneValue;
    dataPropostaValue;
    motivazioneValue;
    presenteAppuntamentoValue = this.labels.optionSi;
    informativaValue = false;

    currentUserId = USER_ID;
    confermaInput;
    fieldInputMap = [];
    uploadedPhotoDocument = [];
    uploadedCartaIdentitaDocument = [];

    // GESTIONE BP E CONTRATTO
    noRecordFound = false;
    noRecordMessage = this.labels.noBpMessage;
    showAssociaOtherBp = false;
    associaBp = false;
    reselectBp = false;
    showAssociaBpModal = false;
    fotoMisuratoreKey = "DOC_3_12";

    //SPINNER
    isLoading = false;

    get acceptedFormats() {
        return [".pdf", ".png"];
    }

    /*GET PER GLI STEPS*/
    currentStep = 1;
    lastStep = 4;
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

    get stepTitle() {
        if (this.isFirstStep) return this.labels.stepTitle1;
        if (this.isSecondStep) return this.labels.stepTitle2;
        if (this.isThirdStep) return this.labels.stepTitle3;
        if (this.isFourthStep) return this.labels.stepTitle4;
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
        return this.isLastStep ? this.labels.buttonCreateCase : this.labels.nextButton;
    }
    showPhoneOtpSection = false;

    get isSubmitDisabled() {
        return (
            this.isNextDisabled ||
            (this.isLastStep && !this.informativaAperturaCaseChecked)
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
            if (this.isSecondStep === true) {
                this.isPreviousDisabled = false;
            }

            // SALVO BOZZA AD OGNI AVANTI
            if (this.isFourthStep === false) {
                await this.withLoading(async () => {
                    //GESTISCO LA CARTA IDENTITA
                    if (this.cartaIdentitaCaricata === false) {
                        await this.handleCartaIdentita();
                    }
                    await this.saveDraft();
                });
            } else {
                await this.withLoading(async () => {
                    await this.createTicket();
                });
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
                    this.dataPropostaValue = draftSavedData.DataProposta;
                    this.presenteAppuntamentoValue = draftSavedData.RichiedentePresente;
                    this.motivazioneValue = draftSavedData.Motivazione;
                    this.cartaIdentitaCaricata = draftSavedData.ChecklistCartaIdentitaCreata;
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
        //FIX DESCRIZIONE
        const descriptionMap = {
            Telefono: this.phoneValue,
            "Data Appuntamento": this.dataPropostaValue,
            "Presente all'appuntamento": this.presenteAppuntamentoValue,
            Motivazione: this.motivazioneValue,
            Informativa: this.informativaValue
        };

        const descriptionValue = this.buildDescriptionByField(descriptionMap);

        const caseJson = {
            Case: {
                Subject: this.labels.caseSubject,
                Origin: getCaseOrigin(),
                AccountId: this.bpId,
                AQP_Contract__c: this.contractId,
                AQP_BillingAccount__c: this.caId,
                Description: descriptionValue,
                AQP_PC_Input_Parameters__c: JSON.stringify({
                    Bp: this.bpId,
                    CA: this.caId,
                    Contract: this.contractId,
                    TelefonoRichiedente: this.phoneValue,
                    DataProposta: this.dataPropostaValue,
                    RichiedentePresente: this.presenteAppuntamentoValue,
                    Motivazione: this.motivazioneValue,
                    Informativa: this.informativaValue
                })
            }
        };
        await this.createCaseApex(caseJson);
    }

    popolateDataRecap() {
        const selectedContract = this.contractList.find((contract) => contract.id === this.contractId);

        const selectedBusinessPartner = this.bpList.find((businessPartner) => businessPartner.id === this.bpInput);

        let recapData = [
            {
                sectionName: { label: this.labels.dateRecapInfo },
                sectionFields: [
                    { label: this.labels.recapTassonomia, value: this.tassonomiaRichiesta },
                    {
                        label: this.labels.recapBP,
                        value: selectedBusinessPartner.recordTitle.value
                    },
                    { label: this.labels.recapCA, value: selectedContract.recordTitle.value },
                    {
                        label: this.labels.recapTelefono,
                        value: this.phoneValue
                    },
                    {
                        label: this.labels.recapMotivazione,
                        value: this.motivazioneValue
                    },
                    {
                        label: this.labels.recapDataProposta,
                        value: this.dataPropostaValue
                    },
                    {
                        label: this.labels.recapRichiedentePresente,
                        value: this.presenteAppuntamentoValue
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
                            label: this.labels.recordCodiceBP,
                            value: acc.AQP_Business_Partner__c
                        },
                        recordSubTitle: { label: this.labels.recordNome, value: acc.Name },
                        recordFields: [
                            {
                                label: this.labels.recordIndirizzo,
                                value: this.checkIsNullField(acc.vlocity_cmt__PremisesId__r?.Name) === true ? this.labels.recordNoIndirizzo : acc?.vlocity_cmt__PremisesId__r?.Name
                            },
                            {
                                label: this.labels.recordCodiceFiscale,
                                value: acc.AQP_Codice_Fiscale__c
                            },
                            {
                                label: this.labels.recordPartitaIva,
                                value: acc.AQP_Partita_Iva__c
                            }
                        ],
                        showFooter: true,
                        footer: { label: this.labels.footerSelectBP, value: acc.Id }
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
                            label: this.labels.recordContratto,
                            value: contract?.AQP_Numero_Contratto__c
                        },
                        recordSubTitle: {
                            label: this.labels.recordNome,
                            value: contract?.Account?.vlocity_cmt__PremisesId__r?.Name
                        },
                        /*recordFields: [
                            { label: this.labels.recordCA, value: contract?.Account?.Name },
                            {
                                label: this.labels.recordStartDate,
                                value: contract?.StartDate
                            }
                        ],*/
                        showFooter: true,
                        footer: {
                            label: this.labels.footerSelectContract,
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

        if (phoneInputCmp) {
            this.phoneValue = phoneInputCmp?.value;
            if (this.checkIsNullField(this.phoneValue)) {
                phoneInputCmp?.setCustomValidity(this.labels.validPhoneRequired);
                phoneInputCmp?.reportValidity();
                validationTwoPassed = false;
            } else {
                const validPhone = phoneRegex.test(this.phoneValue);

                if (!validPhone) {
                    phoneInputCmp?.setCustomValidity(this.labels.validPhoneInvalid);
                    phoneInputCmp?.reportValidity();
                    validationTwoPassed = false;
                } else if (!this.phoneValidated) {
                    if (this.phoneDisabled === false) {
                        phoneInputCmp?.setCustomValidity(this.labels.validPhoneValidateOtp);
                        phoneInputCmp?.reportValidity();
                    } else {
                        this.showLwrToast(this.labels.toastTitleWarning, this.labels.toastPhoneValidateOtp, "warning");
                    }

                    validationTwoPassed = false;
                }
            }
        }

        const presenteInputCmp = this.template.querySelector("[data-id='presenteAppuntamentoInput']");
        if (presenteInputCmp) {
            this.presenteAppuntamentoValue = presenteInputCmp?.value;
            if (this.checkIsNullField(this.presenteAppuntamentoValue)) {
                presenteInputCmp?.setCustomValidity(this.labels.validPresenteRequired);
                presenteInputCmp?.reportValidity();
                validationTwoPassed = false;
            }
        }

        const dataAppuntamentoInputCmp = this.template.querySelector("[data-id='dataAppuntamentoInput']");
        if (dataAppuntamentoInputCmp) {
            this.dataPropostaValue = dataAppuntamentoInputCmp?.value;
            if (this.checkIsNullField(this.dataPropostaValue)) {
                dataAppuntamentoInputCmp?.setCustomValidity(this.labels.validDateRequired);
                dataAppuntamentoInputCmp?.reportValidity();
                validationTwoPassed = false;
            } else if (this.dataPropostaValue < this.minDataAppuntamento || this.dataPropostaValue > this.maxDataAppuntamento) {
                dataAppuntamentoInputCmp?.setCustomValidity(this.labels.validDateInvalidRange);
                dataAppuntamentoInputCmp?.reportValidity();
                validationTwoPassed = false;
            }
        }

        const motivazioneInputCmp = this.template.querySelector("[data-id='motivazioneInput']");
        if (motivazioneInputCmp) {
            this.motivazioneValue = motivazioneInputCmp?.value;
            if (this.checkIsNullField(this.motivazioneValue)) {
                motivazioneInputCmp?.setCustomValidity(this.labels.validMotivationRequired);
                motivazioneInputCmp?.reportValidity();
                validationTwoPassed = false;
            }
        }

        return validationTwoPassed;
    }

    showMissingCartaIdentitaDocument = false;

    validateStepThree() {
        let validationThreePassed = true;
        this.showMissingCartaIdentitaDocument = false;

        if (this.uploadedCartaIdentitaDocument.length === 0) {
            this.showMissingCartaIdentitaDocument = true;
            validationThreePassed = false;
        }

        if (!this.informativaValue) {
            validationThreePassed = false;
            this.showLwrToast(this.labels.toastTitleError, this.labels.toastAcceptInformativa, "warning");
        }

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
        } else if (this.isSecondStep === true) {
            validationPassed = this.validateStepTwo();
        } else if (this.isThirdStep === true) {
            validationPassed = this.validateStepThree();
        }

        return validationPassed;
    }

    //------------------DRAFT OPERATION HANDLERS------------------//
    //METODO PER LA FIX CAMPI NULL IN DESCRIPTION
    buildDescriptionByField(fieldMap) {
        const descriptionLines = [];

        //CICLO SULLA MAPPA DESCRIZIONE
        Object.entries(fieldMap).forEach(([fieldName, fieldValue]) => {
            console.log(fieldName, fieldValue);
            if (!this.checkIsNullField(fieldValue)) {
                //GESTISCO I BOOLEANI CON SI/NO
                const value = typeof fieldValue === "boolean" ? (fieldValue ? this.labels.optionYes : this.labels.optionNo) : fieldValue;

                descriptionLines.push(`${fieldName}: ${value}`);
            }
        });

        return descriptionLines.join("\n");
    }

    async saveDraft() {
        await this.withLoading(async () => {
            this.getFormDataByStep();

            //FIX DESCRIZIONE
            const descriptionMap = {
                Telefono: this.phoneValue,
                "Data Appuntamento": this.dataPropostaValue,
                "Presente all'appuntamento": this.presenteAppuntamentoValue,
                Motivazione: this.motivazioneValue,
                Informativa: this.informativaValue
            };

            const descriptionValue = this.buildDescriptionByField(descriptionMap);

            const caseJson = {
                Case: {
                    Subject: this.labels.caseSubject,
                    Origin: getCaseOrigin(),
                    AccountId: this.bpId,
                    AQP_Contract__c: this.contractId,
                    AQP_BillingAccount__c: this.caId,
                    Description: descriptionValue,
                    /* this.labels.caseDescHeader +
                        "\n" +
                        this.labels.caseDescPhone +
                        " " +
                        this.phoneValue +
                        " \n" +
                        this.labels.caseDescDate +
                        " " +
                        this.dataPropostaValue +
                        " \n" +
                        this.labels.caseDescPresence +
                        " " +
                        this.presenteAppuntamentoValue +
                        " \n" +
                        this.labels.caseDescReason +
                        " " +
                        this.motivazioneValue +
                        " \n" +
                        this.labels.caseDescInfoAccepted +
                        " " +
                        this.informativaValue,*/
                    AQP_PC_Input_Parameters__c: JSON.stringify({
                        Bp: this.bpId,
                        CA: this.caId,
                        Contract: this.contractId,
                        TelefonoRichiedente: this.phoneValue,
                        TelefonoValidato: this.phoneValidated,
                        DataProposta: this.dataPropostaValue,
                        RichiedentePresente: this.presenteAppuntamentoValue,
                        Motivazione: this.motivazioneValue,
                        Informativa: this.informativaValue,
                        ChecklistCartaIdentitaCreata: this.cartaIdentitaCaricata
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
            const misuratoreDoc = attachmentList[this.fotoMisuratoreKey];
            this.uploadedPhotoDocument = misuratoreDoc ? [{ name: misuratoreDoc.ContentDocument.Title, documentId: misuratoreDoc.ContentDocumentId }] : [];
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
                    this.originalPhoneValue = contactInfo.Phone;
                    this.phoneValidated = true;
                    this.phoneDisabled = true;
                } else {
                    this.phoneValidated = false;
                    this.phoneDisabled = false;
                }
            } else {
                this.phoneValidated = false;
                this.phoneDisabled = false;
            }
        } catch (error) {
            console.log("ERROR: ", error);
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

    async handleCartaIdentita() {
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

    async handleUploadFotoMisuratore(event) {
        const files = event.detail.files || [];
        const tipologiaDocumento = "DOC_3_12";
        await this.withLoading(async () => {
            const uploadReturn = await this.handleDocUpload(files[0]?.documentId, tipologiaDocumento);
            if (uploadReturn === "KO") {
                this.showLwrToast(this.labels.toastTitleError, this.labels.errorFileSize, "error");
                this.uploadedPhotoDocument = [];
            } else {
                this.uploadedPhotoDocument = [files[files.length - 1]];
                console.log("UPLOAD RETURN ", JSON.stringify(uploadReturn));
                this.showLwrToast(this.labels.toastTitleSuccess, this.labels.successFileUploaded, "success");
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
            this.showLwrToast(this.labels.toastTitleSuccess, this.labels.successFileRemoved, "success");
            return result === true;
        } catch (error) {
            console.log("deleteDocument ERROR : ", JSON.stringify(error));
            this.showLwrToast(this.labels.toastTitleError, this.labels.errorFileRemove, "error");
            throw error;
        }
    }

    async handleDeleteFotoMisuratore(event) {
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
        const normalizedOriginal = (this.originalPhoneValue || '').replace(/\s/g, '');
        if (normalizedOriginal && normalizedCurrent === normalizedOriginal) {
            this.phoneValidated = true;
            this.showPhoneOtpSection = false;
        } else {
            this.phoneValidated = false;
        }
    }

    // Data Richiesta: 20260408 - 20260408_Dettaglio_ISSUE_08042026.md - Item 46
    changePhoneNumber(event) {
        const normalizedCurrent = (this.phoneValue || '').replace(/\s/g, '');
        const normalizedOriginal = (this.originalPhoneValue || '').replace(/\s/g, '');
        const unchangedOriginalNumber = normalizedOriginal && normalizedCurrent === normalizedOriginal;

        // Always enable OTP flow on "Cambia", even if the number is unchanged
        this.phoneDisabled = false;
        this.showPhoneOtpSection = true;
        this.isOTPPhoneBTNDisabled = false;
        this.phoneValidated = false;
        this.phoneOtp = null;
        this.otpPhoneError = null;
        this.isResend = false;

        if (unchangedOriginalNumber) {
            this.phoneValue = this.originalPhoneValue;
        }
    }

    isOTPPhoneBTNDisabled = false;
    isResend = false;
    otpPhoneError;
    phoneOtp;
    phoneValidated = false;

    async handleClickOtp() {
        //this.validateStepTwo(); //MI SALVO I DATI PER EVITARE CHE SI SBIANCHINO
        this.syncFieldValue();
        // Se il numero non è cambiato rispetto all'originale, auto-valida senza inviare OTP
        const normalizedCurrent = (this.phoneValue || '').replace(/\s/g, '');
        const normalizedOriginal = (this.originalPhoneValue || '').replace(/\s/g, '');
        if (normalizedOriginal && normalizedCurrent === normalizedOriginal) {
            this.phoneValidated = true;
            this.showPhoneOtpSection = false;
            this.phoneDisabled = true;
            return;
        }
        if (this.checkIsNullField(this.phoneValue)) {
            const phoneInputCmp = this.template.querySelector("[data-id='phoneInput']");
            if (phoneInputCmp) {
                phoneInputCmp.setCustomValidity(this.labels.validPhoneRequired);
                phoneInputCmp.reportValidity();
            }
            return;
        }

        const tipoInvio = "isSMS";
        let parametriToSendBE = [];

        parametriToSendBE[0] = tipoInvio;
        if (tipoInvio === "isSMS" && this.phoneValue) {
            parametriToSendBE[1] = this.phoneValue;
        }

        await this.withLoading(async () => {
            try {
                const sendOtpResult = await executeSendOTP({
                    inputsFromFE: parametriToSendBE
                });

                if (sendOtpResult) {
                    const otpMessage = this.labels.otpSentMsg;
                    this.isOTPPhoneBTNDisabled = true;
                    this.phoneDisabled = true;
                    this.showLwrToast(this.labels.toastTitleSuccess, otpMessage, "success");
                } else {
                    const otpErrorMessage = this.labels.otpSendError;
                    this.showLwrToast(this.labels.toastTitleError, otpErrorMessage, "error");
                }
            } catch (error) {
                console.log("handleClickOtp ERROR : ", JSON.stringify(error));
                this.showLwrToast(this.labels.toastTitleError, this.labels.otpMaxAttemptsMsg, "error");
            } finally {
                this.isResend = false;
            }
        });
    }

    //LDRAGO per salvare i dati inseriti dall'utente senza fare dml
    syncFieldValue() {
        // telefono
        const phoneInput = this.template.querySelector("[data-id='phoneInput']");
        if (phoneInput) {
            this.phoneValue = phoneInput.value || "";
        }

        // data appuntamento
        const dataApp = this.template.querySelector("[data-id='dataAppuntamentoInput']");
        if (dataApp) {
            this.dataPropostaValue = dataApp.value || "";
        }

        // presenza cliente
        const presenteCmp = this.template.querySelector("[data-id='presenteAppuntamentoInput']");
        if (presenteCmp) {
            this.presenteAppuntamentoValue = presenteCmp.value || "";
        }

        // motivazione
        const motivazioneCmp = this.template.querySelector("[data-id='motivazioneInput']");
        if (motivazioneCmp) {
            this.motivazioneValue = motivazioneCmp.value || "";
        }

        // checkbox informativa
        const infoCmp = this.template.querySelector("[data-id='informativaInput']");
        if (infoCmp) {
            this.informativaValue = infoCmp.checked;
        }

        // OTP
        const otpInput = this.template.querySelector("[data-id='otpInput']");
        if (otpInput) {
            this.phoneOtp = otpInput.value || "";
        }
    }

    async verifyPhoneOtp() {
        const otpInputCmp = this.template.querySelector("[data-id='otpInput']");
        if (otpInputCmp) {
            this.phoneOtp = otpInputCmp?.value;
        }

        if (!this.phoneOtp || this.phoneOtp.length < 5) {
            this.otpPhoneError = this.labels.validOtpRequired;
            return;
        }

        try {
            const result = await verifyOTP({
                riferimento: this.phoneValue,
                otpInserito: this.phoneOtp
            });

            if (result === true) {
                this.successPhoneMessage = this.labels.otpVerifiedSuccess;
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

    reSendPhoneOtp() {
        this.isResend = true;
        this.phoneOtp = null;
        this.handleClickOtp();
    }

    handleInformativaCheck(event) {
        this.informativaValue = event.detail.checked;
    }
}