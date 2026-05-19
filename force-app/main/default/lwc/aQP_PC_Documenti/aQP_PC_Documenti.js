import { LightningElement, track, api } from "lwc";
//import getUserContactData from "@salesforce/apex/AQP_MyProfileController.getUserContactData";
import getDocumentContactData from "@salesforce/apex/AQP_MyProfileController.getDocumentContactData";
import updateDocumentData from "@salesforce/apex/AQP_MyProfileController.updateDocumentData";
import getTipoDocPicklistValues from "@salesforce/apex/AQP_MyProfileController.getTipoDocPicklistValues";
import basePath from "@salesforce/community/basePath";
import { showLwrToast as showCentralizedToast } from "c/aQP_lwrToastService";
//import { loadStyle } from 'lightning/platformResourceLoader';
//import SHARED_STYLES from '@salesforce/resourceUrl/AQP_PC_Style';

import LABEL_MAX_FILE_EXCEEDED from "@salesforce/label/c.AQP_PC_MaxFileDimensionExceded";
import LABEL_TOAST_TITLE_ERROR from "@salesforce/label/c.AQP_PC_Toast_Title_Error";

import LABEL_DOCUMENTI_BUTTON_SAVE from "@salesforce/label/c.AQP_PC_Documenti_Button_Save";
import LABEL_DOCUMENTI_COMMON_LOADING from "@salesforce/label/c.AQP_PC_Documenti_Common_Loading";
import LABEL_DOCUMENTI_ERROR_LOAD_DATA_PREFIX from "@salesforce/label/c.AQP_PC_Documenti_Error_LoadData_Prefix";
import LABEL_DOCUMENTI_ERROR_SAVE_FAILED from "@salesforce/label/c.AQP_PC_Documenti_Error_Save_Failed";
import LABEL_DOCUMENTI_ERROR_SAVE_PREFIX from "@salesforce/label/c.AQP_PC_Documenti_Error_Save_Prefix";
import LABEL_DOCUMENTI_ERROR_UNKNOWN from "@salesforce/label/c.AQP_PC_Documenti_Error_Unknown";
import LABEL_DOCUMENTI_FIELD_AUTORITA_RILASCIANTE from "@salesforce/label/c.AQP_PC_Documenti_Field_AutoritaRilasciante_Label";
import LABEL_DOCUMENTI_FIELD_DATA_RILASCIO from "@salesforce/label/c.AQP_PC_Documenti_Field_DataRilascio_Label";
import LABEL_DOCUMENTI_FIELD_DATA_SCADENZA from "@salesforce/label/c.AQP_PC_Documenti_Field_DataScadenza_Label";
import LABEL_DOCUMENTI_FIELD_NUMERO from "@salesforce/label/c.AQP_PC_Documenti_Field_Numero_Label";
import LABEL_DOCUMENTI_FIELD_TIPO_DOCUMENTO from "@salesforce/label/c.AQP_PC_Documenti_Field_TipoDocumento_Label";
import LABEL_DOCUMENTI_FIELD_TIPO_DOCUMENTO_PLACEHOLDER from "@salesforce/label/c.AQP_PC_Documenti_Field_TipoDocumento_Placeholder";
import LABEL_DOCUMENTI_INPUT_SELECT_DOCUMENT from "@salesforce/label/c.AQP_PC_Documenti_Input_SelectDocument_Label";
import LABEL_DOCUMENTI_INTRO_PARAGRAPH from "@salesforce/label/c.AQP_PC_Documenti_Intro_Paragraph";
import LABEL_DOCUMENTI_MSG_COMPLETE_AND_SAVE from "@salesforce/label/c.AQP_PC_Documenti_Msg_CompleteAndSave";
import LABEL_DOCUMENTI_MSG_NO_CONTACT from "@salesforce/label/c.AQP_PC_Documenti_Msg_NoContact";
import LABEL_DOCUMENTI_MSG_NO_ID_UPLOADED from "@salesforce/label/c.AQP_PC_Documenti_Msg_NoIdUploaded";
import LABEL_DOCUMENTI_MSG_SELECTED_FILE_PREFIX from "@salesforce/label/c.AQP_PC_Documenti_Msg_SelectedFile_Prefix";
import LABEL_DOCUMENTI_MSG_UPDATE_SUCCESS from "@salesforce/label/c.AQP_PC_Documenti_Msg_Update_Success";
import LABEL_DOCUMENTI_MSG_UPLOADED_FILE_PREFIX from "@salesforce/label/c.AQP_PC_Documenti_Msg_UploadedFile_Prefix";
import LABEL_DOCUMENTI_SECTION_COPY_DOCUMENT_TITLE from "@salesforce/label/c.AQP_PC_Documenti_Section_CopyDocument_Title";
import LABEL_DOCUMENTI_TITLE from "@salesforce/label/c.AQP_PC_Documenti_Title";
import LABEL_DOCUMENTI_VALIDATION_DATA_RILASCIO_NOT_FUTURE from "@salesforce/label/c.AQP_PC_Documenti_Validation_DataRilascio_NotFuture";
import LABEL_DOCUMENTI_VALIDATION_DATA_SCADENZA_AFTER_RILASCIO from "@salesforce/label/c.AQP_PC_Documenti_Validation_DataScadenza_AfterRilascio";
import LABEL_DOCUMENTI_VALIDATION_DATA_SCADENZA_FUTURE from "@salesforce/label/c.AQP_PC_Documenti_Validation_DataScadenza_Future";
import LABEL_DOCUMENTI_NC_OK from "@salesforce/label/c.AQP_PC_Documenti_NC_OK";
// Data Richiesta: 20260413 - 20260413_Dettaglio_ISSUE_13042026.md - Item 80
import LABEL_BTN_EDIT from "@salesforce/label/c.AQP_PC_MyAqp_Action_Edit";

