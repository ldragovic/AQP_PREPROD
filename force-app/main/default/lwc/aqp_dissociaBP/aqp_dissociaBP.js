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
import disassociaBPInterface from "@salesforce/apex/AQP_AssociaBPController.disassociaBPInterface";
import basePath from "@salesforce/community/basePath";
import USER_ID from "@salesforce/user/Id";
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
import LABEL_PROCESS_TITLE from "@salesforce/label/c.AQP_PC_Variazione_Dati_Anagrafici_Title";
import LABEL_INPUT_DENOMINAZIONE_BANCA from "@salesforce/label/c.AQP_PC_Denominazione_Banca";
import LABEL_UNASSOCIATE_BP from "@salesforce/label/c.AQP_PC_RecordDetail_Button_UnassociateBP";
import LABEL_DISSOCIA_BP_INTRO from "@salesforce/label/c.AQP_PC_DissociaBP_Intro";
import LABEL_DISSOCIA_BP_NOTE from "@salesforce/label/c.AQP_PC_DissociaBP_ImportantNote";
import LABEL_DOM_STEP1_TITLE from "@salesforce/label/c.AQP_PC_Dom_Step1_Title";
import LABEL_DOM_STEP3_TITLE from "@salesforce/label/c.AQP_PC_Dom_Step3_Title";
import LABEL_DOM_STEP4_TITLE from "@salesforce/label/c.AQP_PC_Dom_Step4_Title";
import LABEL_DOM_STEP_SELECT_CONTRACT from "@salesforce/label/c.AQP_PC_Dom_Step_Select_Contract";
import LABEL_DOM_OPERATION_REVOKE from "@salesforce/label/c.AQP_PC_Dom_Operazione_Revoca";
import LABEL_DOM_OPERATION_UPDATE from "@salesforce/label/c.AQP_PC_Dom_Operazione_Aggiorna";
import LABEL_DOM_WS_SUCCESS from "@salesforce/label/c.AQP_PC_Dom_Ws_Success";
import LABEL_DOM_WS_ERROR from "@salesforce/label/c.AQP_PC_Dom_Ws_Error";
import LABEL_RECAP_BP from "@salesforce/label/c.AQP_PC_Recap_BP";
import LABEL_REQUEST_TYPE from "@salesforce/label/c.AQP_PC_Label_TipoRichiesta";
import LABEL_BP_CODE from "@salesforce/label/c.AQP_PC_Label_CodiceBP";
import LABEL_NAME from "@salesforce/label/c.AQP_PC_Label_Nome";
import LABEL_ADDRESS from "@salesforce/label/c.AQP_PC_Label_IndirizzoResidenzaSedeLegale";
import LABEL_NO_ADDRESS from "@salesforce/label/c.AQP_PC_Label_NoIndirizzoResidenza";
import LABEL_TAX_CODE from "@salesforce/label/c.AQP_PC_Label_CodiceFiscale";
import LABEL_VAT_NUMBER from "@salesforce/label/c.AQP_PC_Label_PartitaIVA";
import LABEL_SELECT_BP from "@salesforce/label/c.AQP_PC_Label_Select_BP";
import LABEL_CONTRACT from "@salesforce/label/c.AQP_PC_Label_Contratto";
import LABEL_CA from "@salesforce/label/c.AQP_PC_Label_CA";
import LABEL_START_DATE from "@salesforce/label/c.AQP_PC_Label_Data_Partenza";
import LABEL_SELECT_CONTRACT from "@salesforce/label/c.AQP_PC_EstrattoConto_Select_Contract";
import LABEL_VALIDATION_INSERT_IBAN from "@salesforce/label/c.AQP_PC_Validation_Insert_Iban";
import LABEL_VALIDATION_IT_IBAN from "@salesforce/label/c.AQP_PC_validateITIban";
import LABEL_VALIDATION_EE_IBAN from "@salesforce/label/c.AQP_PC_validationEEIban";
import LABEL_VALIDATION_INSERT_BIC from "@salesforce/label/c.AQP_PC_Validation_Insert_Bic";
import LABEL_VALIDATION_BIC_8 from "@salesforce/label/c.AQP_PC_Validation_Bic_8";
import LABEL_VALIDATION_BANK_NAME from "@salesforce/label/c.AQP_PC_Rimborso_Validation_BankNameRequired";
import LABEL_DOMICILIATION_SUBJECT from "@salesforce/label/c.AQP_PC_labelDomiciliazioneBancaria";
import LABEL_DOC_REMOVED_SUCCESS from "@salesforce/label/c.AQP_PC_documentRemovedSuccess";
import LABEL_DOC_REMOVED_ERROR from "@salesforce/label/c.AQP_PC_documentRemovedError";

