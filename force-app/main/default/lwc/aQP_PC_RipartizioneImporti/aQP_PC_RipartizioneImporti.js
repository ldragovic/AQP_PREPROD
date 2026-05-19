import { LightningElement } from "lwc";
import { withVfPagePath } from "c/aQP_urlUtils";
import { showLwrToast as showCentralizedToast } from "c/aQP_lwrToastService";
import LABEL_BACK_BUTTON from "@salesforce/label/c.AQP_PC_Button_Indietro";
import LABEL_NEXT_BUTTON from "@salesforce/label/c.AQP_PC_Button_Avanti";
import LABEL_SPINNER_TITLE from "@salesforce/label/c.AQP_PC_Spinner_Title";
import LABEL_SPINNER_MESSAGE from "@salesforce/label/c.AQP_PC_Spinner_Message";
import LABEL_ENTER_CONTRACTUAL_DATA_FORM from "@salesforce/label/c.AQP_PC_Enter_contractual_form_data";
import LABEL_EDIT_CONTRACTUAL_DATA from "@salesforce/label/c.AQP_PC_Edit_contract_form_data";
import LABEL_BREAKDOWN_BILLED_AMOUNT from "@salesforce/label/c.AQP_PC_Breakdown_of_billed_amounts";
import LABEL_MESSAGGIO_INFORMATIVO from "@salesforce/label/c.AQP_PC_Messaggio_Informativo_Ripartizione";
import LABEL_ENTER_DATA_BREAKDOWN_AMOUNT from "@salesforce/label/c.AQP_PC_Enter_the_data_for_the_breakdown_of_billed_amounts";
import LABEL_LOREM from "@salesforce/label/c.AQP_PC_Lorem_Ipsum";
import LABEL_APULIA from "@salesforce/label/c.AQP_PC_Label_Puglia";
import LABEL_CAMPANIA from "@salesforce/label/c.AQP_PC_Label_Campania";
import LABEL_YES from "@salesforce/label/c.AQP_PC_Option_Si";
import LABEL_NO from "@salesforce/label/c.AQP_PC_Option_No";
import LABEL_RESIDENTIAL_DOMESTIC from "@salesforce/label/c.AQP_PC_Residential_Domestic";
import LABEL_NON_RESIDENTIAL_DOMESTIC from "@salesforce/label/c.AQP_PC_Non_Residential_Domestic";
import LABEL_CONDOMINIUM_DOMESTIC from "@salesforce/label/c.AQP_PC_Condominium_Domestic";
import LABEL_ACTUAL from "@salesforce/label/c.AQP_PC_Label_Actual";
import LABEL_ESTIMATED from "@salesforce/label/c.AQP_PC_Label_Estimated";
import LABEL_TAXABLE_AMOUNT_REDUCTED_RATE from "@salesforce/label/c.AQP_PC_Taxable_Amount_at_Reduced_Rate";
import LABEL_TAXABLE_AMOUNT_STANDARD_RATE from "@salesforce/label/c.AQP_PC_Taxable_Amount_at_Standard_Rate";
import LABEL_TAXABLE_AMOUNT_1 from "@salesforce/label/c.AQP_PC_Taxable_Amount_1st_Excess";
import LABEL_TAXABLE_AMOUNT_2 from "@salesforce/label/c.AQP_PC_Taxable_Amount_2st_Excess";
import LABEL_TAXABLE_AMOUNT_3 from "@salesforce/label/c.AQP_PC_Taxable_Amount_3st_Excess";
import LABEL_TAXABLE_TOTAL_WATER from "@salesforce/label/c.AQP_PC_Total_Taxable_Water_Amount";
import LABEL_TAXABLE_SEWER_AMOUNT from "@salesforce/label/c.AQP_PC_Taxable_Sewer_Amount";
import LABEL_TAXABLE_TRATMENT_AMOUNT from "@salesforce/label/c.AQP_PC_Taxable_Treatment_Amount";
import LABEL_TAXABLE_UI from "@salesforce/label/c.AQP_PC_Taxable_UI_Amount";
import LABEL_TAXABLE_FIXED_CHARGES from "@salesforce/label/c.AQP_PC_Taxable_Fixed_Charges_Amount";
import LABEL_TOTAL_TAXABLE from "@salesforce/label/c.AQP_PC_Total_Taxable_Amount";
import LABEL_TOTAL_TAXABLE_VAT from "@salesforce/label/c.AQP_PC_Total_Amount_Including_VAT";
import LABEL_ENTER_REGION from "@salesforce/label/c.AQP_PC_Enter_the_region";
import LABEL_ENTER_START_DATE from "@salesforce/label/c.AQP_PC_Enter_the_start_date";
import LABEL_ENTER_END_DATE from "@salesforce/label/c.AQP_PC_Enter_the_end_date";
import LABEL_VALIDATION_START_END_DATE from "@salesforce/label/c.AQP_PC_The_End_date_must_be_the_same_as_or_later_than_the_Start_date";
import LABEL_VALIDATION_CALENDAR_YEAR from "@salesforce/label/c.AQP_PC_The_dates_must_be_within_the_same_calendar_year";
import LABEL_ENTER_USAGE_TYPE from "@salesforce/label/c.AQP_PC_Enter_the_usage_type";
import LABEL_INDICATE_SEVERAGE_AVAIABLE from "@salesforce/label/c.AQP_PC_Indicate_whether_a_sewerage_service_is_available";
import LABEL_ENTER_HOUSING_UNITS from "@salesforce/label/c.AQP_PC_Enter_the_number_of_housing_units";
import LABEL_ENTER_1_HOUSE_UNIT from "@salesforce/label/c.AQP_PC_Enter_at_least_1_housing_unit";
import LABEL_ENTER_USAGE_TYPE_TO_CALCULATE_UNITS from "@salesforce/label/c.AQP_PC_Enter_the_usage_type_to_calculate_the_maximum_number_of_available_units";
import LABEL_NOT_POSSIBLE_MORE_8_HOUSING_UNITS from "@salesforce/label/c.AQP_PC_It_is_not_possible_to_specify_more_than_eight_housing_units";
import LABEL_TOAST_WARNING from "@salesforce/label/c.AQP_PC_Toast_Title_Warning";
import LABEL_TOAST_ERROR from "@salesforce/label/c.AQP_PC_Toast_Title_Error";
import LABEL_HOUSEHOLD_MEMBER_MUST_BE_1 from "@salesforce/label/c.AQP_PC_The_number_of_household_members_must_be_1";
import LABEL_ERROR_REQUEST from "@salesforce/label/c.AQP_PC_Dom_Ws_Error";
import LABEL_REGION from "@salesforce/label/c.AQP_PC_Label_Region";
import LABEL_REGION_PLACEHOLDER from "@salesforce/label/c.AQP_PC_Select_The_Region";
import LABEL_USAGE_TYPE from "@salesforce/label/c.AQP_PC_Usage_Type";
import LABEL_USAGE_TYPE_PLACE_HOLDER from "@salesforce/label/c.AQP_PC_Select_the_usage_type";
import LABEL_PERIOD_REFERENCE_START from "@salesforce/label/c.AQP_PC_Reference_period_Start_Date";
import LABEL_PERIOD_REFERENCE_END from "@salesforce/label/c.AQP_PC_Reference_period_End_Date";
import LABEL_SEWERAGE_SERVICE from "@salesforce/label/c.AQP_PC_Sewerage_service";
import LABEL_SEVERAGE_SERVICE_PLACEHOLDER from "@salesforce/label/c.AQP_PC_Select_the_Sewerage_service";
import LABEL_NUMBER_CONTRACTUAL_UNITS from "@salesforce/label/c.AQP_PC_Number_of_contractual_units";
import LABEL_FORM from "@salesforce/label/c.AQP_PC_Form";
import LABEL_FIRSTNAME_LASTNAME_REFERENCE from "@salesforce/label/c.AQP_PC_First_Name_Last_Name_or_Reference";
import LABEL_NUMBER_HOUSEHOLD from "@salesforce/label/c.AQP_PC_Number_of_household_members";
import LABEL_CONSUMPTION from "@salesforce/label/c.AQP_PC_Consumption";
import LABEL_READING_TYPE from "@salesforce/label/c.AQP_PC_Reading_type";
import LABEL_READING_TYPE_PLACEHOLDER from "@salesforce/label/c.AQP_PC_Select_Reading_Type";
import LABEL_CALCULATE_AMOUNT_ALLOCATION from "@salesforce/label/c.AQP_PC_Calculate_amount_allocation";
import LABEL_TOTAL from "@salesforce/label/c.AQP_PC_TOTAL";
import LABEL_TOTAL_VAT from "@salesforce/label/c.AQP_PC_TOTAL_INCLUDING_VAT";
import LABEL_EDIT_ENTERD_DATA from "@salesforce/label/c.AQP_PC_Edit_entered_data";
import LABEL_PERFORM_NEW_ALLOCATION from "@salesforce/label/c.AQP_PC_Perform_new_allocation";
import LABEL_NOT_FILLED from "@salesforce/label/c.AQP_PC_Not_Filled_In";
import LABEL_TESTO_EXCEL_RIPARTIZIONE from "@salesforce/label/c.AQP_PC_Testo_Excel_Ripartizione_Importi";
import LABEL_EXCEL_RIPARTIZIONE from "@salesforce/label/c.AQP_PC_Excel_Ripartizione_Importi";

