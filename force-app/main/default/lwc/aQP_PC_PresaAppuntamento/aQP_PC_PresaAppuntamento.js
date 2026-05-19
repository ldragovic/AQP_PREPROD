import { LightningElement, api, track } from "lwc";
import getAppuntamenti from "@salesforce/apex/AQP_PC_ProcessiController.getAppuntamenti";
import getSlotAppuntamento from "@salesforce/apexContinuation/aQP_GestioneAppUtilityController.getSlotAppuntamento";
import getCalendarioDate from "@salesforce/apexContinuation/aQP_GestioneAppUtilityController.getCalendarioDate";
import salvaAppuntamento from "@salesforce/apex/AQP_PC_UlterioriDettagli_Utility.salvaAppuntamento";
import LABEL_AQP_PC_AFCONS_LOADING from "@salesforce/label/c.AQP_PC_AFCons_Loading";
import LABEL_AQP_PC_SCHEDULE_AN_APPOINTMENT from "@salesforce/label/c.AQP_PC_Schedule_an_appointment";
import LABEL_AQP_PC_PRESA_APPUNTAMENTO_RESERVED_APPOINTMENT from "@salesforce/label/c.AQP_PC_PresaAppuntamento_Reserved_Appointment";
import LABEL_AQP_PC_PRESA_APPUNTAMENTO_SELECTED_APPOINTMENT from "@salesforce/label/c.AQP_PC_PresaAppuntamento_Selected_Appointment";
import LABEL_AQP_PC_PRESA_APPUNTAMENTO_DATE from "@salesforce/label/c.AQP_PC_PresaAppuntamento_Date";
import LABEL_AQP_PC_PRESA_APPUNTAMENTO_TIME_SLOT from "@salesforce/label/c.AQP_PC_PresaAppuntamento_Time_Slot";
import LABEL_AQP_PC_PRESA_APPUNTAMENTO_RESERVED_INFO from "@salesforce/label/c.AQP_PC_PresaAppuntamento_Reserved_Info";
import LABEL_AQP_PC_PRESA_APPUNTAMENTO_NEXT_INFO from "@salesforce/label/c.AQP_PC_PresaAppuntamento_Next_Info";
import LABEL_AQP_PC_PRESA_APPUNTAMENTO_SELECT_DIFFERENT_SLOT from "@salesforce/label/c.AQP_PC_PresaAppuntamento_Select_Different_Slot";
import LABEL_AQP_PC_PRESA_APPUNTAMENTO_SELECT_DATE from "@salesforce/label/c.AQP_PC_PresaAppuntamento_Select_Date";
import LABEL_AQP_PC_PRESA_APPUNTAMENTO_SELECT_DATE_PLACEHOLDER from "@salesforce/label/c.AQP_PC_PresaAppuntamento_Select_Date_Placeholder";
import LABEL_AQP_PC_PRESA_APPUNTAMENTO_NO_APPOINTMENT_WITHIN_7_DAYS from "@salesforce/label/c.AQP_PC_PresaAppuntamento_No_Appointment_Within_7_Days";
import LABEL_AQP_PC_PRESA_APPUNTAMENTO_OPERATOR_CONTACT_MESSAGE from "@salesforce/label/c.AQP_PC_PresaAppuntamento_Operator_Contact_Message";
import LABEL_AQP_PC_PRESA_APPUNTAMENTO_ERROR_MESSAGE from "@salesforce/label/c.AQP_PC_PresaAppuntamento_Error_Appointment";
import LABEL_AQP_PC_PRESA_APPUNTAMENTO_THANK_YOU from "@salesforce/label/c.AQP_PC_PresaAppuntamento_Thank_You";
import LABEL_AQP_PC_GENERIC_ERROR from "@salesforce/label/c.AQP_PC_Generic_Error";
import { showLwrToast as showCentralizedToast } from "c/aQP_lwrToastService";

