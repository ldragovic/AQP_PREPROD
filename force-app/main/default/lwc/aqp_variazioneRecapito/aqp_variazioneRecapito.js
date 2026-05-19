import { LightningElement, api } from "lwc";
import getBpList from "@salesforce/apex/AQP_PC_ProcessiController.getCustomerBpList";
import getContractList from "@salesforce/apex/AQP_PC_ProcessiController.getCustomerContractList";
import createCase from "@salesforce/apex/AQP_PC_ProcessiController.createWebCase";
import createDraftCase from "@salesforce/apex/AQP_PC_ProcessiController.createCaseBozza";
import updateDraftCase from "@salesforce/apex/AQP_PC_ProcessiController.updateCaseBozza";
import getDraftCaseList from "@salesforce/apex/AQP_PC_ProcessiController.getCaseBozza";
import getBozzaInfo from "@salesforce/apex/AQP_PC_ProcessiController.getCaseInfo";
import deleteCaseBozza from "@salesforce/apex/AQP_PC_ProcessiController.deleteDraft";
import Toast from "lightning/toast";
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
        associaBpMessage: LABEL_ASSOCIA_BP_MESSAGE
    };

    //TITOLI E LABEL
    formTitle = "MODIFICA RECAPITO";
    pathStepOneLabel = "SCELTA CONTRATTO";
    pathStepTwoLabel = "RACCOLTA INFORMAZIONI";
    pathStepThreeLabel = "CREAZIONE CASE";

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

    //CASE ED INPUTS
    tassonomiaRichiesta = "Domiciliazione - Servizi - Autorizzazione";
    bpInput;
    bpId;
    contractInput;
    contractId;
    emailValue;
    motivazioneRichiesta;
    /*denominazioneValue;
    confermaInput;*/
    fieldInputMap = [];

    // GESTIONE BP E CONTRATTO
    noRecordFound = false;
    noRecordMessage = "Nessun BP trovato";
    showAssociaOtherBp = false;
    associaBp = false;
    reselectBp = false;
    showAssociaBpModal = false;

    //SPINNER
    isLoading = false;

    /*GET PER GLI STEPS*/
    currentStep = 1;
    lastStep = 4;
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

    get isLastStep() {
        return this.currentStep === this.lastStep;
    }

    get stepTitle() {
        if (this.isFirstStep) {
            return "FirstStepTitle";
        } else if (this.isSecondStep) {
            return "SecondStepTitle";
        } else if (this.isThirdStep) {
            return "ThirdStepTitle";
        }
    }

    modificaContratto() {
        this.showInfoContract = false;
        this.reselectBp = false;
        this.noRecordFound = false;
        this.recordList = this.bpList;
        //SBIANCO  CONTRATTO E BP SCELTO
        this.contractId = null;
        this.contractInput = null;
        this.bpId = null;
        this.bpInput = null;
        this.showAssociaOtherBp = true;
    }

    //GESTIONE NEXT E PREVIOUS
    isNextDisabled = false;
    isPreviousDisabled = false;
    buttonNextLabel = this.labels.nextButton;

    scrollTopOfThePage() {
        window.scrollTo({
            top: 0,
            behavior: "smooth"
        });
    }

    //--------------------UI METHODS E WIZARD NAVIGATION---------------------------
    async handleNext() {
        try {
            this.isLoading = true;
            this.scrollTopOfThePage();

            //PREINCREMENTO RACCOLGO DATI
            //MI PRENDO OGNI VOLTA I VALORI NEI CAMPI DI INPUT
            if (this.getFormDataByStep() === true) {
                if (this.isSecondStep === true) {
                    this.isPreviousDisabled = false;
                } else if (this.isThirdStep === true) {
                    await this.createTicket();
                }

                this.currentStep = this.currentStep + 1;

                //POST INCREMENTO
                if (this.isThirdStep === true) {
                    this.buttonNextLabel = this.labels.buttonCreateCase;

                    this.fieldInputMap = this.popolateDataRecap(); //adattare
                    console.log("Dati raccolti: ", JSON.stringify(this.fieldInputMap));
                } else if (this.isLastStep === true) {
                    console.log("Sto a next del ultimo creazione");
                }
            }
        } catch (error) {
            console.error(JSON.stringify(error.message));
        } finally {
            this.isLoading = false;
        }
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
    }

    //--------------------CONNECTED CALLBACK--------------------------
    hasDoneConnectedCallback = false;
    async connectedCallback() {
        await this.withLoading(async () => {
            await this.getCaseBozza(); //ADATTARE
            await this.getBusinessPartnerInfo();
            this.hasDoneConnectedCallback = true;
        });
    }

    //-------------------METODI APEX-----------------------------------
    async createCaseApex(caseJson) {
        createCase({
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
        getBozzaInfo({
            fieldList: fieldList,
            caseId: draftId
        })
            .then((result) => {
                this.draftCaseNumber = result.CaseNumber;
                this.draftLastModifiedData = result.LastModifiedDate;
                this.ibanValue = result.AQP_Iban__c;
            })
            .catch((error) => {
                console.log(error);
            });
    }

    //----------------------INSERT DRAFT CASE APEX---------------------------------
    async insertDraftCase(caseJson) {
        createDraftCase({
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
        updateDraftCase({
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
        let caseJson = {
            Case: {
                //ADATTARE QUI DENTRO
                Subject: "Domiciliazione",
                Origin: getCaseOrigin(),
                AQP_Iban__c: this.ibanValue,
                AQP_IBAN_Estero__c: this.bicInput
            }
        };

        await this.createCaseApex(caseJson);
    }

    popolateDataRecap() {
        //ADATTARE QUI DENTRO
        let selectedContract = this.contractList.find((contract) => contract.id === this.contractId);

        let selectedBusinessPartner = this.bpList.find((businessPartner) => businessPartner.id === this.bpInput);

        let recapData = [
            {
                sectionName: { label: this.labels.dateRecapInfo },
                sectionFields: [
                    {
                        label: "Tassonomia",
                        value: this.tassonomiaRichiesta
                    },
                    {
                        label: "BP",
                        value: selectedBusinessPartner.recordTitle.value
                    },
                    {
                        label: "Contratto",
                        value: selectedContract.recordTitle.value
                    },
                    { label: "IBAN", value: this.ibanValue },
                    { label: "BIC/SWIFT", value: this.bicInput },
                    {
                        label: "Denominazione istituto bancario/pos",
                        value: this.denominazioneValue
                    },
                    {
                        label: "Attivazione/Revoca",
                        value: this.confermaInput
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
                                label: "Codice BP",
                                value: acc.AQP_Business_Partner__c
                            },
                            recordSubTitle: {
                                label: "Nome",
                                value: acc.Name
                            },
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
                            footer: { label: "Seleziona BP", value: acc.Id }
                        };

                        tempAccountList.push(tempBp);
                    });

                    this.bpList = tempAccountList;
                    if (this.bpList.length === 1) {
                        this.bpInput = this.bpList[0].id;
                        this.bpId = this.bpList[0].id;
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
        this.isLoading = true;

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
                } else {
                    this.recordList = tempContractList;
                }
            } else {
                this.noRecordFound = true;
                this.noRecordMessage = this.labels.noContractMessage;
                this.reselectBp = true;
            }

            this.isLoading = false;
            return this.contractList;
        } catch (error) {
            this.reselectBp = true;
            this.noRecordFound = true;
            this.noRecordMessage = this.labels.contractRetrieveError;
            this.isLoading = false;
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
        let emialInputCmp = this.template.querySelector("[data-id='newEmail']");

        const isEmailValid = (email) => /^[a-zA-Z0-9._-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/.test(email);

        this.ibanValue = emialInputCmp.value;
        if (this.checkIsNullField(this.emailValue)) {
            emialInputCmp.setCustomValidity("Inserire un'email'");
            emialInputCmp.reportValidity();
            validationTwoPassed = false;
        } else if (isEmailValid(this.emailValue)) {
            emialInputCmp.setCustomValidity("Inserire un'email in un formato valido");

            emialInputCmp.reportValidity();
            validationTwoPassed = false;
        }

        let motInputCmp = this.template.querySelector("[data-id='motivoRichiesta']");
        this.bicInput = motInputCmp.value;

        if (this.checkIsNullField(this.bicInput)) {
            motInputCmp.setCustomValidity("Inserire un BIC");
            motInputCmp.reportValidity();
            validationTwoPassed = false;
        }

        return validationTwoPassed;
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
        }
        return validationPassed;
    }

    //------------------DRAFT OPERATION HANDLERS------------------//
    async saveDraft() {
        this.getFormDataByStep();
        this.isLoading = true;
        let caseJson = {
            Case: {
                Subject: "TIPOLOGIA TICKET",
                AQP_Iban__c: this.ibanValue,
                AQP_IBAN_Estero__c: this.bicInput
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

            let draftfieldList = ["CaseNumber", "LastModifiedDate", "AQP_Iban__c"];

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

    showLwrToast(toastTitle, toastMessage, toastVariant) {
        Toast.show(
            {
                label: toastTitle,
                message: toastMessage,
                mode: "dismissible",
                variant: toastVariant
            },
            this
        );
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
}