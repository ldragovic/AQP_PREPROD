import { LightningElement, wire, api } from "lwc";
//import { CurrentPageReference } from 'lightning/navigation';
import { MessageContext, subscribe, unsubscribe, APPLICATION_SCOPE } from "lightning/messageService";
import tabFocusedChannel from "@salesforce/messageChannel/lightning__tabFocused";
import { getRecord, getFieldValue } from "lightning/uiRecordApi";
import LastModifiedDate from "@salesforce/schema/Case.LastModifiedDate";
import { EnclosingTabId } from "lightning/platformWorkspaceApi";
import { RefreshEvent } from "lightning/refresh";

//export default class AQP_ChangeTab extends LightningElement {
//}
export default class AQP_ChangeTab extends LightningElement {
    subscription = null;
    @wire(MessageContext) messageContext;
    currentTab;
    initLastDateM;
    @api recordId;

    @wire(getRecord, { recordId: "$recordId", fields: [LastModifiedDate] })
    initRecord;

    @wire(EnclosingTabId) enclosingTabId;

    // Encapsulate logic for Lightning message service subscribe and unsubscribe
    subscribeToMessageChannel() {
        debugger;
        if (!this.subscription) {
            this.subscription = subscribe(this.messageContext, tabFocusedChannel, (message) => this.handleMessage(message), {
                scope: APPLICATION_SCOPE
            });
            this.currentTab = this.enclosingTabId;
        }
    }

    unsubscribeToMessageChannel() {
        debugger;
        unsubscribe(this.subscription);
        this.subscription = null;
    }

    // Handler for message received by component
    handleMessage(message) {
        debugger;
        if (this.currentTab === message.currentTabId) {
            var cs = getFieldValue(this.initRecord.data, LastModifiedDate);
            if (this.initLastDateM === undefined) {
                this.initLastDateM = cs;
            } else if (this.initLastDateM != cs) {
                //updateRecord({ fields: { Id: this.recordId } });
                this.dispatchEvent(new RefreshEvent());
            }
            console.log(cs);
        }
        // do something
    }
    // Standard lifecycle hooks used to subscribe and unsubscribe to the message channel
    connectedCallback() {
        debugger;
        this.subscribeToMessageChannel();
    }

    disconnectedCallback() {
        debugger;
        this.unsubscribeToMessageChannel();
    }
}