import { LightningElement, api } from "lwc";
import getContractList from "@salesforce/apex/AQP_PC_RecordDetailController.getContractDetailInfo";
import getCaseList from "@salesforce/apex/AQP_PC_RecordDetailController.getCaseDetailInfo";
import sendSollecitoApex from "@salesforce/apex/AQP_PC_RecordDetailController.sendEmailSollecito";
import checkSollecitoCaseApex from "@salesforce/apex/AQP_PC_RecordDetailController.checkSollecitoCase";
import getMaxNumeroSollecitiApex from "@salesforce/apex/AQP_PC_RecordDetailController.getMaxNumeroSolleciti";
import getUlterioriDettagli from "@salesforce/apex/AQP_PC_RecordDetailController.createUlterioriDettagliLayout";
import createLayoutByTax from "@salesforce/apex/AQP_PC_RecordDetailController.createLayoutByTaxonomy";
import deleteDraft from "@salesforce/apex/AQP_PC_ProcessiController.deleteDraft";
import LABEL_TOAST_TITLE_ERROR from "@salesforce/label/c.AQP_PC_Toast_Title_Error";
import LABEL_SPINNER_TITLE from "@salesforce/label/c.AQP_PC_Spinner_Title";
import LABEL_SPINNER_MESSAGE from "@salesforce/label/c.AQP_PC_Spinner_Message";
import Toast from "lightning/toast";
import { NavigationMixin } from "lightning/navigation";
//START 20/11/2025 AM - U67
import LABEL_DRAFT_TITLE from "@salesforce/label/c.AQP_PC_Bozza_Title";
import LABEL_DRAFT_MESSAGE from "@salesforce/label/c.AQP_PC_Bozza_Message";
import LABEL_DRAFT_BUTTON from "@salesforce/label/c.AQP_PC_Bozza_Button";
//END 20/11/2025 AM - U67
import LABEL_DRAFT_EDIT_BUTTON from "@salesforce/label/c.AQP_PC_Bozza_Edit_Button";
//START 26/11/2025 AM - U52
import getSerialNumberByServiceId from "@salesforce/apex/AQP_PC_RecordDetailController.getSerialNumberByServiceId";
import LABEL_PAGO_PA from "@salesforce/label/c.AQP_PC_PagoPA";
// Data Richiesta: 20260410 - 20260410_Revisione Testi MyAQP_10042026.md - Item 11
import LABEL_ADDEBITO_CC from "@salesforce/label/c.AQP_PC_Addebito_CC";
//END 26/11/2025 AM - U52

/* NEW label */
import LABEL_CONTRACT_NUMBER_PREFIX from "@salesforce/label/c.AQP_PC_RecordDetail_ContractNumber_Prefix";
import LABEL_CASE_NUMBER_PREFIX from "@salesforce/label/c.AQP_PC_RecordDetail_CaseNumber_Prefix";

import LABEL_SECTION_PERSONAL_DATA from "@salesforce/label/c.AQP_PC_RecordDetail_Section_PersonalData";
import LABEL_SECTION_CONTRACT_DATA from "@salesforce/label/c.AQP_PC_RecordDetail_Section_ContractData";
import LABEL_SECTION_BILLING from "@salesforce/label/c.AQP_PC_RecordDetail_Section_Billing";
import LABEL_SECTION_OTHER from "@salesforce/label/c.AQP_PC_RecordDetail_Section_Other";
import LABEL_SECTION_CASE_GENERAL from "@salesforce/label/c.AQP_PC_RecordDetail_Section_CaseGeneral";
import LABEL_SECTION_CUSTOMER from "@salesforce/label/c.AQP_PC_RecordDetail_Section_Customer";
import LABEL_SECTION_OPERATIONS from "@salesforce/label/c.AQP_PC_RecordDetail_Section_Operations";
import LABEL_SECTION_SOLLECITO from "@salesforce/label/c.AQP_PC_RecordDetail_Section_Sollecito";

