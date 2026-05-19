/**
 * Created by A.Musto on 19/06/2023.
 */

import { LightningElement, api, track, wire } from "lwc";
import { OmniscriptBaseMixin } from "vlocity_cmt/omniscriptBaseMixin";
import getAllMetadata from "@salesforce/apex/AQP_WizardAnagraficaController.getAllMetadata";

export default class AqpCustomAddressFieldLwc extends LightningElement {
    //variabili Input - Start
    @api accountType;
    //variabili Input - End
    /*@api rescity;
    @api resstreet; 
    @api rescountry;
    @api resprovince;
    @api respostalCode;

    @api fattcity;
    @api fattstreet;
    @api fattcountry;
    @api fattprovince;
    @api fattpostalCode;

    @api resLocalita;
    @api fattLocalita;
    @api resNumCivico;
    @api fattNumCivico;*/

    @track rescity;
    @track resstreet;
    @track rescountry;
    @track resprovince;
    @track respostalCode;
    @track resLocalita;
    @track resNumCivico;

    @track fattcity;
    @track fattstreet;
    @track fattcountry;
    @track fattprovince;
    @track fattpostalCode;
    @track fattLocalita;
    @track fattNumCivico;
    @track fattPresso; //[START MOD 15/01/2024] @Author:do.migliaccio@almaviva.it @Description: Aggiunta Presso

    showResidenza;
    isResidenzaDifferentFatturazione = false;
    @api showFatturazione;
    @api isca;

    regioniEstere = [];
    regioniEstereFatt = [];
    paesiEsteri = [];
    addressLabel;
    mapAddressResidenza = new Map();
    residenzaEstera = false;
    fatturazioneEstera = false;
    structuredRegioniEstere = [];
    regioneDisabled = true;
    regioneFattDisabled = true;
    //Variabile Output
    @track jsonAddress = {}; //che può essere Sede Legale o di Residenza
    @track jsonFatturazioneAddress = {};

    connectedCallback() {
        getAllMetadata()
            .then((result) => {
                //this.regioniEstere.push({ attributes: null, label: "--None--", validFor: [], value: "" });
                this.paesiEsteri.push({ attributes: null, label: "--None--", validFor: [], value: "" });
                var paeseExist = [];
                for (var i of result) {
                    if (this.structuredRegioniEstere[i.Sigla_Paese__c] == null) {
                        this.structuredRegioniEstere[i.Sigla_Paese__c] = {};
                        this.structuredRegioniEstere[i.Sigla_Paese__c].siglaPae = i.Sigla_Paese__c;
                        this.structuredRegioniEstere[i.Sigla_Paese__c].nomePae = i.Nome_Paese__c;
                        this.structuredRegioniEstere[i.Sigla_Paese__c].regioni = [];
                        var objtemp = {};
                        objtemp.nomeRegione = i.Nome_Regione__c;
                        objtemp.siglaRegione = i.Sigla_Regione__c;
                        this.structuredRegioniEstere[i.Sigla_Paese__c].regioni.push(objtemp);
                    } else {
                        var objtemp = {};
                        objtemp.nomeRegione = i.Nome_Regione__c;
                        objtemp.siglaRegione = i.Sigla_Regione__c;
                        this.structuredRegioniEstere[i.Sigla_Paese__c].regioni.push(objtemp);
                    }
                    if (paeseExist.indexOf(i.Sigla_Paese__c) == -1) {
                        paeseExist.push(i.Sigla_Paese__c);
                        this.paesiEsteri.push({ attributes: null, label: i.Nome_Paese__c, validFor: [], value: i.Sigla_Paese__c });
                    } else {
                        continue;
                    }

                    //this.regioniEstere.push({ attributes: null, label: i.Nome_Regione__c, validFor: [], value: i.Sigla_Regione__c });
                }
            })
            .catch((error) => {
                console.error("Errore nel recupero metadata:", error);
            });

        //[START MOD 11/12/2023] @Author:do.migliaccio@almaviva.it @Description:
        /*this.rescity = this.omniJsonData['newAccResidenzaCity'];
        this.resstreet = this.omniJsonData['newAccResidenzaStreet'];
        this.resprovince = this.omniJsonData['newAccResidenzaProvince'];
        this.respostalCode = this.omniJsonData['newAccResidenzaPostalCode'];
        this.rescountry = this.omniJsonData['newAccResidenzaCountry'];
        this.fattcity = this.omniJsonData['newAccFatturazioneCity'];
        this.fattstreet = this.omniJsonData['newAccFatturazioneStreet'];
        this.fattprovince = this.omniJsonData['newAccFatturazioneProvince'];
        this.fattpostalCode = this.omniJsonData['newAccFatturazionePostalCode'];
        this.fattcountry = this.omniJsonData['newAccFatturazioneCountry'];

        this.resNumCivico = this.omniJsonData['newAccresidenzaNcivico'];
        this.resLocalita = this.omniJsonData['newAccresidenzaLocalita'];
        this.fattNumCivico = this.omniJsonData['newAccfatturazioneNcivico'];
        this.fattLocalita = this.omniJsonData['newAccfatturazioneLocalita'];*/
        //[END MOD 11/12/2023] @Author:do.migliaccio@almaviva.it @Description:

        this.rescity = "";
        this.resstreet = "";
        this.resprovince = "";
        this.respostalCode = "";
        this.rescountry = "";
        this.fattcity = "";
        this.fattstreet = "";
        this.fattprovince = "";
        this.fattpostalCode = "";
        this.fattcountry = "";

        this.resNumCivico = "";
        this.resLocalita = "";
        this.fattNumCivico = "";
        this.fattLocalita = "";
        this.fattPresso = "";

        //this.showResidenza = this.accountType==='AQP_Privato';
        //this.showFatturazione = !this.showResidenza;

        this.addressLabel = this.accountType === "AQP_Privato" ? "Indirizzo Residenza" : "Indirizzo Sede Legale";
    }

