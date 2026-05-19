/**
 * Created by fabriziocitro on 28/07/25.
 */

import { api, LightningElement, track } from "lwc";
import { withBasePath } from "c/aQP_urlUtils";
import { loadStyle } from "lightning/platformResourceLoader";
import SHARED_STYLES from "@salesforce/resourceUrl/AQP_PC_Style";
import updatePw from "@salesforce/apex/AQP_MyProfileController.updatePw";
import { showLwrToast as showCentralizedToast } from "c/aQP_lwrToastService";
import LABEL_ERROR from "@salesforce/label/c.AQP_PC_Toast_Title_Error";
import LABEL_ERROR_VALIDATION_PWD from "@salesforce/label/c.AQP_PC_Password_validation_error";
import LABEL_SUCCESS from "@salesforce/label/c.AQP_PC_Toast_Title_Success";
import LABEL_PWD_UPDT_SUCCESS from "@salesforce/label/c.AQP_PC_Password_Updt_Success";
import LABEL_PWD_CHANGED_SUCC from "@salesforce/label/c.AQP_PC_Password_changed_successfully";
import LABEL_ERROR_UPDT_PASSWORD from "@salesforce/label/c.AQP_PC_Error_updating_password";
import LABEL_PWD_NOT_MATCH from "@salesforce/label/c.AQP_PC_Passwords_do_not_match";
import LABEL_PWD_NO_MATCH_REQ from "@salesforce/label/c.AQP_PC_Pwd_Not_Meet_Requirements";
import LABEL_CHANGE_PWD from "@salesforce/label/c.AQP_PC_Change_Password";
import LABEL_CHANGE_PWD_DESC from "@salesforce/label/c.AQP_PC_Change_Pwd_Desc";
import LABEL_PWD_MUST_CONTAIN from "@salesforce/label/c.AQP_PC_Your_password_must_contain";
import LABEL_A_DIFFERT_PWD from "@salesforce/label/c.AQP_PC_A_value_different_from_the_previous_password";
import LABEL_AT_LEAST_8 from "@salesforce/label/c.AQP_PC_At_least_8_characters";
import LABEL_AT_LEAST_ONE_UPPER_CASE_AND_ALFAUMERIC from "@salesforce/label/c.AQP_PC_At_least_one_uppercase_and_one_lowercase_alphanumeric_character";
import LABEL_AT_LEAST_ONE_NUMBER from "@salesforce/label/c.AQP_PC_At_least_one_numeric_character";
import LABEL_AT_LEAST_A_SPEC_CHARACTER from "@salesforce/label/c.AQP_PC_At_least_one_special_character_from_the_following";
import LABEL_OLD_PWD from "@salesforce/label/c.AQP_PC_Old_Password";
import LABEL_OLD_PWD_HOLDER from "@salesforce/label/c.AQP_PC_Old_Password_Holder";
import LABEL_NEW_PWD from "@salesforce/label/c.AQP_PC_New_Password";
import LABEL_NEW_PWD_HOLDER from "@salesforce/label/c.AQP_PC_New_Password_Holder";
import LABEL_CONFIRM_NEW_PWD from "@salesforce/label/c.AQP_PC_Confirm_new_password";
import LABEL_CONFIRM_NEW_PWD_HOLDER from "@salesforce/label/c.AQP_PC_Confirm_New_Password_Holder";
import LABEL_SAVE from "@salesforce/label/c.AQP_PC_Documenti_Button_Save";
import LABEL_LOADING from "@salesforce/label/c.AQP_PC_Documenti_Common_Loading";
import LABEL_PWD_FAIL_24_HOURS from "@salesforce/label/c.AQP_PC_PasswordFail24hours";

export default class AQP_PC_ModificaPassword extends LightningElement {
  @api compactMode = false;

