import { LightningElement, track, api } from "lwc";
import { withBasePath } from "c/aQP_urlUtils";
import NEXT_LABEL from "@salesforce/label/c.AQP_PC_Next";
import BACK_LABEL from "@salesforce/label/c.AQP_PC_Back";
import updatePw from "@salesforce/apex/AQP_CredentialRecoveryController.updatePw";
import retrieveEmail from "@salesforce/apex/AQP_CredentialRecoveryController.retrieveEmail";
import isUserLoggedIn from "@salesforce/apex/AQP_RegistrationWizardController.isUserLoggedIn";
//import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { showLwrToast as showCentralizedToast } from "c/aQP_lwrToastService";
import LABEL_LOADING from "@salesforce/label/c.AQP_PC_Loading";
import LABEL_TOAST_ERROR_TITLE from "@salesforce/label/c.AQP_PC_Toast_Title_Error";
import LABEL_TOAST_SUCCESS_TITLE from "@salesforce/label/c.AQP_PC_Toast_Title_Success";
import LABEL_PASSWORD_VALIDATION_ERROR from "@salesforce/label/c.AQP_PC_Password_validation_error";
import LABEL_CREDENTIAL_RECOVERY_TITLE from "@salesforce/label/c.AQP_PC_CredentialRecovery_Title";
import LABEL_CREDENTIAL_RECOVERY_UPDATE_PW from "@salesforce/label/c.AQP_PC_CredentialRecovery_UpdatePassword";
import LABEL_CREDENTIAL_RECOVERY_RETRIEVE_EMAIL from "@salesforce/label/c.AQP_PC_CredentialRecovery_RetrieveEmail";
import LABEL_CREDENTIAL_RECOVERY_ERR_USERCHECK from "@salesforce/label/c.AQP_PC_CredentialRecovery_Error_UserCheck";
import LABEL_CREDENTIAL_RECOVERY_PW_UPDATED from "@salesforce/label/c.AQP_PC_CredentialRecovery_PwUpdated";
import LABEL_CREDENTIAL_RECOVERY_PW_UPDATE_ERROR from "@salesforce/label/c.AQP_PC_CredentialRecovery_PwUpdateError";
import LABEL_CREDENTIAL_RECOVERY_DATA_VALIDATION_ERROR from "@salesforce/label/c.AQP_PC_CredentialRecovery_DataValidationError";
import LABEL_CREDENTIAL_RECOVERY_EMAIL_SENT from "@salesforce/label/c.AQP_PC_CredentialRecovery_EmailSent";
import LABEL_CREDENTIAL_RECOVERY_EMAIL_SEND_ERROR from "@salesforce/label/c.AQP_PC_CredentialRecovery_EmailSendError";

const PROFILE_TYPES = Object.freeze({
    BUSINESS: "Impresa",
    PUBLIC_ADMINISTRATION: "P.A."
});

export default class AQP_PC_CredentialRecovery extends LightningElement {
    @track currentStep = 1;
    @api maxHeight;
    @track esitoUpdate = false;
    selectedRecovery = "";
    profileType = "";
    profileLabel = "";
    //@track isEmailVerifyDisabled = true;
    @track isNextDisabledVerify = false;
    @track userData = {};
    //@track isPhoneVerifyDisabled = true;
    phoneVerify = "";
    @track isLoadingCredential = false;

    labels = {
        next: NEXT_LABEL,
        back: BACK_LABEL,
        loading: LABEL_LOADING,
        toastErrorTitle: LABEL_TOAST_ERROR_TITLE,
        toastSuccessTitle: LABEL_TOAST_SUCCESS_TITLE,
        passwordValidationError: LABEL_PASSWORD_VALIDATION_ERROR,
        title: LABEL_CREDENTIAL_RECOVERY_TITLE,
        updatePassword: LABEL_CREDENTIAL_RECOVERY_UPDATE_PW,
        retrieveEmail: LABEL_CREDENTIAL_RECOVERY_RETRIEVE_EMAIL,
        userCheckError: LABEL_CREDENTIAL_RECOVERY_ERR_USERCHECK,
        passwordUpdated: LABEL_CREDENTIAL_RECOVERY_PW_UPDATED,
        passwordUpdateError: LABEL_CREDENTIAL_RECOVERY_PW_UPDATE_ERROR,
        dataValidationError: LABEL_CREDENTIAL_RECOVERY_DATA_VALIDATION_ERROR,
        emailSent: LABEL_CREDENTIAL_RECOVERY_EMAIL_SENT,
        emailSendError: LABEL_CREDENTIAL_RECOVERY_EMAIL_SEND_ERROR
    };

    nextLabel = this.labels.next;
    backLabel = this.labels.back;

    connectedCallback() {
        this.isLoadingCredential = true;
        isUserLoggedIn()
            .then((isLoggedIn) => {
                if (isLoggedIn) {
                    this.isLoadingCredential = false;
                    window.location.href = withBasePath("/");
                }
                this.isLoadingCredential = false;
            })
            .catch((error) => {
                this.isLoadingCredential = false;
                console.error("Errore nel check utente loggato:", error);
                this.showLwrToast(this.labels.toastErrorTitle, this.labels.userCheckError, "error");
            });
    }

