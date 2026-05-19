import { LightningElement, api } from "lwc";
import getBpList from "@salesforce/apex/AQP_PC_ProcessiController.getCustomerBpList";
import getContractList from "@salesforce/apex/AQP_PC_ProcessiController.getCustomerContractList";
import createCase from "@salesforce/apex/AQP_PC_ProcessiController.createWebCase";
import createDraftCase from "@salesforce/apex/AQP_PC_ProcessiController.createCaseBozza";
import updateDraftCase from "@salesforce/apex/AQP_PC_ProcessiController.updateCaseBozza";
import getDraftCaseList from "@salesforce/apex/AQP_PC_ProcessiController.getCaseBozza";
import getBozzaInfo from "@salesforce/apex/AQP_PC_ProcessiController.getCaseInfo";
import deleteCaseBozza from "@salesforce/apex/AQP_PC_ProcessiController.deleteDraft";
import getContatoreByContract from "@salesforce/apex/AQP_PC_ProcessiController.getContatoreByContract";
import getCartaIdentitaApex from "@salesforce/apex/AQP_PC_ProcessiController.getDocumentoRiconoscimento";
import handleUpload from "@salesforce/apex/AQP_PC_ProcessiController.restrictFileUpload";
import deleteFile from "@salesforce/apex/AQP_PC_ProcessiController.deleteUploadedFile";
import { showLwrToast as showCentralizedToast } from "c/aQP_lwrToastService";
import executeSendOTP from "@salesforce/apex/AQP_OTP_UtilityMethods.executeSendOTP";
import verifyOTP from "@salesforce/apex/AQP_OTP_UtilityMethods.verifyOTP";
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
import LABEL_PROMO_FATT_ONLINE from "@salesforce/label/c.AQP_PC_PROMO_FATT_ONLINE";
import AQP_PC_VerificaContatore_Title from "@salesforce/label/c.AQP_PC_VerificaContatore_Title";
import AQP_PC_Path_Step0_RequestTypeChoice from "@salesforce/label/c.AQP_PC_Path_Step0_RequestTypeChoice";
import AQP_PC_Path_Step4_DocUpload from "@salesforce/label/c.AQP_PC_Path_Step4_DocUpload";
import AQP_PC_Label_TipoRichiesta from "@salesforce/label/c.AQP_PC_Label_TipoRichiesta";
import AQP_PC_Placeholder_TipoRichiesta from "@salesforce/label/c.AQP_PC_Placeholder_TipoRichiesta";
import AQP_PC_Option_ContatoreMontato from "@salesforce/label/c.AQP_PC_Option_ContatoreMontato";
import AQP_PC_Option_ContatoreSostituito from "@salesforce/label/c.AQP_PC_Option_ContatoreSostituito";
import AQP_PC_Label_Data_Appuntamento from "@salesforce/label/c.AQP_PC_Label_Data_Appuntamento";
import AQP_PC_Label_Presente_Appuntamento from "@salesforce/label/c.AQP_PC_Label_Presente_Appuntamento";
import AQP_PC_Placeholder_Presente_Appuntamento from "@salesforce/label/c.AQP_PC_Placeholder_Presente_Appuntamento";
import AQP_PC_Label_Numero_Telefono from "@salesforce/label/c.AQP_PC_Label_Numero_Telefono";
import AQP_PC_Phone_Pattern_Mismatch from "@salesforce/label/c.AQP_PC_Phone_Pattern_Mismatch";
import AQP_PC_Button_Change_Phone from "@salesforce/label/c.AQP_PC_Button_Change_Phone";
import AQP_PC_Button_Send_Otp from "@salesforce/label/c.AQP_PC_Button_Send_Otp";
import AQP_PC_Phone_Validated_Msg from "@salesforce/label/c.AQP_PC_Phone_Validated_Msg";
import AQP_PC_Label_Otp_Input from "@salesforce/label/c.AQP_PC_Label_Otp_Input";
import AQP_PC_Button_Confirm from "@salesforce/label/c.AQP_PC_Button_Confirm";
import AQP_PC_Button_Resend_Sms from "@salesforce/label/c.AQP_PC_Button_Resend_Sms";
import AQP_PC_Label_Upload_Meter_Photo from "@salesforce/label/c.AQP_PC_Label_Upload_Meter_Photo";
import AQP_PC_Label_Upload_Id_Doc from "@salesforce/label/c.AQP_PC_Label_Upload_Id_Doc";
import LABEL_CARTA_IDENTITA from "@salesforce/label/c.AQP_PC_Documento_Identita";
import AQP_PC_Id_Doc_Missing_Msg from "@salesforce/label/c.AQP_PC_Id_Doc_Missing_Msg";
import AQP_PC_Click_Here_Label from "@salesforce/label/c.AQP_PC_Click_Here_Label";
import AQP_PC_Label_Uploaded_Meter_Photo from "@salesforce/label/c.AQP_PC_Label_Uploaded_Meter_Photo";
import AQP_PC_Label_Uploaded_Id_Doc from "@salesforce/label/c.AQP_PC_Label_Uploaded_Id_Doc";
import AQP_PC_Alt_Delete from "@salesforce/label/c.AQP_PC_Alt_Delete";
import AQP_PC_Label_Informativa_Checkbox from "@salesforce/label/c.AQP_PC_Label_Informativa_Checkbox";
import AQP_PC_VerificaContatore_Informativa_Paragraph from "@salesforce/label/c.AQP_PC_VerificaContatore_Informativa_Paragraph";
import AQP_PC_Generic_Phone from "@salesforce/label/c.AQP_PC_Generic_Phone";
import AQP_PC_Recap_DataPropostaAppuntamento from "@salesforce/label/c.AQP_PC_Recap_DataPropostaAppuntamento";
import AQP_PC_Recap_PresenzaRichiedente from "@salesforce/label/c.AQP_PC_Recap_PresenzaRichiedente";
import AQP_PC_Option_Si from "@salesforce/label/c.AQP_PC_Option_Si";
import AQP_PC_Option_No from "@salesforce/label/c.AQP_PC_Option_No";
import AQP_PC_Validation_Select_TipoRichiesta from "@salesforce/label/c.AQP_PC_Validation_Select_TipoRichiesta";
import AQP_PC_Validation_Inserire_Numero_Telefono from "@salesforce/label/c.AQP_PC_Validation_Inserire_Numero_Telefono";
import AQP_PC_Validation_Inserire_Numero_Telefono_Valido from "@salesforce/label/c.AQP_PC_Validation_Inserire_Numero_Telefono_Valido";
import AQP_PC_Validation_Verificare_Telefono_OTP from "@salesforce/label/c.AQP_PC_Validation_Verificare_Telefono_OTP";
import AQP_PC_Validation_Inserire_Data_Appuntamento from "@salesforce/label/c.AQP_PC_Validation_Inserire_Data_Appuntamento";
import AQP_PC_Validation_Data_10gg from "@salesforce/label/c.AQP_PC_Validation_Data_10gg";
import AQP_PC_Validation_Inserire_OTP from "@salesforce/label/c.AQP_PC_Validation_Inserire_OTP";
import AQP_PC_Validation_Presente_Required from "@salesforce/label/c.AQP_PC_Validation_Presente_Required";
import AQP_PC_Validation_Motivazione_Required from "@salesforce/label/c.AQP_PC_Validation_Motivazione_Required";
import AQP_PC_OTP_Sent_Message from "@salesforce/label/c.AQP_PC_OTP_Sent_Message";
import AQP_PC_OTP_Send_Error from "@salesforce/label/c.AQP_PC_OTP_Send_Error";
import AQP_PC_OTP_Verified_Success from "@salesforce/label/c.AQP_PC_OTP_Verified_Success";
import AQP_PC_OTP_Invalid_Error from "@salesforce/label/c.AQP_PC_OTP_Invalid_Error";
import AQP_PC_OTP_Verify_Error from "@salesforce/label/c.AQP_PC_OTP_Verify_Error";
import AQP_PC_Upload_File_Too_Large from "@salesforce/label/c.AQP_PC_Upload_File_Too_Large";
import AQP_PC_Document_Upload_Success from "@salesforce/label/c.AQP_PC_Document_Upload_Success";
import LABEL_BUTTON_ASSOCIA_BP from "@salesforce/label/c.AQP_PC_Button_Associa_BP";
import LABEL_BP_CODE from "@salesforce/label/c.AQP_AssociaBP_Summary_CodiceClienteBP";
import LABEL_GENERIC_NAME from "@salesforce/label/c.AQP_PC_Generic_Name";
import LABEL_IN_QUALITA_DI from "@salesforce/label/c.AQP_AssociaBP_Summary_InQualitaDi";
import LABEL_AMMINISTRATORE from "@salesforce/label/c.AQP_AssociaBP_Amministratore";
import LABEL_ADDRESS_OR_REGISTERED from "@salesforce/label/c.AQP_PC_AddressOrRegisteredOffice";
import LABEL_NO_RESIDENCE_ADDRESS from "@salesforce/label/c.AQP_PC_No_Residence_Address";
import LABEL_BUSINESS_NAME from "@salesforce/label/c.AQP_PC_BusinessName";
import LABEL_NO_BUSINESS_NAME from "@salesforce/label/c.AQP_PC_No_BusinessName";
import LABEL_CF from "@salesforce/label/c.AQP_AssociaBP_Label_CF";
import LABEL_VAT_NUMBER from "@salesforce/label/c.AQP_PC_VAT_Number";
import LABEL_SELECT_BP_BUTTON from "@salesforce/label/c.AQP_PC_BPSelector";
import LABEL_CONTRACT_LABEL from "@salesforce/label/c.AQP_PC_Contract_Label";
import LABEL_CA_LABEL from "@salesforce/label/c.AQP_PC_CA_Label";
import LABEL_START_DATE from "@salesforce/label/c.AQP_PC_Start_Date";
import LABEL_SELECT_CONTRACT_BUTTON from "@salesforce/label/c.AQP_PC_Select_Contract_Button";
import LABEL_RECAP_TASSONOMIA from "@salesforce/label/c.AQP_PC_Recap_Tassonomia";
import LABEL_RECAP_CONTRATTO from "@salesforce/label/c.AQP_PC_Recap_Contratto";
import LABEL_RECAP_BP from "@salesforce/label/c.AQP_PC_Recap_BP";
import LABEL_STEP_TITLE_1 from "@salesforce/label/c.AQP_PC_Step_Title_1_BP_Contract";
import LABEL_STEP_TITLE_2 from "@salesforce/label/c.AQP_PC_Step_Title_2_InfoCollection";
import LABEL_STEP_TITLE_3 from "@salesforce/label/c.AQP_PC_Step_Title_3_InfoRecap";
import LABEL_PATH_STEP2 from "@salesforce/label/c.AQP_PC_Path_Step2_InfoCollection";
import LABEL_PATH_STEP5 from "@salesforce/label/c.AQP_PC_Path_Step3_CaseCreation";
import LABEL_MOTIVAZIONE_RICHIESTA from "@salesforce/label/c.AQP_PC_Label_MotivazioneRichiesta";
import LABEL_FOOTER_SELECT_CONTRACT from "@salesforce/label/c.AQP_PC_Footer_Select_Contract";
import LABEL_RECORD_CONTRATTO from "@salesforce/label/c.AQP_PC_Label_Contratto";
import LABEL_RECORD_CA from "@salesforce/label/c.AQP_PC_Label_CA";
import LABEL_RECORD_START_DATE from "@salesforce/label/c.AQP_PC_Label_StartDate";
import LABEL_RECORD_NOME from "@salesforce/label/c.AQP_PC_Label_Nome";
/* file upload messages */
import LABEL_ERROR_FILE_SIZE from "@salesforce/label/c.AQP_PC_Error_FileSize";
import LABEL_SUCCESS_FILE_UPLOADED from "@salesforce/label/c.AQP_PC_Success_FileUploaded";
import LABEL_SUCCESS_FILE_REMOVED from "@salesforce/label/c.AQP_PC_Success_FileRemoved";
import LABEL_ERROR_FILE_REMOVE from "@salesforce/label/c.AQP_PC_Error_FileRemove";
import LABEL_MATRICOLA_CONTATORE from "@salesforce/label/c.AQP_PC_AutoLettura_Label_MatricolaContatore";
import LABEL_GENERIC_ERROR from "@salesforce/label/c.AQP_PC_Generic_Error";
import getUserContact from "@salesforce/apex/AQP_PC_ProcessiController.getUserMainContact";
import LABEL_OPTION_YES from "@salesforce/label/c.AQP_PC_Option_Yes";
import LABEL_OPTION_NO from "@salesforce/label/c.AQP_PC_Option_No";
import LABEL_DATI_RICHIESTI from "@salesforce/label/c.AQP_PC_VerificaContatore_DatiRichiesti";
import LABEL_HELPTEXT_DATA_APPUNTAMENTO from "@salesforce/label/c.AQP_PC_HelpText_DataAppuntamento";
import LABEL_HELPTEXT_PRESENTE_APPUNTAMENTO from "@salesforce/label/c.AQP_PC_HelpText_PresenteAppuntamento";
import LABEL_INFORMATIVA_LINK from "@salesforce/label/c.AQP_PC_VerificaContatore_Informativa_Link";
import LABEL_INFORMATIVA_LABORATORIO from "@salesforce/label/c.AQP_PC_VerificaContatore_Informativa_Laboratorio";

