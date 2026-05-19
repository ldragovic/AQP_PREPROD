import { LightningElement, api } from "lwc";
import { NavigationMixin } from "lightning/navigation";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import AQP_CONTRACT from "@salesforce/schema/Contract";
import getBpList from "@salesforce/apex/AQP_PC_ProcessiController.getCustomerBpList";
import getContractList from "@salesforce/apex/AQP_PC_ProcessiController.getCustomerContractsList";
import LABEL_DRAFT_NUMBER from "@salesforce/label/c.AQP_PC_Bozza_Numero";
import LABEL_DRAFT_LAST_MODIFIED from "@salesforce/label/c.AQP_PC_Bozza_Ultima_Modifica";
import LABEL_DRAFT_SAVE_BUTTON from "@salesforce/label/c.AQP_PC_Button_Salva_Bozza";
import LABEL_CONTRACT_CHANGE_BUTTON from "@salesforce/label/c.AQP_PC_Button_Modifica_Contratto";
import LABEL_BACK_BUTTON from "@salesforce/label/c.AQP_PC_Button_Indietro";
import LABEL_NEXT_BUTTON from "@salesforce/label/c.AQP_PC_Button_Avanti";
import LABEL_SPINNER_TITLE from "@salesforce/label/c.AQP_PC_Spinner_Title";
import LABEL_SPINNER_MESSAGE from "@salesforce/label/c.AQP_PC_Spinner_Message";
import LABEL_TOAST_DRAFT_ERROR from "@salesforce/label/c.AQP_PC_Toast_Draft_Error";
import LABEL_TOAST_DRAFT_SUCCESS from "@salesforce/label/c.AQP_PC_Toast_Draft_Success";
import LABEL_TOAST_DRAFT_SELECT from "@salesforce/label/c.AQP_PC_Draft_Select";
import LABEL_TOAST_DRAFT_DELETE from "@salesforce/label/c.AQP_PC_TOAST_Draft_Delete";
import LABEL_TICKET_CREATE_SUCCESS from "@salesforce/label/c.AQP_PC_Ticket_Create_Success";
import LABEL_TICKET_CREATE_ERROR from "@salesforce/label/c.AQP_PC_Ticket_Create_Error";
import LABEL_TOAST_TITLE_ERROR from "@salesforce/label/c.AQP_PC_Toast_Title_Error";
import LABEL_TOAST_TITLE_SUCCESS from "@salesforce/label/c.AQP_PC_Toast_Title_Success";
import LABEL_TOAST_TITLE_WARNING from "@salesforce/label/c.AQP_PC_Toast_Title_Warning";
import LABEL_TOAST_SELECT_BP_WARNING from "@salesforce/label/c.AQP_PC_Select_BP_Message";
import LABEL_DATA_RECAP_TITLE from "@salesforce/label/c.AQP_PC_Data_Recap_Title";
import LABEL_BUTTON_CREATE_CASE from "@salesforce/label/c.AQP_PC_Button_Create_Ticket";
import LABEL_INFO_LAST_MODIFIED_DATE from "@salesforce/label/c.AQP_PC_Last_Modified_Date";
import LABEL_INFO_NO_BP from "@salesforce/label/c.AQP_PC_No_Bp_Message";
import LABEL_INFO_BP_ERROR from "@salesforce/label/c.AQP_PC_BP_Error";
import LABEL_INFO_NO_CONTRACT from "@salesforce/label/c.AQP_PC_No_Contract_Message";
import LABEL_INFO_CONTRACT_ERROR from "@salesforce/label/c.AQP_PC_Contract_Error";
import LABEL_ASSOCIA_BP_MESSAGE from "@salesforce/label/c.AQP_PC_Associa_BP_Message";
import LABEL_NOT_ALLOW_NO_BP from "@salesforce/label/c.AQP_PC_NotAllowService_NoBP";
import LABEL_SEARCH from "@salesforce/label/c.AQP_PC_ricercaEstrattoConto";
import LABEL_MYSUPPLIES from "@salesforce/label/c.AQP_PC_MySupplies";
import LABEL_MYSUPPLIESDESC from "@salesforce/label/c.AQP_PC_MySuppliesDesc";
import LABEL_LINKBP from "@salesforce/label/c.AQP_PC_Button_Associa_BP";
import LABEL_VIEWALL from "@salesforce/label/c.AQP_PC_ViewAll";
import LABEL_ACCOUNT_HOLDER from "@salesforce/label/c.AQP_PC_AccountHolder";
import LABEL_BP_CODE from "@salesforce/label/c.AQP_PC_AFCons_BpCode";
import LABEL_CONTRACTN from "@salesforce/label/c.AQP_PC_AFCons_ContractNumber";
import LABEL_ADDRESS from "@salesforce/label/c.AQP_PC_Label_Indirizzo";
import LABEL_STATUS from "@salesforce/label/c.AQP_PC_RecordDetail_Label_Status";
import LABEL_VIEW_DETAILS from "@salesforce/label/c.AQP_PC_ViewDetails";
import LABEL_SUPPLY_FILTERS from "@salesforce/label/c.AQP_PC_SupplyFilters";
import LABEL_CONTRACT_STATUS from "@salesforce/label/c.AQP_PC_ContractStatus";
import LABEL_CONTRACT_NUMBER from "@salesforce/label/c.AQP_PC_AFCons_ContractNumber";
import LABEL_CONTRACT_STATUS_ACTIVE from "@salesforce/label/c.AQP_PC_ContractStatusActive";
import LABEL_CONTRACT_STATUS_TERMINATED from "@salesforce/label/c.AQP_PC_ContractStatusTerminated";
import LABEL_NAVIGATION_ERROR_TITLE from "@salesforce/label/c.AQP_PC_CustomHeader_Toast_Navigation_Error_Title";
import LABEL_FORNITURE_CARD_ARIA from "@salesforce/label/c.AQP_PC_FornitureList_Aria_Card";
import LABEL_FORNITURE_VIEWALL_ARIA from "@salesforce/label/c.AQP_PC_FornitureList_Aria_ViewAll";
import LABEL_FILTER_ZERO_RESULT from "@salesforce/label/c.AQP_PC_FilterZeroResult";
//START 02/12/2025 AM - U121
import LABEL_BUTTON_FILTER from "@salesforce/label/c.AQP_PC_FilterButton_Label";
//END 02/12/2025 AM - U121

