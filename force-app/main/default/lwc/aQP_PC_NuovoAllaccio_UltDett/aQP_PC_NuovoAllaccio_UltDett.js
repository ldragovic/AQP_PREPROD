import { LightningElement, api, wire } from "lwc";
import { getPicklistValues } from "lightning/uiObjectInfoApi";
import checkNuovoAllaccio from "@salesforce/apex/AQP_PC_ProcessiController.checkNuovoAllaccioPadre";
import getUlterioriDettagli from "@salesforce/apex/AQP_PC_UlterioriDettagli_Utility.retrieveUlterioriDettagli";
import getAtecoDesc from "@salesforce/apex/AQP_PC_UlterioriDettagli_Utility.getAtecoDesc";
import getComuneCod from "@salesforce/apex/AQP_PC_UlterioriDettagli_Utility.getComuneCod";
import getFieldDependencies from "@salesforce/apex/AQP_PC_UlterioriDettagli_Utility.getFieldDependencies";
import USO_SERVIZIO from "@salesforce/schema/AQP_Ulteriori_Dettagli__c.AQP_Uso_Servizio_Dipendente__c";
import USO_DOM from "@salesforce/schema/AQP_Ulteriori_Dettagli__c.AQP_Dettaglio_Uso_Domestico__c";
import CAUSALE_DIS from "@salesforce/schema/AQP_Ulteriori_Dettagli__c.AQP_Causale_Non_disalimentabilita__c";
import TIPO_SOMM from "@salesforce/schema/AQP_Ulteriori_Dettagli__c.AQP_Tipo_Somministrazione__c";
import NON_DIS from "@salesforce/schema/AQP_Ulteriori_Dettagli__c.AQP_Non_Disalimentabile__c";
import TIPO_SCARICO from "@salesforce/schema/AQP_Ulteriori_Dettagli__c.AQP_Tipo_di_scarico__c";
import REALIZZ from "@salesforce/schema/AQP_Ulteriori_Dettagli__c.AQP_Immobile__c";
import DI_ESSERE from "@salesforce/schema/AQP_Ulteriori_Dettagli__c.AQP_Di_essere__c";
import DESC_TIPO_IMPIANTO from "@salesforce/schema/AQP_Ulteriori_Dettagli__c.AQP_Desc_Tipo_Impianto__c";
import PROP_MURO from "@salesforce/schema/AQP_Ulteriori_Dettagli__c.AQP_Dichiarazione_muro_del_contatore__c";
import TIPO_EDIFICIO from "@salesforce/schema/AQP_Ulteriori_Dettagli__c.AQP_Tipo_Edificio__c";
import DATI_SENS from "@salesforce/schema/AQP_Ulteriori_Dettagli__c.AQP_Dati_Sensibili__c";
import PROMO from "@salesforce/schema/AQP_Ulteriori_Dettagli__c.AQP_Promo__c";
import updateUlterioriDettagli from "@salesforce/apex/AQP_PC_UlterioriDettagli_Utility.updateUlterioriDettagliVolt";
import getContactInfo from "@salesforce/apex/AQP_PC_ProcessiController.getUserMainContact";
import { showLwrToast as showCentralizedToast } from "c/aQP_lwrToastService";
import LABEL_ERROR_SEARCHING_CONN_TICKET from "@salesforce/label/c.AQP_PC_Error_Searching_connection_ticket";
import LABEL_FIELD_REQUIRED from "@salesforce/label/c.AQP_PC_Field_Required";
import LABEL_LOADING from "@salesforce/label/c.AQP_PC_Loading";
import LABEL_TOAST_ERROR_TITLE from "@salesforce/label/c.AQP_PC_Toast_Title_Error";
import LABEL_UL_DETT_REQUIRED_FIELDS_TITLE from "@salesforce/label/c.AQP_PC_UltDett_Toast_RequiredFields_Title";
import LABEL_UL_DETT_UPDATE_STATUS_TITLE from "@salesforce/label/c.AQP_PC_UltDett_Toast_UpdateStatus_Title";
import LABEL_UL_DETT_ATECO_CONSISTENCY_TITLE from "@salesforce/label/c.AQP_PC_UltDett_Toast_AtecoConsistency_Title";
import LABEL_UL_DETT_PARENT_TICKET_SUCCESS from "@salesforce/label/c.AQP_PC_UltDett_Toast_ParentTicketRetrieved";
import LABEL_UL_DETT_SYSTEM_ERROR from "@salesforce/label/c.AQP_PC_UltDett_Toast_SystemError";
import LABEL_OPTION_NONE from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Option_None";
import LABEL_SECTION_TYPOLOGY from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Section_Typology";
import LABEL_FIELD_SERVICE_USE from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_ServiceUse";
import LABEL_FIELD_MODULES_NUMBER from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_ModulesNumber";
import LABEL_FIELD_DOMESTIC_USE_DETAIL from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_DomesticUseDetail";
import LABEL_FIELD_NON_DISCONNECTABLE from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_NonDisconnectable";
import LABEL_FIELD_NON_DISCONNECTABILITY_REASON from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_NonDisconnectabilityReason";
import LABEL_FIELD_ATECO_CODE from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_AtecoCode";
import LABEL_FIELD_SEARCH_ATECO_PLACEHOLDER from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_SearchAtecoPlaceholder";
import LABEL_FIELD_REALIZATION from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_Realization";
import LABEL_FIELD_BUILDING_PERMIT_NUMBER from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_BuildingPermitNumber";
import LABEL_FIELD_BUILDING_PERMIT_RELEASE_DATE from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_BuildingPermitReleaseDate";
import LABEL_FIELD_MUNICIPALITY_PERMIT from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_MunicipalityPermit";
import LABEL_SECTION_OWNERSHIP from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Section_Ownership";
import LABEL_FIELD_DECLARE_TO_BE from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_DeclareToBe";
import LABEL_FIELD_OTHER_TITLE from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_OtherTitle";
import LABEL_FIELD_SINCE_DATE from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_SinceDate";
import LABEL_SECTION_CADASTRAL_DATA from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Section_CadastralData";
import LABEL_FIELD_MUNICIPALITY from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_Municipality";
import LABEL_FIELD_MUNICIPALITY_CODE from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_MunicipalityCode";
import LABEL_FIELD_SEARCH_MUNICIPALITY_PLACEHOLDER from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_SearchMunicipalityPlaceholder";
import LABEL_FIELD_URBAN_SECTION from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_UrbanSection";
import LABEL_FIELD_MAP_SHEET from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_MapSheet";
import LABEL_FIELD_PARCEL from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_Parcel";
import LABEL_FIELD_PARCEL_SUBUNIT from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_ParcelSubunit";
import LABEL_FIELD_DISCHARGE_TYPE from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_DischargeType";
import LABEL_FIELD_BUILDING_TYPE from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_BuildingType";
import LABEL_SECTION_DIRECT_DEBIT from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Section_DirectDebit";
import LABEL_FIELD_BIC_SWIFT from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_BicSwift";
import LABEL_OPTION_DOMESTIC from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Option_Domestic";
import LABEL_OPTION_DOMESTIC_CONDOMINIUM from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Option_DomesticCondominium";
import LABEL_OPTION_DOMESTIC_NON_RESIDENT from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Option_DomesticNonResident";
import LABEL_VALIDATION_URBAN_SECTION_FORMAT from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Validation_UrbanSectionFormat";
import LABEL_VALIDATION_PARCEL_NUMERIC from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Validation_ParcelNumeric";
import LABEL_VALIDATION_MAP_SHEET_NUMERIC from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Validation_MapSheetNumeric";
import LABEL_VALIDATION_CADASTRAL_REASON_REQUIRED from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Validation_CadastralReasonRequired";
import LABEL_UPDATE_SUCCESS_PREFIX from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Update_SuccessPrefix";
import LABEL_ERROR_ATECO_NOT_COHERENT from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Error_AtecoNotCoherent";
import LABEL_UPDATE_IMHOFF_DOC_REQUIRED from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Update_ImhoffDocRequired";
import LABEL_UPDATE_AUA_DOC_REQUIRED from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Update_AuaDocRequired";
import LABEL_VALIDATION_ISSUE_DATE_NOT_FUTURE from "@salesforce/label/c.AQP_PC_Documenti_Validation_DataRilascio_NotFuture";
import LABEL_RECAP_IBAN from "@salesforce/label/c.AQP_PC_RecapIBAN";
import LABEL_FIELD_HAS_PARENT_CONNECTION_TICKET from "@salesforce/label/c.AQP_PC_NuovoAllaccio_UltDett_Field_HasParentConnectionTicket";
import LABEL_HELPTEXT_PARENT_TICKET from "@salesforce/label/c.AQP_PC_NA_Tkt_padre_help";
import LABEL_FIELD_PARENT_CONNECTION_TICKET_ID from "@salesforce/label/c.AQP_PC_NuovoAllaccio_UltDett_Field_ParentConnectionTicketId";
import LABEL_FIELD_SYSTEM_TYPE from "@salesforce/label/c.AQP_PC_NuovoAllaccio_UltDett_Field_SystemType";
import LABEL_SECTION_PROPERTY_REALIZATION from "@salesforce/label/c.AQP_PC_NuovoAllaccio_UltDett_Section_PropertyRealization";
import LABEL_FIELD_FAMILY_MEMBERS_COUNT from "@salesforce/label/c.AQP_PC_NuovoAllaccio_UltDett_Field_FamilyMembersCount";
import LABEL_FIELD_SANATORIA_REQUEST_NUMBER from "@salesforce/label/c.AQP_PC_NuovoAllaccio_UltDett_Field_SanatoriaRequestNumber";
import LABEL_FIELD_SANATORIA_DATE from "@salesforce/label/c.AQP_PC_NuovoAllaccio_UltDett_Field_SanatoriaDate";
import LABEL_FIELD_SANATORIA_PRESENTED_AT from "@salesforce/label/c.AQP_PC_NuovoAllaccio_UltDett_Field_SanatoriaPresentedAt";
import LABEL_FIELD_WALL_OWNERSHIP from "@salesforce/label/c.AQP_PC_NuovoAllaccio_UltDett_Field_WallOwnership";
import LABEL_TIPO_IMPIANTO_RASTRELLIERA_HELP from "@salesforce/label/c.AQP_PC_NuovoAllaccio_UltDett_TipoImpianto_RastrellieraHelp";
import LABEL_FIELD_NOT_CADASTRAL_REGISTERED from "@salesforce/label/c.AQP_PC_NuovoAllaccio_UltDett_Field_NotCadastralRegistered";
import LABEL_FIELD_NOT_CADASTRABLE from "@salesforce/label/c.AQP_PC_NuovoAllaccio_UltDett_Field_NotCadastrable";
import LABEL_SECTION_IMHOFF_AUTHORIZATION from "@salesforce/label/c.AQP_PC_NuovoAllaccio_UltDett_Section_ImhoffAuthorization";
import LABEL_FIELD_FROM_MUNICIPALITY from "@salesforce/label/c.AQP_PC_NuovoAllaccio_UltDett_Field_FromMunicipality";
import LABEL_FIELD_AUTHORIZATION_RELEASE_DATE from "@salesforce/label/c.AQP_PC_NuovoAllaccio_UltDett_Field_AuthorizationReleaseDate";
import LABEL_FIELD_AUTHORIZATION_NUMBER from "@salesforce/label/c.AQP_PC_NuovoAllaccio_UltDett_Field_AuthorizationNumber";
import LABEL_SECTION_INDUSTRIAL_DISCHARGE_AUTHORIZATION_AUA from "@salesforce/label/c.AQP_PC_NuovoAllaccio_UltDett_Section_IndustrialDischargeAuthorizationAua";
import LABEL_FIELD_AUA_AUTHORIZATION_NUMBER from "@salesforce/label/c.AQP_PC_NuovoAllaccio_UltDett_Field_AuaAuthorizationNumber";
import LABEL_FIELD_AUA_RELEASE_DATE from "@salesforce/label/c.AQP_PC_NuovoAllaccio_UltDett_Field_AuaReleaseDate";
import LABEL_SECTION_PRIVACY from "@salesforce/label/c.AQP_PC_NuovoAllaccio_UltDett_Section_Privacy";
import LABEL_FIELD_SENSITIVE_DATA from "@salesforce/label/c.AQP_PC_NuovoAllaccio_UltDett_Field_SensitiveData";
import LABEL_FIELD_PROMO from "@salesforce/label/c.AQP_PC_NuovoAllaccio_UltDett_Field_Promo";
import LABEL_VALIDATION_REQUIRED_SEARCH_AND_VALIDATE from "@salesforce/label/c.AQP_PC_NuovoAllaccio_UltDett_Validation_RequiredSearchAndValidate";
import LABEL_VALIDATION_REQUIRED_PARENT_CONNECTION_TICKET from "@salesforce/label/c.AQP_PC_NuovoAllaccio_UltDett_Validation_RequiredParentConnectionTicket";
import LABEL_VALIDATION_MODULES_NUMBER_INVALID from "@salesforce/label/c.AQP_PC_NuovoAllaccio_UltDett_Validation_ModulesNumber_Invalid";
import LABEL_VALIDATION_DISCHARGE_CHECKBOX_REQUIRED from "@salesforce/label/c.AQP_PC_NuovoAllaccio_UltDett_Validation_DischargeCheckbox_Required";
import LABEL_VALIDATION_MISSING_MOTIVAZIONE_DATI_CATASTALI from "@salesforce/label/c.AQP_PC_NuovoAllaccio_UltDett_Validation_MotivazioneCheckbox_Required";

