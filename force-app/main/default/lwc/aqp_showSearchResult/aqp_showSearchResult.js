/**
 * Created by Do.Migliaccio on 22/11/2023.
 * LWC Utilizzato per mostrare i risultati della ricerca nel wizardAnagrafica
 */

import { LightningElement, api, track } from "lwc";
import getBPWrapper from "@salesforce/apex/AQP_WizardAnagraficaController.getBPWrapper";
import { FlowAttributeChangeEvent } from "lightning/flowSupport";

import { FlowNavigationBackEvent, FlowNavigationNextEvent } from "lightning/flowSupport";

const columns = [
    { label: "Codice BP", fieldName: "CodiceBP", initialWidth: 100 },
    { label: "Nome BP", fieldName: "NomeBP", initialWidth: 200 },
    { label: "Codice Fiscale", fieldName: "CodiceFiscale", initialWidth: 180 },
    { label: "Partita IVA", fieldName: "PartitaIva", initialWidth: 100 },
    { label: "Codice CA", fieldName: "CodiceCA", initialWidth: 120 },
    { label: "Numero Contratto", fieldName: "NumeroContratto", initialWidth: 100 },
    { label: "Stato Contratto", fieldName: "statoContratto", initialWidth: 200 },
    { label: "Indirizzo", fieldName: "Indirizzo", wrapText: true, initialWidth: 200 },
    { label: "Matricola Contatore", fieldName: "MatricolaContatoreEsercizio", initialWidth: 100 },
    { label: "Tipologia servizio", fieldName: "TipologiaServizio", initialWidth: 100 },
    { label: "Tipologia uso", fieldName: "TipologiaUso", initialWidth: 100 }
];
//TODO: Valori delle righe è possibile farli clickabili?
export default class AqpShowSearchResult extends LightningElement {
    columns = columns;
    @track data = [];
    loadMoreStatus;
    @api totalNumberOfRows;

    @api selectedBPFlow;
    @track selectedRow;
    @track showErrorMessage = false;
    @track showErrorMessageSelection = false;
    @track errorMessage;

    //Variabili di output - Start
    @api contractIdOutput;
    @api businessPartnerIdOutput;
    @api billingAccountIdOutput;
    @api bpAccountRecordTypeIdOutput;
    @api bpCFOutput;
    @api bpCodeOutput;
    //Variabili di output - End
    @api caseId;

    //Variabili per navigazione Flow - Start
    @api availableActions = [];
    @api goToCreaNewCA = false;
    //Variabili per navigazione Flow - End
    @api accountId = "";
    //Variabili di input - Start
    @api isNuovoAllaccioOrVoltura; //Li obblighiamo a scegliere CreaCA deselezionando le righe della tabella e il tasto procedi a false
    //Variabili di input - End

    connectedCallback() {
        var accountBP = JSON.stringify(this.selectedBPFlow);
        this.accountId = this.selectedBPFlow[0].Id;
        getBPWrapper({ accountFromFlow: accountBP, caseId: this.caseId })
            .then((res) => {
                if (res) {
                    //res dovrebbe ritornare il bpWrapper che dovrebbe popolare la tabella.
                    console.log(res);
                    this.data = [...res];
                    console.log("size: ", this.data.length);
                    /*if(this.data.length == 0){
                        this.showErrorMessage = true;
                        this.errorMessage = 'Errore nella ricerca: Non sono stati trovati ServicePoints associati al contratto.';
                    }*/
                } else {
                    this.showErrorMessage = true;
                    this.errorMessage = "Errore nella ricerca. Riprovare con altri parametri.";
                }
            })
            .catch((err) => {
                console.log("## connectedCallback - AqpShowSearchResult - Error => ", err);
            });
    }

    loadMoreData(event) {
        //Display a spinner to signal that data is being loaded
        event.target.isLoading = true;
        //Display "Loading" when more data is being loaded
        this.loadMoreStatus = "Loading";
        fetchData(50).then((data) => {
            if (data.length >= this.totalNumberOfRows) {
                event.target.enableInfiniteLoading = false;
                this.loadMoreStatus = "No more data to load";
            } else {
                const currentData = this.data;
                //Appends new data to the end of the table
                const newData = currentData.concat(data);
                this.data = newData;
                this.loadMoreStatus = "";
            }
            event.target.isLoading = false;
        });
    }

