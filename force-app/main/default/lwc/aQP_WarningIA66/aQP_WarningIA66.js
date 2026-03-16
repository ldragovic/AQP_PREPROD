import { LightningElement, api, wire } from "lwc";
import { getRecord, getFieldValue } from "lightning/uiRecordApi";

//import CONTRACT_FIELD from "@salesforce/schema/Case.AQP_Contract__c";
//import CONTRACTORI_FIELD from "@salesforce/schema/Case.AQP_ContrattoOriginario__c";
const fields = ["Case.AQP_Data_Avvio_Indicatore_IA66__c"];

export default class AQP_WarningIA66 extends LightningElement {
    @api recordId;

    @wire(getRecord, { recordId: "$recordId", fields })
    case;

    get flagIA66() {
        //var contr = getFieldValue(this.case.data, CONTRACT_FIELD);
        //var contrOri = getFieldValue(this.case.data, CONTRACTORI_FIELD);
        //var BP_Flag = getFieldValue(this.case.data, "Case.AQP_BillingAccount__r.AQP_FlagMorosita__c");
        //var ContrOri_Flag = getFieldValue(this.case.data, "Case.AQP_ContrattoOriginario__r.AQP_FlagMorosita__c");
        //var Contr_Flag = getFieldValue(this.case.data, "Case.AQP_Contract__r.AQP_FlagMorosita__c");
        //console.log("contr : " + contr);
        //console.log("contrOri : " + contrOri);
        //console.log("BP_Flag : " + BP_Flag);
        //console.log("Contr_Flag : " + Contr_Flag);
        //if ((contr && BP_Flag) || (contrOri && ContrOri_Flag) || (contr && Contr_Flag)) {
        //    return true;
        //}
        //return false;
        return getFieldValue(this.case.data, "Case.AQP_Data_Avvio_Indicatore_IA66__c") !== null && getFieldValue(this.case.data, "Case.AQP_Data_Avvio_Indicatore_IA66__c") !== undefined && getFieldValue(this.case.data, "Case.AQP_Data_Avvio_Indicatore_IA66__c") !== '';
    }

    //get contract() {
    //    return getFieldValue(this.case.data, CONTRACT_FIELD);
    //}
}