/**
 * Created by fabriziocitro on 13/03/25.
 */

import { LightningElement, wire, api, track } from "lwc";
import getUlterioriDettagliDetails from "@salesforce/apex/AQP_LayoutUlterioriDettagliNuovoAllaccio.getUlterioriDettagliDetailsSC";
import updatetUlterioriDettagli from "@salesforce/apex/AQP_LayoutUlterioriDettagliNuovoAllaccio.updatetUlterioriDettagli";
import getAtecoDesc from "@salesforce/apex/AQP_LayoutUlterioriDettagliNuovoAllaccio.getAtecoDesc";
import getComuneCod from "@salesforce/apex/AQP_LayoutUlterioriDettagliNuovoAllaccio.getComuneCod";
import { refreshApex } from "@salesforce/apex";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { CurrentPageReference } from "lightning/navigation";
import { CloseActionScreenEvent } from "lightning/actions";
import { getPicklistValues } from "lightning/uiObjectInfoApi";
import USO_SERVIZIO from "@salesforce/schema/AQP_Ulteriori_Dettagli__c.AQP_Uso_Servizio_Dipendente__c";
import USO_DOM from "@salesforce/schema/AQP_Ulteriori_Dettagli__c.AQP_Dettaglio_Uso_Domestico__c";
import CAUSALE_DIS from "@salesforce/schema/AQP_Ulteriori_Dettagli__c.AQP_Causale_Non_disalimentabilita__c";
import NON_DIS from "@salesforce/schema/AQP_Ulteriori_Dettagli__c.AQP_Non_Disalimentabile__c";
import TIPO_SCARICO from "@salesforce/schema/AQP_Ulteriori_Dettagli__c.AQP_Tipo_di_scarico__c";
import ID_FIELD from "@salesforce/schema/AQP_Ulteriori_Dettagli__c.Id";
import { RefreshEvent } from "lightning/refresh";
import { updateRecord } from "lightning/uiRecordApi";
import { loadStyle } from "lightning/platformResourceLoader";
import toastCss from "@salesforce/resourceUrl/toastCss";
//import modalCommunityStyle from "@salesforce/resourceUrl/modalCommunityStyle";

/* START MOD 13/02/2024 Author:a.musto@almaviva.it BG-000949*/
import getFieldDependencies from "@salesforce/apex/AQP_LayoutUlterioriDettagliNuovoAllaccio.getFieldDependencies";
/* END MOD 13/02/2024 Author:a.musto@almaviva.it BG-000949*/

export default class AQP_SC_LayoutUlterioriDettagliVoltura extends LightningElement {
    @track currentStep = "1";
    @track isDisableServizio = false;
    @track showModal = true;
    steps = [
        { label: "Tipologia", value: "1" },
        { label: "Uso e Codice ATECO", value: "2" },
        { label: "Immobile da servire", value: "3" },
        { label: "Composizione immobile", value: "4" },
        { label: "Fonti idriche alternative", value: "5" },
        /*{ label: "Servizi di Somministrazione forniti da AQP", value: "6" },*/
        { label: "Estremi Dichiarazione", value: "7" },
        { label: "Contratto di Affitto", value: "8" },
        { label: "Dati Catastali", value: "9" },
        /*{ label: "Camera di commercio", value: "10" },*/
        { label: "Autorizzazione conferimento reflui (IMHOFF)", value: "11" },
        { label: "Autorizzazione allo scarico industriale", value: "12" },
        /*{ label: "Estremi per fatturazione elettronica", value: "13" },*/
        { label: "Rilascio Info per Privacy", value: "14" },
        { label: "Domiciliazione bancaria", value: "15" }
    ];

    @api recordId;
    @track ulterioriDettagliRecord = false;
    @track idRecord;
    @track isDisable = false;

    connectedCallback() {
        this.recordId = window.location.href.split("/")[6];
        console.log("RT Innovazione - this.recordId: ", this.recordId);
        this.initCallback();
    }
    showSpinner = false;
    noTipoUso = false;
    showDettaglioDom = false;
    showAteco = false;
    showCausaliDis = false;
    editableDis = true;
    showTipoScarico = false;
    flagletteraAT = false;
    flagletteraAB = false;
    flagScarico = false;
    isDisableNuovoAllaccio = false;
    showNumComp = false;
    showDataFineContratto = false;
    isDisableInnSenzaPrev = false;
    showDocAgg = false;

    idAteco = "";
    section = ["A", "B", "C", "E", "F", "G", "H", "I", "L", "M", "N", "O", "P", "Q", "R"];
    uso_servizioPicklist = [];
    uso_domPicklist = [];
    non_disPicklist = [];
    causale_disPicklist = [];
    tipo_scaricoPicklist = [];

    uso_servizioPicklistTemp = [];
    uso_domPicklistTemp = [];
    non_disPicklistTemp = [];
    causale_disPicklistTemp = [];
    tipo_scaricoPicklistTemp = [];

    listaValoriCausaliCommerciale = [];
    configDisalim = {};

    renderedCallback() {
        loadStyle(this, toastCss).then(() => {});
        /* loadStyle(this, modalCommunityStyle).then(() => {});*/
    }

    /*@wire(getPicklistValues, { recordTypeId: "012000000000000AAA", fieldApiName: USO_SERVIZIO })
    getPicklistValuesForField1({ data, error }) {
        if (error) {
            console.error(error);
        } else if (data) {
            this.uso_servizioPicklistTemp.push({ attributes: null, label: "--None--", validFor: [], value: "" });
            this.uso_servizioPicklistTemp = [...this.uso_servizioPicklistTemp, ...data.values];
        }
    }*/
    @wire(getPicklistValues, { recordTypeId: "012000000000000AAA", fieldApiName: USO_DOM })
    getPicklistValuesForField2({ data, error }) {
        if (error) {
            console.error(error);
        } else if (data) {
            this.uso_domPicklistTemp.push({ label: "--None--", value: "" });
            this.uso_domPicklistTemp = [...this.uso_domPicklistTemp, ...data.values];
        }
    }
    @wire(getPicklistValues, { recordTypeId: "012000000000000AAA", fieldApiName: NON_DIS })
    getPicklistValuesForField3({ data, error }) {
        if (error) {
            console.error(error);
        } else if (data) {
            this.non_disPicklistTemp.push({ label: "--None--", value: "" });
            this.non_disPicklistTemp = [...this.non_disPicklistTemp, ...data.values];
        }
    }
    @wire(getPicklistValues, { recordTypeId: "012000000000000AAA", fieldApiName: CAUSALE_DIS })
    getPicklistValuesForField4({ data, error }) {
        if (error) {
            console.error(error);
        } else if (data) {
            this.causale_disPicklistTemp.push({ label: "--None--", value: "" });
            this.causale_disPicklistTemp = [...this.causale_disPicklistTemp, ...data.values];
        }
    }
    @wire(getPicklistValues, { recordTypeId: "012000000000000AAA", fieldApiName: TIPO_SCARICO })
    getPicklistValuesForField5({ data, error }) {
        if (error) {
            console.error(error);
        } else if (data) {
            this.tipo_scaricoPicklistTemp.push({ label: "--None--", value: "" });
            this.tipo_scaricoPicklistTemp = [...this.tipo_scaricoPicklistTemp, ...data.values];
        }
    }

    handleSectionToggle(event) {
        const openSections = event.detail.openSections;
        var index = this.section.indexOf(openSections);
        if (index >= 0) {
            this.section.splice(index, 1);
        } else {
            this.section.push(openSections);
        }
        console.log(openSections);
    }
    closeModal() {
        this.showModal = false;
    }

    initUsoServizio() {
        var isDom = false;
        for (var us of this.uso_servizioPicklistTemp) {
            if (us.value != "012_DOMESTICO_COND" && us.value != "011_DOMESTICO_NR" && us.value != "010_DOMESTICO") {
                this.uso_servizioPicklist.push({ label: us.label, value: us.value });
            } else {
                isDom = true;
            }
        }

        if (isDom) {
            this.uso_servizioPicklist.push({ label: "Domestico", value: "Domestico" });
        }
        if (this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c == "Domestico") {
            this.showDettaglioDom = true;
        } else {
            this.showDettaglioDom = false;
        }
        /*if (this.ulterioriDettagliRecord.AQP_Uso_Servizio__c == "030_INDUSTRIALE" || this.ulterioriDettagliRecord.AQP_Uso_Servizio__c == "020_COMMERCIALE") {
            this.showAteco = true;
        } else {
            this.showAteco = false;
        }*/
        this.initConfigCausali();
    }

