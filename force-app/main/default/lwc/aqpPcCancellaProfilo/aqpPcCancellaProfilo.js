/**
 * Created by fabriziocitro on 29/07/25.
 */

import {LightningElement, track} from 'lwc';
import { withBasePath } from "c/aQP_urlUtils";
import userDeactivation from "@salesforce/apex/AQP_MyProfileController.userDeactivation";
import { showLwrToast as showCentralizedToast } from "c/aQP_lwrToastService";
import LABEL_ACC_DEACTIVETED from "@salesforce/label/c.AQP_PC_Toast_Account_deactivated";
import LABEL_ACC_DEACTIVETED_SUCC from "@salesforce/label/c.AQP_PC_Account_deactivated_success";
import LABEL_LOADING from "@salesforce/label/c.AQP_PC_Documenti_Common_Loading";
import LABEL_DELETE from "@salesforce/label/c.AQP_PC_Delete_Profile";
import LABEL_DELETE_DESC from "@salesforce/label/c.AQP_PC_Delete_Profile_Desc";
import LABEL_WARNING from "@salesforce/label/c.AQP_PC_Toast_Title_Warning";
import LABEL_DESC_DELETE_PF from "@salesforce/label/c.AQP_PC_Desc_Deleting_Profile";
import LABEL_PROFILE_DELETED_SUCC from "@salesforce/label/c.AQP_PC_Profile_Deleted";
import LABEL_ERROR_DELETING from "@salesforce/label/c.AQP_PC_Error_Deleting";
import LABEL_DELETE_MY_PROFILE from "@salesforce/label/c.AQP_PC_Button_Delete_My_Profile";
import LABEL_FINAL_CONFIRM from "@salesforce/label/c.AQP_PC_Final_confirmation";
import LABEL_ARE_YOU_SURE_MSG from "@salesforce/label/c.AQP_PC_Are_you_sure_msg";
import LABEL_DELETE_YOUR_PROFILE from "@salesforce/label/c.AQP_PC_DELETE_YOUR_PROFILE";
import LABEL_THIS_ACTION from "@salesforce/label/c.AQP_PC_This_action_is";
import LABEL_IRREVERSIBLE from "@salesforce/label/c.AQP_PC_irreversible";
import LABEL_PERMANENT_LOSS from "@salesforce/label/c.AQP_PC_permanent_loss_of_your_login_credentials_and_all_your_per";
import LABEL_CANCEL_BUTTON from "@salesforce/label/c.AQP_PC_Cancel_Button";
import LABEL_CONFIRM_BUTTON from "@salesforce/label/c.AQP_PC_Button_Confirm_Deletion";

export default class AQP_PC_CancellaProfilo extends LightningElement {
    labels = {
        accDeactivated: LABEL_ACC_DEACTIVETED,
        accDeactivatedSucc: LABEL_ACC_DEACTIVETED_SUCC,
        loading: LABEL_LOADING,
        deletePf: LABEL_DELETE,
        deleteDesc: LABEL_DELETE_DESC,
        warning: LABEL_WARNING,
        descDeletePf: LABEL_DESC_DELETE_PF,
        profileDeletedSucc: LABEL_PROFILE_DELETED_SUCC,
        errorDeleting: LABEL_ERROR_DELETING,
        deleteMyProfile: LABEL_DELETE_MY_PROFILE,
        finalConfirm: LABEL_FINAL_CONFIRM,
        areYouSure: LABEL_ARE_YOU_SURE_MSG,
        deleteYourProfile: LABEL_DELETE_YOUR_PROFILE,
        thisAction: LABEL_THIS_ACTION,
        irreversible: LABEL_IRREVERSIBLE,
        permanentLoss: LABEL_PERMANENT_LOSS,
        cancelButton: LABEL_CANCEL_BUTTON,
        confirmButton: LABEL_CONFIRM_BUTTON
    };

    @track showModal = false;
    @track deleteSuccess = false;
    @track deleteError = false;
    @track isLoadingDelete = false;

    openModal() {
        this.showModal = true;
        this.deleteError = false;
        this.deleteSuccess = false;
    }

    closeModal() {
        this.showModal = false;
    }

    async handleDeleteProfile() {
        // Logica cancellazione mockata
        this.deleteError = false;
        this.isLoadingDelete = true;
        try {
            this.showModal = false;
            await userDeactivation();
            
            this.deleteSuccess = true;
            this.isLoadingDelete = false;
            this.showLwrToast(this.labels.accDeactivated, this.labels.accDeactivatedSucc, "success");

            setTimeout(() => {
                window.location.href = `${withBasePath("/secur/logout.jsp")}?retUrl=${withBasePath("/it/login")}`;
            }, 2500);

        } catch (err) {
            this.isLoadingDelete = false;
            this.deleteError = true;
        }
    }

    showLwrToast() {
        showCentralizedToast(this, ...arguments);
        return;
    }

}