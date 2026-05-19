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
import invokeSapDomiciliazione from "@salesforce/apex/AQP_PC_ProcessiController.invokeDomiciliazione";
import getUserContact from "@salesforce/apex/AQP_PC_ProcessiController.getUserMainContact";
import changeTassonomiaApex from "@salesforce/apex/AQP_PC_ProcessiController.changeTassonomiaCaseBozza";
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
// Data Richiesta: 20260413 - 20260413_Revisione_Testi_MyAqp_13042026.md - Item 1
import LABEL_REVOCATA from "@salesforce/label/c.AQP_PC_labelRevocata";
import LABEL_SUCCESS_RESULT_DOM from "@salesforce/label/c.AQP_PC_labelSuccessMessageResultDomiciliazione";
import LABEL_ERROR_RESULT_DOM from "@salesforce/label/c.AQP_PC_labelErrorMessageResultDomiciliazione";
import LABEL_IN_PROGRESS from "@salesforce/label/c.AQP_PC_MessageInLavorazione";
import LABEL_WARNING_RESULT_DOM from "@salesforce/label/c.AQP_PC_Dom_WarningMessageResultDomiciliazione";

/* ---------------- LABELS NUOVE (create da aggiungere nel file XML) ------------------ */
import LABEL_FORM_TITLE_ATTIVA from "@salesforce/label/c.AQP_PC_Form_Title_AttivaDomiciliazione";
import LABEL_FORM_TITLE_REVOCA from "@salesforce/label/c.AQP_PC_Form_Title_RevocaDomiciliazione";
import LABEL_FORM_TITLE_AGGIORNA from "@salesforce/label/c.AQP_PC_Form_Title_AggiornaDomiciliazione";
import LABEL_FORM_TITLE_REVOCA_O_AGGIORNA from "@salesforce/label/c.AQP_PC_Form_Title_RevocaOAggiorna";
import LABEL_RECAP_DATA_STEP4 from "@salesforce/label/c.AQP_PC_Dom_Step4_Title";
import LABEL_EDIT_DATA_STEP2 from "@salesforce/label/c.AQP_PC_Dom_Step2_Title_To_Edit";

import LABEL_STEP1_TITLE from "@salesforce/label/c.AQP_PC_Step1_Title_SelectBPContract";
import LABEL_STEP2_TITLE from "@salesforce/label/c.AQP_PC_Step2_Title_InsertRequestData";
import LABEL_STEP3_TITLE from "@salesforce/label/c.AQP_PC_Step3_Title_UploadDocs";
import LABEL_STEP4_TITLE from "@salesforce/label/c.AQP_PC_Step4_Title_Recap";

import LABEL_SELECT_BP from "@salesforce/label/c.AQP_PC_BPSelector";
import LABEL_SELECT_CONTRACT from "@salesforce/label/c.AQP_PC_Label_Select_Contract";
import LABEL_LABEL_CA from "@salesforce/label/c.AQP_PC_Label_CA";

import LABEL_VALIDATION_INSERT_IBAN from "@salesforce/label/c.AQP_PC_Validation_Insert_Iban";
import LABEL_VALIDATION_INSERT_BIC from "@salesforce/label/c.AQP_PC_Validation_Insert_Bic";
import LABEL_VALIDATION_BIC_LEN from "@salesforce/label/c.AQP_PC_Validation_Bic_8";
import LABEL_LINK_BP from "@salesforce/label/c.AQP_PC_LinkBusinessPartner";
import LABEL_RECAP_BP from "@salesforce/label/c.AQP_PC_Recap_BP";
import LABEL_RECAP_IBAN from "@salesforce/label/c.AQP_PC_RecapIBAN";
import LABEL_BIC from "@salesforce/label/c.AQP_PC_Description_Bic";
import LABEL_INDICATE_UPDATE_REMOVE from "@salesforce/label/c.AQP_PC_IndicateUpdateRevoke";
import LABEL_UPLOAD_ID_DOC from "@salesforce/label/c.AQP_PC_Label_Upload_Id_Doc";
import LABEL_BIC_SWIFT from "@salesforce/label/c.AQP_PC_BIC_SWIFT";

