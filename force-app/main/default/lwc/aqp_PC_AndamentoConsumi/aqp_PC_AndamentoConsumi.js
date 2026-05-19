import { LightningElement } from "lwc";
import getBpList from "@salesforce/apex/AQP_PC_ProcessiController.getCustomerBpList";
import getContractList from "@salesforce/apex/AQP_PC_ProcessiController.getCustomerContractList";
import Toast from "lightning/toast";
import callGetLetture from "@salesforce/apex/AQP_TL_GetLetture.callGetLetture";

/** LABELS riuso */
import LABEL_CONTRACT_CHANGE_BUTTON from "@salesforce/label/c.AQP_PC_Button_Modifica_Contratto";
import LABEL_BACK_BUTTON from "@salesforce/label/c.AQP_PC_Button_Indietro";
import LABEL_NEXT_BUTTON from "@salesforce/label/c.AQP_PC_Button_Avanti";
import LABEL_SPINNER_TITLE from "@salesforce/label/c.AQP_PC_Spinner_Title";
import LABEL_SPINNER_MESSAGE from "@salesforce/label/c.AQP_PC_Spinner_Message";
import LABEL_TOAST_TITLE_WARNING from "@salesforce/label/c.AQP_PC_Toast_Title_Warning";
import LABEL_TOAST_SELECT_BP_WARNING from "@salesforce/label/c.AQP_PC_Select_BP_Message";
import LABEL_INFO_NO_BP from "@salesforce/label/c.AQP_PC_No_Bp_Message";
import LABEL_INFO_BP_ERROR from "@salesforce/label/c.AQP_PC_BP_Error";
import LABEL_INFO_NO_CONTRACT from "@salesforce/label/c.AQP_PC_No_Contract_Message";
import LABEL_INFO_CONTRACT_ERROR from "@salesforce/label/c.AQP_PC_Contract_Error";
import LABEL_ASSOCIA_BP_MESSAGE from "@salesforce/label/c.AQP_PC_Associa_BP_Message";
import LABEL_CONSUMPTION_TITLE from "@salesforce/label/c.AQP_PC_AndamentoConsumi_Title";
import LABEL_CONSUMPTION_SUBTITLE from "@salesforce/label/c.AQP_PC_AFCons_Subtitle";
import LABEL_CONSUMPTION_STEP_CONTRACT_SELECTION from "@salesforce/label/c.AQP_PC_AndamentoConsumi_Step_ContractSelection";
import LABEL_CONSUMPTION_STEP_SEARCH_CONSUMPTIONS from "@salesforce/label/c.AQP_PC_AndamentoConsumi_Step_SearchConsumptions";
import LABEL_CONSUMPTION_STEP_VISUALIZATION from "@salesforce/label/c.AQP_PC_AndamentoConsumi_Step_Visualization";
import LABEL_CONSUMPTION_STEP_SELECT_BP_CONTRACT from "@salesforce/label/c.AQP_PC_AndamentoConsumi_Step_SelectBpContract";
import LABEL_CONSUMPTION_STEP_SELECT_RANGE from "@salesforce/label/c.AQP_PC_AndamentoConsumi_Step_SelectRange";
import LABEL_CONSUMPTION_STEP_RECAP from "@salesforce/label/c.AQP_PC_AndamentoConsumi_Step_Recap";
import LABEL_CONSUMPTION_CONTINUE from "@salesforce/label/c.AQP_PC_AndamentoConsumi_Button_Continue";
import LABEL_CONSUMPTION_SEARCH from "@salesforce/label/c.AQP_PC_AndamentoConsumi_Button_Search";
import LABEL_CONSUMPTION_NO_ADDRESS from "@salesforce/label/c.AQP_PC_AndamentoConsumi_NoAddress";
import LABEL_CONSUMPTION_NAME from "@salesforce/label/c.AQP_PC_AndamentoConsumi_Label_Name";
import LABEL_CONSUMPTION_RESIDENCE_ADDRESS from "@salesforce/label/c.AQP_PC_AndamentoConsumi_Label_ResidenceAddress";
import LABEL_CONSUMPTION_SELECT_BP from "@salesforce/label/c.AQP_PC_AndamentoConsumi_Button_SelectBp";
import LABEL_CONSUMPTION_CONTRACT_PREFIX from "@salesforce/label/c.AQP_PC_AndamentoConsumi_ContractPrefix";
import LABEL_CONSUMPTION_SUPPLY_ADDRESS_PREFIX from "@salesforce/label/c.AQP_PC_AndamentoConsumi_SupplyAddressPrefix";
import LABEL_CONSUMPTION_TAX_CODE from "@salesforce/label/c.AQP_PC_AndamentoConsumi_Label_TaxCode";
import LABEL_CONSUMPTION_VAT_NUMBER from "@salesforce/label/c.AQP_PC_AndamentoConsumi_Label_VatNumber";
import LABEL_CONTRACT_LABEL from "@salesforce/label/c.AQP_PC_Label_Contratto";
import LABEL_DATE_START from "@salesforce/label/c.AQP_PC_AFCons_DateStart";
import LABEL_DATE_END from "@salesforce/label/c.AQP_PC_AFCons_DateEnd";
import LABEL_CURRENT_SELECTION from "@salesforce/label/c.AQP_PC_AFCons_CurrentSelection";
import LABEL_CUSTOMER_CODE from "@salesforce/label/c.AQP_PC_AFCons_CustomerCode";
import LABEL_BP_CODE from "@salesforce/label/c.AQP_PC_AFCons_BpCode";
import LABEL_SUPPLY_ADDRESS from "@salesforce/label/c.AQP_PC_AFCons_SupplyAddress";
import LABEL_CONTRACT_NUMBER from "@salesforce/label/c.AQP_PC_AFCons_ContractNumber";
import LABEL_READINGS_ERROR from "@salesforce/label/c.AQP_PC_AFCons_Error_GetReadings";
import LABEL_BOTH_DATES_REQUIRED from "@salesforce/label/c.AQP_PC_AFCons_Validation_BothDates";

