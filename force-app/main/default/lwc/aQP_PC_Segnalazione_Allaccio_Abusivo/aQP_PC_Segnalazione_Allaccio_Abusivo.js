import { LightningElement, track, api } from "lwc";
import { withVfPagePath } from "c/aQP_urlUtils";
import { NavigationMixin } from "lightning/navigation";
import { getCaseOrigin } from "c/aqp_pc_platformdetector";
import { showLwrToast as showCentralizedToast } from "c/aQP_lwrToastService";

// APEX
import createCaseDocument from "@salesforce/apex/AQP_PC_AllaccioAbusivoController.createCaseDocument";
import verifyRecaptcha from "@salesforce/apex/AQP_PC_ReCaptchaController.verifyRecaptcha";

// LABEL GENERICHE
import LABEL_TICKET_CREATE_SUCCESS from "@salesforce/label/c.AQP_PC_Ticket_Create_Success";
// Data Richiesta: 20260403 - 20260403_Revisione Testi MyAqp_03042026.md - Item 1
import LABEL_TICKET_ANONIMO from "@salesforce/label/c.AQP_PC_Ticket_Anonimo";
import LABEL_TICKET_CREATE_ERROR from "@salesforce/label/c.AQP_PC_Ticket_Create_Error";
import LABEL_TOAST_TITLE_ERROR from "@salesforce/label/c.AQP_PC_Toast_Title_Error";
import LABEL_TOAST_TITLE_SUCCESS from "@salesforce/label/c.AQP_PC_Toast_Title_Success";
import LABEL_SPINNER_TITLE from "@salesforce/label/c.AQP_PC_Spinner_Title";
import LABEL_SPINNER_MESSAGE from "@salesforce/label/c.AQP_PC_Spinner_Message";
import LABEL_MAX_FILE_EXCEEDED from "@salesforce/label/c.AQP_PC_MaxFileDimensionExceded";

// LABELS SPECIFICHE ALLACCIO ABUSIVO
import LABEL_PAGE_TITLE from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_PageTitle";
import LABEL_PAGE_SUBTITLE from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_PageSubtitle";
import LABEL_PAGE_BADGE from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_PageBadge";
import LABEL_FORM_TITLE from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_FormTitle";
import LABEL_FORM_SUBTITLE from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_FormSubtitle";
import LABEL_ADDRESS_LABEL from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_Address_Label";
import LABEL_ADDRESS_STREET from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_Address_Street";
import LABEL_ADDRESS_CITY from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_Address_City";
import LABEL_ADDRESS_POSTAL from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_Address_PostalCode";
import LABEL_ADDRESS_PROVINCE from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_Address_Province";
import LABEL_ADDRESS_COUNTRY from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_Address_Country";
import LABEL_ADDRESS_HELP from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_Address_Help";
import LABEL_DESCRIPTION from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_Description_Label";
import LABEL_ATTACH_PHOTO_SECTION from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_AttachPhoto_Section";
import LABEL_ATTACH_PHOTO_INPUT from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_AttachPhoto_Input";
import LABEL_IMAGE_SELECTED from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_Image_Selected";
import LABEL_NO_IMAGE_SELECTED from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_NoImage_Selected";
import LABEL_RECAPTCHA_HINT from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_Recaptcha_Hint";
import LABEL_SEND_BUTTON from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_Button_Submit";
import LABEL_VALIDATION_ERROR from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_Validation_Error";
import LABEL_VALIDATION_COUNTRY from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_Validation_Country";
import LABEL_ANONYMOUS_NOTICE from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_AnonymousNotice";
import LABEL_INFORMATIVA from "@salesforce/label/c.AQP_PC_AllaccioAbusivo_Informativa";

