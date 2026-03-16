import { LightningElement, api, track } from "lwc";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import getData from "@salesforce/apex/AQP_ApprovazioneLettereController.getData";
import creaNuovaRichiesta from "@salesforce/apex/AQP_ApprovazioneLettereController.creaNuovaRichiesta";
import mandaInApprovazione from "@salesforce/apex/AQP_ApprovazioneLettereController.mandaInApprovazione";
import getDocuments from "@salesforce/apexContinuation/aQP_DocumentiArcoController.getDocuments";
import deleteRichiesta from "@salesforce/apex/AQP_ApprovazioneLettereController.deleteRichiesta";
// import managerController from "@salesforce/apex/AQP_ApprovazioneLettereController.managerController";
import save from "@salesforce/apex/AQP_ApprovazioneLettereController.save";
// import getNewContentVersion from '@salesforce/apex/AQP_ApprovazioneLettereController.getNewContentVersion';
import signDocumentGeneration from "@salesforce/apex/AQP_ApprovazioneLettereController.signDocumentGeneration";

export default class AQP_ApprovazioneLettere extends LightningElement {
    @api recordId;

    listOfAPIToCheck = ["AQP_Destinatario__c", "AQP_Via_Destinatario__c", "AQP_Civico_Destinatario__c", "AQP_Citta_Destinatario__c", "AQP_CAP_Destinatario__c", "AQP_Provincia_Destinatario__c", "AQP_Nazione_Destinatario__c"];

    mockRecordId = "5007a00000QhqjWAAR";
    allegati = [];
    @track showSpinner = false;
    @track listOfRequest = [];
    @track isApprovatoreAlternativo = false;
    @track isGruppoCommerciale = false;
    mandaInApprovazioneView = false;
    alredyOpen = false;
    isManager = false;
    valueOfRDB = "";
    typeOfOpenModal = "";
    @track showModal = false;
    @track showTable = false;
    fullAction;
    @track richiestaSelected = {};
    showApprovazione = true;

    disableFormInvio = false;
    thereIsAnActiveLettera = false;
    @track workableReq = {};

    //allegati
    sfdcFile;
    arco;

    isGuest;
    user;

    isPec = false;
    isPosta = false;

    get optionsOfRadioButton() {
        return [
            { label: "PEC", value: "PEC" },
            { label: "Postalizzatore", value: "Postalizzatore" }
        ];
    }

    get isApprovatore() {
        return this.user.Id == this.workableReq.AQP_Approvatore__c || this.user.Id == this.workableReq.AQP_Approvatore_Alternativo__c;
    }

    refreshView() {
        getData({ recordId: this.recordId, isNewRichiesta: null, arcoJSON: JSON.stringify(this.arco) })
            .then((result) => {
                this.user = result.currentUser;
                this.listOfRequest = JSON.parse(JSON.stringify(result.listOfRequest));
                this.alredyOpen = result.alredyOpen;
                this.isManager = result.isManager;
                this.isGuest = result.isGuest;
                this.daInviare = result.daInviare;
                this.isApprovatoreAlternativo = result.isApprovatoreAlternativo;
                this.isGruppoCommerciale = result.isGruppoCommerciale;
                if (result.allegati) {
                    this.allegati = result.allegati.allegatiInseriti;
                }

                if (this.listOfRequest.length > 0) {
                    this.showTable = true;
                }
                this.showApprovazione = result.showApprovazione;
                this.modifyTheCriteriaOfVisibility(false);
                this.showSpinner = false;
            })
            .catch((error) => {
                console.log(error.message);
                this.showToast("Errore!", "contattare l'amministratore", "error");
                this.showSpinner = false;
            });
    }

    retriveData(valueOfNewRichiesta, arcoJSON) {
        getData({ recordId: this.recordId, isNewRichiesta: valueOfNewRichiesta, arcoJSON: JSON.stringify(arcoJSON) })
            .then((result) => {
                this.user = result.currentUser;
                this.listOfRequest = JSON.parse(JSON.stringify(result.listOfRequest));
                this.alredyOpen = result.alredyOpen;
                this.isManager = result.isManager;
                this.isGuest = result.isGuest;
                this.daInviare = result.daInviare;
                this.isApprovatoreAlternativo = result.isApprovatoreAlternativo;
                this.isGruppoCommerciale = result.isGruppoCommerciale;
                if (result.allegati) {
                    this.allegati = result.allegati.allegatiInseriti;
                }

                if (this.listOfRequest.length > 0) {
                    this.showTable = true;
                }
                this.showApprovazione = result.showApprovazione;
                this.modifyTheCriteriaOfVisibility(true);
                this.showSpinner = false;
            })
            .catch((error) => {
                console.log(error.message);
                this.showToast("Errore!", "contattare l'amministratore", "error");
                this.showSpinner = false;
            });
    }

