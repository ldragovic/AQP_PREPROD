import { LightningElement, api } from "lwc";
import getDatiAnagrafici from "@salesforce/apex/AQP_PC_CreaAnagraficaController.getAllCustomerObjects";
import createBpBozza from "@salesforce/apex/AQP_PC_CreaAnagraficaController.createBP";
import createCaBozza from "@salesforce/apex/AQP_PC_CreaAnagraficaController.createCa";
import getAddressInfo from "@salesforce/apex/AQP_PC_CreaAnagraficaController.getPremiseData";
import getBpData from "@salesforce/apex/AQP_PC_CreaAnagraficaController.getBpData";
import getBpList from "@salesforce/apex/AQP_PC_CreaAnagraficaController.getBpByProcessList";
import getCaAllaccio from "@salesforce/apex/AQP_PC_CreaAnagraficaController.getCaFromNuovoAllaccio";
import createAndAssignBusinessPartner from "@salesforce/apex/AQP_AssociaBPController.createAndAssignBusinessPartner";
import requestBPCreation from "@salesforce/apex/AQP_AssociaBPController.requestBPCreation";
import decodeFiscalCodePersonalData from "@salesforce/apex/AQP_AssociaBPController.decodeFiscalCodePersonalData";
import checkPIVA from "@salesforce/apex/AQP_Partita_IVA_check.chechPIVA";
import LABEL_SPINNER_TITLE from "@salesforce/label/c.AQP_PC_Spinner_Title";
import LABEL_SPINNER_MESSAGE from "@salesforce/label/c.AQP_PC_Spinner_Message";
import LABEL_INFO_NO_BP from "@salesforce/label/c.AQP_PC_No_Bp_Message";
import LABEL_ASSOCIA_BP_MESSAGE from "@salesforce/label/c.AQP_PC_Associa_BP_Message";
import LABEL_BUTTON_ASSOCIA_BP from "@salesforce/label/c.AQP_PC_Button_Associa_BP";
import LABEL_OPTION_NO from "@salesforce/label/c.AQP_PC_Option_No";
import LABEL_NAME from "@salesforce/label/c.AQP_PC_Label_Nome";
import LABEL_SURNAME from "@salesforce/label/c.AQP_PC_Lastname";
import LABEL_TAX_CODE from "@salesforce/label/c.AQP_PC_Label_CodiceFiscale";
import LABEL_GENDER from "@salesforce/label/c.AQP_PC_Gender";
import LABEL_BIRTHDATE from "@salesforce/label/c.AQP_PC_Birthdate";
import LABEL_BIRTHPLACE from "@salesforce/label/c.AQP_PC_birthplace";
import LABEL_BIRTH_PROVINCE from "@salesforce/label/c.AQP_PC_Birth_Province";
import LABEL_PHONE from "@salesforce/label/c.AQP_PC_Label_Telefono";
import LABEL_EMAIL from "@salesforce/label/c.AQP_PC_Email";
import LABEL_MOBILE from "@salesforce/label/c.AQP_PC_MobilePhone";
import LABEL_COMPANY_NAME from "@salesforce/label/c.AQP_PC_Label_RagioneSociale";
import LABEL_VAT_NUMBER from "@salesforce/label/c.AQP_PC_Label_PartitaIVA";
import LABEL_CF_PIVA from "@salesforce/label/c.AQP_AssociaBP_Label_CF_PIVA";
import LABEL_IN_QUALITA_DI from "@salesforce/label/c.AQP_PC_Label_InQualitaDi";
import LABEL_BP_TITLE from "@salesforce/label/c.AQP_PC_Label_BP";
import LABEL_CA_TITLE from "@salesforce/label/c.AQP_PC_Label_CA";
import LABEL_BP_CODE from "@salesforce/label/c.AQP_PC_Label_CodiceBP";
import LABEL_SELECT_BP from "@salesforce/label/c.AQP_PC_Label_Select_BP";
import LABEL_NO_RESIDENCE_ADDRESS from "@salesforce/label/c.AQP_PC_Label_NoIndirizzoResidenza";
import LABEL_RESIDENCE_OR_OFFICE_ADDRESS from "@salesforce/label/c.AQP_PC_Label_IndirizzoResidenzaSedeLegale";
import LABEL_PERSONAL_DATA_SECTION from "@salesforce/label/c.AQP_PC_RecordDetail_Section_PersonalData";
import LABEL_OPTION_ALTRO from "@salesforce/label/c.AQP_AssociaBP_Altro";
import LABEL_LABEL_VIA from "@salesforce/label/c.AQP_PC_Label_Via";
import LABEL_LABEL_PROVINCIA from "@salesforce/label/c.AQP_PC_Label_Provincia";
import LABEL_LABEL_CAP from "@salesforce/label/c.AQP_PC_Label_CAP";
import LABEL_STREET_NUMBER from "@salesforce/label/c.AQP_PC_StreetNumber";
import LABEL_COUNTRY from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_Address_Country";
import LABEL_CREA_ANAGRAFICA_OPTION_YES from "@salesforce/label/c.AQP_PC_Option_Yes";
import LABEL_CREA_ANAGRAFICA_FOREIGN_ADDRESS from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Foreign_Address";
import LABEL_CREA_ANAGRAFICA_CREATE_NEW_BP from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Create_New_BP";
import LABEL_CREA_ANAGRAFICA_SELECT_ANOTHER_EXISTING_BP from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Select_Another_Existing_BP";
import LABEL_CREA_ANAGRAFICA_CHOOSE_ANOTHER_BP from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Choose_Another_BP";
import LABEL_CREA_ANAGRAFICA_CREATE_EDIT_NEW_BP from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Create_Edit_New_BP";
import LABEL_CREA_ANAGRAFICA_PROCEED_CREATE_CA from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Proceed_Create_CA";
import LABEL_CREA_ANAGRAFICA_CREATE_NEW_CA from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Create_New_CA";
import LABEL_CREA_ANAGRAFICA_BACK_TO_BP_SECTION from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Back_To_BP_Section";
import LABEL_CREA_ANAGRAFICA_SUMMARY_CREATED_DATA from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Summary_Created_Data";
import LABEL_CREA_ANAGRAFICA_BP_SECTION from "@salesforce/label/c.AQP_PC_CreaAnagrafica_BP_Section";
import LABEL_CREA_ANAGRAFICA_CA_SECTION from "@salesforce/label/c.AQP_PC_CreaAnagrafica_CA_Section";
import LABEL_CREA_ANAGRAFICA_CONTACT_SECTION from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Contact_Section";
import LABEL_CREA_ANAGRAFICA_BILLING_ADDRESS_COINCIDENCE from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Billing_Address_Coincidence";
import LABEL_CREA_ANAGRAFICA_SELECT_CREATE_BP_SECTION from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Select_Create_BP_Section";
import LABEL_CREA_ANAGRAFICA_RESIDENCE_ADDRESS_SECTION from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Residence_Address_Section";
import LABEL_CREA_ANAGRAFICA_BILLING_ADDRESS_SECTION from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Billing_Address_Section";
import LABEL_CREA_ANAGRAFICA_ENTER_BILLING_ADDRESS from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Enter_Billing_Address";
import LABEL_CREA_ANAGRAFICA_CITY from "@salesforce/label/c.AQP_PC_CreaAnagrafica_City";
import LABEL_CREA_ANAGRAFICA_FRAZIONE from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Frazione";
import LABEL_CREA_ANAGRAFICA_BILLING_EQUALS_RESIDENCE_MESSAGE from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Billing_Equals_Residence_Message";
import LABEL_CREA_ANAGRAFICA_ERROR_TITLE from "@salesforce/label/c.AQP_PC_Toast_Title_Error";
import LABEL_CREA_ANAGRAFICA_CA_NOT_FOUND_ERROR from "@salesforce/label/c.AQP_PC_CreaAnagrafica_CA_Not_Found_Error";
import LABEL_CREA_ANAGRAFICA_CA_CREATE_ERROR from "@salesforce/label/c.AQP_PC_CreaAnagrafica_CA_Create_Error";
import LABEL_CREA_ANAGRAFICA_PREFILLED_MISSING_ERROR from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Missing_Prefilled_Required_Error";
import LABEL_CREA_ANAGRAFICA_ENTER_RESIDENCE_ADDRESS from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Enter_Residence_Address";
import LABEL_CREA_ANAGRAFICA_RESIDENCE_HELP_TEXT from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Residence_Help_Text";
import LABEL_CREA_ANAGRAFICA_FRACTION_HELP_TEXT from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Fraction_Help_Text";
import LABEL_CREA_ANAGRAFICA_CIVIC_HELP_TEXT from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Civic_Help_Text";
import LABEL_CREA_ANAGRAFICA_BILLING_HELP_TEXT from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Billing_Help_Text";
import LABEL_CREA_ANAGRAFICA_TYPE_REGISTRY from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Type_Registry";
import LABEL_CREA_ANAGRAFICA_REGISTRATION_NUMBER from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Registration_Number";
import LABEL_CREA_ANAGRAFICA_LEGAL_FORM from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Legal_Form";
import LABEL_CREA_ANAGRAFICA_ROLE_CONTRACT_HOLDER from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Role_Contract_Holder";
import LABEL_CREA_ANAGRAFICA_ROLE_CONDO_ADMIN from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Role_Condo_Admin";
import LABEL_CREA_ANAGRAFICA_ROLE_LEGAL_REP from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Role_Legal_Representative";
import LABEL_CREA_ANAGRAFICA_ROLE_BANKRUPTCY from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Role_Bankruptcy_Trustee";
import LABEL_CREA_ANAGRAFICA_ROLE_HELP_TEXT from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Role_Help_Text";
import LABEL_CREA_ANAGRAFICA_USER_VALUE_HELP from "@salesforce/label/c.AQP_PC_CreaAnagrafica_User_Value_Help_Text";
import LABEL_CREA_ANAGRAFICA_USER_VALUE_NO_CONDO_HELP from "@salesforce/label/c.AQP_PC_CreaAnagrafica_User_Value_No_Condo_Help_Text";
import LABEL_CREA_ANAGRAFICA_CREATE_CA_SECTION from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Create_CA_Section";
import LABEL_CREA_ANAGRAFICA_IVA_IN_USE from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Iva_In_Use";
import LABEL_CREA_ANAGRAFICA_IVA_SPLIT_PAYMENT from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Iva_Split_Payment";
import LABEL_CREA_ANAGRAFICA_IVA_ORDINARY from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Iva_Ordinary_Regime";
import LABEL_CREA_ANAGRAFICA_IVA_HELP_TEXT from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Iva_Help_Text";
import LABEL_CREA_ANAGRAFICA_IPA_B2G from "@salesforce/label/c.AQP_PC_CreaAnagrafica_IPA_B2G";
import LABEL_CREA_ANAGRAFICA_IPA_B2B from "@salesforce/label/c.AQP_PC_CreaAnagrafica_IPA_B2B";
import LABEL_CREA_ANAGRAFICA_CIG from "@salesforce/label/c.AQP_PC_CreaAnagrafica_CIG";
import LABEL_CREA_ANAGRAFICA_CUP from "@salesforce/label/c.AQP_PC_CreaAnagrafica_CUP";
import LABEL_CREA_ANAGRAFICA_PA_HELP_TEXT from "@salesforce/label/c.AQP_PC_CreaAnagrafica_PA_Help_Text";
import LABEL_CREA_ANAGRAFICA_PA_ONLY_HELP_TEXT from "@salesforce/label/c.AQP_PC_CreaAnagrafica_PA_Only_Help_Text";
import LABEL_CREA_ANAGRAFICA_B2B_HELP_TEXT from "@salesforce/label/c.AQP_PC_CreaAnagrafica_B2B_Help_Text";
import LABEL_CREA_ANAGRAFICA_PROVINCE_PLANT from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Province_Plant";
import LABEL_CREA_ANAGRAFICA_REFERENT_SECTION from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Referent_Section";
import LABEL_CREA_ANAGRAFICA_CUSTOMER_TYPE from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Customer_Type";
import LABEL_CREA_ANAGRAFICA_RESIDENCE_ADDRESS from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Residence_Address";
import LABEL_CREA_ANAGRAFICA_BILLING_ADDRESS from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Billing_Address";
import LABEL_CREA_ANAGRAFICA_CA_CODE from "@salesforce/label/c.AQP_PC_CreaAnagrafica_CA_Code";
import LABEL_CREA_ANAGRAFICA_TYPE_REGISTRY_SHORT from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Type_Registry_Short";
import LABEL_CREA_ANAGRAFICA_REGISTRATION_ID from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Registration_Id";
import LABEL_CREA_ANAGRAFICA_REQUIRED_FIELD from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Required_Field";
import LABEL_CREA_ANAGRAFICA_IPA_B2B_LENGTH_ERROR from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Ipa_B2B_Length_Error";
import LABEL_CREA_ANAGRAFICA_IPA_B2G_LENGTH_ERROR from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Ipa_B2C_Length_Error";
import LABEL_VALIDATION_INSERT_PHONE from "@salesforce/label/c.AQP_PC_Validation_Inserire_Numero_Telefono";
import LABEL_VALIDATION_INSERT_VALID_PHONE from "@salesforce/label/c.AQP_PC_Validation_Inserire_Numero_Telefono_Valido";
import LABEL_BP_CREATION_REQUEST from "@salesforce/label/c.AQP_PC_BP_Creation_Request";
import LABEL_BACK_BUTTON from "@salesforce/label/c.AQP_PC_Button_Indietro";
import LABEL_CONFIRM_BUTTON from "@salesforce/label/c.AQP_AssociaBP_Button_Confirm";
import LABEL_CREA_ANAGRAFICA_BP_CA_NO_BP_MESSAGE from "@salesforce/label/c.AQP_CreaAnagraficaBpCa_NoBP_Message";
import LABEL_CREA_ANAGRAFICA_PIVA_INVALID_CONDOMINIO from "@salesforce/label/c.AQP_PC_Registration_PIVA_Invalid_Continue";
import getAllMetadata from "@salesforce/apex/AQP_WizardAnagraficaController.getAllMetadata";
import { NavigationMixin } from "lightning/navigation";
import { showLwrToast as showCentralizedToast } from "c/aQP_lwrToastService";
import { withBasePath } from "c/aQP_urlUtils";