    evaluateUsoServizioState() {
        if (this.ulterioriDettagliRecord.AQP_Case__r.AQP_Sottocategoria__c === 'Servizio') {
            this.isDisableServizio = true;
        } else {
            this.isDisableServizio = false;
        }
    }

    changeTipoScarico(event) {
        this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c = event.detail.value;
        if (this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c == "AT_RFADM") {
            this.showDocAgg = true;
        } else {
            this.showDocAgg = false;
        }
    }

    initConfigCausali(init) {
        if (this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c != undefined) {
            var objConfig = {};
            var us = this.ulterioriDettagliRecord;
            if (us.AQP_Uso_Servizio_Dipendente__c == "012_DOMESTICO_COND" || us.AQP_Uso_Servizio_Dipendente__c == "011_DOMESTICO_NR" || us.AQP_Uso_Servizio_Dipendente__c == "010_DOMESTICO") {
                objConfig = this.configDisalim["Domestico"];
                this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c = "Domestico";
            } else {
                objConfig = this.configDisalim[this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c];
            }
            this.editableDis = !objConfig.editabile;
            if (this.isEmpty(this.ulterioriDettagliRecord.AQP_Non_Disalimentabile__c)) this.ulterioriDettagliRecord.AQP_Non_Disalimentabile__c = objConfig.default;
            this.initDisalimentabilita();
            if (objConfig.listaValori == "*") {
                this.causale_disPicklist = this.causale_disPicklistTemp;
            } else if (objConfig.listaValori == "ATECO") {
                var allowItem = this.listaValoriCausaliCommerciale;
                if (allowItem.length == 0) {
                    this.editableDis = true;
                    if (this.isEmpty(this.ulterioriDettagliRecord.AQP_Non_Disalimentabile__c)) {
                        this.ulterioriDettagliRecord.AQP_Non_Disalimentabile__c = "NO";
                    }
                }
                this.causale_disPicklist = [];
                for (var x of this.causale_disPicklistTemp) {
                    if (allowItem.indexOf(x.value) >= 0 || allowItem.indexOf(x.label) >= 0) {
                        this.causale_disPicklist.push(x);
                    }
                }
            } else if (objConfig.listaValori.length > 0) {
                var allowItem = objConfig.listaValori;
                this.causale_disPicklist = [];
                this.causale_disPicklist.push({ label: "--None--", value: "" });
                for (var x of this.causale_disPicklistTemp) {
                    if (allowItem.indexOf(x.value) >= 0 || allowItem.indexOf(x.label) >= 0) {
                        this.causale_disPicklist.push(x);
                    }
                }
            }
            if (this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c == undefined) {
                this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c = objConfig.defaultScarico;
            }
            if (objConfig.listaValoriScarico == "") {
                //this.showTipoScarico = false;
            } else if (objConfig.listaValoriScarico == "ATECO") {
                //this.showTipoScarico = true;
                if (this.isEmpty(this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c)) this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c = objConfig.defaultScarico;
                this.tipo_scaricoPicklist = [];
                this.tipo_scaricoPicklist.push({ label: "--None--", value: "" });
                var allowItem = ["AT_RFIND"];
                if (this.flagletteraAB) {
                    allowItem.push("AT_RFADM");
                }
                if (this.flagletteraAT) {
                    allowItem.push("AT_RFTDM");
                }
                for (var x of this.tipo_scaricoPicklistTemp) {
                    if (allowItem.indexOf(x.value) >= 0 || allowItem.indexOf(x.label) >= 0) {
                        this.tipo_scaricoPicklist.push(x);
                    }
                }
            } else if (objConfig.listaValoriScarico.length > 0) {
                if (this.isEmpty(this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c)) this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c = objConfig.defaultScarico;
                //this.showTipoScarico = true;
                var allowItem = objConfig.listaValoriScarico;
                this.tipo_scaricoPicklist = [];
                this.tipo_scaricoPicklist.push({ label: "--None--", value: "" });
                for (var x of this.tipo_scaricoPicklistTemp) {
                    if (allowItem.indexOf(x.value) >= 0 || allowItem.indexOf(x.label) >= 0) {
                        this.tipo_scaricoPicklist.push(x);
                    }
                }
            }
            if (this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c == "AT_RFADM" && this.showTipoScarico) {
                this.showDocAgg = true;
            } else {
                this.showDocAgg = false;
            }
        }
    }
    configCausali() {
        if (this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c != undefined) {
            var objConfig = {};
            var us = this.ulterioriDettagliRecord;
            if (us.AQP_Uso_Servizio_Dipendente__c == "012_DOMESTICO_COND" || us.AQP_Uso_Servizio_Dipendente__c == "011_DOMESTICO_NR" || us.AQP_Uso_Servizio_Dipendente__c == "010_DOMESTICO") {
                objConfig = this.configDisalim["Domestico"];
                this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c = "Domestico";
            } else {
                objConfig = this.configDisalim[this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c];
            }
            this.editableDis = !objConfig.editabile;
            this.ulterioriDettagliRecord.AQP_Non_Disalimentabile__c = objConfig.default;
            this.initDisalimentabilita();
            if (objConfig.listaValori == "*") {
                this.causale_disPicklist = this.causale_disPicklistTemp;
            } else if (objConfig.listaValori == "ATECO") {
                var allowItem = this.listaValoriCausaliCommerciale;
                if (allowItem.length == 0) {
                    this.editableDis = true;
                    this.ulterioriDettagliRecord.AQP_Non_Disalimentabile__c = "NO";
                }
                this.causale_disPicklist = [];
                for (var x of this.causale_disPicklistTemp) {
                    if (allowItem.indexOf(x.value) >= 0 || allowItem.indexOf(x.label) >= 0) {
                        this.causale_disPicklist.push(x);
                    }
                }
            } else if (objConfig.listaValori.length > 0) {
                var allowItem = objConfig.listaValori;
                this.causale_disPicklist = [];
                this.causale_disPicklist.push({ label: "--None--", value: "" });
                for (var x of this.causale_disPicklistTemp) {
                    if (allowItem.indexOf(x.value) >= 0 || allowItem.indexOf(x.label) >= 0) {
                        this.causale_disPicklist.push(x);
                    }
                }
            }
            if (this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c == undefined) {
                this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c = objConfig.defaultScarico;
            }
            if (objConfig.listaValoriScarico == "") {
                //this.showTipoScarico = false;
            } else if (objConfig.listaValoriScarico == "ATECO") {
                //this.showTipoScarico = true;
                this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c = objConfig.defaultScarico;
                this.tipo_scaricoPicklist = [];
                this.tipo_scaricoPicklist.push({ label: "--None--", value: "" });
                var allowItem = [];
                if (this.flagScarico) {
                    allowItem.push("AT_RFIND");
                }
                if (this.flagletteraAB) {
                    allowItem.push("AT_RFADM");
                }
                if (this.flagletteraAT) {
                    allowItem.push("AT_RFTDM");
                }
                for (var x of this.tipo_scaricoPicklistTemp) {
                    if (allowItem.indexOf(x.value) >= 0 || allowItem.indexOf(x.label) >= 0) {
                        this.tipo_scaricoPicklist.push(x);
                    }
                }
            } else if (objConfig.listaValoriScarico.length > 0) {
                this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c = objConfig.defaultScarico;
                //this.showTipoScarico = true;
                var allowItem = objConfig.listaValoriScarico;
                this.tipo_scaricoPicklist = [];
                this.tipo_scaricoPicklist.push({ label: "--None--", value: "" });
                for (var x of this.tipo_scaricoPicklistTemp) {
                    if (allowItem.indexOf(x.value) >= 0 || allowItem.indexOf(x.label) >= 0) {
                        this.tipo_scaricoPicklist.push(x);
                    }
                }
            }
            if (this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c == "AT_RFADM" && this.showTipoScarico) {
                this.showDocAgg = true;
            } else {
                this.showDocAgg = false;
            }
        }
    }
    initModuli() {
        if (this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c == "Domestico") {
            var arrayCharAt = ["0", "1", "8", "9"];
            if (this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c > 8) {
                this.uso_domPicklist = [{ label: "Domestico Condominio", value: "012_DOMESTICO_COND" }];
                this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c = "012_DOMESTICO_COND";
            } else if (this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c <= 8 && this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c >= 2 && this.ulterioriDettagliRecord.AQP_Case__r.Account.AQP_Codice_Fiscale__c != null && arrayCharAt.indexOf(this.ulterioriDettagliRecord.AQP_Case__r.Account.AQP_Codice_Fiscale__c.charAt(0)) >= 0) {
                this.uso_domPicklist = [{ label: "Domestico Condominio", value: "012_DOMESTICO_COND" }];
                this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c = "012_DOMESTICO_COND";
            } else if (this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c <= 8 && this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c >= 2) {
                this.uso_domPicklist = [
                    { label: "Domestico", value: "010_DOMESTICO" },
                    { label: "Domestico Non Residente", value: "011_DOMESTICO_NR" }
                ];
                if (this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c != "010_DOMESTICO" && this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c != "011_DOMESTICO_NR") this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c = "010_DOMESTICO";
            } else if (this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c == 1) {
                this.uso_domPicklist = [
                    { label: "Domestico", value: "010_DOMESTICO" },
                    { label: "Domestico Non Residente", value: "011_DOMESTICO_NR" }
                ];
                if (this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c != "010_DOMESTICO" && this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c != "011_DOMESTICO_NR") this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c = "010_DOMESTICO";
            } else {
                this.uso_domPicklist = [];
            }
            setTimeout(() => {
                var picklistTemp = this.template.querySelector('[data-id="AQP_Dettaglio_Uso_Domestico__c"]');
                if (picklistTemp) {
                    picklistTemp.value = "";
                    if (this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c) picklistTemp.value = this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c;
                }
            }, 200);
        }
    }
    setModuli(event) {
        this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c = parseInt(event.detail.value);
        if (this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c == "Domestico") {
            var arrayCharAt = ["0", "1", "8", "9"];
            if (this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c > 8) {
                this.uso_domPicklist = [{ label: "Domestico Condominio", value: "012_DOMESTICO_COND" }];
                this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c = "012_DOMESTICO_COND";
                this.showNumComp = true;
            } else if (this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c <= 8 && this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c >= 2 && this.ulterioriDettagliRecord.AQP_Case__r.Account != null && this.ulterioriDettagliRecord.AQP_Case__r.Account.AQP_Codice_Fiscale__c != null && arrayCharAt.indexOf(this.ulterioriDettagliRecord.AQP_Case__r.Account.AQP_Codice_Fiscale__c.charAt(0)) >= 0) {
                this.uso_domPicklist = [{ label: "Domestico Condominio", value: "012_DOMESTICO_COND" }];
                this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c = "012_DOMESTICO_COND";
                this.showNumComp = true;
            } else if (this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c <= 8 && this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c >= 2) {
                this.uso_domPicklist = [
                    { label: "Domestico", value: "010_DOMESTICO" },
                    { label: "Domestico Non Residente", value: "011_DOMESTICO_NR" }
                ];
                if (this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c != "010_DOMESTICO" && this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c != "011_DOMESTICO_NR") this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c = "010_DOMESTICO";
                this.showNumComp = true;
            } else if (this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c == 1) {
                this.uso_domPicklist = [
                    { label: "Domestico", value: "010_DOMESTICO" },
                    { label: "Domestico Non Residente", value: "011_DOMESTICO_NR" }
                ];
                if (this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c != "010_DOMESTICO" && this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c != "011_DOMESTICO_NR") this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c = "010_DOMESTICO";
                this.showNumComp = true;
            } else {
                this.uso_domPicklist = [];
            }
            setTimeout(() => {
                var picklistTemp = this.template.querySelector('[data-id="AQP_Dettaglio_Uso_Domestico__c"]');
                if (picklistTemp) {
                    picklistTemp.value = "";
                    if (this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c) picklistTemp.value = this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c;
                }
            }, 200);
        }
    }
    changeComune(event) {
        var value = event.detail.value[0];
        this.ulterioriDettagliRecord.AQP_Comune__c = value;
        if (value) {
            getComuneCod({ recordId: value })
                .then((res) => {
                    this.ulterioriDettagliRecord.AQP_Codice__c = res.AQP_CODICE_COMUNE__c;
                })
                .catch((error) => {
                    console.error("Errore: ", error);
                    this.showSpinner = false;
                });
        } else {
            this.ulterioriDettagliRecord.AQP_Codice__c = "";
            this.ulterioriDettagliRecord.AQP_Comune__c = "";
        }
    }