    connectedCallback() {
        try {
            // debbuger;
            this.showSpinner = true;
            // console.log(this.showTable);

            getDocuments({ caseId: this.recordId })
                .then((response) => {
                    if (response.result) {
                        if (response.result.code === "OK") {
                            this.arco = JSON.parse(JSON.stringify(response.listaDocumenti));
                        }
                    } else {
                        this.showToast("Attenzione!", "Non sono presenti file in ARCO", "warning");
                        this.showSpinner = false;
                    }
                    this.retriveData(false, this.arco);
                })
                .catch((error) => {
                    this.showToast("Errore!", error.body.message, "error");
                    this.showSpinner = false;
                });
        } catch (e) {
            console.log(e);
        }
    }

    deleteRichiestaControllerBtn(event) {
        this.showSpinner = true;
        var idOfRichiestaToDelete = event.target.name;
        deleteRichiesta({ caseId: this.recordId, idRichiesta: idOfRichiestaToDelete, arcoJSON: JSON.stringify(this.arco) })
            .then((result) => {
                this.user = result.currentUser;
                this.listOfRequest = JSON.parse(JSON.stringify(result.listOfRequest));
                this.alredyOpen = result.alredyOpen;
                this.isManager = result.isManager;
                this.isGuest = result.isGuest;

                if (this.listOfRequest.length > 0) {
                    this.showTable = true;
                } else {
                    this.showTable = false;
                }

                this.modifyTheCriteriaOfVisibility(false);
                this.showSpinner = false;
            })
            .catch((error) => {
                console.log(error.message);
                this.showToast("Errore!", "contattare l'amministratore", "error");
                this.showSpinner = false;
            });
    }

    saveApexFunction(nameOfOperation) {
        save({
            jsonApprovazione: JSON.stringify(this.workableReq),
            jsonAllegatiDelete: JSON.stringify([]),
            jsonallegatiInsert: JSON.stringify([]),
            operation: nameOfOperation
        })
            .then((result) => {
                if (result == "OK") {
                    console.log("Ok");
                    this.showSpinner = false;
                    //this.retriveData(false, this.arco);
                    this.refreshView();
                }
            })
            .catch((error) => {
                this.showToast("Attenzione!", error.body.message, "error");
            });
    }

    inptController(event) {
        var apifieldToCange = event.target.dataset.targetId;
        this.workableReq[apifieldToCange] = event.target.value;
        this.saveApexFunction();
    }

    showModalController(event) {
        this.typeOfOpenModal = event.target.name;
        this.showSpinner = true;
        if (this.typeOfOpenModal == "insert") {
            creaNuovaRichiesta({ recordId: this.recordId, arcoJSON: JSON.stringify(this.arco) })
                .then((result) => {
                    this.richiestaSelected = result.newRichiesta;
                    this.valueOfRDB = result.newRichiesta.AQP_Modalita_Invio_Allegati__c;
                    this.listOfRequest = JSON.parse(JSON.stringify(result.listOfRequest));
                    this.alredyOpen = result.alredyOpen;
                    this.isManager = result.isManager;
                    this.modifyTheCriteriaOfVisibility(true);
                    this.showSpinner = false;
                    if (this.listOfRequest.length > 0) {
                        this.showTable = true;
                    }
                })
                .catch((error) => {
                    console.log(error.message);
                    this.showToast("Errore!", "contattare l'amministratore", "error");
                    this.showSpinner = false;
                });
        } else {
            var itemId = event.target.id.split("-")[0];
            for (var item of this.listOfRequest) {
                if (item.Id == itemId) {
                    this.richiestaSelected = item;
                    this.richiestaSelected.isManager = this.isManager;
                    this.richiestaSelected.isApprovatoreAlternativo = this.isApprovatoreAlternativo;
                }
            }
            this.showModal = true;
        }
    }

    callModalInEditMode() {
        this.typeOfOpenModal = "edit";
        this.showModal = true;
    }

