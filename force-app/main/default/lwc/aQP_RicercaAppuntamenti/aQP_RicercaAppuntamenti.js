import { LightningElement, api, track, wire } from "lwc";
import getAppuntamenti from "@salesforce/apex/aQP_GestioneAppUtilityController.getAppuntamenti";
import salvaAppuntamento from "@salesforce/apex/aQP_GestioneAppUtilityController.salvaAppuntamento";
import chiudiCase from "@salesforce/apex/aQP_GestioneAppUtilityController.chiudiCase";
import getCoordinateGPS from "@salesforce/apexContinuation/AQP_SITRestIntegrationWS.GetGPSCoordinate";
import getSlotAppuntamento from "@salesforce/apexContinuation/aQP_GestioneAppUtilityController.getSlotAppuntamento";
import getCalendarioDate from "@salesforce/apexContinuation/aQP_GestioneAppUtilityController.getCalendarioDate";
import confermaAppuntamentoMotore from "@salesforce/apex/aQP_GestioneAppUtilityController.confermaAppuntamentoMotore";
import annullaAppuntamentoSync from "@salesforce/apexContinuation/aQP_GestioneAppUtilityController.annullaAppuntamentoSync";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { getPicklistValues } from "lightning/uiObjectInfoApi";
import PICKLIST_CAUSALE from "@salesforce/schema/AQP_Appuntamento__c.AQP_Causale__c";
import giorniIA24 from "@salesforce/label/c.AQP_Giorni_IA24";
import { OmniscriptBaseMixin } from "vlocity_cmt/omniscriptBaseMixin";
import { publish, subscribe, unsubscribe, createMessageContext } from "lightning/messageService";
import customPollChannel from "@salesforce/messageChannel/AQP_CustomPoll__c";

export default class AQP_AppuntamentoRL extends LightningElement {
    context = createMessageContext();
    /*_recordId;
    @api set recordId(value) {
        this._recordId = value;
    }
    get recordId() {
        return this._recordId;
    }*/
    @api recordId;

    appuntamenti = [];
    flagShowTable = true;
    flagModificaApp = false;
    case = {};
    showPrimaData = false;
    showSpinner = true;
    showGeoCall = true;
    messageValidation = "";
    indirizzoSP = {};
    flagFasciaPrimaDataInit = false;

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
    showConcordato = true;
    showIndicatore = true;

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

    valueConcordato = "";
    get optionsConcordato() {
        return [
            { label: "Concordato", value: "1" },
            { label: "Non Concordato", value: "0" }
        ];
    }

    connectedCallback() {
        this.getAppuntamentiRL();
    }

    getAppuntamentiRL() {
        try {
            this.appuntamenti = [];
            this.flagModificaApp = false;
            console.log(this.recordId);
            getAppuntamenti({ caseId: this.recordId })
                .then((res) => {
                    console.log("App : " + JSON.stringify(res));
                    if (res.errorSIT) {
                        this.showToast("Si è verificato un errore durante il recupero delle coordinate sul SIT.", "", "error");
                        return;
                    }
                    for (var app of res.appuntamenti) {
                        if (app.AQP_Riservato__c && app.AQP_Stato__c != "ANNULLATO" && app.AQP_Stato__c != "ATTIVITA CONCLUSA") {
                            this.showPrimaData = true;
                            this.flagFasciaPrimaDataInit = true;
                            var slot = app;
                            var dateA = app.AQP_Data_A__c;
                            var dateDa = app.AQP_Data_Da__c;
                            dateDa = new Date(dateDa);
                            dateA = new Date(dateA);
                            var YYYY = dateDa.getFullYear();
                            var MM = this.addZeroDate(dateDa.getMonth() + 1);
                            var GG = this.addZeroDate(dateDa.getDate());
                            slot.dataAppuntamento = GG + "/" + MM + "/" + YYYY;
                            var HH = dateDa.getHours();
                            var MIN = dateDa.getMinutes();
                            slot.fasciaDaApp = this.addZeroDate(HH) + ":" + this.addZeroDate(MIN);
                            HH = dateA.getHours();
                            MIN = dateA.getMinutes();
                            slot.fasciaAApp = this.addZeroDate(HH) + ":" + this.addZeroDate(MIN);
                            slot.idApp = app.AQP_Id_Appuntamento__c;
                            this.fasciaPrimaData = slot;
                            break;
                        }
                    }
                    if (this.fasciaPrimaData.idApp == undefined) {
                        this.showPrimaData = false;
                        this.flagFasciaPrimaDataInit = false;
                    }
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
                    if (!res.allowGeoCall) {
                        this.showGeoCall = false;
                        this.showSpinner = false;
                        this.messageValidation = "Questo processo non è configurato per la gestione degli appuntamenti.";
                        return;
                    } else if (res.allowGeoCall && !res.existVerbale) {
                        this.showGeoCall = false;
                        this.showSpinner = false;
                        this.messageValidation = "Non è possibile creare l'appuntamento per mancanza di informazioni.";
                        return;
                    }
                    if (res.indirizzoServicePoint != undefined) {
                        this.indirizzoSP = res.indirizzoServicePoint;
                        this.callGPSIndirizzi();
                    }
                    this.case = res.ticket;
                    /*if (this.case.AQP_Appuntamento_Concordato__c == undefined || ) {
                        this.showConcordato = false;
                    } else {
                        this.showConcordato = true;
                        this.valueConcordato = this.case.AQP_Appuntamento_Concordato__c;
                    }*/
                    if (res.esitoRipianificazione == "2" || res.esitoRipianificazione == "3") {
                        this.showConcordato = true;
                        this.valueConcordato = this.case.AQP_Appuntamento_Concordato__c;
                    } else {
                        this.showConcordato = false;
                    }
                    this.showSpinner = false;
                })
                .catch((error) => {
                    console.error("Errore: ", error.message);
                    this.showSpinner = false;
                });
        } catch (e) {
            console.error("Errore: ", error.message);
        }
    }

