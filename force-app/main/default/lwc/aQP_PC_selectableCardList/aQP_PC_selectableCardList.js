import { LightningElement, api } from "lwc";
import LABEL_TOAST_TITLE_INFO from "@salesforce/label/c.AQP_PC_Toast_Title_Info";
import LABEL_TOAST_TITLE_ERROR from "@salesforce/label/c.AQP_PC_Toast_Title_Error";
import LABEL_VIEW_ALL from "@salesforce/label/c.AQP_PC_SelectableCard_ViewAll";
import LABEL_ADDITIONAL_DETAILS from "@salesforce/label/c.AQP_PC_SelectableCard_AdditionalDetails";
import LABEL_ICON_OPEN_ALT from "@salesforce/label/c.AQP_PC_SelectableCard_Icon_Open_Alt";
import LABEL_ICON_OPEN_TITLE from "@salesforce/label/c.AQP_PC_SelectableCard_Icon_Open_Title";
import LABEL_ICON_CLOSE_ALT from "@salesforce/label/c.AQP_PC_BollWeb_Icon_Close_Alt";
import LABEL_ICON_CLOSE_TITLE from "@salesforce/label/c.AQP_PC_BollWeb_Icon_Close_Title";
import LABEL_INFO_ICON_DESC from "@salesforce/label/c.AQP_PC_SelectableCard_InfoIcon_Description";
import LABEL_NO_RECORDS_FOUND from "@salesforce/label/c.AQP_PC_SelectableCard_NoRecordsFound";

export default class AQP_PC_selectableCardList extends LightningElement {
    labels = {
        info: LABEL_TOAST_TITLE_INFO,
        error: LABEL_TOAST_TITLE_ERROR,
        viewAll: LABEL_VIEW_ALL,
        additionalDetails: LABEL_ADDITIONAL_DETAILS,
        iconOpenAlt: LABEL_ICON_OPEN_ALT,
        iconOpenTitle: LABEL_ICON_OPEN_TITLE,
        iconCloseAlt: LABEL_ICON_CLOSE_ALT,
        iconCloseTitle: LABEL_ICON_CLOSE_TITLE,
        infoIconDescription: LABEL_INFO_ICON_DESC,
        noRecordsFound: LABEL_NO_RECORDS_FOUND
    };
    @api maintitle;
    @api actualRecord = 10;
    @api incrementalRecord = 5;
    @api isNotSelectable = false;
    @api isnotexpandable = false;
    @api errorResult = false;
    @api noResult = false;
    @api errorResultMessage = "";
    @api noResultMessage = "";
    disableLoadRecord = false;
    @api recordlist = [];
    @api singlechoice = false;

    _selectedId = [];
    _recordlistComplete = [];
    _hasExternalSelection = false;
    handleWindowKeyDownBound;
    handleWindowPointerDownBound;

    get detailsClass() {
        return `collapsible ${this.item?.isOpen ? "open" : ""}`;
    }

    @api
    get selectedId() {
        return this._selectedId;
    }

    set selectedId(value) {
        this._hasExternalSelection = value !== undefined && value !== null;
        this._selectedId = Array.isArray(value) ? [...value] : [];
        this.syncSelectionState();
    }

    @api
    get recordlistComplete() {
        return this._recordlistComplete;
    }

    set recordlistComplete(value) {
        this._recordlistComplete = Array.isArray(value) ? JSON.parse(JSON.stringify(value)) : [];
        this.refreshVisibleRecords();
    }

    sendSelectedItem(event) {
        console.log("Full Case: ", JSON.stringify(event.currentTarget.dataset));

        const id = event.currentTarget.dataset.id;
        const selectedItem = this.recordlist.find((rec) => rec.id === id);
        console.log("Item completo:", JSON.stringify(selectedItem));

        this.dispatchEvent(
            new CustomEvent("recordclicked", {
                detail: selectedItem
            })
        );
    }

    toggleDetails(event) {
        var id = event.currentTarget.dataset.id;
        var tempRecordList = this.recordlist;
        for (var item of tempRecordList) {
            if (item.id == id) {
                item.isOpen = !item.isOpen;
                if (item.isOpen) {
                    item.css = "collapsible open";
                } else {
                    item.css = "collapsible";
                }
            }
        }
        this.recordlist = tempRecordList;
    }

    loadRecord(event) {
        var tempRecordNumber = this.actualRecord + this.incrementalRecord;
        if (tempRecordNumber > this._recordlistComplete.length) {
            tempRecordNumber = this._recordlistComplete.length;
        }
        var tempList = [];
        for (var i = 0; i < tempRecordNumber; i++) {
            tempList.push(this._recordlistComplete[i]);
            this.actualRecord = tempRecordNumber;
        }
        this.recordlist = JSON.parse(JSON.stringify(tempList));
        this.syncSelectionState();
        if (tempRecordNumber == this._recordlistComplete.length) {
            this.disableLoadRecord = true;
        }
    }

    connectedCallback(event) {
        // WCAG 2.1 2.4.7 (Verifica Contatore): il primo Tab che entra nella lista deve mostrare subito il focus visibile.
        this.handleWindowKeyDownBound = this.handleWindowKeyDown.bind(this);
        this.handleWindowPointerDownBound = this.handleWindowPointerDown.bind(this);
        window.addEventListener("keydown", this.handleWindowKeyDownBound);
        window.addEventListener("mousedown", this.handleWindowPointerDownBound);
        window.addEventListener("pointerdown", this.handleWindowPointerDownBound);

        this.refreshVisibleRecords();
    }

