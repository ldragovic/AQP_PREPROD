import { LightningElement, api } from "lwc";
import getBpList from "@salesforce/apex/AQP_PC_ProcessiController.getCustomerBpList";
import getContractList from "@salesforce/apex/AQP_PC_ProcessiController.getCustomerContractList";
// Data Richiesta: 20260413 - 20260413_Dettaglio_ISSUE_13042026.md - Item 75
// import createCase from "@salesforce/apex/AQP_PC_ProcessiController.createWebCase"; // sostituito con createCaseRimborso per routing step 2
import createCase from "@salesforce/apex/AQP_PC_ProcessiController.createCaseRimborso";
import createDraftCase from "@salesforce/apex/AQP_PC_ProcessiController.createCaseBozza";
import updateDraftCase from "@salesforce/apex/AQP_PC_ProcessiController.updateCaseBozza";
import getDraftCaseList from "@salesforce/apex/AQP_PC_ProcessiController.getCaseBozza";
import getBozzaInfo from "@salesforce/apex/AQP_PC_ProcessiController.getCaseInfo";
import deleteCaseBozza from "@salesforce/apex/AQP_PC_ProcessiController.deleteDraft";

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
import LABEL_PROCESS_TITLE from "@salesforce/label/c.AQP_PC_Processo_Rimborso_CC";
import LABEL_INPUT_PROTOCOLLO from "@salesforce/label/c.AQP_PC_Protocollo_Richiesta";
import LABEL_INPUT_DENOMINAZIONE_BANCA from "@salesforce/label/c.AQP_PC_Denominazione_Banca";
import LABEL_COINCIDE_INTESTATARIO from "@salesforce/label/c.AQP_PC_Intestario_Coincide";
import LABEL_IBAN from "@salesforce/label/c.AQP_PC_RecapIBAN";
import LABEL_BIC_SWIFT from "@salesforce/label/c.AQP_PC_BIC_SWIFT";
import LABEL_PHONE from "@salesforce/label/c.AQP_PC_Label_Numero_Telefono";
import LABEL_EMAIL from "@salesforce/label/c.AQP_PC_Email";
import LABEL_ADDRESS from "@salesforce/label/c.AQP_PC_Label_Indirizzo";
import LABEL_STREET from "@salesforce/label/c.AQP_PC_Label_Via";
import LABEL_CITY from "@salesforce/label/c.AQP_PC_Label_Citta";
import LABEL_COUNTRY from "@salesforce/label/c.AQP_PC_Label_Paese";
import LABEL_POSTAL_CODE from "@salesforce/label/c.AQP_PC_Label_CAP";
import LABEL_PROVINCE from "@salesforce/label/c.AQP_PC_Label_Provincia";
import LABEL_STREET_NUMBER from "@salesforce/label/c.AQP_PC_StreetNumber";
import LABEL_SEARCH_ADDRESS from "@salesforce/label/c.AQP_PC_Label_SearchAddress";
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
import LABEL_VALIDATION_IBAN_REQUIRED from "@salesforce/label/c.AQP_PC_Validation_Insert_Iban";
import LABEL_VALIDATION_IBAN_IT from "@salesforce/label/c.AQP_PC_validateITIban";
import LABEL_VALIDATION_IBAN_FOREIGN from "@salesforce/label/c.AQP_PC_validationEEIban";
import LABEL_VALIDATION_BIC_REQUIRED from "@salesforce/label/c.AQP_PC_Validation_Insert_Bic";
import LABEL_VALIDATION_BIC_LENGTH from "@salesforce/label/c.AQP_PC_Validation_BIC_Length";
import LABEL_OPTION_YES from "@salesforce/label/c.AQP_PC_Option_Yes";
import LABEL_OPTION_NO from "@salesforce/label/c.AQP_PC_Option_No";
import LABEL_BP_STEP from "@salesforce/label/c.AQP_PC_BP_STEP";
import LABEL_REFUND_STEP from "@salesforce/label/c.AQP_PC_Refund_Step";
import LABEL_INTESTATARIO_STEP from "@salesforce/label/c.AQP_PC_Intestatario_Step";
import LABEL_RECAP_STEP from "@salesforce/label/c.AQP_PC_Recap_Step";
import LABEL_SELECT_CONTRACT_TITLE from "@salesforce/label/c.AQP_PC_Select_Contract_Title";
import LABEL_BANK_DETAIL_TITLE from "@salesforce/label/c.AQP_PC_Bank_Detail_Title";
import LABEL_ACCOUNT_HOLDER_TITLE from "@salesforce/label/c.AQP_PC_Account_Holder_Title";
import LABEL_RECAP_TITLE from "@salesforce/label/c.AQP_PC_Recap_Title";
import LABEL_RIMBORSO_NAME_SURNAME_OR_COMPANY from "@salesforce/label/c.AQP_PC_Rimborso_NameSurnameOrCompany";
import LABEL_RIMBORSO_TAX_CODE_OR_VAT from "@salesforce/label/c.AQP_PC_Rimborso_TaxCodeOrVat";
import LABEL_RIMBORSO_VALIDATION_BANK_NAME_REQUIRED from "@salesforce/label/c.AQP_PC_Rimborso_Validation_BankNameRequired";
import LABEL_RIMBORSO_VALIDATION_HOLDER_NAME_REQUIRED from "@salesforce/label/c.AQP_PC_Rimborso_Validation_HolderNameRequired";
import LABEL_RIMBORSO_VALIDATION_HOLDER_TAX_CODE_OR_VAT_REQUIRED from "@salesforce/label/c.AQP_PC_Rimborso_Validation_HolderTaxCodeVatRequired";
import LABEL_RIMBORSO_VALIDATION_HOLDER_PHONE_REQUIRED from "@salesforce/label/c.AQP_PC_Rimborso_Validation_HolderPhoneRequired";
import LABEL_RIMBORSO_VALIDATION_HOLDER_EMAIL_REQUIRED from "@salesforce/label/c.AQP_PC_Rimborso_Validation_HolderEmailRequired";
import LABEL_RIMBORSO_RECAP_HOLDER_NAME from "@salesforce/label/c.AQP_PC_Rimborso_Recap_HolderName";
import LABEL_RIMBORSO_RECAP_HOLDER_TAX_CODE from "@salesforce/label/c.AQP_PC_Rimborso_Recap_HolderTaxCode";
import LABEL_RIMBORSO_RECAP_HOLDER_PHONE from "@salesforce/label/c.AQP_PC_Rimborso_Recap_HolderPhone";
import LABEL_RIMBORSO_RECAP_HOLDER_EMAIL from "@salesforce/label/c.AQP_PC_Rimborso_Recap_HolderEmail";
import LABEL_RIMBORSO_RECAP_HOLDER_ADDRESS from "@salesforce/label/c.AQP_PC_Rimborso_Recap_HolderAddress";
import LABEL_RIMBORSO_CASE_SUBJECT from "@salesforce/label/c.AQP_PC_Rimborso_CaseSubject";
import LABEL_RIMBORSO_DESC_PROTOCOLLO from "@salesforce/label/c.AQP_PC_Rimborso_Description_ProtocolloRichiesta";
import LABEL_RIMBORSO_DESC_IBAN_CONTO from "@salesforce/label/c.AQP_PC_Rimborso_Description_IbanConto";
import LABEL_RIMBORSO_DESC_DENOMINAZIONE_ISTITUTO from "@salesforce/label/c.AQP_PC_Rimborso_Description_DenominazioneIstitutoBancario";
import LABEL_RIMBORSO_DESC_INTESTATARIO_COINCIDENTE from "@salesforce/label/c.AQP_PC_Rimborso_Description_IntestatarioCoincidente";
import LABEL_RIMBORSO_DESC_NOME_INTESTATARIO from "@salesforce/label/c.AQP_PC_Rimborso_Description_NomeIntestatario";
import LABEL_RIMBORSO_DESC_CF_INTESTATARIO from "@salesforce/label/c.AQP_PC_Rimborso_Description_CodiceFiscaleIntestatario";
import LABEL_RIMBORSO_DESC_TELEFONO_INTESTATARIO from "@salesforce/label/c.AQP_PC_Rimborso_Description_TelefonoIntestatario";
import LABEL_RIMBORSO_DESC_EMAIL_INTESTATARIO from "@salesforce/label/c.AQP_PC_Rimborso_Description_EmailIntestatario";
import LABEL_RIMBORSO_DESC_INDIRIZZO_INTESTATARIO from "@salesforce/label/c.AQP_PC_Rimborso_Description_IndirizzoIntestatario";
import LABEL_RIMBORSO_DESC_CAP_INTESTATARIO from "@salesforce/label/c.AQP_PC_Rimborso_Description_CapIntestatario";
import LABEL_RIMBORSO_DESC_CITTA_INTESTATARIO from "@salesforce/label/c.AQP_PC_Rimborso_Description_CittaIntestatario";
import LABEL_RIMBORSO_DESC_PROVINCIA_INTESTATARIO from "@salesforce/label/c.AQP_PC_Rimborso_Description_ProvinciaIntestatario";
import LABEL_RIMBORSO_TASSONOMIA_VALUE from "@salesforce/label/c.AQP_PC_Rimborso_TassonomiaValue";
import LABEL_PROTOCOLLO_PLACEHOLDER from "@salesforce/label/c.AQP_PC_RichiestaRimborso_Placeholder";
export default class AQP_PC_RichiestaRimborso extends NavigationMixin(LightningElement) {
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
        richiestaRimborsoTitle: LABEL_PROCESS_TITLE,
        denominazioneBancaInput: LABEL_INPUT_DENOMINAZIONE_BANCA,
        coincideIntestatarioInput: LABEL_COINCIDE_INTESTATARIO,
        protocolloInput: LABEL_INPUT_PROTOCOLLO,
        protocolloPlaceholder: LABEL_PROTOCOLLO_PLACEHOLDER,
        iban: LABEL_IBAN,
        bicSwift: LABEL_BIC_SWIFT,
        phone: LABEL_PHONE,
        email: LABEL_EMAIL,
        address: LABEL_ADDRESS,
        street: LABEL_STREET,
        city: LABEL_CITY,
        country: LABEL_COUNTRY,
        postalCode: LABEL_POSTAL_CODE,
        province: LABEL_PROVINCE,
        streetNumber: LABEL_STREET_NUMBER,
        searchAddress: LABEL_SEARCH_ADDRESS,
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
        ibanRequired: LABEL_VALIDATION_IBAN_REQUIRED,
        ibanIt: LABEL_VALIDATION_IBAN_IT,
        ibanForeign: LABEL_VALIDATION_IBAN_FOREIGN,
        bicRequired: LABEL_VALIDATION_BIC_REQUIRED,
        bicLength: LABEL_VALIDATION_BIC_LENGTH,
        yes: LABEL_OPTION_YES,
        no: LABEL_OPTION_NO,
        nameSurnameOrCompanyName: LABEL_RIMBORSO_NAME_SURNAME_OR_COMPANY,
        taxCodeOrVat: LABEL_RIMBORSO_TAX_CODE_OR_VAT,
        bankNameRequired: LABEL_RIMBORSO_VALIDATION_BANK_NAME_REQUIRED,
        holderNameRequired: LABEL_RIMBORSO_VALIDATION_HOLDER_NAME_REQUIRED,
        holderTaxCodeOrVatRequired: LABEL_RIMBORSO_VALIDATION_HOLDER_TAX_CODE_OR_VAT_REQUIRED,
        holderPhoneRequired: LABEL_RIMBORSO_VALIDATION_HOLDER_PHONE_REQUIRED,
        holderEmailRequired: LABEL_RIMBORSO_VALIDATION_HOLDER_EMAIL_REQUIRED,
        recapHolderName: LABEL_RIMBORSO_RECAP_HOLDER_NAME,
        recapHolderTaxCode: LABEL_RIMBORSO_RECAP_HOLDER_TAX_CODE,
        recapHolderPhone: LABEL_RIMBORSO_RECAP_HOLDER_PHONE,
        recapHolderEmail: LABEL_RIMBORSO_RECAP_HOLDER_EMAIL,
        recapHolderAddress: LABEL_RIMBORSO_RECAP_HOLDER_ADDRESS,
        caseSubject: LABEL_RIMBORSO_CASE_SUBJECT,
        descProtocolloRichiesta: LABEL_RIMBORSO_DESC_PROTOCOLLO,
        descIbanConto: LABEL_RIMBORSO_DESC_IBAN_CONTO,
        descDenominazioneIstitutoBancario: LABEL_RIMBORSO_DESC_DENOMINAZIONE_ISTITUTO,
        descIntestatarioCoincidente: LABEL_RIMBORSO_DESC_INTESTATARIO_COINCIDENTE,
        descNomeIntestatario: LABEL_RIMBORSO_DESC_NOME_INTESTATARIO,
        descCodiceFiscaleIntestatario: LABEL_RIMBORSO_DESC_CF_INTESTATARIO,
        descTelefonoIntestatario: LABEL_RIMBORSO_DESC_TELEFONO_INTESTATARIO,
        descEmailIntestatario: LABEL_RIMBORSO_DESC_EMAIL_INTESTATARIO,
        descIndirizzoIntestatario: LABEL_RIMBORSO_DESC_INDIRIZZO_INTESTATARIO,
        descCapIntestatario: LABEL_RIMBORSO_DESC_CAP_INTESTATARIO,
        descCittaIntestatario: LABEL_RIMBORSO_DESC_CITTA_INTESTATARIO,
        descProvinciaIntestatario: LABEL_RIMBORSO_DESC_PROVINCIA_INTESTATARIO,
        tassonomiaValue: LABEL_RIMBORSO_TASSONOMIA_VALUE,
        bpStep: LABEL_BP_STEP,
        refundStep: LABEL_REFUND_STEP,
        intestatarioStep: LABEL_INTESTATARIO_STEP,
        recapStep: LABEL_RECAP_STEP,
        contractTitle: LABEL_SELECT_CONTRACT_TITLE,
        bankDetailTitle: LABEL_BANK_DETAIL_TITLE,
        accountHolderTitle: LABEL_ACCOUNT_HOLDER_TITLE,
        recapDataTitle: LABEL_RECAP_TITLE
    };

    //TITOLI E LABEL
    formTitle = this.labels.richiestaRimborsoTitle;
    pathStepOneLabel = this.labels.bpStep;
    pathStepTwoLabel = this.labels.refundStep;
    pathStepThreeLabel = this.labels.intestatarioStep;
    pathStepFourLabel = this.labels.recapStep;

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
    tassonomiaRichiesta = "Fatturazione - Rimborso Commerciale - Emissione Rimborso";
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
    protocolloValue;
    ibanValue;
    bicValue;
    denominazioneBancaValue;
    nameValue;
    fiscalCodeValue;
    phoneValue;
    emailValue;
    intestatarioCheckValue = false;
    indirizzoValue;
    indirizzoStreet;
    indirizzoCity;
    indirizzoCountry;
    indirizzoCap;
    indirizzoProvincia;
    indirizzoCivico = "";
    isBicDisabled = true;

    currentUserId = USER_ID;
    fieldInputMap = [];

    //GESTIONE BP E CONTRATTO
    noRecordFound = false;
    noRecordMessage = this.labels.noBpMessage;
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
    lastStep = 5;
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
    get isFourthStep() {
        return this.currentStep === 4;
    }
    get isLastStep() {
        return this.currentStep === this.lastStep;
    }

    get isCreateCaseStep() {
        return this.isFourthStep;
    }

    get stepTitle() {
        if (this.isFirstStep) return this.labels.contractTitle;
        if (this.isSecondStep) return this.labels.bankDetailTitle;
        if (this.isThirdStep) return this.labels.accountHolderTitle;
        if (this.isFourthStep) return this.labels.recapDataTitle;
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
                if (this.intestatarioCheckValue == false) {
                    this.currentStep = 4; //VADO COSI DIRETTAMENTE A STEP 4
                    this.fieldInputMap = this.popolateDataRecap();
                    return;
                }
            }

            this.currentStep = this.currentStep + 1;

            if (this.isFourthStep === true) {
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
            return;
        }
        let newStep = this.currentStep;

        if (this.isFourthStep && this.intestatarioCheckValue === false) {
            // se sono allo step 4 e "intestatario non coincide" torno allo step 2
            newStep = newStep - 2;
        } else {
            newStep = newStep - 1;
        }

        this.currentStep = newStep;

        this.isPreviousDisabled = this.currentStep === 1;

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

                const descriptionInfo = (item.Account != undefined ? item.Account.Name : "") + "  " + (item.AQP_Contract__r != undefined ? item.AQP_Contract__r.AQP_Numero_Contratto__c : "") + "  " + (item.AQP_BillingAccount__r != undefined ? item.AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.Name : "");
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

                        this.contractInput = draftSavedData.Contract;
                        this.contractId = draftSavedData.Contract;
                        this.showInfoContract = true;
                    }
                    this.protocolloValue = draftSavedData.Protocollo;
                    this.ibanValue = draftSavedData.Iban;
                    this.bicValue = draftSavedData.BicSwift;

                    if (this.bicValue) {
                        this.isBicDisabled = false;
                    }

                    this.denominazioneBancaValue = draftSavedData.DenominazioneBanca;
                    // Data Richiesta: 20260413 - 20260413_Dettaglio_ISSUE_13042026.md - Item 76
                    this.intestatarioCheckValue = !Boolean(draftSavedData.IntestatarioCoincide);
                    this.nameValue = draftSavedData.NomeIntestatario;
                    this.fiscalCodeValue = draftSavedData.CodiceFiscaleIntestatario;
                    this.phoneValue = draftSavedData.PhoneIntestatario;
                    this.emailValue = draftSavedData.EmailIntestatario;
                    this.indirizzoStreet = draftSavedData.StreetIntestatario;
                    this.indirizzoCity = draftSavedData.CityIntestatario;
                    this.indirizzoCountry = draftSavedData.CountryIntestatario;
                    this.indirizzoCap = draftSavedData.CapIntestatario;
                    this.indirizzoProvincia = draftSavedData.ProvinciaIntestatario;
                    this.indirizzoCivico = this.normalizeInputValue(draftSavedData.CivicoIntestatario);

                    this.indirizzoStreet = this.normalizeInputValue(this.indirizzoStreet);
                    this.indirizzoCity = this.normalizeInputValue(this.indirizzoCity);
                    this.indirizzoCountry = this.normalizeInputValue(this.indirizzoCountry);
                    this.indirizzoCap = this.normalizeInputValue(this.indirizzoCap);
                    this.indirizzoProvincia = this.normalizeInputValue(this.indirizzoProvincia);
                    this.indirizzoValue = [this.indirizzoStreet, this.indirizzoCivico, this.indirizzoCity, this.indirizzoCap, this.indirizzoProvincia].filter((part) => part).join(", ");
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

    createCaseJson() {
        /*    SCOMMENTARE QUESTA PARTE E COMMENTARE QUELLA SOTTOSTANTE SE IL DESIDERIO è AVERE LA DESCRIPTION TRADOTTA
            const descriptionMap = {
            [this.labels.descProtocolloRichiesta]: this.protocolloValue,
            [this.labels.descIbanConto]: this.ibanValue,
            [this.labels.bicSwift]: this.bicValue,
            [this.labels.descDenominazioneIstitutoBancario]: this.denominazioneBancaValue,
            [this.labels.descIntestatarioCoincidente]: this.intestatarioCheckValue
        };

        //NEL CASO DI ALTRO INTESTATARIO ESTENDO LA MAPPA DEI DATI INTESTATARIO
        if (this.intestatarioCheckValue) {
            const intestatarioMap = {
                [this.labels.descNomeIntestatario]: this.nameValue,
                [this.labels.descCodiceFiscaleIntestatario]: this.fiscalCodeValue,
                [this.labels.descTelefonoIntestatario]: this.phoneValue,
                [this.labels.descEmailIntestatario]: this.emailValue,
                [this.labels.descIndirizzoIntestatario]: this.indirizzoStreet,
                [this.labels.descCapIntestatario]: this.indirizzoCap,
                [this.labels.descCittaIntestatario]: this.indirizzoCity,
                [this.labels.descProvinciaIntestatario]: this.indirizzoProvincia
            };*/

        // Data Richiesta: 20260410 - 20260410_Revisione Testi MyAQP_10042026.md - Item 17
        const descriptionMap = {
            "Protocollo Richiesta": this.protocolloValue,
            "IBAN Conto": this.ibanValue,
            "BIC/SWIFT": this.bicValue,
            "Denominazione Istituto Bancario": this.denominazioneBancaValue,
            "Intestatario Coincidente": this.intestatarioCheckValue ? "NO" : "SI"
        };

        //NEL CASO DI ALTRO INTESTATARIO ESTENDO LA MAPPA DEI DATI INTESTATARIO
        if (this.intestatarioCheckValue) {
            const intestatarioMap = {
                "Nome Intestatario": this.nameValue,
                "Codice Fiscale Intestatario": this.fiscalCodeValue,
                "Telefono Intestatario": this.phoneValue,
                "Email Intestatario": this.emailValue,
                "Indirizzo Intestatario": this.indirizzoStreet,
                "Civico Intestatario": this.indirizzoCivico,
                "CAP Intestatario": this.indirizzoCap,
                "Città Intestatario": this.indirizzoCity,
                "Provincia Intestatario": this.indirizzoProvincia
            };
            Object.assign(descriptionMap, intestatarioMap);
        }

        const descriptionValue = this.buildDescriptionByField(descriptionMap);

        const caseJson = {
            Case: {
                Subject: "Descrizione richiesta di rimborso",
                Origin: getCaseOrigin(),
                AccountId: this.bpId,
                AQP_Contract__c: this.contractId,
                Description: descriptionValue,
                AQP_BillingAccount__c: this.caId,
                AQP_PC_Input_Parameters__c: JSON.stringify({
                    Bp: this.bpId,
                    Contract: this.contractId,
                    Protocollo: this.protocolloValue,
                    Iban: this.ibanValue,
                    BicSwift: this.bicValue,
                    DenominazioneBanca: this.denominazioneBancaValue,
                    // Data Richiesta: 20260413 - 20260413_Dettaglio_ISSUE_13042026.md - Item 76
                    IntestatarioCoincide: !this.intestatarioCheckValue,
                    NomeIntestatario: this.nameValue,
                    CodiceFiscaleIntestatario: this.fiscalCodeValue,
                    PhoneIntestatario: this.phoneValue,
                    EmailIntestatario: this.emailValue,
                    StreetIntestatario: this.indirizzoStreet,
                    CivicoIntestatario: this.indirizzoCivico,
                    CityIntestatario: this.indirizzoCity,
                    CountryIntestatario: this.indirizzoCountry,
                    CapIntestatario: this.indirizzoCap,
                    ProvinciaIntestatario: this.indirizzoProvincia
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
                const value = typeof fieldValue === "boolean" ? (fieldValue ? "Sì" : "No") : fieldValue;

                descriptionLines.push(`${fieldName}: ${value}`);
            }
        });

        return descriptionLines.join("\n");
    }

    async createTicket() {
        const caseJson = this.createCaseJson();
        await this.createCaseApex(caseJson);
    }

    popolateDataRecap() {
        const selectedContract = this.contractList?.find((contract) => contract.id === this.contractId);

        const selectedBusinessPartner = this.bpList?.find((businessPartner) => businessPartner.id === this.bpInput);

        let recapData = [
            {
                sectionName: { label: this.labels.dateRecapInfo },
                sectionFields: [
                    { label: this.labels.recapTaxonomy, value: this.tassonomiaRichiesta },
                    {
                        label: this.labels.recapBp,
                        value: selectedBusinessPartner?.recordTitle?.value
                    },
                    {
                        label: this.labels.ca,
                        value: selectedContract?.recordTitle?.value
                    },
                    {
                        label: this.labels.protocolloInput,
                        value: this.protocolloValue
                    },
                    {
                        label: this.labels.iban,
                        value: this.ibanValue
                    },
                    {
                        label: this.labels.bicSwift,
                        value: this.bicValue
                    },
                    {
                        label: this.labels.denominazioneBancaInput,
                        value: this.denominazioneBancaValue
                    }
                ]
            }
        ];

        if (this.intestatarioCheckValue === true) {
            let intestatarioData = [
                {
                    label: this.labels.recapHolderName,
                    value: this.nameValue
                },
                {
                    label: this.labels.recapHolderTaxCode,
                    value: this.fiscalCodeValue
                },
                {
                    label: this.labels.recapHolderPhone,
                    value: this.phoneValue
                },
                {
                    label: this.labels.recapHolderEmail,
                    value: this.emailValue
                },
                {
                    label: this.labels.recapHolderAddress,
                    value: this.indirizzoValue
                }
            ];

            recapData[0].sectionFields.push(...intestatarioData);
        }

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
                //GESTIONE CA
                this.contractFullList = result;
                const tempContractList = [];
                result.forEach((contract) => {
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

        const protocolloInputCmp = this.template.querySelector("[data-id='protocolloInput']");
        if (protocolloInputCmp) {
            this.protocolloValue = protocolloInputCmp?.value;
        }

        const ibanInputCmp = this.template.querySelector("[data-id='ibanInput']");
        this.ibanValue = ibanInputCmp?.value;
        if (this.checkIsNullField(this.ibanValue)) {
            ibanInputCmp.setCustomValidity(this.labels.ibanRequired);
            ibanInputCmp.reportValidity();
            validationTwoPassed = false;
            // se IBAN è vuoto, BIC non ha senso
            this.isBicDisabled = true;
            this.bicValue = null;
        } else if (this.ibanValue.length !== 27 && this.ibanValue.startsWith("IT")) {
            ibanInputCmp.setCustomValidity(this.labels.ibanIt);
            ibanInputCmp.reportValidity();
            validationTwoPassed = false;
        } else if ((!this.ibanValue.startsWith("IT") && this.ibanValue.length < 14) || this.ibanValue.length > 34) {
            ibanInputCmp.setCustomValidity(this.labels.ibanForeign);
            ibanInputCmp.reportValidity();
            validationTwoPassed = false;
        } else {
            ibanInputCmp.setCustomValidity("");
            ibanInputCmp.reportValidity();
        }

        const bicInputCmp = this.template.querySelector("[data-id='bicInput']");

        // --- VALIDAZIONE BIC SOLO SE IBAN NON VUOTO E NON ITALIANO ---
        if (!this.checkIsNullField(this.ibanValue) && !this.ibanValue.startsWith("IT")) {
            this.isBicDisabled = false;
            this.bicValue = bicInputCmp?.value;

            if (this.checkIsNullField(this.bicValue)) {
                bicInputCmp.setCustomValidity(this.labels.bicRequired);
                bicInputCmp.reportValidity();
                validationTwoPassed = false;
            } else if (this.bicValue.length < 8) {
                bicInputCmp.setCustomValidity(this.labels.bicLength);
                bicInputCmp.reportValidity();
                validationTwoPassed = false;
            } else {
                bicInputCmp.setCustomValidity("");
                bicInputCmp.reportValidity();
            }
        } else {
            // IBAN italiano o vuoto: il BIC non serve
            this.bicValue = null;
            this.isBicDisabled = true;
            if (bicInputCmp) {
                bicInputCmp.setCustomValidity("");
                bicInputCmp.reportValidity();
            }
        }

        const nomeBancaInput = this.template.querySelector("[data-id='denominazioneBancaInput']");
        this.denominazioneBancaValue = nomeBancaInput?.value;
        if (this.checkIsNullField(this.denominazioneBancaValue)) {
            nomeBancaInput.setCustomValidity(this.labels.bankNameRequired);
            nomeBancaInput.reportValidity();
            validationTwoPassed = false;
        } else {
            nomeBancaInput.setCustomValidity("");
            nomeBancaInput.reportValidity();
        }

        return validationTwoPassed;
    }

    validateStepThree() {
        let validationTwoPassed = true;
        this.resetValidations();

        const nameInputCmp = this.template.querySelector("[data-id='nameInput']");
        this.nameValue = nameInputCmp?.value;
        if (this.checkIsNullField(this.nameValue)) {
            nameInputCmp.setCustomValidity(this.labels.holderNameRequired);
            nameInputCmp.reportValidity();
            validationTwoPassed = false;
        } else {
            nameInputCmp.setCustomValidity("");
            nameInputCmp.reportValidity();
        }

        const fiscalCodeCmp = this.template.querySelector("[data-id='fiscalCodeInput']");
        this.fiscalCodeValue = fiscalCodeCmp?.value;
        if (this.checkIsNullField(this.fiscalCodeValue)) {
            fiscalCodeCmp.setCustomValidity(this.labels.holderTaxCodeOrVatRequired);
            fiscalCodeCmp.reportValidity();
            validationTwoPassed = false;
        } else {
            fiscalCodeCmp.setCustomValidity("");
            fiscalCodeCmp.reportValidity();
        }

        const phoneCmp = this.template.querySelector("[data-id='phoneInput']");
        this.phoneValue = phoneCmp?.value;
        if (this.checkIsNullField(this.phoneValue)) {
            phoneCmp.setCustomValidity(this.labels.holderPhoneRequired);
            phoneCmp.reportValidity();
            validationTwoPassed = false;
        } else {
            phoneCmp.setCustomValidity("");
            phoneCmp.reportValidity();
        }

        const emailCmp = this.template.querySelector("[data-id='emailInput']");
        this.emailValue = emailCmp?.value;
        if (this.checkIsNullField(this.emailValue)) {
            emailCmp.setCustomValidity(this.labels.holderEmailRequired);
            emailCmp.reportValidity();
            validationTwoPassed = false;
        } else {
            emailCmp.setCustomValidity("");
            emailCmp.reportValidity();
        }

        const indirizzoCmp = this.template.querySelector("[data-id='newIndirizzo']");

        if (indirizzoCmp) {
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

            if (!indirizzoCmp.street || !indirizzoCmp.city || !indirizzoCmp.country || !indirizzoCmp.postalCode || !indirizzoCmp.province) {
                indirizzoCmp.reportValidity();
                validationTwoPassed = false;
            } else {
                indirizzoCmp.reportValidity();
            }

            if (!this.indirizzoCivico) {
                civicoCmp.reportValidity();
                validationTwoPassed = false;
            } else {
                civicoCmp.reportValidity();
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
            this.getFormDataByStep();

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

    //**************METODI SPECIFICI PROCESSO*************************

    handleIntestatarioCheck(event) {
        this.intestatarioCheckValue = event.target.checked;
    }

    handleIbanChange(event) {
        this.ibanValue = event.target.value;
        if (this.checkIsNullField(this.ibanValue)) {
            this.isBicDisabled = true;
            this.bicValue = null;
        } else if (this.ibanValue.length > 2) {
            if (this.ibanValue.startsWith("IT")) {
                this.isBicDisabled = true;
                this.bicValue = null;
            } else if (!this.ibanValue.startsWith("IT")) {
                this.isBicDisabled = false;
            }
        }
    }
}