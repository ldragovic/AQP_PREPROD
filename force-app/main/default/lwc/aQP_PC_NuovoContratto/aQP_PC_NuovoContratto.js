import { LightningElement, api } from "lwc";

import createDraftCase from "@salesforce/apex/AQP_PC_ProcessiController.createCaseBozza";
import updateDraftCase from "@salesforce/apex/AQP_PC_ProcessiController.updateCaseBozza";
import getDraftCaseList from "@salesforce/apex/AQP_PC_ProcessiController.getCaseBozza";
import createCase from "@salesforce/apex/AQP_PC_ProcessiController.createCaseNC";
import getBozzaInfo from "@salesforce/apex/AQP_PC_ProcessiController.getCaseInfo";
import deleteCaseBozza from "@salesforce/apex/AQP_PC_ProcessiController.deleteDraft";
import deleteFile from "@salesforce/apex/AQP_PC_ProcessiController.deleteUploadedFile";
import handleUpload from "@salesforce/apex/AQP_PC_ProcessiController.restrictFileUpload";
import getCartaIdentitaApex from "@salesforce/apex/AQP_PC_ProcessiController.getDocumentoRiconoscimento";
import getAttachedFilesApex from "@salesforce/apex/AQP_PC_ProcessiController.getAttachedDocumentByChecklist";
import getUserContact from "@salesforce/apex/AQP_PC_ProcessiController.getUserMainContact";
import getEstrattoConto from "@salesforce/apexContinuation/AQP_SchedaClienteWrapperController.getMashupData";
import getInfoMorosita from "@salesforce/apex/AQP_warningMorositaClass.getInfoMorosita";

import checkNuovoAllaccio from "@salesforce/apex/AQP_PC_ProcessiController.checkNuovoAllaccio";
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
import LABEL_BP_USCENTE from "@salesforce/label/c.AQP_PC_BP_Uscente";
import LABEL_CA_USCENTE from "@salesforce/label/c.AQP_PC_CA_Uscente";
import LABEL_DOCUMENTI_NON_RICHIESTI from "@salesforce/label/c.AQP_PC_Documenti_NC_OK";
import LABEL_PROCESS_TITLE from "@salesforce/label/c.AQP_PC_Variazione_Dati_Anagrafici_Title";
import LABEL_NEW_CONTRACT from "@salesforce/label/c.AQP_PC_NEW_CONTRACT";
import LABEL_ENTER_CONNECTION_DETAIL from "@salesforce/label/c.AQP_PC_Enter_new_connection_details";
import LABEL_PERSONAL_INFORMATION from "@salesforce/label/c.AQP_PC_Enter_Personal_Information";
import LABEL_MORE_DETAILS from "@salesforce/label/c.AQP_PC_More_Details";
import LABEL_UPLOAD_REQ_DOC from "@salesforce/label/c.AQP_PC_Step3_Title_UploadDocs";
import LABEL_RECAP_DATA from "@salesforce/label/c.AQP_PC_Dom_Step4_Title";
import LABEL_TAX_OR_VAT_CODE from "@salesforce/label/c.AQP_AssociaBP_Label_CF_PIVA";
import LABEL_PROPERTY_LEED from "@salesforce/label/c.AQP_PC_Property_deed_or_lease_agreement";
import LABEL_DOCUMENT_TYPE_NOT_CONF from "@salesforce/label/c.AQP_PC_Document_type_not_configured_for";
import LABEL_5MB_ERR from "@salesforce/label/c.AQP_PC_Upload_File_Too_Large";
import LABEL_DOC_UPLOAD_SUCCESS from "@salesforce/label/c.AQP_PC_Document_Upload_Success";
import LABEL_DOC_REMOVED_SUCCESS from "@salesforce/label/c.AQP_PC_Doc_Deleted_Success";
import LABEL_ERROR_WHILE_REMOVE_DOC from "@salesforce/label/c.AQP_PC_Doc_Delete_Error";
import LABEL_TAXONOMY from "@salesforce/label/c.AQP_PC_Label_Tassonomia";
import LABEL_BP from "@salesforce/label/c.AQP_PC_Recap_BP";
import LABEL_NEW_CONN_TICKET from "@salesforce/label/c.AQP_PC_New_Connection_Ticket";
import LABEL_MUST_SELECT_CONNECTION_TICKET from "@salesforce/label/c.AQP_PC_Must_select_a_valid_connection_ticket";
import LABEL_BP_CA_MUST_BE_CREATED from "@salesforce/label/c.AQP_PC_BP_CA_Created_Validation";
import LABEL_FILL_REQ_DOC from "@salesforce/label/c.AQP_PC_Upload_all_required_documents_validation";
import LABEL_ERROR_SEARCHING_CONN_TICKET from "@salesforce/label/c.AQP_PC_Error_Searching_connection_ticket";
import LABEL_NEW_CONN_TICKET_NUMBER from "@salesforce/label/c.AQP_PC_New_connection_ticket_number";
import LABEL_VERIFY_CONN_TICKET from "@salesforce/label/c.AQP_PC_Verify_new_connection_ticket_consistency";
import LABEL_OPEN_CHILD_NEW_CONN from "@salesforce/label/c.AQP_PC_Open_Child_New_Connection_Ticket";
import LABEL_DELETE from "@salesforce/label/c.AQP_PC_Alt_Delete";
import LABEL_UPLOAD_ID_DOC from "@salesforce/label/c.AQP_PC_Label_Upload_Id_Doc";
import LABEL_ENTER_BP_CA_DETAIL from "@salesforce/label/c.AQP_PC_BP_and_CA_details";
import LABEL_FILL_DETAILS from "@salesforce/label/c.AQP_PC_Fill_in_additional_details";
import LABEL_SPECIFY_NEW_CONN_DETAIL from "@salesforce/label/c.AQP_PC_Specify_the_new_connection_and_plant_location";
import LABEL_RECAP_DATA_TITLE from "@salesforce/label/c.AQP_PC_Recap_Title";
import Description from "@salesforce/schema/Account.Description";
import LABEL_SEPTIC_TANK from "@salesforce/label/c.AQP_PC_Certification_of_septic_tank_suitability";
import LABEL_CHAMBER_OF_COMMERCE from "@salesforce/label/c.AQP_PC_Chamber_of_Commerce_Registration_Company_Extract";
import LABEL_PROPERTY_DEED from "@salesforce/label/c.AQP_PC_Property_deed_or_lease_agreement";
import LABEL_CATASTRAL_DATA from "@salesforce/label/c.AQP_PC_Cadastral_Identification_Data_of_the_Property";
import LABEL_AUA from "@salesforce/label/c.AQP_PC_Single_Environmental_Authorization_AUA";
import LABEL_NC_SUBTITLE from "@salesforce/label/c.AQP_PC_NC_Subtitle"; // Data Richiesta: 20260409 - 20260409_Revisione Testi MyAQP_09042026.md - Item 2