// Data Richiesta: 20260410 - 20260410_Revisione Testi MyAQP_10042026.md - Item 5
import LABEL_RIF_TITLE from "@salesforce/label/c.AQP_PC_RIF_Title";
import LABEL_RIF_SUBTITLE from "@salesforce/label/c.AQP_PC_RIF_Subtitle";
import LABEL_RIF_UPDATE_NOTICE from "@salesforce/label/c.AQP_PC_RIF_Update_Notice";
import LABEL_RIF_BODY_1 from "@salesforce/label/c.AQP_PC_RIF_Body_1";
import LABEL_RIF_TARIFFE_LABEL from "@salesforce/label/c.AQP_PC_RIF_Tariffe_Label";
import LABEL_RIF_BODY_2 from "@salesforce/label/c.AQP_PC_RIF_Body_2";
import LABEL_RIF_REQUIREMENTS_TITLE from "@salesforce/label/c.AQP_PC_RIF_Requirements_Title";
import LABEL_RIF_REQUIREMENT_1 from "@salesforce/label/c.AQP_PC_RIF_Requirement_1";
import LABEL_RIF_REQUIREMENT_2 from "@salesforce/label/c.AQP_PC_RIF_Requirement_2";
import LABEL_RIF_REQUIREMENT_3 from "@salesforce/label/c.AQP_PC_RIF_Requirement_3";
import LABEL_RIF_REQUIREMENT_4 from "@salesforce/label/c.AQP_PC_RIF_Requirement_4";
import LABEL_RIF_REQUIREMENT_5 from "@salesforce/label/c.AQP_PC_RIF_Requirement_5";
import LABEL_RIF_REQUIREMENT_6 from "@salesforce/label/c.AQP_PC_RIF_Requirement_6";
import LABEL_RIF_ATTENTION from "@salesforce/label/c.AQP_PC_RIF_Attention";
import LABEL_RIF_DOWNLOAD_INTRO from "@salesforce/label/c.AQP_PC_RIF_Download_Intro";
import LABEL_RIF_DISCLAIMER from "@salesforce/label/c.AQP_PC_RIF_Disclaimer";
import LABEL_RIF_GROUP_1_TITLE from "@salesforce/label/c.AQP_PC_RIF_Group_1_Title";
import LABEL_RIF_GROUP_2_TITLE from "@salesforce/label/c.AQP_PC_RIF_Group_2_Title";
import LABEL_RIF_GROUP_3_TITLE from "@salesforce/label/c.AQP_PC_RIF_Group_3_Title";
import LABEL_RIF_GROUP_4_TITLE from "@salesforce/label/c.AQP_PC_RIF_Group_4_Title";
import LABEL_RIF_LINK_1 from "@salesforce/label/c.AQP_PC_RIF_Link_1_Label";
import LABEL_RIF_LINK_2 from "@salesforce/label/c.AQP_PC_RIF_Link_2_Label";
import LABEL_RIF_LINK_3 from "@salesforce/label/c.AQP_PC_RIF_Link_3_Label";
import LABEL_RIF_LINK_4 from "@salesforce/label/c.AQP_PC_RIF_Link_4_Label";
import LABEL_RIF_LINK_5 from "@salesforce/label/c.AQP_PC_RIF_Link_5_Label";
import LABEL_RIF_LINK_6 from "@salesforce/label/c.AQP_PC_RIF_Link_6_Label";
import LABEL_RIF_URL_1 from "@salesforce/label/c.AQP_PC_Excel_Ripartizione_Importi1";
import LABEL_RIF_URL_2 from "@salesforce/label/c.AQP_PC_Excel_Ripartizione_Importi2";
import LABEL_RIF_URL_3 from "@salesforce/label/c.AQP_PC_Excel_Ripartizione_Importi3";
import LABEL_RIF_URL_4 from "@salesforce/label/c.AQP_PC_Excel_Ripartizione_Importi4";
import LABEL_RIF_URL_5 from "@salesforce/label/c.AQP_PC_Excel_Ripartizione_Importi5";
import LABEL_RIF_URL_6 from "@salesforce/label/c.AQP_PC_Excel_Ripartizione_Importi6";