    handleResidenzaChange(evt) {
        // Run code when account is created.
        console.log(evt);
        console.log(evt.detail);
        let countryCode;

        /*if(evt.detail.country.length===2){
            countryCode = evt.detail.country.toUpperCase();
        }else{
            countryCode = (evt.detail.country.toLowerCase()==='italy' || evt.detail.country.toLowerCase()==='italia')?'IT':'US';
        }*/
        if (evt.detail.country.toLowerCase() === "italy" || evt.detail.country.toLowerCase() === "italia") {
            countryCode = "IT";
        } else {
            countryCode = evt.detail.country;
        }
        this.mapAddressResidenza.set("Street", evt.detail.street);
        this.mapAddressResidenza.set("City", evt.detail.city);
        this.mapAddressResidenza.set("Country", countryCode);
        this.mapAddressResidenza.set("PostalCode", evt.detail.postalCode);
        this.mapAddressResidenza.set("Province", evt.detail.province);

        if (this.isResidenzaDifferentFatturazione) {
            this.rescity = evt.detail.city;
            this.resstreet = evt.detail.street != undefined ? evt.detail.street.replaceAll("\n", "") : evt.detail.street;
            this.resprovince = evt.detail.province;
            this.respostalCode = evt.detail.postalCode;
            this.rescountry = countryCode;
        } else {
            this.rescity = evt.detail.city;
            this.resstreet = evt.detail.street != undefined ? evt.detail.street.replaceAll("\n", "") : evt.detail.street;
            this.resprovince = evt.detail.province;
            this.respostalCode = evt.detail.postalCode;
            this.rescountry = countryCode;
            this.fattcity = evt.detail.city;
            this.fattstreet = evt.detail.street != undefined ? evt.detail.street.replaceAll("\n", "") : evt.detail.street;
            this.fattprovince = evt.detail.province;
            this.fattpostalCode = evt.detail.postalCode;
            this.fattcountry = countryCode;
        }
    }
    handleFatturazioneChange(evt) {
        console.log(evt);
        console.log(evt.detail);

        let countryCode;

        /*if(evt.detail.country.length===2){
            countryCode = evt.detail.country.toUpperCase();
        }else{
            countryCode = (evt.detail.country.toLowerCase()==='italy' || evt.detail.country.toLowerCase()==='italia')?'IT':'US';
        }*/
        if (evt.detail.country == "Italy" || evt.detail.country.toLowerCase() === "italia") {
            countryCode = "IT";
        } else {
            countryCode = evt.detail.country;
        }

        this.fattcity = evt.detail.city;
        this.fattstreet = evt.detail.street != undefined ? evt.detail.street.replaceAll("\n", "") : evt.detail.street;
        this.fattprovince = evt.detail.province;
        this.fattpostalCode = evt.detail.postalCode;
        this.fattcountry = countryCode;
    }

