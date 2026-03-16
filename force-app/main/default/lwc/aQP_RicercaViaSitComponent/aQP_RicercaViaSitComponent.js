import { LightningElement, api, track } from "lwc";
import getUbicazioneImpianto from "@salesforce/apex/AQP_RicercaViaSitController.getUbicazioneDettagliInfo";
//import getIndirizziInfo from "@salesforce/apex/AQP_RicercaViaSitController.getGPSIndirizzi";
import getIndirizziSapInfo from "@salesforce/apex/AQP_RicercaViaSitController.getIndirizziSap";
import getIndirizziInfo from "@salesforce/apexContinuation/AQP_SITRestIntegrationWS.GetGPSCoordinate";
import updateUbicazioneInfo from "@salesforce/apex/AQP_RicercaViaSitController.updateAddressInfo";
import updateStradarioSapInfo from "@salesforce/apex/AQP_RicercaViaSitController.updateStradarioInfo";
import associaInfoCentroide from "@salesforce/apex/AQP_RicercaViaSitController.associaCoordinateCentroide";
import associaInfoStradaDenominarsi from "@salesforce/apex/AQP_RicercaViaSitController.associaStradaDenominarsi";
import clearInfo from "@salesforce/apex/AQP_RicercaViaSitController.resetUbicazioniImpianto";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { updateRecord } from "lightning/uiRecordApi";

export default class AQP_RicercaViaSitComponent extends LightningElement {
    @api recordId;
    ubicazioneImpianto;
    provinciaInput;
    capInput;
    indirizzoInput;
    cittaInput;
    idStradaSap;

    //SearchSAP
    searchSapIndirizzo;
    searchSapCap;
    searchSapCivico;
    searchSapLocalità;
    searchSapProvincia;
    sapScelto = false;
    spinnersap = false;

    //SearchSIT
    searchSitIndirizzo;
    searchSitCap;
    searchSitCivico;
    searchSitLocalità;
    searchSitProvincia;
    sitScelto = false;
    spinnersit = false;

    comuneReparto;

    firstSearch = true;

    errorMessage;
    noResultSap = false;
    startSearch = true;
    noResultSapMessage;
    noResultSit = false;
    noResultSitMessage;
    sapAddressList = [];
    sitAddressList = [];

    columnStradario = [
        { label: "Città", fieldName: "citta", type: "text" },
        { label: "Via", fieldName: "via", type: "text" },
        { label: "Tratto", fieldName: "tratto", type: "text" },
        { label: "Codice Tratto", fieldName: "codiceTratto", type: "text" }
    ];

    columns = [
        { label: "Città", fieldName: "citta", type: "text" },
        { label: "Via", fieldName: "via", type: "text" },
        { label: "Provincia", fieldName: "provincia", type: "text" },
        { label: "Cap", fieldName: "cap", type: "text" },
        { label: "Frazione", fieldName: "frazione", type: "text" }
    ];
    sitSpinner = false;

    //*Dati Rastrelliera
    numeroCanneDisponibili;
    quantitaCanne;
    isRastrelliera;

    connectedCallback() {
        this.sitSpinner = true;
        getUbicazioneImpianto({ recordId: this.recordId })
            .then((response) => {
                console.log("responseUbicazioneImpianto: ", response);
                if (response) {
                    //Ricerca Via Principale
                    this.ubicazioneImpianto = response;
                    //this.provinciaInput = response.AQP_Provincia__c;
                    //this.capInput = response.AQP_CAP__c;
                    this.indirizzoInput = response.AQP_Via__c;
                    //  this.cittaInput = response.AQP_Localita__c;
                    //SAP
                    if (response.AQP_Stradario__c != null) {
                        this.sapScelto = true;
                    }

                    this.searchSapProvincia = response.AQP_Provincia__c;
                    this.searchSapCap = response.AQP_CAP__c;
                    this.searchSapIndirizzo = response.AQP_Via__c;
                    this.searchSapCivico = response.Civico__c;

                    //SIT

                    if (response.AQP_Latitudine__c != null && response.AQP_Longitutine__c != null) {
                        this.sitScelto = true;
                    }
                    this.searchSitProvincia = response.AQP_Provincia__c;
                    this.searchSitCap = response.AQP_CAP__c;
                    this.searchSitIndirizzo = response.AQP_Via__c+' '+response.Civico__c;

                    this.searchSitCivico = response.Civico__c;

                    //GESTIONE CITTA
                    if (response.AQP_Reparto__c !== null && response.AQP_Reparto__c !== undefined && response.AQP_Reparto__r.AQP_Comune__c !== null && response.AQP_Reparto__r.AQP_Comune__c !== undefined) {
                        this.searchSitLocalità = response.AQP_Reparto__r.AQP_Comune__c;
                        this.searchSapLocalità = response.AQP_Reparto__r.AQP_Comune__c;
                        this.comuneReparto = response.AQP_Reparto__r.AQP_Comune__c;
                    }

                    console.log("Ho popolato tutto");
                    // this.firstSearch = false;
                    this.sitSpinner = false;
                }
            })
            .catch((error) => {
                console.error("Errore: ", error.message);
                this.errorMessage = error.message;
                this.startSearch = false;
                this.sitSpinner = false;
            });
    }

