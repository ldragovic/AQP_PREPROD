import { LightningElement } from "lwc";
import { withBasePath } from "c/aQP_urlUtils";
import isGuest from "@salesforce/user/isGuest";

import getEsitoNexiPayment from "@salesforce/apex/AQP_PC_NexiOrderController.fetchNexiOrder";
import LABEL_AUTHORIZED from "@salesforce/label/c.AQP_PC_EsitoPagamento_Status_Authorized";
import LABEL_EXECUTED from "@salesforce/label/c.AQP_PC_EsitoPagamento_Status_Executed";
import LABEL_DECLINED from "@salesforce/label/c.AQP_PC_EsitoPagamento_Status_Declined";
import LABEL_DENIED_BY_RISK from "@salesforce/label/c.AQP_PC_EsitoPagamento_Status_DeniedByRisk";
import LABEL_THREEDS_VALIDATED from "@salesforce/label/c.AQP_PC_EsitoPagamento_Status_ThreeDsValidated";
import LABEL_THREEDS_FAILED from "@salesforce/label/c.AQP_PC_EsitoPagamento_Status_ThreeDsFailed";
import LABEL_PENDING from "@salesforce/label/c.AQP_PC_EsitoPagamento_Status_Pending";
import LABEL_CANCELED from "@salesforce/label/c.AQP_PC_EsitoPagamento_Status_Canceled";
import LABEL_VOIDED from "@salesforce/label/c.AQP_PC_EsitoPagamento_Status_Voided";
import LABEL_REFUNDED from "@salesforce/label/c.AQP_PC_EsitoPagamento_Status_Refunded";
import LABEL_FAILED from "@salesforce/label/c.AQP_PC_EsitoPagamento_Status_Failed";
import LABEL_PAYMENT_CANCELED from "@salesforce/label/c.AQP_PC_EsitoPagamento_CanceledMessage";
import LABEL_RETURN_HOME_PREFIX from "@salesforce/label/c.AQP_PC_EsitoPagamento_ReturnHomePrefix";
import LABEL_RETRY_PREFIX from "@salesforce/label/c.AQP_PC_EsitoPagamento_RetryPrefix";
import LABEL_PAYMENT_COMPLETED_ALT from "@salesforce/label/c.AQP_PC_EsitoPagamento_Alt_Completed";
import LABEL_PAYMENT_FAILED_ALT from "@salesforce/label/c.AQP_PC_EsitoPagamento_Alt_Failed";
import LABEL_CLICK_HERE from "@salesforce/label/c.AQP_PC_Link_ClickHere";

export default class AQP_PC_esitoPagamento extends LightningElement {
    labels = {
        authorized: LABEL_AUTHORIZED,
        executed: LABEL_EXECUTED,
        declined: LABEL_DECLINED,
        deniedByRisk: LABEL_DENIED_BY_RISK,
        threeDsValidated: LABEL_THREEDS_VALIDATED,
        threeDsFailed: LABEL_THREEDS_FAILED,
        pending: LABEL_PENDING,
        canceled: LABEL_CANCELED,
        voided: LABEL_VOIDED,
        refunded: LABEL_REFUNDED,
        failed: LABEL_FAILED,
        paymentCanceled: LABEL_PAYMENT_CANCELED,
        returnHomePrefix: LABEL_RETURN_HOME_PREFIX,
        retryPrefix: LABEL_RETRY_PREFIX,
        paymentCompletedAlt: LABEL_PAYMENT_COMPLETED_ALT,
        paymentFailedAlt: LABEL_PAYMENT_FAILED_ALT,
        clickHere: LABEL_CLICK_HERE
    };

    mapMessageResult = {
        AUTHORIZED: this.labels.authorized,
        EXECUTED: this.labels.executed,
        DECLINED: this.labels.declined,
        DENIED_BY_RISK: this.labels.deniedByRisk,
        THREEDS_VALIDATED: this.labels.threeDsValidated,
        THREEDS_FAILED: this.labels.threeDsFailed,
        PENDING: this.labels.pending,
        CANCELED: this.labels.canceled,
        VOIDED: this.labels.voided,
        REFUNDED: this.labels.refunded,
        FAILED: this.labels.failed
    };

    messageResult = "";
    isSuccess;
    isError;
    isCancel;
    idTransazione;
    esito;
    faultCode;
    modelloPagamento;
    homeUrl = withBasePath("/");
    estrattoContoUrl = withBasePath("/estratto-conto");
    guestAutoReloadStorageKey = "aqp_esito_payment_guest_reload_done";

    connectedCallback() {
        if (isGuest) {
            const hasAlreadyReloaded = window.sessionStorage.getItem(this.guestAutoReloadStorageKey) === "1";
            if (!hasAlreadyReloaded) {
                window.sessionStorage.setItem(this.guestAutoReloadStorageKey, "1");
                window.location.reload();
                return;
            }
            window.sessionStorage.removeItem(this.guestAutoReloadStorageKey);
        }

        const urlObj = new URL(window.location.href);
        const queryParams = urlObj.searchParams;

        this.esito = queryParams.get("esito");
        this.faultCode = queryParams.get("faultCode");
        this.idTransazione = queryParams.get("idTransazione");
        this.modelloPagamento = queryParams.get("modelloPagamento");

        const isPagoPaFlow = queryParams.has("esito") || queryParams.has("idTransazione") || queryParams.has("faultCode") || queryParams.has("modelloPagamento");
        if (isPagoPaFlow) {
            this.handlePagoPaOutcome();
            return;
        }

        const orderId = queryParams.get("paymentid");
        if (orderId !== undefined && orderId !== null && orderId !== "") {
            getEsitoNexiPayment({ orderId })
                .then((result) => {
                    console.log(result);
                    const objResult = JSON.parse(result);
                    this.messageResult = this.mapMessageResult[objResult.operationResult];
                    if (objResult.operationResult === "AUTHORIZED" || objResult.operationResult === "EXECUTED") {
                        this.isSuccess = true;
                    } else {
                        this.isError = true;
                    }
                })
                .catch((error) => {
                    console.log(error);
                });
        } else {
            this.isError = true;
            this.messageResult = this.labels.paymentCanceled;
        }
    }

    handlePagoPaOutcome() {
        const normalizedEsito = (this.esito || "").toUpperCase();

        if (!normalizedEsito) {
            this.isError = true;
            this.messageResult = this.labels.paymentCanceled;
            return;
        }

        if (normalizedEsito === "OK") {
            this.isSuccess = true;
            this.messageResult = this.labels.executed;
            return;
        }

        this.isError = true;
        this.messageResult = this.labels.failed;
    }
}