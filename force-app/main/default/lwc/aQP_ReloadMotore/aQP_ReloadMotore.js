import { LightningElement, api } from "lwc";
import checkCaseInfo from "@salesforce/apex/AQP_CasePollingController.getCaseInfo";
import { ShowToastEvent } from "lightning/platformShowToastEvent";

import { publish, subscribe, unsubscribe, createMessageContext } from "lightning/messageService";

import customAlertsChannel from "@salesforce/messageChannel/AQP_CustomAlerts__c";
import customPollMessage from "@salesforce/messageChannel/AQP_CustomPoll__c";

import pubsub from "vlocity_cmt/pubsub";

export default class AQP_ReloadMotore extends LightningElement {
    @api recordId;
    startPoll;
    pollInterval = 2000;
    faseAttuale;
    operazioneAttuale;
    statoAttuale;
    pollCounter = 0;
    setIntervalId;
    subscription = null;
    context = createMessageContext();
    progress = 0;
    barInterval;
    showProgressBar = false;
    showErrorMessage = false;
    connectedNumber = 0;

    connectedCallback() {
        checkCaseInfo({ caseId: this.recordId })
            .then((result) => {
                this.faseAttuale = result.faseCase;
                this.operazioneAttuale = result.operazioneCase;
                this.statoCase = result.statoCase;
            })
            .catch((error) => {});
    }

    clickReload() {
        //Subscribe to Poll Channel
        this.connectedNumber++;
        console.log("ConnectedPartita", this.connectedNumber);
        console.log("Subscription: ", this.subscription);
        if (!this.subscription) {
            this.subscribeMC();
        }
        this.casePolling();
    }

    subscribeMC() {
        console.log("Sottoscrivo");
        this.subscription = subscribe(this.context, customPollMessage, (message) => {
            this.handleMessage(message);
        });
    }

    casePolling() {
        checkCaseInfo({ caseId: this.recordId })
            .then((result) => {
                //console.log("POLLASTROOOO");
                console.table("getCaseInfo: ", result);

                if (this.faseAttuale !== result.faseCase || this.operazioneAttuale !== result.operazioneCase || this.statoAttuale !== result.statoCase) {
                    clearInterval(this.setIntervalId);
                    //*Fermo ProgressBar
                    this.showProgressBar = false;
                    clearInterval(this.barInterval);
                    this.progress = 0;
                    //*
                    this.publishMC("refreshTab", "Il case è cambiato");
                } else {
                    this.pollCounter++;
                }

                if (this.pollCounter > 5) {
                    console.log("Fermo Polling");
                    clearInterval(this.setIntervalId);
                    clearInterval(this.barInterval);
                    this.showProgressBar = false;
                    this.showErrorMessage = true;
                }
                return result;
            })
            .catch((error) => {});
    }

    publishMC(action, messageText) {
        const message = {
            recordId: this.recordId,
            actionToDo: action,
            text: messageText
        };
        publish(this.context, customAlertsChannel, message);
    }

    handleMessage(message) {
        // console.log("Messaggio ricevuto: ", message);
        if (message.pollStatus === "Start" && message.recordId === this.recordId) {
            console.log("Messaggio ricevuto: ", message);
            clearInterval(this.setIntervalId);
            this.setIntervalId = setInterval(() => this.casePolling(), 2000);

            //*Avvio Progress BAR
            clearInterval(this.barInterval);
            this.showProgressBar = true;
            this.barInterval = setInterval(() => {
                this.progress = this.progress === 100 ? 0 : this.progress + 10;
            }, 200);
        } else {
            console.log("Messaggio sporco da parte di : ", this.recordId);
        }
        this.unsubscribeMC();
    }

    unsubscribeMC() {
        unsubscribe(this.subscription);
        this.subscription = null;
    }

    disconnectedCallback() {
        clearInterval(this.setIntervalId);
        this.unsubscribeMC();
    }
}