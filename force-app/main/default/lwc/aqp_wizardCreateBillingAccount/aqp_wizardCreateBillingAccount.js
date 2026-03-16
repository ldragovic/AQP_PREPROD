import { api, LightningElement, track } from "lwc";
import bpInfo from "@salesforce/apex/AQP_WizardAnagraficaController.businessPartnerInfo";
import getSobjectPicklistValuesByRT from "@salesforce/apex/AQP_WizardAnagraficaController.getPicklistValueByRecordType";
import createCAFromFlow from "@salesforce/apex/AQP_callSAPWS.createCAFromFlow";
import insertCA from "@salesforce/apex/AQP_WizardAnagraficaController.insertCA";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { FlowAttributeChangeEvent, FlowNavigationBackEvent, FlowNavigationNextEvent } from "lightning/flowSupport";

export default class Aqp_wizardCreateBillingAccount extends LightningElement {
    //Variabili input
    @api bpAccountIdInput; //0017a00002NJDT5AAP
    @api bpCode;
    //Variabili input

    //Variabili sistema
    @track ipaB2G; //Tutti, Indipendentemente dalla tipologia
    @track ipaB2B; //Tutti, Indipendentemente dalla tipologia
    @track cig; //Tutti, Indipendentemente dalla tipologia  -- string
    @track cup; //Tutti, Indipendentemente dalla tipologia  -- string
    @track provinciaImpianto;
    @track provinciaImpiantoOptions = [];

    @track SFaddressSelectedNewCA; //da mandare a sap
    @track SAPaddressSelectedNewCAP; //da mandare a sap

    @track isPAbp = false;

    @track disableProcediButton = false;

    @track jsonForInsert;
    @track jsonCallout;
    @api errorCA;
    @api flagErrorCA;
    @api jsonAccountOutputComplete;
    //Variabili sistema

    //Variabili per navigazione Flow - Start
    @api availableActions = [];
    //Variabili per navigazione Flow - End

    //variabili di output
    @api IdBillingAccount;
    //Varaibili di output
    /* START MOD 15/03/2024 Author:a.musto@almaviva.it BG-001047*/
    @track showSpinner = false;
    /* END MOD 15/03/2024 Author:a.musto@almaviva.it BG-001047*/

    connectedCallback() {
        console.log("BP ID From Past element: ", this.bpAccountIdInput);
        console.log("BpCode: ", this.bpCode);
        this.showSpinner = true;
        bpInfo({ IdBp: this.bpAccountIdInput })
            .then((res) => {
                if (res) {
                    console.log("res.devname: ", res.Account_RecordType_DevName__c);
                    if (res.Account_RecordType_DevName__c == "AQP_PA") {
                        this.isPAbp = true;
                    }
                    getSobjectPicklistValuesByRT({ objectName: "Account", fieldName: "AQP_Provincia_impianto__c", recordTypeDevName: res.Account_RecordType_DevName__c })
                        .then((res) => {
                            if (res) {
                                this.showSpinner = false;
                                for (let i = 0; i < res.length; i++) {
                                    this.provinciaImpiantoOptions = [...this.provinciaImpiantoOptions, { value: res[i].value, label: res[i].label }];
                                }
                            }
                        })
                        .catch((err) => {
                            console.log("## get ProvinciaImpiantoPicklistValues - AqpWizardCreateBillingAccount - Error => ", err.message);
                            this.showSpinner = false;
                        });
                    var bpJSONValue = JSON.parse(this.jsonAccountOutputComplete);
                    this.cig = bpJSONValue.AQP_CIG__c;
                    this.cup = bpJSONValue.AQP_CUP__c;
                    this.ipaB2B = bpJSONValue.AQP_Codice_Univoco_Privati_B2B__c;
                    this.ipaB2G = bpJSONValue.AQP_Codice_Univoco_PA__c;
                    this.provinciaImpianto = bpJSONValue.AQP_Provincia_impianto__c;
                    this.bpCode = bpJSONValue.BPCodeWS;
                }
            })
            .catch((err) => {
                console.log("errore callback isPART: ", err?.message);
            });
    }

    handleChangeFormElementValue(event) {
        const formElementName = event.target.name.toString();

        if (formElementName === "cigElem") {
            this.cig = event.detail.value;
        } else if (formElementName === "cupElem") {
            this.cup = event.detail.value;
        } else if (formElementName === "ipaB2BElem") {
            this.ipaB2B = event.detail.value;
        } else if (formElementName === "ipaB2GElem") {
            this.ipaB2G = event.detail.value;
        } else if (formElementName === "provImpElem") {
            this.provinciaImpianto = event.detail.value;
        }
    }

    getAddessCAValues(event) {
        console.log("eCBX from child: ", event.detail);
        var addessValue = JSON.parse(event.detail);
        this.SAPaddressSelectedNewCAP = addessValue.SAPaddressSelectedNewCAP;
        this.SFaddressSelectedNewCA = addessValue.SFaddressSelectedNewCA;
        console.log("SFaddressSelectedNewCA from child: ", this.SFaddressSelectedNewCA);
        console.log("SAPaddressSelectedNewCAP from child: ", this.SAPaddressSelectedNewCAP);
    }

