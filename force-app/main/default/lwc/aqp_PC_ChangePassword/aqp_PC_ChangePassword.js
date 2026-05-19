import { LightningElement, track } from "lwc";
import { NavigationMixin } from "lightning/navigation";
import { loadStyle } from "lightning/platformResourceLoader";
import SHARED_STYLES from "@salesforce/resourceUrl/AQP_PC_Style";
import changePassword from "@salesforce/apex/AQP_PC_ChangePasswordController.changePassword";

import LABEL_CHANGE_PWD from "@salesforce/label/c.AQP_PC_Change_Password";
import LABEL_NEW_PWD from "@salesforce/label/c.AQP_PC_New_Password";
import LABEL_CONFIRM_NEW_PWD from "@salesforce/label/c.AQP_PC_Confirm_new_password";
import LABEL_SAVE from "@salesforce/label/c.AQP_PC_Documenti_Button_Save";
import LABEL_PWD_CHANGED_SUCC from "@salesforce/label/c.AQP_PC_Password_changed_successfully";
import LABEL_PWD_NOT_MATCH from "@salesforce/label/c.AQP_PC_Passwords_do_not_match";
import LABEL_PWD_NO_MATCH_REQ from "@salesforce/label/c.AQP_PC_Pwd_Not_Meet_Requirements";
import LABEL_ERROR_UPDT_PASSWORD from "@salesforce/label/c.AQP_PC_Error_updating_password";
import LABEL_PWD_MUST_CONTAIN from "@salesforce/label/c.AQP_PC_Your_password_must_contain";
import LABEL_AT_LEAST_8 from "@salesforce/label/c.AQP_PC_At_least_8_characters";
import LABEL_AT_LEAST_ONE_UPPER_CASE_AND_ALFAUMERIC from "@salesforce/label/c.AQP_PC_At_least_one_uppercase_and_one_lowercase_alphanumeric_character";
import LABEL_AT_LEAST_ONE_NUMBER from "@salesforce/label/c.AQP_PC_At_least_one_numeric_character";
import LABEL_AT_LEAST_A_SPEC_CHARACTER from "@salesforce/label/c.AQP_PC_At_least_one_special_character_from_the_following";
import LABEL_LOADING from "@salesforce/label/c.AQP_PC_Documenti_Common_Loading";

export default class AQP_PC_ChangePassword extends NavigationMixin(LightningElement) {
    @track errorMessage = null;
    @track successMessage = null;
    @track isSubmitDisabled = true;
    @track isLoading = false;

    newPassword = "";
    confirmPassword = "";
    specialChar = '!"#$%&\'()*+,-./:;<=>?@[\\]^_`{|}';

    labels = {
        pageTitle: LABEL_CHANGE_PWD,
        newPasswordLabel: LABEL_NEW_PWD,
        confirmPasswordLabel: LABEL_CONFIRM_NEW_PWD,
        submitLabel: LABEL_SAVE,
        successMessage: LABEL_PWD_CHANGED_SUCC,
        errorMismatch: LABEL_PWD_NOT_MATCH,
        errorValidation: LABEL_PWD_NO_MATCH_REQ,
        errorGeneric: LABEL_ERROR_UPDT_PASSWORD,
        passwordRequirements: LABEL_PWD_MUST_CONTAIN,
        atLeast8: LABEL_AT_LEAST_8,
        atLeastOneUppercaseAndAlfaumeric: LABEL_AT_LEAST_ONE_UPPER_CASE_AND_ALFAUMERIC,
        atLeastOneNumber: LABEL_AT_LEAST_ONE_NUMBER,
        atLeastASpecChar: LABEL_AT_LEAST_A_SPEC_CHARACTER,
        loading: LABEL_LOADING
    };

    connectedCallback() {
        loadStyle(this, SHARED_STYLES);
        const { expid, c } = this.urlParams;
        if (!expid || !c) {
            this.errorMessage = "Link non valido o scaduto. Richiedi un nuovo reset password.";
            this.isSubmitDisabled = true;
        }
    }

    get urlParams() {
        const params = new URLSearchParams(window.location.search);
        return {
            expid: params.get("expid") || "",
            c: params.get("c") || ""
        };
    }

    handleChange(event) {
        const fieldId = event.target.dataset.id;
        if (fieldId === "newPassword") {
            this.newPassword = event.target.value;
        } else if (fieldId === "confirmPassword") {
            this.confirmPassword = event.target.value;
        }
        this.validateFields();
    }

    validateFields() {
        const newPwdInput = this.template.querySelector('[data-id="newPassword"]');
        const confirmPwdInput = this.template.querySelector('[data-id="confirmPassword"]');
        if (!newPwdInput || !confirmPwdInput) {
            return;
        }

        let isValid = true;

        newPwdInput.setCustomValidity("");
        confirmPwdInput.setCustomValidity("");

        if (!this.newPassword || !this.confirmPassword) {
            isValid = false;
        }

        if (this.newPassword && this.confirmPassword && this.newPassword !== this.confirmPassword) {
            confirmPwdInput.setCustomValidity(this.labels.errorMismatch);
            isValid = false;
        }

        if (this.newPassword && !this.validatePassword(this.newPassword)) {
            newPwdInput.setCustomValidity(this.labels.errorValidation);
            isValid = false;
        }

        newPwdInput.reportValidity();
        confirmPwdInput.reportValidity();
        this.isSubmitDisabled = !isValid;
    }

    validatePassword(password) {
        return password.length >= 8 &&
            /[A-Z]/.test(password) &&
            /[a-z]/.test(password) &&
            /[0-9]/.test(password) &&
            /[\W_]/.test(password);
    }

    handleSubmit() {
        this.validateFields();
        if (this.isSubmitDisabled) {
            return;
        }

        const { expid, c } = this.urlParams;
        if (!expid || !c) {
            this.errorMessage = "Link non valido o scaduto. Richiedi un nuovo reset password.";
            return;
        }

        this.errorMessage = null;
        this.successMessage = null;
        this.isLoading = true;
        this.isSubmitDisabled = true;

        changePassword({
            newPassword: this.newPassword,
            confirmPassword: this.confirmPassword,
            expId: expid,
            oldPassword: c
        })
            .then(() => {
                this.successMessage = this.labels.successMessage;
                this.isLoading = false;
                window.setTimeout(() => {
                    this.goHome();
                }, 2000);
            })
            .catch((error) => {
                this.isLoading = false;
                this.isSubmitDisabled = false;
                this.errorMessage = error?.body?.message || error?.message || this.labels.errorGeneric;
            });
    }

    goHome() {
        try {
            this[NavigationMixin.Navigate]({
                type: "comm__namedPage",
                attributes: { name: "Home" }
            });
        } catch (e) {
            window.location.href = "/";
        }
    }
}