import iconZip from "@salesforce/resourceUrl/AQP_PC_Icons";

export default class AQP_PC_FornitureListLwc extends NavigationMixin(LightningElement) {
    /**
     * Verifica se il path URL contiene 'myaqp' (agnostico rispetto a language subpath).
     * Supporta:
     * - /myaqp?tab=forniture
     * - /en-US/myaqp?tab=forniture
     * - /it/myaqp (con qualsiasi language code)
     */
    isMyaqpPage() {
        const pathname = window.location.pathname;
        return pathname.includes("/myaqp");
    }

    labels = {
        draftNumberTitle: LABEL_DRAFT_NUMBER,
        draftUltimaModificaTitle: LABEL_DRAFT_LAST_MODIFIED,
        draftSaveButton: LABEL_DRAFT_SAVE_BUTTON,
        changeContractButton: LABEL_CONTRACT_CHANGE_BUTTON,
        backButton: LABEL_BACK_BUTTON,
        nextButton: LABEL_NEXT_BUTTON,
        spinnerTitle: LABEL_SPINNER_TITLE,
        spinnerMessage: LABEL_SPINNER_MESSAGE,
        toastDraftSuccess: LABEL_TOAST_DRAFT_SUCCESS,
        toastDraftError: LABEL_TOAST_DRAFT_ERROR,
        toastDraftSelect: LABEL_TOAST_DRAFT_SELECT,
        toastDraftDelete: LABEL_TOAST_DRAFT_DELETE,
        ticketCreated: LABEL_TICKET_CREATE_SUCCESS,
        ticketCreateError: LABEL_TICKET_CREATE_ERROR,
        toastTitleSuccess: LABEL_TOAST_TITLE_SUCCESS,
        toastTitleError: LABEL_TOAST_TITLE_ERROR,
        toastTitleWarning: LABEL_TOAST_TITLE_WARNING,
        selectBpWarning: LABEL_TOAST_SELECT_BP_WARNING,
        dateRecapInfo: LABEL_DATA_RECAP_TITLE,
        buttonCreateCase: LABEL_BUTTON_CREATE_CASE,
        lastModifiedDateMessage: LABEL_INFO_LAST_MODIFIED_DATE,
        noBpMessage: LABEL_INFO_NO_BP,
        bpRetrieveError: LABEL_INFO_BP_ERROR,
        noContractMessage: LABEL_INFO_NO_CONTRACT,
        contractRetrieveError: LABEL_INFO_CONTRACT_ERROR,
        associaBpMessage: LABEL_ASSOCIA_BP_MESSAGE,
        notAllowNoBP: LABEL_NOT_ALLOW_NO_BP,
        labelRicerca: LABEL_SEARCH,
        mySupplies: LABEL_MYSUPPLIES,
        mySuppliesDesc: LABEL_MYSUPPLIESDESC,
        linkBP: LABEL_LINKBP,
        viewAll: LABEL_VIEWALL,
        accountHolder: LABEL_ACCOUNT_HOLDER,
        bpCode: LABEL_BP_CODE,
        contractN: LABEL_CONTRACTN,
        address: LABEL_ADDRESS,
        status: LABEL_STATUS,
        viewDetails: LABEL_VIEW_DETAILS,
        supplyFilters: LABEL_SUPPLY_FILTERS,
        contractStatus: LABEL_CONTRACT_STATUS,
        contractNumber: LABEL_CONTRACT_NUMBER,
        contractStatusActive: LABEL_CONTRACT_STATUS_ACTIVE,
        contractStatusTerminated: LABEL_CONTRACT_STATUS_TERMINATED,
        navigationErrorTitle: LABEL_NAVIGATION_ERROR_TITLE,
        fornitureCardAriaLabel: LABEL_FORNITURE_CARD_ARIA,
        fornitureViewAllAriaLabel: LABEL_FORNITURE_VIEWALL_ARIA,
        filterZeroResult: LABEL_FILTER_ZERO_RESULT,
        //START 02/12/2025 AM - U121
        buttonFilterLabel: LABEL_BUTTON_FILTER
        //END 02/12/2025 AM - U121
    };
    titleIcon = iconZip + "/utility/water_60.png";
    showFilter = false;
    isFilterOpen = false;
    cssFilter = "collapsible";
    hideViewAll = false;
    isLoading = true;
    @api nome = "Mario Rossi";
    @api contractNumber = "AQP-0023456";
    @api address = "Via delle Fonti 12, 70100 Bari (BA)";
    listAccountId = [];
    a11yStatusMessage = "";
    fornitureObject = [];
    allContracts = [];
    showFilteredNoResult = false;
    focusFiltersOnOpen = false;