    managarControllerBtn(event) {
        var typeOfAction = event.target.name;
        this.showSpinner = true;
        console.log("typeOfAction: " + typeOfAction);
        if (typeOfAction == "Non Approvare") {
            if (!this.workableReq.AQP_Note_Approvatore__c) {
                this.showToast("Attenzione!", "Inserire le Note Approvatore prima di annullare la richiesta", "error");
                this.showSpinner = false;
                return;
            }
            this.workableReq.AQP_Stato_Richiesta__c = "Annullata";
            this.saveApexFunction(typeOfAction);
            //this.refreshView();

            //this.retriveData(false, this.arco);
            //this.showSpinner = false;
            return;
        } else if (typeOfAction == "Approva") {
            this.workableReq.AQP_Stato_Richiesta__c = "Da Inviare";
            this.workableReq.AQP_Stato_Integrazione__c = "";
            this.workableReq.AQP_Userthatsign__c = this.user.Id;
            console.log("AQP_Stato_Richiesta__c: " + this.workableReq.AQP_Stato_Richiesta__c);
            console.log("AQP_Userthatsign__c: " + this.user.Id);
            console.log("typeOfAction: " + typeOfAction);

            this.saveApexFunction(typeOfAction);
            this.modifyTheCriteriaOfVisibility(false);
            //            this.refreshView();
            //this.retriveData(false, this.arco);
            return;
        } else if (typeOfAction == "Invia") {
            if (this.workableReq.AQP_Stato_Richiesta__c != "Da Inviare") {
                this.showToast("Attenzione!", "Bisogna approvare la richiesta per poter inviare la lettera", "error");
                this.showSpinner = false;
                return;
            } else {
                this.workableReq.AQP_Userthatsign__c = this.user.Id;
                this.workableReq.AQP_Stato_Integrazione__c = "Da Inviare";
                this.workableReq.AQP_Stato_Richiesta__c = "Approvata";
            }
        } else if (typeOfAction == "Approva ed Invia") {
            var thereisAnError = this.checkError();
            if (thereisAnError) {
                this.showSpinner = false;
                return;
            } else {
                this.workableReq.AQP_Userthatsign__c = this.user.Id;
                this.workableReq.AQP_Stato_Richiesta__c = "Approvata";
                this.workableReq.AQP_Stato_Integrazione__c = "Da Inviare";
            }
        }
        //else if (typeOfAction == "Non Approvare") {
        //     this.saveApexFunction(typeOfAction);
        // }

        if (typeOfAction == "Approva ed Invia" || typeOfAction == "Invia") {
            console.log("prima di signDoc");
            signDocumentGeneration({ caseId: this.recordId, appId: this.workableReq.Id, arcoJSON: JSON.stringify(this.arco), userThatSign: this.user.Id })
                .then((result) => {
                    this.listOfRequest = JSON.parse(JSON.stringify(result.listOfRequest));
                    this.alredyOpen = result.alredyOpen;
                    this.isManager = result.isManager;
                    this.modifyTheCriteriaOfVisibility(true);
                    this.showSpinner = false;
                })
                .catch((error) => {
                    console.log(error.message);
                    this.showToast("Errore!", "Operazione Fallita", "error");
                    this.showSpinner = false;
                });
        }
    }

    radioButtonCTRL(event, value) {
        if (value) {
            this.valueOfRDB = value;
        } else {
            this.valueOfRDB = event.target.value;
        }

        if (this.valueOfRDB == "PEC") {
            this.isPosta = false;
            this.isPec = true;
        } else {
            this.isPosta = true;
            this.isPec = false;
        }

        this.workableReq.AQP_Modalita_Invio_Allegati__c = this.valueOfRDB;
        this.saveApexFunction();
    }