export default class AQP_PC_FormTemplateLwc extends NavigationMixin(LightningElement) {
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
        promo_fatt_online: LABEL_PROMO_FATT_ONLINE,

        footerSelectContract: LABEL_FOOTER_SELECT_CONTRACT,
        recordNome: LABEL_RECORD_NOME,
        recordContratto: LABEL_RECORD_CONTRATTO,
        recordCA: LABEL_RECORD_CA,
        recordStartDate: LABEL_RECORD_START_DATE,
        buttonAssociaBP: LABEL_BUTTON_ASSOCIA_BP,
        // Form title & steps
        formTitle: AQP_PC_VerificaContatore_Title,
        pathStep1: AQP_PC_Path_Step0_RequestTypeChoice,
        pathStep3: LABEL_DATI_RICHIESTI, // step 2 label updated
        pathStep4: AQP_PC_Path_Step4_DocUpload,
        pathStep5: LABEL_PATH_STEP5,

        // Step titles
        stepTitle1: LABEL_STEP_TITLE_1,
        stepTitle2: LABEL_DATI_RICHIESTI,
        stepTitle3: LABEL_DATI_RICHIESTI,

        // Fields
        labelTipoRichiesta: AQP_PC_Label_TipoRichiesta,
        placeholderTipoRichiesta: AQP_PC_Placeholder_TipoRichiesta,
        labelDataAppuntamento: AQP_PC_Label_Data_Appuntamento,
        labelPresenteAppuntamento: AQP_PC_Label_Presente_Appuntamento,
        placeholderPresenteAppuntamento: AQP_PC_Placeholder_Presente_Appuntamento,
        labelMotivazioneRichiesta: LABEL_MOTIVAZIONE_RICHIESTA,
        labelNumeroTelefono: AQP_PC_Label_Numero_Telefono,
        phonePatternMismatch: AQP_PC_Phone_Pattern_Mismatch,
        buttonChangePhone: AQP_PC_Button_Change_Phone,
        buttonSendOtp: AQP_PC_Button_Send_Otp,
        phoneValidatedMsg: AQP_PC_Phone_Validated_Msg,
        labelOtpInput: AQP_PC_Label_Otp_Input,
        buttonConfirm: AQP_PC_Button_Confirm,
        buttonResendSms: AQP_PC_Button_Resend_Sms,