export default class AQP_PC_PresaAppuntamento extends LightningElement {
    labels = {
        afConsLoading: LABEL_AQP_PC_AFCONS_LOADING,
        title: LABEL_AQP_PC_SCHEDULE_AN_APPOINTMENT,
        reservedAppointment: LABEL_AQP_PC_PRESA_APPUNTAMENTO_RESERVED_APPOINTMENT,
        selectedAppointment: LABEL_AQP_PC_PRESA_APPUNTAMENTO_SELECTED_APPOINTMENT,
        date: LABEL_AQP_PC_PRESA_APPUNTAMENTO_DATE,
        timeSlot: LABEL_AQP_PC_PRESA_APPUNTAMENTO_TIME_SLOT,
        reservedInfo: LABEL_AQP_PC_PRESA_APPUNTAMENTO_RESERVED_INFO,
        nextInfo: LABEL_AQP_PC_PRESA_APPUNTAMENTO_NEXT_INFO,
        selectDifferentSlot: LABEL_AQP_PC_PRESA_APPUNTAMENTO_SELECT_DIFFERENT_SLOT,
        selectDate: LABEL_AQP_PC_PRESA_APPUNTAMENTO_SELECT_DATE,
        selectDatePlaceholder: LABEL_AQP_PC_PRESA_APPUNTAMENTO_SELECT_DATE_PLACEHOLDER,
        noAppointmentWithin7Days: LABEL_AQP_PC_PRESA_APPUNTAMENTO_NO_APPOINTMENT_WITHIN_7_DAYS,
        operatorContactMessage: LABEL_AQP_PC_PRESA_APPUNTAMENTO_OPERATOR_CONTACT_MESSAGE,
        thankYou: LABEL_AQP_PC_PRESA_APPUNTAMENTO_THANK_YOU,
        genericError: LABEL_AQP_PC_GENERIC_ERROR,
        errorAppointment: LABEL_AQP_PC_PRESA_APPUNTAMENTO_ERROR_MESSAGE
    };

    @api caseId;
    // Data Richiesta: 20260427 - 20260427_richieste_utente_chat_27042026.md - Item 1
    @api hideErrorAppointmentMessage = false;
    @api fasceOrarie = [];
    @track selectedDate;
    @track selectedFascia;
    @track dateOptions = [];
    @track timeSlots = [];
    isLoading = false;
    caseObj = {};
    appuntamenti = [];
    limiteDataConcordata;

    selectedSlot;
    selectedSlotFascia;
    firstTime = true;
    flagNonConcordato = false;

    async withLoading(fn) {
        this.isLoading = true;
        try {
            return await fn();
        } catch (error) {
            console.error("withLoading error:", error);
            return undefined;
        } finally {
            this.isLoading = false;
        }
    }

    async connectedCallback() {
        await this.withLoading(async () => {
            if (this.firstTime) {
                await this.getAppuntamenti();
                this.initDates();
                this.firstTime = false;
            }
        });
    }

    async getAppuntamenti() {
        const result = await getAppuntamenti({ caseId: this.caseId });
        this.limiteDataConcordata = result.limiteDataConcordata;
        this.caseObj = result.ticket;
        this.appuntamenti = result.appuntamenti;
        for (var app of result.appuntamenti) {
            if (app.AQP_Riservato__c && app.AQP_Stato__c != "ANNULLATO" && app.AQP_Stato__c != "ATTIVITA CONCLUSA") {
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
                this.selectedSlot = slot;
                break;
            }
        }
        if (this.selectedSlot == undefined) {
            await this.callGetAppuntamento();
        } else {
            await this.callCalendarioDate();
        }
        this.flagNonConcordato = this.isSecondDateGreater(this.limiteDataConcordata, this.selectedSlot.dataAppuntamento);
    }
    isError = false;
    isSecondDateGreater(firstDateStr, secondDateStr) {
        const firstDate = new Date(firstDateStr);
        const [day, month, year] = secondDateStr.split("/").map(Number);
        const secondDate = new Date(year, month - 1, day);
        return secondDate > firstDate;
    }

    async callGetAppuntamento() {
        const res = await getSlotAppuntamento({ caso: this.caseObj, dataUtile: undefined });
        if (res.result.code == "000000") {
            try {
                if (res.fasciaPrimaData) {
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
                    this.selectedSlot = slot;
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
                    this.fasceOrarie.push(slot);
                }
            } catch (e) {
                console.log(e.message);
            }
        } else {
            if (res != null && res.result != null && res.result.message != null && res.result.message != "") {
                this.showLwrToast(res.result.message, "", "error");
            } else {
                this.showLwrToast(this.labels.genericError, "", "error");
            }
            this.isError = true;
            this.flagNonConcordato = true;
        }
    }

