import { LightningElement, api, track } from "lwc";
import getEsitoGeoCall from "@salesforce/apex/aQP_Changes_Apex.getEsitoGeoCall";
import getIndirizzi from "@salesforce/apex/aQP_Changes_Apex.getIndirizzi";


export default class AQP_Changes extends LightningElement {
    _recordId;
    @api set recordId(value) {
        this._recordId = value;
    }
    get recordId() {
        return this._recordId;
    }
    listaCampi = [];
    @track ubicazioniFognaMap = [];
    activeSections = [];
    activeSectionsFields = [];
    showSpinner = true;
    showListCampiModificati = false;
    showListUbiModificate = false;
    showList = false;
    ubicazioniFognaJSON = [];
    codiciTrattoViaSet =  new Set();
    connectedCallback() {
        getEsitoGeoCall({ caseId: this.recordId })
            .then((res) => {
                var request = JSON.parse(res.AQP_Request__c);
                this.ubicazioniFognaJSON = JSON.parse(res.AQP_Ubicazione_Fogna_JSON__c);
                var keysList = res.AQP_Changes__c.split(";");
                var listToShow = [];
                var ubiListToCheck = [];
                const ubiMapToShow = new Map();
                for (var k of keysList) {
                    // ciclo tutti i changes
                    if (k.includes("#")) {
                        // intercetto le ubicazioni e le aggiungo ubiListToCheck
                        const objUbiTemp = {};
                        const ubiSplit = k.split("#");
                        objUbiTemp.idUbicazione = ubiSplit[0];
                        objUbiTemp.campoUbicazione = ubiSplit[1];
                        ubiListToCheck.push(objUbiTemp);
                    } else if (k !== undefined || k !== "") {
                        // intercetto i campi modificati
                        //Inizio -Gestione Campi Modificati
                        const objTemp = {};
                        objTemp.label = k;
                        if (!request[k]) {
                            objTemp.value = request.Appuntamento[k];
                            if (k === "VIA_ACQUA") {
                                objTemp.value = res.AQP_Via_Acqua_Descrizione__c;
                            }
                            if (k === "VIA_EDIFICIO") {
                                objTemp.value = res.AQP_Via_Edificio_Descrizione__c;
                            }
                            if(k === "TIPO_SCARICO"){
                                objTemp.value = request.Appuntamento['TTIPO_SCARICO'];
                            }
                        } else {
                            objTemp.value = request[k];
                        }
                        listToShow.push(objTemp);
                        this.showListCampiModificati = true;
                        //Fine -Gestione Campi Modificati
                    }
                }
                // Inizio -Gestione Ubicazioni Fogna Modificate
                if (ubiListToCheck.length > 0) {
                    for (const ubi of ubiListToCheck) {
                        const objUbi = {};
                        if (ubiMapToShow.has(ubi.idUbicazione)) {
                            objUbi.label = ubi.campoUbicazione;
                            objUbi.value = this.getFieldValueUbi(ubi.idUbicazione, ubi.campoUbicazione);
                            ubiMapToShow.get(ubi.idUbicazione).push(objUbi);
                        } else {
                            const listCampiMod = [];
                            objUbi.label = ubi.campoUbicazione;
                            objUbi.value = this.getFieldValueUbi(ubi.idUbicazione, ubi.campoUbicazione);
                            listCampiMod.push(objUbi);
                            ubiMapToShow.set(ubi.idUbicazione, listCampiMod);
                        }
                    }
                    for (let [key, value] of ubiMapToShow) {
                        this.ubicazioniFognaMap.push({ key: key, label: "Ubicazione Fogna: " + key, value: value });
                    }
                    if(this.codiciTrattoViaSet.size>0){
                        this.replaceCodiciTrattoVia();
                    }
                    this.showListUbiModificate = true;
                }
                // Fine -Gestione Ubicazioni Fogna Modificate
                this.listaCampi = listToShow;
                this.showSpinner = false;
                this.showList = this.showListCampiModificati || this.showListUbiModificate;
            })
            .catch((error) => {
                console.error("Errore: ", error.message);
                this.showSpinner = false;
            });
    }
    handleSectionToggle(event) {
        if (this.activeSections == event.target.name) {
            this.activeSections = [];
        } else {
            this.activeSections = [event.target.name];
        }
    }
    handleSectionToggleFields(event) {
        if (this.activeSectionsFields.length > 0) {
            this.activeSectionsFields = [];
        } else {
            this.activeSectionsFields = [event.target.name];
        }
    }
    getFieldValueUbi(idUbicazione, campoUbicazione) {
        for (const ubi of this.ubicazioniFognaJSON) {
            if (ubi.id_ubicazione === idUbicazione) {
                if (campoUbicazione === "VIA_FOGNA") {
                    if(!this.codiciTrattoViaSet.has(ubi[campoUbicazione.toLowerCase()])){
                        this.codiciTrattoViaSet.add(ubi[campoUbicazione.toLowerCase()]);
                    }
                }
                return ubi[campoUbicazione.toLowerCase()];
            }
        }
        return 'Valore non trovato';
    }
    replaceCodiciTrattoVia(){
        const arrayListCodiciTrattoVia = Array.from(this.codiciTrattoViaSet);
        getIndirizzi({ codiciTrattoViaList: arrayListCodiciTrattoVia })
            .then((results) => {
                for (let ubi of this.ubicazioniFognaMap) {
                    for(let field of ubi.value){
                        if(field.label === 'VIA_FOGNA'){
                            if(results[field.value]!= null){
                                field.value = results[field.value];
                            }
                        }
                    }
                }
            })
            .catch((error) => {
                console.log("#replaceCodiciTrattoVia -getIndirizzi error.message: ", error.message);
            });
    }
}