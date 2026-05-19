import { LightningElement, api } from "lwc";
import getBpList from "@salesforce/apex/AQP_PC_ProcessiController.getCustomerBpList";
import getContractList from "@salesforce/apex/AQP_PC_ProcessiController.getCustomerContractList";
import createCase from "@salesforce/apex/AQP_PC_ProcessiController.createCaseInnovazione";
import createDraftCase from "@salesforce/apex/AQP_PC_ProcessiController.createCaseBozza";
import updateDraftCase from "@salesforce/apex/AQP_PC_ProcessiController.updateCaseBozza";
import getDraftCaseList from "@salesforce/apex/AQP_PC_ProcessiController.getCaseBozza";
import getBozzaInfo from "@salesforce/apex/AQP_PC_ProcessiController.getCaseInfo";
import deleteCaseBozza from "@salesforce/apex/AQP_PC_ProcessiController.deleteDraft";
import deleteFile from "@salesforce/apex/AQP_PC_ProcessiController.deleteUploadedFile";
import handleUpload from "@salesforce/apex/AQP_PC_ProcessiController.restrictFileUpload";
import getCartaIdentitaApex from "@salesforce/apex/AQP_PC_ProcessiController.getDocumentoRiconoscimento";
import getAttachedFilesApex from "@salesforce/apex/AQP_PC_ProcessiController.getAttachedDocumentByChecklist";
import getDettagliRecap from "@salesforce/apex/AQP_PC_UlterioriDettagli_Utility.getDettagliRecap";
import invokeSapDomiciliazione from "@salesforce/apex/AQP_PC_ProcessiController.invokeDomiciliazione";
import getUserContact from "@salesforce/apex/AQP_PC_ProcessiController.getUserMainContact";
import changeTassonomiaApex from "@salesforce/apex/AQP_PC_ProcessiController.changeTassonomiaCaseBozza";
//CLASSI APEX RECUPERO LETTURA
import getLetture from "@salesforce/apex/AQP_TL_GetLetture.callGetLetture";
import getContractInformation from "@salesforce/apex/AQP_RecuperoLetturaRestWS.getContractInfo";
import updateCaseLettura from "@salesforce/apex/AQP_RecuperoLetturaRestWS.updateCaseLettura";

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
import LABEL_DOCUMENTO_IDENTITA from "@salesforce/label/c.AQP_PC_Carta_Identita";
import LABEL_CLICK_HERE_BUTTON from "@salesforce/label/c.AQP_PC_Click_Here";
import LABEL_DOCUMENTO_IDENTITA_CARICATO from "@salesforce/label/c.AQP_PC_Documento_Identita";
import LABEL_DOCUMENTO_OBBLIGATORIO from "@salesforce/label/c.AQP_PC_Documento_Obbligatorio";
import LABEL_DOCUMENTO_CARICATO from "@salesforce/label/c.AQP_PC_Documento_Uploaded";
import LABEL_PROCESS_TITLE from "@salesforce/label/c.AQP_PC_Variazione_Dati_Anagrafici_Title";
import LABEL_BUTTON_ASSOCIA_BP from "@salesforce/label/c.AQP_PC_Button_Associa_BP";
import LABEL_ALT_DELETE from "@salesforce/label/c.AQP_PC_Alt_Delete";
import LABEL_UPLOAD_ID_DOC from "@salesforce/label/c.AQP_PC_Label_Upload_Id_Doc";
import LABEL_STEP1_TITLE from "@salesforce/label/c.AQP_PC_Dom_Step1_Title";
import LABEL_STEP_UPLOAD_DOCS from "@salesforce/label/c.AQP_PC_Quietanza_Step_UploadDocs";
import LABEL_STEP_SUMMARY from "@salesforce/label/c.AQP_PC_Dom_Step4_Title";
import LABEL_NO_BP_FOUND from "@salesforce/label/c.AQP_PC_BollWeb_Message_No_BP_Trovato";
import LABEL_STEP_SELECT_CONTRACT from "@salesforce/label/c.AQP_PC_Dom_Step_Select_Contract";
import LABEL_TAXONOMY from "@salesforce/label/c.AQP_PC_Label_Tassonomia";
import LABEL_BP from "@salesforce/label/c.AQP_PC_Label_BP";
import LABEL_CA from "@salesforce/label/c.AQP_PC_CA_Label";
import LABEL_METER_READING from "@salesforce/label/c.AQP_PC_AutoLettura_Label_Lettura";
import LABEL_PLANT_LOCATION_TITLE from "@salesforce/label/c.AQP_PC_Plant_Location_Title";
import LABEL_ADDRESS from "@salesforce/label/c.AQP_PC_Label_Indirizzo";
import LABEL_CAP from "@salesforce/label/c.AQP_PC_Label_CAP";
import LABEL_APPOINTMENT_SUMMARY from "@salesforce/label/c.AQP_PC_Appointment_Summary";
import LABEL_APPOINTMENT_DATE from "@salesforce/label/c.AQP_PC_Label_Data_Appuntamento";
import LABEL_NAME from "@salesforce/label/c.AQP_PC_Generic_Name";
import LABEL_SELECT_BP from "@salesforce/label/c.AQP_PC_BPSelector";
import LABEL_CONTRACT from "@salesforce/label/c.AQP_PC_Label_Contract";
import LABEL_CONTRACT_START_DATE from "@salesforce/label/c.AQP_PC_EstrattoConto_Start_Date";
import LABEL_SELECT_CONTRACT from "@salesforce/label/c.AQP_PC_Label_Select_Contract";
import LABEL_UPLOAD_REQUIRED_DOCS from "@salesforce/label/c.AQP_PC_Upload_all_required_documents_validation";
import LABEL_BP_CODE from "@salesforce/label/c.AQP_PC_Label_CodiceBP";
import LABEL_ADDRESS_OFFICE from "@salesforce/label/c.AQP_PC_Label_IndirizzoResidenzaSedeLegale";
import LABEL_TAX_CODE from "@salesforce/label/c.AQP_PC_Label_CodiceFiscale";
import LABEL_VAT_NUMBER from "@salesforce/label/c.AQP_PC_Label_PartitaIVA";
import LABEL_DOC_UPLOAD_SUCCESS from "@salesforce/label/c.AQP_PC_Rateizzazione_Doc_Uploaded_Success";
import LABEL_DOC_REMOVED_SUCCESS from "@salesforce/label/c.AQP_PC_documentRemovedSuccess";
import LABEL_DOC_REMOVED_ERROR from "@salesforce/label/c.AQP_PC_documentRemovedError";
import LABEL_READING_DATE from "@salesforce/label/c.AQP_PC_Voltura_Recap_DataLettura";
import LABEL_OP_SELECT from "@salesforce/label/c.AQP_PC_Innovazione_Label_SelectOperation";
import LABEL_RETRY_LAST_READING from "@salesforce/label/c.AQP_PC_Innovazione_Button_RetryLastReading";
import LABEL_PROCESS_INNOVATION_TITLE from "@salesforce/label/c.AQP_PC_Innovazione_Process_Title";
import LABEL_STEP2_TITLE from "@salesforce/label/c.AQP_PC_Innovazione_Step2_Title";
import LABEL_STEP3_TITLE from "@salesforce/label/c.AQP_PC_Innovazione_Step3_Title";
import LABEL_STEP4_READING_TITLE from "@salesforce/label/c.AQP_PC_Innovazione_Step4_Reading_Title";
import LABEL_STEP5_LOCATE_PLANT_TITLE from "@salesforce/label/c.AQP_PC_Innovazione_Step5_LocatePlant_Title";
import LABEL_STEP6_BOOK_APPOINTMENT_DATE_TITLE from "@salesforce/label/c.AQP_PC_Innovazione_Step6_BookAppointmentDate_Title";
import LABEL_STEP6_BOOK_APPOINTMENT_TITLE from "@salesforce/label/c.AQP_PC_Innovazione_Step6_BookAppointment_Title";
import LABEL_STEP_INSERT_PLANT_LOCATION_TITLE from "@salesforce/label/c.AQP_PC_Innovazione_Step_InsertPlantLocation_Title";
import LABEL_FORM_WITH_QUOTE_TITLE from "@salesforce/label/c.AQP_PC_Innovazione_Form_WithQuote_Title";
import LABEL_FORM_WITHOUT_QUOTE_TITLE from "@salesforce/label/c.AQP_PC_Innovazione_Form_WithoutQuote_Title";
import LABEL_OPTION_MODULI_CHANGE from "@salesforce/label/c.AQP_PC_Innovazione_Option_ModuliChange";
import LABEL_OPTION_SUPPLY_USE_CHANGE from "@salesforce/label/c.AQP_PC_Innovazione_Option_SupplyUseChange";
import LABEL_OPTION_SEWER_CONNECTION_ACTIVATION from "@salesforce/label/c.AQP_PC_Innovazione_Option_SewerConnectionActivation";
import LABEL_VARIATION_NEW_MODULI from "@salesforce/label/c.AQP_PC_Innovazione_Variation_NewModuli";
import LABEL_VARIATION_NEW_SUPPLY_USE from "@salesforce/label/c.AQP_PC_Innovazione_Variation_NewSupplyUse";
import LABEL_DOC_VISURA_CAMERALE from "@salesforce/label/c.AQP_PC_Innovazione_Document_VisuraCamerale";
import LABEL_TYPE_INNOVATION from "@salesforce/label/c.AQP_PC_Innovazione_Label_TypeInnovation";
import LABEL_LAST_READING_DATE from "@salesforce/label/c.AQP_PC_Innovazione_Label_LastReadingDate";
import LABEL_CITY from "@salesforce/label/c.AQP_PC_Innovazione_Label_City";
import LABEL_APPOINTMENT_TIME_SLOT from "@salesforce/label/c.AQP_PC_Innovazione_Label_AppointmentTimeSlot";
import LABEL_APPOINTMENT_UNAVAILABLE from "@salesforce/label/c.AQP_PC_Innovazione_Message_AppointmentUnavailable";
import LABEL_LAST_READING_RECOVERY_ERROR from "@salesforce/label/c.AQP_PC_Innovazione_Message_LastReadingRecoveryError";
import LABEL_ERROR_ADDRESS_FIELDS_REQUIRED_SUFFIX from "@salesforce/label/c.AQP_PC_Innovazione_Error_AddressFieldsRequired_Suffix";
import LABEL_ERROR_APPOINTMENT_SLOT_REQUIRED_SUFFIX from "@salesforce/label/c.AQP_PC_Innovazione_Error_AppointmentSlotRequired_Suffix";
import LABEL_ERROR_APPOINTMENT_GENERIC_SUFFIX from "@salesforce/label/c.AQP_PC_Innovazione_Error_AppointmentGeneric_Suffix";
import LABEL_UPLOAD_MAX_SIZE_ERROR from "@salesforce/label/c.AQP_PC_Innovazione_Error_UploadMaxSize";
import LABEL_METER_READING_UNAVAILABLE from "@salesforce/label/c.AQP_PC_Innovazione_Message_MeterReadingUnavailable";
import LABEL_DATA_RECOVERY_UNAVAILABLE from "@salesforce/label/c.AQP_PC_Innovazione_Message_DataRecoveryUnavailable";
import LABEL_METER_READING_SUCCESS from "@salesforce/label/c.AQP_PC_Innovazione_Message_MeterReadingSuccess";
import LABEL_RECAP_RECOVERY_ERROR from "@salesforce/label/c.AQP_PC_Innovazione_Message_RecapRecoveryError";
import LABEL_DOC_TYPE_NOT_CONFIGURED from "@salesforce/label/c.AQP_PC_Innovazione_Error_DocumentTypeNotConfigured";
import LABEL_SECTION_READING_RECOVERY from "@salesforce/label/c.AQP_PC_Innovazione_Section_ReadingRecovery";
import LABEL_LAST_READING from "@salesforce/label/c.AQP_PC_Innovazione_Label_LastReading";
import LABEL_SEPTIC_TANK from "@salesforce/label/c.AQP_PC_Certification_of_septic_tank_suitability";
import LABEL_CHAMBER_OF_COMMERCE from "@salesforce/label/c.AQP_PC_Chamber_of_Commerce_Registration_Company_Extract";
import LABEL_PROPERTY_DEED from "@salesforce/label/c.AQP_PC_Property_deed_or_lease_agreement";
import LABEL_CATASTRAL_DATA from "@salesforce/label/c.AQP_PC_Cadastral_Identification_Data_of_the_Property";
import LABEL_AUA from "@salesforce/label/c.AQP_PC_Single_Environmental_Authorization_AUA";
import LABEL_BUILD_PERMIT from "@salesforce/label/c.AQP_PC_Building_permit";
import LABEL_MINUTES from "@salesforce/label/c.AQP_PC_Minutes_of_Administrator_Appointment";