import LABEL_BP_CODE from "@salesforce/label/c.AQP_PC_RecordDetail_Label_BpCode";
import LABEL_NAME from "@salesforce/label/c.AQP_PC_RecordDetail_Label_Name";
import LABEL_SURNAME from "@salesforce/label/c.AQP_PC_RecordDetail_Label_Surname";
import LABEL_TAX_CODE from "@salesforce/label/c.AQP_PC_RecordDetail_Label_TaxCode";
import LABEL_BUSINESS_NAME from "@salesforce/label/c.AQP_PC_RecordDetail_Label_BusinessName";
import LABEL_VAT_NUMBER from "@salesforce/label/c.AQP_PC_RecordDetail_Label_VatNumber";
import LABEL_CONTRACT_CODE from "@salesforce/label/c.AQP_PC_RecordDetail_Label_ContractCode";
import LABEL_SUPPLY_ADDRESS from "@salesforce/label/c.AQP_PC_RecordDetail_Label_SupplyAddress";
import LABEL_STATUS from "@salesforce/label/c.AQP_PC_RecordDetail_Label_Status";
import LABEL_METER_SERIAL from "@salesforce/label/c.AQP_PC_RecordDetail_Label_MeterSerial";
import LABEL_PAYMENT_METHOD from "@salesforce/label/c.AQP_PC_RecordDetail_Label_PaymentMethod";
import LABEL_BILLING_ADDRESS from "@salesforce/label/c.AQP_PC_RecordDetail_Label_BillingAddress";
import LABEL_DIRECT_DEBIT from "@salesforce/label/c.AQP_PC_RecordDetail_Label_Domiciliato";
import LABEL_UNASSOCIATE_BP from "@salesforce/label/c.AQP_PC_RecordDetail_Button_UnassociateBP";
import LABEL_INDUSTRY_ATECO from "@salesforce/label/c.AQP_PC_RecordDetail_Label_IndustryATECO";

import LABEL_CASE_NUMBER from "@salesforce/label/c.AQP_PC_RecordDetail_Label_CaseNumber";
import LABEL_SUBJECT from "@salesforce/label/c.AQP_PC_RecordDetail_Label_Subject";
import LABEL_TAXONOMY from "@salesforce/label/c.AQP_PC_RecordDetail_Label_Taxonomy";
import LABEL_OUTCOME from "@salesforce/label/c.AQP_PC_RecordDetail_Label_Outcome";
import LABEL_CLIENT_NAME from "@salesforce/label/c.AQP_PC_RecordDetail_Label_ClientName";
import LABEL_PHONE from "@salesforce/label/c.AQP_PC_RecordDetail_Label_Phone";
import LABEL_EMAIL from "@salesforce/label/c.AQP_PC_RecordDetail_Label_Email";
import LABEL_ORIGIN from "@salesforce/label/c.AQP_PC_RecordDetail_Label_Origin";
import LABEL_REQUEST_DATE from "@salesforce/label/c.AQP_PC_RecordDetail_Label_RequestDate";
import LABEL_PROGRESS from "@salesforce/label/c.AQP_PC_RecordDetail_Label_Progress";
import LABEL_SEND_SOLLECITO from "@salesforce/label/c.AQP_PC_RecordDetail_Button_SendSollecito";
import LABEL_SEND_SOLLECITO_SUCCESS_TITLE from "@salesforce/label/c.AQP_PC_RecordDetail_Sollecito_Success_Title";
import LABEL_SEND_SOLLECITO_SUCCESS_MSG from "@salesforce/label/c.AQP_PC_RecordDetail_Sollecito_Success_Msg";
import LABEL_SEND_SOLLECITO_ERROR_TITLE from "@salesforce/label/c.AQP_PC_RecordDetail_Sollecito_Error_Title";
import LABEL_SEND_SOLLECITO_ERROR_MSG from "@salesforce/label/c.AQP_PC_RecordDetail_Sollecito_Error_Msg";
import LABEL_DELETE_DRAFT_SUCCESS_TITLE from "@salesforce/label/c.AQP_PC_RecordDetail_DeleteDraft_Success_Title";
import LABEL_DELETE_DRAFT_SUCCESS_MSG from "@salesforce/label/c.AQP_PC_RecordDetail_DeleteDraft_Success_Msg";
import LABEL_DELETE_DRAFT_ERROR from "@salesforce/label/c.AQP_PC_RecordDetail_DeleteDraft_Error";
import LABEL_IN_PROGRESS from "@salesforce/label/c.AQP_PC_RecordDetail_Status_InProgress";
import LABEL_CLOSED from "@salesforce/label/c.AQP_PC_RecordDetail_Status_Closed";
import LABEL_DRAFT from "@salesforce/label/c.AQP_PC_RecordDetail_Status_Draft";
import LABEL_CLOSED_DATE from "@salesforce/label/c.AQP_PC_Data_Chiusura";

