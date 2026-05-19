import { LightningElement, api } from "lwc";
import getContractByNumber from "@salesforce/apex/AQP_PC_ProcessiController.getContractVoltura";
import createCaseVoltura from "@salesforce/apex/AQP_PC_ProcessiController.createCaseVoltura";
import createDraftCase from "@salesforce/apex/AQP_PC_ProcessiController.createCaseBozza";
import updateDraftCase from "@salesforce/apex/AQP_PC_ProcessiController.updateCaseBozza";
import getDraftCaseList from "@salesforce/apex/AQP_PC_ProcessiController.getCaseBozza";
import getBozzaInfo from "@salesforce/apex/AQP_PC_ProcessiController.getCaseInfo";
import deleteCaseBozza from "@salesforce/apex/AQP_PC_ProcessiController.deleteDraft";
import deleteFile from "@salesforce/apex/AQP_PC_ProcessiController.deleteUploadedFile";
import handleUpload from "@salesforce/apex/AQP_PC_ProcessiController.restrictFileUpload";
import getCartaIdentitaApex from "@salesforce/apex/AQP_PC_ProcessiController.getDocumentoRiconoscimento";
import getAttachedFilesApex from "@salesforce/apex/AQP_PC_ProcessiController.getAttachedDocumentByChecklist";
import getUserContact from "@salesforce/apex/AQP_PC_ProcessiController.getUserMainContact";
import checkVolturaApex from "@salesforce/apex/AQP_PC_ProcessiController.checkVolturaAvailable";
import getEstrattoConto from "@salesforce/apexContinuation/AQP_SchedaClienteWrapperController.getMashupData";
import deleteUlterioriDettagliApex from "@salesforce/apex/AQP_PC_UlterioriDettagli_Utility.deleteUlterioriDettagli";
import getInfoMorosita from "@salesforce/apex/AQP_warningMorositaClass.getInfoMorosita";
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
import LABEL_DOCUMENTO_IDENTITA from "@salesforce/label/c.AQP_PC_Carta_Identita";
import LABEL_CLICK_HERE_BUTTON from "@salesforce/label/c.AQP_PC_Click_Here";
import LABEL_DOCUMENTO_IDENTITA_CARICATO from "@salesforce/label/c.AQP_PC_Documento_Identita";
import LABEL_DOCUMENTO_OBBLIGATORIO from "@salesforce/label/c.AQP_PC_Documento_Obbligatorio";
import LABEL_DOCUMENTO_CARICATO from "@salesforce/label/c.AQP_PC_Documento_Uploaded";
import LABEL_BP_USCENTE from "@salesforce/label/c.AQP_PC_BP_Uscente";
import LABEL_CA_USCENTE from "@salesforce/label/c.AQP_PC_CA_Uscente";
import LABEL_PROCESS_TITLE from "@salesforce/label/c.AQP_PC_Variazione_Dati_Anagrafici_Title";
import LABEL_UPLOAD_ID_DOC from "@salesforce/label/c.AQP_PC_Label_Upload_Id_Doc";
import LABEL_ALT_DELETE from "@salesforce/label/c.AQP_PC_Alt_Delete";
import LABEL_UPLOAD_FILE_TOO_LARGE from "@salesforce/label/c.AQP_PC_Upload_File_Too_Large";
import LABEL_DOCUMENT_UPLOAD_SUCCESS from "@salesforce/label/c.AQP_PC_Document_Upload_Success";
import LABEL_DOCUMENT_REMOVED_SUCCESS from "@salesforce/label/c.AQP_PC_documentRemovedSuccess";
import LABEL_DOCUMENT_REMOVED_ERROR from "@salesforce/label/c.AQP_PC_documentRemovedError";
import LABEL_VOLTURA_WARNING_TITLE from "@salesforce/label/c.AQP_PC_Voltura_WarningTitle";
import LABEL_RECAP_TAXONOMY from "@salesforce/label/c.AQP_PC_Recap_Tassonomia";
import LABEL_RECAP_CONTRACT from "@salesforce/label/c.AQP_PC_Recap_Contratto";
import LABEL_RECAP_BP from "@salesforce/label/c.AQP_PC_Recap_BP";
import LABEL_CA from "@salesforce/label/c.AQP_PC_CA_Label";
import LABEL_SELECT_ALL_REQUIRED_DOCS from "@salesforce/label/c.AQP_PC_Upload_all_required_documents_validation";
import LABEL_VOLTURA_FORM_TITLE from "@salesforce/label/c.AQP_PC_Voltura_FormTitle";
import LABEL_VOLTURA_PATH_STEP1 from "@salesforce/label/c.AQP_PC_Voltura_Path_Step1";
import LABEL_VOLTURA_PATH_STEP2 from "@salesforce/label/c.AQP_PC_Voltura_Path_Step2";
import LABEL_VOLTURA_PATH_STEP3 from "@salesforce/label/c.AQP_PC_Voltura_Path_Step3";
import LABEL_VOLTURA_PATH_STEP4 from "@salesforce/label/c.AQP_PC_Voltura_Path_Step4";
import LABEL_VOLTURA_PATH_STEP5 from "@salesforce/label/c.AQP_PC_Voltura_Path_Step5";
import LABEL_VOLTURA_PATH_STEP6 from "@salesforce/label/c.AQP_PC_Voltura_Path_Step6";
import LABEL_VOLTURA_PATH_STEP7 from "@salesforce/label/c.AQP_PC_Voltura_Path_Step7";
import LABEL_VOLTURA_STEP_SELECT_CONTRACT from "@salesforce/label/c.AQP_PC_Voltura_Step_SelectContract";
import LABEL_VOLTURA_STEP_EDIT_DATA from "@salesforce/label/c.AQP_PC_Voltura_Step_EditData";
import LABEL_VOLTURA_STEP_MOROSITA from "@salesforce/label/c.AQP_PC_Voltura_Step_Morosita";
import LABEL_VOLTURA_STEP_BP_CA from "@salesforce/label/c.AQP_PC_Voltura_Step_BpCa";
import LABEL_VOLTURA_STEP_ULT_DETT from "@salesforce/label/c.AQP_PC_Voltura_Step_UltDett";
import LABEL_VOLTURA_STEP_UPLOAD_DOCS from "@salesforce/label/c.AQP_PC_Voltura_Step_UploadDocs";
import LABEL_VOLTURA_STEP_RECAP from "@salesforce/label/c.AQP_PC_Voltura_Step_Recap";
import LABEL_VOLTURA_CONTRACT_INPUT_LABEL from "@salesforce/label/c.AQP_PC_Voltura_ContractInputLabel";
import LABEL_VOLTURA_CONTATORE_INACCESSIBILE_LABEL from "@salesforce/label/c.AQP_PC_Voltura_ContatoreInaccessibileLabel";
import LABEL_VOLTURA_CONTATORE_INACCESSIBILE_PLACEHOLDER from "@salesforce/label/c.AQP_PC_Voltura_ContatoreInaccessibilePlaceholder";
import LABEL_VOLTURA_LETTURA_ANNUA_LABEL from "@salesforce/label/c.AQP_PC_Voltura_LetturaAnnuaLabel";
import LABEL_VOLTURA_DATA_LETTURA_LABEL from "@salesforce/label/c.AQP_PC_Voltura_DataLetturaLabel";
import LABEL_VOLTURA_GESTIONE_MOROSITA_LABEL from "@salesforce/label/c.AQP_PC_Voltura_GestioneMorositaLabel";
import LABEL_VOLTURA_GESTIONE_MOROSITA_PLACEHOLDER from "@salesforce/label/c.AQP_PC_Voltura_GestioneMorositaPlaceholder";
import LABEL_VOLTURA_DATA_ACCOLLO_LABEL from "@salesforce/label/c.AQP_PC_Voltura_DataAccolloLabel";
import LABEL_VOLTURA_CONTRACT_SEARCH_BUTTON from "@salesforce/label/c.AQP_PC_SearchContract";
import LABEL_VOLTURA_CONTRACT_SEARCH_AGAIN_BUTTON from "@salesforce/label/c.AQP_PC_Voltura_ContractSearchAgainButton";
import LABEL_VOLTURA_VALIDATE_CONTRACT_REQUIRED from "@salesforce/label/c.AQP_PC_Voltura_Validation_ContractRequired";
import LABEL_VOLTURA_VALIDATE_CONTRATTO_NOT_FOUND from "@salesforce/label/c.AQP_PC_Voltura_Validation_ContractNotFound";
import LABEL_VOLTURA_VALIDATE_CONTATORE_REQUIRED from "@salesforce/label/c.AQP_PC_Voltura_Validation_ContatoreRequired";
import LABEL_VOLTURA_VALIDATE_LETTURA_REQUIRED from "@salesforce/label/c.AQP_PC_Voltura_Validation_LetturaRequired";
import LABEL_VOLTURA_VALIDATE_DATA_REQUIRED from "@salesforce/label/c.AQP_PC_Voltura_Validation_DataRequired";
import LABEL_VOLTURA_VALIDATE_DATA_NOT_FUTURE from "@salesforce/label/c.AQP_PC_Voltura_Validation_DataNotFuture";
import LABEL_VOLTURA_VALIDATE_MATRICOLA_REQUIRED from "@salesforce/label/c.AQP_PC_Voltura_Validation_MatricolaRequired";
import LABEL_VOLTURA_VALIDATE_DATA_ACCOLLO_REQUIRED from "@salesforce/label/c.AQP_PC_Voltura_Validation_DataAccolloRequired";
import LABEL_VOLTURA_VALIDATE_BP_CA_REQUIRED from "@salesforce/label/c.AQP_PC_BP_CA_Created_Validation";
import LABEL_VOLTURA_VALIDATE_IN_PROGRESS_TICKET from "@salesforce/label/c.AQP_PC_Voltura_Validation_InProgressTicket";
import LABEL_VOLTURA_CASE_SUBJECT from "@salesforce/label/c.AQP_PC_Voltura_CaseSubject";
import LABEL_VOLTURA_CASE_DESCRIPTION from "@salesforce/label/c.AQP_PC_Voltura_CaseDescription";
import LABEL_VOLTURA_TAXONOMY_VALUE from "@salesforce/label/c.AQP_PC_Voltura_TaxonomyValue";
import LABEL_VOLTURA_RECAP_CONTRACT_TO_TRANSFER from "@salesforce/label/c.AQP_PC_Voltura_Recap_ContractToTransfer";
import LABEL_VOLTURA_RECAP_BP_ENTRANTE from "@salesforce/label/c.AQP_PC_Voltura_Recap_BpEntrante";
import LABEL_VOLTURA_RECAP_CA_ENTRANTE from "@salesforce/label/c.AQP_PC_Voltura_Recap_CaEntrante";
import LABEL_VOLTURA_RECAP_LETTURA_ANNUA from "@salesforce/label/c.AQP_PC_Voltura_Recap_LetturaAnnua";
import LABEL_VOLTURA_RECAP_DATA_LETTURA from "@salesforce/label/c.AQP_PC_Voltura_Recap_DataLettura";
import LABEL_VOLTURA_RECAP_MOROSITA from "@salesforce/label/c.AQP_PC_Voltura_Recap_Morosita";
import LABEL_METER_SERIAL from "@salesforce/label/c.AQP_PC_AutoLettura_Label_MatricolaContatore";
import LABEL_VOLTURA_MOROSITA_OPTION_TOTALE from "@salesforce/label/c.AQP_PC_Voltura_MorositaOption_Totale";
import LABEL_VOLTURA_MOROSITA_OPTION_PARZIALE from "@salesforce/label/c.AQP_PC_Voltura_MorositaOption_Parziale";
import LABEL_VOLTURA_MOROSITA_OPTION_NO from "@salesforce/label/c.AQP_PC_Voltura_MorositaOption_No";
import LABEL_VOLTURA_MOROSITA_MSG_OK from "@salesforce/label/c.AQP_PC_Voltura_MorositaMsg_Ok";
import LABEL_VOLTURA_MOROSITA_MSG_KO from "@salesforce/label/c.AQP_PC_Voltura_MorositaMsg_Ko";
import LABEL_VOLTURA_MOROSITA_MSG_MOROSO from "@salesforce/label/c.AQP_PC_Voltura_MorositaMsg_Moroso";
import LABEL_VOLTURA_DOC_CODICE_FISCALE from "@salesforce/label/c.AQP_PC_Voltura_Doc_CodiceFiscale";
import LABEL_VOLTURA_DOC_RICHIESTA_VOLTURA from "@salesforce/label/c.AQP_PC_Voltura_Doc_RichiestaVoltura";
import LABEL_VOLTURA_DOC_FOTO_MISURATORE from "@salesforce/label/c.AQP_PC_Voltura_Doc_FotoMisuratore";
import LABEL_VOLTURA_DOC_TITOLO_POSSESSO from "@salesforce/label/c.AQP_PC_Voltura_Doc_TitoloPossesso";
import LABEL_VOLTURA_DOC_DICHIARAZIONE_SOSTITUTIVA from "@salesforce/label/c.AQP_PC_Voltura_Doc_DichiarazioneSostitutiva";
import LABEL_VOLTURA_DOC_VISURA_CATASTALE from "@salesforce/label/c.AQP_PC_Voltura_Doc_VisuraCatastale";
import LABEL_VOLTURA_DOC_ESTRANEITA_DEBITO from "@salesforce/label/c.AQP_PC_Voltura_Doc_EstraneitaDebito";
import LABEL_VOLTURA_DOC_DOCUMENTAZIONE_AGGIUNTIVA from "@salesforce/label/c.AQP_PC_Voltura_Doc_DocumentazioneAggiuntiva";
import LABEL_VOLTURA_DOC_AUA from "@salesforce/label/c.AQP_PC_Single_Environmental_Authorization_AUA";
import LABEL_VOLTURA_DISABILITATA from "@salesforce/label/c.AQP_PC_Voltura_Disabilitata";
import LABEL_HELP_MATRICOLA from "@salesforce/label/c.AQP_PC_HELP_MATRICOLA";
import LABEL_OPTION_YES from "@salesforce/label/c.AQP_PC_Voltura_Option_Yes";
import LABEL_OPTION_NO from "@salesforce/label/c.AQP_PC_Voltura_Option_No";
import LABEL_VOLTURA_DOC_TYPE_MISSING from "@salesforce/label/c.AQP_PC_Voltura_DocTypeMissing";
import LABEL_TORNA_ALLA_HOME from "@salesforce/label/c.AQP_PC_Rateizz_TornaAllaHome";
import LABEL_VOLTURA_ACCOLLO_DEBITORIA from "@salesforce/label/c.AQP_PC_Voltura_Accollo_Debitoria"; // Data Richiesta: 20260409 - 20260409_Revisione Testi MyAQP_09042026.md - Item 26

