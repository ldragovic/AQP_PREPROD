import { LightningElement, api } from 'lwc';
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import getAvanzamentoLavori from "@salesforce/apexContinuation/AQP_AvanzamentoLavoriController.getAvanzamentoLavori";

export default class AQP_Avanzamento_Lavori extends LightningElement {
    @api recordId;

    esito = {};
    showAvanzamento = false;
    showSpinner = false;

    getAvanzamentoLavori(){
        getAvanzamentoLavori({caseId: this.recordId})
        .then(result => {
            if(result.IntegrationStatus == 'OK'){
                this.esito = JSON.parse(JSON.stringify(result));
                this.showAvanzamento = true;
                if(this.esito.Informazioni.Data){
                    var dateSplited = this.esito.Informazioni.Data.split('-');
                    var year = dateSplited[0];
                    var month = dateSplited[1];
                    var day = dateSplited[2];
                    this.esito.Informazioni.Data = day + '/' + month + '/' + year;
                }
            }else{
                this.showAvanzamento = false;
            }
            this.showSpinner = false;
        })
        .catch(error => {
            this.showToast(
                'Errore!',
                error.body.message,
                'error'
            );
            this.showSpinner = false;
        })
    }

    connectedCallback(){
        this.showSpinner = true;
        this.getAvanzamentoLavori();
    }

    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({
                title: title,
                message: message,
                variant: variant,
                sticky: "sticky"
            })
        );
    }
}