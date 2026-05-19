import { LightningElement, track, api } from "lwc";
//import REGISTRATION_REQ_LABEL from '@salesforce/label/c.AQP_PC_RegistrationReq';
import VERIFY_CONTACTS_LABEL from '@salesforce/label/c.AQP_PC_VerifyContacts';
import EMAIL_LABEL from '@salesforce/label/c.AQP_PC_Email';
import EMAIL_CONFIRM_LABEL from '@salesforce/label/c.AQP_PC_EmailConfirm';
import MOBILE_PHONE_LABEL from '@salesforce/label/c.AQP_PC_MobilePhone';
import EMAIL_VERIFY_LABEL from '@salesforce/label/c.AQP_PC_EmailVerify';
import PHONE_VERIFY_LABEL from '@salesforce/label/c.AQP_PC_PhoneVerify';
import EMAIL_CONF_HELP_LABEL from '@salesforce/label/c.AQP_PC_EmailConfirmHelp';
import LABEL_LOADING from "@salesforce/label/c.AQP_PC_Loading";
import LABEL_OTP_INPUT from "@salesforce/label/c.AQP_PC_Label_Otp_Input";
import LABEL_CONFIRM from "@salesforce/label/c.AQP_PC_Button_Confirm";
import LABEL_RESEND_SMS from "@salesforce/label/c.AQP_PC_Button_Resend_Sms";
import LABEL_RESEND_EMAIL from "@salesforce/label/c.AQP_PC_Button_Resend_Email";
import LABEL_PHONE_VALIDATION from "@salesforce/label/c.AQP_PC_Validation_Inserire_Numero_Telefono_Valido";
import LABEL_EMAIL_VALIDATION from "@salesforce/label/c.AQP_PC_Validation_Inserire_Indirizzo_Email_Valido";
import LABEL_EMAIL_MISMATCH from "@salesforce/label/c.AQP_PC_Validation_Email_Not_Match";
import LABEL_OTP_INVALID from "@salesforce/label/c.AQP_PC_OTP_Invalid_Error";
import LABEL_OTP_VERIFY_ERROR from "@salesforce/label/c.AQP_PC_OTP_Verify_Error";
import LABEL_OTP_PHONE_SUCCESS from "@salesforce/label/c.AQP_PC_OTP_Verified_Success";
import LABEL_OTP_EMAIL_SUCCESS from "@salesforce/label/c.AQP_PC_OTP_Email_Verified_Success";
import LABEL_OTP_SENT_SMS_SUCCESS from "@salesforce/label/c.AQP_PC_OTP_Sent_SMS_Success";
import LABEL_OTP_SENT_EMAIL_SUCCESS from "@salesforce/label/c.AQP_PC_OTP_Sent_Email_Success";
import LABEL_OTP_RESEND_SUCCESS from "@salesforce/label/c.AQP_PC_ANewOTPCodeHasBeenSent";
import LABEL_OTP_SEND_FAILED from "@salesforce/label/c.AQP_PC_OTP_Send_Failed";
import LABEL_OTP_SEND_UNEXPECTED_ERROR from "@salesforce/label/c.AQP_PC_OTP_Send_Unexpected_Error";
import LABEL_OTP_EMAIL_ALREADY_REGISTERED from "@salesforce/label/c.AQP_PC_OTP_Email_Already_Registered";
import LABEL_OTP_EMAIL_CHECK_ERROR from "@salesforce/label/c.AQP_PC_OTP_Email_Check_Error";
import LABEL_OTP_SEND_CODE_ERROR from "@salesforce/label/c.AQP_PC_OTP_Send_Code_Error";
import LABEL_OTP_REQUIRED_SMS from "@salesforce/label/c.AQP_PC_Validation_Inserire_OTP";
import LABEL_OTP_REQUIRED_EMAIL from "@salesforce/label/c.AQP_PC_Validation_Inserire_OTP_Email";
import LABEL_TOAST_SUCCESS from "@salesforce/label/c.AQP_PC_Toast_Title_Success";
import LABEL_TOAST_ERROR from "@salesforce/label/c.AQP_PC_Toast_Title_Error";
//import executeFlow from "@salesforce/apex/AQP_RegistrationWizardController.executeFlow";
import executeSendOTP from "@salesforce/apex/AQP_OTP_UtilityMethods.executeSendOTP";
import verifyOTP from "@salesforce/apex/AQP_OTP_UtilityMethods.verifyOTP";
import checkExistingEmail from '@salesforce/apex/AQP_RegistrationWizardController.checkExistingEmail';
import { showLwrToast as showCentralizedToast } from "c/aQP_lwrToastService";