export default class AQP_PC_CreaAnagraficaBpCa extends NavigationMixin(LightningElement) {
    labels = {
        name: LABEL_NAME,
        surname: LABEL_SURNAME,
        taxCode: LABEL_TAX_CODE,
        gender: LABEL_GENDER,
        birthDate: LABEL_BIRTHDATE,
        birthPlace: LABEL_BIRTHPLACE,
        birthProvince: LABEL_BIRTH_PROVINCE,
        phone: LABEL_PHONE,
        email: LABEL_EMAIL,
        mobilePhone: LABEL_MOBILE,
        businessName: LABEL_COMPANY_NAME,
        vatNumber: LABEL_VAT_NUMBER,
        cfPiva: LABEL_CF_PIVA,
        actingAs: LABEL_IN_QUALITA_DI,
        bpTitle: LABEL_BP_TITLE,
        caTitle: LABEL_CA_TITLE,
        bpCode: LABEL_BP_CODE,
        selectBp: LABEL_SELECT_BP,
        noResidenceAddress: LABEL_NO_RESIDENCE_ADDRESS,
        residenceOfficeAddress: LABEL_RESIDENCE_OR_OFFICE_ADDRESS,
        personalDataSection: LABEL_PERSONAL_DATA_SECTION,
        optionAltro: LABEL_OPTION_ALTRO,
        spinnerTitle: LABEL_SPINNER_TITLE,
        spinnerMessage: LABEL_SPINNER_MESSAGE,
        noBpMessage: LABEL_INFO_NO_BP,
        associaBpMessage: LABEL_ASSOCIA_BP_MESSAGE,
        associaBpButton: LABEL_BUTTON_ASSOCIA_BP,
        optionYes: LABEL_CREA_ANAGRAFICA_OPTION_YES,
        optionNo: LABEL_OPTION_NO,
        foreignAddress: LABEL_CREA_ANAGRAFICA_FOREIGN_ADDRESS,
        createNewBp: LABEL_CREA_ANAGRAFICA_CREATE_NEW_BP,
        selectAnotherExistingBp: LABEL_CREA_ANAGRAFICA_SELECT_ANOTHER_EXISTING_BP,
        chooseAnotherBp: LABEL_CREA_ANAGRAFICA_CHOOSE_ANOTHER_BP,
        createEditNewBp: LABEL_CREA_ANAGRAFICA_CREATE_EDIT_NEW_BP,
        proceedCreateCa: LABEL_CREA_ANAGRAFICA_PROCEED_CREATE_CA,
        createNewCa: LABEL_CREA_ANAGRAFICA_CREATE_NEW_CA,
        backToBpSection: LABEL_CREA_ANAGRAFICA_BACK_TO_BP_SECTION,
        summaryCreatedData: LABEL_CREA_ANAGRAFICA_SUMMARY_CREATED_DATA,
        bpSection: LABEL_CREA_ANAGRAFICA_BP_SECTION,
        caSection: LABEL_CREA_ANAGRAFICA_CA_SECTION,
        contactSection: LABEL_CREA_ANAGRAFICA_CONTACT_SECTION,
        billingAddressCoincidence: LABEL_CREA_ANAGRAFICA_BILLING_ADDRESS_COINCIDENCE,
        selectCreateBpSection: LABEL_CREA_ANAGRAFICA_SELECT_CREATE_BP_SECTION,
        residenceAddressSection: LABEL_CREA_ANAGRAFICA_RESIDENCE_ADDRESS_SECTION,
        billingAddressSection: LABEL_CREA_ANAGRAFICA_BILLING_ADDRESS_SECTION,
        enterBillingAddress: LABEL_CREA_ANAGRAFICA_ENTER_BILLING_ADDRESS,
        street: LABEL_LABEL_VIA,
        city: LABEL_CREA_ANAGRAFICA_CITY,
        country: LABEL_COUNTRY,
        province: LABEL_LABEL_PROVINCIA,
        postalCode: LABEL_LABEL_CAP,
        frazione: LABEL_CREA_ANAGRAFICA_FRAZIONE,
        frazOrLocal: LABEL_CREA_ANAGRAFICA_FRACTION_HELP_TEXT,
        streetNumber: LABEL_STREET_NUMBER,
        billingEqualsResidenceMessage: LABEL_CREA_ANAGRAFICA_BILLING_EQUALS_RESIDENCE_MESSAGE,
        errorTitle: LABEL_CREA_ANAGRAFICA_ERROR_TITLE,
        caNotFoundError: LABEL_CREA_ANAGRAFICA_CA_NOT_FOUND_ERROR,
        caCreateError: LABEL_CREA_ANAGRAFICA_CA_CREATE_ERROR,
        missingPrefilledRequiredError: LABEL_CREA_ANAGRAFICA_PREFILLED_MISSING_ERROR,
        enterResidenceAddress: LABEL_CREA_ANAGRAFICA_ENTER_RESIDENCE_ADDRESS,
        residenceHelpText: LABEL_CREA_ANAGRAFICA_RESIDENCE_HELP_TEXT,
        civicHelpText: LABEL_CREA_ANAGRAFICA_CIVIC_HELP_TEXT,
        billingHelpText: LABEL_CREA_ANAGRAFICA_BILLING_HELP_TEXT,
        typeRegistryRea: LABEL_CREA_ANAGRAFICA_TYPE_REGISTRY,
        registrationNumber: LABEL_CREA_ANAGRAFICA_REGISTRATION_NUMBER,
        legalForm: LABEL_CREA_ANAGRAFICA_LEGAL_FORM,
        roleContractHolder: LABEL_CREA_ANAGRAFICA_ROLE_CONTRACT_HOLDER,
        roleCondoAdmin: LABEL_CREA_ANAGRAFICA_ROLE_CONDO_ADMIN,
        roleLegalRepresentative: LABEL_CREA_ANAGRAFICA_ROLE_LEGAL_REP,
        roleBankruptcyTrustee: LABEL_CREA_ANAGRAFICA_ROLE_BANKRUPTCY,
        roleHelpText: LABEL_CREA_ANAGRAFICA_ROLE_HELP_TEXT,
        userValueHelpText: LABEL_CREA_ANAGRAFICA_USER_VALUE_HELP,
        userValueNoCondoHelpText: LABEL_CREA_ANAGRAFICA_USER_VALUE_NO_CONDO_HELP,
        createCaSection: LABEL_CREA_ANAGRAFICA_CREATE_CA_SECTION,
        ivaInUse: LABEL_CREA_ANAGRAFICA_IVA_IN_USE,
        ivaSplitPayment: LABEL_CREA_ANAGRAFICA_IVA_SPLIT_PAYMENT,
        ivaOrdinaryRegime: LABEL_CREA_ANAGRAFICA_IVA_ORDINARY,
        ivaHelpText: LABEL_CREA_ANAGRAFICA_IVA_HELP_TEXT,
        ipaB2G: LABEL_CREA_ANAGRAFICA_IPA_B2G,
        ipaB2B: LABEL_CREA_ANAGRAFICA_IPA_B2B,
        cig: LABEL_CREA_ANAGRAFICA_CIG,
        cup: LABEL_CREA_ANAGRAFICA_CUP,
        paHelpText: LABEL_CREA_ANAGRAFICA_PA_HELP_TEXT,
        paOnlyHelpText: LABEL_CREA_ANAGRAFICA_PA_ONLY_HELP_TEXT,
        b2bHelpText: LABEL_CREA_ANAGRAFICA_B2B_HELP_TEXT,
        provincePlant: LABEL_CREA_ANAGRAFICA_PROVINCE_PLANT,
        referentSection: LABEL_CREA_ANAGRAFICA_REFERENT_SECTION,
        customerType: LABEL_CREA_ANAGRAFICA_CUSTOMER_TYPE,
        residenceAddress: LABEL_CREA_ANAGRAFICA_RESIDENCE_ADDRESS,
        billingAddress: LABEL_CREA_ANAGRAFICA_BILLING_ADDRESS,
        caCode: LABEL_CREA_ANAGRAFICA_CA_CODE,
        typeRegistryShort: LABEL_CREA_ANAGRAFICA_TYPE_REGISTRY_SHORT,
        registrationId: LABEL_CREA_ANAGRAFICA_REGISTRATION_ID,
        requiredField: LABEL_CREA_ANAGRAFICA_REQUIRED_FIELD,
        ipaB2BLengthError: LABEL_CREA_ANAGRAFICA_IPA_B2B_LENGTH_ERROR,
        ipaB2GLengthError: LABEL_CREA_ANAGRAFICA_IPA_B2G_LENGTH_ERROR,
        validationInserireNumeroTelefono: LABEL_VALIDATION_INSERT_PHONE,
        validationInserireNumeroTelefonoValido: LABEL_VALIDATION_INSERT_VALID_PHONE,
        bpCreationRequest: LABEL_BP_CREATION_REQUEST,
        backButton: LABEL_BACK_BUTTON,
        modalConfirm: LABEL_CONFIRM_BUTTON,
        noBpWizardMessage: LABEL_CREA_ANAGRAFICA_BP_CA_NO_BP_MESSAGE,
        pivaInvalidCondominio: LABEL_CREA_ANAGRAFICA_PIVA_INVALID_CONDOMINIO
    };

    bpSectionTitle = this.labels.bpSection;
    caSectionTitle = this.labels.caSection;
    contactSectionTitle = this.labels.contactSection;
    fixedActingAsByAccountType = {
        PRIVATO: "Titolare del contratto domestico",
        IMPRESA: "Rappresentante Legale",
        PA: "Rappresentante Legale",
        CONDOMINIO: "Amministratore di condominio"
    };

    @api processo;
    @api isVoltura = false;
    @api ticketNuovoAllaccio;
    // Data Richiesta: 20260414 - 20260414_Dettaglio_ISSUE_14042026.md - Item 84
    _provinciaImpianto;
    @api
    get provinciaImpianto() {
        return this._provinciaImpianto;
    }
    set provinciaImpianto(val) {
        this._provinciaImpianto = val;
        if (this.processo === 'NuovoContratto' && val && !this.bpProvinciaImpiantoValue) {
            this.bpProvinciaImpiantoValue = val;
        }
    }
    isLoading = false;
    isCreateForm = true;
    bpNomeValue;
    bpCognomeValue;
    bpCfValue;
    bpSessoValue;
    bpDataNascitaValue;
    bpLuogoNascitaValue;
    bpProvinciaNascitaValue;
    bpTelefonoValue;
    bpEmailValue;
    bpCellulareValue;
    bpRagioneSocialeValue;
    bpPivaValue;
    bpTipoRegistroREAValue;
    bpNumeroIscrizioneValue;
    bpFormaGiuridicaValue;
    bpViaResidenzaValue;
    bpCivicoResidenzaValue;
    bpLocalitaResidenzaValue;
    bpProvinciaResidenzaValue;
    bpCapResidenzaValue;
    bpFrazioneResidenzaValue;
    bpProvinciaImpiantoValue;
    bpCountryResidenzaValue;
    bpAddressResidenzaValue;

    datiBP = [];
    createBP = true;
    createCA = true;
    createContact = true;
    showBP = true;
    showCA = false;
    showContact = true;
    selectBP = true;
    selectCA = true;
    bpList;
    caList;
    bpObjectData;
    structuredRegioniEstere = {};
    paesiEsteri = [];
    coincidenzaIndirizzi = true;
    existBp = false;
    showForeignAddress = true;

    renderBpSection = true;
    renderCaSection = false;
    fullRecapSection = false;
    hasInitializedContext = false;
    isRestoringDraftRecap = false;
    shouldRestoreDraftRecap = true;

    countries = ["IT"];
    isMultiBp = false;
    coincidenzaMessage = this.labels.billingEqualsResidenceMessage;

    //SCELTA TIPOLOGIA ACCOUNT
    tipologiaAccount = "PRIVATO";
    accountPrivato = "PRIVATO";
    accountCondominio = "CONDOMINIO";
    accountPA = "PA";
    accountImpresa = "IMPRESA";
    // Data Richiesta: 20260409 - 20260409_Dettaglio_ISSUE_09042026.md - Item 64
    // Campo unificato CF/P.IVA per profilo PA
    bpCfPivaValue = null;

    get isVolturaFlow() {
        return this.processo === "Voltura" || this.isVoltura === true;
    }

    get isNuovoAllaccioFlow() {
        return this.processo === "NuovoAllaccio";
    }

    get isNuovoContrattoFlow() {
        return this.processo === "NuovoContratto";
    }

    get isContactDrivenFlow() {
        return this.isNuovoAllaccioFlow || this.isNuovoContrattoFlow || this.isVolturaFlow;
    }

    // Data Richiesta: 20260429 - Rework NuovoAllaccio condominio: l'amministratore di condominio nel flusso
    // di NuovoAllaccio deve poter creare un nuovo BP inline (oltre a poter selezionare uno dei BP gia'
    // associati al suo profilo), come avviene per la Voltura. Questo getter estende l'abilitazione del
    // bottone "Crea nuovo BP" presente nel template (in precedenza riservato al solo flusso Voltura).
    get canCreateBpInline() {
        return this.isVolturaFlow || (this.isNuovoAllaccioFlow && this.tipologiaAccount === this.accountCondominio);
    }

    // Data Richiesta: 20260403 - 20260403_Dettaglio_ISSUE_03042026.md - Item 42
    get shouldReuseBpIvaForCa() {
        return this.isNuovoAllaccioFlow && this.existBp === true && !this.checkIsNullField(this.bpObjectData?.AQP_CL_modello__c);
    }

    getContactPhoneValue() {
        return this.referenteData?.Phone || this.referenteTelefonoValue || null;
    }

    getContactEmailValue() {
        return this.referenteData?.Email || this.referenteEmailValue || null;
    }

    resolveBpPhoneValue(bpPhoneValue) {
        if (this.isContactDrivenFlow) {
            return this.getContactPhoneValue() || bpPhoneValue;
        }
        return bpPhoneValue;
    }

    resolveBpEmailValue(bpEmailValue) {
        if (this.isContactDrivenFlow) {
            return this.getContactEmailValue() || bpEmailValue;
        }
        return bpEmailValue;
    }

