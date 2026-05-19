import { LightningElement, track } from "lwc";
import { withVfPagePath } from "c/aQP_urlUtils";
import { showLwrToast as showCentralizedToast } from "c/aQP_lwrToastService";
import checkFiscalCodeApex from "@salesforce/apex/AQP_Codice_Fiscale_check.CheckFiscalCodeOnlyCF";
import callBonus from "@salesforce/apex/AQP_PC_BonusIdrico_Controller.callBonus";

import LABEL_SPINNER_TITLE from "@salesforce/label/c.AQP_PC_Spinner_Title";
import LABEL_SPINNER_MESSAGE from "@salesforce/label/c.AQP_PC_Spinner_Message";

// Label di testo prese dal secondo component
import LABEL_HERO_TITLE from "@salesforce/label/c.AQP_PC_BonusIdrico_Hero_Title";
import LABEL_HERO_DESC from "@salesforce/label/c.AQP_PC_BonusIdrico_Hero_Desc";
import LABEL_HERO_BADGE from "@salesforce/label/c.AQP_PC_BonusIdrico_Hero_Badge";
import LABEL_REQ_TITLE from "@salesforce/label/c.AQP_PC_BonusIdrico_Req_Title";
// Data Richiesta: 20260403 - 20260403_Revisione Testi MyAqp_03042026.md - Item 9B
/* RIMOSSO - bullet point requisiti sostituiti con link al regolamento
import LABEL_REQ_ISEE from "@salesforce/label/c.AQP_PC_BonusIdrico_Req_ISEE";
import LABEL_REQ_CONTRATTO from "@salesforce/label/c.AQP_PC_BonusIdrico_Req_Contratto";
import LABEL_REQ_PRIVACY from "@salesforce/label/c.AQP_PC_BonusIdrico_Req_Privacy";
*/
import LABEL_PRIVACY_TITLE from "@salesforce/label/c.AQP_PC_BonusIdrico_Privacy_Title";
import LABEL_PRIVACY_INTRO from "@salesforce/label/c.AQP_PC_BonusIdrico_Privacy_Intro";
import LABEL_PRIVACY_CHECK_LABEL from "@salesforce/label/c.AQP_PC_BonusIdrico_Privacy_Check_Label";
import LABEL_PRIVACY_TOGGLE_ALT from "@salesforce/label/c.AQP_PC_BonusIdrico_Privacy_Toggle_Alt";
import LABEL_PRIVACY_TOGGLE_LABEL from "@salesforce/label/c.AQP_PC_BonusIdrico_Privacy_Toggle_Label";
import LABEL_MANLEVA_TITLE from "@salesforce/label/c.AQP_PC_BonusIdrico_Manleva_Title";
import LABEL_MANLEVA_INTRO from "@salesforce/label/c.AQP_PC_BonusIdrico_Manleva_Intro";
import LABEL_MANLEVA_CHECK_LABEL from "@salesforce/label/c.AQP_PC_BonusIdrico_Manleva_Check_Label";
import LABEL_MANLEVA_TOGGLE_LABEL from "@salesforce/label/c.AQP_PC_BonusIdrico_Manleva_Toggle_Label";
import LABEL_MANLEVA_DETAIL_TEXT from "@salesforce/label/c.AQP_PC_BonusIdrico_Manleva_Detail_Text";
import LABEL_FORM_TITLE from "@salesforce/label/c.AQP_PC_BonusIdrico_Form_Title";
import LABEL_FORM_DESC from "@salesforce/label/c.AQP_PC_BonusIdrico_Form_Desc";
import LABEL_CF_LABEL from "@salesforce/label/c.AQP_PC_BonusIdrico_CF_Label";
import LABEL_CF_PLACEHOLDER from "@salesforce/label/c.AQP_PC_BonusIdrico_CF_Placeholder";
import LABEL_ANNO_LABEL from "@salesforce/label/c.AQP_PC_BonusIdrico_Anno_Label";
import LABEL_SUBMIT from "@salesforce/label/c.AQP_PC_BonusIdrico_Submit";
import LABEL_MSG_CF_CHECK_FAIL from "@salesforce/label/c.AQP_PC_BonusIdrico_Msg_CF_Check_Fail";
import LABEL_MSG_CF_CHECK_ERROR from "@salesforce/label/c.AQP_PC_BonusIdrico_Msg_CF_Check_Error";
import LABEL_MSG_BONUS_SUCCESS from "@salesforce/label/c.AQP_PC_BonusIdrico_Msg_Bonus_Success";
import LABEL_MSG_BONUS_ERROR from "@salesforce/label/c.AQP_PC_BonusIdrico_Msg_Bonus_Error";
// Data Richiesta: 20260403 - 20260403_Revisione Testi MyAqp_03042026.md - Item 9C
import LABEL_CARD_WHATIS_TITLE from "@salesforce/label/c.AQP_PC_BonusIdrico_Card_WhatIs_Title";
import LABEL_CARD_WHATIS_DESC from "@salesforce/label/c.AQP_PC_BonusIdrico_Card_WhatIs_Desc";
// Data Richiesta: 20260403 - 20260403_Revisione Testi MyAqp_03042026.md - Item 9D
import LABEL_ACCORDION_INFO_TITLE from "@salesforce/label/c.AQP_PC_BonusIdrico_Accordion_Info_Title";
import LABEL_ACCORDION_INFO_ALT_TEXT from "@salesforce/label/c.AQP_PC_BonusIdrico_Accordion_Info_AltText";
import LABEL_ACCORDION_INFO_DESC from "@salesforce/label/c.AQP_PC_BonusIdrico_Accordion_Info_Desc";

