/**
 * Created by A.Musto on 25/07/2023.
 */

import {LightningElement, api} from 'lwc';
import { OmniscriptBaseMixin } from "vlocity_cmt/omniscriptBaseMixin";
import pubsub from 'vlocity_cmt/pubsub';
import getInfoForWizardAttributzioniLavori from '@salesforce/apex/AQP_WizardAnagraficaController.getInfoForWizardAttributzioniLavori'

export default class AqpPulsanteAttribuzioniLavori extends OmniscriptBaseMixin(LightningElement) {

    recordId;
    url = window.location.href;
    showModal = false;
    showSpinner = false;
    showCloseButton = false;
    jsonPrefill;

    connectedCallback() {

        let tempUrl = this.url.split('/Case/')[1];
        this.recordId = tempUrl.split('/')[0];

        getInfoForWizardAttributzioniLavori({caseId:this.recordId})
            .then(result=>{
                console.log('#@#Result => ',result);

                this.jsonPrefill = '{"ContextId":"'+this.recordId+'"';

                let bpId = result.AQP_Customer_account_Attribuzione_Lavori__c?result.AQP_Customer_account_Attribuzione_Lavori__c:'NA';
                let caId = result.AQP_Billing_account_Attribuzione_Lavori__c?result.AQP_Billing_account_Attribuzione_Lavori__c:'NA';


                this.jsonPrefill +=',"BPId":"'+bpId+'"';
                this.jsonPrefill +=',"CAId":"'+caId+'"';
                this.jsonPrefill +='}';
                console.log('#@# jsonPrefill => ',this.jsonPrefill);
                this.showModal = true;
            })
            .catch(err=>{
                console.log('#@#Error : ',err);
            })

    }

    handleClick(event) {
        this.showModal = true;
    }

    closeModal(event){
        this.showSpinner = true;
        window.location.href = this.url;
    }

    renderedCallback(){
        pubsub.register('omniscript_step', {
            data: this.handleOmniStepLoadData.bind(this),
        });
    }

    handleOmniStepLoadData(data) {
        this.showCloseButton = true;
    }

}