/**
 * Created by fabriziocitro on 28/07/25.
 */

import { LightningElement, track, api } from "lwc";
import getUserContactData from "@salesforce/apex/AQP_MyProfileController.getUserContactData";
import executeSendOTP from "@salesforce/apex/AQP_OTP_UtilityMethods.executeSendOTP";
import verifyOTP from "@salesforce/apex/AQP_OTP_UtilityMethods.verifyOTP";
import updateUserContactData from "@salesforce/apex/AQP_MyProfileController.updateUserContactData";
import { showLwrToast as showCentralizedToast } from "c/aQP_lwrToastService";
import LABEL_NO_CONT_MSG from "@salesforce/label/c.AQP_PC_Documenti_Msg_NoContact";
import LABEL_UNABLE_LOAD from "@salesforce/label/c.AQP_PC_Documenti_Error_LoadData_Prefix";
import LABEL_INSERT_VALID_NUM from "@salesforce/label/c.AQP_PC_BollWeb_Validation_Numero_Telefono_Valido";
import LABEL_ERROR from "@salesforce/label/c.AQP_PC_Toast_Title_Error";
import LABEL_ERROR_SEND_OTP from "@salesforce/label/c.AQP_PC_OTP_Send_Error";
import LABEL_INSERT_OTP from "@salesforce/label/c.AQP_PC_Validation_Inserire_OTP";
import LABEL_PHONE_SUCCESS_MSG from "@salesforce/label/c.AQP_PC_AFCons_PhoneVerified";
import LABEL_OTP_ERROR_MSG from "@salesforce/label/c.AQP_PC_OTP_Invalid_Error";
import LABEL_OTP_VERIFY_ERR from "@salesforce/label/c.AQP_PC_OTP_Verify_Error";
import LABEL_OTP_SMS_CODE_SENT from "@salesforce/label/c.AQP_PC_AFCons_OtpSmsSent";
import LABEL_NEW_OTP_CODE_SENT from "@salesforce/label/c.AQP_PC_ANewOTPCodeHasBeenSent";
import LABEL_NEW_NUMBER_VERIFICATION from "@salesforce/label/c.AQP_PC_NewNumberVerification";
import LABEL_VALID_PEC from "@salesforce/label/c.AQP_PC_ValidPECEmail";
import LABEL_SUCCESS from "@salesforce/label/c.AQP_PC_Toast_Title_Success";
import LABEL_SUCCESS_MSG from "@salesforce/label/c.AQP_PC_Documenti_Msg_Update_Success";
import LABEL_SAVE_NOT_GOOD from "@salesforce/label/c.AQP_PC_Documenti_Error_Save_Failed";
import LABEL_IMPOSSIBLE_SAVE_DATA from "@salesforce/label/c.AQP_PC_Documenti_Error_Save_Prefix";
import LABEL_LOADING from "@salesforce/label/c.AQP_PC_Documenti_Common_Loading";
import LABEL_PERSONAL_DATA from "@salesforce/label/c.AQP_PC_Personal_Data";
import LABEL_PERSONAL_DATA_DESC from "@salesforce/label/c.AQP_PC_PersonalDataDesc";
import LABEL_NAME from "@salesforce/label/c.AQP_PC_Generic_Name";
import LABEL_LASTNAME from "@salesforce/label/c.AQP_PC_Lastname";
import LABEL_PHONE_NUM from "@salesforce/label/c.AQP_PC_Case_Desc_Phone";
import LABEL_SEND_VERIFICATION_CODE from "@salesforce/label/c.AQP_PC_Button_Send_Otp";
import LABEL_INSERT_VERIFICATION_CODE from "@salesforce/label/c.AQP_PC_Label_Otp_Input";
import LABEL_CONFIRM from "@salesforce/label/c.AQP_PC_Button_Confirm";
import LABEL_RESEND_SMS from "@salesforce/label/c.AQP_PC_Button_Resend_Sms";
import LABEL_COMPANY_NAME from "@salesforce/label/c.AQP_PC_AFCons_RagioneSociale";
import LABEL_N_EMPLOYEE from "@salesforce/label/c.AQP_PC_NumberOfEmployees";
import LABEL_PEC from "@salesforce/label/c.AQP_PC_PEC";
import LABEL_NATIONALITY from "@salesforce/label/c.AQP_PC_Nationality";
import LABEL_TAX_CODE from "@salesforce/label/c.AQP_AssociaBP_Label_CF";
import LABEL_COMPANY_TAX_CODE from "@salesforce/label/c.AQP_PC_CompanyTaxCode";
import LABEL_VAT_NUMBER from "@salesforce/label/c.AQP_PC_Label_PartitaIVA";
import LABEL_COMPANY_NATIONALITY from "@salesforce/label/c.AQP_PC_CompanyNationality";
import LABEL_AS from "@salesforce/label/c.AQP_AssociaBP_Summary_InQualitaDi";
import LABEL_COMPANY_REGISTRATION_NUM from "@salesforce/label/c.AQP_PC_RegisterEntry";
import LABEL_REA from "@salesforce/label/c.AQP_PC_REANumber";
import LABEL_CERTIFICATE_DATE from "@salesforce/label/c.AQP_PC_CertificateDate";
import LABEL_LEGAL_FORM from "@salesforce/label/c.AQP_PC_LegalForm";
import LABEL_CHAMBER from "@salesforce/label/c.AQP_PC_CompetentChamber";
import LABEL_SAVE from "@salesforce/label/c.AQP_PC_Documenti_Button_Save";
import LABEL_DATA_VALIDATION_ERROR from "@salesforce/label/c.AQP_PC_CredentialRecovery_DataValidationError";