    createBpSection() {
        this.applyFixedActingAsValue();
        const datiPrivato = [
            {
                sectionName: this.labels.selectCreateBpSection,
                fields: [
                    {
                        label: this.labels.name,
                        name: "nomeBP",
                        value: this.bpNomeValue,
                        disabled: true,
                        required: true,
                        type: "text",
                        helpText: this.labels.userValueNoCondoHelpText
                    },
                    {
                        label: this.labels.surname,
                        name: "cognomeBP",
                        value: this.bpCognomeValue,
                        disabled: true,
                        required: true,
                        type: "text"
                    },
                    {
                        label: this.labels.taxCode,
                        name: "cfBP",
                        value: this.bpCfValue,
                        disabled: true,
                        required: true,
                        type: "text"
                    },
                    {
                        label: this.labels.gender,
                        name: "sessoBP",
                        value: this.bpSessoValue,
                        disabled: true,
                        required: true,
                        type: "text"
                    },
                    {
                        label: this.labels.birthDate,
                        name: "dataNascitaBP",
                        value: this.bpDataNascitaValue,
                        disabled: true,
                        required: true,
                        type: "date"
                    },
                    {
                        label: this.labels.birthPlace,
                        name: "luogoNascitaBP",
                        value: this.bpLuogoNascitaValue,
                        disabled: true,
                        required: true,
                        type: "text"
                    },
                    /* {
                        label: this.labels.birthProvince,
                        name: "provinciaNascitaBP",
                        value: this.bpProvinciaNascitaValue,
                        disabled: true,
                        required: true,
                        type: "text"
                    },*/
                    {
                        label: this.labels.phone,
                        name: "telefonoBP",
                        value: this.resolveBpPhoneValue(this.bpTelefonoValue),
                        disabled: true,
                        required: true,
                        type: "tel"
                    },
                    {
                        label: this.labels.email,
                        name: "emailBP",
                        value: this.resolveBpEmailValue(this.bpEmailValue),
                        disabled: true,
                        required: true,
                        type: "email"
                    },
                    {
                        label: this.labels.mobilePhone,
                        name: "cellulareBP",
                        value: this.bpCellulareValue,
                        disabled: true,
                        required: true,
                        type: "tel"
                    }
                ]
            }
        ];

        const datiImprese = [
            {
                label: this.labels.businessName,
                name: "ragioneSocialeBP",
                value: this.bpRagioneSocialeValue,
                disabled: true,
                required: true,
                type: "text"
            },
            {
                label: this.labels.vatNumber,
                name: "pivaBP",
                value: this.bpPivaValue,
                disabled: true,
                required: true,
                type: "text"
            },
            {
                label: this.labels.phone,
                name: "telefonoBP",
                value: this.resolveBpPhoneValue(this.bpTelefonoValue),
                disabled: true,
                required: true,
                type: "tel"
            },
            {
                label: this.labels.email,
                name: "emailBP",
                value: this.resolveBpEmailValue(this.bpEmailValue),
                disabled: true,
                required: true,
                type: "email"
            },
            {
                label: this.labels.mobilePhone,
                name: "cellulareBP",
                value: this.bpCellulareValue,
                disabled: true,
                required: true,
                type: "tel"
            }
        ];

        if (this.isContactDrivenFlow) {
            datiPrivato[0].fields = datiPrivato[0].fields.filter((field) => field.name !== "cellulareBP");
            const mobileFieldIndex = datiImprese.findIndex((field) => field.name === "cellulareBP");
            if (mobileFieldIndex >= 0) {
                datiImprese.splice(mobileFieldIndex, 1);
            }
        }

        const datiAmministratoreCondominio = [
            {
                label: this.labels.typeRegistryRea,
                name: "tipoRegistroREA",
                value: this.bpTipoRegistroREAValue,
                disabled: false,
                required: false,
                type: "text"
            },
            {
                label: this.labels.registrationNumber,
                name: "numeroIscrizione",
                value: this.bpNumeroIscrizioneValue,
                disabled: false,
                required: false,
                type: "text"
            },
            {
                label: this.labels.legalForm,
                name: "formaGiuridica",
                value: this.bpFormaGiuridicaValue,
                disabled: false,
                required: false,
                picklistValues: [
                    { label: "SPA", value: "SPA" },
                    { label: "SRL", value: "SRL" },
                    { label: "ONLUS", value: "ONLUS" },
                    { label: this.labels.optionAltro, value: "Altro" }
                ]
            }
        ];

        const datiIndirizzoResidenza = [
            {
                sectionName: this.labels.residenceAddressSection,
                fields: [
                    {
                        label: this.labels.billingAddressCoincidence,
                        name: "coincidenzaIndirizzoFatturazione",
                        checked: this.coincidenzaIndirizzi,
                        type: "toggle",
                        isCoincidenzaIndirizzi: true
                    },
                    {
                        label: this.labels.enterResidenceAddress,
                        name: "IndirizzoResidenza",
                        isFatturazione: false,
                        address: true,
                        disabled: false,
                        required: false,
                        streetValue: this.bpViaResidenzaValue,
                        streetLabel: this.labels.street,
                        cityValue: this.bpLocalitaResidenzaValue,
                        cityLabel: this.labels.city,
                        countryValue: this.bpCountryResidenzaValue,
                        countryLabel: this.labels.country,
                        provinceValue: this.bpProvinciaResidenzaValue,
                        provinceLabel: this.labels.province,
                        postalCodeValue: this.bpCapResidenzaValue,
                        postalCodeLabel: this.labels.postalCode,
                        helpText: this.labels.residenceHelpText,
                        extraField: [
                            {
                                label: this.labels.frazione,
                                name: "residenzaFrazione",
                                value: this.bpFrazioneResidenzaValue,
                                disabled: false,
                                required: true,
                                helpText: this.labels.frazOrLocal
                            },
                            {
                                label: this.labels.streetNumber,
                                name: "residenzaCivico",
                                value: this.bpCivicoResidenzaValue,
                                disabled: false,
                                required: true,
                                helpText: this.labels.civicHelpText
                            }
                        ]
                    }
                ]
            }
        ];

        const datiIndirizzoFatturazione = [
            {
                sectionName: this.labels.billingAddressSection,
                fields: [
                    {
                        label: this.labels.enterBillingAddress,
                        name: "IndirizzoFatturazione",
                        isFatturazione: true,
                        address: true,
                        disabled: false,
                        required: false,
                        //streetValue: this.caViaFatturazioneValue,
                        streetValue: "",
                        streetLabel: this.labels.street,
                        //cityValue: this.caLocalitaFatturazioneValue,
                        cityValue: "",
                        cityLabel: this.labels.city,
                        //countryValue: this.caNazioneFatturazioneValue,
                        countryValue: "",
                        countryLabel: this.labels.country,
                        //provinceValue: this.caProvinciaFatturazioneValue,
                        provinceValue: "",
                        provinceLabel: this.labels.province,
                        //postalCodeValue: this.caCapFatturazioneValue,
                        postalCodeValue: "",
                        postalCodeLabel: this.labels.postalCode,
                        helpText: this.labels.billingHelpText,
                        extraField: [
                            {
                                label: this.labels.frazione,
                                name: "fatturazioneFrazione",
                                //value: this.caFrazioneFatturazioneValue,
                                value: "",
                                disabled: false,
                                required: true,
                                helpText: this.labels.frazOrLocal
                            },
                            {
                                label: this.labels.streetNumber,
                                name: "fatturazioneCivico",
                                //value: this.caCivicoFatturazioneValue,
                                value: "",
                                disabled: false,
                                required: true,
                                helpText: this.labels.civicHelpText
                            }
                        ]
                    }
                ]
            }
        ];

        const datiComuniUtenti = [
            {
                label: this.labels.actingAs,
                name: "inQualitaDiReferente",
                value: this.referenteInQualitaDiValue,
                disabled: true,
                required: true,
                picklistValues: [
                    {
                        label: this.labels.roleContractHolder,
                        value: "Titolare del contratto domestico"
                    },
                    {
                        label: this.labels.roleCondoAdmin,
                        value: "Amministratore di condominio"
                    },
                    {
                        label: this.labels.roleLegalRepresentative,
                        value: "Rappresentante Legale"
                    },
                    {
                        label: this.labels.roleBankruptcyTrustee,
                        value: "Curatore fallimentare"
                    }
                ],
                helpText: this.labels.roleHelpText
            }
        ];

        //PRIVATO
        if (this.tipologiaAccount === this.accountPrivato) {
            const sezioneBP = datiPrivato[0];
            sezioneBP.fields = [...sezioneBP.fields, ...datiComuniUtenti];
            datiPrivato[0].fields = sezioneBP.fields;
            this.datiBP = [...datiPrivato, ...datiIndirizzoResidenza, ...datiIndirizzoFatturazione];
        } else if (this.tipologiaAccount === this.accountPA) {
            // Data Richiesta: 20260409 - 20260409_Dettaglio_ISSUE_09042026.md - Item 64
            // Per PA: sezione BP strutturata correttamente con campo unificato cfPivaBP al posto di pivaBP
            const datiPA = [
                {
                    sectionName: this.labels.selectCreateBpSection,
                    fields: [
                        {
                            label: this.labels.businessName,
                            name: "ragioneSocialeBP",
                            value: this.bpRagioneSocialeValue,
                            disabled: true,
                            required: true,
                            type: "text"
                        },
                        {
                            label: this.labels.cfPiva,
                            name: "cfPivaBP",
                            value: this.bpCfPivaValue,
                            disabled: true,
                            required: true,
                            type: "text"
                        },
                        {
                            label: this.labels.phone,
                            name: "telefonoBP",
                            value: this.resolveBpPhoneValue(this.bpTelefonoValue),
                            disabled: true,
                            required: true,
                            type: "tel"
                        },
                        {
                            label: this.labels.email,
                            name: "emailBP",
                            value: this.resolveBpEmailValue(this.bpEmailValue),
                            disabled: true,
                            required: true,
                            type: "email"
                        },
                        {
                            label: this.labels.mobilePhone,
                            name: "cellulareBP",
                            value: this.bpCellulareValue,
                            disabled: true,
                            required: true,
                            type: "tel"
                        },
                        ...datiComuniUtenti
                    ]
                }
            ];
            if (this.isContactDrivenFlow) {
                datiPA[0].fields = datiPA[0].fields.filter((field) => field.name !== "cellulareBP");
            }
            this.datiBP = [...datiPA, ...datiIndirizzoResidenza, ...datiIndirizzoFatturazione];
        } else if (this.tipologiaAccount === this.accountImpresa) {
            // Data Richiesta: 20260420 - analisi-rework-segnalazioni-bsn.md - Item R11
            // Correzione struttura: datiBP richiede array di sezioni { sectionName, fields }.
            // Il vecchio codice trattava datiImprese[0] (campo piatto) come sezione con .fields → TypeError.
            const sezioneBP = {
                sectionName: this.labels.selectCreateBpSection,
                fields: [...datiImprese, ...datiComuniUtenti]
            };
            this.datiBP = [sezioneBP, ...datiIndirizzoResidenza, ...datiIndirizzoFatturazione];
            console.log("[R11] createBpSection - IMPRESA - datiBP:", JSON.stringify(this.datiBP));
        } else if (this.tipologiaAccount === this.accountCondominio) {
            // Data Richiesta: 20260423 - Fix condominio: i campi del BP condominio vanno inseriti manualmente
            // (relazione N:1 tra utente e condomini). Solo telefono ed email restano disabled (dal contatto
            // dell'utente loggato). ragioneSocialeBP e cfPivaBP sono vuoti e modificabili.
            // formaGiuridica è read-only e preimpostata su 'Altro'.
            // inQualitaDiReferente è read-only (prefissato ad 'Amministratore di condominio').
            // Gli indirizzi di residenza e fatturazione sono vuoti.
            const datiCondominioIdentita = [
                {
                    label: this.labels.businessName,
                    name: "ragioneSocialeBP",
                    value: "",
                    disabled: false,
                    required: true,
                    type: "text"
                },
                {
                    label: this.labels.cfPiva,
                    name: "cfPivaBP",
                    value: "",
                    disabled: false,
                    required: true,
                    type: "text"
                },
                {
                    label: this.labels.phone,
                    name: "telefonoBP",
                    value: this.resolveBpPhoneValue(this.bpTelefonoValue),
                    disabled: true,
                    required: true,
                    type: "tel"
                },
                {
                    label: this.labels.email,
                    name: "emailBP",
                    value: this.resolveBpEmailValue(this.bpEmailValue),
                    disabled: true,
                    required: true,
                    type: "email"
                }
            ];
            const datiAmministratoreCondominioCondominio = [
                {
                    label: this.labels.typeRegistryRea,
                    name: "tipoRegistroREA",
                    value: this.bpTipoRegistroREAValue,
                    disabled: false,
                    required: false,
                    type: "text"
                },
                {
                    label: this.labels.registrationNumber,
                    name: "numeroIscrizione",
                    value: this.bpNumeroIscrizioneValue,
                    disabled: false,
                    required: false,
                    type: "text"
                },
                {
                    label: this.labels.legalForm,
                    name: "formaGiuridica",
                    value: "Altro",
                    disabled: true,
                    required: false,
                    picklistValues: [
                        { label: "SPA", value: "SPA" },
                        { label: "SRL", value: "SRL" },
                        { label: "ONLUS", value: "ONLUS" },
                        { label: this.labels.optionAltro, value: "Altro" }
                    ]
                }
            ];
            const datiComuniUtentiCondominio = [
                {
                    label: this.labels.actingAs,
                    name: "inQualitaDiReferente",
                    value: this.referenteInQualitaDiValue,
                    disabled: true,
                    required: true,
                    picklistValues: [
                        {
                            label: this.labels.roleContractHolder,
                            value: "Titolare del contratto domestico"
                        },
                        {
                            label: this.labels.roleCondoAdmin,
                            value: "Amministratore di condominio"
                        },
                        {
                            label: this.labels.roleLegalRepresentative,
                            value: "Rappresentante Legale"
                        },
                        {
                            label: this.labels.roleBankruptcyTrustee,
                            value: "Curatore fallimentare"
                        }
                    ],
                    helpText: this.labels.roleHelpText
                }
            ];
            const datiIndirizzoResidenzaCondominio = [
                {
                    sectionName: this.labels.residenceAddressSection,
                    fields: [
                        {
                            label: this.labels.billingAddressCoincidence,
                            name: "coincidenzaIndirizzoFatturazione",
                            checked: this.coincidenzaIndirizzi,
                            type: "toggle",
                            isCoincidenzaIndirizzi: true
                        },
                        {
                            label: this.labels.enterResidenceAddress,
                            name: "IndirizzoResidenza",
                            isFatturazione: false,
                            address: true,
                            disabled: false,
                            required: false,
                            streetValue: "",
                            streetLabel: this.labels.street,
                            cityValue: "",
                            cityLabel: this.labels.city,
                            countryValue: "",
                            countryLabel: this.labels.country,
                            provinceValue: "",
                            provinceLabel: this.labels.province,
                            postalCodeValue: "",
                            postalCodeLabel: this.labels.postalCode,
                            helpText: this.labels.residenceHelpText,
                            extraField: [
                                {
                                    label: this.labels.frazione,
                                    name: "residenzaFrazione",
                                    value: "",
                                    disabled: false,
                                    required: true,
                                    helpText: this.labels.frazOrLocal
                                },
                                {
                                    label: this.labels.streetNumber,
                                    name: "residenzaCivico",
                                    value: "",
                                    disabled: false,
                                    required: true,
                                    helpText: this.labels.civicHelpText
                                }
                            ]
                        }
                    ]
                }
            ];
            const sezioneBP = {
                sectionName: this.labels.selectCreateBpSection,
                fields: [...datiCondominioIdentita, ...datiAmministratoreCondominioCondominio, ...datiComuniUtentiCondominio]
            };
            this.datiBP = [sezioneBP, ...datiIndirizzoResidenzaCondominio, ...datiIndirizzoFatturazione];
            console.log("[R11] createBpSection - CONDOMINIO - tipologiaAccount:", this.tipologiaAccount, "datiBP:", JSON.stringify(this.datiBP));
        } else {
            this.tipologiaAccount = "NONDEFINITO";
            this.datiBP = [];
        }
    }

