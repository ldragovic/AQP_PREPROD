import { LightningElement, track, api } from "lwc";
import { withBasePath } from "c/aQP_urlUtils";
import REG_COMPLETE_LABEL from "@salesforce/label/c.AQP_PC_RegComplete";
import NEXT_LABEL from "@salesforce/label/c.AQP_PC_Next";
import BACK_LABEL from "@salesforce/label/c.AQP_PC_Back";
import INFO_PRIVACY_LABEL from "@salesforce/label/c.AQP_PC_Info_Privacy";
import PROFILE_SELECTION_LABEL from "@salesforce/label/c.AQP_PC_ProfileSelection";
import REGISTRATION_REQ_LABEL from "@salesforce/label/c.AQP_PC_RegistrationReq";
import PERSONAL_DATA_LABEL from "@salesforce/label/c.AQP_PC_Personal_Data";
import VERIFY_CONTACTS_LABEL from "@salesforce/label/c.AQP_PC_VerifyContacts";
import CREATE_PASSWORD_LABEL from "@salesforce/label/c.AQP_PC_CreatePassword";
import createUserFromRegistration from "@salesforce/apex/AQP_RegistrationWizardController.createUserFromRegistration";
//import checkExistingEmail from '@salesforce/apex/AQP_RegistrationWizardController.checkExistingEmail';
import checkExistingFiscalData from "@salesforce/apex/AQP_RegistrationWizardController.checkExistingFiscalData";
import CheckFiscalCode from "@salesforce/apex/AQP_RegistrationWizardController.checkCF";
import isUserLoggedIn from "@salesforce/apex/AQP_RegistrationWizardController.isUserLoggedIn";
import checkPIVA from "@salesforce/apex/AQP_Partita_IVA_check.chechPIVA";
import LABEL_SPINNER_TITLE from "@salesforce/label/c.AQP_PC_Spinner_Title";
import LABEL_SPINNER_MESSAGE from "@salesforce/label/c.AQP_PC_Spinner_Message";
import LABEL_TOAST_TITLE_ERROR from "@salesforce/label/c.AQP_PC_Toast_Title_Error";
import LABEL_CHECK_USER_ERROR from "@salesforce/label/c.AQP_PC_CredentialRecovery_Error_UserCheck";
import LABEL_PW_UPDATE_ERROR from "@salesforce/label/c.AQP_PC_CredentialRecovery_PwUpdateError";
import LABEL_CF_INVALID from "@salesforce/label/c.AQP_PC_BonusIdrico_Msg_CF_Invalid";
import LABEL_CF_INVALID_CONTINUE from "@salesforce/label/c.AQP_PC_Registration_CF_Invalid_Continue";
import LABEL_CF_FOREIGN_INVALID_CONTINUE from "@salesforce/label/c.AQP_PC_Registration_CF_Foreign_Invalid_Continue";
import LABEL_CF_BUSINESS_INVALID_CONTINUE from "@salesforce/label/c.AQP_PC_Registration_CF_Business_Invalid_Continue";
import LABEL_CF_BUSINESS_FOREIGN_INVALID_CONTINUE from "@salesforce/label/c.AQP_PC_Registration_CF_Business_Foreign_Invalid_Continue";
import LABEL_CF_BUSINESS_CHECK_ERROR from "@salesforce/label/c.AQP_PC_Registration_CF_Business_Check_Error";
import LABEL_PIVA_INVALID_CONTINUE from "@salesforce/label/c.AQP_PC_Registration_PIVA_Invalid_Continue";
import LABEL_PIVA_FOREIGN_INVALID_CONTINUE from "@salesforce/label/c.AQP_PC_Registration_PIVA_Foreign_Invalid_Continue";
import LABEL_PIVA_CHECK_ERROR from "@salesforce/label/c.AQP_PC_Registration_PIVA_Check_Error";
import LABEL_CF_BUSINESS_INVALID_FIELD from "@salesforce/label/c.AQP_PC_Registration_CF_Business_Invalid_Field";
import LABEL_PIVA_INVALID_FIELD from "@salesforce/label/c.AQP_PC_Registration_PIVA_Invalid_Field";
import LABEL_FISCALDATA_ALREADY_EXISTS from "@salesforce/label/c.AQP_PC_Registration_FiscalData_AlreadyExists";
import LABEL_FISCALDATA_CHECK_ERROR from "@salesforce/label/c.AQP_PC_Registration_FiscalData_Check_Error";
import LABEL_PW_VALIDATION_GENERIC_ERROR from "@salesforce/label/c.AQP_PC_Registration_Password_Validation_Generic_Error";
import LABEL_PROFILE_DESCRIPTION_PRIVATE from "@salesforce/label/c.AQP_PC_Registrazione_Descrizione_Privato";
import LABEL_PROFILE_DESCRIPTION_BUSINESS from "@salesforce/label/c.AQP_PC_Registrazione_Descrizione_Azienda";
import LABEL_PROFILE_DESCRIPTION_BUILDING_MANAGER from "@salesforce/label/c.AQP_PC_Registrazione_Descrizione_Condominio";
import LABEL_PROFILE_DESCRIPTION_PA from "@salesforce/label/c.AQP_PC_Registrazione_Descrizione_PA";
//import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { showLwrToast as showCentralizedToast } from "c/aQP_lwrToastService";