    callGPSIndirizzi(event) {
        getCoordinateGPS({
            citta: this.indirizzoSP.vlocity_cmt__City__c,
            indirizzo: this.indirizzoSP.vlocity_cmt__StreetAddress__c,
            provincia: this.indirizzoSP.vlocity_cmt__City__c
        })
            .then((res) => {
                console.log("GPS INDIRIZZI : " + res);
                var latLong = JSON.parse(res);
                latLong = latLong.Candidates[0];
                var Lat = latLong.Latitudine;
                var Long = latLong.Longitudine;
                console.log("LAT : " + Lat + " - LONG : " + Long);
                this.case.AQP_Service_Point__r.AQP_Latitiudine__c = Lat;
                this.case.AQP_Service_Point__r.AQP_Longitudine__c = Long;
                console.log("Case After GPS : " + JSON.stringify(this.case));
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

    chiusuraCase(event) {
        this.showSpinner = true;
        chiudiCase({ caso: this.case })
            .then((res) => {
                this.sendMessage();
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

    callGetSlotApp(event, nc) {
        this.showSpinner = true;
        var dataOraUtile = this.template.querySelector(`[data-id="dataTimeCliente"]`).value;
        console.log(dataOraUtile);
        var dataOraUT;
        if (dataOraUtile != undefined && dataOraUtile != "") {
            dataOraUT = new Date(dataOraUtile);
        }
        console.log(dataOraUT);
        getSlotAppuntamento({ caso: this.case, dataUtile: dataOraUT })
            .then((res) => {
                console.log("Slots : " + JSON.stringify(res));
                if (res.result.code == "000000") {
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
                                this.optionsDate.push({
                                    label: slot.dataAppuntamento,
                                    value: slot.dataAppuntamento
                                });
                                optionDateCheck.push(slot.dataAppuntamento);
                            }
                        }
                        console.log("OptionDate : " + JSON.stringify(this.optionsDate));
                    } catch (e) {
                        console.log(e.message);
                    }
                } else {
                    if (res != null && res.result != null && res.result.message != null && res.result.message != "") {
                        this.showToast(res.result.message, "", "error");
                    } else {
                        this.showToast("Si è verificato un errore.", "", "error");
                    }
                    this.getAppuntamentiRL();
                }
                this.showSpinner = false;
            })
            .catch((error) => {
                this.showToast("Si è verificato un errore.", "", "error");
                console.error("Errore: ", error.message);
                this.showSpinner = false;
            });
    }

    changeValueRadio(event) {
        this.valueConcordato = event.detail.value;
        if (this.valueConcordato == "0") {
            this.showIndicatore = false;
        } else {
            this.showIndicatore = true;
        }
    }

    salvaAppuntamento(event) {
        try {
            var flagPrimaData = event.currentTarget.id.indexOf("fascia") < 0 ? true : false;
            this.showSpinner = true;
            var fasciaSelezionata = {};
            var conc = this.valueConcordato;
            /*if (this.case.AQP_Appuntamento_Concordato__c != undefined) {
                conc = this.case.AQP_Appuntamento_Concordato__c;
            }*/
            if (conc == undefined || conc == "") {
                this.showSpinner = false;
                this.showToast("Selezionare se l'appuntamento è concordato o non concordato.", "", "error");
                return;
            }
            if (flagPrimaData) {
                fasciaSelezionata = this.fasciaPrimaData;
                fasciaSelezionata.dataAppuntamento = this.fasciaPrimaData.dataAppuntamento.split("/")[2] + this.fasciaPrimaData.dataAppuntamento.split("/")[1] + this.fasciaPrimaData.dataAppuntamento.split("/")[0];
                fasciaSelezionata.fasciaAApp = this.fasciaPrimaData.fasciaAApp.replace(":", "");
                fasciaSelezionata.fasciaDaApp = this.fasciaPrimaData.fasciaDaApp.replace(":", "");
                fasciaSelezionata.dataAppuntamentoPrima = this.fasciaPrimaData.dataAppuntamento;
                fasciaSelezionata.fasciaAAppPrima = this.fasciaPrimaData.fasciaAApp;
                fasciaSelezionata.fasciaDaAppPrima = this.fasciaPrimaData.fasciaDaApp;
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
                            fasciaSelezionata.dataAppuntamentoPrima = this.fasciaPrimaData.dataAppuntamento.split("/")[2] + this.fasciaPrimaData.dataAppuntamento.split("/")[1] + this.fasciaPrimaData.dataAppuntamento.split("/")[0];
                            fasciaSelezionata.fasciaAAppPrima = this.fasciaPrimaData.fasciaAApp.replace(":", "");
                            fasciaSelezionata.fasciaDaAppPrima = this.fasciaPrimaData.fasciaDaApp.replace(":", "");
                            console.log("FASCIA SELEZIONATA : " + JSON.stringify(fasciaSelezionata));
                            break;
                        }
                    }
                }
            }

            if (fasciaSelezionata.idFascia != undefined || fasciaSelezionata.idApp != undefined) {
                var fascia = fasciaSelezionata;
                confermaAppuntamentoMotore({ caso: this.case, fascia: fascia, idapp: this.fasciaPrimaData.idApp, dataPrimaData: fascia.dataAppuntamentoPrima, aPrimaData: fascia.fasciaAAppPrima, daPrimaData: fascia.fasciaDaAppPrima, concordato: conc })
                    .then((res) => {
                        console.log("Response Conf App : " + JSON.stringify(res));
                        if (res == "OK") {
                            this.showToast("Conferma appuntamento in corso", "", "success");
                            this.showModalSlot = false;
                        } else {
                            this.showToast("Si è verificato un problema", "", "error");
                            this.showSpinner = false;
                            this.showModalSlot = false;
                        }
                        this.sendMessage();
                    })
                    .catch((error) => {
                        this.showSpinner = false;
                        console.error("Errore: ", error.message);
                        this.showModalSlot = false;
                    });
            } else {
                this.showSpinner = false;
                this.showToast("Selezionare una fascia oraria", "", "error");
            }
        } catch (e) {
            console.error(e.message);
        }
    }

