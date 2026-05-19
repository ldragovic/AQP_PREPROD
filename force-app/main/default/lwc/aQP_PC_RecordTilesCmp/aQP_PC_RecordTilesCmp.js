import { LightningElement, api } from "lwc";
import { NavigationMixin } from "lightning/navigation";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import AQP_CASE from "@salesforce/schema/Case";
import getCaseList from "@salesforce/apex/AQP_PC_ProcessiController.getCasesInfo";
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
import LABEL_NOT_ALLOW_NO_BP from "@salesforce/label/c.AQP_PC_NotAllowService_NoBP";
import LABEL_INFO_NO_CASES from "@salesforce/label/c.AQP_PC_No_Cases";
import LABEL_MY_REQUESTS from "@salesforce/label/c.AQP_PC_MyRequests";
import LABEL_MY_REQUESTS_DESC from "@salesforce/label/c.AQP_PC_MyRequestsDesc";
import LABEL_VIEWALL from "@salesforce/label/c.AQP_PC_ViewAll";
import LABEL_SUPPLY_FILTERS from "@salesforce/label/c.AQP_PC_SupplyFilters";
import LABEL_REQUEST_STATUS from "@salesforce/label/c.AQP_PC_RequestStatus";
import LABEL_FROM_DATE from "@salesforce/label/c.AQP_PC_FromDate";
import LABEL_TO_DATE from "@salesforce/label/c.AQP_PC_ToDate";
import LABEL_TICKET_ID from "@salesforce/label/c.AQP_PC_TicketId";
import LABEL_CONTRACTN from "@salesforce/label/c.AQP_PC_AFCons_ContractNumber";
import LABEL_STATUS from "@salesforce/label/c.AQP_PC_RecordDetail_Label_Status";
import LABEL_OUTCOME from "@salesforce/label/c.AQP_PC_RecordDetail_Label_Outcome";
import LABEL_REQUEST_DATE from "@salesforce/label/c.AQP_PC_RecordDetail_Label_RequestDate";
import LABEL_ORIGIN_CHANNEL from "@salesforce/label/c.AQP_PC_RecordDetail_Label_Origin";
import LABEL_CLOSE_DATE from "@salesforce/label/c.AQP_PC_RecordDetail_Label_CloseDate";

import LABEL_SEARCH from "@salesforce/label/c.AQP_PC_ricercaEstrattoConto";

//START 02/12/2025 AM - U121
import LABEL_BUTTON_FILTER from "@salesforce/label/c.AQP_PC_FilterButton_Label";
//END 02/12/2025 AM - U121

