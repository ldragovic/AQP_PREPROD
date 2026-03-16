import { LightningElement, api, wire } from "lwc";
import getDocuments from "@salesforce/apexContinuation/aQP_DocumentiArcoController.getDocuments";
import getInfo from "@salesforce/apex/aQP_DocumentiArcoController.getInfo";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import arcoLinkDelete from "@salesforce/label/c.Arco_Delete";
import arcoLinkPreview from "@salesforce/label/c.Arco_Preview";
import arcoGestAllegati from "@salesforce/label/c.Arco_GestFascicolo";
import isCommunityUser from "@salesforce/apex/aQP_DocumentiArcoController.isCommunityUser";
import getDocumentoArco from "@salesforce/apex/aQP_DocumentiArcoController.getDocumentoArco";

export default class AQP_DocumentiARCO extends LightningElement {
    _recordId;
    @api set recordId(value) {
        this._recordId = value;
    }
    get recordId() {
        return this._recordId;
    }
    nomeUtente;
    ticketId;
    flagModalFasc = false;
    flagShowTable = true;
    //Attr Documenti
    data = [];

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
    pageData = [];
    //Fine Attr Paginazione

    //[START MOD] f.citro - controllo profilo community
    communityProfileName = "Sportello Comunale";
    isCommunityProfile;
    //[END MOD] f.citro - controllo profilo community

    connectedCallback() {
        //Do Init
        //[START MOD] f.citro - controllo profilo community
        this.isCommunityUser();
        //[END MOD] f.citro - controllo profilo community
        this.getInfos();
        this.retrieveDocuments();
    }

    //[START MOD] f.citro - controllo profilo community / download allegato Arco
    isCommunityUser() {
        try {
            isCommunityUser({ communityProfileName: this.communityProfileName })
                .then((isCommunityProfile) => {
                    console.log("isCommunityProfile:", isCommunityProfile);
                    this.isCommunityProfile = isCommunityProfile;
                })
                .catch((error) => {
                    this.message = "Errore durante la chiamata: " + error.body.message;
                    this.isError = true;
                });
        } catch (error) {
            console.error("Errore nel recupero del profilo utente:", error);
            return false;
        }
    }

    downloadDocumentoArco(event) {
        console.log("downloadDocumentoArco - INIT");
        let idFascicolo = event.currentTarget.dataset.idFascicolo;
        let idDocumento = event.currentTarget.dataset.idDocumento;
        let titoloDocumento = event.currentTarget.dataset.titoloDocumento;

        getDocumentoArco({ IdFascicolo: idFascicolo, IdDocumento: idDocumento })
            .then((result) => {
                if (result !== null) {
                    let parsedResult = JSON.parse(result);
                    this.downloadFile(parsedResult.File, parsedResult.FileName);
                } else {
                    console.log("ERROR");
                }
            })
            .catch((error) => {
                this.message = "Errore durante la chiamata: " + error.body.message;
                this.isError = true;
            });
    }

    downloadFile(blobData, fileName) {
        var fileExtension = fileName.split(".").pop();
        let element = document.createElement("a");
        element.setAttribute("href", "data:" + this.mimeTypes[fileExtension] + ";base64," + blobData);
        element.setAttribute("download", fileName);
        element.style.display = "none";
        document.body.appendChild(element);
        element.click();
        document.body.removeChild(element);
    }

    mimeTypes = {
        pdf: "application/pdf",
        doc: "application/msword",
        docx: "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
        xls: "application/vnd.ms-excel",
        xlsx: "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
        ppt: "application/vnd.ms-powerpoint",
        pptx: "application/vnd.openxmlformats-officedocument.presentationml.presentation",
        txt: "text/plain",
        csv: "text/csv",
        rtf: "application/rtf",
        odt: "application/vnd.oasis.opendocument.text",
        ods: "application/vnd.oasis.opendocument.spreadsheet",

        jpg: "image/jpeg",
        jpeg: "image/jpeg",
        png: "image/png",
        gif: "image/gif",
        bmp: "image/bmp",
        webp: "image/webp",
        svg: "image/svg+xml",
        ico: "image/x-icon",

        mp3: "audio/mpeg",
        wav: "audio/wav",
        ogg: "audio/ogg",

        mp4: "video/mp4",
        mov: "video/quicktime",
        avi: "video/x-msvideo",
        webm: "video/webm",
        mkv: "video/x-matroska",

        zip: "application/zip",
        rar: "application/vnd.rar",
        tar: "application/x-tar",
        gz: "application/gzip",

        html: "text/html",
        css: "text/css",
        js: "application/javascript",
        json: "application/json",
        xml: "application/xml"
    };