import LABEL_NA from "@salesforce/label/c.AQP_PC_RecordDetail_NA";

import LABEL_NUMBER_REMINDER from "@salesforce/label/c.AQP_PC_RecordDetail_Sollecito_Count";
import LABEL_LAST_DATE_REMINDER from "@salesforce/label/c.AQP_PC_RecordDetail_Sollecito_LastDate";
import LABEL_DISASSOCIA_BP from "@salesforce/label/c.AQP_PC_RecordDetail_Button_UnassociateBP";
import LABEL_SI from "@salesforce/label/c.AQP_PC_Option_Si";
import LABEL_NO from "@salesforce/label/c.AQP_PC_Option_No";
import LABEL_ACTIVE_CONTRACT from "@salesforce/label/c.AQP_PC_ContractStatusActive";
import LABEL_TERMINATED_CONTRACT from "@salesforce/label/c.AQP_PC_ContractStatusTerminated";

//START 03/12/2025 AM - U129
import LABEL_CONTRACT_NUMBER from "@salesforce/label/c.AQP_PC_BollWeb_Field_Numero_Contratto";
//END 03/12/2025 AM - U129
export default class AQP_PC_RecordDetailCardLwc extends NavigationMixin(LightningElement) {
    @api recordId;
    @api recordTitle;
    @api recordinfo = [];
    @api showFooter;
    @api footerLabel;
    isDraft = false;
    draftRouteName = null;
    showError = false;
    isLoading = false;
    enabledSollecito = false;
    maxNumeroSolleciti = 0;
    isContractDetailPage = false;

    labels = {
        toastTitleError: LABEL_TOAST_TITLE_ERROR,
        spinnerTitle: LABEL_SPINNER_TITLE,
        spinnerMessage: LABEL_SPINNER_MESSAGE,
        //START 20/11/2025 AM - U67
        draftTitle: LABEL_DRAFT_TITLE,
        draftMessage: LABEL_DRAFT_MESSAGE,
        draftButton: LABEL_DRAFT_BUTTON,
        draftEditButton: LABEL_DRAFT_EDIT_BUTTON,
        //END 20/11/2025 AM - U67
        inProgress: LABEL_IN_PROGRESS,
        closed: LABEL_CLOSED,
        draftStatus: LABEL_DRAFT
    };

    async connectedCallback() {
        this.isContractDetailPage = /\/contract\/800[A-Za-z0-9]+/.test(window.location.pathname);
        if (this.recordId) {
            if (this.recordId.startsWith("800")) {
                this.getContractLayout();
            } else if (this.recordId.startsWith("500")) {
                this.getCaseLayout();
            }
        }
    }