        // Uploads & messages
        labelUploadMeterPhoto: AQP_PC_Label_Upload_Meter_Photo,
        cartaIdentita: LABEL_CARTA_IDENTITA,
        labelUploadIdDoc: AQP_PC_Label_Upload_Id_Doc,
        idDocMissingMsg: AQP_PC_Id_Doc_Missing_Msg,
        clickHereLabel: AQP_PC_Click_Here_Label,
        labelUploadedMeterPhoto: AQP_PC_Label_Uploaded_Meter_Photo,
        labelUploadedIdDoc: AQP_PC_Label_Uploaded_Id_Doc,
        altDelete: AQP_PC_Alt_Delete,
        labelInformativaCheckbox: AQP_PC_Label_Informativa_Checkbox,
        infoParagraph: AQP_PC_VerificaContatore_Informativa_Paragraph,
        informativaLink: LABEL_INFORMATIVA_LINK,
        informativaLaboratorio: LABEL_INFORMATIVA_LABORATORIO,
        helpTextDataAppuntamento: LABEL_HELPTEXT_DATA_APPUNTAMENTO,
        helpTextPresenteAppuntamento: LABEL_HELPTEXT_PRESENTE_APPUNTAMENTO,

        // Recap
        recapTassonomia: LABEL_RECAP_TASSONOMIA,
        recapBP: LABEL_RECAP_BP,
        recapPhone: AQP_PC_Generic_Phone,
        recapDataProposta: AQP_PC_Recap_DataPropostaAppuntamento,
        recapPresenzaRichiedente: AQP_PC_Recap_PresenzaRichiedente,
        optionSi: AQP_PC_Option_Si,
        optionNo: AQP_PC_Option_No,
        validationPresenzaRequired: AQP_PC_Validation_Presente_Required,
        validationMotivazioneRequired: AQP_PC_Validation_Motivazione_Required,
        labelMatricolaContatore: LABEL_MATRICOLA_CONTATORE,
        genericError: LABEL_GENERIC_ERROR,

