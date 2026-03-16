/**
 * Created by do.migliaccio on 30/11/2023.
 * Abbiamo la casella CF che può essere prepopolata o compilabile
 * Alla pressione del tasto next/Procedi si esegue una ricerca di contatti tramite quel CF
 * Se esiste allora si va automaticamente verso il componente di modifica
 * Altrimenti restiamo in questo componente e mostraimo a video la parte di creazione
 * Al click del tasto next si procede con l'associazione del contatto al case.
 */
import { LightningElement, api, track } from "lwc";
import isBPAccountPrivato from "@salesforce/apex/AQP_WizardAnagraficaController.isBPAccountPrivatoById";
import getPicklistValueACRelQualitaDi from "@salesforce/apex/AQP_WizardAnagraficaController.getPicklistValueACRelQualitaDi";
import { FlowNavigationNextEvent, FlowAttributeChangeEvent, FlowNavigationBackEvent } from "lightning/flowSupport";
import getActiveContactsOfBP from "@salesforce/apex/AQP_WizardAnagraficaController.getActiveContactsOfBP";
import insertWrapper from "@salesforce/apex/AQP_WizardAnagraficaController.insertWrapper";
import getAccountBPPrivatoWrapper from "@salesforce/apex/AQP_WizardAnagraficaController.getAccountBPPrivatoWrapper";
import checkConguenzaCF from "@salesforce/apex/AQP_WizardAnagraficaController.checkConguenzaCFContact";
import CheckFiscalCode from "@salesforce/apex/AQP_Codice_Fiscale_check.CheckFiscalCode";
import decodeFiscalCode from "@salesforce/apex/AQP_WizardAnagraficaController.decodeFiscalCode";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import LightningConfirm from "lightning/confirm";

export default class Aqp_wizardCreateContact extends LightningElement {
    //Variabili input
    @api bpAccountIdInput;
    @api bpAccountRecordTypeIdInput; //Deprecata
    @api cfBpInput; //Deprecata - Viene settato solo in caso di BP SelectedFromList - Cioè quando ho effettivamente un BP
    @api cfBpInputRicercato; //Deprecata - Assume il valore del CF del bp privato Creato -> Il nome resta così perchè il refactor implicherebbe cancellare tutte le vecchie versioni del wizard
    //Variabili input

    @track isPrivato;
    @track cfSearchValue; //CF da ricercare

    @track searchContactNextButton = true; //Abilita il tasto Procedi che esegue la ricerca di un contatto
    @track disableSearchButton = true;
    @track checkContactButton = false; //Abilita il tasto Procedi che ci smista verso la creazione e Associazione del contatto
    @track disableCheckContact = false;
    @track createContactForm = false;

    @track showSpinner = false;
    @track disableCFInput = false;

    @track validCF = false;
    @track nomeCognomeCfCongruenti = false;
    @track rerenderOTP = true;

    //Variabili Form di creazione Contact - Start
    @track inQualitaDi; //DefValue
    @track optionsQualitaDi = []; //Options
    @track jsonCW; //Contact Wrapper Json
    @track nome;
    @track cognome;
    @track codiceFiscale;
    @track luogoNascita;
    @track dataNascita;
    @track provinciaNascita;
    @track sesso;
    @track cellulare; //tutti --- from child OTP -> parent
    @track checkboxCellulare = false; //tutti --- from child OTP -> parent
    @track email; //tutti --- from child OTP -> parent
    @track checkboxEmail = false; //tutti --- from child OTP -> parent
    //Variabili Form di creazione Contact - End

    //Variabili di output - Start
    @api jsonContactFound; //Da mandare al componente di modifica
    @api contactIdOutput;
    @api jsonWrapperOutput;
    @api goToUpdateCase = false;
    @api nomeChiamante;
    //Variabili di output- End

    //Variabili per navigazione Flow - Start
    @api availableActions = [];
    //Variabili per navigazione Flow - End

    //Variabili per comunicare con componente child OTP - start
    @api isWizardCreazioneAccount; //da parent -> child
    @track childFieldsAreCorrect = false; //da child  -> parent
    //Variabili per comunicare con componente child OTP - end