export default class Aqp_PC_AndamentoConsumi extends LightningElement {
    /** HEADER (compatibilitÃ ) */
    formTitle = LABEL_CONSUMPTION_TITLE;
    pathStepOneLabel = LABEL_CONSUMPTION_STEP_CONTRACT_SELECTION;
    pathStepTwoLabel = LABEL_CONSUMPTION_STEP_SEARCH_CONSUMPTIONS;
    pathStepThreeLabel = LABEL_CONSUMPTION_STEP_VISUALIZATION;

    /** LABELS */
    labels = {
        changeContractButton: LABEL_CONTRACT_CHANGE_BUTTON,
        backButton: LABEL_BACK_BUTTON,
        nextButton: LABEL_NEXT_BUTTON,
        spinnerTitle: LABEL_SPINNER_TITLE,
        spinnerMessage: LABEL_SPINNER_MESSAGE,
        toastTitleWarning: LABEL_TOAST_TITLE_WARNING,
        selectBpWarning: LABEL_TOAST_SELECT_BP_WARNING,
        noBpMessage: LABEL_INFO_NO_BP,
        bpRetrieveError: LABEL_INFO_BP_ERROR,
        noContractMessage: LABEL_INFO_NO_CONTRACT,
        contractRetrieveError: LABEL_INFO_CONTRACT_ERROR,
        associaBpMessage: LABEL_ASSOCIA_BP_MESSAGE,
        pageTitle: LABEL_CONSUMPTION_TITLE,
        pageSubtitle: LABEL_CONSUMPTION_SUBTITLE,
        stepContractSelection: LABEL_CONSUMPTION_STEP_CONTRACT_SELECTION,
        stepSearchConsumptions: LABEL_CONSUMPTION_STEP_SEARCH_CONSUMPTIONS,
        stepVisualization: LABEL_CONSUMPTION_STEP_VISUALIZATION,
        stepSelectBpContract: LABEL_CONSUMPTION_STEP_SELECT_BP_CONTRACT,
        stepSelectRange: LABEL_CONSUMPTION_STEP_SELECT_RANGE,
        stepRecap: LABEL_CONSUMPTION_STEP_RECAP,
        continueButton: LABEL_CONSUMPTION_CONTINUE,
        searchButton: LABEL_CONSUMPTION_SEARCH,
        noAddressLabel: LABEL_CONSUMPTION_NO_ADDRESS,
        nameLabel: LABEL_CONSUMPTION_NAME,
        residenceAddressLabel: LABEL_CONSUMPTION_RESIDENCE_ADDRESS,
        selectBpLabel: LABEL_CONSUMPTION_SELECT_BP,
        contractPrefix: LABEL_CONSUMPTION_CONTRACT_PREFIX,
        supplyAddressPrefix: LABEL_CONSUMPTION_SUPPLY_ADDRESS_PREFIX,
        taxCodeLabel: LABEL_CONSUMPTION_TAX_CODE,
        vatNumberLabel: LABEL_CONSUMPTION_VAT_NUMBER,
        dateStart: LABEL_DATE_START,
        dateEnd: LABEL_DATE_END,
        contractLabel: LABEL_CONTRACT_LABEL,
        currentSelection: LABEL_CURRENT_SELECTION,
        customerCode: LABEL_CUSTOMER_CODE,
        bpCodeLabel: LABEL_BP_CODE,
        contractNumberLabel: LABEL_CONTRACT_NUMBER,
        supplyAddressLabel: LABEL_SUPPLY_ADDRESS,
        readingsError: LABEL_READINGS_ERROR,
        bothDatesRequired: LABEL_BOTH_DATES_REQUIRED
    };

