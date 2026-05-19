import { LightningElement, track, api } from "lwc";
import EMAIL_LABEL from "@salesforce/label/c.AQP_PC_Email";
import LABEL_AQP_PC_LOADING from "@salesforce/label/c.AQP_PC_Loading";
import LABEL_AQP_PC_BUTTON_SEND_OTP from "@salesforce/label/c.AQP_PC_Button_Send_Otp";
import LABEL_AQP_PC_BUTTON_CONFIRM from "@salesforce/label/c.AQP_PC_Button_Confirm";
import LABEL_AQP_PC_BUTTON_RESEND_EMAIL from "@salesforce/label/c.AQP_PC_Button_Resend_Email";
import LABEL_AQP_PC_BUTTON_RESEND_SMS from "@salesforce/label/c.AQP_PC_Button_Resend_Sms";
import LABEL_AQP_PC_VALIDATION_EMAIL from "@salesforce/label/c.AQP_PC_Validation_Inserire_Indirizzo_Email_Valido";
import LABEL_AQP_PC_OTP_SEND_CODE_ERROR from "@salesforce/label/c.AQP_PC_OTP_Send_Code_Error";
import LABEL_AQP_PC_VALIDATION_OTP_SMS from "@salesforce/label/c.AQP_PC_Validation_Inserire_OTP";
import LABEL_AQP_PC_OTP_VERIFIED_SUCCESS from "@salesforce/label/c.AQP_PC_OTP_Verified_Success";
import LABEL_AQP_PC_OTP_INVALID_ERROR from "@salesforce/label/c.AQP_PC_OTP_Invalid_Error";
import LABEL_AQP_PC_OTP_VERIFY_ERROR from "@salesforce/label/c.AQP_PC_OTP_Verify_Error";
import LABEL_AQP_PC_VALIDATION_OTP_EMAIL from "@salesforce/label/c.AQP_PC_Validation_Inserire_OTP_Email";
import LABEL_AQP_PC_OTP_EMAIL_VERIFIED_SUCCESS from "@salesforce/label/c.AQP_PC_OTP_Email_Verified_Success";
import LABEL_AQP_PC_OTP_SENT_EMAIL_SUCCESS from "@salesforce/label/c.AQP_PC_OTP_Sent_Email_Success";
import LABEL_AQP_PC_A_NEW_OTP_CODE_HAS_BEEN_SENT from "@salesforce/label/c.AQP_PC_ANewOTPCodeHasBeenSent";
import LABEL_AQP_PC_OTP_SEND_UNEXPECTED_ERROR from "@salesforce/label/c.AQP_PC_OTP_Send_Unexpected_Error";
import LABEL_AQP_PC_PASSWORD_RECOVERY_INTRO from "@salesforce/label/c.AQP_PC_PasswordRecovery_Intro";
import LABEL_AQP_PC_PASSWORD_RECOVERY_PHONE_OTP_NOTICE from "@salesforce/label/c.AQP_PC_PasswordRecovery_Phone_Otp_Notice";
import LABEL_AQP_PC_PASSWORD_RECOVERY_OTP_INPUT_EMAIL from "@salesforce/label/c.AQP_PC_PasswordRecovery_Otp_Input_Email";
import LABEL_AQP_PC_PASSWORD_RECOVERY_OTP_INPUT_SMS from "@salesforce/label/c.AQP_PC_PasswordRecovery_Otp_Input_Sms";
import LABEL_AQP_PC_PASSWORD_RECOVERY_PHONE_VERIFIED_PROCEED from "@salesforce/label/c.AQP_PC_PasswordRecovery_Phone_Verified_Proceed";
import LABEL_AQP_PC_PASSWORD_RECOVERY_EMAIL_NOT_ASSOCIATED from "@salesforce/label/c.AQP_PC_PasswordRecovery_Email_Not_Associated";
import LABEL_AQP_PC_OTP_SENT_SMS_PREFIX from "@salesforce/label/c.AQP_PC_OTP_Sent_Sms_Prefix";
import LABEL_AQP_PC_TOAST_TITLE_SUCCESS from "@salesforce/label/c.AQP_PC_Toast_Title_Success";
import LABEL_AQP_PC_TOAST_TITLE_ERROR from "@salesforce/label/c.AQP_PC_Toast_Title_Error";
import executeSendOTP from "@salesforce/apex/AQP_OTP_UtilityMethods.executeSendOTP";
import verifyOTP from "@salesforce/apex/AQP_OTP_UtilityMethods.verifyOTP";
import getPhoneByEmail from "@salesforce/apex/AQP_CredentialRecoveryController.getPhoneByEmail";
import { showLwrToast as showCentralizedToast } from "c/aQP_lwrToastService";