export default class aQP_PC_NuovoAllaccio_UltDett extends LightningElement {
    @api recordId;
    showAllaccioPadre = false;
    allaccioPadre = "";

    labels = {
        errorSearchingConnTicket: LABEL_ERROR_SEARCHING_CONN_TICKET,
        fieldRequired: LABEL_FIELD_REQUIRED,
        loading: LABEL_LOADING,
        toastErrorTitle: LABEL_TOAST_ERROR_TITLE,
        requiredFieldsTitle: LABEL_UL_DETT_REQUIRED_FIELDS_TITLE,
        updateStatusTitle: LABEL_UL_DETT_UPDATE_STATUS_TITLE,
        atecoConsistencyTitle: LABEL_UL_DETT_ATECO_CONSISTENCY_TITLE,
        parentTicketRetrieved: LABEL_UL_DETT_PARENT_TICKET_SUCCESS,
        systemError: LABEL_UL_DETT_SYSTEM_ERROR,
        optionNone: LABEL_OPTION_NONE,
        sectionTypology: LABEL_SECTION_TYPOLOGY,
        fieldHasParentConnectionTicket: LABEL_FIELD_HAS_PARENT_CONNECTION_TICKET,
        helpTextParentTicket: LABEL_HELPTEXT_PARENT_TICKET,
        fieldParentConnectionTicketId: LABEL_FIELD_PARENT_CONNECTION_TICKET_ID,
        fieldSystemType: LABEL_FIELD_SYSTEM_TYPE,
        fieldServiceUse: LABEL_FIELD_SERVICE_USE,
        fieldModulesNumber: LABEL_FIELD_MODULES_NUMBER,
        fieldDomesticUseDetail: LABEL_FIELD_DOMESTIC_USE_DETAIL,
        fieldFamilyMembersCount: LABEL_FIELD_FAMILY_MEMBERS_COUNT,
        fieldNonDisconnectable: LABEL_FIELD_NON_DISCONNECTABLE,
        fieldNonDisconnectabilityReason: LABEL_FIELD_NON_DISCONNECTABILITY_REASON,
        fieldAtecoCode: LABEL_FIELD_ATECO_CODE,
        fieldSearchAtecoPlaceholder: LABEL_FIELD_SEARCH_ATECO_PLACEHOLDER,
        sectionPropertyRealization: LABEL_SECTION_PROPERTY_REALIZATION,
        fieldRealization: LABEL_FIELD_REALIZATION,
        fieldBuildingPermitNumber: LABEL_FIELD_BUILDING_PERMIT_NUMBER,
        fieldBuildingPermitReleaseDate: LABEL_FIELD_BUILDING_PERMIT_RELEASE_DATE,
        fieldMunicipalityPermit: LABEL_FIELD_MUNICIPALITY_PERMIT,
        fieldSanatoriaRequestNumber: LABEL_FIELD_SANATORIA_REQUEST_NUMBER,
        fieldSanatoriaDate: LABEL_FIELD_SANATORIA_DATE,
        fieldSanatoriaPresentedAt: LABEL_FIELD_SANATORIA_PRESENTED_AT,
        sectionOwnership: LABEL_SECTION_OWNERSHIP,
        fieldDeclareToBe: LABEL_FIELD_DECLARE_TO_BE,
        fieldOtherTitle: LABEL_FIELD_OTHER_TITLE,
        fieldSinceDate: LABEL_FIELD_SINCE_DATE,
        fieldWallOwnership: LABEL_FIELD_WALL_OWNERSHIP,
        sectionCadastralData: LABEL_SECTION_CADASTRAL_DATA,
        fieldNotCadastralRegistered: LABEL_FIELD_NOT_CADASTRAL_REGISTERED,
        fieldNotCadastrable: LABEL_FIELD_NOT_CADASTRABLE,
        fieldMunicipality: LABEL_FIELD_MUNICIPALITY,
        fieldSearchMunicipalityPlaceholder: LABEL_FIELD_SEARCH_MUNICIPALITY_PLACEHOLDER,
        fieldMunicipalityCode: LABEL_FIELD_MUNICIPALITY_CODE,
        fieldUrbanSection: LABEL_FIELD_URBAN_SECTION,
        fieldMapSheet: LABEL_FIELD_MAP_SHEET,
        fieldParcel: LABEL_FIELD_PARCEL,
        fieldParcelSubunit: LABEL_FIELD_PARCEL_SUBUNIT,
        fieldDischargeType: LABEL_FIELD_DISCHARGE_TYPE,
        fieldBuildingType: LABEL_FIELD_BUILDING_TYPE,
        sectionImhoffAuthorization: LABEL_SECTION_IMHOFF_AUTHORIZATION,
        fieldFromMunicipality: LABEL_FIELD_FROM_MUNICIPALITY,
        fieldAuthorizationReleaseDate: LABEL_FIELD_AUTHORIZATION_RELEASE_DATE,
        fieldAuthorizationNumber: LABEL_FIELD_AUTHORIZATION_NUMBER,
        sectionIndustrialDischargeAuthorizationAua: LABEL_SECTION_INDUSTRIAL_DISCHARGE_AUTHORIZATION_AUA,
        fieldAuaAuthorizationNumber: LABEL_FIELD_AUA_AUTHORIZATION_NUMBER,
        fieldAuaReleaseDate: LABEL_FIELD_AUA_RELEASE_DATE,
        sectionPrivacy: LABEL_SECTION_PRIVACY,
        fieldSensitiveData: LABEL_FIELD_SENSITIVE_DATA,
        fieldPromo: LABEL_FIELD_PROMO,
        sectionDirectDebit: LABEL_SECTION_DIRECT_DEBIT,
        fieldIban: LABEL_RECAP_IBAN,
        fieldBicSwift: LABEL_FIELD_BIC_SWIFT,
        optionDomestic: LABEL_OPTION_DOMESTIC,
        optionDomesticCondominium: LABEL_OPTION_DOMESTIC_CONDOMINIUM,
        optionDomesticNonResident: LABEL_OPTION_DOMESTIC_NON_RESIDENT,
        validationUrbanSectionFormat: LABEL_VALIDATION_URBAN_SECTION_FORMAT,
        validationParcelNumeric: LABEL_VALIDATION_PARCEL_NUMERIC,
        validationMapSheetNumeric: LABEL_VALIDATION_MAP_SHEET_NUMERIC,
        validationCadastralReasonRequired: LABEL_VALIDATION_CADASTRAL_REASON_REQUIRED,
        validationRequiredSearchAndValidate: LABEL_VALIDATION_REQUIRED_SEARCH_AND_VALIDATE,
        validationRequiredParentConnectionTicket: LABEL_VALIDATION_REQUIRED_PARENT_CONNECTION_TICKET,
        validationModulesNumberInvalid: LABEL_VALIDATION_MODULES_NUMBER_INVALID,
        validationDischargeCheckboxRequired: LABEL_VALIDATION_DISCHARGE_CHECKBOX_REQUIRED,
        validationMissingMotivazioneDatiCatastali: LABEL_VALIDATION_MISSING_MOTIVAZIONE_DATI_CATASTALI,
        updateSuccessPrefix: LABEL_UPDATE_SUCCESS_PREFIX,
        errorAtecoNotCoherent: LABEL_ERROR_ATECO_NOT_COHERENT,
        updateImhoffDocRequired: LABEL_UPDATE_IMHOFF_DOC_REQUIRED,
        updateAuaDocRequired: LABEL_UPDATE_AUA_DOC_REQUIRED,
        validationIssueDateNotFuture: LABEL_VALIDATION_ISSUE_DATE_NOT_FUTURE,
        tipoImpiantoRastrellieraHelp: LABEL_TIPO_IMPIANTO_RASTRELLIERA_HELP
    };

    @wire(getPicklistValues, { recordTypeId: "012000000000000AAA", fieldApiName: USO_SERVIZIO })
    getPicklistValuesForField1({ data, error }) {
        if (error) {
            console.error(error);
        } else if (data) {
            this.uso_servizioPicklistTemp.push({ attributes: null, label: this.labels.optionNone, validFor: [], value: "" });
            this.uso_servizioPicklistTemp = [...this.uso_servizioPicklistTemp, ...data.values];
        }
    }
    @wire(getPicklistValues, { recordTypeId: "012000000000000AAA", fieldApiName: USO_DOM })
    getPicklistValuesForField2({ data, error }) {
        if (error) {
            console.error(error);
        } else if (data) {
            this.uso_domPicklistTemp.push({ label: this.labels.optionNone, value: "" });
            this.uso_domPicklistTemp = [...this.uso_domPicklistTemp, ...data.values];
        }
    }
    @wire(getPicklistValues, { recordTypeId: "012000000000000AAA", fieldApiName: NON_DIS })
    getPicklistValuesForField3({ data, error }) {
        if (error) {
            console.error(error);
        } else if (data) {
            this.non_disPicklistTemp.push({ label: this.labels.optionNone, value: "" });
            this.non_disPicklistTemp = [...this.non_disPicklistTemp, ...data.values];
        }
    }
    @wire(getPicklistValues, { recordTypeId: "012000000000000AAA", fieldApiName: CAUSALE_DIS })
    getPicklistValuesForField4({ data, error }) {
        if (error) {
            console.error(error);
        } else if (data) {
            this.causale_disPicklistTemp.push({ label: this.labels.optionNone, value: "" });
            this.causale_disPicklistTemp = [...this.causale_disPicklistTemp, ...data.values];
        }
    }
    @wire(getPicklistValues, { recordTypeId: "012000000000000AAA", fieldApiName: TIPO_SCARICO })
    getPicklistValuesForField5({ data, error }) {
        if (error) {
            console.error(error);
        } else if (data) {
            this.tipo_scaricoPicklistTemp.push({ label: this.labels.optionNone, value: "" });
            this.tipo_scaricoPicklistTemp = [...this.tipo_scaricoPicklistTemp, ...data.values];
        }
    }
    @wire(getPicklistValues, { recordTypeId: "012000000000000AAA", fieldApiName: TIPO_SOMM })
    getPicklistValuesForField6({ data, error }) {
        if (error) {
            console.error(error);
        } else if (data) {
            this.tipo_somm.push({ label: this.labels.optionNone, value: "" });
            this.tipo_somm = [...this.tipo_somm, ...data.values];
        }
    }

    @wire(getPicklistValues, { recordTypeId: "012000000000000AAA", fieldApiName: REALIZZ })
    getPicklistValuesForField7({ data, error }) {
        if (error) {
            console.error(error);
        } else if (data) {
            this.realizzazionePicklistTemp.push({ label: this.labels.optionNone, value: "" });
            this.realizzazionePicklistTemp = [...this.realizzazionePicklistTemp, ...data.values];
        }
    }
    @wire(getPicklistValues, { recordTypeId: "012000000000000AAA", fieldApiName: DI_ESSERE })
    getPicklistValuesForField8({ data, error }) {
        if (error) {
            console.error(error);
        } else if (data) {
            this.diEsserePicklistTemp.push({ label: this.labels.optionNone, value: "" });
            this.diEsserePicklistTemp = [...this.diEsserePicklistTemp, ...data.values];
        }
    }
    @wire(getPicklistValues, { recordTypeId: "012000000000000AAA", fieldApiName: DESC_TIPO_IMPIANTO })
    getPicklistValuesForField9({ data, error }) {
        if (error) {
            console.error(error);
        } else if (data) {
            this.descTipoImpiantoPicklistTemp.push({ label: this.labels.optionNone, value: "" });
            this.descTipoImpiantoPicklistTemp = [...this.descTipoImpiantoPicklistTemp, ...data.values];
        }
    }

    @wire(getPicklistValues, { recordTypeId: "012000000000000AAA", fieldApiName: PROP_MURO })
    getPicklistValuesForField10({ data, error }) {
        if (error) {
            console.error(error);
        } else if (data) {
            this.propMuroPicklistTemp.push({ label: this.labels.optionNone, value: "" });
            this.propMuroPicklistTemp = [...this.propMuroPicklistTemp, ...data.values];
        }
    }

    @wire(getPicklistValues, { recordTypeId: "012000000000000AAA", fieldApiName: TIPO_EDIFICIO })
    getPicklistValuesForField11({ data, error }) {
        if (error) {
            console.error(error);
        } else if (data) {
            this.tipoEdificioPicklistTemp.push({ label: this.labels.optionNone, value: "" });
            this.tipoEdificioPicklistTemp = [...this.tipoEdificioPicklistTemp, ...data.values];
        }
    }

    @wire(getPicklistValues, { recordTypeId: "012000000000000AAA", fieldApiName: DATI_SENS })
    getPicklistValuesForField12({ data, error }) {
        if (error) {
            console.error(error);
        } else if (data) {
            this.datiSensibiliPicklistTemp.push({ label: this.labels.optionNone, value: "" });
            this.datiSensibiliPicklistTemp = [...this.datiSensibiliPicklistTemp, ...data.values];
        }
    }