    //********************************CONTRATTI ***************************** */
    async getContractLayout() {
        this.isLoading = true;
        try {
            const contract = await getContractList({
                recordId: this.recordId
            });

            console.log("contract: ", JSON.stringify(contract));
            this.recordTitle = LABEL_CONTRACT_NUMBER_PREFIX + " " + (contract?.AQP_Numero_Contratto__c || "");

            let isPersonaFisica = contract?.Account?.Parent?.RecordType?.DeveloperName === "AQP_Privato";

            let sectionAnagraficaFields = [];
            if (isPersonaFisica) {
                sectionAnagraficaFields = [
                    {
                        label: LABEL_BP_CODE,
                        value: this.checkIsNullField(contract?.Account?.Parent?.AQP_Business_Partner__c) ? LABEL_NA : contract?.Account?.Parent?.AQP_Business_Partner__c
                    },
                    {
                        label: LABEL_NAME,
                        value: this.checkIsNullField(contract?.Account?.Parent?.AQP_Nome__c) ? LABEL_NA : contract?.Account?.Parent?.AQP_Nome__c
                    },
                    {
                        label: LABEL_SURNAME,
                        value: this.checkIsNullField(contract?.Account?.Parent?.AQP_Cognome__c) ? LABEL_NA : contract?.Account?.Parent?.AQP_Cognome__c
                    },
                    {
                        label: LABEL_TAX_CODE,
                        value: this.checkIsNullField(contract?.Account?.Parent?.AQP_Codice_Fiscale__c) ? LABEL_NA : contract?.Account?.Parent?.AQP_Codice_Fiscale__c
                    }
                ];
            } else {
                sectionAnagraficaFields = [
                    {
                        label: LABEL_BP_CODE,
                        value: this.checkIsNullField(contract?.Account?.Parent?.AQP_Business_Partner__c) ? LABEL_NA : contract?.Account?.Parent?.AQP_Business_Partner__c
                    },
                    {
                        label: LABEL_BUSINESS_NAME,
                        value: this.checkIsNullField(contract?.Account?.Parent?.AQP_Ragione_Sociale__c) ? LABEL_NA : contract?.Account?.Parent?.AQP_Ragione_Sociale__c
                    },
                    {
                        label: LABEL_TAX_CODE,
                        value: this.checkIsNullField(contract?.Account?.Parent?.AQP_Codice_Fiscale__c) ? LABEL_NA : contract?.Account?.Parent?.AQP_Codice_Fiscale__c
                    },
                    {
                        label: LABEL_VAT_NUMBER,
                        value: this.checkIsNullField(contract?.Account?.Parent?.AQP_Partita_IVA__c) ? LABEL_NA : contract?.Account?.Parent?.AQP_Partita_IVA__c
                    }
                ];
            }

            let datiAnagraficiSection = {
                sectionName: { label: LABEL_SECTION_PERSONAL_DATA },
                sectionFields: sectionAnagraficaFields
            };

            //START 26/11/2025 AM - U51
            let contractStatus = this.setStatusLabel(contract.AQP_Stato_Contratto__c);
            //END 26/11/2025 AM - U51

            //START 26/11/2025 AM - U52
            let meterSerialNumber = LABEL_NA;
            if (contract.AQP_Asset__c) {
                meterSerialNumber = await this.setMeterSerialNumber(contract.AQP_Asset__r.vlocity_cmt__ServicePointId__c);
            }
            // Data Richiesta: 20260409 - 20260409_Dettaglio_ISSUE_09042026.md - Item 56
            // Data Richiesta: 20260410 - 20260410_Revisione Testi MyAQP_10042026.md - Item 11
            let payamentMethod = LABEL_PAGO_PA;
            if (contract.AccountId && contract.AccountId !== "" && contract.Account?.AQP_IBAN_Entrata__c && contract.Account?.AQP_IBAN_Entrata__c !== "") {
                payamentMethod = LABEL_ADDEBITO_CC;
            }
            //END 26/11/2025 AM - U52

            this.recordinfo = [
                datiAnagraficiSection,
                {
                    sectionName: { label: LABEL_SECTION_CONTRACT_DATA },
                    sectionFields: [
                        {
                            label: LABEL_CONTRACT_CODE,
                            value: contract?.AQP_Numero_Contratto__c
                        },
                        {
                            label: LABEL_SUPPLY_ADDRESS,
                            value: contract?.AQP_Asset__r?.vlocity_cmt__ServicePointId__r?.vlocity_cmt__PremisesId__r?.Name
                        },
                        {
                            label: LABEL_STATUS,
                            //START 26/11/2025 AM - U51
                            /*value: this.checkIsNullField(contract.Status) ? LABEL_NA : contract.Status*/
                            value: this.checkIsNullField(contractStatus) ? LABEL_NA : contractStatus
                            //END 26/11/2025 AM - U51
                        },
                        {
                            label: LABEL_METER_SERIAL,
                            //START 26/11/2025 AM - U52
                            /*value: this.checkIsNullField(contract.AQP_Numero_Contatore__c) ? LABEL_NA : contract.AQP_Numero_Contatore__c*/
                            value: meterSerialNumber
                            //END 26/11/2025 AM - U52
                        }
                    ]
                },
                {
                    sectionName: {
                        label: LABEL_SECTION_BILLING
                    },
                    sectionFields: [
                        {
                            label: LABEL_PAYMENT_METHOD,
                            //START 27/11/2025 AM - U52
                            /*value: this.checkIsNullField(contract?.Account?.Parent?.AQP_Metodo_Pagamento__c) ? LABEL_NA : contract?.Account?.Parent?.AQP_Metodo_Pagamento__c*/
                            value: payamentMethod
                            //END 27/11/2025 AM - U52
                        },
                        {
                            label: LABEL_BILLING_ADDRESS,
                            value: contract?.AQP_CustomerAccount__r?.vlocity_cmt__PremisesId__r?.Name
                        },
                        {
                            label: LABEL_DIRECT_DEBIT,
                            value: this.checkIsNullField(contract?.Account?.AQP_IBAN_Entrata__c) ? LABEL_NO : LABEL_SI
                        }
                    ]
                },
                {
                    sectionName: { label: LABEL_SECTION_OTHER },
                    sectionFields: [
                        ...(!this.isContractDetailPage ? [{
                            label: "",
                            value: LABEL_DISASSOCIA_BP,
                            isButton: true,
                            isDisassocia: true
                        }] : []),
                        {
                            label: LABEL_INDUSTRY_ATECO,
                            value: this.checkIsNullField(contract.AQP_Settore_Industriale__c) ? LABEL_NA : contract.AQP_Settore_Industriale__c
                        }
                    ]
                }
            ];
            this.isLoading = false;
        } catch (error) {
            this.showError = true;
            this.isLoading = false;
        }
    }

