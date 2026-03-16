/**
 * Created by A.Musto on 11/05/2023.
 */

import {LightningElement, api} from 'lwc';
import { OmniscriptBaseMixin } from "vlocity_cmt/omniscriptBaseMixin";
import pubsub from 'vlocity_cmt/pubsub';
import getCaseInfo from '@salesforce/apex/AQP_WizardAnagraficaController.getCaseInfo'
import getInfoForWizard from '@salesforce/apex/AQP_WizardAnagraficaController.getInfoForWizard'

export default class AqpPulsantiera extends OmniscriptBaseMixin(LightningElement) {


    recordId;
    url = window.location.href;
    showModal = false;
    showSpinner = false;
    showCloseButton = false;
    jsonPrefill;
    // listValueAllowCreateBP = ['Voltura','Nuovo allaccio','Nuovo contratto','Subentro'];
    listValueAllowCreateBP = [];
    processListAllowCreateBP = [];

    //Start Lead Part
    numberOfMonthsUpdateLead;
    processListAllowCreateLead = [];

    connectedCallback() {
        console.log('#@#PUSH 6')
        if(!this.url.includes('/Case/')){
            return;
        }
        let tempUrl = this.url.split('/Case/')[1];
        this.recordId = tempUrl.split('/')[0];
        /*getCaseInfo({caseId:this.recordId})
            .then(result=>{
                let allowCre = '';
                this.jsonPrefill = '{"ContextId":"'+this.recordId+'"';

                let bpId = result.AccountId?result.AccountId:'NA';
                let caId = result.AQP_BillingAccount__c?result.AQP_BillingAccount__c:'NA';
                let cId = result.ContactId?result.ContactId:'NA';

                if(result.AQP_Macrocategoria__c==='Contrattualistica' && this.listValueAllowCreateBP.includes(result.AQP_Categoria__c)){
                    allowCre = 'YES';
                }else{
                    allowCre = 'NO';
                }

                this.jsonPrefill +=',"BPId":"'+bpId+'"';
                this.jsonPrefill +=',"CAId":"'+caId+'"';
                this.jsonPrefill +=',"ContId":"'+cId+'"';
                this.jsonPrefill +=',"AllowCreate":"'+allowCre+'"';
                this.jsonPrefill +='}';
                this.showModal = true;
            })
            .catch(err=>{
                console.log('##Error : ',err);
            })*/

        getInfoForWizard({caseId:this.recordId})
            .then(result=>{
                console.log('#@#Result => ',result);
                let allowCreateBP = '';
                let allowCreateLead = '';
                this.jsonPrefill = '{"ContextId":"'+this.recordId+'"';

                this.listValueAllowCreateBP = result.confRecord.AQP_sottoclasseCreateBP__c.split(';');
                this.processListAllowCreateBP = result.confRecord.AQP_createBPProcess__c.split(';');
                this.numberOfMonthsUpdateLead = result.confRecord.AQP_monthsNumberUpdateLead__c;
                this.processListAllowCreateLead = result.confRecord.AQP_createLeadProcess__c.split(';');

                let bpId = result.caseToRet.AccountId?result.caseToRet.AccountId:'NA';
                let caId = result.caseToRet.AQP_BillingAccount__c?result.caseToRet.AQP_BillingAccount__c:'NA';
                let cId = result.caseToRet.ContactId?result.caseToRet.ContactId:'NA';

                /* START MOD 25/09/2023 Author:a.musto@almaviva.it CR - Adeguamento wizard*/
                let bpRtName = '';
                if(bpId!=='NA'){
                    bpRtName = result.caseToRet.Account.AQP_Tipologia_Cliente__c;
                }
                /* END MOD 25/09/2023 Author:a.musto@almaviva.it CR - Adeguamento wizard*/
                
                if(this.processListAllowCreateBP.includes(result.caseToRet.AQP_Macrocategoria__c) && this.listValueAllowCreateBP.includes(result.caseToRet.AQP_Categoria__c)){
                    allowCreateBP = 'YES';
                }else{
                    allowCreateBP = 'NO';
                }

                if(this.processListAllowCreateLead.includes(result.caseToRet.AQP_Macrocategoria__c)){
                    allowCreateLead = 'YES';
                }else{
                    allowCreateLead = 'NO';
                }

                /* START MOD 22/09/2023 Author:a.musto@almaviva.it */
                let allowProvImpianto = 'NO';
                if(result.caseToRet.AQP_Processo__c === 'NuovoAllaccio'){
                    allowProvImpianto = 'YES'
                }
                /* END MOD 22/09/2023 Author:a.musto@almaviva.it */

                this.jsonPrefill +=',"BPId":"'+bpId+'"';
                this.jsonPrefill +=',"CAId":"'+caId+'"';
                this.jsonPrefill +=',"ContId":"'+cId+'"';
                this.jsonPrefill +=',"AllowCreate":"'+allowCreateBP+'"';
                /* START MOD 22/09/2023 Author:a.musto@almaviva.it CR: CreaCA - Address*/
                this.jsonPrefill +=',"AllowProvImpianto":"'+allowProvImpianto+'"';
                /* END MOD 22/09/2023 Author:a.musto@almaviva.it CR: CreaCA - Address*/
                this.jsonPrefill +=',"condominioCategoria":'+JSON.stringify(result.condominioCategoria);
                this.jsonPrefill +=',"condominioTipoRegistro":'+JSON.stringify(result.condominioTipoRegistro);
                this.jsonPrefill +=',"privatoIvaInUso":'+JSON.stringify(result.privatoIvaInUso);
                this.jsonPrefill +=',"noPrivatoIvaInUso":'+JSON.stringify(result.noPrivatoIvaInUso);
                this.jsonPrefill +=',"impresaCategoria":'+JSON.stringify(result.impresaCategoria);
                this.jsonPrefill +=',"paCategoria":'+JSON.stringify(result.paCategoria);
                this.jsonPrefill +=',"impresaTipoRegistro":'+JSON.stringify(result.impresaTipoRegistro);
                this.jsonPrefill +=',"condominioTipoRegistro":'+JSON.stringify(result.condominioTipoRegistro);
                this.jsonPrefill +=',"formaGiuridica":'+JSON.stringify(result.formaGiuridica);
                this.jsonPrefill +=',"AllowCreateLead":"'+allowCreateLead+'"';
                this.jsonPrefill +=',"numberOfMonthsUpdate":'+JSON.stringify(this.numberOfMonthsUpdateLead);
                /* START MOD 25/09/2023 Author:a.musto@almaviva.it CR - Adeguamento wizard*/
                this.jsonPrefill +=',"bpRtName":"'+bpRtName+'"';
                /* END MOD 25/09/2023 Author:a.musto@almaviva.it CR - Adeguamento wizard*/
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
        // this.showModal = false;
        // this.showCloseButton = false;
        this.showSpinner = true;
        window.location.href = this.url;
    }

    renderedCallback(){
        //register the pubsub event
        pubsub.register('omniscript_step', {
            data: this.handleOmniStepLoadData.bind(this),
        });
    }

    handleOmniStepLoadData(data) {
        this.showCloseButton = true;
    }
}