    aggiornaFiltri() {
        //richiamo la connected
        this.connectedCallback();
    }

    recuperaVia() {
        this.errorMessage = null;
        this.noResultSap = false;
        this.noResultSapMessage = null;
        this.noResultSit = false;
        this.noResultSitMessage = null;
        this.sitAddressList = null;
        this.sitSpinner = true;
        try {
            //Ricerca per Indirizzo Comune Civico
            if (this.sapScelto === false) {
                //Ottengo i dati dai filtri di ricerca
                this.searchSapIndirizzo = this.template.querySelector('lightning-input[data-id="searchSapIndirizzoInput"]').value;
                //this.searchSapLocalità = this.template.querySelector('lightning-input[data-id="searchSapLocalitàInput"]').value;
                this.searchSapCivico = this.template.querySelector('lightning-input[data-id="searchSapCivicoInput"]').value;
                if (this.searchSapCivico !== undefined && this.searchSapCivico !== "" && this.searchSapIndirizzo !== undefined && this.searchSapIndirizzo !== "" && this.searchSapLocalità !== undefined) {
                    getIndirizziSapInfo({ indirizzo: this.searchSapIndirizzo, comune: this.searchSapLocalità, civico: this.searchSapCivico })
                        .then((sapResponse) => {
                            console.log("sapResponse: ", sapResponse);
                            if (sapResponse === "KO") {
                                this.noResultSap = true;
                                this.noResultSapMessage = "Nessun indirizzo trovato. Immettere una via alternativa usando i campi di ricerca";
                            } else {
                                let parsedSapResponse = JSON.parse(sapResponse);
                                console.log("Indirizzi SAP: ", parsedSapResponse);

                                //*SAP
                                let tempArray = [];
                                parsedSapResponse.forEach((element) => {
                                    let candAddress = {
                                        Id: element.Id,
                                        citta: element.citta,
                                        via: element.via,
                                        tratto: element.tratto,
                                        codiceTratto: element.codiceTratto
                                    };
                                    tempArray.push(candAddress);
                                    this.sapAddressList = tempArray;
                                });
                            }
                            this.spinnersap = true;
                            if (this.spinnersap && this.spinnersit) {
                                this.sitSpinner = false;
                                this.spinnersap = false;
                                this.spinnersit = false;
                            }
                        })
                        .catch((error) => {
                            console.error(error.message);
                            this.spinnersap = true;
                            if (this.spinnersap && this.spinnersit) {
                                this.sitSpinner = false;
                                this.spinnersap = false;
                                this.spinnersit = false;
                            }
                        });
                } else {
                    console.log("STO QUAAAAAAAAAAAAAAA");
                    this.noResultSap = true;
                    this.noResultSapMessage = "Dati inseriti non sufficienti. Inserire via e civico da ricercare e/o reparto";
                    this.startSearch = false;
                    this.spinnersap = true;
                    if (this.spinnersap && this.spinnersit) {
                        this.sitSpinner = false;
                        this.spinnersap = false;
                        this.spinnersit = false;
                    }
                }
            } else {
                console.log("Sap già scelto");
                this.startSearch = false;
                this.spinnersap = true;
                if (this.spinnersap && this.spinnersit) {
                    this.sitSpinner = false;
                    this.spinnersap = false;
                    this.spinnersit = false;
                }
            }

            if (this.sitScelto === false) {
                this.searchSitIndirizzo = this.template.querySelector('lightning-input[data-id="searchSitIndirizzoInput"]').value;
                console.log("searchSitInput: ", this.searchSitIndirizzo);
                console.log("searchSitInputLocalità: ", this.searchSitLocalità);
                // this.searchSitLocalità = this.template.querySelector('lightning-input[data-id="searchSitLocalitàInput"]').value;
                //  this.searchSitCivico = this.template.querySelector('lightning-input[data-id="searchSitCivicoInput"]').value;
                if (this.searchSitIndirizzo !== undefined && this.searchSitIndirizzo !== "" && this.searchSitLocalità !== undefined && this.searchSitLocalità !== "") {
                    getIndirizziInfo({ citta: this.searchSitLocalità, indirizzo: this.searchSitIndirizzo })
                        .then((sitResponse) => {
                            console.log("SITResponse: ", sitResponse);
                            let parsedSitResponse = JSON.parse(sitResponse);
                            let candidateList = parsedSitResponse.Candidates;

                            /* Deprecato
                            this.numeroCanneDisponibili = parsedSitResponse.Nr_Canne_Disponibili;
                            this.quantitaCanne = parsedSitResponse.Quantita_Canne;
                            this.isRastrelliera = parsedSitResponse.IsRastrelliera;*/

                            //*Indirizzi Risultanti
                            if (candidateList != null) {
                                let tempArray = [];
                                candidateList.forEach((element) => {
                                    let candAddress = {
                                        citta: element.Citta,
                                        via: element.Indirizzo,
                                        provincia: element.Provincia,
                                        cap: element.Cap,
                                        longitudine: element.X,
                                        latitudine: element.Y,
                                        frazione : element.Comune
                                    };
                                    tempArray.push(candAddress);
                                    this.sitAddressList = tempArray;
                                });
                            } else {
                                console.log("Sto nell else : ", parsedSitResponse.ErrorMessage);
                                this.noResultSit = true;
                                this.noResultSitMessage = "Nessun risultato trovato";
                            }
                            this.spinnersit = true;
                            if (this.spinnersap && this.spinnersit) {
                                this.sitSpinner = false;
                                this.spinnersap = false;
                                this.spinnersit = false; 
                            }
                        })
                        .catch((error) => {
                            console.log("Sto nel catch: ", error.message);
                            this.spinnersit = true;
                            if (this.spinnersap && this.spinnersit) {
                                this.sitSpinner = false;
                                this.spinnersap = false;
                                this.spinnersit = false;
                            }
                            this.noResultSit = true;
                            this.noResultSitMessage = "Errore durante il recupero dei dati: il server non ha risposto";
                        });
                } else {
                    this.spinnersit = true;
                    if (this.spinnersap && this.spinnersit) {
                        this.sitSpinner = false;
                        this.spinnersap = false;
                        this.spinnersit = false;
                    }
                    this.noResultSit = true;
                    this.noResultSitMessage = "Dati inseriti non sufficienti. Inserire via da ricercare e/o reparto";
                }
            } else {
                this.spinnersit = true;
                if (this.spinnersap && this.spinnersit) {
                    this.sitSpinner = false;
                    this.spinnersap = false;
                    this.spinnersit = false;
                }
                console.log("Sit già scelto");
                this.startSearch = false;
                this.sitSpinner = false;
            }
        } catch (error) {
            console.error(error.message);
            this.errorMessage = error.message;
            this.startSearch = false;
            this.spinnersit = true;
            if (this.spinnersap && this.spinnersit) {
                this.sitSpinner = false;
                this.spinnersap = false;
                this.spinnersit = false;
            }
        }
    }

