/**
 * Created by D.Migliaccio on 04/12/2023.
 * D.M.: Questo componentè il parent di altri due compomenti.
 * 1 - AQP_ContactOTP, per la parte dell'otp dei campi email e telefono
 * 2 - AQP_customAddressFiedlLWC, per popolare correttamente il campo indirizzo residenziale/sede legale
 */

import { LightningElement, api, track } from "lwc";
import { FlowNavigationNextEvent, FlowAttributeChangeEvent, FlowNavigationBackEvent } from "lightning/flowSupport";
import decodeFiscalCode from "@salesforce/apex/AQP_WizardAnagraficaController.decodeFiscalCode";
import CheckFiscalCode from "@salesforce/apex/AQP_Codice_Fiscale_check.CheckFiscalCodeOnlyCF";
import getSobjectPicklistValuesByRT from "@salesforce/apex/AQP_WizardAnagraficaController.getPicklistValueByRecordType";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import createBPfromFlow from "@salesforce/apex/AQP_callSAPWS.createBPfromFlow";
import insertBPandCA from "@salesforce/apex/AQP_PC_WizardAnagraficaController.insertBPandCA";
import getCaseContactData from "@salesforce/apex/AQP_PC_WizardAnagraficaController.getCaseContactData";
import unfreezeBPAndGetAccountId from "@salesforce/apex/AQP_PC_WizardAnagraficaController.unfreezeBPAndGetAccountId";
import LightningConfirm from "lightning/confirm";
import checkConguenzaCF from "@salesforce/apex/AQP_PC_WizardAnagraficaController.checkConguenzaCF";
import checkPIVA from "@salesforce/apex/AQP_Partita_IVA_check.chechPIVA";

export default class AqpWizardCreateAccount extends LightningElement {
    //Variabili input
    @api cfBpInput; //In input assume il valore del cf ricercato. Viene poi sovrascritto con il cf utilizzato per creare il BP. E comunicato 'creaContact'
    @api pIvaInput;
    @api isNuovoAllaccio;
    @api caseId;
    @api skipCAFlow = false;

    //system
    @track showSpinner = false;

    //Seleziona del RT
    @track rtSelected = "";
    @track selectedPrivato = false;
    @track selectedCondominio = false;
    @track selectedImpresa = false;
    @track selectedPA = false;

    /**Fiscal Code Section*/
    @track disableInfoByCF = true;
    @track notItalianFC = false;
    @track validCF = false;
    @track nomeCognomeCfCongruenti = false;
    @track validPIVA = false;

    //Variabili per navigazione Flow - Start
    @api availableActions = [];
    //Variabili per navigazione Flow - End

    //Variabili Form - START- (a destra c'è scritto per quale RT viene usato)
    @track nome; //privato
    @track cognome; //privato
    @track codiceFiscale; //privato
    @track luogoNascita; //privato
    @track provinciaNascita; //privato
    @track sesso; //privato
    @track dataNascita; //privato
    @track telefono; //tutti
    @track cellulare; //tutti --- from child OTP -> parent
    @track checkboxCellulare = false; //tutti --- from child OTP -> parent
    @track email; //tutti --- from child OTP -> parent
    @track checkboxEmail = false; //tutti --- from child OTP -> parent
    @track indirizzo = {}; //tutti (per privato è Residenza, per gli altri è sede legale) --- from child customAddress -> parent
    @track cfEstero; //privato
    @track formaGiuridica; //impresa & pa
    formaGiuridicaOptions = []; //impresa & pa
    @track tipoRegistro; //impresa & condominio
    tipoRegistroOptions = [];
    @track numeroIdIscrizione; //impresa & condominio
    @track ragioneSociale; //impresa & pa & condominio
    @track cfpiva; //impresa & pa & condominio
    @track ivaInUso; //Tutti, Indipendentemente dalla tipologia  -- picklist
    @track ivaInUsoOptions = [];
    @track categoria; //Tutti, Indipendentemente dalla tipologia  -- picklist
    @track categoriaOptions = [];
    @track ipaB2G; //Tutti, Indipendentemente dalla tipologia
    @track ipaB2B; //Tutti, Indipendentemente dalla tipologia
    @track dataDetermina; //Tutti, Indipendentemente dalla tipologia
    @track numeroDetermina;
    @track cig; //Tutti, Indipendentemente dalla tipologia  -- string
    @track cup; //Tutti, Indipendentemente dalla tipologia  -- string
    @track indirizzoFatturazione = {}; //Tutti, Indipendentemente dalla tipologia
    @track provinciaImpianto; //Solo per TASSONOMIA: Contrattualistica – Nuova somministrazione – Nuovo Allaccio
    @track provinciaImpiantoOptions = []; //Solo per TASSONOMIA: Contrattualistica – Nuova somministrazione – Nuovo Allaccio
    //Variabili Form - END

    @track disableProcediButton = true;
    @track childFieldsAreCorrect = false; //OTP
    @track childAddressFieldsAreCorrect = false; //ADDRESS
    @track areInputFieldsValid = false;
    @track arePicklistFieldsValid = false;
    allowedDate;

    //Variabili Output - START
    @track jsonAccountOutput = {};
    @api jsonAccountOutputComplete;
    @track jsonForCallout = {};
    @api IdBillingAccount;
    @api errorCA;
    @api erroreCA;
    @api flagErrorCA;
    @api IdBusinessPartner;
    //Variabili Output - END

    //Variabili comunicazione - parent->child
    //OTP - START
    @api isWizardCreazioneAccount;
    //OTP - END
    //CUSTOM ADDRESS - START
    @api accountType;
    //CUSTOM ADDRESS - END
    //Variabili comunicazione - parent->child

    @track comuneNonCensito = false;
    isCA = false;

    get showContactVerification() {
        return !this.skipCAFlow;
    }

    get showCADetails() {
        return !this.skipCAFlow && !!this.rtSelected;
    }

