import { LightningElement } from "lwc";
import getBpList from "@salesforce/apex/AQP_PC_ProcessiController.getCustomerBpList";
import getContractList from "@salesforce/apex/AQP_PC_ProcessiController.getCustomerContractList";
import getInfoUser from "@salesforce/apex/AQP_PC_ProcessiController.getUserMainContact";
import attivazioneFortiConsumi from "@salesforce/apex/AQP_PC_AlertForteConsumi_Ctrl.attivazioneAlertForteConsumi";
import disattivazioneFortiConsumi from "@salesforce/apex/AQP_PC_AlertForteConsumi_Ctrl.disattivazioneAlertForteConsumi";
import executeSendOTP from "@salesforce/apex/AQP_OTP_UtilityMethods.executeSendOTP";
import verifyOTP from "@salesforce/apex/AQP_OTP_UtilityMethods.verifyOTP";

import { showLwrToast as showCentralizedToast } from "c/aQP_lwrToastService";
import { getCaseOrigin } from "c/aqp_pc_platformdetector";
import LABEL_DRAFT_NUMBER from "@salesforce/label/c.AQP_PC_Bozza_Numero";
import LABEL_DRAFT_LAST_MODIFIED from "@salesforce/label/c.AQP_PC_Bozza_Ultima_Modifica";
import LABEL_DRAFT_SAVE_BUTTON from "@salesforce/label/c.AQP_PC_Button_Salva_Bozza";
import LABEL_CONTRACT_CHANGE_BUTTON from "@salesforce/label/c.AQP_PC_Button_Modifica_Contratto";
import LABEL_BACK_BUTTON from "@salesforce/label/c.AQP_PC_Button_Indietro";
import LABEL_NEXT_BUTTON from "@salesforce/label/c.AQP_PC_Button_Avanti";
import LABEL_SPINNER_TITLE from "@salesforce/label/c.AQP_PC_Spinner_Title";
import LABEL_SPINNER_MESSAGE from "@salesforce/label/c.AQP_PC_Spinner_Message";
import LABEL_TOAST_DRAFT_ERROR from "@salesforce/label/c.AQP_PC_Toast_Draft_Error";
import LABEL_TOAST_DRAFT_SUCCESS from "@salesforce/label/c.AQP_PC_Toast_Draft_Success";
import LABEL_TOAST_DRAFT_SELECT from "@salesforce/label/c.AQP_PC_Draft_Select";
import LABEL_TOAST_DRAFT_DELETE from "@salesforce/label/c.AQP_PC_TOAST_Draft_Delete";
import LABEL_TICKET_CREATE_SUCCESS from "@salesforce/label/c.AQP_PC_Ticket_Create_Success";
import LABEL_TICKET_CREATE_ERROR from "@salesforce/label/c.AQP_PC_Ticket_Create_Error";
import LABEL_TOAST_TITLE_ERROR from "@salesforce/label/c.AQP_PC_Toast_Title_Error";
import LABEL_TOAST_TITLE_SUCCESS from "@salesforce/label/c.AQP_PC_Toast_Title_Success";
import LABEL_TOAST_TITLE_WARNING from "@salesforce/label/c.AQP_PC_Toast_Title_Warning";
import LABEL_TOAST_SELECT_BP_WARNING from "@salesforce/label/c.AQP_PC_Select_BP_Message";
import LABEL_DATA_RECAP_TITLE from "@salesforce/label/c.AQP_PC_Data_Recap_Title";
import LABEL_BUTTON_CREATE_CASE from "@salesforce/label/c.AQP_PC_Button_Create_Ticket";
import LABEL_INFO_LAST_MODIFIED_DATE from "@salesforce/label/c.AQP_PC_Last_Modified_Date";
import LABEL_INFO_NO_BP from "@salesforce/label/c.AQP_PC_No_Bp_Message";
import LABEL_INFO_BP_ERROR from "@salesforce/label/c.AQP_PC_BP_Error";
import LABEL_INFO_NO_CONTRACT from "@salesforce/label/c.AQP_PC_No_Contract_Message";
import LABEL_INFO_CONTRACT_ERROR from "@salesforce/label/c.AQP_PC_Contract_Error";
import LABEL_ASSOCIA_BP_MESSAGE from "@salesforce/label/c.AQP_PC_Associa_BP_Message";
import LABEL_NOT_ALLOW_NO_BP from "@salesforce/label/c.AQP_PC_NotAllowService_NoBP";
import LABEL_SEARCH from "@salesforce/label/c.AQP_PC_ricercaEstrattoConto";
import LABEL_AQP_PC_AFCons_Title from "@salesforce/label/c.AQP_PC_AFCons_Title";
import LABEL_AQP_PC_AFCons_Badge from "@salesforce/label/c.AQP_PC_AFCons_Badge";
import LABEL_AQP_PC_AFCons_PageDesc from "@salesforce/label/c.AQP_PC_AFCons_PageDesc";
import LABEL_AQP_PC_AFCons_SectionTitle from "@salesforce/label/c.AQP_PC_AFCons_SectionTitle";
import LABEL_AQP_PC_AFCons_SectionDesc from "@salesforce/label/c.AQP_PC_AFCons_SectionDesc";
import LABEL_AQP_PC_AFCons_ButtonEnable from "@salesforce/label/c.AQP_PC_AFCons_ButtonEnable";
import LABEL_AQP_PC_AFCons_ButtonDisable from "@salesforce/label/c.AQP_PC_AFCons_ButtonDisable";
import LABEL_AQP_PC_AFCons_ButtonChangeBP from "@salesforce/label/c.AQP_PC_AFCons_ButtonChangeBP";
import LABEL_AQP_PC_AFCons_ModalEnableTitle from "@salesforce/label/c.AQP_PC_AFCons_ModalEnableTitle";
import LABEL_AQP_PC_AFCons_ModalDisableTitle from "@salesforce/label/c.AQP_PC_AFCons_ModalDisableTitle";
import LABEL_AQP_PC_AFCons_ContactChangeNote from "@salesforce/label/c.AQP_PC_AFCons_ContactChangeNote";
import LABEL_AQP_PC_AFCons_EnableEmail from "@salesforce/label/c.AQP_PC_AFCons_EnableEmail";
import LABEL_AQP_PC_AFCons_EmailValidated from "@salesforce/label/c.AQP_PC_AFCons_EmailValidated";
import LABEL_AQP_PC_AFCons_ButtonChangeEmail from "@salesforce/label/c.AQP_PC_AFCons_ButtonChangeEmail";
import LABEL_AQP_PC_AFCons_ButtonResendOtp from "@salesforce/label/c.AQP_PC_AFCons_ButtonResendOtp";
import LABEL_AQP_PC_AFCons_EnableSms from "@salesforce/label/c.AQP_PC_AFCons_EnableSms";
import LABEL_AQP_PC_AFCons_DisableConfirmText from "@salesforce/label/c.AQP_PC_AFCons_DisableConfirmText";
import LABEL_AQP_PC_AFCons_DisableConfirmText_AllContracts from "@salesforce/label/c.AQP_PC_AFCons_DisableConfirmText_AllContracts";
import LABEL_AQP_PC_AFCons_Loading from "@salesforce/label/c.AQP_PC_AFCons_Loading";
import LABEL_AQP_PC_AFCons_CancelClose from "@salesforce/label/c.AQP_PC_AFCons_CancelClose";
import LABEL_AQP_PC_AFCons_BpCode from "@salesforce/label/c.AQP_PC_AFCons_BpCode";
import LABEL_AQP_PC_AFCons_ActAs from "@salesforce/label/c.AQP_PC_AFCons_ActAs";
import LABEL_AQP_PC_AFCons_RagioneSociale from "@salesforce/label/c.AQP_PC_AFCons_RagioneSociale";
import LABEL_AQP_PC_AFCons_NoRagioneSociale from "@salesforce/label/c.AQP_PC_AFCons_NoRagioneSociale";
import LABEL_AQP_PC_AFCons_ContractNumber from "@salesforce/label/c.AQP_PC_AFCons_ContractNumber";
import LABEL_AQP_PC_AFCons_SupplyAddress from "@salesforce/label/c.AQP_PC_AFCons_SupplyAddress";
import LABEL_AQP_PC_AFCons_StatusHighCons from "@salesforce/label/c.AQP_PC_AFCons_StatusHighCons";
import LABEL_AQP_PC_AFCons_ChannelHighCons from "@salesforce/label/c.AQP_PC_AFCons_ChannelHighCons";
import LABEL_AQP_PC_AFCons_NoContract from "@salesforce/label/c.AQP_PC_AFCons_NoContract";
import LABEL_AQP_PC_AFCons_SelectActiveToDisable from "@salesforce/label/c.AQP_PC_AFCons_SelectActiveToDisable";
import LABEL_AQP_PC_AFCons_SelectInactiveToEnable from "@salesforce/label/c.AQP_PC_AFCons_SelectInactiveToEnable";
import LABEL_AQP_PC_AFCons_OneChannelRequired from "@salesforce/label/c.AQP_PC_AFCons_OneChannelRequired";
import LABEL_AQP_PC_AFCons_PhoneValidationRequired from "@salesforce/label/c.AQP_PC_AFCons_PhoneValidationRequired";
import LABEL_AQP_PC_AFCons_EmailValidationRequired from "@salesforce/label/c.AQP_PC_AFCons_EmailValidationRequired";
import LABEL_AQP_PC_AFCons_OtpSmsSent from "@salesforce/label/c.AQP_PC_AFCons_OtpSmsSent";
import LABEL_AQP_PC_AFCons_OtpEmailSent from "@salesforce/label/c.AQP_PC_AFCons_OtpEmailSent";
import LABEL_AQP_PC_AFCons_OtpSendError from "@salesforce/label/c.AQP_PC_AFCons_OtpSendError";
import LABEL_AQP_PC_AFCons_OtpMaxAttempts from "@salesforce/label/c.AQP_PC_AFCons_OtpMaxAttempts";
import LABEL_AQP_PC_AFCons_OtpEmailRequired from "@salesforce/label/c.AQP_PC_AFCons_OtpEmailRequired";
import LABEL_AQP_PC_AFCons_PhoneVerified from "@salesforce/label/c.AQP_PC_AFCons_PhoneVerified";
import LABEL_AQP_PC_AFCons_EmailVerified from "@salesforce/label/c.AQP_PC_AFCons_EmailVerified";
import LABEL_AQP_PC_AFCons_OtpInvalid from "@salesforce/label/c.AQP_PC_AFCons_OtpInvalid";
import LABEL_AQP_PC_AFCons_OtpVerifyError from "@salesforce/label/c.AQP_PC_AFCons_OtpVerifyError";
import LABEL_AQP_PC_AFCons_InputEmailRequired from "@salesforce/label/c.AQP_PC_AFCons_InputEmailRequired";
import LABEL_AQP_PC_AFCons_InputEmailInvalid from "@salesforce/label/c.AQP_PC_AFCons_InputEmailInvalid";
import LABEL_AQP_PC_AFCons_EnableSuccess from "@salesforce/label/c.AQP_PC_AFCons_EnableSuccess";
import LABEL_AQP_PC_AFCons_DisableSuccess from "@salesforce/label/c.AQP_PC_AFCons_DisableSuccess";
import LABEL_AQP_PC_Button_Send_Otp from "@salesforce/label/c.AQP_PC_Button_Send_Otp";
import LABEL_AQP_PC_Label_Otp_Input from "@salesforce/label/c.AQP_PC_Label_Otp_Input";
import LABEL_AQP_AssociaBP_Button_Confirm from "@salesforce/label/c.AQP_AssociaBP_Button_Confirm";
import LABEL_AQP_PC_MobilePhone from "@salesforce/label/c.AQP_PC_MobilePhone";
import LABEL_AQP_PC_Button_Change_Phone from "@salesforce/label/c.AQP_PC_Button_Change_Phone";
import LABEL_AQP_PC_Phone_Validated_Msg from "@salesforce/label/c.AQP_PC_Phone_Validated_Msg";
import LABEL_AQP_PC_Generic_Name from "@salesforce/label/c.AQP_PC_Generic_Name";
import LABEL_AQP_AssociaBP_Amministratore from "@salesforce/label/c.AQP_AssociaBP_Amministratore";
import LABEL_AQP_PC_AddressOrRegisteredOffice from "@salesforce/label/c.AQP_PC_AddressOrRegisteredOffice";
import LABEL_AQP_PC_No_Residence_Address from "@salesforce/label/c.AQP_PC_No_Residence_Address";
import LABEL_AQP_AssociaBP_Label_CF from "@salesforce/label/c.AQP_AssociaBP_Label_CF";
import LABEL_AQP_PC_VAT_Number from "@salesforce/label/c.AQP_PC_VAT_Number";
import LABEL_AQP_PC_Select_BP_ButtonLabel from "@salesforce/label/c.AQP_PC_Select_BP_ButtonLabel";
import LABEL_AQP_PC_Validation_Inserire_OTP from "@salesforce/label/c.AQP_PC_Validation_Inserire_OTP";
import LABEL_AQP_PC_Validation_Inserire_Numero_Telefono from "@salesforce/label/c.AQP_PC_Validation_Inserire_Numero_Telefono";
import LABEL_AQP_PC_Validation_Inserire_Numero_Telefono_Valido from "@salesforce/label/c.AQP_PC_Validation_Inserire_Numero_Telefono_Valido";
import LABEL_AQP_PC_Email from "@salesforce/label/c.AQP_PC_Email";
import LABEL_FILTER_ZERO_RESULT from "@salesforce/label/c.AQP_PC_FilterZeroResult";
import LABEL_CONTRACT_STATUS from "@salesforce/label/c.AQP_PC_ContractStatus";
import LABEL_CONTRACT_NUMBER from "@salesforce/label/c.AQP_PC_AFCons_ContractNumber";
import LABEL_CONTRACT_STATUS_ACTIVE from "@salesforce/label/c.AQP_PC_ContractStatusActive";
import LABEL_CONTRACT_STATUS_TERMINATED from "@salesforce/label/c.AQP_PC_ContractStatusTerminated";
import LABEL_BUTTON_FILTER from "@salesforce/label/c.AQP_PC_FilterButton_Label";