export default class AQP_PC_PasswordRecovery extends LightningElement {
    @track email = "";
    @track emailOtp = "";
    @track showEmailOtpSection = false;
    @track successMessage = "";
    @track emailError = "";
    @track otpError = "";
    @track emailOtpSentMsg = "";
    @track phone = "";
    @track maskedPhone = "";
    @track phoneOtp = "";
    @track showPhoneOtpSection = false;
    @track successPhoneMessage = "";
    @track phoneError = "";
    @track otpPhoneError = "";
    @track phoneOtpSentMsg = "";
    @track phoneOtpSending = false;
    @track phoneValidated = false;
    @track emailValidated = false;
    @api contactsData;
    parametriToSendBE = [];
    @track OTPnumber = "";
    @track isOTPEmailBTNDisabled = false;
    @track isResend = false;

    get disabledEmailInput() {
        return this.isOTPEmailBTNDisabled;
    }

    emailLabel = EMAIL_LABEL;
    labels = {
        loading: LABEL_AQP_PC_LOADING,
        sendOtpButton: LABEL_AQP_PC_BUTTON_SEND_OTP,
        confirmButton: LABEL_AQP_PC_BUTTON_CONFIRM,
        resendEmailButton: LABEL_AQP_PC_BUTTON_RESEND_EMAIL,
        resendSmsButton: LABEL_AQP_PC_BUTTON_RESEND_SMS,
        validationEmail: LABEL_AQP_PC_VALIDATION_EMAIL,
        otpSendCodeError: LABEL_AQP_PC_OTP_SEND_CODE_ERROR,
        validationOtpSms: LABEL_AQP_PC_VALIDATION_OTP_SMS,
        otpVerifiedSuccess: LABEL_AQP_PC_OTP_VERIFIED_SUCCESS,
        otpInvalidError: LABEL_AQP_PC_OTP_INVALID_ERROR,
        otpVerifyError: LABEL_AQP_PC_OTP_VERIFY_ERROR,
        validationOtpEmail: LABEL_AQP_PC_VALIDATION_OTP_EMAIL,
        otpEmailVerifiedSuccess: LABEL_AQP_PC_OTP_EMAIL_VERIFIED_SUCCESS,
        otpSentEmailSuccess: LABEL_AQP_PC_OTP_SENT_EMAIL_SUCCESS,
        otpResentSuccess: LABEL_AQP_PC_A_NEW_OTP_CODE_HAS_BEEN_SENT,
        otpSendUnexpectedError: LABEL_AQP_PC_OTP_SEND_UNEXPECTED_ERROR,
        intro: LABEL_AQP_PC_PASSWORD_RECOVERY_INTRO,
        phoneOtpNotice: LABEL_AQP_PC_PASSWORD_RECOVERY_PHONE_OTP_NOTICE,
        otpInputEmail: LABEL_AQP_PC_PASSWORD_RECOVERY_OTP_INPUT_EMAIL,
        otpInputSms: LABEL_AQP_PC_PASSWORD_RECOVERY_OTP_INPUT_SMS,
        phoneVerifiedProceed: LABEL_AQP_PC_PASSWORD_RECOVERY_PHONE_VERIFIED_PROCEED,
        emailNotAssociated: LABEL_AQP_PC_PASSWORD_RECOVERY_EMAIL_NOT_ASSOCIATED,
        otpSentSmsPrefix: LABEL_AQP_PC_OTP_SENT_SMS_PREFIX,
        toastTitleSuccess: LABEL_AQP_PC_TOAST_TITLE_SUCCESS,
        toastTitleError: LABEL_AQP_PC_TOAST_TITLE_ERROR
    };

    preventSubmit(event) {
        event.preventDefault();
    }

    reSendPhoneOtp() {
        this.scrollTopOfThePage();
        this.isResend = true;
        this.sendPhoneOtp();
    }

