/**
 * Created by A.Musto on 22/03/2024.
 */

import { LightningElement, api, track} from "lwc";
import stampaRicevuta from "@salesforce/apex/AQP_StampaRicevutaController.stampaRicevuta";
import getRicevutaContentDocumentId from "@salesforce/apex/AQP_StampaRicevutaController.getRicevutaContentDocumentId";
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';
export default class AqpStampaRicevutaCase extends NavigationMixin(LightningElement) {
    @api recordId;
    @track showError;
    @track errorMessage;
    @track showSpinner = false;

    connectedCallback() {
        console.log('##Record ID => ',this.recordId);
    }

    handleOnClick(evt){
        this.showSpinner = true;
        console.log('Pulsante cliccato olè');
        stampaRicevuta({caseId:this.recordId, docTemplateName: 'stampaRicevutaCaseTemplate'})
            .then(res=>{
                console.log('Rest => ',res);
                if(res){
                    setTimeout(()=>{
                        getRicevutaContentDocumentId({caseId:this.recordId})
                            .then(res=>{
                                if(res==='error'){
                                    this.showToast("Errore!", "Non è stato possibile effettuare la stampa!", "error");
                                }else{
                                    this.showToast("Stampa riuscita!", "La stampa della ricevuta è avvenuta con successo!", "success");
                                    this[NavigationMixin.Navigate]({
                                        type: 'standard__namedPage',
                                        attributes: {
                                            pageName: 'filePreview'
                                        },
                                        state : {
                                            selectedRecordId:res
                                        }
                                    })
                                }
                                this.showSpinner = false;
                            })
                            .catch(err=>{
                                console.log('##Error stampaRicevuta => ',err);
                                this.showToast("Errore!", "Non è stato possibile effettuare la stampa!", "error");
                                this.showSpinner = false;
                            })
                    },2500);
                }else{
                    this.showToast("Errore!", "Non è stato possibile effettuare la stampa!", "error");
                    this.showSpinner = false;
                }
            })
            .catch(err=>{
                console.log('##Error stampaRicevuta => ',err);
                this.showToast("Errore!", "Non è stato possibile effettuare la stampa!", "error");
                this.showSpinner = false;
            })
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