/**
 * Created by fabriziocitro on 28/07/25.
 */

import { LightningElement, track, api } from "lwc";
import { withBasePath } from "c/aQP_urlUtils";
import getUserContactData from "@salesforce/apex/AQP_MyProfileController.getUserContactData";
import executeSendOTP from "@salesforce/apex/AQP_OTP_UtilityMethods.executeSendOTP";
import verifyOTP from "@salesforce/apex/AQP_OTP_UtilityMethods.verifyOTP";
import updateEmailData from "@salesforce/apex/AQP_MyProfileController.updateEmailData";
import updateContactAccountData from "@salesforce/apex/AQP_MyProfileController.updateContactAccountData";
import rollbackContactAccountEmail from "@salesforce/apex/AQP_MyProfileController.rollbackContactAccountEmail";
import { showLwrToast as showCentralizedToast } from "c/aQP_lwrToastService";
import LABEL_ERROR from "@salesforce/label/c.AQP_PC_Toast_Title_Error";
import LABEL_NO_CONTACT_ASSOCIATED from "@salesforce/label/c.AQP_PC_Documenti_Msg_NoContact";
import LABEL_IMPOSSIBLE_LOAD from "@salesforce/label/c.AQP_PC_Documenti_Error_LoadData_Prefix";
import LABEL_VALID_EMAIL from "@salesforce/label/c.AQP_PC_AFCons_InputEmailInvalid";
import LABEL_OTP_SEND_ERROR from "@salesforce/label/c.AQP_PC_AFCons_OtpSendError";
import LABEL_EMAIL_OTP from "@salesforce/label/c.AQP_PC_AFCons_OtpEmailRequired";
import LABEL_EMAIL_VERIFIED from "@salesforce/label/c.AQP_PC_BollWeb_Otp_Email_Verificata_Success";
import LABEL_INVALID_OTP from "@salesforce/label/c.AQP_PC_AFCons_OtpInvalid";
import LABEL_VERIFICATION_ERROR from "@salesforce/label/c.AQP_PC_OTP_Verify_Error";
import LABEL_FIELD_REQUIRED from "@salesforce/label/c.AQP_PC_Field_Required";
import LABEL_EMAIL_OTP_SEND from "@salesforce/label/c.AQP_PC_AFCons_OtpEmailSent";
import LABEL_EMAIL_MATCH from "@salesforce/label/c.AQP_PC_Email_Address_Match";
import LABEL_SUCCESS from "@salesforce/label/c.AQP_PC_Toast_Title_Success";
import LABEL_NEW_OTP_CODE_SENT from "@salesforce/label/c.AQP_PC_ANewOTPCodeHasBeenSent";
import LABEL_SAVE_FALIED from "@salesforce/label/c.AQP_PC_Documenti_Error_Save_Failed";
import LABEL_OTP_SEND_FAILED from "@salesforce/label/c.AQP_PC_OTPSendingFailed";
import LABEL_EMAIL_UPDT_SUCC from "@salesforce/label/c.AQP_PC_Email_updated_successfully";
import LABEL_ROLLBACK_COMPLETED from "@salesforce/label/c.AQP_PC_Rollback_completed";
import LABEL_UNABLE_SAVE from "@salesforce/label/c.AQP_PC_Documenti_Error_Save_Prefix";
import LABEL_UNABLE_RESTORE from "@salesforce/label/c.AQP_PC_Unable_to_restore_data";
import LABEL_UNKNOW_ERROR from "@salesforce/label/c.AQP_PC_Documenti_Error_Unknown";
import LABEL_LOADING from "@salesforce/label/c.AQP_PC_Documenti_Common_Loading";
import LABEL_EMAIL from "@salesforce/label/c.AQP_PC_RecordDetail_Label_Email";
import LABEL_UPDT_EMAIL from "@salesforce/label/c.AQP_PC_Update_your_email";
import LABEL_EMAIL_ADDRESS from "@salesforce/label/c.AQP_PC_Email_Address";
import LABEL_CONFIRM_EMAIL_ADDRESS from "@salesforce/label/c.AQP_PC_Confirm_Email_Address";
import LABEL_ENTER_OTP from "@salesforce/label/c.AQP_PC_Label_Otp_Input";
import LABEL_CONFIRM from "@salesforce/label/c.AQP_AssociaBP_Button_Confirm";
import LABEL_SAVE from "@salesforce/label/c.AQP_PC_Documenti_Button_Save";
import LABEL_CANCEL_CLOSE from "@salesforce/label/c.AQP_PC_AFCons_CancelClose";
import LABEL_CONFIRM_EMAIL_CHANGE from "@salesforce/label/c.AQP_PC_Confirm_Email_Change";
import LABEL_CANCEL_BUTTON from "@salesforce/label/c.AQP_PC_Cancel_Button";
import LABEL_DESC_CONFIRM_EMAIL_CHANGE from "@salesforce/label/c.AQP_PC_Desc_Confirm_Change_Email";
//import { loadStyle } from 'lightning/platformResourceLoader';
//import SHARED_STYLES from '@salesforce/resourceUrl/AQP_PC_Style';