    confermaVia() {
        try {
            this.sitSpinner = true;
            let tabellaSap = this.template.querySelector('[data-id="tabellaSap"]');
            if (tabellaSap !== null && tabellaSap.getSelectedRows()[0] !== null && tabellaSap.getSelectedRows()[0] !== undefined) {
                let selectedRecordSap = JSON.parse(JSON.stringify(this.template.querySelector('[data-id="tabellaSap"]').getSelectedRows()[0]));
                this.idStradaSap = selectedRecordSap.Id;
                this.sapScelto = true;

                let indirizzoRicercatoSap = this.searchSapIndirizzo + " " + this.searchSapCivico + "," + this.searchSapLocalità;
                updateStradarioSapInfo({ recordId: this.recordId, idStradario: selectedRecordSap.Id, indirizzoStradario: indirizzoRicercatoSap })
                    .then((updateResponseSap) => {
                        if (updateResponseSap) {
                            this.showToast("Eccellente", "Tratto via correttamente aggiornato", "success");
                            this.sapAddressList = [];
                        }
                    })
                    .catch((error) => {
                        this.showToast("Errore", "Errore durante l'aggiornamento dello stradario " + JSON.stringify(error.message), "error");
                        this.sapScelto = false;
                        this.sitSpinner = false;
                    });
            } else {
                this.showToast("Attenzione", "Nessun indirizzo stradario selezionato", "warning");
            }

            let tabellaSit = this.template.querySelector('[data-id="tabellaSit"]');
            //console.log("Scelta riga sit ", tabellaSit.getSelectedRows()[0]);
            if (tabellaSit != null && tabellaSit.getSelectedRows()[0] !== null && tabellaSit.getSelectedRows()[0] !== undefined) {
                let selectedRecordSit = JSON.parse(JSON.stringify(this.template.querySelector('[data-id="tabellaSit"]').getSelectedRows()[0]));
                let latitudineSit = selectedRecordSit.latitudine;
                let longitudineSit = selectedRecordSit.longitudine;
                this.sitScelto = true;

                let indirizzoRicercatoSit = this.searchSitIndirizzo + "," + this.searchSitLocalità;
                updateUbicazioneInfo({ recordId: this.recordId, latitudine: latitudineSit, longitudine: longitudineSit, indirizzoSit: indirizzoRicercatoSit })
                    .then((updateResponse) => {
                        if (updateResponse === true) {
                            this.showToast("Eccellente", "L'indirizzo e coordinate sono state aggiornate correttamente", "success");
                            this.sapAddressList = [];
                            this.sitAddressList = [];
                            this.startSearch = false;
                        } else {
                            this.showToast("Errore", "Errore durante l'aggiornamento delle coordinate", "error");
                        }
                    })
                    .catch((error) => {
                        this.showToast("Errore", "Errore durante l'aggiornamento delle coordinate" + JSON.stringify(error.message), "error");
                        this.sapScelto = false;
                        this.sitSpinner = false;
                    });
            } else {
                this.showToast("Attenzione", "Nessun indirizzo Sit selezionato", "warning");
            }

            //Update Page
            this.sitSpinner = false;
            updateRecord({ fields: { Id: this.recordId } });
        } catch (error) {
            this.showToast("Errore", "Errore durante l'aggiornamento delle coordinate: " + JSON.stringify(error.message), "error");
            this.sitSpinner = false;
            updateRecord({ fields: { Id: this.recordId } });
        }
    }