    datiCa;
    caIvaInUsoValue;
    caIpaB2GValue;
    caIpaB2BValue;
    caCodiceDestinatario;
    caCigValue;
    caCupValue;
    caDataDeterminaValue;
    caNumeroDeterminaValue;
    caPressoValue;
    caViaFatturazioneValue;
    caCivicoFatturazioneValue;
    caLocalitaFatturazioneValue;
    caProvinciaFatturazioneValue;
    caCapFatturazioneValue;
    caFrazioneFatturazioneValue;
    caNazioneFatturazioneValue;

    createCASection() {
        if (this.tipologiaAccount === this.accountPrivato) {
            this.caIvaInUsoValue = "CLM01";
        }
        if (this.shouldReuseBpIvaForCa) {
            this.caIvaInUsoValue = this.bpObjectData.AQP_CL_modello__c;
        }
        const datiPa = [
            {
                sectionName: this.labels.createCaSection,
                fields: [
                    {
                        label: "IPA B2G",
                        name: "ipaB2G",
                        value: this.caIpaB2GValue,
                        disabled: false,
                        required: true,
                        helpText: this.labels.paHelpText
                    },
                    {
                        label: "CIG",
                        name: "cig",
                        value: this.caCigValue,
                        disabled: false,
                        required: false,
                        helpText: this.labels.paOnlyHelpText
                    },
                    {
                        label: "CUP",
                        name: "cup",
                        value: this.caCupValue,
                        disabled: false,
                        required: false,
                        helpText: this.labels.paOnlyHelpText
                    },
                    {
                        label: "Data determina",
                        name: "dataDetermina",
                        type: "date",
                        value: this.caDataDeterminaValue,
                        disabled: false,
                        required: false
                    },
                    {
                        label: "Numero determina",
                        name: "numeroDetermina",
                        type: "text",
                        value: this.caNumeroDeterminaValue,
                        disabled: false,
                        required: false
                    }
                ]
            }
        ];

        // Data Richiesta: 20260403 - 20260403_Dettaglio_ISSUE_03042026.md - Item 42
        const ivaInUsoField = {
            label: this.labels.ivaInUse,
            name: "ivaInUso",
            value: this.caIvaInUsoValue,
            disabled: this.shouldReuseBpIvaForCa,
            required: true,
            picklistValues: [
                {
                    label: this.labels.ivaSplitPayment,
                    value: "CLM02"
                },
                {
                    label: this.labels.ivaOrdinaryRegime,
                    value: "CLM01"
                }
            ],
            helpText: this.labels.ivaHelpText
        };

        const datiComuniUtenti = [
            {
                sectionName: this.labels.createCaSection,
                fields: [
                    ivaInUsoField,
                    // Data Richiesta: 20260402 - 20260402_UAT_Contrattualistica_Varie_Revisione.md - Item 8
                    {
                        label: this.labels.ipaB2B,
                        name: "ipaB2B",
                        value: this.caIpaB2BValue,
                        disabled: false,
                        required: false,
                        maxLength: 7,
                        helpText: this.labels.b2bHelpText
                    },
                    {
                        label: this.labels.provincePlant,
                        name: "provinciaImpianto",
                        value: this.bpProvinciaImpiantoValue,
                        disabled: false,
                        required: true,
                        picklistValues: [
                            { label: "AV", value: "AV" },
                            { label: "BA", value: "BA" },
                            { label: "BR", value: "BR" },
                            { label: "BT", value: "BT" },
                            { label: "FG", value: "FG" },
                            { label: "LE", value: "LE" },
                            { label: "TA", value: "TA" }
                        ]
                    }
                ]
            }
        ];

        const datiPersonaFisica = [
            {
                sectionName: this.labels.createCaSection,
                fields: [
                    {
                        label: this.labels.ivaInUse,
                        name: "ivaInUso",
                        value: this.caIvaInUsoValue,
                        disabled: true,
                        required: true,
                        picklistValues: [
                            {
                                label: this.labels.ivaOrdinaryRegime,
                                value: "CLM01"
                            }
                        ],
                        helpText: this.labels.ivaHelpText
                    } /* NAscondo ipa b2b per privato
                    {
                        label: this.labels.ipaB2B,
                        name: "ipaB2B",
                        value: this.caIpaB2BValue,
                        required: false,
                        helpText: this.labels.b2bHelpText
                    },*/,
                    {
                        label: this.labels.provincePlant,
                        name: "provinciaImpianto",
                        value: this.bpProvinciaImpiantoValue,
                        disabled: false,
                        required: true,
                        picklistValues: [
                            { label: "AV", value: "AV" },
                            { label: "BA", value: "BA" },
                            { label: "BR", value: "BR" },
                            { label: "BT", value: "BT" },
                            { label: "FG", value: "FG" },
                            { label: "LE", value: "LE" },
                            { label: "TA", value: "TA" }
                        ]
                    }
                ]
            }
        ];

        if (this.tipologiaAccount === this.accountCondominio || this.tipologiaAccount === this.accountImpresa) {
            this.datiCa = [...datiComuniUtenti];
        } else if (this.tipologiaAccount === this.accountPA) {
            // Data Richiesta: 20260409 - 20260409_Dettaglio_ISSUE_09042026.md - Item 59
            // Per PA il campo ivaInUso deve essere bloccato sul solo valore CLM02 (split payment/differita)
            const ivaInUsoFieldPA = {
                label: this.labels.ivaInUse,
                name: "ivaInUso",
                value: "CLM02",
                disabled: true,
                required: true,
                picklistValues: [
                    {
                        label: this.labels.ivaSplitPayment,
                        value: "CLM02"
                    }
                ],
                helpText: this.labels.ivaHelpText
            };
            this.caIvaInUsoValue = "CLM02";
            const sezioneCA = datiPa[0];
            const commonFieldsForPA = datiComuniUtenti[0].fields
                .filter((field) => field.name !== "ipaB2B" && field.name !== "ivaInUso");
            sezioneCA.fields = [ivaInUsoFieldPA, ...commonFieldsForPA, ...sezioneCA.fields];
            datiPa.fields = sezioneCA.fields;
            this.datiCa = [...datiPa];
        } else if (this.tipologiaAccount === this.accountPrivato) {
            this.caIvaInUsoValue = "CLM01";
            this.datiCa = [...datiPersonaFisica];
        } else {
            this.tipologiaAccount = "NONDEFINITO";
            this.datiCa = [];
        }
    }

    referenteNomeValue;
    referenteCognomeValue;
    referenteCfValue;
    referenteSessoValue;
    referenteDataNascitaValue;
    referenteLuogoNascitaValue;
    referenteProvinciaNascitaValue;
    referenteTelefonoValue;
    referenteEmailValue;
    referenteCellulareValue;
    referenteInQualitaDiValue;
    datiReferente;
    createContactSection() {
        this.datiReferente = [
            {
                sectionName: this.labels.personalDataSection,
                fields: [
                    {
                        label: this.labels.name,
                        name: "nomeReferente",
                        value: this.referenteNomeValue,
                        disabled: true,
                        required: true,
                        helpText: this.labels.userValueHelpText
                    },
                    {
                        label: this.labels.surname,
                        name: "cognomeReferente",
                        value: this.referenteCognomeValue,
                        disabled: true,
                        required: true,
                        helpText: this.labels.userValueHelpText
                    },
                    {
                        label: this.labels.taxCode,
                        name: "cfReferente",
                        value: this.referenteCfValue,
                        disabled: true,
                        required: true,
                        helpText: this.labels.userValueHelpText
                    },
                    {
                        label: this.labels.gender,
                        name: "sessoReferente",
                        value: this.referenteSessoValue,
                        disabled: true,
                        required: true,
                        helpText: this.labels.userValueHelpText
                    },
                    {
                        label: this.labels.birthDate,
                        name: "dataNascitaReferente",
                        value: this.referenteDataNascitaValue,
                        disabled: true,
                        required: true,
                        type: "date",
                        helpText: this.labels.userValueHelpText
                    },
                    {
                        label: this.labels.birthPlace,
                        name: "luogoNascitaReferente",
                        value: this.referenteLuogoNascitaValue,
                        disabled: true,
                        required: true,
                        helpText: this.labels.userValueHelpText
                    },
                    {
                        label: this.labels.birthProvince,
                        name: "provinciaNascitaReferente",
                        value: this.referenteProvinciaNascitaValue,
                        disabled: true,
                        required: true,
                        helpText: this.labels.userValueHelpText
                    },
                    {
                        label: this.labels.phone,
                        name: "telefonoReferente",
                        value: this.referenteTelefonoValue,
                        // Data Richiesta: 20260403 - 20260403_Dettaglio_ISSUE_03042026.md - Item 43
                        disabled: false,
                        required: true,
                        type: "tel",
                        helpText: this.labels.userValueHelpText
                    },
                    {
                        label: this.labels.email,
                        name: "emailReferente",
                        value: this.referenteEmailValue,
                        disabled: true,
                        required: true,
                        type: "email",
                        helpText: this.labels.userValueHelpText
                    },
                    {
                        label: this.labels.mobilePhone,
                        name: "cellulareReferente",
                        value: this.referenteCellulareValue,
                        disabled: true,
                        required: true,
                        type: "tel",
                        helpText: this.labels.userValueHelpText
                    }
                ]
            }
        ];
    }

    fields;
    userData;
    referenteData;

    getTipologiaContact(keyWeb) {
        if (keyWeb) {
            if (keyWeb.includes("AQP_Persona_Fisica_WEB")) {
                this.tipologiaAccount = this.accountPrivato;
            } else if (keyWeb.includes("AQP_Impresa_WEB")) {
                this.tipologiaAccount = this.accountImpresa;
            } else if (keyWeb.includes("AQP_PA_WEB")) {
                this.tipologiaAccount = this.accountPA;
            } else {
                this.tipologiaAccount = this.accountCondominio;
            }
        }
        this.applyFixedActingAsValue();
    }

    applyFixedActingAsValue() {
        const accountTypeKey = this.tipologiaAccount?.trim().toUpperCase();
        this.referenteInQualitaDiValue = this.fixedActingAsByAccountType[accountTypeKey] || null;
    }

    async connectedCallback() {
        try {
            await this.withLoading(async () => {
                //recupero i dati indirizzi esteri
                const returnOB = await this.getEsteri();
                console.log("INDIRIZZI ESTERI : ", JSON.stringify(this.structuredRegioniEstere));
                console.log("PAESI ESTERI : ", JSON.stringify(this.paesiEsteri));

                //RECUPERO I DATI DI BASE DI ACCOUNT UTENTE E CONTATTO
                const returnDati = await getDatiAnagrafici();
                this.bpObjectData = returnDati?.bpPortale;
                this.userData = returnDati?.userPortale;
                this.referenteData = returnDati?.contactPortale;
                this.getTipologiaContact(this.referenteData?.AQP_Key_WEB__c);
                //POPOLO LA SEZIONE REFERENTE
                await this.createReferenteInfo(this.referenteData);
                this.bpList = await this.getBusinessPartnerInfo(); //LA RECUPERO IN OGNI CASO
                // Data Richiesta: 20260429 - Rework NuovoAllaccio condominio: l'utente di tipo Amministratore di
                // Condominio deve poter creare manualmente un BP con dati fiscali diversi da se stesso (relazione
                // N:1 utente/condomini), come gia avviene in Voltura. La CTA "Associa BP" non deve essere mostrata
                // per i condomini.
                const isCondominioNuovoAllaccio = this.isNuovoAllaccioFlow && this.tipologiaAccount === this.accountCondominio;
                // Nuovo Allaccio/Nuovo Contratto: se l'utente non ha BP associati mostro solo CTA "Associa BP"
                // (eccezione: condominio in NuovoAllaccio puo' creare il BP direttamente nel wizard)
                if ((this.processo === "NuovoAllaccio" || this.processo === "NuovoContratto") && (!this.bpList || this.bpList.length === 0) && !this.draftBp && !this.draftCa && !isCondominioNuovoAllaccio) {
                    this.showOnlyAssociaBpCta = true;
                    this.renderBpSection = false;
                    this.renderCaSection = true;
                    this.showBP = false;
                    this.selectBP = false;
                    this.createBP = false;
                    this.createCA = true;
                    return;
                }
                //GESTIONE MULTIBP E BOTTONI
                if (this.bpList) {
                    if (this.bpList.length > 1) {
                        this.isMultiBp = true;
                    }

                    //PERMETTO LA CREAZIONE SOLO SE NON CI SONO BP OPPURE SE UTENTE AMMINISTRATORE CONDOMINIO
                    if (this.bpList.length === 0 || this.tipologiaAccount === this.accountCondominio) {
                        this.existBp = false;
                    } else if (this.tipologiaAccount !== this.accountCondominio) {
                        this.existBp = true;
                    }
                }

                this.hasInitializedContext = true;

                if (this.draftBp && this.draftCa) {
                    await this.restoreDraftRecapState();
                } else {
                    this.isCreateForm = true;
                    //GESTIONE BP
                    if (this.bpList && this.bpList.length > 0) {
                        //ESISTONO N-BP GIA ESISTENTI
                        this.showBP = false;
                        this.createBP = false;
                        this.selectBP = true;
                    } else {
                        //NON ESISTONO BP ESISTENTI-POPOLO I DATI PER CREARNE UNO NUOVO
                        this.showBP = false;
                        this.selectBP = false;
                        this.createBP = true;

                        if (this.bpObjectData) {
                            if (this.bpObjectData.length > 0) {
                                //GESTIONE MULTI BP
                                if (this.bpObjectData.length === 1) {
                                    await this.popolateBpData(this.bpObjectData[0]);
                                }
                            }

                            this.createBpSection();
                        } else if (isCondominioNuovoAllaccio) {
                            // Data Richiesta: 20260429 - Rework NuovoAllaccio condominio: per il condominio i campi del BP
                            // sono inseriti manualmente (sezione condominio in createBpSection); generiamo la sezione anche
                            // se bpObjectData e' assente.
                            this.createBpSection();
                        }
                    }

                    //CREO LA SEZIONE DEL CA
                    console.log("TICKET NUOVO ALLACCIO : ", JSON.stringify(this.ticketNuovoAllaccio));

                    this.createCASection();

                    //CREO LA SEZIONE DEL CONTATTO
                    if (this.referenteData) {
                        await this.popolateReferenteData(this.referenteData);
                        this.createContactSection();
                    }
                    this.fields = [...this.datiBP, ...this.datiCa, ...this.datiReferente];
                }
            });
        } catch (error) {
            console.log("ERRORE: ", error);
        }
    }

