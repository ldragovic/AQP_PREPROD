import { LightningElement, api } from "lwc";
import TAX_ID_LABEL from "@salesforce/label/c.AQP_PC_TaxIdCode";
import LABEL_COMPANY_TAX_CODE from "@salesforce/label/c.AQP_PC_CompanyTaxCode";
import LABEL_VAT_NUMBER from "@salesforce/label/c.AQP_PC_VAT_Number";
import LABEL_TAXDATA_INTRO from "@salesforce/label/c.AQP_PC_TaxData_Intro";
import LABEL_TAXDATA_INVALID_TAX_CODE from "@salesforce/label/c.AQP_PC_TaxData_InvalidTaxCode";
import LABEL_TAXDATA_INVALID_COMPANY_TAX_CODE from "@salesforce/label/c.AQP_PC_TaxData_InvalidCompanyTaxCode";
import LABEL_TAXDATA_INVALID_VAT from "@salesforce/label/c.AQP_PC_TaxData_InvalidVat";

const PROFILE_TYPES = Object.freeze({
    BUSINESS: "Impresa",
    PUBLIC_ADMINISTRATION: "P.A."
});

export default class AQP_PC_TaxData extends LightningElement {
    @api profileType;
    @api profileLabel;
    companyTaxOrVatRequiredMessage = "Inserire Codice Fiscale Impresa oppure Partita IVA.";

    labels = {
        taxId: TAX_ID_LABEL,
        companyTaxCode: LABEL_COMPANY_TAX_CODE,
        vatNumber: LABEL_VAT_NUMBER,
        intro: LABEL_TAXDATA_INTRO,
        invalidTaxCode: LABEL_TAXDATA_INVALID_TAX_CODE,
        invalidCompanyTaxCode: LABEL_TAXDATA_INVALID_COMPANY_TAX_CODE,
        invalidVat: LABEL_TAXDATA_INVALID_VAT
    };

    taxIdLabel = this.labels.taxId;

    get isImpresaOrPA() {
        return this.profileType === PROFILE_TYPES.BUSINESS || this.profileType === PROFILE_TYPES.PUBLIC_ADMINISTRATION;
    }

    get isImpresa() {
        return this.profileType === PROFILE_TYPES.BUSINESS;
    }

    get isBusinessTaxIdRequired() {
        return false;
    }

    get introText() {
        return this.labels.intro.replace("{0}", this.profileLabel || this.profileType || "");
    }

    @api
    validateAndGetData() {
        this.dataError = "";

        const taxId = (this.taxId || "").trim().toUpperCase();
        const taxIdBusiness = this.isImpresaOrPA ? (this.taxIdBusiness || "").trim().toUpperCase() : null;
        const iva = this.isImpresaOrPA ? (this.iva || "").trim().toUpperCase() : null;
        this.clearFieldError("taxIdBusiness");
        this.clearFieldError("iva");

        if (!this.validateCF(taxId)) {
            this.dataError = this.labels.invalidTaxCode;
            return { isValid: false, message: this.labels.invalidTaxCode };
        }

        if (this.isImpresaOrPA) {
            if (!taxIdBusiness && !iva) {
                this.dataError = this.companyTaxOrVatRequiredMessage;
                this.setFieldError("taxIdBusiness", this.companyTaxOrVatRequiredMessage);
                this.setFieldError("iva", this.companyTaxOrVatRequiredMessage);
                return { isValid: false, message: this.companyTaxOrVatRequiredMessage };
            }
            if (taxIdBusiness && !this.validateCF(taxIdBusiness) && !this.validatePIVA(taxIdBusiness)) {
                this.dataError = this.labels.invalidCompanyTaxCode;
                this.setFieldError("taxIdBusiness", this.labels.invalidCompanyTaxCode);
                return { isValid: false, message: this.labels.invalidCompanyTaxCode };
            }
            if (iva && !this.validatePIVA(iva)) {
                this.dataError = this.labels.invalidVat;
                this.setFieldError("iva", this.labels.invalidVat);
                return { isValid: false, message: this.labels.invalidVat };
            }
        }
        return {
            isValid: true,
            data: {
                taxId: taxId,
                taxIdBusiness: taxIdBusiness,
                iva: iva
            }
        };
    }

    get taxId() {
        return this.template.querySelector('lightning-input[data-id="taxId"]').value;
    }

    get taxIdBusiness() {
        const taxIdBusinessInput = this.template.querySelector('lightning-input[data-id="taxIdBusiness"]');
        return taxIdBusinessInput ? taxIdBusinessInput.value : null;
    }

    get iva() {
        const ivaInput = this.template.querySelector('lightning-input[data-id="iva"]');
        return ivaInput ? ivaInput.value : null;
    }

    validateCF(dataInfo) {
        /*
        const regexCodiceFiscale = /^[A-Z]{6}[0-9]{2}[A-Z]{1}[0-9]{2}[A-Z]{1}[0-9]{3}[A-Z]{1}$/i;
        return regexCodiceFiscale.test(dataInfo);
        */
        return dataInfo && dataInfo.length === 16;
    }

    validatePIVA(dataInfo) {
        /*
        const regexPartitaIVA = /^[0-7][0-9]{10}$/;
        return regexPartitaIVA.test(dataInfo);
        */
        return dataInfo && dataInfo.length === 11;
    }

    setFieldError(dataId, message) {
        const input = this.template.querySelector(`lightning-input[data-id="${dataId}"]`);
        if (input) {
            input.setCustomValidity(message || "");
            input.reportValidity();
        }
    }

    clearFieldError(dataId) {
        this.setFieldError(dataId, "");
    }
}