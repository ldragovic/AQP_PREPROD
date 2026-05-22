import { LightningElement, track } from "lwc";
import getBpList from "@salesforce/apex/AQP_PC_ProcessiController.getCustomerBpList";
import getContractList from "@salesforce/apex/AQP_PC_ProcessiController.getCustomerContractList";
import downloadFatture from "@salesforce/apexContinuation/AQP_GetDocumentoFattura.createRequestGetDocumentoFattura";
import createTemporaryDownloadDocument from "@salesforce/apex/AQP_GetDocumentoFattura.createTemporaryDownloadDocument";
import getEstrattoConto from "@salesforce/apex/AQP_PC_EstrattoContoController.getEstrattoConto";
import getMAVCode from "@salesforce/apex/AQP_PC_IdRifCreditore.postIdRifCreditore";
import callNexiPayment from "@salesforce/apex/AQP_PC_EstrattoContoController.callNexiHandler";
import callPagoPAPayment from "@salesforce/apex/AQP_PC_EstrattoContoController.callPagoPAHandler";
import logoNexi from "@salesforce/resourceUrl/AQP_PC_Nexi";
import logoPagoPA from "@salesforce/resourceUrl/AQP_PC_PagoPA";
import basePath from "@salesforce/community/basePath";
import { showLwrToast as showCentralizedToast } from "c/aQP_lwrToastService";
import { withBasePath } from "c/aQP_urlUtils";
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
import LABEL_BUTTON_ASSOCIA_BP from "@salesforce/label/c.AQP_PC_Button_Associa_BP";
import LABEL_LOADING from "@salesforce/label/c.AQP_PC_Loading";
import LABEL_CLICK_HERE from "@salesforce/label/c.AQP_PC_Click_Here";
import LABEL_GENERIC_ERROR from "@salesforce/label/c.AQP_PC_Generic_Error";
import LABEL_GENERIC_NAME from "@salesforce/label/c.AQP_PC_Generic_Name";
import LABEL_SELECT_BP from "@salesforce/label/c.AQP_PC_Label_Select_BP";
import LABEL_TAX_CODE from "@salesforce/label/c.AQP_PC_Label_CodiceFiscale";
import LABEL_VAT_NUMBER from "@salesforce/label/c.AQP_PC_Label_PartitaIVA";
import LABEL_SUPPLY_ADDRESS from "@salesforce/label/c.AQP_PC_RecordDetail_Label_SupplyAddress";
import LABEL_NO_RESIDENCE_ADDRESS from "@salesforce/label/c.AQP_PC_No_Residence_Address";
import LABEL_NO_BP_FOUND from "@salesforce/label/c.AQP_PC_BollWeb_Message_No_BP_Trovato";
import LABEL_ESTRATTO_HEADER_ICON_ALT from "@salesforce/label/c.AQP_PC_EstrattoConto_Header_Icon_Alt";
import LABEL_ESTRATTO_HEADER_TITLE from "@salesforce/label/c.AQP_PC_EstrattoConto_Header_Title";
import LABEL_ESTRATTO_HEADER_SUBTITLE from "@salesforce/label/c.AQP_PC_EstrattoConto_Header_Subtitle";
import LABEL_ESTRATTO_SELECTED_CONTRACT from "@salesforce/label/c.AQP_PC_EstrattoConto_Selected_Contract";
import LABEL_ESTRATTO_FILTER_TITLE from "@salesforce/label/c.AQP_PC_EstrattoConto_Filter_Title";
import LABEL_ESTRATTO_FILTER_INVOICE_NUMBER from "@salesforce/label/c.AQP_PC_EstrattoConto_Filter_Invoice_Number";
import LABEL_ESTRATTO_FILTER_ISSUE_DATE_FROM from "@salesforce/label/c.AQP_PC_EstrattoConto_Filter_Issue_Date_From";
import LABEL_ESTRATTO_FILTER_ISSUE_DATE_TO from "@salesforce/label/c.AQP_PC_EstrattoConto_Filter_Issue_Date_To";
import LABEL_ESTRATTO_FILTER_UNPAID_ONLY from "@salesforce/label/c.AQP_PC_EstrattoConto_Filter_Unpaid_Only";
import LABEL_ESTRATTO_FILTER_CREDIT from "@salesforce/label/c.AQP_PC_EstrattoConto_F_credito";
import LABEL_ESTRATTO_FILTER_PAID from "@salesforce/label/c.AQP_PC_EstrattoConto_F_pagate";
import LABEL_ESTRATTO_FILTER_INSTALLMENT from "@salesforce/label/c.AQP_PC_EstrattoConto_F_rateizzate";
import LABEL_ESTRATTO_FILTER_PAYABLE from "@salesforce/label/c.AQP_PC_EstrattoConto_F_da_pagare";
import LABEL_ESTRATTO_FILTER_BUTTON from "@salesforce/label/c.AQP_PC_EstrattoConto_Filter_Button";
import LABEL_ESTRATTO_PAY_INVOICES from "@salesforce/label/c.AQP_PC_EstrattoConto_Pay_Invoices";
import LABEL_ESTRATTO_CLOSE_ICON_ALT from "@salesforce/label/c.AQP_PC_EstrattoConto_Close_Icon_Alt";
import LABEL_ESTRATTO_CLOSE_ICON_TITLE from "@salesforce/label/c.AQP_PC_EstrattoConto_Close_Icon_Title";
import LABEL_ESTRATTO_CLOSE_ASSISTIVE from "@salesforce/label/c.AQP_PC_EstrattoConto_Close_Assistive";
import LABEL_ESTRATTO_MODAL_TITLE from "@salesforce/label/c.AQP_PC_EstrattoConto_Modal_Title";
import LABEL_ESTRATTO_AMOUNT from "@salesforce/label/c.AQP_PC_EstrattoConto_Amount";
import LABEL_ESTRATTO_TOTAL_AMOUNT from "@salesforce/label/c.AQP_PC_EstrattoConto_Total_Amount";
import LABEL_ESTRATTO_PAY_SELECTED from "@salesforce/label/c.AQP_PC_EstrattoConto_Pay_Selected_Invoices";
import LABEL_ESTRATTO_PRINT_PAYMENT_DOC from "@salesforce/label/c.AQP_PC_EstrattoConto_Print_Payment_Doc";
import LABEL_ESTRATTO_NEXI_ALT from "@salesforce/label/c.AQP_PC_EstrattoConto_Nexi_Alt";
import LABEL_ESTRATTO_PAGOPA_ALT from "@salesforce/label/c.AQP_PC_EstrattoConto_PagoPA_Alt";
import LABEL_ESTRATTO_DOWNLOAD_INVOICE_FAILED from "@salesforce/label/c.AQP_PC_EstrattoConto_Download_Invoice_Failed";
import LABEL_ESTRATTO_PAYMENT_NEGATIVE_TOTAL from "@salesforce/label/c.AQP_PC_EstrattoConto_Payment_Negative_Total";
import LABEL_ESTRATTO_INVOICE_NUMBER_TITLE from "@salesforce/label/c.AQP_PC_EstrattoConto_Invoice_Number_Title";
import LABEL_ESTRATTO_INSTALLMENT_INVOICE_TITLE from "@salesforce/label/c.AQP_PC_EstrattoConto_Installment_Invoice_Title";
import LABEL_ESTRATTO_INSTALLMENT_PLAN_TITLE from "@salesforce/label/c.AQP_PC_EstrattoConto_Installment_Plan_Title";
import LABEL_ESTRATTO_DUE_DATE_PREFIX from "@salesforce/label/c.AQP_PC_EstrattoConto_Due_Date_Prefix";
import LABEL_ESTRATTO_DUE_DATE from "@salesforce/label/c.AQP_PC_EstrattoConto_Due_Date";
import LABEL_ESTRATTO_INVOICE_PAID from "@salesforce/label/c.AQP_PC_EstrattoConto_Invoice_Paid";
import LABEL_ESTRATTO_AMOUNT_TO_PAY_PREFIX from "@salesforce/label/c.AQP_PC_EstrattoConto_Amount_To_Pay_Prefix";
import LABEL_ESTRATTO_CREDIT_AMOUNT_PREFIX from "@salesforce/label/c.AQP_PC_EstrattoConto_Credit_Amount_Prefix";
import LABEL_ESTRATTO_MULTI_INVOICE_PLAN from "@salesforce/label/c.AQP_PC_EstrattoConto_Multi_Invoice_Plan";
import LABEL_ESTRATTO_MULTI_INVOICE_DESC from "@salesforce/label/c.AQP_PC_EstrattoConto_Multi_Invoice_Desc";
import LABEL_ESTRATTO_ISSUE_DATE from "@salesforce/label/c.AQP_PC_EstrattoConto_Issue_Date";
import LABEL_ESTRATTO_RESIDUAL_AMOUNT_TO_PAY from "@salesforce/label/c.AQP_PC_EstrattoConto_Residual_Amount_To_Pay";
import LABEL_ESTRATTO_TOTAL_AMOUNT_TO_PAY from "@salesforce/label/c.AQP_PC_EstrattoConto_Total_Amount_To_Pay";
import LABEL_ESTRATTO_INVOICE_TYPE from "@salesforce/label/c.AQP_PC_EstrattoConto_Invoice_Type";
import LABEL_ESTRATTO_INSTALLMENT_NUMBER from "@salesforce/label/c.AQP_PC_EstrattoConto_Installment_Number";
import LABEL_ESTRATTO_DOWNLOAD_INVOICE from "@salesforce/label/c.AQP_PC_EstrattoConto_Download_Invoice";
import LABEL_ESTRATTO_BP_CODE from "@salesforce/label/c.AQP_PC_EstrattoConto_BP_Code";
import LABEL_ESTRATTO_QUALITY_OF from "@salesforce/label/c.AQP_PC_EstrattoConto_Quality_Of";
import LABEL_ESTRATTO_ADMINISTRATOR from "@salesforce/label/c.AQP_PC_EstrattoConto_Administrator";
import LABEL_ESTRATTO_RESIDENCE_LEGAL_SEAT from "@salesforce/label/c.AQP_PC_EstrattoConto_Residence_Legal_Seat";
import LABEL_ESTRATTO_COMPANY_NAME from "@salesforce/label/c.AQP_PC_EstrattoConto_Company_Name";
import LABEL_ESTRATTO_NO_COMPANY_NAME from "@salesforce/label/c.AQP_PC_EstrattoConto_No_Company_Name";
import LABEL_ESTRATTO_CONTRACT from "@salesforce/label/c.AQP_PC_EstrattoConto_Contract";
import LABEL_ESTRATTO_CA from "@salesforce/label/c.AQP_PC_EstrattoConto_CA";
import LABEL_ESTRATTO_START_DATE from "@salesforce/label/c.AQP_PC_EstrattoConto_Start_Date";
import LABEL_ESTRATTO_SELECT_CONTRACT from "@salesforce/label/c.AQP_PC_EstrattoConto_Select_Contract";
import LABEL_ESTRATTO_ACCOUNT_NAME from "@salesforce/label/c.AQP_PC_EstrattoConto_Account_Name";
import LABEL_ESTRATTO_CONTRACT_NUMBER from "@salesforce/label/c.AQP_PC_EstrattoConto_Contract_Number";
// Data Richiesta: 20260402 - 20260402_UAT_Contrattualistica_Varie_Revisione.md - Item 10
import LABEL_ESTRATTO_SELECT_INVOICES_GUIDE from "@salesforce/label/c.AQP_PC_EstrattoConto_Select_Invoices_Guide";
// Data Richiesta: 20260420 - 20260420_Revisione_Testi_MyAqp_20042026.md - Item 1
import LABEL_ESTRATTO_PAYMENT_INFO_MESSAGE from "@salesforce/label/c.AQP_PC_EstrattoConto_Payment_Info_Message";

