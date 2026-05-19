import { LightningElement, api } from "lwc";
import getBpList from "@salesforce/apex/AQP_PC_ProcessiController.getCustomerBpList";
import getContractList from "@salesforce/apex/AQP_PC_ProcessiController.getCustomerContractList";
import creaCaseStampaPDR from "@salesforce/apex/AQP_PC_ProcessiController.creaCaseStampaPDR";
import createDraftCase from "@salesforce/apex/AQP_PC_ProcessiController.createCaseBozza";
import updateDraftCase from "@salesforce/apex/AQP_PC_ProcessiController.updateCaseBozza";
import getDraftCaseList from "@salesforce/apex/AQP_PC_ProcessiController.getCaseBozza";
import getBozzaInfo from "@salesforce/apex/AQP_PC_ProcessiController.getCaseInfo";
import deleteCaseBozza from "@salesforce/apex/AQP_PC_ProcessiController.deleteDraft";
import deleteFile from "@salesforce/apex/AQP_PC_ProcessiController.deleteUploadedFile";
import handleUpload from "@salesforce/apex/AQP_PC_ProcessiController.restrictFileUpload";
import getCartaIdentitaApex from "@salesforce/apex/AQP_PC_ProcessiController.getDocumentoRiconoscimento";
import getAnalisiPdr from "@salesforce/apex/AQP_FattureDaRateizzare.getAnalisiPdr";
import createAndSaveIdCallout from "@salesforce/apex/AQP_FattureDaRateizzare.createAndSaveIdCallout";
import invokeSapDomiciliazione from "@salesforce/apex/AQP_PC_ProcessiController.invokeDomiciliazione";
import getUserContact from "@salesforce/apex/AQP_PC_ProcessiController.getUserMainContact";
import getFattureAttiveData from "@salesforce/apex/AQP_FattureDaRateizzare.getFattureAttiveData";
import changeTassonomiaApex from "@salesforce/apex/AQP_PC_ProcessiController.changeTassonomiaCaseBozza";
import getInfoUser from "@salesforce/apex/AQP_PC_ProcessiController.getUserMainContact";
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
import LABEL_DOCUMENTO_IDENTITA_MANCANTE from "@salesforce/label/c.AQP_PC_Documento_Scaduto";
import LABEL_CLICK_HERE_BUTTON from "@salesforce/label/c.AQP_PC_Click_Here";
import LABEL_DOCUMENTO_IDENTITA_CARICATO from "@salesforce/label/c.AQP_PC_Documento_Identita";
import LABEL_DOCUMENTO_OBBLIGATORIO from "@salesforce/label/c.AQP_PC_Documento_Obbligatorio";
import LABEL_PROCESS_TITLE from "@salesforce/label/c.AQP_PC_Variazione_Dati_Anagrafici_Title";
import LABEL_INPUT_DENOMINAZIONE_BANCA from "@salesforce/label/c.AQP_PC_Denominazione_Banca";
import LABEL_NA from "@salesforce/label/c.AQP_PC_RecordDetail_NA";
import LABEL_RAGIONE_SOCIALE from "@salesforce/label/c.AQP_PC_AFCons_RagioneSociale";
import LABEL_PARTITA_IVA from "@salesforce/label/c.AQP_PC_BollWeb_Field_Partita_IVA";
import LABEL_TASSONOMIA from "@salesforce/label/c.AQP_PC_Label_Tassonomia";
// Data Richiesta: 20260410 - 20260410_Revisione Testi MyAQP_10042026.md - Item 13
import LABEL_PDR_SELEZIONATO from "@salesforce/label/c.AQP_PC_StampaPDR_PDR_Selezionato";

import LABEL_AQP_PC_AFCons_OtpSmsSent from "@salesforce/label/c.AQP_PC_AFCons_OtpSmsSent";
import LABEL_AQP_PC_AFCons_OtpEmailSent from "@salesforce/label/c.AQP_PC_AFCons_OtpEmailSent";
import LABEL_AQP_PC_AFCons_OtpSendError from "@salesforce/label/c.AQP_PC_AFCons_OtpSendError";
import LABEL_AQP_PC_AFCons_OtpMaxAttempts from "@salesforce/label/c.AQP_PC_AFCons_OtpMaxAttempts";
import LABEL_AQP_PC_AFCons_OtpEmailRequired from "@salesforce/label/c.AQP_PC_AFCons_OtpEmailRequired";
import LABEL_AQP_PC_AFCons_PhoneVerified from "@salesforce/label/c.AQP_PC_AFCons_PhoneVerified";
import LABEL_AQP_PC_AFCons_EmailVerified from "@salesforce/label/c.AQP_PC_AFCons_EmailVerified";
import LABEL_AQP_PC_AFCons_OtpInvalid from "@salesforce/label/c.AQP_PC_AFCons_OtpInvalid";
import LABEL_AQP_PC_AFCons_OtpVerifyError from "@salesforce/label/c.AQP_PC_AFCons_OtpVerifyError";
import LABEL_AQP_PC_AFCons_InputEmailRequired from "@salesforce/label/c.AQP_PC_AFCons_InputEmailRequired";
import LABEL_AQP_PC_AFCons_InputEmailInvalid from "@salesforce/label/c.AQP_PC_AFCons_InputEmailInvalid";
import LABEL_AQP_PC_AFCons_EnableSuccess from "@salesforce/label/c.AQP_PC_AFCons_EnableSuccess";
import LABEL_AQP_PC_AFCons_DisableSuccess from "@salesforce/label/c.AQP_PC_AFCons_DisableSuccess";
import LABEL_AQP_PC_Button_Send_Otp from "@salesforce/label/c.AQP_PC_Button_Send_Otp";
import LABEL_AQP_PC_Label_Otp_Input from "@salesforce/label/c.AQP_PC_Label_Otp_Input";
import LABEL_AQP_PC_AFCons_EnableEmail from "@salesforce/label/c.AQP_PC_AFCons_EnableEmail";
import LABEL_AQP_PC_AFCons_EmailValidated from "@salesforce/label/c.AQP_PC_AFCons_EmailValidated";
import LABEL_AQP_PC_AFCons_ButtonChangeEmail from "@salesforce/label/c.AQP_PC_AFCons_ButtonChangeEmail";
import LABEL_AQP_PC_AFCons_ButtonResendOtp from "@salesforce/label/c.AQP_PC_AFCons_ButtonResendOtp";