    changeAteco(event) {
        var value = event.detail.value[0];
        this.ulterioriDettagliRecord.AQP_Codice_Ateco__c = value;
        if (value) {
            getAtecoDesc({ recordId: value })
                .then((res) => {
                    this.ulterioriDettagliRecord.AQP_Descrizione__c = res.AQP_Descrizione__c;
                    this.ulterioriDettagliRecord.AQP_Documenti_Aggiuntivi__c = res.AQP_Documenti_Aggiuntivi__c;
                    this.listaValoriCausaliCommerciale = res.AQP_Valori_Causali_non_Disalimentabilita__c != undefined ? res.AQP_Valori_Causali_non_Disalimentabilita__c.split(";") : [];
                    this.flagletteraAT = res.AQP_Lettera_Categoria_Attivita_AT__c != undefined;
                    this.flagletteraAB = res.AQP_Lettera_Categoria_Attivit_AB__c != undefined;
                    this.flagScarico = res.AQP_Scarico_da_Autorizzare__c;
                    if(this.ulterioriDettagliRecord.AQP_Case__r.AQP_Sottocategoria__c !== 'Servizio'){
                        this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c = res.AQP_Uso_del_servizio__c;
                        this.ulterioriDettagliRecord.AQP_Uso_Servizio__c = res.AQP_Uso_del_servizio__c;
                        if (this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c == "080_OCCASIONALE") {
                            this.showDataFineContratto = true;
                        } else {
                            this.showDataFineContratto = false;
                        }
                    }
                    //this.initUsoServizio();
                    //[START MOD A.A. 04/12/2023]  @Author:a.alberini@almaviva.it @Description:
                    if (this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c == "012_DOMESTICO_COND" || this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c == "011_DOMESTICO_NR" || this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c == "010_DOMESTICO") {
                        //objConfig = this.configDisalim["Domestico"];
                        this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c = "Domestico";
                    }
                    if (this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c == "Domestico") {
                        this.showDettaglioDom = true;
                        var arrayCharAt = ["0", "1", "8", "9"];
                        if (this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c > 8) {
                            this.uso_domPicklist = [{ label: "Domestico Condominio", value: "012_DOMESTICO_COND" }];
                            this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c = "012_DOMESTICO_COND";
                            this.showNumComp = true;
                        } else if (this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c <= 8 && this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c >= 2 && arrayCharAt.indexOf(this.ulterioriDettagliRecord.AQP_Case__r.Account.AQP_Codice_Fiscale__c.charAt(0)) >= 0) {
                            this.uso_domPicklist = [{ label: "Domestico Condominio", value: "012_DOMESTICO_COND" }];
                            this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c = "012_DOMESTICO_COND";
                            this.showNumComp = true;
                        } else if (this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c <= 8 && this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c >= 2) {
                            this.uso_domPicklist = [
                                { label: "Domestico", value: "010_DOMESTICO" },
                                { label: "Domestico Non Residente", value: "011_DOMESTICO_NR" }
                            ];
                            if (this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c != "010_DOMESTICO" && this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c != "011_DOMESTICO_NR") this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c = "010_DOMESTICO";
                            this.showNumComp = true;
                        } else if (this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c == 1) {
                            this.uso_domPicklist = [
                                { label: "Domestico", value: "010_DOMESTICO" },
                                { label: "Domestico Non Residente", value: "011_DOMESTICO_NR" }
                            ];
                            if (this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c != "010_DOMESTICO" && this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c != "011_DOMESTICO_NR") this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c = "010_DOMESTICO";
                            this.showNumComp = true;
                        } else {
                            this.uso_domPicklist = [];
                        }
                        setTimeout(() => {
                            var picklistTemp = this.template.querySelector('[data-id="AQP_Dettaglio_Uso_Domestico__c"]');
                            if (picklistTemp) {
                                picklistTemp.value = "";
                                if (this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c) picklistTemp.value = this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c;
                            }
                        }, 200);
                    } else {
                        this.showDettaglioDom = false;
                        this.showNumComp = false;
                    }

                    this.initConfigDisalimentabilita();
                    //[END MOD A.A. 04/12/2023] @Author:a.alberini@almaviva.it @Description:
                    this.configCausali();
                })
                .catch((error) => {
                    console.error("Errore: ", error);
                    this.showSpinner = false;
                });
        } else {
            this.ulterioriDettagliRecord.AQP_Descrizione__c = "";
            this.ulterioriDettagliRecord.AQP_Documenti_Aggiuntivi__c = "";
            this.ulterioriDettagliRecord.AQP_Codice_Ateco__c = "";
            this.listaValoriCausaliCommerciale = [];
            this.flagletteraAT = false;
            this.flagScarico = false;
            this.flagletteraAB = false;
            this.configCausali();
        }
    }
    initDisalimentabilita() {
        if (this.ulterioriDettagliRecord.AQP_Non_Disalimentabile__c == "SI") {
            this.showCausaliDis = true;
        } else {
            this.showCausaliDis = false;
            //this.ulterioriDettagliRecord.AQP_Causale_Non_disalimentabilita__c = "";
        }
    }