    /* START MOD 15/03/2024 Author:a.musto@almaviva.it BG-001047*/
    @track disableInfoByCF = true;
    @track notItalianFC = false;
    /* END MOD 15/03/2024 Author:a.musto@almaviva.it BG-001047*/

    connectedCallback() {
        //Inizializzo il json per creare il contatto/acr
        this.isWizardCreazioneAccount = true;
        this.jsonWrapperOutput = {};
        /*console.log('CreateContact - cfBpInput (dalla lista di BP): ', this.cfBpInput);*/
        /*console.log('CreateContact - cfBpInputRicercato (BP privato creato): ', this.cfBpInputRicercato);*/
        this.showSpinner = true;
        this.cfSearchValue = "";
        //Arrivo qui con l'Id del BP appea creato.
        //Faccio il check del RT, se è privato => il metodo mi restitusce il CF per cui cercare Contatti, altrimenti no.
        isBPAccountPrivato({ recordId: this.bpAccountIdInput })
            .then((res) => {
                if (res) {
                    //entro qui se ho selezionato un bp privato dalla lista dei BP / creato un BP privato
                    this.isPrivato = true;
                    this.cfSearchValue = res;
                    //this.disableSearchButton = false;
                    this.disableSearchButton = this.cfSearchValue.length == 16 ? false : true;
                } else {
                    this.isPrivato = false;
                }
                this.showSpinner = false;
            })
            .catch((err) => {
                console.log("## connectedCallback - Aqp_wizardCreateContact - Error => ", err.message);
                this.showSpinner = false;
            });
    }

    handleChangeSearchCF(event) {
        //Nel caso in cui il CF è modificabile
        this.cfSearchValue = event.target.value;
        this.disableSearchButton = this.cfSearchValue.length == 16 ? false : true;
        this.checkContactButton = false;
        this.searchContactNextButton = true;
        this.createContactForm = false;
    }

    handleStartSearch() {
        //Al click deve trovare il contatto
        //Se lo trova, componiamo il JSON e andiamo tramite flow al componente di modifca
        //Altrimenti continuiamo con la creazione, mostriamo a video i campi per la creazione
        console.log("cfSearchValue: ", this.cfSearchValue);
        this.showSpinner = true;
        getActiveContactsOfBP({ bpCFFromFlow: this.cfSearchValue, bpIdFromFlow: null })
            .then((res) => {
                if (res) {
                    //console.log('activecontact: ',res);
                    var data = [...res];
                    //console.log('size: ',this.data.length);
                    if (data.length == 0) {
                        //Predisponiamo il form per essere compilato
                        this.createContactForm = true;
                        this.checkContactButton = true;
                        this.searchContactNextButton = false;
                        //Trovami anche le info del campo In qualità di
                        this.optionsQualitaDi = [];
                        getPicklistValueACRelQualitaDi()
                            .then((res) => {
                                if (res) {
                                    for (let i = 0; i < res.length; i++) {
                                        this.optionsQualitaDi = [...this.optionsQualitaDi, { value: res[i], label: res[i] }];
                                    }
                                    if (this.isPrivato == true) {
                                        //Siamo nel caso dove Non abbiamo trovato Referenti ma abbiamo creato un BP di tipo privato
                                        this.prepopulateFormWithPrivatoInfos(); //Prende in ingresso l'Id del bp creato
                                    } else {
                                        this.codiceFiscale = this.cfSearchValue;
                                        this.validaCodiceFiscale(this.codiceFiscale);
                                    }
                                    this.showSpinner = false;
                                }
                            })
                            .catch((err) => {
                                console.log("## getPicklistValueACRelQualitaDi - Aqp_wizardCreateContact - Error => ", err.message);
                            });
                    } else {
                        //console.log('Trovato Referente');
                        //Significa che ha trovato un referente attivo e quindi vado verso la modifica
                        //comunichiamo che la variabile è cambiata, la passiamo a sotto forma di json al flow e andiamo nella schermata della modifica
                        //Ma prima popoliamo come variabile di output il contactId trovato dalla ricerca così poi il case verrà aggiornato correttamente
                        this.createContactForm = false;
                        this.jsonContactFound = data[0];
                        this.contactIdOutput = data[0].ContactId;
                        this.jsonContactFound.AccountBPId = this.bpAccountIdInput;
                        this.jsonContactFound.ACRelationshipId = null;
                        this.nomeChiamante = data[0]?.FirstName + " " + data[0]?.LastName;
                        //qui ora possiamo passare alla schermata di modifica del contatto e da li poi creare un ACR in stato active che associa il contatto trovato e il bp selezionato
                        this.jsonContactFound = JSON.stringify(this.jsonContactFound);
                        const attributeChangeEvent = new FlowAttributeChangeEvent("jsonContactFound", this.jsonContactFound);
                        this.dispatchEvent(attributeChangeEvent);

                        const attributeChangeContactId = new FlowAttributeChangeEvent("contactIdOutput", this.contactIdOutput);
                        this.dispatchEvent(attributeChangeContactId);

                        const attributeChangeNomeChiamante = new FlowAttributeChangeEvent("nomeChiamante", this.nomeChiamante);
                        this.dispatchEvent(attributeChangeNomeChiamante);

                        if (this.availableActions.find((action) => action === "NEXT")) {
                            // navigate to the next screen
                            const navigateNextEvent = new FlowNavigationNextEvent();
                            this.dispatchEvent(navigateNextEvent);
                        }
                        //console.log('dopo il click del next');
                    }
                }
            })
            .catch((err) => {
                console.log("## connectedCallback - AqpWizardCreaContacth - Error => ", err.message);
            });
        this.disableCFInput = true;
    }