export default class AQP_PC_BonusIdrico extends LightningElement {
    fiscalCode;
    anno;
    message = "";

    isLoading = false;

    // modal esito bonus
    @track showBonusModal = false;
    bonusMessage = "";

    vfPageUrl = withVfPagePath("AQP_PC_LoginReCaptchaV3_VP");

    // Data Richiesta: 20260403 - 20260403_Revisione Testi MyAqp_03042026.md - Item 9D
    @track open = { privacy: false, manleva: false, info: false };

    // valori checkbox
    privacyChecked;
    manlevaChecked;

    labels = {
        // spinner
        spinnerTitle: LABEL_SPINNER_TITLE,
        spinnerMessage: LABEL_SPINNER_MESSAGE,

        // hero + requisiti
        hero_title: LABEL_HERO_TITLE,
        hero_desc: LABEL_HERO_DESC,
        hero_badge: LABEL_HERO_BADGE,
        req_title: LABEL_REQ_TITLE,
        // Data Richiesta: 20260403 - 20260403_Revisione Testi MyAqp_03042026.md - Item 9B
        /* RIMOSSO - bullet point requisiti sostituiti con link al regolamento
        req_isee: LABEL_REQ_ISEE,
        req_contratto: LABEL_REQ_CONTRATTO,
        req_privacy: LABEL_REQ_PRIVACY,
        */

        // privacy / manleva
        privacy_title: LABEL_PRIVACY_TITLE,
        privacy_intro: LABEL_PRIVACY_INTRO,
        privacy_check_label: LABEL_PRIVACY_CHECK_LABEL,
        privacy_toggle_alt: LABEL_PRIVACY_TOGGLE_ALT,
        privacy_toggle_label: LABEL_PRIVACY_TOGGLE_LABEL,
        manleva_title: LABEL_MANLEVA_TITLE,
        manleva_intro: LABEL_MANLEVA_INTRO,
        manleva_check_label: LABEL_MANLEVA_CHECK_LABEL,
        manleva_toggle_label: LABEL_MANLEVA_TOGGLE_LABEL,
        manleva_detail_text: LABEL_MANLEVA_DETAIL_TEXT,

        // form
        form_title: LABEL_FORM_TITLE,
        form_desc: LABEL_FORM_DESC,
        cf_label: LABEL_CF_LABEL,
        cf_placeholder: LABEL_CF_PLACEHOLDER,
        anno_label: LABEL_ANNO_LABEL,
        submit: LABEL_SUBMIT,

        // messaggi di esito
        msg_cf_check_fail: LABEL_MSG_CF_CHECK_FAIL,
        msg_cf_check_error: LABEL_MSG_CF_CHECK_ERROR,
        msg_bonus_success: LABEL_MSG_BONUS_SUCCESS,
        msg_bonus_error: LABEL_MSG_BONUS_ERROR,

        // Data Richiesta: 20260403 - 20260403_Revisione Testi MyAqp_03042026.md - Item 9C
        card_whatis_title: LABEL_CARD_WHATIS_TITLE,
        card_whatis_desc: LABEL_CARD_WHATIS_DESC,
        // Data Richiesta: 20260403 - 20260403_Revisione Testi MyAqp_03042026.md - Item 9D
        accordion_info_title: LABEL_ACCORDION_INFO_TITLE,
        accordion_info_alt_text: LABEL_ACCORDION_INFO_ALT_TEXT,
        accordion_info_desc: LABEL_ACCORDION_INFO_DESC
    };

