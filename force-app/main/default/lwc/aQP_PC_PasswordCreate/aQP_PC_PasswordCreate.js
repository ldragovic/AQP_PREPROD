import { LightningElement, track, api } from 'lwc';
import PRIVATE_AREA_LABEL from '@salesforce/label/c.AQP_PC_PrivateAreaAccess';
import PASSWORD_LABEL from '@salesforce/label/c.AQP_PC_Password';
import PASS_CONFIRM_LABEL from '@salesforce/label/c.AQP_PC_PasswordConfirm';
import PW_SECURITY_LABEL from '@salesforce/label/c.AQP_PC_PasswordSecurityBlock';
import PASSWORDS_NO_MATCH_LABEL from '@salesforce/label/c.AQP_PC_Passwords_do_not_match';
import PASSWORD_SECURITY_ERROR_LABEL from '@salesforce/label/c.AQP_PC_Pwd_Not_Meet_Requirements';
import SHOW_PASSWORD_LABEL from '@salesforce/label/c.AQP_PC_PasswordUpdate_ShowPassword';
//import createUserFromRegistration from '@salesforce/apex/AQP_RegistrationWizardController.createUserFromRegistration';
//import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class AQP_PC_PasswordCreate extends LightningElement {
    @track pwError = '';

    labels = {
        privateAreaLabel: PRIVATE_AREA_LABEL,
        passwordLabel: PASSWORD_LABEL,
        passConfirmLabel: PASS_CONFIRM_LABEL,
        pwSecurityLabel: PW_SECURITY_LABEL,
        passwordsNoMatch: PASSWORDS_NO_MATCH_LABEL,
        passwordSecurityError: PASSWORD_SECURITY_ERROR_LABEL,
        showPassword: SHOW_PASSWORD_LABEL
    };
    //START 25/11/2025 AM - 14
    @track passwordType = 'password';
    @track passwordConfirmationType = 'password';
    @track toggleIcon = 'utility:preview';
    @track toggleIconConfirm = 'utility:preview';

    togglePassword(evt) {
        let dataId = evt.target.dataset.id;
        console.log('##dataId => ',dataId);
        if(dataId === 'password' ){
            this.toggleIcon = this.toggleIcon === 'utility:preview' ? 'utility:hide' : 'utility:preview';
            this.passwordType = this.passwordType === 'password' ? 'text' : 'password';
        }else{
            this.toggleIconConfirm = this.toggleIconConfirm === 'utility:preview' ? 'utility:hide' : 'utility:preview';
            this.passwordConfirmationType = this.passwordConfirmationType === 'password' ? 'text' : 'password';
        }
    }
    //END 25/11/2025 AM - 14

    @api
    validateAndGetData() {
        this.pwError = '';
        const passwordInput = this.template.querySelector('lightning-input[data-id="password"]');
        const passwordConfirmInput = this.template.querySelector('lightning-input[data-id="passwordConfirm"]');

        const password = passwordInput.value;
        const confirm = passwordConfirmInput.value;

        if (password !== confirm) {
            this.pwError = this.labels.passwordsNoMatch;
            return { isValid: false, message: this.labels.passwordsNoMatch };
        }

        if (!this.validatePassword(password)) {
            this.pwError = this.labels.passwordSecurityError;
            return { isValid: false, message: this.labels.passwordSecurityError };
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
    /*
    handleSubmit() {
        const password = this.password;
        const passwordConfirm = this.passwordConfirm;

        if (password !== passwordConfirm) {
            this.showToast('Errore', 'Le password non coincidono.', 'error');
            return;
        }

        if (!this.validatePassword(password)) {
            this.showToast('Errore', 'La password non rispetta i criteri di sicurezza.', 'error');
            return;
        }

        // dati simulati
        const userData = {
            accountType: 'Persona Fisica WEB', // o 'Impresa WEB', ecc.
            firstName: 'Mario',
            lastName: 'Rossi',
            nationality: 'Italiana',
            codiceFiscale: 'RSSMRA80A01H501Z',
            partitaIVA: '',
            email: 'mario.rossi@example.com',
            telefono: '3331234567',
            password: password
        };

        createUserFromRegistration({ registrationData: userData })
            .then(result => {
                this.showToast('Successo', 'Utente registrato correttamente.', 'success');
                // Redirect o altro
            })
            .catch(error => {
                this.showToast('Errore', error.body.message, 'error');
            });
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
    */
}