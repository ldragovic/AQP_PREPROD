/**
 * Created by do.migliaccio on 29/11/2023.
 */

import {LightningElement, api, track} from 'lwc';
import getActiveContactsOfBP from '@salesforce/apex/AQP_WizardAnagraficaController.getActiveContactsOfBP';
import {FlowAttributeChangeEvent, FlowNavigationBackEvent, FlowNavigationNextEvent} from "lightning/flowSupport";
import {ShowToastEvent} from "lightning/platformShowToastEvent";


const columns = [
    { label: 'Nome', fieldName: 'FirstName', initialWidth: 100},
    { label: 'Cognome', fieldName: 'LastName', initialWidth: 100},
    { label: 'Codice Fiscale', fieldName: 'CodiceFiscale', initialWidth: 180},
    { label: 'Luogo di Nascita', fieldName: 'LuogoDiNascita', initialWidth: 100},
    { label: 'Data di Nascita', fieldName: 'DataDiNascita', type: 'Date', initialWidth: 100},
    { label: 'In qualità di', fieldName: 'QualitaDi', wrapText: true, initialWidth: 120},
    { label: 'Email', fieldName: 'Email', typpe:'Email', initialWidth: 150},
    { label: 'Cellulare', fieldName: 'MobilePhone', type:'phone', initialWidth: 100},
];
export default class AqpWizardContactSearchResult extends LightningElement {
    //Variabili Input - Start
    @api bpIdFromFlowToApex;
    //Variabili Input - End


    columns = columns;
    @track data = [];
    @api totalNumberOfRows;
    /*rowLimit =25;
    rowOffSet=0;*/

    @track showComponent = true;
    @track errorMessage;
    @track showModifyButton = false;

    //Valori di output - Start
    @api availableActions = [];
    @api selectedContactIdOutput;
    @api goToCreaContact = false;
    @api goToUpdateCase = false;
    @api goToModificaContact = false;
    @api contactWrapperJsonOutput;
    @api goToIgnoreContact = false;
    @api nomeChiamante;
    //Valori di output - End

    connectedCallback() {
        this.loadData();
    }

    loadData(){
        getActiveContactsOfBP({bpIdFromFlow: this.bpIdFromFlowToApex/*, offset: this.rowOffSet, limitSize:this.rowLimit*/})
            .then(res =>{
                if(res){
                    //res dovrebbe ritornare il bpWrapper che dovrebbe popolare la tabella.
                    console.log(res);
                    this.data = [/*...this.data,*/ ...res];
                    //console.log('size: ',this.data.length);
                    if(this.data.length == 0){
                        //Automaticamente alla schermata di di creazione del nuovo Contatto.
                        //Quindi al flow restituisci il flag gotonewRef, valore che useremo per instradare il prossimo screenElement
                        this.showComponent = false;
                        this.errorMessage = 'Non sono stati trovati Contatti associati al Business Partner selezionato. Cliccando\'Avanti\' si procede con la creazione.';
                        this.goToCreaContact = true;
                        const face = new FlowAttributeChangeEvent('goToCreaContact', this.goToCreaContact);
                        this.dispatchEvent(face);
                        //this.handleNextStep(); -> non fa il redirect automatico sennò il vai indietro del prossimo screen va in lloop
                    }
                }else{
                    this.showComponent = false;
                    this.errorMessage = 'Non sono stati trovati Contatti associtati al Business Partner selezionato. Cliccando\'Avanti\' si procede con la creazione.';
                    this.goToCreaContact = true;
                    const face = new FlowAttributeChangeEvent('goToCreaContact', this.goToCreaContact);
                    this.dispatchEvent(face);
                }
            }).catch(err=>{
            console.log('## connectedCallback - AqpWizardContactSearchResult - Error => ',err);
            console.log('## connectedCallback - AqpWizardContactSearchResult - Error => ',JSON.stringify(err));

        });
    }


    handleRowSelection(event){
        //Quando seleziono una riga devo prendere il contactId perchè può servire per l update del case
        //E devo mostrare il tasto di modifica che a sua volta andrà a passare tutta la riga al componenete di modifica
        const selectedRow = event.detail.selectedRows;
        console.log('JSON.stringify(event) Contact: '+JSON.stringify(event.detail));


        const hasSelectedRows = event.detail.selectedRows.length;
        if(hasSelectedRows == 1){
            //Popolo contactId che mi serve se devo solo aggiornare il case
            this.selectedContactIdOutput = selectedRow[0].ContactId;
            const aggiornaselectedContactIdOutput = new FlowAttributeChangeEvent('selectedContactIdOutput', this.selectedContactIdOutput);
            this.dispatchEvent(aggiornaselectedContactIdOutput);

            this.nomeChiamante = selectedRow[0]?.FirstName + ' ' + selectedRow[0]?.LastName;
            const aggiornanomeChiamante = new FlowAttributeChangeEvent('nomeChiamante', this.nomeChiamante);
            this.dispatchEvent(aggiornanomeChiamante);

            this.goToUpdateCase = true;
            const aggiornagoToUpdateCase = new FlowAttributeChangeEvent('goToUpdateCase', this.goToUpdateCase);
            this.dispatchEvent(aggiornagoToUpdateCase);

            //Gestisco le variabili che mi servono per la modifica
            this.showModifyButton = true;
            this.contactWrapperJsonOutput = JSON.stringify(selectedRow[0]);
            const aggiornacontactWrapperJsonOutput = new FlowAttributeChangeEvent('contactWrapperJsonOutput', this.contactWrapperJsonOutput);
            this.dispatchEvent(aggiornacontactWrapperJsonOutput);

            console.log('JSON.stringify(event) Contact: '+this.contactWrapperJsonOutput);

        }
        console.log('handleRowSelection Contact - End');
    }


