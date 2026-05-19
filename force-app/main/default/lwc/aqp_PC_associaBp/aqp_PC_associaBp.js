import { LightningElement, track } from 'lwc';
import { withBasePath } from 'c/aQP_urlUtils';
import getAccountRecordTypeForCurrentUser from '@salesforce/apex/AQP_AssociaBPController.getAccountRecordTypeForCurrentUser';
import deleteContentDocument from '@salesforce/apex/AQP_AssociaBPController.deleteContentDocument';
import findBusinessPartner from '@salesforce/apex/AQP_AssociaBPController.findBusinessPartner';
import requestBPCreation from '@salesforce/apex/AQP_AssociaBPController.requestBPCreation';
import insertBPcreationCase from '@salesforce/apex/AQP_AssociaBPController.insertBPcreationCase';
import getUserMainContact from '@salesforce/apex/AQP_PC_ProcessiController.getUserMainContact';
import handleUpload from '@salesforce/apex/AQP_AssociaBPController.restrictFileUpload';
import Toast from "lightning/toast";
import { NavigationMixin } from 'lightning/navigation';
import { getCaseOrigin } from "c/aqp_pc_platformdetector";

/** Custom Labels (UI) */
import AQP_AssociaBP_PersonaFisica from '@salesforce/label/c.AQP_AssociaBP_PersonaFisica';
import AQP_AssociaBP_Condominio from '@salesforce/label/c.AQP_AssociaBP_Condominio';
import AQP_AssociaBP_Impresa from '@salesforce/label/c.AQP_AssociaBP_Impresa';
import AQP_AssociaBP_PubblicaAmministrazione from '@salesforce/label/c.AQP_AssociaBP_PubblicaAmministrazione';

import AQP_AssociaBP_TitolareDelContratto from '@salesforce/label/c.AQP_AssociaBP_TitolareDelContratto';
import AQP_AssociaBP_RappresentanteLegale from '@salesforce/label/c.AQP_AssociaBP_RappresentanteLegale';
import AQP_AssociaBP_Altro from '@salesforce/label/c.AQP_AssociaBP_Altro';

import AQP_AssociaBP_Referente from '@salesforce/label/c.AQP_AssociaBP_Referente';
import AQP_AssociaBP_Amministratore from '@salesforce/label/c.AQP_AssociaBP_Amministratore';

import AQP_AssociaBP_Button_Next from '@salesforce/label/c.AQP_AssociaBP_Button_Next';
import AQP_AssociaBP_Button_Confirm from '@salesforce/label/c.AQP_AssociaBP_Button_Confirm';

import AQP_AssociaBP_Label_CF_Condominio from '@salesforce/label/c.AQP_AssociaBP_Label_CF_Condominio';
import AQP_AssociaBP_Label_CF from '@salesforce/label/c.AQP_AssociaBP_Label_CF';
import AQP_AssociaBP_Label_CF_PIVA from '@salesforce/label/c.AQP_AssociaBP_Label_CF_PIVA';

import AQP_AssociaBP_Mock_NotFound from '@salesforce/label/c.AQP_AssociaBP_Mock_NotFound';
import AQP_AssociaBP_Mock_TakenInCharge from '@salesforce/label/c.AQP_AssociaBP_Mock_TakenInCharge';
import AQP_AssociaBP_Mock_ValidBP from '@salesforce/label/c.AQP_AssociaBP_Mock_ValidBP';

import AQP_AssociaBP_Summary_Title from '@salesforce/label/c.AQP_AssociaBP_Summary_Title';
import AQP_AssociaBP_Summary_CodiceClienteBP from '@salesforce/label/c.AQP_AssociaBP_Summary_CodiceClienteBP';
import AQP_AssociaBP_Summary_Profilo from '@salesforce/label/c.AQP_AssociaBP_Summary_Profilo';
import AQP_AssociaBP_Summary_InQualitaDi from '@salesforce/label/c.AQP_AssociaBP_Summary_InQualitaDi';
import AQP_AssociaBP_Summary_CF_PIVA from '@salesforce/label/c.AQP_AssociaBP_Summary_CF_PIVA';