    changeDisalimentabilita(event) {
        this.ulterioriDettagliRecord.AQP_Non_Disalimentabile__c = event.detail.value;
        if (event.detail.value == "SI") {
            this.showCausaliDis = true;
        } else {
            this.showCausaliDis = false;
            this.ulterioriDettagliRecord.AQP_Causale_Non_disalimentabilita__c = "";
        }
    }

    setTipoScarico(event) {
        this.ulterioriDettagliRecord.AQP_Desc_Tipo_Impianto__c = event.detail.value;
        var tipoImpiantoAllow = ["FOAL", "IIMA", "IIMP", "IISE", "IIDV", "IIDV", "IISM"];
        if (tipoImpiantoAllow.indexOf(this.ulterioriDettagliRecord.AQP_Desc_Tipo_Impianto__c) >= 0) {
            this.showTipoScarico = true;
        } else {
            this.showTipoScarico = false;
        }
        if (this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c == "AT_RFADM" && this.showTipoScarico) {
            this.showDocAgg = true;
        } else {
            this.showDocAgg = false;
        }
        /* START MOD 12/02/2024 Author:a.musto@almaviva.it BG-000949*/
        this.uso_servizioPicklist = [];
        console.log(event.detail.value);
        //console.log(selectedLabel);
        this.getDependentOptions("AQP_Ulteriori_Dettagli__c", "AQP_Desc_Tipo_Impianto__c", "AQP_Uso_Servizio_Dipendente__c", event.detail.value);
        //END MOD 12/02/2024 Author:a.musto@almaviva.it BG-000949*/
    }

    initTipoScarico() {
        var tipoImpiantoAllow = ["FOAL", "IIMA", "IIMP", "IISE", "IIDV", "IIDV", "IISM"];
        if (tipoImpiantoAllow.indexOf(this.ulterioriDettagliRecord.AQP_Desc_Tipo_Impianto__c) >= 0) {
            this.showTipoScarico = true;
        } else {
            this.showTipoScarico = false;
        }

        this.getDependentOptions("AQP_Ulteriori_Dettagli__c", "AQP_Desc_Tipo_Impianto__c", "AQP_Uso_Servizio_Dipendente__c", this.ulterioriDettagliRecord.AQP_Desc_Tipo_Impianto__c);
        this.initConfigCausali();
    }

    setUsoServizio(event) {
        try {
            this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c = event.detail.value;
            this.ulterioriDettagliRecord.AQP_Uso_Servizio__c = event.detail.value;
            if (this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c == "Domestico") {
                this.showDettaglioDom = true;
                var arrayCharAt = ["0", "1", "8", "9"];
                if (this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c > 8) {
                    this.uso_domPicklist = [{ label: "Domestico Condominio", value: "012_DOMESTICO_COND" }];
                    this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c = "012_DOMESTICO_COND";
                    this.showNumComp = true;
                } else if (this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c <= 8 && this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c >= 2 && arrayCharAt.indexOf(this.ulterioriDettagliRecord.AQP_Case__r.Account.AQP_Codice_Fiscale__c.charAt(0)) >= 0) {
                    this.uso_domPicklist = [{ label: "Domestico Condominio", value: "012_DOMESTICO_COND" }];
                    this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c = "012_DOMESTICO_COND";
                    this.showNumComp = true;
                } else if (this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c <= 8 && this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c >= 2) {
                    this.uso_domPicklist = [
                        { label: "Domestico", value: "010_DOMESTICO" },
                        { label: "Domestico Non Residente", value: "011_DOMESTICO_NR" }
                    ];
                    if (this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c != "010_DOMESTICO" && this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c != "011_DOMESTICO_NR") this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c = "010_DOMESTICO";
                    this.showNumComp = true;
                } else if (this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c == 1) {
                    this.uso_domPicklist = [
                        { label: "Domestico", value: "010_DOMESTICO" },
                        { label: "Domestico Non Residente", value: "011_DOMESTICO_NR" }
                    ];
                    if (this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c != "010_DOMESTICO" && this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c != "011_DOMESTICO_NR") this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c = "010_DOMESTICO";
                    this.showNumComp = true;
                } else {
                    this.uso_domPicklist = [];
                }
                setTimeout(() => {
                    var picklistTemp = this.template.querySelector('[data-id="AQP_Dettaglio_Uso_Domestico__c"]');
                    if (picklistTemp) {
                        picklistTemp.value = "";
                        if (this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c) picklistTemp.value = this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c;
                    }
                }, 200);
            } else {
                this.showDettaglioDom = false;
                this.showNumComp = false;
                this.showDataFineContratto = false;
                if (this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c == '080_OCCASIONALE') {
                    this.showDataFineContratto = true;
                }
            }
            /*if (this.ulterioriDettagliRecord.AQP_Uso_Servizio__c == "030_INDUSTRIALE" || this.ulterioriDettagliRecord.AQP_Uso_Servizio__c == "020_COMMERCIALE") {
                this.showAteco = true;
            } else {
                this.showAteco = false;
            }*/
            this.ulterioriDettagliRecord.AQP_Descrizione__c = "";
            this.ulterioriDettagliRecord.AQP_Documenti_Aggiuntivi__c = "";
            this.ulterioriDettagliRecord.AQP_Codice_Ateco__c = "";
            this.listaValoriCausaliCommerciale = [];
            this.flagletteraAT = false;
            this.flagletteraAB = false;
            this.configCausali();
            const fields = {};
            fields[ID_FIELD.fieldApiName] = this.ulterioriDettagliRecord.Id;
            fields[USO_SERVIZIO.fieldApiName] = this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c;
            const recordInput = {
                fields: fields
            };
            updateRecord(recordInput).then((record) => {
                console.log(record);
            });
        } catch (e) {
            var x = e;
            console.log(x);
        }
    }