    modifyTheCriteriaOfVisibility(notSkipSaveFunction) {
        for (var i in this.listOfRequest) {
            this.listOfRequest[i].isGruppoCommerciale = this.isGruppoCommerciale;
            this.listOfRequest[i].onlyShow = this.isGuest;

            if (!this.listOfRequest[i].AQP_Approvatore__c) {
                this.listOfRequest[i].showUsers = false;
            } else {
                this.listOfRequest[i].showUsers = true;
            }
            //[START MOD 12/12/2023] @Author: Carmine Calvanese @Description:Separazione variabile di visualizzazione dell'utente
            if (!this.listOfRequest[i].AQP_Approvatore_Alternativo__c) {
                this.listOfRequest[i].showAlternativo = false;
            } else {
                this.listOfRequest[i].showAlternativo = true;
            }
            //[END MOD 12/12/2023] @Author: Carmine Calvanese @Description:Separazione variabile di visualizzazione dell'utente

            if (this.listOfRequest[i].AQP_Stato_Richiesta__c == "In Approvazione") {
                this.listOfRequest[i].isNotApprovazione = false;
            } else {
                this.listOfRequest[i].isNotApprovazione = true;
            }
            this.disableFormInvio = this.isManager == false && this.isApprovatoreAlternativo == false && (this.listOfRequest[i].AQP_Stato_Richiesta__c == "In Approvazione" || this.listOfRequest[i].AQP_Stato_Richiesta__c == "Da Inviare");
            this.thereIsAnActiveLettera = (this.isManager == true || this.isApprovatoreAlternativo == true) && (this.listOfRequest[i].AQP_Stato_Richiesta__c == "In Approvazione" || this.listOfRequest[i].AQP_Stato_Richiesta__c == "Da Inviare");
            console.log("this.isManager:" + this.isManager);
            console.log("this.isApprovatoreAlternativo:" + this.isApprovatoreAlternativo);
            console.log("this.listOfRequest[i].AQP_Stato_Richiesta__c:" + this.listOfRequest[i].AQP_Stato_Richiesta__c);
            console.log("this.thereIsAnActiveLettera:" + this.thereIsAnActiveLettera);
            if (this.listOfRequest[i].AQP_Stato_Richiesta__c == "Annullata" || this.listOfRequest[i].AQP_Stato_Richiesta__c == "Approvata" || this.listOfRequest[i].AQP_Stato_Richiesta__c == "Firma Documenti In Corso") {
                this.listOfRequest[i].isAnnullata = true;
                this.listOfRequest[i].fullAction = false;
                this.listOfRequest[i].onlyShow = false;
            } else {
                this.listOfRequest[i].isAnnullata = false;
                this.listOfRequest[i].fullAction = !this.isGuest;
            }

            //[START MOD 11/12/2023] @Author: Carmine Calvanese @Description:
            if (this.listOfRequest[i].AQP_Stato_Richiesta__c == "Approvata" || this.listOfRequest[i].AQP_Stato_Richiesta__c == "Firma Documenti In Corso" || this.listOfRequest[i].AQP_Stato_Richiesta__c == "Da Inviare") {
                this.listOfRequest[i].Approvazione = "Si";
                this.workableReq = this.listOfRequest[i];
                this.disableFormInvio = true;
            } else if (this.listOfRequest[i].AQP_Stato_Richiesta__c != "Approvata") {
                this.listOfRequest[i].Approvazione = "No";
                // if (this.listOfRequest[i].AQP_Stato_Richiesta__c != "Annullata" && this.listOfRequest[i].AQP_Stato_Richiesta__c != "Da Inviare")
                if (this.listOfRequest[i].AQP_Stato_Richiesta__c != "Annullata") {
                    this.workableReq = this.listOfRequest[i];
                    if (this.listOfRequest[i].AQP_Stato_Richiesta__c == "Aperto" && this.user.Id == this.listOfRequest[i].AQP_Operatore__c) {
                        //   this.mandaInApprovazioneView = this.isManager == false && this.isGuest == false && this.listOfRequest[i].AQP_Stato_Richiesta__c != "In Approvazione" ? true : false;
                        this.mandaInApprovazioneView = true;
                    }
                }
                //[END MOD 11/12/2023] @Author: Carmine Calvanese @Description:
            }
        }

        if (this.workableReq.AQP_Modalita_Invio_Allegati__c && notSkipSaveFunction) {
            this.radioButtonCTRL(undefined, this.workableReq.AQP_Modalita_Invio_Allegati__c);
        }
    }

    checkError() {
        var thereIsAError = false;
        if (!this.workableReq.AQP_Modalita_Invio_Allegati__c) {
            this.showToast("Attenzione!", "Prima di proseguire seleziona la modalità di invio della lettera", "error");
            thereIsAError = true;
        } else if (this.allegati.length == 0) {
            this.showToast("Attenzione!", "Prima di proseguire bisogna allegare almeno un file alla richiesta", "error");
            thereIsAError = true;
        } else {
            if (this.workableReq.AQP_Modalita_Invio_Allegati__c == "Postalizzatore") {
                var errorApi;
                for (var api of this.listOfAPIToCheck) {
                    if (!this.workableReq[api]) {
                        errorApi = api;
                        break;
                    }
                }

                if (errorApi) {
                    this.showToast("Attenzione!", "Compilare i campi", "error");
                    thereIsAError = true;
                }
            } else if (this.workableReq.AQP_Modalita_Invio_Allegati__c == "PEC") {
                if (!this.workableReq.AQP_Indirizzo_Email_PEC__c) {
                    this.showToast("Attenzione!", "Compilare i campi", "error");
                    thereIsAError = true;
                }
            }
        }
        return thereIsAError;
    }

    mandaInApprovazione() {
        this.showSpinner = true;
        var thereIsAError = this.checkError();
        if (thereIsAError == false) {
            mandaInApprovazione({ recordId: this.recordId, aprvLettera: JSON.stringify(this.workableReq), arcoJSON: JSON.stringify(this.arco) })
                .then((result) => {
                    this.listOfRequest = JSON.parse(JSON.stringify(result.listOfRequest));
                    this.alredyOpen = result.alredyOpen;
                    this.isManager = result.isManager;
                    this.modifyTheCriteriaOfVisibility(true);
                    this.showSpinner = false;
                    this.mandaInApprovazioneView = false;
                })
                .catch((error) => {
                    console.log(error.message);
                    this.showToast("Errore!", "Operazione Fallita", "error");
                    this.showSpinner = false;
                });
        } else {
            this.showSpinner = false;
        }
    }

    handleCloseModal(event) {
        this.showModal = event.detail.value;
        this.allegati = event.detail.allegati;
        this.retriveData();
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