//NUOVE LABEL
import LABEL_VALIDATE_IT_IBAN from "@salesforce/label/c.AQP_PC_validateITIban";
import LABEL_VALIDATE_EE_IBAN from "@salesforce/label/c.AQP_PC_validationEEIban";
import LABEL_CASE_DESC_PREFIX from "@salesforce/label/c.AQP_PC_domCaseDescriptionPrefix";
import LABEL_DOM_BANCARIA from "@salesforce/label/c.AQP_PC_labelDomiciliazioneBancaria";
import LABEL_DOC_REM_SUCC from "@salesforce/label/c.AQP_PC_documentRemovedSuccess";
import LABEL_DOC_REM_ERR from "@salesforce/label/c.AQP_PC_documentRemovedError";
import LABEL_ATTIVA_DOM_BANCARIA from "@salesforce/label/c.AQP_PC_labelAttivaDomBancaria";
import LABEL_REVOCA_AGG_DOM from "@salesforce/label/c.AQP_PC_labelRevocaAggiornamentoDom";
import LABEL_REVOCA_DOM from "@salesforce/label/c.AQP_PC_labelRevocaDom";
import LABEL_AGGIORNA_DOM from "@salesforce/label/c.AQP_PC_labelAggiornaDom";
import LABEL_ATTIVAZIONE from "@salesforce/label/c.AQP_PC_labelAttivazione";
import LABEL_REVOCA from "@salesforce/label/c.AQP_PC_labelRevoca";
import LABEL_SUCCESS_RESULT_DOM from "@salesforce/label/c.AQP_PC_labelSuccessMessageResultDomiciliazione";
import LABEL_ERROR_RESULT_DOM from "@salesforce/label/c.AQP_PC_labelErrorMessageResultDomiciliazione";
import AQP_PC_Button_Confirm from "@salesforce/label/c.AQP_PC_Button_Confirm";
import AQP_PC_Label_Otp_Input from "@salesforce/label/c.AQP_PC_Label_Otp_Input";
import AQP_PC_AFCons_ButtonResendOtp from "@salesforce/label/c.AQP_PC_AFCons_ButtonResendOtp";
import AQP_PC_BollWeb_Validation_Email_Valida from "@salesforce/label/c.AQP_PC_BollWeb_Validation_Email_Valida";
import AQP_PC_BollWeb_Validation_Inserire_Email from "@salesforce/label/c.AQP_PC_BollWeb_Validation_Inserire_Email";

/* ---------------- LABELS NUOVE (create da aggiungere nel file XML) ------------------ */

import LABEL_FORM_TITLE from "@salesforce/label/c.AQP_PC_Form_Title_StampaPianoRatei";
import LABEL_FORM_TITLE_ATTIVA from "@salesforce/label/c.AQP_PC_Form_Title_AttivaDomiciliazione";
import LABEL_FORM_TITLE_REVOCA from "@salesforce/label/c.AQP_PC_Form_Title_RevocaDomiciliazione";
import LABEL_FORM_TITLE_AGGIORNA from "@salesforce/label/c.AQP_PC_Form_Title_AggiornaDomiciliazione";
import LABEL_FORM_TITLE_REVOCA_O_AGGIORNA from "@salesforce/label/c.AQP_PC_Form_Title_RevocaOAggiorna";
import LABEL_RECAP_DATA_STEP4 from "@salesforce/label/c.AQP_PC_Dom_Step4_Title";
import LABEL_EDIT_DATA_STEP2 from "@salesforce/label/c.AQP_PC_Dom_Step2_Title_To_Edit";
// Data Richiesta: 20260330 - 20260330_UAT_Rateizzazione_Stampa pdr_Revisione.md - Item 10
import LABEL_STAMPA_PDR_STEP2_EMAIL from "@salesforce/label/c.AQP_PC_StampaPianoRate_email";

import LABEL_STEP1_TITLE from "@salesforce/label/c.AQP_PC_Step1_Title_SelectBPContract";
import LABEL_STEP2_TITLE from "@salesforce/label/c.AQP_PC_Step2";
import LABEL_STEP3_TITLE from "@salesforce/label/c.AQP_PC_Step3_PianoRateizzo";
import LABEL_STEP4_TITLE from "@salesforce/label/c.AQP_PC_Step4_Title_Recap";

import LABEL_SELECT_BP from "@salesforce/label/c.AQP_PC_BPSelector";
import LABEL_SELECT_CONTRACT from "@salesforce/label/c.AQP_PC_Label_Select_Contract";
import LABEL_LABEL_CA from "@salesforce/label/c.AQP_PC_Label_CA";

import LABEL_VALIDATION_INSERT_IBAN from "@salesforce/label/c.AQP_PC_Validation_Insert_Iban";
import LABEL_VALIDATION_INSERT_BIC from "@salesforce/label/c.AQP_PC_Validation_Insert_Bic";
import LABEL_VALIDATION_BIC_LEN from "@salesforce/label/c.AQP_PC_Validation_Bic_8";
import LABEL_AQP_PC_Validation_Inserire_OTP from "@salesforce/label/c.AQP_PC_Validation_Inserire_OTP";
import LABEL_AQP_PC_Email from "@salesforce/label/c.AQP_PC_Email";
import LABEL_AQP_PC_AFCons_EmailValidationRequired from "@salesforce/label/c.AQP_PC_AFCons_EmailValidationRequired";
import LABEL_ASSOCIA_BP_BUTTON from "@salesforce/label/c.AQP_PC_Button_Associa_BP";
import LABEL_BIC_SWIFT from "@salesforce/label/c.AQP_PC_BIC_SWIFT";
import LABEL_RECAP_IBAN from "@salesforce/label/c.AQP_PC_RecapIBAN";
import LABEL_RECAP_BP from "@salesforce/label/c.AQP_PC_Recap_BP";
import LABEL_DESC_BIC_PREFIX from "@salesforce/label/c.AQP_PC_Description_Bic";
import LABEL_STAMPA_PDR_ERROR_DELETE_INVOICES from "@salesforce/label/c.AQP_PC_StampaPdr_Error_Delete_Invoices";
import LABEL_STAMPA_PDR_ERROR_PREFIX from "@salesforce/label/c.AQP_PC_StampaPdr_Error_Prefix";
import LABEL_STAMPA_PDR_INFO_SEARCH_DONE from "@salesforce/label/c.AQP_PC_StampaPdr_Info_Search_Done";
import LABEL_STAMPA_PDR_NO_DATA from "@salesforce/label/c.AQP_PC_StampaPdr_No_Data_Found";
import LABEL_STAMPA_PDR_ERROR_LOAD_DATA from "@salesforce/label/c.AQP_PC_StampaPdr_Error_Load_Data";
import LABEL_STAMPA_PDR_NO_PLANS_FOUND from "@salesforce/label/c.AQP_PC_StampaPdr_No_Plans_Found";
import LABEL_STAMPA_PDR_SELECT_PLAN_REQUIRED from "@salesforce/label/c.AQP_PC_StampaPdr_Select_Plan_Required";
import LABEL_RATE_INVOICE_NUMBER from "@salesforce/label/c.AQP_PC_Rateizzazione_Invoice_Number";
import LABEL_RATE_DUE_DATE from "@salesforce/label/c.AQP_PC_Rateizzazione_Label_Due_Date";
import LABEL_STAMPA_PDR_ACTIVE_PDR from "@salesforce/label/c.AQP_PC_StampaPdr_Label_Active_Pdr";
import LABEL_TORNA_ALLA_HOME from "@salesforce/label/c.AQP_PC_Rateizz_TornaAllaHome";
// Data Richiesta: 20260416 - Fix-StampaPianoRateizzo-Recap-NumeroRate-Decorrenza
import LABEL_NUMERO_RATE from "@salesforce/label/c.AQP_PC_Rateizzazione_Number_Installments";
import LABEL_DECORRENZA from "@salesforce/label/c.AQP_PC_Rateizzazione_Date_Proposal";