export default class AQP_PC_AllaccioAbusivo extends NavigationMixin(LightningElement) {
    // LABELS ESPOSTE AL TEMPLATE
    labels = {
        // generiche
        // Data Richiesta: 20260403 - 20260403_Revisione Testi MyAqp_03042026.md - Item 1
        /* RIMOSSO - usata la label anonima al posto di AQP_PC_Ticket_Create_Success
        ticketCreated: LABEL_TICKET_CREATE_SUCCESS,
        */
        ticketAnonimo: LABEL_TICKET_ANONIMO,
        ticketCreateError: LABEL_TICKET_CREATE_ERROR,
        toastTitleSuccess: LABEL_TOAST_TITLE_SUCCESS,
        toastTitleError: LABEL_TOAST_TITLE_ERROR,
        spinnerTitle: LABEL_SPINNER_TITLE,
        spinnerMessage: LABEL_SPINNER_MESSAGE,
        maxFileExceeded: LABEL_MAX_FILE_EXCEEDED,

        // pagina
        pageTitle: LABEL_PAGE_TITLE,
        pageSubtitle: LABEL_PAGE_SUBTITLE,
        pageBadge: LABEL_PAGE_BADGE,

        // form
        formTitle: LABEL_FORM_TITLE,
        formSubtitle: LABEL_FORM_SUBTITLE,

        // indirizzo
        addressLabel: LABEL_ADDRESS_LABEL,
        addressStreetLabel: LABEL_ADDRESS_STREET,
        addressCityLabel: LABEL_ADDRESS_CITY,
        addressPostalCodeLabel: LABEL_ADDRESS_POSTAL,
        addressProvinceLabel: LABEL_ADDRESS_PROVINCE,
        addressCountryLabel: LABEL_ADDRESS_COUNTRY,
        addressHelp: LABEL_ADDRESS_HELP,

        // descrizione
        descriptionLabel: LABEL_DESCRIPTION,

        // upload
        attachPhotoSection: LABEL_ATTACH_PHOTO_SECTION,
        attachPhotoInput: LABEL_ATTACH_PHOTO_INPUT,
        imageSelectedLabel: LABEL_IMAGE_SELECTED,
        noImageSelectedLabel: LABEL_NO_IMAGE_SELECTED,

        // recaptcha
        recaptchaHint: LABEL_RECAPTCHA_HINT,

        // bottone
        sendButtonLabel: LABEL_SEND_BUTTON,

        // messaggi validazione
        validationError: LABEL_VALIDATION_ERROR,
        validationCountry: LABEL_VALIDATION_COUNTRY,

        // informativa
        anonymousNotice: LABEL_ANONYMOUS_NOTICE,
        informativa: LABEL_INFORMATIVA
    };

    // URL VF per reCAPTCHA
    vfPageUrl = withVfPagePath("AQP_PC_LoginReCaptchaV3_VP");

    // ---------------------------
    //  STATO DEL COMPONENTE
    // ---------------------------

    @track descrizioneInput = "";
    @track indirizzoInput = ""; // stringa leggibile dell'indirizzo
    @track indirizzo = {}; // oggetto restituito da lightning-input-address

    @track fileBase64 = null;
    @track fileName = null;
    @track selectedFile = null;

    @api createdCaseId;

    @track successMessage = "";
    @track docError = "";

    // flag per spinner globale
    @track isLoading = false;

    // abilita/disabilita il bottone "Invia segnalazione"
    @track isSendDisabled = true;

    // reCAPTCHA
    token;
    message;

    // logica di processo
    tassonomiaRichiesta = "Informazione - Di Altra Competenza - Allacci Abusivi";

    compilazioneForm = true;
    ticketResultMessage;
    isTicketSuccess = false;
    isTicketError = false;
    showRecDetail = false;

    // ---------------------------
    //  LIFECYCLE
    // ---------------------------

    connectedCallback() {
        // Ascolta i messaggi provenienti dall'iframe VF (reCAPTCHA)
        window.addEventListener("message", (event) => {
            if (event.data && event.data.action === "handleMessage") {
                this.handleMessage(event);
            }
        });
    }

    // ---------------------------
    //  HANDLER FORM
    // ---------------------------

    /**
     * Gestisce il cambio dell'indirizzo (lightning-input-address).
     * event.detail contiene i singoli campi: street, city, postalCode, ecc.
     */
    handleAddressChange(event) {
        this.indirizzo = event.detail || {};
        this.indirizzoInput = this.buildAddressString(this.indirizzo);
        this.validateFields(false); // controllo silenzioso
    }

    /**
     * Gestisce il cambio del campo descrizione della violazione.
     */
    handleDescrizioneChange(event) {
        this.descrizioneInput = event.target.value;
        this.validateFields(false);
    }

    preventSubmit(event) {
        event.preventDefault();
    }

    // ---------------------------
    //  VALIDAZIONE
    // ---------------------------