  /*
    @track oldPassword = '';
    @track newPassword = '';
    @track confirmPassword = '';

    @track errorMessage = '';
    @track successMessage = '';
    @track specialChar = '!"#$%&\'()*+,-./:;<=>?@[\]^_`{|}';

    // Demo: password reale utente simulata
    userCurrentPassword = 'DemoPa$$1';

    connectedCallback() {
        loadStyle(this, SHARED_STYLES);
    }

    preventSubmit(event) {
        event.preventDefault();
    }

    handleOldPasswordChange(event) {
        this.oldPassword = event.target.value;
        this.errorMessage = '';
        this.successMessage = '';
    }

    handleNewPasswordChange(event) {
        this.newPassword = event.target.value;
        this.errorMessage = '';
        this.successMessage = '';
    }

    handleConfirmPasswordChange(event) {
        this.confirmPassword = event.target.value;
        this.errorMessage = '';
        this.successMessage = '';
    }

    handleSave() {
        this.errorMessage = '';
        this.successMessage = '';

        // Prendo i riferimenti agli input
        const oldPassInput = this.template.querySelector('lightning-input[data-id="oldPass"]');
        const newPassInput = this.template.querySelector('lightning-input[data-id="newPass"]');
        const confirmPassInput = this.template.querySelector('lightning-input[data-id="confirmPass"]');

        // Reset validità
        oldPassInput.setCustomValidity('');
        newPassInput.setCustomValidity('');
        confirmPassInput.setCustomValidity('');
        oldPassInput.reportValidity();
        newPassInput.reportValidity();
        confirmPassInput.reportValidity();

        // Controlli obbligatorietà
        if (!this.oldPassword) {
            const msg = 'La vecchia password è obbligatoria.';
            this.errorMessage = msg;
            oldPassInput.setCustomValidity(msg);
            oldPassInput.reportValidity();
            return;
        }
        if (!this.newPassword) {
            const msg = 'Inserire la nuova password.';
            this.errorMessage = msg;
            newPassInput.setCustomValidity(msg);
            newPassInput.reportValidity();
            return;
        }
        if (!this.confirmPassword) {
            const msg = 'Confermare la nuova password.';
            this.errorMessage = msg;
            confirmPassInput.setCustomValidity(msg);
            confirmPassInput.reportValidity();
            return;
        }

        // Verifica correttezza vecchia password (dummy)
        if (this.oldPassword !== this.userCurrentPassword) {
            const msg = 'Vecchia password errata.';
            this.errorMessage = msg;
            oldPassInput.setCustomValidity(msg);
            oldPassInput.reportValidity();
            return;
        }

        // Controllo nuove password uguali
        if (this.newPassword !== this.confirmPassword) {
            const msg = 'Le nuove password non coincidono.';
            this.errorMessage = msg;
            newPassInput.setCustomValidity(msg);
            confirmPassInput.setCustomValidity(msg);
            newPassInput.reportValidity();
            confirmPassInput.reportValidity();
            return;
        }

        // Check complessità password
        if (this.newPassword === this.oldPassword) {
            const msg = 'La nuova password deve essere diversa dalla vecchia.';
            this.errorMessage = msg;
            newPassInput.setCustomValidity(msg);
            newPassInput.reportValidity();
            return;
        }
        const minLength = 8;
        const containsNumber = /[0-9]/.test(this.newPassword);
        const containsUppercase = /[A-Z]/.test(this.newPassword);
        const containsSymbol = /[\W_]/.test(this.newPassword);
        if (
            this.newPassword.length < minLength
            || !containsNumber
            || !containsUppercase
            || !containsSymbol
        ) {
            const msg = 'La password deve contenere almeno 8 caratteri, una lettera maiuscola, un numero e un simbolo.';
            this.errorMessage = msg;
            newPassInput.setCustomValidity(msg);
            newPassInput.reportValidity();
            return;
        }

        // Tutto apposto
        this.successMessage = 'Password modificata con successo!';
        this.oldPassword = '';
        this.newPassword = '';
        this.confirmPassword = '';

        // Reset validità
        oldPassInput.setCustomValidity('');
        newPassInput.setCustomValidity('');
        confirmPassInput.setCustomValidity('');
        oldPassInput.reportValidity();
        newPassInput.reportValidity();
        confirmPassInput.reportValidity();
    }
    */

