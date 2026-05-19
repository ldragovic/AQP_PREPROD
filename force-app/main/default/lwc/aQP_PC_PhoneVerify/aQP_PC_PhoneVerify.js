import { LightningElement, track } from "lwc";
import LABEL_PHONE_INTRO from "@salesforce/label/c.AQP_PC_PhoneVerify_Intro";
import LABEL_GENERIC_PHONE from "@salesforce/label/c.AQP_PC_Generic_Phone";
import LABEL_SEND_OTP from "@salesforce/label/c.AQP_PC_Button_Send_Otp";
import LABEL_OTP_INPUT from "@salesforce/label/c.AQP_PC_Label_Otp_Input";
import LABEL_CONFIRM from "@salesforce/label/c.AQP_PC_Button_Confirm";
import LABEL_PHONE_INVALID from "@salesforce/label/c.AQP_PC_Validation_Inserire_Numero_Telefono_Valido";
import LABEL_OTP_SENT_SMS from "@salesforce/label/c.AQP_PC_OTP_Sent_SMS_Success";
import LABEL_OTP_SEND_CODE_ERROR from "@salesforce/label/c.AQP_PC_OTP_Send_Code_Error";
import LABEL_OTP_REQUIRED_SMS from "@salesforce/label/c.AQP_PC_Validation_Inserire_OTP";
import LABEL_OTP_VERIFIED_SUCCESS from "@salesforce/label/c.AQP_PC_OTP_Verified_Success";
import LABEL_OTP_INVALID from "@salesforce/label/c.AQP_PC_OTP_Invalid_Error";
import LABEL_OTP_VERIFY_ERROR from "@salesforce/label/c.AQP_PC_OTP_Verify_Error";

export default class AQP_PC_PhoneVerify extends LightningElement {
    @track phone = "";
    @track phoneOtp = "";
    @track showPhoneOtpSection = false;
    @track successMessage = "";
    @track phoneError = "";
    @track otpError = "";
    @track phoneOtpSentMsg = "";
    @track phoneOtpSending = false;

    labels = {
        intro: LABEL_PHONE_INTRO,
        phone: LABEL_GENERIC_PHONE,
        sendOtp: LABEL_SEND_OTP,
        otpInput: LABEL_OTP_INPUT,
        confirm: LABEL_CONFIRM,
        phoneInvalid: LABEL_PHONE_INVALID,
        otpSentSms: LABEL_OTP_SENT_SMS,
        otpSendCodeError: LABEL_OTP_SEND_CODE_ERROR,
        otpRequiredSms: LABEL_OTP_REQUIRED_SMS,
        otpVerifiedSuccess: LABEL_OTP_VERIFIED_SUCCESS,
        otpInvalid: LABEL_OTP_INVALID,
        otpVerifyError: LABEL_OTP_VERIFY_ERROR
    };

    preventSubmit(event) {
        event.preventDefault();
    }

    handlePhoneChange(event) {
        this.phone = event.target.value;
        this.phoneError = "";
        // Se cambia email nascondo OTP e resetto
        this.showPhoneOtpSection = false;
        this.phoneOtp = "";
        this.otpError = "";
        this.phoneOtpSending = "";
    }

    async sendPhoneOtp() {
        this.phoneError = "";
        this.otpError = "";
        this.phoneOtpSending = "";

        if (!this.validatePhone(this.phone)) {
            this.phoneError = this.labels.phoneInvalid;
            return;
        }
        this.phoneOtpSending = true;
        try {
            // await sendVerificationCode({ email: this.email });
            // Simulazione asincrona finta, da sostituire con chiamata reale
            await new Promise((res) => setTimeout(res, 700));
            this.phoneOtpSending = this.labels.otpSentSms;
            this.showPhoneOtpSection = true;
        } catch (error) {
            this.phoneError = this.labels.otpSendCodeError;
        }
        this.phoneOtpSending = false;
    }

    handlePhoneOtpChange(event) {
        this.phoneOtp = event.target.value;
        this.otpError = "";
    }

    async verifyPhoneOtp() {
        this.otpError = "";

        if (!this.phoneOtp || this.phoneOtp.length < 4) {
            this.otpError = this.labels.otpRequiredSms;
            return;
        }

        try {
            // const result = await verifyEmailOtp({ email: this.email, code: this.emailOtp });
            // Simulazione verifica OTP
            await new Promise((res) => setTimeout(res, 500));
            const result = true; // simulazione

            if (result === true) {
                this.successMessage = this.labels.otpVerifiedSuccess;
                this.showPhoneOtpSection = false;
                this.phoneOtp = "";
                this.phoneOtpSentMsg = "";

                const verifyPhone = new CustomEvent("phoneverify", {
                detail: true
                });
                this.dispatchEvent(verifyPhone);

            } else {
                this.otpError = this.labels.otpInvalid;
            }
        } catch (error) {
            this.otpError = this.labels.otpVerifyError;
        }
    }


    
    validatePhone(phone) {
        const phoneRegex = /^\d+$/;
        return phoneRegex.test(phone);
    }

    
}