    @wire(getPicklistValues, { recordTypeId: "012000000000000AAA", fieldApiName: PROMO })
    getPicklistValuesForField13({ data, error }) {
        if (error) {
            console.error(error);
        } else if (data) {
            this.promoPicklistTemp.push({ label: this.labels.optionNone, value: "" });
            this.promoPicklistTemp = [...this.promoPicklistTemp, ...data.values];
        }
    }
    @api ulterioriDettagliRecord = false;
    @api isDisable = false;
    @api isDisableServizio = false;
    showDettaglioDom = false;
    showAteco = false;
    showCausaliDis = false;
    editableDis = true;
    showTipoScarico = false;
    flagletteraAT = false;
    flagletteraAB = false;
    flagScarico = false;
    isDisableNuovoAllaccio = false;
    showNumComp = false;
    isDisableInnSenzaPrev = false;
    showDocAgg = false;
    idAteco = "";
    uso_servizioPicklist = [];
    uso_domPicklist = [];
    non_disPicklist = [];
    causale_disPicklist = [];
    tipo_scaricoPicklist = [];
    tipo_somm = [];
    showSpinner = false;

    promoPicklistTemp = [];
    datiSensibiliPicklistTemp = [];
    tipoEdificioPicklistTemp = [];
    propMuroPicklistTemp = [];
    descTipoImpiantoPicklistTemp = [];
    uso_servizioPicklistTemp = [];
    uso_domPicklistTemp = [];
    non_disPicklistTemp = [];
    causale_disPicklistTemp = [];
    tipo_scaricoPicklistTemp = [];
    realizzazionePicklistTemp = [];
    diEsserePicklistTemp = [];
    tipoImpiantoAllow = ["IDSE", "IISE", "IDMP", "IDMA", "IIMA", "IIMP", "FOAL"];

    listaValoriCausaliCommerciale = [];
    configDisalim = {};
    userType;

    @api autorizzazioneAuaObbligatoria = false;

    @api getDataForVoltura() {
        // Data Richiesta: 20260402 - 20260402_Dettaglio_ISSUE_02042026.md - Item 21
        this.sanitizeHiddenPropertyFields();
        return this.ulterioriDettagliRecord;
    }

    // Data Richiesta: 20260402 - 20260402_Dettaglio_ISSUE_02042026.md - Item 29
    get todayDate() {
        return new Date().toISOString().split("T")[0];
    }

    // Data Richiesta: 20260402 - 20260402_Dettaglio_ISSUE_02042026.md - Item 21
    sanitizeHiddenPropertyFields() {
        this.ulterioriDettagliRecord.AQP_Dichiarazione_muro_del_contatore__c = null;
        this.ulterioriDettagliRecord.AQP_Tipo_Edificio__c = null;
    }

    // Data Richiesta: 20260402 - 20260402_Dettaglio_ISSUE_02042026.md - Item 29
    shouldRequireImhoff() {
        const arrayImpiantoFossaIMHOFF = ["IDMA", "IDSM", "IDSE", "IDMP", "IDDV"];
        const arrayUsoFossaIMHOFF = ["090_ANTINCENDIO_CM", "080_OCCASIONALE", "040_PUBBLICO_GIORN"];

        return arrayImpiantoFossaIMHOFF.includes(this.ulterioriDettagliRecord?.AQP_Desc_Tipo_Impianto__c) && !arrayUsoFossaIMHOFF.includes(this.ulterioriDettagliRecord?.AQP_Uso_Servizio_Dipendente__c);
    }

    async getContactInformation(event) {
        const res = await getContactInfo();
        if (res) {
            if (res.AQP_Key_WEB__c.indexOf("AQP_Persona_Fisica_WEB") >= 0) {
                this.userType = "PRIVATO";
            } else if (res.AQP_Key_WEB__c.indexOf("AQP_Impresa_WEB") >= 0) {
                this.userType = "IMPRESA";
            } else if (res.AQP_Key_WEB__c.indexOf("AQP_PA_WEB") >= 0) {
                this.userType = "PA";
            } else {
                this.userType = "CONDOMINIO";
            }
        }
    }

    getShowAltro = false;
    getShowIMHOFF = false;
    getShowAUA = false;
    getShowConcessioni = false;
    getShowSanatoria = false;
    getShowDatiCatastali = false;
    setVisibilita() {
        if (this.ulterioriDettagliRecord?.AQP_Di_essere__c === 3 || this.ulterioriDettagliRecord?.AQP_Di_essere__c === "3") {
            this.getShowAltro = true;
        } else {
            this.getShowAltro = false;
        }

        if (this.shouldRequireImhoff()) {
            this.getShowIMHOFF = true;

            setTimeout(() => {
                this.template.querySelector("[data-id='codComuneAutorizzazione']").callSearch(this.ulterioriDettagliRecord.AQP_Dal_Comune__c);
            }, 200);
        } else {
            this.getShowIMHOFF = false;
        }

        if (this.flagScarico && this.ulterioriDettagliRecord?.AQP_Tipo_di_scarico__c == "AT_RFIND") {
            this.getShowAUA = true;
        } else {
            this.getShowAUA = false;
        }

        if (this.ulterioriDettagliRecord.AQP_Immobile__c == "1" || this.ulterioriDettagliRecord.AQP_Immobile__c == "2") {
            this.getShowConcessioni = true;
        } else {
            this.getShowConcessioni = false;
        }

        if (this.ulterioriDettagliRecord.AQP_Immobile__c == "4") {
            this.getShowSanatoria = true;
        } else {
            this.getShowSanatoria = false;
        }

        if (this.template.querySelector('[data-id="AQP_Non_Accatastato__c"]').checked || this.template.querySelector('[data-id="AQP_Non_Accatastabile__c"]').checked) {
            this.ulterioriDettagliRecord.AQP_Comune__c = "";
            this.getShowDatiCatastali = false;
        } else {
            this.getShowDatiCatastali = true;

            setTimeout(() => {
                this.template.querySelector("[data-id='codComune']").callSearch(this.ulterioriDettagliRecord.AQP_Comune__c);
            }, 200);
        }
    }

    showCheckAssimilabile;
    textCheckAssimilabile;
    checkedCheckAssimilabile;
    showCheckIndustriale;
    textCheckIndustriale;
    checkedCheckIndustriale;

    async connectedCallback(event) {
        this.showSpinner = true;
        await this.getContactInformation(event);

        this.initConfigDisalimentabilita();
        const result = await getUlterioriDettagli({ caseId: this.recordId });
        console.log(result);
        this.ulterioriDettagliRecord = result;
        this.scaricoTemp = this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c;
        if (this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c == "010_DOMESTICO") {
            this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c = this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c;
        }
        this.ulterioriDettagliRecord.AQP_Sezione_urbana__c = "U";
        this.initDisalimentabilita();
        this.initTipoScarico();
        this.initUsoServizio();
        this.evaluateUsoServizioState();
        getAtecoDesc({ recordId: this.ulterioriDettagliRecord.AQP_Codice_Ateco__c })
            .then((res) => {
                this.ulterioriDettagliRecord.AQP_Descrizione__c = res.AQP_Descrizione__c;
                this.ulterioriDettagliRecord.AQP_Documenti_Aggiuntivi__c = res.AQP_Documenti_Aggiuntivi__c;
                this.listaValoriCausaliCommerciale = res.AQP_Valori_Causali_non_Disalimentabilita__c != undefined ? res.AQP_Valori_Causali_non_Disalimentabilita__c.split(";") : [];
                this.flagletteraAT = res.AQP_Lettera_Categoria_Attivita_AT__c != undefined;
                this.flagletteraAB = res.AQP_Lettera_Categoria_Attivit_AB__c != undefined;
                this.flagScarico = res.AQP_Scarico_da_Autorizzare__c;
                this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c = res.AQP_Uso_del_servizio__c;
                this.ulterioriDettagliRecord.AQP_Uso_Servizio__c = res.AQP_Uso_del_servizio__c;
                this.initTipoScarico();
                this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c = this.scaricoTemp;
                if (this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c != null) {
                    this.showTipoScarico = true;
                }
                this.showCheckAssimilabile = res.AQP_Testo_checkbox_AssimilabileDomestico__c != undefined;
                this.showCheckIndustriale = res.AQP_Testo_checkbox_Industriale__c != undefined;
                this.textCheckAssimilabile = res.AQP_Testo_checkbox_AssimilabileDomestico__c;
                this.textCheckIndustriale = res.AQP_Testo_checkbox_Industriale__c;

                setTimeout(() => {
                    if (this.showCheckIndustriale) {
                        this.template.querySelector("[data-id='checkIndustiale']").checked = false;
                        this.checkedCheckIndustriale = false;
                    }
                    if (this.showCheckAssimilabile) {
                        this.checkedCheckAssimilabile = false;
                        this.template.querySelector("[data-id='checkAssimilabile']").checked = false;
                    }
                }, 200);
                this.initConfigDisalimentabilita();
                setTimeout(() => {
                    this.template.querySelector("[data-id='codAteco']").callSearch(this.ulterioriDettagliRecord.AQP_Codice_Ateco__c);
                }, 200);
                this.gestioneTipoScarico();
            })
            .catch((error) => {
                console.error("Errore: ", error);
                this.showSpinner = false;
            });
        getComuneCod({ recordId: this.ulterioriDettagliRecord.AQP_Comune__c })
            .then((res) => {
                this.ulterioriDettagliRecord.AQP_Codice__c = res.AQP_CODICE_COMUNE__c;

                setTimeout(() => {
                    this.template.querySelector("[data-id='codComune']").callSearch(this.ulterioriDettagliRecord.AQP_Comune__c);
                    this.template.querySelector("[data-id='codComuneConc']").callSearch(this.ulterioriDettagliRecord.AQP_ComuneConcessione__c);
                    this.template.querySelector("[data-id='codComuneAutorizzazione']").callSearch(this.ulterioriDettagliRecord.AQP_Dal_Comune__c);
                }, 200);
            })
            .catch((error) => {
                console.error("Errore: ", error);
                this.showSpinner = false;
            });

        if (result.AQP_Case__r?.Parent?.AQP_TICKET_ID__c != undefined) {
            const checkboxTicketPadre = this.template.querySelector("[data-id='checkTicketPadre']");
            checkboxTicketPadre.checked = true;
            this.showAllaccioPadre = true;
            setTimeout(() => {
                const ricercaCaseInputCmp = this.template.querySelector("[data-id='AllaccioPadre']");
                ricercaCaseInputCmp.value = result.AQP_Case__r?.Parent?.AQP_TICKET_ID__c;
                this.checkAllaccioPadre();
            }, 200);
        }
        this.uso_domPicklist = this.uso_domPicklistTemp;
        this.non_disPicklist = this.non_disPicklistTemp;
        this.causale_disPicklist = this.causale_disPicklistTemp;
        this.tipo_scaricoPicklist = this.tipo_scaricoPicklistTemp;
        if (this.ulterioriDettagliRecord.AQP_Case__r.AQP_Processo__c == "NuovoAllaccio") {
            this.ulterioriDettagliRecord.AQP_Tipo_Richiesta__c = "Nuovo Allaccio";
            this.ulterioriDettagliRecord.AQP_Impianto__c = "0";
            this.isDisableNuovoAllaccio = true;
        }
        if (this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c == "010_DOMESTICO" || this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c == "012_DOMESTICO_COND") {
            this.showNumComp = true;
        } else {
            this.showNumComp = false;
        }
        this.initModuli();
        setTimeout(() => {
            const labelMap = {
                "IISE": "Impianto integrato - Acqua e Fogna",
                "IDSE": "Impianto idrico - Solo Acqua",
                "IIMP": "Rastrelliera - Contatore principale acqua e fogna",
                "IIMA": "Rastrelliera - Contatore aggiuntivo acqua e fogna",
                "IDMP": "Rastrelliera - Contatore principale acqua",
                "IDMA": "Rastrelliera - Contatore aggiuntivo acqua",
                "FOAL": "Fogna con fonte idrica privata (es. pozzo o cisterna)"
            };
            const orderedValues = ["IISE", "IDSE", "IIMP", "IIMA", "IDMP", "IDMA", "FOAL"];
            const sourceMap = {};
            for (var imp of this.descTipoImpiantoPicklistTemp) {
                sourceMap[imp.value] = imp;
            }
            var desctipoimpTemp = [];
            if (sourceMap[""]) {
                desctipoimpTemp.push(JSON.parse(JSON.stringify(sourceMap[""])));
            }
            for (var val of orderedValues) {
                if (sourceMap[val]) {
                    var tempDesc = JSON.parse(JSON.stringify(sourceMap[val]));
                    tempDesc.label = labelMap[val];
                    desctipoimpTemp.push(tempDesc);
                }
            }
            this.descTipoImpiantoPicklistTemp = desctipoimpTemp;
            this.template.querySelector('[data-id="AQP_Desc_Tipo_Impianto__c"]').options = this.descTipoImpiantoPicklistTemp;
            //DEFAULT VALUE
            var picklistTemp = this.template.querySelector('[data-id="AQP_Tipo_di_scarico__c"]');
            if (picklistTemp) {
                picklistTemp.value = "";
                if (this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c) picklistTemp.value = this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c;
            }
            picklistTemp = this.template.querySelector('[data-id="AQP_Uso_Servizio_Dipendente__c"]');
            if (picklistTemp) {
                picklistTemp.value = "";
                if (this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c) picklistTemp.value = this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c;
            }
            picklistTemp = this.template.querySelector('[data-id="AQP_Dettaglio_Uso_Domestico__c"]');
            if (picklistTemp) {
                picklistTemp.value = "";
                if (this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c) picklistTemp.value = this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c;
            }
            picklistTemp = this.template.querySelector('[data-id="AQP_Non_Disalimentabile__c"]');
            if (picklistTemp) {
                picklistTemp.value = "";
                if (this.ulterioriDettagliRecord.AQP_Non_Disalimentabile__c) picklistTemp.value = this.ulterioriDettagliRecord.AQP_Non_Disalimentabile__c;
            }
            picklistTemp = this.template.querySelector('[data-id="AQP_Causale_Non_disalimentabilita__c"]');
            if (picklistTemp) {
                picklistTemp.value = "";
                if (this.ulterioriDettagliRecord.AQP_Causale_Non_disalimentabilita__c) picklistTemp.value = this.ulterioriDettagliRecord.AQP_Causale_Non_disalimentabilita__c;
            }
            picklistTemp = this.template.querySelector('[data-id="AQP_Immobile__c"]');
            if (picklistTemp) {
                picklistTemp.value = "";
                if (this.ulterioriDettagliRecord.AQP_Immobile__c) picklistTemp.value = this.ulterioriDettagliRecord.AQP_Immobile__c;
            }
            picklistTemp = this.template.querySelector('[data-id="AQP_Desc_Tipo_Impianto__c"]');
            if (picklistTemp) {
                picklistTemp.value = "";
                if (this.ulterioriDettagliRecord.AQP_Desc_Tipo_Impianto__c) picklistTemp.value = this.ulterioriDettagliRecord.AQP_Desc_Tipo_Impianto__c;
            }

            picklistTemp = this.template.querySelector('[data-id="AQP_Dichiarazione_muro_del_contatore__c"]');
            if (picklistTemp) {
                picklistTemp.value = "";
                if (this.ulterioriDettagliRecord.AQP_Dichiarazione_muro_del_contatore__c) picklistTemp.value = this.ulterioriDettagliRecord.AQP_Dichiarazione_muro_del_contatore__c;
            }
            this.showSpinner = false;
        }, 1000);

        setTimeout(() => {
            this.setVisibilita();
        }, 500);
    }