export default class AQP_PC_Innovazione extends NavigationMixin(LightningElement) {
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
        documentoIdentitaMancante: LABEL_DOCUMENTO_IDENTITA_MANCANTE,
        clickHereButton: LABEL_CLICK_HERE_BUTTON,
        documentoIdentitaCaricato: LABEL_DOCUMENTO_IDENTITA_CARICATO,
        documentoObbligatorio: LABEL_DOCUMENTO_OBBLIGATORIO,
        cartaIdentita: LABEL_DOCUMENTO_IDENTITA,
        cartaIdentita: LABEL_DOCUMENTO_IDENTITA,
        documentoCaricato: LABEL_DOCUMENTO_CARICATO,
        processTitle: LABEL_PROCESS_TITLE,
        associaBusinessPartner: LABEL_BUTTON_ASSOCIA_BP,
        altDelete: LABEL_ALT_DELETE,
        uploadIdDocument: LABEL_UPLOAD_ID_DOC,
        domStep1Title: LABEL_STEP1_TITLE,
        stepUploadDocs: LABEL_STEP_UPLOAD_DOCS,
        stepSummary: LABEL_STEP_SUMMARY,
        noBpFound: LABEL_NO_BP_FOUND,
        stepSelectContract: LABEL_STEP_SELECT_CONTRACT,
        labelTaxonomy: LABEL_TAXONOMY,
        labelBp: LABEL_BP,
        labelCa: LABEL_CA,
        meterReading: LABEL_METER_READING,
        plantLocation: LABEL_PLANT_LOCATION_TITLE,
        address: LABEL_ADDRESS,
        cap: LABEL_CAP,
        appointmentSummary: LABEL_APPOINTMENT_SUMMARY,
        appointmentDate: LABEL_APPOINTMENT_DATE,
        genericName: LABEL_NAME,
        selectBp: LABEL_SELECT_BP,
        contract: LABEL_CONTRACT,
        contractStartDate: LABEL_CONTRACT_START_DATE,
        selectContract: LABEL_SELECT_CONTRACT,
        uploadRequiredDocs: LABEL_UPLOAD_REQUIRED_DOCS,
        bpCode: LABEL_BP_CODE,
        addressOffice: LABEL_ADDRESS_OFFICE,
        taxCode: LABEL_TAX_CODE,
        vatNumber: LABEL_VAT_NUMBER,
        documentUploadSuccess: LABEL_DOC_UPLOAD_SUCCESS,
        documentRemovedSuccess: LABEL_DOC_REMOVED_SUCCESS,
        documentRemovedError: LABEL_DOC_REMOVED_ERROR,
        readingDate: LABEL_READING_DATE,
        sectionReadingRecovery: LABEL_SECTION_READING_RECOVERY,
        lastReading: LABEL_LAST_READING,
        selectOperationLabel: LABEL_OP_SELECT,
        retryLastReading: LABEL_RETRY_LAST_READING,
        innovationProcessTitle: LABEL_PROCESS_INNOVATION_TITLE,
        step2Title: LABEL_STEP2_TITLE,
        step3Title: LABEL_STEP3_TITLE,
        step4ReadingTitle: LABEL_STEP4_READING_TITLE,
        step5LocatePlantTitle: LABEL_STEP5_LOCATE_PLANT_TITLE,
        step6BookAppointmentDateTitle: LABEL_STEP6_BOOK_APPOINTMENT_DATE_TITLE,
        step6BookAppointmentTitle: LABEL_STEP6_BOOK_APPOINTMENT_TITLE,
        stepInsertPlantLocationTitle: LABEL_STEP_INSERT_PLANT_LOCATION_TITLE,
        formWithQuoteTitle: LABEL_FORM_WITH_QUOTE_TITLE,
        formWithoutQuoteTitle: LABEL_FORM_WITHOUT_QUOTE_TITLE,
        optionModuliChange: LABEL_OPTION_MODULI_CHANGE,
        optionSupplyUseChange: LABEL_OPTION_SUPPLY_USE_CHANGE,
        optionSewerConnectionActivation: LABEL_OPTION_SEWER_CONNECTION_ACTIVATION,
        variationNewModuli: LABEL_VARIATION_NEW_MODULI,
        variationNewSupplyUse: LABEL_VARIATION_NEW_SUPPLY_USE,
        documentVisuraCamerale: LABEL_DOC_VISURA_CAMERALE,
        typeInnovation: LABEL_TYPE_INNOVATION,
        lastReadingDate: LABEL_LAST_READING_DATE,
        city: LABEL_CITY,
        appointmentTimeSlot: LABEL_APPOINTMENT_TIME_SLOT,
        appointmentUnavailable: LABEL_APPOINTMENT_UNAVAILABLE,
        lastReadingRecoveryError: LABEL_LAST_READING_RECOVERY_ERROR,
        errorAddressFieldsRequiredSuffix: LABEL_ERROR_ADDRESS_FIELDS_REQUIRED_SUFFIX,
        errorAppointmentSlotRequiredSuffix: LABEL_ERROR_APPOINTMENT_SLOT_REQUIRED_SUFFIX,
        errorAppointmentGenericSuffix: LABEL_ERROR_APPOINTMENT_GENERIC_SUFFIX,
        uploadMaxSizeError: LABEL_UPLOAD_MAX_SIZE_ERROR,
        meterReadingUnavailable: LABEL_METER_READING_UNAVAILABLE,
        dataRecoveryUnavailable: LABEL_DATA_RECOVERY_UNAVAILABLE,
        meterReadingSuccess: LABEL_METER_READING_SUCCESS,
        recapRecoveryError: LABEL_RECAP_RECOVERY_ERROR,
        documentTypeNotConfigured: LABEL_DOC_TYPE_NOT_CONFIGURED,
        septicTank: LABEL_SEPTIC_TANK,
        chamberOfCommerce: LABEL_CHAMBER_OF_COMMERCE,
        minutes: LABEL_MINUTES,
        propertyDeed: LABEL_PROPERTY_DEED,
        catastralData: LABEL_CATASTRAL_DATA,
        aua: LABEL_AUA,
        buildPermit: LABEL_BUILD_PERMIT
    };

    //TITOLI E LABEL
    formTitle = this.labels.innovationProcessTitle;
    pathStepOneLabel = this.labels.domStep1Title;
    pathStepTwoLabel = this.labels.step2Title;
    pathStepThreeLabel = this.labels.step3Title;
    pathStepFourLabel = this.labels.step4ReadingTitle;
    pathStepFifthLabel = this.labels.stepUploadDocs;
    pathStepSixthLabel = this.labels.stepSummary;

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
    tassonomiaRichiesta = "Contrattualistica - Innovazione - Senza preventivo";
    bpInput;
    bpId;
    contractInput;
    contractId;
    caId;
    isBicDisabled = true;
    isBancaDisabled = false;
    isIbanDisabled = false;
    ibanDomiciliatoValue = false;
    ubiObject = {};
    ubicazioneMapObject = {};
    objAppuntamento;

    bpSObjectList = [];
    contractSObjectList = [];

    //INPUT PROCESSO
    ibanValue;
    bicValue;

    currentUserId = USER_ID;
    confermaInput;
    fieldInputMap = [];
    uploadedCartaIdentitaDocument = [];

    // GESTIONE BP E CONTRATTO
    noRecordFound = false;
    noRecordMessage = this.labels.noBpFound;
    showAssociaOtherBp = false;
    associaBp = false;
    reselectBp = false;
    showAssociaBpModal = false;
    cartaIdentitaKey = "DOC_1_3";

    //INNOVAZIONE
    isSenzaPreventivo = true;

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
        return this.selectionMode === "bp";
    }

    get isContractSelectionMode() {
        return this.selectionMode === "contract";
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
    get isSixthStep() {
        return this.currentStep === 6;
    }
    get isSeventhStep() {
        return this.currentStep === 7;
    }
    get isLastStep() {
        return this.currentStep === this.lastStep;
    }

    get isCreateCaseStep() {
        return this.isSenzaPreventivo ? this.isSixthStep : this.isSeventhStep;
    }

    get stepTitle() {
        if (this.isFirstStep) return this.labels.stepSelectContract;
        if (this.isSecondStep) return this.labels.step2Title;
        if (this.isThirdStep) return this.labels.step3Title;

        //SENZA PREVENTIVO
        if (this.isFourthStep && this.isSenzaPreventivo) return this.labels.step4ReadingTitle;
        if (this.isFifthStep && this.isSenzaPreventivo) return this.labels.stepUploadDocs;
        if (this.isSixthStep && this.isSenzaPreventivo) return this.labels.stepSummary;

        //CON PREVENTIVO
        if (this.isFourthStep && !this.isSenzaPreventivo) return this.labels.stepUploadDocs;
        if (this.isFifthStep && !this.isSenzaPreventivo) return this.labels.step5LocatePlantTitle;
        if (this.isSixthStep && !this.isSenzaPreventivo) return this.labels.step6BookAppointmentDateTitle;
        if (this.isSeventhStep && !this.isSenzaPreventivo) return this.labels.stepSummary;

        return "";
    }

    get optionsOperazione() {
        return [
            {
                label: this.labels.optionModuliChange,
                value: "Moduli"
            },
            // { label: this.labels.optionSupplyUseChange, value: "Fornitura" }, Commentato per unire Moduli e Fornitura in un'unica opzione come da ultimo aggiornamento del processo
            {
                label: this.labels.optionSewerConnectionActivation,
                value: "Contratto"
            }
        ];
    }

    variazioneRichiestaValue = "NuovoNumeroModuli";
    get optionsVariazione() {
        return [
            {
                label: this.labels.variationNewModuli,
                value: "NuovoNumeroModuli"
            },
            { label: this.labels.variationNewSupplyUse, value: "NuovoUsoFornitura" }
        ];
    }

    fileUploadConfigs = [
        {
            label: this.labels.documentVisuraCamerale,
            name: "visuraCamerale",
            dataId: "visuraCameraleInput",
            uploadHandler: this.handleUpload.bind(this, "visuraCamerale"),
            code: "DOC_8_14",
            uploadedList: [],
            showError: false
        },
        {
            label: this.labels.propertyDeed,
            name: "titoloDiProprieta",
            dataId: "titoloDiProprietaInput",
            uploadHandler: this.handleUpload.bind(this, "titoloDiProprieta"),
            code: "DOC_3_1",
            uploadedList: [],
            showError: false
        },
        {
            label: this.labels.catastralData,
            name: "datiCatastali",
            dataId: "datiCatastaliInput",
            uploadHandler: this.handleUpload.bind(this, "datiCatastali"),
            code: "DOC_4_14",
            uploadedList: [],
            showError: false
        },
        {
            label: this.labels.buildPermit,
            name: "concessEdilizia",
            dataId: "concessEdiliziaInput",
            uploadHandler: this.handleUpload.bind(this, "concessEdilizia"),
            code: "DOC_6_7",
            uploadedList: [],
            showError: false
        }
    ];

    // Data Richiesta: 20260402 - 20260402_Dettaglio_ISSUE_02042026.md - Item 23
    get sortedFileUploadConfigs() {
        return [...this.fileUploadConfigs]
            .map((conf) => ({
                ...conf,
                sortPriority: conf.uploadedList?.length ? 0 : conf.requiredDocument ? 1 : 2,
                titleClass: conf.uploadedList?.length ? "slds-text-heading_small document-upload-title_uploaded" : "slds-text-heading_small"
            }))
            .sort((left, right) => {
                if (left.sortPriority !== right.sortPriority) {
                    return left.sortPriority - right.sortPriority;
                }
                return (left.label || "").localeCompare(right.label || "");
            });
    }

    // Data Richiesta: 20260402 - 20260402_Dettaglio_ISSUE_02042026.md - Item 25
    sceltaOperazioneValue = null;
    sceltaOperazioneLabel = null;
    userType;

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

    // Data Richiesta: 20260402 - 20260402_Dettaglio_ISSUE_02042026.md - Item 28
    get isNextDisabled() {
        if (this.isFirstStep) {
            return !this.bpInput || !this.contractInput;
        }

        if (this.isSecondStep) {
            return this.checkIsNullField(this.sceltaOperazioneValue);
        }

        return false;
    }
    isPreviousDisabled = false;
    informativaAperturaCaseChecked = false;

    get buttonNextLabel() {
        return this.isCreateCaseStep ? this.labels.buttonCreateCase : this.labels.nextButton;
    }

    get isSubmitDisabled() {
        return (
            this.isNextDisabled ||
            (this.isCreateCaseStep && !this.informativaAperturaCaseChecked)
        );
    }

    showPhoneOtpSection = false;

    handleInformativaAperturaCaseChange(event) {
        this.informativaAperturaCaseChecked = event.detail.checked;
    }

    scrollTopOfThePage() {
        window.scrollTo({ top: 0, behavior: "smooth" });
    }

    //--------------------UI METHODS E WIZARD NAVIGATION---------------------------
    async handleNext() {
        if (this.isSenzaPreventivo) {
            this.handleNextSenzaPreventivo();
        } else {
            this.handleNextConPreventivo();
        }
    }

    async handleNextSenzaPreventivo() {
        this.scrollTopOfThePage();
        var isValid = await this.getFormDataByStep();
        if (isValid === true) {
            if (this.isFifthStep) {
                this.syncReadingValues();
                this.fieldInputMap = this.popolateDataRecap();
            }
            if (this.isSecondStep === true) {
                this.isPreviousDisabled = false;
                await this.changeTassonomia(); //CAMBIO LA TASSONOMIA
            }

            let stepActionSucceeded;
            // SALVO BOZZA AD OGNI AVANTI
            if (this.isSixthStep === false) {
                stepActionSucceeded = await this.withLoading(async () => {
                    //GESTISCO LA CARTA IDENTITA
                    if (this.cartaIdentitaCaricata === false && this.isFirstStep) {
                        try {
                            await this.handleCartaIdentita();
                        } catch (error) {
                            console.log("ErrorE :", error);
                        }
                    }

                    if (this.isThirdStep) {
                        this.getLettura();
                        this.checkDocumenti();
                    }
                    await this.saveDraft();
                    return true;
                });
            } else {
                stepActionSucceeded = await this.withLoading(async () => {
                    await this.createTicket();
                    return true;
                });
            }

            if (!stepActionSucceeded) {
                return;
            }

            this.currentStep = this.currentStep + 1;

            if (this.isSixthStep === true) {
                this.fieldInputMap = this.popolateDataRecap();
            } else if (this.isLastStep === true) {
                console.log("Sto a next del ultimo creazione");
            }
        }
    }

    async handleNextConPreventivo() {
        this.scrollTopOfThePage();
        var valid = await this.getFormDataByStep();
        if (valid === true) {
            if (this.isSixthStep) {
                this.syncReadingValues();
                this.fieldInputMap = this.popolateDataRecap();
            }
            const stepActionSucceeded = await this.withLoading(async () => {
                if (this.isSecondStep === true) {
                    this.isPreviousDisabled = false;
                    await this.changeTassonomia(); //CAMBIO LA TASSONOMIA
                } else if (this.isThirdStep) {
                    this.checkDocumenti();
                }

                // SALVO BOZZA AD OGNI AVANTI
                if (this.isSeventhStep === false) {
                    //GESTISCO LA CARTA IDENTITA
                    if (this.cartaIdentitaCaricata === false && this.isFirstStep) {
                        try {
                            await this.handleCartaIdentita();
                        } catch (error) {
                            console.log("ErrorE :", error);
                        }
                    }
                    await this.saveDraft();
                } else {
                    await this.createTicket();
                }

                return true;
            });

            if (!stepActionSucceeded) {
                return;
            }

            this.currentStep = this.currentStep + 1;

            if (this.isSeventhStep === true) {
                var result = await getDettagliRecap({ caseId: this.draftCaseId });
                if (result) {
                    this.objAppuntamento = result.app;
                    this.ubiObject = result.UbiImp;
                }
                this.fieldInputMap = this.popolateDataRecap();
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
            await this.getCartaIdentitaUtente();
        });
    }

    //-------------------METODI APEX (RIFATTI)-----------------------------------
    async createCaseApex(caseJson) {
        try {
            const result = await createCase({
                allFieldJson: JSON.stringify(caseJson),
                caseId: this.draftCaseId,
                tassonomiaName: this.tassonomiaRichiesta,
                flagNonConcordato: this.flagNonConcordato,
                isSenzaPrev: this.isSenzaPreventivo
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

                const descriptionInfo = (item.Account != undefined ? item.Account.Name : "") + "  " + (item.AQP_Contract__r != undefined ? item.AQP_Contract__r.AQP_Numero_Contratto__c : "") + "  " + (item.AQP_BillingAccount__r != undefined ? item.AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.Name : "") + " - " + (item.AQP_Tassonomia__r.Name != undefined ? item.AQP_Tassonomia__r.Name : "");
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

                    this.sceltaOperazioneLabel = draftSavedData.OperazioneLabel;
                    this.sceltaOperazioneValue = draftSavedData.Operazione;
                    // Data Richiesta: 20260402 - 20260402_Dettaglio_ISSUE_02042026.md - Item 25
                    if (this.checkIsNullField(this.sceltaOperazioneValue)) {
                        this.resetProcessSelectionState();
                    } else {
                        this.isSenzaPreventivo = draftSavedData.TipoInnovazione;
                        if (this.isSenzaPreventivo) {
                            this.handleProcessoSenzaPreventivo();
                        } else {
                            this.handleProcessoConPreventivo();
                            if (this.isFourthStep) {
                                this.checkDocumenti();
                            }
                        }
                    }
                    this.tassonomiaRichiesta = draftSavedData.Tassonomia;
                    this.ultimaLettura = draftSavedData.UltimaLettura;
                    this.dataUltimaLettura = draftSavedData.DataLettura;
                    this.letturaMessage = draftSavedData.LetturaMessaggio;
                    this.objAppuntamento = draftSavedData.Appuntamento;
                    this.ubicazioneMapObject = draftSavedData.UbicazioneImpianto;
                    this.flagNonConcordato = draftSavedData.flagNonConcordato;
                    this.currentStep = this.checkIsNullField(draftSavedData?.StepCorrente) ? 1 : draftSavedData.StepCorrente;
                    this.fieldInputMap = draftSavedData.dataRecapFinal;
                    if (draftSavedData.ulterioriDettagliDraft) {
                        this.ulterioriDettagliObject = draftSavedData.ulterioriDettagliDraft;
                    }

                    if (!this.checkIsNullField(draftSavedData.documentiRichiesti)) {
                        this.fileUploadConfigs = this.rebuildFileUploadConfigs(draftSavedData.documentiRichiesti);
                    }
                    // this.fileUploadConfigs = this.checkIsNullField(draftSavedData.documentiRichiesti) ? this.fileUploadConfigs : draftSavedData.documentiRichiesti;
                }
            }

            return result;
        } catch (error) {
            console.log("getDraftInfo error: ", error);
            throw error;
        }
    }

    rebuildFileUploadConfigs(configs) {
        return (configs || []).map((c) => ({
            ...c,
            uploadHandler: this.handleUpload.bind(this, c.name)
        }));
    }

    async insertDraftCase(caseJson) {
        try {
            const tassonomiaDefault = "Contrattualistica - Innovazione - Senza preventivo";
            const result = await createDraftCase({
                allFieldJson: JSON.stringify(caseJson),
                tassonomiaName: tassonomiaDefault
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
        const caseJson = this.createCaseJson();
        const caseReturn = await this.createCaseApex(caseJson);
        return caseReturn;
    }

    addZeroDate(x) {
        x = parseInt(x);
        return x < 10 ? "0" + x : "" + x;
    }

    get hasRecoveredReading() {
        return !this.checkIsNullField(this.ultimaLettura) && !this.checkIsNullField(this.dataUltimaLettura);
    }

    get hasAnyManualReadingValue() {
        return !this.checkIsNullField(this.manualLettura) || !this.checkIsNullField(this.manualDataLettura);
    }

    get hasCompleteManualReadingValue() {
        return !this.checkIsNullField(this.manualLettura) && !this.checkIsNullField(this.manualDataLettura);
    }

    get manualReadingOverrideRequired() {
        return !this.hasRecoveredReading || this.hasAnyManualReadingValue;
    }

    get effectiveUltimaLettura() {
        return this.hasCompleteManualReadingValue ? this.manualLettura : this.ultimaLettura;
    }

    get effectiveDataUltimaLettura() {
        return this.hasCompleteManualReadingValue ? this.manualDataLettura : this.dataUltimaLettura;
    }

    syncReadingValues() {
        if (!this.hasRecoveredReading && this.hasCompleteManualReadingValue) {
            this.ultimaLettura = this.manualLettura;
            this.dataUltimaLettura = this.manualDataLettura;
        }
    }

    popolateDataRecap() {
        try {
            this.syncReadingValues();
            var dataAppuntamento;
            var fasciaOraria;
            if (!this.flagNonConcordato && !this.isSenzaPreventivo) {
                var dateA = this.objAppuntamento.AQP_Data_A__c;
                var dateDa = this.objAppuntamento.AQP_Data_Da__c;
                dateDa = new Date(dateDa);
                dateA = new Date(dateA);
                var YYYY = dateDa.getFullYear();
                var MM = this.addZeroDate(dateDa.getMonth() + 1);
                var GG = this.addZeroDate(dateDa.getDate());
                dataAppuntamento = GG + "/" + MM + "/" + YYYY;
                var HH = dateDa.getHours();
                var MIN = dateDa.getMinutes();
                fasciaOraria = this.addZeroDate(HH) + ":" + this.addZeroDate(MIN);
                var HHa = dateA.getHours();
                var MINa = dateA.getMinutes();
                fasciaOraria = fasciaOraria + " - " + this.addZeroDate(HHa) + ":" + this.addZeroDate(MINa);
            }
            const selectedContract = this.contractList.find((contract) => contract.id === this.contractId);
            const selectedBusinessPartner = this.bpList.find((businessPartner) => businessPartner.id === this.bpInput);
            var recapData;
            if (this.isSenzaPreventivo) {
                recapData = [
                    {
                        sectionName: { label: this.labels.dateRecapInfo },
                        sectionFields: [
                            { label: this.labels.labelTaxonomy, value: this.tassonomiaRichiesta },
                            {
                                label: this.labels.labelBp,
                                value: selectedBusinessPartner?.recordTitle?.value
                            },
                            { label: this.labels.labelCa, value: selectedContract?.recordTitle?.value },
                            { label: this.labels.typeInnovation, value: this.sceltaOperazioneLabel },
                            { label: this.labels.meterReading, value: this.effectiveUltimaLettura },
                            { label: this.labels.lastReadingDate, value: this.effectiveDataUltimaLettura }
                        ]
                    }
                ];
            } else {
                if (this.flagNonConcordato) {
                    recapData = [
                        {
                            sectionName: { label: this.labels.dateRecapInfo },
                            sectionFields: [
                                { label: this.labels.labelTaxonomy, value: this.tassonomiaRichiesta },
                                {
                                    label: this.labels.labelBp,
                                    value: selectedBusinessPartner?.recordTitle?.value
                                },
                                { label: this.labels.labelCa, value: selectedContract?.recordTitle?.value },
                                { label: this.labels.plantLocation, value: this.sceltaOperazioneLabel }
                            ]
                        },
                        {
                            sectionName: { label: this.labels.plantLocation },
                            sectionFields: [
                                { label: this.labels.address, value: this.ubiObject.AQP_Via__c + " n. " + this.ubiObject.Civico__c },
                                { label: this.labels.city, value: this.ubiObject.AQP_Localita__c },
                                { label: this.labels.cap, value: this.ubiObject.AQP_CAP__c }
                            ]
                        }
                        // Data Richiesta: 20260410 - 20260410_Revisione Testi MyAQP_10042026.md - Item 3
                        /* RIMOSSO - Sezione Resoconto appuntamento rimossa dal recap con preventivo
                        ,{
                            sectionName: { label: this.labels.appointmentSummary },
                            sectionFields: [{ label: this.labels.appointmentDate, value: this.labels.appointmentUnavailable }]
                        }
                        */
                    ];
                } else {
                    recapData = [
                        {
                            sectionName: { label: this.labels.dateRecapInfo },
                            sectionFields: [
                                { label: this.labels.labelTaxonomy, value: this.tassonomiaRichiesta },
                                {
                                    label: this.labels.labelBp,
                                    value: selectedBusinessPartner?.recordTitle?.value
                                },
                                { label: this.labels.labelCa, value: selectedContract?.recordTitle?.value },
                                { label: this.labels.plantLocation, value: this.sceltaOperazioneLabel }
                            ]
                        },
                        {
                            sectionName: { label: this.labels.plantLocation },
                            sectionFields: [
                                { label: this.labels.address, value: this.ubiObject.AQP_Via__c + " n. " + this.ubiObject.Civico__c },
                                { label: this.labels.city, value: this.ubiObject.AQP_Localita__c },
                                { label: this.labels.cap, value: this.ubiObject.AQP_CAP__c }
                            ]
                        }
                        // Data Richiesta: 20260410 - 20260410_Revisione Testi MyAQP_10042026.md - Item 3
                        /* RIMOSSO - Sezione Resoconto appuntamento rimossa dal recap con preventivo
                        ,{
                            sectionName: { label: this.labels.appointmentSummary },
                            sectionFields: [
                                { label: this.labels.appointmentDate, value: dataAppuntamento },
                                { label: this.labels.appointmentTimeSlot, value: fasciaOraria }
                            ]
                        }
                        */
                    ];
                }
            }

            return recapData;
        } catch (error) {
            let recapData = [
                {
                    sectionName: { label: this.labels.dateRecapInfo },
                    sectionFields: [{ label: "", value: this.labels.recapRecoveryError }]
                }
            ];
            return recapData;
        }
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
                            label: this.labels.bpCode,
                            value: acc.AQP_Business_Partner__c
                        },
                        recordSubTitle: { label: this.labels.genericName, value: acc.Name },
                        recordFields: [
                            {
                                label: this.labels.addressOffice,
                                value: this.checkIsNullField(acc.vlocity_cmt__PremisesId__r?.Name) === true ? "No indirizzo di residenza" : acc?.vlocity_cmt__PremisesId__r?.Name
                            },
                            {
                                label: this.labels.taxCode,
                                value: acc.AQP_Codice_Fiscale__c
                            },
                            {
                                label: this.labels.vatNumber,
                                value: acc.AQP_Partita_Iva__c
                            }
                        ],
                        showFooter: true,
                        footer: { label: this.labels.selectBp, value: acc.Id }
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
                            label: this.labels.contract,
                            value: contract?.AQP_Numero_Contratto__c
                        },
                        recordSubTitle: {
                            label: this.labels.genericName,
                            value: contract?.Account?.vlocity_cmt__PremisesId__r?.Name
                        },
                        /*recordFields: [
                            { label: this.labels.labelCa, value: contract?.Account?.Name },
                            {
                                label: this.labels.contractStartDate,
                                value: contract?.StartDate
                            }
                        ],*/
                        showFooter: true,
                        footer: {
                            label: this.labels.selectContract,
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
        return true;
    }

    showMissingCartaIdentitaDocument = false;

    async validateStepThree() {
        const ultDettComponent = this.template.querySelector("c-a-q-p_-p-c_-innovazione_-ult-dett");
        var isValid = await ultDettComponent.validateUltDett();
        //RM FIX DOCUMENTI FOSSA
        if (ultDettComponent) {
            var ultDett = ultDettComponent.getDataForVoltura();
            console.log("ULTERIORI DETTAGLI INNOVAZIONE: ", JSON.stringify(ultDett));
            var objDett = {};
            objDett.tipoScarico = ultDettComponent.getPicklistLabel("AQP_Tipo_di_scarico__c", ultDett.AQP_Tipo_di_scarico__c);
            objDett.tipoScarocoApi = ultDett.AQP_Tipo_di_scarico__c;
            objDett.tipoAllaccio = ultDett.AQP_Tipo_allaccio_da_realizzare__c;
            objDett.usoServizio = ultDettComponent.getPicklistLabel("AQP_Uso_Servizio_Dipendente__c", ultDett.AQP_Uso_Servizio_Dipendente__c);
            objDett.usoServizioApi = ultDett.AQP_Uso_Servizio_Dipendente__c;
            objDett.unitaAbitative = ultDett.AQP_Moduli_Impegnativi_Contr_Nr__c;
            objDett.cnf = ultDett.AQP_Nr_Componenti_familiari__c;
            this.ulterioriDettagliObject = objDett;
            console.log("ULTDETT");
        }
        return isValid;
    }

    validateStepDocumenti() {
        //DOCUMENTI
        let validatedDocumenti = true;

        //DOCUMENTI OBBLIGATORI NESSUNO PER INNOVAZIONE
        let docRequired = [];

        this.fileUploadConfigs.forEach((c) => {
            if (docRequired.includes(c.name) && c.uploadedList?.length === 0) {
                console.log("Documento ", c.name + " obbligatorio");
                c.showError = true;
                validatedDocumenti = false;
            } else if (docRequired.includes(c.name) && c.uploadedList?.length !== 0) {
                c.showError = false;
            }
        });
        this.fileUploadConfigs = [...this.fileUploadConfigs];

        //CHECK CARTA IDENTITA
        if (this.uploadedCartaIdentitaDocument.length === 0) {
            validatedDocumenti = false;
        }

        if (!validatedDocumenti) {
            this.showLwrToast(this.labels.toastTitleError, this.labels.uploadRequiredDocs, "error");
        }

        return validatedDocumenti;
    }

    validateStepLettura() {
        const manualInputs = Array.from(this.template.querySelectorAll('[data-manual-reading="true"]'));
        const manualInputsAreValid = manualInputs.every((input) => {
            input.reportValidity();
            return input.checkValidity();
        });

        if (!this.hasRecoveredReading) {
            this.retryGetLettura = true;
        }

        if ((!this.hasRecoveredReading || this.hasAnyManualReadingValue) && !manualInputsAreValid) {
            this.showLwrToast(this.labels.toastTitleError, this.labels.lastReadingRecoveryError, "error");
            return false;
        }
        this.syncReadingValues();
        return true;
    }

    async validateStepUbicazione() {
        const ubiImp = this.template.querySelector("c-a-q-p_-verifica-punto-map");
        var objUbi = ubiImp.getData();
        this.ubiObject = objUbi;
        this.ubicazioneMapObject = objUbi;
        if (this.checkIsNullField(objUbi.city) || this.checkIsNullField(objUbi.num) || this.checkIsNullField(objUbi.address)) {
            this.showLwrToast(this.labels.toastTitleError + this.labels.errorAddressFieldsRequiredSuffix, "", "error");
            return false;
        }
        var result = await ubiImp.saveData();
        if (result.esito == "OK") {
            return true;
        } else {
            this.showLwrToast(this.labels.toastTitleError + "- " + result.errorMessage, "", "error");
            return false;
        }
        return true;
    }

    flagNonConcordato = false;
    async validateStepAppuntamento() {
        const presaApp = this.template.querySelector("c-a-q-p_-p-c_-presa-appuntamento");
        var dataApp = presaApp.getData();
        if (dataApp.slot == undefined && !dataApp.flagNonConcordato) {
            this.showLwrToast(this.labels.toastTitleError + this.labels.errorAppointmentSlotRequiredSuffix, "", "error");
            return false;
        }
        this.flagNonConcordato = dataApp.flagNonConcordato;
        if (!dataApp.flagNonConcordato) {
            var result = await presaApp.saveData();
            if (this.checkIsNullField(result)) {
                this.showLwrToast(this.labels.toastTitleError + this.labels.errorAppointmentGenericSuffix, "", "error");

                return false;
            } else {
                this.objAppuntamento = result;
            }
        }
        return true;
    }

    resetValidations() {
        this.template.querySelectorAll("lightning-input, lightning-textarea, lightning-combobox").forEach((inp) => {
            inp.setCustomValidity("");
            inp.reportValidity();
        });
    }

    async getFormDataByStep() {
        let validationPassed = true;

        if (this.isFirstStep === true) {
            validationPassed = this.validateStepOne();
        } else if (this.isSecondStep === true) {
            validationPassed = this.validateStepTwo();
        } else if (this.isThirdStep === true) {
            validationPassed = this.validateStepThree();
        } else if (this.isFourthStep === true) {
            if (this.isSenzaPreventivo === true) {
                validationPassed = this.validateStepLettura(); //CHECK LETTURA
            } else {
                validationPassed = this.validateStepDocumenti();
            }
        } else if (this.isFifthStep) {
            if (this.isSenzaPreventivo) {
                validationPassed = this.validateStepDocumenti();
            } else {
                validationPassed = this.validateStepUbicazione();
            }
        } else if (this.isSixthStep) {
            if (!this.isSenzaPreventivo) {
                validationPassed = this.validateStepAppuntamento();
            }
        }

        console.log("Validazione: ", validationPassed);
        return validationPassed;
    }

    //------------------DRAFT OPERATION HANDLERS------------------//

    createCaseJson() {
        var caseJson = {};
        this.syncReadingValues();
        console.log("STO SALVANDO IL RECAP : ", JSON.stringify(this.fieldInputMap));
        const hasSelectedOperation = !this.checkIsNullField(this.sceltaOperazioneValue);

        var selectedContract = this.contractFullList.find((contract) => contract.Id === this.contractId);
        const sp = selectedContract?.AQP_Asset__r?.vlocity_cmt__ServicePointId__c || null;
        const descParts = [
            "Richiesta di Innovazione",
            this.ulterioriDettagliObject?.usoServizio ? "Uso del servizio: " + this.ulterioriDettagliObject.usoServizio : null,
            this.ulterioriDettagliObject?.unitaAbitative ? "Unità abitative servite: " + this.ulterioriDettagliObject.unitaAbitative : null,
            this.ulterioriDettagliObject?.cnf ? "Componenti Numero Familiari: " + this.ulterioriDettagliObject.cnf : null,
            this.ulterioriDettagliObject?.tipoScarico ? "Scarico: " + this.ulterioriDettagliObject.tipoScarico : null,
            this.effectiveUltimaLettura ? "Ultima Lettura: " + this.effectiveUltimaLettura : null,
            this.effectiveDataUltimaLettura ? "Data Lettura: " + this.effectiveDataUltimaLettura : null
        ].filter(Boolean).join("\n");

        if (this.isSenzaPreventivo) {
            caseJson = {
                Case: {
                    Subject: "Richiesta di Innovazione",
                    Description: descParts,
                    AccountId: this.bpId,
                    ContactId: this.contactId,
                    AQP_BillingAccount__c: this.caId,
                    AQP_Contract__c: this.contractId,
                    AQP_Lettura_contatore_SAP__c: this.effectiveUltimaLettura,
                    AQP_Data_Ultima_lettura_SAP__c: this.effectiveDataUltimaLettura,
                    AQP_Motivazione_Lettura__c: this.motivazioneLettura,
                    AQP_Email_Ricontatto__c: this.userContactEmail,
                    AQP_Numero_Ricontatto__c: this.userContactPhone,
                    AQP_Service_Point__c: sp,
                    AQP_Macrocategoria__c: "Contrattualistica",
                    AQP_Categoria__c: "Innovazione",
                    AQP_Sottocategoria__c: hasSelectedOperation ? "Senza preventivo" : null,
                    Origin: getCaseOrigin(),
                    AQP_PC_Input_Parameters__c: JSON.stringify({
                        Bp: this.bpId,
                        CA: this.caId,
                        Tassonomia: hasSelectedOperation ? this.tassonomiaRichiesta : null,
                        Contract: this.contractId,
                        Variazione: this.variazioneRichiesta,
                        Operazione: this.sceltaOperazioneValue,
                        OperazioneLabel: this.sceltaOperazioneLabel,
                        TipoInnovazione: hasSelectedOperation ? this.isSenzaPreventivo : null,
                        UltimaLettura: this.effectiveUltimaLettura,
                        DataLettura: this.effectiveDataUltimaLettura,
                        LetturaMessaggio: this.letturaMessage,
                        StepCorrente: this.currentStep + 1,
                        Appuntamento: this.objAppuntamento,
                        UbicazioneImpianto: this.ubicazioneMapObject,
                        flagNonConcordato: this.flagNonConcordato,
                        dataRecapFinal: this.fieldInputMap,
                        documentiRichiesti: this.fileUploadConfigs,
                        ulterioriDettagliDraft: this.ulterioriDettagliObject
                    })
                }
            };
        } else {
            caseJson = {
                Case: {
                    Subject: "Richiesta di Innovazione",
                    Description: descParts,
                    AccountId: this.bpId,
                    ContactId: this.contactId,
                    AQP_Service_Point__c: sp,
                    AQP_BillingAccount__c: this.caId,
                    AQP_Contract__c: this.contractId,
                    AQP_Lettura_contatore_SAP__c: this.effectiveUltimaLettura,
                    AQP_Data_Ultima_lettura_SAP__c: this.effectiveDataUltimaLettura,
                    AQP_Motivazione_Lettura__c: this.motivazioneLettura,
                    AQP_Macrocategoria__c: "Contrattualistica",
                    AQP_Categoria__c: "Innovazione",
                    AQP_Sottocategoria__c: hasSelectedOperation ? "Con preventivo" : null,
                    Origin: getCaseOrigin(),
                    AQP_PC_Input_Parameters__c: JSON.stringify({
                        Bp: this.bpId,
                        CA: this.caId,
                        Tassonomia: hasSelectedOperation ? this.tassonomiaRichiesta : null,
                        Contract: this.contractId,
                        Variazione: this.variazioneRichiesta,
                        Operazione: this.sceltaOperazioneValue,
                        OperazioneLabel: this.sceltaOperazioneLabel,
                        TipoInnovazione: hasSelectedOperation ? this.isSenzaPreventivo : null,
                        UltimaLettura: this.effectiveUltimaLettura,
                        DataLettura: this.effectiveDataUltimaLettura,
                        LetturaMessaggio: this.letturaMessage,
                        StepCorrente: this.currentStep + 1,
                        Appuntamento: this.objAppuntamento,
                        UbicazioneImpianto: this.ubicazioneMapObject,
                        flagNonConcordato: this.flagNonConcordato,
                        dataRecapFinal: this.fieldInputMap,
                        documentiRichiesti: this.fileUploadConfigs,
                        ulterioriDettagliDraft: this.ulterioriDettagliObject
                    })
                }
            };
        }

        return caseJson;
    }

    async saveDraft() {
        if (this.isSenzaPreventivo || (!this.isSenzaPreventivo && this.isSixthStep === false && this.isFifthStep === false)) {
            await this.getFormDataByStep();
        }
        const caseJson = this.createCaseJson();
        if (this.draftCaseId === null || this.draftCaseId === undefined) {
            await this.insertDraftCase(caseJson);
        } else {
            await this.updateDraftCaseApex(caseJson);
        }
    }

    async handleBozzaSelect(event) {
        if (event.detail !== null && event.detail !== undefined) {
            this.draftCaseId = event.detail;
            const draftfieldList = ["CaseNumber", "LastModifiedDate", "AQP_PC_Input_Parameters__c"];
            await this.getDraftInfo(draftfieldList, this.draftCaseId);
            //RECUPERO I DOCUMENTI CHE MI SERVONO
            await this.getAttachedFile(this.draftCaseId);
            if (!this.isSenzaPreventivo && this.isSeventhStep === true) {
                var result = await getDettagliRecap({ caseId: this.draftCaseId });
                if (result) {
                    this.objAppuntamento = result.app;
                    this.ubiObject = result.UbiImp;
                }
                this.fieldInputMap = this.popolateDataRecap();
            } else if (this.isSenzaPreventivo && this.isSixthStep === true) {
                this.fieldInputMap = this.popolateDataRecap();
            }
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

        if (!attachmentList) {
            await this.syncDraftCartaIdentita(draftIdentityDocument);
            return;
        }

        const codeToConf = {};
        this.fileUploadConfigs.forEach((c) => {
            if (c.code) codeToConf[c.code] = c;
        });

        Object.entries(attachmentList).forEach(([code, docLinkObject]) => {
            const conf = codeToConf[code];
            if (!conf || !docLinkObject) return;
            conf.uploadedList = [
                {
                    documentId: docLinkObject.ContentDocumentId,
                    name: docLinkObject?.ContentDocument?.Title !== null ? docLinkObject?.ContentDocument?.Title : conf.label
                }
            ];
            conf.isDisabled = true;
        });

        this.fileUploadConfigs = [...this.fileUploadConfigs];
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
        return this.selectedContract?.AQP_Numero_Contratto__c || this.contrattoObj?.AQP_Numero_Contratto__c || this.contractFullList?.find((contract) => contract.Id === this.contractId)?.AQP_Numero_Contratto__c || this.contractList?.find((contract) => contract.id === this.contractId)?.recordTitle?.value || null;
    }

    get draftBpCode() {
        return this.codiceBp || this.bpCode || this.contractFullList?.find((contract) => contract.Id === this.contractId)?.AQP_CustomerAccount__r?.AQP_Business_Partner__c || this.contractFullList?.find((contract) => contract.Id === this.contractId)?.Account?.Parent?.AQP_Business_Partner__c || this.bpSObjectList?.find((businessPartner) => businessPartner.Id === this.bpInput)?.AQP_Business_Partner__c || this.bpList?.find((businessPartner) => businessPartner.id === this.bpInput)?.recordTitle?.value || null;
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
    userContactPhone;
    userContactEmail;
    async getContactApex() {
        try {
            const contactInfo = await getUserContact();
            if (contactInfo) {
                if (!this.checkIsNullField(contactInfo.Phone)) {
                    this.phoneValue = contactInfo.Phone;
                    this.phoneValidated = true;
                    this.phoneDisabled = true;
                } else {
                    this.phoneValidated = false;
                    this.phoneDisabled = false;
                }

                this.userContactPhone = contactInfo.Phone;
                this.userContactEmail = contactInfo.Email;

                if (contactInfo.AQP_Key_WEB__c.indexOf("AQP_Persona_Fisica_WEB") >= 0) {
                    this.userType = "PRIVATO";
                } else if (contactInfo.AQP_Key_WEB__c.indexOf("AQP_Impresa_WEB") >= 0) {
                    this.userType = "IMPRESA";
                } else if (contactInfo.AQP_Key_WEB__c.indexOf("AQP_PA_WEB") >= 0) {
                    this.userType = "PA";
                } else {
                    this.userType = "CONDOMINIO";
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

    async handleUpload(category, event) {
        const conf = this.fileUploadConfigs.find((c) => c.name === category);
        if (!conf) return;

        const files = event.detail?.files || [];
        if (!files.length) return;

        const tipologiaDocumento = conf.code;
        if (!tipologiaDocumento) {
            this.showLwrToast(this.labels.toastTitleError, this.labels.documentTypeNotConfigured.replace("{0}", conf.label), "error");
            return;
        }

        await this.withLoading(async () => {
            const accepted = [];
            for (const f of files) {
                try {
                    const upRes = await this.handleDocUpload(f.documentId, tipologiaDocumento);
                    if (upRes === "KO") {
                        this.showLwrToast(this.labels.toastTitleError, this.labels.uploadMaxSizeError, "error");
                        continue;
                    }
                    accepted.push({ name: f.name, documentId: f.documentId });
                } catch (e) {}
            }

            if (accepted.length) {
                conf.uploadedList = [accepted[accepted.length - 1]];
                conf.isDisabled = true;
                conf.showError = false;
                this.fileUploadConfigs = [...this.fileUploadConfigs];
                this.showLwrToast(this.labels.toastTitleSuccess, this.labels.documentUploadSuccess, "success");
            }
        });
    }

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
            if (!documentLink?.ContentDocumentId) {
                return false;
            }
            const documentObj = [
                {
                    name: documentLink.ContentDocument?.Title,
                    documentId: documentLink.ContentDocumentId
                }
            ];
            this.uploadedCartaIdentitaDocument = documentObj;
            return true;
        } catch (error) {
            return false;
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

    async handleDeleteDocument(event) {
        const docId = event.currentTarget?.dataset?.id;
        const category = event.currentTarget?.dataset?.category;
        if (!docId || !category) return;

        const conf = this.fileUploadConfigs.find((c) => c.name === category);
        if (!conf) return;

        await this.withLoading(async () => {
            const ok = await this.deleteDocument(docId);
            if (ok) {
                conf.uploadedList = conf.uploadedList.filter((f) => f.documentId !== docId);
                conf.isDisabled = false;
                this.fileUploadConfigs = [...this.fileUploadConfigs];
            }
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

    async handleSceltaOperazione(event) {
        console.log("Scelta operazione: " + event.detail.value);
        this.sceltaOperazioneValue = event.detail.value;

        const selectedOption = this.optionsOperazione.find((option) => option.value === this.sceltaOperazioneValue);
        this.sceltaOperazioneLabel = selectedOption ? selectedOption.label : null;

        if (event.detail.value === "Contratto") {
            this.handleProcessoConPreventivo();
        } else {
            this.handleProcessoSenzaPreventivo();
        }
    }

    async handleVariazioneRichiesta(event) {
        this.variazioneRichiesta = event.detail.value;
    }

    async changeTassonomia() {
        const updateSuccessful = await changeTassonomiaApex({
            caseId: this.draftCaseId,
            tassonomiaName: this.tassonomiaRichiesta
        });
        return updateSuccessful;
    }

    //GET LETTURA PRESO DAL COMPONENTE AQP_RECUPERALETTURA
    dataUltimaLettura;
    ultimaLettura;
    motivazioneLettura;
    letturaMessage = this.labels.meterReadingSuccess;
    retryGetLettura = false;
    // Data Richiesta: 20260410 - 20260410_Dettaglio_ISSUE_10042026.md - Item ID69
    manualLettura;
    manualDataLettura;
    handleManualLettura(event) {
        this.manualLettura = event.detail.value;
    }
    handleManualDataLettura(event) {
        this.manualDataLettura = event.detail.value;
    }
    async getLettura() {
        this.dataUltimaLettura = null;
        this.ultimaLettura = null;
        this.retryGetLettura = true;
        const contractResponse = await getContractInformation({ caseId: this.draftCaseId });
        if (contractResponse) {
            this.contractNumber = contractResponse.NUMERO_CONTRATTO;
            this.endDate = contractResponse.DATA_FINE_VALIDITA;

            const lettureResponse = await getLetture({
                contractCode: this.contractNumber
            });

            try {
                if (lettureResponse) {
                    if (lettureResponse.Status == undefined || lettureResponse.Status != "OK") {
                        this.letturaMessage = this.labels.meterReadingUnavailable;
                        return false;
                    } else {
                        let dataMax = null;
                        let dataMaxDate = null;
                        var tempLetture = lettureResponse;
                        this.letturaList = tempLetture.readings;
                        let ultimaLett = null;
                        this.letturaList.forEach(function (value, i) {
                            if (value.readingType == "01" || value.readingType == "04") {
                                const str = value.readingDate;
                                const [datePart, timePart] = str.split(" ");
                                const [day, month, year] = datePart.split("-").map(Number);
                                const [hours, minutes, seconds] = timePart.split(":").map(Number);

                                const date = new Date(year, month - 1, day, hours, minutes, seconds);
                                if (dataMaxDate === null || date > dataMaxDate) {
                                    dataMax = value.readingDate;
                                    dataMaxDate = date;
                                    ultimaLett = value.Reading;
                                }
                            }
                        });

                        if (ultimaLett != null) {
                            this.dataUltimaLettura = dataMax;
                            this.ultimaLettura = ultimaLett;
                            const [datePart, timePart] = this.dataUltimaLettura.split(" ");
                            const [day, month, year] = datePart.split("-");
                            const [hours, minutes, seconds] = timePart.split(":");

                            var date = new Date(year, month - 1, day, hours, minutes, seconds);
                            var mnth = ("0" + (date.getMonth() + 1)).slice(-2);
                            var dayz = ("0" + date.getDate()).slice(-2);
                            let convertedDate = [date.getFullYear(), mnth, dayz].join("-");

                            this.dataUltimaLettura = convertedDate;
                            this.letturaMessage = this.labels.meterReadingSuccess;
                            this.retryGetLettura = false;
                            return true;
                        } else {
                            this.letturaMessage = this.labels.dataRecoveryUnavailable;
                            this.retryGetLettura = true;
                            return false;
                        }
                    }
                }
            } catch (error) {
                console.error(error.message);
                this.letturaMessage = this.labels.dataRecoveryUnavailable;
                this.retryGetLettura = true;
                return false;
            }
        }
    }

    async handleRetryGetLettura() {
        await this.withLoading(async () => {
            const returnLettura = await this.getLettura();
        });
    }

    // Data Richiesta: 20260402 - 20260402_Dettaglio_ISSUE_02042026.md - Item 25
    resetProcessSelectionState() {
        this.isSenzaPreventivo = true;
        this.formTitle = this.labels.innovationProcessTitle;
        this.tassonomiaRichiesta = null;
        this.sceltaOperazioneValue = null;
        this.sceltaOperazioneLabel = null;
        this.pathStepFourLabel = this.labels.step4ReadingTitle;
        this.pathStepFifthLabel = this.labels.stepUploadDocs;
        this.pathStepSixthLabel = this.labels.stepSummary;
        this.pathStepSeventhLabel = this.labels.stepSummary;
    }

    handleProcessoConPreventivo() {
        this.isSenzaPreventivo = false;
        this.formTitle = this.labels.formWithQuoteTitle;
        this.tassonomiaRichiesta = "Contrattualistica - Innovazione - Con preventivo";
        this.pathStepFourLabel = this.labels.stepUploadDocs;
        this.pathStepFifthLabel = this.labels.stepInsertPlantLocationTitle;
        this.pathStepSixthLabel = this.labels.step6BookAppointmentTitle;
        this.pathStepSeventhLabel = this.labels.stepSummary;
    }

    handleProcessoSenzaPreventivo() {
        this.isSenzaPreventivo = true;
        this.formTitle = this.labels.formWithoutQuoteTitle;
        this.tassonomiaRichiesta = "Contrattualistica - Innovazione - Senza preventivo";
        this.pathStepFourLabel = this.labels.step4ReadingTitle;
        this.pathStepFifthLabel = this.labels.stepUploadDocs;
        this.pathStepSixthLabel = this.labels.stepSummary;
    }

    //RM FIX DOCUMENTI FOSSE
    checkDocumenti() {
        if (this.userType == "IMPRESA") {
            const conf = this.fileUploadConfigs.find((c) => c.name === "visuraCamerale");
            if (!conf) {
                var objTemp = {};
                /*objTemp.label = this.labels.chamberOfCommerce;
                objTemp.name = "iscrCamCommercio";
                objTemp.dataId = "iscrCamCommercioInput";
                objTemp.uploadHandler = this.handleUpload.bind(this, "iscrCamCommercio");
                objTemp.code = "DOC_8_14";
                objTemp.uploadedList = [];
                objTemp.showError = false;*/

                objTemp.label = this.labels.documentVisuraCamerale;
                objTemp.name = "visuraCamerale";
                objTemp.dataId = "visuraCameraleInput";
                objTemp.puploadHandler = this.handleUpload.bind(this, "visuraCamerale");
                objTemp.code = "DOC_8_14";
                objTemp.uploadedList = [];
                objTemp.showError = false;
                // this.fileUploadConfigs.push(objTemp);
            }
        }
        if (this.userType == "CONDOMINIO") {
            const conf = this.fileUploadConfigs.find((c) => c.name === "verbNominaAmm");
            if (!conf) {
                var objTemp = {};
                objTemp.label = this.labels.minutes;
                objTemp.name = "verbNominaAmm";
                objTemp.dataId = "verbNominaAmmInput";
                objTemp.uploadHandler = this.handleUpload.bind(this, "verbNominaAmm");
                objTemp.code = "DOC_11_13";
                objTemp.uploadedList = [];
                objTemp.showError = false;
                this.fileUploadConfigs.push(objTemp);
            }
        }

        if (this.ulterioriDettagliObject.tipoAllaccio == "A") {
            const conf = this.fileUploadConfigs.find((c) => c.name === "certFossaBio");
            if (!conf) {
                var objTemp = {};
                objTemp.label = this.labels.septicTank;
                objTemp.name = "certFossaBio";
                objTemp.dataId = "certFossaBioInput";
                objTemp.uploadHandler = this.handleUpload.bind(this, "certFossaBio");
                objTemp.code = "DOC_3_4";
                objTemp.uploadedList = [];
                objTemp.showError = false;
                objTemp.requiredDocument = true;
                this.fileUploadConfigs.push(objTemp);
            }
        }
        if (this.ulterioriDettagliObject.tipoScarocoApi == "AT_RFIND") {
            const conf = this.fileUploadConfigs.find((c) => c.name === "autorizzazioneAUA");
            if (!conf) {
                var objTemp = {};
                objTemp.label = this.labels.aua;
                objTemp.name = "autorizzazioneAUA";
                objTemp.dataId = "autorizzazioneAUAInput";
                objTemp.uploadHandler = this.handleUpload.bind(this, "autorizzazioneAUA");
                objTemp.code = "DOC_30_15";
                objTemp.uploadedList = [];
                objTemp.showError = false;
                objTemp.requiredDocument = true;
                this.fileUploadConfigs.push(objTemp);
            }
        }
    }
}