export default class AQP_PC_Documenti extends LightningElement {
  labels = {
    toastTitleError: LABEL_TOAST_TITLE_ERROR,
    maxFileExceeded: LABEL_MAX_FILE_EXCEEDED,
    // generiche
    alt_loading: LABEL_DOCUMENTI_COMMON_LOADING,
    nc_ok: LABEL_DOCUMENTI_NC_OK,

    // header
    title: LABEL_DOCUMENTI_TITLE,
    intro: LABEL_DOCUMENTI_INTRO_PARAGRAPH,

    // upload documento
    section_copydoc: LABEL_DOCUMENTI_SECTION_COPY_DOCUMENT_TITLE,
    input_select_document: LABEL_DOCUMENTI_INPUT_SELECT_DOCUMENT,

    msg_selected_prefix: LABEL_DOCUMENTI_MSG_SELECTED_FILE_PREFIX,
    msg_complete_and_save: LABEL_DOCUMENTI_MSG_COMPLETE_AND_SAVE,
    msg_uploaded_prefix: LABEL_DOCUMENTI_MSG_UPLOADED_FILE_PREFIX,
    msg_no_id_uploaded: LABEL_DOCUMENTI_MSG_NO_ID_UPLOADED,
    msg_no_contact: LABEL_DOCUMENTI_MSG_NO_CONTACT,
    msg_update_success: LABEL_DOCUMENTI_MSG_UPDATE_SUCCESS,

    // campi form
    field_tipo_documento: LABEL_DOCUMENTI_FIELD_TIPO_DOCUMENTO,
    ph_tipo_documento: LABEL_DOCUMENTI_FIELD_TIPO_DOCUMENTO_PLACEHOLDER,
    field_numero: LABEL_DOCUMENTI_FIELD_NUMERO,
    field_data_rilascio: LABEL_DOCUMENTI_FIELD_DATA_RILASCIO,
    field_data_scadenza: LABEL_DOCUMENTI_FIELD_DATA_SCADENZA,
    field_autorita_rilasciante: LABEL_DOCUMENTI_FIELD_AUTORITA_RILASCIANTE,

    // validazioni
    validation_data_rilascio_not_future:
      LABEL_DOCUMENTI_VALIDATION_DATA_RILASCIO_NOT_FUTURE,
    validation_data_scadenza_after_rilascio:
      LABEL_DOCUMENTI_VALIDATION_DATA_SCADENZA_AFTER_RILASCIO,
    validation_data_scadenza_future:
      LABEL_DOCUMENTI_VALIDATION_DATA_SCADENZA_FUTURE,

    // errori
    error_load_data_prefix: LABEL_DOCUMENTI_ERROR_LOAD_DATA_PREFIX,
    error_save_prefix: LABEL_DOCUMENTI_ERROR_SAVE_PREFIX,
    error_save_failed: LABEL_DOCUMENTI_ERROR_SAVE_FAILED,
    error_unknown: LABEL_DOCUMENTI_ERROR_UNKNOWN,

    // bottoni
    btn_save: LABEL_DOCUMENTI_BUTTON_SAVE,
    // Data Richiesta: 20260413 - 20260413_Dettaglio_ISSUE_13042026.md - Item 80
    btn_edit: LABEL_BTN_EDIT
  };