const PROFILE_TYPES = Object.freeze({
  PRIVATE: "Persona Fisica",
  BUSINESS: "Impresa",
  BUILDING_MANAGER: "Amm. di Condominio",
  PUBLIC_ADMINISTRATION: "P.A."
});

export default class AQP_PC_RegistrationContainer extends LightningElement {
  @track currentStep = 1;
  @track esitoReg = false;
  @api maxHeight;
  profileType = "";
  profileLabel = "";
  @track userData = {};
  @track regData = {};
  @track contactsData = {};
  @track isNextDisabledVerify = false;
  @track isNext = false;
  @track isValidPiva = true;
  @track isValidFiscalData = true;
  //@track isValidUsername = true;
  @track isValidCF = true;
  @track isValidCFBusiness = true;
  @track isLoadingReg = false;
  @track isLoadingNext = false;
  companyTaxOrVatRequiredMessage =
    "Inserire Codice Fiscale Impresa oppure Partita IVA.";
  isAutoAdvancingProfile = false;

  labels = {
    spinnerMessage: LABEL_SPINNER_MESSAGE,
    spinnerTitle: LABEL_SPINNER_TITLE,
    toastTitleError: LABEL_TOAST_TITLE_ERROR,
    checkUserError: LABEL_CHECK_USER_ERROR,
    passwordUpdateError: LABEL_PW_UPDATE_ERROR,
    passwordValidationGenericError: LABEL_PW_VALIDATION_GENERIC_ERROR,
    cfInvalid: LABEL_CF_INVALID,
    cfInvalidContinue: LABEL_CF_INVALID_CONTINUE,
    cfForeignInvalidContinue: LABEL_CF_FOREIGN_INVALID_CONTINUE,
    cfBusinessInvalidContinue: LABEL_CF_BUSINESS_INVALID_CONTINUE,
    cfBusinessForeignInvalidContinue:
      LABEL_CF_BUSINESS_FOREIGN_INVALID_CONTINUE,
    cfBusinessCheckError: LABEL_CF_BUSINESS_CHECK_ERROR,
    pivaInvalidContinue: LABEL_PIVA_INVALID_CONTINUE,
    pivaForeignInvalidContinue: LABEL_PIVA_FOREIGN_INVALID_CONTINUE,
    pivaCheckError: LABEL_PIVA_CHECK_ERROR,
    cfBusinessInvalidField: LABEL_CF_BUSINESS_INVALID_FIELD,
    pivaInvalidField: LABEL_PIVA_INVALID_FIELD,
    fiscalDataAlreadyExists: LABEL_FISCALDATA_ALREADY_EXISTS,
    fiscalDataCheckError: LABEL_FISCALDATA_CHECK_ERROR,
    profileDescriptionPrivate: LABEL_PROFILE_DESCRIPTION_PRIVATE,
    profileDescriptionBusiness: LABEL_PROFILE_DESCRIPTION_BUSINESS,
    profileDescriptionBuildingManager:
      LABEL_PROFILE_DESCRIPTION_BUILDING_MANAGER,
    profileDescriptionPa: LABEL_PROFILE_DESCRIPTION_PA,
    regCompleteLabel: REG_COMPLETE_LABEL,
    nextLabel: NEXT_LABEL,
    backLabel: BACK_LABEL,
    infoPrivacyLabel: INFO_PRIVACY_LABEL,
    profileSelectionLabel: PROFILE_SELECTION_LABEL,
    registrationReqLabel: REGISTRATION_REQ_LABEL,
    personalDataLabel: PERSONAL_DATA_LABEL,
    verifyContactsLabel: VERIFY_CONTACTS_LABEL,
    createPasswordLabel: CREATE_PASSWORD_LABEL
  };

