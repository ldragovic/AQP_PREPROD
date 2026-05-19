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
import basePath from "@salesforce/community/basePath";
import { getCaseOrigin } from "c/aqp_pc_platformdetector";

import LABEL_RECAP_NUM_COMPONENTI from "@salesforce/label/c.AQP_PC_Recap_Numero_Componenti";
import LABEL_RECAP_NUM_COMPONENTI_ISEE_DSU from "@salesforce/label/c.AQP_PC_Recap_Numero_Componenti_ISEE_DSU";
import LABEL_NUM_PERSONE_DIMORA from "@salesforce/label/c.AQP_PC_Label_Numero_Persone_Dimora";
import LABEL_NUM_COMPONENTI_ISEE_DSU from "@salesforce/label/c.AQP_PC_Label_Numero_Componenti_ISEE_DSU";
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
import Description from "@salesforce/schema/Account.Description";
import LABEL_RECAP_TASSONOMIA from "@salesforce/label/c.AQP_PC_Recap_Tassonomia";
import LABEL_RECAP_CONTRATTO from "@salesforce/label/c.AQP_PC_Recap_Contratto";
import LABEL_RECAP_BP from "@salesforce/label/c.AQP_PC_Recap_BP";
import LABEL_RECAP_INDIRIZZO from "@salesforce/label/c.AQP_PC_Recap_Indirizzo";
import LABEL_RECAP_MOTIVAZIONE from "@salesforce/label/c.AQP_PC_Recap_MotivazioneRichiesta";
import LABEL_FORM_TITLE from "@salesforce/label/c.AQP_PC_Form_VariazioneRecapito_Title";
import LABEL_PATH_STEP1 from "@salesforce/label/c.AQP_PC_Path_Step1_ContractChoice";
import LABEL_PATH_STEP2 from "@salesforce/label/c.AQP_PC_Path_Step2_InfoCollection";
import LABEL_PATH_STEP3 from "@salesforce/label/c.AQP_PC_Path_Step3_CaseCreation";
import LABEL_STEP_TITLE_1 from "@salesforce/label/c.AQP_PC_Step_Title_1_BP_Contract";
import LABEL_STEP_TITLE_2 from "@salesforce/label/c.AQP_PC_Step_Title_2_InfoCollection";
import LABEL_STEP_TITLE_3 from "@salesforce/label/c.AQP_PC_Step_Title_3_InfoRecap";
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
import LABEL_INDIRIZZO from "@salesforce/label/c.AQP_PC_Label_Indirizzo";
import LABEL_VIA from "@salesforce/label/c.AQP_PC_Label_Via";
import LABEL_CITTA from "@salesforce/label/c.AQP_PC_Label_Citta";
import LABEL_PAESE from "@salesforce/label/c.AQP_PC_Label_Paese";
import LABEL_CAP from "@salesforce/label/c.AQP_PC_Label_CAP";
import LABEL_PROVINCIA from "@salesforce/label/c.AQP_PC_Label_Provincia";
import LABEL_STREET_NUMBER from "@salesforce/label/c.AQP_PC_StreetNumber";
import LABEL_MOTIVAZIONE from "@salesforce/label/c.AQP_PC_Label_MotivazioneRichiesta";
import LABEL_PLACEHOLDER_MOTIVAZIONE from "@salesforce/label/c.AQP_PC_Placeholder_MotivazioneRichiesta";
import LABEL_SEARCH_ADDRESS from "@salesforce/label/c.AQP_PC_Label_SearchAddress";
import LABEL_VALIDATION_MOTIVAZIONE from "@salesforce/label/c.AQP_PC_Validation_Motivazione_Required";
import LABEL_TOAST_TITLE_INFO from "@salesforce/label/c.AQP_PC_Toast_Title_Info";
import LABEL_BP_CODE from "@salesforce/label/c.AQP_PC_AFCons_BpCode";
import LABEL_IN_QUALITA_DI from "@salesforce/label/c.AQP_PC_Label_InQualitaDi";
import LABEL_AMMINISTRATORE from "@salesforce/label/c.AQP_PC_BollWeb_Value_Amministratore";
import LABEL_VAT from "@salesforce/label/c.AQP_PC_BollWeb_Field_Partita_IVA";
import LABEL_CF from "@salesforce/label/c.AQP_PC_BonusIdrico_CF_Label";
import LABEL_CASE_SUBJECT from "@salesforce/label/c.AQP_PC_VarRecapito_Case_Subject";
import LABEL_CASE_DESCRIPTION from "@salesforce/label/c.AQP_PC_VarRecapito_Case_Description";
import LABEL_GENERIC_LINK from "@salesforce/label/c.AQP_PC_Generic_Link";
// Data Richiesta: 20260408 - 20260408_revisione_Testi_MyAqp_08042026.md - Item 15
import LABEL_NAZIONE from "@salesforce/label/c.AQP_PC_Label_Nazione";
import LABEL_VARECAPITO_RECAP_INDIRIZZO from "@salesforce/label/c.AQP_PC_VarRecapito_Recap_Indirizzo";
// Data Richiesta: 20260410 - 20260410_Revisione Testi MyAQP_10042026.md - Item 4
import LABEL_TASSONOMIA from "@salesforce/label/c.AQP_PC_Label_Tassonomia";