    initConfigCausali(init) {
        if (this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c != undefined) {
            var objConfig = {};
            var us = this.ulterioriDettagliRecord;
            if (us.AQP_Uso_Servizio_Dipendente__c == "012_DOMESTICO_COND" || us.AQP_Uso_Servizio_Dipendente__c == "011_DOMESTICO_NR" || us.AQP_Uso_Servizio_Dipendente__c == "010_DOMESTICO") {
                objConfig = this.configDisalim["Domestico"];
                this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c = "Domestico";
            } else {
                objConfig = this.configDisalim[this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c];
            }
            this.editableDis = !objConfig.editabile;
            if (this.isEmpty(this.ulterioriDettagliRecord.AQP_Non_Disalimentabile__c)) this.ulterioriDettagliRecord.AQP_Non_Disalimentabile__c = objConfig.default;
            this.initDisalimentabilita();
            if (objConfig.listaValori == "*") {
                this.causale_disPicklist = this.causale_disPicklistTemp;
            } else if (objConfig.listaValori == "ATECO") {
                var allowItem = this.listaValoriCausaliCommerciale;
                if (allowItem.length == 0) {
                    this.editableDis = true;
                    if (this.isEmpty(this.ulterioriDettagliRecord.AQP_Non_Disalimentabile__c)) {
                        this.ulterioriDettagliRecord.AQP_Non_Disalimentabile__c = "NO";
                    }
                }
                this.causale_disPicklist = [];
                for (var x of this.causale_disPicklistTemp) {
                    if (allowItem.indexOf(x.value) >= 0 || allowItem.indexOf(x.label) >= 0) {
                        this.causale_disPicklist.push(x);
                    }
                }
            } else if (objConfig.listaValori.length > 0) {
                var allowItem = objConfig.listaValori;
                this.causale_disPicklist = [];
                this.causale_disPicklist.push({ label: this.labels.optionNone, value: "" });
                for (var x of this.causale_disPicklistTemp) {
                    if (allowItem.indexOf(x.value) >= 0 || allowItem.indexOf(x.label) >= 0) {
                        this.causale_disPicklist.push(x);
                    }
                }
            }
            if (this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c == undefined) {
                this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c = objConfig.defaultScarico;
            }
            if (objConfig.listaValoriScarico == "") {
                //this.showTipoScarico = false;
            } else if (objConfig.listaValoriScarico == "ATECO") {
                //this.showTipoScarico = true;
                if (this.isEmpty(this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c)) this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c = objConfig.defaultScarico;
                this.tipo_scaricoPicklist = [];
                this.tipo_scaricoPicklist.push({ label: this.labels.optionNone, value: "" });
                var allowItem = ["AT_RFIND"];
                if (this.flagletteraAB) {
                    allowItem.push("AT_RFADM");
                }
                if (this.flagletteraAT) {
                    allowItem.push("AT_RFTDM");
                }
                for (var x of this.tipo_scaricoPicklistTemp) {
                    if (allowItem.indexOf(x.value) >= 0) {
                        this.tipo_scaricoPicklist.push(x);
                    }
                }
            } else if (objConfig.listaValoriScarico.length > 0) {
                if (this.isEmpty(this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c)) this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c = objConfig.defaultScarico;
                //this.showTipoScarico = true;
                var allowItem = objConfig.listaValoriScarico;
                this.tipo_scaricoPicklist = [];
                this.tipo_scaricoPicklist.push({ label: this.labels.optionNone, value: "" });
                for (var x of this.tipo_scaricoPicklistTemp) {
                    if (allowItem.indexOf(x.value) >= 0) {
                        this.tipo_scaricoPicklist.push(x);
                    }
                }
            }
            if (this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c == "AT_RFADM" && this.showTipoScarico) {
                this.showDocAgg = true;
            } else {
                this.showDocAgg = false;
            }
        }
    }

    initUsoServizio() {
        for (var us of this.uso_servizioPicklistTemp) {
            if (us.value != "012_DOMESTICO_COND" && us.value != "011_DOMESTICO_NR" && us.value != "010_DOMESTICO") {
                this.uso_servizioPicklist.push({ label: us.label, value: us.value });
            }
        }
        this.uso_servizioPicklist.push({ label: this.labels.optionDomestic, value: "Domestico" });
        if (this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c == "Domestico") {
            this.showDettaglioDom = true;
        } else {
            this.showDettaglioDom = false;
        }
        var temp_usoPicklist = [];
        for (var uso of this.uso_servizioPicklist) {
            if (this.userType == "PRIVATO") {
                if (uso.value == "Domestico" || uso.value == "") {
                    temp_usoPicklist.push(uso);
                }
            } else if (this.userType == "IMPRESA") {
                if (uso.value == "030_INDUSTRIALE" || uso.value == "020_COMMERCIALE" || uso.value == "") {
                    temp_usoPicklist.push(uso);
                }
            } else if (this.userType == "PA") {
                if (uso.value == "050_PUBBLICO_ANNUO" || uso.value == "040_PUBBLICO_GIORN" || uso.value == "") {
                    temp_usoPicklist.push(uso);
                }
            } else {
                if (uso.value == "Domestico" || uso.value == "") {
                    temp_usoPicklist.push(uso);
                }
            }
        }
        this.uso_servizioPicklist = temp_usoPicklist;
        // Data Richiesta: 20260409 - 20260409_Dettaglio_ISSUE_09042026.md - Item 63
        if (this.ulterioriDettagliRecord.AQP_Uso_Servizio__c == "030_INDUSTRIALE" || this.ulterioriDettagliRecord.AQP_Uso_Servizio__c == "020_COMMERCIALE" || this.userType == "PA") {
            this.showAteco = true;
        } else {
            this.showAteco = false;
        }
        this.initConfigCausali();
    }

    initModuli() {
        if (this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c == "Domestico") {
            var arrayCharAt = ["0", "1", "8", "9"];
            if (this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c > 8) {
                this.uso_domPicklist = [{ label: this.labels.optionDomesticCondominium, value: "012_DOMESTICO_COND" }];
                this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c = "012_DOMESTICO_COND";
            } else if (this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c <= 8 && this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c >= 2 && this.ulterioriDettagliRecord.AQP_Case__r.Account.AQP_Codice_Fiscale__c != null && arrayCharAt.indexOf(this.ulterioriDettagliRecord.AQP_Case__r.Account.AQP_Codice_Fiscale__c.charAt(0)) >= 0) {
                this.uso_domPicklist = [{ label: this.labels.optionDomesticCondominium, value: "012_DOMESTICO_COND" }];
                this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c = "012_DOMESTICO_COND";
            } else if (this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c <= 8 && this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c >= 2) {
                this.uso_domPicklist = [
                    { label: this.labels.optionDomestic, value: "010_DOMESTICO" },
                    { label: this.labels.optionDomesticNonResident, value: "011_DOMESTICO_NR" }
                ];
                if (this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c != "010_DOMESTICO" && this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c != "011_DOMESTICO_NR") this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c = "010_DOMESTICO";
            } else if (this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c == 1) {
                this.uso_domPicklist = [
                    { label: this.labels.optionDomestic, value: "010_DOMESTICO" },
                    { label: this.labels.optionDomesticNonResident, value: "011_DOMESTICO_NR" }
                ];
                if (this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c != "010_DOMESTICO" && this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c != "011_DOMESTICO_NR") this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c = "010_DOMESTICO";
            } else {
                this.uso_domPicklist = [];
            }
            setTimeout(() => {
                var picklistTemp = this.template.querySelector('[data-id="AQP_Dettaglio_Uso_Domestico__c"]');
                if (picklistTemp) {
                    picklistTemp.value = "";
                    if (this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c) picklistTemp.value = this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c;
                }
            }, 200);
        }
    }

    initDisalimentabilita() {
        if (this.ulterioriDettagliRecord.AQP_Non_Disalimentabile__c == "SI") {
            this.showCausaliDis = true;
        } else {
            this.showCausaliDis = false;
            //this.ulterioriDettagliRecord.AQP_Causale_Non_disalimentabilita__c = "";
        }
    }

    initTipoScarico() {
        var tipoImpiantoAllow = ["FOAL", "IIMA", "IIMP", "IISE", "IIDV", "IIDV", "IISM"];
        if (tipoImpiantoAllow.indexOf(this.ulterioriDettagliRecord.AQP_Desc_Tipo_Impianto__c) >= 0) {
            this.showTipoScarico = true;
        } else {
            this.showTipoScarico = false;
        }

        this.getDependentOptions("AQP_Ulteriori_Dettagli__c", "AQP_Desc_Tipo_Impianto__c", "AQP_Uso_Servizio_Dipendente__c", this.ulterioriDettagliRecord.AQP_Desc_Tipo_Impianto__c);
        this.initConfigCausali();
    }

    initConfigDisalimentabilita() {
        var objConfig = {};
        objConfig["Domestico"] = {};
        objConfig["Domestico"].default = "NO";
        objConfig["Domestico"].editabile = false;
        objConfig["Domestico"].listaValori = [];
        objConfig["Domestico"].defaultScarico = "AT_RFDOM";
        objConfig["Domestico"].listaValoriScarico = ["AT_RFDOM"];

        objConfig["NULL"] = {};
        objConfig["NULL"].default = "NO";
        objConfig["NULL"].editabile = false;
        objConfig["NULL"].listaValori = [];
        objConfig["NULL"].defaultScarico = "";
        objConfig["NULL"].listaValoriScarico = [];

        objConfig["030_INDUSTRIALE"] = {};
        objConfig["030_INDUSTRIALE"].default = "NO";
        objConfig["030_INDUSTRIALE"].editabile = false;
        objConfig["030_INDUSTRIALE"].listaValori = [];
        if (this.flagScarico) {
            objConfig["030_INDUSTRIALE"].defaultScarico = "AT_RFIND";
        } else if (this.flagletteraAB) {
            objConfig["030_INDUSTRIALE"].defaultScarico = "AT_RFADM";
        } else if (this.flagletteraAT) {
            objConfig["030_INDUSTRIALE"].defaultScarico = "AT_RFTDM";
        }
        objConfig["030_INDUSTRIALE"].listaValoriScarico = "ATECO";

        objConfig["050_PUBBLICO_ANNUO"] = {};
        objConfig["050_PUBBLICO_ANNUO"].default = "SI";
        objConfig["050_PUBBLICO_ANNUO"].editabile = true;
        objConfig["050_PUBBLICO_ANNUO"].listaValori = ["e", "a", "d", "b", "c", "f"];
        objConfig["050_PUBBLICO_ANNUO"].defaultScarico = "AT_RFDOM";
        objConfig["050_PUBBLICO_ANNUO"].listaValoriScarico = ["AT_RFADM", "AT_RFTDM", "AT_RFIND", "AT_RFDOM"];

        objConfig["040_PUBBLICO_GIORN"] = {};
        objConfig["040_PUBBLICO_GIORN"].default = "SI";
        objConfig["040_PUBBLICO_GIORN"].editabile = true;
        objConfig["040_PUBBLICO_GIORN"].listaValori = ["f", "g"];
        objConfig["040_PUBBLICO_GIORN"].defaultScarico = "AT_RFDOM";
        objConfig["040_PUBBLICO_GIORN"].listaValoriScarico = ["AT_RFADM", "AT_RFTDM", "AT_RFIND", "AT_RFDOM"];

        objConfig["080_OCCASIONALE"] = {};
        objConfig["080_OCCASIONALE"].default = "NO";
        objConfig["080_OCCASIONALE"].editabile = true;
        objConfig["080_OCCASIONALE"].listaValori = "*";
        objConfig["080_OCCASIONALE"].defaultScarico = "AT_RFADM";
        objConfig["080_OCCASIONALE"].listaValoriScarico = ["AT_RFTDM", "AT_RFDOM", "AT_RFADM"];

        objConfig["020_COMMERCIALE"] = {};
        objConfig["020_COMMERCIALE"].default = "NO";
        objConfig["020_COMMERCIALE"].editabile = true;
        objConfig["020_COMMERCIALE"].listaValori = "ATECO";
        if (this.flagScarico) {
            objConfig["020_COMMERCIALE"].defaultScarico = "AT_RFIND";
        } else if (this.flagletteraAB) {
            objConfig["020_COMMERCIALE"].defaultScarico = "AT_RFADM";
        } else if (this.flagletteraAT) {
            objConfig["020_COMMERCIALE"].defaultScarico = "AT_RFTDM";
        }
        objConfig["020_COMMERCIALE"].listaValoriScarico = "ATECO";

        objConfig["090_ANTINCENDIO_CM"] = {};
        objConfig["090_ANTINCENDIO_CM"].default = "SI";
        objConfig["090_ANTINCENDIO_CM"].editabile = false;
        objConfig["090_ANTINCENDIO_CM"].listaValori = ["g"];
        objConfig["090_ANTINCENDIO_CM"].defaultScarico = "";
        objConfig["090_ANTINCENDIO_CM"].listaValoriScarico = "";

        objConfig["140_FONTE_ALTER"] = {};
        objConfig["140_FONTE_ALTER"].default = "SI";
        objConfig["140_FONTE_ALTER"].editabile = true;
        objConfig["140_FONTE_ALTER"].listaValori = ["h"];
        objConfig["140_FONTE_ALTER"].defaultScarico = "AT_RFDOM";
        objConfig["140_FONTE_ALTER"].listaValoriScarico = ["AT_RFADM", "AT_RFTDM", "AT_RFIND", "AT_RFDOM"];

        objConfig["120_GRATUITO"] = {};
        objConfig["120_GRATUITO"].default = "SI";
        objConfig["120_GRATUITO"].editabile = true;
        objConfig["120_GRATUITO"].listaValori = "*";
        objConfig["120_GRATUITO"].defaultScarico = "AT_RFDOM";
        objConfig["120_GRATUITO"].listaValoriScarico = ["AT_RFADM", "AT_RFTDM", "AT_RFIND", "AT_RFDOM"];

        this.configDisalim = objConfig;
    }

