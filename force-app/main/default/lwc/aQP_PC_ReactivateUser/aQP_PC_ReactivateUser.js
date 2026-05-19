import { LightningElement, track, wire } from "lwc";
import { withBasePath } from "c/aQP_urlUtils";
import { CurrentPageReference } from 'lightning/navigation';
import userReactivation from "@salesforce/apex/AQP_MyProfileController.userReactivation";
import validateReactivationToken from "@salesforce/apex/AQP_MyProfileController.validateReactivationToken";
import { showLwrToast as showCentralizedToast } from "c/aQP_lwrToastService";
import LABEL_LOADING from "@salesforce/label/c.AQP_PC_Loading";
import LABEL_CANCEL from "@salesforce/label/c.AQP_PC_Cancel_Button";
import LABEL_TOAST_SUCCESS_TITLE from "@salesforce/label/c.AQP_PC_Toast_Title_Success";
import LABEL_REACTIVATE_INVALID_LINK from "@salesforce/label/c.AQP_PC_ReactivateUser_InvalidLink";
import LABEL_REACTIVATE_ICON_ALT from "@salesforce/label/c.AQP_PC_ReactivateUser_IconAlt";
import LABEL_REACTIVATE_TITLE from "@salesforce/label/c.AQP_PC_ReactivateUser_Title";
import LABEL_REACTIVATE_SUBTITLE from "@salesforce/label/c.AQP_PC_ReactivateUser_Subtitle";
import LABEL_REACTIVATE_WARNING from "@salesforce/label/c.AQP_PC_ReactivateUser_Warning";
import LABEL_REACTIVATE_WARNING_TEXT from "@salesforce/label/c.AQP_PC_ReactivateUser_WarningText";
import LABEL_REACTIVATE_LIST_TITLE from "@salesforce/label/c.AQP_PC_ReactivateUser_ListTitle";
import LABEL_REACTIVATE_LIST_ITEM_DRAFTS from "@salesforce/label/c.AQP_PC_ReactivateUser_ListItem_Drafts";
import LABEL_REACTIVATE_LIST_ITEM_DOCS from "@salesforce/label/c.AQP_PC_ReactivateUser_ListItem_Documents";
import LABEL_REACTIVATE_LIST_ITEM_BMAIL from "@salesforce/label/c.AQP_PC_ReactivateUser_ListItem_BollettMail";
import LABEL_REACTIVATE_LIST_ITEM_ALERT from "@salesforce/label/c.AQP_PC_ReactivateUser_ListItem_Alert";
import LABEL_REACTIVATE_NOT_RESTORED_TITLE from "@salesforce/label/c.AQP_PC_ReactivateUser_NotRestoredTitle";
import LABEL_REACTIVATE_NOT_RESTORED_FOOTER from "@salesforce/label/c.AQP_PC_ReactivateUser_NotRestoredFooter";
import LABEL_REACTIVATE_SUCCESS from "@salesforce/label/c.AQP_PC_ReactivateUser_SuccessMessage";
import LABEL_REACTIVATE_ERROR from "@salesforce/label/c.AQP_PC_ReactivateUser_ErrorMessage";
import LABEL_REACTIVATE_OPEN_MODAL from "@salesforce/label/c.AQP_PC_ReactivateUser_OpenModal";
import LABEL_REACTIVATE_MODAL_ICON_ALT from "@salesforce/label/c.AQP_PC_ReactivateUser_ModalIconAlt";
import LABEL_REACTIVATE_MODAL_TITLE from "@salesforce/label/c.AQP_PC_ReactivateUser_ModalTitle";
import LABEL_REACTIVATE_MODAL_QUESTION from "@salesforce/label/c.AQP_PC_ReactivateUser_ModalQuestion";
import LABEL_REACTIVATE_MODAL_ACTION from "@salesforce/label/c.AQP_PC_ReactivateUser_ModalAction";
import LABEL_REACTIVATE_MODAL_DESC from "@salesforce/label/c.AQP_PC_ReactivateUser_ModalDescription";
import LABEL_REACTIVATE_MODAL_CONFIRM from "@salesforce/label/c.AQP_PC_ReactivateUser_ModalConfirmButton";
import LABEL_REACTIVATE_TOAST_SUCCESS from "@salesforce/label/c.AQP_PC_ReactivateUser_ToastSuccess";
import LABEL_REACTIVATE_TOKEN_MISSING from "@salesforce/label/c.AQP_PC_ReactivateUser_TokenMissing";