    get optionsStatus() {
        return [
            { label: " - ", value: "" },
            { label: this.labels.contractStatusActive, value: "03" },
            { label: this.labels.contractStatusTerminated, value: "05" }
        ];
    }

    goToAssociaBP() {
        this[NavigationMixin.Navigate]({
            type: "comm__namedPage",
            attributes: { name: "AQP_Associazione_BP__c" }
        });
    }

    handleFiltersToggleKeydown(event) {
        // WCAG 2.1 2.4.3 (Mie Forniture): autofocus nel pannello solo su attivazione da tastiera
        if (event.key === "Enter" || event.key === " ") {
            this.focusFiltersOnOpen = true;
        }
    }

    toggleFilter(event) {
        this.isFilterOpen = !this.isFilterOpen;
        this.cssFilter = this.isFilterOpen ? "collapsible open" : "collapsible";
        // WCAG 2.1 4.1.3 (Mie Forniture): messaggio breve in live region quando il pannello cambia stato
        this.a11yStatusMessage = this.isFilterOpen ? "Pannello filtri forniture aperto." : "Pannello filtri forniture chiuso.";
        if (this.isFilterOpen) {
            const openedByKeyboard = this.focusFiltersOnOpen || event?.detail === 0;
            this.focusFiltersOnOpen = false;
            if (!openedByKeyboard) {
                return;
            }
            requestAnimationFrame(() => {
                // WCAG 2.1 2.4.3 (Mie Forniture): focus al primo campo disponibile quando i filtri diventano interattivi
                const firstFilterField = this.template.querySelector('[data-id="contactStatus"]');
                firstFilterField?.focus();
            });
            return;
        }
        this.focusFiltersOnOpen = false;
        requestAnimationFrame(() => {
            // WCAG 2.1 2.4.3 (Mie Forniture): in chiusura ritorna il focus al trigger per mantenere ordine logico
            const filterToggleButton = this.template.querySelector('[data-id="filtersToggleButton"]');
            filterToggleButton?.focus();
        });
    }

