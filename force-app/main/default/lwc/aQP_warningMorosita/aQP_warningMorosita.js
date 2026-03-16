import { LightningElement, api, wire } from "lwc";
import { getRecord, getFieldValue } from "lightning/uiRecordApi";

import CONTRACT_FIELD from "@salesforce/schema/Case.AQP_Contract__c";
import CONTRACTORI_FIELD from "@salesforce/schema/Case.AQP_ContrattoOriginario__c";
const fields = [CONTRACT_FIELD, CONTRACTORI_FIELD, "Case.AQP_Contract__r.AQP_FlagMorosita__c", "Case.AQP_BillingAccount__r.AQP_FlagMorosita__c", "Case.AQP_ContrattoOriginario__r.AQP_FlagMorosita__c", "Case.Account.AQP_FlagMorosita__c"];
import messaggioMorosita from "@salesforce/label/c.AQP_VerificaMorosita";
import getEstrattoConto from "@salesforce/apexContinuation/AQP_SchedaClienteWrapperController.getMashupData";
import getInfoMorosita from "@salesforce/apex/AQP_warningMorositaClass.getInfoMorosita";

export default class AQP_warningMorosita extends LightningElement {
    @api recordId;
    showWarning = false;
    configMorosita;
    messageToShow = "";
    case;
    flagBP;
    connectedCallback() {
        getInfoMorosita({ recordId: this.recordId })
            .then((result) => {
                if (result) {
                    this.case = result.caseMorosita;
                    this.CACase = result.caseMorosita.AQP_BillingAccount__c;
                    if (this.CACase == undefined) {
                         this.showWarning = false;
                        this.messageToShow = "";
                        return;
                    }
                    this.configMorosita = result.configMorosita;
                    if (result.numberCA > this.configMorosita.AQP_Numero_CA_massimi__c) {
                        this.showWarning = true;
                        this.messageToShow = "Per il BP selezionato non è stata verificata la morosità dal sistema. Si consiglia di procedere con una verifica in SAP.";
                    } else {
                        this.callEstrattoConto();
                    }
                } else {
                } 
            })
            .catch((error) => {
                this.showWarning = true;
                this.messageToShow = "Non è stato possibile verificare la morosità a causa di un problema tecnico, eventualmente si consiglia di procedere con una verifica direttamente in SAP.";
            });
    }

    callEstrattoConto() {
        this.flagBP = false;
        if (this.case.AQP_Processo__c == "NuovoAllaccio" || this.case.AQP_Processo__c == "Nuovo Contratto" || this.case.AQP_Processo__c == "Voltura") {
            this.flagBP = true;
        }
        getEstrattoConto({ scheda: "Estratto Conto", recordId: this.recordId, selectedCA: this.CACase, onlyBP: this.flagBP })
            .then((response) => {
                if (response) {
                    var response = JSON.parse(response);
                    if (response.dati.length == 0) {
                         this.showWarning = false;
                        this.messageToShow = "";
                        return;
                    }
                    if (response.esitoSF == "KO") {
                        this.showWarning = true;
                        this.messageToShow = "Non è stato possibile verificare la morosità a causa di un problema tecnico, eventualmente si consiglia di procedere con una verifica direttamente in SAP.";
                        return;
                    }
                    var result = response.dati;
                    var sum = 0;
                    for (var fattura of result) {
                        try {
                            sum = sum + parseInt(fattura.ZBETRH);
                        } catch (e) {
                            console.log("Error with " + JSON.stringify(fattura));
                        }
                    }
                    if (sum > this.configMorosita.AQP_Limite_importo_morosita__c) {
                        this.showWarning = true;
                        if (this.flagBP) {
                            this.messageToShow = "Effettuare una verifica sulla morosità relativa al Cliente";
                        } else {
                            this.messageToShow = "Effettuare una verifica sulla morosità relativa al Contratto";
                        }
                        if (this.case.AQP_Processo__c == "Voltura") {
                            this.callTwiceVoltura();
                        }
                    }
                }
            })
            .catch((error) => {
                this.showWarning = true;
                this.messageToShow = "Non è stato possibile verificare la morosità a causa di un problema tecnico, eventualmente si consiglia di procedere con una verifica direttamente in SAP.";
            });
    }

    callTwiceVoltura() {
        this.flagBP = false;
        getEstrattoConto({ scheda: "Estratto Conto", recordId: this.recordId, selectedCA: this.CACase, onlyBP: this.flagBP })
            .then((response) => {
                if (response) {
                    var response = JSON.parse(response);
                    if (response.esitoSF == "KO") {
                        this.showWarning = true;
                        this.messageToShow = "Non è stato possibile verificare la morosità a causa di un problema tecnico, eventualmente si consiglia di procedere con una verifica direttamente in SAP.";
                        return;
                    }
                    var result = response.dati;
                    var sum = 0;
                    for (var fattura of result) {
                        try {
                            sum = sum + parseInt(fattura.ZBETRH);
                        } catch (e) {
                            console.log("Error with " + JSON.stringify(fattura));
                        }
                    }
                    if (sum > this.configMorosita.AQP_Limite_importo_morosita__c) {
                        if (this.showWarning) {
                            this.messageToShow = this.messageToShow + " e al Contratto Originario";
                        } else {
                            this.messageToShow = "Effettuare una verifica sulla morosità relativa al Contratto";
                        }
                    }
                }
            })
            .catch((error) => {
                this.showWarning = true;
                this.messageToShow = "Non è stato possibile verificare la morosità a causa di un problema tecnico, eventualmente si consiglia di procedere con una verifica direttamente in SAP.";
            });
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