//import { loadStyle } from 'lightning/platformResourceLoader';
//import SHARED_STYLES from '@salesforce/resourceUrl/AQP_PC_Style';

export default class AQP_PC_ModificaDatiAnagrafici extends LightningElement {
    /*
    @track firstName = '';
    @track lastName = '';
    @track mobile = '';
    @track ragioneSociale = '';
    @track numeroDipendenti = '';
    @track pec = '';
    @track cellOtp = '';
    @track disableNameEdit = false;
    @track isImpresa = false;
    @track showRagioneSociale = false;
    @track showOtpSection = false;

    @track cellError = '';
    @track cellOtpError = '';
    @track cellOtpSentMsg = '';
    @track cellOtpSending = false;

    // Bottone mostrato solo se il numero è non vuoto e formalmente corretto
    get showSendCellOtpButton() {
        return this.mobile && this.validateMobile(this.mobile);
    }

    preventSubmit(event) {
        event.preventDefault();
    }

    handleFirstNameChange(event) {
        this.firstName = event.target.value;
    }

    handleLastNameChange(event) {
        this.lastName = event.target.value;
    }

    handleMobileChange(event) {
        this.mobile = event.target.value;
        this.cellError = '';
        this.cellOtpSentMsg = '';
        // Nasconde OTP se si cambia numero
        this.showOtpSection = false;
        this.cellOtp = '';
    }

    handleRagioneSocialeChange(event) {
        this.ragioneSociale = event.target.value;
    }

    handleNumeroDipendentiChange(event) {
        this.numeroDipendenti = event.target.value;
    }

    handlePecChange(event) {
        this.pec = event.target.value;
    }

    async sendCellOtp() {
        this.cellError = '';
        this.cellOtpSentMsg = '';
        if (!this.validateMobile(this.mobile)) {
            this.cellError = 'Inserire un numero di cellulare valido';
            return;
        }
        this.cellOtpSending = true;
        try {
            // await sendCellVerificationCode({ mobile: this.mobile });
            // Simulazione async finta, togli e decommenta sopra su Salesforce
            await new Promise((res) => setTimeout(res,700));
            this.cellOtpSentMsg = 'Codice di verifica inviato via SMS!';
            this.showOtpSection = true;
        } catch (err) {
            this.cellError = 'Errore durante l\'invio del codice. Riprova.';
        }
        this.cellOtpSending = false;
    }

    validateMobile(mobile) {
        // Pattern base: +39 333 1234567 o 3331234567
        const re = /^(\+39)?\s*\d{3}\s*\d{6,7}$/;
        return re.test(mobile);
    }

    handleCellOtpChange(event) {
        this.cellOtp = event.target.value;
    }

    async verifyCellOtp() {
        // Sostituire con chiamata Apex a verifica OTP;
        // per ora simulazione:
        this.cellOtpError = '';

        if (!this.cellOtp || this.cellOtp.length < 4) {
            this.cellOtpError = 'Inserire il codice OTP ricevuto via SMS.';
            return;
        }

        try {
            // Simulazione verifica OTP
            await new Promise(res => setTimeout(res, 500));
            const result = false; // simulazione

            if (result === true) {
                this.cellOtpSentMsg = 'Numero verificato con successo!';
                this.cellError = '';
                this.cellOtp = '';
            } else {
                this.cellOtpError = 'Codice OTP non valido o scaduto.';
            }
        } catch (error) {
            this.cellOtpError = 'Errore di verifica. Riprova.';
        }


    }

    handleSave() {
        // Implementare logica di salvataggio e validazioni.
        console.log('Salva dati:', {
            nome: this.firstName,
            cognome: this.lastName,
            mobile: this.mobile,
            ragioneSociale: this.ragioneSociale,
            numeroDipendenti: this.numeroDipendenti,
            pec: this.pec
        });
    }
    */
    labels = {
        noContMsg: LABEL_NO_CONT_MSG,
        unableLoad: LABEL_UNABLE_LOAD,
        insertValidNum: LABEL_INSERT_VALID_NUM,
        error: LABEL_ERROR,
        errorSendOTP: LABEL_ERROR_SEND_OTP,
        insertOTP: LABEL_INSERT_OTP,
        phoneSuccess: LABEL_PHONE_SUCCESS_MSG,
        otpErrorMsg: LABEL_OTP_ERROR_MSG,
        otpVerifyError: LABEL_OTP_VERIFY_ERR,
        otpSmsCodeSent: LABEL_OTP_SMS_CODE_SENT,
        newOtpCodeSent: LABEL_NEW_OTP_CODE_SENT,
        newNumberVerification: LABEL_NEW_NUMBER_VERIFICATION,
        validPEC: LABEL_VALID_PEC,
        success: LABEL_SUCCESS,
        successMsg: LABEL_SUCCESS_MSG,
        saveNotGood: LABEL_SAVE_NOT_GOOD,
        impossibleSaveData: LABEL_IMPOSSIBLE_SAVE_DATA,
        loading: LABEL_LOADING,
        personalData: LABEL_PERSONAL_DATA,
        personalDataDesc: LABEL_PERSONAL_DATA_DESC,
        name: LABEL_NAME,
        lastname: LABEL_LASTNAME,
        phoneNumber: LABEL_PHONE_NUM,
        sendVerificationCode: LABEL_SEND_VERIFICATION_CODE,
        insertVerificationCode: LABEL_INSERT_VERIFICATION_CODE,
        confirm: LABEL_CONFIRM,
        resendSMS: LABEL_RESEND_SMS,
        companyName: LABEL_COMPANY_NAME,
        numberEmployee: LABEL_N_EMPLOYEE,
        pec: LABEL_PEC,
        labNationality: LABEL_NATIONALITY,
        taxCode: LABEL_TAX_CODE,
        companyTaxCode: LABEL_COMPANY_TAX_CODE,
        vatNumber: LABEL_VAT_NUMBER,
        companyNationality: LABEL_COMPANY_NATIONALITY,
        as: LABEL_AS,
        companyRegNum: LABEL_COMPANY_REGISTRATION_NUM,
        rea: LABEL_REA,
        certificateDate: LABEL_CERTIFICATE_DATE,
        legalForm: LABEL_LEGAL_FORM,
        chamber: LABEL_CHAMBER,
        save: LABEL_SAVE,
        invalidInput: LABEL_DATA_VALIDATION_ERROR
    };