    getInfos(event) {
        getInfo({ caseId: this.recordId })
            .then((response) => {
                this.nomeUtente = response.nomeUtente;
                this.ticketId = response.ticketId;
                console.log("response : " + JSON.stringify(response));
            })
            .catch((error) => {
                console.error("Errore: ", error.message);
            });
    }

    retrieveDocuments(event) {
        if (this.recordId == undefined) {
            this.recordId = "123";
        }
        getDocuments({ caseId: this.recordId })
            .then((response) => {
                console.log("Documenti: ", response);
                if (this.isObjectEmpty(response)) {
                    this.flagShowTable = false;
                    this.showToast("Recupero Documenti", "Si è verificato un problema durante il recupero dei documenti", "error");
                    return;
                }
                if (response.result.code === "OK") {
                    this.data = response.listaDocumenti;
                    this.flagShowTable = this.data.length > 0;
                    this.numeroRecord = response.listaDocumenti.length;

                    for (var doc of this.data) {
                        doc.key = doc.idFascicolo + "-" + doc.idDocumento;
                    }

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
                        maxIndexData = maxIndexData > this.data.length ? this.data.length : maxIndexData;
                        for (i; i < maxIndexData; i++) {
                            this.pageData.push(this.data[i]);
                        }
                    }
                } else {
                    this.showToast("Recupero Documenti", response.result.message, "error");
                    this.flagShowTable = false;
                }
            })
            .catch((error) => {
                this.showToast("Recupero Documenti", "Impossibile richiamare il servizio", "error");
                console.error("Errore: ", error.message);
            });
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
            maxIndexData = maxIndexData > this.data.length ? this.data.length : maxIndexData;
            this.pageData = [];
            for (i; i < maxIndexData; i++) {
                this.pageData.push(this.data[i]);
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
            maxIndexData = maxIndexData > this.data.length ? this.data.length : maxIndexData;
            this.pageData = [];
            for (i; i < maxIndexData; i++) {
                this.pageData.push(this.data[i]);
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
            maxIndexData = maxIndexData > this.data.length ? this.data.length : maxIndexData;
            this.pageData = [];
            for (i; i < maxIndexData; i++) {
                this.pageData.push(this.data[i]);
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

    previewDocument(event) {
        var keyDoc = event.currentTarget.dataset.id;
        var IdFascicolo = keyDoc.split("-")[0];
        var IdDoc = keyDoc.split("-")[1];
        var stringToEncode = "ticket=" + this.ticketId + "#utente=" + this.nomeUtente + "#idFascicolo=" + IdFascicolo + "#idDoc=" + IdDoc;
        var linkPreview = arcoLinkPreview + btoa(stringToEncode);
        //window.open(linkPreview, "_blank");
        let a = document.createElement("a");
        a.href = linkPreview;
        a.download = linkPreview;
        a.target = "_blank";
        a.click();
        navigator.clipboard.writeText(linkPreview);
        this.showToast("", "Il link del documento è stato copiato. Incollarlo nell'url per scaricarlo.", "success");
    }

    deleteDocument(event) {
        var keyDoc = event.currentTarget.dataset.id;
        var IdFascicolo = keyDoc.split("-")[0];
        var IdDoc = keyDoc.split("-")[1];
        var stringToEncode = "ticket=" + this.ticketId + "#utente=" + this.nomeUtente + "#idFascicolo=" + IdFascicolo + "#idDoc=" + IdDoc;
        var linkDel = arcoLinkDelete + btoa(stringToEncode);
        window.open(linkDel, "_blank");
    }

    openGenFasc(event) {
        var stringToEncode = "ticket=" + this.ticketId + "#utente=" + this.nomeUtente + "#funzione=I";
        var linkPreview = arcoGestAllegati + btoa(stringToEncode);
        console.log(linkPreview);
        window.open(linkPreview, "_blank");
    }

    openGestAllegati(event) {
        var stringToEncode = "ticket=" + this.ticketId + "#utente=" + this.nomeUtente + "#funzione=E";
        var linkPreview = arcoGestAllegati + btoa(stringToEncode);
        console.log(linkPreview);
        window.open(linkPreview, "_blank");
    }

    isObjectEmpty(objectName) {
        return Object.keys(objectName).length === 0;
    }
}