export default class AQP_PC_ContactsVerify extends LightningElement {
    @track email = '';
    @track emailConfirm = '';
    @track emailOtp = '';
    @track showEmailOtpSection = false;
    @track successMessage = ''
    @track emailError = '';
    @track otpError = '';
    @track emailOtpSentMsg = '';
    //@track emailOtpSending = false;
    @track phone = '';
    @track phoneOtp = '';
    @track showPhoneOtpSection = false;
    @track successPhoneMessage = ''
    @track phoneError = '';
    @track otpPhoneError = '';
    @track phoneOtpSentMsg = '';
    @track phoneOtpSending = false;
    @track phoneValidated = false;
    @track emailValidated = false;
    @api contactsData;
    parametriToSendBE = [];
    @track OTPnumber = "";
    @track isOTPPhoneBTNDisabled = false;
    @track isOTPEmailBTNDisabled = false;
    @track isResend = false;


    labels = {
        loading: LABEL_LOADING,
        verifyContacts: VERIFY_CONTACTS_LABEL,
        email: EMAIL_LABEL,
        emailConfirm: EMAIL_CONFIRM_LABEL,
        mobilePhone: MOBILE_PHONE_LABEL,
        emailVerify: EMAIL_VERIFY_LABEL,
        phoneVerify: PHONE_VERIFY_LABEL,
        emailConfirmHelp: EMAIL_CONF_HELP_LABEL,
        otpInput: LABEL_OTP_INPUT,
        confirm: LABEL_CONFIRM,
        resendSms: LABEL_RESEND_SMS,
        resendEmail: LABEL_RESEND_EMAIL,
        phoneValidation: LABEL_PHONE_VALIDATION,
        emailValidation: LABEL_EMAIL_VALIDATION,
        emailMismatch: LABEL_EMAIL_MISMATCH,
        otpInvalid: LABEL_OTP_INVALID,
        otpVerifyError: LABEL_OTP_VERIFY_ERROR,
        otpPhoneSuccess: LABEL_OTP_PHONE_SUCCESS,
        otpEmailSuccess: LABEL_OTP_EMAIL_SUCCESS,
        otpSentSmsSuccess: LABEL_OTP_SENT_SMS_SUCCESS,
        otpSentEmailSuccess: LABEL_OTP_SENT_EMAIL_SUCCESS,
        otpResendSuccess: LABEL_OTP_RESEND_SUCCESS,
        otpSendFailed: LABEL_OTP_SEND_FAILED,
        otpSendUnexpectedError: LABEL_OTP_SEND_UNEXPECTED_ERROR,
        emailAlreadyRegistered: LABEL_OTP_EMAIL_ALREADY_REGISTERED,
        emailCheckError: LABEL_OTP_EMAIL_CHECK_ERROR,
        sendCodeError: LABEL_OTP_SEND_CODE_ERROR,
        otpRequiredSms: LABEL_OTP_REQUIRED_SMS,
        otpRequiredEmail: LABEL_OTP_REQUIRED_EMAIL,
        toastSuccess: LABEL_TOAST_SUCCESS,
        toastError: LABEL_TOAST_ERROR
    };

    verifyContactsLabel = this.labels.verifyContacts;
    emailLabel = this.labels.email;
    emailConfirmLabel = this.labels.emailConfirm;
    mobilePhoneLabel = this.labels.mobilePhone;
    emailVerifyLabel = this.labels.emailVerify;
    phoneVerifyLabel = this.labels.phoneVerify;
    emailConfHelpLabel = this.labels.emailConfirmHelp;

    /*
    get isValidationComplete() {
        return this.phoneValidated && this.emailValidated;
    }
    */

    preventSubmit(event) {
        event.preventDefault();
    }

    handlePhoneChange(event) {
        this.phone = event.target.value;
        this.phoneError = '';
        // Se cambia email nascondo OTP e resetto
        this.showPhoneOtpSection = false;
        this.phoneOtp = '';
        this.otpPhoneError = '';
        this.phoneOtpSentMsg = '';
        this.successPhoneMessage = '';
        this.phoneValidated = false;
        this.isOTPPhoneBTNDisabled = false;
        this.isResend = false;
        this.validateFields();
    }

    reSendPhoneOtp() {
        this.isResend = true;
        this.sendPhoneOtp();
    }

