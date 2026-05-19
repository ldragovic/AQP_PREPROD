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

/* Common / existing labels */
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

/* Reuse existing labels from previous LWCs */
import LABEL_NUM_PERSONE_DIMORA from "@salesforce/label/c.AQP_PC_Label_Numero_Persone_Dimora";
import LABEL_NUM_COMPONENTI_ISEE_DSU from "@salesforce/label/c.AQP_PC_varTipoUso_Unita_abitative";
import LABEL_BP_CODE from "@salesforce/label/c.AQP_AssociaBP_Summary_CodiceClienteBP";
import LABEL_IN_QUALITA_DI from "@salesforce/label/c.AQP_AssociaBP_Summary_InQualitaDi";
import LABEL_AMMINISTRATORE from "@salesforce/label/c.AQP_AssociaBP_Amministratore";
import LABEL_CF from "@salesforce/label/c.AQP_AssociaBP_Label_CF";
import LABEL_BUTTON_ASSOCIA_BP from "@salesforce/label/c.AQP_PC_Button_Associa_BP";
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
import LABEL_RECAP_TASSONOMIA from "@salesforce/label/c.AQP_PC_Recap_Tassonomia";
import LABEL_RECAP_CONTRATTO from "@salesforce/label/c.AQP_PC_Recap_Contratto";
import LABEL_RECAP_NUM_COMPONENTI from "@salesforce/label/c.AQP_PC_Recap_Numero_Componenti";
import LABEL_RECAP_NUM_COMPONENTI_ISEE_DSU from "@salesforce/label/c.AQP_PC_Recap_Numero_Componenti_ISEE_DSU";
import LABEL_RECAP_BP from "@salesforce/label/c.AQP_PC_Recap_BP";

/* Path & step titles reused */
import LABEL_PATH_STEP1 from "@salesforce/label/c.AQP_PC_Path_Step1_ContractChoice";
import LABEL_PATH_STEP2 from "@salesforce/label/c.AQP_PC_Path_Step2_InfoCollection";
import LABEL_PATH_STEP3 from "@salesforce/label/c.AQP_PC_Path_Step3_CaseCreation";
import LABEL_STEP_TITLE_1 from "@salesforce/label/c.AQP_PC_Step_Title_1_BP_Contract";
import LABEL_STEP_TITLE_2 from "@salesforce/label/c.AQP_PC_Step_Title_2_InfoCollection";
import LABEL_STEP_TITLE_3 from "@salesforce/label/c.AQP_PC_Step_Title_3_InfoRecap";

