/**
 * Created by D.Migliaccio on 07/12/2023.
 * Componente che mostra a video i risultati della ricerca dei contratti presenti in SF.
 *
 */
import {LightningElement, track, api} from 'lwc';
import getContracts from '@salesforce/apex/AQP_WizardAnagraficaController.getContracts';
import {FlowAttributeChangeEvent} from "lightning/flowSupport";

const columns = [
    { label: 'Codice BP', fieldName: 'CodiceBP', initialWidth: 100},
    { label: 'Codice Fiscale', fieldName: 'CodiceFiscale', initialWidth: 180},
    { label: 'Partita IVA', fieldName: 'PartitaIVA', initialWidth: 100},
    { label: 'Codice CA', fieldName: 'CodiceCA', initialWidth: 120},
    { label: 'Numero Contratto', fieldName: 'NumeroContratto', initialWidth: 100},
    /*{ label: 'Comune', fieldName: 'Comune'},*/
    { label: 'Indirizzo Fornitura', fieldName: 'IndirizzoFornitura', wrapText: true , initialWidth: 100},
    { label: 'Matricola Contatore', fieldName: 'MatricolaContatoreEsercizio', initialWidth: 100},
    { label: 'Tipologia Servizio', fieldName: 'TipologiaServizio', initialWidth: 100},
    { label: 'Tipologia Uso', fieldName: 'TipologiaUso', initialWidth: 100},
];
export default class Aqp_wizardContractSearchResult extends LightningElement {
    //Variabili input - Start
    @api codiceContratto        //Numero Contratto?
    @api matricolaContatore
    //Variabili input - End

    columns = columns; 
    @track data = [];
    /*loadMoreStatus;
    @api totalNumberOfRows;*/

    @track showComponent = true;
    @track showErrorMessage = false;
    @track errorMessage = '';

    //Variabili Output
    @api contractId;
    @api accountBPId;
    @api caseId;
    @api accountCCAId;
    //Variabili Output


    connectedCallback() {
        //TODO vedere se senza il flow attribute change event si prende il valore delle variabili di output
        getContracts({codiceContratto: this.codiceContratto, matricolaContatore:this.matricolaContatore,caseId: this.caseId}) 
            .then(res=>{
                console.log(res);
                this.data = [...res];
                if(this.data.length == 0){
                    this.showComponent = false;
                    this.showErrorMessage = true;
                    this.errorMessage = 'La ricerca non restituito alcun risultato. Effettua una nuova ricerca.';
                }
        }).catch(err=>{
            console.log('## connectedCallback - Aqp_wizardContractSearchResult - Error => ',err.message);
        });
    }

    /*loadMoreData(event) {
        //Display a spinner to signal that data is being loaded
        event.target.isLoading = true;
        //Display "Loading" when more data is being loaded
        this.loadMoreStatus = 'Loading';
        fetchData(50).then((data) => {
            if (data.length >= this.totalNumberOfRows) {
                event.target.enableInfiniteLoading = false;
                this.loadMoreStatus = 'No more data to load';
            } else {
                const currentData = this.data;
                //Appends new data to the end of the table
                const newData = currentData.concat(data);
                this.data = newData;
                this.loadMoreStatus = '';
            }
            event.target.isLoading = false;
        });
    }*/

    handleRowSelection(event){
        const selectedRow = event.detail.selectedRows;
        const hasSelectedRows = event.detail.selectedRows.length;
        if(hasSelectedRows == 1){
            //Popolo contactId che mi serve se devo solo aggiornare il case
            this.contractId = selectedRow[0].ContractId;
            this.accountBPId = selectedRow[0].AccountBPId;
            this.accountCCAId = selectedRow[0].AccountCAId;

            console.log('accountCCAId: '+this.accountCCAId);
            console.log('contractId: '+this.contractId);
            console.log('accountBPId: '+this.accountBPId);

        }
        console.log('handleRowSelection Contract - End');
        if(this.accountCCAId && this.contractId && this.accountBPId){
            this.showErrorMessage = false;
        }else{
            this.showErrorMessage = true;
            this.errorMessage = 'Il contratto selezionato non è corretto.';
        }
    }

    handleDeselect(event){
        this.template.querySelector('lightning-datatable').selectedRows=[];
        this.contractId = undefined;
        this.accountBPId = undefined;
        this.accountCCAId = undefined;
    }

}