import { LightningElement, api } from "lwc";
import getBpList from "@salesforce/apex/AQP_PC_ProcessiController.getCustomerBpList";
import getContractList from "@salesforce/apex/AQP_PC_ProcessiController.getCustomerContractList";
import createCase from "@salesforce/apex/AQP_PC_ProcessiController.createCaseRateizzazione";
import createDraftCase from "@salesforce/apex/AQP_PC_ProcessiController.createCaseBozza";
import updateDraftCase from "@salesforce/apex/AQP_PC_ProcessiController.updateCaseBozza";
import getDraftCaseList from "@salesforce/apex/AQP_PC_ProcessiController.getCaseBozza";
import getBozzaInfo from "@salesforce/apex/AQP_PC_ProcessiController.getCaseInfo";
import deleteCaseBozza from "@salesforce/apex/AQP_PC_ProcessiController.deleteDraft";
import getEstrattoConto from "@salesforce/apex/AQP_PC_EstrattoContoController.getEstrattoConto";
import getCartaIdentitaApex from "@salesforce/apex/AQP_PC_ProcessiController.getDocumentoRiconoscimento";
import handleUpload from "@salesforce/apex/AQP_PC_ProcessiController.restrictFileUpload";
import validateContractRateizzazione from "@salesforce/apex/AQP_PC_ProcessiController.validateContractRateizzazione";
import getFatturaSapPdr from "@salesforce/apex/AQP_FattureDaRateizzare.getAnalisiPdr";
import getUserContact from "@salesforce/apex/AQP_PC_ProcessiController.getUserMainContact";
import getFattureList from "@salesforce/apex/AQP_FattureDaRateizzare.getFattureData";
import createAndSaveIdCallout from "@salesforce/apex/AQP_FattureDaRateizzare.createAndSaveIdCallout";
import aggiornaFattureSelezionate from "@salesforce/apex/AQP_FattureDaRateizzare.aggiornaFattureSelezionate";
import getPianoConFatture from "@salesforce/apex/AQP_FattureDaRateizzare.getPianoConFatture";
import initPdrData from "@salesforce/apex/AQP_FattureDaRateizzare.initPdrData";
import annullaPianoRateizzazione from "@salesforce/apex/AQP_FattureDaRateizzare.annullaPianoRateizzazione";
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
import LABEL_PROMO_FATT_ONLINE from "@salesforce/label/c.AQP_PC_PROMO_FATT_ONLINE";
import LABEL_DOCUMENTO_IDENTITA_MANCANTE from "@salesforce/label/c.AQP_PC_Documento_Scaduto";
import LABEL_DOCUMENTO_IDENTITA from "@salesforce/label/c.AQP_PC_Carta_Identita";
import LABEL_DOCUMENTO_OBBLIGATORIO from "@salesforce/label/c.AQP_PC_Documento_Obbligatorio";
import LABEL_DOCUMENTO_CARICATO from "@salesforce/label/c.AQP_PC_Documento_Uploaded";
import LABEL_CLICK_HERE_BUTTON from "@salesforce/label/c.AQP_PC_Click_Here";
import LABEL_DOCUMENTO_IDENTITA_CARICATO from "@salesforce/label/c.AQP_PC_Documento_Identita";
import LABEL_UPLOAD_ID_DOC from "@salesforce/label/c.AQP_PC_Label_Upload_Id_Doc";
import Description from "@salesforce/schema/Account.Description";
import deleteContentDocument from "@salesforce/apex/AQP_AssociaBPController.deleteContentDocument";
import LABEL_FOOTER_SELECT_CONTRACT from "@salesforce/label/c.AQP_PC_Footer_Select_Contract";
import LABEL_BUTTON_ASSOCIA_BP from "@salesforce/label/c.AQP_PC_Button_Associa_BP";
import LABEL_ALT_DELETE from "@salesforce/label/c.AQP_PC_Alt_Delete";
import LABEL_CANCEL_BUTTON from "@salesforce/label/c.AQP_PC_Cancel_Button";
import LABEL_PATH_STEP1_CONTRACT_CHOICE from "@salesforce/label/c.AQP_PC_Path_Step1_ContractChoice";
import LABEL_SUMMARY_DATA_ENTERED from "@salesforce/label/c.AQP_AssociaBP_Summary_Title";
import LABEL_NO_BP_FOUND from "@salesforce/label/c.AQP_PC_BollWeb_Message_No_BP_Trovato";
import LABEL_UPLOAD_FILE_TOO_LARGE from "@salesforce/label/c.AQP_PC_Upload_File_Too_Large";
import LABEL_RATEIZZAZIONE_FORM_TITLE from "@salesforce/label/c.AQP_PC_Rateizzazione_Form_Title";
import LABEL_RATEIZZAZIONE_PATH_STEP2 from "@salesforce/label/c.AQP_PC_Rateizzazione_Path_Step2";
import LABEL_RATEIZZAZIONE_PATH_STEP3 from "@salesforce/label/c.AQP_PC_Rateizzazione_Path_Step3";
import LABEL_RATEIZZAZIONE_PATH_STEP4 from "@salesforce/label/c.AQP_PC_Rateizzazione_Path_Step4";
import LABEL_RATEIZZAZIONE_PATH_STEP5 from "@salesforce/label/c.AQP_PC_Rateizzazione_Path_Step5";
import LABEL_RATEIZZAZIONE_PATH_STEP6 from "@salesforce/label/c.AQP_PC_Rateizzazione_Path_Step6";
import LABEL_RATEIZZAZIONE_STEP1_TITLE from "@salesforce/label/c.AQP_PC_Rateizzazione_Step1_Title";
import LABEL_RATEIZZAZIONE_STEP2_TITLE from "@salesforce/label/c.AQP_PC_Rateizzazione_Step2_Title";
import LABEL_RATEIZZAZIONE_STEP3_TITLE from "@salesforce/label/c.AQP_PC_Rateizzazione_Step3_Title";
import LABEL_RATEIZZAZIONE_STEP4_TITLE from "@salesforce/label/c.AQP_PC_Rateizzazione_Step4_Title";
import LABEL_RATEIZZAZIONE_STEP5_TITLE from "@salesforce/label/c.AQP_PC_Rateizzazione_Step5_Title";
import LABEL_RATEIZZAZIONE_STEP6_TITLE from "@salesforce/label/c.AQP_PC_Rateizzazione_Step6_Title";
import LABEL_RATEIZZAZIONE_WEAK_USER_DECLARATION from "@salesforce/label/c.AQP_PC_Rateizzazione_Weak_User_Declaration";
import LABEL_RATEIZZAZIONE_WEAK_USER_INFO from "@salesforce/label/c.AQP_PC_Rateizzazione_Weak_User_Info";
import LABEL_RATEIZZAZIONE_CASE_TYPE from "@salesforce/label/c.AQP_PC_Rateizzazione_Case_Type";
import LABEL_RATEIZZAZIONE_CASE_TYPE_PLACEHOLDER from "@salesforce/label/c.AQP_PC_Rateizzazione_Case_Type_Placeholder";
import LABEL_RATEIZZAZIONE_RETRY_BUTTON from "@salesforce/label/c.AQP_PC_Rateizzazione_Retry_Button";
import LABEL_RATEIZZAZIONE_INSTALLMENT_BUTTON from "@salesforce/label/c.AQP_PC_Rateizzazione_Installment_Button";
import LABEL_RATEIZZAZIONE_PDR_MODEL from "@salesforce/label/c.AQP_PC_Rateizzazione_Pdr_Model";
import LABEL_RATEIZZAZIONE_NUMBER_INSTALLMENTS from "@salesforce/label/c.AQP_PC_Rateizzazione_Number_Installments";
import LABEL_RATEIZZAZIONE_PROCEED_BUTTON from "@salesforce/label/c.AQP_PC_Rateizzazione_Proceed_Button";
import LABEL_RATEIZZAZIONE_CANCEL_PLAN from "@salesforce/label/c.AQP_PC_Rateizzazione_Cancel_Plan";
import LABEL_RATEIZZAZIONE_DOC_TYPE_MISSING from "@salesforce/label/c.AQP_PC_Rateizzazione_Doc_Type_Missing";
import LABEL_RATEIZZAZIONE_DOC_UPLOADED_SUCCESS from "@salesforce/label/c.AQP_PC_Rateizzazione_Doc_Uploaded_Success";
import LABEL_RATEIZZAZIONE_SELECT_PDR_MODEL_FIRST from "@salesforce/label/c.AQP_PC_Rateizzazione_Select_Pdr_Model_First";
import LABEL_RATEIZZAZIONE_INSTALLMENTS_RANGE from "@salesforce/label/c.AQP_PC_Rateizzazione_Installments_Range";
import LABEL_RATEIZZAZIONE_INVOICES_UPDATED from "@salesforce/label/c.AQP_PC_Rateizzazione_Invoices_Updated";
import LABEL_RATEIZZAZIONE_INVOICE_UPDATE_ERROR from "@salesforce/label/c.AQP_PC_Rateizzazione_Invoice_Update_Error";
import LABEL_RATEIZZAZIONE_FETCHING_INVOICES from "@salesforce/label/c.AQP_PC_Rateizzazione_Fetching_Invoices";
import LABEL_RATEIZZAZIONE_SELECT_PLAN_TITLE from "@salesforce/label/c.AQP_PC_Rateizzazione_Select_Plan_Title";
import LABEL_RATEIZZAZIONE_DATE_PROPOSAL from "@salesforce/label/c.AQP_PC_Rateizzazione_Date_Proposal";
import LABEL_RATEIZZAZIONE_TYPE from "@salesforce/label/c.AQP_PC_Rateizzazione_Type";
import LABEL_RATEIZZAZIONE_AMOUNT_INSTALLABLE from "@salesforce/label/c.AQP_PC_Rateizzazione_Amount_Installable";
import LABEL_RATEIZZAZIONE_AMOUNT_ORIGINAL from "@salesforce/label/c.AQP_PC_Rateizzazione_Amount_Original";
import LABEL_RATEIZZAZIONE_AMOUNT_RESIDUAL from "@salesforce/label/c.AQP_PC_Rateizzazione_Amount_Residual";
import LABEL_RATEIZZAZIONE_PLAN_PROPOSAL from "@salesforce/label/c.AQP_PC_Rateizzazione_Plan_Proposal";
import LABEL_RATEIZZAZIONE_INVOICE_NUMBER from "@salesforce/label/c.AQP_PC_Rateizzazione_Invoice_Number";
import LABEL_RATEIZZAZIONE_NO_PLAN_AVAILABLE from "@salesforce/label/c.AQP_PC_Rateizzazione_No_Plan_Available";
import LABEL_RATEIZZAZIONE_WEAK_USER_OPTION_SELF from "@salesforce/label/c.AQP_PC_Rateizzazione_Weak_User_Option_Self";
import LABEL_RATEIZZAZIONE_WEAK_USER_OPTION_ECONOMIC from "@salesforce/label/c.AQP_PC_Rateizzazione_Weak_User_Option_Economic";
import LABEL_RATEIZZAZIONE_WEAK_USER_DOC from "@salesforce/label/c.AQP_PC_Rateizzazione_Weak_User_Doc";
import LABEL_RATEIZZAZIONE_SELECT_INVOICE_FOR_INSTALLMENT from "@salesforce/label/c.AQP_PC_Rateizzazione_Select_Invoice_For_Installment";
import LABEL_RATEIZZAZIONE_MAX_RATE_LABEL from "@salesforce/label/c.AQP_PC_Rateizzazione_Max_Rate_Label";
import LABEL_RATEIZZAZIONE_NO_PLAN_FOR_SELECTED_INVOICES from "@salesforce/label/c.AQP_PC_Rateizzazione_No_Plan_For_Selected_Invoices";
import LABEL_RATEIZZAZIONE_CANCEL_PLAN_ERROR from "@salesforce/label/c.AQP_PC_Rateizzazione_Cancel_Plan_Error";
import LABEL_RATEIZZAZIONE_RESIDUAL_AMOUNT_TO_PAY from "@salesforce/label/c.AQP_PC_Rateizzazione_Residual_Amount_To_Pay";
import LABEL_FIELD_REQUIRED from "@salesforce/label/c.AQP_PC_Field_Required";
import LABEL_SYSTEM_ERROR from "@salesforce/label/c.AQP_PC_UltDett_Toast_SystemError";
import LABEL_RATEIZZAZIONE_ERROR_BACK_TO_INVOICES from "@salesforce/label/c.AQP_PC_Rateizzazione_Error_Back_To_Invoices";
import LABEL_RATEIZZAZIONE_LABEL_DUE_DATE from "@salesforce/label/c.AQP_PC_Rateizzazione_Label_Due_Date";
import LABEL_RATEIZZAZIONE_LABEL_ISSUE_DATE from "@salesforce/label/c.AQP_PC_Rateizzazione_Label_Issue_Date";
import LABEL_RATEIZZAZIONE_LABEL_TOTAL_AMOUNT_TO_PAY from "@salesforce/label/c.AQP_PC_Rateizzazione_Label_Total_Amount_To_Pay";
import LABEL_RATEIZZAZIONE_LABEL_INSTALLMENT_RATE from "@salesforce/label/c.AQP_PC_Rateizzazione_Label_Installment_Rate";
import LABEL_RATEIZZAZIONE_LABEL_INVOICE_TYPE from "@salesforce/label/c.AQP_PC_Rateizzazione_Label_Invoice_Type";
import LABEL_RATEIZZAZIONE_NO_INSTALLABLE_INVOICES from "@salesforce/label/c.AQP_PC_Rateizzazione_No_Installable_Invoices";
import LABEL_IMPOSSIBILE_RATEIZZARE from "@salesforce/label/c.AQP_PC_ImpossibileRateizzare";
import LABEL_PRESA_VISIONE_TESTO_MODALE from "@salesforce/label/c.AQP_PC_Rateizz_PresaVisioneTestoModale";
import LABEL_PRESA_VISIONE_CHECKBOX from "@salesforce/label/c.AQP_PC_Rateizz_PresaVisioneCheckbox";
import LABEL_RICALCOLO_RATE from "@salesforce/label/c.AQP_PC_Rateizz_RicalcoloRate";
import LABEL_SCHEDA_SINTESI_TITOLO from "@salesforce/label/c.AQP_PC_Rateizz_SchedaSintesiTitolo";
import LABEL_DESCRIZIONE_CASE_MIX from "@salesforce/label/c.AQP_PC_Rateizz_DescrizioneCaseMix";
import LABEL_CONTINUA_BUTTON from "@salesforce/label/c.AQP_PC_Rateizz_ContinuaButton";
import LABEL_TORNA_ALLA_HOME from "@salesforce/label/c.AQP_PC_Rateizz_TornaAllaHome";
import LABEL_RATEIZZ_TESTO_DATA_PROPOSTA_PIANO from "@salesforce/label/c.AQP_PC_Rateizz_Testo_data_proposta_piano";
import LABEL_CODICE_BP from "@salesforce/label/c.AQP_PC_Label_CodiceBP";
import LABEL_NOME from "@salesforce/label/c.AQP_PC_Label_Nome";
import LABEL_INDIRIZZO_RESIDENZA from "@salesforce/label/c.AQP_PC_EstrattoConto_Residence_Legal_Seat";
import LABEL_CODICE_FISCALE from "@salesforce/label/c.AQP_PC_AndamentoConsumi_Label_TaxCode";
import LABEL_PARTITA_IVA from "@salesforce/label/c.AQP_PC_AndamentoConsumi_Label_VatNumber";
import LABEL_SELEZIONA_BP from "@salesforce/label/c.AQP_PC_BPSelector";
import LABEL_NO_INDIRIZZO from "@salesforce/label/c.AQP_PC_AndamentoConsumi_NoAddress";
import LABEL_CONTRATTO from "@salesforce/label/c.AQP_PC_Label_Contratto";
import LABEL_CA from "@salesforce/label/c.AQP_PC_CA_Label";
import LABEL_DATA_PARTENZA from "@salesforce/label/c.AQP_PC_Start_Date";
import LABEL_SELEZIONA_CONTRATTO from "@salesforce/label/c.AQP_PC_EstrattoConto_Select_Contract";
import LABEL_TASSONOMIA from "@salesforce/label/c.AQP_PC_Label_Tassonomia";
import LABEL_BP_LABEL from "@salesforce/label/c.AQP_PC_Label_BP";
import LABEL_PRESA_VISIONE_TITOLO from "@salesforce/label/c.AQP_PC_Rateizzazione_TitoloPresaVisione";
import LABEL_MESSAGGIO_BLOCCO_PA from "@salesforce/label/c.AQP_PC_Rateizzazione_MessaggioBloccoPa";
// Data Richiesta: 20260414 - 20260414_Revisione_Testi_MyAqp_14042026.md - Item 4
import LABEL_FATT_NO_SELEZ from "@salesforce/label/c.AQP_PC_Rateizzazione_fatt_no_selez";
// Data Richiesta: 20260414 - 20260414_Revisione_Testi_MyAqp_14042026.md - Item 5
import LABEL_INTERO_DEBITO from "@salesforce/label/c.AQP_PC_Rateizz_InteroDebito";
// Data Richiesta: 20260427 - Richiesta diretta - Item 4
import LABEL_TOTALE_RATEIZZATO from "@salesforce/label/c.AQP_PC_Rateizz_TotaleRateizzato";

