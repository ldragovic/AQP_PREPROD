import { LightningElement, track, wire } from "lwc";
import { CurrentPageReference, NavigationMixin } from "lightning/navigation";
import { getCaseOrigin } from "c/aqp_pc_platformdetector";

// Apex
import getBusinessPartnerByAccountId from "@salesforce/apex/AQP_PC_ReclamoBP_Controller.getBusinessPartnerByAccountId";
import createCase from "@salesforce/apex/AQP_PC_ProcessiController.createWebCase";
import getCurrentUserContactId from "@salesforce/apex/AQP_PC_ReclamoBP_Controller.getCurrentUserContactId";
import findExistingCase from "@salesforce/apex/AQP_PC_ReclamoBP_Controller.findExistingCase";

// Custom Labels
import LABEL_INFO from "@salesforce/label/c.AQP_PC_Reclamo_Disassoc_Info";
import LABEL_BUTTON from "@salesforce/label/c.AQP_PC_Button_Effettua_Reclamo";
import LABEL_PAGE_TITLE from "@salesforce/label/c.AQP_PC_Reclamo_Disassoc_Title";
import LABEL_SUCCESS_TITLE from "@salesforce/label/c.AQP_PC_Toast_Title_Success";
import LABEL_SUCCESS_MESSAGE from "@salesforce/label/c.AQP_PC_Reclamo_Success_Message";
import LABEL_ERROR_TITLE from "@salesforce/label/c.AQP_PC_Toast_Title_Error";
import LABEL_SUBMITTING_TITLE from "@salesforce/label/c.AQP_PC_Reclamo_Submitting_Title";
import LABEL_SUBMITTING_MESSAGE from "@salesforce/label/c.AQP_PC_Reclamo_Submitting_Message";
import LABEL_HOME_BUTTON from "@salesforce/label/c.AQP_PC_HomeButton";
import LABEL_GO_TO_TICKET_DETAILS from "@salesforce/label/c.AQP_PC_Gototicketdetails";
import LABEL_BP_CODE from "@salesforce/label/c.AQP_PC_Label_CodiceBP";
import LABEL_NAME from "@salesforce/label/c.AQP_PC_Label_Nome";
import LABEL_SURNAME from "@salesforce/label/c.AQP_PC_RecordDetail_Label_Surname";
import LABEL_TAX_CODE from "@salesforce/label/c.AQP_PC_Label_CodiceFiscale";
import LABEL_COMPANY_NAME from "@salesforce/label/c.AQP_PC_Label_RagioneSociale";
import LABEL_VAT_NUMBER from "@salesforce/label/c.AQP_PC_Label_PartitaIVA";
import LABEL_SUPPLY_ADDRESS from "@salesforce/label/c.AQP_PC_RecordDetail_Label_SupplyAddress";
import LABEL_PHONE from "@salesforce/label/c.AQP_PC_RecordDetail_Label_Phone";
import LABEL_EMAIL from "@salesforce/label/c.AQP_PC_RecordDetail_Label_Email";
import LABEL_NOT_AVAILABLE from "@salesforce/label/c.AQP_PC_RecordDetail_NA";
import LABEL_GENERIC_ERROR from "@salesforce/label/c.AQP_PC_Generic_Error";
import LABEL_RECLAMO_EXISTING_OPEN from "@salesforce/label/c.AQP_PC_Reclamo_Existing_Open_Message";
import LABEL_RECLAMO_PARAM_ACCOUNT_MISSING from "@salesforce/label/c.AQP_PC_Reclamo_Param_Account_Missing";
import LABEL_RECLAMO_PARAM_CONTACT_MISSING from "@salesforce/label/c.AQP_PC_Reclamo_Param_Contact_Missing";
import LABEL_RECLAMO_NO_BP_FOUND_ACCOUNT from "@salesforce/label/c.AQP_PC_Reclamo_No_BP_Found_For_Account";
import LABEL_RECLAMO_LOAD_DATA_ERROR from "@salesforce/label/c.AQP_PC_Reclamo_Load_Data_Error";
import LABEL_RECLAMO_BP_CARD_TITLE from "@salesforce/label/c.AQP_PC_Reclamo_BP_Card_Title";
import LABEL_RECLAMO_BP_CARD_TITLE_PERSON from "@salesforce/label/c.AQP_PC_Reclamo_BP_Card_Title_Person";
import LABEL_RECLAMO_BP_CARD_TITLE_COMPANY from "@salesforce/label/c.AQP_PC_Reclamo_BP_Card_Title_Company";
import LABEL_RECLAMO_SECTION_PERSONAL_DATA from "@salesforce/label/c.AQP_PC_Reclamo_Section_Personal_Data";
import LABEL_RECLAMO_SECTION_CONTACT_ADDRESS from "@salesforce/label/c.AQP_PC_Reclamo_Section_Contact_Address";
import LABEL_RECLAMO_CASE_SUBJECT from "@salesforce/label/c.AQP_PC_Reclamo_Case_Subject";
import LABEL_RECLAMO_CASE_DESCRIPTION from "@salesforce/label/c.AQP_PC_Reclamo_Case_Description";
import LABEL_RECLAMO_SENDING_ERROR from "@salesforce/label/c.AQP_PC_Reclamo_Sending_Error";

