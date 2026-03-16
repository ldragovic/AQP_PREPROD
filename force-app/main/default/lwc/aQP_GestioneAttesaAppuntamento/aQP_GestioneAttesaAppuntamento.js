import { LightningElement, api, track, wire } from "lwc";
import getAppuntamenti from "@salesforce/apex/aQP_GestioneAppUtilityController.getAppuntamenti";
import getSlotAppuntamento from "@salesforce/apexContinuation/aQP_GestioneAppUtilityController.getCalendarioDate";
import confermaAppuntamento from "@salesforce/apexContinuation/aQP_GestioneAppUtilityController.getCalendarioDate";
import salvaAppuntamentoConfermaMotore from "@salesforce/apex/aQP_GestioneAppUtilityController.salvaAppuntamentoConfermaMotore";
import annullaAppuntamento from "@salesforce/apexContinuation/aQP_GestioneAppUtilityController.annullaAppuntamento";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { getPicklistValues } from "lightning/uiObjectInfoApi";
import PICKLIST_CAUSALE from "@salesforce/schema/AQP_Appuntamento__c.AQP_Causale__c";
import giorniIA24 from "@salesforce/label/c.AQP_Giorni_IA24";
import { publish, subscribe, unsubscribe, createMessageContext } from "lightning/messageService";
import customPollChannel from "@salesforce/messageChannel/AQP_CustomPoll__c";

export default class AQP_GestioneAttesaAppuntamento extends LightningElement {
    @api recordId;
    context = createMessageContext();
    appuntamenti = [];
    flagShowTable = true;
    flagModificaApp = false;
    case = {};
    showSpinner = true;
    showGeoCall = true;
    messageValidation = "";

    //MODAL APPUNTAMENTO
    showModalSlot = false;
    elencoSlot = [];
    optionsDate = [];
    optionsFasce = [];
    valueFascia = "";
    valueDate = "";
    disableFasce = true;
    appDaModificare = {};
    fasciaPrimaData = {};
    flagFasciaPrimaData = false;
    flagEsitoGeoCall = false;
    esitoGeoCall = false;
    flagIndisponibilitaAQP = false;
    flagIndisponibilitaCliente = false;
    maxDateIA24 = "";
    maxDateIA24format = "";

    //MODAL ANNULLAMENTO
    picklistCausali = [];
    showModalAnn = false;
    causaleApp;
    idApp;

    //Attr Paginazione
    numberOfResultPerPage = [
        { label: "5", value: "5" },
        { label: "10", value: "10" },
        { label: "15", value: "15" },
        { label: "20", value: "20" },
        { label: "100", value: "100" }
    ];
    disablePrevious;
    disableNext;
    page = 1;
    totalCount;
    totalPages = 1;
    numberOfRows = 5;
    rowPerPageRender = "5";
    numeroRecord;
    @track pageData = [];
    //Fine Attr Paginazione

    connectedCallback() {
        this.getAppuntamentiRL();
    }