export default class AQP_PC_DomiciliazioneLwc extends NavigationMixin(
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
    associaBpMessage: LABEL_ASSOCIA_BP_MESSAGE,
    variazioneDatiAnagrafici: LABEL_PROCESS_TITLE,
    denominazioneBancaInput: LABEL_INPUT_DENOMINAZIONE_BANCA,
    unassociateBp: LABEL_UNASSOCIATE_BP,
    dissociaBpIntro: LABEL_DISSOCIA_BP_INTRO,
    dissociaBpNote: LABEL_DISSOCIA_BP_NOTE,
    step1Title: LABEL_DOM_STEP1_TITLE,
    step3Title: LABEL_DOM_STEP3_TITLE,
    step4Title: LABEL_DOM_STEP4_TITLE,
    selectContractTitle: LABEL_DOM_STEP_SELECT_CONTRACT,
    operationRevoke: LABEL_DOM_OPERATION_REVOKE,
    operationUpdate: LABEL_DOM_OPERATION_UPDATE,
    processSuccess: LABEL_DOM_WS_SUCCESS,
    processError: LABEL_DOM_WS_ERROR,
    recapBp: LABEL_RECAP_BP,
    requestType: LABEL_REQUEST_TYPE,
    bpCode: LABEL_BP_CODE,
    labelName: LABEL_NAME,
    labelAddress: LABEL_ADDRESS,
    labelNoAddress: LABEL_NO_ADDRESS,
    labelTaxCode: LABEL_TAX_CODE,
    labelVat: LABEL_VAT_NUMBER,
    labelSelectBp: LABEL_SELECT_BP,
    labelContract: LABEL_CONTRACT,
    labelCa: LABEL_CA,
    labelStartDate: LABEL_START_DATE,
    labelSelectContract: LABEL_SELECT_CONTRACT,
    validationInsertIban: LABEL_VALIDATION_INSERT_IBAN,
    validationItIban: LABEL_VALIDATION_IT_IBAN,
    validationEeIban: LABEL_VALIDATION_EE_IBAN,
    validationInsertBic: LABEL_VALIDATION_INSERT_BIC,
    validationBic8: LABEL_VALIDATION_BIC_8,
    validationBankName: LABEL_VALIDATION_BANK_NAME,
    domiciliationSubject: LABEL_DOMICILIATION_SUBJECT,
    documentRemovedSuccess: LABEL_DOC_REMOVED_SUCCESS,
    documentRemovedError: LABEL_DOC_REMOVED_ERROR
  };

  //TITOLI E LABEL
  formTitle = this.labels.unassociateBp;
  pathStepOneLabel = this.labels.step1Title;
  pathStepTwoLabel = this.labels.step4Title;
  pathStepThreeLabel = this.labels.step3Title;
  pathStepFourLabel = this.labels.step4Title;

  //GESTIONE SCHERMATE
  compilazioneForm = true;
  ticketResultMessage;
  isTicketSuccess = false;
  isTicketError = false;
  showInfoContract = false;
  showFooterDetail = false;
  cartaIdentitaCaricata = false;
  showGoToTicket = false;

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
  denominazioneBancaValue;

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

  //SPINNER
  isLoading = false;

  get acceptedFormats() {
    return [".pdf", ".png"];
  }

  /*GET PER GLI STEPS*/
  currentStep = 1;
  lastStep = 2;
  get currentStepValue() {
    return String(this.currentStep);
  }

  get isFirstStep() {
    return this.currentStep === 1;
  }
  get isSecondStep() {
    return this.currentStep === 2;
  }
  get isLastStep() {
    return this.currentStep === this.lastStep;
  }

  get stepTitle() {
    if (this.isFirstStep) return this.labels.selectContractTitle;
    return "";
  }

  get optionsOperazione() {
    return [
      { label: this.labels.operationRevoke, value: "Revoca" },
      { label: this.labels.operationUpdate, value: "Aggiorna" }
    ];
  }

  sceltaOperazioneValue = "Revoca";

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
  showPhoneOtpSection = false;

  scrollTopOfThePage() {
    window.scrollTo({ top: 0, behavior: "smooth" });
  }

  //--------------------UI METHODS E WIZARD NAVIGATION---------------------------
  async handleNext() {
    if (this.isFirstStep) {
      // Data Richiesta: 20260401 - 20260401_Revisione Testi MyAqp_01042026.md - Item 12
      this.fieldInputMap = this.popolateDataRecap();
      this.isNextDisabled = false;
      this.currentStep = 2;
      this.scrollTopOfThePage();
      return;
    }
    if (this.isSecondStep) {
      this.scrollTopOfThePage();
      await this.withLoading(async () => {
        await this.disassociaBP();
      });
      this.compilazioneForm = false;
      return;
    }
  }

  handlePrevious() {
    // Data Richiesta: 20260401 - 20260401_Revisione Testi MyAqp_01042026.md - Item 12
    this.scrollTopOfThePage();
    this.showInfoContract = false;
    console.log("recordList: " + this.recordList);
    console.log("showInfoContract: " + this.showInfoContract);
    if (this.compilazioneForm === false) {
      this.compilazioneForm = true;
      return;
    }
    if (this.currentStep === 1) {
      this.isPreviousDisabled = true;
    } else {
      if (this.currentStep === this.lastStep) {
        this.buttonNextLabel = this.labels.nextButton;
      }
      this.currentStep = this.currentStep - 1;
    }
    if (this.isFirstStep) {
      this.isNextDisabled = true;
    }
  }

  async handleFooterSelect(event) {
    console.log("START HANDLEFOOTERSELECT: " + JSON.stringify(event.detail));

    await this.withLoading(async () => {
      if (event.detail.selectedType == "BP") {
        this.bpInput = event.detail.id;
        this.bpId = event.detail.id;
        console.log("HANDLEFOOTERSELECT bpId: " + this.bpId);
        await this.handleNext();
      }
    });
  }

  //--------------------CONNECTED CALLBACK--------------------------
  async connectedCallback() {
    await this.withLoading(async () => {
      //await this.getCaseBozza();
      this.isNextDisabled = true;
      await this.getBusinessPartnerInfo();
      await this.getContactApex();
      //await this.getCartaIdentitaUtente();
    });
  }

  //-------------------METODI APEX (RIFATTI)-----------------------------------

  async disassociaBP() {
    console.log(
      "[NEXT] start — bpId:",
      this.bpId,
      "contractId:",
      this.contractId
    );

    // Evita chiamate senza selezione BP/contratto
    if (!this.validateStepOne()) {
      console.warn("[NEXT] validateStepOne() failed — niente chiamata Apex");
      return;
    }

    try {
      const messaggio = await disassociaBPInterface({ bpId: this.bpId });
      console.log("[NEXT] disassociaBPInterface OK:", messaggio);
      this.showLwrToast(
        this.labels.toastTitleSuccess,
        messaggio || this.labels.processSuccess,
        "success"
      );
      this.isTicketSuccess = true;
      this.ticketResultMessage = this.labels.processSuccess;
    } catch (error) {
      // Se arrivi qui, prima non arrivavi al console.log
      console.error(
        "[NEXT] disassociaBPInterface KO:",
        error,
        JSON.stringify(error)
      );
      const msg =
        error?.body?.message || error?.message || this.labels.processError;
      this.showLwrToast(this.labels.toastTitleError, msg, "error");
      this.isTicketSuccess = false;
      this.ticketResultMessage = this.labels.processError;
    } finally {
      this.compilazioneForm = false;
      console.log("[NEXT] finally — fine callback withLoading");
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
        objtemp.shortDesc =
          this.labels.lastModifiedDateMessage +
          this.formatDate(item.LastModifiedDate);

        const descriptionInfo =
          (item.Account != undefined ? item.Account.Name : "") +
          "  " +
          (item.AQP_Contract__r != undefined
            ? item.AQP_Contract__r.AQP_Numero_Contratto__c
            : "") +
          "  " +
          (item.AQP_BillingAccount__r != undefined
            ? item.AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.Name
            : "");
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
      this.draftLastModifiedData = this.formatDate(result.LastModifiedDate);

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
          this.ibanValue = draftSavedData.Iban;
          this.bicValue = draftSavedData.Bic;
          this.denominazioneBancaValue = this.Denominazione;
          this.cartaIdentitaCaricata =
            draftSavedData.ChecklistCartaIdentitaCreata;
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
      this.draftLastModifiedData = this.formatDate(result.LastModifiedDate);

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
      this.draftLastModifiedData = this.formatDate(result.LastModifiedDate);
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
        error.message || this.labels.processError,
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

  //-----------------------------------UI OPERATIONS HANDLERS-----------------------------

  popolateDataRecap() {
    const selectedBusinessPartner = this.bpList.find(
      (businessPartner) => businessPartner.id === this.bpInput
    );

    let recapData = [
      {
        sectionName: { label: this.labels.dateRecapInfo },
        sectionFields: [
          // Data Richiesta: 20260401 - 20260401_Dettaglio_ISSUE_01042026.md - Item 3
          { label: this.labels.requestType, value: "Dissocia Codice Cliente" },
          {
            label: this.labels.recapBp,
            value: selectedBusinessPartner.recordTitle.value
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
            recordSubTitle: { label: this.labels.labelName, value: acc.Name },
            recordFields: [
              {
                label: this.labels.labelAddress,
                value:
                  this.checkIsNullField(
                    acc.vlocity_cmt__PremisesId__r?.Name
                  ) === true
                    ? this.labels.labelNoAddress
                    : acc?.vlocity_cmt__PremisesId__r?.Name
              },
              {
                label: this.labels.labelTaxCode,
                value: acc.AQP_Codice_Fiscale__c
              },
              {
                label: this.labels.labelVat,
                value: acc.AQP_Partita_Iva__c
              }
            ],
            showFooter: true,
            footer: { label: this.labels.labelSelectBp, value: acc.Id }
          };
          tempAccountList.push(tempBp);
        });

        this.bpList = tempAccountList;
        this.recordList = tempAccountList;
        if (this.bpList.length === 1) {
          this.bpInput = this.bpList[0].id;
          this.bpId = this.bpList[0].id;
          this.handleNext();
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
                            { label: this.labels.labelCa, value: contract?.Account?.Name },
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
  checkIsNullField(fieldValue) {
    return fieldValue === null || fieldValue === undefined || fieldValue === "";
  }

  validateStepOne() {
    console.log("BP : ", JSON.stringify(this.bpInput));
    console.log("Contract : ", JSON.stringify(this.contractInput));
    if (!this.bpInput) {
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
    let validationTwoPassed = true;
    this.resetValidations();

    const ibanInputCmp = this.template.querySelector("[data-id='ibanInput']");
    this.ibanValue = ibanInputCmp?.value;
    if (this.checkIsNullField(this.ibanValue)) {
      ibanInputCmp.setCustomValidity(this.labels.validationInsertIban);
      ibanInputCmp.reportValidity();
      validationTwoPassed = false;
    } else if (
      this.ibanValue.length !== 27 &&
      this.ibanValue.startsWith("IT")
    ) {
      ibanInputCmp.setCustomValidity(this.labels.validationItIban);
      ibanInputCmp.reportValidity();
      validationTwoPassed = false;
    } else if (
      (!this.ibanValue.startsWith("IT") && this.ibanValue.length < 14) ||
      this.ibanValue.length > 34
    ) {
      ibanInputCmp.setCustomValidity(this.labels.validationEeIban);
      ibanInputCmp.reportValidity();
      validationTwoPassed = false;
    } else {
      ibanInputCmp.setCustomValidity("");
      ibanInputCmp.reportValidity();
    }

    const bicInputCmp = this.template.querySelector("[data-id='bicInput']");

    if (!this.ibanValue.startsWith("IT")) {
      this.isBicDisabled = false;
      this.bicValue = bicInputCmp?.value;
      if (this.checkIsNullField(this.bicValue)) {
        bicInputCmp.setCustomValidity(this.labels.validationInsertBic);
        bicInputCmp.reportValidity();
        validationTwoPassed = false;
      } else if (this.bicValue.length < 8) {
        bicInputCmp.setCustomValidity(this.labels.validationBic8);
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

    const nomeBancaInput = this.template.querySelector(
      "[data-id='denominazioneBancaInput']"
    );
    this.denominazioneBancaValue = nomeBancaInput?.value;
    if (this.checkIsNullField(this.denominazioneBancaValue)) {
      nomeBancaInput.setCustomValidity(this.labels.validationBankName);
      nomeBancaInput.reportValidity();
      validationTwoPassed = false;
    } else {
      nomeBancaInput.setCustomValidity("");
      nomeBancaInput.reportValidity();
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
      const caseJson = {
        Case: {
          Subject: this.labels.domiciliationSubject,
          Origin: getCaseOrigin(),
          AccountId: this.bpId,
          AQP_Contract__c: this.contractId,
          AQP_BillingAccount__c: this.caId,
          AQP_Iban__c: this.ibanValue,
          Description:
            "Domiciliazione :\n IBAN:" +
            this.ibanValue +
            " \nBic:" +
            this.bicValue +
            " \nDenominazione banca:" +
            this.denominazioneBancaValue,
          AQP_PC_Input_Parameters__c: JSON.stringify({
            Bp: this.bpId,
            CA: this.caId,
            Contract: this.contractId,
            Iban: this.ibanValue,
            Bic: this.bicValue,
            Denominazione: this.denominazioneBancaValue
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
      const draftfieldList = [
        "CaseNumber",
        "LastModifiedDate",
        "AQP_PC_Input_Parameters__c"
      ];
      await this.getDraftInfo(draftfieldList, this.draftCaseId);
      //RECUPERO I DOCUMENTI CHE MI SERVONO
      //await this.getAttachedFile(this.draftCaseId);
    } else {
      this.showLwrToast(
        this.labels.toastTitleWarning,
        this.labels.toastDraftSelect,
        "info"
      );
    }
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
      attributes: { name: "AQP_Verifica_Contatore__c" }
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
      const documentObj = [
        {
          name: documentLink.ContentDocument.Title,
          documentId: documentLink.ContentDocumentId
        }
      ];
      this.uploadedCartaIdentitaDocument = [
        ...documentObj,
        ...(this.uploadedCartaIdentitaDocument ?? [])
      ];
      return true;
    } catch (error) {
      throw error;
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
      this.showLwrToast(
        this.labels.toastTitleSuccess,
        this.labels.documentRemovedSuccess,
        "success"
      );
      return result === true;
    } catch (error) {
      console.log("deleteDocument ERROR : ", JSON.stringify(error));
      this.showLwrToast(
        this.labels.toastTitleError,
        this.labels.documentRemovedError,
        "error"
      );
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

  handleDownloadDocument(event) {
    const docId = event.currentTarget.dataset.documentId;
    console.log("CLICK", docId);
    const documentUrlDownload =
      basePath + "/sfc/servlet.shepherd/document/download/" + docId;
    window.open(documentUrlDownload, "_blank");
  }

  async checkDomiciliazione(idroField) {
    if (this.checkIsNullField(idroField)) {
      this.isDomiciliazioneAttiva = false;
    } else {
      this.isDomiciliazioneAttiva = true;
      this.ibanDomiciliatoValue = idroField;
      //REVOCA O AGGIORNAMENTO
      await this.getRevocaData();
    }
  }

  async getRevocaData() {
    this.resetValidations();
    this.isRevoca = true;
    this.ibanValue = this.ibanDomiciliatoValue;
    this.isBicDisabled = true;
    this.isBancaDisabled = true;
    this.isIbanDisabled = true;
    this.denominazioneBancaValue = "BANCA ITALIA";
    this.tassonomiaRichiesta = "Domiciliazione - Servizi - Revoca";
    this.formTitle = this.labels.operationRevoke;
  }

  async getAggiornamentoData() {
    this.resetValidations();
    this.isRevoca = false;
    this.ibanValue = null;
    this.isBicDisabled = true;
    this.isBancaDisabled = false;
    this.isIbanDisabled = false;
    this.denominazioneBancaValue = null;
    this.tassonomiaRichiesta = "Domiciliazione - Servizi - Autorizzazione";
    this.formTitle = this.labels.operationUpdate;
  }

  async handleSceltaOperazione(event) {
    console.log("Scelta operazione: " + event.detail.value);
    if (event.detail.value === "Revoca") {
      await this.getRevocaData();
    } else if (event.detail.value === "Aggiorna") {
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
    } else if (parsedResponse.Esito === "KO") {
      //CASO
      this.ticketResultMessage =
        this.labels.processError + " " + this.draftCaseNumber;
    }
    this.showLwrToast(
      this.labels.toastTitleSuccess,
      JSON.stringify(parsedResponse),
      "info"
    );
  }
}