/* SCARICO ALTRI LABEL NELLE PROSSIME PARTI */

export default class aQP_PC_StampaPianoRateizzo extends NavigationMixin(LightningElement) {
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
        afconsEmailvalidationrequired: LABEL_AQP_PC_AFCons_EmailValidationRequired,
        noBpMessage: LABEL_INFO_NO_BP,
        bpRetrieveError: LABEL_INFO_BP_ERROR,
        noContractMessage: LABEL_INFO_NO_CONTRACT,
        contractRetrieveError: LABEL_INFO_CONTRACT_ERROR,
        associaBpMessage: LABEL_ASSOCIA_BP_MESSAGE,
        variazioneDatiAnagrafici: LABEL_PROCESS_TITLE,
        denominazioneBancaInput: LABEL_INPUT_DENOMINAZIONE_BANCA,
        documentoIdentitaMancante: LABEL_DOCUMENTO_IDENTITA_MANCANTE,
        clickHereButton: LABEL_CLICK_HERE_BUTTON,
        documentoIdentitaCaricato: LABEL_DOCUMENTO_IDENTITA_CARICATO,
        documentoObbligatorio: LABEL_DOCUMENTO_OBBLIGATORIO,
        tornaAllaHome: LABEL_TORNA_ALLA_HOME,

