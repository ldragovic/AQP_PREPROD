import { LightningElement, api, track, wire } from "lwc";
import getTableData from "@salesforce/apexContinuation/AQP_SchedaClienteWrapperController.getMashupData";
import scaricaFattura from "@salesforce/apexContinuation/AQP_SchedaClienteWrapperController.scaricaFattura";
import getObjectType from "@salesforce/apex/AQP_SchedaClienteWrapperController.getObjectType";
import getCAComboboxList from "@salesforce/apex/AQP_SchedaClienteWrapperController.getCAComboboxList";
import getContractComboboxList from "@salesforce/apex/AQP_SchedaClienteWrapperController.getContractComboboxList";
import downloadFatture from "@salesforce/apexContinuation/AQP_GetDocumentoFattura.createRequestGetDocumentoFattura";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { RefreshEvent } from "lightning/refresh";
import SFAT from "@salesforce/label/c.dropdownCodeScaricaFattura";
import SFATRE from "@salesforce/label/c.dropdownCodeScaricaFatturaDiRettifica";
export default class AQP_SchedaClienteWrapper extends LightningElement {
    columns = [];
    data = [];
    dataToDisplay = [];
    @api nomeScheda;
    @api recordId;
    @api contesto;
    @api dropDownCode;
    isDataFound = false;
    noResultsMessage = "Premere cerca per iniziare la ricerca";
    messCANonCompilato;
    messContractNonCompilato;
    messAnnoNonNumerico;
    isFatture;
    isNumeratori;
    isRimborsi;
    isLetture;
    isTicketACS;
    isDomiciliazione;
    isPreventivi;
    isEstrattoConto;
    tipoOggetto;
    mostraFiltroCA;
    isCase;
    showSpinner;
    disableCACombobox;
    disableContractCombobox;
    CAfilterClass = "";
    placeholderCA;
    contractFilterClass = "";
    annoFatturaClass = "";
    placeholderContract;

    //Paginazione
    numberOfResultPerPage = [
        { label: "5", value: "5" },
        { label: "10", value: "10" },
        { label: "15", value: "15" },
        { label: "20", value: "20" },
        { label: "100", value: "100" }
    ];
    disablePrevious;
    disableNext;
    displayDropdownColumn;
    page = 1;
    totalCount;
    totalPages = 1;
    numberOfRows = 20;
    rowPerPageRender = "20";
    numeroRecord = 0;

    CAOptions = [];
    contractOptions = [];
    selectedCA;
    selectedContract;
    filtroNumFatturaInput;
    filtroAnnoFatturaInput;
    filtroDataPartenzaLettureInput;
    filtroNumECInput;
    filtroNumPreventivoInput;

    //Gestione DatePicker
    dataFromMinima;
    dataFromMassima;
    dataToMinima;
    dataToMassima;
    dataFromValue;
    dataToValue;

    @track sortBy;
    @track sortDirection;

    /* START MOD 05/03/2024 Author:a.musto@almaviva.it => Skip Contratto Control se non serve*/
    schedeContractNotReqList = ["Preventivi"];
    /* END MOD 05/03/2024 Author:a.musto@almaviva.it => Skip Contratto Control se non serve*/

    /* START MOD 18/04/2024 Author:a.musto@almaviva.it BG-001260*/
    showDropdownPreventivi = true;
    /* END MOD 18/04/2024 Author:a.musto@almaviva.it */