    async sendPhoneOtp() {
        this.phoneOtpSending = true;
        this.phoneError = '';
        this.otpPhoneError = '';
        this.phoneOtpSentMsg = '';
        this.successPhoneMessage = '';

        if (!this.validatePhone(this.phone)) {
            this.phoneOtpSending = false;
            this.phoneError = this.labels.phoneValidation;
            return;
        }
        
        try {
            // await sendVerificationCode({ email: this.email });
            // Simulazione asincrona finta, da sostituire con chiamata reale
            //await new Promise(res => setTimeout(res, 700));
            this.handleClickOtp("isSMS");
            //this.phoneOtpSentMsg = this.labels.otpSentSmsSuccess;
            //this.showPhoneOtpSection = true;
        } catch (error) {
            this.phoneOtpSending = false;
            this.phoneError = this.labels.sendCodeError;
        }
    }

    handlePhoneOtpChange(event) {
        this.phoneOtp = event.target.value;
        this.otpError = '';
    }

    async verifyPhoneOtp() {
        this.otpPhoneError = '';
        this.phoneOtpSending = true;
        if (!this.phoneOtp || this.phoneOtp.length < 5) {
            this.phoneOtpSending = false;
            this.otpPhoneError = this.labels.otpRequiredSms;
            return;
        }

        try {
            // const result = await verifyEmailOtp({ email: this.email, code: this.emailOtp });
            // Simulazione verifica OTP
            //await new Promise(res => setTimeout(res, 500));
            //const result = true; // simulazione
            const result = await verifyOTP({
                riferimento: this.phone,       // Email a cui era stato inviato l'OTP
                otpInserito: this.phoneOtp     // Codice OTP inserito dall'utente
            });

            if (result === true) {
                this.successPhoneMessage = this.labels.otpPhoneSuccess;
                this.showPhoneOtpSection = false;
                this.phoneOtp = '';
                this.phoneOtpSentMsg = '';
                this.phoneValidated = true;
                this.validateFields();
                /*
                const verifyNext = new CustomEvent('nextverify', {
                detail: this.phoneValidated && this.emailValidated
                });
                this.dispatchEvent(verifyNext);
                */
                this.phoneOtpSending = false;
            } else {
                this.phoneOtpSending = false;
                this.otpPhoneError = this.labels.otpInvalid;
            }
        } catch (error) {
            this.phoneOtpSending = false;
            this.otpPhoneError = this.labels.otpVerifyError;
        }
    }

    handleEmailChange(event) {
        this.email = event.target.value;
        this.emailError = '';
        // Se cambia email nascondo OTP e resetto
        this.showEmailOtpSection = false;
        this.emailOtp = '';
        this.otpError = '';
        this.emailOtpSentMsg = '';
        this.successMessage = '';
        this.emailValidated = false;
        this.isOTPEmailBTNDisabled = false;
        this.isResend = false;
        this.validateFields();
    }

    handleConfirmEmailChange(event) {
        this.emailConfirm = event.target.value;
        this.emailError = '';
        // Se cambia email nascondo OTP e resetto
        this.showEmailOtpSection = false;
        this.emailOtp = '';
        this.otpError = '';
        this.emailOtpSentMsg = '';
        this.successMessage = '';
        this.emailValidated = false;
        this.isOTPEmailBTNDisabled = false;
        this.isResend = false;
        this.validateFields();
    }

    reSendEmailOtp() {
        this.isResend = true;
        this.sendEmailOtp();
    }

    async sendEmailOtp() {
        this.phoneOtpSending = true;
        this.emailError = '';
        this.otpError = '';
        this.emailOtpSentMsg = '';
        this.successMessage = '';
        //const password = passwordInput.value;
        //const confirm = passwordConfirmInput.value;

        if (!this.validateEmail(this.email)) {
            this.phoneOtpSending = false;
            this.emailError = this.labels.emailValidation;
            return;
        }

        if (this.email !== this.emailConfirm) {
            this.phoneOtpSending = false;
            this.emailError = this.labels.emailMismatch;
            return;
        }

        try {
            const exists = await checkExistingEmail({ email: this.email });
            if (exists) {
                this.phoneOtpSending = false;
                this.emailError = this.labels.emailAlreadyRegistered;
                //this.showLwrToast('Error', 'L\'indirizzo email inserito ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¨ giÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â  registrato. Inserisci un\'email diversa.', 'error');
                return;
            }
        } catch (err) {
            this.phoneOtpSending = false;
            console.error('Errore durante il controllo email:', err);
            this.emailError = this.labels.emailCheckError;
            //this.showLwrToast('Error', 'Errore durante il controllo dell\'indirizzo email', 'error');
            return;
        }

        //this.emailOtpSending = true;
        try {
            // await sendVerificationCode({ email: this.email });
            // Simulazione asincrona finta, da sostituire con chiamata reale
            //await new Promise(res => setTimeout(res, 700));
            this.handleClickOtp("isEmail");
            //this.emailOtpSentMsg = this.labels.otpSentEmailSuccess;
            //this.showEmailOtpSection = true;
        } catch (error) {
            this.phoneOtpSending = false;
            this.emailError = this.labels.sendCodeError;
        }
        //this.emailOtpSending = false;
    }