    @track firstName = "";
    @track lastName = "";
    @track ragioneSociale = "";
    @track numeroDipendenti = "";
    @track pec = "";
    @track accountType = "";
    @track otpError = "";
    @track phone = "";
    @track phoneMemo = "";
    @track phoneOtp = "";
    @track showPhoneOtpSection = false;
    @track successPhoneMessage = "";
    @track phoneError = "";
    @track pecError = "";
    @track otpPhoneError = "";
    @track phoneOtpSentMsg = "";
    @track phoneValidated = false;
    @track firstNameError = "";
    @track lastNameError = "";
    parametriToSendBE = [];
    @track OTPnumber = "";
    @track isOTPPhoneBTNDisabled = false;
    @track isResend = false; 
    @track isSaveDisabledVerify = false;
    @api isImpresa = false;
    @api showRagioneSociale = false;
    @api personalData;
    @track isLoadingPersonal = true;

    connectedCallback() {
        if (this.personalData && Object.keys(this.personalData).length > 0) {
            this.setPersonalData(this.personalData);
            this.phoneMemo = this.personalData.Phone;
            this.phoneValidated = true;
            this.isOTPPhoneBTNDisabled = true;
            console.log("setPersonalData from personalData: " + this.personalData);
            this.isLoadingPersonal = false;
        } else {
            console.log("Call loadContactData");
            this.loadContactData();
        }
        //loadStyle(this, SHARED_STYLES);
        //this.loadContactData();
    }