    handleChangeResidenzaNcivico(evt) {
        this.mapAddressResidenza.set("Ncivico", evt.detail.value);
        if (this.isResidenzaDifferentFatturazione) {
            this.resNumCivico = evt.detail.value;
            /*this.omniUpdateDataJson({
                "residenzaNcivico" : evt.detail.value
            });*/
        } else {
            this.resNumCivico = evt.detail.value;
            this.fattNumCivico = evt.detail.value;
            /*this.omniUpdateDataJson({
                "residenzaNcivico" : evt.detail.value,
                "fatturazioneNcivico" : evt.detail.value
            });*/
        }
    }

    handleChangeFatturazioneNcivico(evt) {
        this.fattNumCivico = evt.detail.value;
        /*this.omniUpdateDataJson({
            "fatturazioneNcivico" : evt.detail.value
        });*/
    }

    handleChangeFatturazionePresso(evt) {
        this.fattPresso = evt.detail.value;
    }

    handleChangeResidenzaLocalita(evt) {
        this.mapAddressResidenza.set("Localita", evt.detail.value);
        if (this.isResidenzaDifferentFatturazione) {
            this.resLocalita = evt.detail.value;
            /*this.omniUpdateDataJson({
                "residenzaLocalita" : evt.detail.value
            });*/
        } else {
            this.resLocalita = evt.detail.value;
            this.fattLocalita = evt.detail.value;
            /*this.omniUpdateDataJson({
                "residenzaLocalita" : evt.detail.value,
                "fatturazioneLocalita" : evt.detail.value
            });*/
        }
    }

    handleChangeFatturazioneLocalita(evt) {
        this.fattLocalita = evt.detail.value;
        /*this.omniUpdateDataJson({
            "fatturazioneLocalita" : evt.detail.value
        });*/
    }

    fillFatturazioneAddress(evt) {
        /* START MOD 21/12/2023 Author:a.musto@almaviva.it => se Indirizzo Residenza = Indirizzo Fatt inviare solo un indirizzo a SAP*/
        //this.isResidenzaDifferentFatturazione = !evt.target.checked;
        this.isResidenzaDifferentFatturazione = evt.target.checked;
        /* END MOD 21/12/2023 Author:a.musto@almaviva.it */
        this.showFatturazione = evt.target.checked;

        if (this.isResidenzaDifferentFatturazione) {
            this.jsonFatturazioneAddress = {};

            this.fattcity = "";
            this.fattstreet = "";
            this.fattprovince = "";
            this.fattpostalCode = "";
            this.fattcountry = "";
            this.fattNumCivico = "";
            this.fattLocalita = "";
            /*this.omniUpdateDataJson({
                "fatturazioneStreet" : (this.mapAddressResidenza.get('Street')!==undefined && this.mapAddressResidenza.get('Street')!==null)?this.mapAddressResidenza.get('Street'):'',
                "fatturazioneCity":(this.mapAddressResidenza.get('City')!==undefined && this.mapAddressResidenza.get('City')!==null)?this.mapAddressResidenza.get('City'):'',
                "fatturazioneCountry":(this.mapAddressResidenza.get('Country')!==undefined && this.mapAddressResidenza.get('Country')!==null)?this.mapAddressResidenza.get('Country'):'',
                "fatturazionePostalCode":(this.mapAddressResidenza.get('PostalCode')!==undefined && this.mapAddressResidenza.get('PostalCode')!==null)?this.mapAddressResidenza.get('PostalCode'):'',
                "fatturazioneProvince":(this.mapAddressResidenza.get('Province')!==undefined && this.mapAddressResidenza.get('Province')!==null)?this.mapAddressResidenza.get('Province'):'',
                "fatturazioneLocalita": (this.mapAddressResidenza.get('Localita')!==undefined && this.mapAddressResidenza.get('Localita')!==null)?this.mapAddressResidenza.get('Localita'):'',
                "fatturazioneNcivico": (this.mapAddressResidenza.get('Ncivico')!==undefined && this.mapAddressResidenza.get('Ncivico')!==null)?this.mapAddressResidenza.get('Ncivico'):''
            });*/
        } else {
            this.fattcity = this.rescity;
            this.fattstreet = this.resstreet;
            this.fattprovince = this.resprovince;
            this.fattpostalCode = this.respostalCode;
            this.fattcountry = this.rescountry;
            this.fattNumCivico = this.resNumCivico;
            this.fattLocalita = this.resLocalita;
            /*this.omniUpdateDataJson({
                "fatturazioneStreet" : '',
                "fatturazioneCity": '',
                "fatturazioneCountry": '',
                "fatturazionePostalCode": '',
                "fatturazioneProvince": '',
                "fatturazioneLocalita": '',
                "fatturazioneNcivico": ''
            });*/
            //this.jsonFatturazioneAddress ={};
        }
    }

