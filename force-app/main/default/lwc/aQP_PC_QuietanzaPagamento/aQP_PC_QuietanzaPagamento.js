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
import LABEL_ASSOCIA_BP_BUTTON from "@salesforce/label/c.AQP_PC_Button_Associa_BP";
import LABEL_PROCESS_TITLE from "@salesforce/label/c.AQP_PC_Variazione_Dati_Anagrafici_Title";
import LABEL_UPLOAD_FILE_TOO_LARGE from "@salesforce/label/c.AQP_PC_Upload_File_Too_Large";
import LABEL_DOCUMENT_UPLOAD_SUCCESS from "@salesforce/label/c.AQP_PC_Document_Upload_Success";
import LABEL_DOCUMENT_REMOVED_SUCCESS from "@salesforce/label/c.AQP_PC_documentRemovedSuccess";
import LABEL_DOCUMENT_REMOVED_ERROR from "@salesforce/label/c.AQP_PC_documentRemovedError";
import LABEL_ALT_DELETE from "@salesforce/label/c.AQP_PC_Alt_Delete";
import LABEL_RECAP_TAXONOMY from "@salesforce/label/c.AQP_PC_Recap_Tassonomia";
import LABEL_RECAP_BP from "@salesforce/label/c.AQP_PC_Recap_BP";
import LABEL_CA from "@salesforce/label/c.AQP_PC_CA_Label";
import LABEL_BP_CODE from "@salesforce/label/c.AQP_PC_Label_CodiceBP";
import LABEL_NAME from "@salesforce/label/c.AQP_PC_Label_Nome";
import LABEL_RESIDENCE_OR_OFFICE from "@salesforce/label/c.AQP_PC_Label_IndirizzoResidenzaSedeLegale";
import LABEL_NO_RESIDENCE from "@salesforce/label/c.AQP_PC_AndamentoConsumi_NoAddress";
import LABEL_TAX_CODE from "@salesforce/label/c.AQP_PC_Label_CodiceFiscale";
import LABEL_VAT from "@salesforce/label/c.AQP_PC_Label_PartitaIVA";
import LABEL_SELECT_BP from "@salesforce/label/c.AQP_PC_BPSelector";
import LABEL_CONTRACT from "@salesforce/label/c.AQP_PC_Label_Contratto";
import LABEL_START_DATE from "@salesforce/label/c.AQP_PC_EstrattoConto_Start_Date";
import LABEL_SELECT_CONTRACT from "@salesforce/label/c.AQP_PC_Label_Select_Contract";
import LABEL_STEP1_TITLE from "@salesforce/label/c.AQP_PC_Dom_Step1_Title";
import LABEL_STEP2_TITLE from "@salesforce/label/c.AQP_PC_Enter_Personal_Information";
import LABEL_STEP3_TITLE from "@salesforce/label/c.AQP_PC_Dom_Step3_Title";
import LABEL_STEP_SELECT_CONTRACT from "@salesforce/label/c.AQP_PC_Dom_Step_Select_Contract";
import LABEL_STEP2_EDIT_TITLE from "@salesforce/label/c.AQP_PC_Dom_Step2_Title_To_Edit";
import LABEL_STEP4_RECAP from "@salesforce/label/c.AQP_PC_Dom_Step4_Title";
import LABEL_NO_BP_FOUND from "@salesforce/label/c.AQP_PC_BollWeb_Message_No_BP_Trovato";
import LABEL_QUIETANZA_FORM_TITLE from "@salesforce/label/c.AQP_PC_Quietanza_FormTitle";
import LABEL_QUIETANZA_PATH_STEP4 from "@salesforce/label/c.AQP_PC_Quietanza_Path_Step4";
import LABEL_QUIETANZA_STEP_UPLOAD_DOCS from "@salesforce/label/c.AQP_PC_Quietanza_Step_UploadDocs";
import LABEL_QUIETANZA_REQUEST_DESCRIPTION_LABEL from "@salesforce/label/c.AQP_PC_Quietanza_RequestDescriptionLabel";
import LABEL_QUIETANZA_REQUEST_DESCRIPTION_PLACEHOLDER from "@salesforce/label/c.AQP_PC_Quietanza_RequestDescriptionPlaceholder";
import LABEL_QUIETANZA_PAYMENT_RECEIPT_UPLOAD_LABEL from "@salesforce/label/c.AQP_PC_Quietanza_PaymentReceiptUploadLabel";
import LABEL_QUIETANZA_PAYMENT_RECEIPT_MISSING from "@salesforce/label/c.AQP_PC_Quietanza_PaymentReceiptMissing";
import LABEL_QUIETANZA_PAYMENT_RECEIPT_TITLE from "@salesforce/label/c.AQP_PC_Quietanza_PaymentReceiptTitle";
import LABEL_QUIETANZA_TAXONOMY_VALUE from "@salesforce/label/c.AQP_PC_Quietanza_TaxonomyValue";
import LABEL_QUIETANZA_CASE_SUBJECT from "@salesforce/label/c.AQP_PC_Quietanza_CaseSubject";
import LABEL_QUIETANZA_CASE_DESCRIPTION_PREFIX from "@salesforce/label/c.AQP_PC_Quietanza_CaseDescriptionPrefix";
import LABEL_QUIETANZA_VALIDATION_DESCRIPTION_REQUIRED from "@salesforce/label/c.AQP_PC_Quietanza_Validation_DescriptionRequired";
import LABEL_QUIETANZA_UPLOADED_FILENAME from "@salesforce/label/c.AQP_PC_Quietanza_UploadedFileName";
// Data Richiesta: 20260410 - 20260410_Revisione Testi MyAQP_10042026.md - Item 7
import LABEL_QUIETANZA_PATH_STEP2 from "@salesforce/label/c.AQP_PC_Quietanza_Path_Step2";
// Data Richiesta: 20260416 - 20260416_Revisione_Testi_MyAQP_16042026.md - Item 6
import LABEL_QUIETANZA_INFO_RIATTIVAZIONE from "@salesforce/label/c.AQP_PC_Quietanza_Info_Riattivazione";
export default class AQP_PC_QuietanzaPagamento extends NavigationMixin(LightningElement) {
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
        associaBpButton: LABEL_ASSOCIA_BP_BUTTON,
        variazioneDatiAnagrafici: LABEL_PROCESS_TITLE,
        uploadFileTooLarge: LABEL_UPLOAD_FILE_TOO_LARGE,
        documentUploadSuccess: LABEL_DOCUMENT_UPLOAD_SUCCESS,
        documentRemovedSuccess: LABEL_DOCUMENT_REMOVED_SUCCESS,
        documentRemovedError: LABEL_DOCUMENT_REMOVED_ERROR,
        deleteAlt: LABEL_ALT_DELETE,
        recapTaxonomy: LABEL_RECAP_TAXONOMY,
        recapBp: LABEL_RECAP_BP,
        ca: LABEL_CA,
        bpCode: LABEL_BP_CODE,
        name: LABEL_NAME,
        residenceOrOffice: LABEL_RESIDENCE_OR_OFFICE,
        noResidence: LABEL_NO_RESIDENCE,
        taxCode: LABEL_TAX_CODE,
        vat: LABEL_VAT,
        selectBp: LABEL_SELECT_BP,
        contract: LABEL_CONTRACT,
        startDate: LABEL_START_DATE,
        selectContract: LABEL_SELECT_CONTRACT,
        pathStepOne: LABEL_STEP1_TITLE,
        pathStepTwo: LABEL_STEP2_TITLE,
        pathStepThree: LABEL_STEP3_TITLE,
        stepSelectContract: LABEL_STEP_SELECT_CONTRACT,
        stepEditData: LABEL_STEP2_EDIT_TITLE,
        stepRecap: LABEL_STEP4_RECAP,
        noBpFound: LABEL_NO_BP_FOUND,
        formTitle: LABEL_QUIETANZA_FORM_TITLE,
        pathStepFour: LABEL_QUIETANZA_PATH_STEP4,
        stepUploadDocs: LABEL_QUIETANZA_STEP_UPLOAD_DOCS,
        requestDescriptionLabel: LABEL_QUIETANZA_REQUEST_DESCRIPTION_LABEL,
        requestDescriptionPlaceholder: LABEL_QUIETANZA_REQUEST_DESCRIPTION_PLACEHOLDER,
        paymentReceiptUploadLabel: LABEL_QUIETANZA_PAYMENT_RECEIPT_UPLOAD_LABEL,
        paymentReceiptMissing: LABEL_QUIETANZA_PAYMENT_RECEIPT_MISSING,
        paymentReceiptTitle: LABEL_QUIETANZA_PAYMENT_RECEIPT_TITLE,
        taxonomyValue: LABEL_QUIETANZA_TAXONOMY_VALUE,
        caseSubject: LABEL_QUIETANZA_CASE_SUBJECT,
        caseDescriptionPrefix: LABEL_QUIETANZA_CASE_DESCRIPTION_PREFIX,
        descriptionRequired: LABEL_QUIETANZA_VALIDATION_DESCRIPTION_REQUIRED,
        uploadedFileName: LABEL_QUIETANZA_UPLOADED_FILENAME,
        // Data Richiesta: 20260416 - 20260416_Revisione_Testi_MyAQP_16042026.md - Item 6
        quietanzaInfoRiattivazione: LABEL_QUIETANZA_INFO_RIATTIVAZIONE
    };

    //TITOLI E LABEL
    formTitle = this.labels.formTitle;
    pathStepOneLabel = this.labels.pathStepOne;
    // Data Richiesta: 20260410 - 20260410_Revisione Testi MyAQP_10042026.md - Item 7
    pathStepTwoLabel = LABEL_QUIETANZA_PATH_STEP2;
    pathStepThreeLabel = this.labels.pathStepThree;
    pathStepFourLabel = this.labels.pathStepFour;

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
    tassonomiaRichiesta = "Informazione - Fattura - Situazione Pagamenti";
    bpInput;
    bpId;
    contractInput;
    contractId;
    //GESTIONE CA
    caId;
    contractFullList = [];

    bpSObjectList = [];
    contractSObjectList = [];

    //INPUT PROCESSO
    descrizioneValue;
    uploadedQuietanzaDocument = [];

    currentUserId = USER_ID;
    fieldInputMap = [];

    //GESTIONE BP E CONTRATTO
    noRecordFound = false;
    noRecordMessage = this.labels.noBpFound;
    showAssociaOtherBp = false;
    associaBp = false;
    reselectBp = false;
    showAssociaBpModal = false;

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
    get isLastStep() {
        return this.currentStep === this.lastStep;
    }

    get stepTitle() {
        if (this.isFirstStep) return this.labels.stepSelectContract;
        if (this.isSecondStep) return this.labels.stepEditData;
        if (this.isThirdStep) return this.labels.stepUploadDocs;
        if (this.isFourthStep) return this.labels.stepRecap;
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
            //const returnDocument = await this.getCartaIdentitaUtente();
            //console.log("REUTRN DOC: ", JSON.stringify(returnDocument));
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
                    this.descrizioneValue = draftSavedData.Descrizione;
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
            this.showLwrToast(this.labels.toastTitleError, error.message || this.labels.toastDraftError, "error");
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
                Subject: this.labels.caseSubject,
                Origin: getCaseOrigin(),
                AccountId: this.bpId,
                AQP_Contract__c: this.contractId,
                AQP_BillingAccount__c: this.caId,
                Description: this.labels.caseDescriptionPrefix + "\n " + this.descrizioneValue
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
                    { label: this.labels.recapTaxonomy, value: this.tassonomiaRichiesta },
                    {
                        label: this.labels.recapBp,
                        value: selectedBusinessPartner.recordTitle.value
                    },
                    { label: this.labels.ca, value: selectedContract.recordTitle.value },
                    {
                        label: this.labels.requestDescriptionLabel,
                        value: this.descrizioneValue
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
                            label: this.labels.bpCode,
                            value: acc.AQP_Business_Partner__c
                        },
                        recordSubTitle: { label: this.labels.name, value: acc.Name },
                        recordFields: [
                            {
                                label: this.labels.residenceOrOffice,
                                value: this.checkIsNullField(acc.vlocity_cmt__PremisesId__r?.Name) === true ? this.labels.noResidence : acc?.vlocity_cmt__PremisesId__r?.Name
                            },
                            {
                                label: this.labels.taxCode,
                                value: acc.AQP_Codice_Fiscale__c
                            },
                            {
                                label: this.labels.vat,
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

    async getContractByBP(businessPartnerId) {
        this.reselectBp = false;
        this.noRecordFound = false;
        this.showAssociaOtherBp = false;

        try {
            const result = await getContractList({
                accountId: businessPartnerId
            });

            if ((result?.length || 0) > 0) {
                const tempContractList = [];
                result.forEach((contract) => {
                    //GESTIONE CA
                    this.contractFullList = result;
                    const tempContract = {
                        id: contract.Id,
                        recordTitle: {
                            label: this.labels.contract,
                            value: contract?.AQP_Numero_Contratto__c
                        },
                        recordSubTitle: {
                            label: this.labels.name,
                            value: contract?.Account?.vlocity_cmt__PremisesId__r?.Name
                        },
                        /*recordFields: [
                            { label: this.labels.ca, value: contract?.Account?.Name },
                            {
                                label: this.labels.startDate,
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
        let validationTwoPassed = true;
        this.resetValidations();

        const descrizioneInputCmp = this.template.querySelector("[data-id='descrizioneRichiestaInput']");
        if (descrizioneInputCmp) {
            this.descrizioneValue = descrizioneInputCmp?.value;
            if (this.checkIsNullField(this.descrizioneValue)) {
                descrizioneInputCmp?.setCustomValidity(this.labels.descriptionRequired);
                descrizioneInputCmp?.reportValidity();
                validationTwoPassed = false;
            }
        }

        return validationTwoPassed;
    }

    showMissingDocument = false;
    uploadedDocument = [];

    validateStepThree() {
        let validationThreePassed = true;
        this.showMissingDocument = false;

        if (this.uploadedDocument.length === 0) {
            this.showMissingDocument = true;
            validationThreePassed = false;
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
                    Subject: this.labels.caseSubject,
                    Origin: getCaseOrigin(),
                    AccountId: this.bpId,
                    AQP_Contract__c: this.contractId,
                    AQP_BillingAccount__c: this.caId,
                    Description: this.labels.caseDescriptionPrefix + "\n " + this.descrizioneValue,
                    AQP_PC_Input_Parameters__c: JSON.stringify({
                        Bp: this.bpId,
                        Contract: this.contractId,
                        Descrizione: this.descrizioneValue,
                        CA: this.caId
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

    async getAttachedFile() {
        const attachmentList = await getAttachedFilesApex({
            caseId: this.draftCaseId
        });
        console.log("ATTACHMENT LIST: ", JSON.stringify(attachmentList));
        if (attachmentList != null && attachmentList != undefined) {
            // CODICE FISCALE
            const codiceFisc = attachmentList["DOC_08_10"];
            this.uploadedDocument = codiceFisc ? [{ name: codiceFisc.ContentDocument.Title, documentId: codiceFisc.ContentDocumentId }] : [];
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
    async getDatiAnagraficiFromBp() {
        try {
            const selectedBusinessPartner = this.bpSObjectList.find((businessPartner) => businessPartner.Id === this.bpInput);
            console.log("SelectedBusinessPartner: ", JSON.stringify(selectedBusinessPartner));

            if (selectedBusinessPartner) {
                if (selectedBusinessPartner.RecordType.DeveloperName === "AQP_Privato") {
                    this.isPersonaFisica = true;
                    this.nameValue = selectedBusinessPartner.AQP_Nome__c;
                    this.surnameValue = selectedBusinessPartner.AQP_Cognome__c;
                    this.fiscalCodeValue = selectedBusinessPartner.AQP_Codice_Fiscale__c;

                    this.bpOriginalFiscalCode = selectedBusinessPartner.AQP_Codice_Fiscale__c;
                } else {
                    this.isPersonaFisica = false;
                    this.ragioneSocialeValue = selectedBusinessPartner.AQP_Ragione_Sociale__c;
                    this.bpOriginalRagioneSociale = selectedBusinessPartner.AQP_Ragione_Sociale__c;

                    this.fiscalCodeValue = selectedBusinessPartner.AQP_Codice_Fiscale__c;
                    this.bpOriginalFiscalCode = selectedBusinessPartner.AQP_Codice_Fiscale__c;

                    this.partitaIvaValue = selectedBusinessPartner.AQP_Partita_Iva__c;
                    this.bpOriginalPartitaIva = selectedBusinessPartner.AQP_Partita_Iva__c;
                }
            }
        } catch (error) {
            console.log("ERRORONE : ", JSON.stringify(error.message));
        }
    }

    uploadedDocumentId;

    async handleDocUpload(cDocumentId, tipologiaDocumento) {
        const upReturn = await handleUpload({
            contentDocumentId: cDocumentId,
            caseId: this.draftCaseId,
            documentType: tipologiaDocumento
        });

        return upReturn;
    }

    async handleUploadDocument(event) {
        const files = event.detail.files || [];
        const tipologiaDocumento = "DOC_08_10";
        await this.withLoading(async () => {
            const uploadReturn = await this.handleDocUpload(files[0]?.documentId, tipologiaDocumento);
            if (uploadReturn === "KO") {
                this.showLwrToast(this.labels.toastTitleError, this.labels.uploadFileTooLarge, "error");
                this.uploadedDocument = [];
            } else {
                this.uploadedDocument = [files[files.length - 1]];
                console.log("UPLOAD RETURN ", JSON.stringify(uploadReturn));
                this.showLwrToast(this.labels.toastTitleSuccess, this.labels.documentUploadSuccess, "success");
                this.uploadedDocumentId = files[0]?.documentId;
                this.showMissingDocument = false;
            }
        });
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

    async handleDeleteUploadedCode(event) {
        const id = event.currentTarget?.dataset?.id;
        if (!id) return;
        await this.withLoading(async () => {
            const ok = await this.deleteDocument(id);
            if (ok) this.uploadedDocument = [];
        });
    }

    handleDownloadDocument(event) {
        const docId = event.currentTarget.dataset.documentId;
        console.log("CLICK", docId);
        const documentUrlDownload = basePath + "/sfc/servlet.shepherd/document/download/" + docId;
        window.open(documentUrlDownload, "_blank");
    }
}