    handleFiltersPanelKeydown(event) {
        // WCAG 2.1 2.1.1 (Mie Forniture): ESC chiude il pannello filtri senza impedimenti da tastiera
        if ((event.key === "Escape" || event.key === "Esc") && this.isFilterOpen) {
            event.preventDefault();
            event.stopPropagation();
            this.toggleFilter();
        }
    }

    handleFilterChange() {
        this.a11yStatusMessage = "Filtro forniture aggiornato. Premi Ricerca per applicare i filtri.";
    }

    resetFilters() {
        ["contactStatus", "address", "contractNumber"].forEach((dataId) => {
            this.template.querySelectorAll(`[data-id="${dataId}"]`)?.forEach((field) => {
                field.value = "";
            });
        });
        this.a11yStatusMessage = "Filtri forniture azzerati.";
        this.applyContractFilters();
    }

    async connectedCallback(event) {
        if (this.isMyaqpPage()) {
            this.hideViewAll = true;
            this.showFilter = true;
            this.isFilterOpen = false;
        }
        this.isLoading = true;
        try {
            await this.getBusinessPartnerInfo();
            await this.getContractByBP();
        } finally {
            this.isLoading = false;
        }
    }

    async searchForniture(event) {
        this.a11yStatusMessage = "Ricerca forniture in corso.";
        this.applyContractFilters();
    }

    async getBusinessPartnerInfo() {
        try {
            this.listAccountId = [];
            const result = await getBpList({});
            if ((result?.length || 0) > 0) {
                for (var acc of result) {
                    this.listAccountId.push(acc.Id);
                }
            } else {
            }
        } catch (error) {
            throw error;
        }
    }

    checkIsNullField(fieldValue) {
        return fieldValue === null || fieldValue === undefined || fieldValue === "";
    }

    getFilterValue(dataId) {
        return this.template.querySelector(`[data-id="${dataId}"]`)?.value?.trim?.() || "";
    }

    async getContractByBP() {
        try {
            const result = await getContractList({
                accountId: this.listAccountId
            });

            if ((result?.length || 0) > 0) {
                this.allContracts = [];
                this.showNoResult = false;
                for (var contr of result) {
                    if (contr.AQP_Stato_Contratto__c != "05") {
                        contr.AQP_Stato_Contratto__c = "03";
                    }

                    //START 26/11/2025 AM - U51
                    contr.StatoDaVedere = this.setStatusLabel(contr.AQP_Stato_Contratto__c);
                    //END 26/11/2025 AM - U51
                    const contractNumber = contr.AQP_Numero_Contratto__c || "";
                    contr.a11yViewDetailsLabel = `${this.labels.viewDetails} ${this.labels.contractN} ${contractNumber}`;
                    contr.a11yCardLabel = `${this.labels.fornitureCardAriaLabel} ${this.labels.contractN} ${contractNumber} ${this.labels.status} ${contr.StatoDaVedere}`;
                    this.enrichContractDisplayFields(contr);
                    this.allContracts.push(contr);
                }
                this.applyContractFilters();
            } else {
                this.allContracts = [];
                this.fornitureObject = [];
                this.showNoResult = true;
                this.showFilteredNoResult = false;
                this.hideViewAll = true;
                this.a11yStatusMessage = "Nessuna fornitura trovata con i filtri selezionati.";
            }
        } catch (error) {
            throw error;
        }
    }