import AQP_AssociaBP_Placeholder_MessaggioFinale from '@salesforce/label/c.AQP_AssociaBP_Placeholder_MessaggioFinale';
import AQP_AssociaBP_Error_Verifica from '@salesforce/label/c.AQP_AssociaBP_Error_Verifica';
import LABEL_TOAST_TITLE_ERROR from "@salesforce/label/c.AQP_PC_Toast_Title_Error";
import AQP_PC_Errore_Upload_Verb_Nom from "@salesforce/label/c.AQP_PC_Errore_Upload_Verb_Nom";
import AQP_PC_Errore_Upload_Cert_Fisc from "@salesforce/label/c.AQP_PC_Errore_Upload_Cert_Fisc";
import AQP_PC_Errore_Upload_Dich_Sost from "@salesforce/label/c.AQP_PC_Errore_Upload_Dich_Sost";
import LABEL_BACK_BUTTON from "@salesforce/label/c.AQP_PC_Button_Indietro";
import LABEL_ASSOCIATE_BP from "@salesforce/label/c.AQP_PC_Associate_BP";
import LABEL_SUMMARY from "@salesforce/label/c.AQP_PC_Recap_Step";
import LABEL_CUSTOMER_DATA from "@salesforce/label/c.AQP_PC_CustomerData";
import LABEL_UPLOAD from "@salesforce/label/c.AQP_PC_Documento_Caricato";
import LABEL_HOME_BUTTON from "@salesforce/label/c.AQP_PC_HomeButton";
import LABEL_LOADING from "@salesforce/label/c.AQP_PC_Loading";
import LABEL_WARNING from "@salesforce/label/c.AQP_PC_Toast_Title_Warning";
import LABEL_ERROR_MESSAGE from "@salesforce/label/c.AQP_PC_BollWeb_Message_Generico_Errore";
import LABEL_CONDOMINIUM_TAX_CODE from "@salesforce/label/c.AQP_PC_Condominium_Tax_Code_Assignment_Certificate";
import LABEL_SUBSTITUTE_DECLARATION from "@salesforce/label/c.AQP_PC_SubstituteDeclarationofAppointment";
import LABEL_APPOINTMENT_MINUTES from "@salesforce/label/c.AQP_PC_AppointmentMinutes";
import LABEL_HURRAH from "@salesforce/label/c.AQP_PC_MessageHurrah";
import LABEL_IN_PROGRESS from "@salesforce/label/c.AQP_PC_MessageInLavorazione";
import LABEL_TICKET_DETAIL from  "@salesforce/label/c.AQP_PC_Gototicketdetails";

import LABEL_MAX_MODULES from "@salesforce/label/c.AQP_PC_Massimo_9_Moduli";
import LABEL_BP_CREATION_REQUEST from "@salesforce/label/c.AQP_PC_BP_Creation_Request";
import LABEL_OPTION_YES from "@salesforce/label/c.AQP_PC_Option_Yes";
import LABEL_OPTION_NO from "@salesforce/label/c.AQP_PC_Option_No";
import LABEL_BILLING_ADDRESS_COINCIDENCE from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Billing_Address_Coincidence";
import LABEL_RESIDENCE_ADDRESS_SECTION from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Residence_Address_Section";
import LABEL_BILLING_ADDRESS_SECTION from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Billing_Address_Section";
import LABEL_ENTER_RESIDENCE_ADDRESS from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Enter_Residence_Address";
import LABEL_ENTER_BILLING_ADDRESS from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Enter_Billing_Address";
import LABEL_CITY from "@salesforce/label/c.AQP_PC_CreaAnagrafica_City";
import LABEL_STREET from "@salesforce/label/c.AQP_PC_Label_Via";
import LABEL_COUNTRY from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_Address_Country";
import LABEL_PROVINCE from "@salesforce/label/c.AQP_PC_Label_Provincia";
import LABEL_POSTAL_CODE from "@salesforce/label/c.AQP_PC_Label_CAP";
import LABEL_STREET_NUMBER from "@salesforce/label/c.AQP_PC_StreetNumber";
import LABEL_FRAZIONE from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Frazione";
import LABEL_REQUIRED_FIELD from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Required_Field";
import LABEL_FRAZIONE_HELP from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Fraction_Help_Text";
import LABEL_CIVIC_HELP from "@salesforce/label/c.AQP_PC_CreaAnagrafica_Civic_Help_Text";

