/**
 * Created by A.Musto on 23/05/2023.
 */

import { LightningElement, api, track } from "lwc";
import { NavigationMixin } from "lightning/navigation";
import getAccountInfo from "@salesforce/apex/AQP_PulsantieraController.getAccountInfo";
import getButtonsByObjectPage from "@salesforce/apex/AQP_PulsantieraController.getButtonsByObjectPage";
import getContractInfo from "@salesforce/apex/AQP_PulsantieraController.getContractInfo";
import getCaseInfo from "@salesforce/apex/AQP_PulsantieraController.getCaseInfo";
import getObjectName from "@salesforce/apex/AQP_PulsantieraController.getObjectName";

export default class AqpRedirectCreateCase extends NavigationMixin(LightningElement) {
    @api recordsJson;
    listOfChild = [];
    showButtons = false;
    @api objectId;
    defaultFieldValues;

    @track mapLabelMacrocat = []; //Mappa<ButtonLabel, Macrocategoria>
    isOneButton = true;
    url = window.location.href;
    objectNameTemp = "";

    connectedCallback() {
        this.objectNameTemp = this.getObjectName();
    }

    connectedCallback1() {
        var objectName = this.objectNameTemp;
        this.showButtons = true;
        /*console.log('objectPage2: ',objectName);
        console.log('objectId: ',this.objectId);*/
        if (objectName == "Account") {
            getAccountInfo({ accountId: this.objectId })
                .then((res) => {
                    if (res.RecordType.DeveloperName === "AQP_Privato" || res.RecordType.DeveloperName === "AQP_PA" || res.RecordType.DeveloperName === "AQP_Condominio" || res.RecordType.DeveloperName === "AQP_Impresa") {
                        this.defaultFieldValues = "AccountId=" + res.Id; //BP
                    } else if (res.RecordType.DeveloperName === "Billing") {
                        this.defaultFieldValues = "AccountId=" + res.ParentId + ",AQP_BillingAccount__c=" + res.Id; //CA (billing) - BP (Customer)
                    }
                    //this.showButtons = true;

                    getButtonsByObjectPage({ objectPage: objectName, accountRecordTypeName: res.RecordType.DeveloperName })
                        .then((res) => {
                            this.isOneButton = res.length > 1 ? false : true;
                            let i = 0;
                            let tmpClass;
                            res.forEach((el) => {
                                //console.log('##AqpRedirectCreateCase => IF getButtonsByObjectPage => ',el);
                                this.mapLabelMacrocat.push({
                                    key: i,
                                    label: el.Name,
                                    value: el.Tipo_Richiesta__c
                                });
                                i++;
                            });
                        })
                        .catch((err) => {
                            console.log("##Error => ", err);
                        });
                })
                .catch((err) => {
                    console.log("##Error => ", err);
                });
        } else {
            getButtonsByObjectPage({ objectPage: objectName, accountRecordTypeName: "" })
                .then((res) => {
                    this.isOneButton = res.length > 1 ? false : true;
                    let i = 0;
                    let tmpClass;
                    res.forEach((el) => {
                        this.mapLabelMacrocat.push({
                            key: i,
                            label: el.Name,
                            value: el.Tipo_Richiesta__c,
                            class: tmpClass
                        });
                        i++;
                    });
                    //this.showButtons = true;
                    if (this.objectId && this.objectId != "{recordId}") {
                        if (objectName == "Contract") {
                            getContractInfo({ contractId: this.objectId }).then((contractAccountInfo) => {
                                this.defaultFieldValues += ",AccountId=" + contractAccountInfo.customerAccount;
                                this.defaultFieldValues += ",AQP_BillingAccount__c=" + contractAccountInfo.billingAccount;
                                this.defaultFieldValues += ",AQP_Service_Point__c=" + contractAccountInfo.servicePoint;
                                this.defaultFieldValues += ",AQP_Contract__c=" + this.objectId;
                                if (contractAccountInfo.abitato != null) {
                                    this.defaultFieldValues += ",AQP_Abitato__c=" + contractAccountInfo.abitato;
                                }
                            });
                        } else if (objectName == "Case") {
                            this.defaultFieldValues += ",ParentId=" + this.objectId;
                            getCaseInfo({ recordId: this.objectId }).then((res) => {
                                console.log("res: ", res);
                                if (res.AccountId) {
                                    this.defaultFieldValues += ",AccountId=" + res.AccountId;
                                }
                                if (res.AQP_BillingAccount__c) {
                                    this.defaultFieldValues += ",AQP_BillingAccount__c=" + res.AQP_BillingAccount__c;
                                }
                                if (res.AQP_Contract__c) {
                                    this.defaultFieldValues += ",AQP_Contract__c=" + res.AQP_Contract__c;
                                }
                            });
                        }
                    } /* Altrimenti sono in homePage */
                    //console.log('Valore numeri pulsantiera isOneButton: ',this.isOneButton);
                })
                .catch((err) => {
                    console.log("##ButtonsByObjectPageError => ", err);
                });
        }
    }

    createCase(event) {
        /* START MOD 31/10/2023 Author:a.musto@almaviva.it -> BUG: BG-000455 */
        /*let macroCat = event.target.dataset.value;
        console.log('macroCat: ',macroCat);
        if(macroCat) {
            macroCat = macroCat.trim();
            if (this.defaultFieldValues) {
                this.defaultFieldValues += ',AQP_Macrocategoria__c=' + macroCat;
            } else {
                this.defaultFieldValues = 'AQP_Macrocategoria__c=' + macroCat;
            }
        }*/

        if (!this.defaultFieldValues) {
            this.defaultFieldValues = "";
        }

        /* END MOD 31/10/2023 Author:a.musto@almaviva.it -> BUG: BG-000455 */
        this[NavigationMixin.Navigate]({
            type: "standard__objectPage",
            attributes: {
                objectApiName: "Case",
                actionName: "new"
            },
            state: {
                defaultFieldValues: this.defaultFieldValues,
                nooverride: "1"
            }
        });
    }

    getObjectName() {
        this.objectNameTemp = "";
        if (this.url.includes("page/home")) {
            this.objectNameTemp = "HomePage";
            this.connectedCallback1();
        } else {
            getObjectName({ recordId: this.objectId })
                .then((res) => {
                    this.objectNameTemp = res;
                    this.connectedCallback1();
                })
                .catch((err) => {
                    this.objectNameTemp = "HomePage";
                    this.connectedCallback1();
                });
        }
    }

    getAccountInfo() {
        try {
            getAccountInfo({ accountId: this.objectId })
                .then((res) => {
                    return res;
                })
                .catch((err) => {
                    console.log("## getAccountInfoError => ", err);
                });
        } catch (error) {
            console.log(error);
        }
    }
}