    async callCalendarioDate() {
        const res = await getCalendarioDate({ caso: this.caseObj, dataUtile: undefined });
        if (res.CodiceErrore == "000000") {
            try {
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
                    this.fasceOrarie.push(slot);
                }
            } catch (e) {
                console.log(e.message);
            }
        } else {
            if (res != null && res.result != null && res.result.message != null && res.result.message != "") {
                this.showLwrToast(res.result.message, "", "error");
            } else {
                this.showLwrToast(this.labels.genericError, "", "error");
            }
            this.isError = true;
            this.flagNonConcordato = true;
        }
    }

    initDates() {
        const uniqueDates = [...new Set(this.fasceOrarie.map((f) => f.dataAppuntamento))];
        this.dateOptions = uniqueDates.map((d) => ({ label: d, value: d }));
    }

    handleDateChange(event) {
        this.selectedDate = event.detail.value;

        this.timeSlots = this.fasceOrarie
            .filter((f) => f.dataAppuntamento === this.selectedDate)
            .map((f) => ({
                ...f,
                cssClass: `slot-item ${f.idFascia === this.selectedFascia ? "selected" : ""}`
            }));
    }

    @api
    getData() {
        this.isLoading = true;
        var obj = {};
        if (this.selectedSlotFascia != undefined) {
            obj.slot = this.selectedSlotFascia;
        } else {
            obj.slot = this.selectedSlot;
        }
        obj.flagNonConcordato = this.flagNonConcordato;
        setTimeout(() => {
            this.isLoading = false;
        }, 1000);
        return obj;
    }

    @api
    async saveData() {
        this.isLoading = true;

        var fasciaSelezionata = {};
        if (this.selectedSlotFascia == undefined) {
            fasciaSelezionata = JSON.parse(JSON.stringify(this.selectedSlot));
            fasciaSelezionata.dataAppuntamento = this.selectedSlot.dataAppuntamento.split("/")[2] + this.selectedSlot.dataAppuntamento.split("/")[1] + this.selectedSlot.dataAppuntamento.split("/")[0];
            fasciaSelezionata.fasciaAApp = this.selectedSlot.fasciaAApp.replace(":", "");
            fasciaSelezionata.fasciaDaApp = this.selectedSlot.fasciaDaApp.replace(":", "");
            fasciaSelezionata.dataAppuntamentoPrima = this.selectedSlot.dataAppuntamento.split("/")[2] + this.selectedSlot.dataAppuntamento.split("/")[1] + this.selectedSlot.dataAppuntamento.split("/")[0];
            fasciaSelezionata.fasciaAAppPrima = this.selectedSlot.fasciaAApp.replace(":", "");
            fasciaSelezionata.fasciaDaAppPrima = this.selectedSlot.fasciaDaApp.replace(":", "");
        } else {
            fasciaSelezionata = JSON.parse(JSON.stringify(this.selectedSlotFascia));
            fasciaSelezionata.dataAppuntamento = this.selectedSlotFascia.dataAppuntamento.split("/")[2] + this.selectedSlotFascia.dataAppuntamento.split("/")[1] + this.selectedSlotFascia.dataAppuntamento.split("/")[0];
            fasciaSelezionata.fasciaAApp = this.selectedSlotFascia.fasciaAApp.replace(":", "");
            fasciaSelezionata.fasciaDaApp = this.selectedSlotFascia.fasciaDaApp.replace(":", "");
            fasciaSelezionata.dataAppuntamentoPrima = this.selectedSlot.dataAppuntamento.split("/")[2] + this.selectedSlot.dataAppuntamento.split("/")[1] + this.selectedSlot.dataAppuntamento.split("/")[0];
            fasciaSelezionata.fasciaAAppPrima = this.selectedSlot.fasciaAApp.replace(":", "");
            fasciaSelezionata.fasciaDaAppPrima = this.selectedSlot.fasciaDaApp.replace(":", "");
        }
        const result = await salvaAppuntamento({ caso: this.caseObj, fascia: fasciaSelezionata, idApp: fasciaSelezionata.idApp, dataPrimaData: fasciaSelezionata.dataAppuntamentoPrima, daPrimaData: fasciaSelezionata.fasciaDaAppPrima, aPrimaData: fasciaSelezionata.fasciaAAppPrima });
        this.isLoading = false;
        return result;
    }

    handleSlotSelect(event) {
        const idFascia = event.currentTarget.dataset.id;
        if (this.selectedSlotFascia == undefined || this.selectedFascia != idFascia) {
            this.selectedFascia = idFascia;
            this.selectedSlotFascia = this.fasceOrarie.find((f) => f.idFascia === idFascia);

            this.timeSlots = this.timeSlots.map((f) => ({
                ...f,
                cssClass: `slot-item ${f.idFascia === this.selectedFascia ? "selected" : ""}`
            }));
        } else {
            this.selectedFascia = undefined;
            this.selectedSlotFascia = undefined;

            this.timeSlots = this.timeSlots.map((f) => ({
                ...f,
                cssClass: `slot-item ${f.idFascia === this.selectedFascia ? "selected" : ""}`
            }));
        }
    }

    addZeroDate(x) {
        x = parseInt(x);
        return x < 10 ? "0" + x : "" + x;
    }
    showLwrToast() {
        showCentralizedToast(this, ...arguments);
        return;
    }
}