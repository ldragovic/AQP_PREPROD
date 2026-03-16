import { LightningElement, api, track } from "lwc";
//import creaNuovaRichiesta from '@salesforce/apex/AQP_ApprovazioneLettereController.creaNuovaRichiesta';
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import getAllegati from "@salesforce/apex/AQP_ApprovazioneLettereController.getAllegati";
import save from "@salesforce/apex/AQP_ApprovazioneLettereController.save";

export default class AQP_ModalApprovazioneLettere extends LightningElement {
    @api richiestaSelected;
    @api typeOfOpenModal;
    @api isManager;
    @api recordId;
    @api sfdcFile;
    @api arco;
    @api isapprovatore;

    @track hideAll = false;
    @track showSpinner = false;
    showTableUno = false;
    showTableDue = false;
    // showApprovatoreAlternativo = false;
    titleSection1 = "Non ci sono allegati collegati a questo Case";
    titleSection2 = "Non sono presenti allegati";

    mockRecordId = "5007a00000QhqjWAAR";
    labelButton = "Cancel";

    hideIneraction = false;
    @track allegatiinseritiForDiff = [];
    @track allegatiNonInseriti;
    @track allegati;

    deleteList = [];
    insertList = [];

    isInViewModeOperatore = false;
    nameOfOperatore = "";

    get showApprovatoreAlternativo() {
        return this.richiestaSelected.AQP_Approvatore_Alternativo__c != undefined;
    }

    closeModal() {
        const closemodal = new CustomEvent("closemodal", {
            detail: {
                value: false,
                allegati: this.allegati
            }
        });
        this.dispatchEvent(closemodal);
    }

    retriveAllegati() {
        getAllegati({ caseId: this.recordId, approvazioneId: this.richiestaSelected.Id, arcoJSON: JSON.stringify(this.arco) })
            .then((result) => {
                if (result.esito == "OK") {
                    this.allegati = result.allegatiInseriti;
                    this.allegatiNonInseriti = result.allegatiNonInseriti;
                    if (this.allegatiNonInseriti.length > 0) {
                        this.showTableUno = true;
                        this.titleSection1 = "Allegati Disponibili";
                    }
                    if (this.allegati.length > 0) {
                        this.showTableDue = true;
                        this.titleSection2 = "Allegati Inseriti";
                    }

                    for (var i of this.allegatiNonInseriti) {
                        if (i.AQP_idDocumento__c && i.AQP_idFascicolo__c) {
                            i.key = i.AQP_idDocumento__c + "-" + i.AQP_idFascicolo__c;
                        } else {
                            i.key = i.AQP_idContentVersion__c;
                        }
                    }

                    for (var i of this.allegati) {
                        if (i.AQP_idDocumento__c && i.AQP_idFascicolo__c) {
                            i.key = i.AQP_idDocumento__c + "-" + i.AQP_idFascicolo__c;
                        } else {
                            i.key = i.AQP_idContentVersion__c;
                        }
                    }
                    this.allegatiinseritiForDiff = JSON.parse(JSON.stringify(this.allegati));
                }
                this.showSpinner = false;
                console.log(JSON.stringify(this.allegati));
                console.log(JSON.stringify(this.allegatiNonInseriti));
            })
            .catch((error) => {
                console.log(error.body.message);
                this.showToast("Errore!", error.body.message, "error");
                this.showSpinner = false;
            });
    }

    checkFileInput(event) {
        var key = event.target.dataset.targetId;
        var typeOfOperation = event.target.name;
        var value = event.target.checked;
        if (value == true) {
            if (typeOfOperation == "includi") {
                for (var item of this.allegatiNonInseriti) {
                    if (item.key == key) {
                        this.insertList.push(item);
                        break;
                    }
                }
            } else {
                for (var item of this.allegati) {
                    if (item.key == key) {
                        this.deleteList.push(item);
                        break;
                    }
                }
            }
        } else {
            for (var i in this.insertList) {
                if (this.insertList[i].key == key) {
                    this.insertList.splice(i, 1);
                    break;
                }
            }

            for (var i in this.deleteList) {
                if (this.deleteList[i].key == key) {
                    this.deleteList.splice(i, 1);
                    break;
                }
            }
        }
    }

