/**
 * Created by F.Irrissuto on 02/10/2023.
 */

import {api, LightningElement} from 'lwc';
import { OmniscriptBaseMixin } from "vlocity_cmt/omniscriptBaseMixin";
import chiudiCase from "@salesforce/apex/AQP_Utility.chiudiCase";
import {createMessageContext, publish} from "lightning/messageService";
import customPollChannel from "@salesforce/messageChannel/AQP_CustomPoll__c";
export default class AQpGestioneContatoreWr extends OmniscriptBaseMixin(
    LightningElement
) {
    @api recordId;
    messString='';
    context = createMessageContext();
    chiusuraCase(event) {
        this.messString='Chiusura del case in corso...';
        chiudiCase({ caseId: this.recordId,faseSuccessiva:'1',operazioneSuccessiva:'2',})
            .then((res) => {
                console.log('Ress:', res);
                if(res){
                    this.sendMessage();
                }else{
                    this.messString='Attenzione è necessario indicare esito Negativo e causale per procedere alla chiusura del ticket!';
                }
            })
            .catch((error) => {
                console.error("Errore: ", error.message);
            });
    }
    sendMessage() {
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
    }
}