    //START 26/11/2025 AM - U51
    setStatusLabel(status) {
        if (status && status !== "") {
            return status === "05" ? LABEL_TERMINATED_CONTRACT : LABEL_ACTIVE_CONTRACT;
        }
        return LABEL_NA;
    }
    //END 26/11/2025 AM - U51

    //START 26/11/2025 AM - U52
    async setMeterSerialNumber(servicePointId) {
        if (!servicePointId) {
            return LABEL_NA;
        }

        try {
            const res = await getSerialNumberByServiceId({ serviceId: servicePointId });
            return res;
        } catch (err) {
            console.log("##Errore getSerialNumberByServiceId => ", err);
            return LABEL_NA;
        }
    }
    //END 26/11/2025 AM - U52

    async getCaseLayout() {
        try {
            await this.loadMaxNumeroSolleciti();
            const caseInfo = await this.getCaseInfo(this.recordId);
            console.log("caseInfo", JSON.stringify(caseInfo));
            let percentualeAvanzamento = "0%";
            let statoCase = "In corso";
            if (caseInfo.Status == "Chiuso") {
                percentualeAvanzamento = "100";
                statoCase = "Chiuso";
            } else {
                let steps = Number(caseInfo?.Steps__c) || 0;
                let step = Number(caseInfo?.AQP_Step__c) || 0;

                if (steps > 0 && step > 0) {
                    percentualeAvanzamento = Math.round(((step - 1) / steps) * 100);
                } else {
                    percentualeAvanzamento = 0;
                }
            }

            if (caseInfo.RecordType.DeveloperName === "AQP_PC_Bozza") {
                this.isDraft = true;
                statoCase = "In bozza";
                this.draftRouteName = this.getTaxonomyRoute(caseInfo?.AQP_Tassonomia__r?.Name);
            }

            //START 03/12/2025 AM - U129
            let contractNumber = this.checkIsNullField(caseInfo.AQP_Contract__c) ? LABEL_NA : caseInfo.AQP_Contract__r.AQP_Numero_Contratto__c;
            //END 03/12/2025 AM - U129
            const caseGeneralFields = [
                {
                    label: LABEL_CASE_NUMBER,
                    value: caseInfo.CaseNumber
                },
                {
                    label: LABEL_TAXONOMY,
                    // Data Richiesta: 20260401 - 20260401_Dettaglio_ISSUE_01042026.md - Item 15
                    value: caseInfo?.AQP_Tassonomia__r?.Name || caseInfo?.AQP_Testo_Tassonomia__c || caseInfo?.Tassonomia__c || LABEL_NA
                },
                {
                    label: LABEL_STATUS,
                    value: statoCase
                },
                {
                    label: LABEL_OUTCOME,
                    value: caseInfo.Esito__c
                }
            ];

            if (this.shouldShowCaseSubject(caseInfo.Origin)) {
                caseGeneralFields.push({
                    label: LABEL_SUBJECT,
                    value: caseInfo.Description,
                    isDescription: true
                });
            }

            this.recordTitle = LABEL_CASE_NUMBER_PREFIX + " " + (caseInfo.CaseNumber || "");

            //setCaseSpecialLayout(caseInfo);

            this.recordinfo = [
                {
                    sectionName: {
                        label: LABEL_SECTION_CASE_GENERAL
                    },
                    sectionFields: caseGeneralFields
                },
                {
                    sectionName: { label: LABEL_SECTION_CUSTOMER },
                    sectionFields: [
                        {
                            label: LABEL_CLIENT_NAME,
                            value: caseInfo.Account?.Name
                        },
                        {
                            label: LABEL_BP_CODE,
                            value: caseInfo.Account?.AQP_Business_Partner__c
                        },
                        {
                            label: LABEL_TAX_CODE,
                            value: caseInfo.Account?.AQP_Codice_Fiscale__c
                        },
                        {
                            label: LABEL_PHONE,
                            value: caseInfo.ContactPhone
                        },
                        {
                            label: LABEL_EMAIL,
                            value: caseInfo.ContactEmail
                        },
                        //START 03/12/2025 AM - U129
                        {
                            label: LABEL_CONTRACT_NUMBER,
                            value: contractNumber
                        }
                        //END 03/12/2025 AM - U129
                    ]
                },
                {
                    sectionName: { label: LABEL_SECTION_OPERATIONS },
                    sectionFields: [
                        {
                            label: LABEL_ORIGIN,
                            value: caseInfo.Origin
                        },
                        {
                            label: LABEL_REQUEST_DATE,
                            value: this.formatDate(caseInfo.AQP_Data_richiesta__c)
                        },

                        {
                            label: LABEL_CLOSED_DATE,
                            value: this.checkIsNullField(caseInfo?.ClosedDate) ? " " : this.formatDate(caseInfo?.ClosedDate)
                        },
                        {
                            label: LABEL_PROGRESS,
                            value: percentualeAvanzamento + "%"
                        }
                    ]
                }
            ];

            if (!this.isDraft) {
                const sollecitoReturn = await this.checkSollecito();
                if (sollecitoReturn) {
                    const sollecitoSection = {
                        sectionName: {
                            label: LABEL_SECTION_SOLLECITO
                        },
                        sectionFields: [
                            {
                                label: "",
                                value: LABEL_SEND_SOLLECITO,
                                isButton: true,
                                isSollecito: true,
                                sollecitoDisabled: false
                            },
                            {
                                label: LABEL_NUMBER_REMINDER,
                                value: this.formatSollecitiCounter(caseInfo.AQP_Numero_Solleciti__c)
                            },
                            {
                                label: LABEL_LAST_DATE_REMINDER,
                                value: this.checkIsNullField(caseInfo.AQP_Data_Ultimo_Sollecito__c) ? null : this.formatDate(caseInfo.AQP_Data_Ultimo_Sollecito__c)
                            }
                        ]
                    };
                    this.recordinfo = [...this.recordinfo, sollecitoSection];
                } else {
                    const sollecitoDisabledSection = {
                        sectionName: {
                            label: LABEL_SECTION_SOLLECITO
                        },
                        sectionFields: [
                            {
                                label: "",
                                value: LABEL_SEND_SOLLECITO,
                                isButton: true,
                                isSollecito: true,
                                sollecitoDisabled: true
                            },
                            {
                                label: LABEL_NUMBER_REMINDER,
                                value: this.formatSollecitiCounter(caseInfo.AQP_Numero_Solleciti__c)
                            },
                            {
                                label: LABEL_LAST_DATE_REMINDER,
                                value: this.checkIsNullField(caseInfo.AQP_Data_Ultimo_Sollecito__c) ? null : this.formatDate(caseInfo.AQP_Data_Ultimo_Sollecito__c)
                            }
                        ]
                    };
                    this.recordinfo = [...this.recordinfo, sollecitoDisabledSection];
                }
            }

            this.setCaseSpecialLayout(caseInfo);
        } catch (error) {
            this.showError = true;
        }
    }

