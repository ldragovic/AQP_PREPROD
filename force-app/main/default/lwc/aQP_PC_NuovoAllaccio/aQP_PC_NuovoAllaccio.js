import { LightningElement, api } from "lwc";
import getContractByNumber from "@salesforce/apex/AQP_PC_ProcessiController.getContractVoltura";
import saveUbiImpiantoPadre from "@salesforce/apex/AQP_PC_UlterioriDettagli_Utility.saveUbiImpiantoPadre";
import createCase from "@salesforce/apex/AQP_PC_ProcessiController.createCaseNA";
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
import getUserContact from "@salesforce/apex/AQP_PC_ProcessiController.getUserMainContact";
import USER_ID from "@salesforce/user/Id";
import { showLwrToast as showCentralizedToast } from "c/aQP_lwrToastService";
import { NavigationMixin } from "lightning/navigation";
import { withBasePath } from "c/aQP_urlUtils";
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
import LABEL_BP_USCENTE from "@salesforce/label/c.AQP_PC_BP_Uscente";
import LABEL_CA_USCENTE from "@salesforce/label/c.AQP_PC_CA_Uscente";
import LABEL_PROCESS_TITLE from "@salesforce/label/c.AQP_PC_Variazione_Dati_Anagrafici_Title";
import LABEL_NEW_CONNECTION from "@salesforce/label/c.AQP_PC_NEW_CONNECTION";
import LABEL_CHECK_BP_CA from "@salesforce/label/c.AQP_PC_Check_BP_and_CA_data";
import LABEL_MORE_DETAILS from "@salesforce/label/c.AQP_PC_More_Details";
import LABEL_UPLOAD_REQ_DOC from "@salesforce/label/c.AQP_PC_Dom_Step3_Title";
import LABEL_PLANT_LOCATION from "@salesforce/label/c.AQP_PC_Plant_Location_Title";
import LABEL_SCHEDULE_APPOINTMENT from "@salesforce/label/c.AQP_PC_Schedule_an_appointment";
import LABEL_RECAP_DATA from "@salesforce/label/c.AQP_PC_Step4_Title_Recap";
import LABEL_SEARCH_CONTRACT from "@salesforce/label/c.AQP_PC_SearchContract";
import LABEL_TAX_CODE from "@salesforce/label/c.AQP_AssociaBP_Label_CF";
import LABEL_COPY_OF_VALID_ID from "@salesforce/label/c.AQP_PC_Copy_of_valid_ID_document";
import LABEL_MINUTES from "@salesforce/label/c.AQP_PC_Minutes_of_Administrator_Appointment";
import LABEL_SEPTIC_TANK from "@salesforce/label/c.AQP_PC_Certification_of_septic_tank_suitability";
import LABEL_CHAMBER_OF_COMMERCE from "@salesforce/label/c.AQP_PC_Chamber_of_Commerce_Registration_Company_Extract";
import LABEL_PROPERTY_DEED from "@salesforce/label/c.AQP_PC_Property_deed_or_lease_agreement";
import LABEL_CATASTRAL_DATA from "@salesforce/label/c.AQP_PC_Cadastral_Identification_Data_of_the_Property";
import LABEL_AUA from "@salesforce/label/c.AQP_PC_Single_Environmental_Authorization_AUA";
import LABEL_BUILD_PERMIT from "@salesforce/label/c.AQP_PC_Building_permit";
import LABEL_DOC_TYPE_NOT_CONFIGURED from "@salesforce/label/c.AQP_PC_Innovazione_Error_DocumentTypeNotConfigured";
import LABEL_5MB_ERR from "@salesforce/label/c.AQP_PC_Upload_File_Too_Large";
import LABEL_DOCUMENT_UPLDOAD_SUCC from "@salesforce/label/c.AQP_PC_Document_Upload_Success";
import LABEL_DOCUMENT_RMVD_SUCC from "@salesforce/label/c.AQP_PC_Doc_Deleted_Success";
import LABEL_ERR_REMOVE_DOC from "@salesforce/label/c.AQP_PC_Doc_Delete_Error";
import LABEL_TAXONOMY from "@salesforce/label/c.AQP_PC_Recap_Tassonomia";
import LABEL_ADDRESS from "@salesforce/label/c.AQP_PC_Recap_Indirizzo";
import LABEL_CITY from "@salesforce/label/c.AQP_PC_Label_Citta";
import LABEL_POSTAL_CODE from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_Address_PostalCode";
import LABEL_APPOINTMENT_SUMMARY from "@salesforce/label/c.AQP_PC_Appointment_Summary";
import LABEL_APPOINTMENT_DATE from "@salesforce/label/c.AQP_PC_Label_Data_Appuntamento";
import LABEL_TIME_SLOT from "@salesforce/label/c.AQP_PC_Time_Slot";
import LABEL_BP_CA_CREATED_VALIDATION from "@salesforce/label/c.AQP_PC_BP_CA_Created_Validation";
import LABEL_FILL_FIELD_ADDRESS from "@salesforce/label/c.AQP_PC_Please_fill_in_the_address_fields_to_proceed";
import LABEL_SELECT_TIME_SLOT_VALIDATION from "@salesforce/label/c.AQP_PC_Select_Appointment_slot_validation";
import LABEL_ERROR_BOOKING_APPOINTMENT from "@salesforce/label/c.AQP_PC_Error_booking_appointment";
import LABEL_UPLOAD_ID_DOC from "@salesforce/label/c.AQP_PC_Label_Upload_Id_Doc";
import LABEL_DELETE_ALT from "@salesforce/label/c.AQP_PC_Alt_Delete";
import LABEL_UPLOAD_ALL_REQUIRED_DOCS_VALIDATION from "@salesforce/label/c.AQP_PC_Upload_all_required_documents_validation";
import LABEL_APPOINTMENT_UNAVAILABLE from "@salesforce/label/c.AQP_PC_Innovazione_Message_AppointmentUnavailable";
import LABEL_RECAP_BP from "@salesforce/label/c.AQP_PC_Recap_BP";
import LABEL_STEP_BP_CA from "@salesforce/label/c.AQP_PC_Voltura_Step_BpCa";
import LABEL_STEP_UPLOAD_DOCS from "@salesforce/label/c.AQP_PC_Voltura_Step_UploadDocs";
import LABEL_STEP_RECAP from "@salesforce/label/c.AQP_PC_Voltura_Step_Recap";
import LABEL_COPY_VALID_ID_DOC_PAGE_2 from "@salesforce/label/c.AQP_PC_NuovoAllaccio_Copy_of_valid_ID_document_Page2";
import LABEL_DOCUMENTI_INTRO from "@salesforce/label/c.AQP_PC_NuovoAllaccio_Documenti_Intro";
import Description from "@salesforce/schema/Account.Description";

