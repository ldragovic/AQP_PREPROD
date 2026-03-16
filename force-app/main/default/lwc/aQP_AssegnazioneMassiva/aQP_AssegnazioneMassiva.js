import { LightningElement, track, wire } from 'lwc';
import getCases from '@salesforce/apex/AQP_AssegnazioneMassivaController.getCases';
import getUsers from '@salesforce/apex/AQP_AssegnazioneMassivaController.getUsers';
import updateCaseOwner from '@salesforce/apex/AQP_AssegnazioneMassivaController.updateCaseOwner';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class aQP_AssegnazioneMassiva extends LightningElement {
    @track cases = [];
    @track userOptions = [];
    @track selectedOwnerId;
    @track caseNumberFilter = '';
    @track loading = false;
    @track isFirstPage = true;
    @track isLastPage = false;
    @track pageSize = 50;
    @track currentPage = 1;

    // Get users from Apex to populate the owner selection dropdown
    @wire(getUsers)
    wiredUsers({ error, data }) {
        if (data) {
            this.userOptions = data.map(user => ({
                label: user.Name,
                value: user.Id
            }));
        } else if (error) {
            console.error('Error retrieving users: ', error);
        }
    }

    // Get cases from Apex based on page and filter
    @wire(getCases, { pageSize: '$pageSize', pageNumber: '$currentPage', caseNumberFilter: '$caseNumberFilter' })
    wiredCases({ error, data }) {
        if (data) {
            this.cases = data.cases;
            this.isFirstPage = data.isFirstPage;
            this.isLastPage = data.isLastPage;
        } else if (error) {
            console.error('Error retrieving cases: ', error);
        }
    }

    // Handle changes in the filter input (case number)
    handleFilterChange(event) {
        this.caseNumberFilter = event.target.value;
        this.currentPage = 1; // Reset to first page on filter change
        this.loading = true;
    }

    // Handle change in selected owner for mass update
    handleOwnerChange(event) {
        this.selectedOwnerId = event.target.value;
    }

    // Handle checkbox change (select individual case)
    handleCheckboxChange(event) {
        const caseId = event.target.dataset.id;
        const selected = event.target.checked;
        this.cases = this.cases.map(caseItem => {
            if (caseItem.Id === caseId) {
                caseItem.selected = selected;
            }
            return caseItem;
        });
    }

    // Handle "Select All" checkbox change
    handleSelectAll(event) {
        const selectAll = event.target.checked;
        this.cases = this.cases.map(caseItem => {
            caseItem.selected = selectAll;
            return caseItem;
        });
    }

    // Handle next page button click
    handleNextPage() {
        this.currentPage += 1;
        this.loading = true;
    }

    // Handle previous page button click
    handlePreviousPage() {
        this.currentPage -= 1;
        this.loading = true;
    }

    // Update the selected cases' owner
    handleUpdateOwner() {
        const selectedCases = this.cases.filter(caseItem => caseItem.selected);
        if (selectedCases.length > 0 && this.selectedOwnerId) {
            this.loading = true;
            updateCaseOwner({ caseIds: selectedCases.map(caseItem => caseItem.Id), newOwnerId: this.selectedOwnerId })
                .then(() => {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: 'Success',
                            message: `${selectedCases.length} case(s) updated successfully.`,
                            variant: 'success'
                        })
                    );
                    this.loading = false;
                    this.currentPage = 1; // Reset to the first page
                })
                .catch(error => {
                    console.error('Error updating cases: ', error);
                    this.loading = false;
                });
        } else {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: 'Please select at least one case and a new owner.',
                    variant: 'error'
                })
            );
        }
    }
}