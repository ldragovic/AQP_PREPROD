import { LightningElement, api, wire } from "lwc";
import { getRecord, getFieldValue , updateRecord} from "lightning/uiRecordApi";

import CONTRACT_FIELD from "@salesforce/schema/Case.AQP_Contract__c";
import PROCESSO_FIELD from "@salesforce/schema/Case.AQP_Processo__c";
import CONTRACTORI_FIELD from "@salesforce/schema/Case.AQP_ContrattoOriginario__c";
const fields = [CONTRACT_FIELD, CONTRACTORI_FIELD, "Case.AQP_Contract__r.AQP_FlagMorosita__c", "Case.AQP_BillingAccount__r.AQP_FlagMorosita__c", "Case.AQP_ContrattoOriginario__r.AQP_FlagMorosita__c", "Case.Account.AQP_FlagMorosita__c"];
import messaggioMorosita from "@salesforce/label/c.AQP_VerificaMorosita";
import getEstrattoConto from "@salesforce/apexContinuation/AQP_SchedaClienteWrapperController.getMashupData";
import getInfoMorosita from "@salesforce/apex/AQP_warningMorositaClass.getInfoMorosita";
import MOROSO_FIELD from '@salesforce/schema/Case.AQP_Moroso__c';
import OWNER_FIELD from '@salesforce/schema/Case.OwnerId';
import USER_ID from '@salesforce/user/Id';


export default class AQP_MorositaVoltura extends LightningElement {
    @api recordId;
    showWarning = false;
    configMorosita;
    messageToShow = "";
    case;
    flagBP;
    ownerId;
    contractValue;
    @wire(getRecord, { recordId: '$recordId', fields: [CONTRACT_FIELD,PROCESSO_FIELD,OWNER_FIELD] })
    wiredCase({ error, data }) {
        if (data) {
            const currentContract = getFieldValue(data, CONTRACT_FIELD);
            const currentProcess = getFieldValue(data, PROCESSO_FIELD);
            this.ownerId=getFieldValue(data, OWNER_FIELD);
            // Se il campo è cambiato e non è null
            if (currentContract !== this.contractValue && currentContract!==null && currentProcess === 'Voltura') {
                console.log('***Contratto cambiato - checkMorosità:  ***:');
                this.contractValue = currentContract;
                this.checkMorosità();
            }
        } else if (error) {
            console.error('Errore nel recupero del case:', error);
        }
    }
    checkMorosità(){
        getInfoMorosita({ recordId: this.recordId })
            .then((result) => {
                if (result) {
                    this.case = result.caseMorosita;
                    this.CACase = result.caseMorosita.AQP_BillingAccount__c;
                    if (this.CACase == undefined && this.case.AQP_Processo__c !=='Voltura') {
                        this.showWarning = false;
                        this.messageToShow = "";
                        return;
                    }
                    this.configMorosita = result.configMorosita;
                    if (result.numberCA > this.configMorosita.AQP_Numero_CA_massimi__c) {
                        this.showWarning = true;
                        this.messageToShow = "Per il BP selezionato non è stata verificata la morosità dal sistema. Si consiglia di procedere con una verifica in SAP.";
                    } else {
                        if (this.case.AQP_Processo__c == "Voltura") {
                            this.callTwiceVoltura();
                        }else{
                            this.callEstrattoConto();
                        }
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
                    console.log('*** callEstrattoConto:  ***', JSON.stringify(response));
                    if (response.dati.length ==0) {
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
        console.log('selectedCA'+this.CACase);
        getEstrattoConto({ scheda: "Estratto Conto", recordId: this.recordId, selectedCA: this.CACase, onlyBP: this.flagBP })
            .then((response) => {
                if (response) {
                    var response = JSON.parse(response);
                    /*if (response.dati.length ==0) {
                        this.showWarning = false;
                        this.messageToShow = "";
                        this.updateMorosoField('NO');
                        return;
                    }*/
                    if (response.esitoSF == "KO") {
                        this.showWarning = true;
                        this.messageToShow = "Non è stato possibile verificare la morosità a causa di un problema tecnico, eventualmente si consiglia di procedere con una verifica direttamente in SAP e contattare l assistenza.";
                        return;
                    }
                    console.log('***callTwiceVoltura:  ***:',JSON.stringify(response));
                    var result = response.dati;
                    var sum = 0;
                    if(result.length >0){
                        for (var fattura of result) {
                            try {
                                sum = sum + parseInt(fattura.ZBETRH);
                            } catch (e) {
                                console.log("Error with " + JSON.stringify(fattura));
                            }
                        }
                        if (sum > this.configMorosita.AQP_Limite_importo_morosita__c) {
                            this.updateMorosoField('SI');
                            if (this.showWarning) {
                                this.messageToShow = this.messageToShow;
                            } else {
                                //this.showWarning=true;
                                this.messageToShow = "Effettuare una verifica sulla morosità relativa al Contratto";
                            }
                        }else{
                            this.updateMorosoField('NO');
                        }
                    }else{
                        this.updateMorosoField('NO');
                    }

                }
            })
            .catch((error) => {
                this.showWarning = true;
                this.messageToShow = "Non è stato possibile verificare la morosità a causa di un problema tecnico, eventualmente si consiglia di procedere con una verifica direttamente in SAP.";
            });
    }

    updateMorosoField(value) {
       if (!this.ownerId) {
               console.error('OwnerId non disponibile');
               return;
           }

           if (this.ownerId !== USER_ID) {
               console.error('Non sei il proprietario del Case');
               return;
           }
        const fields = {};
        fields['Id'] = this.recordId;
        fields[MOROSO_FIELD.fieldApiName] = value;
        const recordInput = { fields };
        updateRecord(recordInput)
            .then(() => {
                console.log('Campo AQP_Moroso__c aggiornato con successo.');
            })
            .catch(error => {
                console.error('Errore durante l\'aggiornamento di AQP_Moroso__c:', error);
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