export default class AQP_PC_ReclamoDisassocBP extends NavigationMixin(LightningElement) {
    @track bpCardInfo;
    bpCardTitle = LABEL_RECLAMO_BP_CARD_TITLE;

    accountId;
    userContactId; // <-- contact dell'utente corrente (salvato nel componente)
    _paramsResolved = false;

    isSubmitting = false;
    showSuccess = false;
    showError = false;
    showExisting = false;

    tassonomiaRichiesta = "Multicanale - Richiesta - Contestazione Associazione BP";

    inlineError;
    errorText;
    complaintId;
    complaintNumber;

    labels = {
        info: LABEL_INFO,
        button: LABEL_BUTTON,
        pageTitle: LABEL_PAGE_TITLE,
        successTitle: LABEL_SUCCESS_TITLE,
        successMessage: LABEL_SUCCESS_MESSAGE,
        errorTitle: LABEL_ERROR_TITLE,
        submittingTitle: LABEL_SUBMITTING_TITLE,
        submittingMessage: LABEL_SUBMITTING_MESSAGE,
        homeButton: LABEL_HOME_BUTTON,
        goToTicketDetails: LABEL_GO_TO_TICKET_DETAILS,
        bpCode: LABEL_BP_CODE,
        name: LABEL_NAME,
        surname: LABEL_SURNAME,
        taxCode: LABEL_TAX_CODE,
        companyName: LABEL_COMPANY_NAME,
        vatNumber: LABEL_VAT_NUMBER,
        supplyAddress: LABEL_SUPPLY_ADDRESS,
        phone: LABEL_PHONE,
        email: LABEL_EMAIL,
        notAvailable: LABEL_NOT_AVAILABLE,
        genericError: LABEL_GENERIC_ERROR,
        existingOpenMessage: LABEL_RECLAMO_EXISTING_OPEN,
        missingAccountParam: LABEL_RECLAMO_PARAM_ACCOUNT_MISSING,
        missingContactParam: LABEL_RECLAMO_PARAM_CONTACT_MISSING,
        noBpFoundForAccount: LABEL_RECLAMO_NO_BP_FOUND_ACCOUNT,
        loadDataError: LABEL_RECLAMO_LOAD_DATA_ERROR,
        bpCardTitlePerson: LABEL_RECLAMO_BP_CARD_TITLE_PERSON,
        bpCardTitleCompany: LABEL_RECLAMO_BP_CARD_TITLE_COMPANY,
        sectionPersonalData: LABEL_RECLAMO_SECTION_PERSONAL_DATA,
        sectionContactAddress: LABEL_RECLAMO_SECTION_CONTACT_ADDRESS,
        caseSubject: LABEL_RECLAMO_CASE_SUBJECT,
        caseDescription: LABEL_RECLAMO_CASE_DESCRIPTION,
        sendingError: LABEL_RECLAMO_SENDING_ERROR
    };

    @wire(CurrentPageReference)
    async parseState(ref) {
        if (!ref || this._paramsResolved) return;

        const st = ref.state || {};
        this.accountId = st.accountId || st.c__accountId || null;
        this.userContactId = st.contactId || st.c__contactId || null;
        this._paramsResolved = true;

        if (!this.accountId) {
            this.inlineError = this.labels.missingAccountParam;
            return;
        }

        if (!this.userContactId) {
            this.inlineError = this.labels.missingContactParam;
            return;
        }

        const found = await this.lookupExistingCase();
        if (found) {
            this.showExisting = true;
            return;
        }

        this.loadBP();
    }

    get labelInfo() {
        return this.labels.info;
    }

    get labelButton() {
        return this.labels.button;
    }

    get labelPageTitle() {
        return this.labels.pageTitle;
    }

    get labelSuccessTitle() {
        return this.labels.successTitle;
    }

    get labelSuccessMessage() {
        return this.labels.successMessage;
    }

    get labelErrorTitle() {
        return this.labels.errorTitle;
    }

    get labelSubmittingTitle() {
        return this.labels.submittingTitle;
    }

    get labelSubmittingMessage() {
        return this.labels.submittingMessage;
    }

    get labelHomeButton() {
        return this.labels.homeButton;
    }

    get labelGoToTicketDetails() {
        return this.labels.goToTicketDetails;
    }

    get isActionDisabled() {
        return !this.accountId || !this.bpCardInfo || this.isAnyOverlay;
    }

    get isAnyOverlay() {
        return this.isSubmitting || this.showSuccess || this.showError || this.showExisting;
    }

    get hasComplaintId() {
        return !!this.complaintId;
    }

    get existingMessage() {
        return this.labels.existingOpenMessage;
    }