    // ----------------------
    // Helpers
    // ----------------------
    checkIsNullField(fieldValue) {
        return fieldValue === null || fieldValue === undefined || fieldValue === "";
    }

    syncFields() {
        // codice fiscale
        const cfInputCmp = this.template.querySelector("[data-id='cf']");
        if (cfInputCmp) {
            this.fiscalCode = (cfInputCmp.value || "").toUpperCase().trim();
        }

        // anno
        const annoInputCmp = this.template.querySelector("[data-id='anno']");
        if (annoInputCmp) {
            this.anno = annoInputCmp.value || "";
        }

        // privacy checkbox
        const privacyCheckboxCmp = this.template.querySelector("[data-id='consenso1']");
        if (privacyCheckboxCmp) {
            this.privacyChecked = !!privacyCheckboxCmp.checked;
        }

        // manleva checkbox
        const manlevaCheckboxCmp = this.template.querySelector("[data-id='manleva1']");
        if (manlevaCheckboxCmp) {
            this.manlevaChecked = !!manlevaCheckboxCmp.checked;
        }
    }

    // ----------------------
    // Icone accordion
    // ----------------------
    get privacyIcon() {
        return this.open.privacy ? "utility:close" : "utility:add";
    }
    get manlevaIcon() {
        return this.open.manleva ? "utility:close" : "utility:add";
    }
    // Data Richiesta: 20260403 - 20260403_Revisione Testi MyAqp_03042026.md - Item 9D
    get infoIcon() {
        return this.open.info ? "utility:close" : "utility:add";
    }

    // ----------------------
    // Handlers input
    // ----------------------
    handleInput(event) {
        // aggiornamento valore
        this.fiscalCode = (event.target.value || "").toUpperCase().trim();

        // mentre digito, pulisco eventuale errore sul campo
        event.target.setCustomValidity("");
        event.target.reportValidity();

        this.message = "";
    }

    handleAnnoChange(event) {
        this.anno = event.target.value;
        const annoInputCmp = event.target;
        annoInputCmp.setCustomValidity("");
        annoInputCmp.reportValidity();
    }

    // ----------------------
    // Modal gestione
    // ----------------------
    handleCloseBonusModal() {
        this.showBonusModal = false;
    }

