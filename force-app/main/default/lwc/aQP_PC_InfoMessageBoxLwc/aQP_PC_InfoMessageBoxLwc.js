import { LightningElement, api } from "lwc";

export default class AQP_PC_InfoMessageBoxLwc extends LightningElement {
    @api isInfoBanner = false;
    @api isSuccessBanner = false;
    @api isErrorBanner = false;
    // Data Richiesta: 20260401 - 20260401_Dettaglio_ISSUE_01042026.md - Item 5
    @api isWarningBanner = false;
    @api showGoToRecordDetail = false;
    //START 20/11/2025 AM - U67
    @api isInfoBannerMessage = false;
    //END 20/11/2025 AM - U67

    @api bannerTitle;
    @api bannerMessage;

    gohome() {
        this.dispatchEvent(new CustomEvent("gohome"));
    }

    handleprevious() {
        this.dispatchEvent(new CustomEvent("goback"));
    }

    gotorecorddetail() {
        this.dispatchEvent(new CustomEvent("gotorecorddetail"));
    }
}