export default class AQP_PC_NuovoContratto extends NavigationMixin(LightningElement) {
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
        documentiOk: LABEL_DOCUMENTI_NON_RICHIESTI,
        newContract: LABEL_NEW_CONTRACT,
        newConnectionDetail: LABEL_ENTER_CONNECTION_DETAIL,
        personalInformation: LABEL_PERSONAL_INFORMATION,
        moreDetails: LABEL_MORE_DETAILS,
        uploadReqDoc: LABEL_UPLOAD_REQ_DOC,
        recap: LABEL_RECAP_DATA,
        taxORVat: LABEL_TAX_OR_VAT_CODE,
        propertyLeed: LABEL_PROPERTY_LEED,
        docTypeNotConfig: LABEL_DOCUMENT_TYPE_NOT_CONF,
        mb5: LABEL_5MB_ERR,
        docUploadSuccess: LABEL_DOC_UPLOAD_SUCCESS,
        docRemovedSuccess: LABEL_DOC_REMOVED_SUCCESS,
        errorWhileRemoveDoc: LABEL_ERROR_WHILE_REMOVE_DOC,
        taxonomy: LABEL_TAXONOMY,
        bp: LABEL_BP,
        newConnTicket: LABEL_NEW_CONN_TICKET,
        mustSelectConnectionTicket: LABEL_MUST_SELECT_CONNECTION_TICKET,
        bpCaMustBeCreated: LABEL_BP_CA_MUST_BE_CREATED,
        fillReqDoc: LABEL_FILL_REQ_DOC,
        errorSearchingConnTicket: LABEL_ERROR_SEARCHING_CONN_TICKET,
        newConnectionTicketNumber: LABEL_NEW_CONN_TICKET_NUMBER,
        verifyConnTicket: LABEL_VERIFY_CONN_TICKET,
        openChildNewConn: LABEL_OPEN_CHILD_NEW_CONN,
        delete: LABEL_DELETE,
        uploadIdDoc: LABEL_UPLOAD_ID_DOC,
        enterBPCA: LABEL_ENTER_BP_CA_DETAIL,
        fillDetails: LABEL_FILL_DETAILS,
        specifyNewConnDetail: LABEL_SPECIFY_NEW_CONN_DETAIL,
        recpaDataTitle: LABEL_RECAP_DATA_TITLE,
        septicTank: LABEL_SEPTIC_TANK,
        chamberOfCommerce: LABEL_CHAMBER_OF_COMMERCE,
        propertyDeed: LABEL_PROPERTY_DEED,
        catastralData: LABEL_CATASTRAL_DATA,
        aua: LABEL_AUA,
        ncSubtitle: LABEL_NC_SUBTITLE // Data Richiesta: 20260409 - 20260409_Revisione Testi MyAQP_09042026.md - Item 2
    };

    //TITOLI E LABEL
    formTitle = this.labels.newContract;
    pathStepOneLabel = this.labels.newConnectionDetail;
    pathStepTwoLabel = this.labels.personalInformation;
    pathStepThreeLabel = this.labels.moreDetails;
    pathStepFourLabel = this.labels.uploadReqDoc;
    pathStepFifthLabel = this.labels.recap;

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
    servicePointContratto;
    contactId;

    //INPUT STEP 1
    datiAnagraficiBP = [];
    wizAnagraficaBP;
    wizAnagraficaCA;

    //CASE ED INPUTS
    tassonomiaRichiesta = "Contrattualistica - Nuova Somministrazione - Nuovo Contratto";

    /*GET PER GLI STEPS*/
    currentStep = 1;
    lastStep = 5;
    get currentStepValue() {
        return String(this.currentStep);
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
        if (this.isFirstStep) return this.labels.newConnectionDetail;
        if (this.isSecondStep) return this.labels.enterBPCA;
        // Data Richiesta: 20260403 - 20260403_Revisione Testi MyAqp_03042026.md - Item 14
        /* RIMOSSO - titolo step 3 nascosto
        if (this.isThirdStep) return this.labels.fillDetails;
        */
        if (this.isThirdStep) return "";
        // Data Richiesta: 20260403 - 20260403_Revisione Testi MyAqp_03042026.md - Item 15
        /* RIMOSSO - titolo step 4 nascosto
        if (this.isFourthStep) return this.labels.specifyNewConnDetail;
        */
        if (this.isFourthStep) return "";
        // Data Richiesta: 20260403 - 20260403_Revisione Testi MyAqp_03042026.md - Item 16
        /* RIMOSSO - titolo step 5 nascosto
        if (this.isFifthStep) return this.labels.uploadReqDoc;
        */
        if (this.isFifthStep) return "";
        if (this.isSixthStep) return this.labels.recpaDataTitle;
        return "";
    }

    fileUploadConfigs = [
        {
            label: this.labels.taxORVat,
            name: "codiceFiscale",
            dataId: "codiceFiscaleInput",
            uploadHandler: this.handleUpload.bind(this, "codiceFiscale"),
            code: "DOC_2_3",
            uploadedList: [],
            showError: false,
            requiredDocument: true
        },
        {
            label: this.labels.propertyLeed,
            name: "contrattoLocazione",
            dataId: "contrattoLocazioneInput",
            uploadHandler: this.handleUpload.bind(this, "contrattoLocazione"),
            code: "DOC_3_1",
            uploadedList: [],
            showError: false,
            requiredDocument: true
        }
    ];

    async handleUpload(category, event) {
        const conf = this.fileUploadConfigs.find((c) => c.name === category);
        if (!conf) return;

        const files = event.detail?.files || [];
        if (!files.length) return;

        const tipologiaDocumento = conf.code;
        if (!tipologiaDocumento) {
            this.showLwrToast(this.labels.toastTitleError, `Tipologia documento non configurata per "${conf.label}"`, "error");
            return;
        }

        await this.withLoading(async () => {
            const accepted = [];
            for (const f of files) {
                try {
                    const upRes = await this.handleDocUpload(f.documentId, tipologiaDocumento);
                    if (upRes === "KO") {
                        this.showLwrToast(this.labels.toastTitleError, this.labels.mb5, "error");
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
                this.showLwrToast(this.labels.toastTitleSuccess, this.labels.docUploadSuccess, "success");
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

    handleDownloadDocument(event) {
        const docId = event.currentTarget?.dataset?.documentId;
        const baseUrl = window.location.origin;

        if (docId) {
            const downloadUrl = baseUrl + "/sfc/servlet.shepherd/document/download/" + docId;
            window.open(downloadUrl, "_blank");
        }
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
            this.showLwrToast(this.labels.toastTitleError, this.labels.errorWhileRemoveDoc, "error");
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
            if (this.isFifthStep === false) {
                await this.withLoading(async () => {
                    //GESTISCO LA CARTA IDENTITA
                    if (this.cartaIdentitaCaricata === false) {
                        await this.handleCartaIdentita();
                    }
                    //CHECK ELEGIB BLOCCANTE PROCESSO - SE NON PASSATO NON SALVO NEANCHE RICHIESTA BOZZA
                    if (this.isFirstStep === true) {
                    } else if (this.isSecondStep === true) {
                    } else if (this.isThirdStep) {
                        this.checkDocumenti();
                    } else if (this.isFourthStep === true) {
                        this.fieldInputMap = this.popolateDataRecap();
                        console.log("Dati raccolti: ", JSON.stringify(this.fieldInputMap));
                    }

                    await this.saveDraft();
                });
            } else {
                await this.withLoading(async () => {
                    await this.createTicket();
                });
            }

            this.currentStep = this.currentStep + 1;

            if (this.isLastStep === true) {
                console.log("Sto a next del ultimo creazione");
            }
        } else {
            console.log("VALIDAZIONI NON SUPERATE");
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

    //--------------------CONNECTED CALLBACK--------------------------
    async connectedCallback() {
        await this.withLoading(async () => {
            await this.getCaseBozza();
            await this.getCartaIdentitaUtente();
            await this.getContactApex();
        });
    }
    userType;

    async getContactApex() {
        try {
            const contactInfo = await getUserContact();
            if (contactInfo) {
                this.contactId = contactInfo.Id;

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

                const descriptionInfo = (item.Account != undefined ? item.Account?.Name : "") + "  " + this.labels.newConnTicket + (item?.Parent?.CaseNumber != undefined ? item.Parent?.CaseNumber : "");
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
                    this.wizAnagraficaBP = draftSavedData?.Bp;
                    this.wizAnagraficaCA = draftSavedData?.CA;
                    this.nuovoAllaccioCase = draftSavedData.CaseNuovoAllaccio;
                    // Data Richiesta: 20260414 - 20260414_Dettaglio_ISSUE_14042026.md - Item 84
                    this.provinciaImpianto = draftSavedData.ProvinciaImpianto;
                    this.bpCoincideAllaccio = draftSavedData.CoincidenzaBP;
                    this.caseNumberAllaccio = draftSavedData.TicketAllaccioNumber;
                    this.ulterioriDettagliObject = draftSavedData.UlterioriDettagli;
                    this.currentStep = this.checkIsNullField(draftSavedData?.StepCorrente) ? 1 : draftSavedData.StepCorrente;
                    // Data Richiesta: 20260420 - analisi-rework-segnalazioni-bsn.md - Item R9
                    // Ricostruisce il recap dai dati live invece di ripristinare dataRecapFinal dalla bozza.
                    // Le bozze salvate con il vecchio codice potevano contenere la sezione "Carica i documenti"
                    // nel recap; questa chiamata garantisce sempre solo la sezione "Riepilogo dati raccolti".
                    this.fieldInputMap = this.popolateDataRecap();
                    /* if (this.isFourthStep) {
                        this.checkDocumenti();
                    }**/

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
            this.showLwrToast(this.labels.toastTitleError, error.message || "Errore", "error");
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

    popolateDataRecap() {
        const recapData = [
            {
                sectionName: { label: this.labels.dateRecapInfo },
                sectionFields: [
                    { label: this.labels.taxonomy, value: this.tassonomiaRichiesta },
                    { label: this.labels.bp, value: this.wizAnagraficaBP.Name },
                    { label: this.labels.newConnTicket, value: this.caseNumberAllaccio }
                ]
            }
        ];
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
            state: {
                tab: "documenti"
            }
        });
    }

    resetValidations() {
        this.template.querySelectorAll("lightning-input, lightning-textarea, lightning-combobox").forEach((inp) => {
            inp.setCustomValidity("");
            inp.reportValidity();
        });
    }

    validateStepOne() {
        if (!this.isValidNuovoAllaccio) {
            this.showLwrToast(this.labels.toastTitleWarning, this.labels.mustSelectConnectionTicket, "warning");
        }
        return this.isValidNuovoAllaccio;
    }

    bpCoincideAllaccio = false;
    validateStepTwo() {
        let validationTwoPassed = true;
        this.resetValidations();

        if (!this.wizAnagraficaBP || !this.wizAnagraficaCA) {
            this.showLwrToast(this.labels.toastTitleWarning, this.labels.bpCaMustBeCreated, "warning");
            validationTwoPassed = false;
        } else {
            //FACCIO QUI IL CONTROLLO SE IL BP UGUALE A QUELLO DEL TICKET PER ULTDETT E DOCUMENTAZIONE

            console.log("BpAnagrafica: ", JSON.stringify(this.wizAnagraficaBP.Id));
            console.log("nuovoAllaccioCase: ", JSON.stringify(this.nuovoAllaccioCase));
            console.log("nuovoAllaccioCase Account: ", JSON.stringify(this.nuovoAllaccioCase?.AccountId));

            if (this.wizAnagraficaBP?.Id === this.nuovoAllaccioCase?.AccountId) {
                this.bpCoincideAllaccio = true;
            } else {
                this.bpCoincideAllaccio = false;
            }
        }
        return validationTwoPassed;
    }

    async validateStepThree() {
        const ultDettComponent = this.template.querySelector("c-a-q-p_-p-c_-n-c_-ult-dett");
        var validateStepThree = await ultDettComponent.validateUltDett();
        //RM FIX DOCUMENTI FOSSA
        if (ultDettComponent) {
            var ultDett = ultDettComponent.getDataForVoltura();
            var objDett = {};
            objDett.tipoScarico = ultDett.AQP_Tipo_di_scarico__c;
            objDett.tipoAllaccio = ultDett.AQP_Tipo_allaccio_da_realizzare__c;
            this.ulterioriDettagliObject = objDett;
            console.log("ULTDETT");
        }
        return validateStepThree;
    }

    validateStepFour() {
        if (this.bpCoincideAllaccio) {
            return true;
        } else {
            //DOCUMENTI
            let validatedStepFour = true;

            //DOCUMENTI OBBLIGATORI
            let docRequired = ["codiceFiscale", "contrattoLocazione"];

            if (this.ulterioriDettagliObject.tipoAllaccio == "A") {
                docRequired.push("certFossaBio");
            }
            if (this.ulterioriDettagliObject.tipoScarico == "AT_RFIND") {
                docRequired.push("autorizzazioneAUA");
            }

            this.fileUploadConfigs.forEach((c) => {
                if (docRequired.includes(c.name) && c.uploadedList?.length === 0) {
                    console.log("Documento ", c.name + " obbligatorio");
                    c.showError = true;
                    validatedStepFour = false;
                } else if (docRequired.includes(c.name) && c.uploadedList?.length !== 0) {
                    c.showError = false;
                }
            });
            this.fileUploadConfigs = [...this.fileUploadConfigs];

            if (!validatedStepFour) {
                this.showLwrToast(this.labels.toastTitleError, this.labels.fillReqDoc, "error");
            }

            return validatedStepFour;
        }
    }

    async validateStepFive() {
        return true;
    }

    ulterioriDettagliObject;
    //async validateStepSix() {}

    async getFormDataByStep() {
        let validationPassed = true;

        if (this.isFirstStep === true) {
            validationPassed = this.validateStepOne();
        } else if (this.isSecondStep === true) {
            validationPassed = this.validateStepTwo();
        } else if (this.isThirdStep === true) {
            validationPassed = this.validateStepThree();
        } else if (this.isFourthStep === true) {
            validationPassed = this.validateStepFour();
        } else if (this.isFifthStep === true) {
            validationPassed = await this.validateStepFive();
        } /* else if (this.isFifthStep === true) {
            validationPassed = await this.validateStepFive();
        } else if (this.isSixStep === true) {
            validationPassed = this.validateStepSix();
        } */

        return validationPassed;
    }

    //------------------DRAFT OPERATION HANDLERS------------------//

    createCaseJson() {
        const caseJson = {
            Case: {
                Subject: "Richiesta di Nuovo Contratto",
                Origin: getCaseOrigin(),
                Description: "Richiesta di Nuovo Contratto",
                AccountId: this.wizAnagraficaBP?.Id,
                ContactId: this.contactId,
                AQP_BillingAccount__c: this.wizAnagraficaCA?.Id,
                AQP_Service_Point__c: this.nuovoAllaccioCase?.AQP_Service_Point__c,
                ParentId: this.nuovoAllaccioCase?.Id,
                AQP_PC_Input_Parameters__c: JSON.stringify({
                    Bp: this.wizAnagraficaBP,
                    CA: this.wizAnagraficaCA,
                    BpNuovoAllaccioId: this.nuovoAllaccioCase?.AccountId,
                    TicketAllaccioNumber: this.caseNumberAllaccio,
                    CaseNuovoAllaccio: this.nuovoAllaccioCase,
                    // Data Richiesta: 20260414 - 20260414_Dettaglio_ISSUE_14042026.md - Item 84
                    ProvinciaImpianto: this.provinciaImpianto,
                    CoincidenzaBP: this.bpCoincideAllaccio,
                    StepCorrente: this.currentStep + 1,
                    UlterioriDettagli: this.ulterioriDettagliObject,
                    dataRecapFinal: this.fieldInputMap,
                    documentiRichiesti: this.fileUploadConfigs
                })
            }
        };

        return caseJson;
    }

    async saveDraft() {
        await this.withLoading(async () => {
            await this.getFormDataByStep();
            const caseJson = this.createCaseJson();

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
                    this.wizAnagraficaBP = accountMap.BP;
                    this.wizAnagraficaCA = accountMap.CA;
                }
            }
        } catch (error) {
            console.log("ERRORE: ", JSON.stringify(error));
        }
    }

    messaggioCaseAllaccio;
    isValidNuovoAllaccio = false;
    isAllaccioFiglio = false;
    nuovoAllaccioCase;
    bpAllaccioId;
    // Data Richiesta: 20260414 - 20260414_Dettaglio_ISSUE_14042026.md - Item 84
    provinciaImpianto;
    async handleGetNuovoAllaccio() {
        await this.withLoading(async () => {
            this.isAllaccioFiglio = false;
            try {
                const ricercaCaseInputCmp = this.template.querySelector("[data-id='nuovoAllaccioInput']");
                if (ricercaCaseInputCmp) {
                    this.caseNumberAllaccio = ricercaCaseInputCmp?.value;
                }

                const resultCheckAllaccio = await checkNuovoAllaccio({ caseNumber: this.caseNumberAllaccio });
                console.log("RESULT CHECK : ", JSON.stringify(resultCheckAllaccio));
                if (resultCheckAllaccio) {
                    this.messaggioCaseAllaccio = resultCheckAllaccio.checkMessage;
                    this.isValidNuovoAllaccio = resultCheckAllaccio.checkSuccess;
                    if (resultCheckAllaccio.checkOutcome == "RASTRELLIERA") {
                        this.isAllaccioFiglio = true;
                    } else if (resultCheckAllaccio.checkOutcome === "OK") {
                        this.nuovoAllaccioCase = resultCheckAllaccio.ticketNuovoAllaccio;
                        this.bpAllaccioId = resultCheckAllaccio.AccountId;
                        // Data Richiesta: 20260414 - 20260414_Dettaglio_ISSUE_14042026.md - Item 84
                        this.provinciaImpianto = resultCheckAllaccio.provinciaImpianto;
                        console.log("NUOVO ALLACCIO CASE: ", JSON.stringify(this.nuovoAllaccioCase));
                    }

                    return this.isValidNuovoAllaccio;
                } else {
                    this.messaggioCaseAllaccio = this.labels.errorSearchingConnTicket;
                    return false;
                }
            } catch (error) {
                this.messaggioCaseAllaccio = this.labels.errorSearchingConnTicket;
                return false;
            }
        });
    }

    goToNuovoAllaccioFiglio() {
        this[NavigationMixin.Navigate]({
            type: "comm__namedPage",
            attributes: { name: "AQP_Nuovo_Allaccio__c" }
        });
    }

    //RM FIX DOCUMENTI FOSSE
    checkDocumenti() {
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
                objTemp.requiredDocument = true;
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
                objTemp.requiredDocument = true;
                this.fileUploadConfigs.push(objTemp);
            }
        }
    }
}