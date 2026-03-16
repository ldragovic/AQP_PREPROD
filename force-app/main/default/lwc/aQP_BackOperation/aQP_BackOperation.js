/**
 * Created by F.Irrissuto on 24/05/2023.
 */

import {LightningElement, api} from 'lwc';
import { publish, createMessageContext } from "lightning/messageService";
import customPollMessage from "@salesforce/messageChannel/AQP_CustomPoll__c";
import { OmniscriptBaseMixin } from "vlocity_cmt/omniscriptBaseMixin";
import getTaskRelatedToCase from '@salesforce/apex/AQP_PulsantieraController.getTaskRelatedToCase'
import goBackActionOnCaseSameStep from '@salesforce/apex/AQP_PulsantieraController.goBackActionOnCaseSameStep'

export default class AQpBackOperation  extends OmniscriptBaseMixin(
    LightningElement
) {

    context = createMessageContext();
    @api recordId;
    taskMap = new Map();
    currentTask;

    showButton = false;
    showSpinner = false;

    prevStep;
    prevAction;
    prevTask;

    connectedCallback() {
        console.log('##RecordId => ',this.recordId);
        if(!this.recordId){
            return;
        }

        getTaskRelatedToCase({recordId: this.recordId})
            .then(res=>{
                res.forEach(el=>{
                    if(el.Status==='Open'){
                        this.currentTask = el.Id;
                    }
                    this.taskMap.set(el.Id,el);
                })

                console.log('##RecordId => ',this.recordId);
                console.log('##CurrentTask => ',this.currentTask);
                console.log('##TaskMap => ',this.taskMap);
                let currentTaskInfo = this.taskMap.get(this.currentTask);
                console.log('##CrrentTaskInfo => ',currentTaskInfo);
                this.prevTask = currentTaskInfo.AQP_Task_Prec__c;
                let thisStep = currentTaskInfo.AQP_Fase__c;

                console.log('##prevTask => ',this.prevTask);

                if(!this.prevTask){
                    return;
                }

                this.prevStep = this.taskMap.get(this.prevTask).AQP_Fase__c;
                this.prevAction = this.taskMap.get(this.prevTask).AQP_OrdineOperazione__c;

                if(thisStep === this.prevStep){
                    this.showButton = true;
                }

            })
            .catch(err=>{
                console.log('##Error => '+err);
            })
    }

    sendMessage() {
        console.log("Start Poll");
        console.log("Context: ", this.context);
        let message = {
            pollStatus: "Start",
            recordId: this.recordId,
            timestamp: Date.now()
        };
        console.log("Messaggio Creato: ", JSON.stringify(message));
        publish(this.context, customPollMessage, message);
        console.log("Start Poll Pubblicato");
    }

    handle_backOperation(event) {
        this.showSpinner = true;
        goBackActionOnCaseSameStep({recordId:this.recordId, operation:this.prevAction, currentTaskId:this.currentTask, prevTaskId:this.prevTask})
            .then(res=>{
                //this.sendMessage();
                location.reload();
            })
            .catch(err=>{
                console.log('##Error => ',err.message);
                console.log('##Error => ',err);
            })
    }

}