export default class AQP_PC_AlertForteConsumi extends LightningElement {
    debugFilters = true;
    // WCAG 2.1 2.4.3 (Alert Forti Consumi): ripristino focus sull'elemento che ha aperto la modale.
    lastFocusedElement;
    wasAnyModalOpen = false;

    labels = {
        draftNumberTitle: LABEL_DRAFT_NUMBER,
        draftUltimaModificaTitle: LABEL_DRAFT_LAST_MODIFIED,
        draftSaveButton: LABEL_DRAFT_SAVE_BUTTON,
        changeContractButton: LABEL_CONTRACT_CHANGE_BUTTON,
        backButton: LABEL_BACK_BUTTON,
        nextButton: LABEL_NEXT_BUTTON,
        spinnerTitle: LABEL_SPINNER_TITLE,
        spinnerMessage: LABEL_SPINNER_MESSAGE,
        toastDraftSuccess: LABEL_TOAST_DRAFT_SUCCESS,
        toastDraftError: LABEL_TOAST_DRAFT_ERROR,
        toastDraftSelect: LABEL_TOAST_DRAFT_SELECT,
        toastDraftDelete: LABEL_TOAST_DRAFT_DELETE,
        ticketCreated: LABEL_TICKET_CREATE_SUCCESS,
        ticketCreateError: LABEL_TICKET_CREATE_ERROR,
        toastTitleSuccess: LABEL_TOAST_TITLE_SUCCESS,
        toastTitleError: LABEL_TOAST_TITLE_ERROR,
        toastTitleWarning: LABEL_TOAST_TITLE_WARNING,
        selectBpWarning: LABEL_TOAST_SELECT_BP_WARNING,
        dateRecapInfo: LABEL_DATA_RECAP_TITLE,
        buttonCreateCase: LABEL_BUTTON_CREATE_CASE,
        lastModifiedDateMessage: LABEL_INFO_LAST_MODIFIED_DATE,
        noBpMessage: LABEL_INFO_NO_BP,
        bpRetrieveError: LABEL_INFO_BP_ERROR,
        noContractMessage: LABEL_INFO_NO_CONTRACT,
        contractRetrieveError: LABEL_INFO_CONTRACT_ERROR,
        associaBpMessage: LABEL_ASSOCIA_BP_MESSAGE,
        notAllowNoBP: LABEL_NOT_ALLOW_NO_BP,
        labelRicerca: LABEL_SEARCH,
        afconsTitle: LABEL_AQP_PC_AFCons_Title,
        afconsBadge: LABEL_AQP_PC_AFCons_Badge,
        afconsPagedesc: LABEL_AQP_PC_AFCons_PageDesc,
        afconsSectiontitle: LABEL_AQP_PC_AFCons_SectionTitle,
        afconsSectiondesc: LABEL_AQP_PC_AFCons_SectionDesc,
        afconsButtonenable: LABEL_AQP_PC_AFCons_ButtonEnable,
        afconsButtondisable: LABEL_AQP_PC_AFCons_ButtonDisable,
        afconsButtonchangebp: LABEL_AQP_PC_AFCons_ButtonChangeBP,
        afconsModalenabletitle: LABEL_AQP_PC_AFCons_ModalEnableTitle,
        afconsModaldisabletitle: LABEL_AQP_PC_AFCons_ModalDisableTitle,
        afconsContactchangenote: LABEL_AQP_PC_AFCons_ContactChangeNote,
        afconsEnableemail: LABEL_AQP_PC_AFCons_EnableEmail,
        afconsEmailvalidated: LABEL_AQP_PC_AFCons_EmailValidated,
        afconsButtonchangeemail: LABEL_AQP_PC_AFCons_ButtonChangeEmail,
        afconsButtonresendotp: LABEL_AQP_PC_AFCons_ButtonResendOtp,
        afconsEnablesms: LABEL_AQP_PC_AFCons_EnableSms,
        afconsDisableconfirmtext: LABEL_AQP_PC_AFCons_DisableConfirmText,
        afconsDisableconfirmtextAll: LABEL_AQP_PC_AFCons_DisableConfirmText_AllContracts,
        afconsLoading: LABEL_AQP_PC_AFCons_Loading,
        afconsCancelclose: LABEL_AQP_PC_AFCons_CancelClose,
        afconsBpcode: LABEL_AQP_PC_AFCons_BpCode,
        afconsActas: LABEL_AQP_PC_AFCons_ActAs,
        afconsRagionesociale: LABEL_AQP_PC_AFCons_RagioneSociale,
        afconsNoragionesociale: LABEL_AQP_PC_AFCons_NoRagioneSociale,
        afconsContractnumber: LABEL_AQP_PC_AFCons_ContractNumber,
        afconsSupplyaddress: LABEL_AQP_PC_AFCons_SupplyAddress,
        afconsStatushighcons: LABEL_AQP_PC_AFCons_StatusHighCons,
        afconsChannelhighcons: LABEL_AQP_PC_AFCons_ChannelHighCons,
        afconsNocontract: LABEL_AQP_PC_AFCons_NoContract,
        afconsSelectactivetodisable: LABEL_AQP_PC_AFCons_SelectActiveToDisable,
        afconsSelectinactivetoenable: LABEL_AQP_PC_AFCons_SelectInactiveToEnable,
        afconsOnechannelrequired: LABEL_AQP_PC_AFCons_OneChannelRequired,
        afconsPhonevalidationrequired: LABEL_AQP_PC_AFCons_PhoneValidationRequired,
        afconsEmailvalidationrequired: LABEL_AQP_PC_AFCons_EmailValidationRequired,
        afconsOtpsmssent: LABEL_AQP_PC_AFCons_OtpSmsSent,
        afconsOtpemailsent: LABEL_AQP_PC_AFCons_OtpEmailSent,
        afconsOtpsenderror: LABEL_AQP_PC_AFCons_OtpSendError,
        afconsOtpmaxattempts: LABEL_AQP_PC_AFCons_OtpMaxAttempts,
        afconsOtpemailrequired: LABEL_AQP_PC_AFCons_OtpEmailRequired,
        afconsPhoneverified: LABEL_AQP_PC_AFCons_PhoneVerified,
        afconsEmailverified: LABEL_AQP_PC_AFCons_EmailVerified,
        afconsOtpinvalid: LABEL_AQP_PC_AFCons_OtpInvalid,
        afconsOtpverifyerror: LABEL_AQP_PC_AFCons_OtpVerifyError,
        afconsInputemailrequired: LABEL_AQP_PC_AFCons_InputEmailRequired,
        afconsInputemailinvalid: LABEL_AQP_PC_AFCons_InputEmailInvalid,
        afconsEnablesuccess: LABEL_AQP_PC_AFCons_EnableSuccess,
        afconsDisablesuccess: LABEL_AQP_PC_AFCons_DisableSuccess,
        buttonSendOtp: LABEL_AQP_PC_Button_Send_Otp,
        labelOtpInput: LABEL_AQP_PC_Label_Otp_Input,
        aqpAssociabpButtonConfirm: LABEL_AQP_AssociaBP_Button_Confirm,
        mobilephone: LABEL_AQP_PC_MobilePhone,
        buttonChangePhone: LABEL_AQP_PC_Button_Change_Phone,
        phoneValidatedMsg: LABEL_AQP_PC_Phone_Validated_Msg,
        genericName: LABEL_AQP_PC_Generic_Name,
        aqpAssociabpAmministratore: LABEL_AQP_AssociaBP_Amministratore,
        addressorregisteredoffice: LABEL_AQP_PC_AddressOrRegisteredOffice,
        noResidenceAddress: LABEL_AQP_PC_No_Residence_Address,
        aqpAssociabpLabelCf: LABEL_AQP_AssociaBP_Label_CF,
        vatNumber: LABEL_AQP_PC_VAT_Number,
        selectBpButtonlabel: LABEL_AQP_PC_Select_BP_ButtonLabel,
        validationInserireOtp: LABEL_AQP_PC_Validation_Inserire_OTP,
        validationInserireNumeroTelefono: LABEL_AQP_PC_Validation_Inserire_Numero_Telefono,
        validationInserireNumeroTelefonoValido: LABEL_AQP_PC_Validation_Inserire_Numero_Telefono_Valido,
        email: LABEL_AQP_PC_Email,
        filterZeroResult: LABEL_FILTER_ZERO_RESULT,
        contractStatus: LABEL_CONTRACT_STATUS,
        contractNumber: LABEL_CONTRACT_NUMBER,
        contractStatusActive: LABEL_CONTRACT_STATUS_ACTIVE,
        contractStatusTerminated: LABEL_CONTRACT_STATUS_TERMINATED,
        buttonFilterLabel: LABEL_BUTTON_FILTER
    };