/** Namespace: Label testuali per UI */
const L = Object.freeze({
    PERSONA_FISICA: AQP_AssociaBP_PersonaFisica,
    CONDOMINIO: AQP_AssociaBP_Condominio,
    IMPRESA: AQP_AssociaBP_Impresa,
    PA: AQP_AssociaBP_PubblicaAmministrazione,
    QUALIFICA_TITOLARE: AQP_AssociaBP_TitolareDelContratto,
    QUALIFICA_RAPPRESENTANTE: AQP_AssociaBP_RappresentanteLegale,
    QUALIFICA_ALTRO: AQP_AssociaBP_Altro,
    REFERENTE: AQP_AssociaBP_Referente,
    AMMINISTRATORE: AQP_AssociaBP_Amministratore,
    BTN_NEXT: AQP_AssociaBP_Button_Next,
    BTN_CONFIRM: AQP_AssociaBP_Button_Confirm,
    LABEL_CF_CONDOMINIO: AQP_AssociaBP_Label_CF_Condominio,
    LABEL_CF: AQP_AssociaBP_Label_CF,
    LABEL_CF_PIVA: AQP_AssociaBP_Label_CF_PIVA,
    MOCK_NOT_FOUND: AQP_AssociaBP_Mock_NotFound,
    MOCK_TAKEN_IN_CHARGE: AQP_AssociaBP_Mock_TakenInCharge,
    MOCK_VALID_BP: AQP_AssociaBP_Mock_ValidBP,
    SUMMARY_TITLE: AQP_AssociaBP_Summary_Title,
    SUMMARY_BP: AQP_AssociaBP_Summary_CodiceClienteBP,
    SUMMARY_PROFILE: AQP_AssociaBP_Summary_Profilo,
    SUMMARY_AS: AQP_AssociaBP_Summary_InQualitaDi,
    SUMMARY_CF_PIVA: AQP_AssociaBP_Summary_CF_PIVA,
    PLACEHOLDER_FINAL_MESSAGE: AQP_AssociaBP_Placeholder_MessaggioFinale,
    ERROR_VERIFY: AQP_AssociaBP_Error_Verifica,
    MAX_MODULES: LABEL_MAX_MODULES,
    TOAST_TITLE_ERROR: LABEL_TOAST_TITLE_ERROR,
    ERRORE_UPLOAD_VERB_NOM: AQP_PC_Errore_Upload_Verb_Nom,
    ERRORE_UPLOAD_CERT_FISC: AQP_PC_Errore_Upload_Cert_Fisc,
    ERRORE_UPLOAD_DICH_SOST: AQP_PC_Errore_Upload_Dich_Sost

});

/** Costanti italiane per i VALUE delle combobox (back-end contract) */
const IT = Object.freeze({
    PERSONA_FISICA: 'Persona Fisica',
    CONDOMINIO: 'Condominio',
    IMPRESA: 'Impresa',
    PA: 'Pubblica Amministrazione',
    REFERENTE: 'Referente',
    AMMINISTRATORE: 'Amministratore',
    QUALIFICA_TITOLARE: 'Titolare del Contratto',
    QUALIFICA_RAPPRESENTANTE: 'Rappresentante Legale',
    QUALIFICA_ALTRO: 'Altro'
});

/** RecordType -> VALORE ITALIANO di profilo (back-end) */
const RECORDTYPE_TO_PROFILO = Object.freeze(new Map([
    ['AQP_Condominio_WEB', IT.CONDOMINIO],
    ['AQP_Impresa_WEB', IT.IMPRESA],
    ['AQP_PA_WEB', IT.PA],
    ['AQP_Persona_Fisica_WEB', IT.PERSONA_FISICA],
    ['AQP_Condominio', IT.CONDOMINIO],
    ['AQP_Impresa', IT.IMPRESA],
    ['AQP_PA', IT.PA],
    ['AQP_Privato', IT.PERSONA_FISICA]
]));

/** Default qualifica per PROFILO (in italiano, per back-end) */
const PROFILO_TO_QUALIFICA = Object.freeze({
    [IT.PERSONA_FISICA]: IT.QUALIFICA_TITOLARE,
    [IT.IMPRESA]: IT.QUALIFICA_RAPPRESENTANTE,
    // Data Richiesta: 20260427 - 20260427_richieste_utente_chat_27042026.md - Item 2
    [IT.PA]: IT.REFERENTE
});

/** Alias profilo possibili lato UI -> valore ITALIANO per back-end */
const PROFILO_ALIASES_TO_IT = Object.freeze(new Map([
    [IT.PERSONA_FISICA, IT.PERSONA_FISICA],
    [IT.CONDOMINIO, IT.CONDOMINIO],
    [IT.IMPRESA, IT.IMPRESA],
    [IT.PA, IT.PA],
    ['Individual', IT.PERSONA_FISICA],
    ['Private Individual', IT.PERSONA_FISICA],
    ['Condominium', IT.CONDOMINIO],
    ['Business', IT.IMPRESA],
    ['Company', IT.IMPRESA],
    ['Public Administration', IT.PA]
]));