    connectedCallback() {
        this.disableCACombobox = false;
        this.disableContractCombobox = false;
        this.showSpinner = false;
        this.setCalendarLimits();
        //this.searchData();
        this.isFatture = this.nomeScheda === "Fatture";
        this.isNumeratori = this.nomeScheda === "Numeratori";
        this.isRimborsi = this.nomeScheda === "Rimborsi";
        this.isLetture = this.nomeScheda === "Letture Contatori";
        this.isDomiciliazione = this.nomeScheda === "Domiciliazione Pagamenti";
        this.isPreventivi = this.nomeScheda === "Preventivi";
        this.isEstrattoConto = this.nomeScheda === "Estratti Conto";
        this.isTicketACS = this.nomeScheda === "Ticket ACS";
        this.displayDropdownColumn = !(this.dropDownCode === "FALSE");
        this.mostraFiltroCA = !(this.isDomiciliazione || this.isRimborsi || this.isTicketACS);
        getObjectType({ recordId: this.recordId }).then((response) => {
            this.tipoOggetto = response;
            this.isCase = this.tipoOggetto == "Case";
            if (this.isPreventivi && this.isCase) {
                this.mostraFiltroCA = false;
            }
            /* START MOD 18/04/2024 Author:a.musto@almaviva.it BG-001260*/
            this.showDropdownPreventivi = !this.isCase;
            /* END MOD 18/04/2024 Author:a.musto@almaviva.it */
            getCAComboboxList({ recordId: this.recordId, nomeScheda: this.nomeScheda, contesto: this.contesto, tipoOggetto: this.tipoOggetto }).then((ritorno) => {
                console.log("result di getCAComboboxList: " + JSON.stringify(ritorno));
                if (ritorno.esito == "KO") {
                    this.disableCACombobox = true;
                    this.showToast("Attenzione", ritorno.messaggio, "warning");
                } else {
                    this.CAOptions = ritorno.combobox;
                    //this.selectedCA = this.CAOptions[0];
                    console.log("CAOptions: " + JSON.stringify(this.CAOptions));
                    if (this.CAOptions.length == 1) {
                        this.placeholderCA = this.CAOptions[0].label;
                        this.disableCACombobox = true;
                        //this.selectedCA = this.CAOptions[0].value;
                        this.CAfilterChangeHelper(this.CAOptions[0].value);
                    }
                }
            });
            //this.displayDropdownColumn = this.isCase;
        });
    }

    doSorting(event) {
        console.log("in doSorting");
        this.sortBy = event.detail.fieldName;
        this.sortDirection = event.detail.sortDirection;
        this.sortData(this.sortBy, this.sortDirection);
        this.page = 1;
        this.paginationHelper();
    }

    sortData(fieldname, direction) {
        let parseData = JSON.parse(JSON.stringify(this.data));
        // Return the value stored in the field
        let keyValue = (a) => {
            return a[fieldname];
        };
        // cheking reverse direction
        let isReverse = direction === "asc" ? 1 : -1;
        // sorting data
        parseData.sort((x, y) => {
            x = keyValue(x) ? keyValue(x) : ""; // handling null values
            y = keyValue(y) ? keyValue(y) : "";
            // sorting values based on direction
            return isReverse * ((x > y) - (y > x));
        });
        this.data = parseData;
    }

    contieneSoloNumeri(text) {
        return /^\d+$/.test(text);
    }

    paginationHelper() {
        console.log("numero: ", this.numeroRecord);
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
        let dataTemp = [];
        console.log("in pagination helper");
        for (let i = (this.page - 1) * this.numberOfRows; i < this.page * this.numberOfRows; i++) {
            console.log("nel for della pagination");
            if (i === this.numeroRecord) {
                break;
            }
            dataTemp.push(this.data[i]);
        }
        console.log("fuori for della pagination");
        this.dataToDisplay = dataTemp;
    }