export default class AQP_PC_FormTemplateLwc extends NavigationMixin(LightningElement) {
    labels = {
        labelNumeroPersoneDimora: LABEL_NUM_PERSONE_DIMORA,
        labelNumeroComponentiIseeDsu: LABEL_NUM_COMPONENTI_ISEE_DSU,
        draftNumberTitle: LABEL_DRAFT_NUMBER,
        draftUltimaModificaTitle: LABEL_DRAFT_LAST_MODIFIED,
        draftSaveButton: LABEL_DRAFT_SAVE_BUTTON,
        recapNumComponenti: LABEL_RECAP_NUM_COMPONENTI,
        recapNumComponentiIseeDsu: LABEL_RECAP_NUM_COMPONENTI_ISEE_DSU,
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
        labelSelectContract: LABEL_SELECT_CONTRACT_BUTTON,
        formTitle: LABEL_FORM_TITLE,
        pathStep1: LABEL_PATH_STEP1,
        pathStep2: LABEL_PATH_STEP2,
        pathStep3: LABEL_PATH_STEP3,
        stepTitle1: LABEL_STEP_TITLE_1,
        stepTitle2: LABEL_STEP_TITLE_2,
        stepTitle3: LABEL_STEP_TITLE_3,
        labelIndirizzo: LABEL_INDIRIZZO,
        labelVia: LABEL_VIA,
        labelCitta: LABEL_CITTA,
        labelPaese: LABEL_NAZIONE,
        labelCAP: LABEL_CAP,
        labelProvincia: LABEL_PROVINCIA,
        labelCivico: LABEL_STREET_NUMBER,
        labelMotivazioneRichiesta: LABEL_MOTIVAZIONE,
        labelSearchAddress: LABEL_SEARCH_ADDRESS,
        placeholderMotivazioneRichiesta: LABEL_PLACEHOLDER_MOTIVAZIONE,
        validationMotivazioneRequired: LABEL_VALIDATION_MOTIVAZIONE,
        toastTitleInfo: LABEL_TOAST_TITLE_INFO,
        labelBpCode: LABEL_BP_CODE,
        labelName: LABEL_GENERIC_NAME,
        labelInQualitaDi: LABEL_IN_QUALITA_DI,
        valueAmministratore: LABEL_AMMINISTRATORE,
        labelAddressOrRegistered: LABEL_ADDRESS_OR_REGISTERED,
        valueNoResidenceAddress: LABEL_NO_RESIDENCE_ADDRESS,
        labelBusinessName: LABEL_BUSINESS_NAME,
        valueNoBusinessName: LABEL_NO_BUSINESS_NAME,
        labelCF: LABEL_CF,
        labelVAT: LABEL_VAT,
        selectBpButton: LABEL_SELECT_BP_BUTTON,
        labelContract: LABEL_CONTRACT_LABEL,
        labelCA: LABEL_CA_LABEL,
        labelStartDate: LABEL_START_DATE,
        selectContractButton: LABEL_SELECT_CONTRACT_BUTTON,
        genericError: LABEL_GENERIC_ERROR,
        buttonAssociaBP: LABEL_BUTTON_ASSOCIA_BP,
        caseSubject: LABEL_CASE_SUBJECT,
        caseDescription: LABEL_CASE_DESCRIPTION,
        genericLink: LABEL_GENERIC_LINK,

        recapTassonomia: LABEL_RECAP_TASSONOMIA,
        recapContratto: LABEL_RECAP_CONTRATTO,
        recapBP: LABEL_RECAP_BP,
        recapIndirizzo: LABEL_RECAP_INDIRIZZO,
        recapMotivazioneRichiesta: LABEL_RECAP_MOTIVAZIONE,
        recapNuovoIndirizzo: LABEL_VARECAPITO_RECAP_INDIRIZZO,
        // Data Richiesta: 20260410 - 20260410_Revisione Testi MyAQP_10042026.md - Item 4
        labelTassonomia: LABEL_TASSONOMIA
    };