    changeComune(valueComune) {
        var value = valueComune;
        this.ulterioriDettagliRecord.AQP_Comune__c = value;
        if (value) {
            getComuneCod({ recordId: value })
                .then((res) => {
                    this.ulterioriDettagliRecord.AQP_Codice__c = res.AQP_CODICE_COMUNE__c;

                    var codInp = this.template.querySelector('[data-id="AQP_Codice__c"]');
                    codInp.value = res.AQP_CODICE_COMUNE__c;
                })
                .catch((error) => {
                    console.error("Errore: ", error);
                    this.showSpinner = false;
                });
        } else {
            this.ulterioriDettagliRecord.AQP_Codice__c = "";
            this.ulterioriDettagliRecord.AQP_Comune__c = "";
        }
    }

    getDependentOptions(objName, ctrlFieldName, depFieldName, valueSelected) {
        let dependentOptions = [];
        getFieldDependencies({ objectName: objName, controllingField: ctrlFieldName, dependentField: depFieldName })
            .then((res) => {
                let depList = [];
                res.forEach((elCtrl) => {
                    if (elCtrl.label === valueSelected) {
                        depList = elCtrl.depItemList;
                    }
                });
                dependentOptions.push({ label: this.labels.optionNone, value: "" });
                var flagDom = false;
                depList.forEach((elDep) => {
                    if (elDep.value != "012_DOMESTICO_COND" && elDep.value != "011_DOMESTICO_NR" && elDep.value != "010_DOMESTICO") {
                        dependentOptions.push({
                            label: elDep.label,
                            value: elDep.value
                        });
                    } else {
                        flagDom = true;
                    }
                });
                if (flagDom) {
                    dependentOptions.push({ label: this.labels.optionDomestic, value: "Domestico" });
                }
                console.log(JSON.stringify(dependentOptions));
                if (this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c == undefined) {
                    this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c = "";
                }
                this.uso_servizioPicklist = dependentOptions;
                var temp_usoPicklist = [];
                for (var uso of this.uso_servizioPicklist) {
                    if (this.userType == "PRIVATO") {
                        if (uso.value == "Domestico" || uso.value == "") {
                            temp_usoPicklist.push(uso);
                        }
                    } else if (this.userType == "IMPRESA") {
                        if (uso.value == "030_INDUSTRIALE" || uso.value == "020_COMMERCIALE" || uso.value == "") {
                            temp_usoPicklist.push(uso);
                        }
                    } else if (this.userType == "PA") {
                        if (uso.value == "050_PUBBLICO_ANNUO" || uso.value == "040_PUBBLICO_GIORN" || uso.value == "") {
                            temp_usoPicklist.push(uso);
                        }
                    } else {
                        if (uso.value == "Domestico" || uso.value == "") {
                            temp_usoPicklist.push(uso);
                        }
                    }
                }
                this.uso_servizioPicklist = temp_usoPicklist;
            })
            .catch((err) => {
                console.log("##Error in getFieldDependencies => ", err.message);
                console.log("##Error => ", err);

                this.showLwrToast(this.labels.toastErrorTitle, this.labels.systemError, "error");
                this.uso_servizioPicklist = [];
            });
    }

    evaluateUsoServizioState() {
        if (this.ulterioriDettagliRecord.AQP_Case__r.AQP_Sottocategoria__c === "Servizio") {
            this.isDisableServizio = true;
        } else {
            this.isDisableServizio = false;
        }
    }

    isEmpty(value) {
        if (value == null || value == "") {
            return true;
        }
        return false;
    }

    clearValidations() {
        const inputs = this.template.querySelectorAll("lightning-input, lightning-combobox");
        inputs.forEach((input) => {
            // Rimuove eventuali messaggi di errore custom
            input.setCustomValidity("");
            // Forza il refresh dello stato di validità
            input.reportValidity();
        });
    }

    changeFieldUsoDom(event) {
        this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c = event.detail.value;
        if (this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c == "010_DOMESTICO" || this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c == "012_DOMESTICO_COND") {
            this.showNumComp = true;
        } else {
            this.showNumComp = false;
        }
    }

    changeFieldCheckTipoScarico(event) {
        var fieldName = event.target.name;
        if (fieldName == "checkIndustiale") {
            this.checkedCheckIndustriale = event.target.checked;
            if (this.showCheckAssimilabile) {
                this.checkedCheckAssimilabile = false;
                this.template.querySelector("[data-id='checkAssimilabile']").checked = false;
            }
            this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c = "AT_RFIND";
            var picklistTemp = this.template.querySelector('[data-id="AQP_Tipo_di_scarico__c"]');
            if (picklistTemp) {
                picklistTemp.value = "";
                if (this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c) picklistTemp.value = this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c;
            }
        } else {
            this.checkedCheckAssimilabile = event.target.checked;
            if (this.showCheckIndustriale) {
                this.template.querySelector("[data-id='checkIndustiale']").checked = false;
                this.checkedCheckIndustriale = false;
            }
            this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c = "AT_RFADM";
            var picklistTemp = this.template.querySelector('[data-id="AQP_Tipo_di_scarico__c"]');
            if (picklistTemp) {
                picklistTemp.value = "";
                if (this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c) picklistTemp.value = this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c;
            }
        }
        this.setVisibilita();
    }

    changeField(event) {
        var fieldName = event.target.name;
        var value = "";
        if (Array.isArray(event.detail.value)) {
            if (event.detail.value.length > 0) {
                value = event.detail.value[0];
            }
        } else {
            value = event.detail.value;
        }

        if (event.detail.checked != undefined) {
            value = event.detail.checked;
        }
        this.ulterioriDettagliRecord[fieldName] = value;
        if (fieldName == "AQP_Tipo_allaccio_da_realizzare_Dipend__c") {
            this.ulterioriDettagliRecord["AQP_Tipo_allaccio_da_realizzare__c"] = value;
        } else if (fieldName == "AQP_Tipo_Somministrazione_Dipendente__c") {
            this.ulterioriDettagliRecord["AQP_Tipo_Somministrazione__c"] = value;
        }
        this.setVisibilita();
    }

    setUsoServizio(event) {
        try {
            this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c = event.detail.value;
            this.ulterioriDettagliRecord.AQP_Uso_Servizio__c = event.detail.value;
            if (this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c == "Domestico") {
                this.showDettaglioDom = true;
                var arrayCharAt = ["0", "1", "8", "9"];
                if (this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c > 8) {
                    this.uso_domPicklist = [{ label: this.labels.optionDomesticCondominium, value: "012_DOMESTICO_COND" }];
                    this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c = "012_DOMESTICO_COND";
                    this.showNumComp = true;
                } else if (this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c <= 8 && this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c >= 2 && arrayCharAt.indexOf(this.ulterioriDettagliRecord.AQP_Case__r.Account.AQP_Codice_Fiscale__c.charAt(0)) >= 0) {
                    this.uso_domPicklist = [{ label: this.labels.optionDomesticCondominium, value: "012_DOMESTICO_COND" }];
                    this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c = "012_DOMESTICO_COND";
                    this.showNumComp = true;
                } else if (this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c <= 8 && this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c >= 2) {
                    this.uso_domPicklist = [
                        { label: this.labels.optionDomestic, value: "010_DOMESTICO" },
                        { label: this.labels.optionDomesticNonResident, value: "011_DOMESTICO_NR" }
                    ];
                    if (this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c != "010_DOMESTICO" && this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c != "011_DOMESTICO_NR") this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c = "010_DOMESTICO";
                    this.showNumComp = true;
                } else if (this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c == 1) {
                    this.uso_domPicklist = [
                        { label: this.labels.optionDomestic, value: "010_DOMESTICO" },
                        { label: this.labels.optionDomesticNonResident, value: "011_DOMESTICO_NR" }
                    ];
                    if (this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c != "010_DOMESTICO" && this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c != "011_DOMESTICO_NR") this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c = "010_DOMESTICO";
                    this.showNumComp = true;
                } else {
                    this.uso_domPicklist = [];
                }
                setTimeout(() => {
                    var picklistTemp = this.template.querySelector('[data-id="AQP_Dettaglio_Uso_Domestico__c"]');
                    if (picklistTemp) {
                        picklistTemp.value = "";
                        if (this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c) picklistTemp.value = this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c;
                    }
                }, 200);
            } else {
                this.showDettaglioDom = false;
                this.showNumComp = false;
            }

            var temp_usoPicklist = [];
            for (var uso of this.uso_servizioPicklist) {
                if (this.userType == "PRIVATO") {
                    if (uso.value == "Domestico" || uso.value == "") {
                        temp_usoPicklist.push(uso);
                    }
                } else if (this.userType == "IMPRESA") {
                    if (uso.value == "030_INDUSTRIALE" || uso.value == "020_COMMERCIALE" || uso.value == "") {
                        temp_usoPicklist.push(uso);
                    }
                } else if (this.userType == "PA") {
                    if (uso.value == "050_PUBBLICO_ANNUO" || uso.value == "040_PUBBLICO_GIORN" || uso.value == "") {
                        temp_usoPicklist.push(uso);
                    }
                } else {
                    if (uso.value == "Domestico" || uso.value == "") {
                        temp_usoPicklist.push(uso);
                    }
                }
            }
            this.uso_servizioPicklist = temp_usoPicklist;
            // Data Richiesta: 20260409 - 20260409_Dettaglio_ISSUE_09042026.md - Item 63
        if (this.ulterioriDettagliRecord.AQP_Uso_Servizio__c == "030_INDUSTRIALE" || this.ulterioriDettagliRecord.AQP_Uso_Servizio__c == "020_COMMERCIALE" || this.userType == "PA") {
                this.showAteco = true;
            } else {
                this.showAteco = false;
            }
            this.ulterioriDettagliRecord.AQP_Descrizione__c = "";
            this.ulterioriDettagliRecord.AQP_Documenti_Aggiuntivi__c = "";
            this.ulterioriDettagliRecord.AQP_Codice_Ateco__c = "";
            if (this.showAteco) {
                setTimeout(() => {
                    this.template.querySelector("[data-id='codAteco']").resetValue();
                }, 200);
            }
            this.listaValoriCausaliCommerciale = [];
            this.flagletteraAT = false;
            this.flagletteraAB = false;
            this.configCausali();
            const fields = {};
            fields[ID_FIELD.fieldApiName] = this.ulterioriDettagliRecord.Id;
            fields[USO_SERVIZIO.fieldApiName] = this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c;
            const recordInput = {
                fields: fields
            };
            updateRecord(recordInput).then((record) => {
                console.log(record);
            });

            this.setVisibilita();
        } catch (e) {
            var x = e;
            console.log(x);
        }
    }