    searchData() {
        try {
            let execute = true;
            if (this.selectedCA == null && this.mostraFiltroCA) {
                this.CAfilterClass = "slds-has-error";
                this.messCANonCompilato = "Scegli un Conto Contrattuale";
                execute = false;
            }
            /* START MOD 05/03/2024 Author:a.musto@almaviva.it => Skip Contratto Control se non serve*/
            /*if (this.selectedContract == null && this.mostraFiltroCA) {
                this.contractFilterClass = "slds-has-error";
                this.messContractNonCompilato = "Scegli un Contratto";
                execute = false;
            }*/

            if (!this.schedeContractNotReqList.includes(this.nomeScheda) && this.selectedContract == null && this.mostraFiltroCA) {
                this.contractFilterClass = "slds-has-error";
                this.messContractNonCompilato = "Scegli un Contratto";
                execute = false;
            }

            /* END MOD 05/03/2024 Author:a.musto@almaviva.it => Skip Contratto Control se non serve*/
            /*if(this.annoFatturaClass === 'slds-has-error'){
        this.annoFatturaClass = 'slds-has-error';
        execute = false;
      }*/
            if (this.isFatture && !this.contieneSoloNumeri(this.filtroAnnoFatturaInput) && this.filtroAnnoFatturaInput != null && this.filtroAnnoFatturaInput != "") {
                this.annoFatturaClass = "slds-has-error";
                this.messAnnoNonNumerico = "Inserisci un valore numerico";
                execute = false;
            }
            //this.nomeScheda = 'Fatture';
            console.log("execute: " + execute);
            console.log("prima del get. nome scheda: " + this.nomeScheda);
            /* START MOD 15/04/2024 Author:a.musto@almaviva.it BUG Contratto vuoto per Preventivi*/
            if (this.selectedContract === null || this.selectedContract === undefined || this.selectedContract.trim() === "") {
                this.selectedContract = null;
            }
            /* END MOD 15/04/2024 Author:a.musto@almaviva.it */
            if (execute) {
                this.showSpinner = true;
                getTableData({
                    scheda: this.nomeScheda,
                    recordId: this.recordId,
                    contesto: this.contesto,
                    selectedCA: this.selectedCA,
                    selectedContract: this.selectedContract,
                    numFattura: this.filtroNumFatturaInput != "" ? this.filtroNumFatturaInput : null,
                    annoFattura: this.filtroAnnoFatturaInput != "" ? this.filtroAnnoFatturaInput : null,
                    dataPartenzaLetture: this.filtroDataPartenzaLettureInput,
                    numCE: this.filtroNumECInput != "" ? this.filtroNumECInput : null,
                    numPreventivo: this.filtroNumPreventivoInput != "" ? this.filtroNumPreventivoInput : null
                })
                    .then((resp) => {
                        console.log("nel then \n");
                        console.log("resp: " + resp);

                        let result = JSON.parse(resp.toString());
                        console.log("esito searchData: " + result.esitoSF);
                        console.log("\nnome scheda: " + result.nomeScheda);
                        console.log("Dati Integrazione: ", result);
                        console.log("Colonne: ", result.colonne);
                        if (result.esitoSF == "OK") {
                            let responseDynColumns = result.colonne;
                            responseDynColumns.sort((a, b) => (a.order > b.order) - (b.order > a.order));

                            //this.nomeScheda = result.nomeScheda;

                            console.log("Colonen: ", responseDynColumns.length);
                            //CREO LE COLONNE DINAMICAMENTE IN BASE A QUANTO CONTENUTO NELLA RESPONSE
                            let tempColumns = [];
                            var listColumsDate = [];
                            for (var i = 0; i < responseDynColumns.length; i++) {
                                console.log("Sto nel ciclo: ", responseDynColumns[i]);
                                let iteratingColumn = {
                                    label: responseDynColumns[i].Nome,
                                    fieldName: responseDynColumns[i].devName,
                                    type: responseDynColumns[i].dataType,
                                    sortable: true,
                                    initialWidth: 150
                                    // wrapText: true
                                };
                                if (iteratingColumn.type == "date") {
                                    iteratingColumn.typeAttributes = {};
                                    iteratingColumn.typeAttributes.month = "2-digit";
                                    iteratingColumn.typeAttributes.day = "2-digit";
                                    iteratingColumn.typeAttributes.year = "numeric";
                                    listColumsDate.push(responseDynColumns[i].devName);
                                }
                                tempColumns.push(iteratingColumn);
                            }

                            this.columns = tempColumns;
                            if (this.displayDropdownColumn /*AGGIUNGERE AND DI TIPI SCHEDA */) {
                                if (this.dropDownCode == "SFAT" || this.dropDownCode == "SFATRE") {
                                    const actions = [
                                        {
                                            label: "Allega Fattura",
                                            name: "save"
                                        },
                                        {
                                            label: "Visualizza Fattura",
                                            name: "download"
                                        }
                                    ];

                                    let colonnaAzione = {
                                        type: "action",
                                        typeAttributes: {
                                            rowActions: actions,
                                            menuAllignment: "left"
                                        }
                                    };
                                    this.columns.push(colonnaAzione);
                                } else if (this.dropDownCode == "DOWNLOAD") {
                                    const actions = [
                                        {
                                            label: "Visualizza Fattura",
                                            name: "download"
                                        }
                                    ];

                                    let colonnaAzione = {
                                        type: "action",
                                        typeAttributes: {
                                            rowActions: actions,
                                            menuAllignment: "left"
                                        }
                                    };
                                    this.columns.push(colonnaAzione);
                                }
                            }

                            console.log("ThisColumns: ", JSON.stringify(this.columns));
                            console.log("isEmpty: " + JSON.stringify(result.dati));
                            this.data = result.dati;
                            if (this.nomeScheda === "Ticket ACS") {
                                for (var d of this.data) {
                                    for (var x of listColumsDate) {
                                        d[x] = new Date(d[x].split("-")[2], d[x].split("-")[1] - 1, d[x].split("-")[0]);
                                    }
                                }
                            }

                            this.numeroRecord = result.dati.length;
                            this.isDataFound = result.dati.length > 0 && this.columns.length > 0;
                            if (!this.isDataFound) {
                                this.showToast("Attenzione", "Non sono stati trovati dati", "warning");
                            }
                            if (this.numeroRecord !== undefined && this.numeroRecord !== 0) {
                                this.paginationHelper();
                            }
                        } else {
                            if (result.errorMessage) {
                                this.showToast("Errore", result.errorMessage, "error");
                            } else {
                                this.showToast("Errore", "C'è stato un errore nel recupero di " + this.nomeScheda, "error");
                            }
                            this.dataToDisplay = [];
                            this.columns = [];
                            this.isDataFound = false;
                        }

                        this.showSpinner = false;
                        //*Gestione Paginazione
                    })
                    .catch((error) => {
                        console.error("Errore then: ", error.message);
                        console.error("Errore then: ", error);
                        //noResultsMessage = error.message;
                    });
            }
        } catch (error) {
            console.log("Errore non then: ", error.message);
        }
    }

