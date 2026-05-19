import { LightningElement } from "lwc";
import { withVfPagePath } from "c/aQP_urlUtils";
import getWrapperAutolettura from "@salesforce/apex/AQP_PC_AutoLettura_Controller.getWrapperAutolettura";
import callAutoLettura from "@salesforce/apex/AQP_PC_AutoLettura_Controller.callAutoLettura";
import verificaDatiAutoletturaGuest from "@salesforce/apex/AQP_PC_AutoLettura_Controller.verificaDatiAutoletturaGuest";

import { showLwrToast as showCentralizedToast } from "c/aQP_lwrToastService";

// Spinner
import LABEL_SPINNER_TITLE from "@salesforce/label/c.AQP_PC_Spinner_Title";
import LABEL_SPINNER_MESSAGE from "@salesforce/label/c.AQP_PC_Spinner_Message";

// Label toast
import TOAST_WARN_TITLE from "@salesforce/label/c.AQP_PC_Toast_Title_Warning";
import TOAST_SUCCESS_TITLE from "@salesforce/label/c.AQP_PC_Toast_Title_Success";

// Label campi
import LBL_NUMEROCONTRATTO from "@salesforce/label/c.AQP_PC_AFCons_ContractNumber";
import LBL_INDIRIZZO from "@salesforce/label/c.AQP_PC_AFCons_SupplyAddress";
import LBL_CODICECLIENTE from "@salesforce/label/c.AQP_PC_AFCons_CustomerCode";

// Label testo autolettura
import X_AQP_PC_AutoLettura_Title from "@salesforce/label/c.AQP_PC_AutoLettura_Title";
import X_AQP_PC_AutoLettura_Intro from "@salesforce/label/c.AQP_PC_AutoLettura_Intro";
import X_AQP_PC_AutoLettura_Badge from "@salesforce/label/c.AQP_PC_AutoLettura_Badge";
import X_AQP_PC_AutoLettura_FormTitle from "@salesforce/label/c.AQP_PC_AutoLettura_FormTitle";
import X_AQP_PC_AutoLettura_FormDesc from "@salesforce/label/c.AQP_PC_AutoLettura_FormDesc";
import X_AQP_PC_AutoLettura_Label_MatricolaContatore from "@salesforce/label/c.AQP_PC_AutoLettura_Label_MatricolaContatore";
import X_AQP_PC_AutoLettura_Label_Lettura from "@salesforce/label/c.AQP_PC_AutoLettura_Label_Lettura";
import X_AQP_PC_AutoLettura_Button_InviaRichiesta from "@salesforce/label/c.AQP_PC_AutoLettura_Button_InviaRichiesta";
import X_AQP_PC_AutoLettura_Toast_RequiredFields from "@salesforce/label/c.AQP_PC_AutoLettura_Toast_RequiredFields";
import X_AQP_PC_AutoLettura_Toast_Success_Message from "@salesforce/label/c.AQP_PC_AutoLettura_Toast_Success_Message";
import X_AQP_PC_AutoLettura_Toast_GenericError from "@salesforce/label/c.AQP_PC_AutoLettura_Toast_GenericError";
// Data Richiesta: 20260403 - 20260403_Revisione Testi MyAqp_03042026.md - Item 8
import X_AQP_PC_AutoLettura_Validation_OnlyInteger from "@salesforce/label/c.AQP_PC_AutoLettura_Validation_OnlyInteger";

export default class AQP_PC_AutoLettura extends LightningElement {
    // Spinner labels
    labels = {
        spinnerTitle: LABEL_SPINNER_TITLE,
        spinnerMessage: LABEL_SPINNER_MESSAGE
    };

    // Oggetto i18n per testi e label
    i18n = {
        title: X_AQP_PC_AutoLettura_Title,
        intro: X_AQP_PC_AutoLettura_Intro,
        badge: X_AQP_PC_AutoLettura_Badge,
        form_title: X_AQP_PC_AutoLettura_FormTitle,
        form_desc: X_AQP_PC_AutoLettura_FormDesc,
        lbl_codicecliente: LBL_CODICECLIENTE,
        lbl_matricola: X_AQP_PC_AutoLettura_Label_MatricolaContatore,
        lbl_numerocontratto: LBL_NUMEROCONTRATTO,
        lbl_indirizzo: LBL_INDIRIZZO,
        lbl_lettura: X_AQP_PC_AutoLettura_Label_Lettura,
        btn_invia: X_AQP_PC_AutoLettura_Button_InviaRichiesta,
        toast_warn_title: TOAST_WARN_TITLE,
        toast_success_title: TOAST_SUCCESS_TITLE,
        toast_req_fields: X_AQP_PC_AutoLettura_Toast_RequiredFields,
        toast_success_msg: X_AQP_PC_AutoLettura_Toast_Success_Message,
        toast_generic_err: X_AQP_PC_AutoLettura_Toast_GenericError,
        // Data Richiesta: 20260403 - 20260403_Revisione Testi MyAqp_03042026.md - Item 8
        validation_only_integer: X_AQP_PC_AutoLettura_Validation_OnlyInteger
    };