    validateBeforeNext() {
        /* START MOD 13/03/2024 Author:a.musto@almaviva.it BG-001047*/
        this.showSpinner = true;
        /* END MOD 13/03/2024 Author:a.musto@almaviva.it BG-001047*/
        var allowCallCreaCA = false;
        if (this.SFaddressSelectedNewCA && this.SAPaddressSelectedNewCAP) {
            allowCallCreaCA = true;
            if (this.isPAbp && !this.ipaB2G) {
                allowCallCreaCA = false;
                this.showToast("Errore", 'Il campo "IPA B2G" è obbligatorio', "error");
            }
            /* START MOD 14/03/2024 Author:a.musto@almaviva.it BG-001047*/
            if (!this.provinciaImpianto) {
                allowCallCreaCA = false;
                this.showToast("Errore", 'Il campo "Provincia Impianto" è obbligatorio', "error");
            }
            if (this.ipaB2G !== undefined && this.ipaB2G !== null && this.ipaB2G !== "" && this.ipaB2G.length !== 6) {
                allowCallCreaCA = false;
                this.showToast("Errore", 'Il campo "IPA B2G" deve avere una lunghezza di 6 caratteri', "error");
            }
            this.showSpinner = false;
            /* END MOD 14/03/2024 Author:a.musto@almaviva.it BG-001047*/
        } else {
            /* START MOD 14/03/2024 Author:a.musto@almaviva.it BG-001047*/
            /* START MOD 13/03/2024 Author:a.musto@almaviva.it BG-001047*/
            this.showSpinner = false;
            /* END MOD 13/03/2024 Author:a.musto@almaviva.it BG-001047*/
            this.showToast("Errore", 'Il campo "Seleziona un indirizzo" è obbligatorio', "error");
        }
        /* END MOD 14/03/2024 Author:a.musto@almaviva.it BG-001047*/

        if (allowCallCreaCA) {
            this.creaStrutturaCalloutAndInsert();
        }
    }

    creaStrutturaCalloutAndInsert() {
        this.jsonCallout = {};

        this.jsonCallout.newAccProvImpianto = this.provinciaImpianto;
        this.jsonCallout.newAccIPA_B2B = this.ipaB2B;
        this.jsonCallout.newAccIPA_B2G = this.ipaB2G;
        this.jsonCallout.newAccCIG = this.cig;
        this.jsonCallout.newAccCUP = this.cup;
        this.jsonCallout.newCA_SAP_AddressSelectId = this.SAPaddressSelectedNewCAP;
        this.jsonCallout.newCA_SF_AddressSelectId = this.SFaddressSelectedNewCA;

        console.log("jsAcc: ", JSON.stringify(this.jsonCallout));

        this.jsonForInsert = {};
        this.jsonForInsert.AQP_Codice_Univoco_Privati_B2B__c = this.ipaB2B;
        this.jsonForInsert.AQP_Codice_Univoco_PA__c = this.ipaB2G;
        this.jsonForInsert.AQP_CIG__c = this.cig;
        this.jsonForInsert.AQP_CUP__c = this.cup;
        this.jsonForInsert.AQP_Provincia_impianto__c = this.provinciaImpianto;
        this.jsonForInsert.vlocity_cmt__PremisesId__c = this.SFaddressSelectedNewCA;
        this.jsonForInsert.IdBusinessPartner = this.bpAccountIdInput;

        console.log("jsonForInsert: ", JSON.stringify(this.jsonForInsert));
        this.callCreaCAWSandInsert();
    }

    callCreaCAWSandInsert() {
        this.showSpinner = true;
        createCAFromFlow({ input: JSON.stringify(this.jsonCallout), BPCode: this.bpCode })
            .then((res) => {
                console.log(res);
                this.showSpinner = false;
                this.jsonForInsert.CACodeWS = res.ca;
                this.jsonForInsert.flagErrorCA = res.esito == "KO";
                this.jsonForInsert.errorCA = res.errore;
                console.log("jsonForInsert After Integrz: ", JSON.stringify(this.jsonForInsert));

                if (this.jsonForInsert.flagErrorCA) {
                    this.showToast("Errore", res.errore, "error");
                    this.disableProcediButton = false;
                } else {
                    this.showToast("Successo", "Account CA comunicato con successo.", "success");
                    this.callInsertCA();
                }
            })
            .catch((err) => {
                console.error("Error CA makeCalloutWSSAP => ", err?.message);
                this.showSpinner = false;
                this.showToast("Errore", "Errore in creazione o comunicazione Account CA.", "error");
                this.disableProcediButton = true;
            });
    }

    callInsertCA() {
        /* START MOD 14/03/2024 Author:a.musto@almaviva.it BG-001047*/
        this.showSpinner = true;
        /* END MOD 14/03/2024 Author:a.musto@almaviva.it BG-001047*/
        insertCA({ jsonAccount: JSON.stringify(this.jsonForInsert) }).then((res) => {
            if (res) {
                if (res.startsWith("Errore")) {
                    this.showToast("Errore", "Errore in creazione CA.", "error");
                    this.disableProcediButton = true;
                } else {
                    this.IdBillingAccount = res;
                    const faceIdCA = new FlowAttributeChangeEvent("IdBillingAccount", this.IdBillingAccount);
                    this.dispatchEvent(faceIdCA);

                    this.handleNext();
                }
            }
            /* START MOD 14/03/2024 Author:a.musto@almaviva.it BG-001047*/
            this.showSpinner = false;
            /* END MOD 14/03/2024 Author:a.musto@almaviva.it BG-001047*/
        });
    }

    handleNext() {
        if (this.availableActions.find((action) => action === "NEXT")) {
            // navigate to the next screen
            const navigateNextEvent = new FlowNavigationNextEvent();
            this.dispatchEvent(navigateNextEvent);
        }
    }

    handlePrevious(event) {
        if (this.availableActions.find((action) => action === "BACK")) {
            // navigate to the next screen
            const navigateBackEvent = new FlowNavigationBackEvent();
            this.dispatchEvent(navigateBackEvent);
        }
    }

    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({
                title: title,
                message: message,
                variant: variant,
                sticky: "sticky"
            })
        );
    }
}