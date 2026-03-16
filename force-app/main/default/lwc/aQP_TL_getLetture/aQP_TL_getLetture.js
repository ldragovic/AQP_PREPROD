import { LightningElement, api, track, wire } from "lwc";
import { loadStyle, loadScript } from "lightning/platformResourceLoader";
import CSS_FILE from "@salesforce/resourceUrl/cssButtonLetture";

import { ShowToastEvent } from "lightning/platformShowToastEvent";
import getLetture from "@salesforce/apex/AQP_TL_GetLetture.callGetLetture";
import getFoto from "@salesforce/apex/AQP_TL_GetFotoContatore.callGetFotoContatore";
import getObjectType from "@salesforce/apex/AQP_SchedaClienteWrapperController.getObjectType";
import getCAComboboxList from "@salesforce/apex/AQP_SchedaClienteWrapperController.getCAComboboxList";
import getContractComboboxList from "@salesforce/apex/AQP_SchedaClienteWrapperController.getContractComboboxList";

export default class AQP_TL_getLetture extends LightningElement {
    renderedCallback() {
        loadStyle(this, CSS_FILE);
    }

    _recordId;
    @api set recordId(value) {
        this._recordId = value;
    }
    get recordId() {
        return this._recordId;
    }

    columns = [
        { label: "Business Partner", fieldName: "clientCode", sortable: true },
        { label: "Nominativo BP", fieldName: "clientName", sortable: true },
        { label: "Contratto", fieldName: "contractCode", sortable: true },
        { label: "Matricola Contatore", fieldName: "meterSerialNumber", sortable: true },
        { label: "Impianto", fieldName: "waterSystemCode", sortable: true },
        { label: "POD", fieldName: "Ciu", sortable: true },
        {
            label: "Data Lettura",
            fieldName: "readingDate",
            type: "date",
            typeAttributes: {
                month: "2-digit",
                day: "2-digit",
                year: "numeric"
            },
            sortable: true
        },
        { label: "Tipo Lettura", fieldName: "readingTypeDesc", sortable: true },
        { label: "Modalità Acquisizione", fieldName: "acquisitionMode", sortable: true },
        { label: "Lettura ", fieldName: "Reading", sortable: true },
        {
            label: "Allarme",
            fieldName: "",
            type: "icon",
            /*typeAttributes: {
                iconName: { fieldName: "iconName" }, 
                alternativeText: "Alarme",
                title: "Alarme",
                variant: { fieldName: "iconVariant" } 
            }*/
            cellAttributes: {
                class: "slds-align_absolute-center",
                iconName: { fieldName: "iconName" }
            }
        },
        {
            type: "button",
            label: "Foto",
            name: "Photo",
            initialWidth: 200,
            typeAttributes: {
                label: "Download",
                name: "Photo",
                title: "Download",
                variant: "brand",
                disabled: { fieldName: "photoExist" }
            }
        }
    ];
    noRecordFound = false;
    data = [];
    dataToDisplay = [];
    @api nomeScheda;
    @api contesto;
    @api dropDownCode;
    flagShowTable = false;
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
    showFotoAttuale = false;

    CAOptions = [];
    contractOptions = [];
    selectedCA;
    selectedContract;
    filtroNumFatturaInput;
    filtroAnnoFatturaInput;
    filtroDataPartenzaLettureInput;
    filtroDataFineLettureInput;
    filtroNumECInput;
    filtroNumPreventivoInput;

    //Gestione DatePicker
    dataFromMinima;
    dataFromMassima;
    dataToMinima;
    dataToMassima;
    dataFromValue;
    dataToValue;
    showAllarme = false;

    @track sortBy;
    @track sortDirection;

    /* START MOD 05/03/2024 Author:a.musto@almaviva.it => Skip Contratto Control se non serve*/
    schedeContractNotReqList = ["Preventivi"];
    /* END MOD 05/03/2024 Author:a.musto@almaviva.it => Skip Contratto Control se non serve*/