export default class AQP_PC_ModificaEmail extends LightningElement {
  /*
    @track email = '';
    @track emailOtp = '';
    @track showEmailOtpSection = false;
    @track successMessage = ''
    @track emailError = ''; 
    @track otpError = '';
    @track emailOtpSentMsg = '';
    @track emailOtpSending = false;

    // Consensi
    @track marketingConsent = '';
    @track thirdPartyConsent = '';

    marketingConsentOptions = [
        { label: 'Rilascio il Consenso', value: 'allow' },
        { label: 'Nego il Consenso', value: 'deny' }
    ];
    thirdPartyConsentOptions = [
        { label: 'Rilascio il Consenso', value: 'allow' },
        { label: 'Nego il Consenso', value: 'deny' }
    ];

    preventSubmit(event) {
        event.preventDefault();
    }

    handleEmailChange(event) {
        this.email = event.target.value;
        this.emailError = '';
        // Se cambia email nascondo OTP e resetto
        this.showEmailOtpSection = false;
        this.emailOtp = '';
        this.otpError = '';
        this.emailOtpSentMsg = '';
    }

    async sendEmailOtp() {
        this.emailError = '';
        this.otpError = '';
        this.emailOtpSentMsg = '';

        if (!this.validateEmail(this.email)) {
            this.emailError = 'Inserire un indirizzo email valido';
            return;
        }
        this.emailOtpSending = true;
        try {
            // await sendVerificationCode({ email: this.email });
            // Simulazione asincrona finta, da sostituire con chiamata reale
            await new Promise(res => setTimeout(res, 700));
            this.emailOtpSentMsg = 'Codice di verifica inviato! Controlla la tua casella email.';
            this.showEmailOtpSection = true;
        } catch (error) {
            this.emailError = 'Errore durante l\'invio del codice. Riprova.';
        }
        this.emailOtpSending = false;
    }

    handleEmailOtpChange(event) {
        this.emailOtp = event.target.value;
        this.otpError = '';
    }

    async verifyEmailOtp() {
        this.otpError = '';

        if (!this.emailOtp || this.emailOtp.length < 4) {
            this.otpError = 'Inserire il codice OTP ricevuto via Email.';
            return;
        }

        try {
            // const result = await verifyEmailOtp({ email: this.email, code: this.emailOtp });
            // Simulazione verifica OTP
            await new Promise(res => setTimeout(res, 500));
            const result = false; // simulazione

            if (result === true) {
                this.successMessage = 'Email verificata con successo!';
                this.showEmailOtpSection = false;
                this.emailOtp = '';
                this.emailOtpSentMsg = '';
            } else {
                this.otpError = 'Codice OTP non valido o scaduto.';
            }
        } catch (error) {
            this.otpError = 'Errore di verifica. Riprova.';
        }
    }


    handleMarketingConsentChange(event) {
        this.marketingConsent = event.detail.value;
    }

    handleThirdPartyConsentChange(event) {
        this.thirdPartyConsent = event.detail.value;
    }

    validateEmail(email) {
        const re = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
        return re.test(email);
    }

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
  labels = {
    error: LABEL_ERROR,
    noContact: LABEL_NO_CONTACT_ASSOCIATED,
    impossibleLoad: LABEL_IMPOSSIBLE_LOAD,
    validEmail: LABEL_VALID_EMAIL,
    otpSendError: LABEL_OTP_SEND_ERROR,
    emailOtp: LABEL_EMAIL_OTP,
    emailVerified: LABEL_EMAIL_VERIFIED,
    invalidOtp: LABEL_INVALID_OTP,
    verifyErr: LABEL_VERIFICATION_ERROR,
    fieldRequired: LABEL_FIELD_REQUIRED,
    emailOtpSend: LABEL_EMAIL_OTP_SEND,
    emailMatch: LABEL_EMAIL_MATCH,
    success: LABEL_SUCCESS,
    newOtpSent: LABEL_NEW_OTP_CODE_SENT,
    saveFalied: LABEL_SAVE_FALIED,
    otpSendFailed: LABEL_OTP_SEND_FAILED,
    emailUpdtSucc: LABEL_EMAIL_UPDT_SUCC,
    rollbackComplete: LABEL_ROLLBACK_COMPLETED,
    unableSave: LABEL_UNABLE_SAVE,
    unableRestore: LABEL_UNABLE_RESTORE,
    unknowErr: LABEL_UNKNOW_ERROR,
    loading: LABEL_LOADING,
    email: LABEL_EMAIL,
    updtEmail: LABEL_UPDT_EMAIL,
    emailAddress: LABEL_EMAIL_ADDRESS,
    confirmEmailAddress: LABEL_CONFIRM_EMAIL_ADDRESS,
    enterOtp: LABEL_ENTER_OTP,
    confirmButton: LABEL_CONFIRM,
    save: LABEL_SAVE,
    cancelClose: LABEL_CANCEL_CLOSE,
    confirmEmailChange: LABEL_CONFIRM_EMAIL_CHANGE,
    cancelButton: LABEL_CANCEL_BUTTON,
    descConfirmEmailChange: LABEL_DESC_CONFIRM_EMAIL_CHANGE
  };

  showModalSave = false;

  @track otpError = "";
  @track email = "";
  @track email2 = "";
  @track emailMemo = "";
  @track emailOtp = "";
  @track showEmailOtpSection = false;
  @track successMessage = "";
  @track emailError = "";
  @track emailError2 = "";
  @track otpEmailError = "";
  @track emailOtpSentMsg = "";
  @track emailValidated = false;
  parametriToSendBE = [];
  @track OTPnumber = "";
  @track isOTPEmailBTNDisabled = false;
  @track isResend = false;
  @track isSaveDisabledVerify = false;
  @track areEmailInputsDisabled = false;
  @track emailTouched = false;
  @track email2Touched = false;
  @api emailData;
  @api compactMode = false;
  @track isLoading = true;
  hasInitializedFormState = false;

  connectedCallback() {
    if (this.emailData && Object.keys(this.emailData).length > 0) {
      this.email = this.emailData.Email;
      this.emailMemo = this.emailData.Email;
      this.emailValidated = true;
      console.log("setEmail from emailData: " + this.email);
      this.isLoading = false;
    } else {
      console.log("Call loadContactData");
      this.loadContactData();
    }
    //loadStyle(this, SHARED_STYLES);
    //this.loadContactData();
  }

  renderedCallback() {
    if (this.hasInitializedFormState || this.isLoading) {
      return;
    }

    this.hasInitializedFormState = true;
    this.syncFormState();
  }

  /*
    setEmail(data) {
        this.email = data.Email || '';
        this.emailMemo = data.Email || '';
    }
    */