    isUserAuthenticated = false;
    isLoading = false;

    clientCode = "";
    meterSerial = "";
    readingValue = "";

    contractNumber = "";
    supplyAddress = "";

    availableClientCodes = [];
    availableMeterSerials = [];

    bpToAccountIdMap;
    bpCodeToNameMap;
    contractToAccountIdMap;
    contractToMeterSerialMap;
    contractToNumberMap;
    contractToAddressMap;

    vfPageUrl = withVfPagePath("AQP_PC_LoginReCaptchaV3_VP");

    async connectedCallback() {
        try {
            const result = await getWrapperAutolettura();
            this.isUserAuthenticated = result.userAutenticato;

            if (this.isUserAuthenticated) {
                this.bpToAccountIdMap = result.mapIdAccToBP;
                this.bpCodeToNameMap = result.mapBPToName;
                this.contractToAccountIdMap = result.mapCtrToAccId;
                this.contractToMeterSerialMap = result.mapCtrToMatr;
                this.contractToNumberMap = result.mapCtrToNumContr;
                this.contractToAddressMap = result.mapCtrToIndirizzo;

                this.availableClientCodes = Object.keys(result.mapIdAccToBP || {});
            }
        } catch (error) {
            this.showLwrToast(this.i18n.toast_warn_title, this.i18n.toast_generic_err, "error");
            // eslint-disable-next-line no-console
            console.error("Errore getWrapperAutolettura", error);
        }
    }

    // --- Utility ---

    isEmpty(value) {
        return value === null || value === undefined || value === "";
    }

    get showGuestContractNumber() {
        return !this.isUserAuthenticated && !this.isEmpty(this.contractNumber);
    }

    get clientCodeOptions() {
        return this.availableClientCodes.map((code) => {
            const bpName = this.bpCodeToNameMap && this.bpCodeToNameMap[code];

            return {
                value: code,
                label: bpName ? `${code} - ${bpName}` : code
            };
        });
    }

    showLwrToast() {
        showCentralizedToast(this, ...arguments);
        return;
    }

    // Data Richiesta: 20260402 - 20260402_Dettaglio_ISSUE_02042026.md - Item 36
    resetGuestCorrelationResult() {
        this.contractNumber = "";
        this.supplyAddress = "";
    }

    handleClientCodeChange(event) {
        this.clientCode = event.target.value?.trim();
        this.resetGuestCorrelationResult();
    }

    handleMeterSerialChange(event) {
        this.meterSerial = event.target.value?.trim();
        this.resetGuestCorrelationResult();
    }

    // Data Richiesta: 20260402 - 20260402_Dettaglio_ISSUE_02042026.md - Item 36
    async handleGuestCorrelationBlur(event) {
        const fieldValue = event.target.value?.trim() || "";

        if (event.target.dataset.id === "codCli") {
            this.clientCode = fieldValue;
        }

        if (event.target.dataset.id === "matrCont") {
            this.meterSerial = fieldValue;
        }

        try {
            await this.verifyGuestCorrelation();
        } catch (error) {
            // eslint-disable-next-line no-console
            console.error("Errore handleGuestCorrelationBlur", error);
        }
    }

    // --- Gestione input autenticato (picklist) ---

    handleAuthenticatedClientCodeChange(event) {
        const selectedCode = event.target.value;
        this.clientCode = selectedCode;

        this.availableMeterSerials = [];
        this.meterSerial = "";

        if (!selectedCode || !this.bpToAccountIdMap || !this.contractToAccountIdMap) {
            return;
        }

        const accountId = this.bpToAccountIdMap[selectedCode];
        const contractIds = Object.keys(this.contractToAccountIdMap);

        const meterSerialsForAccount = [];

        contractIds.forEach((contractId) => {
            const contractAccountId = this.contractToAccountIdMap[contractId];
            if (contractAccountId === accountId) {
                const serial = this.contractToMeterSerialMap && this.contractToMeterSerialMap[contractId];
                if (serial) {
                    meterSerialsForAccount.push(serial);
                }
            }
        });

        this.availableMeterSerials = meterSerialsForAccount;
    }