    handleRecoverySelected(event) {
        this.selectedRecovery = event.detail;
        this.isNextDisabledVerify = true;
    }

    handleProfileSelected(event) {
        const selectedProfile = event.detail;
        this.profileType = selectedProfile?.value || selectedProfile || "";
        this.profileLabel = selectedProfile?.label || this.profileType;
        this.isNextDisabledVerify = true;
    }
    /*
    handleEmailVerify(event) {
        if (event.detail.verified) {
            this.isEmailVerifyDisabled = false;
        }
    }
    
    handlePhoneVerify(event) {
        this.isPhoneVerifyDisabled = false;
    }
    */
    get currentStepString() {
        return this.currentStep.toString();
    }

    get isSelection() {
        return this.currentStep === 1;
    }

    get isForgetPassword() {
        return this.currentStep === 2;
    }
    /*
    get isPhoneVerify() {
        return this.currentStep === 3;
    }
    */
    get isPasswordUpdate() {
        return this.currentStep === 3;
    }

    get isRetrieveEmail() {
        return this.currentStep === 4;
    }

    get isTaxData() {
        return this.currentStep === 5;
    }

    get isPwUpdate() {
        return this.currentStep === 6;
    }

    get isFirstStep() {
        return this.currentStep === 1;
    }

    get isLastStep() {
        return this.currentStep === 3 || this.currentStep === 5;
    }

    get isUpdateFalse() {
        return !this.esitoUpdate;
    }

    /*
    handleNext() {
        if (this.currentStep < 3 && this.selectedRecovery === 'Password') {
            this.currentStep++;
        } else if (this.currentStep === 1 && this.selectedRecovery === 'Email') {
            this.currentStep = 4;
            this.selectedRecovery = '';
        }
        window.scrollTo({
            top: 0,
            behavior: 'smooth'
        });
    }
    */
   handleNext() {
        this.scrollTopOfThePage();
        this.isLoadingCredential = true;
        if (this.currentStep === 1 && this.selectedRecovery === "Email") {
            this.currentStep = 4;
            this.selectedRecovery = "";
            this.isNextDisabledVerify = false;
        } else {
            if (this.currentStep === 2) {
                const emailPhoneCmp = this.template.querySelector("c-a-q-p-_-p-c-_-password-recovery");
                console.log("emailPhoneVerifyCmp:", emailPhoneCmp);
                if (emailPhoneCmp) {
                    this.contactsData = emailPhoneCmp.getEmailPhoneData();
                    console.log("contactsData EMAIL:", this.contactsData.email);
                    console.log("contactsData PHONE:", this.contactsData.phone);
                    this.userData.email = this.contactsData.email;
                    this.userData.emailValidated = this.contactsData.emailValidated;
                    this.userData.phoneValidated = this.contactsData.phoneValidated;
                    console.log("User data salvati dallo step 2:", this.userData);
                }
            } else if (this.currentStep === 4) {
                this.userData.profileType = this.profileType;
                console.log("Profile Type:", this.userData.profileType);
            }
            this.currentStep++;
        }
        this.isLoadingCredential = false;
        /*
        window.scrollTo({
            top: 0,
            behavior: 'smooth'
        });
        */
    }
    handlePrevious() {
        this.isLoadingCredential = true;
        //if (this.currentStep > 1 && this.currentStep != 4) {
        if (this.currentStep > 1) {
            if (this.currentStep === 2) {
                const emailPhoneCmp = this.template.querySelector("c-a-q-p-_-p-c-_-password-recovery");
                console.log("emailPhoneVerifyCmp:", emailPhoneCmp);
                if (emailPhoneCmp) {
                    this.contactsData = emailPhoneCmp.getEmailPhoneData();
                    console.log("contactsData EMAIL:", this.contactsData.email);
                    console.log("contactsData PHONE:", this.contactsData.phone);
                    this.userData.email = this.contactsData.email;
                    this.userData.emailValidated = this.contactsData.emailValidated;
                    this.userData.phoneValidated = this.contactsData.phoneValidated;
                    console.log("User data salvati dallo step 2:", this.userData);
                }
                this.isNextDisabledVerify = false;
                this.currentStep--;
            } else if (this.currentStep === 4) {
                this.currentStep = 1;
                this.isNextDisabledVerify = false;
                this.userData.profileType = this.profileType;
                console.log("Profile Type:", this.userData.profileType);
            } else if (this.currentStep === 5) {
                this.isNextDisabledVerify = false;
                this.currentStep--;
            } else {
                this.currentStep--;
            }
        } 
        this.isLoadingCredential = false;
        /* else {
            this.currentStep = 1
            this.isNextDisabledVerify = false;
        }
        */

        /*
        window.scrollTo({
            top: 0,
            behavior: 'smooth'
        });
        */
    }