  async loadContactData() {
    try {
      const result = await getUserContactData();
      if (result) {
        this.email = result.Email;
        this.emailMemo = result.Email;
        this.emailValidated = true;
        this.syncFormState();
        this.dispatchEvent(new CustomEvent("emailupdated", { detail: result }));
      } else {
        this.showLwrToast("Info", this.labels.noContact, "info");
      }
      this.isLoading = false;
    } catch (error) {
      console.error("Errore recupero contact:", error);
      const msg =
        error?.body?.message || error?.message || this.labels.unknowErr;
      this.showLwrToast(
        this.labels.error,
        this.labels.impossibleLoad + msg,
        "error"
      );
      this.isLoading = false;
    }
  }

  get isSaveDisabled() {
    return !this.isSaveDisabledVerify;
  }

  get normalizedEmail() {
    return (this.email || "").trim().toLowerCase();
  }

  get normalizedConfirmEmail() {
    return (this.email2 || "").trim().toLowerCase();
  }

  get hasEmailChanged() {
    return this.normalizedEmail !== (this.emailMemo || "").trim().toLowerCase();
  }

  get emailsAreFilled() {
    return this.normalizedEmail !== "" && this.normalizedConfirmEmail !== "";
  }

  get emailsMatch() {
    return (
      this.emailsAreFilled &&
      this.normalizedEmail === this.normalizedConfirmEmail
    );
  }