    handleEmailOtpChange(event) {
        this.emailOtp = event.target.value;
        this.otpError = '';
    }

    async verifyEmailOtp() {
        this.phoneOtpSending = true;
        this.otpError = '';

        if (!this.emailOtp || this.emailOtp.length < 5) {
            this.phoneOtpSending = false;
            this.otpError = this.labels.otpRequiredEmail;
            return;
        }

        try {
            // const result = await verifyEmailOtp({ email: this.email, code: this.emailOtp });
            // Simulazione verifica OTP
            //await new Promise(res => setTimeout(res, 500));
            //const result = true; // simulazione
            const result = await verifyOTP({
                riferimento: this.email,       // Email a cui era stato inviato l'OTP
                otpInserito: this.emailOtp     // Codice OTP inserito dall'utente
            });

            if (result === true) {
                this.successMessage = this.labels.otpEmailSuccess;
                this.showEmailOtpSection = false;
                this.emailOtp = '';
                this.emailOtpSentMsg = '';
                this.emailValidated = true;
                this.validateFields();
                /*
                const verifyNext = new CustomEvent('nextverify', {
                detail: this.phoneValidated && this.emailValidated
                });
                this.dispatchEvent(verifyNext);
                */
                this.phoneOtpSending = false;
            } else {
                this.phoneOtpSending = false;
                this.otpError = this.labels.otpInvalid;
            }
        } catch (error) {
            this.phoneOtpSending = false;
            this.otpError = this.labels.otpVerifyError;
        }
    }
    
    validateEmail(email) {
        const re = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
        return re.test(email);
    }

    validatePhone(phone) {
        //const phoneRegex = /^\d+$/;
        const phoneRegex = /^(\+39)?\s*\d{3}\s*\d{6,7}$/;
        return phoneRegex.test(phone);
    }

    renderedCallback() {
        // Evito che venga settato piÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¹ volte lo stesso observer
        
        if (!this._initialized) {
            this.addValidationListeners();
            this._initialized = true;
        }
        
        if (this.contactsData && !this._dataPopulated) {
            this.populateFields(this.contactsData);

            // Ripristino stato validazione
            if (this.contactsData.emailValidated) {
                this.emailValidated = true;
                this.isOTPEmailBTNDisabled = true;
            }
            if (this.contactsData.phoneValidated) {
                this.phoneValidated = true;
                this.isOTPPhoneBTNDisabled = true;
            }

            // Forza una validazione iniziale
            this.validateFields();
            this._dataPopulated = true;
        }
    }

    populateFields(data) {
        const inputs = this.template.querySelectorAll('lightning-input, lightning-combobox');

        inputs.forEach(input => {
            console.log('--> campo:', input.label, 'data-id=', input.dataset.id, 'value=', input.value);
            const field = input.dataset.id;
            if (field && data[field] !== undefined) {
                input.value = data[field];

                // Aggiorna variabili interne
                if (field === 'email') {
                    this.email = data[field];
                }
                if (field === 'phone') {
                    this.phone = data[field];
                }
                if (field === 'emailConfirm') {
                    this.emailConfirm = data[field];
                }
            }
        });
        console.log('data.email in populateFields:', data.email);
        console.log('data.phone in populateFields:', data.phone);
    }
    
    addValidationListeners() {
        const inputs = this.template.querySelectorAll('lightning-input, lightning-combobox');
        inputs.forEach(input => {
            input.addEventListener('change', this.validateFields.bind(this));
            input.addEventListener('blur', this.validateFields.bind(this));
            input.addEventListener('keyup', this.validateFields.bind(this));
        });
    }
    

    @api
    getEmailPhoneData() {
        const data = {};
        const inputs = this.template.querySelectorAll('lightning-input, lightning-combobox');
        /*
        let email = this.template.querySelector('lightning-input[data-id=email]').value;
        let phone = this.template.querySelector('lightning-input[data-id=phone]').value;
        data.email = email;
        data.phone = phone;
        */
        inputs.forEach(input => {
            console.log('--> campo:', input.label, 'data-id=', input.dataset.id, 'value=', input.value);
            const field = input.dataset.id;
            const value = input.value;

            if (field && !input.disabled) {
                data[field] = value;
            }
        });

        // Salva anche lo stato di validazione
        data.emailValidated = this.emailValidated;
        data.phoneValidated = this.phoneValidated;
        
        return data;
    }