    async sendPhoneOtp() {
        this.scrollTopOfThePage();
        this.phoneOtpSending = true;
        this.phoneError = "";
        this.otpPhoneError = "";

        try {
            this.handleClickOtp("isSMS");
        } catch (error) {
            this.phoneError = this.labels.otpSendCodeError;
        }
    }

    handlePhoneOtpChange(event) {
        this.phoneOtp = event.target.value;
        this.otpError = "";
    }

    async verifyPhoneOtp() {
        this.scrollTopOfThePage();
        this.otpPhoneError = "";
        this.phoneOtpSending = true;
        if (!this.phoneOtp || this.phoneOtp.length < 5) {
            this.phoneOtpSending = false;
            this.otpPhoneError = this.labels.validationOtpSms;
            return;
        }

        try {
            const result = await verifyOTP({
                riferimento: this.phone,
                otpInserito: this.phoneOtp
            });

            if (result === true) {
                this.successPhoneMessage = this.labels.otpVerifiedSuccess;
                this.successMessage = this.labels.phoneVerifiedProceed;
                this.showPhoneOtpSection = false;
                this.phoneOtp = "";
                this.phoneOtpSentMsg = "";
                this.phoneValidated = true;
                this.validateFields();
                this.phoneOtpSending = false;
            } else {
                this.phoneOtpSending = false;
                this.otpPhoneError = this.labels.otpInvalidError;
            }
        } catch (error) {
            this.phoneOtpSending = false;
            this.otpPhoneError = this.labels.otpVerifyError;
        }
    }

    handleEmailChange(event) {
        this.email = event.target.value;
        this.emailError = "";
        this.showEmailOtpSection = false;
        this.emailOtp = "";
        this.otpError = "";
        this.emailOtpSentMsg = "";
        this.successMessage = "";
        this.emailValidated = false;
        this.phoneValidated = false;
        this.isResend = false;
        this.isOTPEmailBTNDisabled = false;
        this.validateFields();
    }

    reSendEmailOtp() {
        this.isResend = true;
        this.sendEmailOtp();
    }

    async sendEmailOtp() {
        this.scrollTopOfThePage();

        this.phoneOtpSending = true;
        if (!this.validateEmail(this.email)) {
            this.phoneOtpSending = false;
            this.emailError = this.labels.validationEmail;
            return;
        }
        const retrievedPhone = await getPhoneByEmail({ email: this.email });
        if (retrievedPhone) {
            this.phone = retrievedPhone;
            this.emailError = "";
            this.otpError = "";
            this.emailOtpSentMsg = "";

            try {
                this.handleClickOtp("isEmail");
            } catch (error) {
                this.phoneOtpSending = false;
                this.emailError = this.labels.otpSendCodeError;
            }
        } else {
            this.phoneOtpSending = false;
            this.emailError = this.labels.emailNotAssociated;
        }
    }

    handleEmailOtpChange(event) {
        this.emailOtp = event.target.value;
        this.otpError = "";
    }

