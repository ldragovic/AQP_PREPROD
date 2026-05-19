import {LightningElement, api, wire, track} from 'lwc';
import { getRecord, getFieldValue, updateRecord } from "lightning/uiRecordApi";
import {ShowToastEvent} from "lightning/platformShowToastEvent";
import {CloseActionScreenEvent} from "lightning/actions";
const CA_RECORDTYPES = ['Billing'];
const BP_RECORDTYPES = ['AQP_Privato', 'AQP_Impresa', 'AQP_Condominio', 'AQP_PA'];
const FIELDS = [
    PREMISES_ID,
    STREET_ADDRESS,
    UNIT_NUMBER,
    CITY,
    POSTAL_CODE,
    FRAZIONE,
    COUNTRY,
    STATE,
    PRESSO,
    ADRNUMBER,
    RECORD_TYPE_BOZZA
];

import PREMISES_ID from '@salesforce/schema/Account.vlocity_cmt__PremisesId__c';
import STREET_ADDRESS from '@salesforce/schema/Account.vlocity_cmt__PremisesId__r.vlocity_cmt__StreetAddress__c';
import UNIT_NUMBER from '@salesforce/schema/Account.vlocity_cmt__PremisesId__r.vlocity_cmt__UnitNumber__c';
import CITY from '@salesforce/schema/Account.vlocity_cmt__PremisesId__r.vlocity_cmt__City__c';
import POSTAL_CODE from '@salesforce/schema/Account.vlocity_cmt__PremisesId__r.vlocity_cmt__PostalCode__c';
import FRAZIONE from '@salesforce/schema/Account.vlocity_cmt__PremisesId__r.AQP_Frazione__c';
import COUNTRY from '@salesforce/schema/Account.vlocity_cmt__PremisesId__r.vlocity_cmt__Country__c';
import STATE from '@salesforce/schema/Account.vlocity_cmt__PremisesId__r.vlocity_cmt__State__c';
import PRESSO from '@salesforce/schema/Account.vlocity_cmt__PremisesId__r.AQP_Presso_c_o__c';
import ADRNUMBER from '@salesforce/schema/Account.vlocity_cmt__PremisesId__r.AQP_ADDRNUMBER__c';
import RECORD_TYPE_BOZZA from '@salesforce/schema/Account.AQP_Record_Type_Bozza__c';
export default class EditAccountBozza extends LightningElement {
    @api recordId;
    @track streetAddress;
    @track unitNumber;
    @track city;
    @track postalCode;
    @track frazione;
    @track country;
    @track state;
    @track presso;
    @track adrNumber;
    @track premisesId;
    isCA = false;
    isBP = false;
    connectedCallback() {
        this.showWarningToast();
    }
    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    wiredAccount({ error, data }) {
        if (data) {
            this.premisesId = getFieldValue(data, PREMISES_ID);
            this.streetAddress = getFieldValue(data, STREET_ADDRESS);
            this.unitNumber = getFieldValue(data, UNIT_NUMBER);
            this.city = getFieldValue(data, CITY);
            this.postalCode = getFieldValue(data, POSTAL_CODE);
            this.frazione = getFieldValue(data, FRAZIONE);
            this.country = getFieldValue(data, COUNTRY);
            this.state = getFieldValue(data, STATE);
            this.presso = getFieldValue(data, PRESSO);
            this.adrNumber = getFieldValue(data, ADRNUMBER);
            const rtDevName = getFieldValue(data, RECORD_TYPE_BOZZA);
            this.setFlagsByRecordType(rtDevName);
        } else if (error) {
            console.error('Errore lettura account:', error);
        }
    }

    setFlagsByRecordType(recordTypeDevName) {
        this.isCA = CA_RECORDTYPES.includes(recordTypeDevName);
        this.isBP = BP_RECORDTYPES.includes(recordTypeDevName);
    }



    handleChangeStreetAddress(event) { this.streetAddress = event.target.value; }
    handleChangeUnitNumber(event) { this.unitNumber = event.target.value; }
    handleChangeCity(event) { this.city = event.target.value; }
    handleChangePostalCode(event) { this.postalCode = event.target.value; }
    handleChangeFrazione(event) { this.frazione = event.target.value; }
    handleChangeCountry(event) { this.country = event.target.value; }
    handleChangeState(event) { this.state = event.target.value; }
    handleChangePresso(event) { this.presso = event.target.value; }

    handleSuccess() {
        const fields = {
            Id: this.premisesId,
            vlocity_cmt__StreetAddress__c: this.streetAddress,
            vlocity_cmt__UnitNumber__c: this.unitNumber,
            vlocity_cmt__City__c: this.city,
            vlocity_cmt__PostalCode__c: this.postalCode,
            AQP_Frazione__c: this.frazione,
            vlocity_cmt__Country__c: this.country,
            vlocity_cmt__State__c: this.state,
            AQP_Presso_c_o__c: this.presso,
            AQP_ADDRNUMBER__c: this.adrNumber
        };
        updateRecord({ fields })
            .then(() => {
                this.dispatchEvent(new CustomEvent('close'));
            })
            .catch(error => {
                console.error('Errore salvataggio Premises:', error);
            });
        console.log('Account e Indirizzo aggiornato con successo');
        const event = new ShowToastEvent({
            title: 'Record Aggiornato!',
            message: 'Account Bozza aggiornato con successo',
            variant: 'success',
        });
        this.dispatchEvent(new CloseActionScreenEvent());
        this.dispatchEvent(event);
    }

    showWarningToast() {
            const event = new ShowToastEvent({
                title: 'Attenzione',
                message: 'stai effettuando una modifica manuale dei dati di Account e Indirizzo. I dati salvati saranno trasmessi successivamente a SAP per la creazione dell’anagrafica.',
                variant: 'warning',
                mode: 'sticky'
            });
            this.dispatchEvent(event);
        }

    handleError(event) {
        console.error('Errore durante l\'aggiornamento del record: ', event.detail);
    }
}