    /* START MOD 18/04/2024 Author:a.musto@almaviva.it BG-001260*/
    showDropdownPreventivi = true;
    /* END MOD 18/04/2024 Author:a.musto@almaviva.it */
    showModalDownload = false;
    fotoAttuale = {};

    chiudiModal() {
        this.showModalDownload = false;
        this.showFotoAttuale = false;
    }

    base64ToBlob(base64, mimeType) {
        const byteCharacters = atob(base64); // Decodifica Base64
        const byteNumbers = new Array(byteCharacters.length);
        for (let i = 0; i < byteCharacters.length; i++) {
            byteNumbers[i] = byteCharacters.charCodeAt(i);
        }
        const byteArray = new Uint8Array(byteNumbers);
        return new Blob([byteArray], { type: mimeType });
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

    downloadFoto() {
        const blob = this.base64ToBlob(this.fotoAttuale.base64, "image/png");
        const link = document.createElement("a");
        link.href = URL.createObjectURL(blob);
        link.download = this.fotoAttuale.Name;
        document.body.appendChild(link);
        link.click();
        document.body.removeChild(link);
    }

    connectedCallback() {
        this.disableCACombobox = false;
        this.disableContractCombobox = false;
        this.showSpinner = false;
        const today = new Date();
        const prevMonth = new Date(today);
        prevMonth.setMonth(today.getMonth() - 1);
        this.filtroDataPartenzaLettureInput = prevMonth.toISOString().split("T")[0];
        this.filtroDataFineLettureInput = new Date().toISOString().split("T")[0];

        this.setCalendarLimits();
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

    handleRowAction(event) {
        const actionName = event.detail.action.name;
        const row = event.detail.row;

        if (actionName === "Photo") {
            this.showModalDownload = true;
            this.foto = row.photos;
            for (var f of this.foto) {
                if (this.isEmpty(f.Photo)) {
                    f.showIcon = true;
                } else {
                    f.showIcon = false;
                    if (f.Photo.indexOf("data:image/png") < 0) {
                        f.Photo = "data:image/png;base64," + f.Photo;
                    }
                }
            }
        }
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

    handleDataPartenzaLettureChange(event) {
        this.filtroDataPartenzaLettureInput = event.detail.value || "";
    }

    handleDataFineLettureChange(event) {
        this.filtroDataFineLettureInput = event.detail.value || "";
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

    validateDate(event) {
        try {
            let dataFromValueFormatted = new Date(new Date(this.filtroDataPartenzaLettureInput).toDateString());
            let dataToValueFormatted = new Date(new Date(this.filtroDataFineLettureInput).toDateString());

            //Controllo se dataFrom supera dataTo
            if (!this.isEmpty(this.filtroDataPartenzaLettureInput) && !this.isEmpty(this.filtroDataFineLettureInput) && dataFromValueFormatted > dataToValueFormatted) {
                //toast errore
                this.showToast("Attenzione", "La data di partenza non può essere successiva alla data di fine", "warning");
                return false;
            }
            return true;
        } catch (error) {
            console.error(error.message);
        }
    }

    handleRowPerPage(event) {
        console.log("handleRowPerPage");
        this.rowPerPageRender = event.detail.value;
        this.numberOfRows = Number(event.detail.value);
        this.page = 1;
        let dataTemp = [];
        if (this.data) {
            this.paginationHelper();
            if (this.numberOfRows <= this.dataToDisplay.length) {
                this.disableNext = false;
            }
        }
    }

    searchData() {
        try {
            this.noRecordFound = false;
            this.flagShowTable = false;
            let execute = true;
            if (this.selectedCA == null) {
                this.CAfilterClass = "slds-has-error";
                this.messCANonCompilato = "Scegli un Conto Contrattuale";
                execute = false;
            }

            if (this.isEmpty(this.selectedContract)) {
                this.contractFilterClass = "slds-has-error";
                this.messContractNonCompilato = "Scegli un Contratto";
                execute = false;
            }
            execute = execute && this.validateDate();
            if (execute) {
                this.showSpinner = true;
                getLetture({
                    contractCode: this.selectedContract,
                    startingDate: this.filtroDataPartenzaLettureInput,
                    endingDate: this.filtroDataFineLettureInput
                })
                    .then((resp) => {
                        if (resp.Status == undefined) {
                            this.showToast("Attenzione", "Si è verificato un errore con i sistemi richiamati.", "warning");
                            this.showSpinner = false;
                            return;
                        }
                        if (resp.Status != "OK") {
                            this.noRecordFound = true;
                            if (!this.isEmpty(resp.error.Message)) {
                                this.showToast("Attenzione", resp.error.Message, "warning");
                            } else {
                                this.showToast("Attenzione", "Non è stato possibile recuperare i dati", "warning");
                            }
                        } else {
                            this.showAllarme = resp.isNowInAlarm;
                            for (var i in resp.readings) {
                                resp.readings[i].isInAlarm = Boolean(resp.readings[i].isInAlarm);
                                resp.readings[i].iconName = resp.readings[i].isInAlarm ? "utility:notification" : null;
                                resp.readings[i].iconVariant = resp.readings[i].isInAlarm ? "success" : null;
                                if (resp.readings[i].photos != undefined) {
                                    resp.readings[i].photoExist = !resp.readings[i].photos.length > 0;
                                } else {
                                    resp.readings[i].photoExist = true;
                                }
                                if (resp.readings[i]["readingDate"] != undefined) {
                                    resp.readings[i]["readingDate"] = resp.readings[i]["readingDate"].split(" ")[0];
                                    resp.readings[i]["readingDate"] = new Date(resp.readings[i]["readingDate"].split("-")[2], resp.readings[i]["readingDate"].split("-")[1] - 1, resp.readings[i]["readingDate"].split("-")[0]);
                                }
                            }
                            this.numeroRecord = resp.readings.length;
                            if (!this.numeroRecord > 0) {
                                this.showToast("Attenzione", "Non sono stati trovati dati", "warning");
                                this.noRecordFound = true;
                            }
                            if (this.numeroRecord !== undefined && this.numeroRecord !== 0) {
                                this.data = resp.readings;
                                this.flagShowTable = true;
                                this.paginationHelper();
                            } else {
                                this.flagShowTable = false;
                            }
                        }
                        this.showSpinner = false;
                    })
                    .catch((error) => {
                        console.error("Errore then: ", error.message);
                        console.error("Errore then: ", error);
                        this.showToast("Attenzione", "Si è verificato un errore con i sistemi richiamati.", "warning");
                        this.showSpinner = false;
                    });
            }
        } catch (error) {
            console.log("Errore non then: ", error.message);
        }
    }

    getFoto(event) {
        this.showSpinner = true;
        this.fotoAttuale.Name = event.target.innerText;
        getFoto({
            photoName: this.fotoAttuale.Name
        })
            .then((resp) => {
                if (resp.Status != "OK" || this.isEmpty(resp.Photo)) {
                    if (!this.isEmpty(resp.error.message)) {
                        this.showToast("Attenzione", resp.error.message, "warning");
                    } else {
                        this.showToast("Attenzione", "Non è stato possibile recuperare la foto", "warning");
                    }
                    this.showSpinner = false;
                } else {
                    this.fotoAttuale.base64 = resp.Photo;
                    this.fotoAttuale.Photo = "data:image/png;base64," + resp.Photo;
                    setTimeout(() => {
                        this.showFotoAttuale = true;
                        this.showSpinner = false;
                    }, 2000);
                    //this.showFotoAttuale = true;
                }
            })
            .catch((error) => {
                console.error("Errore then: ", error.message);
                console.error("Errore then: ", error);
                this.showSpinner = false;
            });
    }

    isEmpty(str) {
        return !str || str.trim().length === 0;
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

    goBack() {
        this.showFotoAttuale = false;
    }
}