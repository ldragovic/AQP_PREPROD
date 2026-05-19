import { LightningElement, api, track } from "lwc";
import searchAteco from "@salesforce/apex/AQP_PC_UlterioriDettagli_Utility.searchAteco";
import searchComune from "@salesforce/apex/AQP_PC_UlterioriDettagli_Utility.searchComune";

export default class aQP_CustomLookup extends LightningElement {
    @api label;
    @api lookupId;
    @api placeholder;
    @api iconName;
    _searchKey = "";
    results = [];
    showDropdown = false;
    noResults = false;
    @api
    disabledValue = false;
    @api
    selectedLabel = "";
    showdesc = false;

    @track hasError = false;
    @track errorMessage = "";

    noResult() {
        this.noResults = this.showDropdown && this.results.length === 0;
    }

    get comboboxClass() {
        return ["slds-combobox", "slds-dropdown-trigger", "slds-dropdown-trigger_click", this.showDropdown ? "slds-is-open" : "", this.hasError ? "slds-has-error" : ""].join(" ");
    }

    get displayInputValue() {
        if (this.disabledValue) {
            return this.selectedLabel || this.toShow || this._searchKey || "";
        }
        return this._searchKey || "";
    }

    get displaySelectedValue() {
        return this.selectedLabel || this.toShow || this._searchKey || "";
    }

    @api
    get searchKey() {
        return this._searchKey;
    }

    set searchKey(value) {
        this._searchKey = value;
        // Auto-populate toShow when a value is set from parent (e.g., from database)
        if (value && value !== "") {
            this.callSearch(value);
        } else {
            this.toShow = "";
            this.isValueSelected = false;
        }
    }

    @api
    setCustomValidity(message) {
        this.errorMessage = message;
        this.hasError = !!message;
    }

    @api
    resetValidity() {
        this.hasError = false;
        this.errorMessage = "";
    }
    toShow = "";

    @api
    callSearch(value) {
        this._searchKey = value;
        if (this._searchKey == "" || this._searchKey == undefined) {
            this._searchKey = "";

            this.toShow = "";
            return;
        }
        if (this.label == "Codice Ateco") {
            this.showdesc = true;
            searchAteco({ searchKey: this._searchKey })
                .then((data) => {
                    this.results = JSON.parse(data);
                    this.showDropdown = false;
                    this.toShow = this.results[0].Name;
                    this.isValueSelected = true;
                })
                .catch(() => {
                    this.results = [];
                    this.showDropdown = true;
                });
        } else {
            this.showdesc = false;
            searchComune({ searchKey: this._searchKey })
                .then((data) => {
                    this.results = JSON.parse(data);
                    this.showDropdown = false;
                    this.toShow = this.results[0].Name;
                    this.isValueSelected = true;
                })
                .catch(() => {
                    this.results = [];
                    this.showDropdown = true;
                });
        }
    }

    onSearchKeyChange(event) {
        if (this.disabledValue) {
            return;
        }
        this._searchKey = event.target.value;
        if (this._searchKey.length >= 2) {
            if (this.label == "Codice Ateco") {
                this.showdesc = true;
                searchAteco({ searchKey: this._searchKey })
                    .then((data) => {
                        this.results = JSON.parse(data);
                        this.showDropdown = true;
                        this.noResult();
                    })
                    .catch(() => {
                        this.results = [];
                        this.showDropdown = true;
                    });
            } else {
                this.showdesc = false;
                searchComune({ searchKey: this._searchKey })
                    .then((data) => {
                        this.results = JSON.parse(data);
                        this.showDropdown = true;
                        this.noResult();
                    })
                    .catch(() => {
                        this.results = [];
                        this.showDropdown = true;
                    });
            }
        } else {
            this.results = [];
            this.showDropdown = false;
        }
    }

    onInputFocus() {
        if (this.disabledValue) {
            this.showDropdown = false;
            return;
        }
        if (this.results.length) {
            this.showDropdown = true;
        }
    }
    isValueSelected = false;
    selectItem(event) {
        event.preventDefault(); // evita blur
        const selectedId = event.currentTarget.dataset.id;
        const selectedName = event.currentTarget.dataset.name;
        this.showDropdown = false;
        this._searchKey = selectedId;
        this.toShow = selectedName;
        this.selectedLabel = selectedName;
        this.isValueSelected = true;
        var labelObj = this.label;
        // emitto evento al parent
        this.dispatchEvent(
            new CustomEvent("lookupupdate", {
                detail: { selectedId, selectedName, labelObj, lookupId: this.lookupId }
            })
        );
    }

    @api
    resetValue() {
        this._searchKey = "";
        this.toShow = "";
        this.isValueSelected = false;
    }

    handleCommit() {
        this._searchKey = "";
        this.toShow = "";
        this.isValueSelected = false;
        var labelObj = this.label;
        this.dispatchEvent(
            new CustomEvent("lookupupdate", {
                detail: { selectedId: undefined, selectedName: undefined, labelObj, lookupId: this.lookupId }
            })
        );
    }
}