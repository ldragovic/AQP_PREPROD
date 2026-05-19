import { LightningElement, api } from "lwc";
import getBpList from "@salesforce/apex/AQP_PC_ProcessiController.getCustomerBpList";
import getContractList from "@salesforce/apex/AQP_PC_ProcessiController.getCustomerContractList";
import createCase from "@salesforce/apex/AQP_PC_ProcessiController.createWebCase";
import createDraftCase from "@salesforce/apex/AQP_PC_ProcessiController.createCaseBozza";
import updateDraftCase from "@salesforce/apex/AQP_PC_ProcessiController.updateCaseBozza";
import getDraftCaseList from "@salesforce/apex/AQP_PC_ProcessiController.getCaseBozza";
import getBozzaInfo from "@salesforce/apex/AQP_PC_ProcessiController.getCaseInfo";
import deleteCaseBozza from "@salesforce/apex/AQP_PC_ProcessiController.deleteDraft";
import { showLwrToast as showCentralizedToast } from "c/aQP_lwrToastService";
import { getCaseOrigin } from "c/aqp_pc_platformdetector";
import { NavigationMixin } from "lightning/navigation";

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

export default class AQP_PC_FormTemplateLwc extends NavigationMixin(
    LightningElement
) {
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
        associaBpMessage: LABEL_ASSOCIA_BP_MESSAGE
    };

    // TITOLI E LABEL
    formTitle = "FORM TITLE";
    pathStepOneLabel = "STEP1";
    pathStepTwoLabel = "STEP2";
    pathStepThreeLabel = "STEP3";
    pathStepFourLabel = "STEP4";

    // GESTIONE SCHERMATE
    compilazioneForm = true;
    ticketResultMessage;
    isTicketSuccess = false;
    isTicketError = false;
    showInfoContract = false;
    showFooterDetail = false;

    // GESTIONE BOZZE
    @api draftCaseId;
    draftCaseNumber;
    draftLastModifiedData;
    draftCaseList = [];
    showModalBozze = false;
    recordList = [];

    // CASE ED INPUTS
    tassonomiaRichiesta = "Domiciliazione - Servizi - Autorizzazione";
    bpInput;
    bpId;
    contractInput;
    contractId;
    ibanValue;
    bicInput;
    denominazioneValue;
    confermaInput;
    fieldInputMap = [];

    // GESTIONE BP/CONTRATTO
    noRecordFound = false;
    noRecordMessage = "Nessun BP trovato";
    showAssociaOtherBp = false;
    associaBp = false;
    reselectBp = false;
    showAssociaBpModal = false;

    // SPINNER
    isLoading = false;

    /* GET PER GLI STEPS */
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
    get isLastStep() {
        return this.currentStep === this.lastStep;
    }

    get stepTitle() {
        if (this.isFirstStep) return "FirstStepTitle";
        if (this.isSecondStep) return "SecondStepTitle";
        if (this.isThirdStep) return "ThirdStepTitle";
        if (this.isFourthStep) return "FourthStepTitle";
        return "";
    }

    modificaContratto() {
        this.showInfoContract = false;
        this.reselectBp = false;
        this.noRecordFound = false;
        this.recordList = this.bpList;
        this.contractId = null;
        this.contractInput = null;
        this.bpId = null;
        this.bpInput = null;
        this.showAssociaOtherBp = true;
    }

    // NAV
    isNextDisabled = false;
    isPreviousDisabled = false;
    buttonNextLabel = this.labels.nextButton;

    scrollTopOfThePage() {
        window.scrollTo({ top: 0, behavior: "smooth" });
    }

    // -------------------- UI METHODS / WIZARD --------------------
    async handleNext() {
        await this.withLoading(async () => {
            this.scrollTopOfThePage();

            if (this.getFormDataByStep()) {
                if (this.isSecondStep) {
                    this.isPreviousDisabled = false;
                } else if (this.isFourthStep) {
                    await this.createTicket(); // aspetta davvero
                }

                this.currentStep = this.currentStep + 1;

                if (this.isFourthStep) {
                    this.buttonNextLabel = this.labels.buttonCreateCase;
                    this.fieldInputMap = this.popolateDataRecap();
                    console.log(
                        "Dati raccolti: ",
                        JSON.stringify(this.fieldInputMap)
                    );
                } else if (this.isLastStep) {
                    console.log("Sto a next del ultimo creazione");
                }
            }
        });
    }

    handlePrevious() {
        this.scrollTopOfThePage();
        if (this.currentStep === 1) {
            this.isPreviousDisabled = true;
        } else {
            if (this.currentStep === this.lastStep) {
                this.buttonNextLabel = this.labels.nextButton;
            }
            this.currentStep = this.currentStep - 1;
        }
        if (this.compilazioneForm === false) {
            this.compilazioneForm = true;
        }
    }

    async handleFooterSelect(event) {
        await this.withLoading(async () => {
            if (event.detail.selectedType === "BP") {
                this.bpInput = event.detail.id;
                this.bpId = event.detail.id;
                await this.getContractByBP(this.bpId);
                this.recordList = this.contractList;
            } else {
                this.showInfoContract = true;
                this.contractInput = event.detail.id;
                this.contractId = event.detail.id;
            }
        });
    }

    // -------------------- CONNECTED CALLBACK --------------------
    async connectedCallback() {
        await this.withLoading(async () => {
            await this.getCaseBozza();
            await this.getBusinessPartnerInfo();
        });
    }

    // ------------------- METODI APEX (rifatti) -------------------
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
            this.ticketResultMessage =
                this.labels.ticketCreated + " " + this.draftCaseNumber; // Data Richiesta: 20260409 - 20260409_Revisione Testi MyAQP_09042026.md - Item 12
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
                const objtemp = {
                    id: item.Id,
                    title: item.CaseNumber,
                    shortDesc:
                        this.labels.lastModifiedDateMessage +
                        this.formatDate(item.LastModifiedDate),
                    longDesc:
                        (item.Account ? item.Account.Name : "") +
                        "  " +
                        (item.AQP_Contract__r
                            ? item.AQP_Contract__r.AQP_Numero_Contratto__c
                            : "") +
                        "  " +
                        (item.AQP_BillingAccount__r
                            ? item.AQP_BillingAccount__r
                                  .vlocity_cmt__PremisesId__r.Name
                            : ""),
                    selectedItem: false
                };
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
            const result = await getBozzaInfo({ fieldList, caseId: draftId });
            this.draftCaseNumber = result.CaseNumber;
            this.draftLastModifiedData = this.formatDate(
                result.LastModifiedDate
            );
            this.ibanValue = result.AQP_Iban__c;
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
            this.draftLastModifiedData = this.formatDate(
                result.LastModifiedDate
            );

            this.showLwrToast(
                this.labels.toastTitleSuccess,
                this.labels.toastDraftSuccess,
                "success"
            );
            return result;
        } catch (error) {
            console.log(error?.message || error);
            this.showLwrToast(
                this.labels.toastTitleError,
                this.labels.toastDraftError,
                "error"
            );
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
            this.showLwrToast(
                this.labels.toastTitleSuccess,
                this.labels.toastDraftSuccess,
                "success"
            );
            return result;
        } catch (error) {
            console.log("updateDraftCaseApex error: ", error);
            this.showLwrToast(
                this.labels.toastTitleError,
                error.message || "Errore",
                "error"
            );
            throw error;
        }
    }

    async deleteDraftCase(draftCaseId) {
        try {
            const result = await deleteCaseBozza({ caseId: draftCaseId });
            this.showLwrToast(
                this.labels.toastTitleSuccess,
                this.labels.toastDraftDelete,
                "success"
            );
            await this.getCaseBozza(); // riallinea UI
            return result;
        } catch (error) {
            this.showLwrToast(
                this.labels.toastTitleWarning,
                this.labels.toastDraftError,
                "error"
            );
            await this.getCaseBozza();
            throw error;
        }
    }

    // ------------------- UI OPERATIONS -------------------
    async createTicket() {
        const caseJson = {
            Case: {
                Subject: "Domiciliazione",
                AQP_Iban__c: this.ibanValue,
                AQP_IBAN_Estero__c: this.bicInput
            }
        };
        await this.createCaseApex(caseJson);
    }

    popolateDataRecap() {
        const selectedContract = this.contractList.find(
            (c) => c.id === this.contractId
        );
        const selectedBusinessPartner = this.bpList.find(
            (bp) => bp.id === this.bpInput
        );

        return [
            {
                sectionName: { label: this.labels.dateRecapInfo },
                sectionFields: [
                    { label: "Tassonomia", value: this.tassonomiaRichiesta },
                    {
                        label: "BP",
                        value: selectedBusinessPartner?.recordTitle?.value
                    },
                    {
                        label: "Contratto",
                        value: selectedContract?.recordTitle?.value
                    },
                    { label: "IBAN", value: this.ibanValue },
                    { label: "BIC/SWIFT", value: this.bicInput },
                    {
                        label: "Denominazione istituto bancario/pos",
                        value: this.denominazioneValue
                    },
                    { label: "Attivazione/Revoca", value: this.confermaInput }
                ]
            }
        ];
    }

    async getBusinessPartnerInfo() {
        this.noRecordFound = false;
        try {
            const result = await getBpList({});

            if ((result?.length || 0) > 0) {
                const tempAccountList = result.map((acc) => ({
                    id: acc.Id,
                    recordTitle: {
                        label: "Codice BP",
                        value: acc.AQP_Business_Partner__c
                    },
                    recordSubTitle: { label: "Nome", value: acc.Name },
                    recordFields: [
                        { label: "In qualità di", value: "Amministratore" },
                        {
                            label: "Indirizzo di Residenza/Sede Legale",
                            value: this.checkIsNullField(
                                acc.vlocity_cmt__PremisesId__r?.Name
                            )
                                ? "No indirizzo di residenza"
                                : acc?.vlocity_cmt__PremisesId__r?.Name
                        },
                        {
                            label: "Ragione Sociale",
                            value: this.checkIsNullField(
                                acc.AQP_Ragione_Sociale__c
                            )
                                ? "Nessuna ragione sociale"
                                : acc.AQP_Ragione_Sociale__c
                        },
                        {
                            label: "Codice Fiscale",
                            value: acc.AQP_Codice_Fiscale__c
                        },
                        { label: "Partita IVA", value: acc.AQP_Partita_Iva__c }
                    ],
                    showFooter: true,
                    footer: { label: "Seleziona BP", value: acc.Id }
                }));

                this.bpList = tempAccountList;
                if (this.bpList.length === 1) {
                    this.bpInput = this.bpList[0].id;
                    await this.getContractByBP(this.bpInput);
                } else {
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
                const tempContractList = result.map((contract) => ({
                    id: contract.Id,
                    recordTitle: {
                        label: "Contratto",
                        value: contract?.AQP_Numero_Contratto__c
                    },
                    recordSubTitle: {
                        label: "Nome",
                        value: contract?.Account?.Parent?.Name
                    },
                    recordFields: [
                        { label: "CA", value: contract?.Account?.Name },
                        { label: "Data partenza", value: contract?.StartDate }
                    ],
                    showFooter: true,
                    footer: {
                        label: "Seleziona il Contratto",
                        value: contract?.Id
                    }
                }));

                this.contractList = tempContractList;
                if (this.contractList.length === 1) {
                    this.contractInput = tempContractList[0].id;
                    this.contractId = tempContractList[0].id;
                    this.showInfoContract = true;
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

    // ------------------- VALIDATION -------------------
    checkIsNullField(fieldValue) {
        return (
            fieldValue === null || fieldValue === undefined || fieldValue === ""
        );
    }

    validateStepOne() {
        if (!this.bpInput || !this.contractInput) {
            this.showLwrToast(
                this.labels.toastTitleWarning,
                this.labels.selectBpWarning,
                "warning"
            );
            return false;
        }
        return true;
    }

    validateStepTwo() {
        let ok = true;

        const ibanInputCmp = this.template.querySelector(
            "[data-id='ibanInput']"
        );
        this.ibanValue = ibanInputCmp?.value;
        if (this.checkIsNullField(this.ibanValue)) {
            ibanInputCmp.setCustomValidity("Inserire un IBAN");
            ibanInputCmp.reportValidity();
            ok = false;
        } else if (
            this.ibanValue.length !== 27 ||
            this.ibanValue.startsWith("IT") === false
        ) {
            ibanInputCmp.setCustomValidity(
                "Inserire un IBAN Italiano di 27 caratteri"
            );
            ibanInputCmp.reportValidity();
            ok = false;
        } else {
            ibanInputCmp.setCustomValidity("");
            ibanInputCmp.reportValidity();
        }

        const bicInputCmp = this.template.querySelector("[data-id='bicInput']");
        this.bicInput = bicInputCmp?.value;
        if (this.checkIsNullField(this.bicInput)) {
            bicInputCmp.setCustomValidity("Inserire un BIC");
            bicInputCmp.reportValidity();
            ok = false;
        } else if (this.bicInput.length < 8) {
            bicInputCmp.setCustomValidity("Inserire un BIC di 8 caratteri");
            bicInputCmp.reportValidity();
            ok = false;
        } else {
            bicInputCmp.setCustomValidity("");
            bicInputCmp.reportValidity();
        }

        const nomeBancaInput = this.template.querySelector(
            "[data-id='denominazioneInput']"
        );
        this.denominazioneValue = nomeBancaInput?.value;
        if (this.checkIsNullField(this.denominazioneValue)) {
            nomeBancaInput.setCustomValidity(
                "Inserire il nome dell'istituto bancario"
            );
            nomeBancaInput.reportValidity();
            ok = false;
        } else {
            nomeBancaInput.setCustomValidity("");
            nomeBancaInput.reportValidity();
        }

        return ok;
    }

    validateStepThree() {
        let ok = true;
        const confermaInputCmp = this.template.querySelector(
            "[data-id='confermaInput']"
        );
        this.confermaInput = confermaInputCmp?.value;

        if (this.checkIsNullField(this.confermaInput)) {
            confermaInputCmp.setCustomValidity(
                "Inserire la tipologia della domiciliazione"
            );
            confermaInputCmp.reportValidity();
            ok = false;
        } else {
            confermaInputCmp.setCustomValidity("");
            confermaInputCmp.reportValidity();
        }
        return ok;
    }

    resetValidations() {
        this.template
            .querySelectorAll(
                "lightning-input, lightning-textarea, lightning-combobox"
            )
            .forEach((inp) => {
                inp.setCustomValidity("");
                inp.reportValidity();
            });
    }

    getFormDataByStep() {
        let ok = true;
        this.resetValidations();

        if (this.isFirstStep) ok = this.validateStepOne();
        else if (this.isSecondStep) ok = this.validateStepTwo();
        else if (this.isThirdStep) ok = this.validateStepThree();

        return ok;
    }

    // ------------------ DRAFT HANDLERS ------------------
    async saveDraft() {
        await this.withLoading(async () => {
            this.getFormDataByStep();
            const caseJson = {
                Case: {
                    Subject: "TIPOLOGIA TICKET",
                    Origin: getCaseOrigin(),
                    AQP_Iban__c: this.ibanValue,
                    AQP_IBAN_Estero__c: this.bicInput
                }
            };

            if (!this.draftCaseId) {
                await this.insertDraftCase(caseJson);
            } else {
                await this.updateDraftCaseApex(caseJson);
            }
        });
    }

    async handleBozzaSelect(event) {
        await this.withLoading(async () => {
            if (event.detail !== null && event.detail !== undefined) {
                this.draftCaseId = event.detail;
                const draftfieldList = [
                    "CaseNumber",
                    "LastModifiedDate",
                    "AQP_Iban__c"
                ];
                await this.getDraftInfo(draftfieldList, this.draftCaseId);
            } else {
                this.showLwrToast(
                    this.labels.toastTitleWarning,
                    this.labels.toastDraftSelect,
                    "info"
                );
            }
        });
    }

    async handleBozzaDelete(event) {
        if (event.detail != null && event.detail != undefined) {
            this.showModalBozze = false;
            await this.withLoading(async () => {
                await this.deleteDraftCase(event.detail);
            });
        } else {
            this.showLwrToast(
                this.labels.toastTitleWarning,
                this.labels.toastDraftSelect,
                "info"
            );
        }
    }

    // ------------------------ UTILITY ------------------------
    async withLoading(fn) {
        this.isLoading = true;
        try {
            return await fn();
        } catch (error) {
            console.error("withLoading error:", error);
            this.showLwrToast(
                this.labels.toastTitleError,
                (error && (error.body?.message || error.message)) ||
                    "Si è verificato un errore",
                "error"
            );
            // consumiamo l'errore per evitare unhandledrejection
            return undefined;
        } finally {
            this.isLoading = false;
        }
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

    // ------------------------ NAV ------------------------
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
}