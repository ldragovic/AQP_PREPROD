import { LightningElement, api, track } from "lwc";

export default class AQP_PC_DynamicBoxesCmp extends LightningElement {
    @api menuvoices;
    @api customboxesspacinglarge;
    @api iconSize;
    @api singleTabStopMode = false;

    isPhone = false;
    isTablet = false;
    isAndroid = false;
    formFactor = "Unknown";
    isDesktop = false;
    isRendered = false;

    connectedCallback() {
        this.detectDevice();
    }

    /*renderedCallback() {
    if (this.isRendered === false) {
      //GESTIONE SPACING
      const elementi = this.template.querySelectorAll(
        '[data-id="customBoxSpacingId"]'
      );

      let sldsLargeSize = "slds-large-size_4-of-12";
      if (
        this.customboxesspacinglarge !== null &&
        this.customboxesspacinglarge !== undefined
      ) {
        sldsLargeSize =
          "slds-large-size_" + this.customboxesspacinglarge + "-of-12";
      }
      console.log("API SPACING: ", this.customboxesspacinglarge);
      console.log("CUSTOM SPACING: ", sldsLargeSize);
      elementi.forEach((el) => {
        el.classList.add(sldsLargeSize);
      });

      this.isRendered = true;
    }
  }*/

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

        if (this.formFactor === "Desktop" || this.formFactor === "Tablet") {
            this.isDesktop = true;
        }
        //this.isDesktop = false;
    }

    emitSelection(emittedValue) {
        const customEvent = new CustomEvent("sceltowidget", {
            detail: emittedValue
        });
        this.dispatchEvent(customEvent);
    }

    // WCAG 2.1 2.4.3 (Registrazione Nuovo Utente): click card imposta selezione senza creare tab-stop aggiuntivi.
    handleCardClick(event) {
        if (!this.singleTabStopMode) {
            return;
        }
        const card = event.currentTarget;
        const input = card?.querySelector("input[type='radio']");
        if (input) {
            input.checked = true;
        }
        this.emitSelection(card?.dataset?.value || card?.dataset?.label);
    }

    handleClick(event) {
        const emittedValue = event.target.dataset.emittedValue || event.target.value;
        this.emitSelection(emittedValue);
    }

    handleKeydown(event) {
        if (event.key === "Enter" || event.key === " ") {
            event.preventDefault();
            const input = event.currentTarget?.querySelector("input[type='radio']");
            if (input) {
                input.checked = true;
            }
            const emittedValue = event.currentTarget.dataset.value || event.currentTarget.dataset.label;
            this.emitSelection(emittedValue);
        }
    }
}