    showInfoContract = false;
    recordList = [];
    showFooterDetail = false;
    recordIdDetail = "800Fg00000T6KMjIAN";
    bpList = [];
    cssFilter = "collapsible";
    showFilter = true;
    isFilterOpen = false;
    noRecordFound = false;
    noRecordMessage = this.labels.noBpMessage;
    showAssociaOtherBp = false;
    associaBp = false;
    reselectBp = false;
    showAssociaBpModal = false;
    showPaySection = false;
    accountObj = {};
    contractObj = {};
    contractList = [];
    fullContractList = [];
    allContractList = [];
    showFilteredNoResult = false;
    showContractList = true;
    contractListSelectable = [];
    cellulare;
    originalCellulare;
    email;
    contactObj = {};
    a11yStatusMessage = "";
    focusFiltersOnOpen = false;

    connectedCallbackDone = false;

    async connectedCallback() {
        await this.withLoading(async () => {
            await this.getBusinessPartnerInfo();
            this.connectedCallbackDone = true;
            const result = await getInfoUser({});
            if (!this.checkIsNullField(result)) {
                this.cellulare = result?.Phone;
                this.originalCellulare = result?.Phone;
                if (!this.checkIsNullField(this.cellulare)) {
                    this.phoneValidated = true;
                    this.phoneDisabled = true;
                } else {
                    this.phoneValidated = false;
                    this.phoneDisabled = false;
                }
                this.email = result?.Email;
                if (!this.checkIsNullField(this.cellulare)) {
                    this.emailValidated = true;
                    this.emailDisabled = true;
                } else {
                    this.emailValidated = false;
                    this.emailDisabled = false;
                }
                this.contactObj = result;
            }
        });
    }