    initConfigDisalimentabilita() {
        var objConfig = {};
        objConfig["Domestico"] = {};
        objConfig["Domestico"].default = "NO";
        objConfig["Domestico"].editabile = false;
        objConfig["Domestico"].listaValori = [];
        objConfig["Domestico"].defaultScarico = "AT_RFDOM";
        objConfig["Domestico"].listaValoriScarico = ["AT_RFDOM"];

        objConfig["030_INDUSTRIALE"] = {};
        objConfig["030_INDUSTRIALE"].default = "NO";
        objConfig["030_INDUSTRIALE"].editabile = false;
        objConfig["030_INDUSTRIALE"].listaValori = [];
        if (this.flagScarico) {
            objConfig["030_INDUSTRIALE"].defaultScarico = "AT_RFIND";
        } else if (this.flagletteraAB) {
            objConfig["030_INDUSTRIALE"].defaultScarico = "AT_RFADM";
        } else if (this.flagletteraAT) {
            objConfig["030_INDUSTRIALE"].defaultScarico = "AT_RFTDM";
        }
        objConfig["030_INDUSTRIALE"].listaValoriScarico = "ATECO";

        objConfig["050_PUBBLICO_ANNUO"] = {};
        objConfig["050_PUBBLICO_ANNUO"].default = "SI";
        objConfig["050_PUBBLICO_ANNUO"].editabile = true;
        objConfig["050_PUBBLICO_ANNUO"].listaValori = ["e", "a", "d", "b", "c", "f"];
        objConfig["050_PUBBLICO_ANNUO"].defaultScarico = "AT_RFDOM";
        objConfig["050_PUBBLICO_ANNUO"].listaValoriScarico = ["AT_RFADM", "AT_RFTDM", "AT_RFIND", "AT_RFDOM"];

        objConfig["040_PUBBLICO_GIORN"] = {};
        objConfig["040_PUBBLICO_GIORN"].default = "SI";
        objConfig["040_PUBBLICO_GIORN"].editabile = true;
        objConfig["040_PUBBLICO_GIORN"].listaValori = ["f", "g"];
        objConfig["040_PUBBLICO_GIORN"].defaultScarico = "AT_RFDOM";
        objConfig["040_PUBBLICO_GIORN"].listaValoriScarico = ["AT_RFADM", "AT_RFTDM", "AT_RFIND", "AT_RFDOM"];

        objConfig["080_OCCASIONALE"] = {};
        objConfig["080_OCCASIONALE"].default = "NO";
        objConfig["080_OCCASIONALE"].editabile = true;
        objConfig["080_OCCASIONALE"].listaValori = "*";
        objConfig["080_OCCASIONALE"].defaultScarico = "AT_RFADM";
        objConfig["080_OCCASIONALE"].listaValoriScarico = ["AT_RFTDM", "AT_RFDOM", "AT_RFADM"];

        objConfig["020_COMMERCIALE"] = {};
        objConfig["020_COMMERCIALE"].default = "NO";
        objConfig["020_COMMERCIALE"].editabile = true;
        objConfig["020_COMMERCIALE"].listaValori = "ATECO";
        if (this.flagScarico) {
            objConfig["020_COMMERCIALE"].defaultScarico = "AT_RFIND";
        } else if (this.flagletteraAB) {
            objConfig["020_COMMERCIALE"].defaultScarico = "AT_RFADM";
        } else if (this.flagletteraAT) {
            objConfig["020_COMMERCIALE"].defaultScarico = "AT_RFTDM";
        }
        objConfig["020_COMMERCIALE"].listaValoriScarico = "ATECO";

        objConfig["090_ANTINCENDIO_CM"] = {};
        objConfig["090_ANTINCENDIO_CM"].default = "SI";
        objConfig["090_ANTINCENDIO_CM"].editabile = false;
        objConfig["090_ANTINCENDIO_CM"].listaValori = ["g"];
        objConfig["090_ANTINCENDIO_CM"].defaultScarico = "";
        objConfig["090_ANTINCENDIO_CM"].listaValoriScarico = "";

        objConfig["140_FONTE_ALTER"] = {};
        objConfig["140_FONTE_ALTER"].default = "SI";
        objConfig["140_FONTE_ALTER"].editabile = true;
        objConfig["140_FONTE_ALTER"].listaValori = ["h"];
        objConfig["140_FONTE_ALTER"].defaultScarico = "AT_RFDOM";
        objConfig["140_FONTE_ALTER"].listaValoriScarico = ["AT_RFADM", "AT_RFTDM", "AT_RFIND", "AT_RFDOM"];

        objConfig["120_GRATUITO"] = {};
        objConfig["120_GRATUITO"].default = "SI";
        objConfig["120_GRATUITO"].editabile = true;
        objConfig["120_GRATUITO"].listaValori = "*";
        objConfig["120_GRATUITO"].defaultScarico = "AT_RFDOM";
        objConfig["120_GRATUITO"].listaValoriScarico = ["AT_RFADM", "AT_RFTDM", "AT_RFIND", "AT_RFDOM"];

        this.configDisalim = objConfig;
    }

