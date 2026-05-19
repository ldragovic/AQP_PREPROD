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
import { NavigationMixin } from "lightning/navigation";
import { getCaseOrigin } from "c/aqp_pc_platformdetector";

/* Existing labels already used in file */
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

/* Reuse labels from previous LWC (AssociaBP) to avoid duplicates */
import LABEL_BP_CODE from "@salesforce/label/c.AQP_AssociaBP_Summary_CodiceClienteBP";
import LABEL_IN_QUALITA_DI from "@salesforce/label/c.AQP_AssociaBP_Summary_InQualitaDi";
import LABEL_AMMINISTRATORE from "@salesforce/label/c.AQP_AssociaBP_Amministratore";
import LABEL_CF from "@salesforce/label/c.AQP_AssociaBP_Label_CF";

/* New labels for this component */
import LABEL_FORM_TITLE from "@salesforce/label/c.AQP_PC_Form_VariazioneNucleoFamiliare_Title";
import LABEL_PATH_STEP1 from "@salesforce/label/c.AQP_PC_Path_Step1_ContractChoice";
import LABEL_PATH_STEP2 from "@salesforce/label/c.AQP_PC_Path_Step2_InfoCollection";
import LABEL_PATH_STEP3 from "@salesforce/label/c.AQP_PC_Path_Step3_CaseCreation";
import LABEL_STEP_TITLE_1 from "@salesforce/label/c.AQP_PC_Step_Title_1_BP_Contract";
import LABEL_STEP_TITLE_2 from "@salesforce/label/c.AQP_PC_Step_Title_2_InfoCollection";
import LABEL_STEP_TITLE_3 from "@salesforce/label/c.AQP_PC_Step_Title_3_InfoRecap";
import LABEL_BUTTON_ASSOCIA_BP from "@salesforce/label/c.AQP_PC_Button_Associa_BP";
import LABEL_NUM_PERSONE_DIMORA from "@salesforce/label/c.AQP_PC_Label_Numero_Persone_Dimora";
import LABEL_NUM_COMPONENTI_ISEE_DSU from "@salesforce/label/c.AQP_PC_Label_Numero_Componenti_ISEE_DSU";
import LABEL_NUM_UNITA_ABITATIVE from "@salesforce/label/c.AQP_PC_VarComp_N_Unit_abitative";
import LABEL_RECAP_TASSONOMIA from "@salesforce/label/c.AQP_PC_Recap_Tassonomia";
import LABEL_RECAP_CONTRATTO from "@salesforce/label/c.AQP_PC_Recap_Contratto";
import LABEL_RECAP_NUM_COMPONENTI from "@salesforce/label/c.AQP_PC_Recap_Numero_Componenti";
import LABEL_RECAP_NUM_COMPONENTI_ISEE_DSU from "@salesforce/label/c.AQP_PC_Recap_Numero_Componenti_ISEE_DSU";
import LABEL_GENERIC_NAME from "@salesforce/label/c.AQP_PC_Generic_Name";
import LABEL_ADDRESS_OR_REGISTERED from "@salesforce/label/c.AQP_PC_AddressOrRegisteredOffice";
import LABEL_NO_RESIDENCE_ADDRESS from "@salesforce/label/c.AQP_PC_No_Residence_Address";
import LABEL_BUSINESS_NAME from "@salesforce/label/c.AQP_PC_BusinessName";
import LABEL_NO_BUSINESS_NAME from "@salesforce/label/c.AQP_PC_No_BusinessName";
import LABEL_VAT_NUMBER from "@salesforce/label/c.AQP_PC_VAT_Number";
import LABEL_SELECT_BP_BUTTON from "@salesforce/label/c.AQP_PC_BPSelector";
import LABEL_CONTRACT_LABEL from "@salesforce/label/c.AQP_PC_Contract_Label";
import LABEL_CA_LABEL from "@salesforce/label/c.AQP_PC_CA_Label";
import LABEL_START_DATE from "@salesforce/label/c.AQP_PC_Start_Date";
import LABEL_SELECT_CONTRACT_BUTTON from "@salesforce/label/c.AQP_PC_Select_Contract_Button";
import LABEL_VALIDATION_NUMCOMP_REQ from "@salesforce/label/c.AQP_PC_Validation_NumComp_Required";
import LABEL_VALIDATION_NUMCOMPBONUS_REQ from "@salesforce/label/c.AQP_PC_Validation_NumCompBonus_Required";
import LABEL_GENERIC_ERROR from "@salesforce/label/c.AQP_PC_Generic_Error";
import LABEL_CASE_SUBJECT from "@salesforce/label/c.AQP_PC_VarNucleo_Case_Subject";
import LABEL_OPTION_YES from "@salesforce/label/c.AQP_PC_Option_Yes";
import LABEL_OPTION_NO from "@salesforce/label/c.AQP_PC_Option_No";
import LABEL_HELPTEXT_NUM_PERSONE from "@salesforce/label/c.AQP_PC_HelpText_NumeroPersone";
import LABEL_HELPTEXT_NUM_UNITA from "@salesforce/label/c.AQP_PC_HelpText_NumeroUnitaAbitative";
// Data Richiesta: 20260408 - 20260408_revisione_Testi_MyAqp_08042026.md - Item 9
import LABEL_VARIAZ_COMP_SUBTITLE from "@salesforce/label/c.AQP_PC_VariazComp_subtitle";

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
        /* New + reused */
        formTitle: LABEL_FORM_TITLE,
        pathStep1: LABEL_PATH_STEP1,
        pathStep2: LABEL_PATH_STEP2,
        pathStep3: LABEL_PATH_STEP3,
        stepTitle1: LABEL_STEP_TITLE_1,
        stepTitle2: LABEL_STEP_TITLE_2,
        stepTitle3: LABEL_STEP_TITLE_3,
        buttonAssociaBP: LABEL_BUTTON_ASSOCIA_BP,
        labelNumeroPersoneDimora: LABEL_NUM_PERSONE_DIMORA,
        labelNumeroComponentiIseeDsu: LABEL_NUM_COMPONENTI_ISEE_DSU,
        labelNumeroUnitaAbitative: LABEL_NUM_UNITA_ABITATIVE,
        helpTextNumPersone: LABEL_HELPTEXT_NUM_PERSONE,
        helpTextNumUnita: LABEL_HELPTEXT_NUM_UNITA,
        variazioneSubtitle: LABEL_VARIAZ_COMP_SUBTITLE,
        recapTassonomia: LABEL_RECAP_TASSONOMIA,
        recapContratto: LABEL_RECAP_CONTRATTO,
        recapNumComponenti: LABEL_RECAP_NUM_COMPONENTI,
        recapNumComponentiIseeDsu: LABEL_RECAP_NUM_COMPONENTI_ISEE_DSU,
        labelBpCode: LABEL_BP_CODE,
        labelName: LABEL_GENERIC_NAME,
        labelInQualitaDi: LABEL_IN_QUALITA_DI,
        valueAmministratore: LABEL_AMMINISTRATORE,
        labelAddressOrRegistered: LABEL_ADDRESS_OR_REGISTERED,
        valueNoResidenceAddress: LABEL_NO_RESIDENCE_ADDRESS,
        labelBusinessName: LABEL_BUSINESS_NAME,
        valueNoBusinessName: LABEL_NO_BUSINESS_NAME,
        labelCF: LABEL_CF,
        labelVAT: LABEL_VAT_NUMBER,
        selectBpButton: LABEL_SELECT_BP_BUTTON,
        labelContract: LABEL_CONTRACT_LABEL,
        labelCA: LABEL_CA_LABEL,
        labelStartDate: LABEL_START_DATE,
        selectContractButton: LABEL_SELECT_CONTRACT_BUTTON,
        validationNumCompReq: LABEL_VALIDATION_NUMCOMP_REQ,
        validationNumCompBonusReq: LABEL_VALIDATION_NUMCOMPBONUS_REQ,
        genericError: LABEL_GENERIC_ERROR,
        caseSubject: LABEL_CASE_SUBJECT,
        optionYes: LABEL_OPTION_YES,
        optionNo: LABEL_OPTION_NO
    };

    //TITOLI E LABEL (UI via labels)
    formTitle = this.labels.formTitle;
    pathStepOneLabel = this.labels.pathStep1;
    pathStepTwoLabel = this.labels.pathStep2;
    pathStepThreeLabel = this.labels.pathStep3;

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
    bpList = [];
    contractList = [];

    //CASE ED INPUTS
    tassonomiaRichiesta = "Variazione - Componenti Nucleo Familiare - Numero"; // backend value (keep ITA)
    bpInput;
    bpId;
    caId;
    contractInput;
    contractId;
    numeroComponenti;
    numeroComponentiBonus;
    numeroUnitaAbitative;
    fieldInputMap = [];

    // GESTIONE BP E CONTRATTO
    noRecordFound = false;
    noRecordMessage = this.labels.noBpMessage;
    showAssociaOtherBp = false;
    associaBp = false;
    reselectBp = false;
    showAssociaBpModal = false;

    //SPINNER
    isLoading = false;

    //START 10/12/2025 AM - Variazioni Clienti
    variazioniInputParameters;
    //END 10/12/2025 AM - Variazioni Clienti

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

    get isLastStep() {
        return this.currentStep === this.lastStep;
    }

    get isCreateCaseStep() {
        return this.isThirdStep;
    }

    get stepTitle() {
        if (this.isFirstStep) {
            return this.labels.stepTitle1;
        } else if (this.isSecondStep) {
            return this.labels.stepTitle2;
        } else if (this.isThirdStep) {
            return this.labels.stepTitle3;
        }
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
        return this.isCreateCaseStep ? this.labels.buttonCreateCase : this.labels.nextButton;
    }

    get isSubmitDisabled() {
        return (
            this.isNextDisabled ||
            (this.isCreateCaseStep && !this.informativaAperturaCaseChecked)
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

        // 1) Valida senza toccare isLoading / without withLoading
        if (!this.getFormDataByStep()) {
            // Se non passa, lascia il form renderizzato e gli errori visibili
            return;
        }

        // 2) Esegui eventuali operazioni async con spinner
        if (this.isSecondStep) {
            this.isPreviousDisabled = false;
            await this.withLoading(() => this.saveDraft());
        } else if (this.isThirdStep) {
            await this.withLoading(() => this.createTicket());
        }

        // 3) Avanza step e logica post-incremento
        this.currentStep = this.currentStep + 1;

        if (this.isThirdStep) {
            this.fieldInputMap = this.popolateDataRecap();
            console.log("Dati raccolti: ", JSON.stringify(this.fieldInputMap));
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

            this.syncBonusVisibilityByContractId(this.contractId);
            console.log("catTariffa: " + event.detail.catTariffa);
            console.log("showNumCompBonus: " + this.showNumCompBonus);
        }
    }

    //--------------------CONNECTED CALLBACK--------------------------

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

    hasDoneConnectedCallback = false;
    async connectedCallback() {
        await this.withLoading(async () => {
            await this.getCaseBozza();
            await this.getBusinessPartnerInfo();
            this.hasDoneConnectedCallback = true;
        });
    }

    //-------------------METODI APEX-----------------------------------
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

                this.ticketResultMessage = this.labels.ticketCreated + " " + this.draftCaseNumber;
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
    async getCaseBozza() {
        getDraftCaseList({ tassonomia: this.tassonomiaRichiesta })
            .then((result) => {
                let tempRecordList = [];
                for (var item of result) {
                    var objtemp = {};
                    objtemp.id = item.Id;
                    objtemp.title = item.CaseNumber;
                    objtemp.shortDesc = this.labels.lastModifiedDateMessage + this.formatDate(item.LastModifiedDate);

                    let descriptionInfo = (item.Account != undefined ? item.Account.Name : "") + "  " + (item.AQP_Contract__r != undefined ? item.AQP_Contract__r.AQP_Numero_Contratto__c : "") + "  " + (item.AQP_BillingAccount__r != undefined ? item.AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.Name : "");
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
            .then(async (result) => {
                this.draftCaseNumber = result.CaseNumber;
                this.draftLastModifiedData = result.LastModifiedDate;
                if (result.AQP_PC_Input_Parameters__c) {
                    let draftSavedData = JSON.parse(result?.AQP_PC_Input_Parameters__c);

                    if (draftSavedData) {
                        this.numeroComponenti = draftSavedData.NumeroComponenti ? draftSavedData.NumeroComponenti : null;
                        this.numeroComponentiBonus = draftSavedData.NumeroComponentiBonus ? draftSavedData.NumeroComponentiBonus : null;
                        this.numeroUnitaAbitative = draftSavedData.NumeroUnitaAbitative ? draftSavedData.NumeroUnitaAbitative : null;
                        this.bpId = draftSavedData.BP ? draftSavedData.BP : null;
                        this.bpInput = this.bpId;
                        this.caId = draftSavedData.CA ? draftSavedData.CA : null;

                        if (this.bpId) {
                            await this.getContractByBP(this.bpId); // MI SERVE PER POPOLARE LA LISTA DEI CONTRATTI
                        }

                        this.contractInput = draftSavedData.Contract;
                        this.contractId = draftSavedData.Contract;
                        this.showInfoContract = true;
                        this.syncBonusVisibilityByContractId(this.contractId);
                    }
                }

                /*this.numeroComponenti = JSON.parse(result.AQP_PC_Input_Parameters__c).NumeroComponenti;
                this.numeroComponentiBonus = JSON.parse(result.AQP_PC_Input_Parameters__c).NumeroComponentiBonus;*/
            })
            .catch((error) => {
                console.log(error);
            });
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

    createCaseJson() {
        this.variazioniInputParameters = JSON.stringify({
            NumeroComponenti: this.numeroComponenti,
            NumeroComponentiBonus: this.numeroComponentiBonus,
            NumeroUnitaAbitative: this.numeroUnitaAbitative,
            BP: this.bpId,
            CA: this.caId,
            Contract: this.contractId,
            IsVariazioni: true
        });

        const descriptionMap = {
            "Numero di componenti": this.numeroComponenti,
            "Numero componenti appartenenti al nucleo familiare ISEE/DSU": this.numeroComponentiBonus,
            "Numero di unita abitative/immobiliari": this.numeroUnitaAbitative
        };

        const descriptionValue = this.buildDescriptionByField(descriptionMap);

        const caseJson = {
            Case: {
                Subject: "Variazione Nucleo Familiare",
                //Subject: this.labels.caseSubject,
                Origin: getCaseOrigin(),
                Description: descriptionValue,
                //START 10/12/2025 AM - Variazioni Clienti
                AQP_PC_Input_Parameters__c: JSON.stringify({
                    NumeroComponenti: this.numeroComponenti,
                    NumeroComponentiBonus: this.numeroComponentiBonus,
                    NumeroUnitaAbitative: this.numeroUnitaAbitative,
                    BP: this.bpId,
                    CA: this.caId,
                    Contract: this.contractId
                }),
                AQP_BillingAccount__c: this.caId
            }
        };

        return caseJson;
    }

    //METODO PER LA FIX CAMPI NULL IN DESCRIPTION
    buildDescriptionByField(fieldMap) {
        const descriptionLines = [];

        //CICLO SULLA MAPPA DESCRIZIONE
        Object.entries(fieldMap).forEach(([fieldName, fieldValue]) => {
            console.log(fieldName, fieldValue);
            if (!this.checkIsNullField(fieldValue)) {
                //GESTISCO I BOOLEANI CON SI/NO
                //const value = typeof fieldValue === "boolean" ? (fieldValue ? "Sì" : "No") : fieldValue;
                const value = typeof fieldValue === "boolean" ? (fieldValue ? this.labels.optionYes : this.labels.optionNo) : fieldValue;

                descriptionLines.push(`${fieldName}: ${value}`);
            }
        });

        return descriptionLines.join("\n");
    }

    async createTicket() {
        // Strings below are sent to backend: keep Italian wording
        this.isLoading = true;
        const caseJson = this.createCaseJson();

        await this.createCaseApex(caseJson);
    }

    popolateDataRecap() {
        let selectedContract = this.contractList.find((contract) => contract.id === this.contractId);

        let selectedBusinessPartner = this.bpList.find((businessPartner) => businessPartner.id === this.bpInput);

        this.syncBonusVisibilityByContractId(this.contractId);

        const sectionFields = [
            {
                label: this.labels.recapTassonomia,
                value: this.tassonomiaRichiesta
            },
            {
                label: this.labels.labelBpCode,
                value: selectedBusinessPartner.recordTitle.value
            },
            {
                label: this.labels.recapContratto,
                value: selectedContract.recordTitle.value
            },
            { label: this.labels.recapNumComponenti, value: this.numeroComponenti }
        ];

        // Data Richiesta: 20260414 - 20260414_Revisione_Testi_MyAqp_14042026.md - Item 1
        /* RIMOSSO - campo Numero Componenti ISEE/DSU nascosto permanentemente per coerenza modulistica
        if (this.showNumCompBonus) {
            sectionFields.push({
                label: this.labels.recapNumComponentiIseeDsu,
                value: this.numeroComponentiBonus
            });
        }
        */

        sectionFields.push({
            label: this.labels.labelNumeroUnitaAbitative,
            value: this.numeroUnitaAbitative
        });

        let recapData = [
            {
                sectionName: { label: this.labels.dateRecapInfo },
                sectionFields: sectionFields
            }
        ];

        return recapData;
    }

    syncBonusVisibilityByContractId(contractId) {
        const selectedContract = this.contractList?.find((contract) => contract.id === contractId);
        if (!selectedContract) {
            return;
        }

        this.showNumCompBonus = !(selectedContract.catTariffa === "APD2_C");
        if (!this.showNumCompBonus) {
            this.numeroComponentiBonus = null;
        }
    }

    async getBusinessPartnerInfo() {
        this.noRecordFound = false;
        this.isLoading = true;
        getBpList({})
            .then(async (result) => {
                if (result?.length > 0) {
                    let tempAccountList = [];
                    result.forEach((acc) => {
                        let tempBp = {
                            id: acc.Id,
                            recordTitle: {
                                label: this.labels.labelBpCode,
                                value: acc.AQP_Business_Partner__c
                            },
                            recordSubTitle: {
                                label: this.labels.labelName,
                                value: acc.Name
                            },
                            recordFields: [
                                {
                                    label: this.labels.labelAddressOrRegistered,
                                    value: this.checkIsNullField(acc.vlocity_cmt__PremisesId__r?.Name) === true ? this.labels.valueNoResidenceAddress : acc?.vlocity_cmt__PremisesId__r?.Name
                                },
                                {
                                    label: this.labels.labelCF,
                                    value: acc.AQP_Codice_Fiscale__c
                                },
                                {
                                    label: this.labels.labelVAT,
                                    value: acc.AQP_Partita_Iva__c
                                }
                            ],
                            showFooter: true,
                            footer: { label: this.labels.selectBpButton, value: acc.Id }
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
        this.isLoading = true;
        this.showAssociaOtherBp = false;
        try {
            const result = await getContractList({ accountId: businessPartnerId });

            if ((result?.length || 0) > 0) {
                console.log("CONTRATTI BY BP: ", JSON.stringify(result));
                let tempContractList = [];
                result.forEach((contract) => {
                    if (contract.AQP_Categoria_tariffa__c === "APD2_C" || contract.AQP_Categoria_tariffa__c === "APD2") {
                        let tempContract = {
                            id: contract.Id,
                            catTariffa: contract.AQP_Categoria_tariffa__c,
                            caId: contract.AccountId,
                            recordTitle: {
                                label: this.labels.labelContract,
                                value: contract?.AQP_Numero_Contratto__c
                            },
                            recordSubTitle: {
                                label: this.labels.labelName,
                                value: contract?.Account?.vlocity_cmt__PremisesId__r?.Name
                            },
                            showFooter: true,
                            footer: {
                                label: this.labels.selectContractButton,
                                value: contract?.Id
                            }
                        };
                        tempContractList.push(tempContract);
                    }
                });

                this.contractFullList = result.filter(
                    (contract) => contract.AQP_Categoria_tariffa__c === "APD2_C" || contract.AQP_Categoria_tariffa__c === "APD2"
                );
                this.contractList = tempContractList;
                if (this.contractList.length === 1) {
                    this.contractInput = tempContractList[0].id;
                    this.contractId = tempContractList[0].id;
                    this.caId = tempContractList[0].caId;
                    this.showNumCompBonus = !(tempContractList[0].catTariffa === "APD2_C");
                    this.showInfoContract = true;
                } else {
                    this.recordList = tempContractList;
                }
            } else {
                this.noRecordFound = true;
                this.noRecordMessage = this.labels.noContractMessage;
                this.reselectBp = true;
            }

            this.isLoading = false;
        } catch (error) {
            this.reselectBp = true;
            this.noRecordFound = true;
            this.noRecordMessage = this.labels.contractRetrieveError;
            this.isLoading = false;
        }
    }

    //--------------------------------VALIDATION METHODS---------------------------------------
    checkIsNullField(fieldValue) {
        return fieldValue === null || fieldValue === undefined || fieldValue === "";
    }

    validateStepOne() {
        if (!this.bpInput || !this.contractInput) {
            this.showLwrToast(this.labels.toastTitleWarning, this.labels.selectBpWarning, "warning");
            return false;
        }
        return true;
    }

    validateStepTwo() {
        let validationTwoPassed = true;

        // 1) NUMERO COMPONENTI – sempre obbligatorio
        const numCompCmp = this.template.querySelector("[data-id='numComponenti']");
        if (numCompCmp) {
            this.numeroComponenti = numCompCmp.value;
            console.log("numeroComponenti: ", this.numeroComponenti);

            if (!this.numeroComponenti || String(this.numeroComponenti).trim() === "") {
                numCompCmp.setCustomValidity(this.labels.validationNumCompReq);
                numCompCmp.reportValidity();
                validationTwoPassed = false;
            } else {
                numCompCmp.setCustomValidity("");
                numCompCmp.reportValidity();
            }
        }

        // Data Richiesta: 20260414 - 20260414_Revisione_Testi_MyAqp_14042026.md - Item 1
        /* RIMOSSO - validazione campo Numero Componenti ISEE/DSU nascosto permanentemente
        // 2) NUMERO COMPONENTI ISEE/DSU – SOLO SE showNumCompBonus = true
        if (this.showNumCompBonus) {
            const numComBonusCmp = this.template.querySelector("[data-id='numComponentiBonus']");

            if (numComBonusCmp) {
                this.numeroComponentiBonus = numComBonusCmp.value;

                if (!this.numeroComponentiBonus || String(this.numeroComponentiBonus).trim() === "") {
                    numComBonusCmp.setCustomValidity(this.labels.validationNumCompBonusReq);
                    numComBonusCmp.reportValidity();
                    validationTwoPassed = false;
                } else {
                    numComBonusCmp.setCustomValidity("");
                    numComBonusCmp.reportValidity();
                }
            }
        } else {
            // quando è condominio / APD2_C il campo non è richiesto
            this.numeroComponentiBonus = null; // o '' se preferisci
        }
        */
        this.numeroComponentiBonus = null;

        const numUnitaAbitativeCmp = this.template.querySelector("[data-id='numUnitaAbitative']");
        if (numUnitaAbitativeCmp) {
            this.numeroUnitaAbitative = numUnitaAbitativeCmp.value;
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
            validationPassed = this.validateStepTwo();
        }
        return validationPassed;
    }

    //------------------DRAFT OPERATION HANDLERS------------------//
    async saveDraft() {
        this.getFormDataByStep();
        this.isLoading = true;
        //START 10/12/2025 AM - Variazioni Clienti
        this.variazioniInputParameters = JSON.stringify({
            NumeroComponenti: this.numeroComponenti,
            NumeroComponentiBonus: this.numeroComponentiBonus,
            NumeroUnitaAbitative: this.numeroUnitaAbitative,
            BP: this.bpId,
            CA: this.caId,
            Contract: this.contractId,
            IsVariazioni: true
        });
        //END 10/12/2025 AM - Variazioni Clienti
        // Strings below are sent to backend: keep Italian wording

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

            let draftfieldList = ["CaseNumber", "LastModifiedDate", "AQP_PC_Input_Parameters__c"];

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
            self = this;
            this.showLwrToast(this.labels.toastTitleError, (error && (error.body?.message || error.message)) || this.labels.genericError, "error");
            // consumiamo l'errore per evitare unhandledrejection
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
        this[NavigationMixin.Navigate]({
            type: "standard__recordPage",
            attributes: {
                recordId: caseRecordId,
                objectApiName: "Case",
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
}