export default class AQP_PC_EstrattoConto extends LightningElement {
    STAMPA_PIANO_RATE_LINK_ID = "__STAMPA_PIANO_RATE__";
    STAMPA_PIANO_RATE_TITLE = "Stampa Piano Rate";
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
        associaBpButton: LABEL_BUTTON_ASSOCIA_BP,
        loading: LABEL_LOADING,
        clickHere: LABEL_CLICK_HERE,
        genericError: LABEL_GENERIC_ERROR,
        genericName: LABEL_GENERIC_NAME,
        selectBp: LABEL_SELECT_BP,
        taxCode: LABEL_TAX_CODE,
        vatNumber: LABEL_VAT_NUMBER,
        supplyAddress: LABEL_SUPPLY_ADDRESS,
        noResidenceAddress: LABEL_NO_RESIDENCE_ADDRESS,
        noBpFound: LABEL_NO_BP_FOUND,
        headerIconAlt: LABEL_ESTRATTO_HEADER_ICON_ALT,
        headerTitle: LABEL_ESTRATTO_HEADER_TITLE,
        headerSubtitle: LABEL_ESTRATTO_HEADER_SUBTITLE,
        selectedContract: LABEL_ESTRATTO_SELECTED_CONTRACT,
        // Data Richiesta: 20260402 - 20260402_UAT_Contrattualistica_Varie_Revisione.md - Item 10
        selectInvoicesGuide: LABEL_ESTRATTO_SELECT_INVOICES_GUIDE,
        filterTitle: LABEL_ESTRATTO_FILTER_TITLE,
        filterInvoiceNumber: LABEL_ESTRATTO_FILTER_INVOICE_NUMBER,
        filterIssueDateFrom: LABEL_ESTRATTO_FILTER_ISSUE_DATE_FROM,
        filterIssueDateTo: LABEL_ESTRATTO_FILTER_ISSUE_DATE_TO,
        filterUnpaidOnly: LABEL_ESTRATTO_FILTER_UNPAID_ONLY,
        filterPaid: LABEL_ESTRATTO_FILTER_PAID,
        filterCredit: LABEL_ESTRATTO_FILTER_CREDIT,
        filterInstallment: LABEL_ESTRATTO_FILTER_INSTALLMENT,
        filterPayable: LABEL_ESTRATTO_FILTER_PAYABLE,
        filterButton: LABEL_ESTRATTO_FILTER_BUTTON,
        payInvoices: LABEL_ESTRATTO_PAY_INVOICES,
        closeIconAlt: LABEL_ESTRATTO_CLOSE_ICON_ALT,
        closeIconTitle: LABEL_ESTRATTO_CLOSE_ICON_TITLE,
        closeAssistive: LABEL_ESTRATTO_CLOSE_ASSISTIVE,
        modalTitle: LABEL_ESTRATTO_MODAL_TITLE,
        amount: LABEL_ESTRATTO_AMOUNT,
        totalAmount: LABEL_ESTRATTO_TOTAL_AMOUNT,
        paySelectedInvoices: LABEL_ESTRATTO_PAY_SELECTED,
        printPaymentDoc: LABEL_ESTRATTO_PRINT_PAYMENT_DOC,
        nexiAlt: LABEL_ESTRATTO_NEXI_ALT,
        pagoPaAlt: LABEL_ESTRATTO_PAGOPA_ALT,
        downloadInvoiceFailed: LABEL_ESTRATTO_DOWNLOAD_INVOICE_FAILED,
        paymentNegativeTotal: LABEL_ESTRATTO_PAYMENT_NEGATIVE_TOTAL,
        invoiceNumberTitle: LABEL_ESTRATTO_INVOICE_NUMBER_TITLE,
        installmentInvoiceTitle: LABEL_ESTRATTO_INSTALLMENT_INVOICE_TITLE,
        installmentPlanTitle: LABEL_ESTRATTO_INSTALLMENT_PLAN_TITLE,
        dueDatePrefix: LABEL_ESTRATTO_DUE_DATE_PREFIX,
        dueDate: LABEL_ESTRATTO_DUE_DATE,
        invoicePaid: LABEL_ESTRATTO_INVOICE_PAID,
        amountToPayPrefix: LABEL_ESTRATTO_AMOUNT_TO_PAY_PREFIX,
        creditAmountPrefix: LABEL_ESTRATTO_CREDIT_AMOUNT_PREFIX,
        multiInvoicePlan: LABEL_ESTRATTO_MULTI_INVOICE_PLAN,
        multiInvoiceDesc: LABEL_ESTRATTO_MULTI_INVOICE_DESC,
        issueDate: LABEL_ESTRATTO_ISSUE_DATE,
        residualAmountToPay: LABEL_ESTRATTO_RESIDUAL_AMOUNT_TO_PAY,
        totalAmountToPay: LABEL_ESTRATTO_TOTAL_AMOUNT_TO_PAY,
        invoiceType: LABEL_ESTRATTO_INVOICE_TYPE,
        installmentNumber: LABEL_ESTRATTO_INSTALLMENT_NUMBER,
        downloadInvoice: LABEL_ESTRATTO_DOWNLOAD_INVOICE,
        bpCode: LABEL_ESTRATTO_BP_CODE,
        qualityOf: LABEL_ESTRATTO_QUALITY_OF,
        administrator: LABEL_ESTRATTO_ADMINISTRATOR,
        residenceLegalSeat: LABEL_ESTRATTO_RESIDENCE_LEGAL_SEAT,
        companyName: LABEL_ESTRATTO_COMPANY_NAME,
        noCompanyName: LABEL_ESTRATTO_NO_COMPANY_NAME,
        contract: LABEL_ESTRATTO_CONTRACT,
        ca: LABEL_ESTRATTO_CA,
        startDate: LABEL_ESTRATTO_START_DATE,
        selectContract: LABEL_ESTRATTO_SELECT_CONTRACT,
        accountName: LABEL_ESTRATTO_ACCOUNT_NAME,
        contractNumber: LABEL_ESTRATTO_CONTRACT_NUMBER,
        // Data Richiesta: 20260420 - 20260420_Revisione_Testi_MyAqp_20042026.md - Item 1
        paymentInfoMessage: LABEL_ESTRATTO_PAYMENT_INFO_MESSAGE
    };

    logoNexi = logoNexi; // Logo per desktop/tablet
    logoPagoPA = logoPagoPA; // Logo per mobile

    showInfoContract = false;
    recordList = [];
    showFooterDetail = false;
    recordIdDetail = "800Fg00000T6KMjIAN";
    bpList = [];
    cssFilter = "collapsible";
    showFilter = true;
    // GESTIONE BP/CONTRATTO
    noRecordFound = false;
    noRecordMessage = this.labels.noBpFound;
    showAssociaOtherBp = false;
    associaBp = false;
    reselectBp = false;
    showAssociaBpModal = false;
    showPaySection = false;

    accountObj = {};
    contractObj = {};
    contractList = [];
    recordListFatture = [];
    invoiceToPay = [];
    totaleFatture = 0;
    showFatture = false;
    showModalPayment = false;
    filterToPay = false;
    showPaymentMethod = false;

    // Data Richiesta: 20260413 - 20260413_Revisione_Testi_MyAqp_13042026.md - Item 9A
    formatCurrency(value) {
        const num = parseFloat(value);
        if (isNaN(num)) return "";
        return num.toLocaleString("it-IT", { style: "currency", currency: "EUR" });
    }

    //START 01/12/2025 AM - U120
    scrollTopOfThePage() {
        window.scrollTo({ top: 0, behavior: "smooth" });
    }
    //END 01/12/2025 AM - U120

    hasDoneConnectedCallback = false;
    async connectedCallback() {
        await this.withLoading(async () => {
            await this.getBusinessPartnerInfo();
            //START 01/12/2025 AM - U120
            this.scrollTopOfThePage();
            //END 01/12/2025 AM - U120
            this.hasDoneConnectedCallback = true;
        });
    }
    goBackPayment() {
        this.showPaymentMethod = false;
    }

    changeModalPay() {
        this.showPaymentMethod = true;
    }

    checkIsNullField(fieldValue) {
        return fieldValue === null || fieldValue === undefined || fieldValue === "";
    }

    getFilterFieldValue(dataId) {
        return this.template.querySelector(`[data-id="${dataId}"]`);
    }

    getInvoiceStatus(importoResiduo) {
        if (importoResiduo === 0) {
            return "paid";
        }
        if (importoResiduo > 0) {
            return "payable";
        }
        return "credit";
    }

    matchesSelectedInvoiceStatuses(invoiceStatus, filterPaid, filterPayable, filterCredit) {
        if (!filterPaid && !filterPayable && !filterCredit) {
            return true;
        }

        return (
            (filterPaid && invoiceStatus === "paid") ||
            (filterPayable && invoiceStatus === "payable") ||
            (filterCredit && invoiceStatus === "credit")
        );
    }

    goToAssociaBP() {
        this[NavigationMixin.Navigate]({
            type: "comm__namedPage",
            attributes: { name: "AQP_Associazione_BP__c" }
        });
    }

    async ricercaFatture() {
        this.showFatture = false;

        await this.withLoading(async () => {
            const result = await getEstrattoConto({
                codiceBP: this.accountObj.codiceBp,
                codiceCA: this.contractObj.Account?.Name,
                numeroContratto: this.contractObj.AQP_Numero_Contratto__c
            });
            if (result != undefined) {
                var listFatture = result?.response[0]?.T_EC_ITEMS;
                if (Array.isArray(listFatture)) {
                    listFatture = listFatture
                        .map((item, index) => ({ item, index }))
                        .sort((a, b) => {
                            const aZ = parseFloat(a.item.ZBETRH) || 0;
                            const bZ = parseFloat(b.item.ZBETRH) || 0;
                            const aPos = aZ > 0;
                            const bPos = bZ > 0;
                            if (aPos !== bPos) {
                                return aPos ? -1 : 1;
                            }
                            if (aPos && bPos) {
                                const aDate = (a.item.FAEDN || "").substring(0, 10);
                                const bDate = (b.item.FAEDN || "").substring(0, 10);
                                if (aDate < bDate) return -1;
                                if (aDate > bDate) return 1;
                            }
                            return a.index - b.index;
                        })
                        .map((x) => x.item);
                }
                var fattTemp = [];
                /*
                id: 1,
                title: "Lorem ipsum",
                shortDesc: "15 ottobre 2020",
                longDesc:
                    "Lorem ipsum dolor sit amet, consectetur adipiscing elit lorem ipsum...",
                isOpen: false,
                css: "collapsible", 
                detailList: [
                    { key: "item 1", value: "descrizione 1" },
                    { key: "item 2", value: "descrizione 2" }
                ]
                */
                const numeroFatt = this.getFilterFieldValue("NumeroFattura")?.value?.trim();
                const dataEmissioneDa = this.getFilterFieldValue("dataemissioneda")?.value;
                const dataEmissioneA = this.getFilterFieldValue("dataemissionea")?.value;
                const filterPaid = this.getFilterFieldValue("fatturePagate")?.checked;
                const filterPayable = this.getFilterFieldValue("daPagare")?.checked;
                const filterCredit = this.getFilterFieldValue("fattureCredito")?.checked;
                const filterInstallment = this.getFilterFieldValue("fattureRateizzate")?.checked;

                for (var fatt of listFatture) {
                    var objTemp = {};
                    //LDRAGO per identificare le fatture rateizzate con ABWBL+OPUPK, altrimenti saranno fatture normali e quindi XBLNR
                    if (fatt.ABWBL && fatt.ABWBL !== "") {
                        objTemp.id = String(fatt.ABWBL) + String(fatt.OPUPK ?? "");
                    } else {
                        objTemp.id = fatt.XBLNR;
                    }
                    objTemp.xblnr = fatt.XBLNR;
                    objTemp.abwbl = fatt.ABWBL;
                    objTemp.opupk = fatt.OPUPK;
                    objTemp.importoFattura = parseFloat(fatt.ZBETRH).toFixed(2);
                    //LDRAGO Mostro "Numero Fattura: X" oppure "Piano Rata : Y" START
                    const hasXblnr = !this.checkIsNullField(fatt.XBLNR);
                    const hasAbwbl = !this.checkIsNullField(fatt.ABWBL);
                    const isNormal = hasXblnr && !hasAbwbl;
                    const isRateizzata = hasXblnr && hasAbwbl;
                    const isPianoMulti = !hasXblnr && hasAbwbl;
                    // Data Richiesta: 20260413 - 20260413_Revisione_Testi_MyAqp_13042026.md - Item 9A
                    let titleLabel = this.labels.invoiceNumberTitle;
                    let titleValue = fatt.XBLNR;
                    if (isRateizzata) {
                        titleLabel = this.labels.installmentInvoiceTitle;
                        titleValue = this.checkIsNullField(fatt.OPUPK) ? fatt.XBLNR : `${fatt.XBLNR} - ${this.labels.installmentNumber}: ${fatt.OPUPK}`;
                    } else if (isPianoMulti) {
                        titleLabel = this.labels.installmentPlanTitle;
                        titleValue = `${fatt.ABWBL} - ${this.labels.installmentNumber}: ${fatt.OPUPK}`;
                    }
                    objTemp.title = `${titleLabel}: ${titleValue}`;
                    objTemp.invoiceLabel = titleLabel;
                    // Data Richiesta: 20260408 - 20260408_Dettaglio_ISSUE_08042026.md - Item 48
                    // identificativo visivo nella modale (con trattino per le rateizzate)
                    if (isRateizzata) {
                        objTemp.idDisplay = `${fatt.XBLNR} - ${fatt.OPUPK}`;
                    } else if (isPianoMulti) {
                        objTemp.idDisplay = `${fatt.ABWBL} - ${fatt.OPUPK}`;
                    } else {
                        objTemp.idDisplay = fatt.XBLNR;
                    }
                    //LDRAGO Mostro "Numero Fattura: X" oppure "Piano Rata : Y" END
                    objTemp.shortDesc = this.labels.dueDatePrefix + fatt.FAEDN.substring(0, 10);
                    objTemp.isOpen = false;
                    objTemp.css = "collapsible";
                    var importoDaPagare = parseFloat(fatt.ZBETRH).toFixed(2);
                    var importoFattura = parseFloat(fatt.BETRH).toFixed(2);
                    /*if (importoFattura < 0) {
                        importoDaPagare = importoFattura;
                        fatt.ZBETRH = fatt.BETRH;
                    }*/
                    const importoResiduo = parseFloat(fatt.ZBETRH);
                    objTemp.invoiceStatus = this.getInvoiceStatus(importoResiduo);
                    objTemp.isInstallment = hasAbwbl;
                    if (objTemp.invoiceStatus === "paid") {
                        objTemp.isOk = true;
                        objTemp.longDesc = this.labels.invoicePaid;
                    } else if (objTemp.invoiceStatus === "payable") {
                        //da pagare rosse.
                        objTemp.isError = true;
                        // Data Richiesta: 20260413 - 20260413_Revisione_Testi_MyAqp_13042026.md - Item 9A
                        objTemp.longDesc = this.labels.amountToPayPrefix + this.formatCurrency(importoDaPagare);
                    } else {
                        objTemp.isOk = false;
                        objTemp.isWarning = false;
                        objTemp.isError = false;
                        objTemp.importoFattura = importoDaPagare;
                        objTemp.longDesc = this.labels.creditAmountPrefix + this.formatCurrency(importoDaPagare * -1);
                    }
                    var detailListTemp = [];
                    //LDRAGO Mostro "Numero Fattura: X" oppure "Piano Rata : Y" START
                    let detailKey = this.labels.invoiceNumberTitle;
                    let detailValue = fatt.XBLNR;
                    if (isPianoMulti) {
                        detailKey = this.labels.multiInvoicePlan;
                        detailValue = this.labels.multiInvoiceDesc;
                    }
                    detailListTemp.push({ key: detailKey, value: detailValue });
                    //LDRAGO Mostro "Numero Fattura: X" oppure "Piano Rata : Y" END
                    detailListTemp.push({ key: this.labels.issueDate, value: fatt.BUDAT.substring(0, 10) });
                    detailListTemp.push({ key: this.labels.dueDate, value: fatt.FAEDN.substring(0, 10) });
                    // Data Richiesta: 20260413 - 20260413_Revisione_Testi_MyAqp_13042026.md - Item 9A
                    detailListTemp.push({ key: this.labels.residualAmountToPay, value: this.formatCurrency(fatt.ZBETRH) });
                    detailListTemp.push({ key: this.labels.totalAmountToPay, value: this.formatCurrency(fatt.BETRH) });
                    // Data Richiesta: 20260413 - 20260413_Revisione_Testi_MyAqp_13042026.md - Item 9A
                    /* RIMOSSO - Tipo Fattura rimosso dalla UI come da segnalazione
                    detailListTemp.push({ key: this.labels.invoiceType, value: fatt.BLART });
                    */
                    if (fatt.OPUPK && fatt.OPUPK !== "0000") {
                        //LDRAGO FATT RATEIZZATE
                        detailListTemp.push({ key: this.labels.installmentPlanTitle, value: fatt.ABWBL });
                        detailListTemp.push({ key: this.labels.installmentNumber, value: fatt.OPUPK });
                    }
                    if (objTemp.isInstallment) {
                        detailListTemp.push({
                            key: this.STAMPA_PIANO_RATE_TITLE,
                            value: this.labels.clickHere,
                            isLink: true,
                            id: this.STAMPA_PIANO_RATE_LINK_ID
                        });
                    } else {
                        detailListTemp.push({ key: this.labels.downloadInvoice, value: this.labels.clickHere, isLink: true, id: fatt.XBLNR });
                    }
                    objTemp.detailList = detailListTemp;

                    if (!this.matchesSelectedInvoiceStatuses(objTemp.invoiceStatus, filterPaid, filterPayable, filterCredit)) {
                        continue;
                    }

                    if (filterInstallment && !objTemp.isInstallment) {
                        continue;
                    }

                    if (!this.checkIsNullField(dataEmissioneDa)) {
                        var tempDataEmissione = new Date(dataEmissioneDa + "T00:00:00Z");
                        var tempDataFattura = new Date(fatt.BUDAT.substring(0, 10) + "T00:00:00Z");
                        if (tempDataEmissione > tempDataFattura) {
                            continue;
                        }
                    }

                    if (!this.checkIsNullField(dataEmissioneA)) {
                        var tempDataEmissione = new Date(dataEmissioneA + "T00:00:00Z");
                        var tempDataFattura = new Date(fatt.BUDAT.substring(0, 10) + "T00:00:00Z");
                        if (tempDataEmissione < tempDataFattura) {
                            continue;
                        }
                    }

                    const matchNumeroFattura = !this.checkIsNullField(fatt.XBLNR) && fatt.XBLNR.indexOf(numeroFatt) !== -1;
                    const matchPianoRate = !this.checkIsNullField(fatt.ABWBL) && fatt.ABWBL.indexOf(numeroFatt) !== -1;
                    if (!this.checkIsNullField(numeroFatt) && !matchNumeroFattura && !matchPianoRate) {
                        continue;
                    }
                    fattTemp.push(objTemp);
                }
                this.recordListFatture = fattTemp;
                this.showFatture = true;
            }
        });
    }

    modificaContratto() {
        this.showInfoContract = false;
        this.reselectBp = false;
        this.noRecordFound = false;
        this.recordList = this.bpList;
        this.contractId = null;
        this.contractInput = null;
        this.bpId = null;
        this.bpInput = null;
        this.showAssociaOtherBp = true;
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
                            label: this.labels.bpCode,
                            value: acc.AQP_Business_Partner__c
                        },
                        codiceBp: acc.AQP_Business_Partner__c,
                        recordSubTitle: { label: this.labels.genericName, value: acc.Name },
                        recordFields: [
                            { label: this.labels.qualityOf, value: this.labels.administrator },
                            {
                                label: this.labels.residenceLegalSeat,
                                value: this.checkIsNullField(acc.vlocity_cmt__PremisesId__r?.Name) ? this.labels.noResidenceAddress : acc?.vlocity_cmt__PremisesId__r?.Name
                            },
                            {
                                label: this.labels.companyName,
                                value: this.checkIsNullField(acc.AQP_Ragione_Sociale__c) ? this.labels.noCompanyName : acc.AQP_Ragione_Sociale__c
                            },
                            {
                                label: this.labels.taxCode,
                                value: acc.AQP_Codice_Fiscale__c
                            },
                            { label: this.labels.vatNumber, value: acc.AQP_Partita_Iva__c }
                        ],
                        showFooter: true,
                        footer: { label: this.labels.selectBp, value: acc.Id }
                    }));

                    this.bpList = tempAccountList;
                    if (this.bpList.length === 1) {
                        this.accountObj = this.bpList[0];
                        this.bpInput = this.bpList[0].id;
                        this.bpId = this.bpList[0].id;

                        await this.withLoading(async () => {
                            await this.getContractByBP(this.bpInput);
                        });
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
            this.noRecordMessage = this.labels.toastTitleError;
            this.showAssociaOtherBp = false;
            throw error;
        }
    }

    async getContractByBP(businessPartnerId) {
        this.reselectBp = false;
        this.noRecordFound = false;
        this.showAssociaOtherBp = false;

        try {
            await this.withLoading(async () => {
                const result = await getContractList({
                    accountId: businessPartnerId
                });

                if ((result?.length || 0) > 0) {
                    const tempContractList = result.map((contract) => ({
                        id: contract.Id,
                        recordTitle: {
                            label: this.labels.contract,
                            value: contract?.AQP_Numero_Contratto__c
                        },
                        recordSubTitle: {
                            label: this.labels.genericName,
                            value: contract?.Account?.vlocity_cmt__PremisesId__r?.Name
                        },
                        /*recordFields: [
                            { label: this.labels.ca, value: contract?.Account?.Name },
                            { label: this.labels.startDate, value: contract?.StartDate }
                        ],*/
                        codiceCA: contract?.Account?.Name,
                        numeroContratto: contract?.AQP_Numero_Contratto__c,
                        showFooter: true,
                        footer: {
                            label: this.labels.selectContract,
                            value: contract?.Id
                        },
                        contractObj: contract
                    }));

                    this.contractList = tempContractList;
                    if (this.contractList.length === 1) {
                        this.contractInput = tempContractList[0].id;
                        this.contractId = tempContractList[0].id;
                        this.contractObj = result[0];
                        var tempField = {};
                        tempField = [
                            {
                                label: this.labels.accountName,
                                value: this.contractObj.Account?.Parent?.Name
                            },
                            {
                                label: this.labels.contractNumber,
                                value: this.contractObj.AQP_Numero_Contratto__c
                            },
                            {
                                label: this.labels.supplyAddress,
                                value: this.contractObj.Account?.vlocity_cmt__PremisesId__r?.Name
                            }
                        ];
                        this.contractObj.sectionFields = tempField;
                        this.showInfoContract = true;
                        this.ricercaFatture();
                    } else {
                        this.recordList = tempContractList;
                    }
                } else {
                    this.noRecordFound = true;
                    this.noRecordMessage = this.labels.noContractMessage;
                    this.reselectBp = true;
                }
            });

            return this.contractList;
        } catch (error) {
            this.reselectBp = true;
            this.noRecordFound = true;
            this.noRecordMessage = this.labels.toastTitleError;
            throw error;
        }
    }

    toggleFilter() {
        if (this.cssFilter == "collapsible") {
            this.cssFilter = "collapsible open";
        } else {
            this.cssFilter = "collapsible";
        }
    }

    resetFilters() {
        ["NumeroFattura", "dataemissioneda", "dataemissionea", "daPagare", "fatturePagate", "fattureCredito", "fattureRateizzate"].forEach((dataId) => {
            const field = this.getFilterFieldValue(dataId);
            if (!field) {
                return;
            }
            if (["daPagare", "fatturePagate", "fattureCredito", "fattureRateizzate"].includes(dataId)) {
                field.checked = false;
            } else {
                field.value = "";
            }
        });
        this.filterToPay = false;
        this.ricercaFatture();
    }

    async handleFooterSelect(event) {
        if (event.detail.selectedType === "BP") {
            this.bpInput = event.detail.id;
            this.bpId = event.detail.id;
            this.accountObj = this.bpList.filter((acc) => acc.id == this.bpId)[0];

            await this.withLoading(async () => {
                await this.getContractByBP(this.bpId);
            });
            this.recordList = this.contractList;
        } else {
            this.showInfoContract = true;
            this.contractInput = event.detail.id;
            this.contractId = event.detail.id;
            this.contractObj = this.contractList.filter((ctr) => ctr.id == this.contractId)[0].contractObj;
            // Data Richiesta: 20260408 - 20260408_Dettaglio_ISSUE_08042026.md - Item 50
            // Popola sectionFields anche nel ramo selezione manuale (multi-contratto)
            this.contractObj.sectionFields = [
                { label: this.labels.accountName, value: this.contractObj.Account?.Parent?.Name },
                { label: this.labels.contractNumber, value: this.contractObj.AQP_Numero_Contratto__c },
                { label: this.labels.supplyAddress, value: this.contractObj.Account?.vlocity_cmt__PremisesId__r?.Name }
            ];
            this.ricercaFatture();
        }
    }

    modificaContratto() {
        this.showInfoContract = false;
        this.recordList = this.bpList;
    }

    async downladFattura(event) {
        const idFattura = event.detail;
        if (idFattura === this.STAMPA_PIANO_RATE_LINK_ID) {
            window.location.assign(withBasePath("/stampa-piano-di-rateizzo"));
            return;
        }
        const pendingWindow = this.openPendingWindowForWebView();
        await this.logDownloadDebug("downladFattura:start", {
            idFattura: idFattura,
            hasPendingWindow: !!pendingWindow
        });

        await this.withLoading(async () => {
            try {
                const res = await downloadFatture({
                    recordId: this.accountObj.id,
                    fattura: idFattura,
                    contratto: this.contractObj.AQP_Numero_Contratto__c
                });
                console.log("res scarica: " + JSON.stringify(res));
                await this.logDownloadDebug("downladFattura:response", {
                    hasDoc64: !!res.doc64,
                    fileName: res.nomefisico,
                    docLength: res.doc64 ? res.doc64.length : 0
                });
                if (res.doc64) {
                    const b64Data = res.doc64;
                    await this.triggerPdfDownload(res.nomefisico, b64Data, pendingWindow);
                } else {
                    this.closePendingWindow(pendingWindow);
                    await this.logDownloadDebug("downladFattura:noDoc64");
                    this.showLwrToast(this.labels.toastTitleError, this.labels.downloadInvoiceFailed, "error");
                }
            } catch (error) {
                this.closePendingWindow(pendingWindow);
                await this.logDownloadDebug("downladFattura:error", {
                    errorMessage: error?.body?.message || error?.message
                });
                this.showLwrToast(this.labels.toastTitleError, this.labels.genericError, "error");
                console.log("ERRORE TOAST: " + JSON.stringify(error));
                console.log("ERRORE NELLA ROW ACTION: " + error.message);
            }
        });
    }
    showLwrToast() {
        showCentralizedToast(this, ...arguments);
        return;
    }

    handleRecordSelected(event) {
        var selectedRecord = event.detail;
        this.totaleFatture = 0;
        if (selectedRecord.length > 0) {
            this.showPaySection = true;
        } else {
            this.showPaySection = false;
        }
        var tempList = this.recordListFatture.filter((invoice) => selectedRecord.indexOf(invoice.id) >= 0);
        this.invoiceToPay = tempList;
        for (var item of tempList) {
            this.totaleFatture = this.parseFloat2Decimals(this.parseFloat2Decimals(item.importoFattura) + this.totaleFatture);
        }
    }

    parseFloat2Decimals(value) {
        return parseFloat(parseFloat(value).toFixed(2));
    }

    buildMavInvoiceNumber(invoice) {
        if (!this.checkIsNullField(invoice?.abwbl)) {
            const normalizedAbwbl = String(parseInt(invoice.abwbl, 10));
            return `${normalizedAbwbl}_${invoice.opupk}`;
        }
        return invoice?.xblnr;
    }

    closeModal() {
        this.showModalPayment = false;
        this.showPaymentMethod = false;
    }
    openModalPayment() {
        if (this.totaleFatture <= 0) {
            this.showLwrToast(this.labels.toastTitleWarning, this.labels.paymentNegativeTotal, "warning");
            return;
        }
        this.showModalPayment = true;
    }
    mavCode;
    async getDocumentMAV(event, includeDocument) {
        if (includeDocument == undefined) {
            includeDocument = true;
        }
        const pendingWindow = includeDocument ? this.openPendingWindowForWebView() : null;
        await this.logDownloadDebug("getDocumentMAV:start", {
            includeDocument: includeDocument,
            invoiceCount: this.invoiceToPay ? this.invoiceToPay.length : 0,
            hasPendingWindow: !!pendingWindow
        });
        var tempList = [];
        for (var x of this.invoiceToPay) {
            var obj = {};
            obj.numeroFattura = this.buildMavInvoiceNumber(x);
            obj.importo = x.importoFattura;
            tempList.push(obj);
        }

        await this.withLoading(async () => {
            const result = await getMAVCode({
                IncludeDocumento: includeDocument,
                Array_Fatture: tempList
            });

            if (!this.checkIsNullField(result)) {
                /*
                public String Esito { get; set; }
                public String Message { get; set; }
                public String IdCarrello { get; set; } 
                public String Doc { get; set; } 
                public String NomeDoc { get; set; }
                public String TipoDoc { get; set; }
                public String ImportoTotale { get; set; }
                public List<ResponseFatturaItem> Array_Fatture { get; set; }
                */
                if (result.Esito == "KO-Ex") {
                    this.closePendingWindow(pendingWindow);
                    await this.logDownloadDebug("getDocumentMAV:ko-ex", {
                        message: result?.Message
                    });
                    this.showLwrToast(this.labels.toastTitleError, this.labels.genericError, "error");
                } else if (result.Esito == "OK") {
                    if (!this.checkIsNullField(result.Doc)) {
                        const b64Data = result.Doc;
                        await this.logDownloadDebug("getDocumentMAV:docReady", {
                            fileName: result.NomeDoc,
                            docLength: b64Data ? b64Data.length : 0
                        });
                        await this.triggerPdfDownload(result.NomeDoc, b64Data, pendingWindow);
                        this.mavCode = result.IdRifCreditore;
                    } else {
                        this.closePendingWindow(pendingWindow);
                        await this.logDownloadDebug("getDocumentMAV:noDoc", {
                            idRifCreditore: result.IdRifCreditore
                        });
                        this.mavCode = result.IdRifCreditore;
                    }
                } else {
                    this.closePendingWindow(pendingWindow);
                    await this.logDownloadDebug("getDocumentMAV:ko", {
                        esito: result.Esito,
                        message: result.Message
                    });
                    this.showLwrToast(this.labels.toastTitleError, result.Message, "error");
                }
            }
        });
    }

    b64toBlob(b64Data, contentType) {
        var sliceSize = 512;
        const byteCharacters = atob(b64Data);
        const byteArrays = [];

        for (let offset = 0; offset < byteCharacters.length; offset += sliceSize) {
            const slice = byteCharacters.slice(offset, offset + sliceSize);
            const byteNumbers = new Array(slice.length);

            for (let i = 0; i < slice.length; i++) {
                byteNumbers[i] = slice.charCodeAt(i);
            }

            const byteArray = new Uint8Array(byteNumbers);
            byteArrays.push(byteArray);
        }

        const blob = new Blob(byteArrays, { type: contentType });

        return blob;
    }

    isMobileWebView() {
        const userAgent = navigator.userAgent || "";
        const isAndroidWebView = /Android/i.test(userAgent) && /\bwv\b/i.test(userAgent);
        const isiOSDevice = /iPhone|iPad|iPod/i.test(userAgent);
        const isiOSWebView = isiOSDevice && !/Safari/i.test(userAgent);
        return isAndroidWebView || isiOSWebView;
    }

    isMobileDevice() {
        const userAgent = navigator.userAgent || "";
        return /Android|iPhone|iPad|iPod/i.test(userAgent);
    }

    openPendingWindowForWebView() {
        if (!this.isMobileWebView()) {
            return null;
        }
        return window.open("", "_blank");
    }

    openPendingPaymentWindow() {
        const paymentWindow = window.open("", "_blank");
        if (paymentWindow && !paymentWindow.closed) {
            paymentWindow.name = `aqpPayment_${Date.now()}`;
        }
        return paymentWindow;
    }

    navigatePendingWindow(pendingWindow, url) {
        if (pendingWindow && !pendingWindow.closed) {
            pendingWindow.location.href = url;
            return true;
        }
        const fallbackWindow = window.open(url, "_blank");
        return !!fallbackWindow;
    }

    submitFormToPendingWindow(formElement, pendingWindow) {
        if (pendingWindow && !pendingWindow.closed) {
            formElement.target = pendingWindow.name || "_blank";
        } else {
            formElement.target = "_blank";
        }
        formElement.submit();
    }

    closePendingWindow(pendingWindow) {
        if (pendingWindow && !pendingWindow.closed) {
            pendingWindow.close();
        }
    }

    async triggerPdfDownload(fileName, base64Content, pendingWindow) {
        const shouldUseServerDownload = this.isMobileWebView() || this.isMobileDevice();
        if (shouldUseServerDownload) {
            try {
                const contentDocumentId = await createTemporaryDownloadDocument({
                    fileName: fileName,
                    base64Data: base64Content
                });
                const serverDownloadUrl = `${basePath}/sfc/servlet.shepherd/document/download/${contentDocumentId}`;
                if (pendingWindow && !pendingWindow.closed) {
                    pendingWindow.location.href = serverDownloadUrl;
                } else {
                    window.location.assign(serverDownloadUrl);
                }
                return;
            } catch (error) {
                this.closePendingWindow(pendingWindow);
                this.showLwrToast(this.labels.toastTitleError, this.labels.downloadInvoiceFailed, "error");
                throw error;
            }
        }

        const blob = this.b64toBlob(base64Content, "application/pdf");
        const blobUrl = URL.createObjectURL(blob);
        const link = document.createElement("a");
        link.href = blobUrl;
        link.download = fileName || "documento.pdf";
        document.body.appendChild(link);
        link.click();
        document.body.removeChild(link);
        setTimeout(() => URL.revokeObjectURL(blobUrl), 1000);
    }

    async logDownloadDebug(step, details) {
        void step;
        void details;
    }

    get contractSectionFields() {
        return this.contractObj?.sectionFields || [];
    }

    // Data Richiesta: 20260413 - 20260413_Revisione_Testi_MyAqp_13042026.md - Item 9A
    get totaleFattureFormatted() {
        return this.formatCurrency(this.totaleFatture);
    }

    async payNexi(event) {
        const pendingPaymentWindow = this.openPendingPaymentWindow();
        await this.getDocumentMAV(event, false);
        //this.mavCode = "Testcode1";
        if (!this.checkIsNullField(this.mavCode)) {
            await this.withLoading(async () => {
                // Data Richiesta: 20260408 - 20260408_Dettaglio_ISSUE_08042026.md - Item 48
                const result = await callNexiPayment({
                    id_carrello: this.mavCode,
                    importo: this.totaleFatture.toFixed(2),
                    resultUrl: window.location.origin + withBasePath("/esitoPayment"),
                    cancelUrl: window.location.origin + withBasePath("/cancelPayment")
                });
                var resultjson = JSON.parse(result);
                if (!this.checkIsNullField(resultjson.hostedPage)) {
                    this.navigatePendingWindow(pendingPaymentWindow, resultjson.hostedPage);
                } else {
                    this.closePendingWindow(pendingPaymentWindow);
                }
                console.log(result);
            });
        } else {
            this.closePendingWindow(pendingPaymentWindow);
        }
    }

    async payPA(event) {
        const pendingPaymentWindow = this.openPendingPaymentWindow();
        await this.getDocumentMAV(event, false);
        //this.mavCode = "Testcode1";
        if (!this.checkIsNullField(this.mavCode)) {
            await this.withLoading(async () => {
                // Data Richiesta: 20260408 - 20260408_Dettaglio_ISSUE_08042026.md - Item 48
                const result = await callPagoPAPayment({
                    id_carrello: this.mavCode,
                    importo: this.totaleFatture.toFixed(2),
                    bpId: this.bpId
                });
                var resultjson = JSON.parse(result);
                if (resultjson.esito == "KO") {
                    this.closePendingWindow(pendingPaymentWindow);
                    this.showLwrToast(this.labels.toastTitleError, resultjson.descrizione, "error");
                }
                if (!this.checkIsNullField(resultjson.url)) {
                    // Create form
                    const hidden_form = document.createElement("form");

                    // Set method to post by default
                    hidden_form.method = "post";

                    // Set path
                    hidden_form.action = resultjson.url;

                    var hidden_input = document.createElement("input");
                    hidden_input.type = "hidden";
                    hidden_input.name = "idTransazione";
                    hidden_input.value = resultjson.idTransazione;

                    hidden_form.appendChild(hidden_input);

                    hidden_input = document.createElement("input");
                    hidden_input.type = "hidden";
                    hidden_input.name = "urlReturn";
                    hidden_input.value = `${window.location.origin}/sfsites/c/apex/AQP_PagoPaBridge`;
                    hidden_form.appendChild(hidden_input);

                    document.body.appendChild(hidden_form);
                    this.submitFormToPendingWindow(hidden_form, pendingPaymentWindow);
                    document.body.removeChild(hidden_form);
                } else {
                    this.closePendingWindow(pendingPaymentWindow);
                }
                console.log(result);
            });
        } else {
            this.closePendingWindow(pendingPaymentWindow);
        }
    }
    isLoading = false;
    async withLoading(fn) {
        this.isLoading = true;
        try {
            return await fn();
        } catch (error) {
            console.error("withLoading error:", error);
            this.showLwrToast(this.labels.toastTitleError, (error && (error.body?.message || error.message)) || this.labels.genericError, "error");
            // consumiamo l'errore per evitare unhandledrejection
            return undefined;
        } finally {
            this.isLoading = false;
        }
    }
}