export default class Aqp_associaBp extends NavigationMixin(LightningElement) {
    customEtichette = {
        SUMMARY_BP: AQP_AssociaBP_Summary_CodiceClienteBP,
        SUMMARY_PROFILE: AQP_AssociaBP_Summary_Profilo,
        backButton: LABEL_BACK_BUTTON,
        associateBP: LABEL_ASSOCIATE_BP,
        summary: LABEL_SUMMARY,
        customerData: LABEL_CUSTOMER_DATA,
        inQualitaDi: AQP_AssociaBP_Summary_InQualitaDi,
        caricato: LABEL_UPLOAD,
        homeButton: LABEL_HOME_BUTTON,
        loading: LABEL_LOADING,
        warning: LABEL_WARNING,
        error: LABEL_ERROR_MESSAGE,
        condominiumTaxCode: LABEL_CONDOMINIUM_TAX_CODE,
        substituteDeclaration: LABEL_SUBSTITUTE_DECLARATION,
        appointmentMinutes: LABEL_APPOINTMENT_MINUTES,
        hurrah: LABEL_HURRAH,
        inProgress: LABEL_IN_PROGRESS,
        ticketDetail: LABEL_TICKET_DETAIL,
        bpCreationRequest: LABEL_BP_CREATION_REQUEST,
        modalConfirm: AQP_AssociaBP_Button_Confirm,
        optionYes: LABEL_OPTION_YES,
        optionNo: LABEL_OPTION_NO,
        billingAddressCoincidence: LABEL_BILLING_ADDRESS_COINCIDENCE,
        residenceAddressSection: LABEL_RESIDENCE_ADDRESS_SECTION,
        billingAddressSection: LABEL_BILLING_ADDRESS_SECTION,
        enterResidenceAddress: LABEL_ENTER_RESIDENCE_ADDRESS,
        enterBillingAddress: LABEL_ENTER_BILLING_ADDRESS,
        city: LABEL_CITY,
        street: LABEL_STREET,
        country: LABEL_COUNTRY,
        province: LABEL_PROVINCE,
        postalCode: LABEL_POSTAL_CODE,
        streetNumber: LABEL_STREET_NUMBER,
        frazione: LABEL_FRAZIONE,
        requiredField: LABEL_REQUIRED_FIELD,
        frazioneHelp: LABEL_FRAZIONE_HELP,
        civicHelp: LABEL_CIVIC_HELP
    }
    
    @track currentStep = '1';
    @track isLoading = false;
    @track showForm = true;
    @track previousStep = '';
    @track isNextDisabled = true;

    @track uploadedVerbaleNomina = false;
    @track uploadedDichiarazioneSostitutiva = false;
    @track uploadedCertificatoFiscale = false;

    // Dati input
    @track bpCode = '';
    /** ATTENZIONE: profilo e qualifica sono in ITALIANO (value combobox) */
    @track profilo = '';
    @track qualifica = '';
    @track codiceFiscale = '';

    @track esitoVerificaIdro; // 'OK' | 'KO' | 'WIP'
    @track messaggioFinale = L.PLACEHOLDER_FINAL_MESSAGE;
    @track riepilogoFields = [];
    @track isBPCreationModalOpen = false;
    @track billingDifferent = false;
    @track residenceOrLegalAddress = {
        street: '',
        city: '',
        province: '',
        postalCode: '',
        country: '',
        frazione: '',
        civicNumber: ''
    };
    @track billingAddress = {
        street: '',
        city: '',
        province: '',
        postalCode: '',
        country: '',
        frazione: '',
        civicNumber: ''
    };


    max9moduli = L.MAX_MODULES;
    @track accountRecordType;

    @track uploadedFiles = {
        certificatoFiscale: null,
        dichiarazioneSostitutiva: null,
        verbaleNomina: null
    };

    /** UI: label tradotte, value in ITALIANO fisso per back-end */
    profiliOptions = [
        { label: L.PERSONA_FISICA, value: IT.PERSONA_FISICA },
        { label: L.CONDOMINIO, value: IT.CONDOMINIO },
        { label: L.IMPRESA, value: IT.IMPRESA },
        { label: L.PA, value: IT.PA }
    ];

    qualificaOptions = [
        { label: L.REFERENTE, value: IT.REFERENTE },
        { label: L.AMMINISTRATORE, value: IT.AMMINISTRATORE }
    ];

    stepNavMap = new Map();
    acceptedFormats = ['.pdf', '.jpg', '.jpeg', '.png', '.doc', '.docx'];

    /* ====== GETTERS ====== */
    get isFirstStep() { return this.currentStep === '1'; }
    get isStep2() { return this.currentStep === '2'; }
    get isStep3() { return this.currentStep === '3'; }
    get isStep4() { return this.currentStep === '4'; }

    get nextButtonLabel() {
        return this.currentStep === '4' ? L.BTN_CONFIRM : L.BTN_NEXT;
    }

    get isCondominio() { return this.profilo === IT.CONDOMINIO; }
    get isPersonaFisica() { return this.profilo === IT.PERSONA_FISICA; }
    get isImpresa() { return this.profilo === IT.IMPRESA; }
    get isPA() { return this.profilo === IT.PA; }

    get isReferente() { return this.qualifica === IT.REFERENTE; }
    get isAmministratore() { return this.qualifica === IT.AMMINISTRATORE; }
    get notReferente() { return !this.isReferente; }
    get notAmministratore() { return !this.isAmministratore; }