    setPersonalData(data) {
        this.firstName = data.FirstName;
        this.lastName = data.LastName;
        this.phone = data.Phone;
        this.pec = data.AQP_PEC__c ?? data.pec;
        this.numeroDipendenti = data.AQP_Numero_Dipendenti__c ?? data.numeroDipendenti;
        this.ragioneSociale = data.AQP_Ragione_Sociale__c ?? data.ragioneSociale;

        this.nationality = data.AQP_Nazionalita__c ?? data.nationality;
        this.codiceFiscale = data.AQP_Codice_Fiscale__c ?? data.codiceFiscale;
        this.codiceFiscaleBusiness = data.AQP_CF_dell_account__c ?? data.codiceFiscaleBusiness;
        this.partitaIVA = data.AQP_Partita_IVA__c ?? data.partitaIVA;
        this.nationalityBusiness = data.AQP_Nazionalita_account__c ?? data.nationalityBusiness;
        this.inQualitaDi = "Rappresentante Legale";
        this.numeroIscrizioneRegistro = data.AQP_Iscr_Registro_Imprese__c ?? data.numeroIscrizioneRegistro;
        this.numeroREA = data.AQP_Numero_REA__c ?? data.numeroREA;
        //this.dataVisura = data.AQP_Data_Visura__c ?? data.dataVisura;
        this.dataVisura = data.AQP_Data_Visura__c ? this.formattaData(data.AQP_Data_Visura__c) : data.dataVisura || "";
        this.formaGiuridica = data.AQP_Forma_Giuridica__c ?? data.formaGiuridica;
        this.cameraCommercio = data.AQP_Camera_Commercio__c ?? data.cameraCommercio;
    }

