import { LightningElement } from "lwc";
import iconZip from "@salesforce/resourceUrl/AQP_PC_Icons";

export default class AQP_PC_SelezionaUtenza extends LightningElement {
    showModal = false;
    isPhone = false;
    isTablet = false;
    isAndroid = false;
    bpValue = "";
    sectionTitle = "Seleziona il contratto";

    titleIcon = iconZip + "/action/add_contact_60.png";

    showModalAction() {
        this.showModal = !this.showModal;
    }

    connectedCallback() {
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
        }
    }

    handleBpSelect(event) {
        console.log("SCELTO: ", event.detail);
        this.bpValue = event.detail;
        this.sectionTitle = "Contratto selezionato:";
    }
}