    /** STATO */
    compilazioneForm = true;
    isLoading = false;

    /** (compatibilitÃ ) STEP/WIZARD non usati in UI */
    currentStep = 1;
    lastStep = 3;
    get currentStepValue() {
        return String(this.currentStep);
    }
    get mockData() {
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
        return false;
    }
    get stepTitle() {
        if (this.isFirstStep) return this.labels.stepSelectBpContract;
        if (this.isSecondStep) return this.labels.stepSelectRange;
        if (this.isThirdStep) return this.labels.stepRecap;
        return "";
    }

    /** NUOVO: controllo schermate */
    isDateScreen = false; // false = scelta contratto; true = date + grafico

    get isBpSelectionMode() {
        return !this.bpId;
    }

    get isContractSelectionMode() {
        return !!this.bpId && !this.contractId;
    }

    /** BOTTONI FOOTER (compatibilitÃ ) */
    isNextDisabled = false;
    isPreviousDisabled = false;
    buttonNextLabel = this.labels?.nextButton;

    /** DATI SELEZIONE */
    noRecordFound = false;
    noRecordMessage = this.labels.noBpMessage;
    associaBp = false;
    reselectBp = false;

    bpList = [];
    contractSObjectList = [];
    bpInput;
    bpId;
    bpCode;
    contractInput;
    contractId;
    contractCode;
    caId;

    /** FILTRO & GRAFICO */
    startDate; // 'YYYY-MM-DD'
    endDate; // 'YYYY-MM-DD'
    showGraph = false;

    /** PAYLOAD per il grafico figlio */
    consumiPayload = { Consumi: [] };

    /** ---------------- CONNECTED CALLBACK: genera mock casuali 2024â€“2025 ---------------- */
    async connectedCallback() {
        this.isLoading = true;
        if (!this.startDate) {
            this.startDate = this._defaultStartDateYmd();
        }
        try {
            await this.getBusinessPartnerInfo();
            // Mock payload consumi (mÂ³): il figlio ha mock disabilitato, quindi usa questi dati
            this.consumiPayload = {
                Consumi: this._randomConsumiBetween("2024-01-01", "2025-12-31", 140)
            };
        } catch (e) {
            // swallow
        } finally {
            this.isLoading = false;
        }
    }