  spinnerMessage = this.labels.spinnerMessage;
  spinnerTitle = this.labels.spinnerTitle;
  regCompleteLabel = this.labels.regCompleteLabel;
  nextLabel = this.labels.nextLabel;
  backLabel = this.labels.backLabel;
  infoPrivacyLabel = this.labels.infoPrivacyLabel;
  profileSelectionLabel = this.labels.profileSelectionLabel;
  registrationReqLabel = this.labels.registrationReqLabel;
  personalDataLabel = this.labels.personalDataLabel;
  verifyContactsLabel = this.labels.verifyContactsLabel;
  createPasswordLabel = this.labels.createPasswordLabel;

  connectedCallback() {
    this.isLoadingNext = true;
    isUserLoggedIn()
      .then((isLoggedIn) => {
        if (isLoggedIn) {
          this.isLoadingNext = false;
          window.location.href = withBasePath("/");
        }
        this.isLoadingNext = false;
      })
      .catch((error) => {
        this.isLoadingNext = false;
        console.error("Errore nel check utente loggato:", error);
        this.showLwrToast(
          this.labels.toastTitleError,
          this.labels.checkUserError,
          "error"
        );
      });
  }

  handleNextVerify(event) {
    this.isNextDisabledVerify = event.detail;
  }

  handleProfileSelected(event) {
    const selectedProfile = event.detail;
    this.profileType = selectedProfile?.value || selectedProfile || "";
    this.profileLabel = selectedProfile?.label || this.profileType;
    if (this.profileType) {
      // Data Richiesta: 20260401 - 20260401_Revisione Testi MyAqp_01042026.md - Item 17
      this.resetRegistrationValidationState();
      this.isNextDisabledVerify = true;
      if (this.currentStep === 2 && !this.isAutoAdvancingProfile) {
        // Data Richiesta: 20260401 - 20260401_Revisione Testi MyAqp_01042026.md - Item 17
        this.isAutoAdvancingProfile = true;
        this.handleNext().finally(() => {
          this.isAutoAdvancingProfile = false;
        });
      }
    }
  }

  get currentStepString() {
    return this.currentStep.toString();
  }

  get isStepOne() {
    return this.currentStep === 1;
  }

  get isStepTwo() {
    return this.currentStep === 2;
  }

  get isStepThree() {
    return this.currentStep === 3;
  }

  get isStepFour() {
    return this.currentStep === 4;
  }

  get isStepFive() {
    return this.currentStep === 5;
  }

  get isStepSix() {
    return this.currentStep === 6;
  }

  get isRegFalse() {
    return !this.esitoReg;
  }

  get isFirstStep() {
    return this.currentStep === 1;
  }

  get isLastStep() {
    return this.currentStep === 5;
  }

  get isNextDisabled() {
    return !this.isNextDisabledVerify;
  }

  get currentProfileLabel() {
    return this.profileLabel || this.profileType;
  }

  // Data Richiesta: 20260401 - 20260401_Revisione Testi MyAqp_01042026.md - Item 5
  get currentProfileDescription() {
    switch (this.profileType) {
      case PROFILE_TYPES.PRIVATE:
        return this.labels.profileDescriptionPrivate;
      case PROFILE_TYPES.BUSINESS:
        return this.labels.profileDescriptionBusiness;
      case PROFILE_TYPES.BUILDING_MANAGER:
        return this.labels.profileDescriptionBuildingManager;
      case PROFILE_TYPES.PUBLIC_ADMINISTRATION:
        return this.labels.profileDescriptionPa;
      default:
        return "";
    }
  }