  @track tipoDoc = "";
  @track numeroDoc = "";
  @track rilascioDoc = "";
  @track scadenzaDoc = "";
  @track rilascianteDoc = "";
  @track tipoDocOptions = [];
  @track fileBase64 = null;
  @track fileDownloadUrl = null;
  @track fileName = null;
  @track selectedFile = null;
  //@track contactId = null;
  @track documentId = null;

  @track successDocMessage = "";
  @track docError = "";
  @track a11yStatusMessage = "";

  parametriToSendBE = [];

  @track isSaveDisabledVerify = false;

  // Data Richiesta: 20260413 - 20260413_Dettaglio_ISSUE_13042026.md - Item 80
  @track isEditingOverride = false;

  @api docData;
  @api pickData;
  @track isLoadingDocument = true;
  boundKeyboardModeHandler;
  boundPointerModeHandler;

  connectedCallback() {
    // WCAG 2.1 2.4.7 (Documenti): mostrare focus evidente solo in navigazione da tastiera
    this.boundKeyboardModeHandler = (event) =>
      this.enableKeyboardFocusMode(event);
    this.boundPointerModeHandler = () => this.disableKeyboardFocusMode();
    window.addEventListener("keydown", this.boundKeyboardModeHandler, true);
    window.addEventListener("mousedown", this.boundPointerModeHandler, true);
    window.addEventListener("touchstart", this.boundPointerModeHandler, true);

    document.title = this.labels.title;
    if (this.docData && Object.keys(this.docData).length > 0) {
      this.setDocData(this.docData);
      this.isEditingOverride = false;
      this.tipoDocOptions = this.pickData.map((v) => ({ label: v, value: v }));
      console.log("setDocData from docData: " + this.docData);
      this.a11yStatusMessage = "Dati documenti caricati.";
      this.isLoadingDocument = false;
    } else {
      console.log("Call loadContactData Document");
      this.loadContactData();
    }
    //loadStyle(this, SHARED_STYLES);
    //this.loadContactData();
  }

  disconnectedCallback() {
    window.removeEventListener("keydown", this.boundKeyboardModeHandler, true);
    window.removeEventListener("mousedown", this.boundPointerModeHandler, true);
    window.removeEventListener(
      "touchstart",
      this.boundPointerModeHandler,
      true
    );
  }

  enableKeyboardFocusMode(event) {
    const keyboardKeys = [
      "Tab",
      "ArrowUp",
      "ArrowDown",
      "ArrowLeft",
      "ArrowRight",
      "Enter",
      " ",
      "Escape"
    ];
    if (keyboardKeys.includes(event.key)) {
      this.classList.add("keyboard-focus-mode");
    }
  }

  disableKeyboardFocusMode() {
    this.classList.remove("keyboard-focus-mode");
  }

  setDocData(data) {
    /*
        this.tipoDoc = data.AQP_PC_TipoIdentita__c ?? data.tipoDoc;
        this.numeroDoc = data.AQP_PC_NumeroIdentita__c ?? data.numeroDoc;
        this.rilascioDoc = data.AQP_PC_DataRilascioId__c ?? data.rilascioDoc;
        this.scadenzaDoc = data.AQP_PC_DataScadenzaId__c ?? data.scadenzaDoc;
        this.rilascianteDoc = data.AQP_PC_AutoritaRilascianteId__c ?? data.rilascianteDoc;
        */
    this.selectedFile = null;
    //ritorno una mappa per avere anche i dati per allegato
    this.tipoDoc = data.tipoDoc || "";
    this.numeroDoc = data.numeroDoc || "";
    this.rilascioDoc = data.rilascioDoc || "";
    this.scadenzaDoc = data.scadenzaDoc || "";
    this.rilascianteDoc = data.rilascianteDoc || "";

    this.fileName = data.fileName || null;
    this.fileDownloadUrl = data.fileDownloadUrl || null;
    //this.contactId = data.contactId || null;
    this.documentId = data.documentId || null;
  }