    /** ------------------- BP & Contratti ------------------- */
    async getBusinessPartnerInfo() {
        this.noRecordFound = false;
        this.isLoading = true;
        return getBpList({})
            .then(async (result) => {
                if (result?.length > 0) {
                    const tempAccountList = result.map((acc) => ({
                        id: acc.Id,
                        code: acc.AQP_Business_Partner__c,
                        recordTitle: { label: this.labels.bpCodeLabel, value: acc.AQP_Business_Partner__c },
                        recordSubTitle: { label: this.labels.nameLabel, value: acc.Name },
                        recordFields: [
                            {
                                label: this.labels.residenceAddressLabel,
                                value: acc?.vlocity_cmt__PremisesId__r?.Name || this.labels.noAddressLabel
                            },

                            { label: this.labels.taxCodeLabel, value: acc.AQP_Codice_Fiscale__c },
                            { label: this.labels.vatNumberLabel, value: acc.AQP_Partita_Iva__c }
                        ],
                        showFooter: true,
                        footer: { label: this.labels.selectBpLabel, value: acc.Id }
                    }));

                    this.bpList = tempAccountList;
                    if (this.bpList.length === 1) {
                        this.bpInput = this.bpList[0].id;
                        this.bpId = this.bpList[0].id;
                        this.bpCode = this.bpList[0].code;
                        await this.getContractByBP(this.bpInput);
                    }
                } else {
                    this.noRecordFound = true;
                    this.noRecordMessage = this.labels.noBpMessage;
                    this.associaBp = true;
                }
            })
            .catch(() => {
                this.noRecordFound = true;
                this.noRecordMessage = this.labels.bpRetrieveError;
            })
            .finally(() => {
                this.isLoading = false;
            });
    }

    async getContractByBP(businessPartnerId) {
        this.reselectBp = false;
        this.noRecordFound = false;
        this.isLoading = true;

        return getContractList({ accountId: businessPartnerId })
            .then((result) => {
                if (result?.length > 0) {
                    this.contractSObjectList = result;

                    // Se c'è un solo contratto: autoseleziona e vai direttamente alla schermata Date+Grafico
                    if (result.length === 1) {
                        const only = result[0];
                        this.contractInput = only.Id;
                        this.contractId = only.Id;
                        this.contractCode = only.AQP_Numero_Contratto__c;
                        if (!this.startDate) {
                            this.startDate = this._defaultStartDateYmd();
                        }
                        this.isDateScreen = true;
                        this.showGraph = false;
                    }
                } else {
                    this.noRecordFound = true;
                    this.noRecordMessage = this.labels.noContractMessage;
                    this.reselectBp = true;
                }
            })
            .catch(() => {
                this.reselectBp = true;
                this.noRecordFound = true;
                this.noRecordMessage = this.labels.contractRetrieveError;
            })
            .finally(() => {
                this.isLoading = false;
            });
    }

    async handleBpSelected(event) {
        this.bpInput = event.detail.id;
        this.bpId = event.detail.id;
        this.bpCode = event.detail.code;
        await this.getContractByBP(this.bpId);
    }

    handleContractSelected(event) {
        const detail = event.detail;
        this.contractInput = detail.id;
        this.contractId = detail.id;
        this.contractCode = detail.numeroContratto;
        if (!this.startDate) {
            this.startDate = this._defaultStartDateYmd();
        }
        this.isDateScreen = true;
        this.showGraph = false;
    }

    handleChangeContractClick = () => {
        this.modificaContratto();
    };

    handleDateChange(event) {
        const { id } = event.target.dataset;
        const value = event.detail?.value ?? event.target.value ?? null;

        if (id === "start") {
            this.startDate = value;
        } else if (id === "end") {
            this.endDate = value;
        }

        event.target.setCustomValidity("");
        event.target.reportValidity();
        this.showGraph = false;
    }

    modificaContratto() {
        this.reselectBp = false;
        this.noRecordFound = false;
        this.contractId = null;
        this.contractInput = null;
        this.showGraph = false;
        this.isDateScreen = false;
    }

