import { LightningElement, api, track, wire } from "lwc";
import getAppuntamenti from "@salesforce/apex/aQP_GestioneAppUtilityController.getAppuntamenti";
import getSlotAppuntamento from "@salesforce/apexContinuation/aQP_GestioneAppUtilityController.getSlotAppuntamento";
//import confermaAppuntamento from "@salesforce/apexContinuation/aQP_GestioneAppUtilityController.confermaAppuntamento";
//import confermaAppuntamento from "@salesforce/apexContinuation/aQP_GestioneAppUtilityController.confermaAppuntamentoMotore";
import annullaAppuntamento from "@salesforce/apexContinuation/aQP_GestioneAppUtilityController.annullaAppuntamento";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { getPicklistValues } from "lightning/uiObjectInfoApi";
import PICKLIST_CAUSALE from "@salesforce/schema/AQP_Appuntamento__c.AQP_Causale__c";
import giorniIA24 from "@salesforce/label/c.AQP_Giorni_IA24";
import { EnclosingTabId, getTabInfo, openSubtab } from "lightning/platformWorkspaceApi";

export default class AQP_AppuntamentoRL extends LightningElement {
    _recordId;
    @api set recordId(value) {
        this._recordId = value;
    }
    get recordId() {
        return this._recordId;
    }

    @wire(EnclosingTabId) enclosingTabId;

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
        getAppuntamenti({ caseId: this.recordId, flagRL: true })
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
                var result = res.appuntamenti;
                this.case = res.ticket;
                if (result.length > 0) {
                    for (var app of result) {
                        var dateAApp = new Date(app.AQP_Data_A__c);
                        console.log("DATA A : " + dateAApp);
                        var dateDaApp = new Date(app.AQP_Data_Da__c);
                        console.log("DATA DA : " + dateDaApp);
                        app.data = this.addZeroDate(dateAApp.getDate()) + "/" + this.addZeroDate(dateAApp.getMonth() + 1) + "/" + dateAApp.getFullYear();
                        app.fasciaA = this.addZeroDate(dateAApp.getHours()) + ":" + this.addZeroDate(dateAApp.getMinutes());
                        app.fasciaDa = this.addZeroDate(dateDaApp.getHours()) + ":" + this.addZeroDate(dateDaApp.getMinutes());

                        //[START MOD RM 17/05/2024]  @Author:r.mauriello@almaviva.it @Description: BG-001286
                        if (app.AQP_Concordato__c !== undefined && app.AQP_Concordato__c !== null) {
                            if (app.AQP_Concordato__c === "1") {
                                app.concordato = "CONCORDATO";
                            } else {
                                app.concordato = "NON CONCORDATO";
                            }
                        }
                        console.log("CONCORDATO: ", app.concordato);
                        //[END MOD RM 17/05/2024] @Author:r.mauriello@almaviva.it @Description: BG-001286

                        if (!this.flagModificaApp && app.AQP_Stato__c.toUpperCase() == "APERTO") {
                            this.flagModificaApp = true;
                            app.flagAnnullabile = true;
                            this.appDaModificare = app;
                        }
                        if (app.AQP_Stato__c.toUpperCase() == "ANNULLATO") {
                            app.AQP_isAnnullato = true;
                        } else {
                            app.AQP_isAnnullato = false;
                        }
                        app.href = "/" + app.Id;
                        if (app.AQP_isAnnullato == false || app.AQP_Riservato__c == false) {
                            this.appuntamenti.push(app);
                        }
                    }
                    this.numeroRecord = this.appuntamenti.length;
                    this.flagShowTable = this.numeroRecord > 0;
                    //*Gestione Paginazione
                    if (this.numeroRecord !== undefined && this.numeroRecord !== 0) {
                        let totalPagesCounter = Math.ceil(Number(this.numeroRecord) / Number(this.numberOfRows));
                        console.log("Total: ", totalPagesCounter);
                        if (totalPagesCounter === 0) {
                            totalPagesCounter = 1;
                        }
                        console.log("sto in if: ", totalPagesCounter);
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
                        for (i; i < maxIndexData; i++) {
                            this.pageData.push(this.appuntamenti[i]);
                        }
                    }
                } else {
                    this.showToast("Non sono stati trovati appuntamenti.", "", "error");
                    this.flagShowTable = false;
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
                if (res.result.code == "OK") {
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
                    this.showToast(res.result.message, "", "error");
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
                confermaAppuntamento({ caso: this.case, fascia: fascia })
                    .then((res) => {
                        console.log("Response Conf App : " + JSON.stringify(res));
                        if (res.result.code == "OK") {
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
        this.idApp = event.currentTarget.dataset.id;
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
                    this.getAppuntamentiRL();
                } else {
                    this.showToast(res.descrizioneEsito, "", "error");
                }
                this.showSpinner = false;
            })
            .catch((error) => {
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

    openSubTab(event) {
        var id = event.currentTarget.id.split("-")[0];
        if (!this.enclosingTabId) {
            return;
        }
        const tabInfo = getTabInfo(this.enclosingTabId)
            .then((tabInfo) => {
                const primaryTabId = tabInfo.isSubtab ? tabInfo.parentTabId : tabInfo.tabId;
                openSubtab(primaryTabId, { recordId: id, focus: true }).catch(function (error) {
                    console.log(error);
                });
            })
            .catch((error) => {
                console.log(error);
            });
    }
}