    // ----------------------
    // Invio richiesta
    // ----------------------
    async inviaRichiesta() {
        this.message = "";

        // salvo i valori dei campi PRIMA di far scattare lo spinner
        this.syncFields();

        // Prendo i componenti
        const privacyCheckboxCmp = this.template.querySelector("[data-id='consenso1']");
        const manlevaCheckboxCmp = this.template.querySelector("[data-id='manleva1']");
        const cfInputCmp = this.template.querySelector("[data-id='cf']");
        const annoInputCmp = this.template.querySelector("[data-id='anno']");

        let validationPassed = true;

        // reset validità campi
        if (privacyCheckboxCmp) privacyCheckboxCmp.setCustomValidity("");
        if (manlevaCheckboxCmp) manlevaCheckboxCmp.setCustomValidity("");
        if (cfInputCmp) cfInputCmp.setCustomValidity("");
        if (annoInputCmp) annoInputCmp.setCustomValidity("");

        // 1) Privacy obbligatoria
        const privacyValue = privacyCheckboxCmp?.checked;
        if (this.checkIsNullField(privacyValue) || privacyValue === false) {
            if (privacyCheckboxCmp) {
                privacyCheckboxCmp.setCustomValidity("È necessario prendere visione del trattamento dei dati personali.");
                privacyCheckboxCmp.reportValidity();
            }
            validationPassed = false;
        }

        // 2) Manleva obbligatoria
        const manlevaValue = manlevaCheckboxCmp?.checked;
        if (this.checkIsNullField(manlevaValue) || manlevaValue === false) {
            if (manlevaCheckboxCmp) {
                manlevaCheckboxCmp.setCustomValidity("È necessario dichiarare la titolarità dei dati.");
                manlevaCheckboxCmp.reportValidity();
            }
            validationPassed = false;
        }

        // 3) Codice fiscale
        let cfValue = (cfInputCmp?.value || this.fiscalCode || "").toUpperCase().trim();
        this.fiscalCode = cfValue;

        // 3.1 Obbligatorio
        if (this.checkIsNullField(cfValue)) {
            if (cfInputCmp) {
                cfInputCmp.setCustomValidity("Il codice fiscale è obbligatorio.");
                cfInputCmp.reportValidity();
            }
            validationPassed = false;
        }

        // 3.2 Lunghezza 16
        if (!this.checkIsNullField(cfValue) && cfValue.length !== 16) {
            if (cfInputCmp) {
                cfInputCmp.setCustomValidity("Il codice fiscale deve essere lungo 16 caratteri.");
                cfInputCmp.reportValidity();
            }
            validationPassed = false;
        }

        // 4) Anno obbligatorio
        const annoValue = (annoInputCmp && annoInputCmp.value) || this.anno || "";
        this.anno = annoValue;

        if (this.checkIsNullField(annoValue)) {
            if (annoInputCmp) {
                annoInputCmp.setCustomValidity("L'anno di riferimento è obbligatorio.");
                annoInputCmp.reportValidity();
            }
            validationPassed = false;
        }

        // Se qualche validazione è fallita, stop
        if (!validationPassed) {
            return;
        }

        this.syncFields();

        // ----------------------
        // Chiamate Apex con spinner
        // ----------------------
        this.isLoading = true;

        try {
            const result = await checkFiscalCodeApex({ cf: cfValue });

            if (result === "OK") {
                await this.callBonusIdrico(cfValue, annoValue);
            } else {
                const errorMsg = result || this.labels.msg_cf_check_fail;
                showCentralizedToast(this, this.labels.msg_cf_check_fail.split(":")[0] || "Errore", errorMsg, "error");
                if (cfInputCmp) {
                    cfInputCmp.setCustomValidity(errorMsg);
                    cfInputCmp.reportValidity();
                }
            }
        } catch (error) {
            // eslint-disable-next-line no-console
            console.error("Errore verifica CF:", error);
            showCentralizedToast(this, "Errore", this.labels.msg_cf_check_error, "error");
        } finally {
            this.isLoading = false;
        }
    }

    // ----------------------
    // Chiamata Bonus Idrico
    // ----------------------
    async callBonusIdrico(cf, annoParam) {
        const anno = annoParam || this.anno;

        try {
            const bonusResult = await callBonus({ codiceFiscale: cf, anno: anno });

            let parsed = bonusResult;

            if (typeof bonusResult === "string") {
                try {
                    parsed = JSON.parse(bonusResult);
                } catch (e) {
                    parsed = { Message: bonusResult };
                }
            }

            if (parsed && parsed.Message) {
                this.bonusMessage = parsed.Message;
                this.showBonusModal = true;
                // showCentralizedToast(this, "Successo", this.labels.msg_bonus_success, "success");
            } else {
                // fallback
                showCentralizedToast(this, "Successo", bonusResult || this.labels.msg_bonus_success, "success");
            }
        } catch (error) {
            // eslint-disable-next-line no-console
            console.error("Errore Bonus Idrico:", error);
            showCentralizedToast(this, "Errore", this.labels.msg_bonus_error, "error");
        }
    }

    // ----------------------
    // Accordion privacy / manleva
    // ----------------------
    toggleSection(event) {
        event.stopPropagation();

        const key = event.currentTarget.dataset.section; // 'privacy' | 'manleva'
        const wrap = this.template.querySelector(`[data-wrap="${key}"]`);
        if (!wrap) return;

        this.open[key] = !this.open[key];

        wrap.classList.toggle("slds-is-open", this.open[key]);
        event.currentTarget.setAttribute("aria-expanded", this.open[key] ? "true" : "false");
    }

    handleIframeLoaded() {
        // eslint-disable-next-line no-console
        console.log("Iframe caricato");
    }
}