    async getBusinessPartnerInfo() {
        this.noRecordFound = false;
        try {
            await this.withLoading(async () => {
                const result = await getBpList({});

                if ((result?.length || 0) > 0) {
                    const tempAccountList = result.map((acc) => ({
                        id: acc.Id,
                        recordTitle: {
                            label: this.labels.afconsBpcode,
                            value: acc.AQP_Business_Partner__c
                        },
                        codiceBp: acc.AQP_Business_Partner__c,
                        recordSubTitle: { label: this.labels.genericName, value: acc.Name },
                        recordFields: [
                            //{ label: this.labels.afconsActas, value: this.labels.amministratore },
                            {
                                label: this.labels.addressorregisteredoffice,
                                value: this.checkIsNullField(acc.vlocity_cmt__PremisesId__r?.Name) ? this.labels.noResidenceAddress : acc?.vlocity_cmt__PremisesId__r?.Name
                            },
                            {
                                label: this.labels.ragioneSociale,
                                value: this.checkIsNullField(acc.AQP_Ragione_Sociale__c) ? this.labels.afconsNoragionesociale : acc.AQP_Ragione_Sociale__c
                            },
                            {
                                label: this.labels.LABEL_AQP_AssociaBP_Label_CF,
                                value: acc.AQP_Codice_Fiscale__c
                            },
                            { label: this.labels.vatNumber, value: acc.AQP_Partita_Iva__c }
                        ],
                        showFooter: true,
                        footer: { label: this.labels.selectBpButtonlabel, value: acc.Id }
                    }));

                    this.bpList = tempAccountList;
                    if (this.bpList.length === 1) {
                        this.accountObj = this.bpList[0];
                        this.bpInput = this.bpList[0].id;
                        this.bpId = this.bpList[0].id;
                        await this.getContractByBP(this.bpInput);
                    } else {
                        this.recordList = tempAccountList;
                    }
                    this.showAssociaOtherBp = true;
                } else {
                    this.noRecordFound = true;
                    this.noRecordMessage = this.labels.notAllowNoBP;
                    this.associaBp = true;
                    this.showAssociaOtherBp = false;
                }
            });

            return this.bpList;
        } catch (error) {
            console.log("Error getBusinessPartnerInfo: ", error);
            this.noRecordFound = true;
            this.noRecordMessage = this.labels.contractRetrieveError;
            this.showAssociaOtherBp = false;
            throw error;
        }
    }

    checkIsNullField(fieldValue) {
        return fieldValue === null || fieldValue === undefined || fieldValue === "";
    }
    get optionsStatus() {
        return [
            { label: " - ", value: "" },
            { label: this.labels.contractStatusActive, value: "03" },
            { label: this.labels.contractStatusTerminated, value: "05" }
        ];
    }

    getFilterValue(dataId) {
        return this.template.querySelector(`[data-id="${dataId}"]`)?.value?.trim?.() || "";
    }

    normalizeFilterValue(value) {
        return String(value || "")
            .trim()
            .toUpperCase();
    }

    getContractSupplyAddress(contractItem) {
        return String(contractItem?.supplyAddress || "");
    }

    logFilterDebug(label, payload) {
        if (!this.debugFilters) {
            return;
        }
        const printable = Object.entries(payload || {})
            .map(([key, value]) => `${key}=${value === undefined ? "undefined" : value === null ? "null" : String(value)}`)
            .join(" | ");
        console.log(`[FortiConsumi][Debug] ${label}: ${printable}`);
    }

    handleFiltersToggleKeydown(event) {
        if (event.key === "Enter" || event.key === " ") {
            this.focusFiltersOnOpen = true;
        }
    }

    toggleFilter(event) {
        this.isFilterOpen = !this.isFilterOpen;
        this.cssFilter = this.isFilterOpen ? "collapsible open" : "collapsible";
        this.a11yStatusMessage = this.isFilterOpen ? "Pannello filtri contratti aperto." : "Pannello filtri contratti chiuso.";
        if (this.isFilterOpen) {
            const openedByKeyboard = this.focusFiltersOnOpen || event?.detail === 0;
            this.focusFiltersOnOpen = false;
            if (!openedByKeyboard) {
                return;
            }
            requestAnimationFrame(() => {
                const firstFilterField = this.template.querySelector('[data-id="statusFilter"]');
                firstFilterField?.focus();
            });
            return;
        }
        this.focusFiltersOnOpen = false;
        requestAnimationFrame(() => {
            const filterToggleButton = this.template.querySelector('[data-id="filtersToggleButton"]');
            filterToggleButton?.focus();
        });
    }