    /**
     * Valida i campi obbligatori.
     * @param {boolean} showMessages - se true, chiama reportValidity() sui campi.
     * @returns {boolean} true se tutto è valido.
     */
    validateFields(showMessages = false) {
        let allValid = true;

        const addrCmp = this.template.querySelector("lightning-input-address");
        const descrCmp = this.template.querySelector('lightning-textarea[data-id="descrizioneInput"]');

        const { street, postalCode, city, province } = this.indirizzo || {};

        // Indirizzo: tutti i pezzi obbligatori
        const hasStreet = street && street.toString().trim() !== "";
        const hasCap = postalCode && postalCode.toString().trim() !== "";
        const hasCity = city && city.toString().trim() !== "";
        const hasProvince = province && province.toString().trim() !== "";

        if (!hasStreet || !hasCap || !hasCity || !hasProvince) {
            allValid = false;
            if (showMessages && addrCmp && addrCmp.reportValidity) {
                addrCmp.reportValidity();
            }
        }

        // Descrizione
        const hasDescrizione = this.descrizioneInput && this.descrizioneInput.toString().trim() !== "";

        if (!hasDescrizione) {
            allValid = false;
            if (showMessages && descrCmp && descrCmp.reportValidity) {
                descrCmp.reportValidity();
            }
        }

        // abilita/disabilita il bottone
        this.isSendDisabled = !allValid;
        return allValid;
    }

    /**
     * Costruisce una stringa leggibile a partire dall'oggetto indirizzo.
     */
    buildAddressString(addr) {
        const parts = [addr.street, addr.postalCode, addr.city, addr.province, addr.country].filter(Boolean);
        return parts.join(", ");
    }

    // ---------------------------
    //  FILE UPLOAD (solo client-side)
    // ---------------------------

    /**
     * Salva il file selezionato e lo converte in Base64 per l'invio ad Apex.
     */
    handleFileSelected(event) {
        const file = event.target.files[0];

        if (!file) {
            this.selectedFile = null;
            this.fileName = null;
            this.fileBase64 = null;
            return;
        }

        // Limite massimo in MB
        const maxMb = 5;
        const maxBytes = maxMb * 1024 * 1024;

        if (file.size > maxBytes) {
            // reset campi
            this.selectedFile = null;
            this.fileName = null;
            this.fileBase64 = null;

            // mostriamo l’errore usando la label con placeholder
            const errMsg = this.labels.maxFileExceeded.replace("{0}", maxMb);

            this.showLwrToast(this.labels.toastTitleError, errMsg, "error");

            return;
        }

        // Se il file è valido → continua
        this.selectedFile = file.name;
        this.fileName = file.name;

        const reader = new FileReader();
        reader.onload = () => {
            const base64 = reader.result.split(",")[1];
            this.fileBase64 = base64;

            console.log("File caricato in Base64:", this.fileBase64?.substring(0, 50));
        };
        reader.readAsDataURL(file);
    }

    // ---------------------------
    //  reCAPTCHA FLOW
    // ---------------------------

    handleIframeLoaded() {
        console.log("Iframe reCAPTCHA caricato");
    }

    /**
     * Riceve dal VF il token reCAPTCHA e avvia la verifica lato server.
     */
    handleMessage(event) {
        if (event.data && event.data.recaptchaToken) {
            this.token = event.data.recaptchaToken;
            // uso withLoading per coprire sia verifyRecaptcha che handleSave
            this.withLoading(async () => {
                await this.verifyToken();
            });
        }
    }

    /**
     * Click sul bottone "Invia segnalazione".
     * 1. Valida i campi.
     * 2. Se ok, chiede all'iframe di eseguire il reCAPTCHA.
     */
    handleReq() {
        //FIX RM SCROLL
        this.scrollTopOfThePage();

        const allValid = this.validateFields(true);

        if (!allValid) {
            this.showLwrToast(this.labels.toastTitleError, this.labels.validationError, "error");
            return;
        }

        // Controllo paese: solo territorio italiano
        const countryRaw = (this.indirizzo && this.indirizzo.country) || null;
        const country = countryRaw ? countryRaw.toString().toLowerCase() : null;

        const isItaly =
            !country || // se non è valorizzato, assumiamo Italia di default
            country === "italia" ||
            country === "italy" ||
            country === "it";

        if (!isItaly) {
            this.showLwrToast(this.labels.toastTitleError, this.labels.validationCountry, "error");
            return;
        }

        this.message = this.labels.spinnerMessage;

        const iframe = this.template.querySelector("iframe");
        if (iframe && iframe.contentWindow) {
            iframe.contentWindow.postMessage({ action: "executeCaptcha" }, "*");
        } else {
            this.showLwrToast(this.labels.toastTitleError, "Impossibile avviare il controllo reCAPTCHA.", "error");
        }
    }