    // Data Richiesta: 20260403 - 20260403_Dettaglio_ISSUE_03042026.md - Item 42
    async restoreDraftRecapState() {
        if (!this.hasInitializedContext || !this.draftBp || !this.draftCa || this.isRestoringDraftRecap || this.shouldRestoreDraftRecap === false) {
            return;
        }

        this.isRestoringDraftRecap = true;
        try {
            this.isCreateForm = false;
            this.showOnlyAssociaBpCta = false;
            this.bpObjectData = this.draftBp;

            await this.popolateBpData(this.draftBp);
            await this.createBPInfoCard(this.draftBp);
            this.createBpSection();

            await this.popolateCaData(this.draftCa);
            await this.createCAInfoCard(this.draftCa);
            this.createCASection();

            this.renderBpSection = false;
            this.renderCaSection = false;
            this.showBP = false;
            this.showCA = false;
            this.selectBP = false;
            this.selectCA = false;
            this.createBP = false;
            this.createCA = false;
            this.fullRecapSection = true;
        } catch (error) {
            console.error(error);
        } finally {
            this.isRestoringDraftRecap = false;
        }
    }

    async resolvePersonalDataFromFiscalCode(fiscalCode, gender, birthDate, birthPlace, birthProvince) {
        const resolvedData = {
            gender: gender,
            birthDate: birthDate,
            birthPlace: birthPlace,
            birthProvince: birthProvince
        };

        const shouldDecode = !this.checkIsNullField(fiscalCode) && (this.checkIsNullField(gender) || this.checkIsNullField(birthDate) || this.checkIsNullField(birthPlace) || this.checkIsNullField(birthProvince));

        if (!shouldDecode) {
            return resolvedData;
        }

        try {
            const decodedData = await decodeFiscalCodePersonalData({ fiscalCode: fiscalCode });
            if (decodedData) {
                if (this.checkIsNullField(resolvedData.gender)) {
                    resolvedData.gender = decodedData.gender;
                }
                if (this.checkIsNullField(resolvedData.birthDate)) {
                    resolvedData.birthDate = decodedData.birthDate;
                }
                if (this.checkIsNullField(resolvedData.birthPlace)) {
                    resolvedData.birthPlace = decodedData.birthPlace;
                }
                if (this.checkIsNullField(resolvedData.birthProvince)) {
                    resolvedData.birthProvince = decodedData.birthProvince;
                }
            }
        } catch (error) {
            console.error("Errore nel decode CF", error);
        }

        return resolvedData;
    }

    async popolateBpData(bpObject) {
        this.bpNomeValue = bpObject.AQP_Nome__c;
        this.bpCognomeValue = bpObject.AQP_Cognome__c;
        this.bpCfValue = bpObject.AQP_Codice_Fiscale__c;
        const decodedBpData = await this.resolvePersonalDataFromFiscalCode(this.bpCfValue, bpObject.AQP_Sesso__c, bpObject.AQP_Data_di_nascita__c, bpObject.AQP_Luogo_di_nascita__c, bpObject.AQP_Provincia_di_nascita__c);
        this.bpSessoValue = decodedBpData.gender;
        this.bpDataNascitaValue = decodedBpData.birthDate;
        this.bpProvinciaNascitaValue = decodedBpData.birthProvince;
        this.bpLuogoNascitaValue = decodedBpData.birthPlace;
        this.bpTelefonoValue = this.resolveBpPhoneValue(bpObject.AQP_Telefono__c);
        this.bpEmailValue = this.resolveBpEmailValue(bpObject.AQP_Email__c);
        this.bpCellulareValue = bpObject.AQP_Cellulare__c;
        this.bpRagioneSocialeValue = bpObject.AQP_Ragione_Sociale__c;
        this.bpPivaValue = bpObject.AQP_Partita_IVA__c;
        // Data Richiesta: 20260409 - 20260409_Dettaglio_ISSUE_09042026.md - Item 64
        // Per PA: campo unificato CF/P.IVA (P.IVA se presente, altrimenti CF)
        this.bpCfPivaValue = bpObject.AQP_Partita_IVA__c || bpObject.AQP_Codice_Fiscale__c || null;
        this.bpTipoRegistroREAValue = bpObject.AQP_Tipo_Registro__c;
        this.bpNumeroIscrizioneValue = bpObject.AQP_Numero_Identificativo_Iscrizione__c;
        this.bpFormaGiuridicaValue = bpObject.AQP_Forma_giuridica__c;
        this.bpProvinciaImpiantoValue = bpObject.AQP_Provincia_impianto__c;
        const bpResidenza = await this.getAddress(bpObject?.vlocity_cmt__PremisesId__c);

        console.log("Residenza: ", JSON.stringify(bpResidenza));
        if (bpResidenza) {
            this.bpViaResidenzaValue = bpResidenza?.vlocity_cmt__StreetAddress__c;
            this.bpLocalitaResidenzaValue = bpResidenza?.vlocity_cmt__City__c;
            this.bpProvinciaResidenzaValue = bpResidenza?.vlocity_cmt__State__c;
            this.bpCapResidenzaValue = bpResidenza?.vlocity_cmt__PostalCode__c;
            //this.bpFrazioneResidenzaValue = bpResidenza?.vlocity_cmt__City__c;
            this.bpCountryResidenzaValue = bpResidenza?.vlocity_cmt__Country__c;
        } else {
            this.bpViaResidenzaValue = this.indirizzoResidenzaStreetTemp;
            this.bpLocalitaResidenzaValue = this.indirizzoResidenzaCityTemp;
            this.bpProvinciaResidenzaValue = this.indirizzoResidenzaProvinceTemp;
            this.bpCapResidenzaValue = this.indirizzoResidenzaPostalCodeTemp;
            this.bpCountryResidenzaValue = this.indirizzoResidenzaCountryTemp;
            this.bpFrazioneResidenzaValue = this.indirizzoResidenzaFrazioneTemp;
            this.bpCivicoResidenzaValue = this.indirizzoResidenzaCivicoTemp;
        }
    }

    async popolateCaData(caObject) {
        this.caIvaInUsoValue = caObject.AQP_CL_modello__c;
        this.caIpaB2GValue = caObject.AQP_Codice_Univoco_PA__c;
        this.caIpaB2BValue = caObject.AQP_Codice_Univoco_Privati_B2B__c;
        this.caCigValue = caObject.AQP_CIG__c;
        this.caCupValue = caObject.AQP_CUP__c;
        this.caDataDeterminaValue = caObject.AQP_Data_Determina__c;
        this.caNumeroDeterminaValue = caObject.AQP_Numero_Determina__c;
        this.bpProvinciaImpiantoValue = caObject.AQP_Provincia_impianto__c;

        const caFatturazione = await this.getAddress(caObject?.vlocity_cmt__PremisesId__c);

        console.log("caFatturazione: ", JSON.stringify(caFatturazione));
        if (caFatturazione) {
            this.caViaFatturazioneValue = caFatturazione.vlocity_cmt__StreetAddress__c;
            this.caLocalitaFatturazioneValue = caFatturazione.vlocity_cmt__City__c;
            this.caCapFatturazioneValue = caFatturazione.vlocity_cmt__PostalCode__c;
            this.caFrazioneFatturazioneValue = caFatturazione.vlocity_cmt__City__c;
            this.caProvinciaFatturazioneValue = caFatturazione.vlocity_cmt__State__c;
            this.caNazioneFatturazioneValue = caFatturazione.vlocity_cmt__Country__c;
        } else {
            this.caViaFatturazioneValue = this.indirizzoFatturazioneStreetTemp;
            this.caLocalitaFatturazioneValue = this.indirizzoFatturazioneCityTemp;
            this.caCapFatturazioneValue = this.indirizzoFatturazionePostalCodeTemp;
            this.caProvinciaFatturazioneValue = this.indirizzoFatturazioneProvinceTemp;
            this.caNazioneFatturazioneValue = this.indirizzoFatturazioneCountryTemp;
            this.caFrazioneFatturazioneValue = this.indirizzoFatturazioneFrazioneTemp;
            this.caCivicoFatturazioneValue = this.indirizzoFatturazioneCivicoTemp;
        }
    }

    async popolateReferenteData(contactObject) {
        this.referenteNomeValue = contactObject.FirstName;
        this.referenteCognomeValue = contactObject.LastName;
        this.referenteCfValue = contactObject.AQP_CF_dell_account__c;
        const decodedReferenteData = await this.resolvePersonalDataFromFiscalCode(this.referenteCfValue, contactObject.AQP_Sesso__c, contactObject.AQP_Data_di_nascita__c, contactObject.AQP_Luogo_di_nascita__c, contactObject.AQP_Provincia_di_nascita__c);
        this.referenteSessoValue = decodedReferenteData.gender;
        this.referenteDataNascitaValue = decodedReferenteData.birthDate;
        this.referenteLuogoNascitaValue = decodedReferenteData.birthPlace;
        this.referenteProvinciaNascitaValue = decodedReferenteData.birthProvince;
        this.referenteTelefonoValue = contactObject.Phone;
        this.referenteEmailValue = contactObject.Email;
        this.referenteCellulareValue = contactObject.MobilePhone;
    }

    checkIsNullField(fieldValue) {
        return fieldValue === null || fieldValue === undefined || fieldValue === "";
    }

    allDataJson = {};
    indirizzoResidenzaTemp;
    indirizzoResidenzaStreetTemp;
    indirizzoResidenzaCityTemp;
    indirizzoResidenzaProvinceTemp;
    indirizzoResidenzaPostalCodeTemp;
    indirizzoResidenzaCountryTemp;
    indirizzoResidenzaFrazioneTemp;
    indirizzoResidenzaCivicoTemp;

    indirizzoFatturazioneTemp;
    indirizzoFatturazioneStreetTemp;
    indirizzoFatturazioneCityTemp;
    indirizzoFatturazioneProvinceTemp;
    indirizzoFatturazionePostalCodeTemp;
    indirizzoFatturazioneCountryTemp;
    indirizzoFatturazioneFrazioneTemp;
    indirizzoFatturazioneCivicoTemp;
    validateRequiredFields(objectToValidate) {
        this.resetValidations();
        this.allDataJson = {};
        let showErrorToast = false;
        let validatedStep = true;

        console.log("OBJECTTOVALIDATE: ", JSON.stringify(objectToValidate));
        objectToValidate?.forEach((sectionField) => {
            sectionField?.fields?.forEach((inputField) => {
                const inputFieldCmp = this.template.querySelector("[data-id=" + inputField.name + "]");

                if (inputFieldCmp) {
                    //GESTIONE INDIRIZZI
                    if (inputField.address) {
                        const street = inputFieldCmp.street;
                        const city = inputFieldCmp.city;
                        const province = inputFieldCmp.province;
                        const postalCode = inputFieldCmp.postalCode;
                        const country = inputFieldCmp.country;

                        if (!this.checkIsNullField(street) && !this.checkIsNullField(city) && !this.checkIsNullField(province) && !this.checkIsNullField(postalCode) && !this.checkIsNullField(country)) {
                            let addressCombo = street + " " + city + " " + province + " " + postalCode + " " + country;
                            if (inputField.name === "IndirizzoResidenza") {
                                this.indirizzoResidenzaTemp = addressCombo;
                                this.indirizzoResidenzaStreetTemp = street;
                                this.indirizzoResidenzaCityTemp = city;
                                this.indirizzoResidenzaProvinceTemp = province;
                                this.indirizzoResidenzaPostalCodeTemp = postalCode;
                                this.indirizzoResidenzaCountryTemp = country?.trim().toUpperCase() === "ITALIA" ? "IT" : country;
                                console.log("Indirizzo Residenza Temp: ", this.indirizzoResidenzaTemp);
                            } else if (inputField.name === "IndirizzoFatturazione") {
                                this.indirizzoFatturazioneTemp = addressCombo;
                                this.indirizzoFatturazioneStreetTemp = street;
                                this.indirizzoFatturazioneCityTemp = city;
                                this.indirizzoFatturazioneProvinceTemp = province;
                                this.indirizzoFatturazionePostalCodeTemp = postalCode;
                                this.indirizzoFatturazioneCountryTemp = country?.trim().toUpperCase() === "ITALIA" ? "IT" : country;
                            }
                            this.allDataJson[inputField.name] = addressCombo ?? null;

                            //FACCIO IL PUT ANCHE DEI SINGOLI DATI INDIRIZZO
                            this.allDataJson[inputField.name + "Street"] = street;
                            this.allDataJson[inputField.name + "City"] = city;
                            this.allDataJson[inputField.name + "Province"] = province;
                            this.allDataJson[inputField.name + "PostalCode"] = postalCode;
                            this.allDataJson[inputField.name + "Country"] = country?.trim().toUpperCase() === "ITALIA" ? "IT" : country;
                        } else {
                            validatedStep = false;
                            inputFieldCmp.checkValidity();
                            inputFieldCmp.reportValidity();
                        }

                        //CAMPI EXTRA FRAZIONE E CIVICO
                        if (inputField.extraField) {
                            console.log("STO QUA : ", JSON.stringify(inputField.extraField));
                            inputField?.extraField?.forEach((extraField) => {
                                const extraCmp = this.template.querySelector("[data-id=" + extraField.name + "]");

                                if (extraCmp) {
                                    const extraValue = extraCmp.value;
                                    extraField.value = extraValue;

                                    if (extraField.required === true && this.checkIsNullField(extraValue)) {
                                        extraCmp.setCustomValidity(this.labels.requiredField);
                                        extraCmp.reportValidity();
                                        validatedStep = false;
                                    }

                                    //GESTIONE VALORI CIVICO E FRAZIONE TEMP
                                    if (extraField.name === "fatturazioneCivico") {
                                        this.indirizzoFatturazioneCivicoTemp = extraField.value;
                                    }
                                    if (extraField.name === "fatturazioneFrazione") {
                                        this.indirizzoFatturazioneFrazioneTemp = extraField.value;
                                    }

                                    if (extraField.name === "residenzaCivico") {
                                        this.indirizzoResidenzaCivicoTemp = extraField.value;
                                    }
                                    if (extraField.name === "residenzaFrazione") {
                                        this.indirizzoResidenzaFrazioneTemp = extraField.value;
                                    }

                                    this.allDataJson[extraField.name] = extraValue ?? null;
                                }
                            });
                        }
                    } else {
                        let fieldValue = inputFieldCmp.value;
                        inputField.value = fieldValue;

                        // Data Richiesta: 20260403 - 20260403_Dettaglio_ISSUE_03042026.md - Item 43
                        if (inputField.name === "telefonoReferente" && inputField.disabled === false) {
                            const phoneRegex = /^(\+39)?\s*\d{3}\s*\d{6,7}$/;
                            if (this.checkIsNullField(inputField.value)) {
                                inputFieldCmp?.setCustomValidity(this.labels.validationInserireNumeroTelefono);
                                inputFieldCmp?.reportValidity();
                                validatedStep = false;
                            } else if (!phoneRegex.test(inputField.value)) {
                                inputFieldCmp?.setCustomValidity(this.labels.validationInserireNumeroTelefonoValido);
                                inputFieldCmp?.reportValidity();
                                validatedStep = false;
                            } else {
                                inputFieldCmp?.setCustomValidity("");
                                inputFieldCmp?.reportValidity();
                            }
                        }

                        if (inputField.name === "ipaB2B" && !this.checkIsNullField(inputField.value) && inputField.value.length !== 7) {
                            inputFieldCmp?.setCustomValidity(this.labels.ipaB2BLengthError);
                            inputFieldCmp?.reportValidity();
                            validatedStep = false;
                        }

                        if (inputField.name === "ipaB2G" && !this.checkIsNullField(inputField.value) && inputField.value.length !== 6) {
                            inputFieldCmp?.setCustomValidity(this.labels.ipaB2GLengthError);
                            inputFieldCmp?.reportValidity();
                            validatedStep = false;
                        }

                        const isOptionalPaProcurementField =
                            this.tipologiaAccount === this.accountPA && (inputField.name === "cig" || inputField.name === "cup");

                        if (!isOptionalPaProcurementField && inputField.required === true && inputField.disabled === false && this.checkIsNullField(inputField.value)) {
                            inputFieldCmp?.setCustomValidity(this.labels.requiredField);
                            inputFieldCmp?.reportValidity();
                            validatedStep = false;
                        } else if (!isOptionalPaProcurementField && inputField.disabled === true && inputField.required === true && this.checkIsNullField(inputField.value)) {
                            showErrorToast = true;
                            validatedStep = false;
                        }

                        this.allDataJson[inputField.name] = inputField.value ?? null;
                    }
                }
            });
        });

        if (showErrorToast === true) {
            this.showLwrToast(this.labels.errorTitle, this.labels.missingPrefilledRequiredError);
        }
        console.log("all data json: ", JSON.stringify(this.allDataJson));
        return validatedStep;
    }