/* New labels specific to this LWC */
import LABEL_FORM_TITLE from "@salesforce/label/c.AQP_PC_Form_VariazioneTipoUsoDomestico_Title";
import LABEL_USO_DOMESTICO_PLACEHOLDER from "@salesforce/label/c.AQP_PC_Placeholder_Selezione_UsoDomestico";
import LABEL_USO_DOM_RES from "@salesforce/label/c.AQP_PC_Option_UsoDomesticoResidente";
import LABEL_USO_DOM_NON_RES from "@salesforce/label/c.AQP_PC_Option_UsoDomesticoNonResidente";
import LABEL_OPTION_YES from "@salesforce/label/c.AQP_PC_Option_Yes";
import LABEL_OPTION_NO from "@salesforce/label/c.AQP_PC_Option_No";
import LABEL_VAR_TIPO_USO_FIELD_TIPO from "@salesforce/label/c.AQP_PC_VarTipoUso_Field_Tipo_Variazione";
import LABEL_VAR_TIPO_USO_DESC_RES from "@salesforce/label/c.AQP_PC_VarTipoUso_Desc_Residente";
import LABEL_VAR_TIPO_USO_DESC_NON_RES from "@salesforce/label/c.AQP_PC_VarTipoUso_Desc_Non_Residente";
import LABEL_TIPO_USO from "@salesforce/label/c.AQP_PC_Label_Tipo_Uso";
import LABEL_TIPO_USO_PRECEDENTE from "@salesforce/label/c.AQP_PC_Recap_Tipo_Uso_Precedente";
// Data Richiesta: 20260408 - 20260408_revisione_Testi_MyAqp_08042026.md - Item 11
import LABEL_VARIAZ_USO_SUBTITLE from "@salesforce/label/c.AQP_PC_VariazUso_subtitle";
// Data Richiesta: 20260408 - 20260408_revisione_Testi_MyAqp_08042026.md - Item 12
import LABEL_VARIAZ_USO_ERRORE_STESSO_USO from "@salesforce/label/c.AQP_PC_VariazUso_ErroreStessoUso";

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

        /* Reused UI labels */

        labelNumeroPersoneDimora: LABEL_NUM_PERSONE_DIMORA,
        labelNumeroComponentiIseeDsu: LABEL_NUM_COMPONENTI_ISEE_DSU,
        buttonAssociaBP: LABEL_BUTTON_ASSOCIA_BP,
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

        /* Recap labels */
        recapTassonomia: LABEL_RECAP_TASSONOMIA,
        recapContratto: LABEL_RECAP_CONTRATTO,
        recapNumComponenti: LABEL_RECAP_NUM_COMPONENTI,
        recapNumComponentiIseeDsu: LABEL_RECAP_NUM_COMPONENTI_ISEE_DSU,
        recapBP: LABEL_RECAP_BP,

        /* Validation + generic */
        validationNumCompReq: LABEL_VALIDATION_NUMCOMP_REQ,
        validationNumCompBonusReq: LABEL_VALIDATION_NUMCOMPBONUS_REQ,
        genericError: LABEL_GENERIC_ERROR,

        /* Form specific */
        formTitle: LABEL_FORM_TITLE,
        pathStep1: LABEL_PATH_STEP1,
        pathStep2: LABEL_PATH_STEP2,
        pathStep3: LABEL_PATH_STEP3,
        stepTitle1: LABEL_STEP_TITLE_1,
        stepTitle2: LABEL_STEP_TITLE_2,
        stepTitle3: LABEL_STEP_TITLE_3,
        labelUsoDomestico: LABEL_TIPO_USO,
        placeholderUsoDomestico: LABEL_USO_DOMESTICO_PLACEHOLDER,
        optionUsoDomesticoRes: LABEL_USO_DOM_RES,
        optionUsoDomesticoNonRes: LABEL_USO_DOM_NON_RES,
        optionYes: LABEL_OPTION_YES,
        optionNo: LABEL_OPTION_NO,
        varTipoUsoFieldTipo: LABEL_VAR_TIPO_USO_FIELD_TIPO,
        varTipoUsoDescRes: LABEL_VAR_TIPO_USO_DESC_RES,
        varTipoUsoDescNonRes: LABEL_VAR_TIPO_USO_DESC_NON_RES,
        recapTipoUso: LABEL_TIPO_USO,
        recapTipoUsoPrecedente: LABEL_TIPO_USO_PRECEDENTE,
        variazioneUsoSubtitle: LABEL_VARIAZ_USO_SUBTITLE,
        variazioneUsoErroreStessoUso: LABEL_VARIAZ_USO_ERRORE_STESSO_USO
    };

    // UI titles / labels
    formTitle = this.labels.formTitle;
    pathStepOneLabel = this.labels.pathStep1;
    pathStepTwoLabel = this.labels.pathStep2;
    pathStepThreeLabel = this.labels.pathStep3;

    // Screens
    compilazioneForm = true;
    ticketResultMessage;
    isTicketSuccess = false;
    isTicketError = false;
    showInfoContract = false;
    showNumCompBonus = false;
    showFooterDetail = false;

    // Drafts
    @api draftCaseId;
    draftCaseNumber;
    draftLastModifiedData;
    draftCaseList = [];
    showModalBozze = false;
    recordList = [];
    selectionMode = "bp";

    // La tassonomia backend resta quella prevista da BBP, mentre il frontend
    // mostra la denominazione del wizard per evitare confusione nel riepilogo.
    tassonomiaRichiesta = "Variazione - Componenti Nucleo Familiare - Numero";
    tassonomiaDisplay = "Variazione - Tipo Uso - Domestico";
    bpInput;
    bpId;
    caId;
    contractInput;
    contractId;
    numeroComponenti;
    numeroComponentiBonus;
    usoDomesticoValue;
    fieldInputMap = [];

    // BP & Contract
    noRecordFound = false;
    noRecordMessage = this.labels.noBpMessage;
    showAssociaOtherBp = false;
    associaBp = false;
    reselectBp = false;
    showAssociaBpModal = false;

    // Spinner
    isLoading = false;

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
        if (this.isFirstStep) return this.labels.stepTitle1;
        else if (this.isSecondStep) return this.labels.stepTitle2;
        else if (this.isThirdStep) return this.labels.stepTitle3;
    }

    get options() {
        return [
            { label: this.labels.optionUsoDomesticoRes, value: "APD2" },
            { label: this.labels.optionUsoDomesticoNonRes, value: "APD2_NR" }
        ];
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
        window.scrollTo({ top: 0, behavior: "smooth" });
    }

    async handleNext() {
        this.scrollTopOfThePage();
        if (!this.getFormDataByStep()) return;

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

        this.currentStep = this.currentStep + 1;

        if (this.isThirdStep) {
            this.fieldInputMap = this.popolateDataRecap();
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

    handleUsoDomesticoChange(event) {
        this.usoDomesticoValue = event.detail.value;
        console.log("usoDomesticoValue: " + this.usoDomesticoValue);
        if (this.usoDomesticoValue === "APD2") {
            this.showNumCompBonus = true;
        } else {
            this.showNumCompBonus = false;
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
        }
    }

    async connectedCallback() {
        this.isLoading = true;
        try {
            await this.getCaseBozza();
            await this.getBusinessPartnerInfo();
        } catch (error) {
        } finally {
            this.isLoading = false;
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
                this.showModalBozze = this.draftCaseList.length > 0;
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
        getBozzaInfo({ fieldList: fieldList, caseId: draftId })
            .then((result) => {
                this.draftCaseNumber = result.CaseNumber;
                this.draftLastModifiedData = result.LastModifiedDate;
                const params = JSON.parse(result.AQP_PC_Input_Parameters__c || "{}");
                this.usoDomesticoValue = params.TipoUsoDomestico;
                this.numeroComponenti = params.NumeroComponenti;
                this.numeroComponentiBonus = params.NumeroComponentiBonus;
            })
            .catch((error) => {
                console.log(error);
            });
    }

    async insertDraftCase(caseJson) {
        return createDraftCase({ allFieldJson: JSON.stringify(caseJson), tassonomiaName: this.tassonomiaRichiesta })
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
        return updateDraftCase({ allFieldJson: JSON.stringify(caseJson), caseId: this.draftCaseId })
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
        let tipoVariazione;
        if (this.usoDomesticoValue === "APD2") {
            //TRADOTTO tipoVariazione = this.labels.varTipoUsoDescRes;
            tipoVariazione = "Richiesta Variazione di Tipo di Uso Domestico verso Uso Domestico Residente";
        } else {
            //TRADOTTO tipoVariazione = this.labels.varTipoUsoDescNonRes;
            tipoVariazione = "Richiesta Variazione di Tipo di Uso Domestico verso Uso Domestico Non Residente";
        }

        const descriptionMap = {
            "Tipo Variazione Uso": tipoVariazione,
            "Numero Componenti": this.numeroComponenti,
            "Numero componenti appartenenti al nucleo familiare ISEE/DSU": this.numeroComponentiBonus

            /* DEscrizione tradotta
            [this.labels.varTipoUsoFieldTipo]: tipoVariazione,
            [this.labels.recapNumComponenti]: this.numeroComponenti,
            [this.labels.labelNumeroComponentiIseeDsu]: this.numeroComponentiBonus
            */
        };

        const descriptionValue = this.buildDescriptionByField(descriptionMap);

        const caseJson = {
            Case: {
                //Subject: this.labels.formTitle,
                Subject: "Variazione Tipo Uso Domestico",
                Origin: getCaseOrigin(),
                Description: descriptionValue,
                AQP_BillingAccount__c: this.caId,
                AQP_PC_Input_Parameters__c: JSON.stringify({
                    TipoUsoDomestico: this.usoDomesticoValue,
                    NumeroComponenti: this.numeroComponenti,
                    NumeroComponentiBonus: this.numeroComponentiBonus
                })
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
                const value = typeof fieldValue === "boolean" ? (fieldValue ? this.labels.optionYes : this.labels.optionNo) : fieldValue;

                descriptionLines.push(`${fieldName}: ${value}`);
            }
        });

        return descriptionLines.join("\n");
    }

    async createTicket() {
        //VA POPOLATO IL CASEJSON CON I CAMPI CHE SI DEVONO POPOLARE
        this.isLoading = true;
        const descriptioToSet = this.generateDescription();
        /*let caseJson = {
            Case: {
                Subject: this.labels.formTitle,
                Description: descriptioToSet,
                AQP_BillingAccount__c: this.caId
            }
        };*/

        const caseJson = this.createCaseJson();
        await this.createCaseApex(caseJson);
    }

    popolateDataRecap() {
        let selectedContract = this.contractList.find((contract) => contract.id === this.contractId);
        let selectedBusinessPartner = this.bpList.find((businessPartner) => businessPartner.id === this.bpInput);

        let usoDomesticoPick = this.options.find((o) => o.value === this.usoDomesticoValue);
        let usoDomesticoPrecedentePick = this.options.find((o) => o.value === selectedContract?.catTariffa);

        let recapData = [
            {
                sectionName: { label: this.labels.dateRecapInfo },
                sectionFields: [
                    { label: this.labels.recapTassonomia, value: this.tassonomiaDisplay },
                    { label: this.labels.recapBP, value: selectedBusinessPartner?.recordTitle?.value },
                    { label: this.labels.recapContratto, value: selectedContract?.recordTitle?.value },
                    { label: this.labels.recapTipoUso, value: usoDomesticoPick?.label },
                    { label: this.labels.recapTipoUsoPrecedente, value: usoDomesticoPrecedentePick?.label },
                    { label: this.labels.recapNumComponenti, value: this.numeroComponenti },
                    { label: this.labels.recapNumComponentiIseeDsu, value: this.numeroComponentiBonus }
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
                                    value: this.checkIsNullField(acc.vlocity_cmt__PremisesId__r?.Name) ? this.labels.valueNoResidenceAddress : acc?.vlocity_cmt__PremisesId__r?.Name
                                },
                                { label: this.labels.labelCF, value: acc.AQP_Codice_Fiscale__c },
                                { label: this.labels.labelVAT, value: acc.AQP_Partita_Iva__c }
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
                    this.selectionMode = "bp";
                }
            })
            .catch((error) => {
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
                let tempContractList = [];
                result.forEach((contract) => {
                    if (contract.AQP_Categoria_tariffa__c === "APD2_NR" || contract.AQP_Categoria_tariffa__c === "APD2") {
                        let usoTemp = this.options.find((o) => o.value === contract.AQP_Categoria_tariffa__c);

                        let tempContract = {
                            id: contract.Id,
                            catTariffa: contract.AQP_Categoria_tariffa__c,
                            caId: contract.AccountId,
                            recordTitle: { label: this.labels.labelContract, value: contract?.AQP_Numero_Contratto__c },
                            recordSubTitle: { label: this.labels.labelName, value: contract?.Account?.vlocity_cmt__PremisesId__r?.Name },
                            recordFields: [
                                {
                                    label: "Tipo Uso",
                                    value: usoTemp.label
                                }
                            ],
                            showFooter: true,
                            footer: { label: this.labels.selectContractButton, value: contract?.Id }
                        };
                        tempContractList.push(tempContract);
                    }
                });

                this.contractFullList = result.filter(
                    (contract) => contract.AQP_Categoria_tariffa__c === "APD2_NR" || contract.AQP_Categoria_tariffa__c === "APD2"
                );
                this.contractList = tempContractList;
                if (this.contractList.length === 1) {
                    this.contractInput = tempContractList[0].id;
                    this.contractId = tempContractList[0].id;
                    this.caId = tempContractList[0].caId;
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
        const usoDomesticoPicklist = this.template.querySelector("[data-id='usoDomestico']");
        if (!usoDomesticoPicklist.value) {
            validationTwoPassed = false;
        }
        usoDomesticoPicklist.reportValidity();

        // Data Richiesta: 20260408 - 20260408_revisione_Testi_MyAqp_08042026.md - Item 12
        // Blocca submit se tipo uso richiesto coincide con tipo uso attuale
        if (usoDomesticoPicklist.value) {
            const selectedContract = this.contractList?.find((c) => c.id === this.contractId);
            const catTariffaAttuale = selectedContract?.catTariffa;
            if (catTariffaAttuale && usoDomesticoPicklist.value === catTariffaAttuale) {
                this.showLwrToast(this.labels.toastTitleWarning, this.labels.variazioneUsoErroreStessoUso, "warning");
                validationTwoPassed = false;
            }
        }

        if (this.usoDomesticoValue === "APD2") {
            const numCompCmp = this.template.querySelector("[data-id='numComponenti']");
            this.numeroComponenti = numCompCmp.value;
            if (!numCompCmp.value) {
                numCompCmp.setCustomValidity(this.labels.validationNumCompReq);
                numCompCmp.reportValidity();
                validationTwoPassed = false;
            } else {
                numCompCmp.setCustomValidity("");
                numCompCmp.reportValidity();
            }

            const numComBonusCmp = this.template.querySelector("[data-id='numComponentiBonus']");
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
        return validationTwoPassed;
    }

    resetValidations() {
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

    async saveDraft() {
        this.getFormDataByStep();
        this.isLoading = true;
        /*const descriptionToSet = this.generateDescription();
        let caseJson = {
            Case: {
                Subject: this.labels.formTitle,
                Description: descriptionToSet,
                AQP_BillingAccount__c: this.caId,
                AQP_PC_Input_Parameters__c: JSON.stringify({
                    TipoUsoDomestico: this.usoDomesticoValue,
                    NumeroComponenti: this.numeroComponenti,
                    NumeroComponentiBonus: this.numeroComponentiBonus
                })
            }
        };*/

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

    async withLoading(fn) {
        this.isLoading = true;
        try {
            return await fn();
        } catch (error) {
            this.showLwrToast(this.labels.toastTitleError, (error && (error.body?.message || error.message)) || this.labels.genericError, "error");
            return undefined;
        } finally {
            this.isLoading = false;
        }
    }

    generateDescription() {
        if (this.usoDomesticoValue === "APD2") {
            return "Richiesta Variazione di Tipo di Uso Domestico verso Uso Domestico Residente\\nNumero di componenti: " + this.numeroComponenti + "\\nNumero componenti appartenenti al nucleo familiare ISEE/DSU: " + this.numeroComponentiBonus;
            /*
            return (
                this.labels.varTipoUsoDescRes +
                "\\n" +
                this.labels.recapNumComponenti +
                ": " +
                this.numeroComponenti +
                "\\n" +
                this.labels.labelNumeroComponentiIseeDsu +
                ": " +
                this.numeroComponentiBonus
            );*/
        } else {
            return "Richiesta Variazione di Tipo di Uso Domestico verso Uso Domestico Non Residente";
            //return this.labels.varTipoUsoDescNonRes;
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
                objectApiName: "Case", // es. 'Case'
                actionName: "view"
            }
        });
    }

    goToAssociaBP(event) {
        this[NavigationMixin.Navigate]({
            type: "comm__namedPage",
            attributes: { name: "AQP_Associazione_BP__c" }
        });
    }

    generateBollettaMailLink() {
        return this[NavigationMixin.GenerateUrl]({
            type: "comm__namedPage",
            attributes: { name: "AQP_Bolletta_Mail__c" }
        });
    }

    goToRecordDetail(event) {
        this.handleNavigation(this.draftCaseId);
    }
    goToHome(event) {
        this[NavigationMixin.Navigate]({
            type: "standard__webPage",
            attributes: { url: "/" }
        });
    }
}