    async getCaseInfo(caseId) {
        const caseDetail = await getCaseList({ recordId: caseId });
        return caseDetail;
    }

    async loadMaxNumeroSolleciti() {
        try {
            const maxSolleciti = await getMaxNumeroSollecitiApex();
            this.maxNumeroSolleciti = Number(maxSolleciti) || 0;
        } catch (error) {
            this.maxNumeroSolleciti = 0;
        }
    }

    formatSollecitiCounter(numeroSolleciti) {
        const current = Number(numeroSolleciti) || 0;
        const max = Number(this.maxNumeroSolleciti) || 0;
        return `${current}/${max}`;
    }

    checkIsNullField(fieldValue) {
        if (fieldValue === null || fieldValue === undefined || fieldValue === "") {
            return true;
        } else {
            return false;
        }
    }

    formatDate(dateToFormat) {
        const date = new Date(dateToFormat);
        return date.toLocaleString("it-IT", {
            day: "2-digit",
            month: "2-digit",
            year: "numeric",
            hour: "2-digit",
            minute: "2-digit"
        });
    }

    formatDateOnly(dateToFormat) {
        const date = new Date(dateToFormat);
        return date.toLocaleDateString("it-IT", {
            day: "2-digit",
            month: "2-digit",
            year: "numeric"
        });
    }

