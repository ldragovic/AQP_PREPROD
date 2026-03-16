import { LightningElement, api, track } from "lwc";
import searchTassonomie from "@salesforce/apex/AQP_Sportello_Comnuale_Controller.searchTassonomie";

export default class aQP_CustomLookup extends LightningElement {
    @api label;
    @api placeholder;
    @api iconName;
    searchKey = "";
    results = [];
    showDropdown = false;
    noResults = false;

    noResult() {
        this.noResults = this.showDropdown && this.results.length === 0;
    }

    get comboboxClass() {
        return ["slds-combobox", "slds-dropdown-trigger", "slds-dropdown-trigger_click", this.showDropdown ? "slds-is-open" : ""].join(" ");
    }

    onSearchKeyChange(event) {
        this.searchKey = event.target.value;
        if (this.searchKey.length >= 2) {
            searchTassonomie({ searchKey: this.searchKey })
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
            this.results = [];
            this.showDropdown = false;
        }
    }

    onInputFocus() {
        if (this.results.length) {
            this.showDropdown = true;
        }
    }

    selectItem(event) {
        event.preventDefault(); // evita blur
        const selectedId = event.currentTarget.dataset.id;
        const selectedName = event.currentTarget.dataset.name;
        this.showDropdown = false;
        this.searchKey = selectedName;

        // emitto evento al parent
        this.dispatchEvent(
            new CustomEvent("lookupupdate", {
                detail: { selectedId, selectedName }
            })
        );
    }
}