    handleUpdatePw() {
        this.isLoadingCredential = true;
        const passwordCmp = this.template.querySelector("c-a-q-p-_-p-c-_-password-update");

        const pwResult = passwordCmp?.validateAndGetData();

        if (!pwResult || !pwResult.isValid) {
            /*
            this.dispatchEvent(new ShowToastEvent({
                title: "Errore",
                message: pwResult?.message || "Errore nella validazione della password.",
                variant: "error"
            }));
            */
           this.isLoadingCredential = false;
            this.showLwrToast(this.labels.toastErrorTitle, this.labels.passwordValidationError, "error");
            console.error(pwResult?.message || "Errore generico di validazione password");
            return;
        }

        //const password = pwResult.data.password;

        const emailPwData = {
            email: this.userData.email,
            password: pwResult.data.password
        };

        updatePw({ userInfo: emailPwData })
            .then(() => {
                //this.showSuccess();
                console.log("success password update");
                this.showLwrToast(this.labels.toastSuccessTitle, this.labels.passwordUpdated, "success");
                /*
                this.dispatchEvent(new ShowToastEvent({
                    title: "Successo",
                    message: "Password aggiornata Correttamente.",
                    variant: "success"
                }));
                */
               this.isLoadingCredential = false;
                this.esitoUpdate = true;
                this.currentStep = 6;
            })
            .catch((error) => {
                console.error("error password update", JSON.stringify(error));
                let message = this.labels.passwordUpdateError;
                // Se arriva un AuraHandledException dal backend
                if (error && error.body && error.body.message) {
                    message = error.body.message;
                } else if (error && error.message) {
                    message = error.message;
                }
                this.isLoadingCredential = false;
                this.showLwrToast(this.labels.toastErrorTitle, message, "error");
                /*
                this.dispatchEvent(new ShowToastEvent({
                    title: "Errore durante la creazione di una nuova password",
                    message: error.body?.message || error.message,
                    variant: "error"
                }));*/
            });
    }

    handleRetrieveEmail() {
        this.isLoadingCredential = true;
        const emailCmp = this.template.querySelector("c-a-q-p-_-p-c-_-tax-data");

        const dataResult = emailCmp?.validateAndGetData();

        if (!dataResult || !dataResult.isValid) {
            this.isLoadingCredential = false;
            let message = dataResult?.message || this.labels.dataValidationError;
            this.showLwrToast(this.labels.toastErrorTitle, message, "error");
            console.error(message);
            return;
        }

        const normalizedFiscalData = this.getNormalizedRecoveryFiscalData(dataResult.data);
        const infoData = {
            taxId: dataResult.data.taxId,
            taxIdBusiness: normalizedFiscalData.taxIdBusiness,
            iva: normalizedFiscalData.iva,
            profileType: this.userData.profileType
        };

        console.log("dati inviati a backend: " + JSON.stringify(infoData));

        retrieveEmail({ userInfo: infoData })
            .then(() => {
                //this.showSuccess();
                console.log("success retrieve email");
                this.showLwrToast(this.labels.toastSuccessTitle, this.labels.emailSent, "success");
                /*
                this.dispatchEvent(new ShowToastEvent({
                    title: "Successo",
                    message: "Utente Registrato Correttamente.",
                    variant: "success"
                }));
                */
               this.isLoadingCredential = false;
                this.esitoUpdate = true;
                this.currentStep = 6;
            })
            .catch((error) => {
                console.error("error retrieve email", JSON.stringify(error));
                let message = this.labels.emailSendError;
                // Se arriva un AuraHandledException dal backend
                if (error && error.body && error.body.message) {
                    message = error.body.message;
                } else if (error && error.message) {
                    message = error.message;
                }
                this.isLoadingCredential = false;
                this.showLwrToast(this.labels.toastErrorTitle, message, "error");
                /*
                this.dispatchEvent(new ShowToastEvent({
                    title: "Errore di invio indirizzo email.",
                    message: error.body?.message || error.message,
                    variant: "error"
                }));
                */
            });
    }

    handleFormChange(event) {
        this.userData = event.detail;
    }

    handleNextVerify(event) {
        this.scrollTopOfThePage();
        this.isNextDisabledVerify = event.detail;
    }

    get isNextDisabled() {
        return !this.isNextDisabledVerify;
    }
    showLwrToast() {
        showCentralizedToast(this, ...arguments);
        return;
    }

    scrollTopOfThePage() {
        window.scrollTo({ top: 0, behavior: "smooth" });
    }

    getNormalizedRecoveryFiscalData(data = {}) {
        const taxIdBusiness = (data.taxIdBusiness || "").trim().toUpperCase();
        const iva = (data.iva || "").trim().toUpperCase();
        const isBusinessOrPA =
            this.userData?.profileType === PROFILE_TYPES.BUSINESS || this.userData?.profileType === PROFILE_TYPES.PUBLIC_ADMINISTRATION;
        if (isBusinessOrPA && !taxIdBusiness && iva) {
            return {
                taxIdBusiness: iva,
                iva
            };
        }
        return {
            taxIdBusiness,
            iva
        };
    }
}