  async loadContactData() {
    try {
      //const result = await getUserContactData();
      const [result, picklistValues] = await Promise.all([
        getDocumentContactData(),
        getTipoDocPicklistValues()
      ]);

      if (picklistValues) {
        this.tipoDocOptions = picklistValues.map((v) => ({
          label: v,
          value: v
        }));
        this.dispatchEvent(
          new CustomEvent("picklistupdated", { detail: picklistValues })
        );
      }
      //const result = await getDocumentContactData();
      if (result) {
        this.setDocData(result);
        this.isEditingOverride = false;
        this.dispatchEvent(
          new CustomEvent("documentupdated", { detail: result })
        );
        this.a11yStatusMessage = "Dati documenti caricati.";
      } else {
        this.showLwrToast(
          "Info",
          "Nessun contatto associato a questo utente.",
          "info"
        );
        this.a11yStatusMessage = this.labels.msg_no_contact;
      }
      this.isLoadingDocument = false;
    } catch (error) {
      console.error("Errore recupero contact:", error);
      const msg =
        error?.body?.message || error?.message || "Errore sconosciuto";
      this.showLwrToast(
        "Errore",
        "Impossibile caricare i dati: " + msg,
        "error"
      );
      this.isLoadingDocument = false;
    }
  }

  get isSaveDisabled() {
    return !this.isSaveDisabledVerify;
  }

  // Data Richiesta: 20260401 - 20260401_Revisione Testi MyAqp_01042026.md - Item 16
  get hasPersistedDocument() {
    return Boolean(this.fileName && !this.selectedFile);
  }

  // Data Richiesta: 20260413 - 20260413_Dettaglio_ISSUE_13042026.md - Item 80
  get isDocReadOnly() {
    if (this.isEditingOverride) return false;
    if (!this.hasPersistedDocument) return false;
    const today = new Date().toISOString().split("T")[0];
    return this.scadenzaDoc > today;
  }

  handleEnableEdit() {
    this.isEditingOverride = true;
  }

  handleTipoChange(event) {
    this.tipoDoc = event.target.value;
    this.validateFields();
  }

  handleNumeroChange(event) {
    this.numeroDoc = event.target.value;
    this.validateFields();
  }

  handleRilascioChange(event) {
    this.rilascioDoc = event.target.value;
    const today = new Date().toISOString().split("T")[0];

    if (this.rilascioDoc > today) {
      event.target.setCustomValidity(
        "La data di rilascio non può essere futura."
      );
    } else {
      event.target.setCustomValidity("");
    }

    event.target.reportValidity();
    this.validateFields();
  }

  handleScadenzaChange(event) {
    this.scadenzaDoc = event.target.value;
    const today = new Date().toISOString().split("T")[0];

    if (this.scadenzaDoc <= today) {
      event.target.setCustomValidity("La data di scadenza deve essere futura.");
    } else if (this.rilascioDoc && this.scadenzaDoc <= this.rilascioDoc) {
      event.target.setCustomValidity(
        "La data di scadenza deve essere successiva alla data di rilascio."
      );
    } else {
      event.target.setCustomValidity("");
    }

    event.target.reportValidity();
    this.validateFields();
  }

  handleRilascianteChange(event) {
    this.rilascianteDoc = event.target.value;
    this.validateFields();
  }

  preventSubmit(event) {
    event.preventDefault();
  }

  handleFileSelected(event) {
    const file = event.target.files[0];
    if (!file) {
      this.selectedFile = null;
      this.fileName = null;
      this.fileBase64 = null;
      this.a11yStatusMessage = "Nessun file selezionato.";
      return;
    }

    // Limite massimo in MB
    const maxMb = 5;
    const maxBytes = maxMb * 1024 * 1024;

    if (file.size > maxBytes) {
      // reset campi
      this.selectedFile = null;
      this.fileName = null;
      this.fileBase64 = null;

      // errore con label
      const errMsg = this.labels.maxFileExceeded.replace("{0}", maxMb);

      this.showLwrToast(this.labels.toastTitleError, errMsg, "error");
      this.a11yStatusMessage = errMsg;

      return;
    }

    // File accettato
    this.selectedFile = file.name;
    this.fileName = "1-3 " + file.name;

    const reader = new FileReader();
    reader.onload = () => {
      const base64 = reader.result.split(",")[1];
      this.fileBase64 = base64;
      console.log(
        "File caricato in Base64:",
        this.fileBase64?.substring(0, 50)
      );
      this.a11yStatusMessage = `${this.labels.msg_selected_prefix} ${this.fileName}`;
      this.validateFields();
    };
    reader.readAsDataURL(file);
  }