    configCausali() {
        if (this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c != undefined) {
            var objConfig = {};
            var us = this.ulterioriDettagliRecord;
            if (us.AQP_Uso_Servizio_Dipendente__c == "012_DOMESTICO_COND" || us.AQP_Uso_Servizio_Dipendente__c == "011_DOMESTICO_NR" || us.AQP_Uso_Servizio_Dipendente__c == "010_DOMESTICO") {
                objConfig = this.configDisalim["Domestico"];
                this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c = "Domestico";
            } else {
                objConfig = this.configDisalim[this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c];
            }
            if (objConfig == undefined) {
                objConfig = this.configDisalim["NULL"];
            }
            this.editableDis = !objConfig.editabile;
            this.ulterioriDettagliRecord.AQP_Non_Disalimentabile__c = objConfig.default;
            this.initDisalimentabilita();
            if (objConfig.listaValori == "*") {
                this.causale_disPicklist = this.causale_disPicklistTemp;
            } else if (objConfig.listaValori == "ATECO") {
                var allowItem = this.listaValoriCausaliCommerciale;
                if (allowItem.length == 0) {
                    this.editableDis = true;
                    this.ulterioriDettagliRecord.AQP_Non_Disalimentabile__c = "NO";
                }
                this.causale_disPicklist = [];
                for (var x of this.causale_disPicklistTemp) {
                    if (allowItem.indexOf(x.value) >= 0 || allowItem.indexOf(x.label) >= 0) {
                        this.causale_disPicklist.push(x);
                    }
                }
            } else if (objConfig.listaValori.length > 0) {
                var allowItem = objConfig.listaValori;
                this.causale_disPicklist = [];
                this.causale_disPicklist.push({ label: this.labels.optionNone, value: "" });
                for (var x of this.causale_disPicklistTemp) {
                    if (allowItem.indexOf(x.value) >= 0 || allowItem.indexOf(x.label) >= 0) {
                        this.causale_disPicklist.push(x);
                    }
                }
            } else {
                this.causale_disPicklist = [];
                this.causale_disPicklist.push({ label: "--None--", value: "" });
            }
            if (this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c == undefined) {
                this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c = objConfig.defaultScarico;
            }
            if (objConfig.listaValoriScarico == "") {
                this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c = "";
                //this.showTipoScarico = true;
                var allowItem = objConfig.listaValoriScarico;
                this.tipo_scaricoPicklist = [];
                this.tipo_scaricoPicklist.push({ label: "--None--", value: "" });
                for (var x of this.tipo_scaricoPicklistTemp) {
                    if (allowItem.indexOf(x.value) >= 0) {
                        this.tipo_scaricoPicklist.push(x);
                    }
                }
            } else if (objConfig.listaValoriScarico == "ATECO") {
                //this.showTipoScarico = true;
                this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c = objConfig.defaultScarico;
                this.tipo_scaricoPicklist = [];
                this.tipo_scaricoPicklist.push({ label: this.labels.optionNone, value: "" });
                var allowItem = [];
                if (this.flagScarico) {
                    allowItem.push("AT_RFIND");
                }
                if (this.flagletteraAB) {
                    allowItem.push("AT_RFADM");
                }
                if (this.flagletteraAT) {
                    allowItem.push("AT_RFTDM");
                }
                for (var x of this.tipo_scaricoPicklistTemp) {
                    if (allowItem.indexOf(x.value) >= 0) {
                        this.tipo_scaricoPicklist.push(x);
                    }
                }
            } else if (objConfig.listaValoriScarico.length > 0) {
                this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c = objConfig.defaultScarico;
                //this.showTipoScarico = true;
                var allowItem = objConfig.listaValoriScarico;
                this.tipo_scaricoPicklist = [];
                this.tipo_scaricoPicklist.push({ label: this.labels.optionNone, value: "" });
                for (var x of this.tipo_scaricoPicklistTemp) {
                    if (allowItem.indexOf(x.value) >= 0) {
                        this.tipo_scaricoPicklist.push(x);
                    }
                }
            }
            if (this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c == "AT_RFADM" && this.showTipoScarico) {
                this.showDocAgg = true;
            } else {
                this.showDocAgg = false;
            }
        }
    }

    changeAteco(valueAteco) {
        var value = valueAteco;
        this.ulterioriDettagliRecord.AQP_Codice_Ateco__c = value;
        if (value) {
            getAtecoDesc({ recordId: value })
                .then((res) => {
                    this.ulterioriDettagliRecord.AQP_Descrizione__c = res.AQP_Descrizione__c;
                    this.ulterioriDettagliRecord.AQP_Documenti_Aggiuntivi__c = res.AQP_Documenti_Aggiuntivi__c;
                    this.listaValoriCausaliCommerciale = res.AQP_Valori_Causali_non_Disalimentabilita__c != undefined ? res.AQP_Valori_Causali_non_Disalimentabilita__c.split(";") : [];
                    this.flagletteraAT = res.AQP_Lettera_Categoria_Attivita_AT__c != undefined;
                    this.flagletteraAB = res.AQP_Lettera_Categoria_Attivit_AB__c != undefined;
                    this.flagScarico = res.AQP_Scarico_da_Autorizzare__c;
                    this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c = "";
                    this.ulterioriDettagliRecord.AQP_Uso_Servizio__c = "";
                    for (var x of this.uso_servizioPicklist) {
                        if (x.value == res.AQP_Uso_del_servizio__c) {
                            this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c = res.AQP_Uso_del_servizio__c;
                            this.ulterioriDettagliRecord.AQP_Uso_Servizio__c = res.AQP_Uso_del_servizio__c;
                        }
                    }
                    setTimeout(() => {
                        var picklistTemp1 = this.template.querySelector('[data-id="AQP_Uso_Servizio_Dipendente__c"]');
                        if (picklistTemp1) {
                            picklistTemp1.value = "";
                            if (this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c) picklistTemp1.value = this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c;
                        }
                    }, 200);
                    //this.initUsoServizio();
                    //[START MOD A.A. 04/12/2023]  @Author:a.alberini@almaviva.it @Description:
                    if (this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c == "012_DOMESTICO_COND" || this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c == "011_DOMESTICO_NR" || this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c == "010_DOMESTICO") {
                        //objConfig = this.configDisalim["Domestico"];
                        this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c = "Domestico";
                    }
                    if (this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c == "Domestico") {
                        this.showDettaglioDom = true;
                        var arrayCharAt = ["0", "1", "8", "9"];
                        if (this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c > 8) {
                            this.uso_domPicklist = [{ label: this.labels.optionDomesticCondominium, value: "012_DOMESTICO_COND" }];
                            this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c = "012_DOMESTICO_COND";
                            this.showNumComp = true;
                        } else if (this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c <= 8 && this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c >= 2 && arrayCharAt.indexOf(this.ulterioriDettagliRecord.AQP_Case__r.Account.AQP_Codice_Fiscale__c.charAt(0)) >= 0) {
                            this.uso_domPicklist = [{ label: this.labels.optionDomesticCondominium, value: "012_DOMESTICO_COND" }];
                            this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c = "012_DOMESTICO_COND";
                            this.showNumComp = true;
                        } else if (this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c <= 8 && this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c >= 2) {
                            this.uso_domPicklist = [
                                { label: this.labels.optionDomestic, value: "010_DOMESTICO" },
                                { label: this.labels.optionDomesticNonResident, value: "011_DOMESTICO_NR" }
                            ];
                            if (this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c != "010_DOMESTICO" && this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c != "011_DOMESTICO_NR") this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c = "010_DOMESTICO";
                            this.showNumComp = true;
                        } else if (this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c == 1) {
                            this.uso_domPicklist = [
                                { label: this.labels.optionDomestic, value: "010_DOMESTICO" },
                                { label: this.labels.optionDomesticNonResident, value: "011_DOMESTICO_NR" }
                            ];
                            if (this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c != "010_DOMESTICO" && this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c != "011_DOMESTICO_NR") this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c = "010_DOMESTICO";
                            this.showNumComp = true;
                        } else {
                            this.uso_domPicklist = [];
                        }
                        setTimeout(() => {
                            var picklistTemp = this.template.querySelector('[data-id="AQP_Dettaglio_Uso_Domestico__c"]');
                            if (picklistTemp) {
                                picklistTemp.value = "";
                                if (this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c) picklistTemp.value = this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c;
                            }
                        }, 200);
                    } else {
                        this.showDettaglioDom = false;
                        this.showNumComp = false;
                    }
                    this.showCheckAssimilabile = res.AQP_Testo_checkbox_AssimilabileDomestico__c != undefined;
                    this.showCheckIndustriale = res.AQP_Testo_checkbox_Industriale__c != undefined;
                    this.textCheckAssimilabile = res.AQP_Testo_checkbox_AssimilabileDomestico__c;
                    this.textCheckIndustriale = res.AQP_Testo_checkbox_Industriale__c;

                    setTimeout(() => {
                        if (this.showCheckIndustriale) {
                            this.template.querySelector("[data-id='checkIndustiale']").checked = false;
                            this.checkedCheckIndustriale = false;
                        }
                        if (this.showCheckAssimilabile) {
                            this.checkedCheckAssimilabile = false;
                            this.template.querySelector("[data-id='checkAssimilabile']").checked = false;
                        }
                    }, 200);
                    this.initConfigDisalimentabilita();
                    //[END MOD A.A. 04/12/2023] @Author:a.alberini@almaviva.it @Description:
                    this.configCausali();
                    this.gestioneTipoScarico();
                    this.setVisibilita();
                })
                .catch((error) => {
                    console.error("Errore: ", error);
                    this.showSpinner = false;
                });
        } else {
            this.ulterioriDettagliRecord.AQP_Descrizione__c = "";
            this.ulterioriDettagliRecord.AQP_Documenti_Aggiuntivi__c = "";
            this.ulterioriDettagliRecord.AQP_Codice_Ateco__c = "";
            this.listaValoriCausaliCommerciale = [];
            this.flagletteraAT = false;
            this.flagScarico = false;
            this.flagletteraAB = false;
            this.configCausali();
        }
    }

    changeFieldDis(event) {
        this.ulterioriDettagliRecord.AQP_Causale_Non_disalimentabilita__c = event.detail.value;
    }

    changeDisalimentabilita(event) {
        this.ulterioriDettagliRecord.AQP_Non_Disalimentabile__c = event.detail.value;
        if (event.detail.value == "SI") {
            this.showCausaliDis = true;
        } else {
            this.showCausaliDis = false;
            this.ulterioriDettagliRecord.AQP_Causale_Non_disalimentabilita__c = "";
        }
    }

    changeTipoScarico(event) {
        this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c = event.detail.value;
        if (this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c == "AT_RFADM") {
            this.showDocAgg = true;
        } else {
            this.showDocAgg = false;
        }
        this.setVisibilita();
        if (this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c == "AT_RFADM") {
            if (this.showCheckAssimilabile) {
                this.checkedCheckAssimilabile = true;
                this.template.querySelector("[data-id='checkAssimilabile']").checked = true;
            }
        }
        if (this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c != "AT_RFADM") {
            if (this.showCheckAssimilabile) {
                this.checkedCheckAssimilabile = false;
                this.template.querySelector("[data-id='checkAssimilabile']").checked = false;
            }
        }
        if (this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c == "AT_RFIND") {
            if (this.showCheckIndustriale) {
                this.checkedCheckIndustriale = true;
                this.template.querySelector("[data-id='checkIndustiale']").checked = true;
            }
        }
        if (this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c != "AT_RFIND") {
            if (this.showCheckIndustriale) {
                this.checkedCheckIndustriale = false;
                this.template.querySelector("[data-id='checkIndustiale']").checked = false;
            }
        }
    }

    checkIsNullField(fieldValue) {
        return fieldValue === null || fieldValue === undefined || fieldValue === "";
    }

    setModuli(event) {
        //START MOD RM FIX NaN Moduli Contrattuali
        var numModuliContrattuali = 0;
        if (!this.checkIsNullField(event?.detail?.value)) {
            numModuliContrattuali = event?.detail?.value;
        }
        this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c = this.checkIsNullField(numModuliContrattuali) ? null : Number.parseInt(numModuliContrattuali, 10);
        //this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c = parseInt(event.detail.value);
        //END  MOD RM FIX NaN Moduli Contrattuali

        if (this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c == "Domestico") {
            var arrayCharAt = ["0", "1", "8", "9"];
            if (this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c > 8) {
                this.uso_domPicklist = [{ label: this.labels.optionDomesticCondominium, value: "012_DOMESTICO_COND" }];
                this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c = "012_DOMESTICO_COND";
                this.showNumComp = true;
            } else if (this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c <= 8 && this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c >= 2 && this.ulterioriDettagliRecord.AQP_Case__r.Account != null && this.ulterioriDettagliRecord.AQP_Case__r.Account.AQP_Codice_Fiscale__c != null && arrayCharAt.indexOf(this.ulterioriDettagliRecord.AQP_Case__r.Account.AQP_Codice_Fiscale__c.charAt(0)) >= 0) {
                this.uso_domPicklist = [{ label: this.labels.optionDomesticCondominium, value: "012_DOMESTICO_COND" }];
                this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c = "012_DOMESTICO_COND";
                this.showNumComp = true;
            } else if (this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c <= 8 && this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c >= 2) {
                this.uso_domPicklist = [
                    { label: this.labels.optionDomestic, value: "010_DOMESTICO" },
                    { label: this.labels.optionDomesticNonResident, value: "011_DOMESTICO_NR" }
                ];
                if (this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c != "010_DOMESTICO" && this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c != "011_DOMESTICO_NR") this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c = "010_DOMESTICO";
                this.showNumComp = true;
            } else if (this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c == 1) {
                this.uso_domPicklist = [
                    { label: this.labels.optionDomestic, value: "010_DOMESTICO" },
                    { label: this.labels.optionDomesticNonResident, value: "011_DOMESTICO_NR" }
                ];
                if (this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c != "010_DOMESTICO" && this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c != "011_DOMESTICO_NR") this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c = "010_DOMESTICO";
                this.showNumComp = true;
            } else {
                this.uso_domPicklist = [];
            }
            setTimeout(() => {
                var picklistTemp = this.template.querySelector('[data-id="AQP_Dettaglio_Uso_Domestico__c"]');
                if (picklistTemp) {
                    picklistTemp.value = "";
                    if (this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c) picklistTemp.value = this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c;
                }
            }, 200);
        }
    }