    //TITOLI E LABEL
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
    tassonomiaRichiesta = "Variazione – Recapito – Recapito";
    bpInput;
    bpId;
    caId;
    contractInput;
    contractId;
    indirizzoValue = "";
    indirizzoStreet = "";
    indirizzoCity = "";
    indirizzoCountry = "";
    indirizzoCap = "";
    indirizzoProvincia = "";
    indirizzoCivico = "";
    motivazioneRichiesta = "";
    /*denominazioneValue;
    confermaInput;*/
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

    // Data Richiesta: 20260410 - 20260410_Revisione Testi MyAQP_10042026.md - Item 4
    get showStepHeader() {
        return !this.isFourthStep && !this.isThirdStep;
    }

    get step2SectionClass() {
        // Sempre nel DOM (non distrutto dal template if:true) per permettere
        // all'API Google Maps di caricarsi prima che l'utente arrivi allo step 2,
        // evitando il ritardo nella comparsa del campo "ricerca indirizzo".
        return this.isSecondStep ? "slds-tabs_card roundedTilesBottom slds-p-around_small" : "slds-hide";
    }

    isAddressLoading = false;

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
        const wasFirstStep = this.isFirstStep;
        this.currentStep = this.currentStep + 1;

        if (wasFirstStep) {
            // Spinner overlay localizzato sull'area indirizzo, copre
            // l'eventuale ritardo residuo del caricamento dell'API Maps.
            // eslint-disable-next-line @lwc/lwc/no-async-operation
            this.isAddressLoading = true;
            setTimeout(() => {
                this.isAddressLoading = false;
            }, 1200);
        }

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
        this.isLoading = true;
        console.log("label promo: " + this.labels.promo_fatt_online);
        try {
            await this.getCaseBozza(); //ADATTARE
            await this.getBusinessPartnerInfo();
            this.hasDoneConnectedCallback = true;
        } catch (error) {
        } finally {
            this.isLoading = false;
        }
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
    /*async getDraftInfo(fieldList, draftId) {
        getBozzaInfo({
            fieldList: fieldList,
            caseId: draftId
        })
            .then((result) => {
                this.draftCaseNumber = result.CaseNumber;
                this.draftLastModifiedData = result.LastModifiedDate;
                this.indirizzoValue = JSON.parse(result.AQP_PC_Input_Parameters__c).AQP_Indirizzo__c;
                this.motivazioneRichiesta = JSON.parse(result.AQP_PC_Input_Parameters__c).AQP_Motivazione__c;
                this.indirizzoStreet = JSON.parse(result.AQP_PC_Input_Parameters__c).Street;
                this.indirizzoCity = JSON.parse(result.AQP_PC_Input_Parameters__c).City;
                this.indirizzoCountry = JSON.parse(result.AQP_PC_Input_Parameters__c).Country;
                this.indirizzoCap = JSON.parse(result.AQP_PC_Input_Parameters__c).PostalCode;
                this.indirizzoProvincia = JSON.parse(result.AQP_PC_Input_Parameters__c).Provincia;
            })
            .catch((error) => {
                console.log(error);
            });
    }*/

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