import calcolaRipartizione from "@salesforce/apex/AQP_PC_RipartizioneImportiController.calcolaRipartizioneImporti";
import TelephonySettingsComponent from "@salesforce/schema/ConversationVendorInfo.TelephonySettingsComponent";
import ThemeSaturation from "@salesforce/schema/PromptVersion.ThemeSaturation";

export default class AQP_PC_RipartizioneImporti extends LightningElement {
  labels = {
    backButton: LABEL_BACK_BUTTON,
    nextButton: LABEL_NEXT_BUTTON,
    spinnerTitle: LABEL_SPINNER_TITLE,
    spinnerMessage: LABEL_SPINNER_MESSAGE,
    enterContractualDataForm: LABEL_ENTER_CONTRACTUAL_DATA_FORM,
    editContractualData: LABEL_EDIT_CONTRACTUAL_DATA,
    breakdownBilledAmount: LABEL_BREAKDOWN_BILLED_AMOUNT,
    messaggioInformativo: LABEL_MESSAGGIO_INFORMATIVO,
    enterDataBreakdownAmount: LABEL_ENTER_DATA_BREAKDOWN_AMOUNT,
    lorem: LABEL_LOREM,
    apulia: LABEL_APULIA,
    campania: LABEL_CAMPANIA,
    yes: LABEL_YES,
    no: LABEL_NO,
    residentialDomestic: LABEL_RESIDENTIAL_DOMESTIC,
    nonResidentialDomestic: LABEL_NON_RESIDENTIAL_DOMESTIC,
    condominiumDomestic: LABEL_CONDOMINIUM_DOMESTIC,
    actual: LABEL_ACTUAL,
    estimated: LABEL_ESTIMATED,
    taxableAmountReducedRate: LABEL_TAXABLE_AMOUNT_REDUCTED_RATE,
    taxableAmountStandardRate: LABEL_TAXABLE_AMOUNT_STANDARD_RATE,
    taxableAmount1: LABEL_TAXABLE_AMOUNT_1,
    taxableAmount2: LABEL_TAXABLE_AMOUNT_2,
    taxableAmount3: LABEL_TAXABLE_AMOUNT_3,
    taxableTotalWater: LABEL_TAXABLE_TOTAL_WATER,
    taxableSewerAmount: LABEL_TAXABLE_SEWER_AMOUNT,
    taxableTreatmentAmount: LABEL_TAXABLE_TRATMENT_AMOUNT,
    taxableUI: LABEL_TAXABLE_UI,
    taxableFixedCharges: LABEL_TAXABLE_FIXED_CHARGES,
    totalTaxable: LABEL_TOTAL_TAXABLE,
    totalTaxableVat: LABEL_TOTAL_TAXABLE_VAT,
    enterRegion: LABEL_ENTER_REGION,
    enterStartDate: LABEL_ENTER_START_DATE,
    enterEndDate: LABEL_ENTER_END_DATE,
    validationStartEndDate: LABEL_VALIDATION_START_END_DATE,
    validationCalendarYear: LABEL_VALIDATION_CALENDAR_YEAR,
    enterUsageType: LABEL_ENTER_USAGE_TYPE,
    indicateSeverageAvaible: LABEL_INDICATE_SEVERAGE_AVAIABLE,
    enterHousingUnits: LABEL_ENTER_HOUSING_UNITS,
    enter1HouseUnit: LABEL_ENTER_1_HOUSE_UNIT,
    enterUsageTypeToCalculateUnits: LABEL_ENTER_USAGE_TYPE_TO_CALCULATE_UNITS,
    notPossibleMore8HousingUnits: LABEL_NOT_POSSIBLE_MORE_8_HOUSING_UNITS,
    toastWarning: LABEL_TOAST_WARNING,
    toastError: LABEL_TOAST_ERROR,
    householdMemberMustBe1: LABEL_HOUSEHOLD_MEMBER_MUST_BE_1,
    errorRequest: LABEL_ERROR_REQUEST,
    region: LABEL_REGION,
    regionPlaceholder: LABEL_REGION_PLACEHOLDER,
    usageType: LABEL_USAGE_TYPE,
    usageTypePlaceHolder: LABEL_USAGE_TYPE_PLACE_HOLDER,
    periodReferenceStart: LABEL_PERIOD_REFERENCE_START,
    periodReferenceEnd: LABEL_PERIOD_REFERENCE_END,
    sewerageService: LABEL_SEWERAGE_SERVICE,
    sewerageServicePlaceholder: LABEL_SEVERAGE_SERVICE_PLACEHOLDER,
    numberContractualUnits: LABEL_NUMBER_CONTRACTUAL_UNITS,
    form: LABEL_FORM,
    firstNameLastNameReference: LABEL_FIRSTNAME_LASTNAME_REFERENCE,
    numberHousehold: LABEL_NUMBER_HOUSEHOLD,
    consumption: LABEL_CONSUMPTION,
    readingType: LABEL_READING_TYPE,
    readingTypePlaceholder: LABEL_READING_TYPE_PLACEHOLDER,
    calculateAmountAllocation: LABEL_CALCULATE_AMOUNT_ALLOCATION,
    total: LABEL_TOTAL,
    totalVat: LABEL_TOTAL_VAT,
    editEnteredData: LABEL_EDIT_ENTERD_DATA,
    performNewAllocation: LABEL_PERFORM_NEW_ALLOCATION,
    notFilled: LABEL_NOT_FILLED,
    testoExcelRipartizione: LABEL_TESTO_EXCEL_RIPARTIZIONE,
    linkExcelRipartizione: LABEL_EXCEL_RIPARTIZIONE,
    // Data Richiesta: 20260410 - 20260410_Revisione Testi MyAQP_10042026.md - Item 5
    rifTitle: LABEL_RIF_TITLE,
    rifSubtitle: LABEL_RIF_SUBTITLE,
    rifUpdateNotice: LABEL_RIF_UPDATE_NOTICE,
    rifBody1: LABEL_RIF_BODY_1,
    rifTariffeLabel: LABEL_RIF_TARIFFE_LABEL,
    rifBody2: LABEL_RIF_BODY_2,
    rifRequirementsTitle: LABEL_RIF_REQUIREMENTS_TITLE,
    rifRequirement1: LABEL_RIF_REQUIREMENT_1,
    rifRequirement2: LABEL_RIF_REQUIREMENT_2,
    rifRequirement3: LABEL_RIF_REQUIREMENT_3,
    rifRequirement4: LABEL_RIF_REQUIREMENT_4,
    rifRequirement5: LABEL_RIF_REQUIREMENT_5,
    rifRequirement6: LABEL_RIF_REQUIREMENT_6,
    rifAttention: LABEL_RIF_ATTENTION,
    rifDownloadIntro: LABEL_RIF_DOWNLOAD_INTRO,
    rifDisclaimer: LABEL_RIF_DISCLAIMER
  };