    get cfInputLabel() {
        if (this.isCondominio) return L.LABEL_CF_CONDOMINIO;
        if (this.isPersonaFisica) return L.LABEL_CF;
        return L.LABEL_CF_PIVA;
    }

    get showFeedbackCertificatoFiscale() { return this.uploadedCertificatoFiscale; }
    get showFeedbackDichiarazioneSostitutiva() { return this.uploadedDichiarazioneSostitutiva && this.isReferente; }
    get showFeedbackVerbaleNomina() { return this.uploadedVerbaleNomina && this.isAmministratore; }

    get uploadedRequiredFiles() {
        return this.isPersonaFisica ||
               this.isImpresa ||
               this.isPA ||
               (
                   this.uploadedFiles.certificatoFiscale != null &&
                   (
                       (this.isAmministratore && this.uploadedFiles.verbaleNomina != null) ||
                       (this.isReferente && this.uploadedFiles.dichiarazioneSostitutiva != null)
                   )
               );
    }

    get referenteClasses() {
        return `slds-p-around_small ${this.isReferente ? '' : 'slds-hide'}`;
    }
    get amministratoreClasses() {
        return `slds-p-around_small ${this.isAmministratore ? '' : 'slds-hide'}`;
    }

    get associazioneOk() { return this.esitoVerificaIdro === 'OK'; }
    get isWarningOutcome() { return this.esitoVerificaIdro === 'WIP'; }
    get isErrorOutcome() { return this.esitoVerificaIdro === 'KO'; }
    get residenceSectionTitle() {
        return this.isPersonaFisica ? this.customEtichette.residenceAddressSection : this.customEtichette.billingAddressSection;
    }
    get residenceAddressLabel() {
        return this.isPersonaFisica ? this.customEtichette.enterResidenceAddress : this.customEtichette.enterBillingAddress;
    }
    get isModalSubmitDisabled() {
        if (!this.isAddressDataComplete(this.residenceOrLegalAddress)) {
            return true;
        }
        if (this.billingDifferent && !this.isAddressDataComplete(this.billingAddress)) {
            return true;
        }
        return false;
    }
    get isBillingCoincident() {
        return !this.billingDifferent;
    }

    get profiloBackendValue() {
        if (this.profilo && PROFILO_ALIASES_TO_IT.has(this.profilo)) {
            return PROFILO_ALIASES_TO_IT.get(this.profilo);
        }
        return IT.PERSONA_FISICA;
    }

    /* ====== LIFECYCLE ====== */
    connectedCallback() {
        getAccountRecordTypeForCurrentUser()
            .then(result => {
                this.accountRecordType = result;
                // Profilo in ITALIANO in base al RecordType, fallback Persona Fisica
                if (result && RECORDTYPE_TO_PROFILO.has(result)) {
                    this.profilo = RECORDTYPE_TO_PROFILO.get(result);
                } else {
                    this.profilo = IT.PERSONA_FISICA;
                }
            })
            .catch(() => {
                this.profilo = IT.PERSONA_FISICA;
            });
    }

    renderedCallback() {
        this.addValidationListeners();
    }

    /* ====== NAVIGAZIONE ====== */
    handleNext() {
        this.getFormDataByStep();
        const step = parseInt(this.currentStep, 10);
        console.log('IsReferente: ' + this.isReferente);

        if (step === 1) {
            if (this.isCondominio) {
                this.currentStep = '2';
                this.stepNavMap.set('2', '1');
                this.isNextDisabled = true;
            } else {
                // set di default qualifica (ITALIANO, per back-end)
                this.qualifica = PROFILO_TO_QUALIFICA[this.profilo] || null;
                this.mockConfermaAssociazione();
                this.currentStep = '3';
                this.stepNavMap.set('3', '1');
            }
        }

        if (step === 2) {
            this.mockConfermaAssociazione();
            this.currentStep = '3';
            this.previousStep = '2';
            this.stepNavMap.set('3', '2');
        }

        if (step === 3) {
            this.verifyBP().then(() => {
                this.showForm = false;
                this.previousStep = '3';
                this.stepNavMap.set('4', '3');
            });
            return;
        }
    }

    handlePrevious() {
        const step = parseInt(this.currentStep, 10);
        if (step > 1) {
            this.validateFields();
            const tempStep = this.showForm ? this.currentStep : '4';
            this.currentStep = this.stepNavMap.get(tempStep);
            this.stepNavMap.delete(tempStep);
        }
        this.showForm = true;
        this.isNextDisabled = false;
    }