export default class AQP_PC_RecordTilesCmp extends NavigationMixin(
  LightningElement
) {
  excludedTassonomiaText =
    "Recupero Crediti - Compensazione Voltura - Crediti/Debiti";

  @api recordList = [];

  /**
   * Verifica se il path URL contiene 'myaqp' (agnostico rispetto a language subpath).
   * Supporta:
   * - /myaqp?tab=forniture
   * - /en-US/myaqp?tab=forniture
   * - /it/myaqp (con qualsiasi language code)
   */
  isMyaqpPage() {
    const pathname = window.location.pathname;
    return pathname.includes("/myaqp");
  }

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
    notAllowNoBP: LABEL_NOT_ALLOW_NO_BP,
    labelRicerca: LABEL_SEARCH,
    noCases: LABEL_INFO_NO_CASES,
    //START 02/12/2025 AM - U121
    buttonFilterLabel: LABEL_BUTTON_FILTER,
    //END 02/12/2025 AM - U121
    myRequests: LABEL_MY_REQUESTS,
    myRequestsDesc: LABEL_MY_REQUESTS_DESC,
    viewAll: LABEL_VIEWALL,
    supplyFilters: LABEL_SUPPLY_FILTERS,
    requestStatus: LABEL_REQUEST_STATUS,
    fromDate: LABEL_FROM_DATE,
    toDate: LABEL_TO_DATE,
    ticketId: LABEL_TICKET_ID,
    contractN: LABEL_CONTRACTN,
    status: LABEL_STATUS,
    outcome: LABEL_OUTCOME,
    requestDate: LABEL_REQUEST_DATE,
    closeDate: LABEL_CLOSE_DATE,
    originChannel: LABEL_ORIGIN_CHANNEL
  };

  get optionsStatus() {
    return [
      { label: " - ", value: "" },
      { label: "Chiuso", value: "Chiuso" },
      { label: "In corso", value: "In corso" },
      { label: "In Bozza", value: "In Bozza" }
    ];
  }

  tassonomiaOptions = [{ label: " - ", value: "" }];

  isPhone = false;
  isTablet = false;
  isAndroid = false;
  formFactor = "Unknown";
  isDesktop = false;
  showFilter = false;
  isFilterOpen = false;
  cssFilter = "collapsible";
  hideViewAll = false;
  isLoading = true;
  allCases = [];
  // WCAG 2.1 4.1.3 (Mie Pratiche): live region con messaggi sintetici sui cambi stato della ricerca
  a11yResultsMessage = "";

  get isFiltersHidden() {
    return !this.isFilterOpen;
  }

  async connectedCallback() {
    console.log("Rilevato formFactor: ", this.formFactor);
    //this.defineProgressBarStyle();

    if (this.isMyaqpPage()) {
      this.hideViewAll = true;
      this.showFilter = true;
      this.isFilterOpen = false;
    }
    this.isLoading = true;
    try {
      await this.retrieveInfoCase();
      this.detectDevice();
    } finally {
      this.isLoading = false;
    }
  }

  async searchPratiche() {
    // WCAG 2.1 4.1.3 (Mie Pratiche): annuncio discreto dell'avvio ricerca
    this.a11yResultsMessage = "Ricerca pratiche in corso.";
    this.applyCaseFilters();
    this.detectDevice();
  }

  handleFilterChange() {
    this.a11yResultsMessage =
      "Filtro aggiornato. Premi Ricerca per applicare i filtri.";
  }

  resetFilters() {
    [
      "statoPratica",
      "ticketIdFilter",
      "tassonomiaFilter",
      "contrattoFilter",
      "dataRichDa",
      "dataRichA"
    ].forEach((dataId) => {
      this.template
        .querySelectorAll(`[data-id="${dataId}"]`)
        ?.forEach((field) => {
          field.value = "";
        });
    });
    this.a11yResultsMessage = "Filtri pratiche azzerati.";
    this.applyCaseFilters();
    this.detectDevice();
  }

  checkIsNullField(fieldValue) {
    return fieldValue === null || fieldValue === undefined || fieldValue === "";
  }

  async retrieveInfoCase() {
    this.showNoResult = false;

    if (!this.isMyaqpPage()) {
      this.hideViewAll = false;
    }
    this.recordList = [];
    var listField = [
      "Id",
      "Status",
      "Esito__c",
      "CaseNumber",
      "Steps__c",
      "AQP_Step__c",
      "LastModifiedDate",
      "AQP_Contract__r.AQP_Numero_Contratto__c",
      "Data_chiusura__c",
      "Origin",
      "AQP_Data_richiesta__c",
      "AQP_Tassonomia__r.Name",
      "AQP_Testo_Tassonomia__c",
      "RecordType.DeveloperName"
    ];
    this.allCases = await getCaseList({
      fieldList: listField,
      caseId: undefined
    });
    this.buildTassonomiaOptions();
    this.applyCaseFilters();
  }

  buildTassonomiaOptions() {
    const tassonomie = new Set();
    this.allCases.forEach((caseItem) => {
      const tassonomia = caseItem.AQP_Tassonomia__r?.Name;
      if (!this.checkIsNullField(tassonomia)) {
        tassonomie.add(tassonomia);
      }
    });

    this.tassonomiaOptions = [
      { label: " - ", value: "" },
      ...Array.from(tassonomie)
        .sort((first, second) =>
          first.localeCompare(second, "it", { sensitivity: "base" })
        )
        .map((value) => ({
          label: value,
          value: value
        }))
    ];
  }

  applyCaseFilters() {
    // Data Richiesta: 20260401 - 20260401_Dettaglio_ISSUE_01042026.md - Item 11
    this.recordList = [];
    this.showNoResult = false;
    var statoPratica = this.template.querySelector(
      `[data-id="statoPratica"]`
    )?.value;
    var ticketIdFilter = this.template
      .querySelector(`[data-id="ticketIdFilter"]`)
      ?.value?.trim();
    var tassonomiaFilter = this.template.querySelector(
      `[data-id="tassonomiaFilter"]`
    )?.value;
    var contrattoFilter = this.template
      .querySelector(`[data-id="contrattoFilter"]`)
      ?.value?.trim();
    var dataRichDa = this.template.querySelector(
      `[data-id="dataRichDa"]`
    )?.value;
    var dataRichA = this.template.querySelector(`[data-id="dataRichA"]`)?.value;
    console.log(JSON.parse(JSON.stringify(this.allCases)));
    const filteredRecords = [];
    for (var c of this.allCases) {
      if (c.AQP_Testo_Tassonomia__c === this.excludedTassonomiaText) {
        continue;
      }
      if (c.RecordType.DeveloperName === "AQP_PC_Bozza" && !this.hideViewAll) {
        continue;
      }
      var objTemp = {};
      objTemp.id = c.Id;
      objTemp.idTicket = c.CaseNumber;
      objTemp.openTicketLabel = `Apri dettaglio ticket ${objTemp.idTicket}`;
      if (c.Status == "Chiuso") {
        objTemp.stato = "Chiuso";
        objTemp.percentuale = "100";
      } else if (c.RecordType.DeveloperName === "AQP_PC_Bozza") {
        objTemp.stato = "In Bozza";
        objTemp.percentuale = "0";
      } else {
        objTemp.stato = "In corso";
        // Data Richiesta: 20260401 - 20260401_Revisione Testi MyAqp_01042026.md - Item 17
        var steps = parseInt(c.Steps__c, 10);
        var step = parseInt(c.AQP_Step__c, 10);
        var percentuale =
          steps > 0 && step > 0 ? Math.round(((step - 1) / steps) * 100) : 0;
        objTemp.percentuale = percentuale;
      }
      objTemp.tassonomia = c.AQP_Tassonomia__r.Name;
      objTemp.data = c.AQP_Data_richiesta__c?.substring(0, 10)
        .split("-")
        .reverse()
        .join("/");
      objTemp.dataChiusura = c.Data_chiusura__c?.substring(0, 10)
        .split("-")
        .reverse()
        .join("/");
      objTemp.numeroContratto = c.AQP_Contract__r?.AQP_Numero_Contratto__c;
      objTemp.ultimoInvio = c.LastModifiedDate;
      objTemp.origine = c.Origin;

      objTemp.esito = c.Esito__c;

      if (
        !this.checkIsNullField(statoPratica) &&
        objTemp.stato.toUpperCase().indexOf(statoPratica.toUpperCase()) < 0
      ) {
        continue;
      }

      if (
        !this.checkIsNullField(ticketIdFilter) &&
        (objTemp.idTicket === undefined ||
          String(objTemp.idTicket)
            .toUpperCase()
            .indexOf(ticketIdFilter.toUpperCase()) < 0)
      ) {
        continue;
      }

      if (
        !this.checkIsNullField(tassonomiaFilter) &&
        (objTemp.tassonomia === undefined ||
          String(objTemp.tassonomia)
            .toUpperCase()
            .indexOf(tassonomiaFilter.toUpperCase()) < 0)
      ) {
        continue;
      }

      if (
        !this.checkIsNullField(contrattoFilter) &&
        (objTemp.numeroContratto === undefined ||
          String(objTemp.numeroContratto)
            .toUpperCase()
            .indexOf(contrattoFilter.toUpperCase()) < 0)
      ) {
        continue;
      }

      const dataItaliana = objTemp.data;

      // 1. Dividi la stringa nei suoi componenti
      const [giorno, mese, anno] = dataItaliana.split("/");

      // 2. Ricomponi la stringa nel formato desiderato
      const dataRichiesta = `${anno}-${mese}-${giorno}`;

      if (!this.checkIsNullField(dataRichDa)) {
        var dataRiDa = new Date(dataRichDa + "T00:00:00Z");
        var dataRich = new Date(dataRichiesta.substring(0, 10) + "T00:00:00Z");
        if (dataRiDa > dataRich) {
          continue;
        }
      }
      if (!this.checkIsNullField(dataRichA)) {
        var dataRiA = new Date(dataRichA + "T00:00:00Z");
        var dataRich = new Date(dataRichiesta.substring(0, 10) + "T00:00:00Z");
        if (dataRiA < dataRich) {
          continue;
        }
      }
      filteredRecords.push(objTemp);
    }
    filteredRecords.sort((first, second) => {
      const statusWeight = (status) =>
        status === "In corso" ? 0 : status === "In Bozza" ? 1 : 2;
      const weightDiff = statusWeight(first.stato) - statusWeight(second.stato);
      if (weightDiff !== 0) {
        return weightDiff;
      }
      return (
        new Date(second.ultimoInvio).getTime() -
        new Date(first.ultimoInvio).getTime()
      );
    });
    // Homepage: mostra solo 4 pratiche; pagina MyAQP: mostra l'elenco completo filtrato.
    this.recordList = this.hideViewAll
      ? filteredRecords
      : filteredRecords.slice(0, 4);
    if (this.recordList.length == 0) {
      this.showNoResult = true;
      this.hideViewAll = true;
      // WCAG 2.1 4.1.3 (Mie Pratiche): annuncio risultato significativo per screen reader
      this.a11yResultsMessage =
        "Nessuna pratica trovata con i filtri selezionati.";
    } else {
      this.showNoResult = false;
      // WCAG 2.1 4.1.3 (Mie Pratiche): annuncio sintetico del conteggio risultati
      this.a11yResultsMessage = `Risultati ricerca: ${this.recordList.length} pratiche trovate.`;
    }
    this.defineProgressBarStyle();
  }

  showNoResult = false;

  toggleFilter() {
    this.isFilterOpen = !this.isFilterOpen;
    this.cssFilter = this.isFilterOpen ? "collapsible open" : "collapsible";
    this.a11yResultsMessage = this.isFilterOpen
      ? "Pannello filtri aperto."
      : "Pannello filtri chiuso.";
  }

  defineProgressBarStyle() {
    // Regola semplice: testo percentuale bianco solo quando il riempimento raggiunge il centro della barra (>= 50%).
    this.recordList.forEach((element) => {
      element.dynamicStyle = "width:" + element.percentuale + "%;";
      element.percentTextClass =
        "classCustomPercentuale slds-align_absolute-center slds-text-body_regular";
      let progressBackground = "#005fb2";

      if (element.stato === "In corso") {
        progressBackground = "#005fb2";
        element.iconaStato = "action:approval";
      } else if (element.stato === "Chiuso") {
        if (element.esito !== null && element.esito !== undefined) {
          if (element.esito === "Accolto") {
            progressBackground = "#2e844a";
            element.iconaStato = "action:approval";
          }
          if (element.esito === "Respinto") {
            progressBackground = "#ba0517";
            element.iconaStato = "action:close";
          }
        }
      } else {
        progressBackground = "#005fb2";
        element.iconaStato = "action:priority";
      }

      const percentValue = Number.parseInt(element.percentuale, 10) || 0;
      const useWhiteText = percentValue >= 50;
      const textColorForContrast = useWhiteText ? "#ffffff" : "#1e1e1c";
      const tunedBackground = this.tuneColorForContrast(
        progressBackground,
        textColorForContrast,
        4.5
      );
      element.dynamicStyle =
        element.dynamicStyle + "background-color: " + tunedBackground + ";";

      if (useWhiteText) {
        element.percentTextClass += " classCustomPercentualeWhite";
      }

      element.statoIconAlt = `Stato pratica ${element.stato}`;
    });

    console.log("RecordList: ", this.recordList);
  }

  getContrastRatio(backgroundHex, foregroundHex) {
    const bg = this.hexToRgb(backgroundHex);
    const fg = this.hexToRgb(foregroundHex);
    if (!bg || !fg) {
      return 1;
    }
    const bgLum = this.relativeLuminance(bg.r, bg.g, bg.b);
    const fgLum = this.relativeLuminance(fg.r, fg.g, fg.b);
    const lighter = Math.max(bgLum, fgLum);
    const darker = Math.min(bgLum, fgLum);
    return (lighter + 0.05) / (darker + 0.05);
  }

  relativeLuminance(r, g, b) {
    const channels = [r, g, b].map((value) => {
      const normalized = value / 255;
      return normalized <= 0.03928
        ? normalized / 12.92
        : Math.pow((normalized + 0.055) / 1.055, 2.4);
    });
    return 0.2126 * channels[0] + 0.7152 * channels[1] + 0.0722 * channels[2];
  }

  hexToRgb(hex) {
    if (!hex) {
      return null;
    }
    const normalizedHex = hex.replace("#", "");
    if (normalizedHex.length !== 6) {
      return null;
    }
    return {
      r: parseInt(normalizedHex.substring(0, 2), 16),
      g: parseInt(normalizedHex.substring(2, 4), 16),
      b: parseInt(normalizedHex.substring(4, 6), 16)
    };
  }

  tuneColorForContrast(hexColor, textHexColor, minRatio) {
    const rgb = this.hexToRgb(hexColor);
    if (!rgb) {
      return hexColor;
    }
    let { r, g, b } = rgb;
    let attempts = 0;
    const darkText = textHexColor === "#032d60";
    while (
      this.getContrastRatio(this.rgbToHex(r, g, b), textHexColor) < minRatio &&
      attempts < 12
    ) {
      if (darkText) {
        r = Math.min(255, r + 8);
        g = Math.min(255, g + 8);
        b = Math.min(255, b + 8);
      } else {
        r = Math.max(0, r - 8);
        g = Math.max(0, g - 8);
        b = Math.max(0, b - 8);
      }
      attempts++;
    }
    return this.rgbToHex(r, g, b);
  }

  rgbToHex(r, g, b) {
    const toHex = (value) => value.toString(16).padStart(2, "0");
    return `#${toHex(r)}${toHex(g)}${toHex(b)}`;
  }

  detectDevice() {
    this.isDesktop = false;
    this.isDesktop = true;
    const userAgent = navigator.userAgent || navigator.vendor || window.opera;
    // Detect Android
    this.isAndroid = /android/i.test(userAgent);
    // Detect iOS
    const isIOS = /iPad|iPhone|iPod/.test(userAgent) && !window.MSStream;
    // Detect Tablets
    const isTablet = /Tablet|iPad/.test(userAgent);
    // Detect Phones
    const isPhone = /Mobile|iPhone|Android/.test(userAgent) && !isTablet;
    // Assign properties
    this.isPhone = isPhone;
    this.isTablet = isTablet || isIOS;
    this.formFactor = isPhone ? "Phone" : isTablet ? "Tablet" : "Desktop";

    if (this.formFactor === "Desktop") {
      this.isDesktop = true;
    } else {
      this.isDesktop = false;
    }
    //this.isDesktop = false;
  }

  goToRecord(event) {
    event.stopPropagation();
    console.log(
      "TILE CLICCATA :",
      JSON.stringify(event.currentTarget.dataset.id)
    );
    console.log("TILE CLICCATA :", JSON.stringify(event.currentTarget));
    console.log("TILE CLICCATA :", JSON.stringify(event.currentTarget.dataset));

    let recordId = event.currentTarget.dataset.id;
    this.navigateToRecord(recordId);
  }

  handleTileClick(event) {
    const recordId = event.currentTarget.dataset.id;
    if (recordId) {
      this.navigateToRecord(recordId);
    }
  }

  handleTileKeydown(event) {
    if (event.key === "Enter" || event.key === " ") {
      event.preventDefault();
      const recordId = event.currentTarget.dataset.id;
      if (recordId) {
        this.navigateToRecord(recordId);
      }
    }
  }

  navigateToRecord(recordId) {
    console.log("Navigo verso: ", recordId);
    this[NavigationMixin.Navigate]({
      type: "standard__recordPage",
      attributes: {
        recordId: recordId,
        objectApiName: AQP_CASE.objectApiName,
        actionName: "view"
      }
    });
  }

  handleNavigation(event) {
    event.preventDefault();
    const pageName = event.currentTarget.dataset.page;
    const tab = event.currentTarget.dataset.tab; // possibile valore tab

    const state = {};
    if (tab) {
      state.tab = tab; // passa tab come parametro nel state
    }

    try {
      this[NavigationMixin.Navigate]({
        type: "comm__namedPage",
        attributes: {
          name: pageName
        },
        state: state
      });
      this.isUserMenuMobileOpen = false;
      this.isUserMenuOpen = false;
    } catch (error) {
      this.dispatchEvent(
        new ShowToastEvent({
          title: "Navigation Error",
          message: error.body ? error.body.message : error.message,
          variant: "error"
        })
      );
      console.error("Navigation error:", error);
    }
  }
}