        /* Nuovi */
        formTitle: LABEL_FORM_TITLE,
        step1Title: LABEL_STEP1_TITLE,
        step2Title: LABEL_STEP2_TITLE,
        step3Title: LABEL_STEP3_TITLE,
        step4Title: LABEL_STEP4_TITLE,
        labelSelectBP: LABEL_SELECT_BP,
        labelSelectContract: LABEL_SELECT_CONTRACT,
        labelCA: LABEL_LABEL_CA,
        validationInsertIban: LABEL_VALIDATION_INSERT_IBAN,
        validationInsertBic: LABEL_VALIDATION_INSERT_BIC,
        validationBicLen: LABEL_VALIDATION_BIC_LEN,
        labelBIC: LABEL_BIC_SWIFT,
        labelIBAN: LABEL_RECAP_IBAN,
        labelBP: LABEL_RECAP_BP,
        labelTassonomia: LABEL_TASSONOMIA,
        labelRagioneSociale: LABEL_RAGIONE_SOCIALE,
        labelPIVA: LABEL_PARTITA_IVA,
        labelNA: LABEL_NA,
        caseDescriptionBicPrefix: LABEL_DESC_BIC_PREFIX,
        validationITInsertIban: LABEL_VALIDATE_IT_IBAN,
        validationEEInsertIban: LABEL_VALIDATE_EE_IBAN,
        caseDescriptionPrefix: LABEL_CASE_DESC_PREFIX,
        labelDomiciliazioneBancaria: LABEL_DOM_BANCARIA,
        documentRemovedSuccess: LABEL_DOC_REM_SUCC,
        documentRemovedError: LABEL_DOC_REM_ERR,
        labelAttivaDomBancaria: LABEL_ATTIVA_DOM_BANCARIA,
        labelRevocaAggiornamentoDom: LABEL_REVOCA_AGG_DOM,
        labelRevocaDom: LABEL_REVOCA_DOM,
        labelAggiornaDom: LABEL_AGGIORNA_DOM,
        labelAttivazione: LABEL_ATTIVAZIONE,
        labelRevoca: LABEL_REVOCA,
        labelSuccessMessageResultDomiciliazione: LABEL_SUCCESS_RESULT_DOM,
        labelErrorMessageResultDomiciliazione: LABEL_ERROR_RESULT_DOM,
        afconsOtpsmssent: LABEL_AQP_PC_AFCons_OtpSmsSent,
        afconsOtpemailsent: LABEL_AQP_PC_AFCons_OtpEmailSent,
        afconsOtpsenderror: LABEL_AQP_PC_AFCons_OtpSendError,
        afconsOtpmaxattempts: LABEL_AQP_PC_AFCons_OtpMaxAttempts,
        afconsOtpemailrequired: LABEL_AQP_PC_AFCons_OtpEmailRequired,
        afconsPhoneverified: LABEL_AQP_PC_AFCons_PhoneVerified,
        afconsEmailverified: LABEL_AQP_PC_AFCons_EmailVerified,
        afconsOtpinvalid: LABEL_AQP_PC_AFCons_OtpInvalid,
        afconsOtpverifyerror: LABEL_AQP_PC_AFCons_OtpVerifyError,
        afconsInputemailrequired: LABEL_AQP_PC_AFCons_InputEmailRequired,
        afconsInputemailinvalid: LABEL_AQP_PC_AFCons_InputEmailInvalid,
        afconsEnablesuccess: LABEL_AQP_PC_AFCons_EnableSuccess,
        afconsDisablesuccess: LABEL_AQP_PC_AFCons_DisableSuccess,
        buttonSendOtp: LABEL_AQP_PC_Button_Send_Otp,
        labelOtpInput: LABEL_AQP_PC_Label_Otp_Input,
        validationInserireOtp: LABEL_AQP_PC_Validation_Inserire_OTP,
        afconsEnableemail: LABEL_AQP_PC_AFCons_EnableEmail,
        afconsEmailvalidated: LABEL_AQP_PC_AFCons_EmailValidated,
        afconsButtonchangeemail: LABEL_AQP_PC_AFCons_ButtonChangeEmail,
        afconsButtonresendotp: LABEL_AQP_PC_AFCons_ButtonResendOtp,
        email: LABEL_AQP_PC_Email,
        associaBpButton: LABEL_ASSOCIA_BP_BUTTON,
        stampaPdrErrorDeleteInvoices: LABEL_STAMPA_PDR_ERROR_DELETE_INVOICES,
        stampaPdrErrorPrefix: LABEL_STAMPA_PDR_ERROR_PREFIX,
        stampaPdrInfoSearchDone: LABEL_STAMPA_PDR_INFO_SEARCH_DONE,
        stampaPdrNoDataFound: LABEL_STAMPA_PDR_NO_DATA,
        stampaPdrErrorLoadData: LABEL_STAMPA_PDR_ERROR_LOAD_DATA,
        stampaPdrNoPlansFound: LABEL_STAMPA_PDR_NO_PLANS_FOUND,
        stampaPdrSelectPlanRequired: LABEL_STAMPA_PDR_SELECT_PLAN_REQUIRED,
        rateInvoiceNumber: LABEL_RATE_INVOICE_NUMBER,
        rateDueDate: LABEL_RATE_DUE_DATE,
        activePdr: LABEL_STAMPA_PDR_ACTIVE_PDR,
        // Data Richiesta: 20260416 - Fix-StampaPianoRateizzo-Recap-NumeroRate-Decorrenza
        labelNumeroRate: LABEL_NUMERO_RATE,
        labelDecorrenza: LABEL_DECORRENZA,
        h_inserisci_codice_di_verifica_otp: AQP_PC_Label_Otp_Input,
        h_conferma: AQP_PC_Button_Confirm,
        h_inserisci_codice_di_verifica_otp: AQP_PC_Label_Otp_Input,
        h_reinvia_otp: AQP_PC_AFCons_ButtonResendOtp,
        j_inserire_l_indirizzo_email: AQP_PC_BollWeb_Validation_Inserire_Email,
        j_inserire_un_indirizzo_email_valido: AQP_PC_BollWeb_Validation_Email_Valida
    };

    //TITOLI E LABEL
    formTitle = this.labels.formTitle;
    pathStepOneLabel = this.labels.step1Title;
    pathStepTwoLabel = this.labels.step2Title;
    pathStepThreeLabel = this.labels.step3Title;
    pathStepFourLabel = this.labels.step4Title;
    titleStepFourLabel = LABEL_RECAP_DATA_STEP4;
    // Data Richiesta: 20260330 - 20260330_UAT_Rateizzazione_Stampa pdr_Revisione.md - Item 10
    /* RIMOSSO - label condivisa con altri componenti; sostituita con label specifica per Stampa PdR
    titleStepTwoLabel = LABEL_EDIT_DATA_STEP2;
    */
    titleStepTwoLabel = LABEL_STAMPA_PDR_STEP2_EMAIL;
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
    tassonomiaRichiesta = "Fatturazione - PdR - Stampa PdR";
    bpInput;
    bpId;
    contractInput;
    contractId;
    caId;
    isBicDisabled = true;
    isBancaDisabled = false;
    isIbanDisabled = false;
    ibanDomiciliatoValue = false;

    bpSObjectList = [];
    contractSObjectList = [];

    //INPUT PROCESSO
    ibanValue;
    bicValue;

    currentUserId = USER_ID;
    contactId;
    confermaInput;
    fieldInputMap = [];
    uploadedCartaIdentitaDocument = [];

    // GESTIONE BP E CONTRATTO
    noRecordFound = false;
    noRecordMessage = this.labels.noBpMessage;
    showAssociaOtherBp = false;
    associaBp = false;
    reselectBp = false;
    showAssociaBpModal = false;
    cartaIdentitaKey = "DOC_1_3";
    isRevoca = false;
    isDomiciliazioneAttiva = false;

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
        if (this.isFirstStep) return this.labels.labelSelectContract;
        if (this.isSecondStep) return this.titleStepTwoLabel;
        if (this.isThirdStep) return this.labels.step3Title;
        if (this.isFourthStep) return this.titleStepFourLabel;
        return "";
    }

    get optionsOperazione() {
        return [
            { label: this.labels.formTitleRevoca, value: "Revoca" },
            { label: this.labels.formTitleAggiorna, value: "Aggiorna" }
        ];
    }

    sceltaOperazioneValue = "Revoca";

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

            if (this.isFourthStep === true) {
                await this.withLoading(async () => {
                    // Data Richiesta: 20260330 - 20260330_UAT_Rateizzazione_Stampa pdr_Revisione.md - Item 12
                    /* RIMOSSO - la navigazione diretta al record bypassava la pagina di successo
                    const createdCase = await this.createTicket();
                    if (createdCase) {
                        this.handleNavigation(createdCase.Id);
                    }
                    */
                    await this.createTicket();
                    // La navigazione alla pagina di successo è gestita da createCaseApex
                    // che imposta compilazioneForm = false e isTicketSuccess = true
                });
                return;
            }

            await this.saveDraft();
            this.currentStep = this.currentStep + 1;

            if (this.isThirdStep) {
                this.searchData();
            }
            if (this.isFourthStep === true) {
                this.fieldInputMap = this.popolateDataRecap();
            } else if (this.isLastStep === true) {
                console.log("Sto a next del ultimo creazione");
            }
        }
    }

    recordListPdr = [];

    async searchData() {
        this.isLoading = true;
        var errorMessages = [];
        /* this.noResultsMessage = "";
        this.errorMessages = [];
        this.showUpdateButton = false; 
        this.searchDisabledButton = true;
        this.esitoGetFattureData = null;*/

        const idCallout = await createAndSaveIdCallout({
            recordId: this.draftCaseId
        });
        if (!idCallout) {
            /*this.errorMessages = ["Errore in fase di cancellazione delle fatture"];
            this.searchDisabledButton = false;
            this.isDataFound = false;
            */
            this.showLwrToast(this.labels.toastTitleError, this.labels.stampaPdrErrorDeleteInvoices, "error");
            return;
        }
        this.currentIdCallout = idCallout;
        const resp = await getAnalisiPdr({
            recordId: this.draftCaseId,
            selectedCA: this.caId,
            idCallout: idCallout
        });
        let result = JSON.parse(resp);

        if (result.ESITO === "KO" && result.ShowMessage) {
            var errorMessages = result.ShowMessage.split(";").map((msg) => msg.trim());

            this.showLwrToast(this.labels.toastTitleError, this.labels.stampaPdrErrorPrefix + " " + errorMessages, "error");
            /* this.searchDisabledButton = false;
            this.isDataFound = false; */
            return;
        } else {
            /*  this.errorMessages = []; */
        }

        this.isLoading = false;
        if (result.ESITO === "OK") {
            this.showLwrToast(this.labels.toastTitleSuccess, this.labels.stampaPdrInfoSearchDone, "info");
            await this.loadFatture();
        } else {
            this.showLwrToast(this.labels.toastTitleWarning, this.labels.stampaPdrNoDataFound, "warning");
        }
    }
    errorMessageFromSrv;
    searchDisabledButton = false;
    data;
    showNoRecord = false;
    async loadFatture() {
        this.errorMessageFromSrv = [];
        this.showNoRecord = false;
        this.recordListPdr = undefined;
        this.isLoading = true;
        await setTimeout(() => {
            getFattureAttiveData({ caseId: this.draftCaseId })
                .then((result) => {
                    this.data = result.fatture || [];
                    var isDataFound = this.data.length > 0;
                    if (result.errorMessage) {
                        this.errorMessageFromSrv = result.errorMessage.split(";").map((msg) => msg.trim());
                    }
                    var esitoGetFattureData = result.esito || null;

                    if (isDataFound && esitoGetFattureData === "OK") {
                        // Raggruppa le fatture per piano di rateizzazione (AQP_PdrAttivo__c)
                        const pianiMap = {};
                        for (var fatt of this.data) {
                            const pianoId = fatt.AQP_PdrAttivo__c;
                            if (!pianiMap[pianoId]) {
                                pianiMap[pianoId] = [];
                            }
                            pianiMap[pianoId].push(fatt);
                        }
                        var fattTemp = [];
                        for (var pianoId of Object.keys(pianiMap)) {
                            const fattureDelPiano = pianiMap[pianoId];
                            const fatturaConRate = fattureDelPiano.find((f) => f?.AQP_Numero_Rate__c != null);
                            const fatturaConDecorrenza = fattureDelPiano.find((f) => f?.AQP_Data_Inizio_PDR__c);
                            const numeriFatture = fattureDelPiano.map((f) => f.AQP_Numero_Fattura__c).join(", ");
                            const totaleImporto = fattureDelPiano.reduce((acc, f) => acc + (parseFloat(f.AQP_Importo_Originario__c) || 0), 0);
                            var objTemp = {};
                            objTemp.id = pianoId;
                            objTemp.title = this.labels.activePdr + " : " + pianoId;
                            objTemp.shortDesc = "Fatture: " + numeriFatture;
                            objTemp.longDesc = "Totale importo rateizzato: " + totaleImporto.toFixed(2) + " \u20ac";
                            objTemp.isOpen = false;
                            objTemp.css = "collapsible";
                            objTemp.selectedItem = this.selectedPdrRecordId === pianoId;
                            // Data Richiesta: 20260416 - Fix-StampaPianoRateizzo-Recap-NumeroRate-Decorrenza
                        objTemp.item = {
                            AQP_PdrAttivo__c: pianoId,
                            AQP_Numero_Rate__c: fatturaConRate?.AQP_Numero_Rate__c,
                            AQP_Data_Inizio_PDR__c: fatturaConDecorrenza?.AQP_Data_Inizio_PDR__c
                        };
                            objTemp.detailList = [];
                            fattTemp.push(objTemp);
                        }
                        this.recordListPdr = fattTemp;
                        if (this.selectedRecord?.length === 0 && this.selectedPdrRecordId) {
                            const selectedItemExists = this.recordListPdr.some((item) => item.id === this.selectedPdrRecordId);
                            if (selectedItemExists) {
                                this.selectedRecord = [this.selectedPdrRecordId];
                            }
                        }
                    } else if (esitoGetFattureData === "KO") {
                        this.showLwrToast(this.labels.toastTitleError, this.labels.stampaPdrErrorLoadData, "error");
                        this.recordListPdr = [];
                    } else {
                        this.showNoRecord = true;
                        this.showLwrToast(this.labels.toastTitleWarning, this.labels.stampaPdrNoPlansFound, "warning");
                        this.recordListPdr = [];
                    }
                    this.isLoading = false;
                })
                .catch(() => {
                    this.isLoading = false;
                    this.showLwrToast(this.labels.toastTitleError, this.labels.stampaPdrErrorLoadData, "error");
                });
        }, 8000);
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

    changeEmail(event) {
        this.email = event.currentTarget.value;
    }

    //--------------------CONNECTED CALLBACK--------------------------
    async connectedCallback() {
        await this.withLoading(async () => {
            await this.getCaseBozza();
            await this.getBusinessPartnerInfo();
            await this.getContactApex();
            await this.getCartaIdentitaUtente();
            const result = await getInfoUser({});
            if (!this.checkIsNullField(result)) {
                this.contactId = result?.Id;
                this.cellulare = result?.Phone;
                if (!this.checkIsNullField(this.cellulare)) {
                    this.phoneValidated = true;
                    this.phoneDisabled = true;
                } else {
                    this.phoneValidated = false;
                    this.phoneDisabled = false;
                }
                this.email = result?.Email;
                if (!this.checkIsNullField(this.email)) {
                    this.emailValidated = true;
                    this.emailDisabled = true;
                } else {
                    this.emailValidated = false;
                    this.emailDisabled = false;
                }
                this.contactObj = result;
            }
            if (this.isThirdStep) {
                this.searchData();
            }
        });
    }

    //-------------------METODI APEX (RIFATTI)-----------------------------------
    async createCaseApex(caseJson) {
        try {
            const result = await creaCaseStampaPDR({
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

    goToHome(event) {
        this[NavigationMixin.Navigate]({
            type: "standard__webPage",
            attributes: {
                url: "/"
            }
        });
    }

    async handleGoHomeAndDeleteDraft() {
        if (this.draftCaseId) {
            try {
                await deleteCaseBozza({ caseId: this.draftCaseId });
            } catch (e) {
                console.error("Error deleting draft on go home:", e);
            }
        }
        this.goToHome();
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
                    (item.Account != undefined ? item.Account.Name : "") +
                    "  " +
                    (item.AQP_Contract__r != undefined ? item.AQP_Contract__r.AQP_Numero_Contratto__c : "") +
                    "  " +
                    (item.AQP_BillingAccount__r != undefined ? item.AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.Name : "") +
                    " - " +
                    (item.AQP_Tassonomia__r.Name != undefined ? item.AQP_Tassonomia__r.Name : "");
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
    pdrSelezionato;
    selectedPdrRecordId;
    numeroRateSelezionato;
    decorrenzaSelezionata;

    async getDraftInfo(fieldList, draftId) {
        try {
            const result = await getBozzaInfo({
                fieldList: fieldList,
                caseId: draftId
            });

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

                    this.pdrSelezionato = draftSavedData.pdrSelect;
                    this.selectedPdrRecordId = draftSavedData.pdrRecordId;
                    this.numeroRateSelezionato = draftSavedData.numeroRateSelezionato;
                    this.decorrenzaSelezionata = draftSavedData.decorrenzaSelezionata;
                    this.selectedRecord = this.selectedPdrRecordId ? [this.selectedPdrRecordId] : [];
                    this.contactId = draftSavedData.ContactId;
                    this.bicValue = draftSavedData.Bic;
                    this.cartaIdentitaCaricata = draftSavedData.ChecklistCartaIdentitaCreata;
                    this.currentStep = this.checkIsNullField(draftSavedData?.StepCorrente) ? 1 : draftSavedData.StepCorrente;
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
            this.showLwrToast(this.labels.toastTitleError, error.message || this.labels.genericError, "error");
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
        const selectedPdr = this.getSelectedPdrValue();
        const caseJson = {
            Case: {
                Subject: "Stampa piano rate",
                Description: "Stampa piano rate",
                AccountId: this.bpId,
                AQP_Contract__c: this.contractId,
                AQP_BillingAccount__c: this.caId,
                ContactId: this.contactId,
                Origin: "WEB",
                AQP_Indirizzo_Email__c: this.email,
                AQP_Email_Ricontatto__c: this.email,
                AQP_Numero_Piano_Rata_Testo__c: selectedPdr,
                AQP_PC_Input_Parameters__c: JSON.stringify({
                    Bp: this.bpId,
                    CA: this.caId,
                    Contract: this.contractId,
                    ContactId: this.contactId,
                    StepCorrente: this.currentStep,
                    pdrSelect: selectedPdr,
                    pdrRecordId: this.selectedPdrRecordId
                })
            }
        };
        const caseReturn = await this.createCaseApex(caseJson);
        return caseReturn;
    }

    popolateDataRecap() {
        const selectedContract = this.contractList.find((contract) => contract.id === this.contractId);

        const selectedBusinessPartner = this.bpList.find((businessPartner) => businessPartner.id === this.bpInput);

        // Data Richiesta: 20260416 - Fix-StampaPianoRateizzo-Recap-NumeroRate-Decorrenza
        const selectedPdrRecord = this.getSelectedPdrRecord();
        const numeroRateRecap = selectedPdrRecord?.item?.AQP_Numero_Rate__c || this.numeroRateSelezionato;
        const decorrenzaRecap = selectedPdrRecord?.item?.AQP_Data_Inizio_PDR__c || this.decorrenzaSelezionata;

        let recapData = [
            {
                sectionName: { label: this.labels.dateRecapInfo },
                sectionFields: [
                    {
                        label: this.labels.labelTassonomia,
                        value: this.tassonomiaRichiesta
                    },
                    {
                        label: this.labels.labelBP,
                        value: selectedBusinessPartner.recordTitle.value
                    },
                    {
                        label: this.labels.labelCA,
                        value: selectedContract.recordTitle.value
                    },
                    // Data Richiesta: 20260410 - 20260410_Revisione Testi MyAQP_10042026.md - Item 13
                    { label: LABEL_PDR_SELEZIONATO, value: this.pdrSelezionato },
                    { label: this.labels.labelNumeroRate, value: numeroRateRecap },
                    { label: this.labels.labelDecorrenza, value: decorrenzaRecap }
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
                            label: this.labels.labelBP,
                            value: acc.AQP_Business_Partner__c
                        },
                        recordSubTitle: { label: this.labels.labelName, value: acc.Name },
                        recordFields: [
                            {
                                label: this.labels.labelIndirizzo,
                                value: this.checkIsNullField(acc.vlocity_cmt__PremisesId__r?.Name) === true ? this.labels.labelNA : acc?.vlocity_cmt__PremisesId__r?.Name
                            },
                            {
                                label: this.labels.labelCF,
                                value: acc.AQP_Codice_Fiscale__c
                            },
                            {
                                label: this.labels.labelPIVA,
                                value: acc.AQP_Partita_Iva__c
                            }
                        ],
                        showFooter: true,
                        footer: { label: this.labels.labelSelectBP, value: acc.Id }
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
                console.log("CONTRATTI: ", JSON.stringify(result));
                const tempContractList = [];
                result.forEach((contract) => {
                    const tempContract = {
                        id: contract.Id,
                        recordTitle: {
                            label: this.labels.labelContract,
                            value: contract?.AQP_Numero_Contratto__c
                        },
                        recordSubTitle: {
                            label: this.labels.labelContract,
                            value: contract?.Account?.vlocity_cmt__PremisesId__r?.Name
                        },
                        /*recordFields: [
                            { label: this.labels.labelCA, value: contract?.Account?.Name },
                            {
                                label: this.labels.labelStartDate,
                                value: contract?.StartDate
                            }
                        ],*/
                        showFooter: true,
                        footer: {
                            label: this.labels.labelSelectContract,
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
        if (!this.emailValidated) {
            this.showLwrToast(this.labels.toastTitleWarning, this.labels.afconsEmailvalidationrequired, "warning");
            return;
        }
        return this.emailValidated;
    }

    showMissingCartaIdentitaDocument = false;

    validateStepThree() {
        var validationThreePassed = this.selectedRecord.length > 0;
        if (!validationThreePassed) {
            this.showLwrToast(this.labels.toastTitleWarning, this.labels.stampaPdrSelectPlanRequired, "warning");
        }
        return validationThreePassed;
    }

    resetValidations() {
        this.template.querySelectorAll("lightning-input, lightning-textarea, lightning-combobox").forEach((inp) => {
            inp.setCustomValidity("");
            inp.reportValidity();
        });
    }

    isSingleChoice = true;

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
    async saveDraft() {
        await this.withLoading(async () => {
            this.getFormDataByStep();

            var currentStep = this.currentStep;
            if (!this.isFourthStep) {
                currentStep = currentStep + 1;
            }
            const selectedPdrRecord = this.getSelectedPdrRecord();
            var pdrSel = selectedPdrRecord?.item?.AQP_PdrAttivo__c || "";
            this.selectedPdrRecordId = selectedPdrRecord?.id || null;
            this.pdrSelezionato = pdrSel;
            this.numeroRateSelezionato = selectedPdrRecord?.item?.AQP_Numero_Rate__c;
            this.decorrenzaSelezionata = selectedPdrRecord?.item?.AQP_Data_Inizio_PDR__c;
            const caseJson = {
                Case: {
                    Subject: "Stampa piano rate",
                    Origin: getCaseOrigin(),
                    AccountId: this.bpId,
                    AQP_Contract__c: this.contractId,
                    AQP_BillingAccount__c: this.caId,
                    ContactId: this.contactId,
                    AQP_Macrocategoria__c: "Fatturazione",
                    AQP_Categoria__c: "PdR",
                    AQP_Sottocategoria__c: "Stampa PdR",
                    AQP_Email_Ricontatto__c: this.email,
                    AQP_Numero_Piano_Rata_Testo__c: pdrSel,
                    AQP_PC_Input_Parameters__c: JSON.stringify({
                        Bp: this.bpId,
                        CA: this.caId,
                        Contract: this.contractId,
                        ContactId: this.contactId,
                        Iban: this.ibanValue,
                        Bic: this.bicValue,
                        StepCorrente: currentStep,
                        pdrSelect: pdrSel,
                        pdrRecordId: this.selectedPdrRecordId,
                        numeroRateSelezionato: this.numeroRateSelezionato,
                        decorrenzaSelezionata: this.decorrenzaSelezionata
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

    selectedRecord = [];
    handleFatturaClick(event) {
        // selectableCardList may emit selected IDs as array; keep backward compatibility with other payload shapes
        this.selectedRecord = event.detail;
        const selectedPdrRecord = this.getSelectedPdrRecord();
        this.selectedPdrRecordId = selectedPdrRecord?.id || null;
        this.pdrSelezionato = selectedPdrRecord?.item?.AQP_PdrAttivo__c || "";
        this.numeroRateSelezionato = selectedPdrRecord?.item?.AQP_Numero_Rate__c;
        this.decorrenzaSelezionata = selectedPdrRecord?.item?.AQP_Data_Inizio_PDR__c;
    }

    async handleBozzaSelect(event) {
        if (event.detail !== null && event.detail !== undefined) {
            this.draftCaseId = event.detail;
            const draftfieldList = ["CaseNumber", "LastModifiedDate", "AQP_PC_Input_Parameters__c"];
            await this.getDraftInfo(draftfieldList, this.draftCaseId);
            //RECUPERO I DOCUMENTI CHE MI SERVONO
            //await this.getAttachedFile(this.draftCaseId);
            if (this.isThirdStep) {
                await this.withLoading(async () => {
                    this.searchData();
                });
            } else if (this.isFourthStep) {
                this.fieldInputMap = this.popolateDataRecap();
            }
        } else {
            this.showLwrToast(this.labels.toastTitleWarning, this.labels.toastDraftSelect, "info");
        }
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

    getSelectedPdrRecord() {
        if (!Array.isArray(this.recordListPdr) || this.recordListPdr.length === 0) {
            return null;
        }

        let selectedId = null;

        if (Array.isArray(this.selectedRecord) && this.selectedRecord.length > 0) {
            selectedId = this.selectedRecord[0];
        } else if (typeof this.selectedRecord === "string") {
            selectedId = this.selectedRecord;
        } else if (this.selectedRecord && typeof this.selectedRecord === "object") {
            selectedId = this.selectedRecord.id;
        }

        if (!selectedId) {
            return null;
        }

        return this.recordListPdr.find((pdr) => String(pdr.id) === String(selectedId)) || null;
    }

    getSelectedPdrValue() {
        const selectedPdrRecord = this.getSelectedPdrRecord();
        if (selectedPdrRecord?.item?.AQP_PdrAttivo__c) {
            this.selectedPdrRecordId = selectedPdrRecord.id;
            this.pdrSelezionato = selectedPdrRecord.item.AQP_PdrAttivo__c;
            this.numeroRateSelezionato = selectedPdrRecord.item.AQP_Numero_Rate__c;
            this.decorrenzaSelezionata = selectedPdrRecord.item.AQP_Data_Inizio_PDR__c;
            return selectedPdrRecord.item.AQP_PdrAttivo__c;
        }
        return this.pdrSelezionato || "";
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
                this.contactId = contactInfo.Id;
                if (!this.checkIsNullField(contactInfo.Phone)) {
                    this.phoneValue = contactInfo.Phone;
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
            if (documentLink != null) {
                const documentObj = [
                    {
                        name: documentLink.ContentDocument.Title,
                        documentId: documentLink.ContentDocumentId
                    }
                ];
                this.uploadedCartaIdentitaDocument = documentObj;
                return true;
            }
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

    async deleteDocument(fileRecordId) {
        try {
            const result = await deleteFile({
                recordId: fileRecordId,
                caseId: this.draftCaseId
            }); // Boolean da Apex
            this.showLwrToast(this.labels.toastTitleSuccess, this.labels.documentRemovedSuccess, "success");
            return result === true;
        } catch (error) {
            console.log("deleteDocument ERROR : ", JSON.stringify(error));
            this.showLwrToast(this.labels.toastTitleError, this.labels.documentRemovedError, "error");
            throw error;
        }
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

    async handleSceltaOperazione(event) {
        console.log("Scelta operazione: " + event.detail.value);
        if (event.detail.value === "Revoca") {
            await this.getRevocaData();
        } else if (event.detail.value === "Aggiorna") {
            await this.getAggiornamentoData();
        }
    }

    async callSapWebService(createdCaseId) {
        const wsResponse = await invokeSapDomiciliazione({
            caseId: createdCaseId
        });

        return wsResponse;
    }

    async manageSapWsResponse(createdCaseId) {
        const wsResp = await this.callSapWebService(createdCaseId);
        let parsedResponse = JSON.parse(wsResp);
        console.log(parsedResponse);
        if (parsedResponse.Esito === "OK") {
            //CASE VA IN CHIUSO E TUTTO OK
            let messageOperazione = this.labels.labelAttivazione;
            if (this.isRevoca) {
                messageOperazione = this.labels.labelRevoca;
            }
            this.ticketResultMessage = this.labels.labelSuccessMessageResultDomiciliazione.replace("{!actionDom}", messageOperazione).replace("{!ibanNumber}", this.ibanValue).replace("{!ticketNumber}", this.draftCaseNumber);
        } else if (parsedResponse.Esito === "KO") {
            this.ticketResultMessage = this.labels.labelErrorMessageResultDomiciliazione.replace("{!errorDomRes}", parsedResponse.DescrizioneEsito).replace("{!ticketNumber}", this.draftCaseNumber);
        }
    }

    async changeTassonomia() {
        const updateSuccessful = await changeTassonomiaApex({
            caseId: this.draftCaseId,
            tassonomiaName: this.tassonomiaRichiesta
        });
        return updateSuccessful;
    }

    //-------------------------------GESTIONE OTP

    showPhoneOtpSection = false;
    showEmailOtpSection = false;
    phoneFirstSendOtpSection = false;
    emailFirstSendOtpSection = false;

    changeEmailNumber(event) {
        this.emailDisabled = false;
        this.emailFirstSendOtpSection = true;
        this.showEmailOtpSection = false;
        //this.email = null;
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

    resetValidations(tipoInvio) {
        if (this.checkIsNullField(tipoInvio)) {
            this.template.querySelectorAll("lightning-input, lightning-textarea, lightning-combobox").forEach((inp) => {
                inp.setCustomValidity("");
                inp.reportValidity();
            });
        } else if (tipoInvio == "isSMS") {
            const phoneInputCmp = this.template.querySelector("[data-id='cellulare']");
            phoneInputCmp.setCustomValidity("");
            phoneInputCmp.reportValidity();
        } else if (tipoInvio == "isEmail") {
            const emailInputCmp = this.template.querySelector("[data-id='email']");
            emailInputCmp.setCustomValidity("");
            emailInputCmp.reportValidity();
        }
    }

    validateEmail() {
        let validationFlag = true;

        const emailInputCmp = this.template.querySelector("[data-id='email']");
        const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

        if (emailInputCmp) {
            this.emailValue = emailInputCmp?.value;
            if (this.checkIsNullField(this.emailValue)) {
                emailInputCmp?.setCustomValidity(this.labels.afconsInputemailrequired);
                emailInputCmp?.reportValidity();
                validationFlag = false;
            } else {
                const validEmail = emailRegex.test(this.emailValue);

                if (!validEmail) {
                    emailInputCmp?.setCustomValidity(this.labels.afconsInputemailinvalid);
                    emailInputCmp?.reportValidity();
                    validationFlag = false;
                }
            }
        }
        return validationFlag;
    }

    async handleClickOtp(tipoInvio) {
        var valid = true;
        if (tipoInvio == "isSMS") {
            valid = valid && this.validateCellulare();
        } else if (tipoInvio == "isEmail") {
            valid = valid && this.validateEmail();
        }
        if (valid == false) {
            return;
        } else {
            this.resetValidations(tipoInvio);
        }
        //const tipoInvio = "isSMS";
        let parametriToSendBE = [];

        parametriToSendBE[0] = tipoInvio;
        if (tipoInvio === "isSMS" && this.cellulare) {
            parametriToSendBE[1] = this.cellulare;
        } else if (tipoInvio === "isEmail" && this.email) {
            parametriToSendBE[1] = this.email;
        }

        try {
            await this.withLoading(async () => {
                const sendOtpResult = await executeSendOTP({
                    inputsFromFE: parametriToSendBE
                });

                if (sendOtpResult) {
                    if (tipoInvio === "isSMS") {
                        const otpMessage = this.labels.afconsOtpsmssent;
                        this.isOTPPhoneBTNDisabled = true;
                        this.phoneDisabled = true;
                        this.showLwrToast(this.labels.toastTitleSuccess, otpMessage, "success");
                    } else if (tipoInvio === "isEmail") {
                        const otpMessage = this.labels.afconsOtpemailsent;
                        this.isOTPEmailBTNDisabled = true;
                        this.emailDisabled = true;
                        this.showLwrToast(this.labels.toastTitleSuccess, otpMessage, "success");
                    }
                } else {
                    const otpErrorMessage = this.labels.afconsOtpsenderror;
                    this.showLwrToast(this.labels.toastTitleError, otpErrorMessage, "error");
                }
            });
        } catch (error) {
            console.log("handleClickOtp ERROR : ", JSON.stringify(error));
            this.showEmailOtpSection = false;
            this.showPhoneOtpSection = false;
            this.showLwrToast(this.labels.toastTitleError, this.labels.afconsOtpmaxattempts, "error");
        }
    }

    async verifyEmailOtp() {
        const otpEmailInputCmp = this.template.querySelector("[data-id='otpEmailInput']");
        if (otpEmailInputCmp) {
            this.emailOtp = otpEmailInputCmp?.value;
        }

        if (!this.emailOtp || this.emailOtp.length < 5) {
            this.otpEmailError = this.labels.afconsOtpemailrequired;
            return;
        }

        try {
            await this.withLoading(async () => {
                const result = await verifyOTP({
                    riferimento: this.email,
                    otpInserito: this.emailOtp
                });

                if (result === true) {
                    this.successEmailMessage = this.labels.afconsEmailverified;
                    this.showEmailOtpSection = false;
                    this.emailOtp = null;
                    this.emailOtpSentMsg = null;
                    this.emailValidated = true;
                    this.emailFirstSendOtpSection = false;
                } else {
                    this.otpEmailError = this.labels.afconsOtpinvalid;
                }
            });
        } catch (error) {
            this.otpEmailError = this.labels.afconsOtpverifyerror;
        }
    }

    sendEmailOtp() {
        const emailInputCmp = this.template.querySelector("[data-id='emailInput']");
        const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

        if (emailInputCmp && !emailRegex.test(emailInputCmp?.value)) {
            emailInputCmp?.setCustomValidity(this.labels.afconsInputemailinvalid);
            emailInputCmp?.reportValidity();
            return;
        }

        this.showEmailOtpSection = true;
        this.isEmailResend = false;
        this.emailOtp = null;
        this.handleClickOtp("isEmail");
    }

    reSendEmailOtp() {
        this.showEmailOtpSection = true;
        this.isEmailResend = true;
        this.emailOtp = null;
        this.handleClickOtp("isEmail");
    }
}