    handleDeselect(event){
        this.template.querySelector('lightning-datatable').selectedRows=[];
        this.showModifyButton = false;

        this.selectedContactIdOutput = undefined;
        this.goToUpdateCase = false;
        this.contactWrapperJsonOutput = undefined;

        const aggiornaselectedContactIdOutput = new FlowAttributeChangeEvent('selectedContactIdOutput', this.selectedContactIdOutput);
        this.dispatchEvent(aggiornaselectedContactIdOutput);

        const aggiornagoToUpdateCase = new FlowAttributeChangeEvent('goToUpdateCase', this.goToUpdateCase);
        this.dispatchEvent(aggiornagoToUpdateCase);

        const aggiornacontactWrapperJsonOutput = new FlowAttributeChangeEvent('contactWrapperJsonOutput', this.contactWrapperJsonOutput);
        this.dispatchEvent(aggiornacontactWrapperJsonOutput);
    }

    handlePrevious(event){
        if (this.availableActions.find((action) => action === 'BACK')) {
            // navigate to the next screen
            const navigateBackEvent = new FlowNavigationBackEvent();
            this.dispatchEvent(navigateBackEvent);
        }
    }

    handleNextStep(event){
        console.log('selectedContactId: ', this.selectedContactIdOutput);
        console.log('checkbox ignora contatto: ', this.goToIgnoreContact);
        if(!this.selectedContactIdOutput && this.goToIgnoreContact == false && this.data.length >0){
            this.showToast('Attenzione','Se non si desidera Creare un nuovo Referente, si prega di selezionarne uno dall\'elenco oppure di selezionare la casella \'Non associare Referente al Case.\'', 'warning');
        }else if(this.selectedContactIdOutput && this.goToIgnoreContact == true && this.data.length >0){
            this.showToast('Attenzione','Non è possibile selezionare contemporaneamente un Referente dall\'elenco e la casella \'Non associare Referente al Case.\'.', 'warning');
        }else{
            if (this.availableActions.find((action) => action === 'NEXT')) {
                // navigate to the next screen
                const navigateNextEvent = new FlowNavigationNextEvent();
                this.dispatchEvent(navigateNextEvent);
            }
        }
    }


    handleNewContact(event) {
        console.log('New Contact - inzioo');
        this.goToCreaContact = true;
        const attributeChangeEvent = new FlowAttributeChangeEvent('goToCreaContact', this.goToCreaContact);
        this.dispatchEvent(attributeChangeEvent);
        this.handleDeselect();
        console.log('New Contact - meta');
        // check if NEXT is allowed on this screen
        if (this.availableActions.find((action) => action === 'NEXT')) {
            // navigate to the next screen
            const navigateNextEvent = new FlowNavigationNextEvent();
            this.dispatchEvent(navigateNextEvent);
        }
        console.log('New Contact - fine');

    }

    handleModifyContact(){
        //Modifica, il tasto compare solo se è stata selezionata una riga e quindi se ho un contactId
        //Al flow passiamo la stringa in JSON del ContactWrapper perchè così
        //1- possiamo essere indirizati verso il path giusto
        //2- il prossimo LWC avrà in ingresso un JSON che andrà a prepopolare una form di modifica e avremo già tutti gli Id pronto per l'update
        this.goToModificaContact = true;
        const aggiornagoToModificaContact = new FlowAttributeChangeEvent('goToModificaContact', this.goToModificaContact);
        this.dispatchEvent(aggiornagoToModificaContact);

        this.handleNextStep();
    }

    handleIgnoreContact(event){
        //Per ingorare l'anagrafica e aggiornare il case
        //se metto true vado nel path dell'update senza contact
        //se resta false non faccio niente, valgono gli altri path/controlli
        const value = event.target.checked;
        console.log("valore checkbox: " + event.target.checked);
        if(value == true){
            this.goToIgnoreContact = true;
        }else{
            this.goToIgnoreContact = false;
        }
        const aggiornagoToIgnoreContact = new FlowAttributeChangeEvent('goToIgnoreContact', this.goToIgnoreContact);
        this.dispatchEvent(aggiornagoToIgnoreContact);

    }

    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({
                title: title,
                message: message,
                variant: variant,
                mode: 'sticky'
            })
        );
    }

}