// Data Richiesta: 20260410 - 20260410_Revisione Testi MyAQP_10042026.md - Item 11
import LABEL_DOMICILIAZIONE_INFORMATIVA_IBAN from "@salesforce/label/c.AQP_PC_Domiciliazione_Informativa_IBAN";
import LABEL_DOMICILIAZIONE_DOC_CONTO from "@salesforce/label/c.AQP_PC_Domiciliazione_Doc_conto";
import LABEL_DOMICILIAZIONE_STEP2_TITLE from "@salesforce/label/c.AQP_PC_Domiciliazione_Step2_Title";
// Data Richiesta: 20260421 - analisi-rework-segnalazioni-bsn.md - Item R34
import LABEL_VALIDATION_INFORMATIVA_OBBLIGATORIA from "@salesforce/label/c.AQP_PC_BollWeb_Validation_Informativa_Obbligatoria";

/* SCARICO ALTRI LABEL NELLE PROSSIME PARTI */

export default class AQP_PC_DomiciliazioneLwc extends NavigationMixin(LightningElement) {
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
        denominazioneBancaInput: LABEL_INPUT_DENOMINAZIONE_BANCA,
        documentoIdentitaMancante: LABEL_DOCUMENTO_IDENTITA_MANCANTE,
        clickHereButton: LABEL_CLICK_HERE_BUTTON,
        documentoIdentitaCaricato: LABEL_DOCUMENTO_IDENTITA_CARICATO,
        documentoObbligatorio: LABEL_DOCUMENTO_OBBLIGATORIO,