    scaricoTemp = "";
    initCallback() {
        this.initConfigDisalimentabilita();
        console.log(this.recordId);
        getUlterioriDettagliDetails({ recordId: this.recordId })
            .then((res) => {
                this.ulterioriDettagliRecord = res.ultDett;
                this.currentStep = this.ulterioriDettagliRecord.AQP_SC_CurrentStep__c;
                if (res.picklistValue.length > 0) {
                    this.uso_servizioPicklistTemp.push({ attributes: null, label: "--None--", validFor: [], value: "" });
                    for (var data of res.picklistValue) {
                        this.uso_servizioPicklistTemp.push({ attributes: null, label: data.label, validFor: [], value: data.value });
                    }
                }
                if (this.ulterioriDettagliRecord.AQP_Case__r.AQP_Contract__c == null) {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: "",
                            message: "Il Contratto è obbligatorio per procedere alla compilazione dell'ulteriori dettagli",
                            variant: "error"
                        })
                    );
                    this.closeModal();
                    return;
                }
                if (this.ulterioriDettagliRecord.AQP_Case__r.Account == null) {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: "",
                            message: "Il BP è obbligatorio per procedere alla compilazione dell'ulteriori dettagli, procedere con la selezione attraverso il wizard 'Gestione Anagrafica'",
                            variant: "error"
                        })
                    );
                    this.closeModal();
                    return;
                }
                if (this.ulterioriDettagliRecord.AQP_Case__r.AQP_Processo__c == "InnovazioneSenzaPreventivo") {
                    this.isDisableInnSenzaPrev = true;
                }
                this.scaricoTemp = this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c;
                if (this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c == "010_DOMESTICO") {
                    this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c = this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c;
                }

                this.initDisalimentabilita();
                this.initTipoScarico();
                this.initUsoServizio();
                this.evaluateUsoServizioState();
                getAtecoDesc({ recordId: this.ulterioriDettagliRecord.AQP_Codice_Ateco__c })
                    .then((res) => {
                        this.ulterioriDettagliRecord.AQP_Descrizione__c = res.AQP_Descrizione__c;
                        this.ulterioriDettagliRecord.AQP_Documenti_Aggiuntivi__c = res.AQP_Documenti_Aggiuntivi__c;
                        this.listaValoriCausaliCommerciale = res.AQP_Valori_Causali_non_Disalimentabilita__c != undefined ? res.AQP_Valori_Causali_non_Disalimentabilita__c.split(";") : [];
                        this.flagletteraAT = res.AQP_Lettera_Categoria_Attivita_AT__c != undefined;
                        this.flagletteraAB = res.AQP_Lettera_Categoria_Attivit_AB__c != undefined;
                        this.flagScarico = res.AQP_Scarico_da_Autorizzare__c;
                        if(this.ulterioriDettagliRecord.AQP_Case__r.AQP_Sottocategoria__c !== 'Servizio'){
                            this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c = res.AQP_Uso_del_servizio__c;
                            if (this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c == "080_OCCASIONALE") {
                                this.showDataFineContratto = true;
                            } else {
                                this.showDataFineContratto = false;
                            }
                            this.ulterioriDettagliRecord.AQP_Uso_Servizio__c = res.AQP_Uso_del_servizio__c;
                        }
                        this.initTipoScarico();
                        this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c = this.scaricoTemp;
                        this.initConfigDisalimentabilita();
                    })
                    .catch((error) => {
                        console.error("Errore: ", error);
                        this.showSpinner = false;
                    });
                getComuneCod({ recordId: this.ulterioriDettagliRecord.AQP_Comune__c })
                    .then((res) => {
                        this.ulterioriDettagliRecord.AQP_Codice__c = res.AQP_CODICE_COMUNE__c;
                    })
                    .catch((error) => {
                        console.error("Errore: ", error);
                        this.showSpinner = false;
                    });
                this.uso_domPicklist = this.uso_domPicklistTemp;
                this.non_disPicklist = this.non_disPicklistTemp;
                console.log('** non dis:'+JSON.stringify(this.non_disPicklist));
                this.causale_disPicklist = this.causale_disPicklistTemp;
                this.tipo_scaricoPicklist = this.tipo_scaricoPicklistTemp;
                if (this.ulterioriDettagliRecord.AQP_Case__r.AQP_Processo__c == "NuovoAllaccio") {
                    this.ulterioriDettagliRecord.AQP_Tipo_Richiesta__c = "Nuovo Allaccio";
                    this.ulterioriDettagliRecord.AQP_Impianto__c = "0";
                    this.isDisableNuovoAllaccio = true;
                }
                if (this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c == "010_DOMESTICO" || this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c == "012_DOMESTICO_COND") {
                    this.showNumComp = true;
                } else {
                    this.showNumComp = false;
                }
                if (this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c == "080_OCCASIONALE") {
                    this.showDataFineContratto = true;
                } else {
                    this.showDataFineContratto = false;
                }
                this.initModuli();
                setTimeout(() => {
                    //DEFAULT VALUE
                    var picklistTemp = this.template.querySelector('[data-id="AQP_Tipo_di_scarico__c"]');
                    if (picklistTemp) {
                        picklistTemp.value = "";
                        if (this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c) picklistTemp.value = this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c;
                    }
                    picklistTemp = this.template.querySelector('[data-id="AQP_Uso_Servizio_Dipendente__c"]');
                    if (picklistTemp) {
                        picklistTemp.value = "";
                        if (this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c) picklistTemp.value = this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c;
                    }
                    picklistTemp = this.template.querySelector('[data-id="AQP_Dettaglio_Uso_Domestico__c"]');
                    if (picklistTemp) {
                        picklistTemp.value = "";
                        if (this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c) picklistTemp.value = this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c;
                    }
                    picklistTemp = this.template.querySelector('[data-id="AQP_Non_Disalimentabile__c"]');
                    if (picklistTemp) {
                        picklistTemp.value = "";
                        if (this.ulterioriDettagliRecord.AQP_Non_Disalimentabile__c) picklistTemp.value = this.ulterioriDettagliRecord.AQP_Non_Disalimentabile__c;
                    }
                    picklistTemp = this.template.querySelector('[data-id="AQP_Causale_Non_disalimentabilita__c"]');
                    if (picklistTemp) {
                        picklistTemp.value = "";
                        if (this.ulterioriDettagliRecord.AQP_Causale_Non_disalimentabilita__c) picklistTemp.value = this.ulterioriDettagliRecord.AQP_Causale_Non_disalimentabilita__c;
                    }
                }, 1000);
            })
            .catch((error) => {
                this.error = error.message;
            });
    }

    handleClick() {
        this.isDisable = false;
    }

    handleAnnulla() {
        this.dispatchEvent(new CloseActionScreenEvent());
        //[START MOD]f.citro - Evento per chiusura modale in community
        const event = new CustomEvent("closemodal", {
            bubbles: true // E' necessario affinche l'evento si propaghi nel DOM
        });
        document.dispatchEvent(event);
        //[END MOD]f.citro - Evento per chiusura modale in community
    }

    handleSubmit(event) {
        /* START MOD 11/01/2024 Author:a.musto@almaviva.it BG-000847*/
        var arrayImpiantoFossaIMHOFF = ["IDMA", "IDSM", "IDSE", "IDMP", "IDDV"];
        var arrayUsoFossaIMHOFF = ["090_ANTINCENDIO_CM", "080_OCCASIONALE", "040_PUBBLICO_GIORN"];
        if (this.ulterioriDettagliRecord.AQP_Case__r.AQP_Processo__c === "CostruzioneTronchi") {
            if (this.isStep1) {
                if (this.isEmpty(this.template.querySelector('[data-id="AQP_Tipo_Somministrazione_Dipendente__c"]').value)) {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: "",
                            message: "Il campo 'Tipo Somministrazione' è obbligatorio",
                            variant: "error"
                        })
                    );
                    return;
                }
                if (this.isEmpty(this.template.querySelector('[data-id="AQP_Impianto__c"]').value)) {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: "",
                            message: "Il campo 'Impianto' è obbligatorio",
                            variant: "error"
                        })
                    );
                    return;
                }
                /*if (this.isDisableInnSenzaPrev == false && this.isEmpty(this.template.querySelector('[data-id="AQP_Tipo_allaccio_da_realizzare_Dipend__c"]').value)) {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: "",
                            message: "Il campo 'Tipo allaccio da realizzare' è obbligatorio",
                            variant: "error"
                        })
                    );
                    return;
                }*/
            }
            /* END MOD 11/01/2024 Author:a.musto@almaviva.it BG-000847*/
        } else {
            if (this.ulterioriDettagliRecord.AQP_Documenti_Aggiuntivi__c == undefined || this.showDocAgg == false) {
                this.ulterioriDettagliRecord.AQP_Documenti_Aggiuntivi__c = "";
            }
            if (!this.showDettaglioDom) {
                this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c = "";
            }
            /*if (!this.showAteco) {
                this.ulterioriDettagliRecord.AQP_Descrizione__c = "";
                this.ulterioriDettagliRecord.AQP_Codice_Ateco__c = "";
            }*/
            if (!this.showCausaliDis) {
                this.ulterioriDettagliRecord.AQP_Causale_Non_disalimentabilita__c = "";
            }
            if (!this.showTipoScarico) {
                this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c = "";
            }
            if (!this.showNumComp) {
                this.ulterioriDettagliRecord.AQP_Nr_Componenti_familiari__c = "";
            }

            if (this.isStep1) {
                if (this.isEmpty(this.template.querySelector('[data-id="AQP_Tipo_Somministrazione_Dipendente__c"]').value)) {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: "",
                            message: "Il campo 'Tipo Somministrazione' è obbligatorio",
                            variant: "error"
                        })
                    );
                    return;
                }

                if (this.isEmpty(this.template.querySelector('[data-id="AQP_Desc_Tipo_Impianto__c"]').value)) {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: "",
                            message: "Il campo 'Desc. Tipo Impianto' è obbligatorio",
                            variant: "error"
                        })
                    );
                    return;
                }

                /*if (this.isDisableInnSenzaPrev == false && this.isEmpty(this.template.querySelector('[data-id="AQP_Tipo_allaccio_da_realizzare_Dipend__c"]').value)) {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: "",
                            message: "Il campo 'Tipo allaccio da realizzare' è obbligatorio",
                            variant: "error"
                        })
                    );
                    return;
                }*/
            }

            if (this.isStep14) {
                if (this.isEmpty(this.ulterioriDettagliRecord.AQP_Promo__c) || this.isEmpty(this.ulterioriDettagliRecord.AQP_Dati_Sensibili__c)) {
                        this.dispatchEvent(
                            new ShowToastEvent({
                                title: "",
                            message: "Completare la Sezione Rilascio Info Privacy",
                                variant: "error"
                            })
                        );
                        return;
                    }
                }

            if (this.isStep2) {
                if (this.isEmpty(this.template.querySelector('[data-id="AQP_Uso_Servizio_Dipendente__c"]').value)) {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: "",
                            message: "Il campo 'Uso Servizio' è obbligatorio",
                            variant: "error"
                        })
                    );
                    return;
                } else {
                    this.ulterioriDettagliRecord.AQP_Uso_Servizio__c = this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c;
                }
                if (this.isEmpty(this.template.querySelector('[data-id="AQP_Moduli_Impegnativi_Contr_Nr__c"]').value) && this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c != "080_OCCASIONALE" && this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c != "090_ANTINCENDIO_CM" && this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c != "140_FONTE_ALTER") {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: "",
                            message: "Il campo 'Moduli/Impegnativi Contr. Nr.' è obbligatorio",
                            variant: "error"
                        })
                    );
                    return;
                }
                if (this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c == "020_COMMERCIALE" || this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c == "030_INDUSTRIALE") {
                    if (this.isEmpty(this.ulterioriDettagliRecord.AQP_Codice_Ateco__c)) {
                        this.dispatchEvent(
                            new ShowToastEvent({
                                title: "",
                                message: "Il codice Ateco è obbligatorio.",
                                variant: "error"
                            })
                        );
                        return;
                    }
                }
                if (this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c == "Domestico" && (this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c == "010_DOMESTICO" || this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c == "012_DOMESTICO_COND") && this.isEmpty(this.template.querySelector('[data-id="AQP_Nr_Componenti_familiari__c"]').value)) {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: "",
                            message: "Il campo 'Nr. Componenti Familiari' è obbligatorio",
                            variant: "error"
                        })
                    );
                    return;
                }
            }

            if (this.isStep3) {
                if (this.isEmpty(this.template.querySelector('[data-id="AQP_Immobile__c"]').value)) {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: "",
                            message: "Il campo 'Realizzazione' è obbligatorio",
                            variant: "error"
                        })
                    );
                    return;
                }
                if (this.ulterioriDettagliRecord.AQP_Immobile__c == "4") {
                    if (this.isEmpty(this.ulterioriDettagliRecord.AQP_Nr_Domanda_Sanatoria__c)) {
                        this.dispatchEvent(
                            new ShowToastEvent({
                                title: "",
                                message: "Il campo 'Nr Domanda Sanatoria' è obbligatorio",
                                variant: "error"
                            })
                        );
                        return;
                    }
                    if (this.isEmpty(this.ulterioriDettagliRecord.AQP_Domanda_in_Sanatoria_presentata_a__c)) {
                        this.dispatchEvent(
                            new ShowToastEvent({
                                title: "",
                                message: "Il campo 'Domanda Sanatoria Presentata a' è obbligatorio",
                                variant: "error"
                            })
                        );
                        return;
                    }
                    if (this.isEmpty(this.ulterioriDettagliRecord.AQP_In_Data__c)) {
                        this.dispatchEvent(
                            new ShowToastEvent({
                                title: "",
                                message: "Il campo 'Data domanda in Sanatoria' è obbligatorio",
                                variant: "error"
                            })
                        );
                        return;
                    }
                }
            }

            if (this.isStep7) {
                if (this.template.querySelector('[data-id="AQP_Di_essere__c"]').value === "3" && (this.template.querySelector('[data-id="AQP_Titolare__c"]').value === null || this.template.querySelector('[data-id="AQP_Titolare__c"]').value === "" || this.template.querySelector('[data-id="AQP_Titolare__c"]').value === undefined)) {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: "",
                            message: "Il campo 'Altro titolo' è obbligatorio",
                            variant: "error"
                        })
                    );
                    return;
                }
                if (this.isEmpty(this.template.querySelector('[data-id="AQP_Essere_dal__c"]').value)) {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: "",
                            message: "Il campo 'Essere dal' è obbligatorio",
                            variant: "error"
                        })
                    );
                    return;
                }
                if (this.isEmpty(this.template.querySelector('[data-id="AQP_Di_essere__c"]').value)) {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: "",
                            message: "Il campo 'Di essere' è obbligatorio",
                            variant: "error"
                        })
                    );
                    return;
                }
                if (this.isEmpty(this.template.querySelector('[data-id="AQP_Di_essere__c"]').value)) {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: "",
                            message: "Il campo 'Di essere' è obbligatorio",
                            variant: "error"
                        })
                    );
                    return;
                }
            }
            if (this.isStep8) {
                if (this.ulterioriDettagliRecord.AQP_Di_essere__c === "2" && this.isEmpty(this.template.querySelector('[data-id="AQP_Nr_Contratto_Affitto__c"]').value)) {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: "",
                            message: "Il campo 'Nr Contratto affitto' è obbligatorio con Di Essere: Locatario",
                            variant: "error"
                        })
                    );
                    return;
                }
                if (this.ulterioriDettagliRecord.AQP_Di_essere__c === "2" && this.isEmpty(this.template.querySelector('[data-id="AQP_Registrato_il__c"]').value)) {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: "",
                            message: "Il campo 'Registrato Il' è obbligatorio con Di Essere: Locatario",
                            variant: "error"
                        })
                    );
                    return;
                }
            }
            if (this.isStep9) {
                if (this.isEmpty(this.ulterioriDettagliRecord.AQP_Comune__c)) {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: "",
                            message: "Il campo 'Comune' (Dati Catastali) è obbligatorio",
                            variant: "error"
                        })
                    );
                    return;
                }
                if (this.isEmpty(this.ulterioriDettagliRecord.AQP_Sezione_urbana__c)) {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: "",
                            message: "Il campo 'Sezione Urbana' è obbligatorio",
                            variant: "error"
                        })
                    );
                    return;
                }
                if (this.isEmpty(this.ulterioriDettagliRecord.AQP_Foglio_di_mappa__c)) {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: "",
                            message: "Il campo 'Foglio di mappa' è obbligatorio",
                            variant: "error"
                        })
                    );
                    return;
                }
                if (this.isEmpty(this.ulterioriDettagliRecord.AQP_Particella__c)) {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: "",
                            message: "Il campo 'Particella' è obbligatorio",
                            variant: "error"
                        })
                    );
                    return;
                }
            }

            if (this.isStep11) {
                if (arrayImpiantoFossaIMHOFF.indexOf(this.ulterioriDettagliRecord.AQP_Desc_Tipo_Impianto__c) >= 0 && arrayUsoFossaIMHOFF.indexOf(this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c) < 0) {
                    if (this.isEmpty(this.template.querySelector('[data-id="AQP_Il__c"]').value) || this.isEmpty(this.template.querySelector('[data-id="AQP_Dal_Comune__c"]').value) || this.isEmpty(this.template.querySelector('[data-id="AQP_Nr_Autorizzazione__c"]').value)) {
                        this.dispatchEvent(
                            new ShowToastEvent({
                                title: "",
                                message: "Completare la sezione Autorizzazione conferimento reflui (IMHOFF).",
                                variant: "error"
                            })
                        );
                        return;
                    }
                }
                if (this.isEmpty(this.template.querySelector('[data-id="AQP_Tipo_Allaccio_fogna__c"]').value)) {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: "",
                            message: "Il campo Tipo Allaccio Fogna è obbligatorio",
                            variant: "error"
                        })
                    );
                    return;
                }
            }

            if (this.isStep12) {
                if (this.flagScarico && this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c == "AT_RFIND") {
                    if (this.isEmpty(this.template.querySelector('[data-id="AQP_Nr_Autorizzazione_AUA__c"]').value) || this.isEmpty(this.template.querySelector('[data-id="AQP_Data_rilascio_AUA__c"]').value)) {
                        this.dispatchEvent(
                            new ShowToastEvent({
                                title: "",
                                message: "Completare la sezione Autorizzazione allo scarico industriale.",
                                variant: "error"
                            })
                        );
                        return;
                    }
                }
            }
        }

        if (this.isStep9) {
            if (!this.isEmpty(this.ulterioriDettagliRecord.AQP_Sezione_urbana__c)) {
                var letters = /^[A-Za-z]+$/;
                if (this.ulterioriDettagliRecord.AQP_Sezione_urbana__c.match(letters)) {
                    this.ulterioriDettagliRecord.AQP_Sezione_urbana__c = this.ulterioriDettagliRecord.AQP_Sezione_urbana__c.toUpperCase();
                } else {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: "",
                            message: "Per la Sezione Urbana non sono previsti caratteri speciali o numerici.",
                            variant: "error"
                        })
                    );
                    return;
                }
            }
            if (!this.isEmpty(this.ulterioriDettagliRecord.AQP_Particella__c)) {
                var letters = /^[0-9]+$/;
                if (this.ulterioriDettagliRecord.AQP_Particella__c.match(letters)) {
                    this.ulterioriDettagliRecord.AQP_Particella__c = this.ulterioriDettagliRecord.AQP_Particella__c.toUpperCase();
                } else {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: "",
                            message: "Per la Particella sono previsti solo numeri",
                            variant: "error"
                        })
                    );
                    return;
                }
            }
            if (!this.isEmpty(this.ulterioriDettagliRecord.AQP_Foglio_di_mappa__c)) {
                var letters = /^[0-9]+$/;
                if (this.ulterioriDettagliRecord.AQP_Foglio_di_mappa__c.match(letters)) {
                    this.ulterioriDettagliRecord.AQP_Foglio_di_mappa__c = this.ulterioriDettagliRecord.AQP_Foglio_di_mappa__c.toUpperCase();
                } else {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: "",
                            message: "Per il Foglio di mappa sono previsti solo numeri.",
                            variant: "error"
                        })
                    );
                    return;
                }
            }
        }
        if (this.isStep5) {
            if (this.isEmpty(this.template.querySelector('[data-id="AQP_Disponibilita_Fonti_Idriche__c"]').value)) {
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: "",
                        message: "Il campo Disponibilità fonti idriche è obbligatorio",
                        variant: "error"
                    })
                );
                return;
            }
            if (this.isEmpty(this.template.querySelector('[data-id="AQP_Tipo_fonte_idrica__c"]').value) && this.template.querySelector('[data-id="AQP_Disponibilita_Fonti_Idriche__c"]').value == 'Dispone') {
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: "",
                        message: "Il campo Tipo Fonte idrica è obbligatorio se la Disponibilità fonti idriche è settata su 'Dispone' ",
                        variant: "error"
                    })
                );
                return;
            }
            if (this.isEmpty(this.template.querySelector('[data-id="AQP_Gestore__c"]').value) && this.template.querySelector('[data-id="AQP_Disponibilita_Fonti_Idriche__c"]').value == 'Dispone') {
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: "",
                        message: "Il campo Gestore è obbligatorio se la Disponibilità fonti idriche è settata su 'Dispone' ",
                        variant: "error"
                    })
                );
                return;
            }
        }

        if (this.isStep15) {
            this.ulterioriDettagliRecord.AQP_Stato__c = "Chiuso";
        }
        this.ulterioriDettagliRecord.AQP_SC_CurrentStep__c = this.currentStep;

        this.showSpinner = true;
        updatetUlterioriDettagli({ jsonUpdateDettagli: JSON.stringify(this.ulterioriDettagliRecord) })
            .then((res) => {
                var arrayProcessiNoIMHOFF = ["Nuovo Contratto"]; // MOD 12/01/2024 Author:d.basso@almaviva.it
                var arrayImpiantoFossaIMHOFF = ["IDMA", "IDSM", "IDSE", "IDMP", "IDDV"];
                var arrayUsoFossaIMHOFF = ["090_ANTINCENDIO_CM", "080_OCCASIONALE", "040_PUBBLICO_GIORN"];

                console.log("this.ulterioriDettagliRecord", this.ulterioriDettagliRecord);
                if (res == "OK") {
                    debugger;
                    var messaggio = "";
                    if (!arrayProcessiNoIMHOFF.includes(this.ulterioriDettagliRecord.AQP_Case__r.AQP_Processo__c)) {
                        // MOD 12/01/2024 Author:d.basso@almaviva.it
                        if (arrayImpiantoFossaIMHOFF.indexOf(this.ulterioriDettagliRecord.AQP_Desc_Tipo_Impianto__c) >= 0 && arrayUsoFossaIMHOFF.indexOf(this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c) < 0) {
                            messaggio = "\nE' richiesto l'inserimento del documento fossa IMHOFF.";
                        }
                    } // MOD 12/01/2024 Author:d.basso@almaviva.it
                    if (this.flagScarico && this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c == "AT_RFIND") {
                        messaggio = messaggio + "\nE' richiesto l'inserimento del documento Autorizzazione ambientale(AIA, AUA, PAUR art48 RSII).";
                    }
                    var modeCustom = "";
                    if (messaggio.length > 0) {
                        modeCustom = "sticky";
                    } else {
                        modeCustom = "dismissible";
                    }

                    //this.isDisable = true;
                    updateRecord({ fields: { Id: this.recordId } });
                    //this.dispatchEvent(new CloseActionScreenEvent());

                    if (this.isStep15) {
                        this.dispatchEvent(
                            new ShowToastEvent({
                                title: "",
                                message: "Record aggiornato con successo." + messaggio,
                                variant: "success",
                                mode: modeCustom
                            })
                        );
                        const event = new CustomEvent("closemodal", {
                            bubbles: true // E' necessario affinche l'evento si propaghi nel DOM
                        });
                        document.dispatchEvent(event);
                        window.location.reload();
                    }
                    this.nextStep();
                } else if (res == "KO-ATECO") {
                    this.dispatchEvent(
                        new ShowToastEvent({
                            title: "",
                            message: "Il codice ateco non è coerente con l'uso del servizio.",
                            variant: "error"
                        })
                    );
                }

                this.showSpinner = false;
            })
            .catch((error) => {
                debugger;

                this.showSpinner = false;
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: "Errore",
                        message: error.body.message,
                        variant: "error"
                    })
                );
            });
    }

    changeField(event) {
        var fieldName = event.target.fieldName;
        var value = "";
        if (Array.isArray(event.detail.value)) {
            if (event.detail.value.length > 0) {
                value = event.detail.value[0];
            }
        } else {
            value = event.detail.value;
        }

        if (event.detail.checked != undefined) {
            value = event.detail.checked;
        }
        this.ulterioriDettagliRecord[fieldName] = value;
        if (fieldName == "AQP_Tipo_allaccio_da_realizzare_Dipend__c") {
            this.ulterioriDettagliRecord["AQP_Tipo_allaccio_da_realizzare__c"] = value;
        } else if (fieldName == "AQP_Tipo_Somministrazione_Dipendente__c") {
            this.ulterioriDettagliRecord["AQP_Tipo_Somministrazione__c"] = value;
        }
    }

    isEmpty(value) {
        if (value == null || value == "") {
            return true;
        }
        return false;
    }
    changeFieldUsoDom(event) {
        this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c = event.detail.value;
        if (this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c == "010_DOMESTICO" || this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c == "012_DOMESTICO_COND") {
            this.showNumComp = true;
        } else {
            this.showNumComp = false;
        }
    }

    changeFieldDis(event) {
        this.ulterioriDettagliRecord.AQP_Causale_Non_disalimentabilita__c = event.detail.value;
    }

    /* START MOD 12/02/2024 Author:a.musto@almaviva.it BG-000949*/
    getDependentOptions(objName, ctrlFieldName, depFieldName, valueSelected) {
        let dependentOptions = [];
        getFieldDependencies({ objectName: objName, controllingField: ctrlFieldName, dependentField: depFieldName })
            .then((res) => {
                let depList = [];
                res.forEach((elCtrl) => {
                    if (elCtrl.label === valueSelected) {
                        depList = elCtrl.depItemList;
                    }
                });
                dependentOptions.push({ label: "--None--", value: "" });
                var listValueUsoAllow = [];
                for (var x of this.uso_servizioPicklistTemp) {
                    listValueUsoAllow.push(x.value);
                }
                var flagDom = false;
                depList.forEach((elDep) => {
                    if (listValueUsoAllow.indexOf(elDep.value) < 0) {
                        return;
                    }
                    if (elDep.value != "012_DOMESTICO_COND" && elDep.value != "011_DOMESTICO_NR" && elDep.value != "010_DOMESTICO") {
                        dependentOptions.push({
                            label: elDep.label,
                            value: elDep.value
                        });
                    } else {
                        flagDom = true;
                    }
                });
                if (flagDom) {
                    dependentOptions.push({ label: "Domestico", value: "Domestico" });
                }
                console.log(JSON.stringify(dependentOptions));
                if (this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c == undefined) {
                    this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c = "";
                }
                this.uso_servizioPicklist = dependentOptions;
                if (dependentOptions.length < 2) {
                    this.noTipoUso = true;
                } else {
                    this.noTipoUso = false;
                }
            })
            .catch((err) => {
                console.log("##Error in getFieldDependencies => ", err.message);
                console.log("##Error => ", err);
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: "Errore",
                        message: "Errore di sistema",
                        variant: "error"
                    })
                );
                this.uso_servizioPicklist = [];
            });
    }
    /* END MOD 12/02/2024 Author:a.musto@almaviva.it BG-000949*/

    get isStep1() {
        return this.currentStep === "1";
    }
    get isStep2() {
        return this.currentStep === "2";
    }
    get isStep3() {
        return this.currentStep === "3";
    }
    get isStep4() {
        return this.currentStep === "4";
    }
    get isStep5() {
        return this.currentStep === "5";
    }
    get isStep6() {
        return this.currentStep === "6";
    }
    get isStep7() {
        return this.currentStep === "7";
    }
    get isStep8() {
        return this.currentStep === "8";
    }
    get isStep9() {
        return this.currentStep === "9";
    }
    get isStep10() {
        return this.currentStep === "10";
    }
    get isStep11() {
        return this.currentStep === "11";
    }
    get isStep12() {
        return this.currentStep === "12";
    }
    get isStep13() {
        return this.currentStep === "13";
    }
    get isStep14() {
        return this.currentStep === "14";
    }
    get isStep15() {
        return this.currentStep === "15";
    }
    get isStep16() {
        return this.currentStep === "16";
    }
    get disablePrevious() {
        return this.currentStep === "1";
    }
    /*get disableNext() {
        return this.currentStep === "16";
    }*/
    get nextButtonLabel() {
        return this.isStep15 ? "Invia" : "Avanti";
    }

    previousStep() {
        const skippedSteps = [6,10,13];
        if (parseInt(this.currentStep, 10) > 1) {
            let prevStep = parseInt(this.currentStep, 10) - 1;
            while (skippedSteps.includes(prevStep)) {
                prevStep--;
            }
            this.currentStep = prevStep.toString();
        }
    }

    nextStep() {
        if (this.noTipoUso) {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: "Attenzione!",
                    message: "Non è possibile procedere alla compilazione dell'ulteriori dettagli per il tipo impianto selezionato",
                    variant: "warning"
                })
            );
            return;
        }
        const skippedSteps = [6,10,13];
        if (parseInt(this.currentStep, 10) < 16) {
            let nextStep = parseInt(this.currentStep, 10) + 1;
            while (skippedSteps.includes(nextStep)) {
                nextStep++;
            }
            this.currentStep = nextStep.toString();
        }
    }
}