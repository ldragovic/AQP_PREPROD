/**
 * Created by Do.Migliaccio on 25/07/2023.
 */

import { LightningElement, api, track, wire } from "lwc";
import { NavigationMixin } from "lightning/navigation";
import getPECRedirectUrl from "@salesforce/apex/AQP_RedirectInvioPECController.getPECRedirectUrl";
import getProcesso from "@salesforce/apex/AQP_RedirectInvioPECController.getProcesso";
import { getRecord, getFieldValue } from "lightning/uiRecordApi";
import PROCESSO from "@salesforce/schema/Case.AQP_Processo__c";
import { updateRecord } from "lightning/uiRecordApi";
const fields = [PROCESSO];
export default class AQpRedirectInvioPec extends NavigationMixin(LightningElement) {
    @api recordId;
    @track showError;
    @track redirectUrlPEC;
    @track errorMessage;
    showPecCliente = false;
    showPecComune = false;
    showPec = false;

    /* START MOD 19/02/2024 Author:a.musto@almaviva.it BG-000784*/
    showPecComuneCliente = false;
    showModal = false;
    /* END MOD 19/02/2024 Author:a.musto@almaviva.it BG-000784*/
    connectedCallback() {
        getProcesso({ caseId: this.recordId })
            .then((res) => {
                if (res == "KOUTENTE") {
                    this.showPecCliente = false;
                    this.showPecComune = false;
                    this.showPec = false;
                } else if (res == "RichiestaInformazioneScrittaIA65") {
                    this.showPecCliente = true;
                    this.showPecComune = true;
                    /* START MOD 19/02/2024 Author:a.musto@almaviva.it BG-000784*/
                    this.showPecComuneCliente = true;
                    /* END MOD 19/02/2024 Author:a.musto@almaviva.it BG-000784*/
                } else if (res == "RichiestaInformazioneScrittaIA64") {
                    this.showPecComune = true;
                } else {
                    this.showPec = true;
                }
                console.log('##this.showPecComune = ',this.showPecComune);
                console.log('##this.showPecComuneCliente = ',this.showPecComuneCliente);
            })
            .catch((err) => {
                console.log("## AQpRedirectInvioPec - Error => ", err);
            });
    }

    handleNavigate(event) {
        //console.log('click - id : ', this.recordId);
        var label = event.target.label;
        var flagCom = false;
        if (label.indexOf("Comune") >= 0) {
            flagCom = true;
        }
        getPECRedirectUrl({ caseId: this.recordId, flagCom: flagCom })
            .then((res) => {
                if (res) {
                    let result = JSON.parse(res);
                    //console.log('Esito: ', result.esito);
                    //console.log('Valore: ', result.valore);
                    if (result.esito == "false") {
                        //console.log('operazione non possibile');
                        this.errorMessage = result.valore;
                        this.showError = true;
                    } else {
                        //console.log('operazione possibile ma non sicura');
                        this.showError = false;
                        this.redirectUrlPEC = result.valore;

                        const config = {
                            type: "standard__webPage",
                            attributes: {
                                url: this.redirectUrlPEC
                            }
                        };
                        //console.log('config.url: ',config.attributes.url);
                        try {
                            updateRecord({ fields: { Id: this.recordId } });
                            this[NavigationMixin.Navigate](config);
                        } catch (e) {
                            console.error(e);
                        }
                    }
                }
            })
            .catch((err) => {
                console.log("## AQpRedirectInvioPec - Error => ", err);
            });
    }

    /* START MOD 19/02/2024 Author:a.musto@almaviva.it BG-000784*/
    handleShowModal(event) {
        this.showModal = true;
    }
    handleCloseModal(event){
        this.showModal = false;
    }
    /* END MOD 19/02/2024 Author:a.musto@almaviva.it BG-000784*/
}