    handleFiltersPanelKeydown(event) {
        if ((event.key === "Escape" || event.key === "Esc") && this.isFilterOpen) {
            event.preventDefault();
            event.stopPropagation();
            this.toggleFilter();
        }
    }

    handleFilterChange() {
        this.a11yStatusMessage = "Filtro aggiornato. Premi Ricerca per applicare i filtri.";
    }

    searchContracts() {
        this.a11yStatusMessage = "Ricerca contratti in corso.";
        this.applyContractFilters();
    }

    resetFilters() {
        ["statusFilter", "addressFilter", "contractNumberFilter"].forEach((dataId) => {
            this.template.querySelectorAll(`[data-id="${dataId}"]`)?.forEach((field) => {
                field.value = "";
            });
        });
        this.a11yStatusMessage = "Filtri contratti azzerati.";
        this.applyContractFilters();
    }

    recomputeActionButtons() {
        this.enableAttivazione = this.contractList.some((item) => item.isActive === false);
        this.enableDisattivazione = this.contractList.some((item) => item.isActive === true);
    }

    applyContractFilters() {
        const sourceContracts = this.fullContractList;
        let filtered = [...sourceContracts];
        if (this.showFilter) {
            const statusFilter = this.getFilterValue("statusFilter");
            const addressFilter = this.getFilterValue("addressFilter");
            const contractNumberFilter = this.normalizeFilterValue(this.getFilterValue("contractNumberFilter"));
            this.logFilterDebug("Filter input", {
                statusFilter,
                addressFilter,
                contractNumberFilter,
                sourceCount: sourceContracts.length,
                visibleCount: this.contractList.length
            });
            filtered = filtered.filter((item) => {
                if (!this.checkIsNullField(statusFilter) && item.contractStatusCode !== statusFilter) {
                    return false;
                }
                if (!this.checkIsNullField(addressFilter) && this.getContractSupplyAddress(item).toUpperCase().indexOf(addressFilter.toUpperCase()) < 0) {
                    return false;
                }
                if (!this.checkIsNullField(contractNumberFilter) && !this.normalizeFilterValue(item.contractNumber).includes(contractNumberFilter)) {
                    return false;
                }
                return true;
            });
        }

        this.contractList = filtered;
        this.showFilteredNoResult = filtered.length === 0;
        this.showContractList = false;
        this.selectedRecord = (this.selectedRecord || []).filter((id) => filtered.some((item) => item.id === id));
        this.recomputeActionButtons();
        this.a11yStatusMessage = this.showFilteredNoResult ? "Nessun record trovato con i filtri selezionati." : `${filtered.length} record trovati.`;
        requestAnimationFrame(() => {
            this.showContractList = !this.showFilteredNoResult;
        });
        this.logFilterDebug("Filter result", {
            filteredCount: filtered.length,
            firstId: filtered.length > 0 ? filtered[0].id : "",
            firstContractNumber: filtered.length > 0 ? filtered[0].contractNumber : "",
            firstSupplyAddress: filtered.length > 0 ? filtered[0].supplyAddress : "",
            firstContractStatusCode: filtered.length > 0 ? filtered[0].contractStatusCode : ""
        });
        this.logFilterDebug("Data passed to selectableCardList", {
            recordlistCompleteCount: this.contractList.length,
            firstRecordId: this.contractList.length > 0 ? this.contractList[0].id : "",
            firstRecordTitle: this.contractList.length > 0 ? this.contractList[0].title : ""
        });
    }

    enableAttivazione = false;
    enableDisattivazione = false;

    async getContractByBP(businessPartnerId) {
        try {
            await this.withLoading(async () => {
                const result = await getContractList({
                    accountId: businessPartnerId
                });
                this.logFilterDebug("Initial callback contracts", {
                    totalContracts: result?.length || 0,
                    firstRawId: (result?.length || 0) > 0 ? result[0].Id : "",
                    firstRawContractNumber: (result?.length || 0) > 0 ? result[0].AQP_Numero_Contratto__c : "",
                    firstRawContractStatusCode: (result?.length || 0) > 0 ? result[0].AQP_Stato_Contratto__c : "",
                    firstRawPremisesName: (result?.length || 0) > 0 ? result[0].AQP_Asset__r?.vlocity_cmt__ServicePointId__r?.vlocity_cmt__PremisesId__r?.Name : ""
                });
                this.enableAttivazione = false;
                this.enableDisattivazione = false;
                if ((result?.length || 0) > 0) {
                    var listContract = [];
                    for (var contr of result) {
                        var objTemp = {};
                        objTemp.id = contr.Id;
                        objTemp.contractStatusCode = String(contr.AQP_Stato_Contratto__c || "");
                        objTemp.contractNumber = String(contr.AQP_Numero_Contratto__c || "");
                        objTemp.supplyAddress = contr.AQP_Asset__r?.vlocity_cmt__ServicePointId__r?.vlocity_cmt__PremisesId__r?.Name ? contr.AQP_Asset__r?.vlocity_cmt__ServicePointId__r?.vlocity_cmt__PremisesId__r?.Name : "";
                        objTemp.city = String(contr.AQP_Asset__r?.vlocity_cmt__ServicePointId__r?.vlocity_cmt__PremisesId__r?.vlocity_cmt__City__c || "");
                        // Data Richiesta: 20260403 - 20260403_Revisione Testi MyAqp_03042026.md - Item 5
                        // Verificato: separatore " : " già corretto (spazio-due punti-spazio)
                        objTemp.title = this.labels.afconsContractnumber + ": " + (contr.AQP_Numero_Contratto__c ? contr.AQP_Numero_Contratto__c : "");
                        objTemp.shortDesc = this.labels.afconsSupplyaddress + ": " + contr.AQP_Asset__r?.vlocity_cmt__ServicePointId__r?.vlocity_cmt__PremisesId__r?.Name;
                        objTemp.isOpen = false;
                        objTemp.css = "collapsible";
                        var detailListTemp = [];
                        detailListTemp.push({ key: this.labels.afconsContractnumber, value: contr.AQP_Numero_Contratto__c });
                        detailListTemp.push({ key: this.labels.afconsBpcode, value: contr.Account?.Parent?.AQP_Business_Partner__c });
                        detailListTemp.push({ key: this.labels.afconsSupplyaddress, value: contr.AQP_Asset__r?.vlocity_cmt__ServicePointId__r?.vlocity_cmt__PremisesId__r?.Name });
                        const isAlertActive = contr.Account?.AQP_Stato_Alert_Forti_Consumi__c === "Attivo";
                        objTemp.isActive = isAlertActive;
                        objTemp.status = isAlertActive ? "Attivo" : "Non Attivo";
                        detailListTemp.push({ key: this.labels.afconsStatushighcons, value: objTemp.status });
                        if (!this.checkIsNullField(contr.Account?.AQP_Cellulare_Alert_Forti_Consumi__c) && !this.checkIsNullField(contr.Account?.AQP_Email_Alert_Forti_Consumi__c)) {
                            detailListTemp.push({
                                key: this.labels.afconsChannelhighcons,
                                value: contr.Account?.AQP_Cellulare_Alert_Forti_Consumi__c + " - " + contr.Account?.AQP_Email_Alert_Forti_Consumi__c
                            });
                        } else if (!this.checkIsNullField(contr.Account?.AQP_Cellulare_Alert_Forti_Consumi__c)) {
                            detailListTemp.push({
                                key: this.labels.afconsChannelhighcons,
                                value: contr.Account?.AQP_Cellulare_Alert_Forti_Consumi__c
                            });
                        } else {
                            detailListTemp.push({
                                key: this.labels.afconsChannelhighcons,
                                value: contr.Account?.AQP_Email_Alert_Forti_Consumi__c
                            });
                        }
                        if (!isAlertActive) {
                            objTemp.isError = true;
                        } else {
                            objTemp.isOk = true;
                        }
                        objTemp.isDisabledOverride = false;
                        objTemp.detailList = detailListTemp;
                        listContract.push(objTemp);
                    }
                    this.logFilterDebug("Mapped contracts (first only)", {
                        mappedCount: listContract.length,
                        firstMappedId: listContract.length > 0 ? listContract[0].id : "",
                        firstMappedContractNumber: listContract.length > 0 ? listContract[0].contractNumber : "",
                        firstMappedContractStatusCode: listContract.length > 0 ? listContract[0].contractStatusCode : "",
                        firstMappedSupplyAddress: listContract.length > 0 ? listContract[0].supplyAddress : ""
                    });
                    this.fullContractList = listContract;
                    this.allContractList = listContract;
                    this.applyContractFilters();
                } else {
                    this.noRecordFound = true;
                    this.noRecordMessage = this.labels.noContractMessage;
                    this.reselectBp = true;
                    this.fullContractList = [];
                    this.allContractList = [];
                    this.contractList = [];
                    this.showFilteredNoResult = false;
                }
                this.showInfoContract = true;
            });
            return this.contractList;
        } catch (error) {
            this.reselectBp = true;
            this.noRecordFound = true;
            this.noRecordMessage = this.labels.contractRetrieveError;
            throw error;
        }
    }