    shouldShowCaseSubject(origin) {
        const normalizedOrigin = (origin || "").trim().toUpperCase();
        return normalizedOrigin === "WEB" || normalizedOrigin === "APP";
    }

    async sendSollecito() {
        await this.withLoading(async () => {
            try {
                const returnSollecito = await sendSollecitoApex({
                    caseId: this.recordId
                });

                if (returnSollecito) {
                    let successMessage = LABEL_SEND_SOLLECITO_SUCCESS_MSG;
                    try {
                        await this.loadMaxNumeroSolleciti();
                        const updatedCaseInfo = await this.getCaseInfo(this.recordId);
                        successMessage = `${LABEL_SEND_SOLLECITO_SUCCESS_MSG} (${this.formatSollecitiCounter(updatedCaseInfo?.AQP_Numero_Solleciti__c)})`;
                    } catch (error) {
                        console.log("Errore recupero conteggio solleciti post invio", error);
                    }

                    Toast.show({
                        label: LABEL_SEND_SOLLECITO_SUCCESS_TITLE,
                        message: successMessage,
                        mode: "dismissible",
                        variant: "success"
                    });

                    await this.getCaseLayout();
                } else {
                    Toast.show({
                        label: LABEL_SEND_SOLLECITO_ERROR_TITLE,
                        message: LABEL_SEND_SOLLECITO_ERROR_MSG,
                        mode: "dismissible",
                        variant: "error"
                    });
                }
            } catch (error) {
                Toast.show({
                    label: LABEL_SEND_SOLLECITO_ERROR_TITLE,
                    message: LABEL_SEND_SOLLECITO_ERROR_MSG,
                    mode: "dismissible",
                    variant: "error"
                });
            }
        });
    }

    async deleteDraft() {
        this.isLoading = true;
        const deleteReturn = await deleteDraft({ caseId: this.recordId });
        if (deleteReturn) {
            Toast.show({
                label: LABEL_DELETE_DRAFT_SUCCESS_TITLE,
                message: LABEL_DELETE_DRAFT_SUCCESS_MSG,
                mode: "dismissible",
                variant: "success"
            });
            this.goToHome();
        } else {
            this.showError = true;
            this.isLoading = false;
            this.error = LABEL_DELETE_DRAFT_ERROR;
        }
        this.isLoading = false;
    }