  // Data Richiesta: 20260401 - 20260401_Revisione Testi MyAqp_01042026.md - Item 17
  resetRegistrationValidationState() {
    this.isValidCF = true;
    this.isValidCFBusiness = true;
    this.isValidPiva = true;
    this.isValidFiscalData = true;
  }

  async handleNext() {
    this.isLoadingNext = true;
    this.isNextDisabledVerify = false;
    this.isNext = true;
    await this.handleInformations();
    // Data Richiesta: 20260401 - 20260401_Revisione Testi MyAqp_01042026.md - Item 17
    const canAdvanceCurrentStep =
      this.currentStep === 2
        ? Boolean(this.profileType)
        : this.isValidCF &&
          this.isValidCFBusiness &&
          this.isValidPiva &&
          this.isValidFiscalData;
    if (this.currentStep < 5 && canAdvanceCurrentStep) {
      this.currentStep++;
    }
    this.isLoadingNext = false;
    //START 19/11/2025 AM - U57
    this.scrollTopOfThePage();
    //END 19/11/2025 AM - U57
  }

  //START 19/11/2025 AM - U57
  scrollTopOfThePage() {
    window.scrollTo({ top: 0, behavior: "smooth" });
  }
  //END 19/11/2025 AM - U57

  async handleInformations() {
    if (this.currentStep === 1) {
      const privacyFormCmp = this.template.querySelector(
        "c-a-q-p-_-p-c-_-privacy-policy"
      );
      console.log("privacyFormCmp:", privacyFormCmp);
      if (privacyFormCmp) {
        this.regData = privacyFormCmp.getPrivacyData();
        this.userData.consenso1 = this.regData.consenso1;
        this.userData.consenso2 = this.regData.consenso2;
        this.userData.consenso3 = this.regData.consenso3;
        this.userData.presaVisione = this.regData.presaVisione;
      }
    } else if (this.currentStep === 2) {
      this.userData.profileType = this.profileType;
      console.log("profileType:", this.userData.profileType);
    } else if (this.currentStep === 3) {
      const registrationFormCmp = this.template.querySelector(
        "c-a-q-p-_-p-c-_-registration-form"
      );
      console.log("registrationFormCmp:", registrationFormCmp);
      if (registrationFormCmp) {
        this.regData = registrationFormCmp.getRegistrationData();
        // Normalizzazione campi prima del salvataggio
        /*
                const capitalizeFirst = (str) => {
                    if (!str) return '';
                    return str.charAt(0).toUpperCase() + str.slice(1).toLowerCase();
                };
                */

        const capitalizeWords = (str) => {
          if (!str) return "";
          return str
            .toLowerCase()
            .split(" ")
            .filter((word) => word.length)
            .map((word) =>
              // per ogni parola, gestisce anche '-' e "'"
              word
                .split(/([-'])/) // tiene i separatori
                .map((part) =>
                  part.match(/^[-']$/)
                    ? part
                    : part.charAt(0).toUpperCase() + part.slice(1)
                )
                .join("")
            )
            .join(" ");
        };

        this.firstName = capitalizeWords(this.regData.firstName.trim());
        this.lastName = capitalizeWords(this.regData.lastName.trim());

        if (this.regData.ragioneSociale) {
          this.regData.ragioneSociale = this.regData.ragioneSociale
            .trim()
            .toUpperCase();
        }
        if (this.regData.codiceFiscaleBusiness) {
          this.regData.codiceFiscaleBusiness =
            this.regData.codiceFiscaleBusiness.trim().toUpperCase();
        }
        if (this.regData.partitaIVA) {
          this.regData.partitaIVA = this.regData.partitaIVA
            .trim()
            .toUpperCase();
        }
        this.userData.firstName = capitalizeWords(
          this.regData.firstName.trim()
        );
        this.userData.lastName = capitalizeWords(this.regData.lastName.trim());
        this.userData.nationality = this.regData.nationality;
        this.userData.codiceFiscale = this.regData.codiceFiscale
          .trim()
          .toUpperCase();
        this.userData.ragioneSociale = this.regData.ragioneSociale;
        this.userData.codiceFiscaleBusiness =
          this.regData.codiceFiscaleBusiness;
        this.userData.partitaIVA = this.regData.partitaIVA;
        this.userData.rappresentanteLegale = this.regData.rappresentanteLegale;
        this.userData.nationalityBusiness =
          this.userData.profileType === PROFILE_TYPES.PUBLIC_ADMINISTRATION
            ? "Italia"
            : this.regData.nationalityBusiness;
        this.userData.iscrizioneRegistro = this.regData.iscrizioneRegistro;
        this.userData.numeroREA = this.regData.numeroREA;
        this.userData.dataVisura = this.regData.dataVisura;
        this.userData.formaGiuridica = this.regData.formaGiuridica;
        this.userData.cameraCommercio = this.regData.cameraCommercio;
        this.userData.attestatoDati = this.regData.attestatoDati;
        console.log("User data salvati dallo step 3:", this.userData);
        console.log("User nationality:", this.userData.nationality);

        //memorizzo e blocco avanzamento se cf e piva non validi

        /*
                const regexCodiceFiscale = /^[A-Z]{6}[0-9]{2}[A-Z]{1}[0-9]{2}[A-Z]{1}[0-9]{3}[A-Z]{1}$/i;
                const regexPartitaIVA = /^[0-7][0-9]{10}$/;

                if (!regexCodiceFiscale.test(this.userData.codiceFiscale) && this.isNext) {
                    this.showLwrToast('Error', 'Inserire un codice fiscale valido per continuare', 'error');
                    this.isValidCF = false;
                    
                } else {
                    this.isValidCF = true;
                }
                if (this.userData.codiceFiscaleBusiness && !regexPartitaIVA.test(this.userData.codiceFiscaleBusiness) && this.isNext) {
                    this.showLwrToast('Error', 'Inserire un codice fiscale impresa valido per continuare', 'error');
                    this.isValidCFBusiness = false;
                } else {
                    this.isValidCFBusiness = true;
                }
                if (this.userData.partitaIVA && !regexPartitaIVA.test(this.userData.partitaIVA) && this.isNext) {
                    this.showLwrToast('Error', 'Inserire una partita iva valida per continuare', 'error');
                    this.isValidPiva = false;
                } else {
                    this.isValidPiva = true;
                }
                */

        //controllo piva e codice fiscale - START
        const isCompanyTaxOrVatMissing =
          this.userData.profileType === PROFILE_TYPES.BUSINESS &&
          !(this.userData.codiceFiscaleBusiness || "").trim() &&
          !(this.userData.partitaIVA || "").trim();
        try {
          this.isValidCF = true;
          if (
            this.userData.codiceFiscale &&
            this.userData.nationality &&
            this.isNext
          ) {
            if (this.userData.nationality == "Italia") {
              const res = await CheckFiscalCode({
                cf: this.userData.codiceFiscale.toUpperCase(),
                firstName: this.userData.firstName,
                lastName: this.userData.lastName
              });

              console.log("res - cod fiscale: ", res);
              this.isValidCF = res === "OK";

              if (!this.isValidCF) {
                this.showLwrToast(
                  this.labels.toastTitleError,
                  this.labels.cfInvalidContinue,
                  "error"
                );
              }
            } else {
              if (this.userData.codiceFiscale) {
                this.isValidCF = true;
              } else {
                this.isValidCF = false;
                this.showLwrToast(
                  this.labels.toastTitleError,
                  this.labels.cfForeignInvalidContinue,
                  "error"
                );
              }
            }
          }
        } catch (err) {
          console.error("validateBeforeNext error check cf:", err.message);
          this.isValidCF = false;
          this.showLwrToast(
            this.labels.toastTitleError,
            this.labels.cfInvalidContinue,
            "error"
          );
        }
        try {
          this.isValidCFBusiness = !isCompanyTaxOrVatMissing;
          if (
            this.userData.codiceFiscaleBusiness &&
            this.userData.nationalityBusiness &&
            this.isNext
          ) {
            if (this.userData.nationalityBusiness == "Italia") {
              if (this.userData.codiceFiscaleBusiness.length == 16) {
                const res = await CheckFiscalCode({
                  cf: this.userData.codiceFiscaleBusiness.toUpperCase(),
                  firstName: this.userData.firstName,
                  lastName: this.userData.lastName
                });

                console.log("res - cod fiscale business: ", res);
                this.isValidCFBusiness = res === "OK";

                if (!this.isValidCFBusiness) {
                  this.showLwrToast(
                    this.labels.toastTitleError,
                    this.labels.cfBusinessInvalidContinue,
                    "error"
                  );
                }
              } else {
                if (this.userData.codiceFiscaleBusiness.length == 11) {
                  const res = await checkPIVA({
                    vatNumber: this.userData.codiceFiscaleBusiness,
                    //START 19/11/2025 AM - U56
                    checkOnlyFormat: true
                    //END 19/11/2025 AM - U56
                  });

                  console.log("res - cod fiscale business: ", res);
                  this.isValidCFBusiness = res === "OK";
                } else {
                  this.isValidCFBusiness = false;
                }

                if (!this.isValidCFBusiness) {
                  this.showLwrToast(
                    this.labels.toastTitleError,
                    this.labels.cfBusinessInvalidContinue,
                    "error"
                  );
                }
              }
            } else {
              const regexCfEstero = /^[A-Za-z0-9]{8,20}$/; // da 8 a 20 caratteri alfanumerici
              if (
                this.userData.codiceFiscaleBusiness &&
                regexCfEstero.test(this.userData.codiceFiscaleBusiness)
              ) {
                this.isValidCFBusiness = true;
              } else {
                this.isValidCFBusiness = false;
                this.showLwrToast(
                  this.labels.toastTitleError,
                  this.labels.cfBusinessForeignInvalidContinue,
                  "error"
                );
              }
            }
          }
        } catch (err) {
          console.error(
            "validateBeforeNext error check cf business:",
            err.message
          );
          this.isValidCFBusiness = false;
          this.showLwrToast(
            this.labels.toastTitleError,
            this.labels.cfBusinessCheckError,
            "error"
          );
        }
        try {
          this.isValidPiva = !isCompanyTaxOrVatMissing;
          if (
            this.userData.partitaIVA &&
            this.userData.nationalityBusiness &&
            this.isNext
          ) {
            if (this.userData.nationalityBusiness == "Italia") {
              if (this.userData.partitaIVA.length == 11) {
                const res = await checkPIVA({
                  vatNumber: this.userData.partitaIVA,
                  //START 19/11/2025 AM - U56
                  checkOnlyFormat: true
                  //END 19/11/2025 AM - U56
                });

                console.log("res - partita iva: ", res);
                this.isValidPiva = res === "OK";
              } else {
                this.isValidPiva = false;
              }

              if (!this.isValidPiva) {
                this.showLwrToast(
                  this.labels.toastTitleError,
                  this.labels.pivaInvalidContinue,
                  "error"
                );
              }
            } else {
              const regexPivaEstera = /^[A-Za-z0-9]{8,14}$/; // da 8 a 14 caratteri alfanumerici
              if (regexPivaEstera.test(this.userData.partitaIVA)) {
                this.isValidPiva = true;
              } else {
                this.isValidPiva = false;
                this.showLwrToast(
                  this.labels.toastTitleError,
                  this.labels.pivaForeignInvalidContinue,
                  "error"
                );
              }
            }
          }
        } catch (err) {
          console.error("validateBeforeNext error check piva:", err.message);
          this.isValidPiva = false;
          this.showLwrToast(
            this.labels.toastTitleError,
            this.labels.pivaCheckError,
            "error"
          );
        }

        if (registrationFormCmp) {
          registrationFormCmp.showFieldErrors({
            codiceFiscale: {
              valid: this.isValidCF,
              message: this.labels.cfInvalid
            },
            codiceFiscaleBusiness: {
              valid: this.isValidCFBusiness && !isCompanyTaxOrVatMissing,
              message: isCompanyTaxOrVatMissing
                ? this.companyTaxOrVatRequiredMessage
                : this.labels.cfBusinessInvalidField
            },
            partitaIVA: {
              valid: this.isValidPiva && !isCompanyTaxOrVatMissing,
              message: isCompanyTaxOrVatMissing
                ? this.companyTaxOrVatRequiredMessage
                : this.labels.pivaInvalidField
            }
          });
        }

        //controllo piva e codice fiscale - END

        if (
          this.isValidPiva &&
          this.isValidCF &&
          this.isValidCFBusiness &&
          this.isNext
        ) {
          this.isValidFiscalData = true;
          try {
            const normalizedFiscalData = this.getNormalizedBusinessFiscalData(
              this.userData
            );
            const exists = await checkExistingFiscalData({
              cf: this.userData.codiceFiscale,
              cfBusiness: normalizedFiscalData.codiceFiscaleBusiness,
              piva: normalizedFiscalData.partitaIVA,
              profilo: this.userData.profileType
            });
            if (exists) {
              this.isValidFiscalData = false;
              this.showLwrToast(
                this.labels.toastTitleError,
                this.labels.fiscalDataAlreadyExists,
                "error"
              );
            }
          } catch (err) {
            console.error("Errore durante il controllo dei dati fiscali:", err);
            this.isValidFiscalData = false;
            this.showLwrToast(
              this.labels.toastTitleError,
              this.labels.fiscalDataCheckError,
              "error"
            );
          }
        }
      }
    } else if (this.currentStep === 4) {
      //this.isValidUsername = true;
      const emailPhoneCmp = this.template.querySelector(
        "c-a-q-p-_-p-c-_-contacts-verify"
      );
      console.log("emailPhoneVerifyCmp:", emailPhoneCmp);
      if (emailPhoneCmp) {
        this.contactsData = emailPhoneCmp.getEmailPhoneData();
        console.log("contactsData EMAIL:", this.contactsData.email);
        console.log("contactsData PHONE:", this.contactsData.phone);
        this.userData.email = this.contactsData.email;
        this.userData.emailConfirm = this.contactsData.emailConfirm;
        this.userData.phone = this.contactsData.phone;
        this.userData.emailValidated = this.contactsData.emailValidated;
        this.userData.phoneValidated = this.contactsData.phoneValidated;
        console.log("User data salvati dallo step 4:", this.userData);

        /*
                try {
                    if (this.isNext && this.userData.email) {
                        const exists = await checkExistingEmail({ email: this.userData.email });
                        if (exists) {
                            this.isValidUsername = false;
                            this.showLwrToast('Error', 'L\\'indirizzo email inserito è già registrato. Inserisci un\\'email diversa.', 'error');
                        }
                    }
                } catch (err) {
                    console.error('Errore durante il controllo email:', err);
                    this.isValidUsername = false;
                    this.showLwrToast('Error', 'Errore durante il controllo dell\'indirizzo email', 'error');
                }
                */
      }
    }
  }

  handlePrevious() {
    this.isLoadingNext = true;
    this.resetRegistrationValidationState();
    //this.isValidUsername = true;
    this.isNext = false;
    this.handleInformations();
    if (this.currentStep > 1) {
      this.currentStep--;
    }
    this.isLoadingNext = false;
  }

  handleReg() {
    this.isLoadingReg = true;
    //const passwordComponent = this.template.querySelector('c-a-q-p-_-p-c-_-password-create');
    const passwordCmp = this.template.querySelector(
      "c-a-q-p-_-p-c-_-password-create"
    );
    //const registrationFormCmp = this.template.querySelector('c-a-q-p-_-p-c-_-registration-form');

    const pwResult = passwordCmp?.validateAndGetData();
    //const userData = registrationFormCmp?.getRegistrationData();
    //const result = passwordComponent?.validateAndGetData();

    if (!pwResult || !pwResult.isValid) {
      /*
            this.dispatchEvent(new ShowToastEvent({
                title: "Errore",
                message: pwResult?.message || "Errore nella validazione della password.",
                variant: "error"
            }));
            */
      console.error(
        pwResult?.message || "Errore generico di validazione password"
      );
      let message = this.labels.passwordValidationGenericError;
      // Se arriva un AuraHandledException dal backend
      if (pwResult?.message) {
        message = pwResult?.message;
      }
      this.isLoadingReg = false;
      this.showLwrToast(this.labels.toastTitleError, message, "error");
      return;
    }

    //const password = pwResult.data.password;

    // Qui recupero tutti i dati della registrazione completati nei vari step (inclusi quelli salvati nello stato del container)
    const dataVisuraFormatted = this.formatDate(this.userData.dataVisura);
    const normalizedFiscalData = this.getNormalizedBusinessFiscalData(
      this.userData
    );
    const registrationData = {
      accountType: this.userData.profileType,
      firstName: this.userData.firstName,
      lastName: this.userData.lastName,
      nationality: this.userData.nationality,
      ragioneSociale: this.userData.ragioneSociale,
      codiceFiscaleBusiness: normalizedFiscalData.codiceFiscaleBusiness,
      partitaIVA: normalizedFiscalData.partitaIVA,
      rappresentanteLegale: this.userData.rappresentanteLegale,
      nationalityBusiness: this.userData.nationalityBusiness,
      iscrizioneRegistro: this.userData.iscrizioneRegistro,
      numeroREA: this.userData.numeroREA,
      //dataVisura: this.userData.dataVisura,
      dataVisura: dataVisuraFormatted,
      formaGiuridica: this.userData.formaGiuridica,
      cameraCommercio: this.userData.cameraCommercio,
      phone: this.userData.phone,
      codiceFiscale: this.userData.codiceFiscale,
      email: this.userData.email,
      consenso1: this.userData.consenso1,
      consenso2: this.userData.consenso2,
      consenso3: this.userData.consenso3,
      password: pwResult.data.password
      //dataVerify: this.userData.attestatoDati
      //fare check dati da aggiungere
    };

    createUserFromRegistration({ registrationData })
      .then(() => {
        //this.showSuccess();
        console.log("success registrationData:", registrationData);
        /*
                this.dispatchEvent(new ShowToastEvent({
                    title: "Successo",
                    message: "Utente Registrato Correttamente.",
                    variant: "success"
                }));
                */
        this.isLoadingReg = false;
        this.esitoReg = true;
        this.currentStep = 6;
      })
      .catch((error) => {
        console.log("error registrationData:", registrationData);
        let message = this.labels.passwordUpdateError;
        // Se arriva un AuraHandledException dal backend
        if (error && error.body && error.body.message) {
          message = error.body.message;
        } else if (error && error.message) {
          message = error.message;
        }
        this.isLoadingReg = false;
        this.showLwrToast(this.labels.toastTitleError, message, "error");
        /*
                this.dispatchEvent(new ShowToastEvent({
                    title: "Errore durante la registrazione",
                    message: error.body?.message || error.message,
                    variant: "error"
                }));
                */
      });
  }

  handleFormChange(event) {
    this.userData = event.detail;
  }

  formatDate(dateString) {
    if (!dateString) return "";
    const date = new Date(dateString);
    return date.toISOString().split("T")[0];
  }

  getNormalizedBusinessFiscalData(userData) {
    const codiceFiscaleBusiness = (userData?.codiceFiscaleBusiness || "")
      .trim()
      .toUpperCase();
    const partitaIVA = (userData?.partitaIVA || "").trim().toUpperCase();
    if (
      userData?.profileType === PROFILE_TYPES.BUSINESS &&
      !codiceFiscaleBusiness &&
      partitaIVA
    ) {
      return {
        codiceFiscaleBusiness: partitaIVA,
        partitaIVA
      };
    }
    return {
      codiceFiscaleBusiness,
      partitaIVA
    };
  }
  showLwrToast() {
    showCentralizedToast(this, ...arguments);
    return;
  }

  /*
    handleReg() {
        //da implementare logica di processamento richiesta di registrazione
        this.esitoReg = true;
        this.currentStep = 6;
    }
    */
}