        errorFileSize: LABEL_ERROR_FILE_SIZE,
        successFileUploaded: LABEL_SUCCESS_FILE_UPLOADED,
        successFileRemoved: LABEL_SUCCESS_FILE_REMOVED,
        errorFileRemove: LABEL_ERROR_FILE_REMOVE,
        optionYes: LABEL_OPTION_YES,
        optionNo: LABEL_OPTION_NO
    };

    //TITOLI E LABEL
    formTitle = this.labels.formTitle;
    pathStepOneLabel = this.labels.pathStep1;
    pathStepTwoLabel = this.labels.pathStep3;
    pathStepThreeLabel = this.labels.pathStep3;
    pathStepFourLabel = this.labels.pathStep4;
    pathStepFiveLabel = this.labels.pathStep5;
    //GESTIONE SCHERMATE
    compilazioneForm = true;
    ticketResultMessage;
    isTicketSuccess = false;
    isTicketError = false;
    showInfoContract = false;
    showNumCompBonus = false;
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
    tipoRichiesta;
    tassonomiaRichiesta = "Verifica - Contatore - Montato";
    bpInput;
    bpId;
    caId;
    contractInput;
    contractId;
    numeroTelefono;
    dataAppuntamento;
    presenzaCliente;
    uploadedRiconoscimento = false;
    showPhoneOtpSection;
    phoneDisabled;
    isOTPPhoneBTNDisabled;
    phoneValidated;
    presenteAppuntamentoValue;
    informativaValue;
    motivazioneValue;
    otpPhoneError;

    /*denominazioneValue;
    confermaInput;*/
    fieldInputMap = [];
    uploadedPhotoDocument = [];
    uploadedCartaIdentitaDocument = [];

    get tipoRichiestaiOptions() {
        return [
            { label: AQP_PC_Option_ContatoreMontato, value: "Montato" },
            { label: AQP_PC_Option_ContatoreSostituito, value: "Sostituito" }
        ];
    }

    get optionsAppuntamento() {
        return [
            { label: this.labels.optionSi, value: "Si" },
            { label: this.labels.optionNo, value: "No" }
            // { label: "I don't know", value: "Forse" }
        ];
    }

    // GESTIONE BP E CONTRATTO
    noRecordFound = false;
    noRecordMessage = this.labels.noBpMessage;
    showAssociaOtherBp = false;
    associaBp = false;
    reselectBp = false;
    showAssociaBpModal = false;

    //SPINNER
    isLoading = false;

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

    get isFifthStep() {
        return this.currentStep === 5;
    }

    get isLastStep() {
        return this.currentStep === this.lastStep;
    }

    get stepTitle() {
        if (this.isFirstStep) {
            return this.labels.pathStep1;
        } else if (this.isSecondStep) {
            return this.labels.pathStep3;
        } else if (this.isThirdStep) {
            return this.labels.pathStep3;
        } else if (this.isFourthStep) {
            return this.labels.pathStep4;
        } else if (this.isFifthStep) {
            return this.labels.pathStep5;
        }
    }

    get todayISO() {
        const d = new Date();
        d.setHours(0, 0, 0, 0);
        return this.toYYYYMMDD(d);
    }
    get max10ISO() {
        const d = new Date();
        d.setHours(0, 0, 0, 0);
        d.setDate(d.getDate() + 10);
        return this.toYYYYMMDD(d);
    }

    toYYYYMMDD(d) {
        const y = d.getFullYear();
        const m = String(d.getMonth() + 1).padStart(2, "0");
        const day = String(d.getDate()).padStart(2, "0");
        return `${y}-${m}-${day}`;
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

    //GESTIONE NEXT E PREVIOUS
    isNextDisabled = false;
    isPreviousDisabled = false;
    informativaAperturaCaseChecked = false;

    get buttonNextLabel() {
        return this.isLastStep ? this.labels.buttonCreateCase : this.labels.nextButton;
    }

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
        window.scrollTo({
            top: 0,
            behavior: "smooth"
        });
    }

    //--------------------UI METHODS E WIZARD NAVIGATION---------------------------
    async handleNext() {
        this.scrollTopOfThePage();

        console.log("current Step pre incremento: " + this.currentStep);
        // 1) Valida senza toccare isLoading / without withLoading
        if (!this.getFormDataByStep()) {
            // Se non passa, lascia il form renderizzato e gli errori visibili
            return;
        }

        // 2) Esegui eventuali operazioni async con spinner

        /*
        if (this.isThirdStep) {
            console.log('in ISTHIRDSTEP pre incremento');
            console.log('phoneValidated: ' + this.phoneValidated);
            
            if (!this.uploadedRiconoscimento) {
                await this.withLoading(async () => {
                    const documentLink = await getCartaIdentitaApex();
                    console.log('documentLink: ' + JSON.stringify(documentLink));
                    const cdId = documentLink.ContentDocumentId;
                    const uploadReturn = await this.handleDocUpload(
                        cdId,
                        '1-3'//PLACEHOLDER ADATTARE
                    );
                    if (uploadReturn === "KO") {
                        
                        this.showLwrToast(
                            this.labels.toastTitleError,
                            AQP_PC_Upload_File_Too_Large,
                            "error"
                        );
                        this.uploadedFiscalCodeDocument = [];
                    } else {
                        this.uploadedRiconoscimento = true;
                        
                        console.log("UPLOAD RETURN ", JSON.stringify(uploadReturn));
                        this.showLwrToast(
                            this.labels.toastTitleSuccess,
                            AQP_PC_Document_Upload_Success,
                            "success"
                        );
                    }
                });
            }
            
        }*/
        //LDRAGO 20251118 bugFixing START
        if (this.isThirdStep) {
            console.log("in ISTHIRDSTEP pre incremento");
            console.log("phoneValidated: " + this.phoneValidated);

            if (!this.uploadedRiconoscimento) {
                await this.withLoading(async () => {
                    try {
                        const documentLink = await getCartaIdentitaApex();
                        console.log("documentLink: " + JSON.stringify(documentLink));

                        // Nessun documento trovato non mostro toast
                        if (!documentLink) {
                            return;
                        }

                        const cdId = documentLink.ContentDocumentId;
                        const uploadReturn = await this.handleDocUpload(
                            cdId,
                            "1-3" // PLACEHOLDER ADATTARE
                        );

                        if (uploadReturn === "KO") {
                            this.uploadedFiscalCodeDocument = [];
                        } else {
                            this.uploadedRiconoscimento = true;
                        }
                    } catch (error) {
                        const errMsg = error?.body?.message || error?.message || "";

                        // Ingonro "List has no rows..."
                        if (errMsg && errMsg.includes("List has no rows for assignment to SObject")) {
                            return;
                        }

                        throw error;
                    }
                });
            }
        }

        //LDRAGO 20251118 bugFixing END

        if (!this.isFifthStep && !this.isFirstStep) {
            this.isPreviousDisabled = false;
            await this.withLoading(() => this.saveDraft());
        } else if (this.isFifthStep) {
            await this.withLoading(() => this.createTicket());
        }

        // 3) Avanza step e logica post-incremento
        this.currentStep = this.currentStep + 1;
        console.log("current Step post incremento: " + this.currentStep);
        if (this.isSecondStep) {
            await this.getCaseBozza();
        }

        if (this.isThirdStep) {
            this.phoneDisabled = true;
        }

        if (this.isFifthStep) {
            this.fieldInputMap = this.popolateDataRecap();
            console.log("Dati raccolti: ", JSON.stringify(this.fieldInputMap));
        }
    }

    handlePrevious() {
        this.showModalBozze = false;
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

    handleIntestatarioCheck(event) {
        this.presenteAppuntamentoValue = event.detail.value;
    }
    /*
    async handleClickOtp() {
        this.validateStepThree(); //MI SALVO I DATI PER EVITARE CHE SI SBIANCHINO

        const tipoInvio = "isSMS";
        let parametriToSendBE = [];

        const numTelefonoCmp = this.template.querySelector(
            "[data-id='numTelefono']"
        );

        const phoneRegex = /^(\+39)?\s*\d{3}\s*\d{6,7}$/;

        if (numTelefonoCmp) {
            this.numeroTelefono = numTelefonoCmp?.value;
            if (this.checkIsNullField(this.numeroTelefono)) {
                numTelefonoCmp?.setCustomValidity(
                    AQP_PC_Validation_Inserire_Numero_Telefono
                );
                numTelefonoCmp?.reportValidity();
                validationTwoPassed = false;
            } else {
                const validPhone = phoneRegex.test(this.numeroTelefono);

                if (!validPhone) {
                    numTelefonoCmp?.setCustomValidity(
                        AQP_PC_Validation_Inserire_Numero_Telefono_Valido
                    );
                    numTelefonoCmp?.reportValidity();
                    validationTwoPassed = false;
                } else if (!this.phoneValidated) {
                    if (this.phoneDisabled === false) {
                        numTelefonoCmp?.setCustomValidity(
                            AQP_PC_Validation_Verificare_Telefono_OTP
                        );
                        numTelefonoCmp?.reportValidity();
                    } else {
                        this.showLwrToast(
                            this.labels.toastTitleWarning,
                            "Validare il numero di telefono con OTP per procedere",
                            "warning"
                        );
                    }

                    validationTwoPassed = false;
                }
            }
        }

        parametriToSendBE[0] = tipoInvio;
        if (tipoInvio === "isSMS" && this.numeroTelefono) {
            parametriToSendBE[1] = this.numeroTelefono;
        }

        await this.withLoading(async () => {
            const sendOtpResult = await executeSendOTP({
                inputsFromFE: parametriToSendBE
            });

            if (sendOtpResult) {
                const otpMessage = AQP_PC_OTP_Sent_Message;
                this.isOTPPhoneBTNDisabled = true;
                this.phoneDisabled = true;
                this.showLwrToast(this.labels.toastTitleSuccess, otpMessage, "success");
            } else {
                const otpErrorMessage = AQP_PC_OTP_Send_Error;
                this.showLwrToast(this.labels.toastTitleError, otpErrorMessage, "error");
            }
        });
    }*/

    //LDRAGO 20251118 bugFixing START
    async handleClickOtp() {
        this.otpPhoneError = "";
        this.phoneOtpSentMsg = "";
        this.successPhoneMessage = "";

        this.syncStepThreeFields(); //per non dimenticare i valori dei campi eventualmente gia popolati

        const numTelefonoCmp = this.template.querySelector("[data-id='numTelefono']");
        if (!numTelefonoCmp) {
            return;
        }

        this.numeroTelefono = numTelefonoCmp.value || "";
        numTelefonoCmp.setCustomValidity("");

        // 1) campo obbligatorio
        if (this.checkIsNullField(this.numeroTelefono)) {
            numTelefonoCmp.setCustomValidity(AQP_PC_Validation_Inserire_Numero_Telefono);
            numTelefonoCmp.reportValidity();
            return;
        }

        // 2) validità formale
        const isPhoneSyntaxValid = numTelefonoCmp.checkValidity();
        numTelefonoCmp.reportValidity();

        if (!isPhoneSyntaxValid) {
            return;
        }

        //numero formalmente valido --> chiamo apex
        const tipoInvio = "isSMS";
        const parametriToSendBE = [tipoInvio, this.numeroTelefono];

        await this.withLoading(async () => {
            try {
                const sendOtpResult = await executeSendOTP({
                    inputsFromFE: parametriToSendBE
                });

                if (sendOtpResult) {
                    this.isOTPPhoneBTNDisabled = true; // evita spam click
                    this.phoneDisabled = true;
                    this.showPhoneOtpSection = true; //mostra sez otp

                    this.phoneOtpSentMsg = AQP_PC_OTP_Sent_Message;
                    this.otpPhoneError = "";

                    this.showLwrToast(this.labels.toastTitleSuccess, AQP_PC_OTP_Sent_Message, "success");
                } else {
                    this.otpPhoneError = AQP_PC_OTP_Send_Error;
                    this.isOTPPhoneBTNDisabled = false;
                    this.showLwrToast(this.labels.toastTitleError, AQP_PC_OTP_Send_Error, "error");
                }
            } catch (error) {
                console.error("Errore invio OTP:", error);

                const errMsg = (error && (error.body?.message || error.message)) || AQP_PC_OTP_Send_Error;

                this.otpPhoneError = errMsg;

                this.isOTPPhoneBTNDisabled = false;
                this.showLwrToast(this.labels.toastTitleError, AQP_PC_OTP_Send_Error, "error");
            }
        });
    }
    //LDRAGO 20251118 bugFixing END

    syncStepThreeFields() {
        // telefono
        const numTelCmp = this.template.querySelector("[data-id='numTelefono']");
        if (numTelCmp) {
            this.numeroTelefono = numTelCmp.value || "";
        }

        // data appuntamento
        const dateCmp = this.template.querySelector("[data-id='dataAppuntamentoCmp']");
        if (dateCmp) {
            this.dataAppuntamento = dateCmp.value || "";
        }

        // presenza cliente
        const presenzaCmp = this.template.querySelector("[data-id='presenteAppuntamentoInput']");
        if (presenzaCmp) {
            this.presenteAppuntamentoValue = presenzaCmp.value || "";
        }

        // motivazione
        const motivazioneCmp = this.template.querySelector("[data-id='motivazioneInput']");
        if (motivazioneCmp) {
            this.motivazioneValue = motivazioneCmp.value || "";
        }
    }

    async verifyPhoneOtp() {
        const otpInputCmp = this.template.querySelector("[data-id='otpInput']");
        if (otpInputCmp) {
            this.phoneOtp = otpInputCmp?.value;
        }

        if (!this.phoneOtp || this.phoneOtp.length < 5) {
            this.otpPhoneError = AQP_PC_Validation_Inserire_OTP;
            return;
        }

        try {
            const result = await verifyOTP({
                riferimento: this.numeroTelefono,
                otpInserito: this.phoneOtp
            });

            if (result === true) {
                this.successPhoneMessage = AQP_PC_OTP_Verified_Success;
                this.showPhoneOtpSection = false;
                this.phoneOtp = null;
                this.phoneOtpSentMsg = null;
                this.phoneValidated = true;
            } else {
                this.otpPhoneError = AQP_PC_OTP_Invalid_Error;
            }
        } catch (error) {
            this.otpPhoneError = AQP_PC_OTP_Verify_Error;
        }
    }

    reSendPhoneOtp() {
        this.isResend = true;
        this.phoneOtp = null;
        this.handleClickOtp();
    }

    changePhoneNumber(event) {
        this.phoneDisabled = false;
        this.showPhoneOtpSection = true;
        this.numeroTelefono = null;
        this.isOTPPhoneBTNDisabled = false;
        this.phoneValidated = false;
    }

    handleInformativaCheck(event) {
        this.informativaValue = event.detail.checked;
    }

    async handleFooterSelect(event) {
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

            this.showNumCompBonus = !(event.detail.catTariffa === "APD2_C");
            console.log("catTariffa: " + event.detail.catTariffa);
            console.log("showNumCompBonus: " + this.showNumCompBonus);
        }
    }

    handleTipoRichiestaChange(event) {
        this.tipoRichiesta = event.detail.value;
        this.tassonomiaRichiesta = "Verifica - Contatore - " + this.tipoRichiesta;
        console.log("Tassonomia Richiesta: " + this.tassonomiaRichiesta);
    }

    //--------------------CONNECTED CALLBACK--------------------------
    async connectedCallback() {
        this.isLoading = true;
        console.log("label promo: " + this.labels.promo_fatt_online);
        try {
            await this.getBusinessPartnerInfo();
            await this.getContactApex();
            const returnDocument = await this.getCartaIdentitaUtente();
            console.log("CI Utente: " + JSON.stringify(returnDocument));
        } catch (error) {
        } finally {
            this.isLoading = false;
        }
    }

    //-------------------METODI APEX-----------------------------------

    async getContactApex() {
        try {
            const contactInfo = await getUserContact();
            if (contactInfo) {
                if (!this.checkIsNullField(contactInfo.Phone)) {
                    //this.phoneValue = contactInfo.Phone;
                    this.numeroTelefono = contactInfo.Phone;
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
    async createCaseApex(caseJson) {
        return createCase({
            allFieldJson: JSON.stringify(caseJson),
            caseId: this.draftCaseId,
            tassonomiaName: this.tassonomiaRichiesta
        })
            .then((result) => {
                this.draftCaseNumber = result.CaseNumber;
                this.draftCaseId = result.Id;
                this.compilazioneForm = false;
                this.currentStep = 4;

                this.ticketResultMessage = this.labels.ticketCreated + " " + this.draftCaseNumber; // Data Richiesta: 20260409 - 20260409_Revisione Testi MyAQP_09042026.md - Item 12
                this.isTicketSuccess = true;
            })
            .catch((error) => {
                this.isTicketError = true;
                this.ticketResultMessage = this.labels.ticketCreateError;
                this.compilazioneForm = false;
                this.currentStep = 4;
            })
            .finally(() => {
                this.isLoading = false;
            });
    }

    //----------------------------------------------------METODI APEX DRAFT CASE----------------------------------------------------------
    //--------------------------GET ALL DRAFT CASE LIST--------------------------------------------
    async getCaseBozza() {
        getDraftCaseList({ tassonomia: this.tassonomiaRichiesta })
            .then((result) => {
                let tempRecordList = [];
                for (var item of result) {
                    var objtemp = {};
                    objtemp.id = item.Id;
                    objtemp.title = item.CaseNumber;
                    objtemp.shortDesc = this.labels.lastModifiedDateMessage + this.formatDate(item.LastModifiedDate);

                    console.log("item.Account != undefined ?: " + item.Account != undefined);

                    let descriptionInfo =
                        (item.Account != undefined ? item.Account.Name : "") + "  " + (item.AQP_Contract__r != undefined ? item.AQP_Contract__r.AQP_Numero_Contratto__c : "") + "  " + (item.AQP_BillingAccount__r != undefined ? item.AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.Name : "");
                    objtemp.longDesc = descriptionInfo;
                    objtemp.selectedItem = false;
                    tempRecordList.push(objtemp);
                }
                this.draftCaseList = tempRecordList;

                if (this.draftCaseList.length > 0) {
                    this.showModalBozze = true;
                } else {
                    this.showModalBozze = false;
                }
            })
            .catch((error) => {
                console.log("Error: ", error);
            })
            .finally(() => {
                this.isLoading = false;
            });
    }

    //---------------------GET DRAFT CASE INFO APEX -------------------------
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
                    this.numeroTelefono = draftSavedData.TelefonoRichiedente;
                    this.dataAppuntamento = draftSavedData.DataProposta;
                    this.phoneValidated = draftSavedData.TelefonoValidato;
                    this.phoneDisabled = this.phoneValidated;
                    this.presenteAppuntamentoValue = draftSavedData.RichiedentePresente;
                    this.motivazioneValue = draftSavedData.Motivazione;
                    this.uploadedRiconoscimento = draftSavedData.RiconoscimentoAllegato;
                    this.informativaValue = draftSavedData.Informativa;
                }
            }

            return result;
        } catch (error) {
            console.log("getDraftInfo error: ", error);
            throw error;
        }
    }

    //----------------------INSERT DRAFT CASE APEX---------------------------------
    async insertDraftCase(caseJson) {
        return createDraftCase({
            allFieldJson: JSON.stringify(caseJson),
            tassonomiaName: this.tassonomiaRichiesta
        })
            .then((result) => {
                this.draftCaseId = result.Id;
                this.draftCaseNumber = result.CaseNumber;
                this.draftLastModifiedData = result.LastModifiedDate;

                this.showLwrToast(this.labels.toastTitleSuccess, this.labels.toastDraftSuccess, "success");
            })
            .catch((error) => {
                console.log(error.message);
                this.showLwrToast(this.labels.toastTitleError, this.labels.toastDraftError, "error");
            })
            .finally(() => {
                this.isLoading = false;
            });
    }

    //--------------------------------UPDATE DRAFT CASE APEX-------------------------------
    async updateDraftCaseApex(caseJson) {
        return updateDraftCase({
            allFieldJson: JSON.stringify(caseJson),
            caseId: this.draftCaseId
        })
            .then((result) => {
                this.draftCaseNumber = result.CaseNumber;
                this.draftLastModifiedData = result.LastModifiedDate;
                this.showLwrToast(this.labels.toastTitleSuccess, this.labels.toastDraftSuccess, "success");
            })
            .catch((error) => {
                console.log(error);
                this.showLwrToast(this.labels.toastTitleError, error.message, "error");
            })
            .finally(() => {
                this.isLoading = false;
            });
    }

    //-----------------------DELETE SINGLE DRAFT CASE APEX-----------------------
    async deleteDraftCase(draftCaseId) {
        deleteCaseBozza({ caseId: draftCaseId })
            .then((result) => {
                this.showLwrToast(this.labels.toastTitleSuccess, this.labels.toastDraftDelete, "success");

                this.connectedCallback();
            })
            .catch((error) => {
                this.showLwrToast(this.labels.toastTitleWarning, this.labels.toastDraftError, "error");

                this.connectedCallback();
            })
            .finally(() => {
                this.isLoading = false;
            });
    }

    //-----------------------------------UI OPERATIONS HANDLERS-----------------------------
    async createTicket() {
        //VA POPOLATO IL CASEJSON CON I CAMPI CHE SI DEVONO POPOLARE
        this.isLoading = true;
        const contatore = await getContatoreByContract({
            contractId: this.contractId
        });

        let matricola = contatore?.vlocity_cmt__SerialNumber__c;

        //FIX DESCRIZIONE
        const descriptionMap = {
            Matricola: matricola,
            Telefono: this.numeroTelefono,
            "Data proposta": this.dataAppuntamento,
            "Richiedente presente all'\'appuntamento:": this.presenteAppuntamentoValue,
            "Motivazione richiesta": this.motivazioneValue,
            "Accettata informativa": this.informativaValue
        };

        const descriptionValue = this.buildDescriptionByField(descriptionMap);

        const caseJson = {
            Case: {
                //Subject: this.labels.formTitle,
                Subject: "Richiesta verifica Contatore",
                AccountId: this.bpId,
                AQP_Contract__c: this.contractId,
                AQP_BillingAccount__c: this.caId,
                Description: descriptionValue,
                AQP_PC_Input_Parameters__c: JSON.stringify({
                    Bp: this.bpId,
                    CA: this.caId,
                    Contract: this.contractId,
                    Matricola: matricola,
                    TelefonoRichiedente: this.numeroTelefono,
                    TelefonoValidato: this.phoneValidated,
                    DataProposta: this.dataAppuntamento,
                    RichiedentePresente: this.presenteAppuntamentoValue,
                    Motivazione: this.motivazioneValue,
                    Informativa: this.informativaValue,
                    RiconoscimentoAllegato: this.uploadedRiconoscimento
                }),
                Origin: getCaseOrigin()
            }
        };

        await this.createCaseApex(caseJson);
    }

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
                    { label: LABEL_CA_LABEL, value: selectedContract.recordTitle.value },
                    {
                        label: this.labels.recapPhone,
                        value: this.numeroTelefono
                    },
                    {
                        label: this.labels.labelMotivazioneRichiesta,
                        value: this.motivazioneValue
                    },
                    {
                        label: this.labels.recapDataProposta,
                        value: this.dataAppuntamento
                    },
                    {
                        label: this.labels.recapPresenzaRichiedente,
                        value: this.presenteAppuntamentoValue
                    }
                ]
            }
        ];

        return recapData;
    }

    async getBusinessPartnerInfo() {
        this.noRecordFound = false;
        this.isLoading = true;
        getBpList({})
            .then(async (result) => {
                console.log("Result GET BUSINESS PARTNER: ", JSON.stringify(result));
                if (result?.length > 0) {
                    let tempAccountList = [];
                    result.forEach((acc) => {
                        let tempBp = {
                            id: acc.Id,
                            recordTitle: {
                                label: LABEL_BP_CODE,
                                value: acc.AQP_Business_Partner__c
                            },
                            recordSubTitle: {
                                label: LABEL_GENERIC_NAME,
                                value: acc.Name
                            },
                            recordFields: [
                                {
                                    label: LABEL_ADDRESS_OR_REGISTERED,
                                    value: this.checkIsNullField(acc.vlocity_cmt__PremisesId__r?.Name) === true ? LABEL_NO_RESIDENCE_ADDRESS : acc?.vlocity_cmt__PremisesId__r?.Name
                                },
                                {
                                    label: LABEL_CF,
                                    value: acc.AQP_Codice_Fiscale__c
                                },
                                {
                                    label: LABEL_VAT_NUMBER,
                                    value: acc.AQP_Partita_Iva__c
                                }
                            ],
                            showFooter: true,
                            footer: { label: LABEL_SELECT_BP_BUTTON, value: acc.Id }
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
            })
            .catch((error) => {
                console.log("Error: ", error);
                this.noRecordFound = true;
                this.noRecordMessage = this.labels.bpRetrieveError;
                this.showAssociaOtherBp = false;
            })
            .finally(() => {
                this.isLoading = false;
            });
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
    //METODO VALIDAZIONE INPUT
    checkIsNullField(fieldValue) {
        if (fieldValue === null || fieldValue === undefined || fieldValue === "") {
            return true;
        } else {
            return false;
        }
    }

    validateStepOne() {
        let validationOnePassed = true;
        const tipoRichiestaCmp = this.template.querySelector("[data-id='tipoRichiestaCombobox']");

        if (!tipoRichiestaCmp.value) {
            tipoRichiestaCmp.setCustomValidity(AQP_PC_Validation_Select_TipoRichiesta);
            tipoRichiestaCmp.reportValidity();
            validationOnePassed = false;
        } else {
            tipoRichiestaCmp.setCustomValidity("");
            tipoRichiestaCmp.reportValidity();
        }

        return validationOnePassed;
    }

    validateStepTwo() {
        console.log("BP : ", JSON.stringify(this.bpInput));
        console.log("Contract : ", JSON.stringify(this.contractInput));
        if (!this.bpInput || !this.contractInput) {
            this.showLwrToast(this.labels.toastTitleWarning, this.labels.selectBpWarning, "warning");
            return false;
        }
        return true;
    }

    /* validateStepThree() {
        let validationTwoPassed = true;

        const numTelCmp = this.template.querySelector("[data-id='numTelefono']");
        
        this.numeroTelefono = numTelCmp.value;
        
        console.log('numeroTelefono: ', this.numeroTelefono);
        console.log('numeroTelefono validity: ', JSON.stringify(numTelCmp.reportValidity()));
        // value è un oggetto con { street, city, country, postalCode, province }


        // controllo che tutti i campi richiesti siano compilati
        if (!numTelCmp.value) {
            //numTelCmp.setCustomValidity("Inserire il numero di componenti");          
            numTelCmp.reportValidity();
            validationTwoPassed = false;
        } else {
            numTelCmp.setCustomValidity(""); // reset error
            numTelCmp.reportValidity();
        }

        const dateCmp = this.template.querySelector("[data-id='dataAppuntamentoCmp']");
        this.dataAppuntamento = dateCmp.value;

        const today = new Date(this.todayISO);
        const max10 = new Date(this.max10ISO);
        const chosen = this.dataAppuntamento ? new Date(this.dataAppuntamento) : null;

        if (!chosen) {
            dateCmp.setCustomValidity(AQP_PC_Validation_Inserire_Data_Appuntamento);
            dateCmp.reportValidity();
            validationTwoPassed = false;
        } else if (chosen < today || chosen > max10) {
            dateCmp.setCustomValidity(AQP_PC_Validation_Data_10gg);
            dateCmp.reportValidity();
            validationTwoPassed = false;
        } else {
            dateCmp.setCustomValidity("");
            dateCmp.reportValidity();
        }

        const presenzaCmp = this.template.querySelector("[data-id='presenteAppuntamentoInput']");
        this.presenteAppuntamentoValue = presenzaCmp?.value;

        if (!this.presenteAppuntamentoValue) {
            presenzaCmp.setCustomValidity(
                "Indicare se il richiedente sarà presente all'appuntamento"
            );
            presenzaCmp.reportValidity();
            validationTwoPassed = false;
        } else {
            presenzaCmp.setCustomValidity("");
            presenzaCmp.reportValidity();
        }

        const motivazioneCmp = this.template.querySelector("[data-id='motivazioneInput']");
        this.motivazioneValue = motivazioneCmp.value;
        const isMotivazioneValid = motivazioneCmp.reportValidity();
        if (!isMotivazioneValid) {
            validationTwoPassed = false;
        }

        return validationTwoPassed;
    }*/

    //LDRAGO 20251118 bugFixing START
    validateStepThree() {
        let validationTwoPassed = true;

        /* ---------------------- TELEFONO ---------------------- */
        const numTelCmp = this.template.querySelector("[data-id='numTelefono']");
        this.numeroTelefono = numTelCmp?.value;

        // 1) reset di errori precedenti
        numTelCmp.setCustomValidity("");

        // 2) controlli standard
        const isPhoneSyntaxValid = numTelCmp.checkValidity();
        numTelCmp.reportValidity();

        if (!isPhoneSyntaxValid) {
            validationTwoPassed = false;
        } else if (!this.phoneValidated) {
            // numero valido, ma NON validato via OTP
            numTelCmp.setCustomValidity(AQP_PC_Validation_Verificare_Telefono_OTP);
            numTelCmp.reportValidity();
            validationTwoPassed = false;
        }
        /* ---------------------- DATA APPUNTAMENTO ---------------------- */
        const dateCmp = this.template.querySelector("[data-id='dataAppuntamentoCmp']");
        this.dataAppuntamento = dateCmp.value;

        const today = new Date(this.todayISO);
        const max10 = new Date(this.max10ISO);
        const chosen = this.dataAppuntamento ? new Date(this.dataAppuntamento) : null;

        if (!chosen) {
            dateCmp.setCustomValidity(AQP_PC_Validation_Inserire_Data_Appuntamento);
            dateCmp.reportValidity();
            validationTwoPassed = false;
        } else if (chosen < today || chosen > max10) {
            dateCmp.setCustomValidity(AQP_PC_Validation_Data_10gg);
            dateCmp.reportValidity();
            validationTwoPassed = false;
        } else {
            dateCmp.setCustomValidity("");
            dateCmp.reportValidity();
        }

        /* ---------------------- PRESENZA CLIENTE ---------------------- */
        const presenzaCmp = this.template.querySelector("[data-id='presenteAppuntamentoInput']");
        this.presenteAppuntamentoValue = presenzaCmp?.value;

        if (!this.presenteAppuntamentoValue) {
            presenzaCmp.setCustomValidity(this.labels.validationPresenzaRequired); //LDRAGOLABELMISSED
            presenzaCmp.reportValidity();
            validationTwoPassed = false;
        } else {
            presenzaCmp.setCustomValidity("");
            presenzaCmp.reportValidity();
        }

        /* ---------------------- MOTIVAZIONE DELLA RICHIESTA ---------------------- */
        const motivazioneCmp = this.template.querySelector("[data-id='motivazioneInput']");
        this.motivazioneValue = motivazioneCmp.value;

        if (!this.motivazioneValue) {
            motivazioneCmp.setCustomValidity(this.labels.validationMotivazioneRequired); //LDRAGOLABELMISSED
            motivazioneCmp.reportValidity();
            validationTwoPassed = false;
        } else {
            motivazioneCmp.setCustomValidity("");
            motivazioneCmp.reportValidity();
        }

        return validationTwoPassed;
    }
    //LDRAGO 20251118 bugFixing END

    validateStepFour() {
        let validationFourPassed = true;
        this.showMissingCartaIdentitaDocument = false;

        if (this.uploadedCartaIdentitaDocument.length === 0) {
            this.showMissingCartaIdentitaDocument = true;
            validationThreePassed = false;
        }

        if (!this.informativaValue) {
            validationFourPassed = false;
        }

        return validationFourPassed;
    }

    resetValidations() {
        //Reset Validazioni
        this.template.querySelectorAll("lightning-input, lightning-textarea, lightning-combobox").forEach((inp) => {
            inp.setCustomValidity("");
            inp.reportValidity();
        });
    }

    getFormDataByStep() {
        let validationPassed = true;
        this.resetValidations();

        if (this.isFirstStep === true) {
            validationPassed = this.validateStepOne();
        } else if (this.isSecondStep === true) {
            validationPassed = this.validateStepTwo(); //ADATTARE
        } else if (this.isThirdStep) {
            validationPassed = this.validateStepThree();
        } else if (this.isFourthStep) {
            validationPassed = this.validateStepFour();
        }
        return validationPassed;
    }

    //------------------DRAFT OPERATION HANDLERS------------------//
    async saveDraft() {
        this.getFormDataByStep();
        this.isLoading = true;
        const contatore = await getContatoreByContract({
            contractId: this.contractId
        });

        let matricola = contatore?.vlocity_cmt__SerialNumber__c;

        //FIX DESCRIZIONE
        const descriptionMap = {
            Matricola: matricola,
            Telefono: this.numeroTelefono,
            "Data proposta": this.dataAppuntamento,
            "Richiedente presente all'\'appuntamento:": this.presenteAppuntamentoValue,
            "Motivazione richiesta": this.motivazioneValue,
            "Accettata informativa": this.informativaValue
        };

        const descriptionValue = this.buildDescriptionByField(descriptionMap);

        const caseJson = {
            Case: {
                //Subject: this.labels.formTitle,
                Subject: "Richiesta verifica Contatore",
                AccountId: this.bpId,
                AQP_Contract__c: this.contractId,
                AQP_BillingAccount__c: this.caId,
                Description: descriptionValue,
                AQP_PC_Input_Parameters__c: JSON.stringify({
                    Bp: this.bpId,
                    CA: this.caId,
                    Contract: this.contractId,
                    Matricola: matricola,
                    TelefonoRichiedente: this.numeroTelefono,
                    DataProposta: this.dataAppuntamento,
                    RichiedentePresente: this.presenteAppuntamentoValue,
                    Motivazione: this.motivazioneValue,
                    Informativa: this.informativaValue,
                    RiconoscimentoAllegato: this.uploadedRiconoscimento,
                    TelefonoValidato: this.phoneValidated
                }),
                Origin: getCaseOrigin()
            }
        };

        if (this.draftCaseId === null || this.draftCaseId === undefined) {
            await this.insertDraftCase(caseJson);
        } else {
            await this.updateDraftCaseApex(caseJson);
        }
    }

    async handleBozzaSelect(event) {
        if (event.detail !== null && event.detail !== undefined) {
            this.draftCaseId = event.detail;

            let draftfieldList = [
                "CaseNumber",
                "LastModifiedDate",
                "AQP_PC_Input_Parameters__c" //AGGIUNGERE CAMPO EMAIL
            ];

            await this.getDraftInfo(draftfieldList, this.draftCaseId);
        } else {
            this.showLwrToast(this.labels.toastTitleWarning, this.labels.toastDraftSelect, "info");
        }
    }

    async handleBozzaDelete(event) {
        if (event.detail != null && event.detail != undefined) {
            this.showModalBozze = false;
            this.isLoading = true;
            await this.deleteDraftCase(event.detail);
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
            this.showLwrToast(this.labels.toastTitleError, (error && (error.body?.message || error.message)) || this.labels.genericError, "error");
            // consumiamo l'errore per evitare unhandledrejection
            return undefined;
        } finally {
            this.isLoading = false;
        }
    }

    async handleUploadPhotos(event) {
        const successFiles = [];
        const failedFiles = [];

        const files = event.detail.files || [];
        if (files.length === 0) return;

        const tipologiaDocumento = "3-12";

        await this.withLoading(async () => {
            for (const singlefile of files) {
                try {
                    const uploadReturn = await this.handleDocUpload(singlefile.documentId, tipologiaDocumento);
                    if (uploadReturn === "KO") {
                        failedFiles.push(singlefile);
                    } else {
                        successFiles.push(singlefile);
                        this.disableUpload = true;
                    }
                } catch (e) {
                    failedFiles.push(singlefile);
                }
            }
            console.log("Success:", JSON.stringify(successFiles));
            this.uploadedPhotoDocument = [...successFiles, ...this.uploadedPhotoDocument];
            console.log("Failed:", JSON.stringify(failedFiles));
        });
    }

    handleDownloadDocument(event) {
        const docId = event.currentTarget.dataset.documentId;
        console.log("CLICK", docId);
        const documentUrlDownload = basePath + "/sfc/servlet.shepherd/document/download/" + docId;
        window.open(documentUrlDownload, "_blank");
    }

    disableUpload = false;
    async deleteDocument(fileRecordId) {
        try {
            const result = await deleteFile({
                recordId: fileRecordId,
                caseId: this.draftCaseId
            }); // Boolean da Apex
            this.showLwrToast(this.labels.toastTitleSuccess, this.labels.successFileRemoved, "success");
            this.disableUpload = false;
            return result === true;
        } catch (error) {
            console.log("deleteDocument ERROR : ", JSON.stringify(error));
            this.showLwrToast(this.labels.toastTitleError, this.labels.errorFileRemove, "error");
            throw error;
        }
    }

    async handleDeleteFiscalCode(event) {
        const id = event.currentTarget?.dataset?.id;
        if (!id) return;
        await this.withLoading(async () => {
            const ok = await this.deleteDocument(id);
            if (ok) this.uploadedPhotoDocument = [];
        });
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

    async handleDocUpload(cDocumentId, tipologiaDocumento) {
        const upReturn = await handleUpload({
            contentDocumentId: cDocumentId,
            caseId: this.draftCaseId,
            documentType: tipologiaDocumento
        });

        return upReturn;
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

        // Usa l'italiano e specifica formato
        const formatted = date.toLocaleString("it-IT", {
            day: "2-digit",
            month: "2-digit",
            year: "numeric",
            hour: "2-digit",
            minute: "2-digit"
        });

        return formatted;
    }
    showLwrToast() {
        showCentralizedToast(this, ...arguments);
        return;
    }

    //----------------------------------------NAVIGATION---------------------------
    handleNavigation(caseRecordId) {
        console.log("Navigo verso record: ", caseRecordId);
        this[NavigationMixin.Navigate]({
            type: "standard__recordPage",
            attributes: {
                recordId: caseRecordId,
                objectApiName: "Case", // es. 'Case'
                actionName: "view"
            }
        });
    }

    goToAssociaBP(event) {
        this[NavigationMixin.Navigate]({
            type: "comm__namedPage",
            attributes: {
                name: "AQP_Associazione_BP__c"
            }
        });
    }

    generateBollettaMailLink() {
        return this[NavigationMixin.GenerateUrl]({
            type: "comm__namedPage",
            attributes: {
                name: "AQP_Bolletta_Mail__c"
            }
        });
    }

    goToRecordDetail(event) {
        this.handleNavigation(this.draftCaseId);
    }

    goToHome(event) {
        this[NavigationMixin.Navigate]({
            type: "standard__webPage",
            attributes: {
                url: "/"
            }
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
}