    //[START MOD 11/12/2023] @Author:do.migliaccio@almaviva.it @Description:
    @api checkValitidyFieldsChildComponentAddressLWC() {
        const isAddressCorrect = [...this.template.querySelectorAll("lightning-input-address")].reduce((validSoFar, inputField) => {
            inputField.reportValidity();
            console.log("inputField: ", inputField);
            console.log("inputfieldStringfy: ", JSON.stringify(inputField));
            return validSoFar && inputField.checkValidity();
        }, true);

        const isInputsCorrect = [...this.template.querySelectorAll("lightning-input")].reduce((validSoFar, inputField) => {
            inputField.reportValidity();
            return validSoFar && inputField.checkValidity();
        }, true);

        const isComboboxCorrect = [...this.template.querySelectorAll("lightning-combobox")].reduce((validSoFar, inputField) => {
            inputField.reportValidity();
            return validSoFar && inputField.checkValidity();
        }, true);

        console.log("provincia?: ", this.template.querySelector('lightning-input[data-field="province"]'));

        const isFinalCorrect = isAddressCorrect && isInputsCorrect && isComboboxCorrect;
        console.log("tutto ok da figlio address?: ", isFinalCorrect);

        const childAddressFieldsOk = new CustomEvent("checkaddresschildfields", {
            detail: isFinalCorrect
        });
        this.dispatchEvent(childAddressFieldsOk);

        this.updateJsonForParent();
        this.updateJsonFatturazioneForParent();
    }

    updateJsonForParent() {
        this.jsonAddress.city = this.rescity;
        this.jsonAddress.street = this.resstreet != undefined ? this.resstreet.replaceAll("\n", "") : this.resstreet;
        this.jsonAddress.country = this.rescountry;
        this.jsonAddress.province = this.resprovince;
        this.jsonAddress.postalCode = this.respostalCode;
        this.jsonAddress.localita = this.resLocalita;
        this.jsonAddress.numCivico = this.resNumCivico;
        this.jsonAddress.presso = this.fattPresso;
        /* START MOD 21/12/2023 Author:a.musto@almaviva.it => se Indirizzo Residenza = Indirizzo Fatt inviare solo un indirizzo a SAP*/
        this.jsonAddress.isResidenzaDifferentFatturazione = this.isResidenzaDifferentFatturazione ? "Y" : "N";
        /* END MOD 21/12/2023 Author:a.musto@almaviva.it */

        console.log("JSON.stringify(this.jsonAddress) child: ", JSON.stringify(this.jsonAddress));

        const changeResidenzaEvent = new CustomEvent("getindirizzovalue", {
            detail: JSON.stringify(this.jsonAddress)
        });
        this.dispatchEvent(changeResidenzaEvent);
        console.log("changeResidenzaEvent: ", changeResidenzaEvent.detail);
    }

    updateJsonFatturazioneForParent() {
        this.jsonFatturazioneAddress.city = this.fattcity;
        this.jsonFatturazioneAddress.street = this.fattstreet != undefined ? this.fattstreet.replaceAll("\n", "") : this.fattstreet;
        this.jsonFatturazioneAddress.country = this.fattcountry;
        this.jsonFatturazioneAddress.province = this.fattprovince;
        this.jsonFatturazioneAddress.postalCode = this.fattpostalCode;
        this.jsonFatturazioneAddress.localita = this.fattLocalita;
        this.jsonFatturazioneAddress.numCivico = this.fattNumCivico;
        this.jsonFatturazioneAddress.presso = this.fattPresso;

        /* START MOD 14/03/2024 Author:a.musto@almaviva.it BG-001015*/
        this.jsonFatturazioneAddress.isDiffResidenza = this.isResidenzaDifferentFatturazione ? "Y" : "N";
        /* END MOD 14/03/2024 Author:a.musto@almaviva.it BG-001015*/

        console.log("JSON.stringify(this.jsonAddress) Fatturazione child: ", JSON.stringify(this.jsonFatturazioneAddress));

        const changeFatturEvent = new CustomEvent("getindirizzofattvalue", {
            detail: JSON.stringify(this.jsonFatturazioneAddress)
        });
        this.dispatchEvent(changeFatturEvent);
        console.log("changeFatturEvent: ", changeFatturEvent.detail);
    }