    handleRowSelection(event) {
        const selectedRow = event.detail.selectedRows;
        console.log("JSON.stringify(event): " + JSON.stringify(event.detail));
        console.log("selectedRow.ContractId: " + selectedRow[0].ContractId);
        console.log("selectedRow.BusinessPartnerId: " + selectedRow[0].BusinessPartnerId);
        console.log("selectedRow.CustomerAccountId: " + selectedRow[0].BillingAccountId);
        this.contractIdOutput = selectedRow[0].ContractId;
        this.businessPartnerIdOutput = selectedRow[0].BusinessPartnerId;
        this.billingAccountIdOutput = selectedRow[0].BillingAccountId;
        this.bpAccountRecordTypeIdOutput = selectedRow[0].BPAccountRecordTypeId;
        this.bpCFOutput = selectedRow[0].CodiceFiscale;
        this.showErrorMessageSelection = false;

        const attributeChangeEvent = new FlowAttributeChangeEvent("contractIdOutput", this.contractIdOutput);
        this.dispatchEvent(attributeChangeEvent);

        const attributeChangeEvent2 = new FlowAttributeChangeEvent("businessPartnerIdOutput", this.accountId);
        this.dispatchEvent(attributeChangeEvent2);

        const attributeChangeEvent3 = new FlowAttributeChangeEvent("billingAccountIdOutput", this.billingAccountIdOutput);
        this.dispatchEvent(attributeChangeEvent3);

        const attributeChangeEvent4 = new FlowAttributeChangeEvent("bpAccountRecordTypeIdOutput", this.bpAccountRecordTypeIdOutput);
        this.dispatchEvent(attributeChangeEvent4);

        const attributeChangeEvent5 = new FlowAttributeChangeEvent("bpCFOutput", this.bpCFOutput);
        this.dispatchEvent(attributeChangeEvent5);

        console.log("handleRowSelection - End");
        //this.handleGoNext(event);
    }

    handleNavigationToCA(event) {
        this.goToCreaNewCA = true;
        const attributeChangeEvent = new FlowAttributeChangeEvent("goToCreaNewCAFromFlow", this.goToCreaNewCA);
        this.dispatchEvent(attributeChangeEvent);
        if (this.data.length != 0) {
            this.businessPartnerIdOutput = this.data[0].BusinessPartnerId;
            this.bpAccountRecordTypeIdOutput = this.data[0].BPAccountRecordTypeId;
            this.bpCodeOutput = this.data[0].CodiceBP;

            this.contractIdOutput = this.data[0].ContractId;
            this.bpCFOutput = this.data[0].CodiceFiscale;
        }
        const faceBpId = new FlowAttributeChangeEvent("businessPartnerIdOutput", this.accountId);
        this.dispatchEvent(faceBpId);

        const faceBpRTId = new FlowAttributeChangeEvent("bpAccountRecordTypeIdOutput", this.bpAccountRecordTypeIdOutput);
        this.dispatchEvent(faceBpRTId);

        const attributeChangeEvent5 = new FlowAttributeChangeEvent("bpCFOutput", this.bpCFOutput);
        this.dispatchEvent(attributeChangeEvent5);

        const attributeChangeEvent6 = new FlowAttributeChangeEvent("contractIdOutput", this.contractIdOutput);
        this.dispatchEvent(attributeChangeEvent6);

        // check if NEXT is allowed on this screen
        if (this.availableActions.find((action) => action === "NEXT")) {
            // navigate to the next screen
            const navigateNextEvent = new FlowNavigationNextEvent();
            this.dispatchEvent(navigateNextEvent);
        }
    }

    handleDeselect(event) {
        this.template.querySelector("lightning-datatable").selectedRows = [];
        this.contractIdOutput = undefined;
        this.businessPartnerIdOutput = undefined;
        this.billingAccountIdOutput = undefined;
        this.bpAccountRecordTypeIdOutput = undefined;
        this.bpCFOutput = undefined;

        const attributeChangeEvent = new FlowAttributeChangeEvent("contractIdOutput", this.contractIdOutput);
        this.dispatchEvent(attributeChangeEvent);

        const attributeChangeEvent2 = new FlowAttributeChangeEvent("BusinessPartnerIdOutput", this.businessPartnerIdOutput);
        this.dispatchEvent(attributeChangeEvent2);

        const attributeChangeEvent3 = new FlowAttributeChangeEvent("BusinessPartnerIdOutput", this.billingAccountIdOutput);
        this.dispatchEvent(attributeChangeEvent3);

        const attributeChangeEvent4 = new FlowAttributeChangeEvent("bpAccountRecordTypeIdOutput", this.bpAccountRecordTypeIdOutput);
        this.dispatchEvent(attributeChangeEvent4);

        const attributeChangeEvent5 = new FlowAttributeChangeEvent("bpCFOutput", this.bpCFOutput);
        this.dispatchEvent(attributeChangeEvent5);
    }

    checkPrev() {
        if (this.availableActions.find((action) => action === "BACK")) {
            // navigate to the next screen
            const navigateBackEvent = new FlowNavigationBackEvent();
            this.dispatchEvent(navigateBackEvent);
        }
    }

    checkNext() {
        if (this.billingAccountIdOutput) {
            if (this.availableActions.find((action) => action === "NEXT")) {
                // navigate to the next screen
                const navigateNextEvent = new FlowNavigationNextEvent();
                this.dispatchEvent(navigateNextEvent);
            }
        } else {
            this.showErrorMessageSelection = true;
            this.errorMessage = "Non hai selezionato alcun BP o il BP selezionato non ha nessun CA collegato.";
        }
    }
}