/**
 * Created by fabriziocitro on 10/02/25.
 */

import {api, LightningElement, wire} from 'lwc';
import getRecordDetails from "@salesforce/apex/AQP_HeaderCommunityController.getCase";
import { updateRecord } from 'lightning/uiRecordApi';
import { publish, subscribe, unsubscribe, MessageContext, createMessageContext } from "lightning/messageService";
import customAlertsChannel from "@salesforce/messageChannel/AQP_RefreshChannel__c";

export default class AQP_HeaderCommunityCase extends LightningElement {
    @api recordId;
    @api recordName;
    @api recordLabel;

    recordTypeDeveloperName;
    isModalOpen = false;
    codiceBP;
    billingAccount;
    abitato;
    numeroContrattoSAP;
    codiceFiscaleAccount;
    pivaAccount;
   // context = createMessageContext();
   @wire(MessageContext)
    messageContext;


    /*connectedCallback() {
        console.log('this.recordId: ', this.recordId);
        window.addEventListener('closemodal', this.closeModal.bind(this));
        this.fetchRecordDetails();
    }*/
    connectedCallback() {
    console.log('this.recordId: ', this.recordId);
    window.addEventListener('closemodal', this.closeModal.bind(this));
    this.fetchRecordDetails();
    this.subscribeToMessageChannel();
    }


    async fetchRecordDetails() {
        try {
            const data = await getRecordDetails({ recordId: this.recordId });

            this.recordName = data.AQP_TICKET_ID__c;
            this.recordLabel = 'Case';
            this.recordTypeDeveloperName = data.RecordType.DeveloperName;
            // Assegna i valori ai campi aggiuntivi
            this.codiceBP = data.AQP_Codice_BP__c || '';
            this.billingAccount = data.AQP_BillingAccount__r.AQP_Conto_Contrattuale__c || '';
            this.abitato = data.AQP_Abitato__r.Name || '';
            this.numeroContrattoSAP = data.Numero_contratto_SAP__c || '';
            this.codiceFiscaleAccount = data.Codice_Fiscale_BP__c || '';
            this.pivaAccount = data.P_iva_Account__c || '';

        } catch (error) {
            console.error("Errore nel recuperare i dettagli del record:", error);
        }
    }
    handleStatusChange(event) {
        if(event.detail.status === 'FINISHED') {
           console.log('Finished3.8************')
            this.isModalOpen =false;
            const fields = {};
            fields.Id = this.recordId;
            const recordInput = { fields };
            updateRecord(recordInput)
            //window.location.reload();
            this.publishMCToRef("refreshTab", "Refresh");
    }
    }

    publishMCToRef(action, messageText) {
        const message = {
            recordId: this.recordId,
            actionToDo: action,
            text: messageText
        };
        publish(this.context, customAlertsChannel, message);
    }

    handleMessage(message) {
        console.log('Messaggio ricevuto dal canale:', message);
        if (message?.recordId === this.recordId && message?.actionToDo === 'refreshTab') {
            this.fetchRecordDetails(); // O qualunque azione di refresh ti serva
        }
    }


    openModal(event) {
        this.isModalOpen = true;
    }

    closeModal() {
        this.isModalOpen = false;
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
    
    subscribeToMessageChannel() {
        if (this.subscription) {
            return;
        }

        this.subscription = subscribe(
            this.messageContext,
            customAlertsChannel,
            (message) => this.handleMessage(message)
        );
    }


}