    //[END MOD 11/12/2023] @Author:do.migliaccio@almaviva.it @Description:

    handleToggleChangeResidenza(event) {
        this.residenzaEstera = event.target.checked;
        this.rescity = "";
        this.resstreet = "";
        this.resprovince = "";
        this.respostalCode = "";
        this.rescountry = "";
        this.resNumCivico = "";
        this.resLocalita = "";
        this.regioniEstere = [];
        this.regioneDisabled = true;
        if (!this.isResidenzaDifferentFatturazione) {
            this.fattcity = "";
            this.fattstreet = "";
            this.fattprovince = "";
            this.fattpostalCode = "";
            this.fattcountry = "";
            this.fattNumCivico = "";
            this.fattLocalita = "";
            this.fattPresso = "";
        }
    }

    handleToggleChangeFatturazione(event) {
        this.fatturazioneEstera = event.target.checked;

        this.fattcity = "";
        this.fattstreet = "";
        this.fattprovince = "";
        this.fattpostalCode = "";
        this.fattcountry = "";
        this.fattNumCivico = "";
        this.fattLocalita = "";
        this.fattPresso = "";
        this.regioniEstereFatt = [];
        this.regioneFattDisabled = true;
    }

    getRegioniFromPaesiResidenza(event) {
        var sigla = event.detail.value;
        var listaRegioni = this.structuredRegioniEstere[sigla].regioni;
        this.regioniEstere = [];
        this.regioniEstere.push({ attributes: null, label: "--None--", validFor: [], value: "" });
        for (var i of listaRegioni) {
            this.regioniEstere.push({ attributes: null, label: i.nomeRegione, validFor: [], value: i.siglaRegione });
        }
        if (listaRegioni.length > 0) {
            this.regioneDisabled = false;
        } else {
            this.regioneDisabled = true;
        }
        this.rescountry = sigla;
        if (!this.isResidenzaDifferentFatturazione) {
            this.fattcountry = sigla;
        }
    }

    getRegioniFromPaesiFatturazione(event) {
        var sigla = event.detail.value;
        var listaRegioni = this.structuredRegioniEstere[sigla].regioni;
        this.regioniEstereFatt = [];
        this.regioniEstereFatt.push({ attributes: null, label: "--None--", validFor: [], value: "" });
        for (var i of listaRegioni) {
            this.regioniEstereFatt.push({ attributes: null, label: i.nomeRegione, validFor: [], value: i.siglaRegione });
        }
        if (listaRegioni.length > 0) {
            this.regioneFattDisabled = false;
        } else {
            this.regioneFattDisabled = true;
        }
        this.fattcountry = sigla;
    }

    handleChangeResidenzaEstera(event) {
        var value = event.target.value;
        var name = event.target.name;
        if (name == "Via") {
            this.resstreet = value;
            if (!this.isResidenzaDifferentFatturazione) {
                this.fattstreet = value;
            }
        } else if (name == "Località") {
            this.rescity = value;
            if (!this.isResidenzaDifferentFatturazione) {
                this.fattcity = value;
            }
        } else if (name == "CAP") {
            this.respostalCode = value;
            if (!this.isResidenzaDifferentFatturazione) {
                this.fattpostalCode = value;
            }
        } else if (name == "Provincia") {
            this.resprovince = value;
            if (!this.isResidenzaDifferentFatturazione) {
                this.fattprovince = value;
            }
        } else if (name == "Frazione") {
            this.resLocalita = value;
            if (!this.isResidenzaDifferentFatturazione) {
                this.fattLocalita = value;
            }
        } else if (name == "NumeroCivico") {
            this.resNumCivico = value;
            if (!this.isResidenzaDifferentFatturazione) {
                this.fattNumCivico = value;
            }
        }
    }

    handleChangeFatturazioneEstera(event) {
        var value = event.target.value;
        var name = event.target.name;
        if (name == "Via") {
            this.fattstreet = value;
        } else if (name == "Località") {
            this.fattcity = value;
        } else if (name == "CAP") {
            this.fattpostalCode = value;
        } else if (name == "Provincia") {
            this.fattprovince = value;
        } else if (name == "Frazione") {
            this.fattLocalita = value;
        } else if (name == "NumeroCivico") {
            this.fattNumCivico = value;
        }
    }
}