    get tipoBPOptions() {
        return [
            { label: "Privato", value: "AQP_Privato" },
            { label: "Impresa", value: "AQP_Impresa" },
            { label: "PA", value: "AQP_PA" },
            { label: "Condominio", value: "AQP_Condominio" }
        ];
    }
    get sessoOptions() {
        return [
            { label: "M", value: "M" },
            { label: "F", value: "F" }
        ];
    }

    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({
                title: title,
                message: message,
                variant: variant,
                mode: "sticky"
            })
        );
    }

    connectedCallback() {
        //console.log('jsonAccountOutput cllback: ', JSON.parse(this.jsonAccountOutput));
        this.isWizardCreazioneAccount = true; //Per componente OTP
        //Set data nascita minima per sezione anagrafica
        let dataToWork = new Date();
        dataToWork.setFullYear(dataToWork.getFullYear() - 18);
        this.allowedDate = dataToWork.toISOString().split("T")[0];
        if (this.cfBpInput !== undefined) {
            this.decodeFiscalCode(this.cfBpInput.replaceAll(" ", ""));
            this.codiceFiscale = this.cfBpInput;
        }
        if (this.pIvaInput !== undefined) {
            this.cfpiva = this.pIvaInput;
        }
        if (this.skipCAFlow) {
            this.prefillCaseContactValues();
        }
    }

    async prefillCaseContactValues() {
        if (!this.caseId) {
            return;
        }
        try {
            const caseContact = await getCaseContactData({ caseId: this.caseId });
            if (!caseContact) {
                return;
            }
            if (!this.cellulare) {
                this.cellulare = caseContact.mobilePhone || caseContact.phone || "";
            }
            if (!this.email) {
                this.email = caseContact.email || "";
            }
            if (!this.telefono) {
                this.telefono = caseContact.phone || caseContact.mobilePhone || "";
            }
        } catch (err) {
            console.error("Error prefillCaseContactValues => ", err?.message);
        }
    }

    getFirstOptionValue(options) {
        return Array.isArray(options) && options.length > 0 ? options[0].value : null;
    }

    handleSelect(event) {
        //this.clearAllVariables();
        console.log("handleSelectRadioGroup - prima");
        this.rtSelected = event.detail.value;
        console.log("handleSelectRadioGroup - dopo");
        console.log("handleSelectRadioGroup - event.detail.value: ", event.detail.value);

        this.formaGiuridicaOptions = [];
        this.tipoRegistroOptions = [];
        this.ivaInUsoOptions = [];
        this.ivaInUso = "";
        this.categoriaOptions = [];
        this.categoria = "";

        this.accountType = this.rtSelected;

        this.selectedCondominio = this.rtSelected === "AQP_Condominio";
        this.selectedImpresa = this.rtSelected === "AQP_Impresa";
        this.selectedPA = this.rtSelected === "AQP_PA";
        this.selectedPrivato = this.rtSelected === "AQP_Privato";

        this.disableProcediButton = false;

        this.showSpinner = true;
        //get picklistvalue of AQP_Tipo_Registro__c && AQP_Tipo_Registro__c
        if (this.selectedImpresa || this.selectedCondominio) {
            getSobjectPicklistValuesByRT({ objectName: "Account", fieldName: "AQP_Tipo_Registro__c", recordTypeDevName: this.rtSelected })
                .then((res) => {
                    if (res) {
                        this.showSpinner = false;
                        this.tipoRegistroOptions.push({ attributes: null, label: "--None--", validFor: [], value: "" });
                        for (let i = 0; i < res.length; i++) {
                            this.tipoRegistroOptions = [...this.tipoRegistroOptions, { value: res[i].value, label: res[i].label }];
                        }
                    }
                })
                .catch((err) => {
                    console.log("## get TipoRegistroPicklistValues - AqpWizardCreateAccount - Error => ", err.message);
                    this.showSpinner = false;
                });
        }
        if (this.selectedImpresa || this.selectedPA) {
            getSobjectPicklistValuesByRT({ objectName: "Account", fieldName: "AQP_Forma_giuridica__c", recordTypeDevName: this.rtSelected })
                .then((res) => {
                    if (res) {
                        this.showSpinner = false;
                        for (let i = 0; i < res.length; i++) {
                            this.formaGiuridicaOptions = [...this.formaGiuridicaOptions, { value: res[i].value, label: res[i].label }];
                        }
                    }
                })
                .catch((err) => {
                    console.log("## get FormaGiuridicaPicklistValues - AqpWizardCreateAccount - Error => ", err.message);
                    this.showSpinner = false;
                });
        }
        //getPicklists indipendenti da RT - Start
        getSobjectPicklistValuesByRT({ objectName: "Account", fieldName: "AQP_IVA_in_uso__c", recordTypeDevName: this.rtSelected })
            .then((res) => {
                if (res) {
                    this.showSpinner = false;
                    for (let i = 0; i < res.length; i++) {
                        this.ivaInUsoOptions = [...this.ivaInUsoOptions, { value: res[i].value, label: res[i].label }];
                    }
                    if (this.selectedPrivato) {
                        this.ivaInUso = this.ivaInUsoOptions[0].value;
                    }
                }
            })
            .catch((err) => {
                console.log("## get IvaInUsoPicklistValues - AqpWizardCreateAccount - Error => ", err.message);
                this.showSpinner = false;
            });
        getSobjectPicklistValuesByRT({ objectName: "Account", fieldName: "AQP_Categoria__c", recordTypeDevName: this.rtSelected })
            .then((res) => {
                if (res) {
                    this.showSpinner = false;
                    for (let i = 0; i < res.length; i++) {
                        this.categoriaOptions = [...this.categoriaOptions, { value: res[i].value, label: res[i].label }];
                    }
                    if (this.selectedPrivato) {
                        this.categoria = this.categoriaOptions[0].value;
                    }
                }
            })
            .catch((err) => {
                console.log("## get CategoriaPicklistValues - AqpWizardCreateAccount - Error => ", err.message);
                this.showSpinner = false;
            });
        getSobjectPicklistValuesByRT({ objectName: "Account", fieldName: "AQP_Provincia_impianto__c", recordTypeDevName: this.rtSelected })
            .then((res) => {
                if (res) {
                    this.showSpinner = false;
                    for (let i = 0; i < res.length; i++) {
                        this.provinciaImpiantoOptions = [...this.provinciaImpiantoOptions, { value: res[i].value, label: res[i].label }];
                    }
                }
            })
            .catch((err) => {
                console.log("## get ProvinciaImpiantoPicklistValues - AqpWizardCreateAccount - Error => ", err.message);
                this.showSpinner = false;
            });
        //getPicklists indipendenti da RT - End
    }

    handleChangeFormElementValue(event) {
        const formElementName = event.target.name.toString();
        //console.log('formElementName: ',formElementName);
        if (formElementName === "nomeElem") {
            this.nome = event.detail.value;
        } else if (formElementName === "cognomeElem") {
            this.cognome = event.detail.value;
        } else if (formElementName === "codFiscElem") {
            this.codiceFiscale = event.detail.value;
            this.validaCodiceFiscale(this.codiceFiscale);
        } else if (formElementName === "sessoElem") {
            this.sesso = event.detail.value;
        } else if (formElementName === "dataNascElem") {
            this.dataNascita = event.detail.value;
            //TODO add check
        } else if (formElementName === "luogoNascElem") {
            this.luogoNascita = event.detail.value;
        } else if (formElementName === "provNascElem") {
            this.provinciaNascita = event.detail.value;
        } else if (formElementName === "telPrivElem" || formElementName === "telImprElem" || formElementName === "telPAElem" || formElementName === "telCondElem") {
            this.telefono = event.detail.value;
        } else if (formElementName === "fgImprElem" || formElementName === "fgPAElem") {
            this.formaGiuridica = event.detail.value;
        } else if (formElementName === "tipoRegImprElem" || formElementName === "tipoRegCondElem") {
            this.tipoRegistro = event.detail.value;
        } else if (formElementName === "numIdIScrImprElem" || formElementName === "numIdIScrPAElem" || formElementName === "numIdIScrCondElem") {
            this.numeroIdIscrizione = event.detail.value;
        } else if (formElementName === "ragSocImprElem" || formElementName === "ragSocPAElem" || formElementName === "ragSocCondElem") {
            this.ragioneSociale = event.detail.value;
        } else if (formElementName === "cfIvaImprElem" || formElementName === "cfIvaPAElem" || formElementName === "cfIvaCondElem") {
            this.cfpiva = event.detail.value;
        } else if (formElementName === "categoriaElem") {
            this.categoria = event.detail.value;
        } else if (formElementName === "ivaInUsoElem") {
            this.ivaInUso = event.detail.value;
        } else if (formElementName === "cigElem") {
            this.cig = event.detail.value;
        } else if (formElementName === "cupElem") {
            this.cup = event.detail.value;
        } else if (formElementName === "ipaB2BElem") {
            this.ipaB2B = event.detail.value;
        } else if (formElementName === "ipaB2GElem") {
            this.ipaB2G = event.detail.value;
        } else if (formElementName === "provImpElem") {
            this.provinciaImpianto = event.detail.value;
        } else if (formElementName === "dataDetermina") {
            this.dataDetermina = event.detail.value;
        } else if (formElementName === "numeroDetermina") {
            this.numeroDetermina = event.detail.value;
        }
    }

    //Prendo i valori dal child - OTP - START
    handleGetNumber(event) {
        //console.log('number from child: ', event.detail);
        this.cellulare = event.detail;
    }
    handleGetNumberCBX(event) {
        //console.log('nCBX from child: ', event.detail);
        this.checkboxCellulare = event.detail;
    }

    handleGetEmail(event) {
        //console.log('email from child: ', event.detail);
        this.email = event.detail;
    }

    handleGetEmailCBX(event) {
        //console.log('eCBX from child: ', event.detail);
        this.checkboxEmail = event.detail;
    }

    handleCheckChildFields(event) {
        //console.log('childFieldsAreCorrect from child: ', event.detail);
        this.childFieldsAreCorrect = event.detail;
    }
    //Prendo i valori dal child - OTP - END

    //Prendo i valori dal child - custom address LWC - START
    handleGetResidenza(event) {
        console.log("handleGetResidenza from child: ", event.detail);
        this.indirizzo = event.detail;
    }

    handleGetIndirizzoFatturazione(event) {
        //console.log('handleGetIndirizzoFatturazione from child: ', event.detail);
        this.indirizzoFatturazione = event.detail;
    }
    //Prendo i valori dal child - custom address LWC - END

    handleCheckChildAddressFields(event) {
        //console.log('childAddressFieldsAreCorrect from child: ', event.detail);
        this.childAddressFieldsAreCorrect = event.detail;
    }
    //Prendo i valori dal child - custom address LWC - END

    validaCodiceFiscale(codFiscale) {
        if (codFiscale.length !== 16) {
            /* START MOD 13/03/2024 Author:a.musto@almaviva.it BG-001047*/
            this.showSpinner = false;
            /* END MOD 13/03/2024 Author:a.musto@almaviva.it BG-001047*/
            return;
        }
        //[START MOD 27/02/2024] @Author:do.migliaccio@almaviva.it @Description:
        /*if (this.notItalianFC) {
            this.enableValidityCF();
            /!* START MOD 13/03/2024 Author:a.musto@almaviva.it BG-001047*!/
            this.showSpinner = false;
            /!* END MOD 13/03/2024 Author:a.musto@almaviva.it BG-001047*!/
            return;
        }*/
        //[END MOD 27/02/2024] @Author:do.migliaccio@almaviva.it @Description:
        codFiscale = codFiscale.toUpperCase();
        CheckFiscalCode({ cf: codFiscale })
            .then((res) => {
                if (res !== "OK") {
                    this.showToast("Errore", res, "error");
                    /* START MOD 13/03/2024 Author:a.musto@almaviva.it BG-001047*/
                    this.showSpinner = false;
                    /* END MOD 13/03/2024 Author:a.musto@almaviva.it BG-001047*/
                } else {
                    this.decodeFiscalCode(codFiscale);
                }
                if (!this.disableInfoByCF) {
                    /* START MOD 13/03/2024 Author:a.musto@almaviva.it BG-001047*/
                    this.showSpinner = false;
                    /* END MOD 13/03/2024 Author:a.musto@almaviva.it BG-001047*/
                    return;
                }
            })
            .catch((err) => {
                /* START MOD 13/03/2024 Author:a.musto@almaviva.it BG-001047*/
                this.showSpinner = false;
                /* END MOD 13/03/2024 Author:a.musto@almaviva.it BG-001047*/
                console.error("Error CheckFiscalCode => ", err.message);
            });
    }

    handleOnChangeNotItalianCF(evt) {
        this.notItalianFC = evt.detail.checked;
        this.disableInfoByCF = !this.notItalianFC;
        //[START MOD 27/02/2024] @Author:do.migliaccio@almaviva.it @Description:
        if (!this.notItalianFC) {
            this.disableValidityCF();
            this.validaCodiceFiscale(this.codiceFiscale);
        }
        //[END MOD 27/02/2024] @Author:do.migliaccio@almaviva.it @Description:
    }

    decodeFiscalCode(fc) {
        this.showSpinner = true;
        this.comuneNonCensito = false;
        decodeFiscalCode({ fc: fc })
            .then((res) => {
                this.showSpinner = false;
                //console.log('##SUCCESS => ',res);

                /* START MOD 12/03/2024 Author:a.musto@almaviva.it BG-001047*/
                if (res.comune === "N/A" && res.provincia === "N/A") {
                    this.showToast("Error", "Comune di nascita non censito a sistema!", "error");
                    console.error("Error decodeFiscalCode => Comune di nascita non censito a sistema!");
                    this.comuneNonCensito = true;
                    return;
                }
                /* END MOD 12/03/2024 Author:a.musto@almaviva.it BG-001047*/

                this.luogoNascita = res.comune;
                this.provinciaNascita = res.provincia;
                this.dataNascita = res.dataNascita;
                this.sesso = res.sesso;

                this.validCF = true;

                //[START MOD 16/02/2024] @Author:do.migliaccio@almaviva.it @Description: Popolo CF di Output
                this.cfBpInput = fc;
                const faceCfOutput = new FlowAttributeChangeEvent("cfBpInput", this.cfBpInput);
                this.dispatchEvent(faceCfOutput);
                //[END MOD 16/02/2024] @Author:do.migliaccio@almaviva.it @Description: Popolo CF di Output
            })
            .catch((err) => {
                console.log("ExceptionDecode");
                /* this.refs.refLuogoNasc.value = "";
                this.refs.refProvNasc.value = "";
                this.refs.refDataNasc.value = "";
                //this.refs.refSesso. = undefined;
                this.luogoNascita = "";
                this.provinciaNascita = "";
                this.dataNascita = "";
                this.sesso = undefined;*/
                this.showSpinner = false;
                this.validCF = false;
                this.showToast("Error", "Codice Fiscale non valido. Se il codice fiscale inserito è estero spuntare l'apposita casella", "error");
                console.error("Error decodeFiscalCode => ", err.message);
            });
    }

    validateBeforeNext() {
        //Check generale dal componente figlio
        const otpCmp = this.template.querySelector("c-a-q-p_-contact-o-t-p");
        if (otpCmp) {
            otpCmp.checkValitidyFieldsChildComponent();
        } else {
            this.childFieldsAreCorrect = true;
        }
        this.template.querySelector("c-aqp_custom-address-field-l-w-c").checkValitidyFieldsChildComponentAddressLWC();
        //console.log('input ok  otp: ', this.childFieldsAreCorrect);
        //console.log('input ok  addr: ', this.childAddressFieldsAreCorrect);
        //check generale componente padre
        this.areInputFieldsValid = [...this.template.querySelectorAll("lightning-input")].reduce((validSoFar, inputField) => {
            inputField.reportValidity();
            return validSoFar && inputField.checkValidity();
        }, true);

        this.arePicklistFieldsValid = [...this.template.querySelectorAll("lightning-combobox")].reduce((validSoFar, inputField) => {
            inputField.reportValidity();
            return validSoFar && inputField.checkValidity();
        }, true);

        if (this.selectedImpresa) {
            if ((this.isEmpty(this.tipoRegistro) && !this.isEmpty(this.numeroIdIscrizione)) || (!this.isEmpty(this.tipoRegistro) && this.isEmpty(this.numeroIdIscrizione))) {
                this.showToast("Errore", "La valorizzazione di Tipo Registro e Numero Iscrizione non è corretta. Devono essere entrambi valorizzati o vuoti.", "error");
                return;
            }
        }

        /* START MOD 13/03/2024 Author:a.musto@almaviva.it BG-001047*/
        if (!this.skipCAFlow && this.ipaB2G !== undefined && this.ipaB2G !== null && this.ipaB2G !== "" && this.ipaB2G.length !== 6) {
            this.showToast("Errore", 'Il campo "IPA B2G" deve avere una lunghezza di 6 caratteri', "error");
            return;
        }
        this.showSpinner = true;
        /* END MOD 13/03/2024 Author:a.musto@almaviva.it BG-001047*/
        if (this.selectedPrivato) {
            this.validPIVA = true;
            this.callCheckCongruenzaCF();
        } else {
            this.nomeCognomeCfCongruenti = true;
            this.checkValiditaCFPIVA();
        }
    }

    checkResultValidate() {
        const areInputsValid = this.areInputFieldsValid && this.arePicklistFieldsValid;

        console.log("Are Ok?: Input&Picklist: ", areInputsValid, " childField: ", this.childFieldsAreCorrect, " childAddress: ", this.childAddressFieldsAreCorrect, " validCF: ", this.validCF, " nomCognCongr: ", this.nomeCognomeCfCongruenti, " this.validIva: ", this.validPIVA);
        var boolTipoRegistro = false;
        if (this.selectedImpresa) {
            if ((this.isEmpty(this.tipoRegistro) && !this.isEmpty(this.numeroIdIscrizione)) || (!this.isEmpty(this.tipoRegistro) && this.isEmpty(this.numeroIdIscrizione))) {
                areInputsValid = false;
                boolTipoRegistro = true;
            }
        }

        //check se mi sono arrivate le variabili dal child (che mi arrivano solo dopo validate)
        if (areInputsValid && this.childFieldsAreCorrect && this.childAddressFieldsAreCorrect && this.validCF && this.nomeCognomeCfCongruenti && this.validPIVA) {
            console.log("Abbiamo tutto ");
            console.log("Email: ", this.email);
            if (!this.email) {
                this.handleConfirmClick();
            } else {
                this.componiJsonOutput();
            }
        } else {
            //console.log('this.indirizzo.province: ',JSON.parse(this.indirizzo));
            var checkRes = JSON.parse(this.indirizzo);
            var checkFatt = JSON.parse(this.indirizzoFatturazione);
            //console.log('checkRes.province: ', checkRes.province)
            if (!checkRes.province || checkRes.province.length != 2) {
                this.showToast("Errore", "Compilare correttamente il campo obbligatorio: Provincia (Residenza)", "error");
            } else if (!checkFatt.province || checkFatt.province.length != 2) {
                this.showToast("Errore", "Compilare correttamente il campo obbligatorio: Provincia (Fatturazione)", "error");
            } else if (!this.validCF && this.comuneNonCensito) {
                this.showToast("Errore", "Codice Fiscale non valido. Il Comune di nascita scelto non è presente a sistema", "error");
            } else if (!this.validCF) {
                this.showToast("Errore", "Codice Fiscale non valido. Se il codice fiscale inserito è estero spuntare l'apposita casella", "error");
            } else if (boolTipoRegistro) {
                this.showToast("Errore", "La valorizzazione di Tipo Registro e Numero Iscrizione non è corretta. Devono essere entrambi valorizzati o vuoti.", "error");
            } else {
                this.showToast("Errore", "Compilare correttamente i campi obbligatori.", "error");
            }
            /* START MOD 13/03/2024 Author:a.musto@almaviva.it BG-001047*/
            this.showSpinner = false;
            /* END MOD 13/03/2024 Author:a.musto@almaviva.it BG-001047*/
            //console.log('NO ');
        }
    }

    handlePrevious(event) {
        //prima di tornare indietro salvo tutti i campi compilati per settare i valori di default.
        if (this.availableActions.find((action) => action === "BACK")) {
            // navigate to the next screen
            const navigateBackEvent = new FlowNavigationBackEvent();
            this.dispatchEvent(navigateBackEvent);
        }
    }

    handleNext() {
        /* START MOD 13/03/2024 Author:a.musto@almaviva.it BG-001047*/
        this.showSpinner = true;
        /* END MOD 13/03/2024 Author:a.musto@almaviva.it BG-001047*/
        if (this.availableActions.find((action) => action === "NEXT")) {
            // navigate to the next screen
            const navigateNextEvent = new FlowNavigationNextEvent();
            this.dispatchEvent(navigateNextEvent);
        }
    }

    componiJsonOutput() {
        const resolvedIvaInUso = this.ivaInUso || this.getFirstOptionValue(this.ivaInUsoOptions) || "CLM01";
        const resolvedCategoria = this.categoria || this.getFirstOptionValue(this.categoriaOptions) || "Z010";
        const resolvedCellulare = this.cellulare || this.telefono || "";
        const resolvedEmail = this.email || "";
        //Questo sarà l'ultimo metodo prima della chiamata apex, prima anche del check dei dati
        //Json di output dovrà matchare con la struttura in apex così da fare il deserialize con facilità

        this.jsonAccountOutput.accountRTDevName = this.rtSelected;
        this.jsonAccountOutput.AQP_Nome__c = this.nome;
        this.jsonAccountOutput.AQP_Cognome__c = this.cognome;
        this.jsonAccountOutput.AQP_Codice_Fiscale__c = this.codiceFiscale;
        this.jsonAccountOutput.AQP_Telefono__c = this.telefono;
        this.jsonAccountOutput.AQP_Cellulare__c = resolvedCellulare;
        this.jsonAccountOutput.checkboxCellulare = this.checkboxCellulare; //Da Capire dove salvare su account
        this.jsonAccountOutput.checkboxEmail = this.checkboxEmail; //Da Capire dove salvare su account
        this.jsonAccountOutput.AQP_Email__c = resolvedEmail;
        this.jsonAccountOutput.AQP_Sesso__c = this.sesso;
        this.jsonAccountOutput.Indirizzo = this.indirizzo ? JSON.parse(this.indirizzo) : {};
        this.jsonAccountOutput.IndirizzoFatturazione = this.indirizzoFatturazione ? JSON.parse(this.indirizzoFatturazione) : {};
        this.jsonAccountOutput.AQP_IVA_in_uso__c = resolvedIvaInUso;
        this.jsonAccountOutput.AQP_Tipo_Registro__c = this.tipoRegistro;
        this.jsonAccountOutput.AQP_Forma_giuridica__c = this.formaGiuridica;
        this.jsonAccountOutput.AQP_Numero_Identificativo_Iscrizione__c = this.numeroIdIscrizione;
        this.jsonAccountOutput.AQP_Codice_Fiscale_P_iva__c = this.cfpiva;
        this.jsonAccountOutput.AQP_Categoria__c = resolvedCategoria;
        this.jsonAccountOutput.AQP_Ragione_Sociale__c = this.ragioneSociale;
        this.jsonAccountOutput.AQP_Luogo_di_nascita__c = this.luogoNascita;
        this.jsonAccountOutput.AQP_Data_di_nascita__c = this.dataNascita;
        this.jsonAccountOutput.provinciaNascita = this.provinciaNascita;
        this.jsonAccountOutput.AQP_Codice_Univoco_Privati_B2B__c = this.skipCAFlow ? null : this.ipaB2B;
        this.jsonAccountOutput.AQP_Codice_Univoco_PA__c = this.skipCAFlow ? null : this.ipaB2G;
        this.jsonAccountOutput.AQP_CIG__c = this.skipCAFlow ? null : this.cig;
        this.jsonAccountOutput.AQP_CUP__c = this.skipCAFlow ? null : this.cup;
        this.jsonAccountOutput.AQP_Provincia_impianto__c = this.skipCAFlow ? null : this.provinciaImpianto;

        this.jsonAccountOutput.AQP_Data_Determina__c = this.skipCAFlow ? null : this.dataDetermina;
        this.jsonAccountOutput.AQP_Numero_Determina__c = this.skipCAFlow ? null : this.numeroDetermina;
        this.jsonAccountOutput.skipCAForFlow = this.skipCAFlow;

        //In questo modo dovrei avere una struttura con solo i campi popolati
        //console.log('jsonOutputStringfy: ', JSON.stringify(this.jsonAccountOutput));
        this.makeCalloutWSSAP();
    }

    componiStrutturaCallWSSAP() {
        //Questo metodo esiste solo per riutilizzare il metodo per eseguire la chiamata a SAP
        //quindi esegue una conversione del nostro json al paramentro di input del metodo
        //il valore di ritorno andrà a popolare il nostro JSON così possiamo fare l'insert con il BP Code
        this.jsonForCallout = {};
        /* START MOD 21/12/2023 Author:a.musto@almaviva.it => se Indirizzo Residenza = Indirizzo Fatt inviare solo un indirizzo a SAP */
        this.jsonForCallout.isResidenzaDifferentFatturazione = this.jsonAccountOutput.Indirizzo.isResidenzaDifferentFatturazione;
        /* END MOD 21/12/2023 Author:a.musto@almaviva.it */
        this.jsonForCallout.newAccResidenzaStreet = this.jsonAccountOutput.Indirizzo.street;
        this.jsonForCallout.newAccresidenzaNcivico = this.jsonAccountOutput.Indirizzo.numCivico;
        this.jsonForCallout.newAccResidenzaCity = this.jsonAccountOutput.Indirizzo.city;
        this.jsonForCallout.newAccResidenzaPostalCode = this.jsonAccountOutput.Indirizzo.postalCode;
        this.jsonForCallout.newAccresidenzaLocalita = this.jsonAccountOutput.Indirizzo.localita;
        this.jsonForCallout.newAccResidenzaCountry = this.jsonAccountOutput.Indirizzo.country;
        this.jsonForCallout.newAccResidenzaProvince = this.jsonAccountOutput.Indirizzo.province;
        this.jsonForCallout.newAccFatturazioneStreet = this.jsonAccountOutput.IndirizzoFatturazione.street;
        this.jsonForCallout.newAccfatturazioneNcivico = this.jsonAccountOutput.IndirizzoFatturazione.numCivico;
        this.jsonForCallout.newAccFatturazioneCity = this.jsonAccountOutput.IndirizzoFatturazione.city;
        this.jsonForCallout.newAccFatturazionePostalCode = this.jsonAccountOutput.IndirizzoFatturazione.postalCode;
        this.jsonForCallout.newAccfatturazioneLocalita = this.jsonAccountOutput.IndirizzoFatturazione.localita;
        this.jsonForCallout.newAccFatturazioneCountry = this.jsonAccountOutput.IndirizzoFatturazione.country;
        this.jsonForCallout.newAccFatturazioneProvince = this.jsonAccountOutput.IndirizzoFatturazione.province;
        this.jsonForCallout.newAccFatturazionePresso = this.jsonAccountOutput.IndirizzoFatturazione.presso;
        this.jsonForCallout.newAccFirstName = this.jsonAccountOutput.AQP_Nome__c;
        this.jsonForCallout.newAccLastName = this.jsonAccountOutput.AQP_Cognome__c;
        this.jsonForCallout.newAccSesso = this.jsonAccountOutput.AQP_Sesso__c;
        this.jsonForCallout.newAccIvaInUso = this.jsonAccountOutput.AQP_IVA_in_uso__c;
        this.jsonForCallout.otp_newRefEmail = this.jsonAccountOutput.AQP_Email__c;
        this.jsonForCallout.otp_newRefMobilePhone = this.jsonAccountOutput.AQP_Cellulare__c;
        this.jsonForCallout.newAccPhone = this.jsonAccountOutput.AQP_Telefono__c;
        this.jsonForCallout.newAccNumIdIscrizione = this.jsonAccountOutput.AQP_Numero_Identificativo_Iscrizione__c;
        this.jsonForCallout.newAccTipoRegistro = this.jsonAccountOutput.AQP_Tipo_Registro__c;
        this.jsonForCallout.newAccCF_PIVA = this.jsonAccountOutput.AQP_Codice_Fiscale_P_iva__c;
        this.jsonForCallout.newAccCategoria = this.jsonAccountOutput.AQP_Categoria__c;
        this.jsonForCallout.newAccRagSoc = this.jsonAccountOutput.AQP_Ragione_Sociale__c;
        this.jsonForCallout.newAccLuogoNascita = this.jsonAccountOutput.AQP_Luogo_di_nascita__c;
        this.jsonForCallout.newAccDataNascita = this.jsonAccountOutput.AQP_Data_di_nascita__c;
        this.jsonForCallout.newAccProvImpianto = this.jsonAccountOutput.AQP_Provincia_impianto__c;
        this.jsonForCallout.newAccIPA_B2B = this.jsonAccountOutput.AQP_Codice_Univoco_Privati_B2B__c;
        this.jsonForCallout.newAccIPA_B2G = this.jsonAccountOutput.AQP_Codice_Univoco_PA__c;
        this.jsonForCallout.newAccCIG = this.jsonAccountOutput.AQP_CIG__c;
        this.jsonForCallout.newAccCUP = this.jsonAccountOutput.AQP_CUP__c;
        if (this.selectedPrivato) {
            var tipoCFPI = "IT1";
            this.jsonForCallout.newAccTipoCFPI = tipoCFPI;
            this.jsonForCallout.newAccCF_PIVA = this.jsonAccountOutput.AQP_Codice_Fiscale__c;
        } else {
            var tipoCFPI = "IT2";
            this.jsonForCallout.newAccTipoCFPI = tipoCFPI;
            this.jsonForCallout.newAccCF_PIVA = this.jsonAccountOutput.AQP_Codice_Fiscale_P_iva__c;
        }
        this.jsonForCallout.newAcc_dataDetermina = this.dataDetermina;
        this.jsonForCallout.newAcc_numeroDetermina = this.numeroDetermina;
        //console.log('json for callout: ',this.jsonForCallout);
    }

    makeCalloutWSSAP() {
        this.showSpinner = true;
        this.componiStrutturaCallWSSAP();
        createBPfromFlow({ input: JSON.stringify(this.jsonForCallout), caseId: this.caseId })
            .then((res) => {
                console.log("BP WS res: ", res);
                //[START MOD 15/01/2024] @Author:do.migliaccio@almaviva.it @Description: In caso di unfreeze, se ne occupa il servizio a creare tutta la catena commericale 'BP,CA, Indirizzi' cit. Leo
                if (res.esito == "UnfreezeBP") {
                    this.showToast("Attenzione", "BP già esistente. Verrà automaticamente aggiornato con le informazioni presenti su SAP.", "warning");
                    var cfTemp = this.jsonForCallout.newAccCF_PIVA != undefined ? this.jsonForCallout.newAccCF_PIVA.toUpperCase() : this.jsonForCallout.newAccCF_PIVA;
                    unfreezeBPAndGetAccountId({ cfpiva: cfTemp })
                        .then((res) => {
                            this.showSpinner = false;
                            this.IdBusinessPartner = res;
                            const faceIdBP = new FlowAttributeChangeEvent("IdBusinessPartner", this.IdBusinessPartner);
                            this.dispatchEvent(faceIdBP);

                            const erroreCA = new FlowAttributeChangeEvent("errorCA", "");
                            this.dispatchEvent(erroreCA);

                            const flagErrorCA = new FlowAttributeChangeEvent("flagErrorCA", false);
                            this.dispatchEvent(flagErrorCA);
                            console.log("UnfreezeBP AccountId: ", res);
                            this.handleNext();
                        })
                        .catch((err) => {
                            this.showSpinner = false;
                            console.error("Error UnfreezeBP => ", err?.message);
                            this.showToast("Errore", "Errore durante UnfreezeBP.", "error");
                        });
                    //[END MOD 15/01/2024] @Author:do.migliaccio@almaviva.it @Description: In caso di unfreeze, se ne occupa il servizio a creare tutta la catena commericale 'BP,CA, Indirizzi' cit. Leo
                } else if (res.esito == "Voltura" || res.esito == "InnovazioneVoltura") {
                    this.callInsertBPandCA(true);
                } else {
                    this.jsonAccountOutput.BPCodeWS = res;
                    if (res.esito == "OK" || res.esito == "ERROR") {
                        this.jsonAccountOutput.BPCodeWS = res.bp;
                        this.callInsertBPandCA(true);
                    } else {
                        this.showToast("Errore", res.errore, "Error");
                        this.showSpinner = false;
                    }
                }
            })
            .catch((err) => {
                console.error("Error BP makeCalloutWSSAP => ", err?.message);
                this.showSpinner = false;
                this.disableProcediButton = true;
            });
    }

    callInsertBPandCA(noBP_CA) {
        if (noBP_CA) {
            this.flagErrorCA = false;
        }
        this.showSpinner = true;
        insertBPandCA({ jsonAccount: JSON.stringify(this.jsonAccountOutput), noBP_CA: noBP_CA })
            .then((res) => {
                if (res) {
                    var bpIdRes = res.IdBusinessPartner;
                    this.IdBusinessPartner = bpIdRes;
                    var billingIdRes = res.IdBillingAccount;
                    console.log("Idbilling - idBp: ", billingIdRes, "-", bpIdRes);
                    if (this.jsonAccountOutput.flagErrorCA) {
                        //Comunichiamo gli Id al flow e andiamo al prossimo elemento
                        this.IdBillingAccount = res.IdBillingAccount;

                        this.jsonAccountOutputComplete = JSON.stringify(this.jsonAccountOutput);
                        const faceJsOutput = new FlowAttributeChangeEvent("jsonAccountOutputComplete", this.jsonAccountOutputComplete);
                        this.dispatchEvent(faceJsOutput);
                        const faceIdBP = new FlowAttributeChangeEvent("IdBusinessPartner", this.IdBusinessPartner);
                        this.dispatchEvent(faceIdBP);
                        const faceIdCA = new FlowAttributeChangeEvent("IdBillingAccount", this.IdBillingAccount);
                        this.dispatchEvent(faceIdCA);

                        const erroreCA = new FlowAttributeChangeEvent("errorCA", this.errorCA);
                        this.dispatchEvent(erroreCA);

                        const flagErrorCA = new FlowAttributeChangeEvent("flagErrorCA", this.flagErrorCA);
                        this.dispatchEvent(flagErrorCA);

                        //this.showToast("Successo", "Account BP e CA creati con successo.", "success");

                        this.handleNext();
                    } else if (!bpIdRes || bpIdRes.startsWith("Errore")) {
                        this.showToast("Errore", "Errore in creazione BP.", "error");
                        this.disableProcediButton = true;
                    } else if (!this.skipCAFlow && (!billingIdRes || billingIdRes.startsWith("Errore"))) {
                        this.showToast("Errore", "Errore in creazione CA.", "error");
                        this.disableProcediButton = true;
                    } else if ((this.skipCAFlow || !billingIdRes.startsWith("Errore")) && !bpIdRes.startsWith("Errore")) {
                        //Comunichiamo gli Id al flow e andiamo al prossimo elemento
                        this.IdBusinessPartner = res.IdBusinessPartner;
                        this.IdBillingAccount = res.IdBillingAccount;

                        this.jsonAccountOutputComplete = JSON.stringify(this.jsonAccountOutput);
                        const faceJsOutput = new FlowAttributeChangeEvent("jsonAccountOutputComplete", this.jsonAccountOutputComplete);
                        this.dispatchEvent(faceJsOutput);
                        const faceIdBP = new FlowAttributeChangeEvent("IdBusinessPartner", this.IdBusinessPartner);
                        this.dispatchEvent(faceIdBP);
                        const faceIdCA = new FlowAttributeChangeEvent("IdBillingAccount", this.IdBillingAccount);
                        this.dispatchEvent(faceIdCA);

                        const erroreCA = new FlowAttributeChangeEvent("errorCA", this.errorCA);
                        this.dispatchEvent(erroreCA);

                        const flagErrorCA = new FlowAttributeChangeEvent("flagErrorCA", this.flagErrorCA);
                        this.dispatchEvent(flagErrorCA);

                        this.showToast("Successo", "Account BP creato con successo.", "success");

                        this.handleNext();
                    }
                } else {
                    this.showToast("Errore", "Errore in creazione o comunicazione Account BP", "error");
                }
            })
            .catch((err) => {
                console.error("Error callInsertBPandCA => ", err?.message);
                this.showToast("Errore", "Errore in creazione o comunicazione Account BP", "error");
                this.disableProcediButton = true;
            });
        //this.handleNext();
    }

    async handleConfirmClick(event) {
        const result = await LightningConfirm.open({
            message: "Il campo email è vuoto, cliccare 'Ok' per proseguire.",
            variant: "headerless",
            label: "Attenzione"
            // setting theme would have no effect
        });

        if (result) {
            this.componiJsonOutput();
        } else {
            this.showSpinner = false;
        }
    }

    callCheckCongruenzaCF() {
        var cf = this.codiceFiscale == undefined ? this.cfBpInput : this.codiceFiscale;
        if (this.notItalianFC) {
            this.enableValidityCF();
            this.checkResultValidate();
            return;
        }
        checkConguenzaCF({ cf: cf, nome: this.nome, cognome: this.cognome })
            .then((res) => {
                if (res === "OK") {
                    //check se mi sono arrivate le variabili dal child (che mi arrivano solo dopo validate)
                    this.nomeCognomeCfCongruenti = true;
                    this.checkResultValidate();
                } else {
                    this.showToast("Error", res, "error");
                    /* START MOD 13/03/2024 Author:a.musto@almaviva.it BG-001047*/
                    this.showSpinner = false;
                    /* END MOD 13/03/2024 Author:a.musto@almaviva.it BG-001047*/
                }
            })
            .catch((err) => {
                console.log("Error check congruenza cf-nome-cognome: ", err.message);
                this.showToast("Error", "Nome e Cognome non congruenti al Codice Fiscale inserito.", "error");
                /* START MOD 13/03/2024 Author:a.musto@almaviva.it BG-001047*/
                this.showSpinner = false;
                /* END MOD 13/03/2024 Author:a.musto@almaviva.it BG-001047*/
            });
    }

    isEmpty(value) {
        if (value == null || value == "") {
            return true;
        }
        return false;
    }

    checkValiditaCFPIVA() {
        //Se il campo CFPIVA dovrà essere sempre e solo di 11 => togliere questo If e lasciare solo il check della PIVA
        //Nel validateBefore Next metti manualmente il campo validCF a true e nell'HTML rimetti maxlenght a 11

        if (this.cfpiva.length == 16) {
            this.validaCodiceFiscale(this.cfpiva);
            this.validPIVA = true;
        } else {
            checkPIVA({ vatNumber: this.cfpiva })
                .then((res) => {
                    console.log("res - PIVACHECK: ", res);
                    if (res == "OK") {
                        this.validPIVA = true;
                        this.validCF = true;
                        this.checkResultValidate();
                    } else {
                        this.showToast("Error", res, "error");
                        /* START MOD 13/03/2024 Author:a.musto@almaviva.it BG-001047*/
                        this.showSpinner = false;
                        /* END MOD 13/03/2024 Author:a.musto@almaviva.it BG-001047*/
                    }
                })
                .catch((err) => {
                    console.log("validateBeforeNext error check cf/piva: ", err.message);
                    this.showToast("Error", "Errore nel controllo del campo CodiceFiscale/PartitaIVA.", "error");
                    /* START MOD 13/03/2024 Author:a.musto@almaviva.it BG-001047*/
                    this.showSpinner = false;
                    /* END MOD 13/03/2024 Author:a.musto@almaviva.it BG-001047*/
                });
        }
    }

    enableValidityCF() {
        //Metodo che chiamo quando il cf è estero => non devo eseguire controlli sulla congruenza del nome e cognome nè tantomeno sulla validità del cf
        this.validCF = true;
        this.nomeCognomeCfCongruenti = true;
    }

    disableValidityCF() {
        this.validCF = false;
        this.nomeCognomeCfCongruenti = false;
    }
}