    handleRowPerPage(event) {
        console.log("handleRowPerPage");
        this.rowPerPageRender = event.detail.value;
        this.numberOfRows = Number(event.detail.value);
        this.page = 1;
        let dataTemp = [];
        if (this.data) {
            console.log("Sto in IF data");
            /*let spliceData = this.data.splice(this.rowPerPageRender);
      this.dataToDisplay = spliceData;*/
            this.paginationHelper();
            console.log("number of ROWS: " + this.numberOfRows);
            console.log("dataToDisplay: " + this.dataToDisplay.length);
            if (this.numberOfRows <= this.dataToDisplay.length) {
                this.disableNext = false;
            }
            console.log("Top:", this.data);
        } else {
            this.searchData();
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
            this.paginationHelper();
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
            this.paginationHelper();
        }
    }

    handleNumFatturaChange(event) {
        this.filtroNumFatturaInput = event.detail.value;
        console.log("change Num Fattura: " + this.filtroNumFatturaInput);
    }

    handleAnnoFatturaChange(event) {
        this.filtroAnnoFatturaInput = event.detail.value;
        this.annoFatturaClass = "";
        this.messAnnoNonNumerico = null;
        console.log("change Anno Fattura: " + this.filtroAnnoFatturaInput);
    }

    handleDataPartenzaLettureChange(event) {
        this.filtroDataPartenzaLettureInput = event.detail.value;
        console.log("change Data Partenza Letture: " + this.filtroDataPartenzaLettureInput);
    }

    handleNumECChange(event) {
        this.filtroNumECInput = event.detail.value;
        console.log("change numEC: " + this.filtroNumECInput);
    }

    handleNumPreventivoChange(event) {
        this.filtroNumPreventivoInput = event.detail.value;
        console.log("change Preventivo: " + this.filtroNumPreventivoInput);
    }

    handleCAFilterChange(event) {
        this.CAfilterChangeHelper(event.detail.value);
    }