  validateFields() {
    const inputs = this.template.querySelectorAll(
      "lightning-input, lightning-combobox"
    );
    let isValid = true;

    inputs.forEach((input) => {
      const isRequired = input.required;
      const isDisabled = input.disabled;
      const value = input.value;

      if (!input.checkValidity()) {
        isValid = false;
      }

      if (isRequired && !isDisabled && (!value || value.trim() === "")) {
        isValid = false;
      }
    });

    this.allRequiredFieldsValid = isValid;

    console.log("All required fields valid:", this.allRequiredFieldsValid);
    //const canProceed = isValid && this.phoneValidated;
    const canProceed = isValid;
    this.isSaveDisabledVerify = canProceed;
  }

  async handleSave() {
    try {
      this.isLoadingDocument = true;

      const rilascioFormatted = this.formatDate(this.rilascioDoc);
      const scadenzaFormatted = this.formatDate(this.scadenzaDoc);

      const payload = {
        tipoDoc: this.tipoDoc,
        numeroDoc: this.numeroDoc,
        rilascioDoc: rilascioFormatted,
        scadenzaDoc: scadenzaFormatted,
        rilascianteDoc: this.rilascianteDoc,
        fileName: this.fileName,
        fileBase64: this.fileBase64
      };

      const updatedDocument = await updateDocumentData({ data: payload });

      if (updatedDocument) {
        /*
                this.tipoDoc = updatedDocument.AQP_PC_TipoIdentita__c || '';
                this.numeroDoc = updatedDocument.AQP_PC_NumeroIdentita__c || '';
                this.rilascioDoc = updatedDocument.AQP_PC_DataRilascioId__c || '';
                this.scadenzaDoc = updatedDocument.AQP_PC_DataScadenzaId__c || '';
                this.rilascianteDoc = updatedDocument.AQP_PC_AutoritaRilascianteId__c || '';
                */

        this.setDocData(updatedDocument);
        this.isEditingOverride = false;
        this.successDocMessage = "Dati aggiornati correttamente!";
        this.dispatchEvent(
          new CustomEvent("documentupdated", { detail: updatedDocument })
        );

        this.showLwrToast(
          "Successo",
          "Dati aggiornati correttamente!",
          "success"
        );
        this.a11yStatusMessage = this.labels.msg_update_success;
      } else {
        this.showLwrToast("Errore", "Salvataggio non riuscito.", "error");
        this.a11yStatusMessage = this.labels.error_save_failed;
      }
      this.isLoadingDocument = false;
    } catch (error) {
      console.error("Errore in handleSave:", error);
      const msg =
        error?.body?.message || error?.message || "Errore sconosciuto";
      this.isLoadingDocument = false;
      this.showLwrToast(
        "Errore",
        "Impossibile salvare i dati: " + msg,
        "error"
      );
      this.a11yStatusMessage = `Impossibile salvare i dati: ${msg}`;
    }
  }

  formatDate(dateString) {
    if (!dateString) return "";
    const date = new Date(dateString);
    return date.toISOString().split("T")[0];
  }

  handleDownloadDocument(event) {
    if (!this.documentId) {
      console.warn("Nessun documento disponibile per il download");
      this.a11yStatusMessage = this.labels.msg_no_id_uploaded;
      return;
    }

    //console.log("CLICK", this.documentId);
    const documentUrlDownload =
      basePath + "/sfc/servlet.shepherd/document/download/" + this.documentId;
    window.open(documentUrlDownload, "_blank");
    this.a11yStatusMessage = "Download avviato.";
  }

  showLwrToast() {
    showCentralizedToast(this, ...arguments);
    return;
  }
}