    async loadContactData() {
        try {
            const result = await getUserContactData();
            if (result) {
                this.setPersonalData(result);
                /*
                this.firstName = result.FirstName || '';
                this.lastName = result.LastName || '';
                this.phone = result.Phone || '';
                this.pec = result.AQP_PEC__c || '';
                this.numeroDipendenti = result.AQP_Numero_Dipendenti__c || '';
                this.ragioneSociale = result.Account?.AQP_Ragione_Sociale__c || '';
                */
                this.phoneMemo = result.Phone || "";
                this.accountType = result.Account?.RecordType?.DeveloperName || "";
                this.isOTPPhoneBTNDisabled = true;
                this.phoneValidated = true;

                if (this.accountType === "AQP_Impresa_WEB" || this.accountType === "AQP_Impresa" || this.accountType === "AQP_PA_WEB" || this.accountType === "AQP_PA") {
                    this.showRagioneSociale = true;
                    if (this.accountType === "AQP_Impresa_WEB" || this.accountType === "AQP_Impresa") this.isImpresa = true;
                }

                if (this.isImpresa || this.showRagioneSociale) {
                    this.dispatchEvent(
                        new CustomEvent("flagsupdated", {
                            detail: {
                                isImpresa: this.isImpresa,
                                showRagioneSociale: this.showRagioneSociale
                            },
                            bubbles: true,
                            composed: true
                        })
                    );
                }

                this.dispatchEvent(new CustomEvent("personalupdated", { detail: result }));
            } else {
                this.showLwrToast("Info", this.labels.noContMsg, "info");
            }
            this.isLoadingPersonal = false;
        } catch (error) {
            console.error("Errore recupero contact:", error);
            const msg = error?.body?.message || error?.message || "Errore sconosciuto";
            this.showLwrToast(this.labels.error, this.labels.unableLoad + msg, "error");
            this.isLoadingPersonal = false;
        }
    }

    get isSaveDisabled() {
        return !this.isSaveDisabledVerify;
    }

    handleFirstNameChange(event) {
        this.firstName = event.target.value;
        this.validateNameField("firstName");
        this.validateFields();
    }

    handleLastNameChange(event) {
        this.lastName = event.target.value;
        this.validateNameField("lastName");
        this.validateFields();
    }

    handleRagioneSocialeChange(event) {
        this.ragioneSociale = event.target.value;
        this.validateFields();
    }

    handleNumeroDipendentiChange(event) {
        this.numeroDipendenti = event.target.value;
        this.validateFields();
    }

    handlePecChange(event) {
        this.pec = event.target.value;
        this.pecError = "";
        this.validateFields();
    }

    handlePhoneChange(event) {
        this.phone = event.target.value;
        this.phoneError = "";
        // Se cambia email nascondo OTP e resetto
        this.showPhoneOtpSection = false;
        this.phoneOtp = "";
        this.otpPhoneError = "";
        this.phoneOtpSentMsg = "";
        this.successPhoneMessage = "";
        //this.phoneValidated = false;
        //this.isOTPPhoneBTNDisabled = false;
        this.phoneValidated = this.phone === this.phoneMemo;
        this.isOTPPhoneBTNDisabled = this.phone === this.phoneMemo;
        this.isResend = false;
        this.validateFields();
    }

    preventSubmit(event) {
        event.preventDefault();
    }

    reSendPhoneOtp() {
        this.isResend = true;
        this.sendPhoneOtp();
    }

    sendPhoneOtp() {
        this.phoneError = "";
        this.otpPhoneError = "";
        this.phoneOtpSentMsg = "";
        this.successPhoneMessage = "";
        this.isLoadingPersonal = true;

        if (!this.validatePhone(this.phone)) {
            this.phoneError = this.labels.insertValidNum;
            this.isLoadingPersonal = false;
            return;
        }

        try {
            // await sendVerificationCode({ email: this.email });
            // Simulazione asincrona finta, da sostituire con chiamata reale
            //await new Promise(res => setTimeout(res, 700));
            this.handleClickOtp("isSMS");
            //this.phoneOtpSentMsg = 'Codice di verifica inviato via SMS!';
            //this.showPhoneOtpSection = true;
        } catch (error) {
            this.isLoadingPersonal = false;
            ((this.phoneError = this), this.labels.errorSendOTP);
        }
    }