                    this.indirizzoValue = this.normalizeInputValue(draftSavedData.AQP_Indirizzo__c);
                    this.motivazioneRichiesta = this.normalizeInputValue(draftSavedData.AQP_Motivazione__c);
                    this.indirizzoStreet = this.normalizeInputValue(draftSavedData.Street);
                    this.indirizzoCity = this.normalizeInputValue(draftSavedData.City);
                    this.indirizzoCountry = this.normalizeInputValue(draftSavedData.Country);
                    this.indirizzoCap = this.normalizeInputValue(draftSavedData.PostalCode);
                    this.indirizzoProvincia = this.normalizeInputValue(draftSavedData.Provincia);
                    this.indirizzoCivico = this.normalizeInputValue(draftSavedData.civico);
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
        const description = this.formatLabel(this.labels.caseDescription, this.indirizzoValue, this.motivazioneRichiesta);
        let caseJson = {
            Case: {
                Subject: "Variazione Recapito",
                Origin: getCaseOrigin(),
                Description: "Modifica recapito a: " + this.indirizzoValue + " per la seguente motivazione:  " + this.motivazioneRichiesta,
                /*Subject: this.labels.caseSubject,
                Description: description,*/
                AQP_BillingAccount__c: this.caId,
                // Data Richiesta: 20260410 - 20260410_Dettaglio_ISSUE_10042026.md - Item ID68
                AQP_Contract__c: this.contractId,
                //START 10/12/2025 AM - Variazioni Clienti
                AQP_PC_Input_Parameters__c: this.variazioniInputParameters
                //END 10/12/2025 AM - Variazioni Clienti
            }
        };