    /* ====== FILE UPLOAD ====== */
    async handleUploadFinishedCertificatoFiscale(event) {
        const uploaded = event.detail.files[0];
        const uploadReturn = await this.handleDocUpload(uploaded.documentId);
        if(uploadReturn == 'OK'){
            
            if (this.uploadedCertificatoFiscale) {
                deleteContentDocument({ contentDocumentId: this.uploadedFiles.certificatoFiscale.id })
                    .catch(() => {});
            }
            this.uploadedFiles.certificatoFiscale = {
                id: uploaded.documentId,
                name: uploaded.name
            };
            this.uploadedCertificatoFiscale = true;
            this.validateFields();
        }
        else{
            console.error(uploadReturn);
            this.showToast(L.TOAST_TITLE_ERROR, L.ERRORE_UPLOAD_CERT_FISC, 'error');
        }
        
    }

    async handleUploadFinishedDichiarazioneSostitutiva(event) {
        const uploaded = event.detail.files[0];
        const uploadReturn = await this.handleDocUpload(uploaded.documentId);
        if(uploadReturn == 'OK'){
            if (this.uploadedDichiarazioneSostitutiva) {
                deleteContentDocument({ contentDocumentId: this.uploadedFiles.dichiarazioneSostitutiva.id })
                    .catch(() => {});
            }
            this.uploadedFiles.dichiarazioneSostitutiva = {
                id: uploaded.documentId,
                name: uploaded.name
            };
            this.uploadedDichiarazioneSostitutiva = true;
            this.validateFields();
        }
        else{
            console.error(uploadReturn);
            this.showToast(L.TOAST_TITLE_ERROR, L.ERRORE_UPLOAD_DICH_SOST, 'error');
        }
        
    }

    
    async handleUploadFinishedvVerbaleNomina(event) {
        const uploaded = event.detail.files[0];
        const uploadReturn = await this.handleDocUpload(uploaded.documentId);
        if(uploadReturn == 'OK'){
            if (this.uploadedVerbaleNomina) {
                deleteContentDocument({ contentDocumentId: this.uploadedFiles.verbaleNomina.id })
                    .catch(() => {});
            }
            this.uploadedFiles.verbaleNomina = {
                id: uploaded.documentId,
                name: uploaded.name
            };
            this.uploadedVerbaleNomina = true;
            this.validateFields();
        }
        else{
            console.error(uploadReturn);
            this.showToast(L.TOAST_TITLE_ERROR, L.ERRORE_UPLOAD_VERB_NOM, 'error');
        }
        
    }

    /* ====== RESET ====== */
    backToFirstStep() {
        this.codiceFiscale = null;
        this.bpCode = null;
        this.uploadedFiles = {
            certificatoFiscale: null,
            dichiarazioneSostitutiva: null,
            verbaleNomina: null
        };
        this.uploadedCertificatoFiscale = false;
        this.uploadedDichiarazioneSostitutiva = false;
        this.uploadedVerbaleNomina = false;
        this.showForm = true;
        this.currentStep = '1';
        this.stepNavMap.clear();
    }

    /* ====== MOCK ====== */
    mockVerificaIdro() {
        if (this.bpCode === '00000000') {
            this.messaggioFinale = L.MOCK_NOT_FOUND;
            this.esitoVerificaIdro = 'KO';
        } else if (this.bpCode === 'Z9999999') {
            this.messaggioFinale = L.MOCK_TAKEN_IN_CHARGE;
            this.esitoVerificaIdro = 'OK';
        } else {
            this.messaggioFinale = L.MOCK_VALID_BP;
            this.esitoVerificaIdro = 'OK';
        }
    }

    async mockConfermaAssociazione() {
        if(!this.isCondominio){
            const contact = await getUserMainContact();
            if (contact === null) {
                this.codiceFiscale = null;
            }
            else{
                this.codiceFiscale = contact.AQP_CF_dell_account__c != null ? contact.AQP_CF_dell_account__c : contact.AQP_Codice_Fiscale__c;
                if(contact.AQP_Partita_IVA__c != null){
                    this.codiceFiscale += '/' + contact.AQP_Partita_IVA__c;
                }
            }
        }
        
        this.riepilogoFields = [
            {
                sectionName: { label: L.SUMMARY_TITLE },
                sectionFields: [
                    { label: L.SUMMARY_BP, value: this.bpCode },
                    { label: L.SUMMARY_PROFILE, value: this.profilo }, // valore ITALIANO
                    { label: L.SUMMARY_AS, value: this.qualifica },    // valore ITALIANO
                    { label: L.SUMMARY_CF_PIVA, value: this.codiceFiscale }
                ]
            }
        ];
    }

    /* ====== FORM ====== */
    getFormDataByStep() {
        if (this.isFirstStep === true) {
            const bp = this.template.querySelector("[data-id='bp-code-input']");
            const cf = this.template.querySelector("[data-id='codice-fiscale-input']");
            this.bpCode = bp ? bp.value : this.bpCode;
            if (!this.isCondominio && cf) {
                this.codiceFiscale = cf.value;
            }
        } else if (this.isStep2 === true) {
            const cf = this.template.querySelector("[data-id='codice-fiscale-input']");
            if (cf) this.codiceFiscale = cf.value;
        }
    }

