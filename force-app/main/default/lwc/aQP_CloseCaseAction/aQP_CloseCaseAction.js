import { LightningElement, track, api } from 'lwc';
import searchContratti from '@salesforce/apex/AQP_CloseCaseController.searchContracts';
import associateContractToCase from '@salesforce/apex/AQP_CloseCaseController.associateContractToCase';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { CloseActionScreenEvent } from 'lightning/actions';
import { getRecordNotifyChange } from 'lightning/uiRecordApi';

export default class AQP_CloseCaseAction extends LightningElement {
    @track searchKey = '';
    @track results = [];
    @track showDropdown = false;
    @track noResults = false;
    @track selectedContractId;

    @api recordId;
    isLoading = false;
    placeholder = 'Cerca contratto...';
    labelHeader = 'Chiusura del case di voltura';
    label = 'Contratto';

    get comboboxClass() {
        return `slds-combobox_container ${this.showDropdown ? 'slds-is-open' : ''}`;
    }

    get dropdownClass() {
        return this.results.length > 10
            ? 'slds-dropdown slds-dropdown_fluid slds-dropdown_length-with-icon-10'
            : 'slds-dropdown slds-dropdown_fluid slds-dropdown_length-10';
    }

    closeModal() {
        this.dispatchEvent(new CloseActionScreenEvent());
    }

   onSearchKeyChange(event) {
    this.searchKey = event.target.value;
    this.selectedContractId = null; // Reset selected contract
    if (this.searchKey.length >= 2) {
        searchContratti({ searchKey: this.searchKey })
            .then(data => {
                this.results = JSON.parse(data);
                this.showDropdown = true;
                this.noResults = this.results.length === 0;
            })
            .catch(() => {
                this.results = [];
                this.showDropdown = true;
                this.noResults = true;
            });
    } else {
        this.results = [];
        this.showDropdown = false;
    }
}
    onInputFocus() {
        if (this.searchKey.length >= 2) {
            this.onSearchKeyChange({ target: { value: this.searchKey } });
        }
    }

    selectItem(event) {
        const selectedId = event.currentTarget.dataset.id;
        const selectedName = event.currentTarget.dataset.name;
        this.selectedContractId = selectedId;
        this.searchKey = selectedName;
        this.showDropdown = false;
    }

    handleSave() {
        this.isLoading = true;
    if (!this.selectedContractId) {
        const match = this.results.find(
            item => item.ContractNumber === this.searchKey
        );

        if (match) {
            this.selectedContractId = match.Id;
        } else {
            this.isLoading = false;
            this.showToast('Errore', 'Il contratto inserito non è valido. Seleziona un contratto dall\'elenco.', 'error');
            return;
        }
    }

    associateContractToCase({ caseId: this.recordId, contractId: this.selectedContractId })
        .then(result => {
            this.isLoading = false;
            if (result.success) {
                this.showToast('Successo', result.message, 'success');
                getRecordNotifyChange([{ recordId: this.recordId }]);
                this.dispatchEvent(new CloseActionScreenEvent());
                
            } else {
                this.showToast('Errore', result.message, 'error');
            }
        })
        .catch(error => {
            this.isLoading = false;
            this.showToast('Errore', error.body?.message || 'Errore durante il salvataggio.', 'error');
        });
}



    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
}