    // --- STEP 1: prendo Contact dell'utente corrente ---
    async loadUserContactId() {
        try {
            this.userContactId = await getCurrentUserContactId();
        } catch (e) {
            // se fallisce, continuo comunque (la verifica "existing" richiede il contact)
            this.userContactId = null;
        }
    }

    // --- STEP 2: cerco un Case già aperto in base ai 3 criteri ---
    async lookupExistingCase() {
        try {
            if (!this.userContactId) return false; // senza contact non posso applicare il filtro richiesto
            const res = await findExistingCase({
                accountId: this.accountId,
                contactId: this.userContactId,
                tassonomiaName: this.tassonomiaRichiesta
            });

            if (res && res.Id) {
                this.complaintId = res.Id;
                this.complaintNumber = res.CaseNumber || null;
                return true;
            }
            return false;
        } catch (e) {
            // in caso d’errore nella ricerca, proseguo col flusso standard
            return false;
        }
    }


    async loadBP() {
        this.inlineError = undefined;
        try {
            const acc = await getBusinessPartnerByAccountId({ accountId: this.accountId });
            if (!acc) {
                this.inlineError = this.labels.noBpFoundForAccount;
                this.bpCardInfo = undefined;
                return;
            }

            const isPrivato = acc?.RecordType?.DeveloperName === "AQP_Privato";
            const anagrafica = isPrivato
                ? [
                      { label: this.labels.bpCode, value: safe(acc.AQP_Business_Partner__c) },
                      { label: this.labels.name, value: safe(acc.AQP_Nome__c || acc.Name) },
                      { label: this.labels.surname, value: safe(acc.AQP_Cognome__c) },
                      { label: this.labels.taxCode, value: safe(acc.AQP_Codice_Fiscale__c) }
                  ]
                : [
                      { label: this.labels.bpCode, value: safe(acc.AQP_Business_Partner__c) },
                      { label: this.labels.companyName, value: safe(acc.AQP_Ragione_Sociale__c || acc.Name) },
                      { label: this.labels.taxCode, value: safe(acc.AQP_Codice_Fiscale__c) },
                      { label: this.labels.vatNumber, value: safe(acc.AQP_Partita_Iva__c) }
                  ];

            const indirizzi = [
                { label: this.labels.supplyAddress, value: safe(acc?.vlocity_cmt__PremisesId__r?.Name) },
                { label: this.labels.phone, value: safe(acc.Phone) },
                { label: this.labels.email, value: safe(acc.PersonEmail || acc.AQP_Email__c) }
            ];

            this.bpCardTitle = isPrivato ? this.labels.bpCardTitlePerson : this.labels.bpCardTitleCompany;
            // Data Richiesta: 20260410 - 20260410_Revisione Testi MyAQP_10042026.md - Item 1
            this.bpCardInfo = [
                { sectionName: { label: this.labels.sectionPersonalData }, sectionFields: anagrafica },
                {
                    sectionFields: [
                        { label: this.labels.supplyAddress, value: safe(acc?.vlocity_cmt__PremisesId__r?.Name) }
                    ]
                }
            ];

            function safe(v) {
                return v === null || v === undefined || v === "" ? LABEL_NOT_AVAILABLE : v;
            }
        } catch (e) {
            this.inlineError = (e && (e.body?.message || e.message)) || this.labels.loadDataError;
        }
    }

    async handleEffettuaReclamo() {
        if (this.isActionDisabled) return;

        this.isSubmitting = true;
        this.showSuccess = false;
        this.showError = false;
        this.showExisting = false;
        this.errorText = undefined;
        this.complaintId = undefined;

        try {
            const res = await createCase({
                allFieldJson: JSON.stringify({
                    Case: {
                        Subject: "Contestazione Dissociazione BP",
                        Description: "È stata contestata la dissociazione del BP",
                        AccountId: this.accountId,
                        ContactId: this.userContactId,
                        Origin: getCaseOrigin()
                    }
                }),
                tassonomiaName: this.tassonomiaRichiesta
            });

            // res atteso come sObject Case (Id, CaseNumber)
            if (res && res.Id) {
                this.complaintId = res.Id;
                this.complaintNumber = res.CaseNumber || null;
                this.showSuccess = true;
            } else {
                this.errorText = this.labels.sendingError;
                this.showError = true;
            }
        } catch (e) {
            this.errorText = (e && (e.body?.message || e.message)) || this.labels.genericError;
            this.showError = true;
        } finally {
            this.isSubmitting = false;
        }
    }

    // --- Handlers InfoMessageBox ---
    handleGoBack() {
        if (window.history.length > 1) window.history.back();
    }

    handleGoHome() {
        try {
            this[NavigationMixin.Navigate]({
                type: "comm__namedPage",
                attributes: { name: "Home" }
            });
        } catch {
            window.location.assign("/");
        }
    }

    handleGoToRecordDetail() {
        if (!this.complaintId) {
            this.handleGoHome();
            return;
        }
        this[NavigationMixin.Navigate]({
            type: "standard__recordPage",
            attributes: { recordId: this.complaintId, objectApiName: "Case", actionName: "view" }
        });
    }
}