    handlePhoneOtpChange(event) {
        this.phoneOtp = event.target.value;
        this.otpError = "";
    }

    async verifyPhoneOtp() {
        this.isLoadingPersonal = true;
        this.otpPhoneError = "";

        if (!this.phoneOtp || this.phoneOtp.length < 5) {
            this.isLoadingPersonal = false;
            this.otpPhoneError = this.labels.insertOTP;
            return;
        }

        try {
            // const result = await verifyEmailOtp({ email: this.email, code: this.emailOtp });
            // Simulazione verifica OTP
            //await new Promise(res => setTimeout(res, 500));
            //const result = true; // simulazione
            const result = await verifyOTP({
                riferimento: this.phone, // Email a cui era stato inviato l'OTP
                otpInserito: this.phoneOtp,
                updateMobile: true // Codice OTP inserito dall'utente
            });

            if (result === true) {
                this.successPhoneMessage = this.labels.phoneSuccess;
                this.showPhoneOtpSection = false;
                this.phoneOtp = "";
                this.phoneOtpSentMsg = "";
                this.phoneValidated = true;
                this.validateFields();
                /*
                const verifyNext = new CustomEvent('nextverify', {
                detail: this.phoneValidated && this.emailValidated
                });
                this.dispatchEvent(verifyNext);
                */
                this.isLoadingPersonal = false;
            } else {
                this.isLoadingPersonal = false;
                this.otpPhoneError = this.labels.otpErrorMsg;
            }
        } catch (error) {
            this.isLoadingPersonal = false;
            this.otpPhoneError = this.labels.otpVerifyError;
        }
    }

    validatePhone(phone) {
        //const phoneRegex = /^\d+$/;
        const phoneRegex = /^(\+39)?\s*\d{3}\s*\d{6,7}$/;
        return phoneRegex.test(phone);
    }

    validateEmail(email) {
        const re = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
        return re.test(email);
    }

