/**
 * Created by A.Musto on 21/09/2023.
 */

import { LightningElement, api } from "lwc";
import { OmniscriptBaseMixin } from "vlocity_cmt/omniscriptBaseMixin";
import getAllAddressByBP from "@salesforce/apex/AQP_WizardAnagraficaController.getAllAddressByBP";

export default class AqpWizardSearchAddressCa extends OmniscriptBaseMixin(LightningElement) {
    @api accountId;

    options = [];
    value;
    sfid;
    showCombobox = false;

    connectedCallback() {
        console.log("##ATTERRATO3");
        console.log("##accountId => ", this.accountId);
        console.log("##value => ", this.value);
        getAllAddressByBP({ bpId: this.accountId })
            .then((res) => {
                console.log("#@# RES => ", res);
                res.forEach((el) => {
                    if (el.vlocity_cmt__PremisesIdentifier__c == "TBD") {
                        el.AQP_Indirizzo__c = el.vlocity_cmt__StreetAddress__c + " " + el.vlocity_cmt__City__c + " " + el.vlocity_cmt__State__c + " " + el.vlocity_cmt__PostalCode__c + " " + el.vlocity_cmt__Country__c;
                        el.Id = "TBD";
                    }
                    if (el.AQP_Indirizzo__c !== null && el.AQP_Indirizzo__c !== undefined && el.vlocity_cmt__PremisesIdentifier__c !== null && el.vlocity_cmt__PremisesIdentifier__c !== undefined) {
                        console.log("#@# Dentro IF");
                        this.options.push({
                            label: el.AQP_Indirizzo__c.toString(),
                            value: el.vlocity_cmt__PremisesIdentifier__c.toString() + "#@#@#" + el.Id.toString()
                        });
                    }
                    console.log("#@# this.options => ", this.options);
                    console.log("#@# this.options => " + this.options);
                    console.log("#@# this.options => " + JSON.stringify(this.options));
                });
                this.showCombobox = true;
            })
            .catch((err) => {
                console.log("#@#Error in getAllAddressByBP => : ", err);
                console.log("#@#MSG Error in getAllAddressByBP => : ", err.message);
            });
    }

    handleChange(event) {
        /* START MOD 14/03/2024 Author:a.musto@almaviva.it BG-001047*/
        this.value = event.detail.value;
        let valueSplitted = event.detail.value.split("#@#@#");
        let valueTemp = valueSplitted[0];
        // this.value = valueSplitted[0];
        this.sfId = valueSplitted[1];

        console.log("valori default da figlio-> val:", valueTemp, " - sdif: ", this.sfId);
        //console.log('valori default da figlio-> val:', this.value, ' - sdif: ',this.sfId );

        var childSeachAddrValues = {};
        childSeachAddrValues.SFaddressSelectedNewCA = this.sfId;
        childSeachAddrValues.SAPaddressSelectedNewCAP = valueTemp;
        //childSeachAddrValues.SAPaddressSelectedNewCAP = this.value;

        /* END MOD 14/03/2024 Author:a.musto@almaviva.it BG-001047*/

        const sendValuesEvt = new CustomEvent("addesscavalues", {
            detail: JSON.stringify(childSeachAddrValues)
        });
        this.dispatchEvent(sendValuesEvt);

        /*this.omniUpdateDataJson({
            "SFaddressSelectedNewCA" : this.sfId,
            "SAPaddressSelectedNewCAP" : this.value
        });*/
    }
}