    handleQualificaChange(event) {
        this.qualifica = event.detail.value; // valore ITALIANO
        console.log('isReferente: ' + this.isReferente);
    }

    addValidationListeners() {
        const inputs = this.template.querySelectorAll('lightning-input, lightning-combobox');
        inputs.forEach(input => {
            input.addEventListener('change', this.validateFields.bind(this));
            input.addEventListener('blur', this.validateFields.bind(this));
            input.addEventListener('keyup', this.validateFields.bind(this));
        });
    }

    validateFields() {
        const inputs = this.template.querySelectorAll('lightning-input, lightning-combobox');
        let isValid = true;
        inputs.forEach(input => {
            const isRequired = input.required;
            const isDisabled = input.disabled;
            const value = input.value;
            if (isRequired && !isDisabled && (!value || String(value).trim() === '')) {
                isValid = false;
            }
        });
        this.isNextDisabled = !isValid || (this.isStep2 && !this.uploadedRequiredFiles);
    }

    /* ====== SERVER CALL ====== */
    async verifyBP() {
        this.isLoading = true;
        try {
            const res = await findBusinessPartner({
                bpCode: (this.bpCode || '').trim(),
                codice: (this.codiceFiscale || '').trim(),
                profilo: this.profiloBackendValue,   // ITALIANO
                qualifica: this.qualifica, // ITALIANO
                uploadedFiles: this.uploadedFiles
            });
            if (res) {
                // Data Richiesta: 20260413 - 20260413_Dettaglio_ISSUE_13042026.md - Item 79
                const isWipMessage =
                    res.includes('Abbiamo già preso in carico la tua richiesta di associazione') ||
                    res.includes('Abbiamo preso in carico la tua richiesta di associazione');
                const isClasseContabileError = /classe contabile/i.test(res) && /profilazione/i.test(res);

                if (isWipMessage) {
                    this.messaggioFinale = res;
                    this.esitoVerificaIdro = 'WIP';
                } else if (isClasseContabileError) {
                    this.messaggioFinale = res;
                    this.esitoVerificaIdro = 'KO';
                } else {
                    this.messaggioFinale = res;
                    this.esitoVerificaIdro = 'OK';
                }
            } else {
                this.messaggioFinale = L.ERROR_VERIFY;
                this.esitoVerificaIdro = 'KO';
            }
        } catch (e) {
            this.messaggioFinale = e?.body?.message || L.ERROR_VERIFY;
            this.esitoVerificaIdro = 'KO';
        } finally {
            this.isLoading = false;
        }
    }

    async handleRequestBPCreation() {
        this.isLoading = true;
        try {
            const res = await requestBPCreation({
                profilo: this.profiloBackendValue
            });

            if (res?.canProceed === true) {
                this.resetBPCreationModalData();
                this.isBPCreationModalOpen = true;
                return;
            }

            // Data Richiesta: 20260409 - 20260409_Dettaglio_ISSUE_09042026.md - Item 62
            // Se esiste già un BP associabile con i dati fiscali, redirige alla pagina di associazione
            if (res?.message === 'Esiste gia un codice cliente associabile con i tuoi dati.') {
                window.location.href = withBasePath('associazione-bp');
                return;
            }

            // Data Richiesta: 20260401 - 20260401_Dettaglio_ISSUE_01042026.md - Item 5
            const responseMessage = res?.message || L.ERROR_VERIFY;
            if (!/errore/i.test(responseMessage)) {
                this.messaggioFinale = L.MOCK_TAKEN_IN_CHARGE;
                this.esitoVerificaIdro = 'WIP';
                this.showForm = false;
                return;
            }
            this.messaggioFinale = res?.message || L.ERROR_VERIFY;
            this.esitoVerificaIdro = /errore/i.test(this.messaggioFinale) ? 'KO' : 'OK';
            this.showForm = false;
        } catch (e) {
            this.messaggioFinale = e?.body?.message || L.ERROR_VERIFY;
            this.esitoVerificaIdro = 'KO';
            this.showForm = false;
        } finally {
            this.isLoading = false;
        }
    }

    handleCloseBPCreationModal() {
        this.isBPCreationModalOpen = false;
    }

    handleBillingDifferentChange(event) {
        this.billingDifferent = !event.target.checked;
    }

    handleResidenceAddressChange(event) {
        this.residenceOrLegalAddress = {
            ...this.residenceOrLegalAddress,
            street: event.detail.street,
            city: event.detail.city,
            province: event.detail.province,
            postalCode: event.detail.postalCode,
            country: event.detail.country
        };
    }

