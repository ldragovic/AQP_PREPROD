import { LightningElement, track, api } from 'lwc';
import PASSWORD_LABEL from '@salesforce/label/c.AQP_PC_Password';
import PASS_CONFIRM_LABEL from '@salesforce/label/c.AQP_PC_PasswordConfirm';
import PW_SECURITY_LABEL from '@salesforce/label/c.AQP_PC_PasswordSecurityBlock';
import LABEL_PASSWORDS_NOT_MATCH from "@salesforce/label/c.AQP_PC_Passwords_do_not_match";
import LABEL_PASSWORD_NOT_MEET_REQ from "@salesforce/label/c.AQP_PC_Pwd_Not_Meet_Requirements";
import LABEL_SHOW_PASSWORD from "@salesforce/label/c.AQP_PC_PasswordUpdate_ShowPassword";
import LABEL_PASSWORD_UPDATE_INTRO from "@salesforce/label/c.AQP_PC_PasswordUpdate_Intro";

export default class AQP_PC_PasswordUpdate extends LightningElement {
    @track pwError = '';
    passwordLabel =  PASSWORD_LABEL;
    passConfirmLabel =  PASS_CONFIRM_LABEL;
    pwSecurityLabel =  PW_SECURITY_LABEL;
    labels = {
        passwordsDoNotMatch: LABEL_PASSWORDS_NOT_MATCH,
        passwordNotMeetRequirements: LABEL_PASSWORD_NOT_MEET_REQ,
        showPassword: LABEL_SHOW_PASSWORD,
        intro: LABEL_PASSWORD_UPDATE_INTRO
    };

    //START 26/11/2025 AM - 19
    @track passwordType = 'password';
    @track passwordConfirmationType = 'password';
    @track toggleIcon = 'utility:preview';
    @track toggleIconConfirm = 'utility:preview';

    togglePassword(evt) {
        let dataId = evt.target.dataset.id;
        if(dataId === 'password' ){
            this.toggleIcon = this.toggleIcon === 'utility:preview' ? 'utility:hide' : 'utility:preview';
            this.passwordType = this.passwordType === 'password' ? 'text' : 'password';
        }else{
            this.toggleIconConfirm = this.toggleIconConfirm === 'utility:preview' ? 'utility:hide' : 'utility:preview';
            this.passwordConfirmationType = this.passwordConfirmationType === 'password' ? 'text' : 'password';
        }
    }
    //END 26/11/2025 AM - 19


    @api
    validateAndGetData() {
        this.pwError = '';
        //const passwordInput = this.template.querySelector('lightning-input[data-id="password"]');
        //const passwordConfirmInput = this.template.querySelector('lightning-input[data-id="passwordConfirm"]');

        //const password = passwordInput.value;
        //const confirm = passwordConfirmInput.value;

        const password = this.password;
        const confirm = this.passwordConfirm;

        if (password !== confirm) {
        this.pwError = this.labels.passwordsDoNotMatch;
            return { isValid: false, message: this.labels.passwordsDoNotMatch };
        }

        if (!this.validatePassword(password)) {
            this.pwError = this.labels.passwordNotMeetRequirements;
            return { isValid: false, message: this.labels.passwordNotMeetRequirements };
        }

        return {
            isValid: true,
            data: {
                password: password
            }
        };
    }

    get password() {
        return this.template.querySelector('lightning-input[data-id="password"]').value;
    }

    get passwordConfirm() {
        return this.template.querySelector('lightning-input[data-id="passwordConfirm"]').value;
    }

    validatePassword(password) {
        const lengthValid = password.length >= 8;
        const upper = /[A-Z]/.test(password);
        const lower = /[a-z]/.test(password);
        const digit = /[0-9]/.test(password);
        const special = /[\W_]/.test(password);
        return lengthValid && upper && lower && digit && special;
    }

}