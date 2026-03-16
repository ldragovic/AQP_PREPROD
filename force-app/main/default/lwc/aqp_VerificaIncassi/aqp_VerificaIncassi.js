/**
 * Created by D.Migliaccio on 04/10/2023.
 */

import {LightningElement} from 'lwc';
import {api, track} from 'lwc';
import checkDataBeforeRequest from '@salesforce/apex/AQP_VerificaIncassiController.checkDataBeforeRequest';
import sendVerificaIncassi from '@salesforce/apex/AQP_VerificaIncassiController.sendVerificaIncassi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { notifyRecordUpdateAvailable } from 'lightning/uiRecordApi';


const columns = [
    { label: 'Codice Cliente', fieldName: 'codCliente', hideDefaultActions: 'true', type:'text'},
    { label: 'Conto Contrattuale', fieldName: 'contoContr',hideDefaultActions: 'true', type: 'text' },
    { label: 'Fattura', fieldName: 'fattura',hideDefaultActions: 'true', type: 'text' },
    { label: 'Id. Documento Uff.', fieldName: 'idDocUff',hideDefaultActions: 'true', type: 'text' },
    { label: 'Lotto', fieldName: 'lotto',hideDefaultActions: 'true', type: 'text' },
    { label: 'Posizione', fieldName: 'posizione',hideDefaultActions: 'true', type: 'text'},

];

export default class AqpVerificaIncassi extends LightningElement {

    //Struttura da riempire con i dati mashup
    verificaIncassoReturn = {
        codCliente: "",
        contoContr: "",
        fattura: "",
        idDocUff: "",
        lotto: "",
        posizione: "",
    };

    columns = columns;
    data = [];
    dataToDisplay = [];


    //Pagination
    pageSizeOptions = [5, 10, 25, 50, 75, 100]; //Page size options
    records = []; //All records available in the data table
    showRecords = false;
    totalRecords = 0; //Total no.of records
    pageSize; //No.of records to be displayed per page
    totalPages; //Total no.of pages
    pageNumber = 1; //Page number
    recordsToDisplay = []; //Records to be displayed on the page

    @api recordId;
    @track showSpinner;
    connectedCallback() {
        //this.manageMashupData();        //TODO togliere da qui
    }

    tryVerifica(){
        //Faccio diverese verifiche prima di inviare la request:
        //1- Se sono l'owner del case
        //2- Se si hanno tutte le info per inviare la request
        this.showSpinner = true;
        //check se si è owner del case altrimenti disabilito il tasto
        checkDataBeforeRequest({verificaIncassiId:this.recordId}).then(
            res=>{
                console.log('res: ', res);
                console.log('res.messaggio: ', res.messaggio);
                if(res != null && res.esitoControllo === false){
                    console.log('res.messaggio: ', res.messaggio);
                    this.showSpinner = false;
                    this.showToast(res.variant, res.messaggio,res.title,'sticky');
                    notifyRecordUpdateAvailable([{recordId: this.recordId}]);
                }else{
                    sendVerificaIncassi({recordId:this.recordId, isBatch: false})
                        .then(res=>{
                            if(res.MESSAGE==='Errore'){
                                this.showSpinner = false;
                                this.showToast('error', res.messaggio,'Errore durante la chiamata a Verifica Incassi','sticky');
                                notifyRecordUpdateAvailable([{recordId: this.recordId}]);
                                return;
                            }

                            res.T_OUTPUT.forEach(el=>{
                                let verInc = this.manageMashupData(el);
                                this.records.push(verInc);
                            })
                            
                            //this.records = this.dataToDisplay;
                            this.totalRecords = this.records.length; // update total records count
                            this.pageSize = this.pageSizeOptions[0]; //set pageSize with default value as first option
                            this.paginationHelper(); // call helper menthod to update pagination logic
                            this.showSpinner = false;
                            /*this.showToast('success', 'Verifica Incassi inviata con successo. Verrai contattato in caso di \'Esito Positivo\'','Success','sticky');*/
                            this.showToast('success', 'Verifica Incassi inviata con successo. Esito della Verifica nel campo "Verifica Incasso"','Success','sticky');
                            notifyRecordUpdateAvailable([{recordId: this.recordId}]);
                            this.showRecords = true;
                        })
                        .catch(err=>{
                            this.showSpinner = false;
                            console.log('## tryVerifica - sendVerificaIncassi - Error => ',err);
                            console.log('## tryVerifica - sendVerificaIncassi - JSON Error => ',JSON.stringify(err));
                            console.log('## tryVerifica - sendVerificaIncassi - PLUS Error => ' + err);
                        })

                }
            }
        ).catch(err=>{
            console.log('## tryVerifica - Error => ',err);
        })

    }

    showToast(variant, message, title, mode) {
        const event = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
            mode: mode
        });
        this.dispatchEvent(event);
    }

    manageMashupData(record){
        let verincret = {};
        verincret.codCliente = record.GPART;
        verincret.contoContr= record.VKONT;
        verincret.fattura= record.XBLNR;
        verincret.idDocUff=record.AUGBL;
        verincret.lotto=record.KEYZ1;
        verincret.posizione= record.POSZA;

        return verincret;
    }


    //Paginazione
    get bDisableFirst() {
        return this.pageNumber === 1;
    }

    get bDisableLast() {
        return this.pageNumber === this.totalPages;
    }

    handleRecordsPerPage(event) {
        this.pageSize = event.target.value;
        this.paginationHelper();
    }
    previousPage() {
        this.pageNumber = this.pageNumber - 1;
        this.paginationHelper();
    }
    nextPage() {
        this.pageNumber = this.pageNumber + 1;
        this.paginationHelper();
    }
    firstPage() {
        this.pageNumber = 1;
        this.paginationHelper();
    }
    lastPage() {
        this.pageNumber = this.totalPages;
        this.paginationHelper();
    }

    paginationHelper() {
        this.recordsToDisplay = [];
        // calculate total pages
        this.totalPages = Math.ceil(this.totalRecords / this.pageSize);
        // set page number
        if (this.pageNumber <= 1) {
            this.pageNumber = 1;
        } else if (this.pageNumber >= this.totalPages) {
            this.pageNumber = this.totalPages;
        }
        // set records to display on current page
        for (let i = (this.pageNumber - 1) * this.pageSize; i < this.pageNumber * this.pageSize; i++) {
            if (i === this.totalRecords) {
                break;
            }
            this.recordsToDisplay.push(this.records[i]);
        }
    }

}