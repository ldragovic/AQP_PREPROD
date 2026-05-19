// gestioneAnagrafica.js
import { LightningElement, api, wire } from 'lwc';
import { getRecordNotifyChange } from 'lightning/uiRecordApi';
import { publish, MessageContext } from 'lightning/messageService';
import customAlertsChannel from '@salesforce/messageChannel/AQP_RefreshChannel__c';

export default class GestioneAnagrafica extends LightningElement {
    @api recordId;
    isModalOpen = false;

    // contest per Lightning Message Service
    @wire(MessageContext)
    messageContext;

    openModal() {
        this.isModalOpen = true;
    }

    closeModal() {
        this.isModalOpen = false;
    }

    handleStatusChange(event) {
        if (event.detail.status === 'FINISHED') {
            this.isModalOpen = false;

            // 1) Forza il refresh del record-detail standard
            getRecordNotifyChange([{ recordId: this.recordId }]);

            // 2) Pubblica il messaggio su Event Bus (se ti serve altrove)
            publish(this.messageContext, customAlertsChannel, {
                recordId: this.recordId,
                actionToDo: 'refreshTab',
                text: 'Refresh'
            });
        }
    }

    get flowVariables() {
        return [
            {
                name: 'recordId',
                type: 'String',
                value: this.recordId
            }
        ];
    }
}