    async handleFooterSelect(event) {
        if (event.detail.selectedType === "BP") {
            this.bpInput = event.detail.id;
            this.bpId = event.detail.id;
            this.accountObj = this.bpList.filter((acc) => acc.id == this.bpId)[0];
            await this.getContractByBP(this.bpId);
        }
    }

    changeBP(event) {
        this.showInfoContract = false;
        this.showFilteredNoResult = false;
        this.showContractList = true;
        this.recordList = this.bpList;
        this.enableAttivazione = false;
        this.enableDisattivazione = false;
    }
    selectedRecord = [];
    disableAllContracts = false;
    handleRecordSelected(event) {
        this.selectedRecord = event.detail;
        this.disableAllContracts = false;
    }
    showModalDisattivazione = false;
    async disattivaCanaleFortiCons(event) {
        // WCAG 2.1 2.4.3 (Alert Forti Consumi): memorizza il trigger per ripristinare il focus alla chiusura.
        this.lastFocusedElement = this.template.activeElement;
        this.showModalDisattivazione = true;
        const availableIds = (this.contractList || []).map((c) => c.id).filter((id) => id);
        const validSelected = (this.selectedRecord || []).filter((id) => availableIds.indexOf(id) >= 0);
        if (validSelected.length <= 0) {
            this.disableAllContracts = true;
            this.selectedRecord = availableIds;
        } else {
            this.disableAllContracts = false;
            this.selectedRecord = validSelected;
        }
    }

    chiudiModalDisattivazione(event) {
        this.showModalDisattivazione = false;
        this.disableAllContracts = false;
        this.restoreFocusAfterModalClose();
    }

    showModalAttivazione = false;
    async attivaCanaleFortiCons(event) {
        if (this.selectedRecord.length <= 0) {
            this.showLwrToast(this.labels.toastTitleWarning, this.labels.afconsSelectinactivetoenable, "warning");
            return;
        }

        await this.withLoading(async () => {
            const result = await getInfoUser({});
            if (!this.checkIsNullField(result)) {
                this.cellulare = result?.Phone;
                this.originalCellulare = result?.Phone;
                if (!this.checkIsNullField(this.cellulare)) {
                    this.phoneValidated = true;
                    this.phoneDisabled = true;
                } else {
                    this.phoneValidated = false;
                    this.phoneDisabled = false;
                }
                this.email = result?.Email;
                if (!this.checkIsNullField(this.cellulare)) {
                    this.emailValidated = true;
                    this.emailDisabled = true;
                } else {
                    this.emailValidated = false;
                    this.emailDisabled = false;
                }
                this.contactObj = result;
            }
            // WCAG 2.1 2.4.3 (Alert Forti Consumi): memorizza il trigger per ripristinare il focus alla chiusura.
            this.lastFocusedElement = this.template.activeElement;
            this.showModalAttivazione = true;
        });
    }
    enableEmail = false;
    handleEnableEmailChange(event) {
        this.enableEmail = event.target.checked;
    }

    enablePhone = false;
    handleEnablePhoneChange(event) {
        this.enablePhone = event.target.checked;
    }

    chiudiModalAttivazione(event) {
        this.showEmailOtpSection = false;
        this.showPhoneOtpSection = false;
        this.showModalAttivazione = false;
        this.emailFirstSendOtpSection = false;
        this.phoneFirstSendOtpSection = false;
        this.enablePhone = false;
        this.enableEmail = false;
        this.restoreFocusAfterModalClose();
    }

    renderedCallback() {
        // WCAG 2.1 2.4.3 (Alert Forti Consumi): quando la modale si apre, porta il focus al primo controllo interattivo.
        const isAnyModalOpen = this.showModalAttivazione || this.showModalDisattivazione;
        if (isAnyModalOpen && !this.wasAnyModalOpen) {
            this.wasAnyModalOpen = true;
            requestAnimationFrame(() => this.focusFirstElementInModal());
        }
        if (!isAnyModalOpen && this.wasAnyModalOpen) {
            this.wasAnyModalOpen = false;
        }
    }

    handleModalKeyDown(event) {
        // WCAG 2.1 2.1.2 (Alert Forti Consumi): ESC chiude la modale e TAB mantiene il focus all'interno.
        if (event.key === "Escape" || event.key === "Esc") {
            event.preventDefault();
            if (this.showModalAttivazione) {
                this.chiudiModalAttivazione();
            } else if (this.showModalDisattivazione) {
                this.chiudiModalDisattivazione();
            }
            return;
        }

        if (event.key !== "Tab") {
            return;
        }

        const modalContainer = this.getActiveModalContainer();
        if (!modalContainer) {
            return;
        }

        const focusableElements = this.getFocusableElements(modalContainer);
        if (!focusableElements.length) {
            event.preventDefault();
            return;
        }

        const firstElement = focusableElements[0];
        const lastElement = focusableElements[focusableElements.length - 1];
        const current = this.template.activeElement;

        if (event.shiftKey && current === firstElement) {
            event.preventDefault();
            lastElement.focus();
            return;
        }

        if (!event.shiftKey && current === lastElement) {
            event.preventDefault();
            firstElement.focus();
        }
    }