    getAppuntamentiRL() {
        this.pageData = [];
        this.appuntamenti = [];
        this.flagModificaApp = false;
        console.log(this.recordId);
        getAppuntamenti({ caseId: this.recordId })
            .then((res) => {
                console.log("App : " + JSON.stringify(res));
                if (res.esitoGeoCall) {
                    this.flagIndisponibilitaCliente = false;
                    this.flagIndisponibilitaAQP = false;
                    this.esitoGeoCall = res.esitoGeoCall;
                    this.flagEsitoGeoCall = true;
                    if (res.esitoGeoCall == "3") {
                        this.flagIndisponibilitaAQP = true;
                        this.flagIndisponibilitaCliente = false;
                    } else if (res.esitoGeoCall == "2") {
                        this.flagIndisponibilitaAQP = false;
                        this.flagIndisponibilitaCliente = true;
                    }
                }
                var result = res.appuntamenti;
                this.case = res.ticket;
                if (result.length > 0) {
                    for (var app of result) {
                        var dateAApp = new Date(app.AQP_Data_A__c);
                        console.log("DATA A : " + dateAApp);
                        var dateDaApp = new Date(app.AQP_Data_Da__c);
                        console.log("DATA DA : " + dateDaApp);
                        app.data = this.addZeroDate(dateAApp.getDay() + 1) + "/" + this.addZeroDate(dateAApp.getMonth() + 1) + "/" + dateAApp.getFullYear();
                        app.fasciaA = this.addZeroDate(dateAApp.getHours()) + ":" + this.addZeroDate(dateAApp.getMinutes());
                        app.fasciaDa = this.addZeroDate(dateDaApp.getHours()) + ":" + this.addZeroDate(dateDaApp.getMinutes());
                        if (!this.flagModificaApp && app.AQP_Stato__c.toUpperCase() == "CONFERMATO" && res.ticket.AQP_Processo__c != "Verifica Livello Pressione" && app.AQP_TIPO_SERVIZIO__c.toUpperCase() != "I" && res.ticket.AQP_Processo__c != "Verifica Contatore Montato") {
                            this.flagModificaApp = true;
                            app.flagAnnullabile = true;
                            this.appDaModificare = JSON.parse(JSON.stringify(app));
                            break;
                        }
                    }
                }
                this.showSpinner = false;
            })
            .catch((error) => {
                console.error("Errore: ", error.message);
                this.showSpinner = false;
            });
    }
    callGetSlotAppNC(event) {
        this.flagFasciaPrimaData = false;
        this.fasciaPrimaData = {};
        this.callGetSlotApp(event, true);
    }
    callGetSlotApp(event, nc) {
        this.showSpinner = true;

        getSlotAppuntamento({ caso: this.case, dataUtile: undefined })
            .then((res) => {
                console.log("Slots : " + JSON.stringify(res));
                if (res.CodiceErrore == "000000") {
                    try {
                        this.showModalSlot = true;
                        var optionDateCheck = [];
                        this.optionsDate = [];
                        this.elencoSlot = [];
                        this.valueFascia = "";
                        this.valueDate = "";
                        var flagFirst = true;
                        var daysToAdd = giorniIA24 * 24 * 60 * 60 * 1000;
                        var dataRichiesta = new Date(this.case.AQP_Data_richiesta__c);
                        dataRichiesta.setHours(0, 0, 0, 0);
                        this.maxDateIA24 = new Date(dataRichiesta.getTime() + daysToAdd);
                        this.maxDateIA24format = this.formatDate(this.maxDateIA24);
                        if (res.fasciaPrimaData && !nc) {
                            var slot = res.fasciaPrimaData;
                            var YYYY = slot.dataAppuntamento.substring(0, 4);
                            var MM = slot.dataAppuntamento.substring(4, 6);
                            var GG = slot.dataAppuntamento.substring(6);
                            slot.dataAppuntamento = GG + "/" + MM + "/" + YYYY;
                            var HH = slot.fasciaDaApp.substring(0, 2);
                            var MIN = slot.fasciaDaApp.substring(2);
                            slot.fasciaDaApp = HH + ":" + MIN;
                            HH = slot.fasciaAApp.substring(0, 2);
                            MIN = slot.fasciaAApp.substring(2);
                            slot.fasciaAApp = HH + ":" + MIN;
                            this.flagFasciaPrimaData = true;
                            this.fasciaPrimaData = slot;
                            console.log("slot prima data: " + JSON.stringify(slot));
                        }
                        for (var slot of res.elencoFasce) {
                            var YYYY = slot.dataAppuntamento.substring(0, 4);
                            var MM = slot.dataAppuntamento.substring(4, 6);
                            var GG = slot.dataAppuntamento.substring(6);
                            slot.dataAppuntamento = GG + "/" + MM + "/" + YYYY;
                            var HH = slot.fasciaDaApp.substring(0, 2);
                            var MIN = slot.fasciaDaApp.substring(2);
                            slot.fasciaDaApp = HH + ":" + MIN;
                            HH = slot.fasciaAApp.substring(0, 2);
                            MIN = slot.fasciaAApp.substring(2);
                            slot.fasciaAApp = HH + ":" + MIN;
                            console.log("slot : " + JSON.stringify(slot));
                            this.elencoSlot.push(slot);
                            if (flagFirst) {
                                flagFirst = false;
                                this.optionsDate.push({ label: "", value: "" });
                            }

                            if (optionDateCheck.indexOf(slot.dataAppuntamento) < 0) {
                                this.optionsDate.push({ label: slot.dataAppuntamento, value: slot.dataAppuntamento });
                                optionDateCheck.push(slot.dataAppuntamento);
                            }
                        }
                        console.log("OptionDate : " + JSON.stringify(this.optionsDate));
                    } catch (e) {
                        console.log(e.message);
                    }
                } else {
                    if (res.DescrizioneErrore) {
                        this.showToast(res.DescrizioneErrore, "", "error");
                    } else {
                        this.showToast("Si è verificato un errore", "", "error");
                    }
                }
                this.showSpinner = false;
            })
            .catch((error) => {
                console.error("Errore: ", error);
                this.showSpinner = false;
            });
    }

