import { LightningElement } from "lwc";
import { loadStyle } from "lightning/platformResourceLoader";
import customStyle from "@salesforce/resourceUrl/AQP_PC_Style";

export default class aQP_PC_CustomStyleLoader extends LightningElement {
  isPhone = false;
  isTablet = false;
  isAndroid = false;
  formFactor = "Unknown";

  connectedCallback() {
    this.detectDevice();
    console.log("Rilevato formFactor: ", this.formFactor);
    loadStyle(this, customStyle);
  }

  ///TEST
  detectDevice() {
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
  }
}