    setTipoScarico(event) {
        this.ulterioriDettagliRecord.AQP_Desc_Tipo_Impianto__c = event.detail.value;
        var tipoImpiantoAllow = ["FOAL", "IIMA", "IIMP", "IISE", "IIDV", "IIDV", "IISM"];
        if (tipoImpiantoAllow.indexOf(this.ulterioriDettagliRecord.AQP_Desc_Tipo_Impianto__c) >= 0) {
            this.showTipoScarico = true;
        } else {
            this.showTipoScarico = false;
        }
        if (this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c == "AT_RFADM" && this.showTipoScarico) {
            this.showDocAgg = true;
        } else {
            this.showDocAgg = false;
        }
        /* START MOD 12/02/2024 Author:a.musto@almaviva.it BG-000949*/
        this.uso_servizioPicklist = [];
        console.log(event.detail.value);
        //console.log(selectedLabel);
        this.getDependentOptions("AQP_Ulteriori_Dettagli__c", "AQP_Desc_Tipo_Impianto__c", "AQP_Uso_Servizio_Dipendente__c", event.detail.value);
        //END MOD 12/02/2024 Author:a.musto@almaviva.it BG-000949*/

        this.setVisibilita();
    }

    handleLookupSelection(event) {
        // Logica principale richiesta: discriminazione per label.
        if (event.detail.labelObj == this.labels.fieldAtecoCode) {
            this.changeAteco(event.detail.selectedId);
        } else if (event.detail.labelObj == this.labels.fieldMunicipality) {
            this.changeComune(event.detail.selectedId);
        } else if (event.detail.labelObj == this.labels.fieldFromMunicipality) {
            this.ulterioriDettagliRecord.AQP_Dal_Comune__c = event.detail.selectedId;
        } else if (event.detail.labelObj == this.labels.fieldMunicipalityPermit) {
            this.ulterioriDettagliRecord.AQP_ComuneConcessione__c = event.detail.selectedId;
        } else {
            // Fallback tecnico in caso di label assente/non allineata.
            const lookupSourceId = event.detail?.lookupId || event.target?.dataset?.id;
            if (lookupSourceId == "codAteco") {
                this.changeAteco(event.detail.selectedId);
            } else if (lookupSourceId == "codComune") {
                this.changeComune(event.detail.selectedId);
            } else if (lookupSourceId == "codComuneAutorizzazione") {
                this.ulterioriDettagliRecord.AQP_Dal_Comune__c = event.detail.selectedId;
            } else {
                this.ulterioriDettagliRecord.AQP_ComuneConcessione__c = event.detail.selectedId;
            }
        }
    }

    @api async validateUltDett(event) {
        this.clearValidations();
        if (this.ulterioriDettagliRecord.AQP_Documenti_Aggiuntivi__c == undefined || this.showDocAgg == false) {
            this.ulterioriDettagliRecord.AQP_Documenti_Aggiuntivi__c = "";
        }
        if (!this.showDettaglioDom) {
            this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c = "";
        }
        if (!this.showCausaliDis) {
            this.ulterioriDettagliRecord.AQP_Causale_Non_disalimentabilita__c = "";
        }
        if (!this.showNumComp) {
            this.ulterioriDettagliRecord.AQP_Nr_Componenti_familiari__c = "";
        }
        // Data Richiesta: 20260402 - 20260402_Dettaglio_ISSUE_02042026.md - Item 21
        this.sanitizeHiddenPropertyFields();
        var isValid = true;
        var tempCmpHtml = this.template.querySelector('[data-id="AQP_Uso_Servizio_Dipendente__c"]');
        if (this.isEmpty(tempCmpHtml.value)) {
            //this.showLwrToast("", "Il campo 'Uso Servizio' è obbligatorio", "error");
            tempCmpHtml.setCustomValidity(this.labels.fieldRequired);
            tempCmpHtml.reportValidity();
            isValid = false;
        } else {
            this.ulterioriDettagliRecord.AQP_Uso_Servizio__c = this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c;
        }

        // Data Richiesta: 20260421 - Validazione condizionale dati catastali
        const isCadastralRequiredNA = this.template.querySelector('[data-id="AQP_Non_Accatastato__c"]')?.checked === false && this.template.querySelector('[data-id="AQP_Non_Accatastabile__c"]')?.checked === false;

        if (isCadastralRequiredNA) {
            tempCmpHtml = this.template.querySelector('[data-id="AQP_Immobile__c"]');
            if (this.isEmpty(tempCmpHtml.value)) {
                //this.showLwrToast("", "Il campo 'Realizzazione' è obbligatorio", "error");
                isValid = false;
                tempCmpHtml.setCustomValidity(this.labels.fieldRequired);
                tempCmpHtml.reportValidity();
            }
        }

        tempCmpHtml = this.template.querySelector('[data-id="AQP_Desc_Tipo_Impianto__c"]');
        if (this.isEmpty(tempCmpHtml.value)) {
            //this.showLwrToast("", "Il campo 'Desc. Tipo Impianto' è obbligatorio", "error");
            isValid = false;
            tempCmpHtml.setCustomValidity(this.labels.fieldRequired);
            tempCmpHtml.reportValidity();
        }

        tempCmpHtml = this.template.querySelector('[data-id="AQP_Titolare__c"]');
        if (this.template.querySelector('[data-id="AQP_Di_essere__c"]').value === "3" && (this.template.querySelector('[data-id="AQP_Titolare__c"]').value === null || this.template.querySelector('[data-id="AQP_Titolare__c"]').value === "" || this.template.querySelector('[data-id="AQP_Titolare__c"]').value === undefined)) {
            //this.showLwrToast("", "Il campo 'Altro titolo' è obbligatorio", "error");
            isValid = false;
            tempCmpHtml.setCustomValidity(this.labels.fieldRequired);
            tempCmpHtml.reportValidity();
        }

        if (isCadastralRequiredNA) {
            tempCmpHtml = this.template.querySelector('[data-id="AQP_Essere_dal__c"]');
            if (this.isEmpty(tempCmpHtml.value)) {
                //this.showLwrToast("", "Il campo 'Essere dal' è obbligatorio", "error");
                isValid = false;
                tempCmpHtml.setCustomValidity(this.labels.fieldRequired);
                tempCmpHtml.reportValidity();
            } else if (!tempCmpHtml.checkValidity()) {
                // Data Richiesta: 20260402 - 20260402_Dettaglio_ISSUE_02042026.md - Item 29
                isValid = false;
                tempCmpHtml.reportValidity();
            }

            tempCmpHtml = this.template.querySelector('[data-id="AQP_Di_essere__c"]');
            if (this.isEmpty(this.template.querySelector('[data-id="AQP_Di_essere__c"]').value)) {
                //this.showLwrToast("", "Il campo 'Di essere' è obbligatorio", "error");
                isValid = false;
                tempCmpHtml.setCustomValidity(this.labels.fieldRequired);
                tempCmpHtml.reportValidity();
            }
        }

        tempCmpHtml = this.template.querySelector('[data-id="AQP_Nr_Componenti_familiari__c"]');
        if (this.showNumComp && this.isEmpty(tempCmpHtml.value)) {
            isValid = false;
            tempCmpHtml.setCustomValidity(this.labels.fieldRequired);
            tempCmpHtml.reportValidity();
        }
        if (this.showNumComp && this.ulterioriDettagliRecord.AQP_Nr_Componenti_familiari__c <= 0) {
            isValid = false;
            tempCmpHtml.setCustomValidity(this.labels.validationModulesNumberInvalid);
            tempCmpHtml.reportValidity();
        }

        tempCmpHtml = this.template.querySelector('[data-id="AQP_Moduli_Impegnativi_Contr_Nr__c"]');
        if (this.isEmpty(this.template.querySelector('[data-id="AQP_Moduli_Impegnativi_Contr_Nr__c"]').value) && this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c != "080_OCCASIONALE" && this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c != "090_ANTINCENDIO_CM" && this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c != "140_FONTE_ALTER") {
            //this.showLwrToast("", "Il campo 'Moduli/Impegnativi Contr. Nr.' è obbligatorio", "error");
            isValid = false;
            tempCmpHtml.setCustomValidity(this.labels.fieldRequired);
            tempCmpHtml.reportValidity();
        }
        if (this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c <= 0) {
            isValid = false;
            tempCmpHtml.setCustomValidity(this.labels.validationModulesNumberInvalid);
            tempCmpHtml.reportValidity();
        }

        if (this.shouldRequireImhoff()) {
            if (this.isEmpty(this.template.querySelector('[data-id="AQP_Il__c"]').value) || this.isEmpty(this.ulterioriDettagliRecord.AQP_Dal_Comune__c) || this.isEmpty(this.template.querySelector('[data-id="AQP_Nr_Autorizzazione__c"]').value)) {
                //this.showLwrToast("", "Completare la sezione Autorizzazione conferimento reflui (IMHOFF).", "error");

                this.template.querySelector("[data-id='codComuneAutorizzazione']").setCustomValidity(this.labels.fieldRequired);

                tempCmpHtml = this.template.querySelector('[data-id="AQP_Il__c"]');

                tempCmpHtml.setCustomValidity(this.labels.fieldRequired);
                tempCmpHtml.reportValidity();

                tempCmpHtml = this.template.querySelector('[data-id="AQP_Nr_Autorizzazione__c"]');

                tempCmpHtml.setCustomValidity(this.labels.fieldRequired);
                tempCmpHtml.reportValidity();

                isValid = false;
            }
        }
        if (this.flagScarico && this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c == "AT_RFIND") {
            const auaNumberCmp = this.template.querySelector('[data-id="AQP_Nr_Autorizzazione_AUA__c"]');
            const auaDateCmp = this.template.querySelector('[data-id="AQP_Data_rilascio_AUA__c"]');
            const auaDateValue = auaDateCmp?.value;
            const isAuaDateInFuture = !this.isEmpty(auaDateValue) && auaDateValue > this.todayDate;

            // Data Richiesta: 20260403 - 20260403_Dettaglio_ISSUE_03042026.md - Item 38
            if (this.isEmpty(auaNumberCmp?.value) || this.isEmpty(auaDateValue) || isAuaDateInFuture) {
                //this.showLwrToast("", "Completare la sezione Autorizzazione allo scarico industriale.", "error");
                isValid = false;
                tempCmpHtml = auaNumberCmp;

                tempCmpHtml.setCustomValidity(this.labels.fieldRequired);
                tempCmpHtml.reportValidity();

                tempCmpHtml = auaDateCmp;

                tempCmpHtml.setCustomValidity(isAuaDateInFuture ? this.labels.validationIssueDateNotFuture : this.labels.fieldRequired);
                tempCmpHtml.reportValidity();
            } else {
                auaNumberCmp?.setCustomValidity("");
                auaNumberCmp?.reportValidity();
                auaDateCmp?.setCustomValidity("");
                auaDateCmp?.reportValidity();
            }
        }
        if (this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c == "020_COMMERCIALE" || this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c == "030_INDUSTRIALE") {
            if (this.isEmpty(this.ulterioriDettagliRecord.AQP_Codice_Ateco__c)) {
                isValid = false;
                this.template.querySelector("[data-id='codAteco']").setCustomValidity(this.labels.fieldRequired);
                /*tempCmpHtml.setCustomValidity(this.labels.fieldRequired);
                tempCmpHtml.reportValidity();*/
            }
        }
        if (this.ulterioriDettagliRecord.AQP_Immobile__c == "1" || this.ulterioriDettagliRecord.AQP_Immobile__c == "2") {
            if (this.isEmpty(this.ulterioriDettagliRecord.AQP_Nr_Concessione_edilizia__c)) {
                tempCmpHtml = this.template.querySelector('[data-id="AQP_Nr_Concessione_edilizia__c"]');
                isValid = false;
                tempCmpHtml.setCustomValidity(this.labels.fieldRequired);
                tempCmpHtml.reportValidity();
            }
            if (this.isEmpty(this.ulterioriDettagliRecord.AQP_Data_rilascio_concessione__c)) {
                tempCmpHtml = this.template.querySelector('[data-id="AQP_Data_rilascio_concessione__c"]');
                isValid = false;
                tempCmpHtml.setCustomValidity(this.labels.fieldRequired);
                tempCmpHtml.reportValidity();
            }
            if (this.isEmpty(this.ulterioriDettagliRecord.AQP_ComuneConcessione__c)) {
                isValid = false;
                this.template.querySelector("[data-id='codComuneConc']").setCustomValidity(this.labels.fieldRequired);
            }
        }
        if (this.ulterioriDettagliRecord.AQP_Immobile__c == "4") {
            if (this.isEmpty(this.ulterioriDettagliRecord.AQP_Nr_Domanda_Sanatoria__c)) {
                tempCmpHtml = this.template.querySelector('[data-id="AQP_Nr_Domanda_Sanatoria__c"]');
                //this.showLwrToast("", "Il campo 'Nr Domanda Sanatoria' è obbligatorio", "error");
                isValid = false;
                tempCmpHtml.setCustomValidity(this.labels.fieldRequired);
                tempCmpHtml.reportValidity();
            }
            if (this.isEmpty(this.ulterioriDettagliRecord.AQP_Domanda_in_Sanatoria_presentata_a__c)) {
                tempCmpHtml = this.template.querySelector('[data-id="AQP_Domanda_in_Sanatoria_presentata_a__c"]');
                //this.showLwrToast("", "Il campo 'Domanda Sanatoria Presentata a' è obbligatorio", "error");
                isValid = false;
                tempCmpHtml.setCustomValidity(this.labels.fieldRequired);
                tempCmpHtml.reportValidity();
            }
            if (this.isEmpty(this.ulterioriDettagliRecord.AQP_In_Data__c)) {
                tempCmpHtml = this.template.querySelector('[data-id="AQP_In_Data__c"]');
                //this.showLwrToast("", "Il campo 'Data domanda in Sanatoria' è obbligatorio", "error");
                isValid = false;
                tempCmpHtml.setCustomValidity(this.labels.fieldRequired);
                tempCmpHtml.reportValidity();
            }
        }

        if (this.template.querySelector('[data-id="AQP_Non_Accatastato__c"]').checked === false && this.template.querySelector('[data-id="AQP_Non_Accatastabile__c"]').checked === false) {
            if (this.isEmpty(this.ulterioriDettagliRecord.AQP_Comune__c) || this.isEmpty(this.template.querySelector('[data-id="AQP_Sezione_urbana__c"]').value) || this.isEmpty(this.template.querySelector('[data-id="AQP_Foglio_di_mappa__c"]').value) || this.isEmpty(this.template.querySelector('[data-id="AQP_Particella__c"]').value)) {
                this.showLwrToast(this.labels.validationMissingMotivazioneDatiCatastali, "", "error");

                if (this.isEmpty(this.ulterioriDettagliRecord.AQP_Comune__c)) {
                    this.template.querySelector("[data-id='codComune']").setCustomValidity(this.labels.fieldRequired);
                    isValid = false;
                }

                if (this.isEmpty(this.template.querySelector('[data-id="AQP_Sezione_urbana__c"]').value)) {
                    tempCmpHtml = this.template.querySelector('[data-id="AQP_Sezione_urbana__c"]');
                    tempCmpHtml.setCustomValidity(this.labels.fieldRequired);
                    tempCmpHtml.reportValidity();
                    isValid = false;
                }

                if (this.isEmpty(this.template.querySelector('[data-id="AQP_Foglio_di_mappa__c"]').value)) {
                    tempCmpHtml = this.template.querySelector('[data-id="AQP_Foglio_di_mappa__c"]');
                    tempCmpHtml.setCustomValidity(this.labels.fieldRequired);
                    tempCmpHtml.reportValidity();
                    isValid = false;
                }

                if (this.isEmpty(this.template.querySelector('[data-id="AQP_Particella__c"]').value)) {
                    tempCmpHtml = this.template.querySelector('[data-id="AQP_Particella__c"]');
                    tempCmpHtml.setCustomValidity(this.labels.fieldRequired);
                    tempCmpHtml.reportValidity();
                    isValid = false;
                }
            }
        }

        if (!this.isEmpty(this.ulterioriDettagliRecord.AQP_Sezione_urbana__c)) {
            var letters = /^[A-Za-z]+$/;
            if (this.ulterioriDettagliRecord.AQP_Sezione_urbana__c.match(letters)) {
                this.ulterioriDettagliRecord.AQP_Sezione_urbana__c = this.ulterioriDettagliRecord.AQP_Sezione_urbana__c.toUpperCase();
            } else {
                tempCmpHtml = this.template.querySelector('[data-id="AQP_Sezione_urbana__c"]');
                //this.showLwrToast("", "", "error");
                isValid = false;
                tempCmpHtml.setCustomValidity(this.labels.validationUrbanSectionFormat);
                tempCmpHtml.reportValidity();
            }
        }
        if (!this.isEmpty(this.ulterioriDettagliRecord.AQP_Particella__c)) {
            var letters = /^[0-9]+$/;
            if (this.ulterioriDettagliRecord.AQP_Particella__c.match(letters)) {
                this.ulterioriDettagliRecord.AQP_Particella__c = this.ulterioriDettagliRecord.AQP_Particella__c.toUpperCase();
            } else {
                tempCmpHtml = this.template.querySelector('[data-id="AQP_Particella__c"]');
                //this.showLwrToast("", "Per la Particella sono previsti solo numeri", "error");
                isValid = false;
                tempCmpHtml.setCustomValidity(this.labels.validationParcelNumeric);
                tempCmpHtml.reportValidity();
            }
        }

        if (!this.isEmpty(this.ulterioriDettagliRecord.AQP_Foglio_di_mappa__c)) {
            var letters = /^[0-9]+$/;
            if (this.ulterioriDettagliRecord.AQP_Foglio_di_mappa__c.match(letters)) {
                this.ulterioriDettagliRecord.AQP_Foglio_di_mappa__c = this.ulterioriDettagliRecord.AQP_Foglio_di_mappa__c.toUpperCase();
            } else {
                tempCmpHtml = this.template.querySelector('[data-id="AQP_Foglio_di_mappa__c"]');
                //this.showLwrToast("", "Per il Foglio di mappa sono previsti solo numeri.", "error");
                isValid = false;
                tempCmpHtml.setCustomValidity(this.labels.validationMapSheetNumeric);
                tempCmpHtml.reportValidity();
            }
        }

        tempCmpHtml = this.template.querySelector('[data-id="AQP_Tipo_di_scarico__c"]');
        if (tempCmpHtml.value == "") {
            isValid = false;
            tempCmpHtml.setCustomValidity(this.labels.fieldRequired);
            tempCmpHtml.reportValidity();
        } else if (this.showCheckAssimilabile && this.showCheckIndustriale && !this.checkedCheckAssimilabile && !this.checkedCheckIndustriale) {
            isValid = false;
            tempCmpHtml.setCustomValidity(this.labels.validationDischargeCheckboxRequired);
            tempCmpHtml.reportValidity();
        }
        var tipoImpiantoMultipli = ["IISE", "IIMP", "IIMA", "FOAL"];
        if (tipoImpiantoMultipli.indexOf(this.ulterioriDettagliRecord.AQP_Desc_Tipo_Impianto__c) >= 0) {
            this.ulterioriDettagliRecord.AQP_Tipo_allaccio_da_realizzare__c = "I";
        } else {
            this.ulterioriDettagliRecord.AQP_Tipo_allaccio_da_realizzare__c = "A";
        }
        if (this.showAllaccioPadre && !this.isAllaccioFiglio) {
            const ricercaCaseInputCmp = this.template.querySelector("[data-id='AllaccioPadre']");
            ricercaCaseInputCmp.setCustomValidity(this.labels.validationRequiredSearchAndValidate);
            ricercaCaseInputCmp.reportValidity();
            isValid = false;
        }
        if ((this.ulterioriDettagliRecord.AQP_Desc_Tipo_Impianto__c == "IIMA" || this.ulterioriDettagliRecord.AQP_Desc_Tipo_Impianto__c == "IDMA") && !this.isAllaccioFiglio) {
            const ricercaCaseInputCmp = this.template.querySelector("[data-id='AQP_Desc_Tipo_Impianto__c']");
            ricercaCaseInputCmp.setCustomValidity(this.labels.validationRequiredParentConnectionTicket);
            ricercaCaseInputCmp.reportValidity();
            isValid = false;
        }
        if (!isValid) {
            return;
        }
        var res;
        try {
            // Data Richiesta: 20260402 - 20260402_Dettaglio_ISSUE_02042026.md - Item 21
            this.sanitizeHiddenPropertyFields();
            res = await updateUlterioriDettagli({ jsonUpdateDettagli: JSON.stringify(this.ulterioriDettagliRecord) });
        } catch (e) {
            this.showLwrToast(this.labels.toastErrorTitle, e.body.message, "error");
            return false;
        }

        console.log(this.ulterioriDettagliRecord);
        if (res == "OK") {
            debugger;
            var messaggio = "";
            if (this.shouldRequireImhoff() && this.ulterioriDettagliRecord.AQP_Case__r.AQP_Processo__c !== "Nuovo Contratto") {
                messaggio = "\n" + this.labels.updateImhoffDocRequired;
            } // MOD 12/01/2024 Author:d.basso@almaviva.it
            if (this.flagScarico && this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c == "AT_RFIND") {
                messaggio = messaggio + "\n" + this.labels.updateAuaDocRequired;
                this.autorizzazioneAuaObbligatoria = true;
            }
            /* 
            this.showLwrToast(this.labels.updateStatusTitle, this.labels.updateSuccessPrefix + messaggio, "success"); */
            debugger;
            // Data Richiesta: 20260402 - 20260402_Dettaglio_ISSUE_02042026.md - Item 21
            this.sanitizeHiddenPropertyFields();
            this.isDisable = true;
            return true;
        } else if (res == "KO-ATECO") {
            this.showLwrToast(this.labels.atecoConsistencyTitle, this.labels.errorAtecoNotCoherent, "error");
        }
        return false;
    }

