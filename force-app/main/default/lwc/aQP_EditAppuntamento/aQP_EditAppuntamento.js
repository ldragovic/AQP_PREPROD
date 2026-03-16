import {LightningElement, api, wire, track} from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import {ShowToastEvent} from "lightning/platformShowToastEvent";
import {CloseActionScreenEvent} from "lightning/actions";
const FIELDS = ['AQP_Appuntamento__c.AQP_visibilit_EditTech__c'];
export default class AQpEditAppuntamento extends LightningElement {
    @api recordId;
    @track isButtonVisible = true;
    record;
    error;
    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    wiredRecord({ error, data }) {
        if (data) {
            this.record = data;
            this.error = undefined;
            this.isButtonVisible = this.record.fields.AQP_visibilit_EditTech__c.value === true ? true : false;
        } else if (error) {
            this.error = error;
            this.record = undefined;
        }
    }
    connectedCallback() {
    }

    handleSuccess() {
        console.log('Appuntamento aggiornato con successo');
        const event = new ShowToastEvent({
            title: 'Record Aggiornato!',
            message: 'Appuntamento aggiornato con successo',
            variant: 'success', // can be 'info', 'warning', 'error', or 'success''
        });
        this.dispatchEvent(new CloseActionScreenEvent());
        this.dispatchEvent(event);
    }

    handleError(event) {
        console.error('Errore durante l\'aggiornamento del record: ', event.detail);
    }

}