  // Data Richiesta: 20260410 - 20260410_Revisione Testi MyAQP_10042026.md - Item 5
  tariffeUrl = "https://www.aqp.it/clienti/tariffeefatture";

  get downloadGroups() {
    return [
      {
        id: "group-1",
        title: LABEL_RIF_GROUP_1_TITLE,
        links: [
          { id: "link-1", label: LABEL_RIF_LINK_1, url: LABEL_RIF_URL_1 },
          { id: "link-2", label: LABEL_RIF_LINK_2, url: LABEL_RIF_URL_2 }
        ]
      },
      {
        id: "group-2",
        title: LABEL_RIF_GROUP_2_TITLE,
        links: [
          { id: "link-3", label: LABEL_RIF_LINK_3, url: LABEL_RIF_URL_3 },
          { id: "link-4", label: LABEL_RIF_LINK_4, url: LABEL_RIF_URL_4 }
        ]
      },
      {
        id: "group-3",
        title: LABEL_RIF_GROUP_3_TITLE,
        links: [{ id: "link-5", label: LABEL_RIF_LINK_5, url: LABEL_RIF_URL_5 }]
      },
      {
        id: "group-4",
        title: LABEL_RIF_GROUP_4_TITLE,
        links: [{ id: "link-6", label: LABEL_RIF_LINK_6, url: LABEL_RIF_URL_6 }]
      }
    ];
  }

