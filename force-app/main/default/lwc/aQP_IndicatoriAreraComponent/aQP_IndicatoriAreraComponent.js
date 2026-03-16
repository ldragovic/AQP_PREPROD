import { api, LightningElement, track, wire } from "lwc";
import getIndicatoriItem from "@salesforce/apex/AQP_IndicatoriAreraController.getIndicatoriAreraFromCase";
import closeIndicatoreArera from "@salesforce/apex/AQP_IndicatoriAreraController.closeIndicatoreArera";
import calcolaTempo from "@salesforce/apex/AQP_IndicatoriAreraController.calcolaTempoRimanente";
import { NavigationMixin } from "lightning/navigation";

import { publish, subscribe, unsubscribe, createMessageContext } from "lightning/messageService";
import customAlertsChannel from "@salesforce/messageChannel/AQP_CustomAlerts__c";

export default class AQP_IndicatoriAreraComponent extends NavigationMixin(LightningElement) {
    @api recordId;
    numberOfRecords;
    @track indicatoriList;
    @track listaIndicatoriCompleta;
    viewAll = false;
    @track tickTimerEpoch;
    @track tickTimerEpochTemp;
    indicatoriListTemp;
    relatedListUrl;
    timerEpochAux;
    oreConversione;
    @track tempoRimanenteList = [];
    //timerEpoch;
    //deltaTotEpoch;
    tickTimer;

    //RefreshChannel

    subscription = null;
    context = createMessageContext();

    forceRendered = true;

    subscribeMC() {
        if (this.subscription != null) {
            return;
        }
        console.log("****Sottoscrivo Milestone");
        this.subscription = subscribe(this.context, customAlertsChannel, (message) => {
            this.handleMessage(message);
        });
    }

    handleMessage(message) {
        console.log("*******message: ", JSON.stringify(message));
        if (message.actionToDo === "refreshTab" && message.recordId === this.recordId) {
            this.connectedCallback();
        }
    }

    connectedCallback() {
        this.subscribeMC();
        this.getIndicatoriArera();
        this.tickTimer = new Date().getTime();
        this.relatedListUrl = "/lightning/r/Case/" + this.recordId + "/related/AreraMilestoneItem__r/view";
    }

    getIndicatoriArera() {
        getIndicatoriItem({ caseId: this.recordId })
            .then((result) => {
                this.listaIndicatoriCompleta = result;
                this.numberOfRecords = result.length;

                for (let index = 0; index < this.listaIndicatoriCompleta.length; index++) {
                    const item = this.listaIndicatoriCompleta[index];

                    if (item.Active__c) {
                        calcolaTempo({ amil: item })
                            .then((resp) => {
                                console.log("Vado per la risposta: ", resp);
                                if (resp.epochTime && resp.epochTime > 0) {
                                    // this.tempoRimanenteVar = resp.tempoRimanente;
                                    console.log("*****TEMPO RIMANENTE: ", resp.tempoRimanente);
                                    console.log("*****TEMPO RIMANENTE: ", resp.epochTime);
                                    // this.tempoRimanenteList.push(resp.tempoRimanente);
                                    item.Countdown = resp.tempoRimanente;
                                    item.deltaTot = resp.deltaTot;
                                    item.epochRemainingTime = resp.epochTime;
                                    item.oreConversione = resp.oreLavorate;
                                    item.passedTime = item.deltaTot - resp.epochTime;
                                    item.normalizedRemainingTime = Math.floor((resp.epochTime / item.deltaTot) * 100);
                                    item.normalizedPassedTime = Math.floor((item.passedTime / item.deltaTot) * 100);
                                } else {
                                    item.Active__c = false;
                                    item.AQP_Expired__c = true;
                                    item.Countdown = "Scaduto";
                                }

                                console.log("##INIT : " + JSON.stringify(this.indicatoriList));
                            })
                            .catch((error) => {
                                console.error("Error : ", error.message);
                            });
                    }
                }
                this.startTimer();
                this.indicatoriList = this.listaIndicatoriCompleta.filter((item) => item.Active__c);

                return result;
            })
            .catch((error) => {});
    }

    renderedCallback() {}

    startTimer() {
        // console.log("********************Startato il timer");
        setInterval(() => {
            //  console.log("*****TIMER : ", JSON.stringify(this.indicatoriList));

            try {
                this.indicatoriList.forEach((item) => {
                    if (item.Active__c) {
                        item.epochRemainingTime = item.epochRemainingTime - Number(1000);
                        item.Countdown = this.countDownTimer(item.epochRemainingTime, item.oreConversione);
                        item.passedTime = item.deltaTot - item.epochRemainingTime;
                        item.normalizedRemainingTime = Math.floor((item.epochRemainingTime / item.deltaTot) * 100);
                        item.normalizedPassedTime = Math.floor((item.passedTime / item.deltaTot) * 100);
                        this.tickTimerEpoch = this.tickTimerEpochTemp;
                    }
                });
            } catch (error) {
                console.error("****ERRORE RENDERED: ", error.message);
            }
        }, 1000);
    }

    countDownTimer(countDownDate, oreConversione) {
        try {
            let timeRemaining = countDownDate;
            // Calculate days, hours, minutes, and seconds remaining
            let days = Math.floor(timeRemaining / (1000 * 60 * 60 * oreConversione)); //TODO Sostituire all'8 il customMetadata numero di ore lavorate
            let hours = Math.floor((timeRemaining % (1000 * 60 * 60 * oreConversione)) / (1000 * 60 * 60));
            let minutes = Math.floor((timeRemaining % (1000 * 60 * 60)) / (1000 * 60));
            let seconds = Math.floor((timeRemaining % (1000 * 60)) / 1000);

            if (timeRemaining < 0) {
                return "Scaduto";
            }

            let dayString = days !== 1 ? days + " Giorni " : days + " Giorno ";
            let hourString = hours !== 1 ? hours + " Ore " : hours + " Ora ";
            let minuteString = minutes !== 1 ? minutes + " Minuti " : minutes + " Minuto ";
            let tempoRimanente = dayString + hourString + minuteString;
            // console.log("*******************TEMPO TIMER: ", tempoRimanente);
            //return dayString + hourString + minuteString + seconds + " Secondi ";
            return dayString + hourString + minuteString;
        } catch (error) {
            console.error("Errore: ", error.message);
        }
    }

    viewRecord(event) {
        console.log("viewRecord START ", event.target.value);
        try {
            this[NavigationMixin.Navigate]({
                type: "standard__recordPage",
                attributes: {
                    objectApiName: "AQP_AreraMilestoneItem__c",
                    actionName: "view",
                    recordId: event.target.value
                }
            });
        } catch (error) {
            console.error(error.message);
        }
    }

    viewAllRecord(event) {
        if (this.viewAll) {
            this.indicatoriList = this.listaIndicatoriCompleta.filter((item) => item.Active__c);
            this.viewAll = false;
        } else {
            this.indicatoriList = this.listaIndicatoriCompleta.filter((item) => item.Active__c || !item.Active__c);
            this.viewAll = true;
        }
        console.log(" VIEW ALL : " + this.indicatoriList);
    }

    recordUpdated(event) {
        if (event.detail.value !== "Chiuso") {
            return;
        }
        console.log("##Chiudo Arera");
        this.forceRendered = false;
        closeIndicatoreArera({ listaIndicatoriArera: this.indicatoriList })
            .then((res) => {
                this.connectedCallback();
                this.forceRendered = true;
            })
            .catch((err) => {
                console.log("##Error => ", err);
            });
    }

    convertToEpochTime(stringTime) {}
}