import { LightningElement, wire, api } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import STATUS_FIELD from '@salesforce/schema/Case.Status';
import IS_CURRENT_USER_OWNER_FIELD from '@salesforce/schema/Case.isCurrentUserOwner__c';
const FIELDS = [STATUS_FIELD, IS_CURRENT_USER_OWNER_FIELD];
export default class AqpPrendiInCaricoCommunity extends LightningElement {
    showComponent = false;
    @api recordId;
    caseStatus;
    isCurrentUserOwner;

    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    wiredCase({ error, data }) {
        if (data) {
            this.caseStatus = data.fields.Status.value;
            this.isCurrentUserOwner = data.fields.isCurrentUserOwner__c.value;
            console.log('*********'+this.isCurrentUserOwner);
            if(this.caseStatus ==='Assegnato' && this.isCurrentUserOwner === 'True'){
                this.showComponent = true;
            }else {
                this.showComponent = false;
            }
        } else if (error) {
            console.error('Errore nel recupero del case:', error);
        }
    }
}