  showModuliContrattualiForm = false;
  get disabledInput() {
    return this.showModuliContrattualiForm;
  }

  get insertDataButtonLabel() {
    return !this.showModuliContrattualiForm
      ? this.labels.enterContractualDataForm
      : this.labels.editContractualData;
  }

  formTitle = this.labels.breakdownBilledAmount;
  messaggioInformativo = this.labels.messaggioInformativo;
  formPill = this.labels.breakdownBilledAmount;
  formSubTitle = this.labels.enterDataBreakdownAmount;
  formSubline = this.labels.lorem;
  forms = [];

  vfPageUrl = withVfPagePath("AQP_PC_LoginReCaptchaV3_VP");
  CF_REGEX =
    /^[A-Z]{6}\d{2}[A-EHLMPRST](?:0[1-9]|[12]\d|3[01]|4[1-9]|[56]\d|7[01])[A-Z]\d{3}[A-Z]$/i;

  //INPUT
  get optionsRegioni() {
    return [
      { label: this.labels.apulia, value: "Puglia" },
      { label: this.labels.campania, value: "Campania" }
    ];
  }

  get optionsServizioFognatura() {
    return [
      { label: this.labels.yes, value: "SI" },
      { label: this.labels.no, value: "NO" }
    ];
  }

  get optionsTipologiaUso() {
    return [
      { label: this.labels.residentialDomestic, value: "Residente" },
      {
        label: this.labels.nonResidentialDomestic,
        value: "Domestico"
      },
      {
        label: this.labels.condominiumDomestic,
        value: "Condominiale"
      }
    ];
  }
  get optionsTipoLettura() {
    return [
      { label: this.labels.actual, value: "Reale" },
      { label: this.labels.estimated, value: "Stimata" }
    ];
  }