    scrollTopOfThePage() {
        window.scrollTo({ top: 0, behavior: "smooth" });
    }
    showLwrToast() {
        showCentralizedToast(this, ...arguments);
        return;
    }

    _draftBp;
    _draftCa;

    @api
    get draftBp() {
        return this._draftBp;
    }

    set draftBp(value) {
        this._draftBp = value;
        if (value && this._draftCa) {
            this.shouldRestoreDraftRecap = true;
            void this.restoreDraftRecapState();
        }
    }

    @api
    get draftCa() {
        return this._draftCa;
    }

    set draftCa(value) {
        this._draftCa = value;
        if (this._draftBp && value) {
            this.shouldRestoreDraftRecap = true;
            void this.restoreDraftRecapState();
        }
    }

    bpInfo;
    caInfo;

    async confirmData() {
        await this.withLoading(async () => {
            this.scrollTopOfThePage();
            if (this.validateRequiredFields() === true) {
                const returnCreateBp = await createBpBozza({
                    bpDataJson: JSON.stringify(this.allDataJson),
                    draftBpId: this.draftBp?.Id
                });

                console.log("returnCreateBp", returnCreateBp);

                if (returnCreateBp) {
                    this.draftBp = returnCreateBp;

                    const returnCreateCa = await createCaBozza({
                        caDataJson: JSON.stringify(this.allDataJson),
                        draftCaId: this.draftCa?.Id
                    });
                    console.log("returnCreateCa", returnCreateCa);

                    if (returnCreateCa) {
                        this.isCreateForm = false;
                        this.draftCa = returnCreateCa;
                        this.sendDataToProcesso(returnCreateBp, returnCreateCa);
                        await this.createBPInfoCard(returnCreateBp);
                        await this.createCAInfoCard(returnCreateCa);
                    }
                }
            } else return;
        });
    }

    async createBPInfoCard(returnCreateBp) {
        try {
            console.log("RITORNOBP_ ", JSON.stringify(returnCreateBp));
            const bpPhoneValue = this.resolveBpPhoneValue(returnCreateBp?.AQP_Telefono__c);
            const bpEmailValue = this.resolveBpEmailValue(returnCreateBp?.AQP_Email__c);

            let indirizzoResidenza;
            if (this.checkIsNullField(returnCreateBp?.vlocity_cmt__PremisesId__c)) {
                indirizzoResidenza = this.indirizzoResidenzaTemp;
            } else {
                const indirizzoPremise = await this.getAddress(returnCreateBp?.vlocity_cmt__PremisesId__c);
                indirizzoResidenza = indirizzoPremise?.Name;
            }

            if (this.tipologiaAccount === this.accountPrivato) {
                const decodedBpData = await this.resolvePersonalDataFromFiscalCode(returnCreateBp.AQP_Codice_Fiscale__c, returnCreateBp.AQP_Sesso__c, returnCreateBp.AQP_Data_di_nascita__c, returnCreateBp.AQP_Luogo_di_nascita__c, returnCreateBp.AQP_Provincia_di_nascita__c);
                // Data Richiesta: 20260402 - 20260402_revisione Testi MyAqp_02042026.md - Item 1
                // Data Richiesta: 20260402 - 20260402_revisione Testi MyAqp_02042026.md - Item 9
                this.bpInfo = [
                    {
                        sectionName: { label: this.labels.bpTitle },
                        sectionFields: [
                            { label: this.labels.bpCode, value: returnCreateBp.AQP_Business_Partner__c },
                            { label: this.labels.name, value: returnCreateBp.AQP_Nome__c },
                            {
                                label: this.labels.surname,
                                value: returnCreateBp.AQP_Cognome__c
                            },
                            {
                                label: this.labels.taxCode,
                                value: returnCreateBp.AQP_Codice_Fiscale__c
                            },
                            {
                                label: this.labels.residenceAddress,
                                value: indirizzoResidenza
                            }
                        ]
                    }
                ];
                return;
            } else if (this.tipologiaAccount === this.accountImpresa) {
                // Data Richiesta: 20260402 - 20260402_revisione Testi MyAqp_02042026.md - Item 1
                // Data Richiesta: 20260402 - 20260402_revisione Testi MyAqp_02042026.md - Item 4
                // Data Richiesta: 20260402 - 20260402_UAT_Contrattualistica_Varie_Revisione.md - Item 8
                this.bpInfo = [
                    {
                        sectionName: { label: this.labels.bpTitle },
                        sectionFields: [
                            { label: this.labels.bpCode, value: returnCreateBp.AQP_Business_Partner__c },
                            {
                                label: this.labels.businessName,
                                value: returnCreateBp.AQP_Ragione_Sociale__c
                            },
                            {
                                label: this.labels.vatNumber,
                                value: returnCreateBp.AQP_Partita_IVA__c
                            },
                            {
                                label: this.labels.residenceAddress,
                                value: indirizzoResidenza
                            }
                        ]
                    }
                ];
                return;
            } else if (this.tipologiaAccount === this.accountPA) {
                // Data Richiesta: 20260402 - 20260402_revisione Testi MyAqp_02042026.md - Item 1
                // Data Richiesta: 20260402 - 20260402_revisione Testi MyAqp_02042026.md - Item 10
                this.bpInfo = [
                    {
                        sectionName: { label: this.labels.bpTitle },
                        sectionFields: [
                            { label: this.labels.bpCode, value: returnCreateBp.AQP_Business_Partner__c },
                            {
                                label: this.labels.businessName,
                                value: returnCreateBp.AQP_Ragione_Sociale__c
                            },
                            {
                                label: this.labels.vatNumber,
                                value: returnCreateBp.AQP_Partita_IVA__c
                            },
                            {
                                label: this.labels.taxCode,
                                value: returnCreateBp.AQP_Codice_Fiscale__c
                            },
                            {
                                label: this.labels.residenceAddress,
                                value: indirizzoResidenza
                            }
                        ]
                    }
                ];
                return;
            } else if (this.tipologiaAccount === this.accountCondominio) {
                // Data Richiesta: 20260402 - 20260402_revisione Testi MyAqp_02042026.md - Item 1
                // Data Richiesta: 20260402 - 20260402_revisione Testi MyAqp_02042026.md - Item 2
                // Data Richiesta: 20260402 - 20260402_revisione Testi MyAqp_02042026.md - Item 3
                this.bpInfo = [
                    {
                        sectionName: { label: this.labels.bpTitle },
                        sectionFields: [
                            { label: this.labels.bpCode, value: returnCreateBp.AQP_Business_Partner__c },
                            {
                                label: this.labels.name,
                                value: returnCreateBp.AQP_Ragione_Sociale__c
                            },
                            {
                                label: this.labels.vatNumber,
                                value: returnCreateBp.AQP_Partita_IVA__c
                            },
                            {
                                label: this.labels.taxCode,
                                value: returnCreateBp.AQP_Codice_Fiscale__c
                            },
                            {
                                label: this.labels.residenceAddress,
                                value: indirizzoResidenza
                            }
                        ]
                    }
                ];
            }
            return;
        } catch (error) {
            console.error(error);
        }
    }

    async createCAInfoCard(returnCreateCa) {
        // Data Richiesta: 20260402 - 20260402_revisione Testi MyAqp_02042026.md - Item 8
        const ivaLabelMap = {
            CLM01: this.labels.ivaOrdinaryRegime,
            CLM02: this.labels.ivaSplitPayment
        };
        const ivaDisplayValue = ivaLabelMap[this.caIvaInUsoValue] || this.caIvaInUsoValue;
        try {
            console.log("PremiseId: ", JSON.stringify(returnCreateCa?.vlocity_cmt__PremisesId__c));

            let indirizzoFatturazione;
            if (this.checkIsNullField(returnCreateCa?.vlocity_cmt__PremisesId__c)) {
                indirizzoFatturazione = this.indirizzoFatturazioneTemp;
            } else {
                const indirizzoPremise = await this.getAddress(returnCreateCa?.vlocity_cmt__PremisesId__c);
                indirizzoFatturazione = indirizzoPremise?.Name;
            }

            if (this.tipologiaAccount === this.accountPA) {
                // Data Richiesta: 20260402 - 20260402_revisione Testi MyAqp_02042026.md - Item 7
                // Data Richiesta: 20260402 - 20260402_revisione Testi MyAqp_02042026.md - Item 8
                this.caInfo = [
                    {
                        sectionName: { label: this.labels.caTitle },
                        sectionFields: [
                            {
                                label: this.labels.caCode,
                                value: returnCreateCa.Name
                            },
                            {
                                label: this.labels.ivaInUse,
                                value: ivaDisplayValue
                            },
                            { label: "B2G", value: returnCreateCa.AQP_Codice_Univoco_PA__c },
                            { label: "CIG", value: returnCreateCa.AQP_CIG__c },
                            { label: "CUP", value: returnCreateCa.AQP_CUP__c },
                            { label: "Data determina", value: returnCreateCa.AQP_Data_Determina__c },
                            { label: "Numero determina", value: returnCreateCa.AQP_Numero_Determina__c },
                            {
                                label: this.labels.billingAddress,
                                value: indirizzoFatturazione
                            }
                        ]
                    }
                ];
                return;
            } else if (this.tipologiaAccount === this.accountPrivato || this.tipologiaAccount === this.accountCondominio || this.tipologiaAccount === this.accountImpresa) {
                // Data Richiesta: 20260402 - 20260402_revisione Testi MyAqp_02042026.md - Item 7
                // Data Richiesta: 20260402 - 20260402_revisione Testi MyAqp_02042026.md - Item 8
                const caFields = [
                    { label: this.labels.caCode, value: returnCreateCa.Name },
                    { label: this.labels.ivaInUse, value: ivaDisplayValue },
                    ...(this.tipologiaAccount !== this.accountPrivato
                        ? [{ label: "B2B", value: returnCreateCa.AQP_Codice_Univoco_Privati_B2B__c }]
                        : []),
                    { label: this.labels.billingAddress, value: indirizzoFatturazione }
                ];
                this.caInfo = [
                    {
                        sectionName: { label: this.labels.caTitle },
                        sectionFields: caFields
                    }
                ];
                return;
            }
        } catch (error) {
            console.error(error);
        }
    }

    async createReferenteInfo(referenteObject) {
        try {
            if (!referenteObject) {
                this.contactInfo = [];
                return;
            }
            const decodedReferenteData = await this.resolvePersonalDataFromFiscalCode(referenteObject.AQP_CF_dell_account__c, referenteObject.AQP_Sesso__c, referenteObject.AQP_Data_di_nascita__c, referenteObject.AQP_Luogo_di_nascita__c, referenteObject.AQP_Provincia_di_nascita__c);
            this.contactInfo = [
                {
                    sectionName: { label: this.labels.referentSection },
                    sectionFields: [
                        {
                            label: this.labels.customerType,
                            value: this.tipologiaAccount
                        },
                        {
                            label: this.labels.name,
                            value: referenteObject.FirstName
                        },
                        {
                            label: this.labels.surname,
                            value: referenteObject.LastName
                        },
                        { label: this.labels.taxCode, value: referenteObject.AQP_CF_dell_account__c },
                        { label: this.labels.gender, value: decodedReferenteData.gender },
                        {
                            label: this.labels.birthDate,
                            value: decodedReferenteData.birthDate
                        },
                        {
                            label: this.labels.birthPlace,
                            value: decodedReferenteData.birthPlace
                        },
                        {
                            label: this.labels.birthProvince,
                            value: decodedReferenteData.birthProvince
                        },
                        {
                            label: this.labels.mobilePhone,
                            value: referenteObject?.MobilePhone
                        }
                    ]
                }
            ];
        } catch (error) {
            console.error(error);
        }
    }

    async sendDataToProcesso(bpAccount, caAccount) {
        const accountList = { BP: bpAccount, CA: caAccount };
        this.dispatchEvent(
            new CustomEvent("createaccountresult", {
                detail: accountList
            })
        );
    }

    async handleChangeAccountData() {
        await this.withLoading(async () => {
            try {
                this.isCreateForm = true;
                this.createBpSection();
                this.createCASection();
                this.createContactSection();

                this.fields = [...this.datiBP, ...this.datiCa, ...this.datiReferente];
                console.log("DATI : ", JSON.stringify(this.fields));
            } catch (error) {
                console.error(error);
            }
        });
    }

    async withLoading(fn) {
        this.isLoading = true;
        try {
            return await fn();
        } catch (error) {
            console.error("withLoading error:", error);
            return undefined;
        } finally {
            this.isLoading = false;
        }
    }