    /** =================== CERCA (schermata 2) =================== */
    handleSearchClick = async () => {
        const startCmp = this.template.querySelector("[data-id='start']");
        const endCmp = this.template.querySelector("[data-id='end']");

        const start = startCmp?.value;
        const end = endCmp?.value;

        // reset validazioni UI
        startCmp.setCustomValidity("");
        endCmp.setCustomValidity("");

        // deve esserci un contratto selezionato
        if (!this.contractId) {
            this._toast(this.labels.toastTitleWarning, this.labels.selectBpWarning, "warning");
            this.showGraph = false;
            return;
        }

        // logica:
        // - nessuna data -> chiamata con null/null (nessuna validazione)
        // - una sola data -> validazione
        // - entrambe -> chiamata con le date
        let startParam = null;
        let endParam = null;
        const noDateFilter = !start && !end;

        if (noDateFilter) {
            this.startDate = null;
            this.endDate = null;
            startParam = null;
            endParam = null;
        } else if (start && end) {
            this.startDate = start; // 'YYYY-MM-DD'
            this.endDate = end;
            startParam = this.startDate;
            endParam = this.endDate;
        } else {
            const msg = this.labels.bothDatesRequired;
            if (!start) startCmp.setCustomValidity(msg);
            if (!end) endCmp.setCustomValidity(msg);
            startCmp.reportValidity();
            endCmp.reportValidity();
            this.showGraph = false;
            return;
        }

        this.isLoading = true;
        this.showGraph = false;
        try {
            const resp = await callGetLetture({
                contractCode: this.contractId,
                startDate: startParam, // puÃ² essere null
                endDate: endParam // puÃ² essere null
            });

            const status = (resp?.Status ?? resp?.status ?? "").toString().trim().toUpperCase();
            if (status === "KO") {
                this._toast(this.labels.toastTitleWarning, this.labels.readingsError, "error");
                this.showGraph = false;
                return; // interrompi il flusso: niente payload/grafico
            }

            // costruisco il payload per il grafico
            this._setPayloadFromGetLetture(resp);

            // FIX: se l'utente non ha inserito date, adatto il range del grafico ai dati ricevuti
            if (noDateFilter) {
                const cons = this.consumiPayload?.Consumi || [];
                if (cons.length) {
                    // 'data' Ã¨ 'YYYY-MM-DD' -> ordinamento lessicografico ok
                    const dates = cons.map((x) => x.data).sort();
                    this.startDate = dates[0];
                    this.endDate = dates[dates.length - 1];
                } else {
                    // nessuna lettura: lascio le date null; il figlio mostrerÃ  il suo messaggio
                    this.startDate = null;
                    this.endDate = null;
                }
            }

            this.showGraph = true;
        } catch (e) {
            this._toast(this.labels.toastTitleWarning, this.labels.readingsError, "error");
            this.showGraph = false;
        } finally {
            this.isLoading = false;
        }
    };

    /** =================== UTILITY & TOAST =================== */
    _toast(label, message, variant) {
        Toast.show({ label, message, variant, mode: "dismissible" }, this);
    }

    _randomConsumiBetween(fromYmd, toYmd, n = 120) {
        const start = new Date(`${fromYmd}T00:00:00`);
        const end = new Date(`${toYmd}T00:00:00`);
        const startMs = start.getTime();
        const endMs = end.getTime();
        const out = [];
        for (let i = 0; i < n; i++) {
            const t = startMs + Math.random() * (endMs - startMs);
            const d = new Date(t);
            d.setHours(0, 0, 0, 0);
            const v = +(0.2 + Math.random() * 1.3).toFixed(2); // 0.20â€“1.50 mÂ³
            out.push({ data: d.toISOString().slice(0, 10), valore: v });
        }
        return out;
    }