  fields = [
    {
      label: this.labels.taxableAmountReducedRate,
      name: "imponibileTariffaAgevolata"
    },
    {
      label: this.labels.taxableAmountStandardRate,
      name: "imponibileTariffaBase"
    },
    { label: this.labels.taxableAmount1, name: "imponibilePrimaEccedenza" },
    {
      label: this.labels.taxableAmount2,
      name: "imponibileSecondaEccedenza"
    },
    {
      label: this.labels.taxableAmount3,
      name: "imponibileTerzaEccedenza"
    },
    { label: this.labels.taxableTotalWater, name: "totaleImponibileAcqua" },
    { label: this.labels.taxableSewerAmount, name: "imponibileFogna" },
    {
      label: this.labels.taxableTreatmentAmount,
      name: "imponibileDepurazione"
    },
    { label: this.labels.taxableUI, name: "imponibileUI" },
    { label: this.labels.taxableFixedCharges, name: "imponibileQuoteFisse" },
    { label: this.labels.totalTaxable, name: "imponibileTotaleModulo" },
    { label: this.labels.totalTaxableVat, name: "importoTotaleConIvaModulo" }
  ];

  get cards() {
    const list = this.risultatiModuli || [];
    return list.map((mod) => ({
      key: mod.idModulo,
      title: "Modulo " + mod.idModulo,
      rows: this.fields.map((f) => ({
        key: f.name,
        label: f.label,
        value: mod[f.name]
      }))
    }));
  }

  regioneValue;
  tipologiaUsoValue;
  dataDalValue;
  dataAlValue;
  servizioFognaturaValue;
  numeroModuliContrattualiValue;
  showResultRipartizione = false;
  isLoading = false;

  moduloContrattualeForm = [];
  moduloContrattualeTotal = {
    startingDate: "",
    endDate: "",
    regione: "",
    tipologiaUso: "",
    servizioFognatura: "",
    numeroModuliContrattuali: ""
  };

  async connectedCallback() {}

  isMobileWebView() {
    const userAgent = navigator.userAgent || "";
    const isAndroidWebView =
      /Android/i.test(userAgent) && /\bwv\b/i.test(userAgent);
    const isiOSDevice = /iPhone|iPad|iPod/i.test(userAgent);
    const isiOSWebView = isiOSDevice && !/Safari/i.test(userAgent);
    return isAndroidWebView || isiOSWebView;
  }

  handleDownloadExcel(event) {
    event.preventDefault();
    const downloadUrl = this.labels.linkExcelRipartizione;
    if (this.checkIsNullField(downloadUrl)) {
      this.showLwrToast(this.labels.toastError, this.labels.errorRequest, "error");
      return;
    }

    if (this.isMobileWebView()) {
      // WebView often blocks target=_blank and the download attribute.
      window.location.assign(downloadUrl);
      return;
    }

    window.open(downloadUrl, "_blank");
  }

  checkIsNullField(fieldValue) {
    return fieldValue === null || fieldValue === undefined || fieldValue === "";
  }
    showLwrToast() {
        showCentralizedToast(this, ...arguments);
        return;
    }

  handleIframeLoaded() {
    // console.log("Iframe caricato");
  }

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