    goToHome() {
        this[NavigationMixin.Navigate]({
            type: "standard__webPage",
            attributes: { url: "/" }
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

    async checkSollecito() {
        return await this.withLoading(async () => {
            try {
                const sollecitoReturn = await checkSollecitoCaseApex({
                    recordId: this.recordId
                });

                return sollecitoReturn;
            } catch (error) {
                return false;
            }
        });
    }

    redirectDisassocia() {
        this[NavigationMixin.Navigate]({
            type: "comm__namedPage",
            attributes: { name: "APQ_Disassocia_BP__c" }
        });
    }

    get showEditDraftButton() {
        return this.isDraft && this.draftRouteName != null;
    }

    getTaxonomyRoute(taxonomy) {
        const TAXONOMY_TO_ROUTE = {
            "Contrattualistica - Nuova Somministrazione - Nuovo Allaccio": "AQP_Nuovo_Allaccio__c",
            "Contrattualistica - Nuova Somministrazione - Nuovo Contratto": "AQP_Nuovo_Contratto__c",
            "Contrattualistica - Innovazione - Senza preventivo": "AQP_Innovazione__c",
            "Contrattualistica - Innovazione - Con preventivo": "AQP_Innovazione__c",
            "Contrattualistica - Recesso - Servizio": "AQP_Recesso__c",
            "Contrattualistica - Voltura - Servizio": "AQP_Voltura__c",
            "Fatturazione - Fattura- Rateizzazione": "AQP_Rateizzazione__c",
            "Fatturazione - Rimborso Commerciale - Emissione Rimborso": "AQP_Richiesta_Accredito_Rimborso__c",
            "Fatturazione - PdR - Stampa PdR": "AQP_Stampa_Piano_Di_Rateizzo__c",
            "Informazione - Fattura - Situazione Pagamenti": "AQP_Quietanza_Di_Pagamento__c",
            "Variazione – Dati Fiscali – CF/P.IVA": "AQP_Variazione_Dati_Anagrafici__c",
            "Variazione – Recapito – Recapito": "AQP_Variazione_Recapito_Bolletta__c",
            "Verifica - Contatore - Montato": "AQP_Verifica_Contatore__c",
            "Verifica - Livello - Pressione": "AQP_Verifica_Pressione__c",
            "Domiciliazione - Servizi - Autorizzazione": "AQP_Domiciliazione__c",
            "Domiciliazione - Servizi - Revoca": "AQP_Domiciliazione__c",
            "Variazione - Componenti Nucleo Familiare - Numero": "AQP_Variazione_Tipologia_Uso_Domestico__c"
        };
        return TAXONOMY_TO_ROUTE[taxonomy] || null;
    }

    editDraft() {
        if (this.draftRouteName) {
            this[NavigationMixin.Navigate]({
                type: "comm__namedPage",
                attributes: { name: this.draftRouteName }
            });
        }
    }

    async setCaseSpecialLayout(caseInfo) {
        switch (caseInfo.AQP_Tassonomia__r.Name) {
            case "Contrattualistica - Nuova Somministrazione - Nuovo Allaccio":
                this.setLayoutContrattualistica(caseInfo);
                break;
            case "Contrattualistica - Nuova Somministrazione - Nuovo Contratto":
                this.setLayoutContrattualistica(caseInfo);
                break;
            case "Contrattualistica - Innovazione - Con preventivo":
                this.setLayoutContrattualistica(caseInfo);
                break;
            case "Contrattualistica - Voltura - Servizio":
                this.setLayoutContrattualistica(caseInfo);
                break;
            case "Variazione - Componenti Nucleo Familiare - Numero":
                this.setDynamicLayout(caseInfo);
                break;
            case "Fatturazione - Fattura- Rateizzazione":
                this.setDynamicLayout(caseInfo);
                break;

            default:
                break;
        }
    }

    async setLayoutContrattualistica(caseInfo) {
        const ultSection = await this.setUlterioriDettagliLayout(caseInfo);
        const dynFormSection = await this.createDynamicLayout(caseInfo);
        try {
            this.recordinfo = [...this.recordinfo, ...dynFormSection, ...ultSection];
            console.log("NUOVO SECTION INFO: ", JSON.stringify(this.recordinfo));
        } catch (error) {
            console.log("Errore ultSection: ", error);
        }
    }

    async setDynamicLayout(caseInfo) {
        const dynFormSection = await this.createDynamicLayout(caseInfo);
        try {
            this.recordinfo = [...this.recordinfo, ...dynFormSection];
        } catch (error) {
            console.log("Errore ultSection: ", error);
        }
    }

    async setUlterioriDettagliLayout(caseInfo) {
        try {
            const ultDettagliResponse = await getUlterioriDettagli({
                caseId: caseInfo.Id
            });

            const ultDettagliSections = ultDettagliResponse.map((sec) => {
                console.log("SEC: ", JSON.stringify(sec));
                return {
                    sectionName: { label: sec?.sectionName ?? "" },
                    sectionFields: sec?.fields?.map((f) => ({
                        label: f?.label ?? "",
                        value: f?.value ?? ""
                    }))
                };
            });

            console.log("ultDettResponse: ", JSON.stringify(ultDettagliSections));
            return ultDettagliSections;
        } catch (error) {
            console.log("ERRORE ULTDETT: ", error);
            return null;
        }
    }

    async createDynamicLayout(caseInfo) {
        try {
            const dynamicLaayoutResponse = await createLayoutByTax({
                caseId: caseInfo.Id
            });

            const dynamicSections = dynamicLaayoutResponse.map((sec) => {
                console.log("SEC: ", JSON.stringify(sec));
                return {
                    sectionName: { label: sec?.sectionName ?? "" },
                    sectionFields: sec?.fields?.map((f) => ({
                        label: f?.label ?? "",
                        value: f?.value ?? ""
                    }))
                };
            });

            console.log("dynFOrm: ", JSON.stringify(dynamicSections));
            return dynamicSections;
        } catch (error) {
            console.log("ERRORE ULTDETT: ", error);
            return null;
        }
    }
}