    CAfilterChangeHelper(ca) {
        this.selectedCA = ca;
        console.log(this.selectedCA);
        this.CAfilterClass = "";
        /* START MOD 05/03/2024 Author:a.musto@almaviva.it => Al cambio del CA resettare il contratto*/
        this.selectedContract = "";
        /* END MOD 05/03/2024 Author:a.musto@almaviva.it => Al cambio del CA resettare il contratto*/
        this.messCANonCompilato = null;
        getContractComboboxList({ recordId: this.recordId, CAId: this.selectedCA, nomeScheda: this.nomeScheda, contesto: this.contesto, tipoOggetto: this.tipoOggetto }).then((res) => {
            console.log("result di getContractComboboxList: " + JSON.stringify(res));
            console.log("esito = KO? " + (res.esito == "KO").toString());
            if (res.esito == "KO") {
                /* START MOD 05/03/2024 Author:a.musto@almaviva.it => Al cambio del CA resettare il contratto*/
                this.contractOptions = [];
                /* END MOD 05/03/2024 Author:a.musto@almaviva.it => Al cambio del CA resettare il contratto*/
                console.log("nell'if esito = KO");
                this.showToast("Attenzione", res.messaggio, "warning");
            } else {
                this.contractOptions = res.combobox;
                console.log("contractOptions: " + JSON.stringify(this.contractOptions));
                if (this.contractOptions.length == 1) {
                    console.log("contract options size 1");
                    this.placeholderContract = this.contractOptions[0].label;
                    console.log("placeholder contract: " + this.placeholderContract);
                    this.disableContractCombobox = true;
                    this.contractFilterChangeHelper(this.contractOptions[0].value);
                }
            }
        });
    }

    handleContractFilterChange(event) {
        this.contractFilterChangeHelper(event.detail.value);
    }

    contractFilterChangeHelper(con) {
        console.log("contractFilterChangeHelper START");
        this.selectedContract = con;
        this.contractFilterClass = "";
        this.messContractNonCompilato = null;
    }

    setCalendarLimits() {
        let todayDate = new Date();
        let todayMonth = parseInt(todayDate.getMonth()) + 1;
        let formattedTodayDate = todayDate.getFullYear() + "-" + todayMonth + "-" + todayDate.getDate();

        let threeMonthsAgoDate = new Date(todayDate.setMonth(todayDate.getMonth() - 2));
        let threeMonthsAgoFormatted = threeMonthsAgoDate.getFullYear() + "-" + threeMonthsAgoDate.getMonth() + "-" + threeMonthsAgoDate.getDate();

        console.log("Data da: ", formattedTodayDate);
        console.log("Data a: ", threeMonthsAgoFormatted);

        this.dataFromValue = threeMonthsAgoFormatted;
        this.dataFromMassima = formattedTodayDate;
        this.dataToValue = formattedTodayDate;
    }