export default class AQP_PC_Voltura extends NavigationMixin(LightningElement) {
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
        documentoIdentitaMancante: LABEL_DOCUMENTO_IDENTITA_MANCANTE,
        clickHereButton: LABEL_CLICK_HERE_BUTTON,
        documentoIdentitaCaricato: LABEL_DOCUMENTO_IDENTITA_CARICATO,
        documentoObbligatorio: LABEL_DOCUMENTO_OBBLIGATORIO,
        cartaIdentita: LABEL_DOCUMENTO_IDENTITA,
        documentoCaricato: LABEL_DOCUMENTO_CARICATO,
        bpUscente: LABEL_BP_USCENTE,
        caUscente: LABEL_CA_USCENTE,
        uploadIdDoc: LABEL_UPLOAD_ID_DOC,
        deleteAlt: LABEL_ALT_DELETE,
        uploadFileTooLarge: LABEL_UPLOAD_FILE_TOO_LARGE,
        documentUploadSuccess: LABEL_DOCUMENT_UPLOAD_SUCCESS,
        documentRemovedSuccess: LABEL_DOCUMENT_REMOVED_SUCCESS,
        documentRemovedError: LABEL_DOCUMENT_REMOVED_ERROR,
        warning: LABEL_VOLTURA_WARNING_TITLE,
        recapTaxonomy: LABEL_RECAP_TAXONOMY,
        recapContract: LABEL_RECAP_CONTRACT,
        recapBp: LABEL_RECAP_BP,
        recapCa: LABEL_CA,
        requiredDocsValidation: LABEL_SELECT_ALL_REQUIRED_DOCS,
        formTitle: LABEL_VOLTURA_FORM_TITLE,
        pathStepOne: LABEL_VOLTURA_PATH_STEP1,
        pathStepTwo: LABEL_VOLTURA_PATH_STEP2,
        pathStepThree: LABEL_VOLTURA_PATH_STEP3,
        pathStepFour: LABEL_VOLTURA_PATH_STEP4,
        pathStepFive: LABEL_VOLTURA_PATH_STEP5,
        pathStepSix: LABEL_VOLTURA_PATH_STEP6,
        pathStepSeven: LABEL_VOLTURA_PATH_STEP7,
        stepSelectContract: LABEL_VOLTURA_STEP_SELECT_CONTRACT,
        stepEditData: LABEL_VOLTURA_STEP_EDIT_DATA,
        stepMorosita: LABEL_VOLTURA_STEP_MOROSITA,
        stepBpCa: LABEL_VOLTURA_STEP_BP_CA,
        stepUltDett: LABEL_VOLTURA_STEP_ULT_DETT,
        stepUploadDocs: LABEL_VOLTURA_STEP_UPLOAD_DOCS,
        stepRecap: LABEL_VOLTURA_STEP_RECAP,
        contractInputLabel: LABEL_VOLTURA_CONTRACT_INPUT_LABEL,
        contatoreInaccessibileLabel: LABEL_VOLTURA_CONTATORE_INACCESSIBILE_LABEL,
        contatoreInaccessibilePlaceholder: LABEL_VOLTURA_CONTATORE_INACCESSIBILE_PLACEHOLDER,
        letturaAnnuaLabel: LABEL_VOLTURA_LETTURA_ANNUA_LABEL,
        dataLetturaLabel: LABEL_VOLTURA_DATA_LETTURA_LABEL,
        gestioneMorositaLabel: LABEL_VOLTURA_GESTIONE_MOROSITA_LABEL,
        gestioneMorositaPlaceholder: LABEL_VOLTURA_GESTIONE_MOROSITA_PLACEHOLDER,
        dataAccolloLabel: LABEL_VOLTURA_DATA_ACCOLLO_LABEL,
        contractSearchButton: LABEL_VOLTURA_CONTRACT_SEARCH_BUTTON,
        contractSearchAgainButton: LABEL_VOLTURA_CONTRACT_SEARCH_AGAIN_BUTTON,
        validationContractRequired: LABEL_VOLTURA_VALIDATE_CONTRACT_REQUIRED,
        validationContractNotFound: LABEL_VOLTURA_VALIDATE_CONTRATTO_NOT_FOUND,
        validationContatoreRequired: LABEL_VOLTURA_VALIDATE_CONTATORE_REQUIRED,
        validationLetturaRequired: LABEL_VOLTURA_VALIDATE_LETTURA_REQUIRED,
        validationDataRequired: LABEL_VOLTURA_VALIDATE_DATA_REQUIRED,
        validationDataNotFuture: LABEL_VOLTURA_VALIDATE_DATA_NOT_FUTURE,
        validationMatricolaRequired: LABEL_VOLTURA_VALIDATE_MATRICOLA_REQUIRED,
        validationDataAccolloRequired: LABEL_VOLTURA_VALIDATE_DATA_ACCOLLO_REQUIRED,
        validationBpCaRequired: LABEL_VOLTURA_VALIDATE_BP_CA_REQUIRED,
        validationInProgressTicket: LABEL_VOLTURA_VALIDATE_IN_PROGRESS_TICKET,
        caseSubject: LABEL_VOLTURA_CASE_SUBJECT,
        caseDescription: LABEL_VOLTURA_CASE_DESCRIPTION,
        taxonomyValue: LABEL_VOLTURA_TAXONOMY_VALUE,
        recapContractToTransfer: LABEL_VOLTURA_RECAP_CONTRACT_TO_TRANSFER,
        recapBpEntrante: LABEL_VOLTURA_RECAP_BP_ENTRANTE,
        recapCaEntrante: LABEL_VOLTURA_RECAP_CA_ENTRANTE,
        recapLetturaAnnua: LABEL_VOLTURA_RECAP_LETTURA_ANNUA,
        recapDataLettura: LABEL_VOLTURA_RECAP_DATA_LETTURA,
        recapMorosita: LABEL_VOLTURA_RECAP_MOROSITA,
        meterSerialLabel: LABEL_METER_SERIAL,
        morositaOptionTotale: LABEL_VOLTURA_MOROSITA_OPTION_TOTALE,
        morositaOptionParziale: LABEL_VOLTURA_MOROSITA_OPTION_PARZIALE,
        morositaOptionNo: LABEL_VOLTURA_MOROSITA_OPTION_NO,
        morositaMsgOk: LABEL_VOLTURA_MOROSITA_MSG_OK,
        morositaMsgKo: LABEL_VOLTURA_MOROSITA_MSG_KO,
        morositaMsgMoroso: LABEL_VOLTURA_MOROSITA_MSG_MOROSO,
        docCodiceFiscale: LABEL_VOLTURA_DOC_CODICE_FISCALE,
        docRichiestaVoltura: LABEL_VOLTURA_DOC_RICHIESTA_VOLTURA,
        docFotoMisuratore: LABEL_VOLTURA_DOC_FOTO_MISURATORE,
        docTitoloPossesso: LABEL_VOLTURA_DOC_TITOLO_POSSESSO,
        docDichiarazioneSostitutiva: LABEL_VOLTURA_DOC_DICHIARAZIONE_SOSTITUTIVA,
        docVisuraCatastale: LABEL_VOLTURA_DOC_VISURA_CATASTALE,
        docEstraneitaDebito: LABEL_VOLTURA_DOC_ESTRANEITA_DEBITO,
        docDocumentazioneAggiuntiva: LABEL_VOLTURA_DOC_DOCUMENTAZIONE_AGGIUNTIVA,
        docAua: LABEL_VOLTURA_DOC_AUA,
        optionYes: LABEL_OPTION_YES,
        optionNo: LABEL_OPTION_NO,
        docTypeMissing: LABEL_VOLTURA_DOC_TYPE_MISSING,
        volturaBypassMessage: LABEL_VOLTURA_DISABILITATA,
        matricolaContatoreHelpText: LABEL_HELP_MATRICOLA,
        tornaAllaHome: LABEL_TORNA_ALLA_HOME,
        accolloDeb: LABEL_VOLTURA_ACCOLLO_DEBITORIA // Data Richiesta: 20260409 - 20260409_Revisione Testi MyAQP_09042026.md - Item 26
    };

    //TITOLI E LABEL
    formTitle = this.labels.formTitle;
    pathStepOneLabel = this.labels.pathStepOne;
    pathStepTwoLabel = this.labels.pathStepTwo;
    pathStepThreeLabel = this.labels.pathStepThree;
    pathStepFourLabel = this.labels.pathStepFour;
    pathStepFifthLabel = this.labels.pathStepFive;
    pathStepSixLabel = this.labels.pathStepSix;
    pathStepSevenLabel = this.labels.pathStepSeven;

    //GESTIONE SCHERMATE
    compilazioneForm = true;
    ticketResultMessage;
    isTicketSuccess = false;
    isTicketError = false;
    showInfoContract = false;
    showFooterDetail = false;
    cartaIdentitaCaricata = false;
    isLoading = false;
    isVoltura = true;

    //GESTIONE BOZZE
    @api draftCaseId;
    draftCaseNumber;
    draftLastModifiedData;
    draftCaseList = [];
    showModalBozze = false;
    recordList = [];
    contrattoObj = [];
    codiceBp;
    codiceCa;
    bpId;
    contractId;
    caId;
    showContractData = false;
    disableContractButton = false;
    contractButtonLabel = this.labels.contractSearchButton;
    servicePointContratto;
    contactId;

    //INPUT STEP 2
    disabledLettura = false;
    disabledDataLettura = false;
    disabledMatricola = false;
    letturaAnnuaValue;
    dataLetturaValue;
    matricolaContatoreValue;

    //INPUT STEP 3
    gestioneMorositaValue = "TOTALE";
    showDataAccollo = false;
    dataAccolloValue;
    messaggioMorosita;
    configMorosita;
    gestisciAccollo;
    risultatoMorosita;

    //INPUT STEP 4
    datiAnagraficiBP = [];
    draftBP;
    draftCA;

    //CASE ED INPUTS
    tassonomiaRichiesta = "Contrattualistica - Voltura - Servizio";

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
    get isSixStep() {
        return this.currentStep === 6;
    }
    get isSevenStep() {
        return this.currentStep === 7;
    }
    get isLastStep() {
        return this.currentStep === this.lastStep;
    }

    get isCreateCaseStep() {
        return this.isSevenStep;
    }

    get stepTitle() {
        if (this.isFirstStep) return this.labels.stepSelectContract;
        if (this.isSecondStep) return this.labels.stepEditData;
        if (this.isThirdStep) return this.labels.stepMorosita;
        if (this.isFourthStep) return this.labels.stepBpCa;
        if (this.isFifthStep) return this.labels.stepUltDett;
        if (this.isSixStep) return this.labels.stepUploadDocs;
        if (this.isSevenStep) return this.labels.stepRecap;
        return "";
    }

    get optionsContatore() {
        return [
            { label: this.labels.optionYes, value: "SI" },
            { label: this.labels.optionNo, value: "NO" }
        ];
    }

    get optionsMorosita() {
        return [
            { label: this.labels.morositaOptionTotale, value: "TOTALE" },
            {
                label: this.labels.morositaOptionParziale,
                value: "PARZIALE"
            },
            {
                label: this.labels.morositaOptionNo,
                value: "NO"
            }
        ];
    }

    fileUploadConfigs = [
        {
            label: this.labels.docCodiceFiscale,
            name: "codiceFiscale",
            dataId: "codiceFiscaleInput",
            code: "DOC_2_3",
            uploadedList: [],
            showError: false,
            requiredDocument: true
        },
        {
            label: this.labels.docRichiestaVoltura,
            name: "richiestaVoltura",
            dataId: "richiestaVolturaInput",
            code: "DOC_2_6",
            uploadedList: [],
            showError: false,
            requiredDocument: true
        },
        {
            label: this.labels.docFotoMisuratore,
            name: "fotoMisuratore",
            dataId: "fotoMisuratoreInput",
            code: "DOC_3_12",
            uploadedList: [],
            showError: false,
            // Data Richiesta: 20260410 - 20260410_Dettaglio_ISSUE_10042026.md - Item ID70
            requiredDocument: true
        },
        {
            label: this.labels.docTitoloPossesso,
            name: "titoloPossesso",
            dataId: "titoloPossessoInput",
            code: "DOC_2_1",
            uploadedList: [],
            showError: false,
            requiredDocument: false
        },
        {
            label: this.labels.docDichiarazioneSostitutiva,
            name: "dichiarazioneSostitutiva",
            dataId: "dichiarazioneSostitutivaInput",
            code: "DOC_4_5",
            uploadedList: [],
            showError: false,
            requiredDocument: false
        },
        {
            label: this.labels.docVisuraCatastale,
            name: "visuraCatastaleUnita",
            dataId: "visuraCatastaleUnitaInput",
            code: "DOC_4_14",
            uploadedList: [],
            showError: false,
            requiredDocument: false
        },
        {
            label: this.labels.docEstraneitaDebito,
            name: "estraneitaDebito",
            dataId: "estraneitaDebitoInput",
            code: "DOC_2_14",
            uploadedList: [],
            showError: false,
            requiredDocument: false
        },
        {
            label: this.labels.docDocumentazioneAggiuntiva,
            name: "documentazioneAggiuntiva",
            dataId: "documentazioneAggiuntivaInput",
            code: "DOC_2_14", //NON SO IL CODICE QUINDI ALTRO
            uploadedList: [],
            showError: false,
            requiredDocument: false
        },
        {
            label: this.labels.docAua,
            name: "autorizzazioneAUA",
            dataId: "autorizzazioneAUAInput",
            code: "DOC_32_15",
            uploadedList: [],
            showError: false,
            requiredDocument: false
        }
    ];

    // Data Richiesta: 20260402 - 20260402_Dettaglio_ISSUE_02042026.md - Item 23
    get sortedFileUploadConfigs() {
        return [...this.fileUploadConfigs]
            .map((conf) => ({
                ...conf,
                sortPriority: conf.uploadedList?.length ? 0 : conf.requiredDocument ? 1 : 2,
                titleClass: conf.uploadedList?.length ? "slds-text-heading_small document-upload-title_uploaded" : "slds-text-heading_small"
            }))
            .sort((left, right) => {
                if (left.sortPriority !== right.sortPriority) {
                    return left.sortPriority - right.sortPriority;
                }
                return (left.label || "").localeCompare(right.label || "");
            });
    }

    async handleUploadFinished(event) {
        const category = event?.target?.dataset?.category || event?.target?.name;
        if (!category) {
            return;
        }
        await this.handleUpload(category, event);
    }

    async handleUpload(category, event) {
        const conf = this.fileUploadConfigs.find((c) => c.name === category);
        if (!conf) return;

        const files = event.detail?.files || [];
        if (!files.length) return;

        const tipologiaDocumento = conf.code;
        if (!tipologiaDocumento) {
            this.showLwrToast(this.labels.toastTitleError, this.formatLabel(this.labels.docTypeMissing, conf.label), "error");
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
                conf.showError = false;
                this.fileUploadConfigs = [...this.fileUploadConfigs];
                this.showLwrToast(this.labels.toastTitleSuccess, this.labels.documentUploadSuccess, "success");
            }
        });
    }

    async handleDocUpload(cDocumentId, tipologiaDocumento) {
        const upReturn = await handleUpload({
            contentDocumentId: cDocumentId,
            caseId: this.draftCaseId,
            documentType: tipologiaDocumento
        });

        return upReturn;
    }

    handleDownloadDocument(event) {
        const docId = event.currentTarget?.dataset?.documentId;
        const baseUrl = window.location.origin;

        if (docId) {
            const downloadUrl = baseUrl + "/sfc/servlet.shepherd/document/download/" + docId;
            window.open(downloadUrl, "_blank");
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

    async handleDeleteDocument(event) {
        const docId = event.currentTarget?.dataset?.id;
        const category = event.currentTarget?.dataset?.category;
        if (!docId || !category) return;

        const conf = this.fileUploadConfigs.find((c) => c.name === category);
        if (!conf) return;

        await this.withLoading(async () => {
            const ok = await this.deleteDocument(docId);
            if (ok) {
                conf.uploadedList = conf.uploadedList.filter((f) => f.documentId !== docId);
                conf.isDisabled = false;
                this.fileUploadConfigs = [...this.fileUploadConfigs];
            }
        });
    }

    contatoreInaccessibileValue = "NO";

    // Data Richiesta: 20260402 - 20260402_Dettaglio_ISSUE_02042026.md - Item 28
    get isNextDisabled() {
        if (this.isFirstStep) {
            return !this.contrattoObj || this.contrattoObj.length === 0;
        }

        if (this.isFourthStep) {
            return !this.draftBP || !this.draftCA;
        }

        return false;
    }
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

    showPhoneOtpSection = false;

    handleInformativaAperturaCaseChange(event) {
        this.informativaAperturaCaseChecked = event.detail.checked;
    }

    currentUserId = USER_ID;
    confermaInput;
    fieldInputMap = [];
    uploadedPhotoDocument = [];
    uploadedCartaIdentitaDocument = [];

    scrollTopOfThePage() {
        window.scrollTo({ top: 0, behavior: "smooth" });
    }

    //--------------------UI METHODS E WIZARD NAVIGATION---------------------------
    async handleNext() {
        this.scrollTopOfThePage();
        var valid = await this.getFormDataByStep();
        if (valid === true) {
            // SALVO BOZZA AD OGNI AVANTI
            if (this.isSevenStep === false) {
                await this.withLoading(async () => {
                    //GESTISCO LA CARTA IDENTITA
                    if (this.cartaIdentitaCaricata === false) {
                        await this.handleCartaIdentita();
                    }
                    //CHECK ELEGIB BLOCCANTE PROCESSO - SE NON PASSATO NON SALVO NEANCHE RICHIESTA BOZZA
                    if (this.isFirstStep === true) {
                        const isVolturaAvailable = await this.checkVoltura();
                        console.log("Ritorno Elegibilita: ", isVolturaAvailable);
                        if (!isVolturaAvailable) {
                            this.compilazioneForm = false;
                            this.isTicketError = true;
                            this.ticketResultMessage = this.labels.validationInProgressTicket;
                            return;
                        }
                        this.handleResetContract(); 
                    } else if (this.isSecondStep === true) {
                        this.isPreviousDisabled = false;
                        //CHECK MOROSITA
                        let esitoCheckMorosita = await this.checkMorosita();

                        if (esitoCheckMorosita === "OK") {
                            await this.saveDraft();
                            //this.currentStep = 4;
                            this.risultatoMorosita = "NO";
                            //return;
                        } else if (esitoCheckMorosita === "MOROSO") {
                            this.gestisciAccollo = true;
                            this.risultatoMorosita = "SI";
                        } else if (esitoCheckMorosita === "KO") {
                            this.gestisciAccollo = false;
                            this.risultatoMorosita = "KO";
                        }
                    } else if (this.isSixStep === true) {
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

    //--------------------CONNECTED CALLBACK--------------------------
    async connectedCallback() {
        await this.withLoading(async () => {
            await this.getCaseBozza();
            await this.getCartaIdentitaUtente();
            await this.getContactApex();
        });
    }

    isVolturaBypass = false;
    async getContactApex() {
        try {
            const contactInfo = await getUserContact();
            if (contactInfo) {
                this.contactId = contactInfo.Id;
                this.userContactEmail = contactInfo.Email;
                this.userContactPhone = contactInfo.Phone;

                //CHECK TIPOLOGIA UTENTE
                if (contactInfo.AQP_Key_WEB__c.indexOf("AQP_Persona_Fisica_WEB") >= 0) {
                    this.userType = "PRIVATO";
                } else if (contactInfo.AQP_Key_WEB__c.indexOf("AQP_Impresa_WEB") >= 0) {
                    this.userType = "IMPRESA";
                } else if (contactInfo.AQP_Key_WEB__c.indexOf("AQP_PA_WEB") >= 0) {
                    this.userType = "PA";
                } else {
                    this.userType = "CONDOMINIO";
                }

                //BYPASS VOLTURA PER IMPRESA E PA
                if (this.userType === "IMPRESA" || this.userType === "PA") {
                    this.isVolturaBypass = true;
                    this.currentStep = 0;
                }
            }
        } catch (error) {
            console.log("ERROR: ", error);
        }
    }

    //-------------------METODI APEX (RIFATTI)-----------------------------------
    async createCaseApex(caseJson) {
        try {
            await this.withLoading(async () => {
                try {
                    const result = await createCaseVoltura({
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
                    this.isTicketError = false;

                    return result;
                } catch (error) {
                    this.isTicketSuccess = false;
                    this.isTicketError = true;
                    this.ticketResultMessage = this.labels.ticketCreateError;
                    this.compilazioneForm = false;
                    this.currentStep = 4;
                    throw error;
                }
            });
        } catch (error) {
            this.isTicketSuccess = false;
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

                const descriptionInfo = (item.Account != undefined ? item.Account?.Name : "") + "  " + this.labels.recapContract + ": " + (item.AQP_Contract__r != undefined ? item.AQP_Contract__r.AQP_Numero_Contratto__c : "");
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

            console.log("CASE Parameter: ", JSON.stringify(result.AQP_PC_Input_Parameters__c));
            this.draftCaseNumber = result.CaseNumber;
            this.draftLastModifiedData = result.LastModifiedDate;

            if (result.AQP_PC_Input_Parameters__c) {
                let draftSavedData = JSON.parse(result?.AQP_PC_Input_Parameters__c);

                if (draftSavedData) {
                    this.bpId = draftSavedData.Bp;
                    this.codiceBp = draftSavedData.CodiceBP;
                    this.caId = draftSavedData.CA;
                    this.codiceCa = draftSavedData.CodiceCA;
                    this.contractInput = draftSavedData.Contract;
                    this.contractId = draftSavedData.Contract;
                    this.contrattoValue = draftSavedData.ContractNumber;
                    this.contrattoObj = draftSavedData.ContrattoObj;
                    this.showContractData = draftSavedData.MostraDatiContratto;
                    this.disableContractButton = draftSavedData.BottoneContrattoDisattivo;
                    // Data Richiesta: 20260402 - 20260402_Dettaglio_ISSUE_02042026.md - Item 27
                    this.contatoreInaccessibileValue = "NO";
                    this.disabledLettura = false;
                    this.disabledDataLettura = false;
                    this.disabledMatricola = false;
                    this.letturaAnnuaValue = draftSavedData.LetturaAnnua;
                    this.dataLetturaValue = draftSavedData.DataLettura;
                    this.matricolaContatoreValue = draftSavedData.MatricolaContatore;
                    this.risultatoMorosita = draftSavedData.EsitoMorosita;
                    this.gestisciAccollo = draftSavedData.GestisciAccollo;
                    this.gestioneMorositaValue = draftSavedData.AccolloDebitoria;
                    this.messaggioMorosita = draftSavedData.MessaggioMorosita;
                    this.dataAccolloValue = draftSavedData.DataAccollo;
                    this.showDataAccollo = draftSavedData.MostraMorosita;
                    this.draftBP = draftSavedData.BpEntrante;
                    this.draftCA = draftSavedData.CaEntrante;
                    this.ulterioriDettagliObject = draftSavedData.UlterioriDettagli;
                    this.currentStep = this.checkIsNullField(draftSavedData?.StepCorrente) ? 1 : draftSavedData.StepCorrente;
                    this.fieldInputMap = draftSavedData.dataRecapFinal;

                    if (!this.checkIsNullField(draftSavedData.documentiRichiesti)) {
                        this.fileUploadConfigs = this.rebuildFileUploadConfigs(draftSavedData.documentiRichiesti);
                    }
                    //this.fileUploadConfigs = this.checkIsNullField(draftSavedData.documentiRichiesti) ? this.fileUploadConfigs : draftSavedData.documentiRichiesti;

                    //SETTO OBBLIGATORIETA' DOCUMENTI
                    this.handleMandatoryDynamicDocuments();
                }
            }

            return result;
        } catch (error) {
            console.log("getDraftInfo error: ", error);
            throw error;
        }
    }

    rebuildFileUploadConfigs(configs) {
        return (configs || []).map((c) => ({
            ...c,
            uploadHandler: this.handleUpload.bind(this, c.name)
        }));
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
    async createTicket() {
        const caseJson = this.createCaseJson();
        await this.createCaseApex(caseJson);
    }

    popolateDataRecap() {
        const recapData = [
            {
                sectionName: { label: this.labels.dateRecapInfo },
                sectionFields: [
                    { label: this.labels.recapTaxonomy, value: this.tassonomiaRichiesta },
                    {
                        label: this.labels.recapContractToTransfer,
                        value: this.contrattoObj?.AQP_Numero_Contratto__c
                    },
                    { label: this.labels.recapBpEntrante, value: this.draftBP.Name },
                    // Data Richiesta: 20260409 - 20260409_Revisione Testi MyAQP_09042026.md - Item 26 - hidden recapCaEntrante
                    // { label: this.labels.recapCaEntrante, value: this.draftCA.Name },
                    { label: this.labels.bpUscente, value: this.codiceBp },
                    // Data Richiesta: 20260409 - 20260409_Revisione Testi MyAQP_09042026.md - Item 26 - hidden caUscente
                    // { label: this.labels.caUscente, value: this.codiceCa },
                    { label: this.labels.recapLetturaAnnua, value: this.letturaAnnuaValue },
                    { label: this.labels.recapDataLettura, value: this.dataLetturaValue },
                    {
                        label: this.labels.meterSerialLabel,
                        value: this.matricolaContatoreValue
                    },
                    { label: this.labels.recapMorosita, value: this.risultatoMorosita },
                    { label: this.labels.accolloDeb, value: this.gestioneMorositaValue } // Data Richiesta: 20260409 - 20260409_Revisione Testi MyAQP_09042026.md - Item 26
                ]
            }
        ];
        return recapData;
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

    formatLabel(message, ...args) {
        return args.reduce((acc, val, idx) => acc.replace(`{${idx}}`, val), message);
    }

    checkIsNullField(fieldValue) {
        return fieldValue === null || fieldValue === undefined || fieldValue === "";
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

    resetValidations() {
        this.template.querySelectorAll("lightning-input, lightning-textarea, lightning-combobox").forEach((inp) => {
            inp.setCustomValidity("");
            inp.reportValidity();
        });
    }

    validateStepOne() {
        if (!this.contrattoObj || this.contrattoObj.length === 0) {
            this.showLwrToast(this.labels.toastTitleWarning, this.labels.validationContractRequired, "warning");
            return false;
        }
        return true;
    }

    validateStepTwo() {
        let validationTwoPassed = true;
        this.resetValidations();

        // Data Richiesta: 20260402 - 20260402_Dettaglio_ISSUE_02042026.md - Item 27
        this.contatoreInaccessibileValue = "NO";

        const letturaInputCmp = this.template.querySelector("[data-id='letturaInput']");
        if (letturaInputCmp) {
            this.letturaAnnuaValue = letturaInputCmp?.value;
            if (this.checkIsNullField(this.letturaAnnuaValue)) {
                letturaInputCmp?.setCustomValidity(this.labels.validationLetturaRequired);
                letturaInputCmp?.reportValidity();
                validationTwoPassed = false;
            }
        }

        const dataLetturaInputCmp = this.template.querySelector("[data-id='dataLetturaInput']");
        const dataOggi = new Date();
        if (dataLetturaInputCmp) {
            this.dataLetturaValue = dataLetturaInputCmp?.value;
            if (this.checkIsNullField(this.dataLetturaValue)) {
                dataLetturaInputCmp?.setCustomValidity(this.labels.validationDataRequired);
                dataLetturaInputCmp?.reportValidity();
                validationTwoPassed = false;
            } else {
                const dataLettura = new Date(this.dataLetturaValue);
                if (dataLettura > dataOggi) {
                    dataLetturaInputCmp?.setCustomValidity(this.labels.validationDataNotFuture);
                    dataLetturaInputCmp?.reportValidity();
                    validationTwoPassed = false;
                }
            }
        }

        const matricolaInputCmp = this.template.querySelector("[data-id='matricolaContatoreInput']");
        if (matricolaInputCmp) {
            this.matricolaContatoreValue = matricolaInputCmp?.value;
            if (this.checkIsNullField(this.matricolaContatoreValue)) {
                matricolaInputCmp?.setCustomValidity(this.labels.validationMatricolaRequired);
                matricolaInputCmp?.reportValidity();
                validationTwoPassed = false;
            }
        }

        return validationTwoPassed;
    }

    validateStepThree() {
        let validateStepThree = true;
        this.resetValidations();
        if (this.showDataAccollo && this.gestioneMorositaValue === "PARZIALE") {
            const dataAccolloCmp = this.template.querySelector("[data-id='dataAccolloInput']");
            if (dataAccolloCmp) {
                this.dataAccolloValue = dataAccolloCmp?.value;
                if (this.checkIsNullField(this.dataAccolloValue)) {
                    dataAccolloCmp?.setCustomValidity(this.labels.validationDataAccolloRequired);
                    dataAccolloCmp?.reportValidity();
                    validateStepThree = false;
                } else {
                    const dataAccollo = new Date(this.dataAccolloValue);
                    const today = new Date();
                    //if (dataAccollo <= today) {
                    //RM FIX DATA ACCOLLO VALIDAZIONE
                    /*if (dataAccollo > today) {
                        dataAccolloCmp?.setCustomValidity("La data di accollo non può superiore ad oggi");
                        dataAccolloCmp?.reportValidity();
                        validateStepThree = false;
                    }*/
                }
            }
        }
        return validateStepThree;
    }

    validateStepFour() {
        if (!this.draftBP || !this.draftCA) {
            this.showLwrToast(this.labels.toastTitleWarning, this.labels.validationBpCaRequired, "warning");
            return false;
        }
        return true;
    }

    async validateStepFive() {
        const ultDettComponent = this.template.querySelector("c-a-q-p_-p-c_-voltura_-ult-dett");
        var isValid = await ultDettComponent.validateUltDett();

        if (ultDettComponent) {
            const { ultDett, autorizzazioneAuaObbligatoria } = ultDettComponent.getDataForVoltura();
            console.log("UltComponent: ", JSON.stringify(ultDett));
            console.log("UltComponent RECORD: ", JSON.stringify(autorizzazioneAuaObbligatoria));
            let ultObj = {
                AQP_Case__c: ultDett?.AQP_Case__c,
                AQP_Moduli_Impegnativi_Contr_Nr__c: ultDett?.AQP_Moduli_Impegnativi_Contr_Nr__c,
                AQP_Tipo_di_scarico__c: ultDett?.AQP_Tipo_di_scarico__c,
                AutorizzazioneAmbientaleObbligatoria: autorizzazioneAuaObbligatoria
            };
            this.ulterioriDettagliObject = ultObj;
        }

        this.handleMandatoryDynamicDocuments();
        return isValid;
    }

    ulterioriDettagliObject;
    //DOCUMENTI OBBLIGATORI
    docRequired = ["codiceFiscale", "richiestaVoltura"];

    handleMandatoryDynamicDocuments() {
        //DOCUMENTI OBBLIGATORI

        if (!this.checkIsNullField(this.ulterioriDettagliObject)) {
            //VISURA CATASTALE OBB
            if (!this.checkIsNullField(this.ulterioriDettagliObject.AQP_Moduli_Impegnativi_Contr_Nr__c) && parseInt(this.ulterioriDettagliObject.AQP_Moduli_Impegnativi_Contr_Nr__c) > 1) {
                this.docRequired.push("visuraCatastaleUnita");
            }

            //AUTORIZZAZIONE AUA
            console.log(this.ulterioriDettagliObject.AutorizzazioneAmbientaleObbligatoria);
            if (this.ulterioriDettagliObject.AutorizzazioneAmbientaleObbligatoria) {
                this.docRequired.push("autorizzazioneAUA");
            }
        }

        //ESTRANEO AL DEBITO
        if (this.risultatoMorosita === "SI" && this.gestioneMorositaValue === "NO") {
            this.docRequired.push("estraneitaDebito");
        }

        //SETTO OBBLIGATORIETA A VIDEO
        this.fileUploadConfigs.forEach((c) => {
            if (this.docRequired.includes(c.name) && c.requiredDocument === false) {
                c.requiredDocument = true;
            }
        });
    }

    async validateStepSix() {
        //DOCUMENTI
        let validatedStepSix = true;

        this.fileUploadConfigs.forEach((c) => {
            if (this.docRequired.includes(c.name) && c.uploadedList?.length === 0) {
                c.showError = true;
                validatedStepSix = false;
            } else if (this.docRequired.includes(c.name) && c.uploadedList?.length !== 0) {
                c.showError = false;
            }
        });
        this.fileUploadConfigs = [...this.fileUploadConfigs];

        //CHECK CARTA IDENTITA
        if (this.checkIsNullField(this.uploadedCartaIdentitaDocument) || this.uploadedCartaIdentitaDocument.length === 0) {
            validatedStepSix = false;
        }

        if (!validatedStepSix) {
            this.showLwrToast(this.labels.toastTitleError, this.labels.requiredDocsValidation, "error");
        }

        return validatedStepSix;
    }

    async getFormDataByStep() {
        let validationPassed = true;

        if (this.isFirstStep === true) {
            validationPassed = this.validateStepOne();
        } else if (this.isSecondStep === true) {
            validationPassed = this.validateStepTwo();
        } else if (this.isThirdStep === true) {
            validationPassed = this.validateStepThree();
        } else if (this.isFourthStep === true) {
            validationPassed = this.validateStepFour();
        } else if (this.isFifthStep === true) {
            validationPassed = await this.validateStepFive();
        } else if (this.isSixStep === true) {
            validationPassed = this.validateStepSix();
        }

        return validationPassed;
    }

    //------------------DRAFT OPERATION HANDLERS------------------//

    createCaseJson() {
        const caseJson = {
            Case: {
                //Subject: this.labels.caseSubject,
                //Description: this.labels.caseDescription,
                Subject: "Richiesta di voltura",
                Origin: getCaseOrigin(),
                Description: "Richiesta di voltura",
                AccountId: this.draftBP?.Id,
                AQP_Contract__c: this.contractId,
                ContactId: this.contactId,
                AQP_BillingAccount__c: this.draftCA?.Id,
                AQP_Service_Point__c: this.servicePointContratto,
                AQP_Lettura_Contatore__c: this.letturaAnnuaValue,
                AQP_Data_Ultima_Lettura_Contatore__c: this.dataLetturaValue,
                AQP_Data_Lettura_Volt__c: this.dataLetturaValue,
                AQP_Lettura_Volt__c: this.letturaAnnuaValue,
                AQP_Matricola_Contatore_Volt__c: this.matricolaContatoreValue,
                AQP_BP_Uscente__c: this.bpId,
                AQP_CA_Uscente__c: this.caId,
                AQP_Customer_account_entrante__c: this.draftCA?.Id,
                AQP_Email_Ricontatto__c: this.userContactEmail,
                AQP_Numero_Ricontatto__c: this.userContactPhone,
                //AQP_Moroso__c: this.risultatoMorosita === "NO " || this.risultatoMorosita === "KO" ? "NO" : "SI",
                AQP_Moroso__c: this.risultatoMorosita === "KO" ? null : this.risultatoMorosita,
                AQP_AccolloDebitoria__c: this.risultatoMorosita === "SI" ? this.gestioneMorositaValue : null,
                AQP_DataAccolloDebitoria__c: this.dataAccolloValue,
                AQP_PC_Input_Parameters__c: JSON.stringify({
                    Bp: this.bpId,
                    CodiceBP: this.codiceBp,
                    CA: this.caId,
                    CodiceCA: this.codiceCa,
                    Contract: this.contractId,
                    ContractNumber: this.contrattoValue,
                    ServicePoint: this.servicePointContratto,
                    ContrattoObj: this.contrattoObj,
                    MostraDatiContratto: this.showContractData,
                    BottoneContrattoDisattivo: this.disableContractButton,
                    MessaggioMorosita: this.messaggioMorosita,
                    LetturaAnnua: this.letturaAnnuaValue,
                    DataLettura: this.dataLetturaValue,
                    MatricolaContatore: this.matricolaContatoreValue,
                    EsitoMorosita: this.risultatoMorosita,
                    MostraMorosita: this.showDataAccollo,
                    GestisciAccollo: this.gestisciAccollo,
                    AccolloDebitoria: this.gestioneMorositaValue,
                    DataAccollo: this.dataAccolloValue,
                    BpEntrante: this.draftBP,
                    CaEntrante: this.draftCA,
                    StepCorrente: this.currentStep + 1,
                    UlterioriDettagli: this.ulterioriDettagliObject,
                    dataRecapFinal: this.fieldInputMap,
                    documentiRichiesti: this.fileUploadConfigs
                })
            }
        };

        return caseJson;
    }

    async saveDraft() {
        await this.withLoading(async () => {
            await this.getFormDataByStep();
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

        if (!attachmentList) {
            await this.syncDraftCartaIdentita(draftIdentityDocument);
            return;
        }

        const codeToConf = {};
        this.fileUploadConfigs.forEach((c) => {
            if (c.code) codeToConf[c.code] = c;
        });

        Object.entries(attachmentList).forEach(([code, docLinkObject]) => {
            const conf = codeToConf[code];
            if (!conf || !docLinkObject) return;
            conf.uploadedList = [
                {
                    documentId: docLinkObject.ContentDocumentId,
                    name: docLinkObject?.ContentDocument?.Title !== null ? docLinkObject?.ContentDocument?.Title : conf.label
                }
            ];
            conf.isDisabled = true;
        });

        this.fileUploadConfigs = [...this.fileUploadConfigs];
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

    async getCartaIdentitaUtente() {
        try {
            const documentLink = await getCartaIdentitaApex();
            console.log("Document: ", JSON.stringify(documentLink));
            if (!this.checkIsNullField(documentLink)) {
                const documentObj = [
                    {
                        name: documentLink?.ContentDocument?.Title,
                        documentId: documentLink?.ContentDocumentId
                    }
                ];
                this.uploadedCartaIdentitaDocument = documentObj;
                return true;
            }
            return false;
        } catch (error) {
            return false;
        }
    }

    async handleCartaIdentita() {
        if (this.uploadedCartaIdentitaDocument.length > 0) {
            const docCartaId = this.uploadedCartaIdentitaDocument[0].documentId;
            try {
                await handleUpload({
                    contentDocumentId: docCartaId,
                    caseId: this.draftCaseId,
                    documentType: "DOC_1_3"
                });
                this.cartaIdentitaCaricata = true;
            } catch (error) {
                this.cartaIdentitaCaricata = false;
            }
        }
    }

    //************************METODI PROCESSO*************************** */

    async searchContract() {
        try {
            const resultContract = await getContractByNumber({
                contractNumber: this.contrattoValue
            });

            console.log("Return : ", JSON.stringify(resultContract));
            return resultContract;
        } catch (error) {
            console.log(error);
        }
    }

    async handleGetContract() {
        this.showContractData = false;

        if (this.disableContractButton) {
            this.resetContractSelection();
        } else {
            const contrattoInputCmp = this.template.querySelector("[data-id='contrattoInput']");
            if (contrattoInputCmp) {
                this.contrattoValue = contrattoInputCmp?.value;
                if (this.checkIsNullField(this.contrattoValue)) {
                    this.showLwrToast(this.labels.warning, this.labels.validationContractRequired, "warning");
                    return;
                }
            }

            if (this.contrattoValue) {
                await this.withLoading(async () => {
                    const resultContract = await this.searchContract();
                    console.log("resultContract", JSON.stringify(resultContract));
                    if (resultContract) {
                        this.contrattoObj = resultContract;
                        this.codiceBp = resultContract?.AQP_CustomerAccount__r?.AQP_Business_Partner__c;
                        this.codiceCa = resultContract.Account.AQP_Conto_Contrattuale__c;

                        this.bpId = resultContract?.Account?.ParentId;
                        this.contractId = resultContract.Id;
                        this.caId = resultContract?.AccountId;
                        this.servicePointContratto = resultContract?.AQP_Asset__r?.vlocity_cmt__ServicePointId__c;
                        this.showContractData = true;
                        this.contractButtonLabel = this.labels.contractSearchAgainButton;
                    } else {
                        this.showLwrToast(this.labels.warning, this.labels.validationContractNotFound, "warning");
                        return;
                    }
                });
            }
        }

        this.disableContractButton = !this.disableContractButton;
    }

    async handleResetContract() {
        if (!this.disableContractButton) {
            return;
        }
        this.letturaAnnuaValue = null;
        this.dataLetturaValue = null;
        this.matricolaContatoreValue = null;
        this.ulterioriDettagliObject = null;
        if (this.draftCaseId) {
            try {
                await deleteUlterioriDettagliApex({ caseId: this.draftCaseId });
            } catch (error) {
                console.error("deleteUlterioriDettagli error:", error);
            }
        }
    }

    resetContractSelection() {
        this.contrattoValue = null;
        this.contrattoObj = [];
        this.codiceBp = null;
        this.codiceCa = null;
        this.bpId = null;
        this.contractId = null;
        this.caId = null;
        this.servicePointContratto = null;
        this.showContractData = false;
        this.contractButtonLabel = this.labels.contractSearchButton;        
    }

    async checkVoltura() {
        const isVolturaAvailable = checkVolturaApex({
            contractNumber: this.contrattoValue
        });

        return isVolturaAvailable;
    }

    handleChangeMorosita(event) {
        this.gestioneMorositaValue = event.detail.value;

        if (this.gestioneMorositaValue === "PARZIALE") {
            this.showDataAccollo = true;
        } else {
            this.showDataAccollo = false;
        }
    }

    async checkMorosita() {
        try {
            const infoMorositaConfig = await this.getInfoMorositaApex();

            if (infoMorositaConfig) {
                const returnMorosita = await getEstrattoConto({
                    scheda: "Estratto Conto",
                    recordId: this.draftCaseId,
                    selectedCA: this.caId,
                    onlyBP: false
                });

                if (returnMorosita) {
                    var parsedReturn = JSON.parse(returnMorosita);

                    //NON MOROSO
                    /* if (response.dati.length == 0) {
                        this.messaggioMorosita = this.labels.morositaMsgOk;
                        return "OK";
                    } */

                    if (parsedReturn.esitoSF == "KO") {
                        this.messaggioMorosita = this.labels.morositaMsgKo;
                        return "KO";
                    }

                    var result = parsedReturn.dati;
                    var sum = 0;

                    //MODIFICA NUOVA VOLTURA
                    if (result.length === 0) {
                        this.messaggioMorosita = this.labels.morositaMsgOk;
                        return "OK";
                    }

                    for (var fattura of result) {
                        try {
                            sum = sum + parseInt(fattura.ZBETRH);
                        } catch (e) {
                            console.log("Error with " + JSON.stringify(fattura));
                        }
                    }
                    if (sum > infoMorositaConfig.AQP_Limite_importo_morosita__c) {
                        //MOROSO
                        this.messaggioMorosita = this.labels.morositaMsgMoroso;
                        return "MOROSO";
                    } else {
                        this.messaggioMorosita = this.labels.morositaMsgOk;
                        return "OK";
                    }
                }
            }
        } catch (error) {
            this.messaggioMorosita = this.labels.morositaMsgKo;
        }
    }

    async getInfoMorositaApex() {
        try {
            const result = await getInfoMorosita({
                recordId: this.draftCaseId
            });

            if (result) {
                return result.configMorosita;
            }

            return;
        } catch (error) {
            return null;
        }
    }

    async handleWizardResult(event) {
        console.log("EVENT DETAIL ", JSON.stringify(event.detail));
        try {
            if (event.detail != null && event.detail != undefined) {
                const accountMap = event.detail;
                console.log("MAPPA: ", JSON.stringify(accountMap));
                if (accountMap) {
                    this.draftBP = accountMap.BP;
                    this.draftCA = accountMap.CA;
                    if (this.draftCaseId) {
                        const draftCaseInfo = await getBozzaInfo({
                            fieldList: ["ContactId"],
                            caseId: this.draftCaseId
                        });
                        const caseJson = this.createCaseJson();
                        caseJson.Case.ContactId = draftCaseInfo?.ContactId || this.contactId;
                        await updateDraftCase({
                            allFieldJson: JSON.stringify(caseJson),
                            caseId: this.draftCaseId
                        });
                    }
                }
            }
        } catch (error) {
            console.log("ERRORE: ", JSON.stringify(error));
        }
    }
}