  handleRegioniChange(event) {
    this.regioneValue = event.detail.value;
    this.moduloContrattualeTotal.regione = this.regioneValue;
  }

  handleTipologiaUsoChange(event) {
    this.tipologiaUsoValue = event.detail.value;
    this.moduloContrattualeTotal.tipologiaUso = this.tipologiaUsoValue;
  }

  handleFognaturaChange(event) {
    this.servizioFognaturaValue = event.detail.value;
    this.moduloContrattualeTotal.servizioFognatura =
      this.servizioFognaturaValue;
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

  getMainFormData() {
    this.resetValidations();
    let validatedForm = true;

    const regioneCmp = this.template.querySelector("[data-id='regioneInput']");
    if (regioneCmp) {
      if (this.checkIsNullField(this.regioneValue)) {
        regioneCmp?.setCustomValidity(this.labels.enterRegion);
        regioneCmp?.reportValidity();
        validatedForm = false;
      }
    }

    const dataDalCmp = this.template.querySelector("[data-id='dataDalInput']");
    if (dataDalCmp) {
      this.dataDalValue = dataDalCmp.value;
      if (this.checkIsNullField(this.dataDalValue)) {
        dataDalCmp?.setCustomValidity(this.labels.enterStartDate);
        dataDalCmp?.reportValidity();
        validatedForm = false;
      }
    }

    const dataAlCmp = this.template.querySelector("[data-id='dataAlInput']");
    if (dataAlCmp) {
      this.dataAlValue = dataAlCmp.value;
      if (this.checkIsNullField(this.dataAlValue)) {
        dataAlCmp?.setCustomValidity(this.labels.enterEndDate);
        dataAlCmp?.reportValidity();
        validatedForm = false;
      }
    }

    //GESTISCO LE DATE:
    if (this.dataDalValue && this.dataAlValue) {
      const start = new Date(this.dataDalValue);
      const end = new Date(this.dataAlValue);

      if (end < start) {
        dataAlCmp?.setCustomValidity(this.labels.validationStartEndDate);
        dataAlCmp?.reportValidity();
        validatedForm = false;
      }

      if (start.getFullYear() !== end.getFullYear()) {
        dataDalCmp?.setCustomValidity(this.labels.validationCalendarYear);
        dataDalCmp?.reportValidity();

        dataAlCmp?.setCustomValidity(this.labels.validationCalendarYear);
        dataAlCmp?.reportValidity();
        return;
      }
    }

    const tipologiaUsoCmp = this.template.querySelector(
      "[data-id='tipologiaUsoInput']"
    );
    if (tipologiaUsoCmp) {
      if (this.checkIsNullField(this.tipologiaUsoValue)) {
        tipologiaUsoCmp?.setCustomValidity(this.labels.enterUsageType);
        tipologiaUsoCmp?.reportValidity();
        validatedForm = false;
      }
    }

    const servizioFognaturaCmp = this.template.querySelector(
      "[data-id='servizioFognaturaInput']"
    );
    if (servizioFognaturaCmp) {
      if (this.checkIsNullField(this.servizioFognaturaValue)) {
        servizioFognaturaCmp?.setCustomValidity(
          this.labels.indicateSeverageAvaible
        );
        servizioFognaturaCmp?.reportValidity();
        validatedForm = false;
      }
    }

    const numeroModuliCmp = this.template.querySelector(
      "[data-id='numeroModuliContrattualiInput']"
    );
    if (numeroModuliCmp) {
      console.log("USO ", this.tipologiaUsoValue);
      console.log("NumeroModuli ", parseInt(numeroModuliCmp.value));

      if (this.checkIsNullField(numeroModuliCmp.value)) {
        numeroModuliCmp?.setCustomValidity(this.labels.enterHousingUnits);
        numeroModuliCmp?.reportValidity();
        validatedForm = false;
      } else if (parseInt(numeroModuliCmp.value) < 1) {
        numeroModuliCmp?.setCustomValidity(this.labels.enter1HouseUnit);
        numeroModuliCmp?.reportValidity();
        validatedForm = false;
      } else if (this.checkIsNullField(this.tipologiaUsoValue)) {
        numeroModuliCmp?.setCustomValidity(
          this.labels.enterUsageTypeToCalculateUnits
        );
        numeroModuliCmp?.reportValidity();
        validatedForm = false;
      } else if (
        (this.tipologiaUsoValue === "Residente" ||
          this.tipologiaUsoValue === "Domestico") &&
        parseInt(numeroModuliCmp.value) > 8
      ) {
        numeroModuliCmp?.setCustomValidity(
          this.labels.notPossibleMore8HousingUnits
        );
        numeroModuliCmp?.reportValidity();
        validatedForm = false;
      } else {
        this.numeroModuliContrattualiValue = parseInt(numeroModuliCmp.value);

        if (this.numeroModuliContrattualiValue > 0) {
          this.moduloContrattualeForm = [];
          for (let i = 0; i < this.numeroModuliContrattualiValue; i++) {
            this.moduloContrattualeForm.push({
              Id: i + 1,
              nomeCognome: null,
              numeroComponentiNucleo: null,
              consumoMetriCubi: null,
              tipoLettura: null
            });
          }
        }
      }
    }

    return validatedForm;
  }

  handleModuliContrattualiClick(event) {
    const validationPassed = this.getMainFormData();
    if (validationPassed) {
      this.showModuliContrattualiForm = !this.showModuliContrattualiForm;
    }
  }

  handleInputChange(event) {
    const Id = parseInt(event.target.dataset.id);
    const field = event.target.dataset.field;
    const value = event.target.value;

    //CONTROLLO DOMESTICO NON RESIDENTE
    if (
      field === "numeroComponentiNucleo" &&
      this.tipologiaUsoValue === "Domestico" &&
      parseInt(value) > 1
    ) {
      event.target.value = null;
      this.showLwrToast(
        this.labels.toastWarning,
        this.labels.householdMemberMustBe1,
        "warning"
      );
      return;
    }

    this.moduloContrattualeForm = this.moduloContrattualeForm.map((f) =>
      f.Id === Id ? { ...f, [field]: value } : f
    );
  }

  risultatiModuli;
  imponibileTotale;
  totaleConIva;
  async calcolaRipartizioneImporti() {
    const inputs = [
      ...this.template.querySelectorAll("lightning-input, lightning-combobox")
    ];

    let firstInvalid = null;
    let invalidMessages = [];

    const allValid = inputs.every((i) => {
      const valid = i.reportValidity();
      if (!valid) {
        if (!firstInvalid) {
          firstInvalid = i;
          const moduleId = i.dataset.id;
          const fieldLabel = i.dataset.label;
          const messageMissingField =
            this.labels.form +
            moduleId +
            ": " +
            fieldLabel +
            " " +
            this.labels.notFilled;
          invalidMessages.push(messageMissingField);
        }
      }
      return valid;
    });

    if (!allValid) {
      firstInvalid?.scrollIntoView({
        behavior: "smooth",
        block: "center"
      });

      this.showLwrToast(this.labels.toastWarning, invalidMessages, "error");
      return;
    }

    try {
      await this.withLoading(async () => {
        const ripartizioneReturn = await calcolaRipartizione({
          inputDati: JSON.stringify(this.moduloContrattualeTotal),
          payloadModuliContrattuali: JSON.stringify(this.moduloContrattualeForm)
        });

        const result = JSON.parse(JSON.stringify(ripartizioneReturn));

        this.risultatiModuli = result?.ripartizioneModuliList || [];
        this.imponibileTotale = result?.imponibileTotale;
        this.totaleConIva = result?.importoTotaleConIva;
        this.showResultRipartizione = true;
        //START 03/12/2025 AM - U126
        this.scrollTopOfThePage();
        //END 03/12/2025 AM - U126
      });
    } catch (error) {
      console.error(error);
      this.showLwrToast(
        this.labels.toastError,
        this.labels.errorRequest,
        "error"
      );
    }
  }

  //START 03/12/2025 AM - U126
  scrollTopOfThePage() {
    window.scrollTo({
      top: 0,
      behavior: "smooth"
    });
  }
  //END 03/12/2025 AM - U126

  changeRipartizione() {
    this.showResultRipartizione = false;
    this.showModuliContrattualiForm = true;
    this.risultatiModuli = [];
    this.imponibileTotale = null;
    this.totaleConIva = null;
  }

  restartRipartizione() {
    this.showResultRipartizione = false;
    this.showModuliContrattualiForm = !this.showModuliContrattualiForm;
    this.risultatiModuli = [];
    this.imponibileTotale = null;
    this.totaleConIva = null;
    this.numeroModuliContrattualiValue = null;
    this.servizioFognaturaValue = null;
    this.dataAlValue = null;
    this.dataDalValue = null;
    this.tipologiaUsoValue = null;
    this.regioneValue = null;
  }
}