    callGetCalendarioDate(event, nc) {
        this.showSpinner = true;
        var dataOraUtile = this.template.querySelector(`[data-id="dataTimeCliente"]`).value;
        console.log(dataOraUtile);
        var dataOraUT;
        if (dataOraUtile != undefined && dataOraUtile != "") {
            dataOraUT = new Date(dataOraUtile);
        }
        getCalendarioDate({ caso: this.case, dataUtile: dataOraUT })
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
                            console.log("FASCIA SELEZIONATA : " + JSON.stringify(fasciaSelezionata));
                            break;
                        }
                    }
                }
            }

            if (fasciaSelezionata.idFascia != undefined || fasciaSelezionata.idApp != undefined) {
                var fascia = fasciaSelezionata;
                confermaAppuntamento({
                    caso: this.case,
                    fascia: fascia,
                    isModifica: this.flagModificaApp,
                    isPrimaData: flagPrimaData
                })
                    .then((res) => {
                        console.log("Response Conf App : " + JSON.stringify(res));
                        if (res.result.code == "000000") {
                            this.showToast("Appuntamento creato con successo.", "", "success");
                            this.getAppuntamentiRL();
                            this.showModalSlot = false;
                        } else {
                            this.showToast(res.result.message, "", "error");
                        }
                        this.showSpinner = false;
                    })
                    .catch((error) => {
                        this.showSpinner = false;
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
        this.idApp = this.fasciaPrimaData.idApp;
    }

    closeModalAnn(event) {
        this.showModalAnn = false;
    }

    changeCausale(event) {
        var picklistCausali = this.template.querySelector(`[data-id="id-causale"]`);
        picklistCausali.setCustomValidity("");
        picklistCausali.reportValidity();
    }

    annullaAppuntamento(event, skipVal) {
        var picklistCausaliVal = "";
        if (skipVal == undefined) {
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
        }
        this.showSpinner = true;
        console.log("APP DA ANNULLARE : " + this.idApp);
        annullaAppuntamentoSync({
            caso: this.case,
            idApp: this.idApp,
            causale: picklistCausaliVal
        })
            .then((res) => {
                console.log("Response Ann App : " + JSON.stringify(res));
                if (res.esito == "OK") {
                    this.showToast("Appuntamento annullato con successo.", "", "success");
                    this.idApp = "";
                    this.showModalAnn = false;
                    this.fasciaPrimaData = {};
                    this.getAppuntamentiRL();
                } else {
                    if (res.descrizione != "" && res.descrizione != null) {
                        this.showToast(res.descrizione, "", "error");
                    } else {
                        this.showToast("Si è verificato un errore", "", "error");
                    }
                }
                this.showSpinner = false;
            })
            .catch((error) => {
                this.showToast("Si è verificato un errore", "", "error");
                console.error("Errore: ", error.message);
                this.showSpinner = false;
            });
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
        this.idApp = this.fasciaPrimaData.idApp;
        this.connectedCallback();
        //this.annullaAppuntamento(event, true);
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