export default class AQP_PC_NuovoAllaccio extends NavigationMixin(LightningElement) {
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
        documentoIdentitaMancante: LABEL_DOCUMENTO_IDENTITA_MANCANTE,
        clickHereButton: LABEL_CLICK_HERE_BUTTON,
        documentoIdentitaCaricato: LABEL_DOCUMENTO_IDENTITA_CARICATO,
        documentoObbligatorio: LABEL_DOCUMENTO_OBBLIGATORIO,
        cartaIdentita: LABEL_DOCUMENTO_IDENTITA,
        cartaIdentita: LABEL_DOCUMENTO_IDENTITA,
        documentoCaricato: LABEL_DOCUMENTO_CARICATO,
        bpUscente: LABEL_BP_USCENTE,
        caUscente: LABEL_CA_USCENTE,
        newConnection: LABEL_NEW_CONNECTION,
        checkBpCa: LABEL_CHECK_BP_CA,
        moreDetails: LABEL_MORE_DETAILS,
        uploadReqDoc: LABEL_UPLOAD_REQ_DOC,
        plantLocation: LABEL_PLANT_LOCATION,
        scheduleAppointment: LABEL_SCHEDULE_APPOINTMENT,
        recapData: LABEL_RECAP_DATA,
        searchContract: LABEL_SEARCH_CONTRACT,
        taxCode: LABEL_TAX_CODE,
        copyValidIdDoc: LABEL_COPY_OF_VALID_ID,
        minutes: LABEL_MINUTES,
        septicTank: LABEL_SEPTIC_TANK,
        chamberOfCommerce: LABEL_CHAMBER_OF_COMMERCE,
        propertyDeed: LABEL_PROPERTY_DEED,
        catastralData: LABEL_CATASTRAL_DATA,
        aua: LABEL_AUA,
        buildPermit: LABEL_BUILD_PERMIT,
        mb5err: LABEL_5MB_ERR,
        documentUploadSucc: LABEL_DOCUMENT_UPLDOAD_SUCC,
        documentRmvdSucc: LABEL_DOCUMENT_RMVD_SUCC,
        errRemoveDoc: LABEL_ERR_REMOVE_DOC,
        taxonomy: LABEL_TAXONOMY,
        address: LABEL_ADDRESS,
        city: LABEL_CITY,
        postalCode: LABEL_POSTAL_CODE,
        appointmentSummary: LABEL_APPOINTMENT_SUMMARY,
        appointmentDate: LABEL_APPOINTMENT_DATE,
        timeSlot: LABEL_TIME_SLOT,
        BpCaValidation: LABEL_BP_CA_CREATED_VALIDATION,
        FillFieldAddress: LABEL_FILL_FIELD_ADDRESS,
        selectTimeSlotValidation: LABEL_SELECT_TIME_SLOT_VALIDATION,
        errorBookingAppointment: LABEL_ERROR_BOOKING_APPOINTMENT,
        uploadIdDoc: LABEL_UPLOAD_ID_DOC,
        deleteAlt: LABEL_DELETE_ALT,
        uploadAllRequiredDocsValidation: LABEL_UPLOAD_ALL_REQUIRED_DOCS_VALIDATION,
        appointmentUnavailableMessage: LABEL_APPOINTMENT_UNAVAILABLE,
        recapBp: LABEL_RECAP_BP,
        stepBpCa: LABEL_STEP_BP_CA,
        stepUploadDocs: LABEL_STEP_UPLOAD_DOCS,
        stepRecap: LABEL_STEP_RECAP,
        documentTypeNotConfigured: LABEL_DOC_TYPE_NOT_CONFIGURED,
        copyValidIdDocPage2: LABEL_COPY_VALID_ID_DOC_PAGE_2,
        documentiIntro: LABEL_DOCUMENTI_INTRO
    };

    //TITOLI E LABEL
    formTitle = this.labels.newConnection;
    pathStepOneLabel = this.labels.checkBpCa;
    pathStepTwoLabel = this.labels.moreDetails;
    pathStepThreeLabel = this.labels.uploadReqDoc;
    pathStepFourLabel = this.labels.plantLocation;
    pathStepFifthLabel = this.labels.scheduleAppointment;
    pathStepSixthLabel = this.labels.recapData;

    //GESTIONE SCHERMATE
    compilazioneForm = true;
    ticketResultMessage;
    isTicketSuccess = false;
    isTicketError = false;
    showInfoContract = false;
    showFooterDetail = false;
    cartaIdentitaCaricata = false;
    isLoading = false;

    //GESTIONE BOZZE
    @api draftCaseId;
    draftCaseNumber;
    draftLastModifiedData;
    draftCaseList = [];
    showModalBozze = false;
    recordList = [];
    contrattoObj = [];
    codiceBp;
    codiceCa;
    bpId;
    contractId;
    caId;
    showContractData = false;
    disableContractButton = false;
    contractButtonLabel = this.labels.searchContract;
    servicePointContratto;
    contactId;

    //INPUT STEP 2
    disabledLettura = false;
    disabledDataLettura = false;
    disabledMatricola = false;
    letturaAnnuaValue;
    dataLetturaValue;
    matricolaContatoreValue;

    //INPUT STEP 3
    gestioneMorositaValue = "ACCETTO";
    showDataAccollo = false;
    dataAccolloValue;
    messaggioMorosita;
    configMorosita;
    gestisciAccollo;
    risultatoMorosita;

    //INPUT STEP 4
    datiAnagraficiBP = [];
    draftBP;
    draftCA;

    //CASE ED INPUTS
    tassonomiaRichiesta = "Contrattualistica - Nuova Somministrazione - Nuovo Allaccio";

    /*GET PER GLI STEPS*/
    currentStep = 1;
    lastStep = 6;
    get currentStepValue() {
        return String(this.currentStep);
    }

    get isFirstStep() {
        return this.currentStep === 1;
    }
    get isBackDisabled() {
        return this.isFirstStep || this.isSecondStep;
    }
    get showNextButton() {
        if (!this.isFirstStep) return true;
        return !!this.draftBP && !!this.draftCA;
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
    get isLastStep() {
        return this.currentStep === this.lastStep;
    }

    get stepTitle() {
        if (this.isFirstStep) return this.labels.stepBpCa;
        if (this.isSecondStep) return this.labels.moreDetails;
        if (this.isThirdStep) return this.labels.stepUploadDocs;
        if (this.isFourthStep) return this.labels.plantLocation;
        if (this.isFifthStep) return this.labels.scheduleAppointment;
        if (this.isSixthStep) return this.labels.stepRecap;
        return "";
    }

    fileUploadConfigs = [
        {
            label: this.labels.taxCode,
            name: "codiceFiscale",
            dataId: "codiceFiscaleInput",
            uploadHandler: this.handleUpload.bind(this, "codiceFiscale"),
            code: "DOC_2_3",
            uploadedList: [],
            showError: false
        },
        {
            label: this.labels.copyValidIdDoc,
            name: "copiaDocRiconoscimento",
            dataId: "copiaDocRiconoscimentoInput",
            uploadHandler: this.handleUpload.bind(this, "copiaDocRiconoscimento"),
            code: "DOC_1_3",
            uploadedList: [],
            showError: false
        },
        {
            label: this.labels.copyValidIdDoc + "pag.2",
            name: "copiaDocRiconoscimento2",
            dataId: "copiaDocRiconoscimento2Input",
            uploadHandler: this.handleUpload.bind(this, "copiaDocRiconoscimento2"),
            code: "DOC_3_3",
            uploadedList: [],
            showError: false
        },
        /*{
            label: "Verbale nomina amministratore",
            name: "verbNominaAmm",
            dataId: "verbNominaAmmInput",
            uploadHandler: this.handleUpload.bind(this, "verbNominaAmm"),
            code: "DOC_13_11",
            uploadedList: [],
            showError: false
        },
        {
            label: this.labels.septicTank,
            name: "certFossaBio",
            dataId: "certFossaBioInput",
            uploadHandler: this.handleUpload.bind(this, "certFossaBio"),
            code: "DOC_4_3",
            uploadedList: [],
            showError: false
        },
        {
            label: this.labels.chamberOfCommerce,
            name: "iscrCamCommercio",
            dataId: "iscrCamCommercioInput",
            uploadHandler: this.handleUpload.bind(this, "iscrCamCommercio"),
            code: "DOC_14_08", //NON SO IL CODICE QUINDI ALTRO
            uploadedList: [],
            showError: false
        },*/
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
        /* {
            label: "Autorizzazione Unica Ambientale (AUA)",
            name: "autorizzazioneAUA",
            dataId: "autorizzazioneAUAInput",
            uploadHandler: this.handleUpload.bind(this, "autorizzazioneAUA"),
            code: "DOC_15_30",
            uploadedList: [],
            showError: false
        }, */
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
    // Data Richiesta: 20260402 - 20260402_revisione Testi MyAqp_02042026.md - Item 20A
    get sortedFileUploadConfigs() {
        return [...this.fileUploadConfigs]
            .filter((conf) => !["DOC_1_3", "DOC_3_3"].includes(conf.code))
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
                        this.showLwrToast(this.labels.toastTitleError, this.labels.mb5err, "error");
                        continue;
                    }
                    accepted.push({ name: f.name, documentId: f.documentId });
                } catch (e) {}
            }

            if (accepted.length) {
                conf.uploadedList = [accepted[accepted.length - 1]];
                conf.isDisabled = true;
                this.fileUploadConfigs = [...this.fileUploadConfigs];
                this.showLwrToast(this.labels.toastTitleSuccess, this.labels.documentUploadSucc, "success");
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

    // Data Richiesta: 20260402 - 20260402_Dettaglio_ISSUE_02042026.md - Item 22
    applyProfileIdentityDocumentToConfigs() {
        const profileDocument = this.uploadedCartaIdentitaDocument?.[0];
        if (!profileDocument) {
            return;
        }

        this.fileUploadConfigs.forEach((conf) => {
            if (!["DOC_1_3", "DOC_3_3"].includes(conf.code)) {
                return;
            }

            if (!conf.uploadedList?.length) {
                conf.uploadedList = [
                    {
                        name: profileDocument.name || conf.label,
                        documentId: profileDocument.documentId
                    }
                ];
            }
            conf.isDisabled = true;
        });
        this.fileUploadConfigs = [...this.fileUploadConfigs];
    }

    // Data Richiesta: 20260402 - 20260402_Dettaglio_ISSUE_02042026.md - Item 22
    async syncProfileIdentityDocuments(uploadedDocumentTypes = []) {
        const profileDocument = this.uploadedCartaIdentitaDocument?.[0];
        if (!this.draftCaseId || !profileDocument?.documentId) {
            this.applyProfileIdentityDocumentToConfigs();
            return;
        }

        const alreadyUploadedDocumentTypes = new Set(uploadedDocumentTypes);
        for (const conf of this.fileUploadConfigs) {
            if (!["DOC_1_3", "DOC_3_3"].includes(conf.code)) {
                continue;
            }

            if (!conf.uploadedList?.length && !alreadyUploadedDocumentTypes.has(conf.code)) {
                await this.handleDocUpload(profileDocument.documentId, conf.code);
            }
        }

        this.applyProfileIdentityDocumentToConfigs();
    }

    handleDownloadDocument(event) {
        const docId = event.currentTarget?.dataset?.documentId;

        if (docId) {
            const downloadUrl = withBasePath("/sfc/servlet.shepherd/document/download/" + docId);
            window.open(downloadUrl, "_blank");
        }
    }

    async deleteDocument(fileRecordId) {
        try {
            const result = await deleteFile({
                recordId: fileRecordId,
                caseId: this.draftCaseId
            }); // Boolean da Apex
            this.showLwrToast(this.labels.toastTitleSuccess, this.labels.documentRmvdSucc, "success");
            return result === true;
        } catch (error) {
            console.log("deleteDocument ERROR : ", JSON.stringify(error));
            this.showLwrToast(this.labels.toastTitleError, this.labels.errRemoveDoc, "error");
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

    // Data Richiesta: 20260402 - 20260402_Dettaglio_ISSUE_02042026.md - Item 28
    get isNextDisabled() {
        if (this.isFirstStep) {
            return !this.draftBP || !this.draftCA;
        }

        if (this.isSecondStep) {
            const ultDettComponent = this.template?.querySelector("c-a-q-p_-p-c_-nuovo-allaccio_-ult-dett");
            if (ultDettComponent?.showAllaccioPadre && !ultDettComponent?.isAllaccioFiglio) {
                return true;
            }
        }

        return false;
    }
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

    currentUserId = USER_ID;
    confermaInput;
    fieldInputMap = [];
    uploadedPhotoDocument = [];
    uploadedCartaIdentitaDocument = [];

    scrollTopOfThePage() {
        window.scrollTo({ top: 0, behavior: "smooth" });
    }

    //--------------------UI METHODS E WIZARD NAVIGATION---------------------------
    async handleNext() {
        this.scrollTopOfThePage();
        var valid = await this.getFormDataByStep();
        if (valid === true) {
            // SALVO BOZZA AD OGNI AVANTI
            await this.withLoading(async () => {
                if (this.isSecondStep) {
                    this.parentObjCase = undefined;
                }
                await this.saveDraft();
                if (this.isSixthStep === false) {
                    //GESTISCO LA CARTA IDENTITA
                    if (this.cartaIdentitaCaricata === false) {
                        await this.handleCartaIdentita();
                    }
                } else {
                    await this.createTicket();
                }

                this.currentStep = this.currentStep + 1;
                if (this.isFourthStep && this.parentObjCase != undefined) {
                    this.currentStep = this.currentStep + 1;
                }
                if (this.isThirdStep) {
                    this.checkDocumenti();
                }
                if (this.isSixthStep === true) {
                    //await this.saveDraft();
                    var result = await getDettagliRecap({ caseId: this.draftCaseId });
                    if (result) {
                        // Data Richiesta: 20260421 - 20260414_Dettaglio_ISSUE_14042026.md - Item 83
                        if (result.app != null) this.objAppuntamento = result.app;
                        if (result.UbiImp != null) this.ubiObject = result.UbiImp;
                    }
                    this.fieldInputMap = this.popolateDataRecap();
                    console.log("Dati raccolti: ", JSON.stringify(this.fieldInputMap));
                } else if (this.isLastStep === true) {
                    console.log("Sto a next del ultimo creazione");
                }
            });
        } else {
            console.log("VALIDAZIONI NON SUPERATE");
        }
    }

    async getFormDataByStep() {
        let validationPassed = true;

        if (this.isFirstStep === true) {
            validationPassed = this.validateStepOne();
        } else if (this.isSecondStep === true) {
            validationPassed = await this.validateStepTwo();
        } else if (this.isThirdStep === true) {
        } else if (this.isFourthStep === true) {
            validationPassed = await this.validateStepFour();
        } else if (this.isFifthStep === true) {
            validationPassed = await this.validateStepFifth();
        }

        return validationPassed;
    }

    checkDocumenti() {
        /*,
        {
            label: "Certificaz. Idoneità fossa biologica",
            name: "certFossaBio",
            dataId: "certFossaBioInput",
            uploadHandler: this.handleUpload.bind(this, "certFossaBio"),
            code: "DOC_4_3",
            uploadedList: [],
            showError: false
        },
        {
           
        } */

        if (this.userType == "IMPRESA") {
            const conf = this.fileUploadConfigs.find((c) => c.name === "iscrCamCommercio");
            if (!conf) {
                var objTemp = {};
                objTemp.label = this.labels.chamberOfCommerce;
                objTemp.name = "iscrCamCommercio";
                objTemp.dataId = "iscrCamCommercioInput";
                objTemp.uploadHandler = this.handleUpload.bind(this, "iscrCamCommercio");
                objTemp.code = "DOC_8_14";
                objTemp.uploadedList = [];
                objTemp.showError = false;
                this.fileUploadConfigs.push(objTemp);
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
                this.fileUploadConfigs.push(objTemp);
            }
        }
        if (this.ulterioriDettagliObject.tipoScarico == "AT_RFIND") {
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
                this.fileUploadConfigs.push(objTemp);
            }
        }
    }

    handlePrevious() {
        this.scrollTopOfThePage();
        if (this.currentStep === 1) {
            this.isPreviousDisabled = true;
        } else {
            this.currentStep = this.currentStep - 1;
            if (this.isFourthStep && this.parentObjCase != undefined) {
                this.currentStep = this.currentStep - 1;
            }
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
            await this.getCartaIdentitaUtente();
            await this.getContactApex();
        });
    }
    userType;

    userContactPhone;
    userContactEmail;
    async getContactApex() {
        try {
            const contactInfo = await getUserContact();
            if (contactInfo) {
                this.contactId = contactInfo.Id;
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
            }
        } catch (error) {
            console.log("ERROR: ", error);
        }
    }

    //-------------------METODI APEX (RIFATTI)-----------------------------------
    async createCaseApex(caseJson) {
        try {
            const result = await createCase({
                allFieldJson: JSON.stringify(caseJson),
                caseId: this.draftCaseId,
                tassonomiaName: this.tassonomiaRichiesta,
                flagNonConcordato: this.flagNonConcordato
            });

            this.draftCaseNumber = result.CaseNumber;
            this.draftCaseId = result.Id;
            this.compilazioneForm = false;
            //this.currentStep = 4;
            this.ticketResultMessage = this.labels.ticketCreated + " " + this.draftCaseNumber; // Data Richiesta: 20260409 - 20260409_Revisione Testi MyAQP_09042026.md - Item 12
            this.isTicketSuccess = true;
            this.isTicketError = false;

            return result;
        } catch (error) {
            this.isTicketError = true;
            this.isTicketSuccess = false;
            this.ticketResultMessage = this.labels.ticketCreateError;
            this.compilazioneForm = false;
            // this.currentStep = 4;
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

                const descriptionInfo = (item.Account != undefined ? item.Account?.Name : "") + "  " + " Contratto: " + (item.AQP_Contract__r != undefined ? item.AQP_Contract__r.AQP_Numero_Contratto__c : "");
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

            console.log("CASE Parameter: ", JSON.stringify(result.AQP_PC_Input_Parameters__c));
            this.draftCaseNumber = result.CaseNumber;
            this.draftLastModifiedData = result.LastModifiedDate;

            if (result.AQP_PC_Input_Parameters__c) {
                let draftSavedData = JSON.parse(result?.AQP_PC_Input_Parameters__c);

                if (draftSavedData) {
                    this.bpId = draftSavedData?.Bp?.Id;
                    this.caId = draftSavedData?.CA?.Id;
                    this.draftBP = draftSavedData?.Bp;
                    this.draftCA = draftSavedData?.CA;
                    this.objAppuntamento = draftSavedData.Appuntamento;
                    this.ubicazioneMapObject = draftSavedData.UbicazioneImpianto;
                    this.flagNonConcordato = draftSavedData.flagNonConcordato;
                    this.currentStep = this.checkIsNullField(draftSavedData?.StepCorrente) ? 1 : draftSavedData.StepCorrente;
                    this.ulterioriDettagliObject = draftSavedData.UlterioriDettagli;
                    this.parentObjCase = draftSavedData.Parent;
                    /*if (this.isThirdStep) {
                        this.checkDocumenti();
                    }*/

                    if (!this.checkIsNullField(draftSavedData.documentiRichiesti)) {
                        this.fileUploadConfigs = this.rebuildFileUploadConfigs(draftSavedData.documentiRichiesti);
                    }
                    //this.fileUploadConfigs = this.checkIsNullField(draftSavedData.documentiRichiesti) ? this.fileUploadConfigs : draftSavedData.documentiRichiesti;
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
        const caseJson = this.createCaseJson();
        await this.createCaseApex(caseJson);
    }

    addZeroDate(x) {
        x = parseInt(x);
        return x < 10 ? "0" + x : "" + x;
    }

    popolateDataRecap() {
        var dataAppuntamento;
        var fasciaOraria;
        if (!this.flagNonConcordato && this.objAppuntamento) {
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
        var recapData;
        if (this.flagNonConcordato) {
            recapData = [
                {
                    sectionName: { label: this.labels.dateRecapInfo },
                    sectionFields: [
                        { label: this.labels.taxonomy, value: this.tassonomiaRichiesta },
                        {
                            label: this.labels.recapBp,
                            value: this.draftBP?.Name
                        }
                    ]
                },
                {
                    sectionName: { label: this.labels.plantLocation },
                    sectionFields: [
                        { label: this.labels.address, value: this.ubiObject.AQP_Via__c + " n. " + this.ubiObject.Civico__c },
                        // Data Richiesta: 20260421 - 20260414_Dettaglio_ISSUE_14042026.md - Item 83
                        { label: this.labels.city, value: this.ubiObject.AQP_Localita__c || this.ubiObject.AQP_Localita_Abitato__c }
                        //{ label: this.labels.postalCode, value: this.ubiObject.AQP_CAP__c }
                    ]
                },
                {
                    sectionName: { label: this.labels.appointmentSummary },
                    sectionFields: [{ label: this.labels.appointmentDate, value: this.labels.appointmentUnavailableMessage }]
                }
            ];
        } else {
            recapData = [
                {
                    sectionName: { label: this.labels.dateRecapInfo },
                    sectionFields: [
                        { label: this.labels.taxonomy, value: this.tassonomiaRichiesta },
                        {
                            label: this.labels.recapBp,
                            value: this.draftBP?.Name
                        }
                    ]
                },
                {
                    sectionName: { label: this.labels.plantLocation },
                    sectionFields: [
                        { label: this.labels.address, value: this.ubiObject.AQP_Via__c + " n. " + this.ubiObject.Civico__c },
                        // Data Richiesta: 20260421 - 20260414_Dettaglio_ISSUE_14042026.md - Item 83
                        { label: this.labels.city, value: this.ubiObject.AQP_Localita__c || this.ubiObject.AQP_Localita_Abitato__c }
                        //{ label: this.labels.postalCode, value: this.ubiObject.AQP_CAP__c }
                    ]
                },
                {
                    sectionName: { label: this.labels.appointmentSummary },
                    sectionFields: [
                        { label: this.labels.appointmentDate, value: dataAppuntamento },
                        { label: this.labels.timeSlot, value: fasciaOraria }
                    ]
                }
            ];
        }
        return recapData;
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

    checkIsNullField(fieldValue) {
        return fieldValue === null || fieldValue === undefined || fieldValue === "";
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
            state: "documenti"
        });
    }

    resetValidations() {
        this.template.querySelectorAll("lightning-input, lightning-textarea, lightning-combobox").forEach((inp) => {
            inp.setCustomValidity("");
            inp.reportValidity();
        });
    }

    validateStepOne() {
        if (!this.draftBP || !this.draftCA) {
            this.showLwrToast(this.labels.toastTitleWarning, this.labels.BpCaValidation, "warning");
            return false;
        }
        return true;
    }

    ulterioriDettagliObject = {};
    parentObjCase;
    isAllaccioFiglio;

    async validateStepTwo() {
        const ultDettComponent = this.template.querySelector("c-a-q-p_-p-c_-nuovo-allaccio_-ult-dett");
        var isValid = await ultDettComponent.validateUltDett();
        this.isAllaccioFiglio = ultDettComponent.isAllaccioFiglio;
        if (this.isAllaccioFiglio) {
            this.parentObjCase = ultDettComponent.nuovoAllaccioCasePadreObj;
            var result = await saveUbiImpiantoPadre({ caseId: this.draftCaseId, parentId: this.parentObjCase.Id });
            if (result == "KO") {
                this.isAllaccioFiglio = false;
                //che faccio?
            }
        } else {
            this.parentObjCase = undefined;
        }
        if (ultDettComponent) {
            var ultDett = ultDettComponent.getDataForVoltura();
            var objDett = {};
            objDett.tipoScarico = ultDett.AQP_Tipo_di_scarico__c;
            objDett.tipoAllaccio = ultDett.AQP_Tipo_allaccio_da_realizzare__c;
            this.ulterioriDettagliObject = objDett;
        }
        return isValid;
        //return true;
    }

    validateStepThree() {
        //DOCUMENTI
        let validateStepThree = true;
        //NON CI SONO DOCUMENTI OBBLIGATORI PER IL PROCESSO DI NUOVO ALLACCIO

        //CHECK CARTA IDENTITA
        if (this.checkIsNullField(this.uploadedCartaIdentitaDocument) || this.uploadedCartaIdentitaDocument.length === 0) {
            validateStepThree = false;
        }

        if (!validateStepThree) {
            this.showLwrToast(this.labels.toastTitleError, this.labels.uploadAllRequiredDocsValidation, "error");
        }

        return validateStepThree;
    }

    ubiObject = {};
    ubicazioneMapObject = {};
    async validateStepFour() {
        const ubiImp = this.template.querySelector("c-a-q-p_-verifica-punto-map");
        var objUbi = ubiImp.getData();
        this.ubiObject = objUbi;
        this.ubicazioneMapObject = objUbi;
        if (this.checkIsNullField(objUbi.city) || this.checkIsNullField(objUbi.num) || this.checkIsNullField(objUbi.address)) {
            this.showLwrToast(this.labels.toastTitleError, this.labels.FillFieldAddress, "error");
            return false;
        }
        var result = await ubiImp.saveData();
        if (result.esito == "OK") {
            return true;
        } else {
            this.showLwrToast(this.labels.toastTitleError, result.errorMessage, "error");
            return false;
        }
        return true;
    }

    flagNonConcordato = false;
    async validateStepFifth() {
        const presaApp = this.template.querySelector("c-a-q-p_-p-c_-presa-appuntamento");
        var dataApp = presaApp.getData();
        if (dataApp.slot == undefined && !dataApp.flagNonConcordato) {
            this.showLwrToast(this.labels.toastTitleError, this.labels.selectTimeSlotValidation, "error");
            return false;
        }
        this.flagNonConcordato = dataApp.flagNonConcordato;
        if (!dataApp.flagNonConcordato) {
            var result = await presaApp.saveData();
            if (this.checkIsNullField(result)) {
                this.showLwrToast(this.labels.toastTitleError, this.labels.errorBookingAppointment, "error");

                return false;
            } else {
                this.objAppuntamento = result;
            }
        }
        return true;
    }

    objAppuntamento;
    //------------------DRAFT OPERATION HANDLERS------------------//

    createCaseJson() {
        var currentStep = this.currentStep;
        if (!this.isSixthStep && !(this.isThirdStep && this.parentObjCase != undefined)) {
            currentStep = currentStep + 1;
        }
        const caseJson = {
            Case: {
                Subject: "Richiesta di nuovo allaccio",
                Origin: getCaseOrigin(),
                Description: "Richiesta di nuovo allaccio",
                AccountId: this.draftBP?.Id,
                ContactId: this.contactId,
                AQP_Email_Ricontatto__c: this.userContactEmail,
                AQP_Numero_Ricontatto__c: this.userContactPhone,
                AQP_BillingAccount__c: this.draftCA?.Id,
                AQP_Customer_account_entrante__c: this.draftCA?.Id,
                AQP_Macrocategoria__c: "Contrattualistica",
                AQP_Categoria__c: "Nuova Somministrazione",
                AQP_Sottocategoria__c: "Nuovo Allaccio",
                ParentId: this.parentObjCase?.Id != undefined ? this.parentObjCase?.Id : null,
                Parent: this.parentObjCase != undefined ? this.parentObjCase : null,
                AQP_PC_Input_Parameters__c: JSON.stringify({
                    Bp: this.draftBP,
                    CA: this.draftCA,
                    StepCorrente: currentStep,
                    flagNonConcordato: this.flagNonConcordato,
                    Appuntamento: this.objAppuntamento,
                    UbicazioneImpianto: this.ubicazioneMapObject,
                    UlterioriDettagli: this.ulterioriDettagliObject,
                    ParentId: this.parentObjCase?.Id,
                    Parent: this.parentObjCase,
                    documentiRichiesti: this.fileUploadConfigs
                })
            }
        };

        return caseJson;
    }

    async saveDraft() {
        if (this.isFourthStep === false && this.isFifthStep == false) {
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
            // Data Richiesta: 20260402 - 20260402_Dettaglio_ISSUE_02042026.md - Item 22
            await this.syncProfileIdentityDocuments();
            if (this.isSixthStep === true) {
                var result = await getDettagliRecap({ caseId: this.draftCaseId });
                if (result) {
                    // Data Richiesta: 20260421 - 20260414_Dettaglio_ISSUE_14042026.md - Item 83
                    if (result.app != null) this.objAppuntamento = result.app;
                    if (result.UbiImp != null) this.ubiObject = result.UbiImp;
                }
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
            try {
                await handleUpload({
                    contentDocumentId: docCartaId,
                    caseId: this.draftCaseId,
                    documentType: "DOC_1_3"
                });
                this.cartaIdentitaCaricata = true;
                // Data Richiesta: 20260402 - 20260402_Dettaglio_ISSUE_02042026.md - Item 22
                await this.syncProfileIdentityDocuments(["DOC_1_3"]);
            } catch (error) {
                this.cartaIdentitaCaricata = false;
            }
        }
    }

    //************************METODI PROCESSO*************************** */

    async handleWizardResult(event) {
        console.log("EVENT DETAIL ", JSON.stringify(event.detail));
        try {
            if (event.detail != null && event.detail != undefined) {
                const accountMap = event.detail;
                console.log("MAPPA: ", JSON.stringify(accountMap));
                if (accountMap) {
                    this.draftBP = accountMap.BP;
                    this.draftCA = accountMap.CA;
                }
            }
        } catch (error) {
            console.log("ERRORE: ", JSON.stringify(error));
        }
    }
}