    confermaAppuntamento(event) {
        try {
            var flagPrimaData = event.currentTarget.id.indexOf("primaData") >= 0 ? true : false;
            this.showSpinner = true;
            var fasciaSelezionata = {};
            if (flagPrimaData) {
                fasciaSelezionata = this.fasciaPrimaData;
                fasciaSelezionata.dataAppuntamento = this.fasciaPrimaData.dataAppuntamento.split("/")[2] + this.fasciaPrimaData.dataAppuntamento.split("/")[1] + this.fasciaPrimaData.dataAppuntamento.split("/")[0];
                fasciaSelezionata.fasciaAApp = this.fasciaPrimaData.fasciaAApp.replace(":", "");
                fasciaSelezionata.fasciaDaApp = this.fasciaPrimaData.fasciaDaApp.replace(":", "");
            } else {
                for (var fascia of this.elencoSlot) {
                    if (fascia.dataAppuntamento == this.valueDate) {
                        console.log("Data App : " + this.valueDate);
                        console.log("Orario App : " + this.valueFascia);
                        var fasciaOra1 = this.valueFascia.split(" - ")[0];
                        var fasciaOra2 = this.valueFascia.split(" - ")[1];
                        if (fascia.fasciaAApp == fasciaOra2 && fascia.fasciaDaApp == fasciaOra1) {
                            fasciaSelezionata = fascia;
                            fasciaSelezionata.dataAppuntamento = fascia.dataAppuntamento.split("/")[2] + fascia.dataAppuntamento.split("/")[1] + fascia.dataAppuntamento.split("/")[0];
                            fasciaSelezionata.fasciaAApp = fascia.fasciaAApp.replace(":", "");
                            fasciaSelezionata.fasciaDaApp = fascia.fasciaDaApp.replace(":", "");
                            fasciaSelezionata.dataAppuntamentoPrima = this.appDaModificare.data.split("/")[2] + this.appDaModificare.data.split("/")[1] + this.appDaModificare.data.split("/")[0];
                            fasciaSelezionata.fasciaAAppPrima = this.appDaModificare.fasciaA.replace(":", "");
                            fasciaSelezionata.fasciaDaAppPrima = this.appDaModificare.fasciaDa.replace(":", "");
                            console.log("FASCIA SELEZIONATA : " + JSON.stringify(fasciaSelezionata));
                            break;
                        }
                    }
                }
            }

            if (fasciaSelezionata.idFascia != undefined || fasciaSelezionata.idApp != undefined) {
                var fascia = fasciaSelezionata;
                salvaAppuntamentoConfermaMotore({ caso: this.case, fascia: fascia, idapp: this.fasciaPrimaData.idApp, dataPrimaData: fascia.dataAppuntamentoPrima, aPrimaData: fascia.fasciaAAppPrima, daPrimaData: fascia.fasciaDaAppPrima, concordato: 1 })
                    .then((res) => {
                        console.log("Response Conf App : " + JSON.stringify(res));
                        if (res == "OK") {
                            confermaAppuntamento({ caso: this.case, fascia: fascia, idapp: this.fasciaPrimaData.idApp, dataPrimaData: fascia.dataAppuntamentoPrima, aPrimaData: fascia.fasciaAAppPrima, daPrimaData: fascia.fasciaDaAppPrima, concordato: 1 })
                                .then((res) => {
                                    console.log("Response Conf App : " + JSON.stringify(res));
                                    if (res.CodiceErrore == "000000") {
                                        this.showToast("Appuntamento modificato con successo.", "", "success");
                                        this.getAppuntamentiRL();
                                        this.showModalSlot = false;
                                    } else {
                                        this.showToast(res.DescrizioneErrore, "", "error");
                                    }
                                    this.showSpinner = false;
                                })
                                .catch((error) => {
                                    this.showSpinner = false;
                                    this.showToast("Si è verificato un problema", "", "error");
                                    console.error("Errore: ", error.message);
                                });
                        } else {
                            this.showToast("Si è verificato un problema", "", "error");
                            this.showSpinner = false;
                        }
                    })
                    .catch((error) => {
                        this.showSpinner = false;
                        this.showToast("Si è verificato un problema", "", "error");
                        console.error("Errore: ", error.message);
                    });
            } else {
                this.showSpinner = false;
                this.showToast("Selezionare una fascia oraria", "", "error");
            }
        } catch (e) {
            console.error(e.message);
        }
    }