    // Converte la risposta del servizio nel payload atteso dal grafico
    _setPayloadFromGetLetture(resp) {
        console.log(JSON.stringify(resp.readings));
        const readings = resp?.readings || [];
        this._setPayloadFromReadings(readings);
    }
    // Mappa readings -> { Consumi: [{ data, valore, meterSerialNumber, readingType, ciu }, ...] }
    // dedupe per giorno: tiene la lettura col valore piÃ¹ alto e ne porta i metadati
    _setPayloadFromReadings(readings) {
        const perGiorno = new Map(); // key = 'YYYY-MM-DD' -> { valore, meterSerialNumber, readingType, ciu }

        for (const r of Array.isArray(readings) ? readings : []) {
            const ymd = this._toYMD(r?.readingDate); // normalizza la data al solo giorno
            const val = Number(r?.Reading); // potrebbe arrivare come stringa
            if (!ymd || !Number.isFinite(val)) continue;

            const ms = r?.meterSerialNumber ?? null;
            const rt = r?.readingTypeDesc ?? null;
            const pod = r?.Ciu ?? null;

            const prev = perGiorno.get(ymd);
            if (!prev || val > prev.valore) {
                perGiorno.set(ymd, { valore: val, meterSerialNumber: ms, readingType: rt, ciu: pod });
            }
        }

        const Consumi = Array.from(perGiorno.entries())
            .map(([data, best]) => ({
                data,
                valore: best.valore,
                meterSerialNumber: best.meterSerialNumber,
                readingType: best.readingType,
                ciu: best.ciu
            }))
            .sort((a, b) => a.data.localeCompare(b.data));

        this.consumiPayload = { Consumi };
    }

    // Normalizza una data in 'YYYY-MM-DD'
    _toYMD(d) {
        if (d === 0) return "1970-01-01";
        if (!d) return null;

        // giÃ  ISO "YYYY-MM-DD"
        if (typeof d === "string" && /^\d{4}-\d{2}-\d{2}$/.test(d)) return d;

        // ISO con tempo "YYYY-MM-DD[ T]HH:mm[:ss]"
        if (typeof d === "string" && /^\d{4}-\d{2}-\d{2}[ T]\d{2}:\d{2}(:\d{2})?$/.test(d)) {
            const dt = new Date(d.replace(" ", "T"));
            if (Number.isNaN(dt.getTime())) return null;
            return `${dt.getFullYear()}-${String(dt.getMonth() + 1).padStart(2, "0")}-${String(dt.getDate()).padStart(2, "0")}`;
        }

        // DMY "DD-MM-YYYY[ HH:mm[:ss]]"
        if (typeof d === "string") {
            const m = d.match(/^(\d{2})-(\d{2})-(\d{4})(?:[ T](\d{2}):(\d{2})(?::(\d{2}))?)?$/);
            if (m) {
                const [, DD, MM, YYYY, hh = "00", mm = "00", ss = "00"] = m;
                const dt = new Date(+YYYY, +MM - 1, +DD, +hh, +mm, +ss); // PARSING LOCALE
                if (Number.isNaN(dt.getTime())) return null;
                // validazione componenti per evitare overflow tipo 32-01-2025
                if (dt.getFullYear() !== +YYYY || dt.getMonth() !== +MM - 1 || dt.getDate() !== +DD) return null;
                return `${dt.getFullYear()}-${String(dt.getMonth() + 1).padStart(2, "0")}-${String(dt.getDate()).padStart(2, "0")}`;
            }
        }

        // fallback per Date/epoch, oggetti Date, numeri ms
        const dt = new Date(d);
        if (Number.isNaN(dt.getTime())) return null;
        return `${dt.getFullYear()}-${String(dt.getMonth() + 1).padStart(2, "0")}-${String(dt.getDate()).padStart(2, "0")}`;
    }

    _defaultStartDateYmd() {
        const today = new Date();
        today.setHours(0, 0, 0, 0);
        const d = new Date(today);
        d.setMonth(d.getMonth() - 3);
        // usa il helper giÃ  presente per normalizzare in 'YYYY-MM-DD'
        return this._toYMD ? this._toYMD(d) : d.toISOString().slice(0, 10);
    }
}