    validateName(value) {
        const nameRegex = /^[\p{L}]+(?:[ '\-’][\p{L}]+)*$/u;
        return nameRegex.test((value || "").trim());
    }

    validateNameField(fieldName) {
        const isFirstName = fieldName === "firstName";
        const selector = isFirstName ? 'lightning-input[data-id="firstName"]' : 'lightning-input[data-id="lastName"]';
        const input = this.template.querySelector(selector);
        const value = isFirstName ? this.firstName : this.lastName;
        const isValid = !value || this.validateName(value);
        const errorMessage = isValid ? "" : this.labels.invalidInput;

        if (isFirstName) {
            this.firstNameError = errorMessage;
        } else {
            this.lastNameError = errorMessage;
        }

        if (input) {
            input.setCustomValidity(errorMessage);
            input.reportValidity();
        }

        return isValid;
    }

    validateNameInputs() {
        const isFirstNameValid = this.validateNameField("firstName");
        const isLastNameValid = this.validateNameField("lastName");
        return isFirstNameValid && isLastNameValid;
    }

    validateFields() {
        const inputs = this.template.querySelectorAll("lightning-input, lightning-combobox");
        let isValid = true;

        inputs.forEach((input) => {
            const isRequired = input.required;
            const isDisabled = input.disabled;
            const value = input.value;

            if (isRequired && !isDisabled && (!value || value.trim() === "")) {
                isValid = false;
            }
        });

        if (!this.validateNameInputs()) {
            isValid = false;
        }

        this.allRequiredFieldsValid = isValid;

        console.log("All required fields valid:", this.allRequiredFieldsValid);
        //const canProceed = isValid && this.phoneValidated;
        const canProceed = isValid;
        this.isSaveDisabledVerify = canProceed;
        /*
        const verifyNext = new CustomEvent('nextverify', {
            detail: canProceed
        });
        
        const verifyNext = new CustomEvent('nextverify', {
            detail: this.allRequiredFieldsValid && this.phoneValidated && this.emailValidated
        });
        
        this.dispatchEvent(verifyNext);
        */
    }

    handleClickOtp(tipoInvio) {
        /** Deve generare l'OTP inviare email o sms.
         * Popolo i parametri da inviare che è un vettore di 3 elementi:
         * il primo deve assumere valori come 'isSMS' o 'isEmail'
         * il secondo è l'otp che verrà mandato come email o sms
         * il terzo indica il destinatario. **/

        console.log("Cliccato - ", tipoInvio);

        //this.showSpinner = true;
        //this.OTPnumber = this.generaOTP(); //genero OTP in apex class
        //this.showOtpNumber = true;

        this.parametriToSendBE[0] = tipoInvio; //Serve al flow per determinare il path da seguire
        //this.parametriToSendBE[1] = this.OTPnumber; //questo parametro lo genero direttamente a backend

        //se this.emailUpdated == null => nel flow manda quello di default
        if (tipoInvio === "isSMS" && this.phone) {
            this.parametriToSendBE[1] = this.phone;
            //this.parametriToSendBE[2] = this.phone;
            console.log("Phone - numero: ", this.phone);
        }
        /*else {
            //var defMob =  this.template.querySelector('lightning-input-field[data-id="MobilePhoneField"]').value;        //TODO CAMBIARE
            //this.parametriToSendBE[2] = defMob;
            this.parametriToSendBE[2] = this.mobileDB;
        }
        */

        //console.log('NumberCheck=> [0]: ', this.parametriToSendBE[0], ' [1]: ', this.parametriToSendBE[1], ' [2]:  ', this.parametriToSendBE[2]  );

        executeSendOTP({ inputsFromFE: this.parametriToSendBE })
            .then((res) => {
                if (res === "true") {
                    console.log("OTP Inviato con successo");
                    if (tipoInvio === "isSMS") {
                        this.phoneOtpSentMsg = this.labels.otpSmsCodeSent; /*"Codice di verifica inviato via SMS!"*/
                        this.showPhoneOtpSection = true;
                        this.isOTPPhoneBTNDisabled = true;
                    }
                    if (this.isResend) {
                        this.showLwrToast("Success", this.labels.newOtpCodeSent, "success");
                    }
                } else {
                    console.log("Invio OTP non riuscito");
                    const msg = this.labels.errorSendOTP;
                    this.showLwrToast(this.labels.error, msg, "error");
                }
                this.isLoadingPersonal = false;
                this.isResend = false;
            })
            .catch((err) => {
                //this.phoneOtpSentMsg = '';
                console.error("Errore invio OTP:", err);
                const msg = err?.body?.message || this.labels.errorSendOTP;
                this.showLwrToast(this.labels.error, msg, "error");
                this.isLoadingPersonal = false;
                this.isResend = false;
            });
    }

    /*
    handleSave() {
        // Implementare logica di salvataggio e validazioni.
        console.log('Salva dati:', {
            nome: this.firstName,
            cognome: this.lastName,
            mobile: this.mobile,
            ragioneSociale: this.ragioneSociale,
            numeroDipendenti: this.numeroDipendenti,
            pec: this.pec
        });
    }
    */

    async handleSave() {
        try {
            const phoneChanged = this.phone !== this.phoneMemo;
            this.isLoadingPersonal = true;

            if (!this.validateNameInputs()) {
                this.isLoadingPersonal = false;
                this.validateFields();
                return;
            }

            if (phoneChanged && !this.phoneValidated) {
                this.showLwrToast(this.labels.error, this.labels.newNumberVerification, "error");
                this.isLoadingPersonal = false;
                return;
            }

            if (this.accountType === "AQP_Impresa_WEB" && this.pec && !this.validateEmail(this.pec)) {
                this.pecError = this.labels.validPEC;
                this.isLoadingPersonal = false;
                return;
            }

            // Normalizzazione campi prima del salvataggio
            /*
            const capitalizeFirst = (str) => {
                if (!str) return '';
                return str.charAt(0).toUpperCase() + str.slice(1).toLowerCase();
            };
            */

            const capitalizeWords = (str) => {
                if (!str) return "";
                return str
                    .toLowerCase()
                    .split(" ")
                    .filter((word) => word.length)
                    .map((word) =>
                        // per ogni parola, gestisce anche '-' e "'"
                        word
                            .split(/([-'])/) // tiene i separatori
                            .map((part) => (part.match(/^[-']$/) ? part : part.charAt(0).toUpperCase() + part.slice(1)))
                            .join("")
                    )
                    .join(" ");
            };

            this.firstName = capitalizeWords(this.firstName.trim());
            this.lastName = capitalizeWords(this.lastName.trim());

            if (this.pec) {
                this.pec = this.pec.trim().toLowerCase();
            }

            // Data Richiesta: 20260403 - 20260403_Dettaglio_ISSUE_03042026.md - Item 41
            const payload = {
                FirstName: this.firstName,
                LastName: this.lastName,
                Phone: phoneChanged ? this.phone : null,
                pec: this.pec,
                numeroDipendenti: this.numeroDipendenti
            };

            const updatedContact = await updateUserContactData({ data: payload });

            if (updatedContact) {
                this.firstName = updatedContact.FirstName || "";
                this.lastName = updatedContact.LastName || "";
                this.phone = updatedContact.Phone || "";
                this.phoneMemo = updatedContact.Phone || "";
                this.ragioneSociale = updatedContact.Account?.AQP_Ragione_Sociale__c || "";
                this.pec = updatedContact.AQP_PEC__c || "";
                this.numeroDipendenti = updatedContact.AQP_Numero_Dipendenti__c || "";

                this.nationality = updatedContact.AQP_Nazionalita__c || "";
                this.codiceFiscale = updatedContact.AQP_Codice_Fiscale__c || "";
                this.codiceFiscaleBusiness = updatedContact.AQP_CF_dell_account__c || "";
                this.nationalityBusiness = updatedContact.AQP_Nazionalita_account__c || "";
                this.numeroIscrizioneRegistro = updatedContact.AQP_Iscr_Registro_Imprese__c || "";
                this.numeroREA = updatedContact.AQP_Numero_REA__c || "";
                this.cameraCommercio = updatedContact.AQP_Camera_Commercio__c || "";
                this.partitaIVA = updatedContact.AQP_Partita_IVA__c || "";
                //this.dataVisura = updatedContact.AQP_Data_Visura__c || '';
                this.dataVisura = updatedContact.AQP_Data_Visura__c ? this.formattaData(updatedContact.AQP_Data_Visura__c) : "";
                this.formaGiuridica = updatedContact.AQP_Forma_Giuridica__c || "";

                this.phoneValidated = true;
                this.dispatchEvent(new CustomEvent("personalupdated", { detail: updatedContact }));

                this.showLwrToast(this.labels.success, this.labels.successMsg /*"Dati aggiornati correttamente!"*/, "success");
            } else {
                this.showLwrToast(this.labels.error, this.labels.saveNotGood, "error");
            }
            this.isLoadingPersonal = false;
        } catch (error) {
            console.error("Errore in handleSave:", error);
            const msg = error?.body?.message || error?.message || "Errore sconosciuto";
            this.isLoadingPersonal = false;
            this.showLwrToast(this.labels.error, this.labels.impossibleSaveData + msg, "error");
        }
    }

    formattaData(dataStringa) {
        const data = new Date(dataStringa);

        const giorno = String(data.getDate()).padStart(2, "0");
        const mese = String(data.getMonth() + 1).padStart(2, "0"); // i mesi partono da 0
        const anno = data.getFullYear();

        return `${giorno}-${mese}-${anno}`;
    }

    showLwrToast() {
        showCentralizedToast(this, ...arguments);
        return;
    }
}