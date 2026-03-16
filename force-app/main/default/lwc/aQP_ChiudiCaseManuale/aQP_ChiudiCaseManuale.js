import { LightningElement, api, track } from "lwc";
import hasOpenTask from "@salesforce/apex/AQP_AcceptCaseController.hasOpenTask";
import closeCaseAndUpdateTask from "@salesforce/apex/AQP_AcceptCaseController.closeCaseAndUpdateTask";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import customPollChannel from "@salesforce/messageChannel/AQP_CustomPoll__c";
import { publish, subscribe, unsubscribe, createMessageContext } from "lightning/messageService";

export default class AQP_ChiudiCaseManuale extends LightningElement {
    @api recordId; // Id del Case
    @track showButton = false; // Controlla se mostrare il pulsante
    context = createMessageContext();

    connectedCallback() {
        // Controlla se il Case ha almeno un Task aperto
        hasOpenTask({ caseId: this.recordId })
            .then((result) => {
                this.showButton = result; // Mostra il pulsante se esiste un Task aperto
            })
            .catch((error) => {
                this.showButton = false;
            });
    }

    handleCloseCase() {
        // Chiude il Case e aggiorna il Task
        closeCaseAndUpdateTask({
            caseId: this.recordId
        })
            .then(() => {
                // Mostra un messaggio di successo
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: "Successo",
                        message: "Case chiuso con successo.",
                        variant: "success"
                    })
                );

                // Opzionale: Aggiorna la visualizzazione della pagina

                setTimeout(() => {
                    eval("$A.get('e.force:refreshView').fire();");
                }, 1000);
                this.sendMessage();
            })
            .catch((error) => {
                // Gestisci gli errori
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: "Errore",
                        message: "Si è verificato un errore durante la chiusura del case.",
                        variant: "error"
                    })
                );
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