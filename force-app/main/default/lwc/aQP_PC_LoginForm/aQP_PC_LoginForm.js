/**
 * Created by fabriziocitro on 15/07/25.
 */

import { LightningElement, track, api } from "lwc";
import { withBasePath } from "c/aQP_urlUtils";
import USERNAME_LABEL from "@salesforce/label/c.AQP_PC_LF_Username";
import HEADING_LABEL from "@salesforce/label/c.AQP_PC_LF_Heading";
import REGISTRATI_BUTTON_LABEL from "@salesforce/label/c.AQP_PC_LF_SignUpButtonLabel";
import NOACCOUNT_LABEL from "@salesforce/label/c.AQP_PC_LF_NoAccountLabel";
import PASS_DIMENTICATA_LABEL from "@salesforce/label/c.AQP_PC_LF_ForgotPassLabel";
import AqpLogo from "@salesforce/resourceUrl/AQP_LogoAQP";
import { NavigationMixin } from "lightning/navigation";
import isUserLoggedIn from '@salesforce/apex/AQP_RegistrationWizardController.isUserLoggedIn';
import LABEL_ACCOUNT_YET from '@salesforce/label/c.AQP_PC_LF_AccountYet';
import LABEL_SIGNUP from '@salesforce/label/c.AQP_PC_LF_SignUp';
import LABEL_INSERT_USERNAME from '@salesforce/label/c.AQP_PC_InsertUsername';
import LABEL_INSERT_PASSWORD from '@salesforce/label/c.AQP_PC_InsertPassword';
import LABEL_PASSWORD from '@salesforce/label/c.AQP_PC_LF_Password';
//AQP_PC_LF_Password';


export default class AQP_PC_LoginForm extends NavigationMixin(
    LightningElement
) {
    @track username = "";
    @track password = "";
    logoUrl = AqpLogo;

    passDimenticataLabel = PASS_DIMENTICATA_LABEL;
    noaccountLabel = NOACCOUNT_LABEL;
    registratiButtonLabel = REGISTRATI_BUTTON_LABEL;
    headingLabel = HEADING_LABEL;
    usernameLabel = USERNAME_LABEL;
    passLabel = "text";
    accountYet = LABEL_ACCOUNT_YET;
    signup = LABEL_SIGNUP;
    insertUsername = LABEL_INSERT_USERNAME;
    insertPassword = LABEL_INSERT_PASSWORD;
    passwordLabel = LABEL_PASSWORD;
    documentTitle = "Login";
    onSkipToMainHandler;

    connectedCallback() {
        document.title = this.documentTitle;
        this.onSkipToMainHandler = () => this.focusMainContent();
        window.addEventListener("aqp_skip_to_main", this.onSkipToMainHandler);

        //this.isLoadingCredential = true;
        isUserLoggedIn()
            .then((isLoggedIn) => {
                if (isLoggedIn) {
                    //this.isLoadingCredential = false;
                    window.location.href = withBasePath("/");
                }
                //this.isLoadingCredential = false;
            })
            .catch((error) => {
                //this.isLoadingCredential = false;
                console.error('Errore nel check utente loggato:', error);
                //this.showLwrToast('Error', 'Errore nel check utente', 'error');
            });
    }

    disconnectedCallback() {
        if (this.onSkipToMainHandler) {
            window.removeEventListener("aqp_skip_to_main", this.onSkipToMainHandler);
        }
    }

    handleUsernameChange(event) {
        this.username = event.target.value;
    }

    handlePasswordChange(event) {
        this.password = event.target.value;
        this.passLabel = "password";
    }

    handleSignUp() {
        // Navigazione o logica di registrazione
        console.log("Naviga alla pagina di registrazione");
        this[NavigationMixin.Navigate]({
            type: "comm__namedPage",
            attributes: { name: "RegistrationWizard__c" }
        });
    }

    goToRecoverPassword(event) {
        event?.preventDefault?.();
        this[NavigationMixin.Navigate]({
            type: "comm__namedPage",
            attributes: { name: "CredentialRecoveryWiz__c" }
        });
    }

    @api value = "";
    @track show = false; // false = password nascosta

    get inputType() {
        return this.show ? "text" : "password";
    }
    get iconName() {
        return this.show ? "utility:hide" : "action:preview";
    }
    get buttonTitle() {
        return this.show ? "Nascondi password" : "Mostra password";
    }
    get isPreviewOn() {
        return this.show ? "true" : "false";
    }

    togglePreview() {
        this.show = !this.show;
    }

    handleInput = (e) => {
        this.password = e.target.value;
    };

    handleEnterLogin(event) {
        if (event.key === "Enter") {
            event.preventDefault();
            this.startLogin();
        }
    }

    handleLoginRequest() {
        this.startLogin();
    }

    focusMainContent() {
        const mainContent = this.template.querySelector('[data-main-content="login"]');
        mainContent?.focus();
    }

    startLogin() {
        this.syncCredentialsFromInputs();
        const loginRecaptchaCmp = this.template.querySelector("c-a-q-p_-p-c_-login-re-captcha-v3");
        loginRecaptchaCmp?.triggerLogin({
            username: this.username,
            password: this.password
        });
    }

    syncCredentialsFromInputs() {
        const usernameInput = this.template.querySelector("lightning-input");
        const passwordInput = this.template.querySelector("#pwd-input");

        this.username = usernameInput?.value || "";
        if (passwordInput) {
            this.password = passwordInput.value;
        }
    }
}