    disconnectedCallback() {
        window.removeEventListener("keydown", this.handleWindowKeyDownBound);
        window.removeEventListener("mousedown", this.handleWindowPointerDownBound);
        window.removeEventListener("pointerdown", this.handleWindowPointerDownBound);
    }

    preserveViewportPosition(recordId, previousTop) {
        const syncScrollPosition = () => {
            const currentItem = this.template.querySelector(`[data-id="${recordId}"]`);
            if (!currentItem) {
                return;
            }

            const currentTop = currentItem.getBoundingClientRect().top;
            const deltaY = currentTop - previousTop;

            if (Math.abs(deltaY) > 1) {
                window.scrollBy(0, deltaY);
            }
        };

        requestAnimationFrame(() => {
            requestAnimationFrame(syncScrollPosition);
        });
    }

    selectItem(event) {
        console.log("Sto in selectItem");
        var id = event.currentTarget.name;
        if (event.currentTarget.disabled) {
            return;
        }
        const currentItem = event.currentTarget.closest("[data-id]");
        const currentItemTop = currentItem ? currentItem.getBoundingClientRect().top : null;
        let selectedIds = Array.isArray(this._selectedId) ? [...this._selectedId] : [];

        if (this.singlechoice) {
            if (selectedIds.indexOf(id) >= 0) {
                for (var x of this.recordlist) {
                    if (x.id == id) {
                        x.selectedItem = false;
                        break;
                    }
                }

                selectedIds = [];
                this._selectedId = [...selectedIds];
                this.dispatchEvent(
                    new CustomEvent("recordclicked", {
                        detail: selectedIds
                    })
                );
                if (currentItemTop !== null) {
                    this.preserveViewportPosition(id, currentItemTop);
                }
                return;
            }
            selectedIds = [];
        }

        if (selectedIds.indexOf(id) >= 0) {
            selectedIds.splice(selectedIds.indexOf(id), 1);
            for (var x of this.recordlist) {
                if (x.id == id) {
                    x.selectedItem = false;
                    break;
                }
            }
        } else {
            selectedIds.push(id);
            for (var x of this.recordlist) {
                if (x.id == id) {
                    x.selectedItem = true;
                    break;
                }
            }
        }
        if (this.singlechoice) {
            var listInput = this.template.querySelectorAll("lightning-input");
            for (var item of listInput) {
                if (item.name != id) {
                    item.checked = false;
                }
            }
            for (var x of this.recordlist) {
                if (x.id != id) {
                    x.selectedItem = false;
                }
            }
        }
        this._selectedId = [...selectedIds];
        this.dispatchEvent(
            new CustomEvent("recordclicked", {
                detail: selectedIds
            })
        );
        if (currentItemTop !== null) {
            this.preserveViewportPosition(id, currentItemTop);
        }
    }

    refreshVisibleRecords() {
        if (this._recordlistComplete && this._recordlistComplete.length > 0) {
            if (this.actualRecord > this._recordlistComplete.length) {
                this.actualRecord = this._recordlistComplete.length;
            }

            this.recordlist = JSON.parse(JSON.stringify(this._recordlistComplete.slice(0, this.actualRecord)));
            this.disableLoadRecord = this.actualRecord >= this._recordlistComplete.length;
            this.noResult = false;
            this.noResultMessage = "";
            this.syncSelectionState();
        } else {
            this.recordlist = [];
            this.noResult = true;
            this.disableLoadRecord = true;
            this.noResultMessage = this.labels.noRecordsFound;
        }
    }

    syncSelectionState() {
        const selectedIds = new Set(Array.isArray(this._selectedId) ? this._selectedId : []);
        this.recordlist = (this.recordlist || []).map((item) => ({
            ...item,
            selectedItem: selectedIds.has(item.id) && !item.isOk,
            // Data Richiesta: 20260416 - Fix-BollWeb-Checkbox-Attivo
            accentCss: item.isOk ? "accent-line-green" : item.isWarning ? "accent-line-yellow" : item.isError ? "accent-line-red" : "accent-line",
            // isDisabledOverride consente ai componenti parent di forzare disabled=false indipendentemente da isOk
            isDisabled: item.isDisabledOverride !== undefined ? item.isDisabledOverride : !!item.isOk
        }));
    }

    handleLinkClick(event) {
        var id = event.currentTarget.name;
        this.dispatchEvent(
            new CustomEvent("downloadfattura", {
                detail: id
            })
        );
    }

    keyboardMode = false;

    handleWindowKeyDown(event) {
        if (event.key === "Tab") {
            this.keyboardMode = true;
        }
    }

    handleWindowPointerDown() {
        this.keyboardMode = false;
    }

    handleKeyDown(event) {
        if (event.key === "Tab") {
            this.keyboardMode = true;
        }
    }

    handleMouseDown() {
        this.keyboardMode = false;
    }

    handleCheckboxFocus(event) {
        if (this.keyboardMode) {
            event.currentTarget.classList.add("is-focused");
        }
    }

    handleCheckboxBlur(event) {
        event.currentTarget.classList.remove("is-focused");
    }
}