    handleBillingAddressChange(event) {
        this.billingAddress = {
            ...this.billingAddress,
            street: event.detail.street,
            city: event.detail.city,
            province: event.detail.province,
            postalCode: event.detail.postalCode,
            country: event.detail.country
        };
    }

    handleAddressExtraFieldChange(event) {
        const scope = event.target.dataset.scope;
        const name = event.target.name;
        const value = event.target.value;
        if (scope === 'residence') {
            this.residenceOrLegalAddress = {
                ...this.residenceOrLegalAddress,
                [name]: value
            };
        } else if (scope === 'billing') {
            this.billingAddress = {
                ...this.billingAddress,
                [name]: value
            };
        }
    }

    async handleSubmitBPCreationCase() {
        const isValid = this.validateModalFields();
        if (!isValid) {
            return;
        }

        this.isLoading = true;
        try {
            const res = await insertBPcreationCase({
                profilo: this.profiloBackendValue,
                residenceOrLegalAddress: this.residenceOrLegalAddress,
                billingDifferent: this.billingDifferent,
                billingAddress: this.billingDifferent ? this.billingAddress : null,
                origin: getCaseOrigin()
            });
            // Data Richiesta: 20260401 - 20260401_Dettaglio_ISSUE_01042026.md - Item 5
            if (res) {
                this.isBPCreationModalOpen = false;
                this.messaggioFinale = L.MOCK_TAKEN_IN_CHARGE;
                this.esitoVerificaIdro = 'WIP';
                this.showForm = false;
                return;
            }
            this.isBPCreationModalOpen = false;
            this.messaggioFinale = res || L.ERROR_VERIFY;
            this.esitoVerificaIdro = 'OK';
            this.showForm = false;
        } catch (e) {
            this.showToast(L.TOAST_TITLE_ERROR, e?.body?.message || L.ERROR_VERIFY, 'error');
        } finally {
            this.isLoading = false;
        }
    }

    validateModalFields() {
        let isValid = true;

        const residenceCmp = this.template.querySelector("[data-id='residence-address']");
        if (residenceCmp) {
            residenceCmp.reportValidity();
        }
        if (!this.isAddressDataComplete(this.residenceOrLegalAddress)) {
            isValid = false;
        }

        const residenceExtra = this.template.querySelectorAll("[data-scope='residence']");
        residenceExtra.forEach((inp) => {
            if (!inp.value || String(inp.value).trim() === '') {
                inp.setCustomValidity(this.customEtichette.requiredField);
                inp.reportValidity();
                isValid = false;
            } else {
                inp.setCustomValidity('');
                inp.reportValidity();
            }
        });

        if (this.billingDifferent) {
            const billingCmp = this.template.querySelector("[data-id='billing-address']");
            if (billingCmp) {
                billingCmp.reportValidity();
            }
            if (!this.isAddressDataComplete(this.billingAddress)) {
                isValid = false;
            }
            const billingExtra = this.template.querySelectorAll("[data-scope='billing']");
            billingExtra.forEach((inp) => {
                if (!inp.value || String(inp.value).trim() === '') {
                    inp.setCustomValidity(this.customEtichette.requiredField);
                    inp.reportValidity();
                    isValid = false;
                } else {
                    inp.setCustomValidity('');
                    inp.reportValidity();
                }
            });
        }

        return isValid;
    }

    isAddressDataComplete(addressData) {
        if (!addressData) {
            return false;
        }
        return Boolean(
            addressData.street &&
            addressData.city &&
            addressData.province &&
            addressData.postalCode &&
            addressData.country &&
            addressData.frazione &&
            addressData.civicNumber
        );
    }

    resetBPCreationModalData() {
        this.billingDifferent = false;
        this.residenceOrLegalAddress = {
            street: '',
            city: '',
            province: '',
            postalCode: '',
            country: '',
            frazione: '',
            civicNumber: ''
        };
        this.billingAddress = {
            street: '',
            city: '',
            province: '',
            postalCode: '',
            country: '',
            frazione: '',
            civicNumber: ''
        };
    }

    /* ====== NAV ====== */
    goToHome() {
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: { url: '/' }
        });
    }

    // Data Richiesta: 20260408 - 20260408_Dettaglio_ISSUE_08042026.md - Item 53
    async handleDocUpload(cDocumentId) {
        const upReturn = await handleUpload({
            contentDocumentId: cDocumentId,
            bpCode: this.bpCode || null
        });

        return upReturn;
    }
    
    showToast(toastTitle, toastMessage, toastVariant) {
        const fullMessage = `${toastTitle}: ${toastMessage}`;

        Toast.show(
            {
                label: fullMessage,
                // message: "\u00A0", non-breaking space per far leggere tutto nel titolo su mobile
                mode: "dismissible",
                variant: toastVariant
            },
            this
        );
    }
}