     validateFields() {
        const inputs = this.template.querySelectorAll('lightning-input, lightning-combobox');
        let isValid = true;

        inputs.forEach(input => {
            const isRequired = input.required;
            const isDisabled = input.disabled;
            const value = input.value;

            if (isRequired && !isDisabled && (!value || value.trim() === '')) {
                isValid = false;
            }
        });
        
        this.allRequiredFieldsValid = isValid;

        console.log('All required fields valid:', this.allRequiredFieldsValid);
        const canProceed = isValid && this.phoneValidated && this.emailValidated;

        const verifyNext = new CustomEvent('nextverify', {
            detail: canProceed
        });
        /*
        const verifyNext = new CustomEvent('nextverify', {
            detail: this.allRequiredFieldsValid && this.phoneValidated && this.emailValidated
        });
        */
        this.dispatchEvent(verifyNext);
        
    }

    handleClickOtp(tipoInvio) {
        /** Deve generare l'OTP inviare email o sms.
         * Popolo i parametri da inviare che ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¨ un vettore di 3 elementi:
         * il primo deve assumere valori come 'isSMS' o 'isEmail'
         * il secondo ÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¨ l'otp che verrÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â  mandato come email o sms
         * il terzo indica il destinatario. **/

        console.log("Cliccato - ", tipoInvio);

        //this.showSpinner = true;
        //this.OTPnumber = this.generaOTP(); //genero OTP in apex class
        //this.showOtpNumber = true;

        this.parametriToSendBE[0] = tipoInvio; //Serve al flow per determinare il path da seguire
        //this.parametriToSendBE[1] = this.OTPnumber; //questo parametro lo genero direttamente a backend

        //se this.emailUpdated == null => nel flow manda quello di default
        if (tipoInvio === 'isSMS' && this.phone) {
            this.parametriToSendBE[1] = this.phone;
            //this.parametriToSendBE[2] = this.phone;
            console.log("Phone - numero: ", this.phone);
        } else if (tipoInvio === 'isEmail' && this.email) {
            this.parametriToSendBE[1] = this.email;
            //this.parametriToSendBE[2] = this.email;
            console.log("Email: ", this.email);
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
                    if (tipoInvio === 'isSMS') {
                        this.phoneOtpSentMsg = this.labels.otpSentSmsSuccess;
                        this.showPhoneOtpSection = true;
                        this.isOTPPhoneBTNDisabled = true;
                    } else if (tipoInvio === 'isEmail') {
                        this.emailOtpSentMsg = this.labels.otpSentEmailSuccess;
                        this.showEmailOtpSection = true;
                        this.isOTPEmailBTNDisabled = true;
                    }
                    if (this.isResend) {
                        this.showLwrToast(this.labels.toastSuccess, this.labels.otpResendSuccess, "success");
                    }
                } else {
                    console.log("Invio OTP non riuscito");
                    const msg = this.labels.otpSendFailed;
                    this.showLwrToast(this.labels.toastError, msg, "error");
                }
                this.phoneOtpSending = false;
                this.isResend = false;
            })
            .catch((err) => {
                /*
                if (tipoInvio === 'isSMS') {
                    this.phoneOtpSentMsg = '';
                } else if (tipoInvio === 'isEmail') {
                    this.emailOtpSentMsg = '';
                }
                */
                console.error("Errore invio OTP:", err);
                const msg = err?.body?.message || this.labels.otpSendUnexpectedError;
                this.showLwrToast(this.labels.toastError, msg, "error");
                this.phoneOtpSending = false;
                this.isResend = false;
            });
    }
    showLwrToast() {
        showCentralizedToast(this, ...arguments);
        return;
    }

    /*
    generaOTP() {
        let number = "";
        for (let i = 0; i < 6; i++) {
            number = number + Math.floor(Math.random() * 9);
        }
        return number;
    }
    */

    /*
    handleSave() {
        // Qui implementa la logica di salvataggio: invio info email + consensi al server
        console.log('Salva Email e Consensi:', {
            email: this.email,
            marketingConsent: this.marketingConsent,
            thirdPartyConsent: this.thirdPartyConsent
        });

        // Eventuale reset di messaggi o conferme
        this.successMessage = 'Dati salvati con successo!';
    }
    */
}