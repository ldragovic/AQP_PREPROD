/**
 * Created by A.Musto on 07/09/2023.
 */

import {LightningElement, api} from 'lwc';
import { OmniscriptBaseMixin } from "vlocity_cmt/omniscriptBaseMixin";
import updateLeadInfo from '@salesforce/apex/AQP_WizardAnagraficaController.updateLeadInfo'
import getLeadsList from '@salesforce/apex/AQP_WizardAnagraficaController.getLeadsList'

export default class AqpUpdateComponentWizard extends OmniscriptBaseMixin(LightningElement) {

    @api omniFiscalCode;
    @api omniNameInput;
    @api omniPiva;
    @api monthsMax = 1;

    defaultFirstName;
    defaultLastName;
    defaultCF;
    defaultPiva;
    defaultRagSoc;
    recordId;

    newFirstName;
    newLastName;
    newCF;
    newPiva;
    newRagSoc;

    lead = {};
    options = [];

    showSave = false;
    showInfo = false;
    showSpinner = false;
    showErrorMessage = false;
    showSuccessMessage = false;
    showWarning = false;

    mapObj = new Map();
    connectedCallback() {
        console.log('##@#Caricato2');
        console.log(this.omniFiscalCode);
        console.log(this.omniNameInput);
        console.log(this.omniPiva);
        console.log(this.monthsMax);
        console.log('!this.omniFiscalCode || !this.omniNameInput || !this.omniPiva => ',!this.omniFiscalCode || !this.omniNameInput || !this.omniPiva );
        if(!this.omniFiscalCode || !this.omniNameInput || !this.omniPiva){
            getLeadsList({nameInput:this.omniNameInput, cf:this.omniFiscalCode, pIva:this.omniPiva})
                .then(res=>{
                    console.log('##RES => ',res);
                    console.log('##RES str => '+res);
                    res.forEach(el=>{
                        this.mapObj.set(el.Id, el);
                    })
                    this.options = res;
                })
                .catch(err=>{
                    console.log('##Error getLeadsList => ',err);
                })
        }
        //this.lead.Id = this.recordId;
    }

    //Id, FirstName, LastName, AQP_Codice_Fiscale__c, AQP_Partita_IVA__c, AQP_Ragione_Sociale__c
    handleNameOnChange(event){
        this.newFirstName = event.detail.value;
        this.showSave = this.newFirstName.toLowerCase()!==this.defaultFirstName.toLowerCase();
        this.lead.FirstName = this.newFirstName;
    }

    handleSurnameOnChange(event){
        this.newLastName = event.detail.value;
        this.showSave = this.newLastName.toLowerCase()!==this.defaultLastName.toLowerCase();
        this.lead.LastName = this.newLastName;
    }

    handleCFOnChange(event){
        this.newCF = event.detail.value;
        this.showSave = this.newCF.toLowerCase()!==this.defaultCF.toLowerCase();
        this.lead.AQP_Codice_Fiscale__c = this.newCF;
    }

    handlePivaOnChange(event){
        this.newPiva = event.detail.value;
        this.showSave = this.newPiva.toLowerCase()!==this.defaultPiva.toLowerCase();
        this.lead.AQP_Partita_IVA__c = this.newPiva;
    }

    handleRSOnChange(event){
        this.newRagSoc = event.detail.value;
        this.showSave = this.newRagSoc.toLowerCase()!==this.defaultRagSoc.toLowerCase();
        this.lead.AQP_Ragione_Sociale__c = this.newRagSoc;
    }

    handleSave(){
        this.showSpinner = true;
        this.showSuccessMessage = false;
        this.showErrorMessage = false;
        console.log(JSON.stringify(this.lead));
        updateLeadInfo({leadStr:JSON.stringify(this.lead)})
            .then(res=>{
                this.showSpinner = false;
                this.showSuccessMessage = true;
                console.log(res);
            })
            .catch(err=>{
                this.showSpinner = false;
                this.showErrorMessage = true;
                console.log('##updateLeadInfo error => ',err);
            })
    }


    handleChange(event) {

        let valueId = event.detail.value;
        let value = this.mapObj.get(valueId);
        this.defaultCF = value.fiscalCode;
        this.defaultFirstName = value.FirstName;
        this.defaultLastName = value.LastName;
        this.defaultPiva = value.pIva;
        this.showWarning = value.monthsNumber >= this.monthsMax;

        this.omniUpdateDataJson({
            "selectedLeadId" : valueId
        });
        this.lead.Id = valueId;
        this.showInfo = true;
    }
}