const EURO_SYMBOL = "\u20AC";

export default class AQP_PC_Rateizzazione extends NavigationMixin(LightningElement) {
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
        clickHereButton: LABEL_CLICK_HERE_BUTTON,
        documentoIdentitaCaricato: LABEL_DOCUMENTO_IDENTITA_CARICATO,
        documentoObbligatorio: LABEL_DOCUMENTO_OBBLIGATORIO,
        cartaIdentita: LABEL_DOCUMENTO_IDENTITA,
        documentoCaricato: LABEL_DOCUMENTO_CARICATO,
        documentoIdentitaMancante: LABEL_DOCUMENTO_IDENTITA_MANCANTE,
        uploadIdDoc: LABEL_UPLOAD_ID_DOC,
        footerSelectContract: LABEL_FOOTER_SELECT_CONTRACT,
        associaBpButton: LABEL_BUTTON_ASSOCIA_BP,
        deleteAlt: LABEL_ALT_DELETE,
        cancelButton: LABEL_CANCEL_BUTTON,
        pathStep1: LABEL_PATH_STEP1_CONTRACT_CHOICE,
        summaryDataEntered: LABEL_SUMMARY_DATA_ENTERED,
        noBpFound: LABEL_NO_BP_FOUND,
        uploadFileTooLarge: LABEL_UPLOAD_FILE_TOO_LARGE,
        formTitle: LABEL_RATEIZZAZIONE_FORM_TITLE,
        pathStep2: LABEL_RATEIZZAZIONE_PATH_STEP2,
        pathStep3: LABEL_RATEIZZAZIONE_PATH_STEP3,
        pathStep4: LABEL_RATEIZZAZIONE_PATH_STEP4,
        pathStep5: LABEL_RATEIZZAZIONE_PATH_STEP5,
        pathStep6: LABEL_RATEIZZAZIONE_PATH_STEP6,
        step1Title: LABEL_RATEIZZAZIONE_STEP1_TITLE,
        step2Title: LABEL_RATEIZZAZIONE_STEP2_TITLE,
        step3Title: LABEL_RATEIZZAZIONE_STEP3_TITLE,
        step4Title: LABEL_RATEIZZAZIONE_STEP4_TITLE,
        step5Title: LABEL_RATEIZZAZIONE_STEP5_TITLE,
        step6Title: LABEL_RATEIZZAZIONE_STEP6_TITLE,
        weakUserDeclaration: LABEL_RATEIZZAZIONE_WEAK_USER_DECLARATION,
        weakUserInfo: LABEL_RATEIZZAZIONE_WEAK_USER_INFO,
        caseType: LABEL_RATEIZZAZIONE_CASE_TYPE,
        caseTypePlaceholder: LABEL_RATEIZZAZIONE_CASE_TYPE_PLACEHOLDER,
        retryButton: LABEL_RATEIZZAZIONE_RETRY_BUTTON,
        installmentButton: LABEL_RATEIZZAZIONE_INSTALLMENT_BUTTON,
        pdrModel: LABEL_RATEIZZAZIONE_PDR_MODEL,
        numberInstallments: LABEL_RATEIZZAZIONE_NUMBER_INSTALLMENTS,
        proceedButton: LABEL_RATEIZZAZIONE_PROCEED_BUTTON,
        cancelPlan: LABEL_RATEIZZAZIONE_CANCEL_PLAN,
        docTypeMissing: LABEL_RATEIZZAZIONE_DOC_TYPE_MISSING,
        docUploadedSuccess: LABEL_RATEIZZAZIONE_DOC_UPLOADED_SUCCESS,
        selectPdrModelFirst: LABEL_RATEIZZAZIONE_SELECT_PDR_MODEL_FIRST,
        installmentsRange: LABEL_RATEIZZAZIONE_INSTALLMENTS_RANGE,
        invoicesUpdated: LABEL_RATEIZZAZIONE_INVOICES_UPDATED,
        invoiceUpdateError: LABEL_RATEIZZAZIONE_INVOICE_UPDATE_ERROR,
        fetchingInvoices: LABEL_RATEIZZAZIONE_FETCHING_INVOICES,
        selectPlanTitle: LABEL_RATEIZZAZIONE_SELECT_PLAN_TITLE,
        dateProposal: LABEL_RATEIZZAZIONE_DATE_PROPOSAL,
        installmentType: LABEL_RATEIZZAZIONE_TYPE,
        amountInstallable: LABEL_RATEIZZAZIONE_AMOUNT_INSTALLABLE,
        amountOriginal: LABEL_RATEIZZAZIONE_AMOUNT_ORIGINAL,
        amountResidual: LABEL_RATEIZZAZIONE_AMOUNT_RESIDUAL,
        planProposal: LABEL_RATEIZZAZIONE_PLAN_PROPOSAL,
        invoiceNumber: LABEL_RATEIZZAZIONE_INVOICE_NUMBER,
        noPlanAvailable: LABEL_RATEIZZAZIONE_NO_PLAN_AVAILABLE,
        weakUserOptionSelf: LABEL_RATEIZZAZIONE_WEAK_USER_OPTION_SELF,
        weakUserOptionEconomic: LABEL_RATEIZZAZIONE_WEAK_USER_OPTION_ECONOMIC,
        weakUserDoc: LABEL_RATEIZZAZIONE_WEAK_USER_DOC,
        selectInvoiceForInstallment: LABEL_RATEIZZAZIONE_SELECT_INVOICE_FOR_INSTALLMENT,
        maxRateLabel: LABEL_RATEIZZAZIONE_MAX_RATE_LABEL,
        noPlanForSelectedInvoices: LABEL_RATEIZZAZIONE_NO_PLAN_FOR_SELECTED_INVOICES,
        cancelPlanError: LABEL_RATEIZZAZIONE_CANCEL_PLAN_ERROR,
        residualAmountToPay: LABEL_RATEIZZAZIONE_RESIDUAL_AMOUNT_TO_PAY,
        fieldRequired: LABEL_FIELD_REQUIRED,
        systemError: LABEL_SYSTEM_ERROR,
        errorBackToInvoices: LABEL_RATEIZZAZIONE_ERROR_BACK_TO_INVOICES,
        dueDate: LABEL_RATEIZZAZIONE_LABEL_DUE_DATE,
        issueDate: LABEL_RATEIZZAZIONE_LABEL_ISSUE_DATE,
        totalAmountToPay: LABEL_RATEIZZAZIONE_LABEL_TOTAL_AMOUNT_TO_PAY,
        installmentRate: LABEL_RATEIZZAZIONE_LABEL_INSTALLMENT_RATE,
        invoiceType: LABEL_RATEIZZAZIONE_LABEL_INVOICE_TYPE,
        noInstallableInvoices: LABEL_RATEIZZAZIONE_NO_INSTALLABLE_INVOICES,
        impossibileRateizzare: LABEL_IMPOSSIBILE_RATEIZZARE,
        presaVisioneTestoModale: LABEL_PRESA_VISIONE_TESTO_MODALE,
        presaVisioneCheckbox: LABEL_PRESA_VISIONE_CHECKBOX,
        ricalcoloRate: LABEL_RICALCOLO_RATE,
        schedaSintesiTitolo: LABEL_SCHEDA_SINTESI_TITOLO,
        descrizioneCaseMix: LABEL_DESCRIZIONE_CASE_MIX,
        continuaButton: LABEL_CONTINUA_BUTTON,
        tornaAllaHome: LABEL_TORNA_ALLA_HOME,
        testDataPropostaPiano: LABEL_RATEIZZ_TESTO_DATA_PROPOSTA_PIANO,
        presaVisioneTitolo: LABEL_PRESA_VISIONE_TITOLO,
        messaggioBloccoPa: LABEL_MESSAGGIO_BLOCCO_PA,
        fattNoSelez: LABEL_FATT_NO_SELEZ,
        interoDebito: LABEL_INTERO_DEBITO,
        totaleRateizzato: LABEL_TOTALE_RATEIZZATO
    };

    //TITOLI E LABEL
    formTitle = this.labels.formTitle;
    pathStepOneLabel = this.labels.pathStep1;
    pathStepTwoLabel = this.labels.pathStep3;
    pathStepThreeLabel = this.labels.pathStep4;
    pathStepFourLabel = this.labels.pathStep5;
    pathStepFiveLabel = this.labels.pathStep6;

    //GESTIONE SCHERMATE
    compilazioneForm = true;
    ticketResultMessage;
    isTicketSuccess = false;
    isTicketError = false;
    showInfoContract = false;
    showNumCompBonus = false;
    showFooterDetail = false;
    showMissingCartaIdentitaDocument = false;
    selectionMode = "bp";

    //GESTIONE BOZZE
    @api draftCaseId;
    draftCaseNumber;
    draftLastModifiedData;
    draftCaseList = [];
    showModalBozze = false;
    recordList = [];
    uploadedRiconoscimento = false;
    uploadedCartaIdentitaDocument = [];
    cartaIdentitaCaricata = false;

    //CASE ED INPUTS
    tassonomiaRichiesta = "Fatturazione - Fattura- Rateizzazione";
    waitGetFatture = true;

    bpInput;
    bpId;
    caId;
    bpCode;
    caCode;
    numeroContratto;
    contractInput;
    contractId;
    contractValid;
    contactId;
    isErrorFattura = false;
    showRetryPollFatture = false;
    fattureObject;
    isStep3Blocked = false;
    isStep3HappyFlow = false;
    step3BlockMessage = this.labels.impossibileRateizzare;

    // --- Periodicità salvata ---
    savedPeriodicita = '';

    // --- MIX / raccomandata / presa visione ---
    isMixScenario = false;
    hasRaccomandata = false;
    showPresaVisioneModal = false;
    presaVisioneConfirmed = false;
    presaVisioneChecked = false;
    presaVisioneTitolo = this.labels.presaVisioneTitolo;
    _presaVisioneShown = false;

    // --- Scheda di Sintesi ---
    schedaSintesiFromSrv = null;

    // --- Scenario routing ---
    // 'AUTO_PROCEED' | 'AUTO_PROCEED_WARNING' | 'MANUAL_PROCEED' | null (blocco)
    proceedScenario = null;

    labelInformativaUtenteDebole = this.labels.weakUserInfo;

    fileUploadConfigs = [
        {
            label: this.labels.weakUserDoc,
            name: "autogestioneDebole",
            dataId: "autogestioneDeboleInput",
            uploadHandler: this.handleUpload.bind(this, "autogestioneDebole"),
            code: "DOC_2_3",
            uploadedList: [],
            showError: false
        }
    ];

    async handleUpload(category, event) {
        const conf = this.fileUploadConfigs.find((c) => c.name === category);
        if (!conf) return;

        const files = event.detail?.files || [];
        if (!files.length) return;

        const tipologiaDocumento = conf.code;
        if (!tipologiaDocumento) {
            this.showLwrToast(this.labels.toastTitleError, this.labels.docTypeMissing.replace("{0}", conf.label), "error");
            return;
        }

        await this.withLoading(async () => {
            const accepted = [];
            for (const f of files) {
                try {
                    const upRes = await this.handleDocUpload(f.documentId, tipologiaDocumento);
                    if (upRes === "KO") {
                        this.showLwrToast(this.labels.toastTitleError, this.labels.uploadFileTooLarge, "error");
                        continue;
                    }
                    accepted.push({ name: f.name, documentId: f.documentId });
                } catch (e) {}
            }

            if (accepted.length) {
                conf.uploadedList = [accepted[accepted.length - 1]];
                conf.isDisabled = true;
                this.fileUploadConfigs = [...this.fileUploadConfigs];
                this.showLwrToast(this.labels.toastTitleSuccess, this.labels.docUploadedSuccess, "success");
            }
        });
    }

    /*denominazioneValue;
    confermaInput;*/
    fieldInputMap = [];
    invoiceToPay = [];

    // GESTIONE BP E CONTRATTO
    noRecordFound = false;
    noRecordMessage = this.labels.noBpFound;
    // Data Richiesta: 20260330 - 20260330_UAT_Rateizzazione_Stampa pdr_Revisione.md - Item 7
    isProfilePA = false;
    showAssociaOtherBp = false;
    associaBp = false;
    reselectBp = false;
    showAssociaBpModal = false;

    //SPINNER
    isLoading = false;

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

    get isFifthStep() {
        return this.currentStep === 5;
    }

    get isLastStep() {
        return this.currentStep === this.lastStep;
    }

    get stepTitle() {
        if (this.isFirstStep) {
            return this.labels.step1Title;
        } else if (this.isSecondStep) {
            return this.labels.step3Title;
        } else if (this.isThirdStep) {
            return this.labels.step4Title;
        } else if (this.isFourthStep) {
            return this.labels.step5Title;
        } else if (this.isFifthStep) {
            return this.labels.step6Title;
        }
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

    // --- Scheda di Sintesi getters ---
    get showSchedaSintesi() {
        if (!this.schedaSintesiFromSrv) return false;
        // In blocco scenario, always show if available
        if (this.isStep3Blocked) return true;
        if (!this.fattureObject?.fatture) return false;
        const allFatture = this.fattureObject.fatture;
        // Selezionabili = not "non rateizzabile" and not "con acconto"
        const selezionabili = allFatture.filter((f) => {
            const tipo = this.normalizeTipoPdr(f?.AQP_Tipo_PDR__c);
            return tipo !== "non rateizzabile" && tipo !== "con acconto";
        });
        return selezionabili.length > 0 && selezionabili.every((f) => (this.selectedFatture || []).some((sf) => sf.id === f.Id));
    }

    get formattedSchedaSintesi() {
        if (!this.schedaSintesiFromSrv) return "";
        return this.schedaSintesiFromSrv.replace(/\n/g, "<br>");
    }

    get isPresaVisioneContinuaDisabled() {
        return !this.presaVisioneChecked;
    }

    get showRicalcoloRateMessage() {
        return this.numeroRate != null && this.maxRate != null && Number(this.numeroRate) !== Number(this.maxRate);
    }

    get installmentsRangeMessage() {
        const label = this.labels.installmentsRange || "";
        const maxRate = this.maxRate != null ? String(this.maxRate) : "";

        if (label.includes("{1}")) {
            return label.replace("{0}", "2").replace("{1}", maxRate);
        }

        return label.replace("{0}", maxRate);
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
    // Data Richiesta: 20260330 - 20260330_UAT_Rateizzazione_Stampa pdr_Revisione.md - Item 2
    // Data Richiesta: 20260330 - 20260330_UAT_Rateizzazione_Stampa pdr_Revisione.md - Item 7
    // Data Richiesta: 20260330 - 20260330_UAT_Rateizzazione_Stampa pdr_Revisione.md - Item 9
    get isNextDisabled() {
        if (this.isProfilePA) return true;
        if (this.isSecondStep && this.noRecordFound) return true;
        if (this.isSecondStep && !this.createdPianoRateizzo) return true;
        return false;
    }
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
        window.scrollTo({
            top: 0,
            behavior: "smooth"
        });
    }

    normalizeTipoPdr(tipoPdr) {
        const tipo = (tipoPdr || "").trim().toLowerCase();
        return tipo === "acconto" || tipo === "con acconto" ? "con acconto" : tipo;
    }

    //--------------------UI METHODS E WIZARD NAVIGATION---------------------------
    async handleNext() {
        this.scrollTopOfThePage();
        var valid = await this.getFormDataByStep();
        if (valid === true) {
            // SALVO BOZZA AD OGNI AVANTI
            if (this.isFifthStep === false) {
                await this.withLoading(async () => {
                    //GESTISCO LA CARTA IDENTITA
                    if (this.cartaIdentitaCaricata === false && this.isFirstStep) {
                        await this.handleCartaIdentita();
                    }
                    if (this.isFirstStep === true && !this.draftCaseId) {
                        await this.saveDraft(false);
                    }
                    //CHECK ELEGIB BLOCCANTE PROCESSO - SE NON PASSATO NON SALVO NEANCHE RICHIESTA BOZZA
                    if (this.isFirstStep === true) {
                        await this.getFatturaSap();
                    } else if (this.isSecondStep === true) {
                        await this.retrievePianoPDR();
                    } else if (this.isFourthStep === true) {
                        this.fieldInputMap = this.popolateDataRecap();
                        console.log("Dati raccolti: ", JSON.stringify(this.fieldInputMap));
                    }

                    await this.saveDraft();
                });
            } else {
                await this.withLoading(async () => {
                    await this.createTicket();
                });
            }

            this.currentStep = this.currentStep + 1;
            if (this.isLastStep === true) {
                console.log("Sto a next del ultimo creazione");
            }
        } else {
            console.log("VALIDAZIONI NON SUPERATE");
        }
    }

    async handlePrevious() {
        this.scrollTopOfThePage();
        if (this.currentStep === 1) {
            this.isPreviousDisabled = true;
        } else {
            if (this.isThirdStep) {
                if (this.noPianoRata) {
                    await this.loadFatture();
                } else {
                    this.showLwrToast(this.labels.toastTitleError, this.labels.errorBackToInvoices, "warning");
                    return;
                }
            } else if (this.isFourthStep) {
                this.retrievePianoPDR();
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
            this.bpCode = event.detail.code;
            this.selectionMode = "contract";
            // Data Richiesta: 20260330 - 20260330_UAT_Rateizzazione_Stampa pdr_Revisione.md - Item 7
            const selectedBp = this.bpList?.find((bp) => bp.id === event.detail.id);
            this.isProfilePA = selectedBp?.recordTypeDeveloperName === "AQP_PA";

            await this.getContractByBP(this.bpId);
            this.recordList = this.contractList;
        } else {
            this.showInfoContract = true;
            this.contractInput = event.detail.id;
            this.contractId = event.detail.id;
            // Data Richiesta: rework-segnalazioni-bsn - rework-segnalazioni-bsn.md - Item R2
            this.contractValid = await this.validateSelectedContract();

            //GESTIONE CA
            const selectedContract = this.contractFullList?.find((contract) => contract.Id === this.contractId);
            //RECUPERO IL CA DALLA LISTA
            if (selectedContract) {
                this.caId = selectedContract.AccountId;
            }

            this.caCode = event.detail.code;
            this.tipoUtDebBonus = event.detail.numeroContratto;
            this.ricercaFatture();
            console.log("catTariffa: " + event.detail.catTariffa);
            console.log("showNumCompBonus: " + this.showNumCompBonus);
        }
    }

    handleBpSelected(event) {
        this.handleFooterSelect(event);
    }

    handleContractSelected(event) {
        this.handleFooterSelect(event);
    }

    handleFatturaClick(event) {
        if (this.isStep3Blocked) {
            return;
        }
        const selectedRecord = Array.isArray(event.detail) ? event.detail : [];
        const tempList = this.recordListFatture.filter((invoice) => {
            if (!selectedRecord.includes(invoice.id)) {
                return false;
            }

            // Le fatture "con acconto" devono restare solo visualizzabili.
            return !invoice.isDisabledOverride && !invoice.isOk;
        });
        this.invoiceToPay = tempList;
        this.selectedFatture = tempList;
        console.log("inoviceToPay: " + JSON.stringify(this.invoiceToPay));
    }

    get selectedFattureIds() {
        return (this.selectedFatture || []).map((f) => f.id);
    }

    // Data Richiesta: 20260427 - Richiesta diretta - Item 4
    get totaleImportoRateizzabile() {
        const total = (this.selectedFatture || []).reduce((sum, f) => sum + (f._importoResiduo || 0), 0);
        return this.formatEuroAmount(total.toFixed(2));
    }

    get hasRecordListFatture() {
        return Array.isArray(this.recordListFatture) && this.recordListFatture.length > 0;
    }

    // --- Presa visione modal handlers ---
    handlePresaVisioneCheckbox(event) {
        this.presaVisioneChecked = event.target.checked;
    }

    handlePresaVisioneContinua() {
        if (!this.presaVisioneChecked) return;
        this.presaVisioneConfirmed = true;
        this.showPresaVisioneModal = false;
        // After confirming acceptance, open the PDR/rate modal
        this.openRateizzazione();
    }

    async handleDocUpload(cDocumentId, tipologiaDocumento) {
        const upReturn = await handleUpload({
            contentDocumentId: cDocumentId,
            caseId: this.draftCaseId,
            documentType: tipologiaDocumento
        });

        return upReturn;
    }

    //--------------------CONNECTED CALLBACK--------------------------
    async connectedCallback() {
        await this.withLoading(async () => {
            await this.getCaseBozza();
            await this.getCartaIdentitaUtente();
            await this.getBusinessPartnerInfo();
            await this.getContactApex();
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

    async ricercaFatture() {
        this.showFatture = false;

        const result = await getEstrattoConto({
            codiceBP: this.bpCode,
            codiceCA: this.caCode,
            numeroContratto: this.numeroContratto
        });
        if (result != undefined) {
            var listFatture = result.response[0].T_EC_ITEMS;
            var fattTemp = [];
            /*
            id: 1,
            title: "Lorem ipsum",
            shortDesc: "15 ottobre 2020",
            longDesc:
                "Lorem ipsum dolor sit amet, consectetur adipiscing elit lorem ipsum...",
            isOpen: false,
            css: "collapsible", 
            detailList: [
                { key: "item 1", value: "descrizione 1" },
                { key: "item 2", value: "descrizione 2" }
            ]
            */
            for (var fatt of listFatture) {
                var objTemp = {};
                objTemp.id = fatt.XBLNR;
                //    objTemp.title = "Numero Fattura : " + fatt.XBLNR;
                //    objTemp.shortDesc = "Data Scadenza : " + fatt.FAEDN.substring(0, 10);
                //    objTemp.longDesc = "Importo da pagare : " + fatt.ZBETRH;

                objTemp.title = this.labels.invoiceNumber + " : " + fatt.XBLNR;
                objTemp.shortDesc = this.labels.dueDate + " : " + fatt.FAEDN.substring(0, 10);
                objTemp.longDesc = this.labels.residualAmountToPay + " : " + fatt.ZBETRH;
                objTemp.isOpen = false;
                objTemp.css = "collapsible";
                var importoDaPagare = parseFloat(fatt.ZBETRH);
                var importoFattura = parseFloat(fatt.BETRH);
                if (importoFattura < 0) {
                    importoDaPagare = importoFattura;
                    fatt.ZBETRH = fatt.BETRH;
                }
                if (importoDaPagare != 0) {
                    objTemp.isWarning = true;
                } else {
                    objTemp.isOk = true;
                }

                if (fatt.ZBETRH > 0) {
                    var detailListTemp = [];
                    //LDRAGO DUBBIO 20260212 Ma non è che qua ci sono problemi legati all'id dell'item visto come è cambiato estratto conto?
                    detailListTemp.push({ key: this.labels.invoiceNumber, value: fatt.XBLNR });
                    detailListTemp.push({ key: this.labels.issueDate, value: fatt.BUDAT.substring(0, 10) });
                    detailListTemp.push({ key: this.labels.dueDate, value: fatt.FAEDN.substring(0, 10) });
                    detailListTemp.push({ key: this.labels.residualAmountToPay, value: fatt.ZBETRH });
                    detailListTemp.push({ key: this.labels.totalAmountToPay, value: fatt.BETRH });
                    detailListTemp.push({ key: this.labels.installmentRate, value: fatt.FL_RATA });
                    detailListTemp.push({ key: this.labels.invoiceType, value: fatt.BLART });
                    objTemp.detailList = detailListTemp;
                    fattTemp.push(objTemp);
                }
            }
            this.recordListFatture = fattTemp;
            this.showFatture = true;
        }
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
                    this.bpInput = draftSavedData?.Bp;
                    this.bpId = draftSavedData?.Bp;

                    if (this.bpId) {
                        await this.getContractByBP(this.bpId); // MI SERVE PER POPOLARE LA LISTA DEI CONTRATTI
                    }

                    this.caId = draftSavedData.CA;
                    this.contractInput = draftSavedData?.Contract;
                    this.contactId = draftSavedData.ContactId;
                    this.contractId = draftSavedData?.Contract;
                    if (this.contractId) {
                        // Data Richiesta: rework-segnalazioni-bsn - rework-segnalazioni-bsn.md - Item R2
                        this.contractValid = await this.validateSelectedContract();
                    }
                    this.showInfoContract = true;
                    this.selectionMode = "contract";
                    this.currentStep = this.checkIsNullField(draftSavedData?.StepCorrente) ? 1 : draftSavedData.StepCorrente;
                    this.fieldInputMap = draftSavedData.dataRecapFinal;

                    this.waitGetFatture = draftSavedData.WaitGetFatture;
                    this.isErrorFattura = draftSavedData.IsErrorFattura;
                    this.errorFattura = draftSavedData.ErrorFatturaMessage;
                    this.showRetryPollFatture = draftSavedData.ShowRetryPollFatture;
                    this.noPianoRata = draftSavedData.NoPiano;
                    this.fatturePianoRateizzo = this.normalizePianoRateizzoInvoices(draftSavedData.FattureRateizzate);
                    this.pianoDiRateizzoObj = draftSavedData.PianoRateizzoObj;
                    this.presaVisioneConfirmed = draftSavedData.PresaVisioneConfirmed || false;
                    this.isMixScenario = draftSavedData.IsMixScenario || false;
                    this.hasRaccomandata = draftSavedData.HasRaccomandata || false;
                    this.proceedScenario = draftSavedData.ProceedScenario || null;
                    this.savedPeriodicita = draftSavedData.Periodicita || '';

                    if (this.isSecondStep) {
                        this.waitGetFatture = false;
                        await this.loadFatture();
                    } else if (this.isThirdStep) {
                        await this.retrievePianoPDR();
                    }
                }
            }

            return result;
        } catch (error) {
            console.log("getDraftInfo error: ", error);
            throw error;
        }
    }

    //----------------------INSERT DRAFT CASE APEX---------------------------------
    async insertDraftCase(caseJson, showToast = true) {
        return createDraftCase({
            allFieldJson: JSON.stringify(caseJson),
            tassonomiaName: this.tassonomiaRichiesta
        })
            .then((result) => {
                this.draftCaseId = result.Id;
                this.draftCaseNumber = result.CaseNumber;
                this.draftLastModifiedData = result.LastModifiedDate;

                if (showToast) {
                    this.showLwrToast(this.labels.toastTitleSuccess, this.labels.toastDraftSuccess, "success");
                }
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
    async updateDraftCaseApex(caseJson, showToast = true) {
        return updateDraftCase({
            allFieldJson: JSON.stringify(caseJson),
            caseId: this.draftCaseId
        })
            .then((result) => {
                this.draftCaseNumber = result.CaseNumber;
                this.draftLastModifiedData = result.LastModifiedDate;
                if (showToast) {
                    this.showLwrToast(this.labels.toastTitleSuccess, this.labels.toastDraftSuccess, "success");
                }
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
        const caseJson = this.createCaseJson();
        await this.createCaseApex(caseJson);
        // Il routing (AUTO_PROCEED / AUTO_PROCEED_WARNING / MANUAL_PROCEED) è gestito
        // interamente in Apex da createCaseRateizzazione in base a ProceedScenario.
    }

    

    createCaseJson() {
        // Data Richiesta: 20260413 - 20260413_Revisione_Testi_MyAqp_13042026.md - Item 8
        // Build Description with Numero rate and Periodicità
        // Fix: Numero rate e Periodicita si valorizzano solo al momento della creazione del case finale
        let descriptionParts = [];
        var periodic = '';
        if (this.pianoDiRateizzoObj) {
            descriptionParts.push("Numero rate: " + (this.pianoDiRateizzoObj.AQP_Numero_Rate__c || ""));
            const selectedModel = this.pianoDiRateizzoObj.AQP_Modello_PDR__c || this.selectedModelloPdR;
            const meta = selectedModel && this.maxRateMetadataMap ? this.maxRateMetadataMap[selectedModel] : null;
            periodic = meta ? meta.tipoRate : '';
            this.savedPeriodicita = periodic;
            descriptionParts.push("Periodicita: " + periodic);
        }
        if (this.isMixScenario && this.presaVisioneConfirmed) {
            descriptionParts.push(this.labels.descrizioneCaseMix);
        }
        const caseDescription = descriptionParts.join("\n");

        const caseJson = {
            Case: {
                AccountId: this.bpId,
                AQP_Contract__c: this.contractId,
                AQP_BillingAccount__c: this.caId,
                ContactId: this.contactId,
                AQP_Email_Ricontatto__c: this.emailRicontatto,
                AQP_accett_cond_rateizz__c: this.presaVisioneConfirmed || false,
                AQP_Fatture_in_mora__c: this.presaVisioneConfirmed || false,
                Origin: getCaseOrigin(),
                Description: caseDescription,
                AQP_PC_Input_Parameters__c: JSON.stringify({
                    Bp: this.bpId,
                    CA: this.caId,
                    Contract: this.contractId,
                    StepCorrente: this.currentStep + 1,
                    dataRecapFinal: this.fieldInputMap,
                    WaitGetFatture: this.waitGetFatture,
                    IsErrorFattura: this.isErrorFattura,
                    ErrorFatturaMessage: this.errorFattura,
                    ShowRetryPollFatture: this.showRetryPollFatture,
                    NumeroRate: this.numeroRate,
                    TipoRateizzazione: this.tipoRate,
                    Periodicita: periodic,
                    FattureRateizzate: this.fatturePianoRateizzo,
                    NoPiano: this.noPianoRata,
                    PianoRateizzoObj: this.pianoDiRateizzoObj,
                    PresaVisioneConfirmed: this.presaVisioneConfirmed,
                    IsMixScenario: this.isMixScenario,
                    HasRaccomandata: this.hasRaccomandata,
                    ProceedScenario: this.proceedScenario
                })
            }
        };

        return caseJson;
    }

    get recapPeriodicita() {
        if (this.savedPeriodicita) return this.savedPeriodicita;
        const selectedModel = this.pianoDiRateizzoObj?.AQP_Modello_PDR__c || this.selectedModelloPdR;
        const meta = selectedModel && this.maxRateMetadataMap ? this.maxRateMetadataMap[selectedModel] : null;
        return meta?.tipoRate || this.selectedTipoPdR || "";
    }

    popolateDataRecap() {
        let selectedContract = this.contractList.find((contract) => contract.id === this.contractId);

        let selectedBusinessPartner = this.bpList.find((businessPartner) => businessPartner.id === this.bpInput);

        // Data Richiesta: 20260413 - 20260413_Revisione_Testi_MyAqp_13042026.md - Item 7
        let recapData = [
            {
                sectionName: { label: "" },
                sectionFields: [
                    {
                        label: "Tassonomia",
                        value: this.tassonomiaRichiesta
                    },
                    {
                        label: "Codice Cliente",
                        value: selectedBusinessPartner.recordTitle.value
                    },
                    {
                        label: "Contratto",
                        value: selectedContract.recordTitle.value
                    },
                    { label: this.labels.dateProposal, value: this.labels.testDataPropostaPiano },
                    { label: this.labels.installmentType, value: this.recapPeriodicita },
                    { label: this.labels.numberInstallments, value: this.numeroRate }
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
                            code: acc.AQP_Business_Partner__c,
                            // Data Richiesta: 20260330 - 20260330_UAT_Rateizzazione_Stampa pdr_Revisione.md - Item 7
                            recordTypeDeveloperName: acc.Account_RecordType_DevName__c,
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
                            footer: { label: LABEL_SELEZIONA_BP, value: acc.Id }
                        };

                        tempAccountList.push(tempBp);
                    });

                    this.bpList = tempAccountList;
                    if (this.bpList.length === 1) {
                        this.bpInput = this.bpList[0].id;
                        this.bpId = this.bpList[0].id;
                        this.selectionMode = "contract";
                        this.bpCode = this.bpList[0].code;
                        // Data Richiesta: 20260330 - 20260330_UAT_Rateizzazione_Stampa pdr_Revisione.md - Item 7
                        this.isProfilePA = this.bpList[0].recordTypeDeveloperName === "AQP_PA";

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
                console.log("Error: ", error);
                this.noRecordFound = true;
                this.noRecordMessage = this.labels.bpRetrieveError;
                this.showAssociaOtherBp = false;
            })
            .finally(() => {
                this.isLoading = false;
            });
    }

    /*async getContractByBP(businessPartnerId) {
        this.reselectBp = false;
        this.noRecordFound = false;
        console.log("BUSINESS PARTNER ID: ", JSON.stringify(businessPartnerId));
        this.isLoading = true;
        this.showAssociaOtherBp = false;
        try {
            getContractList({ accountId: businessPartnerId })
                .then(async (result) => {
                    console.log("Result GET CONTRACT: ", JSON.stringify(result));
                    if (result?.length > 0) {
                        let tempContractList = [];
                        result.forEach((contract) => {
                            console.log("CONTRATTO: ", JSON.stringify(contract));

                            let tempContract = {
                                id: contract.Id,
                                catTariffa: contract.AQP_Categoria_tariffa__c,
                                caId: contract.AccountId,
                                code: contract.Account.AQP_Conto_Contrattuale__c,
                                numeroContratto: contract.Account.AQP_Numero_Contratto__c,
                                recordTitle: {
                                    label: "Contratto",
                                    value: contract?.AQP_Numero_Contratto__c
                                },
                                recordSubTitle: {
                                    label: "Nome",
                                    value: contract?.Account?.Parent?.Name
                                },
                                recordFields: [
                                    {
                                        label: "CA",
                                        value: contract?.Account?.Name
                                    },
                                    {
                                        label: "Data partenza",
                                        value: contract?.StartDate
                                    }
                                ],
                                showFooter: true,
                                footer: {
                                    label: "Seleziona il Contratto",
                                    value: contract?.Id
                                }
                            };
                            tempContractList.push(tempContract);
                        });

                        this.contractList = tempContractList;
                        console.log("CONTRACTLIST: ", JSON.stringify(this.contractList));
                        if (this.contractList.length === 1) {
                            this.contractInput = tempContractList[0].id;
                            this.contractId = tempContractList[0].id;
                            this.caId = tempContractList[0].caId;
                            this.caCode = tempContractList[0].code;
                            this.numeroContratto = tempContractList[0].numeroContratto;
                            this.showNumCompBonus = !(tempContractList[0].catTariffa === "APD2_C");
                            console.log("catTariffa: " + tempContractList[0].catTariffa);
                            console.log("showNumCompBonus: " + this.showNumCompBonus);
                            this.showInfoContract = true;
                            this.contractValid = await this.contractValidation();
                            console.log("contractValid: " + this.contractValid);
                            // this.ricercaFatture();
                        } else {
                            this.recordList = tempContractList;
                        }
                    } else {
                        this.noRecordFound = true;
                        this.noRecordMessage = this.labels.noContractMessage;
                        this.reselectBp = true;
                    }
                })
                .catch((error) => {
                    this.reselectBp = true;
                    this.noRecordFound = true;
                    this.noRecordMessage = this.labels.contractRetrieveError;
                });
        } catch (error) {
            console.log("Error: ", error.message);
        } finally {
            this.isLoading = false;
        }
    }*/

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
                const tempContractList = [];
                result.forEach((contract) => {
                    // Data Richiesta: rework-segnalazioni-bsn - rework-segnalazioni-bsn.md - Item R2
                    const tempContract = {
                        id: contract.Id,
                        catTariffa: contract.AQP_Categoria_tariffa__c,
                        caId: contract.AccountId,
                        code: contract?.Account?.AQP_Conto_Contrattuale__c,
                        numeroContratto: contract?.Account?.AQP_Numero_Contratto__c,
                        recordTitle: {
                            label: this.labels.recordContratto,
                            value: contract?.AQP_Numero_Contratto__c
                        },
                        recordSubTitle: {
                            label: this.labels.recordNome,
                            value: contract?.Account?.vlocity_cmt__PremisesId__r?.Name
                        },
                        /*recordFields: [
                            { label: this.labels.recordCA, value: contract?.Account?.Name },
                            {
                                label: this.labels.recordStartDate,
                                value: contract?.StartDate
                            }
                        ],*/
                        showFooter: true,
                        footer: {
                            label: this.labels.footerSelectContract,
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
                    this.selectionMode = "contract";
                    //GESTIONE CA
                    this.caId = tempContractList[0].caId;

                    this.caCode = tempContractList[0].code;
                    this.numeroContratto = tempContractList[0].numeroContratto;
                    this.showNumCompBonus = !(tempContractList[0].catTariffa === "APD2_C");
                    this.showInfoContract = true;
                    this.contractValid = await this.validateSelectedContract();
                    console.log("contractValid: " + this.contractValid);
                } else {
                    this.recordList = tempContractList;
                    this.selectionMode = "contract";
                }
            } else {
                this.noRecordFound = true;
                this.noRecordMessage = this.labels.noContractMessage;
                this.reselectBp = true;
                this.selectionMode = "contract";
            }

            return this.contractList;
        } catch (error) {
            this.reselectBp = true;
            this.noRecordFound = true;
            this.noRecordMessage = this.labels.contractRetrieveError;
            throw error;
        }
    }

    async contractValidation() {
        try {
            const res = await validateContractRateizzazione({ contractId: this.contractId });
            return res;
        } catch (e) {
            console.error(e);
            throw e;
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

    formatEuroAmount(amount) {
        if (amount === null || amount === undefined || amount === "") {
            return "";
        }

        return `${amount} ${EURO_SYMBOL}`;
    }

    // Data Richiesta: 20260429 - Richiesta diretta - Importo Residuo negativo non selezionabile
    // Gestisce gli importi in formato SAP con segno meno in coda (es. "33.12-")
    parseSapAmount(amount) {
        if (amount === null || amount === undefined || amount === "") {
            return 0;
        }
        let str = String(amount).trim();
        let negative = false;
        if (str.endsWith("-")) {
            negative = true;
            str = str.slice(0, -1).trim();
        }
        const num = parseFloat(str);
        if (isNaN(num)) {
            return 0;
        }
        return negative ? -num : num;
    }

    normalizePianoRateizzoInvoices(invoices) {
        return (invoices || []).map((invoice) => ({
            ...invoice,
            formattedImportoOriginario: this.formatEuroAmount(invoice?.AQP_Importo_Originario__c),
            formattedImportoRateizzabile: this.formatEuroAmount(invoice?.AQP_Importo_Rateizzabile__c),
            formattedImportoResiduo: this.formatEuroAmount(invoice?.AQP_Importo_Residuo__c)
        }));
    }

    // Data Richiesta: rework-segnalazioni-bsn - rework-segnalazioni-bsn.md - Item R2
    syncSingleSelectionState() {
        const singleBp = (this.bpInput && this.bpList?.find((bp) => bp.id === this.bpInput)) || ((this.bpList?.length || 0) === 1 ? this.bpList[0] : null);
        if (singleBp) {
            this.bpInput = singleBp.id;
            this.bpId = singleBp.id;
            this.bpCode = singleBp.code;
        }

        const singleContract = (this.contractInput && this.contractList?.find((contract) => contract.id === this.contractInput)) || ((this.contractList?.length || 0) === 1 ? this.contractList[0] : null);
        if (singleContract) {
            this.contractInput = singleContract.id;
            this.contractId = singleContract.id;
            this.caId = singleContract.caId || this.caId || this.contractFullList?.find((contract) => contract.Id === singleContract.id)?.AccountId;
            this.caCode = singleContract.code || this.caCode;
            this.numeroContratto = singleContract.numeroContratto || this.numeroContratto;
            this.showNumCompBonus = !(singleContract.catTariffa === "APD2_C");
            this.showInfoContract = true;
            this.selectionMode = "contract";
        }
    }

    // Data Richiesta: rework-segnalazioni-bsn - rework-segnalazioni-bsn.md - Item R2
    async validateSelectedContract() {
        try {
            this.contractValid = await this.contractValidation();
            return this.contractValid;
        } catch (e) {
            console.error("contractValidation failed:", e);
            this.contractValid = null;
            this.showLwrToast(this.labels.toastTitleError, (e && (e.body?.message || e.message)) || this.labels.systemError, "error");
            return null;
        }
    }

    async validateStepOne() {
        // Data Richiesta: rework-segnalazioni-bsn - rework-segnalazioni-bsn.md - Item R2
        // FIX: in scenario 1 BP + 1 contratto riallineo sempre lo stato locale prima delle validazioni,
        // cosi lo step 1 non dipende dalla UI di selezione non renderizzata.
        this.syncSingleSelectionState();

        if (!this.bpInput || !this.contractInput) {
            this.showLwrToast(this.labels.toastTitleWarning, this.labels.selectBpWarning, "warning");
            return false;
        }

        if ((this.contractValid === null || this.contractValid === undefined || this.contractValid === "") && this.contractId) {
            const contractValidationResult = await this.validateSelectedContract();
            if (!contractValidationResult) {
                return false;
            }
        }

        if (this.contractValid != "OK") {
            this.showLwrToast(this.labels.toastTitleWarning, this.contractValid, "warning");
            return false;
        }

        return true;
    }

    validateStepThree() {
        if (this.isStep3Blocked) {
            this.showLwrToast(this.labels.toastTitleWarning, this.step3BlockMessage, "warning");
            return false;
        }
        if (this.createdPianoRateizzo === true) {
            return true;
        } else {
            this.showLwrToast(this.labels.toastTitleWarning, this.labels.selectInvoiceForInstallment, "warning");
            return false;
        }
    }

    validateStepFour() {
        if (this.pianoDiRateizzoObj) {
            return true;
        } else {
            this.showLwrToast(this.labels.toastTitleWarning, this.labels.noPlanAvailable, "warning");
            return false;
        }
    }

    validateStepFifth() {
        let validationThreePassed = true;
        this.showMissingCartaIdentitaDocument = false;

        if (this.uploadedCartaIdentitaDocument.length === 0) {
            this.showMissingCartaIdentitaDocument = true;
            this.showLwrToast(this.labels.toastTitleWarning, this.labels.documentoObbligatorio, "warning");
            validationThreePassed = false;
        }

        return validationThreePassed;
    }

    resetValidations() {
        //Reset Validazioni
        this.template.querySelectorAll("lightning-input, lightning-textarea, lightning-combobox").forEach((inp) => {
            inp.setCustomValidity("");
            inp.reportValidity();
        });
    }

    async getFormDataByStep() {
        let validationPassed = true;
        this.resetValidations();

        if (this.isFirstStep === true) {
            validationPassed = await this.validateStepOne();
        } else if (this.isSecondStep === true) {
            validationPassed = this.validateStepThree();
        } else if (this.isThirdStep === true) {
            validationPassed = this.validateStepFour();
        } else if (this.isFourthStep === true) {
            validationPassed = this.validateStepFifth();
        }
        return validationPassed;
    }

    //------------------DRAFT OPERATION HANDLERS------------------//
    async saveDraft(showToast = true) {
        await this.withLoading(async () => {
            await this.getFormDataByStep();
            const caseJson = this.createCaseJson();

            if (this.draftCaseId === null || this.draftCaseId === undefined) {
                await this.insertDraftCase(caseJson, showToast);
            } else {
                await this.updateDraftCaseApex(caseJson, showToast);
            }
        });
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
            this.showLwrToast(this.labels.toastTitleError, (error && (error.body?.message || error.message)) || this.labels.systemError, "error");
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
        showCentralizedToast(this, ...arguments);
        return;
    }

    async getContactApex() {
        try {
            const contactInfo = await getUserContact();
            if (contactInfo) {
                this.contactId = contactInfo.Id;
                this.emailRicontatto = contactInfo?.Email;
            }
        } catch (error) {
            console.log("ERROR: ", error);
        }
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

    async handleGoHomeAndDeleteDraft() {
        if (this.draftCaseId) {
            try {
                await deleteCaseBozza({ caseId: this.draftCaseId });
            } catch (e) {
                console.error("Error deleting draft on go home:", e);
            }
        }
        this.goToHome();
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

    waitingTimeCallout = 10000;
    async getFatturaSap() {
        let canStartPolling = false;
        await this.withLoading(async () => {
            this.waitGetFatture = true;
            const idCalloutRes = await createAndSaveIdCallout({ recordId: this.draftCaseId });
            const responseReturn = await getFatturaSapPdr({ recordId: this.draftCaseId, selectedCA: this.caId, idCallout: idCalloutRes });

            const parsedResp = JSON.parse(responseReturn);
            if (parsedResp.ESITO === "KO") {
                this.isErrorFattura = true;
                this.errorFattura = parsedResp.ShowMessage;
            } else {
                canStartPolling = true;
            }
        });
        if (canStartPolling) {
            this.toggleProgress();
            setTimeout(() => {
                this.loadFatture();
            }, this.waitingTimeCallout);
        }
    }

    async loadFatture() {
        await this.withLoading(async () => {
            this.noRecordFound = false;
            const fattureRespObj = await getFattureList({
                caseId: this.draftCaseId,
                isPDR: false
            });

            this.fattureObject = fattureRespObj;

            if (fattureRespObj && fattureRespObj?.fatture && fattureRespObj?.fatture?.length > 0) {
                const allFatture = fattureRespObj.fatture;

                // Determine scenario flags
                const rateizzabili = allFatture.filter((f) => this.normalizeTipoPdr(f?.AQP_Tipo_PDR__c) !== "non rateizzabile");
                const hasConAcconto = rateizzabili.some((f) => this.normalizeTipoPdr(f?.AQP_Tipo_PDR__c) === "con acconto");
                const hasSenzaAcconto = rateizzabili.some((f) => {
                    const tipo = this.normalizeTipoPdr(f?.AQP_Tipo_PDR__c);
                    return tipo !== "con acconto";
                });
                const allConAcconto = rateizzabili.length > 0 && rateizzabili.every((f) => this.normalizeTipoPdr(f?.AQP_Tipo_PDR__c) === "con acconto");
                const hasBlockingSapWarning = !!(fattureRespObj?.errorMessage && String(fattureRespObj.errorMessage).trim() !== "");

                // Check raccomandata specifically on Con Acconto fatture
                const conAccontoFatture = allFatture.filter((f) => this.normalizeTipoPdr(f?.AQP_Tipo_PDR__c) === "con acconto");
                const hasRaccomandataConAcconto = conAccontoFatture.some((f) => {
                    const racc = f?.AQP_RaccCost__c;
                    return racc !== null && racc !== undefined && String(racc).trim() !== "";
                });

                this.isMixScenario = hasConAcconto && hasSenzaAcconto;
                this.hasRaccomandata = hasRaccomandataConAcconto;

                // Scheda di Sintesi from server
                this.schedaSintesiFromSrv = fattureRespObj?.schedaSintesi || null;

                // Blocco: SAP blocking errors OR all rateizzabili are "Con Acconto"
                this.isStep3Blocked = hasBlockingSapWarning || allConAcconto;
                this.isStep3HappyFlow = !this.isStep3Blocked;
                this.step3BlockMessage = this.labels.impossibileRateizzare;

                // Determine scenario for routing
                if (this.isStep3Blocked) {
                    this.proceedScenario = null;
                } else if (!hasConAcconto && hasSenzaAcconto) {
                    // AUTO PROCEED: only Senza Acconto
                    this.proceedScenario = "AUTO_PROCEED";
                } else if (hasConAcconto && hasSenzaAcconto && hasRaccomandataConAcconto) {
                    // MANUAL PROCEED: mix with raccomandata on Con Acconto
                    this.proceedScenario = "MANUAL_PROCEED";
                } else if (hasConAcconto && hasSenzaAcconto) {
                    // AUTO PROCEED WARNING: mix without raccomandata on Con Acconto
                    this.proceedScenario = "AUTO_PROCEED_WARNING";
                } else {
                    this.proceedScenario = null;
                }

                var fattTemp = [];

                // Data Richiesta: 20260414 - 20260414_Revisione_Testi_MyAqp_14042026.md - Item 4
                fattureRespObj?.fatture.forEach((fatt) => {
                    const tipoLower = this.normalizeTipoPdr(fatt.AQP_Tipo_PDR__c);
                    if (tipoLower !== "non rateizzabile") {
                        var objtemp = {};
                        objtemp.id = fatt.Id;
                        objtemp.title = this.labels.invoiceNumber + " : " + fatt.AQP_Numero_Fattura__c;
                        objtemp.shortDesc = this.labels.dueDate + " : " + fatt.AQP_Data_Scadenza__c + " - " + this.labels.invoiceType + ": " + fatt.AQP_Tipo_PDR__c;
                        objtemp.longDesc = this.labels.residualAmountToPay + " : " + this.formatEuroAmount(fatt.AQP_Importo_Residuo__c);
                        objtemp.isOpen = false;
                        objtemp.css = "collapsible";
                        // Data Richiesta: 20260427 - Richiesta diretta - Item 4
                        // Data Richiesta: 20260429 - Richiesta diretta - Importo Residuo negativo non selezionabile
                        objtemp._importoResiduo = this.parseSapAmount(fatt.AQP_Importo_Residuo__c);

                        var detailListTemp = [];
                        detailListTemp.push({ key: this.labels.invoiceNumber, value: fatt.AQP_Numero_Fattura__c });
                        detailListTemp.push({ key: this.labels.dueDate, value: fatt.AQP_Data_Scadenza__c });
                        detailListTemp.push({ key: this.labels.amountOriginal, value: this.formatEuroAmount(fatt?.AQP_Importo_Originario__c) });
                        // Data Richiesta: 20260330 - 20260330_UAT_Rateizzazione_Stampa pdr_Revisione.md - Item 4
                        /* RIMOSSO - importo rateizzabile (coincide sempre con importo residuo)
                        detailListTemp.push({ key: this.labels.amountInstallable, value: this.formatEuroAmount(fatt.AQP_Importo_Rateizzabile__c) });
                        */
                        detailListTemp.push({ key: this.labels.amountResidual, value: this.formatEuroAmount(fatt.AQP_Importo_Residuo__c) });
                        objtemp.detailList = detailListTemp;

                        const isConAcconto = tipoLower === "con acconto";
                        // Data Richiesta: 20260427 - Richiesta diretta - Item 2
                        // Data Richiesta: 20260429 - Richiesta diretta - Importo Residuo negativo (formato SAP "33.12-") non selezionabile
                        const isCredito = this.parseSapAmount(fatt.AQP_Importo_Residuo__c) < 0;

                        if (this.isStep3Blocked || isCredito) {
                            // Blocco: all fatture visible but not selectable
                            objtemp.selectedItem = false;
                            objtemp.isOk = true;
                            if (isCredito) {
                                objtemp.warningText = this.labels.fattNoSelez;
                            }
                        } else if (this.isMixScenario) {
                            // MIX: Senza Acconto pre-selected+enabled, Con Acconto disabled with red border
                            if (isConAcconto) {
                                objtemp.selectedItem = false;
                                objtemp.isError = true;
                                objtemp.isDisabledOverride = true;
                                // Aggiungi messaggio informativo visibile senza aprire dettaglio
                                objtemp.warningText = this.labels.fattNoSelez;
                            } else {
                                objtemp.selectedItem = true;
                                objtemp.isOk = false;
                            }
                        } else {
                            // Solo Senza Acconto: all pre-selected and enabled
                            objtemp.selectedItem = true;
                            objtemp.isOk = false;
                        }

                        // Salva flag per ordinamento
                        objtemp._isConAcconto = isConAcconto;
                        fattTemp.push(objtemp);
                    }
                });

                // Ordinamento: prima le fatture rateizzabili (Senza Acconto), poi le non selezionabili (Con Acconto)
                fattTemp.sort((a, b) => (a._isConAcconto === b._isConAcconto ? 0 : a._isConAcconto ? 1 : -1));

                this.recordListFatture = fattTemp;
                // Pre-select only non-disabled items
                this.selectedFatture = fattTemp.filter((f) => f.selectedItem && !f.isOk && !f.isError);
                this.createdPianoRateizzo = false;
                this.noRecordFound = false;

                this.waitGetFatture = false;
                this.isErrorFattura = false;
                this.showRetryPollFatture = false;
            } else {
                this.recordListFatture = [];
                this.isStep3Blocked = false;
                this.isStep3HappyFlow = false;
                this.noRecordFound = true;
                this.selectedFatture = [];
                this.proceedScenario = null;
                this.waitGetFatture = false;
                this.isErrorFattura = true;
                this.errorFattura = this.labels.noInstallableInvoices;
                this.showRetryPollFatture = true;
            }
            this.clearCountdown();
        });
    }

    countdown = 0;
    _timerId;

    toggleProgress() {
        //*Avvio Progress BAR
        this.countdown = this.waitingTimeCallout / 1000;
        this._timerId = setInterval(() => {
            this.countdown -= 1;
            if (this.countdown <= 0) {
                this.clearCountdown();
            }
        }, 1000);
    }

    clearCountdown() {
        if (this._timerId) {
            clearInterval(this._timerId);
            this._timerId = null;
        }
        this.countdown = 0;
    }

    //* PRESO DAL COMPONENTE DA AQP_FATTUREDARATEIZZARE
    showModalPianoRateizzo = false;
    selectedFatture = [];
    isSingleChoice = false;
    async openRateizzazione() {
        if (this.isStep3Blocked) {
            this.showLwrToast(this.labels.toastTitleWarning, this.step3BlockMessage, "warning");
            return;
        }
        if (this.selectedFatture && this.selectedFatture.length > 0) {
            // Show acceptance modal for AUTO PROCEED WARNING and MANUAL PROCEED
            if ((this.proceedScenario === "AUTO_PROCEED_WARNING" || this.proceedScenario === "MANUAL_PROCEED") && !this.presaVisioneConfirmed) {
                this.presaVisioneChecked = false;
                this.showPresaVisioneModal = true;
                return;
            }
            await this.populateModelloPdROptions();
            this.showModalPianoRateizzo = true;
        } else {
            this.showLwrToast(this.labels.toastTitleWarning, this.labels.selectInvoiceForInstallment, "warning");
        }
    }

    selectedModelloPdR;
    selectedTipoPdR;
    maxRateMetadataMap;
    maxRate;
    maxRateInfo;
    numeroRate;
    alertFatturePrioritarieEnabled;
    createdPianoRateizzo = false;

    async getMaxRateMetadata() {
        this.showSpinner = true;
        const pdrConfigurationResponse = await initPdrData({ caseId: this.draftCaseId });

        this.maxRateMetadataMap = {};
        (pdrConfigurationResponse.maxRateModelli || []).forEach((item) => {
            this.maxRateMetadataMap[item.DeveloperName] = {
                maxRate: item.AQP_Numero_Rate__c,
                tipoRate: item.AQP_Tipo_Rate__c,
                calcInt: item.AQP_Cal_Int__c ? "Con Calc. Int." : "Senza Calc. Int."
            };
        });

        const config = pdrConfigurationResponse.pdrConfig;
        this.alertFatturePrioritarieEnabled = config && config.AQP_AlertFatturePrioritarie__c !== undefined ? config.AQP_AlertFatturePrioritarie__c : true;
    }

    handleModelloChange(event) {
        this.selectedModelloPdR = event.detail.value;
        this.selectedTipoPdR = this.modelloToTipoMap[this.selectedModelloPdR] || null;

        if (this.selectedModelloPdR && this.maxRateMetadataMap[this.selectedModelloPdR]) {
            const meta = this.maxRateMetadataMap[this.selectedModelloPdR];
            this.maxRate = meta.maxRate;
            this.maxRateInfo = meta;
            this.numeroRate = this.maxRate;
        } else {
            this.maxRate = 10;
            this.maxRateInfo = null;
            this.numeroRate = null;
        }
    }

    handleNumeroRateChange(event) {
        this.numeroRate = event.detail.value;
    }

    modelloToTipoMap;
    async populateModelloPdROptions() {
        this.modelloPdROptions = [];
        this.modelloToTipoMap = {};
        this.selectedModelloPdR = "";
        this.selectedTipoPdR = null;
        this.maxRateInfo = null;

        //PRENDO DALL'UI LE FATTURE
        const selectedIds = new Set(this.selectedFatture.map((f) => f.id));

        const fattureSelezionateComplete = this.fattureObject?.fatture?.filter((f) => selectedIds.has(f.Id)) || [];

        const uniqueTipi = new Set(fattureSelezionateComplete.map((f) => f.AQP_Tipo_PDR__c));
        let useModelloUnico = false;
        let commonModelli = [];

        // Prendo valorizzazioni del modello in comune se tutti dello stesso tipo
        if (uniqueTipi.size === 1) {
            const allModelliPerRiga = fattureSelezionateComplete.map((f) => {
                const raw = f.AQP_Modello_PDR__c || "";
                return raw
                    .split(",")
                    .map((s) => s.trim())
                    .filter((s) => s);
            });

            commonModelli = allModelliPerRiga[0] || [];
            for (let i = 1; i < allModelliPerRiga.length; i++) {
                const setCorrente = new Set(allModelliPerRiga[i]);
                commonModelli = commonModelli.filter((m) => setCorrente.has(m));
            }
            commonModelli = [...new Set(commonModelli)];

            if (commonModelli.length === 0) {
                useModelloUnico = true;
            }
        } else {
            useModelloUnico = true;
        }

        await this.getMaxRateMetadata();
        if (useModelloUnico) {
            const uniqueModelliUnici = [...new Set(fattureSelezionateComplete.map((f) => f.AQP_Modello_PDR_Unico__c).filter((val) => val != null && val !== ""))];

            this.modelloPdROptions = uniqueModelliUnici.map((val) => ({
                label: this.labels.maxRateLabel.replace("{0}", this.maxRateMetadataMap[val].maxRate).replace("{1}", this.maxRateMetadataMap[val].tipoRate),
                value: val
            }));

            this.modelloToTipoMap = {};
            fattureSelezionateComplete.forEach((f) => {
                const tipo = f.AQP_Tipo_PDR__c;
                const modUnico = f.AQP_Modello_PDR_Unico__c;
                if (modUnico && !this.modelloToTipoMap[modUnico]) {
                    this.modelloToTipoMap[modUnico] = tipo;
                }
            });
        } else {
            this.modelloPdROptions = commonModelli.map((val) => ({
                label: this.labels.maxRateLabel.replace("{0}", this.maxRateMetadataMap[val].maxRate).replace("{1}", this.maxRateMetadataMap[val].tipoRate),
                value: val
            }));

            this.modelloToTipoMap = {};
            fattureSelezionateComplete.forEach((f) => {
                const tipo = f.AQP_Tipo_PDR__c;
                const raw = f.AQP_Modello_PDR__c || "";
                raw.split(",")
                    .map((s) => s.trim())
                    .filter((s) => s)
                    .forEach((mod) => {
                        if (commonModelli.includes(mod) && !this.modelloToTipoMap[mod]) {
                            this.modelloToTipoMap[mod] = tipo;
                        }
                    });
            });
        }

        if (this.modelloPdROptions.length === 0) {
            this.selectedModelloPdR = null;
            this.selectedTipoPdR = null;
            this.handleCloseModal();
            this.showLwrToast(this.labels.toastTitleError, this.labels.noPlanForSelectedInvoices, "error");
        }
    }

    handleCloseModal() {
        this.showModalPianoRateizzo = false;
        this.resetNumeroRate();
    }

    resetNumeroRate() {
        this.numeroRate = null;
    }

    handleProcedi() {
        if (!this.selectedModelloPdR) {
            this.showLwrToast(this.labels.toastTitleWarning, this.labels.selectPdrModelFirst, "warning");
            return;
        }

        if (!this.maxRate || isNaN(this.maxRate) || this.maxRate <= 1) {
            this.showLwrToast(this.labels.toastTitleError, this.labels.invoiceUpdateError, "error");
            return;
        }

        // Req 4: Validate user-entered numero rate (min 2, max = maxRate)
        const numRate = Number(this.numeroRate);
        if (!this.numeroRate || isNaN(numRate) || numRate < 2 || numRate > Number(this.maxRate)) {
            this.showLwrToast(this.labels.toastTitleWarning, this.installmentsRangeMessage, "warning");
            return;
        }

        this.aggiornaFatture();
    }

    async aggiornaFatture() {
        const selectedFattureIdList = [];

        this.selectedFatture.forEach((fatt) => {
            selectedFattureIdList.push(fatt.id);
        });

        try {
            await aggiornaFattureSelezionate({
                fattureIds: selectedFattureIdList,
                modelloPDR: this.selectedModelloPdR,
                numeroRate: this.numeroRate,
                caseId: this.draftCaseId,
                showScSintesi: this.showSchedaSintesi
            });
            this.showLwrToast(this.labels.toastTitleSuccess, this.labels.invoicesUpdated, "success");
            this.showModalPianoRateizzo = false;
            this.createdPianoRateizzo = true;
            this.handleNext();
        } catch (error) {
            this.showLwrToast(this.labels.toastTitleError, this.labels.invoiceUpdateError, "error");
            this.createdPianoRateizzo = false;
        }
    }

    messageGetFatture = this.labels.fetchingInvoices;
    selectPianoTitle = this.labels.selectPlanTitle;
    numeroRateTitle = this.labels.numberInstallments;
    dataPropostaPianoTitle = this.labels.dateProposal;
    // Data Richiesta: 20260427 - Richiesta diretta - Item 4
    totaleRateizzatoTitle = this.labels.totaleRateizzato;
    importoRateizzabileTitle = this.labels.amountInstallable;
    importoOriginarioTitle = this.labels.amountOriginal;
    importoResiduoTitle = this.labels.amountResidual;
    pianoDiRateizzoObj;
    fatturePianoRateizzo = [];
    pianoTitle = this.labels.planProposal;
    fatturaNrTitle = this.labels.invoiceNumber;
    errorMessageNoPiano = this.labels.noPlanAvailable;
    noPianoRata = false;
    async retrievePianoPDR() {
        const pianoRateizzoResp = await getPianoConFatture({ caseId: this.draftCaseId });
        if (pianoRateizzoResp.length > 0) {
            this.pianoDiRateizzoObj = pianoRateizzoResp[0];
            if (pianoRateizzoResp[0].Piano_Rateizzo__r && pianoRateizzoResp[0].Piano_Rateizzo__r.length > 0) {
                this.fatturePianoRateizzo = this.normalizePianoRateizzoInvoices(pianoRateizzoResp[0].Piano_Rateizzo__r);
            }
            this.noPianoRata = false;
        } else {
            this.noPianoRata = true;
        }
    }

    async annullaPianoRateizzo() {
        await this.withLoading(async () => {
            const annulloReturn = await annullaPianoRateizzazione({ caseId: this.draftCaseId });
            console.log("AnnulloReturn: ", annulloReturn);
            if (annulloReturn === true) {
                this.noPianoRata = true;
                this.pianoDiRateizzoObj = null;
                this.fatturePianoRateizzo = null;
                this.createdPianoRateizzo = false;
                //PORTO A STEP PRECEDENTE
                await this.handlePrevious();
                await this.saveCurrentDraft(true);
            } else {
                this.showLwrToast(this.labels.toastTitleError, this.labels.cancelPlanError, "error");
            }
        });
    }

    async saveCurrentDraft(skipValidation = false) {
        await this.withLoading(async () => {
            if (!skipValidation) {
                await this.getFormDataByStep();
            }
            const caseJson = this.createCurrentCaseJson();

            if (this.draftCaseId === null || this.draftCaseId === undefined) {
                await this.insertDraftCase(caseJson);
            } else {
                await this.updateDraftCaseApex(caseJson);
            }
        });
    }

    createCurrentCaseJson() {
        const caseJson = {
            Case: {
                AccountId: this.bpId,
                AQP_Contract__c: this.contractId,
                AQP_BillingAccount__c: this.caId,
                ContactId: this.contactId,
                AQP_Email_Ricontatto__c: this.emailRicontatto,
                AQP_accett_cond_rateizz__c: this.presaVisioneConfirmed || false,
                AQP_PC_Input_Parameters__c: JSON.stringify({
                    Bp: this.bpId,
                    CA: this.caId,
                    Contract: this.contractId,
                    StepCorrente: this.currentStep,
                    dataRecapFinal: this.fieldInputMap,
                    WaitGetFatture: this.waitGetFatture,
                    IsErrorFattura: this.isErrorFattura,
                    ErrorFatturaMessage: this.errorFattura,
                    ShowRetryPollFatture: this.showRetryPollFatture,
                    FattureRateizzate: this.fatturePianoRateizzo,
                    NoPiano: this.noPianoRata,
                    PianoRateizzoObj: this.pianoDiRateizzoObj,
                    PresaVisioneConfirmed: this.presaVisioneConfirmed,
                    IsMixScenario: this.isMixScenario,
                    HasRaccomandata: this.hasRaccomandata,
                    ProceedScenario: this.proceedScenario
                })
            }
        };

        return caseJson;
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
}