  get canSendOtp() {
    return (
      this.hasEmailChanged &&
      this.emailsMatch &&
      this.validateEmail(this.normalizedEmail) &&
      !this.areEmailInputsDisabled
    );
  }

  handleEmailChange(event) {
    this.emailTouched = true;
    var inp = this.template.querySelector(`[data-id="email"]`);
    inp.setCustomValidity("");
    inp.reportValidity();
    this.email = event.target.value;
    this.emailError = "";
    this.emailError2 = "";
    this.resetOtpState();
    this.emailValidated = !this.hasEmailChanged;
    this.syncFormState();
  }

  handleEmailChange2(event) {
    this.email2Touched = true;
    var inp = this.template.querySelector(`[data-id="email2"]`);
    inp.setCustomValidity("");
    inp.reportValidity();
    this.email2 = event.target.value;
    this.emailError = "";
    this.emailError2 = "";
    this.resetOtpState();
    this.emailValidated = !this.hasEmailChanged;
    this.syncFormState();
  }

  preventSubmit(event) {
    event.preventDefault();
  }

  handleEmailBlur() {
    this.emailTouched = true;
    this.validateFields({ showErrors: true });
  }

  handleEmail2Blur() {
    this.email2Touched = true;
    this.validateFields({ showErrors: true });
  }

  reSendEmailOtp() {
    this.isResend = true;
    this.sendEmailOtp();
  }

  sendEmailOtp() {
    this.isLoading = true;
    this.emailError = "";
    this.emailError2 = "";
    this.otpEmailError = "";
    this.emailOtpSentMsg = "";
    this.successMessage = "";

    if (!this.canSendOtp) {
      if (!this.validateEmail(this.normalizedEmail)) {
        this.emailError = this.labels.validEmail;
      } else if (!this.emailsAreFilled) {
        this.emailError = this.labels.fieldRequired;
        this.emailError2 = this.labels.fieldRequired;
      } else if (!this.emailsMatch) {
        this.emailError2 = this.labels.emailMatch;
      }
      this.validateFields({ showErrors: true });
      this.isLoading = false;
      return;
    }

    if (!this.validateEmail(this.email)) {
      this.emailError = this.labels.validEmail;
      this.isLoading = false;
      return;
    }

    try {
      // await sendVerificationCode({ email: this.email });
      // Simulazione asincrona finta, da sostituire con chiamata reale
      //await new Promise(res => setTimeout(res, 700));
      this.handleClickOtp("isEmail");
      //this.phoneOtpSentMsg = 'Codice di verifica inviato via SMS!';
      //this.showPhoneOtpSection = true;
    } catch (error) {
      this.emailError = this.labels.otpSendError;
    }
    //this.isLoading = false;
  }

  handleEmailOtpChange(event) {
    this.emailOtp = event.target.value;
    this.otpError = "";
  }