    getActiveModalContainer() {
        if (this.showModalAttivazione) {
            return this.template.querySelector(".slds-modal.slds-fade-in-open .slds-modal__container");
        }

        if (this.showModalDisattivazione) {
            return this.template.querySelector(".slds-modal.slds-fade-in-open .slds-modal__container");
        }

        return null;
    }

    getFocusableElements(rootElement) {
        const selector = ["button:not([disabled])", "a[href]", "input:not([disabled])", "select:not([disabled])", "textarea:not([disabled])", "[tabindex]:not([tabindex='-1'])", "lightning-button:not([disabled])", "lightning-input:not([disabled])", "lightning-button-icon:not([disabled])", "lightning-combobox:not([disabled])"].join(",");
        return Array.from(rootElement.querySelectorAll(selector)).filter((element) => {
            if (element.disabled) {
                return false;
            }
            return !(element.offsetParent === null && getComputedStyle(element).position !== "fixed");
        });
    }

    focusFirstElementInModal() {
        const modalContainer = this.getActiveModalContainer();
        if (!modalContainer) {
            return;
        }

        const focusableElements = this.getFocusableElements(modalContainer);
        if (!focusableElements.length) {
            return;
        }

        focusableElements[0].focus();
    }

    restoreFocusAfterModalClose() {
        const target = this.lastFocusedElement;
        if (!target || typeof target.focus !== "function") {
            return;
        }
        requestAnimationFrame(() => {
            try {
                target.focus();
            } catch (e) {
                // no-op
            }
        });
    }

    get disableConfirmText() {
        return this.disableAllContracts ? this.labels.afconsDisableconfirmtextAll : this.labels.afconsDisableconfirmtext;
    }
    showLwrToast() {
        showCentralizedToast(this, ...arguments);
        return;
    }

    async disattivaAlert(event) {
        await this.withLoading(async () => {
            const result = await disattivazioneFortiConsumi({ numContratti: this.selectedRecord, origin: getCaseOrigin() });
            if (result == "OK") {
                this.showLwrToast(this.labels.toastTitleSuccess, this.labels.afconsDisablesuccess, "success");

                this.showInfoContract = false;
                await this.getContractByBP(this.bpId);
                this.selectedRecord = [];
                this.disableAllContracts = false;
                this.chiudiModalDisattivazione();
            } else {
                this.showLwrToast(this.labels.toastTitleError, result, "error");
            }
        });
    }

    async attivaAlert(event) {
        this.showPhoneOtpSection = false;
        this.showEmailOtpSection = false;
        if (!this.enablePhone && !this.enableEmail) {
            this.showLwrToast(this.labels.toastTitleWarning, this.labels.afconsOnechannelrequired, "warning");
            return;
        }
        if (!this.phoneValidated && this.enablePhone) {
            this.showLwrToast(this.labels.toastTitleWarning, this.labels.afconsPhonevalidationrequired, "warning");
            return;
        }

        if (!this.emailValidated && this.enableEmail) {
            this.showLwrToast(this.labels.toastTitleWarning, this.labels.afconsEmailvalidationrequired, "warning");
            return;
        }

        var obj = {};
        obj.numContratti = this.selectedRecord;
        if (this.enablePhone) obj.phone = this.cellulare;
        if (this.enableEmail) obj.email = this.email;

        await this.withLoading(async () => {
            const result = await attivazioneFortiConsumi({ numContratti: obj.numContratti, phone: obj.phone, email: obj.email, origin: getCaseOrigin() });
            if (result == "OK") {
                this.showLwrToast(this.labels.toastTitleSuccess, this.labels.afconsEnablesuccess, "success");

                this.showInfoContract = false;
                await this.getContractByBP(this.bpId);
                this.selectedRecord = [];
                this.disableAllContracts = false;
                this.chiudiModalAttivazione();
            } else {
                this.showLwrToast(this.labels.toastTitleError, result, "error");
            }
        });
    }

    changePhone(event) {
        this.cellulare = event?.detail?.value ?? event?.target?.value;
    }

    changeEmail(event) {
        this.email = event.currentTarget.value;
    }

    //-------------------------------GESTIONE OTP

    showPhoneOtpSection = false;
    showEmailOtpSection = false;
    phoneFirstSendOtpSection = false;
    emailFirstSendOtpSection = false;
    changePhoneNumber(event) {
        const normalizedCurrent = (this.cellulare || "").replace(/\s/g, "");
        const normalizedOriginal = (this.originalCellulare || "").replace(/\s/g, "");
        const unchangedOriginalNumber = normalizedOriginal && normalizedCurrent === normalizedOriginal;

        // Clicking "change phone" must always enable OTP flow, even if the current value matches the original one.
        this.phoneDisabled = false;
        this.phoneFirstSendOtpSection = true;
        this.showPhoneOtpSection = false;
        this.isOTPPhoneBTNDisabled = false;
        this.phoneValidated = false;
        this.otpPhoneError = null;
        this.phoneOtp = null;

        if (unchangedOriginalNumber) {
            this.cellulare = this.originalCellulare;
        }
    }

    changeEmailNumber(event) {
        this.emailDisabled = false;
        this.emailFirstSendOtpSection = true;
        this.showEmailOtpSection = false;
        //this.email = null;
        this.isOTPEmailBTNDisabled = false;
        this.emailValidated = false;
    }

    isOTPPhoneBTNDisabled = false;
    isResend = false;
    otpPhoneError;
    phoneOtp;
    phoneValidated = false;

    isOTEmailBTNDisabled = false;
    isEmailResend = false;
    otpEmailError;
    emailOtp;
    emailValidated = false;
    emailError = "";

    resetValidations(tipoInvio) {
        if (this.checkIsNullField(tipoInvio)) {
            this.template.querySelectorAll("lightning-input, lightning-textarea, lightning-combobox").forEach((inp) => {
                inp.setCustomValidity("");
                inp.reportValidity();
            });
        } else if (tipoInvio == "isSMS") {
            const phoneInputCmp = this.template.querySelector("[data-id='cellulare']");
            phoneInputCmp.setCustomValidity("");
            phoneInputCmp.reportValidity();
        } else if (tipoInvio == "isEmail") {
            const emailInputCmp = this.template.querySelector("[data-id='email']");
            emailInputCmp.setCustomValidity("");
            emailInputCmp.reportValidity();
        }
    }

    validateCellulare() {
        let validationFlag = true;

        const phoneInputCmp = this.template.querySelector("[data-id='cellulare']");
        const phoneRegex = /^(\+39)?\s*\d{3}\s*\d{6,7}$/;
        if (phoneInputCmp) {
            this.phoneValue = phoneInputCmp?.value;
            if (this.checkIsNullField(this.phoneValue)) {
                phoneInputCmp?.setCustomValidity(this.labels.validationInserireNumeroTelefono);
                phoneInputCmp?.reportValidity();
                validationFlag = false;
            } else {
                const validPhone = phoneRegex.test(this.phoneValue);

                if (!validPhone) {
                    phoneInputCmp?.setCustomValidity(this.labels.validationInserireNumeroTelefonoValido);
                    phoneInputCmp?.reportValidity();
                    validationFlag = false;
                }
            }
        }
        return validationFlag;
    }

