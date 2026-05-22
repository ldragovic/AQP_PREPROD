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
import checkFiscalCodeApex from "@salesforce/apex/AQP_RegistrationWizardController.checkCF";
import checkFiscalCode16Apex from "@salesforce/apex/AQP_Codice_Fiscale_check.CheckFiscalCodeOnlyCF";
import checkPIVA from "@salesforce/apex/AQP_Partita_IVA_check.chechPIVA";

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
import LABEL_DOCUMENTO_CARICATO from "@salesforce/label/c.AQP_PC_Documento_Caricato";
import LABEL_PROCESS_TITLE from "@salesforce/label/c.AQP_PC_Variazione_Dati_Anagrafici_Title";
import LABEL_CF_INCOERENTE from "@salesforce/label/c.AQP_PC_CF_Nome_Cognome_Incoerenti";
import LABEL_SELECT_BP_CONTRACT from "@salesforce/label/c.AQP_PC_Dom_Step1_Title";
import LABEL_OPTION_YES from "@salesforce/label/c.AQP_PC_Option_Yes";
import LABEL_OPTION_NO from "@salesforce/label/c.AQP_PC_Option_No";
import LABEL_INSERT_DATA from "@salesforce/label/c.AQP_PC_Path_Step2";
import LABEL_UPLOAD_REQ_DOC from "@salesforce/label/c.AQP_PC_Dom_Step3_Title";
import LABEL_RECAP_DATA from "@salesforce/label/c.AQP_PC_Step4_Title_Recap";
import LABEL_NO_BP_FOUND from "@salesforce/label/c.AQP_PC_BollWeb_Message_No_BP_Trovato";
import LABEL_SELECT_THE_CON from "@salesforce/label/c.AQP_PC_Dom_Step_Select_Contract";
import LABEL_ENTER_DATA_CHANGE from "@salesforce/label/c.AQP_PC_Dom_Step2_Title_To_Edit";
import LABEL_UPLOAD_DOCUMENTS from "@salesforce/label/c.AQP_PC_Dom_Step_Upload_Doc";
import LABEL_SUMMARY_ENTERED_DATA from "@salesforce/label/c.AQP_PC_Recap_Title";
import LABEL_TAXONOMY from "@salesforce/label/c.AQP_PC_RecordDetail_Label_Taxonomy";
import LABEL_BP from "@salesforce/label/c.AQP_PC_Recap_BP";
import LABEL_CA from "@salesforce/label/c.AQP_PC_CA_Label";
import LABEL_NAME from "@salesforce/label/c.AQP_PC_Generic_Name";
import LABEL_LASTNAME from "@salesforce/label/c.AQP_PC_Lastname";
import LABEL_CF from "@salesforce/label/c.AQP_PC_RecordDetail_Label_TaxCode";
import LABEL_COMPANY_NAME from "@salesforce/label/c.AQP_PC_AFCons_RagioneSociale";
import LABEL_VAT from "@salesforce/label/c.AQP_PC_Label_PartitaIVA";
import LABEL_BP_CODE from "@salesforce/label/c.AQP_PC_BollWeb_Field_Codice_BP";
import LABEL_AS from "@salesforce/label/c.AQP_AssociaBP_Summary_InQualitaDi";
import LABEL_ADDRESS_REGISTRED_OFFICE from "@salesforce/label/c.AQP_PC_AddressOrRegisteredOffice";
import LABEL_SELECT_BP from "@salesforce/label/c.AQP_PC_BPSelector";
import LABEL_CONTRACT from "@salesforce/label/c.AQP_PC_Contract_Label";
import LABEL_START_DATE from "@salesforce/label/c.AQP_PC_Label_Data_Partenza";
import LABEL_SELECT_CONTRACT from "@salesforce/label/c.AQP_PC_Label_Select_Contract";
import LABEL_ENTER_NAME from "@salesforce/label/c.AQP_PC_Enter_a_first_name";
import LABEL_ENTER_LASTNAME from "@salesforce/label/c.AQP_PC_Enter_a_Lastname";
import LABEL_ENTER_TAXCODE from "@salesforce/label/c.AQP_PC_Enter_a_Taxcode";
import LABEL_TAX_CODE_16 from "@salesforce/label/c.AQP_PC_The_tax_code_16_characters_long";
import LABEL_ENTER_COMPANY_NAME from "@salesforce/label/c.AQP_PC_Enter_the_company_name";
import LABEL_YOU_MUST_ENTER_TAXCODE_OR_VAT from "@salesforce/label/c.AQP_PC_You_must_enter_at_least_one_of_VAT_Number_or_Tax_Code";
import LABEL_CHANGE_TAXCODE_OR_VAT from "@salesforce/label/c.AQP_PC_Change_Tax_Code_or_VAT";
import LABEL_VAT_MUST_BE_11 from "@salesforce/label/c.AQP_PC_VAT_must_be_11";
import LABEL_TAXCODE_11_OR_16 from "@salesforce/label/c.AQP_PC_The_tax_code_must_be_11_or_16_characters_long";
import LABEL_ENTER_VALID_VAT from "@salesforce/label/c.AQP_PC_Enter_a_valid_VAT_Number";
import LABEL_ENTER_VALID_TAX_11 from "@salesforce/label/c.AQP_PC_Enter_a_valid_11_digit_Tax_code";
import LABEL_ENTER_VALID_TAX_16 from "@salesforce/label/c.AQP_PC_Enter_a_valid_16_digit_Tax_code";
import LABEL_ERROR_FISCAL_DATA_VER from "@salesforce/label/c.AQP_PC_Error_during_fiscal_data_verification";
import LABEL_FILE_5MB from "@salesforce/label/c.AQP_PC_Upload_File_Too_Large";
import LABEL_DOC_UPLOAD_SUCC from "@salesforce/label/c.AQP_PC_Document_Upload_Success";
import LABEL_DOC_DELETED_SUCC from "@salesforce/label/c.AQP_PC_documentRemovedSuccess";
import LABEL_ERROR_WHILE_REMOVE_DOC from "@salesforce/label/c.AQP_PC_Doc_Delete_Error";
import LABEL_ASSOCIATE_BP from "@salesforce/label/c.AQP_PC_Button_Associa_BP";
import LABEL_UPLOAD_TAXCODE from "@salesforce/label/c.AQP_PC_Upload_Taxcode";
import LABEL_UPLOAD_ID_DOC from "@salesforce/label/c.AQP_PC_Label_Upload_Id_Doc";
import LABEL_DELETE_BUTTON from "@salesforce/label/c.AQP_PC_Alt_Delete";
import LABEL_UPLOADED_CF_NAME from "@salesforce/label/c.AQP_PC_VarDatiAna_Uploaded_CodiceFiscale_Name";
import LABEL_NO_RESIDENCE_ADDRESS from "@salesforce/label/c.AQP_PC_No_Residence_Address";
import LABEL_GENERIC_ERROR from "@salesforce/label/c.AQP_PC_Generic_Error";
import LABEL_UPLOADED_VISURA_NAME from "@salesforce/label/c.AQP_PC_VarDatiAna_Uploaded_Visura_Name";
import LABEL_UPLOAD_CHAMBER_COMMERCE from "@salesforce/label/c.AQP_PC_Upload_the_Chamber_of_Commerce_certificate";
import LABEL_INFORMATIVA from "@salesforce/label/c.AQP_PC_VarDatiAna_Informativa";