  async verifyEmailOtp() {
    this.isLoading = true;
    this.otpEmailError = "";

    if (!this.emailOtp || this.emailOtp.length < 5) {
      this.isLoading = false;
      this.otpEmailError = this.labels.emailOtp;
      return;
    }

    try {
      // const result = await verifyEmailOtp({ email: this.email, code: this.emailOtp });
      // Simulazione verifica OTP
      //await new Promise(res => setTimeout(res, 500));
      //const result = true; // simulazione
      const result = await verifyOTP({
        riferimento: this.email, // Email a cui era stato inviato l'OTP
        otpInserito: this.emailOtp // Codice OTP inserito dall'utente
      });

      if (result === true) {
        this.successMessage = this.labels.emailVerified;
        this.showEmailOtpSection = false;
        this.emailOtp = "";
        this.emailOtpSentMsg = "";
        this.emailValidated = true;
        this.validateFields({ showErrors: true });
        await this.performSave();
      } else {
        this.isLoading = false;
        this.otpEmailError = this.labels.invalidOtp;
      }
    } catch (error) {
      this.isLoading = false;
      this.otpEmailError = this.labels.verifyErr;
    }
  }

  validateEmail(email) {
    const re = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    return re.test(email);
  }

  validateFields(options = {}) {
    const showErrors = options.showErrors !== false;
    const inputs = this.template.querySelectorAll(
      "lightning-input, lightning-combobox"
    );

    if (!inputs.length) {
      this.allRequiredFieldsValid = false;
      this.isSaveDisabledVerify = false;
      return false;
    }

    let isValid = true;

    inputs.forEach((input) => {
      const isRequired = input.required;
      const isDisabled = input.disabled;
      const value = input.value;
      const fieldId = input.dataset?.id;
      const isTouched =
        fieldId === "email"
          ? this.emailTouched
          : fieldId === "email2"
            ? this.email2Touched
            : true;

      input.setCustomValidity("");

      if (isRequired && !isDisabled && (!value || value.trim() === "")) {
        isValid = false;
        if (showErrors && isTouched) {
          input.setCustomValidity(this.labels.fieldRequired);
        }
      }

      if (showErrors) {
        input.reportValidity();
      }
    });

    this.allRequiredFieldsValid = isValid;

    console.log("All required fields valid:", this.allRequiredFieldsValid);

    if (
      this.emailsAreFilled &&
      this.normalizedEmail !== this.normalizedConfirmEmail &&
      isValid
    ) {
      var inp = this.template.querySelector(`[data-id="email2"]`);
      if (inp) {
        inp.setCustomValidity(this.labels.emailMatch);
        if (showErrors) {
          inp.reportValidity();
        }
      }
      this.emailError2 = this.labels.emailMatch;
      isValid = false;
    } else {
      this.emailError2 = "";
    }

    const canProceed = isValid && this.emailValidated && this.hasEmailChanged;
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
    return isValid;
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
    if (tipoInvio === "isEmail" && this.email) {
      this.parametriToSendBE[1] = this.email;
      //this.parametriToSendBE[2] = this.phone;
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
          if (tipoInvio === "isEmail") {
            this.emailOtpSentMsg = this.labels.emailOtpSend;
            this.showEmailOtpSection = true;
            this.isOTPEmailBTNDisabled = true;
            this.areEmailInputsDisabled = true;
          }
          if (this.isResend) {
            this.showLwrToast(
              this.labels.success,
              this.labels.newOtpSent,
              "success"
            );
          }
        } else {
          console.log("Invio OTP non riuscito");
          const msg = this.labels.otpSendFailed;
          this.showLwrToast(this.labels.error, msg, "error");
        }
        this.isLoading = false;
        this.isResend = false;
      })
      .catch((err) => {
        //this.phoneOtpSentMsg = '';
        console.error("Errore invio OTP:", err);
        const msg = err?.body?.message || this.labels.otpSendError;
        this.showLwrToast(this.labels.error, msg, "error");
        this.isLoading = false;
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
    

    async handleSave() {
        try {
            const emailChanged = this.email !== this.emailMemo;

            if (emailChanged && !this.emailValidated) {
                this.showLwrToast(
                    'Errore',
                    'Il nuovo indirizzo email deve essere verificato tramite OTP prima di procedere con il salvataggio.',
                    'error'
                );
                return;
            }

            const payload = {
                email: this.email
            };

            const updatedEmail = await updateContactAccountData({ data: payload });

            if (updatedEmail) {
                this.showLwrToast('Successo', 'Email aggiornata correttamente!', 'success');

                this.email = updatedEmail.Email || '';
                this.emailMemo = updatedEmail.Email || '';

                this.emailValidated = true;
            } else {
                this.showLwrToast('Errore', 'Salvataggio non riuscito.', 'error');
            }
        } catch (error) {
            console.error('Errore in handleSave:', error);
            const msg = error?.body?.message || error?.message || 'Errore sconosciuto';
            this.showLwrToast('Errore', 'Impossibile salvare i dati: ' + msg, 'error');
        }
    }
    */

  chiudiModalSave() {
    this.showModalSave = false;
  }

  handleSave() {
    this.emailTouched = true;
    this.email2Touched = true;
    const validate = this.validateFields({ showErrors: true });
    if (!validate) {
      return;
    }
    this.showModalSave = true;
  }

  async performSave() {
    try {
      const validate = this.validateFields({ showErrors: true });
      if (!validate) {
        this.isLoading = false;
        return;
      }

      this.isLoading = true;

      const payload = { Email: this.email };

      //update Contact + Account
      const updatedContact = await updateContactAccountData({ data: payload });
      this.showModalSave = false;
      if (!updatedContact) {
        this.showLwrToast(this.labels.error, this.labels.saveFalied, "error");
        this.isLoading = false;
        return;
      }

      //update User (se fallisce eseguo rollback)
      try {
        await updateEmailData({ data: payload });

        this.dispatchEvent(
          new CustomEvent("emailupdated", { detail: payload })
        );
        this.showLwrToast(
          this.labels.success,
          this.labels.emailUpdtSucc,
          "success"
        );

        // Redirect login dopo breve attesa
        setTimeout(() => {
          window.location.href = `${withBasePath("/secur/logout.jsp")}?retUrl=${withBasePath("/it/login")}`;
        }, 2500);
      } catch (errorUser) {
        console.error("Errore in updateUser:", errorUser);
        const msgUser =
          errorUser?.body?.message ||
          errorUser?.message ||
          this.labels.unknowErr;

        // Rollback Contact + Account
        try {
          const payloadRollback = { emailMemo: this.emailMemo };
          await rollbackContactAccountEmail({ dataRollback: payloadRollback });
          this.showLwrToast(
            this.labels.error,
            this.labels.rollbackComplete + msgUser,
            "error"
          );
        } catch (errorRollback) {
          console.error("Errore rollback:", errorRollback);
          const msgRollback =
            errorRollback?.body?.message ||
            errorRollback?.message ||
            this.labels.unknowErr;
          this.showLwrToast(
            "Errore critico",
            this.labels.unableRestore + msgRollback,
            "error"
          );
        }
      }
      this.isLoading = false;
    } catch (error) {
      console.error("Errore in handleSave:", error);
      const msg =
        error?.body?.message || error?.message || this.labels.unknowErr;
      this.isLoading = false;
      this.showLwrToast(
        this.labels.error,
        this.labels.unableSave + msg,
        "error"
      );
    }
  }

  resetOtpState() {
    this.showEmailOtpSection = false;
    this.emailOtp = "";
    this.otpEmailError = "";
    this.emailOtpSentMsg = "";
    this.successMessage = "";
    this.isResend = false;
    this.areEmailInputsDisabled = false;
  }

  syncFormState() {
    this.isOTPEmailBTNDisabled = !this.canSendOtp;
    this.validateFields({ showErrors: false });
  }

  showLwrToast() {
    showCentralizedToast(this, ...arguments);
    return;
  }
}