    async verifyEmailOtp() {
        this.scrollTopOfThePage();
        this.phoneOtpSending = true;
        this.otpError = "";

        if (!this.emailOtp || this.emailOtp.length < 5) {
            this.phoneOtpSending = false;
            this.otpError = this.labels.validationOtpEmail;
            return;
        }

        try {
            const result = await verifyOTP({
                riferimento: this.email,
                otpInserito: this.emailOtp
            });

            if (result === true) {
                this.successMessage = this.labels.otpEmailVerifiedSuccess;
                this.showEmailOtpSection = false;
                this.emailOtp = "";
                this.emailOtpSentMsg = "";
                this.emailValidated = true;
                this.sendPhoneOtp();
                this.validateFields();
            } else {
                this.phoneOtpSending = false;
                this.otpError = this.labels.otpInvalidError;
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

    renderedCallback() {
        if (!this._initialized) {
            this.addValidationListeners();
            this._initialized = true;
        }

        if (this.contactsData && !this._dataPopulated) {
            this.populateFields(this.contactsData);

            if (this.contactsData.emailValidated) {
                this.emailValidated = true;
            }
            if (this.contactsData.phoneValidated) {
                this.phoneValidated = true;
            }
            if (this.contactsData.emailValidated && this.contactsData.phoneValidated) {
                this.isOTPEmailBTNDisabled = true;
            }

            this.validateFields();
            this._dataPopulated = true;
        }
    }

    populateFields(data) {
        const inputs = this.template.querySelectorAll("lightning-input, lightning-combobox");

        inputs.forEach((input) => {
            console.log("campo:", input.label, "data-id=", input.dataset.id, "value=", input.value);
            const field = input.dataset.id;
            if (field && data[field] !== undefined) {
                input.value = data[field];

                if (field === "email") {
                    this.email = data[field];
                }
            }
        });
        console.log("data.email in populateFields:", data.email);
    }

    addValidationListeners() {
        const inputs = this.template.querySelectorAll("lightning-input, lightning-combobox");
        inputs.forEach((input) => {
            input.addEventListener("change", this.validateFields.bind(this));
            input.addEventListener("blur", this.validateFields.bind(this));
            input.addEventListener("keyup", this.validateFields.bind(this));
        });
    }

    @api
    getEmailPhoneData() {
        const data = {};
        const inputs = this.template.querySelectorAll("lightning-input, lightning-combobox");
        inputs.forEach((input) => {
            console.log("campo:", input.label, "data-id=", input.dataset.id, "value=", input.value);
            const field = input.dataset.id;
            const value = input.value;

            if (field && !input.disabled) {
                data[field] = value;
            }
        });

        data.emailValidated = this.emailValidated;
        data.phoneValidated = this.phoneValidated;

        return data;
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

        this.allRequiredFieldsValid = isValid;

        console.log("All required fields valid:", this.allRequiredFieldsValid);
        const canProceed = isValid && this.phoneValidated && this.emailValidated;

        const verifyNext = new CustomEvent("nextverify", {
            detail: canProceed
        });
        this.dispatchEvent(verifyNext);
    }

    handleClickOtp(tipoInvio) {
        console.log("Cliccato - ", tipoInvio);
        this.scrollTopOfThePage();
        this.parametriToSendBE[0] = tipoInvio;

        if (tipoInvio === "isSMS" && this.phone) {
            this.parametriToSendBE[1] = this.phone;
            console.log("Phone - numero: ", this.phone);
        } else if (tipoInvio === "isEmail" && this.email) {
            this.parametriToSendBE[1] = this.email;
            console.log("Email: ", this.email);
        }

        executeSendOTP({ inputsFromFE: this.parametriToSendBE })
            .then((res) => {
                if (res) {
                    console.log("Invio OTP ", res);
                    if (res === "true") {
                        console.log("OTP Inviato con successo");
                        if (tipoInvio === "isSMS") {
                            this.phoneOtpSentMsg = this.labels.otpSentSmsPrefix;
                            this.maskedPhone = this.maskPhone(this.phone);
                            this.showPhoneOtpSection = true;
                        } else if (tipoInvio === "isEmail") {
                            this.emailOtpSentMsg = this.labels.otpSentEmailSuccess;
                            this.showEmailOtpSection = true;
                            this.isOTPEmailBTNDisabled = true;
                        }
                        if (this.isResend) {
                            this.showLwrToast(this.labels.toastTitleSuccess, this.labels.otpResentSuccess, "success");
                        }
                    } else {
                        console.log("Attenzione invio non riuscito, contattare il supporto");
                    }
                    this.phoneOtpSending = false;
                    this.isResend = false;
                }
            })
            .catch((err) => {
                console.error("Errore invio OTP:", err);
                const msg = err?.body?.message || this.labels.otpSendUnexpectedError;
                this.showLwrToast(this.labels.toastTitleError, msg, "error");
                this.successMessage = "";
                this.isOTPEmailBTNDisabled = false;
                this.isResend = false;
                this.phoneOtpSending = false;
            });
    }

    maskPhone(phone) {
        if (!phone) return "";
        const visibleDigits = 2;
        const start = phone.slice(0, visibleDigits);
        const end = phone.slice(-visibleDigits);
        const hidden = "*".repeat(phone.length - visibleDigits * 2);
        return `${start}${hidden}${end}`;
    }
    showLwrToast() {
        showCentralizedToast(this, ...arguments);
        return;
    }

    scrollTopOfThePage() {
        window.scrollTo({ top: 0, behavior: "smooth" });
    }
}