        await this.createCaseApex(caseJson);
    }

    popolateDataRecap() {
        let selectedContract = this.contractList.find((contract) => contract.id === this.contractId);

        let selectedBusinessPartner = this.bpList.find((businessPartner) => businessPartner.id === this.bpInput);

        let recapData = [
            {
                sectionName: { label: this.labels.dateRecapInfo },
                sectionFields: [
                    // Data Richiesta: 20260410 - 20260410_Revisione Testi MyAQP_10042026.md - Item 4
                    {
                        label: this.labels.labelTassonomia,
                        value: this.tassonomiaRichiesta
                    },
                    {
                        label: this.labels.labelBpCode,
                        value: selectedBusinessPartner.recordTitle.value
                    },
                    {
                        label: this.labels.labelContract,
                        value: selectedContract.recordTitle.value
                    },
                    { label: this.labels.recapNuovoIndirizzo, value: this.indirizzoValue },
                    {
                        label: this.labels.recapMotivazioneRichiesta,
                        value: this.motivazioneRichiesta
                    }
                ]
            }
        ];

        return recapData;
    }

    async getBusinessPartnerInfo() {
        this.noRecordFound = false;
        this.isLoading = true;
        try {
            const result = await getBpList({});
            console.log("Result GET BUSINESS PARTNER: ", JSON.stringify(result));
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
                    if (this.contractList && this.contractList.length > 1) {
                        this.recordList = [...this.contractList];
                    }
                } else {
                    this.selectionMode = "bp";
                    this.recordList = [...tempAccountList];
                }
                this.showAssociaOtherBp = true;
            } else {
                this.noRecordFound = true;
                this.noRecordMessage = this.labels.noBpMessage;
                this.associaBp = true;
                this.showAssociaOtherBp = false;
                this.selectionMode = "bp";
            }
        } catch (error) {
            console.log("Error: ", error);
            this.noRecordFound = true;
            this.noRecordMessage = this.labels.bpRetrieveError;
            this.showAssociaOtherBp = false;
        } finally {
            this.isLoading = false;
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

    normalizeInputValue(value) {
        if (value === null || value === undefined) {
            return "";
        }

        const normalized = String(value).trim();
        return normalized === "undefined" || normalized === "null" ? "" : normalized;
    }

    handleAddressChange(event) {
        const addressDetail = event?.detail || {};
        const splitStreet = this.splitStreetAndCivic(addressDetail.street);

        if (splitStreet.street !== null) {
            this.indirizzoStreet = splitStreet.street;
        }

        const subpremise = addressDetail.subpremise ? addressDetail.subpremise.trim() : "";
        if (subpremise) {
            this.indirizzoCivico = subpremise;
            return;
        }

        if (splitStreet.civic) {
            this.indirizzoCivico = splitStreet.civic;
            return;
        }

        this.indirizzoCivico = "";
    }

    splitStreetAndCivic(streetValue) {
        if (!streetValue) {
            return { street: null, civic: null };
        }

        const normalizedStreet = streetValue.trim();
        if (!normalizedStreet) {
            return { street: null, civic: null };
        }

        const streetWithCivicMatch = normalizedStreet.match(/^(.*?)(?:,\s*|\s+)(\d+[A-Za-z0-9\/-]*)$/);
        if (!streetWithCivicMatch) {
            return { street: normalizedStreet, civic: null };
        }

        return {
            street: streetWithCivicMatch[1] ? streetWithCivicMatch[1].trim() : normalizedStreet,
            civic: streetWithCivicMatch[2] ? streetWithCivicMatch[2].trim() : null
        };
    }

    extractCivicFromStreet(streetValue) {
        return this.splitStreetAndCivic(streetValue).civic;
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

        // prendo il componente indirizzo
        const indirizzoCmp = this.template.querySelector("[data-id='newIndirizzo']");
        const splitStreet = this.splitStreetAndCivic(indirizzoCmp.street);

        this.indirizzoStreet = this.normalizeInputValue(splitStreet.street !== null ? splitStreet.street : indirizzoCmp.street);
        this.indirizzoCity = this.normalizeInputValue(indirizzoCmp.city);
        this.indirizzoCountry = this.normalizeInputValue(indirizzoCmp.country);
        this.indirizzoCap = this.normalizeInputValue(indirizzoCmp.postalCode);
        this.indirizzoProvincia = this.normalizeInputValue(indirizzoCmp.province);

        const civicoCmp = this.template.querySelector("[data-id='newCivico']");
        const civicoFromAddress = this.normalizeInputValue(splitStreet.civic);
        this.indirizzoCivico = this.normalizeInputValue(civicoCmp?.value) || this.indirizzoCivico || civicoFromAddress;

        this.indirizzoValue = [this.indirizzoStreet, this.indirizzoCivico, this.indirizzoCity, this.indirizzoCap, this.indirizzoProvincia].filter((part) => part).join(", ");

        console.log("indirizzoCmp: ", indirizzoCmp);
        console.log("indirizzoValue: ", this.indirizzoValue);
        // value è un oggetto con { street, city, country, postalCode, province }

        console.log("!indirizzoCmp.street: " + !indirizzoCmp.street);
        console.log("!indirizzoCmp.city: " + !indirizzoCmp.city);
        console.log("!indirizzoCmp.country: " + !indirizzoCmp.country);
        console.log("!indirizzoCmp.postalCode: " + !indirizzoCmp.postalCode);
        console.log("!indirizzoCmp.province: " + !indirizzoCmp.province);

        // controllo che tutti i campi richiesti siano compilati
        if (!indirizzoCmp.street || !indirizzoCmp.city || !indirizzoCmp.country || !indirizzoCmp.postalCode || !indirizzoCmp.province) {
            indirizzoCmp.reportValidity();
            validationTwoPassed = false;
        } else {
            //indirizzoCmp.setCustomValidity(""); // reset error
            indirizzoCmp.reportValidity();
        }

        if (!this.indirizzoCivico) {
            civicoCmp.reportValidity();
            validationTwoPassed = false;
        } else {
            civicoCmp.reportValidity();
        }

        // motivazione
        const motInputCmp = this.template.querySelector("[data-id='motivoRichiesta']");
        this.motivazioneRichiesta = motInputCmp.value;

        if (!this.motivazioneRichiesta || this.motivazioneRichiesta.trim() === "") {
            motInputCmp.setCustomValidity(this.labels.validationMotivazioneRequired);
            motInputCmp.reportValidity();
            validationTwoPassed = false;
        } else {
            motInputCmp.setCustomValidity("");
            motInputCmp.reportValidity();
        }

        return validationTwoPassed;
    }

    // Data Richiesta: 20260420 - 20260420_Revisione_Testi_MyAqp_20042026.md - Item 3
    resetValidations() {
        //Reset Validazioni — solo sugli input visibili (esclude step nascosti via slds-hide)
        this.template.querySelectorAll("lightning-input, lightning-textarea, lightning-combobox").forEach((inp) => {
            if (!inp.closest(".slds-hide")) {
                inp.setCustomValidity("");
                inp.reportValidity();
            }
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
        //START 10/12/2025 AM - Variazioni Clienti
        this.variazioniInputParameters = JSON.stringify({
            AQP_Indirizzo__c: this.indirizzoValue,
            AQP_Motivazione__c: this.motivazioneRichiesta,
            Street: this.indirizzoStreet,
            City: this.indirizzoCity,
            Country: this.indirizzoCountry,
            PostalCode: this.indirizzoCap,
            Provincia: this.indirizzoProvincia,
            civico: this.indirizzoCivico,
            IsVariazioni: true,
            MotivazioneVariazioni: this.motivazioneRichiesta,
            CA: this.caId,
            Bp: this.bpId,
            Contract: this.contractId
        });
        //END 10/12/2025 AM - Variazioni Clienti
        let caseJson = {
            Case: {
                /*Subject: this.labels.caseSubject,
                Description: this.formatLabel(this.labels.caseDescription, this.indirizzoValue, this.motivazioneRichiesta),
                */
                Subject: "Variazione Recapito",
                Origin: getCaseOrigin(),
                Description: "Modifica recapito a: " + this.indirizzoValue + " per la seguente motivazione:  " + this.motivazioneRichiesta,
                AQP_BillingAccount__c: this.caId,
                // Data Richiesta: 20260410 - 20260410_Dettaglio_ISSUE_10042026.md - Item ID68
                AQP_Contract__c: this.contractId,
                AQP_PC_Input_Parameters__c: this.variazioniInputParameters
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

    get draftContractNumber() {
        return this.selectedContract?.AQP_Numero_Contratto__c || this.contrattoObj?.AQP_Numero_Contratto__c || this.contractFullList?.find((contract) => contract.Id === this.contractId)?.AQP_Numero_Contratto__c || this.contractList?.find((contract) => contract.id === this.contractId)?.recordTitle?.value || null;
    }

    get draftBpCode() {
        return this.codiceBp || this.bpCode || this.contractFullList?.find((contract) => contract.Id === this.contractId)?.AQP_CustomerAccount__r?.AQP_Business_Partner__c || this.contractFullList?.find((contract) => contract.Id === this.contractId)?.Account?.Parent?.AQP_Business_Partner__c || this.bpSObjectList?.find((businessPartner) => businessPartner.Id === this.bpInput)?.AQP_Business_Partner__c || this.bpList?.find((businessPartner) => businessPartner.id === this.bpInput)?.recordTitle?.value || null;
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
        // FIX SCROLL IN BASSO TOAST
        const activeElement = this.template.activeElement || document.activeElement;
        if (activeElement && typeof activeElement.blur === "function") {
            activeElement.blur();
        }

        showCentralizedToast(this, ...arguments);
        return;
    }

    formatLabel(template, ...values) {
        return (template || "").replace(/\{(\d+)\}/g, (match, idx) => {
            const value = values[Number(idx)];
            return value === null || value === undefined ? "" : value;
        });
    }

    get promoTextBefore() {
        const text = this.labels.promo_fatt_online || "";
        const parts = text.split("{LINK}");
        return parts[0] || "";
    }

    get promoTextAfter() {
        const text = this.labels.promo_fatt_online || "";
        const parts = text.split("{LINK}");
        if (parts.length <= 1) {
            return "";
        }
        return parts.slice(1).join("{LINK}");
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

    get bollettaMailUrl() {
        const origin = window.location.origin;
        const baseUrl = `${origin}${basePath}`;
        return `${baseUrl}/bollettamail`;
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