    async getAddress(addressId) {
        const addressName = await getAddressInfo({ premiseId: addressId });
        return addressName;
    }

    noRecordFound = false;
    noRecordMessage;
    showOnlyAssociaBpCta = false;
    isBPCreationModalOpen = false;
    billingDifferentForCreateBP = false;
    residenceOrLegalAddress = {
        street: "",
        city: "",
        province: "",
        postalCode: "",
        country: "",
        frazione: "",
        civicNumber: ""
    };
    billingAddress = {
        street: "",
        city: "",
        province: "",
        postalCode: "",
        country: "",
        frazione: "",
        civicNumber: ""
    };

    get isBillingCoincidentForCreateBP() {
        return !this.billingDifferentForCreateBP;
    }

    get isCreateBpModalSubmitDisabled() {
        if (!this.isAddressDataComplete(this.residenceOrLegalAddress)) {
            return true;
        }
        if (this.billingDifferentForCreateBP && !this.isAddressDataComplete(this.billingAddress)) {
            return true;
        }
        return false;
    }

    get residenceSectionTitleForCreateBP() {
        return this.tipologiaAccount === this.accountPrivato ? this.labels.residenceAddressSection : this.labels.billingAddressSection;
    }

    get residenceAddressLabelForCreateBP() {
        return this.tipologiaAccount === this.accountPrivato ? this.labels.enterResidenceAddress : this.labels.enterBillingAddress;
    }

    async getBusinessPartnerInfo() {
        this.noRecordFound = false;
        try {
            const result = await getBpList({ processo: this.processo });
            this.bpSObjectList = result;

            if ((result?.length || 0) > 0) {
                const tempAccountList = [];
                result.forEach((acc) => {
                    const tempBp = {
                        id: acc.Id,
                        recordTitle: {
                            // Data Richiesta: 20260403 - 20260403_Revisione Testi MyAqp_03042026.md - Item 16
                            label: this.labels.name,
                            value: acc.AQP_Business_Partner__c
                        },
                        recordSubTitle: { label: this.labels.name, value: acc.Name },
                        recordFields: [
                            {
                                label: this.labels.residenceOfficeAddress,
                                value: this.checkIsNullField(acc.vlocity_cmt__PremisesId__r?.Name) === true ? this.labels.noResidenceAddress : acc?.vlocity_cmt__PremisesId__r?.Name
                            },
                            {
                                label: this.labels.taxCode,
                                value: acc.AQP_Codice_Fiscale__c
                            },
                            {
                                label: this.labels.vatNumber,
                                value: acc.AQP_Partita_Iva__c
                            }
                        ],
                        showFooter: true,
                        footer: { label: this.labels.selectBp, value: acc.Id }
                    };
                    tempAccountList.push(tempBp);
                });

                this.bpList = tempAccountList;
            } else {
                this.noRecordFound = true;
                this.noRecordMessage = this.labels.noBpMessage;
            }

            return this.bpList;
        } catch (error) {
            console.log("Error getBusinessPartnerInfo: ", error);
            this.noRecordFound = true;
            this.noRecordMessage = this.labels.noBpMessage;
            this.showAssociaOtherBp = false;
            throw error;
        }
    }

    async handleCreateBP(event) {
        // Data Richiesta: 20260420 - analisi-rework-segnalazioni-bsn.md - Item R11
        console.log("[R11] handleCreateBP - tipologiaAccount:", this.tipologiaAccount, "bpObjectData length:", this.bpObjectData?.length);
        this.selectBP = false;
        this.showBP = false;
        this.createBP = true;

        if (this.bpObjectData) {
            if (this.bpObjectData.length > 0) {
                //GESTIONE MULTI BP
                if (this.bpObjectData.length === 1) {
                    await this.popolateBpData(this.bpObjectData[0]);
                }
            }

            this.createBpSection();
        }
    }

    async handleFooterSelectBP(event) {
        const bpId = event.detail.id;
        await this.selectBusinessPartner(bpId);
    }

    async selectBusinessPartner(bpId) {
        const selectedBp = await getBpData({
            bpId: bpId
        });

        if (!selectedBp) {
            return;
        }

        await this.createBPInfoCard(selectedBp);
        this.showBP = true;
        this.selectBP = false;
        this.createBP = false;
        this.bpObjectData = selectedBp;

        if (!this.checkIsNullField(selectedBp?.vlocity_cmt__PremisesId__c)) {
            console.log("HO OTTENUTO QUESTO INDIRIZZO: ", JSON.stringify(selectedBp?.vlocity_cmt__PremisesId__c));
            const indirizzoPremise = await this.getAddress(selectedBp?.vlocity_cmt__PremisesId__c);

            console.log("HO OTTENUTO QUESTO INDIRIZZO COMPLETO: ", JSON.stringify(indirizzoPremise));

            this.indirizzoResidenzaTemp = indirizzoPremise.Name;
            this.indirizzoResidenzaStreetTemp = indirizzoPremise.vlocity_cmt__StreetAddress__c;
            this.indirizzoResidenzaCityTemp = indirizzoPremise.vlocity_cmt__City__c;
            this.indirizzoResidenzaCivicoTemp = indirizzoPremise.vlocity_cmt__UnitNumber__c;
            this.indirizzoResidenzaCountryTemp = indirizzoPremise.vlocity_cmt__Country__c;
            this.indirizzoResidenzaFrazioneTemp = indirizzoPremise.vlocity_cmt__Country__c;
            this.indirizzoResidenzaProvinceTemp = indirizzoPremise.AQP_Frazione__c;
            this.indirizzoResidenzaPostalCodeTemp = indirizzoPremise.vlocity_cmt__PostalCode__c;

            //SETTO ANCHE QUELLO DI FATTURAZIONE
            this.caViaFatturazioneValue = indirizzoPremise.vlocity_cmt__StreetAddress__c;
            this.caLocalitaFatturazioneValue = indirizzoPremise.vlocity_cmt__City__c;
            this.caCapFatturazioneValue = indirizzoPremise.vlocity_cmt__PostalCode__c;
            this.caProvinciaFatturazioneValue = indirizzoPremise.vlocity_cmt__State__c;
            this.caNazioneFatturazioneValue = indirizzoPremise.vlocity_cmt__Country__c;
            this.caFrazioneFatturazioneValue = indirizzoPremise.AQP_Frazione__c;
            this.caCivicoFatturazioneValue = indirizzoPremise.vlocity_cmt__UnitNumber__c;
        }

        //RENDERIZZO LA PARTE DI INDIRIZZO FATTURAZIONE IN QUANTO NON HO SCELTO SE COINCIDENZA O MENO INDIRIZZI > pulisco e poi aggiungo

        //RM START MOD GESTIONE CA DEL NUOVO CONTRATTO
        if (this.processo === "NuovoContratto" && this.ticketNuovoAllaccio && this.ticketNuovoAllaccio.AccountId && this.ticketNuovoAllaccio.AccountId === bpId) {
            console.log("STESSO BP DEL NUOVO ALLACCIO");
            try {
                const caNuovoAllaccio = await getCaAllaccio({ caseId: this.ticketNuovoAllaccio.Id });

                //POPOLO IL TUTTO CON I DATI DEL CA NUOVO ALLACCIO
                this.fullRecapSection = true;
                this.createCA = false;
                this.draftCa = caNuovoAllaccio;
                this.createdCaData = caNuovoAllaccio;
                console.log("CA RECUPERATO: ", JSON.stringify(caNuovoAllaccio));
                this.createCAInfoCard(caNuovoAllaccio);
                this.popolateCaData(caNuovoAllaccio);
                this.sendDataToProcesso(this.bpObjectData, caNuovoAllaccio);
                return;
            } catch (error) {
                this.showLwrToast(this.labels.errorTitle, this.labels.caNotFoundError, "error");
            }
        }

        this.createCASection();
        this.addIndirizzoFatturazione();
    }

    async handleSelectAnotherBP() {
        this.selectBP = true;
        this.showBP = false;
        this.createBP = false;
        //PULISCO I DATI PER DEL CA
        this.createCASection();
    }

    async handleChangeNewBP() {
        this.selectBP = false;
        this.showBP = false;
        this.createBP = true;

        if (this.bpObjectData) {
            if (this.bpObjectData.length > 0) {
                //GESTIONE MULTI BP
                if (this.bpObjectData.length === 1) {
                    await this.popolateBpData(this.bpObjectData[0]);
                }
            }

            this.createBpSection();
        }
    }

    async createNewBp() {
        // Data Richiesta: 20260420 - analisi-rework-segnalazioni-bsn.md - Item R11
        console.log("[R11] createNewBp - tipologiaAccount:", this.tipologiaAccount);
        this.scrollTopOfThePage();
        if (this.validateRequiredFields(this.datiBP) === true) {
            // Data Richiesta: 20260423 - Validazione P.IVA per condominio (cfPivaBP deve essere una P.IVA valida)
            if (this.tipologiaAccount === this.accountCondominio) {
                const cfPivaInputCmp = this.template.querySelector("[data-id='cfPivaBP']");
                const cfPivaValue = (this.allDataJson["cfPivaBP"] || "").trim().toUpperCase();
                let pivaIsValid = false;
                try {
                    if (cfPivaValue.length === 11) {
                        const res = await checkPIVA({ vatNumber: cfPivaValue, checkOnlyFormat: true });
                        pivaIsValid = res === "OK";
                    }
                } catch (err) {
                    console.error("[CONDOMINIO] Errore validazione P.IVA:", err);
                    pivaIsValid = false;
                }
                if (!pivaIsValid) {
                    if (cfPivaInputCmp) {
                        cfPivaInputCmp.setCustomValidity(this.labels.pivaInvalidCondominio);
                        cfPivaInputCmp.reportValidity();
                    }
                    this.showLwrToast(this.labels.errorTitle, this.labels.pivaInvalidCondominio, "error");
                    return;
                }
            }
            // Data Richiesta: 20260420 - analisi-rework-segnalazioni-bsn.md - Item R11
            console.log("[R11] createNewBp - allDataJson (post-validate):", JSON.stringify(this.allDataJson));
            await this.withLoading(async () => {
                this.allDataJson["residenzaDiversoFatturazione"] = this.coincidenzaIndirizzi === true ? "N" : "S";
                this.allDataJson["tipologiaAccount"] = this.tipologiaAccount;

                let returnCreateBp;
                try {
                    returnCreateBp = await createBpBozza({
                        bpDataJson: JSON.stringify(this.allDataJson),
                        draftBpId: this.draftBp?.Id
                    });
                } catch (error) {
                    // Data Richiesta: 20260429 - Rework NuovoAllaccio condominio: il backend (createBP) per
                    // l'amministratore di condominio esegue una pre-verifica di duplicato del BP sui dati fiscali
                    // inseriti manualmente. In caso di match esistente in anagrafica viene sollevata una
                    // AuraHandledException con messaggio user-friendly che mostriamo come toast warning, senza
                    // procedere con la creazione del BP.
                    const message = error?.body?.message || error?.message || this.labels.errorTitle;
                    this.showLwrToast(this.labels.errorTitle, message, "warning");
                    return;
                }

                console.log("returnCreateBp", returnCreateBp);

                if (returnCreateBp) {
                    console.log("DRAFTID: ", returnCreateBp.Id);
                    this.draftBp = returnCreateBp;
                    this.showBP = true;
                    this.selectBP = false;
                    this.createBP = false;
                    this.bpObjectData = returnCreateBp;
                    await this.createBPInfoCard(returnCreateBp);
                    await this.popolateBpData(returnCreateBp);
                }
            });
        } else return;
    }

    createdCaData;
    async createNewCA() {
        if (this.validateRequiredFields(this.datiCa) === true) {
            let updateCaId = null;

            //SOLO PER LA VOLTURA POSSO FARE UPDATE DEL CA (FORSE)
            if (this.processo === "Voltura" && this.draftCa?.Id) {
                updateCaId = this.draftCa?.Id;
            }

            if (this.isVoltura === true) {
                this.allDataJson["isVoltura"] = true;
            }

            await this.withLoading(async () => {
                this.allDataJson["residenzaDiversoFatturazione"] = this.coincidenzaIndirizzi ? "N" : "S";

                // Keep values collected by validation and only fallback to cached fields if needed.
                const resolvePayloadValue = (...candidates) => {
                    for (const candidate of candidates) {
                        const normalized = this.normalizeString(candidate);
                        if (normalized && normalized.toLowerCase() !== "undefined" && normalized.toLowerCase() !== "null") {
                            return normalized;
                        }
                    }
                    return null;
                };

                const billingStreet = resolvePayloadValue(this.allDataJson["IndirizzoFatturazioneStreet"], this.indirizzoFatturazioneStreetTemp, this.caViaFatturazioneValue);
                const billingCity = resolvePayloadValue(this.allDataJson["IndirizzoFatturazioneCity"], this.indirizzoFatturazioneCityTemp, this.caLocalitaFatturazioneValue);
                const billingProvince = resolvePayloadValue(this.allDataJson["IndirizzoFatturazioneProvince"], this.indirizzoFatturazioneProvinceTemp, this.caProvinciaFatturazioneValue);
                const billingPostalCode = resolvePayloadValue(this.allDataJson["IndirizzoFatturazionePostalCode"], this.indirizzoFatturazionePostalCodeTemp, this.caCapFatturazioneValue);
                const billingCountry = resolvePayloadValue(this.allDataJson["IndirizzoFatturazioneCountry"], this.indirizzoFatturazioneCountryTemp, this.caNazioneFatturazioneValue);
                const billingFrazione = resolvePayloadValue(this.allDataJson["fatturazioneFrazione"], this.indirizzoFatturazioneFrazioneTemp, this.caFrazioneFatturazioneValue);
                const billingCivico = resolvePayloadValue(this.allDataJson["fatturazioneCivico"], this.indirizzoFatturazioneCivicoTemp, this.caCivicoFatturazioneValue);

                this.allDataJson["IndirizzoFatturazioneStreet"] = billingStreet;
                this.allDataJson["IndirizzoFatturazioneCity"] = billingCity;
                this.allDataJson["IndirizzoFatturazioneProvince"] = billingProvince;
                this.allDataJson["IndirizzoFatturazionePostalCode"] = billingPostalCode;
                this.allDataJson["IndirizzoFatturazioneCountry"] = billingCountry;
                this.allDataJson["fatturazioneFrazione"] = billingFrazione;
                this.allDataJson["fatturazioneCivico"] = billingCivico;
                this.allDataJson["IndirizzoFatturazione"] = [billingStreet, billingCity, billingProvince, billingPostalCode, billingCountry].filter((value) => !this.checkIsNullField(value)).join(" ") || null;

                console.log("ALL DATA JSON: ", JSON.stringify(this.allDataJson));

                const returnCreateCa = await createCaBozza({
                    caDataJson: JSON.stringify(this.allDataJson),
                    draftCaId: updateCaId,
                    bpAccountJson: JSON.stringify(this.bpObjectData)
                });
                console.log("returnCreateCa", returnCreateCa);

                if (returnCreateCa) {
                    //this.showCA = true;
                    this.fullRecapSection = true;
                    this.createCA = false;
                    this.draftCa = returnCreateCa;
                    this.createdCaData = returnCreateCa;
                    console.log("CA CREATO: ", JSON.stringify(returnCreateCa));
                    this.createCAInfoCard(returnCreateCa);
                    this.popolateCaData(returnCreateCa);
                    this.sendDataToProcesso(this.bpObjectData, returnCreateCa);
                } else {
                    this.showLwrToast(this.labels.errorTitle, this.labels.caCreateError, "error");
                }
            });
        } else return;
    }