  labels = {
    error: LABEL_ERROR,
    pwdValidationErr: LABEL_ERROR_VALIDATION_PWD,
    success: LABEL_SUCCESS,
    pwdUpdtSuccess: LABEL_PWD_UPDT_SUCCESS,
    pwdChangedSucc: LABEL_PWD_CHANGED_SUCC,
    errUpdtPassword: LABEL_ERROR_UPDT_PASSWORD,
    pwdNotMatch: LABEL_PWD_NOT_MATCH,
    pwdNotMatchReq: LABEL_PWD_NO_MATCH_REQ,
    changePwd: LABEL_CHANGE_PWD,
    changePwdDesc: LABEL_CHANGE_PWD_DESC,
    PwdMustContain: LABEL_PWD_MUST_CONTAIN,
    aDiffPw: LABEL_A_DIFFERT_PWD,
    atLeast8: LABEL_AT_LEAST_8,
    atLeastOneUppercaseAndAlfaumeric:
      LABEL_AT_LEAST_ONE_UPPER_CASE_AND_ALFAUMERIC,
    atLeastOneNumber: LABEL_AT_LEAST_ONE_NUMBER,
    atLeastASpecChar: LABEL_AT_LEAST_A_SPEC_CHARACTER,
    oldPwd: LABEL_OLD_PWD,
    oldPwdHolder: LABEL_OLD_PWD_HOLDER,
    newPwd: LABEL_NEW_PWD,
    newPwdHolder: LABEL_NEW_PWD_HOLDER,
    confirmNewPwd: LABEL_CONFIRM_NEW_PWD,
    confirmNewPwdHolder: LABEL_CONFIRM_NEW_PWD_HOLDER,
    save: LABEL_SAVE,
    loading: LABEL_LOADING,
    pwdFail24Hours: LABEL_PWD_FAIL_24_HOURS
  };

  @track pwError = "";
  @track successMessage = "";
  @track isLoadingModPw = false;

  connectedCallback() {
    loadStyle(this, SHARED_STYLES);
  }

  handleUpdatePw() {
    this.isLoadingModPw = true;
    const pwResult = this.validateAndGetData();

    if (!pwResult || !pwResult.isValid) {
      this.isLoadingModPw = false;
      this.showLwrToast(
        this.labels.error,
        this.labels.pwdValidationErr,
        "error"
      );
      return;
    }

    const emailPwData = {
      oldPassword: this.oldPassword, // recupero dall’input
      newPassword: pwResult.data.password,
      confNewPassword: pwResult.data.passwordConfirm
    };

    updatePw({ pwData: emailPwData })
      .then(() => {
        this.isLoadingModPw = false;
        this.showLwrToast(
          this.labels.success,
          this.labels.pwdUpdtSuccess,
          "success"
        );
        this.successMessage = this.labels.pwdChangedSucc;
        setTimeout(() => {
          window.location.href = `${withBasePath("/secur/logout.jsp")}?retUrl=${withBasePath("/it/login")}`;
        }, 2500);
      })
      .catch((error) => {
        this.isLoadingModPw = false;
        console.error("error password update", JSON.stringify(error));
        let message = this.labels.errUpdtPassword;
        if (error?.body && error.body.message) {
          message = error.body.message;
        } else if (error?.message) {
          message = error.message;
        }
        const normalizedMessage = message?.toLowerCase() || "";
        if (
          normalizedMessage.includes(
            "your password cannot be reset at this time"
          ) ||
          normalizedMessage.includes(
            "al momento la password non può essere reimpostata"
          ) ||
          normalizedMessage.includes(
            "al momento la password non puo essere reimpostata"
          )
        ) {
          message = this.labels.pwdFail24Hours;
        }
        this.showLwrToast(this.labels.error, message, "error");
      });
  }

  validateAndGetData() {
    this.pwError = "";
    //const passwordInput = this.template.querySelector('lightning-input[data-id="password"]');
    //const passwordConfirmInput = this.template.querySelector('lightning-input[data-id="passwordConfirm"]');

    //const password = passwordInput.value;
    //const confirm = passwordConfirmInput.value;

    const password = this.password;
    const confirm = this.passwordConfirm;

    if (password !== confirm) {
      this.pwError = this.labels.pwdNotMatch;
      return { isValid: false, message: this.labels.pwdNotMatch };
    }

    if (!this.validatePassword(password)) {
      this.pwError = this.labels.pwdNotMatchReq;
      return { isValid: false, message: this.labels.pwdNotMatchReq };
    }

    return {
      isValid: true,
      data: {
        password: password,
        passwordConfirm: confirm
      }
    };
  }

  get password() {
    return this.template.querySelector('lightning-input[data-id="password"]')
      .value;
  }

  get passwordConfirm() {
    return this.template.querySelector(
      'lightning-input[data-id="passwordConfirm"]'
    ).value;
  }

  get oldPassword() {
    return this.template.querySelector('lightning-input[data-id="oldPass"]')
      .value;
  }

  validatePassword(password) {
    const lengthValid = password.length >= 8;
    const upper = /[A-Z]/.test(password);
    const lower = /[a-z]/.test(password);
    const digit = /[0-9]/.test(password);
    const special = /[\W_]/.test(password);
    return lengthValid && upper && lower && digit && special;
  }

  showLwrToast() {
    showCentralizedToast(this, ...arguments);
    return;
  }
}