    showLwrToast() {
        showCentralizedToast(this, ...arguments);
        return;
    }

    changeShowAllaccioPadre(event) {
        this.showAllaccioPadre = event.detail.checked;
        if (!this.showAllaccioPadre) this.resetAllaccioPadre();
    }

    setAllaccioPadre(event) {
        this.allaccioPadre = event.target.value;
    }

    resetAllaccioPadre(event) {
        this.isAllaccioFiglio = false;
        this.nuovoAllaccioCasePadreObj = undefined;
    }

    @api isAllaccioFiglio = false;
    caseNumberAllaccio;
    @api nuovoAllaccioCasePadreObj;
    async checkAllaccioPadre(event) {
        this.showSpinner = true;
        try {
            const ricercaCaseInputCmp = this.template.querySelector("[data-id='AllaccioPadre']");
            if (ricercaCaseInputCmp) {
                this.caseNumberAllaccio = ricercaCaseInputCmp?.value;
                ricercaCaseInputCmp.setCustomValidity("");
                ricercaCaseInputCmp.reportValidity();
            }

            this.clearValidations();

            const resultCheckAllaccio = await checkNuovoAllaccio({ caseNumber: this.caseNumberAllaccio });
            console.log("RESULT CHECK : ", JSON.stringify(resultCheckAllaccio));
            if (resultCheckAllaccio) {
                var messaggioCaseAllaccio = resultCheckAllaccio.checkMessage;
                this.isAllaccioFiglio = resultCheckAllaccio.checkSuccess;
                if (resultCheckAllaccio.checkOutcome === "OK") {
                    this.nuovoAllaccioCasePadreObj = resultCheckAllaccio.ticketNuovoAllaccio;
                    if (this.nuovoAllaccioCasePadreObj.AQP_Service_Point__r.vlocity_cmt__InstallationType__c == "IDMP") {
                        this.ulterioriDettagliRecord.AQP_Desc_Tipo_Impianto__c = "IDMA";
                    } else {
                        this.ulterioriDettagliRecord.AQP_Desc_Tipo_Impianto__c = "IIMA";
                    }
                    var picklistTemp = this.template.querySelector('[data-id="AQP_Desc_Tipo_Impianto__c"]');
                    if (picklistTemp) {
                        picklistTemp.value = this.ulterioriDettagliRecord.AQP_Desc_Tipo_Impianto__c;
                    }
                    this.showLwrToast(this.labels.parentTicketRetrieved, "", "success");
                    var tipoImpiantoAllow = ["FOAL", "IIMA", "IIMP", "IISE", "IIDV", "IIDV", "IISM"];
                    if (tipoImpiantoAllow.indexOf(this.ulterioriDettagliRecord.AQP_Desc_Tipo_Impianto__c) >= 0) {
                        this.showTipoScarico = true;
                    } else {
                        this.showTipoScarico = false;
                    }
                    if (this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c == "AT_RFADM" && this.showTipoScarico) {
                        this.showDocAgg = true;
                    } else {
                        this.showDocAgg = false;
                    }
                    this.uso_servizioPicklist = [];
                    this.getDependentOptions("AQP_Ulteriori_Dettagli__c", "AQP_Desc_Tipo_Impianto__c", "AQP_Uso_Servizio_Dipendente__c", this.ulterioriDettagliRecord.AQP_Desc_Tipo_Impianto__c);
                } else {
                    ricercaCaseInputCmp.setCustomValidity(messaggioCaseAllaccio);
                    ricercaCaseInputCmp.reportValidity();
                }
                this.showSpinner = false;
                return this.isAllaccioFiglio;
            } else {
                var messaggioCaseAllaccio = this.labels.errorSearchingConnTicket;
                ricercaCaseInputCmp.setCustomValidity(messaggioCaseAllaccio);
                ricercaCaseInputCmp.reportValidity();
                this.showSpinner = false;
                return false;
            }
        } catch (error) {
            const ricercaCaseInputCmp = this.template.querySelector("[data-id='AllaccioPadre']");
            var messaggioCaseAllaccio = this.labels.errorSearchingConnTicket;
            ricercaCaseInputCmp.setCustomValidity(messaggioCaseAllaccio);
            ricercaCaseInputCmp.reportValidity();
            this.showSpinner = false;
            return false;
        }
    }

    gestioneTipoScarico(event) {
        if (this.showCheckAssimilabile && this.showCheckIndustriale) {
            this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c = "";
            var picklistTemp = this.template.querySelector('[data-id="AQP_Tipo_di_scarico__c"]');
            if (picklistTemp) {
                picklistTemp.value = "";
            }
        }
    }
}