    @wire(getPicklistValues, {
        recordTypeId: "012000000000000AAA",
        fieldApiName: PICKLIST_CAUSALE
    })
    getPicklistValuesForField({ data, error }) {
        if (error) {
            console.error(error);
        } else if (data) {
            this.picklistCausali = [...data.values];
        }
    }

    openModalAnnullamento(event) {
        this.showModalAnn = true;
        this.idApp = this.appDaModificare.AQP_Id_Appuntamento__c;
    }

    closeModalAnn(event) {
        this.showModalAnn = false;
    }

    changeCausale(event) {
        var picklistCausali = this.template.querySelector(`[data-id="id-causale"]`);
        picklistCausali.setCustomValidity("");
        picklistCausali.reportValidity();
    }

    annullaAppuntamento(event) {
        var picklistCausali = this.template.querySelector(`[data-id="id-causale"]`);
        var picklistCausaliVal = picklistCausali.value;
        console.log("CAUSALE : " + picklistCausaliVal);
        if (picklistCausaliVal == null || picklistCausaliVal == "" || picklistCausaliVal == undefined) {
            picklistCausali.setCustomValidity("Causale Obbligatoria");
            picklistCausali.reportValidity();
            return;
        } else {
            picklistCausali.setCustomValidity("");
            picklistCausali.reportValidity();
        }
        this.showSpinner = true;
        console.log("APP DA ANNULLARE : " + this.idApp);
        annullaAppuntamento({ caso: this.case, idApp: this.idApp, causale: picklistCausaliVal })
            .then((res) => {
                console.log("Response Ann App : " + JSON.stringify(res));
                if (res.esito == "OK") {
                    this.showToast("Appuntamento annullato con successo.", "", "success");
                    this.idApp = "";
                    this.showModalAnn = false;
                    this.sendMessage();
                } else {
                    this.showToast(res.descrizione, "", "error");
                }
                this.showSpinner = false;
            })
            .catch((error) => {
                console.error("Errore: ", error.message);
                this.showSpinner = false;
            });
    }

