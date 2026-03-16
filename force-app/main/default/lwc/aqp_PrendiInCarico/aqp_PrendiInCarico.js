import { LightningElement, api } from 'lwc';
import { ShowToastEvent } from "lightning/platformShowToastEvent";
//import {createMessageContext/*, publish*/} from "lightning/messageService";
import prendiInCarico from '@salesforce/apex/AQP_PrendiInCaricoController.prendiInCarico';
//import customPollChannel from "@salesforce/messageChannel/AQP_CustomPoll__c";
import { RefreshEvent } from "lightning/refresh";

export default class Aqp_PrendiInCarico extends LightningElement {

    //context = createMessageContext();
    @api recordId;

    handlePrendiInCarico(){
        prendiInCarico({recordId : this.recordId})
            .then((result)=>{
                console.log('res: ' + JSON.stringify(result));
                let resBody = (result.body[0]);
                this.showToast(resBody.toastTitle, resBody.toastMessage ,resBody.toastType);
                //this.sendMessage();
                this.dispatchEvent(new RefreshEvent());
            })
            .catch((error)=>{
                console.error('Front End Error: ' + error.message);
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
    /*sendMessage() {
        console.log("Start Poll Chiudi Case");
        console.log("Context: ", this.context);
        let message = {
            pollStatus: "Start",
            recordId: this.recordId,
            timestamp: Date.now()
        };
        console.log("Messaggio Creato: ", JSON.stringify(message));
        publish(this.context, customPollChannel, message);
        console.log("Start Poll Pubblicato");
    }*/
}