    validateEmail() {
        let validationFlag = true;

        const emailInputCmp = this.template.querySelector("[data-id='email']");
        const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

        if (emailInputCmp) {
            this.emailValue = emailInputCmp?.value;
            if (this.checkIsNullField(this.emailValue)) {
                emailInputCmp?.setCustomValidity(this.labels.afconsInputemailrequired);
                emailInputCmp?.reportValidity();
                validationFlag = false;
            } else {
                const validEmail = emailRegex.test(this.emailValue);

                if (!validEmail) {
                    emailInputCmp?.setCustomValidity(this.labels.afconsInputemailinvalid);
                    emailInputCmp?.reportValidity();
                    validationFlag = false;
                }
            }
        }
        return validationFlag;
    }

    async handleClickOtp(tipoInvio) {
        var valid = true;
        if (tipoInvio == "isSMS") {
            valid = valid && this.validateCellulare();
        } else if (tipoInvio == "isEmail") {
            valid = valid && this.validateEmail();
        }
        if (valid == false) {
            return;
        } else {
            this.resetValidations(tipoInvio);
        }
        //const tipoInvio = "isSMS";
        let parametriToSendBE = [];

        parametriToSendBE[0] = tipoInvio;
        if (tipoInvio === "isSMS" && this.cellulare) {
            parametriToSendBE[1] = this.cellulare;
        } else if (tipoInvio === "isEmail" && this.email) {
            parametriToSendBE[1] = this.email;
        }

        try {
            await this.withLoading(async () => {
                const sendOtpResult = await executeSendOTP({
                    inputsFromFE: parametriToSendBE
                });

                if (sendOtpResult) {
                    // Data Richiesta: 20260416 - 20260416_Revisione_Testi_MyAQP_16042026.md - Item 2
                    if (tipoInvio === "isSMS") {
                        const otpMessage = this.labels.afconsOtpsmssent;
                        this.isOTPPhoneBTNDisabled = true;
                        this.phoneDisabled = true;
                        this.showLwrToast("Success", otpMessage, "success");
                    } else if (tipoInvio === "isEmail") {
                        const otpMessage = this.labels.afconsOtpemailsent;
                        this.isOTPEmailBTNDisabled = true;
                        this.emailDisabled = true;
                        this.showLwrToast("Success", otpMessage, "success");
                    }
                } else {
                    const otpErrorMessage = this.labels.afConsOtpSendError;
                    this.showLwrToast("Error", otpErrorMessage, "error");
                }
            });
        } catch (error) {
            console.log("handleClickOtp ERROR : ", JSON.stringify(error));
            this.showEmailOtpSection = false;
            this.showPhoneOtpSection = false;
            this.showLwrToast(this.labels.toastTitleError, this.labels.afConsOtpMaxAttempts, "error");
        }
    }

    async verifyPhoneOtp() {
        const otpInputCmp = this.template.querySelector("[data-id='otpInput']");
        if (otpInputCmp) {
            this.phoneOtp = otpInputCmp?.value;
        }

        if (!this.phoneOtp || this.phoneOtp.length < 5) {
            this.otpPhoneError = this.labels.validationInserireOtp;
            return;
        }

        try {
            await this.withLoading(async () => {
                const result = await verifyOTP({
                    riferimento: this.cellulare,
                    otpInserito: this.phoneOtp
                });

                if (result === true) {
                    this.successPhoneMessage = this.labels.afConsPhoneVerified;
                    this.showPhoneOtpSection = false;
                    this.phoneOtp = null;
                    this.phoneOtpSentMsg = null;
                    this.phoneValidated = true;

                    this.phoneFirstSendOtpSection = false;
                } else {
                    this.otpPhoneError = this.labels.afConsOtpInvalid;
                }
            });
        } catch (error) {
            this.otpPhoneError = this.labels.afConsOtpVerifyError;
        }
    }

    async verifyEmailOtp() {
        const otpEmailInputCmp = this.template.querySelector("[data-id='otpEmailInput']");
        if (otpEmailInputCmp) {
            this.emailOtp = otpEmailInputCmp?.value;
        }

        if (!this.emailOtp || this.emailOtp.length < 5) {
            this.otpEmailError = this.labels.afConsOtpEmailRequired;
            return;
        }

        try {
            await this.withLoading(async () => {
                const result = await verifyOTP({
                    riferimento: this.email,
                    otpInserito: this.emailOtp
                });

                if (result === true) {
                    this.successEmailMessage = this.labels.afConsEmailVerified;
                    this.showEmailOtpSection = false;
                    this.emailOtp = null;
                    this.emailOtpSentMsg = null;
                    this.emailValidated = true;
                    this.emailFirstSendOtpSection = false;
                } else {
                    this.otpEmailError = this.labels.afConsOtpInvalid;
                }
            });
        } catch (error) {
            this.otpEmailError = this.labels.afConsOtpVerifyError;
        }
    }

    sendPhoneOtp() {
        const phoneInputCmp = this.template.querySelector("[data-id='phoneInput']");
        const phoneRegex = /^(\+39)?\s*\d{3}\s*\d{6,7}$/;

        if (phoneInputCmp && !phoneRegex.test(phoneInputCmp?.value)) {
            phoneInputCmp?.setCustomValidity(this.labels.validationInserireNumeroTelefonoValido);
            phoneInputCmp?.reportValidity();
            return;
        }

        this.showPhoneOtpSection = true;
        this.isResend = false;
        this.phoneOtp = null;
        this.handleClickOtp("isSMS");
    }

    sendEmailOtp() {
        const emailInputCmp = this.template.querySelector("[data-id='emailInput']");
        const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

        if (emailInputCmp && !emailRegex.test(emailInputCmp?.value)) {
            emailInputCmp?.setCustomValidity(this.labels.afConsInputEmailInvalid);
            emailInputCmp?.reportValidity();
            return;
        }

        this.showEmailOtpSection = true;
        this.isEmailResend = false;
        this.emailOtp = null;
        this.handleClickOtp("isEmail");
    }

    reSendPhoneOtp() {
        this.showPhoneOtpSection = true;
        this.isResend = true;
        this.phoneOtp = null;
        this.handleClickOtp("isSMS");
    }

    reSendEmailOtp() {
        this.showEmailOtpSection = true;
        this.isEmailResend = true;
        this.emailOtp = null;
        this.handleClickOtp("isEmail");
    }

    isLoading = false;
    async withLoading(fn) {
        this.isLoading = true;
        try {
            return await fn();
        } catch (error) {
            console.error("withLoading error:", error);
            this.showLwrToast(this.labels.toastTitleError, (error && (error.body?.message || error.message)) || "Si è verificato un errore", "error");
            // consumiamo l'errore per evitare unhandledrejection
            return undefined;
        } finally {
            this.isLoading = false;
        }
    }

    keyboardMode = false;

    handleKeyDown(event) {
        if (event.key === "Tab") {
            this.keyboardMode = true;
        }
    }

    handleMouseDown() {
        this.keyboardMode = false;
    }

    handleCheckboxFocus(event) {
        if (this.keyboardMode) {
            var checkbox = event.currentTarget.closest(".slds-checkbox");
            var faux = checkbox.querySelector(".slds-checkbox_faux");
            faux.classList.add("is-focused");
        }
    }

    handleCheckboxBlur(event) {
        var checkbox = event.currentTarget.closest(".slds-checkbox");
        var faux = checkbox.querySelector(".slds-checkbox_faux");
        faux.classList.remove("is-focused");
    }
}