    handleChangeInputValue(event) {
        //Aggiorniamo il wrapper
        var formElementId = event.target.id.toString();
        var formElementName = "";
        if (event.target.name != undefined) {
            formElementName = event.target.name.toString();
        }
        if (formElementId.startsWith("form-element-01")) {
            this.nome = event.detail.value;
        } else if (formElementId.startsWith("form-element-02")) {
            this.cognome = event.detail.value;
        } else if (formElementId.startsWith("form-element-03")) {
            //this.codiceFiscale = ;
            this.resetDecodedCFInfo();
            this.validaCodiceFiscale(event.detail.value);
        } else if (formElementId.startsWith("form-element-04")) {
            this.inQualitaDi = event.detail.value;
        } else if (formElementName === "sessoElem") {
            /* START MOD 15/03/2024 Author:a.musto@almaviva.it BG-001047*/
            this.sesso = event.detail.value;
        } else if (formElementName === "dataNascElem") {
            this.dataNascita = event.detail.value;
        } else if (formElementName === "luogoNascElem") {
            this.luogoNascita = event.detail.value;
        } else if (formElementName === "provNascElem") {
            this.provinciaNascita = event.detail.value;
        }
        /* END MOD 15/03/2024 Author:a.musto@almaviva.it BG-001047*/
        //console.log('Create Contact WrapperStringfied: ', JSON.stringify(this.jsonCW));
        //this.jsonWrapperOutput = JSON.stringify(this.jsonCW);
        //this.disableCheckContact = false;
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

    createContactAndACR() {
        //console.log('CreaContactto e ACR ');
        this.showSpinner = true;
        insertWrapper({ jsonWrapper: JSON.stringify(this.jsonWrapperOutput) })
            .then((res) => {
                //console.log('Esito Insert: ', res);
                if (res.toString().startsWith("Errore")) {
                    this.showToast("Errore", res, "error");
                    this.showSpinner = false;
                } else {
                    //Tutto Ok creazione Contact, vado al next step
                    //console.log('Tutto Ok creazione Contact, vado al next step');
                    const attributeChangeContactId = new FlowAttributeChangeEvent("contactIdOutput", res);
                    this.dispatchEvent(attributeChangeContactId);

                    this.nomeChiamante = this.nome + " " + this.cognome;
                    const attributeChangeNomeChiamante = new FlowAttributeChangeEvent("nomeChiamante", this.nomeChiamante);
                    this.dispatchEvent(attributeChangeNomeChiamante);

                    this.goToUpdateCase = true;
                    const attributeChangeBooleanPath = new FlowAttributeChangeEvent("goToUpdateCase", this.goToUpdateCase);
                    this.dispatchEvent(attributeChangeBooleanPath);
                    this.showSpinner = false;
                    this.handleNextScreen();
                }
            })
            .catch((err) => {
                console.log("## createContactAndACR - AqpWizardCreaContacth - Error => ", err.message);
                this.showSpinner = false;
            });
    }

    handlePrevious(event) {
        if (this.availableActions.find((action) => action === "BACK")) {
            // navigate to the next screen
            const navigateBackEvent = new FlowNavigationBackEvent();
            this.dispatchEvent(navigateBackEvent);
        }
    }

    handleNextScreen() {
        if (this.availableActions.find((action) => action === "NEXT")) {
            // navigate to the next screen
            const navigateNextEvent = new FlowNavigationNextEvent();
            this.dispatchEvent(navigateNextEvent);
        }
    }

    prepopulateFormWithPrivatoInfos() {
        //console.log('prepopulate privato from this CF: ', this.cfSearchValue);
        this.rerenderOTP = false;
        getAccountBPPrivatoWrapper({ fiscalCode: this.cfSearchValue, selectedBpId: null })
            .then((res) => {
                if (res) {
                    //console.log('result privato by that cf: ', res);
                    //Valori default form
                    this.nome = res.FirstName;
                    this.cognome = res.LastName;
                    this.codiceFiscale = res.CodiceFiscale;
                    this.cellulare = res.MobilePhone;
                    this.email = res.Email;
                    this.inQualitaDi = "Titolare del contratto domestico";
                    this.decodeFiscalCode(this.codiceFiscale);
                    this.rerenderOTP = true;
                } else {
                    //console.log('0 bp by that cf');
                    this.inQualitaDi = "Titolare del contratto domestico";
                    this.codiceFiscale = this.cfSearchValue;
                    //this.decodeFiscalCode(this.cfBpInput);
                    this.decodeFiscalCode(this.cfSearchValue);
                    this.rerenderOTP = true;
                }
            })
            .catch((err) => {
                console.log("## prepopoluateFormaPrivatoInfo - AqpWizardCreaContacth - Error => ", err.message);
            });
    }

    validaCodiceFiscale(codFiscale) {
        //console.log('Inizio validazione CF: ', codFiscale);
        if (codFiscale.length !== 16) {
            return;
        }
        codFiscale = codFiscale.toUpperCase();
        CheckFiscalCode({ cf: codFiscale })
            .then((res) => {
                if (res !== "OK") {
                    this.showToast("Errore", res, "error");
                } else {
                    this.decodeFiscalCode(codFiscale);
                    this.codiceFiscale = codFiscale;
                }
            })
            .catch((err) => {
                console.error("Error CheckFiscalCode => ", err.message);
            });
        //console.log('Fine validazione CF: ');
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

    decodeFiscalCode(fc) {
        console.log("decode start: ", fc);
        this.showSpinner = true;
        decodeFiscalCode({ fc: fc })
            .then((res) => {
                this.showSpinner = false;
                //console.log('##SUCCESS => ',res);
                this.luogoNascita = res.comune;
                this.provinciaNascita = res.provincia;
                this.dataNascita = res.dataNascita;
                this.sesso = res.sesso;
                this.validCF = true;
            })
            .catch((err) => {
                this.showSpinner = false;
                this.validCF = false;
                this.showToast("Error", " Decode: Codice Fiscale non valido", "error");
                console.error("Error decodeFiscalCode => ", err.message);
            });
    }

    resetDecodedCFInfo() {
        this.showSpinner = true;
        this.luogoNascita = "";
        this.provinciaNascita = "";
        this.dataNascita = "";
        this.sesso = "";
        this.showSpinner = false;
    }

    validateBeforeNext() {
        //this.childFieldsAreCorrect settato dalla chiamata checkValidityFieldsChildComponent
        //this.validCF settato appena viene popolato il CF a 16 cifre
        //inputsCorrecct viene settato al click del tasto procedi controllando tutte le validations su ogni field
        //nomeCognomeCfCongruenti viene settata dalla chiamata al metodo apex.

        /* START MOD 15/03/2024 Author:a.musto@almaviva.it BG-001047*/
        this.showSpinner = true;
        /* END MOD 15/03/2024 Author:a.musto@almaviva.it BG-001047*/
        var validateSuccessfull = false;
        this.template.querySelector("c-a-q-p_-contact-o-t-p").checkValitidyFieldsChildComponent(); //mi setta : childFieldsAreCorrect
        //check generale componente padre
        const isInputsCorrect = [...this.template.querySelectorAll("lightning-input")].reduce((validSoFar, inputField) => {
            inputField.reportValidity();
            /* START MOD 15/03/2024 Author:a.musto@almaviva.it BG-001047*/
            this.showSpinner = false;
            /* END MOD 15/03/2024 Author:a.musto@almaviva.it BG-001047*/
            return validSoFar && inputField.checkValidity();
        }, true);
        //Perchè isInputsCorrect ci dice se esiste il nome, cognome e CF
        if (isInputsCorrect) {
            if (this.notItalianFC) {
                this.enableValidityCF();
                if (!this.email) {
                    this.handleConfirmClick();
                } else {
                    this.componiJsonOutput();
                    this.createContactAndACR();
                }
                return;
            }
            checkConguenzaCF({ cf: this.codiceFiscale, nome: this.nome, cognome: this.cognome })
                .then((res) => {
                    if (res === "OK") {
                        //check se mi sono arrivate le variabili dal child (che mi arrivano solo dopo validate)
                        this.nomeCognomeCfCongruenti = true;
                        validateSuccessfull = isInputsCorrect && this.childFieldsAreCorrect && this.validCF && this.nomeCognomeCfCongruenti;

                        if (validateSuccessfull) {
                            if (!this.email) {
                                this.handleConfirmClick();
                            } else {
                                this.componiJsonOutput();
                                this.createContactAndACR();
                            }
                        } else {
                            this.showToast("Errore", "Compilare correttamente i campi obbligatori.", "error");
                            console.log("NO 1");
                            this.jsonWrapperOutput = {};
                            console.log("NO 2");
                        }
                    } else {
                        this.showToast("Error", "Nome e Cognome non congruenti al Codice Fiscale inserito.", "error");
                    }
                    /* START MOD 15/03/2024 Author:a.musto@almaviva.it BG-001047*/
                    this.showSpinner = false;
                    /* END MOD 15/03/2024 Author:a.musto@almaviva.it BG-001047*/
                })
                .catch((err) => {
                    console.log("Error check congruenza cf-nome-cognome: ", err.message);
                    this.showToast("Error", "Nome e Cognome non congruenti al Codice Fiscale inserito.", "error");
                    /* START MOD 15/03/2024 Author:a.musto@almaviva.it BG-001047*/
                    this.showSpinner = false;
                    /* END MOD 15/03/2024 Author:a.musto@almaviva.it BG-001047*/
                });
        }
    }

    /*validateBeforeNext(){
        //Check generale dal componente figlio
        this.template.querySelector("c-a-q-p_-contact-o-t-p").checkValitidyFieldsChildComponent();
        //check generale componente padre
        const isInputsCorrect = [...this.template.querySelectorAll('lightning-input')]
            .reduce((validSoFar, inputField) => {
                inputField.reportValidity();
                return validSoFar && inputField.checkValidity();
            }, true);

        this.callCheckCongruenzaCF();

        //check se mi sono arrivate le variabili dal child (che mi arrivano solo dopo validate)
        if(isInputsCorrect == true && this.childFieldsAreCorrect && this.validCF == true && this.nomeCognomeCfCongruenti){
            //console.log('Abbiamo tutto');
            if(!this.email){
                this.handleConfirmClick();
            }else{
                this.componiJsonOutput();
                this.createContactAndACR();
            }
        }else{
            this.showToast('Errore', 'Compilare correttamente i campi obbligatori.','error');
            //console.log('NO ');
            this.jsonWrapperOutput= {}
        }
    }*/
    componiJsonOutput() {
        //Questo sarà l'ultimo metodo prima della chiamata apex, prima anche del check dei dati
        //Json di output dovrà matchare con la struttura in apex così da fare il deserialize con facilità
        this.jsonWrapperOutput.AccountBPId = this.bpAccountIdInput;
        this.jsonWrapperOutput.FirstName = this.nome.toUpperCase();
        this.jsonWrapperOutput.LastName = this.cognome.toUpperCase();
        this.jsonWrapperOutput.CodiceFiscale = this.codiceFiscale.toUpperCase();
        this.jsonWrapperOutput.MobilePhone = this.cellulare;
        this.jsonWrapperOutput.IsMobilePhoneVerified = this.checkboxCellulare;
        this.jsonWrapperOutput.Email = this.email?.toUpperCase();
        this.jsonWrapperOutput.IsEmailVerified = this.checkboxEmail;
        this.jsonWrapperOutput.Sesso = this.sesso.toUpperCase();
        this.jsonWrapperOutput.LuogoDiNascita = this.luogoNascita.toUpperCase();
        this.jsonWrapperOutput.ProvinciaDiNascita = this.provinciaNascita != undefined ? this.provinciaNascita.toUpperCase() : "";
        this.jsonWrapperOutput.DataDiNascita = this.dataNascita;
        //In questo modo dovrei avere una struttura con solo i campi popolati
        //console.log('jsonOutputStringfy: ', JSON.stringify(this.jsonWrapperOutput));
    }

    async handleConfirmClick(event) {
        console.log("handleConfirmClick");
        const result = await LightningConfirm.open({
            message: "Il campo email è vuoto, cliccare 'Ok' per proseguire.",
            variant: "headerless",
            label: "Attenzione"
            // setting theme would have no effect
        });
        //Confirm has been closed
        //result is true if OK was clicked
        //and false if cancel was clicked
        console.log("result: ", result);
        if (result) {
            /* START MOD 13/03/2024 Author:a.musto@almaviva.it BG-001047*/
            this.showSpinner = true;
            /* END MOD 13/03/2024 Author:a.musto@almaviva.it BG-001047*/
            this.componiJsonOutput();
            this.createContactAndACR();
        }
    }

    enableValidityCF() {
        //Metodo che chiamo quando il cf è estero => non devo eseguire controlli sulla congruenza del nome e cognome nè tantomeno sulla validità del cf
        this.validCF = true;
        this.nomeCognomeCfCongruenti = true;
    }

    callCheckCongruenzaCF() {
        if (this.notItalianFC) {
            this.enableValidityCF();
            //this.checkResultValidate();
            return;
        }
        checkConguenzaCF({ cf: this.codiceFiscale, nome: this.nome, cognome: this.cognome })
            .then((res) => {
                if (res === "OK") {
                    //check se mi sono arrivate le variabili dal child (che mi arrivano solo dopo validate)
                    this.nomeCognomeCfCongruenti = true;
                } else {
                    this.showToast("Error", "Nome e Cognome non congruenti al Codice Fiscale inserito.", "error");
                }
            })
            .catch((err) => {
                console.log("error check congruenza cf-nome-cognome: ", err.message);
                this.showToast("Error", "Nome e Cognome non congruenti al Codice Fiscale inserito.", "error");
            });
    }

    /* START MOD 15/03/2024 Author:a.musto@almaviva.it BG-001047*/
    get sessoOptions() {
        return [
            { label: "M", value: "M" },
            { label: "F", value: "F" }
        ];
    }

    handleOnChangeNotItalianCF(evt) {
        this.notItalianFC = evt.detail.checked;
        this.disableInfoByCF = !this.notItalianFC;

        if (!this.notItalianFC) {
            this.disableValidityCF();
            this.validaCodiceFiscale(this.codiceFiscale);
        }
    }

    disableValidityCF() {
        this.validCF = false;
        this.nomeCognomeCfCongruenti = false;
    }

    /* END MOD 15/03/2024 Author:a.musto@almaviva.it BG-001047*/
}