    /**
     * Verifica il token reCAPTCHA chiamando l'Apex.
     * Se il punteggio è sufficiente, prosegue con l'invio della segnalazione.
     */
    async verifyToken() {
        const result = await verifyRecaptcha({ token: this.token });
        const score = result?.score;

        if (score >= 0.5) {
            console.log("reCAPTCHA OK, score: ", score);
            await this.handleSave();
        } else {
            console.log("reCAPTCHA KO, score: ", score);
            this.showLwrToast(this.labels.toastTitleError, "Controllo reCAPTCHA non superato.", "error");
        }
    }

    // ---------------------------
    //  CHIAMATA APEX PER CREAZIONE CASE
    // ---------------------------

    /**
     * Costruisce il JSON e chiama l'Apex createCaseDocument.
     */
    async handleSave() {
        const caseJson = {
            Case: {
                Subject: "Segnalazione Allaccio Abusivo",
                Description: "Indirizzo segnalato: " + this.indirizzoInput + " \nDescrizione Violazione: " + this.descrizioneInput,
                Origin: getCaseOrigin(),
                AQP_PC_Input_Parameters__c: JSON.stringify({
                    Indirizzo: this.indirizzoInput,
                    Descrizione: this.descrizioneInput
                })
            }
        };

        const result = await createCaseDocument({
            allFieldJson: JSON.stringify(caseJson),
            tassonomiaName: this.tassonomiaRichiesta,
            fileName: this.fileName,
            fileBody: this.fileBase64
        });

        if (result) {
            this.compilazioneForm = false;
            // Data Richiesta: 20260403 - 20260403_Revisione Testi MyAqp_03042026.md - Item 1
            /* RIMOSSO - non mostrare il numero pratica poiché la segnalazione è anonima
            this.ticketResultMessage = this.labels.ticketCreated + " " + result.CaseNumber;
            */
            this.ticketResultMessage = this.labels.ticketAnonimo;
            this.isTicketSuccess = true;
            this.createdCaseId = " " + result.CaseNumber; //result.Id;
        } else {
            this.compilazioneForm = false;
            this.isTicketError = true;
            this.ticketResultMessage = this.labels.ticketCreateError;
        }
    }

    // ---------------------------
    //  NAVIGAZIONE / SCHERMATE ESITO
    // ---------------------------

    handleNavigation(caseRecordId) {
        this[NavigationMixin.Navigate]({
            type: "standard__recordPage",
            attributes: {
                recordId: caseRecordId,
                objectApiName: "Case",
                actionName: "view"
            }
        });
    }

    goToRecordDetail() {
        if (this.createdCaseId) {
            this.handleNavigation(this.createdCaseId);
        }
    }

    goToHome() {
        this[NavigationMixin.Navigate]({
            type: "standard__webPage",
            attributes: { url: "/" }
        });
    }

    handlePrevious() {
        // ritorno al form se si chiude il messaggio di esito
        this.compilazioneForm = true;
        this.isTicketSuccess = false;
        this.isTicketError = false;
        this.ticketResultMessage = null;
    }

    // ---------------------------
    //  UTILITY COMUNI (spinner + toast)
    // ---------------------------

    /**
     * Wrapper per gestire spinner + error handling in stile AQP.
     */
    async withLoading(fn) {
        this.isLoading = true;
        try {
            return await fn();
        } catch (error) {
            console.error("withLoading error:", error);
            const message = (error && (error.body?.message || error.message)) || "Si è verificato un errore";
            this.showLwrToast(this.labels.toastTitleError, message, "error");
            return undefined;
        } finally {
            this.isLoading = false;
        }
    }



    showLwrToast() {
        showCentralizedToast(this, ...arguments);
        return;
    }

    //RM FIX MANCANZA SCROLL
    scrollTopOfThePage() {
        window.scrollTo({ top: 0, behavior: "smooth" });
    }
}