    validateDate(event) {
        try {
            let dataFromTemp = this.dataFromValue;
            switch (event.target.name) {
                case "dataFrom":
                    this.dataFromValue = event.target.value;
                    break;
                case "DataTo":
                    this.dataToValue = event.target.value;
                    break;
            }

            let dataFromValueFormatted = new Date(new Date(this.dataFromValue).toDateString());
            let dataToValueFormatted = new Date(new Date(this.dataToValue).toDateString());
            let dataFromMassimaFormatted = new Date(new Date(this.dataFromMassima).toDateString());
            //Controllo se dataFrom supera il massimo
            if (dataFromValueFormatted > dataFromMassimaFormatted) {
                this.dataFromValue = dataFromTemp;
                this.template.querySelector(".dataFrom").value = this.dataFromValue;
                //toast errore
                this.showToast("Attenzione", "La data di partenza non può essere successiva alla data odierna", "warning");
            }

            //Controllo se dataFrom supera dataTo
            else if (dataFromValueFormatted > dataToValueFormatted) {
                //toast errore
                this.showToast("Attenzione", "La data di partenza non può essere successiva alla data di fine", "warning");
            }
        } catch (error) {
            console.error(error.message);
        }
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

    handleRowAction(event) {
        const action = event.detail.action;
        const row = event.detail.row;
        console.log('row - ', JSON.stringify(row));
        console.log('action - ',JSON.stringify(action));
        console.log('this.dropDownCode - ', this.dropDownCode);
        let rowNumber = row.EXBEL;
        console.log("rowNumber => ", rowNumber);
        console.log("row.XBLNR => ", row.XBLNR);
        console.log("row.EXBEL => ", row.EXBEL);
        if ((this.dropDownCode === SFAT || this.dropDownCode === SFATRE) && action.name == "save") {
            console.log("handleRowAction-Case");
            console.log("selected row: " + JSON.stringify(row));
            console.log("action: " + JSON.stringify(action));
            console.log('IF');
            try {
                scaricaFattura({ recordId: this.recordId, numeroFattura: rowNumber, contesto: this.contesto, selectedContract: this.selectedContract, dropdownCode: this.dropDownCode })
                    .then((res) => {
                        console.log("res scarica: " + JSON.stringify(res));
                        let title = "SUCCESSO";
                        let variant = "success";
                        if (res.esitoSF == "KO") {
                            title = "Errore";
                            variant = "error";
                        }
                        this.dispatchEvent(new RefreshEvent());
                        this.showToast(title, res.messaggio, variant);
                    })
                    .catch((error) => {
                        console.log("ERRORE TOAST: " + JSON.stringify(error));
                        this.showToast("Errore", error.message, "error");
                        console.log("ERRORE NELLA ROW ACTION: " + error.message);
                    });
            } catch (error) {
                this.showToast("Errore", error.message, "error");
                console.log("ERRORE NELLA ROW ACTION: " + error.message);
            }
        } else if ((this.dropDownCode === SFAT || this.dropDownCode === SFATRE || this.dropDownCode === "DOWNLOAD") && action.name == "download") {
            //this.showToast("", "Download in corso", "success");
            try {
                var contr = row.VERTRAG;
                var fatt = '';
                //[START MOD] 3/07/25 f.citro - cambio api ESTRATTO_CONTO con FO_FATTURE
                /*if (this.dropDownCode === SFATRE || this.dropDownCode === "DOWNLOAD" && (contr==undefined || contr=='' || contr==null)) {
                    contr = parseInt(row.VTREF);
                    fatt = row.XBLNR;
                }*/
                if (this.dropDownCode === 'SFATRE') {
                    if (this.contesto === 'Fatture Reclamo') {
                        fatt = row.EXBEL;
                        contr = parseInt(row.VERTRAG);
                    } else {
                        fatt = row.XBLNR;
                        contr = parseInt(row.VTREF);
                    }
                } else if (this.dropDownCode === 'DOWNLOAD' && (!contr || contr === '')) {
                    contr = parseInt(row.VTREF);
                    fatt = row.XBLNR;
                } else {
                    // logica fallback (non SFATRE e non DOWNLOAD o contr già presente)
                    fatt = row.EXBEL;
                }
                //[END MOD] 3/07/25 f.citro - cambio api ESTRATTO_CONTO con FO_FATTURE
                console.log('FATTURA: ', fatt);
                console.log('CONTRATTO: ', contr);

                downloadFatture({ recordId: this.recordId, fattura: fatt, contratto: contr })
                    .then((res) => {
                        console.log("res scarica: " + JSON.stringify(res));
                        if (res.doc64) {
                            const linkSource = "data:application/pdf;base64," + res.doc64;
                            const downloadLink = document.createElement("a");
                            const fileName = res.nomefisico;

                            downloadLink.href = linkSource;
                            downloadLink.download = fileName;
                            document.body.appendChild(downloadLink);
                            downloadLink.click();
                        } else {
                            this.showToast("Errore", "Si è verificato un problema durante il download del file.", "error");
                        }

                        this.dispatchEvent(new RefreshEvent());
                    })
                    .catch((error) => {
                        console.log("ERRORE TOAST: " + JSON.stringify(error));
                        this.showToast("Errore", error.message, "error");
                        console.log("ERRORE NELLA ROW ACTION: " + error.message);
                    });
            } catch (error) {
                this.showToast("Errore", error.message, "error");
                console.log("ERRORE NELLA ROW ACTION: " + error.message);
            }
        } else {
            this.showToast("Errore", "Non è possibile effettuare quest'operazione", "error");
            console.log("handleRowAction-Codice non trovato");
        }
    }

    /*scaricaSelezionate(){
    console.log(this.template.querySelector("lightning-datatable").getSelectedRows());
  }*/

    //TODO Filtri
    //TODO Paginazione
}