    applyContractFilters() {
        let filteredContracts = [...this.allContracts];

        if (this.showFilter) {
            const statocontr = this.getFilterValue("contactStatus");
            const numContract = this.getFilterValue("contractNumber");
            const address = this.getFilterValue("address");

            filteredContracts = filteredContracts.filter((contr) => {
                if (!this.checkIsNullField(statocontr) && contr.AQP_Stato_Contratto__c != statocontr) {
                    return false;
                }
                if (!this.checkIsNullField(numContract) && contr.AQP_Numero_Contratto__c.indexOf(numContract) < 0) {
                    return false;
                }
                if (
                    !this.checkIsNullField(address) &&
                    (contr.searchableAddressName || "").indexOf(address.toUpperCase()) < 0
                ) {
                    return false;
                }
                return true;
            });
        }

        this.fornitureObject = this.hideViewAll ? filteredContracts : filteredContracts.slice(0, 4);
        this.showNoResult = false;
        this.showFilteredNoResult = this.fornitureObject.length === 0;

        if (this.showFilteredNoResult) {
            this.a11yStatusMessage = "Nessuna fornitura trovata con i filtri selezionati.";
        } else {
            this.a11yStatusMessage = `${this.fornitureObject.length} forniture trovate.`;
        }
    }

    //START 26/11/2025 AM - U51
    setStatusLabel(status) {
        if (status !== null && status !== undefined && status !== "") {
            return status === "05" ? this.labels.contractStatusTerminated : this.labels.contractStatusActive;
        }
        return "";
    }
    //END 26/11/2025 AM - U51

    enrichContractDisplayFields(contract) {
        const account = contract?.Account || {};
        const parent = account?.Parent || {};
        const premises =
            contract?.AQP_Asset__r?.vlocity_cmt__ServicePointId__r?.vlocity_cmt__PremisesId__r || account?.vlocity_cmt__PremisesId__r || {};

        contract.bpCode = parent?.AQP_Business_Partner__c || "-";
        contract.accountHolder = parent?.Name || account?.Name || "-";

        const street = premises?.vlocity_cmt__StreetAddress__c || "";
        const unit = premises?.vlocity_cmt__UnitNumber__c || "";
        const city = premises?.vlocity_cmt__City__c || "";
        const state = premises?.vlocity_cmt__State__c || "";
        const postalCode = premises?.vlocity_cmt__PostalCode__c || "";
        const country = premises?.vlocity_cmt__Country__c || "";

        contract.addressLine1 = [street, unit].filter((value) => value).join(", ");

        const cityState = city ? `${city}${state ? ` (${state})` : ""}` : "";
        contract.addressLine2 = [cityState, postalCode, country].filter((value) => value).join(" - ");
        contract.searchableAddressName = (premises?.Name || "").toUpperCase();
    }

    handleRecordClicked(event) {
        let recordId = event.currentTarget.name;
        this.navigateToRecord(recordId);
    }

    handleCardClick(event) {
        const recordId = event.currentTarget.dataset.recordId;
        if (recordId) {
            this.navigateToRecord(recordId);
        }
    }

    handleCardKeydown(event) {
        if (event.key === "Enter" || event.key === " ") {
            event.preventDefault();
            this.handleCardClick(event);
        }
    }

    navigateToRecord(recordId) {
        console.log("Navigo verso: ", recordId);
        this[NavigationMixin.Navigate]({
            type: "standard__recordPage",
            attributes: {
                recordId: recordId,
                objectApiName: AQP_CONTRACT.objectApiName,
                actionName: "view"
            }
        });
    }

    handleNavigation(event) {
        event.preventDefault();
        const pageName = event.currentTarget.dataset.page;
        const tab = event.currentTarget.dataset.tab; // possibile valore tab

        const state = {};
        if (tab) {
            state.tab = tab; // passa tab come parametro nel state
        }

        try {
            this[NavigationMixin.Navigate]({
                type: "comm__namedPage",
                attributes: {
                    name: pageName
                },
                state: state
            });
            this.isUserMenuMobileOpen = false;
            this.isUserMenuOpen = false;
        } catch (error) {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: this.labels.navigationErrorTitle,
                    message: error.body ? error.body.message : error.message,
                    variant: "error"
                })
            );
            console.error("Navigation error:", error);
        }
    }
}