    sendMessage() {
        console.log("Start Poll Chiudi Case");
        console.log("Context: ", this.context);
        let message = {
            pollStatus: "Start",
            recordId: this.recordId,
            timestamp: Date.now()
        };
        console.log("Messaggio Creato: ", JSON.stringify(message));
        publish(this.context, customPollChannel, message);
        console.log("Start Poll Pubblicato");
    }

    closeModalAnn(event) {
        this.showModalAnn = false;
    }

    changeDataPicklist(event) {
        try {
            this.valueDate = event.detail.value;
            this.optionsFasce = [];
            this.disableFasce = true;
            for (var slot of this.elencoSlot) {
                if (this.valueDate == slot.dataAppuntamento) {
                    var orario = slot.fasciaDaApp + " - " + slot.fasciaAApp;
                    this.optionsFasce.push({ label: orario, value: orario });
                    this.disableFasce = false;
                }
            }
        } catch (e) {
            console.log("Error Change : " + e.message);
        }
    }

    changeOrarioPicklist(event) {
        this.valueFascia = event.detail.value;
    }

    closeModal(event) {
        this.showModalSlot = false;
    }

    handleRowPerPage(event) {
        this.rowPerPageRender = event.detail.value;
        this.numberOfRows = Number(event.detail.value);
        this.page = 1;
        if (this.numeroRecord !== undefined && this.numeroRecord !== 0) {
            let totalPagesCounter = Math.ceil(Number(this.numeroRecord) / Number(this.numberOfRows));
            if (totalPagesCounter === 0) {
                totalPagesCounter = 1;
            }
            this.totalPages = totalPagesCounter;
            if (this.page === 1) {
                this.disablePrevious = true;
            }
            if (this.page === this.totalPages) {
                this.disableNext = true;
            } else {
                this.disableNext = false;
            }
            var i = (this.page - 1) * this.numberOfRows;
            var maxIndexData = this.page * this.numberOfRows;
            maxIndexData = maxIndexData > this.appuntamenti.length ? this.appuntamenti.length : maxIndexData;
            this.pageData = [];
            for (i; i < maxIndexData; i++) {
                this.pageData.push(this.appuntamenti[i]);
            }
        }
    }

    handleNext() {
        if (this.page !== this.totalPages) {
            this.isLoaded = false;
            this.page++;
            if (this.page === this.totalPages) {
                this.disableNext = true;
            }
            this.disablePrevious = false;
            //TODOResetta dati
            var i = (this.page - 1) * this.numberOfRows;
            var maxIndexData = this.page * this.numberOfRows;
            maxIndexData = maxIndexData > this.appuntamenti.length ? this.appuntamenti.length : maxIndexData;
            this.pageData = [];
            for (i; i < maxIndexData; i++) {
                this.pageData.push(this.appuntamenti[i]);
            }
        }
    }

    handlePrevious() {
        if (this.page !== 1) {
            this.isLoaded = false;
            this.page--;
            if (this.page === 1) {
                this.disablePrevious = true;
            }
            this.disableNext = false;
            //TODOResetta dati
            var i = (this.page - 1) * this.numberOfRows;
            var maxIndexData = this.page * this.numberOfRows;
            maxIndexData = maxIndexData > this.appuntamenti.length ? this.appuntamenti.length : maxIndexData;
            this.pageData = [];
            for (i; i < maxIndexData; i++) {
                this.pageData.push(this.appuntamenti[i]);
            }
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

    showData(x) {
        JSON.parse(JSON.stringify(x));
    }
    addZeroDate(x) {
        x = parseInt(x);
        return x < 10 ? "0" + x : "" + x;
    }

    formatDate(date) {
        return [this.addZeroDate(date.getDate()), this.addZeroDate(date.getMonth() + 1), date.getFullYear()].join("/");
    }
}