        /* Nuovi */
        formTitleAttiva: LABEL_FORM_TITLE_ATTIVA,
        formTitleRevoca: LABEL_FORM_TITLE_REVOCA,
        formTitleAggiorna: LABEL_FORM_TITLE_AGGIORNA,
        formTitleRevocaOAggiorna: LABEL_FORM_TITLE_REVOCA_O_AGGIORNA,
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
        labelBIC: LABEL_BIC,
        labelIBAN: LABEL_RECAP_IBAN,
        labelBP: LABEL_RECAP_BP,
        labelTassonomia: LABEL_TASSONOMIA,
        labelRagioneSociale: LABEL_RAGIONE_SOCIALE,
        labelPIVA: LABEL_PARTITA_IVA,
        labelNA: LABEL_NA,
        caseDescriptionBicPrefix: " \nBic:",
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
        // Data Richiesta: 20260413 - 20260413_Revisione_Testi_MyAqp_13042026.md - Item 1
        labelRevocata: LABEL_REVOCATA,
        labelSuccessMessageResultDomiciliazione: LABEL_SUCCESS_RESULT_DOM,
        labelErrorMessageResultDomiciliazione: LABEL_ERROR_RESULT_DOM,
        // Data Richiesta: 20260401 - 20260401_Dettaglio_ISSUE_01042026.md - Item 18
        messageInLavorazione: LABEL_IN_PROGRESS,
        labelWarningMessageResultDomiciliazione: LABEL_WARNING_RESULT_DOM,
        linkBP: LABEL_LINK_BP,
        indicateUpdtRev: LABEL_INDICATE_UPDATE_REMOVE,
        cartaIdentita: LABEL_DOCUMENTO_IDENTITA_CARICATO,
        uploadId: LABEL_UPLOAD_ID_DOC,
        bicSwift: LABEL_BIC_SWIFT,
        // Data Richiesta: 20260410 - 20260410_Revisione Testi MyAQP_10042026.md - Item 11
        informativaIban: LABEL_DOMICILIAZIONE_INFORMATIVA_IBAN,
        uploadDocConto: LABEL_DOMICILIAZIONE_DOC_CONTO,
        domStep2Title: LABEL_DOMICILIAZIONE_STEP2_TITLE,
        // Data Richiesta: 20260421 - analisi-rework-segnalazioni-bsn.md - Item R34
        validationInformativaObbligatoria: LABEL_VALIDATION_INFORMATIVA_OBBLIGATORIA
    };

    //TITOLI E LABEL
    formTitle = this.labels.formTitleAttiva;
    pathStepOneLabel = this.labels.step1Title;
    pathStepTwoLabel = this.labels.step2Title;
    pathStepThreeLabel = this.labels.step3Title;
    pathStepFourLabel = this.labels.step4Title;
    titleStepFourLabel = LABEL_RECAP_DATA_STEP4;
    // Data Richiesta: 20260410 - 20260410_Revisione Testi MyAQP_10042026.md - Item 11
    titleStepTwoLabel = LABEL_DOMICILIAZIONE_STEP2_TITLE;
    //GESTIONE SCHERMATE
    compilazioneForm = true;
    ticketResultMessage;
    isTicketSuccess = false;
    isTicketError = false;
    // Data Richiesta: 20260401 - 20260401_Dettaglio_ISSUE_01042026.md - Item 18
    isTicketWarning = false;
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
    tassonomiaRichiesta = "Domiciliazione - Servizi - Autorizzazione;Domiciliazione - Servizi - Revoca";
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
    // Data Richiesta: 20260410 - 20260410_Revisione Testi MyAQP_10042026.md - Item 11
    informativaIbanChecked = false;
    uploadedDocContoDocument = [];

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

    get showBicSwiftField() {
        return !this.isDomiciliazioneAttiva || this.sceltaOperazioneValue === "Aggiorna";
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

    get isSubmitDisabled() {
        return (
            this.isNextDisabled ||
            (this.isLastStep && !this.informativaAperturaCaseChecked)
        );
    }

    get buttonNextLabel() {
        return this.isLastStep ? this.labels.buttonCreateCase : this.labels.nextButton;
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
        this.scrollTopOfThePage();

        if (this.getFormDataByStep() === true) {
            if (this.isSecondStep === true) {
                this.isPreviousDisabled = false;
            }

            // SALVO BOZZA AD OGNI AVANTI
            if (this.isFourthStep === false) {
                await this.withLoading(async () => {
                    await this.saveDraft();
                    //GESTISCO LA CARTA IDENTITA
                    if (this.cartaIdentitaCaricata == false) {
                        await this.handleCartaIdentita();
                    }
                });
            } else {
                await this.withLoading(async () => {
                    const createdCase = await this.createTicket();
                    if (createdCase) {
                        await this.manageSapWsResponse(createdCase.Id);
                    }
                });
            }

            this.currentStep = this.currentStep + 1;

            if (this.isFourthStep === true) {
                await this.changeTassonomia();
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
                    this.selectedContract = selectedContract;
                }

                //GESTIONE REVOCA
                this.checkDomiciliazione(selectedContract?.Account?.AQP_IBAN_Entrata__c);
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
                tassonomiaName: this.tassonomiaRichiesta
            });

            this.draftCaseNumber = result.CaseNumber;
            this.draftCaseId = result.Id;
            this.compilazioneForm = false;
            this.currentStep = 4;
            // Data Richiesta: 20260401 - 20260401_Dettaglio_ISSUE_01042026.md - Item 18
            this.isTicketWarning = false;
            this.isTicketError = false;
            this.ticketResultMessage = this.labels.ticketCreated + " " + this.draftCaseNumber; // Data Richiesta: 20260409 - 20260409_Revisione Testi MyAQP_09042026.md - Item 12
            this.isTicketSuccess = true;

            return result;
        } catch (error) {
            this.isTicketWarning = false;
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

                    this.isRevoca = draftSavedData.Revoca;
                    this.isDomiciliazioneAttiva = draftSavedData.DomiciliazioneAttiva;

                    if (this.isDomiciliazioneAttiva) {
                        if (this.isRevoca) {
                            await this.getRevocaData();
                        } else {
                            await this.getAggiornamentoData();
                        }
                    } else {
                        this.sceltaOperazioneValue = "Revoca";
                        this.tassonomiaRichiesta = "Domiciliazione - Servizi - Autorizzazione";
                        this.formTitle = this.labels.labelAttivaDomBancaria;
                    }

                    this.ibanValue = draftSavedData.Iban;
                    this.bicValue = draftSavedData.Bic;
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
        // Data Richiesta: 20260410 - 20260410_Revisione Testi MyAQP_10042026.md - Item 11
        let descParts = [this.labels.caseDescriptionPrefix + this.ibanValue];
        if (this.bicValue) {
            descParts.push(this.labels.caseDescriptionBicPrefix + this.bicValue);
        }
        const caseJson = {
            Case: {
                Subject: this.labels.caseSubject,
                Origin: getCaseOrigin(),
                AccountId: this.bpId,
                AQP_Contract__c: this.contractId,
                AQP_BillingAccount__c: this.caId,
                AQP_Iban__c: this.ibanValue,
                Description: descParts.join(""),
                AQP_PC_Input_Parameters__c: JSON.stringify({
                    Bp: this.bpId,
                    CA: this.caId,
                    Contract: this.contractId,
                    Iban: this.ibanValue,
                    Bic: this.bicValue
                })
            }
        };
        const caseReturn = await this.createCaseApex(caseJson);
        return caseReturn;
    }

    popolateDataRecap() {
        const selectedContract = this.contractList.find((contract) => contract.id === this.contractId);

        const selectedBusinessPartner = this.bpList.find((businessPartner) => businessPartner.id === this.bpInput);

        let recapData = [
            {
                sectionName: { label: this.labels.dateRecapInfo },
                sectionFields: [
                    { label: this.labels.labelTassonomia, value: this.tassonomiaRichiesta },
                    {
                        label: this.labels.labelBP,
                        value: selectedBusinessPartner.recordTitle.value
                    },
                    {
                        label: this.labels.labelCA,
                        value: selectedContract.recordTitle.value
                    },
                    { label: this.labels.labelIBAN, value: this.ibanValue },
                    { label: this.labels.labelBIC, value: this.bicValue }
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
                        recordSubTitle: { label: "Nome", value: acc.Name },
                        recordFields: [
                            {
                                label: this.labels.labelIndirizzo,
                                value: this.checkIsNullField(acc.vlocity_cmt__PremisesId__r?.Name) === true ? this.labels.labelNA : acc?.vlocity_cmt__PremisesId__r?.Name
                            },
                            {
                                label: "Codice Fiscale",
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
                            label: this.labels.labelName,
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
                    //GESTIONE REVOCA - SE E' VUOTO IBAN ENTRATA VUOL DIRE CHE NON E' ATTIVA NESSUNA DOMICILIAZIONE
                    this.checkDomiciliazione(this.contractFullList[0].Account.AQP_IBAN_Entrata__c);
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

        const ibanInputCmp = this.template.querySelector("[data-id='ibanInput']");
        this.ibanValue = ibanInputCmp?.value;
        if (this.checkIsNullField(this.ibanValue)) {
            ibanInputCmp.setCustomValidity(this.labels.validationInsertIban);
            ibanInputCmp.reportValidity();
            validationTwoPassed = false;
        } else if (this.ibanValue.length !== 27 && this.ibanValue.startsWith("IT")) {
            ibanInputCmp.setCustomValidity(
                /*"Inserire un IBAN Italiano di 27 caratteri"*/
                this.labels.validationITInsertIban
            );
            ibanInputCmp.reportValidity();
            validationTwoPassed = false;
        } else if ((!this.ibanValue.startsWith("IT") && this.ibanValue.length < 14) || this.ibanValue.length > 34) {
            ibanInputCmp.setCustomValidity(
                /*"Inserire un IBAN Estero valido tra 14 e 34 caratteri"*/
                this.labels.validationEEInsertIban
            );
            ibanInputCmp.reportValidity();
            validationTwoPassed = false;
        } else {
            ibanInputCmp.setCustomValidity("");
            ibanInputCmp.reportValidity();
        }

        const bicInputCmp = this.template.querySelector("[data-id='bicInput']");

        if (this.showBicSwiftField && !this.checkIsNullField(this.ibanValue) && !this.ibanValue.startsWith("IT") && bicInputCmp) {
            this.isBicDisabled = false;
            this.bicValue = bicInputCmp?.value;
            if (this.checkIsNullField(this.bicValue)) {
                bicInputCmp.setCustomValidity(this.labels.validationInsertBic);
                bicInputCmp.reportValidity();
                validationTwoPassed = false;
            } else if (this.bicValue.length < 8) {
                bicInputCmp.setCustomValidity(this.labels.validationBicLen);
                bicInputCmp.reportValidity();
                validationTwoPassed = false;
            } else {
                bicInputCmp.setCustomValidity("");
                bicInputCmp.reportValidity();
            }
        } else {
            this.bicValue = null;
            this.isBicDisabled = true;
        }

        /*const nomeBancaInput = this.template.querySelector(
            "[data-id='denominazioneBancaInput']"
        );
        this.denominazioneBancaValue = nomeBancaInput?.value;
        if (this.checkIsNullField(this.denominazioneBancaValue)) {
            nomeBancaInput.setCustomValidity(
                "Inserire il nome dell'istituto bancario"
            );
            nomeBancaInput.reportValidity();
            validationTwoPassed = false;
        } else {
            nomeBancaInput.setCustomValidity("");
            nomeBancaInput.reportValidity();
        }*/

        // Data Richiesta: 20260421 - analisi-rework-segnalazioni-bsn.md - Item R34
        if (!this.informativaIbanChecked) {
            const ibanCheckboxCmp = this.template.querySelector("[data-id='informativaIbanCheckbox']");
            if (ibanCheckboxCmp) {
                ibanCheckboxCmp.setCustomValidity(this.labels.validationInformativaObbligatoria);
                ibanCheckboxCmp.reportValidity();
            }
            validationTwoPassed = false;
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
    async saveDraft() {
        await this.withLoading(async () => {
            // Data Richiesta: 20260410 - 20260410_Revisione Testi MyAQP_10042026.md - Item 11
            let descParts = [this.labels.caseDescriptionPrefix + this.ibanValue];
            if (this.bicValue) {
                descParts.push(this.labels.caseDescriptionBicPrefix + this.bicValue);
            }
            const caseJson = {
                Case: {
                    Subject: this.labels.labelDomiciliazioneBancaria,
                    Origin: getCaseOrigin(),
                    AccountId: this.bpId,
                    AQP_Contract__c: this.contractId,
                    AQP_BillingAccount__c: this.caId,
                    AQP_Iban__c: this.ibanValue,
                    Description: descParts.join(""),
                    AQP_PC_Input_Parameters__c: JSON.stringify({
                        Bp: this.bpId,
                        CA: this.caId,
                        Contract: this.contractId,
                        Iban: this.ibanValue,
                        Bic: this.bicValue,
                        Revoca: this.isRevoca,
                        DomiciliazioneAttiva: this.isDomiciliazioneAttiva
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
            //await this.getAttachedFile(this.draftCaseId);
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

    // Data Richiesta: 20260410 - 20260410_Revisione Testi MyAQP_10042026.md - Item 11
    handleInformativaIbanChange(event) {
        this.informativaIbanChecked = event.target.checked;
    }

    handleUploadDocConto(event) {
        const uploadedFiles = event.detail.files;
        const uploadedFile = uploadedFiles[uploadedFiles.length - 1];
        this.uploadedDocContoDocument = uploadedFile ? [{ documentId: uploadedFile.documentId, name: uploadedFile.name }] : [];
    }

    //**************METODI SPECIFICI PROCESSO*************************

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

    async handleDeleteDocumentoIdentita(event) {
        const id = event.currentTarget?.dataset?.id;
        if (!id) return;
        await this.withLoading(async () => {
            const ok = await this.deleteDocument(id);
            if (ok) this.uploadedCartaIdentitaDocument = [];
        });
    }

    async handleDeleteDocConto(event) {
        const id = event.currentTarget?.dataset?.id;
        if (!id) return;
        await this.withLoading(async () => {
            const ok = await this.deleteDocument(id);
            if (ok) this.uploadedDocContoDocument = [];
        });
    }

    handleDownloadDocument(event) {
        const docId = event.currentTarget.dataset.documentId;
        console.log("CLICK", docId);
        const documentUrlDownload = basePath + "/sfc/servlet.shepherd/document/download/" + docId;
        window.open(documentUrlDownload, "_blank");
    }

    async checkDomiciliazione(idroField) {
        if (this.checkIsNullField(idroField)) {
            this.isDomiciliazioneAttiva = false;
            this.tassonomiaRichiesta = "Domiciliazione - Servizi - Autorizzazione";
            this.formTitle = this.labels.labelAttivaDomBancaria;
        } else {
            this.isDomiciliazioneAttiva = true;
            this.ibanDomiciliatoValue = idroField;
            //REVOCA O AGGIORNAMENTO
            await this.getRevocaData();

            if (!this.draftCaseId) {
                this.formTitle = this.labels.labelRevocaAggiornamentoDom;
            }
        }
    }

    async getRevocaData() {
        this.sceltaOperazioneValue = "Revoca";
        this.isRevoca = true;
        this.ibanValue = this.ibanDomiciliatoValue;
        this.isBicDisabled = true;
        this.isBancaDisabled = true;
        this.isIbanDisabled = true;
        this.tassonomiaRichiesta = "Domiciliazione - Servizi - Revoca";
        this.formTitle = this.labels.labelRevocaDom;

        await Promise.resolve();
        this.resetValidations();
    }

    async getAggiornamentoData() {
        this.sceltaOperazioneValue = "Aggiorna";
        this.isRevoca = false;
        this.ibanValue = null;
        this.isBicDisabled = true;
        this.isBancaDisabled = false;
        this.isIbanDisabled = false;
        this.tassonomiaRichiesta = "Domiciliazione - Servizi - Autorizzazione";
        this.formTitle = this.labels.labelAggiornaDom;

        await Promise.resolve();
        this.resetValidations();
    }

    async handleSceltaOperazione(event) {
        const scelta = event.detail.value;
        this.sceltaOperazioneValue = scelta;
        console.log("Scelta operazione: " + scelta);
        if (scelta === "Revoca") {
            await this.getRevocaData();
        } else if (scelta === "Aggiorna") {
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
            // Data Richiesta: 20260413 - 20260413_Revisione_Testi_MyAqp_13042026.md - Item 1
            if (this.isRevoca) {
                messageOperazione = this.labels.labelRevocata;
            }
            this.ticketResultMessage = this.labels.labelSuccessMessageResultDomiciliazione.replace("{!actionDom}", messageOperazione).replace("{!ibanNumber}", this.ibanValue).replace("{!ticketNumber}", this.draftCaseNumber);
        } else if (parsedResponse.Esito === "KO") {
            // Data Richiesta: 20260401 - 20260401_Dettaglio_ISSUE_01042026.md - Item 18
            this.isTicketSuccess = false;
            this.isTicketError = false;
            this.isTicketWarning = true;
            this.ticketResultMessage = this.labels.labelWarningMessageResultDomiciliazione.replace("{!ticketNumber}", this.draftCaseNumber);
        }
    }

    async changeTassonomia() {
        const updateSuccessful = await changeTassonomiaApex({
            caseId: this.draftCaseId,
            tassonomiaName: this.tassonomiaRichiesta
        });
        return updateSuccessful;
    }
}