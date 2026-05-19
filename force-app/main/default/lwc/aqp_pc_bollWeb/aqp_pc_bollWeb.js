import { LightningElement, track } from "lwc";
import getBpList from "@salesforce/apex/AQP_PC_ProcessiController.getCustomerBpList";
import getContractList from "@salesforce/apex/AQP_PC_ProcessiController.getCustomerContractList";
import getInfoUser from "@salesforce/apex/AQP_PC_ProcessiController.getUserMainContact";
//import attivazioneBollettaMail from "@salesforce/apex/AQP_PC_AlertForteConsumi_Ctrl.attivazioneAlertForteConsumi";
//import disattivazioneBollettaMail from "@salesforce/apex/AQP_PC_AlertForteConsumi_Ctrl.disattivazioneAlertForteConsumi";
import executeSendOTP from "@salesforce/apex/AQP_OTP_UtilityMethods.executeSendOTP";
import verifyOTP from "@salesforce/apex/AQP_OTP_UtilityMethods.verifyOTP";
import attivazioneBollettaMail from "@salesforce/apex/AQP_PC_BollettaMail_Controller.attivazioneBollettaMail";
import disattivazioneBollettaMail from "@salesforce/apex/AQP_PC_BollettaMail_Controller.disattivazioneBollettaMail";
import getAttivazioneGhostImpact from "@salesforce/apex/AQP_PC_BollettaMail_Controller.getAttivazioneGhostImpact";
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
import AQP_PC_AFCons_ButtonResendOtp from "@salesforce/label/c.AQP_PC_AFCons_ButtonResendOtp";
import AQP_PC_AFCons_NoContract from "@salesforce/label/c.AQP_PC_AFCons_NoContract";
import AQP_PC_AFCons_OtpEmailRequired from "@salesforce/label/c.AQP_PC_AFCons_OtpEmailRequired";
import AQP_PC_AFCons_OtpEmailSent from "@salesforce/label/c.AQP_PC_AFCons_OtpEmailSent";
import AQP_PC_AFCons_OtpInvalid from "@salesforce/label/c.AQP_PC_AFCons_OtpInvalid";
import AQP_PC_AFCons_OtpMaxAttempts from "@salesforce/label/c.AQP_PC_AFCons_OtpMaxAttempts";
import AQP_PC_AFCons_OtpSendError from "@salesforce/label/c.AQP_PC_AFCons_OtpSendError";
import AQP_PC_AFCons_OtpSmsSent from "@salesforce/label/c.AQP_PC_AFCons_OtpSmsSent";
import AQP_PC_AFCons_OtpVerifyError from "@salesforce/label/c.AQP_PC_AFCons_OtpVerifyError";
import AQP_PC_AFCons_SupplyAddress from "@salesforce/label/c.AQP_PC_AFCons_SupplyAddress";
import AQP_PC_BollWeb_Assistive_Cancel_Close from "@salesforce/label/c.AQP_PC_BollWeb_Assistive_Cancel_Close";
import AQP_PC_BollWeb_Assistive_Loading from "@salesforce/label/c.AQP_PC_BollWeb_Assistive_Loading";
import AQP_PC_BollWeb_Badge from "@salesforce/label/c.AQP_PC_BollWeb_Badge";
import AQP_PC_BollWeb_Button_Attivazione from "@salesforce/label/c.AQP_PC_BollWeb_Button_Attivazione";
import AQP_PC_BollWeb_Button_Cambia_Indirizzo_Email from "@salesforce/label/c.AQP_PC_BollWeb_Button_Cambia_Indirizzo_Email";
import AQP_PC_BollWeb_Button_Cambia_Numero_Telefono from "@salesforce/label/c.AQP_PC_BollWeb_Button_Cambia_Numero_Telefono";
import AQP_PC_BollWeb_Button_Disattivazione from "@salesforce/label/c.AQP_PC_BollWeb_Button_Disattivazione";
import AQP_PC_BollWeb_Button_Modifica_BP from "@salesforce/label/c.AQP_PC_BollWeb_Button_Modifica_BP";
import AQP_PC_BollWeb_Card_Subtitle_Indirizzo_Fornitura_Prefix from "@salesforce/label/c.AQP_PC_BollWeb_Card_Subtitle_Indirizzo_Fornitura_Prefix";
import AQP_PC_BollWeb_Card_Title_Numero_Contratto_Prefix from "@salesforce/label/c.AQP_PC_BollWeb_Card_Title_Numero_Contratto_Prefix";
import AQP_PC_BollWeb_Checkbox_Attiva_Notifiche_Email from "@salesforce/label/c.AQP_PC_BollWeb_Checkbox_Attiva_Notifiche_Email";
import AQP_PC_BollWeb_Checkbox_Attiva_Notifiche_SMS from "@salesforce/label/c.AQP_PC_BollWeb_Checkbox_Attiva_Notifiche_SMS";
import AQP_PC_BollWeb_Checkbox_Informativa_Vista from "@salesforce/label/c.AQP_PC_BollWeb_Checkbox_Informativa_Vista";
import AQP_PC_BollWeb_Field_Canale_BollettaMail from "@salesforce/label/c.AQP_PC_BollWeb_Field_Canale_BollettaMail";
import AQP_PC_BollWeb_Field_Codice_BP from "@salesforce/label/c.AQP_PC_BollWeb_Field_Codice_BP";
import AQP_PC_BollWeb_Field_Codice_Fiscale from "@salesforce/label/c.AQP_PC_BollWeb_Field_Codice_Fiscale";
import AQP_PC_BollWeb_Field_In_Qualita_Di from "@salesforce/label/c.AQP_PC_BollWeb_Field_In_Qualita_Di";
import AQP_PC_BollWeb_Field_Indirizzo_Residenza_SedeLegale from "@salesforce/label/c.AQP_PC_BollWeb_Field_Indirizzo_Residenza_SedeLegale";
import AQP_PC_BollWeb_Field_Numero_Contratto from "@salesforce/label/c.AQP_PC_BollWeb_Field_Numero_Contratto";
import AQP_PC_BollWeb_Field_Partita_IVA from "@salesforce/label/c.AQP_PC_BollWeb_Field_Partita_IVA";
import AQP_PC_BollWeb_Field_Ragione_Sociale from "@salesforce/label/c.AQP_PC_BollWeb_Field_Ragione_Sociale";
import AQP_PC_BollWeb_Field_Stato_BollettaMail from "@salesforce/label/c.AQP_PC_BollWeb_Field_Stato_BollettaMail";
import AQP_PC_BollWeb_Footer_Seleziona_BP from "@salesforce/label/c.AQP_PC_BollWeb_Footer_Seleziona_BP";
import AQP_PC_BollWeb_Icon_Close_Alt from "@salesforce/label/c.AQP_PC_BollWeb_Icon_Close_Alt";
import AQP_PC_BollWeb_Icon_Close_Title from "@salesforce/label/c.AQP_PC_BollWeb_Icon_Close_Title";
import AQP_PC_BollWeb_Intro_Descrizione from "@salesforce/label/c.AQP_PC_BollWeb_Intro_Descrizione";
import AQP_PC_BollWeb_Link_Leggi_Informativa_Completa from "@salesforce/label/c.AQP_PC_BollWeb_Link_Leggi_Informativa_Completa";
import AQP_PC_BollWeb_Message_Email_Validata from "@salesforce/label/c.AQP_PC_BollWeb_Message_Email_Validata";
import AQP_PC_BollWeb_Message_Generico_Errore from "@salesforce/label/c.AQP_PC_BollWeb_Message_Generico_Errore";
import AQP_PC_BollWeb_Message_No_BP_Trovato from "@salesforce/label/c.AQP_PC_BollWeb_Message_No_BP_Trovato";
import AQP_PC_BollWeb_Message_Numero_Verificato from "@salesforce/label/c.AQP_PC_BollWeb_Message_Numero_Verificato";
import AQP_PC_BollWeb_Modal_Attivazione_Title from "@salesforce/label/c.AQP_PC_BollWeb_Modal_Attivazione_Title";
import AQP_PC_BollWeb_Modal_Disattivazione_Conferma_Message from "@salesforce/label/c.AQP_PC_BollWeb_Modal_Disattivazione_Conferma_Message";
import AQP_PC_BollWeb_Modal_Disattivazione_Title from "@salesforce/label/c.AQP_PC_BollWeb_Modal_Disattivazione_Title";
import AQP_PC_BollWeb_Modal_Informativa_Title from "@salesforce/label/c.AQP_PC_BollWeb_Modal_Informativa_Title";
import AQP_PC_BollWeb_Notice_Modifica_Contatti_OTP from "@salesforce/label/c.AQP_PC_BollWeb_Notice_Modifica_Contatti_OTP";
import AQP_PC_BollWeb_Otp_Email_Verificata_Success from "@salesforce/label/c.AQP_PC_BollWeb_Otp_Email_Verificata_Success";
import AQP_PC_BollWeb_Placeholder_TestoDaDefinire from "@salesforce/label/c.AQP_PC_BollWeb_Placeholder_TestoDaDefinire";
import AQP_PC_BollWeb_Section_Subtitle_AttivazioneDisattivazione from "@salesforce/label/c.AQP_PC_BollWeb_Section_Subtitle_AttivazioneDisattivazione";
import AQP_PC_BollWeb_Section_Title_AttivazioneDisattivazione from "@salesforce/label/c.AQP_PC_BollWeb_Section_Title_AttivazioneDisattivazione";
import AQP_PC_BollWeb_Title_BollettaMail from "@salesforce/label/c.AQP_PC_BollWeb_Title_BollettaMail";
import AQP_PC_BollWeb_Toast_Attivazione_Success from "@salesforce/label/c.AQP_PC_BollWeb_Toast_Attivazione_Success";
import AQP_PC_BollWeb_Toast_Disattivazione_Success from "@salesforce/label/c.AQP_PC_BollWeb_Toast_Disattivazione_Success";
import AQP_PC_BollWeb_Toast_Generic_Error_Message from "@salesforce/label/c.AQP_PC_BollWeb_Toast_Generic_Error_Message";
import AQP_PC_BollWeb_Toast_SelectContract_Attivo from "@salesforce/label/c.AQP_PC_BollWeb_Toast_SelectContract_Attivo";
import AQP_PC_BollWeb_Toast_SelectContract_NonAttivo from "@salesforce/label/c.AQP_PC_BollWeb_Toast_SelectContract_NonAttivo";
import AQP_PC_BollWeb_Toggle_Espandi_Comprimi_Alt from "@salesforce/label/c.AQP_PC_BollWeb_Toggle_Espandi_Comprimi_Alt";
import AQP_PC_BollWeb_Validation_Email_Valida from "@salesforce/label/c.AQP_PC_BollWeb_Validation_Email_Valida";
import AQP_PC_BollWeb_Validation_Informativa_Obbligatoria from "@salesforce/label/c.AQP_PC_BollWeb_Validation_Informativa_Obbligatoria";
import AQP_PC_BollWeb_Validation_Inserire_Email from "@salesforce/label/c.AQP_PC_BollWeb_Validation_Inserire_Email";
import AQP_PC_BollWeb_Validation_Inserire_Numero_Telefono from "@salesforce/label/c.AQP_PC_BollWeb_Validation_Inserire_Numero_Telefono";
import AQP_PC_BollWeb_Validation_Numero_Telefono_Valido from "@salesforce/label/c.AQP_PC_BollWeb_Validation_Numero_Telefono_Valido";
import AQP_PC_BollWeb_Validation_Selezionare_Una_Notifica from "@salesforce/label/c.AQP_PC_BollWeb_Validation_Selezionare_Una_Notifica";
import AQP_PC_BollWeb_Validation_Validare_Cellulare from "@salesforce/label/c.AQP_PC_BollWeb_Validation_Validare_Cellulare";
import AQP_PC_BollWeb_Validation_Validare_Email from "@salesforce/label/c.AQP_PC_BollWeb_Validation_Validare_Email";
import AQP_PC_BollWeb_Value_Amministratore from "@salesforce/label/c.AQP_PC_BollWeb_Value_Amministratore";
import AQP_PC_BollWeb_Value_Attivo from "@salesforce/label/c.AQP_PC_BollWeb_Value_Attivo";
import AQP_PC_BollWeb_Value_No_Indirizzo_Residenza from "@salesforce/label/c.AQP_PC_BollWeb_Value_No_Indirizzo_Residenza";
import AQP_PC_BollWeb_Value_No_Ragione_Sociale from "@salesforce/label/c.AQP_PC_BollWeb_Value_No_Ragione_Sociale";
import AQP_PC_BollWeb_Value_Non_Attivo from "@salesforce/label/c.AQP_PC_BollWeb_Value_Non_Attivo";
import AQP_PC_Button_Confirm from "@salesforce/label/c.AQP_PC_Button_Confirm";
import AQP_PC_Button_Send_Otp from "@salesforce/label/c.AQP_PC_Button_Send_Otp";
import AQP_PC_Email from "@salesforce/label/c.AQP_PC_Email";
import AQP_PC_Label_Otp_Input from "@salesforce/label/c.AQP_PC_Label_Otp_Input";
import AQP_PC_MobilePhone from "@salesforce/label/c.AQP_PC_MobilePhone";
import AQP_PC_Name from "@salesforce/label/c.AQP_PC_Name";
import AQP_PC_Select_BP_ButtonLabel from "@salesforce/label/c.AQP_PC_Select_BP_ButtonLabel";
import AQP_PC_Validation_Inserire_OTP from "@salesforce/label/c.AQP_PC_Validation_Inserire_OTP";
import AQP_PC_Label_Nome from "@salesforce/label/c.AQP_PC_Label_Nome";
// Data Richiesta: 20260402 - 20260402_UAT_Contrattualistica_Varie_Revisione.md - Item 9
import AQP_PC_BollWeb_Email_PEC_HelpText from "@salesforce/label/c.AQP_PC_BollWeb_Email_PEC_HelpText";
import AQP_PC_Label_IndirizzoResidenzaSedeLegale from "@salesforce/label/c.AQP_PC_Label_IndirizzoResidenzaSedeLegale";
import AQP_PC_Label_NoIndirizzoResidenza from "@salesforce/label/c.AQP_PC_Label_NoIndirizzoResidenza";
import AQP_PC_Label_CodiceFiscale from "@salesforce/label/c.AQP_PC_Label_CodiceFiscale";
import AQP_PC_Label_PartitaIVA from "@salesforce/label/c.AQP_PC_Label_PartitaIVA";
import AQP_PC_BollWeb_Error_InvalidServiceResponse from "@salesforce/label/c.AQP_PC_BollWeb_Error_InvalidServiceResponse";
import AQP_PC_BollWeb_Result_Activation_Ok from "@salesforce/label/c.AQP_PC_BollWeb_Result_Activation_Ok";
import AQP_PC_BollWeb_Result_Activation_AlreadyActive from "@salesforce/label/c.AQP_PC_BollWeb_Result_Activation_AlreadyActive";
import AQP_PC_BollWeb_Result_Activation_Ko from "@salesforce/label/c.AQP_PC_BollWeb_Result_Activation_Ko";
import AQP_PC_BollWeb_Result_Deactivation_Ok from "@salesforce/label/c.AQP_PC_BollWeb_Result_Deactivation_Ok";
import AQP_PC_BollWeb_Result_Deactivation_AlreadyInactive from "@salesforce/label/c.AQP_PC_BollWeb_Result_Deactivation_AlreadyInactive";
import AQP_PC_BollWeb_Result_Deactivation_Ko from "@salesforce/label/c.AQP_PC_BollWeb_Result_Deactivation_Ko";
import LABEL_FILTER_ZERO_RESULT from "@salesforce/label/c.AQP_PC_FilterZeroResult";
import LABEL_CONTRACT_STATUS from "@salesforce/label/c.AQP_PC_ContractStatus";
import LABEL_CONTRACT_NUMBER from "@salesforce/label/c.AQP_PC_AFCons_ContractNumber";
import LABEL_CONTRACT_STATUS_ACTIVE from "@salesforce/label/c.AQP_PC_ContractStatusActive";
import LABEL_CONTRACT_STATUS_TERMINATED from "@salesforce/label/c.AQP_PC_ContractStatusTerminated";
import LABEL_BUTTON_FILTER from "@salesforce/label/c.AQP_PC_FilterButton_Label";
import AQP_PC_Rateizz_AvvisoAggiornamentoContrattiCollegati from "@salesforce/label/c.AQP_PC_Rateizz_AvvisoAggiornamentoContrattiCollegati";
import AQP_PC_Rateizz_TestoAvvisoAggiornamentoEmailContrattiCollegati from "@salesforce/label/c.AQP_PC_Rateizz_TestoAvvisoAggiornamentoEmailContrattiCollegati";
import AQP_PC_Rateizz_ContrattiImpattatiNonSelezionati from "@salesforce/label/c.AQP_PC_Rateizz_ContrattiImpattatiNonSelezionati";

