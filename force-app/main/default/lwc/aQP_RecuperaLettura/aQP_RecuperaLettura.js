import { LightningElement, api } from "lwc";
import getLetturaContatoreWS from "@salesforce/apex/AQP_RecuperoLetturaRestWS.getLetturaContatore";
import getLetturaContatore from "@salesforce/apexContinuation/AQP_SchedaClienteWrapperController.getMashupData";
import getLetture from "@salesforce/apex/AQP_TL_GetLetture.callGetLetture";
import getContractInformation from "@salesforce/apex/AQP_RecuperoLetturaRestWS.getContractInfo";
import { publish, subscribe, unsubscribe, createMessageContext } from "lightning/messageService";
import customAlertsChannel from "@salesforce/messageChannel/AQP_CustomAlerts__c";
import updateCaseLettura from "@salesforce/apex/AQP_RecuperoLetturaRestWS.updateCaseLettura";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import {updateRecord} from "lightning/uiRecordApi";

export default class AQP_RecuperaLettura extends LightningElement {
    @api recordId;
    contractNumber;
    endDate;
    letturaList = [];
    ultimaLettura = "";
    dataUltimaLettura = "";
    matricolaContatore = "";
    showSpinner = false;
    motivazioneLettura = "";
    context = createMessageContext();
    connectedCallback() {
        getContractInformation({ caseId: this.recordId })
            .then((response) => {
                if (response) {
                    console.log("CaseID: ", JSON.stringify(response));
                    this.contractNumber = response.NUMERO_CONTRATTO;
                    this.endDate = response.DATA_FINE_VALIDITA;

                    console.log("Contract: ", this.contractNumber);
                    console.log("endDate: ", this.endDate);
                }
            })
            .catch((error) => {
                console.error(error.message);
            });
    }

    isEmpty(str) {
        return !str || str.trim().length === 0;
    }

    showToast(title, message, variant) {
        try {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: title,
                    message: message,
                    variant: variant,
                    sticky: "sticky"
                })
            );
        } catch (error) {
            console.log("errore nello showToast: " + error.message);
        }
    }

    getLettura() {
        this.showSpinner = true;
        getContractInformation({ caseId: this.recordId })
            .then((response) => {
                if (response) {
                    console.log("CaseID: ", JSON.stringify(response));
                    this.contractNumber = response.NUMERO_CONTRATTO;
                    this.endDate = response.DATA_FINE_VALIDITA;

                    console.log("Contract: ", this.contractNumber);
                    console.log("endDate: ", this.endDate);
                    getLetture({
                        contractCode: this.contractNumber
                    }).then((response) => {
                        try {
                            if (response) {
                                if (response.Status == undefined) {
                                    this.showToast("Attenzione", "Si è verificato un errore con i sistemi richiamati.", "warning");
                                    this.showSpinner = false;
                                    return;
                                }
                                if (response.Status != "OK") {
                                    if (!this.isEmpty(response.error.Message)) {
                                        this.showToast("Attenzione", response.error.Message, "warning");
                                    } else {
                                        this.showToast("Attenzione", "Non è stato possibile recuperare i dati", "warning");
                                    }
                                } else {
                                    console.log("Lettura: ", response);
                                    let dataMax = null;
                                    let dataMaxDate = null;
                                    var tempLetture = response;
                                    this.letturaList = tempLetture.readings;
                                    let ultimaLett = null;
                                    let matricolaLett = null;
                                    this.letturaList.forEach(function (value, i) {
                                        if (value.readingType == "01" || value.readingType == "04" || value.readingType == "02" || value.readingType == "07" || value.readingType == "08") {
                                            const str = value.readingDate;
                                            const [datePart, timePart] = str.split(" ");
                                            const [day, month, year] = datePart.split("-").map(Number);
                                            const [hours, minutes, seconds] = timePart.split(":").map(Number);

                                            const date = new Date(year, month - 1, day, hours, minutes, seconds);
                                            if (dataMaxDate === null || date > dataMaxDate) {
                                                console.log("sto nel for");
                                                dataMax = value.readingDate;
                                                dataMaxDate = date;
                                                ultimaLett = value.Reading;
                                                matricolaLett = value.meterSerialNumber;
                                            }
                                        }
                                    });

                                    if (ultimaLett != null) {
                                        this.dataUltimaLettura = dataMax;
                                        this.ultimaLettura = ultimaLett;
                                        this.matricolaContatore = matricolaLett;
                                        const [datePart, timePart] = this.dataUltimaLettura.split(" ");
                                        const [day, month, year] = datePart.split("-");
                                        const [hours, minutes, seconds] = timePart.split(":");

                                        var date = new Date(year, month - 1, day, hours, minutes, seconds);
                                        var mnth = ("0" + (date.getMonth() + 1)).slice(-2);
                                        var dayz = ("0" + date.getDate()).slice(-2);
                                        let convertedDate = [date.getFullYear(), mnth, dayz].join("-");
                                        console.log("ConvertedDate: ", convertedDate);
                                        this.dataUltimaLettura = convertedDate;

                                        updateCaseLettura({ caseId: this.recordId, valoreLettura: this.ultimaLettura, dataLettura: convertedDate, motivazione: this.motivazioneLettura }).then((response) => {
                                            this.publishMC("refreshTab", "Ultima lettura contatore recuperata");
                                            updateRecord({fields: {Id: this.recordId}});
                                        });
                                    } else {
                                        this.dispatchEvent(
                                            new ShowToastEvent({
                                                title: "",
                                                message: "Non è stata trova nessuna lettura.",
                                                variant: "error"
                                            })
                                        );
                                        this.dispatchEvent(new CloseActionScreenEvent());
                                    }
                                }
                            }
                        } catch (error) {
                            this.showSpinner = false;
                            console.error(error.message);
                        }
                    });
                }

                this.showSpinner = false;
            })
            .catch((error) => {
                this.showSpinner = false;
                console.error(error.message);
            });
    }

    publishMC(action, messageText) {
        console.log("Publich");
        const message = {
            recordId: this.recordId,
            actionToDo: action,
            text: messageText
        };
        publish(this.context, customAlertsChannel, message);
    }
}