    async handleChangeNewCA() {
        this.showCA = false;
        this.createCA = true;

        this.createCASection();
    }

    resetValidations() {
        this.template.querySelectorAll("lightning-input, lightning-textarea, lightning-combobox").forEach((inp) => {
            inp.setCustomValidity("");
            inp.reportValidity();
        });
    }

    isForeignAddressBP = false;
    handleForeignToggleBP(event) {
        this.isForeignAddressBP = event.target.checked;
    }

    isForeignAddressCA = false;
    handleForeignToggleCA(event) {
        this.isForeignAddressCA = event.target.checked;
    }

    goToCaSection() {
        this.renderBpSection = false;
        this.renderCaSection = true;
    }

    goToBpSection() {
        // Data Richiesta: 20260402 - 20260402_revisione Testi MyAqp_02042026.md - Item 15
        this.shouldRestoreDraftRecap = false;
        this.fullRecapSection = false;
        this.renderBpSection = true;
        this.selectBP = true;
        this.showBP = false;
        this.createBP = false;
        this.renderCaSection = false;
        // Notifica il parent che BP/CA sono stati resettati (nasconde il pulsante Avanti)
        this.sendDataToProcesso(null, null);
        // Reset CA state so it renders fresh when the user proceeds again
        this.showCA = false;
        this.createCA = true;
        this.selectCA = true;
        this.caInfo = undefined;
        this.datiCa = undefined;
        this.caIvaInUsoValue = undefined;
        this.caIpaB2GValue = undefined;
        this.caIpaB2BValue = undefined;
        this.coincidenzaIndirizzi = true;
        this.bpProvinciaImpiantoValue = undefined;
    }

    async getEsteri() {
        console.log("STO IN ESTERI");
        const resultEsteri = await getAllMetadata();
        try {
            if (resultEsteri) {
                var paeseExist = [];
                for (var i of resultEsteri) {
                    if (this.structuredRegioniEstere[i.Sigla_Paese__c] == null) {
                        this.structuredRegioniEstere[i.Sigla_Paese__c] = {};
                        this.structuredRegioniEstere[i.Sigla_Paese__c].siglaPae = i.Sigla_Paese__c;
                        this.structuredRegioniEstere[i.Sigla_Paese__c].nomePae = i.Nome_Paese__c;
                        this.structuredRegioniEstere[i.Sigla_Paese__c].regioni = [];
                        var objtemp = {};
                        objtemp.nomeRegione = i.Nome_Regione__c;
                        objtemp.siglaRegione = i.Sigla_Regione__c;
                        this.structuredRegioniEstere[i.Sigla_Paese__c].regioni.push(objtemp);
                    } else {
                        var objtemp = {};
                        objtemp.nomeRegione = i.Nome_Regione__c;
                        objtemp.siglaRegione = i.Sigla_Regione__c;
                        this.structuredRegioniEstere[i.Sigla_Paese__c].regioni.push(objtemp);
                    }
                    if (paeseExist.indexOf(i.Sigla_Paese__c) == -1) {
                        paeseExist.push(i.Sigla_Paese__c);
                        this.paesiEsteri.push({ attributes: null, label: i.Nome_Paese__c, validFor: [], value: i.Sigla_Paese__c });
                    } else {
                        continue;
                    }
                }
            }
        } catch (error) {
            console.error("Errore nel recupero metadata:", error);
        }
    }

    get getForeignCountryOptions() {
        return this.paesiEsteri;
    }

    regioniEstereResidenza = [];
    get getForeignProvinceOptionsBP() {
        return this.regioniEstereResidenza;
    }

    get getForeignProvinceOptionsCA() {
        return this.regioniEstereFatturazione;
    }

    handleChangeForeignBP(event) {
        const sigla = event.detail.country;

        var listaRegioni = this.structuredRegioniEstere[sigla].regioni;
        const optionsTemp = [];
        for (var i of listaRegioni) {
            optionsTemp.push({ label: i.nomeRegione, value: i.siglaRegione });
        }

        this.regioniEstereResidenza = optionsTemp;
    }

    regioniEstereFatturazione = [];
    handleChangeForeignCA(event) {
        const sigla = event.detail.country;
        var listaRegioni = this.structuredRegioniEstere[sigla].regioni;
        const optionsTemp = [];
        for (var i of listaRegioni) {
            optionsTemp.push({ label: i.nomeRegione, value: i.siglaRegione });
        }

        this.regioniEstereFatturazione = optionsTemp;
    }

    handlefullRecap() {
        this.fullRecapSection = false;
        this.showBP = false;
        this.selectBP = false;
        this.createBP = false;
        this.renderBpSection = false;
        this.renderCaSection = true;
        this.createCA = true;
        this.createCASection(); // PULISCO PRIMA DATI
        this.addIndirizzoFatturazione();
    }

    addIndirizzoFatturazione() {
        const datiIndirizzoFatturazione = [
            {
                sectionName: this.labels.billingAddressSection,
                fields: [
                    {
                        label: this.labels.billingAddressCoincidence,
                        name: "coincidenzaIndirizzoFatturazione",
                        checked: this.coincidenzaIndirizzi,
                        type: "toggle",
                        isCoincidenzaIndirizzi: true,
                        address: false
                    },
                    {
                        label: this.labels.enterBillingAddress,
                        name: "IndirizzoFatturazione",
                        address: true,
                        disabled: false,
                        required: false,
                        isFatturazione: true,
                        streetValue: "",
                        streetLabel: this.labels.street,
                        cityValue: "",
                        cityLabel: this.labels.city,
                        countryValue: "",
                        countryLabel: this.labels.country,
                        provinceValue: "",
                        provinceLabel: this.labels.province,
                        postalCodeValue: "",
                        postalCodeLabel: this.labels.postalCode,
                        helpText: this.labels.billingHelpText,
                        extraField: [
                            {
                                label: this.labels.frazione,
                                name: "fatturazioneFrazione",
                                value: "",
                                disabled: false,
                                required: true,
                                helpText: this.labels.frazOrLocal
                            },
                            {
                                label: this.labels.streetNumber,
                                name: "fatturazioneCivico",
                                value: "",
                                disabled: false,
                                required: true,
                                helpText: this.labels.civicHelpText
                            }
                        ]
                    }
                ]
            }
        ];

        //AGGIUNGO LA PARTE INDIRIZZO FATTURAZIONE
        this.datiCa = [...this.datiCa, ...datiIndirizzoFatturazione];
    }

    handleCoincidenzaIndirizzi(event) {
        this.coincidenzaIndirizzi = event.target.checked;
        console.log("handelCoinInd: ", this.coincidenzaIndirizzi);
        this.datiBP = [...this.datiBP]; // RIFORZO IL RENDERING
        this.datiCa = [...this.datiCa]; // RIFORZO IL RENDERING
    }

    goToAssociaBP() {
        this.redirectToAssociaBpPage();
    }
    
    redirectToAssociaBpPage() {
        this[NavigationMixin.Navigate]({
            type: "comm__namedPage",
            attributes: { name: "AQP_Associazione_BP__c" }
        });
    }

    get canShowBpCreationRequestButton() {
        return this.tipologiaAccount !== this.accountCondominio;
    }

    getProfiloForBpCreation() {
        if (this.tipologiaAccount === this.accountImpresa) {
            return "Impresa";
        }
        if (this.tipologiaAccount === this.accountPA) {
            return "Pubblica Amministrazione";
        }
        if (this.tipologiaAccount === this.accountCondominio) {
            return "Condominio";
        }
        return "Persona Fisica";
    }

    resetBPCreationModalData() {
        this.billingDifferentForCreateBP = false;
        this.residenceOrLegalAddress = {
            street: "",
            city: "",
            province: "",
            postalCode: "",
            country: "",
            frazione: "",
            civicNumber: ""
        };
        this.billingAddress = {
            street: "",
            city: "",
            province: "",
            postalCode: "",
            country: "",
            frazione: "",
            civicNumber: ""
        };
    }

    async openBPCreationModal() {
        if (!this.canShowBpCreationRequestButton) {
            return;
        }
        this.isLoading = true;
        try {
            const precheck = await requestBPCreation({
                profilo: this.getProfiloForBpCreation()
            });

            if (precheck?.canProceed === true) {
                this.resetBPCreationModalData();
                this.isBPCreationModalOpen = true;
                return;
            }

            const message = precheck?.message || "Si e verificato un errore";
            if (this.processo === "NuovoAllaccio" && message === "Esiste gia un codice cliente associabile con i tuoi dati.") {
                this.redirectToAssociaBpPage();
                return;
            }
            const variant = /errore/i.test(message) ? "error" : "warning";
            this.showLwrToast("Attenzione", message, variant);
        } catch (error) {
            const errorMessage = error?.body?.message || error?.message || "Si e verificato un errore";
            this.showLwrToast(this.labels.errorTitle, errorMessage, "error");
        } finally {
            this.isLoading = false;
        }
    }

    closeBPCreationModal() {
        this.isBPCreationModalOpen = false;
    }

    handleBillingDifferentForCreateBP(event) {
        this.billingDifferentForCreateBP = !event.target.checked;
    }

    handleResidenceAddressChangeForCreateBP(event) {
        const normalizedAddress = this.normalizeAddressPayload(event.detail);
        this.residenceOrLegalAddress = {
            ...this.residenceOrLegalAddress,
            street: normalizedAddress.street,
            city: normalizedAddress.city,
            province: normalizedAddress.province,
            postalCode: normalizedAddress.postalCode,
            country: normalizedAddress.country
        };
    }

    handleBillingAddressChangeForCreateBP(event) {
        const normalizedAddress = this.normalizeAddressPayload(event.detail);
        this.billingAddress = {
            ...this.billingAddress,
            street: normalizedAddress.street,
            city: normalizedAddress.city,
            province: normalizedAddress.province,
            postalCode: normalizedAddress.postalCode,
            country: normalizedAddress.country
        };
    }

    handleAddressExtraFieldForCreateBP(event) {
        const scope = event.target.dataset.scope;
        const name = event.target.name;
        const value = this.normalizeString(event.target.value);
        if (scope === "residence-create-bp") {
            this.residenceOrLegalAddress = {
                ...this.residenceOrLegalAddress,
                [name]: value
            };
        } else if (scope === "billing-create-bp") {
            this.billingAddress = {
                ...this.billingAddress,
                [name]: value
            };
        }
    }

    isAddressDataComplete(addressData) {
        if (!addressData) {
            return false;
        }
        return Boolean(addressData.street && addressData.city && addressData.province && addressData.postalCode && addressData.country && addressData.frazione && addressData.civicNumber);
    }

    normalizeAddressPayload(addressDetail) {
        const countryRaw = this.normalizeString(addressDetail?.country);
        let countryNormalized = countryRaw;
        if (countryRaw && (countryRaw.toLowerCase() === "italy" || countryRaw.toLowerCase() === "italia")) {
            countryNormalized = "IT";
        }

        return {
            street: this.normalizeString(addressDetail?.street),
            city: this.normalizeString(addressDetail?.city),
            province: this.normalizeString(addressDetail?.province),
            postalCode: this.normalizeString(addressDetail?.postalCode),
            country: countryNormalized
        };
    }

    normalizeString(value) {
        if (value === null || value === undefined) {
            return "";
        }
        return String(value).trim();
    }

    validateCreateBpModalFields() {
        let isValid = true;

        const residenceCmp = this.template.querySelector("[data-id='residence-address-create-bp']");
        residenceCmp?.reportValidity();
        if (!this.isAddressDataComplete(this.residenceOrLegalAddress)) {
            isValid = false;
        }

        const residenceExtra = this.template.querySelectorAll("[data-scope='residence-create-bp']");
        residenceExtra.forEach((inp) => {
            if (!inp.value || String(inp.value).trim() === "") {
                inp.setCustomValidity(this.labels.requiredField);
                inp.reportValidity();
                isValid = false;
            } else {
                inp.setCustomValidity("");
                inp.reportValidity();
            }
        });

        if (this.billingDifferentForCreateBP) {
            const billingCmp = this.template.querySelector("[data-id='billing-address-create-bp']");
            billingCmp?.reportValidity();
            if (!this.isAddressDataComplete(this.billingAddress)) {
                isValid = false;
            }

            const billingExtra = this.template.querySelectorAll("[data-scope='billing-create-bp']");
            billingExtra.forEach((inp) => {
                if (!inp.value || String(inp.value).trim() === "") {
                    inp.setCustomValidity(this.labels.requiredField);
                    inp.reportValidity();
                    isValid = false;
                } else {
                    inp.setCustomValidity("");
                    inp.reportValidity();
                }
            });
        }

        return isValid;
    }

    async handleSubmitBPCreationAndAssociation() {
        if (!this.validateCreateBpModalFields()) {
            return;
        }

        this.isLoading = true;
        try {
            const result = await createAndAssignBusinessPartner({
                profilo: this.getProfiloForBpCreation(),
                residenceOrLegalAddress: this.residenceOrLegalAddress,
                billingDifferent: this.billingDifferentForCreateBP,
                billingAddress: this.billingDifferentForCreateBP ? this.billingAddress : null
            });

            if (!result?.success || !result?.businessPartnerId) {
                throw new Error(result?.message || "Errore in creazione/associazione BP.");
            }

            this.closeBPCreationModal();
            this.showOnlyAssociaBpCta = false;
            this.renderBpSection = false;
            this.renderCaSection = true;
            this.showBP = true;
            this.selectBP = false;
            this.createBP = false;
            this.createCA = true;

            await this.getBusinessPartnerInfo();
            await this.selectBusinessPartner(result.businessPartnerId);
            this.showLwrToast("Operazione completata", "Codice cliente creato e associato correttamente.", "success");
        } catch (error) {
            const errorMessage = error?.body?.message || error?.message || "Errore in creazione/associazione BP.";
            this.showLwrToast(this.labels.errorTitle, errorMessage, "error");
        } finally {
            this.isLoading = false;
        }
    }
}