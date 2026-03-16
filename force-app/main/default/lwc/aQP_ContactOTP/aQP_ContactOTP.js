/**
 * Created by Do.Migliaccio on 08/09/2023.
 */

import { LightningElement } from "lwc";
import { track, wire, api } from "lwc";
import getInfoContact from "@salesforce/apex/AQP_modificaContattoOTPController.retriveInfo";
import updateContact from "@salesforce/apex/AQP_modificaContattoOTPController.updateContact";
import labelWarningCampi from "@salesforce/label/c.AQP_warining_Campi_OTP";
import LightningConfirm from "lightning/confirm";
import { CurrentPageReference } from "lightning/navigation";
import executeFlow from "@salesforce/apex/AQP_modificaContattoOTPController.executeFlow";
import { CloseActionScreenEvent } from "lightning/actions";
import { ShowToastEvent } from "lightning/platformShowToastEvent";

export default class AQPContactOTP extends LightningElement {
    recordId;

    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.recordId = currentPageReference.state.recordId;
        }
    }

    //Variabili di sistema - Start
    @track showSpinner;
    //@track isWizardAnagraficaFlow = false;
    @track showTitleAndFooter;
    @track activatePaddingAround = false;
    @track disableMobileButton;
    @track disableEmailButton;
    @track OTPnumber_email = "";
    @track OTPnumber_mobile = "";
    @track showOtpEmail = false;
    @track showOtpNumber = false;
    parametriToSendBE = [];
    objectApiName = "Contact";
    //Variabili di sistema - End

    //Variabili valori default - Start
    emailCheckboxDB = false;
    mobileCheckboxDB = false;
    emailDB;
    mobileDB;
    //Variabili valori default - End

    //Variabili valori aggiornati - Start
    @track emailCheckBox;
    @track mobileCheckBox;
    @track mobileValue;
    @track emailValue;
    //Variabiloi valori aggiornati - End

    //Variabili input - Start
    @api isCreaAnagrafica; //Se il parent è creaContatto o CreaBP
    @api isModificaAnagrafica; //Se il parent è modificaContatto
    @api contactIdFromParent;
    @api cellulareNonObbligatorio; //in caso di creaContatto = true, in caso di CreaBp = false
    @api cellulareFromBpPrivato;
    @api emailFromBpPrivato;
    //Varibalili input - End

    //Variaibli non più usate - Start
    @track contactWrapperOTPFields;
    @api contactWrapperJsonFromFlow;
    @api secondPartWrapperOutput;
    //Variaibli non più usate - End

    get paddingClass() {
        //if changeStle is true, getter will return class1 else class2
        return this.activatePaddingAround ? "slds-grid slds-gutters slds-wrap slds-p-around_large" : "slds-grid slds-gutters slds-wrap slds-p-top_x-small";
    }

    connectedCallback() {
        this.showTitleAndFooter = false;
        this.showSpinner = true;
        this.cellulareNonObbligatorio = this.cellulareNonObbligatorio != undefined ? this.cellulareNonObbligatorio : false;
        console.log("cellulareNonObbligatorio: ", this.cellulareNonObbligatorio);
        console.log("cellulareFromBpPrivato: ", this.cellulareFromBpPrivato);
        console.log("emailFromBpPrivato: ", this.emailFromBpPrivato);
        if (this.isCreaAnagrafica) {
            console.log("isCrea wizard");

            this.emailDB = this.emailFromBpPrivato != undefined ? this.emailFromBpPrivato : "";
            this.emailValue = this.emailFromBpPrivato != undefined ? this.emailFromBpPrivato : "";
            this.emailCheckboxDB = false;
            this.disableEmailButton = true;
            this.mobileDB = this.cellulareFromBpPrivato != undefined ? this.cellulareFromBpPrivato : "";
            this.mobileValue = this.cellulareFromBpPrivato != undefined ? this.cellulareFromBpPrivato : "";
            this.mobileCheckboxDB = false;
            this.disableMobileButton = true;

            this.showSpinner = false;

            /*console.log('Connected DefaultValues: ');
            console.log('emailDB: ', this.emailDB);
            console.log('emailDB cbx: ', this.emailCheckboxDB);
            console.log('numeroDB: ', this.mobileDB);
            console.log('numeroDB cbx: ', this.mobileCheckboxDB);*/
        } else {
            var contactRecordId;
            if (this.isModificaAnagrafica) {
                console.log("modifica referente from wizard id : ", this.contactIdFromParent);
                contactRecordId = this.contactIdFromParent;
            } else {
                console.log("otp standalone recordId : ", this.recordId);
                contactRecordId = this.recordId;
                this.activatePaddingAround = true;
                this.showTitleAndFooter = true;
            }
            getInfoContact({ recordIdContact: contactRecordId })
                .then((res) => {
                    if (res) {
                        console.log("res: ", res);
                        this.emailDB = res.Email;
                        this.emailCheckboxDB = res.AQP_EmailVerificata__c;
                        this.disableEmailButton = res.AQP_EmailVerificata__c;
                        this.mobileDB = res.MobilePhone;
                        this.mobileCheckboxDB = res.AQP_NumberoMobileVerificato__c;
                        this.disableMobileButton = res.AQP_NumberoMobileVerificato__c;
                        this.showSpinner = false;

                        this.emailValue = res.Email;
                        this.emailCheckBox = res.AQP_EmailVerificata__c;
                        this.mobileValue = res.MobilePhone;
                        this.mobileCheckBox = res.AQP_NumberoMobileVerificato__c;

                        /*console.log('Connected DefaultValues: ');
                        console.log('emailDB: ', this.emailDB);
                        console.log('emailDB cbx: ', this.emailCheckboxDB);
                        console.log('numeroDB: ', this.mobileDB);
                        console.log('numeroDB cbx: ', this.mobileCheckboxDB);*/
                    }
                })
                .catch((err) => {
                    this.showSpinner = false;
                    console.log("## connectedCallback - Error => ", err);
                });
        }
    }

    generaOTP() {
        let number = "";
        for (let i = 0; i < 6; i++) {
            number = number + Math.floor(Math.random() * 9);
        }
        return number;
    }

    @api checkValitidyFieldsChildComponent() {
        const isInputsCorrect = [...this.template.querySelectorAll("lightning-input")].reduce((validSoFar, inputField) => {
            inputField.reportValidity();
            return validSoFar && inputField.checkValidity();
        }, true);

        console.log("tutto ok da figlio?: ", isInputsCorrect);
        if (this.isCreaAnagrafica || this.isModificaAnagrafica) {
            const childFieldsOk = new CustomEvent("checkchildfields", {
                detail: isInputsCorrect
            });
            this.dispatchEvent(childFieldsOk);
        }
    }

    @api passDefaultValues() {
        var defaultValues = {};
        defaultValues.emailDB = this.emailDB;
        defaultValues.emailCheckboxDB = this.emailCheckboxDB;
        defaultValues.disableEmailButton = this.disableEmailButton;
        defaultValues.mobileDB = this.mobileDB;
        defaultValues.mobileCheckboxDB = this.mobileCheckboxDB;
        defaultValues.disableMobileButton = this.disableMobileButton;

        console.log("valori default da figlio: ", JSON.stringify(defaultValues));
        if (this.isCreaAnagrafica || this.isModificaAnagrafica) {
            const defaultOtpValues = new CustomEvent("defaultotpvalues", {
                detail: JSON.stringify(defaultValues)
            });
            this.dispatchEvent(defaultOtpValues);
        }
    }

    /** NUMERO - Start **/
    handleChangeMobile(event) {
        // Deve immagazzinare il nuovo valore del numero di telefono.
        this.mobileValue = event.target.value;

        const isInputCorrect = [...this.template.querySelectorAll(".formEl03")].reduce((validSoFar, inputField) => {
            inputField.reportValidity();
            return validSoFar && inputField.checkValidity();
        }, true);

        //console.log('mobileDB & newValue: ', this.mobileDB, '-',this.mobileValue);
        if (this.mobileDB !== this.mobileValue) {
            this.mobileCheckBox = false;
            this.disableMobileButton = isInputCorrect && !this.mobileCheckBox ? false : true;
        } else if (this.mobileDB === this.mobileValue) {
            this.mobileCheckBox = this.mobileCheckboxDB;
            this.disableMobileButton = this.mobileCheckboxDB;
        }

        if (this.isCreaAnagrafica || this.isModificaAnagrafica) {
            //Comunichiamo al parent Crea Anagrafica che il valore è cambiato.
            const changeNumberEvent = new CustomEvent("getnumbervalue", {
                detail: event.target.value
            });
            this.dispatchEvent(changeNumberEvent);
        }
    }

    handleChangeToggleMobile(evt) {
        //this.disableMobileButton = !this.disableMobileButton;
        this.disableMobileButton = evt.detail.checked;
        this.mobileCheckBox = evt.detail.checked;

        //Comunicare valori ai componenti padre
        if (this.isCreaAnagrafica || this.isModificaAnagrafica) {
            const changeNumberCBXEvent = new CustomEvent("getnumbercbxvalue", {
                detail: evt.detail.checked
            });
            this.dispatchEvent(changeNumberCBXEvent);
        }
    }

    handleClickNumero() {
        /** Deve generare l'OTP e lanciare il flow.
         * Per lanciare il flow popolo i parametri da inviare che è un vettore di 3 elementi:
         * il primo deve assumere valori come 'isSMS' o 'isEmail' (matchano con i controlli nel flow) che aiutano a capire il path da seguire una volta nel flow
         * il secondo è l'otp che verrà mandato come email o sms
         * il terzo indica il destinatario. **/

        console.log("Cliccato - numero");

        //[START MOD RM 14/03/2024]  @Author:r.mauriello@almaviva.it @Description:Aggiunto Spinner
        this.showSpinner = true;
        this.OTPnumber_mobile = this.generaOTP();
        this.showOtpNumber = true;

        this.parametriToSendBE[0] = "isSMS"; //Serve al flow per determinare il path da seguire
        this.parametriToSendBE[1] = this.OTPnumber_mobile;

        //se this.emailUpdated == null => nel flow manda quello di default
        if (this.mobileValue) {
            this.parametriToSendBE[2] = this.mobileValue;
        } else {
            /*var defMob =  this.template.querySelector('lightning-input-field[data-id="MobilePhoneField"]').value;        //TODO CAMBIARE
            this.parametriToSendBE[2] = defMob;*/
            this.parametriToSendBE[2] = this.mobileDB;
        }

        //console.log('NumberCheck=> [0]: ', this.parametriToSendBE[0], ' [1]: ', this.parametriToSendBE[1], ' [2]:  ', this.parametriToSendBE[2]  );

        executeFlow({ inputsFromFE: this.parametriToSendBE })
            .then((res) => {
                if (res) {
                    //[START MOD RM 14/03/2024]  @Author:r.mauriello@almaviva.it @Description:Gestione Ritorno invio OTP
                    console.log("Invio OTP ", res);
                    if (res === "true") {
                        this.showSuccessPopUp("SMS OTP Inviato con successo", "SMS Inviato");
                    } else {
                        this.showErrorPopUp("Attenzione invio non riuscito, contattare il supporto", "Invio SMS non riuscito");
                        this.showOtpNumber = false;
                    }
                }
                this.showSpinner = false;
            })
            .catch((err) => {
                console.log("## handleClickEmailError - Error => ", err);
                this.showSpinner = false;
                this.showOtpNumber = false;
                this.showErrorPopUp("Attenzione invio non riuscito, contattare il supporto", "Invio SMS non riuscito");
            });
    }
    /** NUMERO - End **/

    /** EMAIL - Start **/
    handleChangeEmail(event) {
        this.emailValue = event.target.value;

        const isInputCorrect = [...this.template.querySelectorAll(".formEl04")].reduce((validSoFar, inputField) => {
            inputField.reportValidity();
            return validSoFar && inputField.checkValidity();
        }, true);

        if (this.emailDB !== this.emailValue) {
            this.emailCheckBox = false;
            //this.template.querySelectorAll(['.EmailCBX']).value = false;
            this.disableEmailButton = isInputCorrect && !this.emailCheckBox ? false : true;
        } else if (this.emailDB === this.emailValue) {
            this.emailCheckBox = this.emailCheckboxDB;
            //this.template.querySelectorAll(['.EmailCBX']).value = this.emailCheckboxDB;
            this.disableEmailButton = this.emailCheckboxDB;
        }

        //Comunichiamo al parent Crea Anagrafica che il valore è cambiato.
        if (this.isCreaAnagrafica || this.isModificaAnagrafica) {
            const changeEmailEvent = new CustomEvent("getemailvalue", {
                detail: event.target.value
            });
            this.dispatchEvent(changeEmailEvent);
        }
    }

    handleChangeToggleEmail(evt) {
        this.disableEmailButton = evt.detail.checked;
        this.emailCheckBox = evt.detail.checked;
        console.log("disabilita tasto verifica email: ", this.disableEmailButton);

        //Comunicare valori ai componenti padre
        if (this.isCreaAnagrafica || this.isModificaAnagrafica) {
            const changeEmailCBXEvent = new CustomEvent("getemailcbxvalue", {
                detail: evt.detail.checked
            });
            this.dispatchEvent(changeEmailCBXEvent);
        }
    }

    handleClickEmail(event) {
        /** Deve generare l'OTP e lanciare il flow.
         * Per lanciare il flow popolo i parametri da inviare che è un vettore di 3 elementi:
         * il primo deve assumere valori come 'isSMS' o 'isEmail' (matchano con i controlli nel flow) che aiutano a capire il path da seguire una volta nel flow
         * il secondo è l'otp che verrà mandato come email o sms
         * il terzo indica il destinatario. **/

        console.log("Cliccato - email");
        this.OTPnumber_email = this.generaOTP();
        //[START MOD RM 14/03/2024]  @Author:r.mauriello@almaviva.it @Description:Gestione Spinner
        this.showSpinner = true;
        this.showOtpEmail = true;
        this.parametriToSendBE[0] = "isEmail"; //Serve al flow per determinare il path da seguire
        this.parametriToSendBE[1] = this.OTPnumber_email;

        //se this.emailUpdated == null => nel flow manda quello di default
        if (this.emailValue) {
            this.parametriToSendBE[2] = this.emailValue;
        } else {
            /*var defEmail =  this.template.querySelector('lightning-input-field[data-id="EmailField"]').value;            //TODO CAMBIARE
            this.parametriToSendBE[2] = defEmail;*/
            this.parametriToSendBE[2] = this.emailDB;
        }

        //console.log('EmailCheck=> [0]: ', this.parametriToSendBE[0], ' [1]: ', this.parametriToSendBE[1], ' [2]:  ', this.parametriToSendBE[2]  );

        executeFlow({ inputsFromFE: this.parametriToSendBE })
            .then((res) => {
                if (res) {
                    //[START MOD RM 14/03/2024]  @Author:r.mauriello@almaviva.it @Description:Gestione Ritorno invio OTP
                    console.log("Invio OTP ", res);
                    if (res === "true") {
                        this.showSuccessPopUp("Email OTP Inviata con successo", "Email Inviata");
                    } else {
                        this.showErrorPopUp("Attenzione invio non riuscito, contattare il supporto", "Invio Email non riuscito");
                        this.showOtpEmail = false;
                    }
                }
                this.showSpinner = false;
            })
            .catch((err) => {
                console.log("## handleClickEmailError - Error => ", err);
                this.showSpinner = false;
                this.showOtpEmail = false;
                this.showErrorPopUp("Attenzione invio non riuscito, contattare il supporto", "Invio Email non riuscito");
            });
    }
    /** EMAIL - End **/

    /** Controllo e Salvataggio modifiche - Start **/
    /*handleSubmit(event){
        const fields = event.detail.fields;
        this.template.querySelector('lightning-record-edit-form').submit(fields);
        this.showSuccessToast();
        this.closeQuickAction();
    }*/

    handleUpdateRecord(event) {
        this.showSpinner = true;
        var jsonUpdateContact = {};
        jsonUpdateContact.Id = this.recordId; //deve essere per forza questo perchè questo metodo lo usiamo solo dall' OTP stand alone
        jsonUpdateContact.Email = this.emailValue;
        jsonUpdateContact.MobilePhone = this.mobileValue;
        jsonUpdateContact.AQP_EmailVerificata__c = this.emailCheckboxDB;
        jsonUpdateContact.AQP_NumberoMobileVerificato__c = this.mobileCheckboxDB;

        //call to Apex
        updateContact({ jsonContactToUpdate: JSON.stringify(jsonUpdateContact) })
            .then((res) => {
                if (res) {
                    this.showSpinner = false;
                    if (res != "True") {
                        console.log("## Contact OTP - UpdateContact - Error => ", res);
                        this.showErrorToast();
                    } else {
                        this.showSuccessToast();
                    }
                    this.closeQuickAction();
                }
            })
            .catch((err) => {
                console.log("## Contact OTP - UpdateContact - Error => ", err);
            });
    }

    checkBeforeSave(event) {
        console.log("checkbeforeSave");

        const isInputsCorrect = [...this.template.querySelectorAll("lightning-input")].reduce((validSoFar, inputField) => {
            inputField.reportValidity();
            return validSoFar && inputField.checkValidity();
        }, true);

        if (isInputsCorrect) {
            if (!this.mobileCheckBox || !this.emailCheckBox) {
                this.handleConfirmClick(event);
            } else {
                this.handleUpdateRecord();
            }
        } else {
            console.log("Campi incompleti");
        }
    }
    /** Controllo e Salvataggio modifiche - End **/

    closeQuickAction() {
        this.dispatchEvent(new CloseActionScreenEvent());
    }

    async handleConfirmClick(event) {
        console.log("handleConfirmClick");
        const result = await LightningConfirm.open({
            message: labelWarningCampi,
            variant: "headerless",
            label: labelWarningCampi
            // setting theme would have no effect
        });
        //Confirm has been closed
        //result is true if OK was clicked
        //and false if cancel was clicked
        console.log("result: ", result);
        if (result) {
            //this.handleSubmit(event);
            this.handleUpdateRecord();
        }
    }

    showSuccessToast() {
        const evt = new ShowToastEvent({
            title: "Contatto Aggiornato",
            message: "Operazione eseguita con successo.",
            variant: "success",
            mode: "dismissable"
        });
        this.dispatchEvent(evt);
    }

    showErrorToast() {
        const evt = new ShowToastEvent({
            title: "Errore",
            message: "Operazione di aggiornamento non eseguita.",
            variant: "error",
            mode: "dismissable"
        });
        this.dispatchEvent(evt);
    }

    showSuccessPopUp(message, title) {
        const evt = new ShowToastEvent({
            title: title,
            message: message,
            variant: "success",
            mode: "dismissable"
        });
        this.dispatchEvent(evt);
    }

    showErrorPopUp(message, title) {
        const evt = new ShowToastEvent({
            title: title,
            message: message,
            variant: "error",
            mode: "dismissable"
        });
        this.dispatchEvent(evt);
    }
}