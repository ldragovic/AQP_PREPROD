import { LightningElement, api } from "lwc";
import getBozze from "@salesforce/apex/AQP_PC_ProcessiController.getCaseBozza";
import LABEL_MODAL_TITLE from "@salesforce/label/c.AQP_PC_SelectDraft";
import LABEL_DELETE_DRAFT from "@salesforce/label/c.AQP_PC_Bozza_Button";
import LABEL_SELECT_DRAFT from "@salesforce/label/c.AQP_PC_SelectDraft";
import LABEL_NEW_CASE from "@salesforce/label/c.AQP_PC_NewCase";
// Data Richiesta: 20260402 - 20260402_UAT_Contrattualistica_Varie_Revisione.md - Item 7
import LABEL_RESUME_DRAFT from "@salesforce/label/c.AQP_PC_ResumeDraft";

export default class AQP_PC_selezionaBozza extends LightningElement {
    modalTitle = LABEL_MODAL_TITLE;
    singleChoice = true;
    isNotExpandable = true;
    tassonomia = "";
    @api recordlist = [];
    modalOpen = false;
    selectedRecordId;
    lastFocusedElement;
    hasMovedModalFocus = false;
    deleteDraftButton = LABEL_DELETE_DRAFT;
    selectDraftButton = LABEL_RESUME_DRAFT;
    newCaseButton = LABEL_NEW_CASE;

    connectedCallback(event) {
        /*this.tassonomia =
      "Contrattualistica - Singolarizzazione - Sopralluogo Preliminare";
    getBozze({ tassonomia: this.tassonomia }).then((result) => {
      if (result.length > 0) {
        var tempRecordList = [];
        for (var item of result) {
          var objtemp = {};
          objtemp.id = item.Id;
          objtemp.title = item.AQP_TICKET_ID__c;
          objtemp.shortDesc = item.AQP_Tassonomia__r?.Name;
          objtemp.longDesc =
            item.Account?.Name +
            " - " +
            item.AQP_Contract__r.AQP_Numero_Contratto__c +
            " - " +
            item.AQP_BillingAccount__r.vlocity_cmt__PremisesId__r.Name;
          objtemp.selectedItem = false;
          tempRecordList.push(objtemp);
        }
        // this.recordlist = tempRecordList;
        this.modalOpen = true;
      } else {
        this.modalOpen = false;
      }
    });*/
        if (this.recordlist.length > 0) {
            this.openModal();
        } else {
            this.modalOpen = false;
        }
    }

    renderedCallback() {
        // WCAG 2.1 2.4.3 (Verifica Contatore): quando la modale si apre, il focus entra subito nel dialogo.
        if (this.modalOpen && !this.hasMovedModalFocus) {
            this.hasMovedModalFocus = true;
            const closeBtn = this.template.querySelector("[data-id='closeModalButton']");
            if (closeBtn) {
                closeBtn.focus();
            }
        }
    }

    openModal() {
        this.lastFocusedElement = document.activeElement;
        this.modalOpen = true;
        this.hasMovedModalFocus = false;
    }

    closeModal() {
        this.modalOpen = false;
        this.hasMovedModalFocus = false;
        // WCAG 2.1 2.4.3 (Verifica Contatore): ripristino del focus al trigger precedente alla modale.
        if (this.lastFocusedElement && typeof this.lastFocusedElement.focus === "function") {
            requestAnimationFrame(() => this.lastFocusedElement.focus());
        }
    }

    getSelectedRecord(event) {
        console.log("SCELTO RECORD ID : ", JSON.stringify(event.detail));
        if (event.detail.length > 0) {
            this.selectedRecordId = event.detail[0];
        } else {
            this.selectedRecordId = undefined;
        }
    }

    sceltaBozza(event) {
        console.log("bozza scelta eventDetail", JSON.stringify(event.detail));
        console.log("bozza scelta selectedRecordId", JSON.stringify(this.selectedRecordId));
        this.dispatchEvent(
            new CustomEvent("bozzaselezionata", {
                detail: this.selectedRecordId
            })
        );
        if (this.selectedRecordId) {
            this.closeModal();
        }
    }

    deleteDraft(event) {
        console.log("bozza da eliminare: ", JSON.stringify(event.detail));
        console.log("bozza scelta da eliminare selectedRecordId", JSON.stringify(this.selectedRecordId));

        this.dispatchEvent(
            new CustomEvent("draftdeleted", {
                detail: this.selectedRecordId
            })
        );
    }

    // Data Richiesta: 20260402 - 20260402_UAT_Contrattualistica_Varie_Revisione.md - Item 7
    riprendiBozza() {
        if (this.selectedRecordId) {
            this.dispatchEvent(
                new CustomEvent("riprendibozza", {
                    detail: this.selectedRecordId
                })
            );
            this.closeModal();
        }
    }

    handleModalKeyDown(event) {
        if (event.key === "Escape" || event.key === "Esc") {
            event.preventDefault();
            this.closeModal();
            return;
        }

        // WCAG 2.1 2.1.2 (Verifica Contatore): trap del focus dentro la modale finche` resta aperta.
        if (event.key === "Tab") {
            const focusableElements = this.getFocusableElements();
            if (!focusableElements.length) return;

            const firstElement = focusableElements[0];
            const lastElement = focusableElements[focusableElements.length - 1];

            if (event.shiftKey && document.activeElement === firstElement) {
                event.preventDefault();
                lastElement.focus();
            } else if (!event.shiftKey && document.activeElement === lastElement) {
                event.preventDefault();
                firstElement.focus();
            }
        }
    }

    getFocusableElements() {
        const modal = this.template.querySelector("[data-id='modalDialog']");
        if (!modal) return [];

        return [...modal.querySelectorAll("button, [href], input, select, textarea, [tabindex]:not([tabindex='-1'])")].filter(
            (element) => !element.disabled && element.getAttribute("aria-hidden") !== "true"
        );
    }
}