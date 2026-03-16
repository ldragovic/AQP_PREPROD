import { LightningElement, api } from "lwc";
import { publish, createMessageContext } from "lightning/messageService";
import customPollMessage from "@salesforce/messageChannel/AQP_CustomPoll__c";
import { OmniscriptBaseMixin } from "vlocity_cmt/omniscriptBaseMixin";
import SystemModstamp from "@salesforce/schema/AcceptedEventRelation.SystemModstamp";

export default class AQP_MessageChannelHandler extends OmniscriptBaseMixin(
  LightningElement
) {
  context = createMessageContext();
  @api recordId;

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

  connectedCallback() {
    console.log("RecordId: ", this.recordId);
    this.sendMessage();
  }
}