export default class AQP_PC_VarDatiAnaProcessLwc extends NavigationMixin(LightningElement) {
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
        informativa: LABEL_INFORMATIVA,
        cartaIdentita: LABEL_DOCUMENTO_IDENTITA_CARICATO,
        documentoIdentitaMancante: LABEL_DOCUMENTO_IDENTITA_MANCANTE,
        clickHereButton: LABEL_CLICK_HERE_BUTTON,
        documentoIdentitaCaricato: LABEL_DOCUMENTO_IDENTITA_CARICATO,
        documentoObbligatorio: LABEL_DOCUMENTO_OBBLIGATORIO,
        documentoCaricato: LABEL_DOCUMENTO_CARICATO,
        cfIncoerente: LABEL_CF_INCOERENTE,
        selectBpAndContract: LABEL_SELECT_BP_CONTRACT,
        insertData: LABEL_INSERT_DATA,
        uploadReqDoc: LABEL_UPLOAD_REQ_DOC,
        optionYes: LABEL_OPTION_YES,
        optionNo: LABEL_OPTION_NO,
        recapDataTitle: LABEL_RECAP_DATA,
        noBpFound: LABEL_NO_BP_FOUND,
        selectTheCon: LABEL_SELECT_THE_CON,
        enterDataChange: LABEL_ENTER_DATA_CHANGE,
        uploadDocuments: LABEL_UPLOAD_DOCUMENTS,
        summaryEnteredData: LABEL_SUMMARY_ENTERED_DATA,
        taxonomy: LABEL_TAXONOMY,
        bp: LABEL_BP,
        ca: LABEL_CA,
        name: LABEL_NAME,
        lastname: LABEL_LASTNAME,
        cf: LABEL_CF,
        companyName: LABEL_COMPANY_NAME,
        vat: LABEL_VAT,
        bpCode: LABEL_BP_CODE,
        as: LABEL_AS,
        addressRegistredOffice: LABEL_ADDRESS_REGISTRED_OFFICE,
        selectBp: LABEL_SELECT_BP,
        contract: LABEL_CONTRACT,
        startDate: LABEL_START_DATE,
        selectContract: LABEL_SELECT_CONTRACT,
        enterName: LABEL_ENTER_NAME,
        enterLastname: LABEL_ENTER_LASTNAME,
        enterCf: LABEL_ENTER_TAXCODE,
        taxCode16: LABEL_TAX_CODE_16,
        enterCompanyName: LABEL_ENTER_COMPANY_NAME,
        mustEnterTaxOrVat: LABEL_YOU_MUST_ENTER_TAXCODE_OR_VAT,
        changeTaxCodeORVat: LABEL_CHANGE_TAXCODE_OR_VAT,
        VatMustBe11: LABEL_VAT_MUST_BE_11,
        Taxcode11Or16: LABEL_TAXCODE_11_OR_16,
        enterValidVat: LABEL_ENTER_VALID_VAT,
        enterValidTax11: LABEL_ENTER_VALID_TAX_11,
        enterValidTax16: LABEL_ENTER_VALID_TAX_16,
        errorFiscalDataVer: LABEL_ERROR_FISCAL_DATA_VER,
        file5mb: LABEL_FILE_5MB,
        docUploadSucc: LABEL_DOC_UPLOAD_SUCC,
        docDeletedSucc: LABEL_DOC_DELETED_SUCC,
        errorWhileRemoveDoc: LABEL_ERROR_WHILE_REMOVE_DOC,
        associateBp: LABEL_ASSOCIATE_BP,
        uploadTaxcode: LABEL_UPLOAD_TAXCODE,
        uploadIdDoc: LABEL_UPLOAD_ID_DOC,
        deleteButton: LABEL_DELETE_BUTTON,
        noResidenceAddress: LABEL_NO_RESIDENCE_ADDRESS,
        genericError: LABEL_GENERIC_ERROR,
        uploadedVisuraName: LABEL_UPLOADED_VISURA_NAME,
        uploadedCfName: LABEL_UPLOADED_CF_NAME,
        uploadChamberCommerce: LABEL_UPLOAD_CHAMBER_COMMERCE
    };

    //TITOLI E LABEL
    formTitle = this.labels.variazioneDatiAnagrafici;

    get volturaUrl() {
        return basePath + "/voltura";
    }
    pathStepOneLabel = this.labels.selectBpAndContract;
    pathStepTwoLabel = this.labels.insertData;
    pathStepThreeLabel = this.labels.uploadReqDoc;
    pathStepFourLabel = this.labels.recapDataTitle;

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
    tassonomiaRichiesta = "Variazione – Dati Fiscali – CF/P.IVA";
    bpInput;
    bpId;
    contractInput;
    contractId;
    caId;
    cartaIdentitaCaricata = false;

    bpSObjectList = [];
    contractSObjectList = [];

    //GESTIONE CA
    contractFullList = [];

    //INPUT PROCESSO
    nameValue;
    surnameValue;
    fiscalCodeValue;
    isPersonaFisica = false;
    ragioneSocialeValue;
    partitaIvaValue;
    bpOriginalFiscalCode;
    bpOriginalPartitaIva;
    bpOriginalRagioneSociale;
    bpRecordTypeDeveloperName;

    currentUserId = USER_ID;
    confermaInput;
    fieldInputMap = [];
    uploadedFiscalCodeDocument = [];
    uploadedCartaIdentitaDocument = [];
    uploadedVisuraCameraleDocument = [];

    // GESTIONE BP E CONTRATTO
    noRecordFound = false;
    noRecordMessage = this.labels.noBpFound;
    showAssociaOtherBp = false;
    associaBp = false;
    reselectBp = false;
    showAssociaBpModal = false;

    //SPINNER
    isLoading = false;

    //START 10/12/2025 AM - Variazioni Clienti
    variazioniInputParameters;
    //END 10/12/2025 AM - Variazioni Clienti

    get acceptedFormats() {
        return [".pdf", ".png"];
    }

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
    get isLastStep() {
        return this.currentStep === this.lastStep;
    }

    get isCreateCaseStep() {
        return this.isFourthStep;
    }

    get isImpresaOrPubblicaAmministrazione() {
        return ["AQP_Impresa", "AQP_PA", "AQP_Impresa_WEB", "AQP_PA_WEB"].includes(this.bpRecordTypeDeveloperName);
    }

    get isPartitaIvaReadOnly() {
        if (this.isPersonaFisica) {
            return false;
        }

        if (this.isImpresaOrPubblicaAmministrazione) {
            return !this.checkIsNullField(this.partitaIvaValue);
        }

        return true;
    }

    get isFiscalCodeReadOnly() {
        if (this.isPersonaFisica) {
            return true;
        }

        if (this.isImpresaOrPubblicaAmministrazione) {
            return !this.checkIsNullField(this.fiscalCodeValue);
        }

        return true;
    }

    get stepTitle() {
        if (this.isFirstStep) return this.labels.selectTheCon;
        if (this.isSecondStep) return this.labels.enterDataChange;
        if (this.isThirdStep) return this.labels.uploadDocuments;
        if (this.isFourthStep) return this.labels.summaryEnteredData;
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
    informativaAperturaCaseChecked = false;

    get buttonNextLabel() {
        return this.isCreateCaseStep ? this.labels.buttonCreateCase : this.labels.nextButton;
    }

    get isSubmitDisabled() {
        return this.isNextDisabled || (this.isCreateCaseStep && !this.informativaAperturaCaseChecked);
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

        const isValid = await this.getFormDataByStepForNext();
        if (isValid === true) {
            // SALVO BOZZA AD OGNI AVANTI
            if (this.isSecondStep === true) {
                this.isPreviousDisabled = false;
            }

            if (this.isFourthStep === false) {
                await this.withLoading(async () => {
                    if (this.cartaIdentitaCaricata === false) {
                        await this.handleCartaIdentita();
                    }
                    await this.saveDraft();
                });
            } else {
                await this.withLoading(async () => {
                    await this.createTicket();
                });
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
            const returnDocument = await this.getCartaIdentitaUtente();
            console.log("REUTRN DOC: ", JSON.stringify(returnDocument));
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
            this.ticketResultMessage = this.labels.ticketCreated + " " + this.draftCaseNumber;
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

                        this.caId = draftSavedData.CA;
                        this.contractInput = draftSavedData.Contract;
                        this.contractId = draftSavedData.Contract;
                        this.showInfoContract = true;
                    }

                    this.cartaIdentitaCaricata = draftSavedData.ChecklistCartaIdentitaCreata;

                    this.nameValue = draftSavedData.Name;
                    this.surnameValue = draftSavedData.Surname;
                    this.ragioneSocialeValue = draftSavedData.RagioneSociale;
                    this.partitaIvaValue = draftSavedData.PartitaIva;
                    this.fiscalCodeValue = draftSavedData.CodiceFiscale;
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

    createCaseJson() {
        this.variazioniInputParameters = JSON.stringify({
            Bp: this.bpId,
            CA: this.caId,
            Contract: this.contractId,
            Name: this.nameValue,
            Surname: this.surnameValue,
            RagioneSociale: this.ragioneSocialeValue,
            PartitaIva: this.partitaIvaValue,
            CodiceFiscale: this.fiscalCodeValue,
            ChecklistCartaIdentitaCreata: this.cartaIdentitaCaricata,
            IsVariazioni: true
        });

        const descriptionMap = {
            Nome: this.nameValue,
            Cognome: this.surnameValue,
            "Codice Fiscale": this.fiscalCodeValue,
            "Partita IVA": this.partitaIvaValue,
            "Ragione Sociale": this.ragioneSocialeValue
        };

        const descriptionValue = this.buildDescriptionByField(descriptionMap);

        const caseJson = {
            Case: {
                Subject: "Variazione dati anagrafici da portale clienti",
                AQP_Ragione_sociale__c: this.ragioneSocialeValue,
                P_iva_Account__c: this.partitaIvaValue,
                Codice_Fiscale_BP__c: this.fiscalCodeValue,
                AccountId: this.bpId,
                AQP_Contract__c: this.contractId,
                AQP_BillingAccount__c: this.caId,
                //START 10/12/2025 AM - Variazioni Clienti
                AQP_PC_Input_Parameters__c: this.variazioniInputParameters,
                //END 10/12/2025 AM - Variazioni Clienti
                Description: descriptionValue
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
        const caseJson = this.createCaseJson();
        await this.createCaseApex(caseJson);
    }

    popolateDataRecap() {
        const selectedContract = this.contractList.find((contract) => contract.id === this.contractId);

        const selectedBusinessPartner = this.bpList.find((businessPartner) => businessPartner.id === this.bpInput);

        let recapData = [
            {
                sectionName: { label: this.labels.dateRecapInfo },
                sectionFields: [
                    { label: this.labels.taxonomy, value: this.tassonomiaRichiesta },
                    {
                        label: this.labels.bp,
                        value: selectedBusinessPartner.recordTitle.value
                    },
                    { label: this.labels.ca, value: selectedContract.recordTitle.value }
                ]
            }
        ];

        if (this.isPersonaFisica === true) {
            const personaFisicaData = [
                { label: this.labels.name, value: this.nameValue },
                { label: this.labels.lastname, value: this.surnameValue },
                { label: this.labels.cf, value: this.fiscalCodeValue }
            ];
            recapData[0].sectionFields = [...recapData[0].sectionFields, ...personaFisicaData];
        } else {
            const personaGiuridicaData = [
                { label: this.labels.companyName, value: this.ragioneSocialeValue },
                { label: this.labels.vat, value: this.partitaIvaValue },
                { label: this.labels.cf, value: this.fiscalCodeValue }
            ];
            recapData[0].sectionFields = [...recapData[0].sectionFields, ...personaGiuridicaData];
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
                                label: this.labels.addressRegistredOffice,
                                value: this.checkIsNullField(acc.vlocity_cmt__PremisesId__r?.Name) === true ? this.labels.noResidenceAddress : acc?.vlocity_cmt__PremisesId__r?.Name
                            },
                            {
                                label: this.labels.cf,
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
                            value: contract?.AQP_Asset__r?.vlocity_cmt__ServicePointId__r?.vlocity_cmt__PremisesId__r?.Name || contract?.Account?.vlocity_cmt__PremisesId__r?.Name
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

        if (this.isPersonaFisica) {
            const nameInputCmp = this.template.querySelector("[data-id='nameInput']");
            if (nameInputCmp) {
                this.nameValue = nameInputCmp?.value;
                if (this.checkIsNullField(this.nameValue)) {
                    nameInputCmp?.setCustomValidity(this.labels.enterName);
                    nameInputCmp?.reportValidity();
                    validationTwoPassed = false;
                }
            }

            const surnameInputCmp = this.template.querySelector("[data-id='surnameInput']");
            if (surnameInputCmp) {
                this.surnameValue = surnameInputCmp?.value;
                if (this.checkIsNullField(this.surnameValue)) {
                    surnameInputCmp?.setCustomValidity(this.labels.enterLastname);
                    surnameInputCmp?.reportValidity();
                    validationTwoPassed = false;
                }
            }

            const fiscalCodeInputCmp = this.template.querySelector("[data-id='fiscalCodeInput']");
            if (fiscalCodeInputCmp) {
                this.fiscalCodeValue = fiscalCodeInputCmp?.value;
                if (this.checkIsNullField(this.fiscalCodeValue)) {
                    fiscalCodeInputCmp?.setCustomValidity(this.labels.enterCf);
                    fiscalCodeInputCmp?.reportValidity();
                    validationTwoPassed = false;
                } else if (this.fiscalCodeValue.length !== 16) {
                    fiscalCodeInputCmp?.setCustomValidity(this.labels.taxCode16);
                    fiscalCodeInputCmp?.reportValidity();
                    validationTwoPassed = false;
                } else if (this.fiscalCodeValue === this.bpOriginalFiscalCode) {
                    fiscalCodeInputCmp?.setCustomValidity(
                        //"Bisogna effettuare una variazione del Codice Fiscale per procedere con la richiesta"
                        ""
                    );
                    fiscalCodeInputCmp?.reportValidity();
                    //validationTwoPassed = false;
                }
            }
        } else {
            // --- PERSONA GIURIDICA ---

            const fiscalCodeInputCmp = this.template.querySelector("[data-id='fiscalCodeInput']");
            const ragioneSocialeInputCmp = this.template.querySelector("[data-id='ragioneSocialeInput']");
            const partitaIvaInputCmp = this.template.querySelector("[data-id='partitaIvaInput']");

            if (fiscalCodeInputCmp && ragioneSocialeInputCmp && partitaIvaInputCmp) {
                this.fiscalCodeValue = fiscalCodeInputCmp?.value;
                this.ragioneSocialeValue = ragioneSocialeInputCmp?.value;
                this.partitaIvaValue = partitaIvaInputCmp?.value;
                const isFiscalCodeLocked = fiscalCodeInputCmp.disabled === true;
                const isPartitaIvaLocked = partitaIvaInputCmp.disabled === true;
                const hasEditableFiscalCodeValue = !isFiscalCodeLocked && !this.checkIsNullField(this.fiscalCodeValue);
                const hasEditablePartitaIvaValue = !isPartitaIvaLocked && !this.checkIsNullField(this.partitaIvaValue);
                const hasAtLeastOneEditableIdentifierValue = hasEditableFiscalCodeValue || hasEditablePartitaIvaValue;

                // 1) Ragione sociale obbligatoria
                if (this.checkIsNullField(this.ragioneSocialeValue)) {
                    ragioneSocialeInputCmp.setCustomValidity(this.labels.enterCompanyName);
                    ragioneSocialeInputCmp.reportValidity();
                    validationTwoPassed = false;
                }

                // 2) Se l'utente valorizza almeno un identificativo editabile, allora applico i controlli dedicati
                if (hasAtLeastOneEditableIdentifierValue === false) {
                    return validationTwoPassed;
                }

                // 3) Se uno degli identificativi e' editabile e valorizzato, deve essere realmente variato
                const isEditableFiscalCodeChanged = hasEditableFiscalCodeValue && this.fiscalCodeValue !== this.bpOriginalFiscalCode;
                const isEditablePartitaIvaChanged = hasEditablePartitaIvaValue && this.partitaIvaValue !== this.bpOriginalPartitaIva;

                if (!isEditableFiscalCodeChanged && !isEditablePartitaIvaChanged) {
                    this.showLwrToast(this.labels.toastTitleWarning, this.labels.changeTaxCodeORVat, "error");
                    validationTwoPassed = false;
                }

                // 4) Lunghezze di base
                if (!isPartitaIvaLocked && !this.checkIsNullField(this.partitaIvaValue) && this.partitaIvaValue.length !== 11) {
                    partitaIvaInputCmp.setCustomValidity(this.labels.VatMustBe11);
                    partitaIvaInputCmp.reportValidity();
                    validationTwoPassed = false;
                }

                // CF PG: 11 o 16 caratteri
                if (!isFiscalCodeLocked && !this.checkIsNullField(this.fiscalCodeValue) && this.fiscalCodeValue.length !== 11 && this.fiscalCodeValue.length !== 16) {
                    fiscalCodeInputCmp.setCustomValidity(this.labels.Taxcode11Or16);
                    fiscalCodeInputCmp.reportValidity();
                    validationTwoPassed = false;
                }
            }
        }

        return validationTwoPassed;
    }

    showMissingFiscalCodeDocument = false;
    showMissingCartaIdentitaDocument = false;
    showMissingVisuraCameraleDocument = false;

    async validatePersonaGiuridicaFiscalChecks() {
        let validationPassed = true;

        const partitaIvaInputCmp = this.template.querySelector("[data-id='partitaIvaInput']");
        const fiscalCodeInputCmp = this.template.querySelector("[data-id='fiscalCodeInput']");
        const isPartitaIvaLocked = partitaIvaInputCmp?.disabled === true;
        const isFiscalCodeLocked = fiscalCodeInputCmp?.disabled === true;

        try {
            // 1) Partita IVA: se valorizzata e lunga 11, controllo con Apex
            if (!isPartitaIvaLocked && !this.checkIsNullField(this.partitaIvaValue) && this.partitaIvaValue.length === 11) {
                const resPiva = await checkPIVA({
                    vatNumber: this.partitaIvaValue,
                    checkOnlyFormat: true
                });

                const pivaOk = resPiva === true || resPiva === "OK";

                if (!pivaOk && partitaIvaInputCmp) {
                    partitaIvaInputCmp.setCustomValidity(this.labels.enterValidVat);
                    partitaIvaInputCmp.reportValidity();
                    validationPassed = false;
                }
            }

            // 2) Codice Fiscale PG
            if (!isFiscalCodeLocked && !this.checkIsNullField(this.fiscalCodeValue)) {
                // CF a 11 caratteri -> controllo formale con stessa logica P.IVA
                if (this.fiscalCodeValue.length === 11) {
                    const resCf11 = await checkPIVA({
                        vatNumber: this.fiscalCodeValue,
                        checkOnlyFormat: true
                    });

                    const cf11Ok = resCf11 === true || resCf11 === "OK";

                    if (!cf11Ok && fiscalCodeInputCmp) {
                        fiscalCodeInputCmp.setCustomValidity(this.labels.enterValidTax11);
                        fiscalCodeInputCmp.reportValidity();
                        validationPassed = false;
                    }
                }

                // CF a 16 caratteri -> controllo con CheckFiscalCode(cf)
                if (this.fiscalCodeValue.length === 16) {
                    const resCf16 = await checkFiscalCode16Apex({
                        cf: this.fiscalCodeValue
                    });

                    const cf16Ok = resCf16 === true || resCf16 === "OK";

                    if (!cf16Ok && fiscalCodeInputCmp) {
                        fiscalCodeInputCmp.setCustomValidity(this.labels.enterValidTax16);
                        fiscalCodeInputCmp.reportValidity();
                        validationPassed = false;
                    }
                }
            }
        } catch (error) {
            console.error("Errore validatePersonaGiuridicaFiscalChecks: ", error);
            this.showLwrToast(this.labels.toastTitleError, this.labels.errorFiscalDataVer, "error");
            validationPassed = false;
        }

        return validationPassed;
    }

    validateStepThree() {
        let validationThreePassed = true;
        this.showMissingFiscalCodeDocument = false;
        this.showMissingCartaIdentitaDocument = false;
        this.showMissingVisuraCameraleDocument = false;

        if (this.uploadedFiscalCodeDocument.length === 0) {
            this.showMissingFiscalCodeDocument = true;
            validationThreePassed = false;
        }
        if (this.uploadedCartaIdentitaDocument.length === 0) {
            this.showMissingCartaIdentitaDocument = true;
            validationThreePassed = false;
        }
        if (this.isPersonaFisica === false && this.uploadedVisuraCameraleDocument.length === 0) {
            this.showMissingVisuraCameraleDocument = true;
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

    async getFormDataByStepForNext() {
        // 1) validazioni locali (sync)
        let validationPassed = this.getFormDataByStep();

        if (!validationPassed) {
            return false;
        }

        // 2) Step 2: validazioni extra async
        if (this.isSecondStep) {
            if (this.isPersonaFisica) {
                // persona fisica: CF coerente con Nome/Cognome
                validationPassed = await this.validateFiscalCodeCoherence();
            } else {
                // persona giuridica: P.IVA + CF (11/16) via Apex
                validationPassed = await this.validatePersonaGiuridicaFiscalChecks();
            }
        }

        return validationPassed;
    }

    //------------------DRAFT OPERATION HANDLERS------------------//
    async saveDraft() {
        await this.withLoading(async () => {
            this.getFormDataByStep();
            //START 10/12/2025 AM - Variazioni Clienti
            this.variazioniInputParameters = JSON.stringify({
                Bp: this.bpId,
                CA: this.caId,
                Contract: this.contractId,
                Name: this.nameValue,
                Surname: this.surnameValue,
                RagioneSociale: this.ragioneSocialeValue,
                PartitaIva: this.partitaIvaValue,
                CodiceFiscale: this.fiscalCodeValue,
                ChecklistCartaIdentitaCreata: this.cartaIdentitaCaricata,
                IsVariazioni: true
            });
            //END 10/12/2025 AM - Variazioni Clienti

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

        if (attachmentList != null && attachmentList != undefined) {
            // CODICE FISCALE
            const cfDoc = attachmentList["DOC_2_3"];
            this.uploadedFiscalCodeDocument = cfDoc ? [{ name: cfDoc.ContentDocument.Title, documentId: cfDoc.ContentDocumentId }] : [];

            // VISURA CAMERALE
            const visuraDoc = attachmentList["DOC_8_14"];
            this.uploadedVisuraCameraleDocument = visuraDoc ? [{ name: visuraDoc.ContentDocument.Title, documentId: visuraDoc.ContentDocumentId }] : [];
        }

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
    async getDatiAnagraficiFromBp() {
        try {
            const selectedBusinessPartner = this.bpSObjectList.find((businessPartner) => businessPartner.Id === this.bpInput);
            console.log("SelectedBusinessPartner: ", JSON.stringify(selectedBusinessPartner));

            if (selectedBusinessPartner) {
                this.bpRecordTypeDeveloperName = selectedBusinessPartner.RecordType?.DeveloperName;

                if (selectedBusinessPartner.RecordType.DeveloperName === "AQP_Privato") {
                    this.isPersonaFisica = true;

                    if (!this.draftCaseId) {
                        if (this.checkIsNullField(this.nameValue)) {
                            this.nameValue = selectedBusinessPartner.AQP_Nome__c;
                        }

                        if (this.checkIsNullField(this.surnameValue)) {
                            this.surnameValue = selectedBusinessPartner.AQP_Cognome__c;
                        }

                        if (this.checkIsNullField(this.fiscalCodeValue)) {
                            this.fiscalCodeValue = selectedBusinessPartner.AQP_Codice_Fiscale__c;
                        }
                    }

                    this.bpOriginalFiscalCode = selectedBusinessPartner.AQP_Codice_Fiscale__c;
                } else {
                    this.isPersonaFisica = false;

                    if (!this.draftCaseId) {
                        if (this.checkIsNullField(this.ragioneSocialeValue)) {
                            this.ragioneSocialeValue = selectedBusinessPartner.AQP_Ragione_Sociale__c;
                        }

                        if (this.checkIsNullField(this.fiscalCodeValue)) {
                            this.fiscalCodeValue = selectedBusinessPartner.AQP_Codice_Fiscale__c;
                        }

                        if (this.checkIsNullField(this.partitaIvaValue)) {
                            this.partitaIvaValue = selectedBusinessPartner.AQP_Partita_Iva__c;
                        }
                    }

                    this.bpOriginalRagioneSociale = selectedBusinessPartner.AQP_Ragione_Sociale__c;

                    this.bpOriginalFiscalCode = selectedBusinessPartner.AQP_Codice_Fiscale__c;

                    this.bpOriginalPartitaIva = selectedBusinessPartner.AQP_Partita_Iva__c;
                }
            }
        } catch (error) {
            console.log("ERRORONE : ", JSON.stringify(error.message));
        }
    }

    fiscalCodeDocumentId;
    cartaIdentitaDocumentId;
    visuraCameraleDocumentId;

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

    async handleUploadFiscalCode(event) {
        const files = event.detail.files || [];
        const tipologiaDocumento = "DOC_2_3";
        await this.withLoading(async () => {
            const uploadReturn = await this.handleDocUpload(files[0]?.documentId, tipologiaDocumento);
            if (uploadReturn === "KO") {
                this.showLwrToast(this.labels.toastTitleError, this.labels.file5mb, "error");
                this.uploadedFiscalCodeDocument = [];
            } else {
                this.uploadedFiscalCodeDocument = [files[files.length - 1]];
                console.log("UPLOAD RETURN ", JSON.stringify(uploadReturn));
                this.showLwrToast(this.labels.toastTitleSuccess, this.labels.docUploadSucc, "success");
                this.fiscalCodeDocumentId = files[0]?.documentId;
                this.showMissingFiscalCodeDocument = false;
            }
        });
    }

    async handleCartaIdentita() {
        if (this.uploadedCartaIdentitaDocument.length > 0) {
            const docCartaId = this.uploadedCartaIdentitaDocument[0].documentId;
            const docReturn = await handleUpload({
                contentDocumentId: docCartaId,
                caseId: this.draftCaseId,
                documentType: "DOC_1_3"
            });
            if (docReturn === "OK") {
                this.cartaIdentitaCaricata = true;
            }
        }
    }

    async handleUploadVisuraCamerale(event) {
        const files = event.detail.files || [];
        const tipologiaDocumento = "DOC_8_14";
        await this.withLoading(async () => {
            const uploadReturn = await this.handleDocUpload(files[0]?.documentId, tipologiaDocumento);
            if (uploadReturn === "KO") {
                this.showLwrToast(this.labels.toastTitleError, this.labels.file5mb, "error");
                this.uploadedVisuraCameraleDocument = [];
            } else {
                this.uploadedVisuraCameraleDocument = [files[files.length - 1]];
                console.log("UPLOAD RETURN ", JSON.stringify(uploadReturn));
                this.showLwrToast(this.labels.toastTitleSuccess, this.labels.docUploadSucc, "success");
                this.visuraCameraleDocumentId = files[0]?.documentId;
                this.showMissingVisuraCameraleDocument = false;
            }
        });
    }

    async deleteDocument(fileRecordId) {
        try {
            const result = await deleteFile({
                recordId: fileRecordId,
                caseId: this.draftCaseId
            }); // Boolean da Apex
            this.showLwrToast(this.labels.toastTitleSuccess, this.labels.docDeletedSucc, "success");
            return result === true;
        } catch (error) {
            console.log("deleteDocument ERROR : ", JSON.stringify(error));
            this.showLwrToast(this.labels.toastTitleError, this.labels.errorWhileRemoveDoc, "error");
            throw error;
        }
    }

    async handleDeleteFiscalCode(event) {
        const id = event.currentTarget?.dataset?.id;
        if (!id) return;
        await this.withLoading(async () => {
            const ok = await this.deleteDocument(id);
            if (ok) this.uploadedFiscalCodeDocument = [];
        });
    }

    async handleDeleteDocumentoIdentita(event) {
        const id = event.currentTarget?.dataset?.id;
        if (!id) return;
        await this.withLoading(async () => {
            const ok = await this.deleteDocument(id);
            if (ok) this.uploadedCartaIdentitaDocument = [];
        });
    }

    async handleDeleteVisuraCamerale(event) {
        const id = event.currentTarget?.dataset?.id;
        if (!id) return;
        await this.withLoading(async () => {
            const ok = await this.deleteDocument(id);
            if (ok) this.uploadedVisuraCameraleDocument = [];
        });
    }

    handleDownloadDocument(event) {
        const docId = event.currentTarget.dataset.documentId;
        console.log("CLICK", docId);
        const documentUrlDownload = basePath + "/sfc/servlet.shepherd/document/download/" + docId;
        window.open(documentUrlDownload, "_blank");
    }

    // VALIDAZIONE COERENZA CF NOME COGNOME
    async validateFiscalCodeCoherence() {
        if (!this.isPersonaFisica) {
            return true;
        }

        // Se mancano i valori base, evito la chiamata Apex
        if (this.checkIsNullField(this.nameValue) || this.checkIsNullField(this.surnameValue) || this.checkIsNullField(this.fiscalCodeValue)) {
            return false;
        }

        try {
            const result = await checkFiscalCodeApex({
                cf: this.fiscalCodeValue,
                firstName: this.nameValue,
                lastName: this.surnameValue
            });

            const isValid = result === true || result === "OK";
            if (!isValid) {
                const fiscalCodeInputCmp = this.template.querySelector("[data-id='fiscalCodeInput']");
                if (fiscalCodeInputCmp) {
                    fiscalCodeInputCmp.setCustomValidity(this.labels.cfIncoerente);
                    fiscalCodeInputCmp.reportValidity();
                }
            }

            return isValid;
        } catch (error) {
            console.error("Errore validateFiscalCodeCoherence: ", error);
            this.showLwrToast(this.labels.toastTitleError, this.labels.genericError, "error");
            return false;
        }
    }
}