export default class Aqp_pc_bollMail extends LightningElement {
    debugFilters = true;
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

        h_bollettamail: AQP_PC_BollWeb_Title_BollettaMail,
        h_qui_sar_possibile_attivare_o_disattivare_sulle_t: AQP_PC_BollWeb_Intro_Descrizione,
        h_boll_Badge: AQP_PC_BollWeb_Badge,
        h_attivazione_disattivazione_bollettamail: AQP_PC_BollWeb_Section_Title_AttivazioneDisattivazione,
        h_seleziona_le_forniture_dove_si_vuole_attivare_o_: AQP_PC_BollWeb_Section_Subtitle_AttivazioneDisattivazione,
        h_attivazione: AQP_PC_BollWeb_Button_Attivazione,
        h_disattivazione: AQP_PC_BollWeb_Button_Disattivazione,
        h_modifica_bp: AQP_PC_BollWeb_Button_Modifica_BP,
        h_check_title: AQP_PC_BollWeb_Icon_Close_Title,
        h_check_alt: AQP_PC_BollWeb_Icon_Close_Alt,
        h_cancel_and_close: AQP_PC_BollWeb_Assistive_Cancel_Close,
        h_attivazione_bollettamail: AQP_PC_BollWeb_Modal_Attivazione_Title,
        h_informativa_sottoscrizione_servizio: AQP_PC_BollWeb_Modal_Informativa_Title,
        h_testo_da_definire: AQP_PC_BollWeb_Placeholder_TestoDaDefinire,
        h_leggi_l_informativa_completa: AQP_PC_BollWeb_Link_Leggi_Informativa_Completa,
        h_espandi_comprimi: AQP_PC_BollWeb_Toggle_Espandi_Comprimi_Alt,
        h_se_si_modificano_i_dati_di_contatto_bisogner_pro: AQP_PC_BollWeb_Notice_Modifica_Contatti_OTP,
        h_attiva_notifiche_email: AQP_PC_BollWeb_Checkbox_Attiva_Notifiche_Email,
        h_cambia_il_tuo_indirizzo_email: AQP_PC_BollWeb_Button_Cambia_Indirizzo_Email,
        h_email_validata: AQP_PC_BollWeb_Message_Email_Validata,
        h_attiva_notifiche_sms: AQP_PC_BollWeb_Checkbox_Attiva_Notifiche_SMS,
        h_cambia_il_numero_di_telefono: AQP_PC_BollWeb_Button_Cambia_Numero_Telefono,
        h_numero_di_tuo_telefono_validato: AQP_PC_BollWeb_Message_Numero_Verificato,
        h_disattivazione_bollettamail: AQP_PC_BollWeb_Modal_Disattivazione_Title,
        h_sicuro_di_voler_disattivare_l_bollettamail_sui_c: AQP_PC_BollWeb_Modal_Disattivazione_Conferma_Message,
        h_loading: AQP_PC_BollWeb_Assistive_Loading,
        h_ho_preso_visione_dell_informativa: AQP_PC_BollWeb_Checkbox_Informativa_Vista,
        h_indietro: LABEL_BACK_BUTTON,
        h_conferma: AQP_PC_Button_Confirm,
        h_inserisci_codice_di_verifica_otp: AQP_PC_Label_Otp_Input,
        h_reinvia_otp: AQP_PC_AFCons_ButtonResendOtp,
        h_invia_codice_di_verifica: AQP_PC_Button_Send_Otp,
        h_email: AQP_PC_Email,
        // Data Richiesta: 20260402 - 20260402_UAT_Contrattualistica_Varie_Revisione.md - Item 9
        emailPecHelpText: AQP_PC_BollWeb_Email_PEC_HelpText,
        h_cellulare: AQP_PC_MobilePhone,
        h_nome: AQP_PC_Name,
        h_indirizzo_fornitura: AQP_PC_AFCons_SupplyAddress,
        h_no_contract: AQP_PC_AFCons_NoContract,
        h_seleziona_bp: AQP_PC_Select_BP_ButtonLabel,
        j_codice_bp: AQP_PC_BollWeb_Field_Codice_BP,
        j_in_qualit_di: AQP_PC_BollWeb_Field_In_Qualita_Di,
        j_amministratore: AQP_PC_BollWeb_Value_Amministratore,
        j_indirizzo_di_residenza_sede_legale: AQP_PC_BollWeb_Field_Indirizzo_Residenza_SedeLegale,
        j_no_indirizzo_di_residenza: AQP_PC_BollWeb_Value_No_Indirizzo_Residenza,
        j_ragione_sociale: AQP_PC_BollWeb_Field_Ragione_Sociale,
        j_nessuna_ragione_sociale: AQP_PC_BollWeb_Value_No_Ragione_Sociale,
        j_codice_fiscale: AQP_PC_BollWeb_Field_Codice_Fiscale,
        j_partita_iva: AQP_PC_BollWeb_Field_Partita_IVA,
        j_numero_contratto_prefix: AQP_PC_BollWeb_Card_Title_Numero_Contratto_Prefix,
        j_indirizzo_fornitura: AQP_PC_BollWeb_Card_Subtitle_Indirizzo_Fornitura_Prefix,
        j_numero_contratto_label: AQP_PC_BollWeb_Field_Numero_Contratto,
        j_stato_bolletta_mail: AQP_PC_BollWeb_Field_Stato_BollettaMail,
        j_canale_bolletta_mail: AQP_PC_BollWeb_Field_Canale_BollettaMail,
        j_attivo: AQP_PC_BollWeb_Value_Attivo,
        j_non_attivo: AQP_PC_BollWeb_Value_Non_Attivo,
        j_seleziona_bp: AQP_PC_BollWeb_Footer_Seleziona_BP,
        j_nessun_bp_trovato: AQP_PC_BollWeb_Message_No_BP_Trovato,
        j_errore: AQP_PC_BollWeb_Message_Generico_Errore,
        j_selezionare_almeno_un_contratto_che_ha_attivo_il: AQP_PC_BollWeb_Toast_SelectContract_Attivo,
        j_selezionare_almeno_un_contratto_che_non_ha_attiv: AQP_PC_BollWeb_Toast_SelectContract_NonAttivo,
        j_e_obbligatorio_prendere_visione_dell_informativa: AQP_PC_BollWeb_Validation_Informativa_Obbligatoria,
        j_e_obbligatorio_selezionare_almeno_una_modalit_di: AQP_PC_BollWeb_Validation_Selezionare_Una_Notifica,
        j_e_obbligatorio_procedere_con_la_validazione_del_: AQP_PC_BollWeb_Validation_Validare_Cellulare,
        j_e_obbligatorio_procedere_con_la_validazione_dell: AQP_PC_BollWeb_Validation_Validare_Email,
        j_l_alert_dei_forti_consumi_stato_attivato_sui_con: AQP_PC_BollWeb_Toast_Attivazione_Success,
        j_l_alert_dei_forti_consumi_stato_disattivato_sui_: AQP_PC_BollWeb_Toast_Disattivazione_Success,
        j_si_verificato_un_errore: AQP_PC_BollWeb_Toast_Generic_Error_Message,
        j_inserire_il_numero_di_telefono: AQP_PC_BollWeb_Validation_Inserire_Numero_Telefono,
        j_inserire_un_numero_di_telefono_valido: AQP_PC_BollWeb_Validation_Numero_Telefono_Valido,
        j_inserire_l_indirizzo_email: AQP_PC_BollWeb_Validation_Inserire_Email,
        j_inserire_un_indirizzo_email_valido: AQP_PC_BollWeb_Validation_Email_Valida,
        j_email_verificata_con_successo: AQP_PC_BollWeb_Otp_Email_Verificata_Success,
        otpSmsSent: AQP_PC_AFCons_OtpSmsSent,
        otpEmailSent: AQP_PC_AFCons_OtpEmailSent,
        otpSendError: AQP_PC_AFCons_OtpSendError,
        otpMaxAttempts: AQP_PC_AFCons_OtpMaxAttempts,
        otpInvalid: AQP_PC_AFCons_OtpInvalid,
        otpVerifyError: AQP_PC_AFCons_OtpVerifyError,
        otpEnterSms: AQP_PC_Validation_Inserire_OTP,
        otpEnterEmail: AQP_PC_AFCons_OtpEmailRequired,
        labelName: AQP_PC_Label_Nome,
        labelAddress: AQP_PC_Label_IndirizzoResidenzaSedeLegale,
        labelNoAddress: AQP_PC_Label_NoIndirizzoResidenza,
        labelTaxCode: AQP_PC_Label_CodiceFiscale,
        labelVat: AQP_PC_Label_PartitaIVA,
        invalidServiceResponse: AQP_PC_BollWeb_Error_InvalidServiceResponse,
        resultActivationOk: AQP_PC_BollWeb_Result_Activation_Ok,
        resultActivationAlreadyActive: AQP_PC_BollWeb_Result_Activation_AlreadyActive,
        resultActivationKo: AQP_PC_BollWeb_Result_Activation_Ko,
        resultDeactivationOk: AQP_PC_BollWeb_Result_Deactivation_Ok,
        resultDeactivationAlreadyInactive: AQP_PC_BollWeb_Result_Deactivation_AlreadyInactive,
        resultDeactivationKo: AQP_PC_BollWeb_Result_Deactivation_Ko,
        filterZeroResult: LABEL_FILTER_ZERO_RESULT,
        contractStatus: LABEL_CONTRACT_STATUS,
        contractNumber: LABEL_CONTRACT_NUMBER,
        contractStatusActive: LABEL_CONTRACT_STATUS_ACTIVE,
        contractStatusTerminated: LABEL_CONTRACT_STATUS_TERMINATED,
        buttonFilterLabel: LABEL_BUTTON_FILTER,
        ghostWarningTitle: AQP_PC_Rateizz_AvvisoAggiornamentoContrattiCollegati,
        ghostWarningText: AQP_PC_Rateizz_TestoAvvisoAggiornamentoEmailContrattiCollegati,
        ghostWarningImpactedContracts: AQP_PC_Rateizz_ContrattiImpattatiNonSelezionati
    };

    showInfoContract = false;
    recordList = [];
    showFooterDetail = false;
    recordIdDetail = "800Fg00000T6KMjIAN";
    bpList = [];
    bpCode;
    caCode;
    cssFilter = "collapsible";
    showFilter = true;
    isFilterOpen = false;
    noRecordFound = false;
    noRecordMessage = this.labels.j_nessun_bp_trovato;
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
                            label: this.labels.j_codice_bp,
                            value: acc.AQP_Business_Partner__c
                        },
                        codiceBp: acc.AQP_Business_Partner__c,
                        recordSubTitle: { label: this.labels.labelName, value: acc.Name },
                        recordFields: [
                            {
                                label: this.labels.labelAddress,
                                value: this.checkIsNullField(acc.vlocity_cmt__PremisesId__r?.Name) ? this.labels.labelNoAddress : acc?.vlocity_cmt__PremisesId__r?.Name
                            },
                            {
                                label: this.labels.labelTaxCode,
                                value: acc.AQP_Codice_Fiscale__c
                            },
                            { label: this.labels.labelVat, value: acc.AQP_Partita_Iva__c }
                        ],
                        showFooter: true,
                        footer: { label: this.labels.j_seleziona_bp, value: acc.Id }
                    }));

                    this.bpList = tempAccountList;
                    if (this.bpList.length === 1) {
                        this.accountObj = this.bpList[0];
                        this.bpInput = this.bpList[0].id;
                        this.bpId = this.bpList[0].id;

                        //RM FIX BOTTONI ATTIVA DISATTIVA
                        this.enableDisattivazione = false;
                        this.enableAttivazione = false;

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
            this.noRecordMessage = this.labels.j_errore;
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
        return String(value || "").trim().toUpperCase();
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
        console.log(`[BollWeb][Debug] ${label}: ${printable}`);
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
        // Data Richiesta: 20260401 - 20260401_Dettaglio_ISSUE_01042026.md - Item 1
        // L'azione Attiva/Aggiorna deve restare disponibile anche quando tutti i contratti sono gia attivi.
        this.enableAttivazione = this.contractList.length > 0;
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
                if (
                    !this.checkIsNullField(addressFilter) &&
                    this.getContractSupplyAddress(item).toUpperCase().indexOf(addressFilter.toUpperCase()) < 0
                ) {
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
                    firstRawPremisesName: (result?.length || 0) > 0 ? result[0].Account?.vlocity_cmt__PremisesId__r?.Name : ""
                });
                this.enableAttivazione = false;
                this.enableDisattivazione = false;
                if ((result?.length || 0) > 0) {
                    var listContract = [];
                    for (var contr of result) {
                        var objTemp = {};
                        objTemp.id = contr.Id;
                        objTemp.caCode = contr.Account?.AQP_Conto_Contrattuale__c;
                        objTemp.isActive = contr.Account?.AQP_Stato_BollettaMail__c == this.labels.j_attivo;
                        objTemp.status = objTemp.isActive ? this.labels.j_attivo : this.labels.j_non_attivo;
                        objTemp.contractStatusCode = String(contr.AQP_Stato_Contratto__c || "");
                        objTemp.contractNumber = String(contr.AQP_Numero_Contratto__c || "");
                        objTemp.supplyAddress = contr.AQP_Asset__r?.vlocity_cmt__ServicePointId__r?.vlocity_cmt__PremisesId__r?.Name ? contr.AQP_Asset__r?.vlocity_cmt__ServicePointId__r?.vlocity_cmt__PremisesId__r?.Name : "";
                        // Data Richiesta: 20260421 - analisi-rework-segnalazioni-bsn.md - Item R32
                        objTemp.title = this.labels.j_numero_contratto_prefix + " " + (contr.AQP_Numero_Contratto__c ? contr.AQP_Numero_Contratto__c : "");
                        // Data Richiesta: 20260403 - 20260403_Revisione Testi MyAqp_03042026.md - Item 3
                        objTemp.shortDesc = this.labels.j_indirizzo_fornitura + " " + contr.AQP_Asset__r?.vlocity_cmt__ServicePointId__r?.vlocity_cmt__PremisesId__r?.Name;
                        objTemp.isOpen = false;
                        objTemp.css = "collapsible";
                        var detailListTemp = [];
                        detailListTemp.push({ key: this.labels.j_numero_contratto_label, value: contr.AQP_Numero_Contratto__c });
                        detailListTemp.push({ key: this.labels.j_codice_bp, value: contr.Account?.Parent?.AQP_Business_Partner__c });
                        detailListTemp.push({ key: this.labels.h_indirizzo_fornitura, value: contr.AQP_Asset__r?.vlocity_cmt__ServicePointId__r?.vlocity_cmt__PremisesId__r?.Name });
                        detailListTemp.push({ key: this.labels.j_stato_bolletta_mail, value: contr.Account?.AQP_Stato_BollettaMail__c == this.labels.j_attivo ? this.labels.j_attivo : this.labels.j_non_attivo });
                        if (!this.checkIsNullField(contr.Account?.AQP_Cellulare_BollettaMail__c) && !this.checkIsNullField(contr.Account?.AQP_Email_BollettaMail__c)) {
                            detailListTemp.push({
                                key: this.labels.j_canale_bolletta_mail,
                                value: contr.Account?.AQP_Cellulare_BollettaMail__c + " - " + contr.Account?.AQP_Email_BollettaMail__c
                            });
                        } else if (!this.checkIsNullField(contr.Account?.AQP_Cellulare_BollettaMail__c)) {
                            detailListTemp.push({
                                key: this.labels.j_canale_bolletta_mail,
                                value: contr.Account?.AQP_Cellulare_BollettaMail__c
                            });
                        } else {
                            detailListTemp.push({
                                key: this.labels.j_canale_bolletta_mail,
                                value: contr.Account?.AQP_Email_BollettaMail__c
                            });
                        }
                        // Data Richiesta: 20260403 - 20260403_Revisione Testi MyAqp_03042026.md - Item 3
                        if (contr.Account?.AQP_Stato_BollettaMail__c != "Attivo") {
                            objTemp.isError = true;
                        } else {
                            objTemp.isOk = true;
                        }
                        // Data Richiesta: 20260416 - Fix-BollWeb-Checkbox-Attivo
                        // La checkbox deve essere sempre selezionabile in BollWeb, indipendentemente dallo stato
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
                    this.noRecordMessage = this.labels.h_no_contract;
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
            this.noRecordMessage = this.labels.j_errore;
            throw error;
        }
    }

    async handleFooterSelect(event) {
        const selectedId = event?.detail?.id;
        if (this.checkIsNullField(selectedId)) {
            return;
        }

        // Robustezza: alcuni footer possono non valorizzare selectedType con "BP".
        const selectedBp = (this.bpList || []).find((acc) => acc.id === selectedId);
        if (!selectedBp) {
            return;
        }

        this.bpInput = selectedId;
        this.bpId = selectedId;
        this.accountObj = selectedBp;
        await this.getContractByBP(this.bpId);
    }

    changeBP(event) {
        this.showInfoContract = false;
        //RM FIX ATTIVA DISATTIVA
        this.enableDisattivazione = false;
        this.enableAttivazione = false;
        this.showFilteredNoResult = false;
        this.showContractList = true;
        this.recordList = this.bpList;
    }
    selectedRecord = [];
    handleRecordSelected(event) {
        this.selectedRecord = event.detail;
        console.log("selectedRecord: ", JSON.stringify(this.selectedRecord));
    }
    showModalDisattivazione = false;
    async disattivaCanaleBollettaMail(event) {
        if (this.selectedRecord.length <= 0) {
            this.showLwrToast(this.labels.toastTitleWarning, this.labels.j_selezionare_almeno_un_contratto_che_ha_attivo_il, "warning");
            return;
        }
        this.showModalDisattivazione = true;
    }

    chiudiModalDisattivazione(event) {
        this.showModalDisattivazione = false;
    }

    showModalAttivazione = false;
    showModalGhostWarning = false;
    ghostImpactedContracts = [];

    get ghostImpactedContractsText() {
        return (this.ghostImpactedContracts || []).join(", ");
    }

    async attivaCanaleBollettaMail(event) {
        if (this.selectedRecord.length <= 0) {
            this.showLwrToast(this.labels.toastTitleWarning, this.labels.j_selezionare_almeno_un_contratto_che_non_ha_attiv, "warning");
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
            this.showModalGhostWarning = false;
            this.ghostImpactedContracts = [];
            this.showModalAttivazione = true;
        });
    }
    // BSN: commentata gestione stato consenso1 su richiesta BSN (Revisione Testi 2). Non cancellare.
    // consenso1 = false;
    // handleConsenso1Change(event) {
    //     this.consenso1 = event.target.checked;
    // }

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
        this.showModalGhostWarning = false;
        this.ghostImpactedContracts = [];
        this.emailFirstSendOtpSection = false;
        this.phoneFirstSendOtpSection = false;
        this.enablePhone = false;
        this.enableEmail = false;
    }

    toggleSection(event) {
        event.stopPropagation();

        const key = event.currentTarget.dataset.section; // 'privacy' | 'manleva'
        const wrap = this.template.querySelector(`[data-wrap="${key}"]`);
        if (!wrap) return;

        this.open[key] = !this.open[key];

        wrap.classList.toggle("slds-is-open", this.open[key]);

        event.currentTarget.setAttribute("aria-expanded", this.open[key] ? "true" : "false");
    }

    @track open = { privacy: false };

    get privacyIcon() {
        return this.open.privacy ? "utility:close" : "utility:add";
    }
    showLwrToast() {
        showCentralizedToast(this, ...arguments);
        return;
    }

    async disattivaBolletta(event) {
        await this.withLoading(async () => {
            const result = await disattivazioneBollettaMail({
                numContratti: this.selectedRecord, // o .map(r => r.id)
                origin: getCaseOrigin()
            });
            this.handleBollettaMailResult(result, "D");

            this.selectedRecord = [];
            this.showInfoContract = false;
            await this.getContractByBP(this.bpId);
            this.chiudiModalDisattivazione();
        });
    }

    async attivaBolletta(event) {
        this.showPhoneOtpSection = false;
        this.showEmailOtpSection = false;
        if (this.selectedRecord.length <= 0) {
            this.showLwrToast(this.labels.toastTitleWarning, this.labels.j_selezionare_almeno_un_contratto_che_non_ha_attiv, "warning");
            return;
        }
        // BSN: commentato controllo informativa su richiesta BSN (Revisione Testi 2). Non cancellare.
        // if (!this.consenso1) {
        //     this.showLwrToast(this.labels.toastTitleWarning, this.labels.j_e_obbligatorio_prendere_visione_dell_informativa, "warning");
        //     return;
        // }

        if (!this.enablePhone && !this.enableEmail) {
            this.showLwrToast(this.labels.toastTitleWarning, this.labels.j_e_obbligatorio_selezionare_almeno_una_modalit_di, "warning");
            return;
        }
        if (!this.phoneValidated && this.enablePhone) {
            this.showLwrToast(this.labels.toastTitleWarning, this.labels.j_e_obbligatorio_procedere_con_la_validazione_del_, "warning");
            return;
        }

        if (!this.emailValidated && this.enableEmail) {
            this.showLwrToast(this.labels.toastTitleWarning, this.labels.j_e_obbligatorio_procedere_con_la_validazione_dell, "warning");
            return;
        }

        const canProceed = await this.checkGhostWarningRequired();
        if (!canProceed) {
            return;
        }

        await this.executeAttivaBolletta();
    }

    async checkGhostWarningRequired() {
        this.showModalGhostWarning = false;
        this.ghostImpactedContracts = [];
        if (!this.enableEmail || this.checkIsNullField(this.email)) {
            return true;
        }

        const impact = await this.withLoading(async () => {
            return await getAttivazioneGhostImpact({
                numContratti: this.selectedRecord,
                email: this.email
            });
        });
        if (!impact) {
            return false;
        }

        const impactedCount = Number(impact?.impactedCount || 0);
        const impactedContracts = Array.isArray(impact?.impactedContractNumbers) ? impact.impactedContractNumbers.filter((item) => !this.checkIsNullField(item)) : [];
        if (impactedCount > 0 || impactedContracts.length > 0) {
            this.ghostImpactedContracts = impactedContracts;
            this.showModalAttivazione = false;
            this.showModalGhostWarning = true;
            return false;
        }

        return true;
    }

    annullaGhostWarning() {
        this.showModalGhostWarning = false;
        this.showModalAttivazione = true;
    }

    async confermaGhostWarning() {
        this.showModalGhostWarning = false;
        await this.executeAttivaBolletta();
    }

    async executeAttivaBolletta() {
        await this.withLoading(async () => {
            const result = await attivazioneBollettaMail({
                numContratti: this.selectedRecord, // o this.selectedRecord.map(r => r.id)
                phone: this.enablePhone ? this.cellulare : null,
                email: this.enableEmail ? this.email : null,
                origin: getCaseOrigin()
            });

            this.handleBollettaMailResult(result, "A");

            this.selectedRecord = [];
            this.showInfoContract = false;
            await this.getContractByBP(this.bpId);
            this.chiudiModalAttivazione();
            // BSN: commentato reset consenso1 su richiesta BSN (Revisione Testi 2). Non cancellare.
            // this.consenso1 = false;
        });
    }

    changePhone(event) {
        this.cellulare = event.currentTarget.value;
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
        const normalizedCurrent = (this.cellulare || '').replace(/\s/g, '');
        const normalizedOriginal = (this.originalCellulare || '').replace(/\s/g, '');
        if (normalizedOriginal && normalizedCurrent === normalizedOriginal) {
            this.phoneValidated = true;
            this.phoneFirstSendOtpSection = false;
            this.phoneDisabled = true;
            return;
        }
        this.phoneDisabled = false;
        this.phoneFirstSendOtpSection = true;
        this.showPhoneOtpSection = false;
        //this.cellulare = null;
        this.isOTPPhoneBTNDisabled = false;
        this.phoneValidated = false;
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
                phoneInputCmp?.setCustomValidity(this.labels.j_inserire_il_numero_di_telefono);
                phoneInputCmp?.reportValidity();
                validationFlag = false;
            } else {
                const validPhone = phoneRegex.test(this.phoneValue);

                if (!validPhone) {
                    phoneInputCmp?.setCustomValidity(this.labels.j_inserire_un_numero_di_telefono_valido);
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
                emailInputCmp?.setCustomValidity(this.labels.j_inserire_l_indirizzo_email);
                emailInputCmp?.reportValidity();
                validationFlag = false;
            } else {
                const validEmail = emailRegex.test(this.emailValue);

                if (!validEmail) {
                    emailInputCmp?.setCustomValidity(this.labels.j_inserire_un_indirizzo_email_valido);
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
                    if (tipoInvio === "isSMS") {
                        //const otpMessage = "E' stato inviato un codice OTP per la verifica del numero";
                        const otpMessage = this.labels.otpSmsSent;
                        this.isOTPPhoneBTNDisabled = true;
                        this.phoneDisabled = true;
                        this.showLwrToast(this.labels.toastTitleSuccess, otpMessage, "success");
                    } else if (tipoInvio === "isEmail") {
                        const otpMessage = this.labels.otpEmailSent;
                        this.isOTPEmailBTNDisabled = true;
                        this.emailDisabled = true;
                        this.showLwrToast(this.labels.toastTitleSuccess, otpMessage, "success");
                    }
                } else {
                    const otpErrorMessage = this.labels.otpSendError;
                    this.showLwrToast(this.labels.toastTitleError, otpErrorMessage, "error");
                }
            });
        } catch (error) {
            console.log("handleClickOtp ERROR : ", JSON.stringify(error));
            this.showEmailOtpSection = false;
            this.showPhoneOtpSection = false;
            this.showLwrToast(this.labels.toastTitleError, this.labels.otpMaxAttempts, "error");
        }
    }

    async verifyPhoneOtp() {
        const otpInputCmp = this.template.querySelector("[data-id='otpInput']");
        if (otpInputCmp) {
            this.phoneOtp = otpInputCmp?.value;
        }

        if (!this.phoneOtp || this.phoneOtp.length < 5) {
            this.otpPhoneError = this.labels.otpEnterSms;
            return;
        }

        try {
            await this.withLoading(async () => {
                const result = await verifyOTP({
                    riferimento: this.cellulare,
                    otpInserito: this.phoneOtp
                });

                if (result === true) {
                    this.successPhoneMessage = this.labels.h_numero_di_tuo_telefono_validato;
                    this.showPhoneOtpSection = false;
                    this.phoneOtp = null;
                    this.phoneOtpSentMsg = null;
                    this.phoneValidated = true;

                    this.phoneFirstSendOtpSection = false;
                } else {
                    this.otpPhoneError = this.labels.otpInvalid;
                }
            });
        } catch (error) {
            this.otpPhoneError = this.labels.otpVerifyError;
        }
    }

    async verifyEmailOtp() {
        const otpEmailInputCmp = this.template.querySelector("[data-id='otpEmailInput']");
        if (otpEmailInputCmp) {
            this.emailOtp = otpEmailInputCmp?.value;
        }

        if (!this.emailOtp || this.emailOtp.length < 5) {
            this.otpEmailError = this.labels.otpEnterEmail;
            return;
        }

        try {
            await this.withLoading(async () => {
                const result = await verifyOTP({
                    riferimento: this.email,
                    otpInserito: this.emailOtp
                });

                if (result === true) {
                    this.successEmailMessage = this.labels.j_email_verificata_con_successo;
                    this.showEmailOtpSection = false;
                    this.emailOtp = null;
                    this.emailOtpSentMsg = null;
                    this.emailValidated = true;
                    this.emailFirstSendOtpSection = false;
                } else {
                    this.otpEmailError = this.labels.otpInvalid;
                }
            });
        } catch (error) {
            this.otpEmailError = this.labels.otpVerifyError;
        }
    }

    sendPhoneOtp() {
        const phoneInputCmp = this.template.querySelector("[data-id='phoneInput']");
        const phoneRegex = /^(\+39)?\s*\d{3}\s*\d{6,7}$/;

        if (phoneInputCmp && !phoneRegex.test(phoneInputCmp?.value)) {
            phoneInputCmp?.setCustomValidity(this.labels.j_inserire_un_numero_di_telefono_valido);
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
            emailInputCmp?.setCustomValidity(this.labels.j_inserire_un_indirizzo_email_valido);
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
            this.showLwrToast(this.labels.toastTitleError, (error && (error.body?.message || error.message)) || this.labels.j_si_verificato_un_errore, "error");
            // consumiamo l'errore per evitare unhandledrejection
            return undefined;
        } finally {
            this.isLoading = false;
        }
    }

    handleBollettaMailResult(result, operazioneLabel) {
        const messageWrapper = result?.MESSAGE || result?.message;
        const messageCode = messageWrapper?.E_MSG ? String(messageWrapper.E_MSG).toUpperCase() : "";

        if (!messageCode) {
            this.showLwrToast(this.labels.toastTitleError, this.labels.invalidServiceResponse, "error");
            return;
        }

        const isActivation = operazioneLabel === "A";
        const isOk = messageCode === "OK";
        const contractById = new Map(this.contractList.map((c) => [c.id, c]));
        const selectedIds = Array.isArray(this.selectedRecord) ? this.selectedRecord.map((item) => item?.id || item) : [];
        const messages = new Set();

        selectedIds.forEach((id) => {
            const contract = contractById.get(id);
            const wasActive = contract?.isActive === true;
            messages.add(this.getBollettaMailMessage(isActivation, isOk, wasActive));
        });

        if (messages.size === 0) {
            messages.add(this.getBollettaMailMessage(isActivation, isOk, false));
        }

        const msgOutput = Array.from(messages).join(" | ");
        const toastVariant = isOk ? "success" : "error";
        const toastTitle = isOk ? this.labels.toastTitleSuccess : this.labels.toastTitleError;
        this.showLwrToast(toastTitle, msgOutput, toastVariant);
    }

    getBollettaMailMessage(isActivation, isOk, wasActive) {
        if (isActivation) {
            if (wasActive) {
                return isOk ? this.labels.resultActivationOk : this.labels.resultActivationAlreadyActive;
            }
            return isOk ? this.labels.resultActivationOk : this.labels.resultActivationKo;
        }
        if (!wasActive) {
            return isOk ? this.labels.resultDeactivationOk : this.labels.resultDeactivationAlreadyInactive;
        }
        return isOk ? this.labels.resultDeactivationOk : this.labels.resultDeactivationKo;
    }
}