export default class AQP_PC_ReactivateUser extends LightningElement {
    @track showModal = false;
    @track deleteSuccess = false;
    @track deleteError = false;
    @track tokenError = false;
    @track isLoadingReactivate = true;
    @track token;

    labels = {
        loading: LABEL_LOADING,
        cancel: LABEL_CANCEL,
        toastSuccessTitle: LABEL_TOAST_SUCCESS_TITLE,
        invalidLink: LABEL_REACTIVATE_INVALID_LINK,
        iconAlt: LABEL_REACTIVATE_ICON_ALT,
        title: LABEL_REACTIVATE_TITLE,
        subtitle: LABEL_REACTIVATE_SUBTITLE,
        warning: LABEL_REACTIVATE_WARNING,
        warningText: LABEL_REACTIVATE_WARNING_TEXT,
        listTitle: LABEL_REACTIVATE_LIST_TITLE,
        listItemDrafts: LABEL_REACTIVATE_LIST_ITEM_DRAFTS,
        listItemDocuments: LABEL_REACTIVATE_LIST_ITEM_DOCS,
        listItemBollettMail: LABEL_REACTIVATE_LIST_ITEM_BMAIL,
        listItemAlert: LABEL_REACTIVATE_LIST_ITEM_ALERT,
        // Data Richiesta: 20260401 - 20260401_Dettaglio_ISSUE_01042026.md - Item 2
        notRestoredTitle: LABEL_REACTIVATE_NOT_RESTORED_TITLE,
        notRestoredFooter: LABEL_REACTIVATE_NOT_RESTORED_FOOTER,
        successMessage: LABEL_REACTIVATE_SUCCESS,
        errorMessage: LABEL_REACTIVATE_ERROR,
        openModal: LABEL_REACTIVATE_OPEN_MODAL,
        modalIconAlt: LABEL_REACTIVATE_MODAL_ICON_ALT,
        modalTitle: LABEL_REACTIVATE_MODAL_TITLE,
        modalQuestion: LABEL_REACTIVATE_MODAL_QUESTION,
        modalAction: LABEL_REACTIVATE_MODAL_ACTION,
        modalDescription: LABEL_REACTIVATE_MODAL_DESC,
        modalConfirmButton: LABEL_REACTIVATE_MODAL_CONFIRM,
        toastSuccessMessage: LABEL_REACTIVATE_TOAST_SUCCESS,
        tokenMissing: LABEL_REACTIVATE_TOKEN_MISSING
    };

    @wire(CurrentPageReference)
    async getStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.token = currentPageReference.state?.token;

            if (!this.token) {
                this.tokenError = true;
                this.isLoadingReactivate = false;
                return;
            }

            try {
                const isValid = await validateReactivationToken({ token: this.token });
                if (!isValid) {
                    this.tokenError = true;
                }
            } catch (err) {
                this.tokenError = true;
                console.error('Errore durante validazione token:', err);
            } finally {
                this.isLoadingReactivate = false;
            }
        }
    }

    openModal() {
        this.showModal = true;
        this.activationError = false;
        this.activationSuccess = false;
    }

    closeModal() {
        this.showModal = false;
    }

    async handleProfileReactivation() {
        this.isLoadingReactivate = true;
        this.activationError = false;
        try {
            this.showModal = false;

            if (!this.token) {
                this.isLoadingReactivate = false;
                throw new Error(this.labels.tokenMissing);
            }

            // Chiamata ad Apex passando il token
            await userReactivation({ token: this.token });

            this.activationSuccess = true;

            //const baseUrl = window.location.origin;
            this.isLoadingReactivate = false;
            this.showLwrToast(this.labels.toastSuccessTitle, this.labels.toastSuccessMessage, "success");
                
            // Redirect login dopo breve attesa
            setTimeout(() => {
                window.location.href = withBasePath("/it/login");
            }, 2500);
            
        } catch (err) {
            this.activationError = true;
            this.isLoadingReactivate = false;
            console.error('Errore durante la riattivazione:', err);
        }
    }

    /*
    reservedArea() {
        console.log('Accedi al login click');
        window.location.href = withBasePath("/it/login");
    }
    */
    showLwrToast() {
        showCentralizedToast(this, ...arguments);
        return;
    }

}