    connectedCallback() {
        this.showSpinner = true;
        if (!this.richiestaSelected.AQP_Approvatore__c) {
            this.hideAll = true;
            this.showToast("Errore!", "Contattare l'amministratore per terminare le configurazione degli utenti", "error");
            this.showSpinner = false;
            this.closeModal();
        }
        if (!this.richiestaSelected.AQP_Approvatore__c) {
            this.hideAll = true;
            this.showToast("Errore!", "Contattare l'amministratore per terminare le configurazione degli utenti", "error");
            this.showSpinner = false;
            this.closeModal();
        }

        if (!this.recordId) {
            this.recordId = this.recordId;
        }
        this.retriveAllegati();
    }

    inptController(event) {
        this.richiestaSelected = JSON.parse(JSON.stringify(this.richiestaSelected));
        var apifieldToCange = event.target.dataset.targetId;
        this.richiestaSelected[apifieldToCange] = event.target.value;
    }

    submitDetails() {
        this.showSpinner = true;
        if (this.allegati.length == 0) {
            this.showToast("Attenzione!", "Selezionare almeno un allegato prima di proseguire", "error");
            this.showSpinner = false;
        } else {
            var flagFileChiusura = false;
            for (var all of this.allegati) {
                if (all.Name.indexOf("Lettera di Chiusura") >= 0 || all.Name.indexOf("Lettera:") >= 0) {
                    flagFileChiusura = true;
                    break;
                }
            }
            if (!flagFileChiusura) {
                this.showToast("Attenzione!", "Selezionare la lettera di chiusura", "error");
                this.showSpinner = false;
                return;
            }
            var deleteAllegati = [];
            const arr2Keys = new Set(this.allegati.map((item) => item["key"]));
            deleteAllegati = this.allegatiinseritiForDiff.filter((item) => !arr2Keys.has(item["key"]));

            save({
                jsonApprovazione: JSON.stringify(this.richiestaSelected),
                jsonAllegatiDelete: JSON.stringify(deleteAllegati),
                jsonallegatiInsert: JSON.stringify(this.allegati)
            })
                .then((result) => {
                    if (result == "OK") {
                        this.showToast("Operazione Riuscita!", "Hai allegato i file alla lettera correttamente", "success");
                        this.closeModal();
                    }
                    this.showSpinner = false;
                })
                .catch((error) => {
                    this.showToast("Attenzione!", error.body.message, "error");
                    this.showSpinner = false;
                });
        }
    }

    tableFileController(event) {
        var type = event.target.name;

        if (type == "includi") {
            this.showTableDue = true;
            for (var i in this.insertList) {
                this.allegati.push(this.insertList[i]);
            }

            for (var i in this.allegati) {
                for (var j in this.allegatiNonInseriti) {
                    if (this.allegati[i].key == this.allegatiNonInseriti[j].key) {
                        this.allegatiNonInseriti.splice(j, 1);
                    }
                }
            }

            this.titleSection2 = "Allegati Inseriti";
        } else {
            for (var i in this.deleteList) {
                this.allegatiNonInseriti.push(this.deleteList[i]);
            }

            for (var i in this.allegatiNonInseriti) {
                for (var j in this.allegati) {
                    if (this.allegati[j].key == this.allegatiNonInseriti[i].key) {
                        this.allegati.splice(j, 1);
                    }
                }
            }
        }

        this.showTableUno = this.allegatiNonInseriti.length > 0;
        this.showTableDue = this.allegati.length > 0;

        this.insertList = [];
        this.deleteList = [];
    }

    renderedCallback() {
        if (this.typeOfOpenModal == "preview") {
            this.template.querySelectorAll('[data-id="inputCanDisable"]').forEach((item) => {
                item.disabled = true;
            });

            this.template.querySelectorAll('[data-id="inputCanDisable-Manager"]').forEach((item) => {
                item.disabled = true;
            });

            this.hideIneraction = true;
            this.labelButton = "Close";
        } else if (this.typeOfOpenModal != "preview") {
            if (this.isapprovatore) {
                if (this.richiestaSelected.AQP_Stato_Richiesta__c != "In Approvazione" && this.richiestaSelected.AQP_Stato_Richiesta__c != "Aperto") {
                    this.hideIneraction = false;
                    this.labelButton = "Close";
                    this.template.querySelectorAll('[data-id="inputCanDisable"]').forEach((item) => {
                        item.disabled = true;
                    });
                }
            } else {
                this.template.querySelectorAll('[data-id="inputCanDisable-Manager"]').forEach((item) => {
                    item.disabled = true;
                });

                if (this.richiestaSelected.AQP_Stato_Richiesta__c != "Aperto") {
                    this.hideIneraction = true;
                    this.labelButton = "Close";
                }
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
}