    handleAuthenticatedMeterSerialChange(event) {
        this.meterSerial = event.target.value;

        this.contractNumber = "";
        this.supplyAddress = "";

        if (!this.meterSerial || !this.contractToMeterSerialMap) {
            return;
        }

        const contractIds = Object.keys(this.contractToMeterSerialMap);
        let selectedContractId;

        for (const contractId of contractIds) {
            if (this.contractToMeterSerialMap[contractId] === this.meterSerial) {
                selectedContractId = contractId;
                break;
            }
        }

        if (selectedContractId) {
            this.contractNumber = (this.contractToNumberMap && this.contractToNumberMap[selectedContractId]) || "";
            this.supplyAddress = (this.contractToAddressMap && this.contractToAddressMap[selectedContractId]) || "";
        }
    }

    handleReadingChange(event) {
        this.readingValue = event.target.value?.trim();
        // Data Richiesta: 20260403 - 20260403_Revisione Testi MyAqp_03042026.md - Item 8
        event.target.setCustomValidity("");
        event.target.reportValidity();
    }

    handleIframeLoaded() {
        // eslint-disable-next-line no-console
        console.log("Iframe reCAPTCHA caricato");
    }

    // Data Richiesta: 20260402 - 20260402_Dettaglio_ISSUE_02042026.md - Item 36
    async verifyGuestCorrelation(showErrorToast = false) {
        this.resetGuestCorrelationResult();

        if (this.isUserAuthenticated || this.isEmpty(this.clientCode) || this.isEmpty(this.meterSerial)) {
            return false;
        }

        const verificaResult = await verificaDatiAutoletturaGuest({
            codiceBP: this.clientCode,
            matricolaContatore: this.meterSerial
        });

        if (!verificaResult || !verificaResult.esito) {
            if (showErrorToast) {
                const msg = (verificaResult && verificaResult.messaggio) || this.i18n.toast_generic_err;
                this.showLwrToast(this.i18n.toast_warn_title, msg, "error");
            }

            return false;
        }

        this.contractNumber = verificaResult.numeroContratto || "";
        this.supplyAddress = verificaResult.indirizzoFornitura || "";

        return !this.isEmpty(this.contractNumber);
    }

    // --- Invio richiesta ---
    async handleSendReading() {
        // 1) Validazione base campi obbligatori
        if (this.isEmpty(this.clientCode) || this.isEmpty(this.meterSerial) || this.isEmpty(this.readingValue)) {
            this.showLwrToast(this.i18n.toast_warn_title, this.i18n.toast_req_fields, "error");
            return;
        }

        // Data Richiesta: 20260403 - 20260403_Revisione Testi MyAqp_03042026.md - Item 8
        // Validazione: accetta solo valori interi (senza decimali)
        const readingField = this.template.querySelector('[data-id="reading"]');
        const readingNum = Number(this.readingValue);
        if (!Number.isInteger(readingNum)) {
            readingField?.setCustomValidity(this.i18n.validation_only_integer);
            readingField?.reportValidity();
            return;
        } else {
            readingField?.setCustomValidity("");
            readingField?.reportValidity();
        }

        this.isLoading = true;
        try {
            // Se l'utente NON è autenticato → prima verifica congruenza da Apex
            if (!this.isUserAuthenticated) {
                const correlationFound = await this.verifyGuestCorrelation(true);
                if (!correlationFound) {
                    return;
                }
            }

            // Invoco servizio
            const result = await callAutoLettura({
                codiceBP: this.clientCode,
                matrCont: this.meterSerial,
                lettura: this.readingValue,
                numeroContratto: this.contractNumber
            });

            if (result && result.esito === "OK") {
                this.showLwrToast(this.i18n.toast_success_title, this.i18n.toast_success_msg, "success");
            } else {
                const errorMessage = (result && result.messaggio) || this.i18n.toast_generic_err;

                this.showLwrToast(this.i18n.toast_warn_title, errorMessage, "error");
            }
        } catch (error) {
            const techMessage = error && error.body && error.body.message ? error.body.message : this.i18n.toast_generic_err;

            this.showLwrToast(this.i18n.toast_warn_title, techMessage, "error");
            // eslint-disable-next-line no-console
            console.error("Errore handleSendReading", error);
        } finally {
            this.isLoading = false;
        }
    }
}