    resetFiltri() {
        this.sitSpinner = true;
        try {
            clearInfo({ recordId: this.recordId })
                .then((response) => {
                    if (response == true) {
                        //Update Page
                        updateRecord({ fields: { Id: this.recordId } });
                        this.showToast("Ottimo", "Stradario/Coordinate rimosse", "success");
                        location.reload();
                        //this.connectedCallback();
                    } else {
                        this.showToast("Attenzione", "Stradario/Coordinate non popolate", "info");
                    }
                    this.sitSpinner = false;
                })
                .catch((error) => {
                    console.error("Errore metodo resetFiltri: ", error.message);
                    this.sitSpinner = false;
                });
        } catch (error) {
            console.error("resetFiltri error: ", error.message);
            this.sitSpinner = false;
        }
    }

    associaCentroide() {
        console.log("Start associaCentroide");
        try {
            this.sitSpinner = true;
            associaInfoCentroide({ recordId: this.recordId })
                .then((response) => {
                    if (response === true) {
                        updateRecord({ fields: { Id: this.recordId } });
                        this.sitScelto = true;
                        this.showToast("Ottimo", "Coordinate del centroide associate correttamente", "success");
                    } else {
                        this.showToast("Attenzione", "Operazione non riuscita", "info");
                    }
                    this.sitSpinner = false;
                })
                .catch((error) => {
                    console.error("AssociaCentroide error: ", error.message);
                    this.showToast("Attenzione", "Operazione non riuscita", "info");
                    this.sitSpinner = false;
                });
        } catch (error) {
            console.error("AssociaCentroide error: ", error.message);
            this.sitSpinner = false;
        }
    }

    associaStradaDenominarsi() {
        console.log("Start associaStradaDenominarsi");
        try {
            this.sitSpinner = true;
            associaInfoStradaDenominarsi({ recordId: this.recordId, comuneReparto: this.comuneReparto }).then((response) => {
                if (response === "OK") {
                    updateRecord({ fields: { Id: this.recordId } });
                    this.sapScelto = true;
                    this.showToast("Ottimo", "Strada da denominarsi associata correttamente", "success");
                }
                //[START MOD RM 02/05/2024]  @Author:r.mauriello@almaviva.it @Description:BG-001206 CROSS - Obbligatorietà campo "Via4"
                else if (response === "Via4") {
                    this.showToast("Attenzione", "Per associare la strada da denominarsi è necessario inserire la Via4", "warning");
                }
                //[END MOD RM 02/05/2024]  @Author:r.mauriello@almaviva.it @Description:BG-001206 CROSS - Obbligatorietà campo "Via4"
                else if (response === "NO_STRADA") {
                    this.showToast("Attenzione", "Strada da denominarsi non trovata per il comune selezionato", "warning");
                } else {
                    this.showToast("Attenzione", "Operazione non riuscita", "info");
                }
                this.sitSpinner = false;
            });
        } catch (error) {
            console.error("Strada denominarsi error: ", error.message);
            this.showToast("Errore", "Operazione non riuscita", "error");
            this.sitSpinner = false;
        }
    }

    showToast(toastTitle, toastMessage, toastType) {
        const event = new ShowToastEvent({
            title: toastTitle,
            message: toastMessage,
            variant: toastType
        });
        this.dispatchEvent(event);
    }
}