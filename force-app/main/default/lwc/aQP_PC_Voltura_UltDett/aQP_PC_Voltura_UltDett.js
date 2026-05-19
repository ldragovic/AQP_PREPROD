import { LightningElement, api, wire } from "lwc";
import { getPicklistValues } from "lightning/uiObjectInfoApi";
import getUlterioriDettagli from "@salesforce/apex/AQP_PC_UlterioriDettagli_Utility.retrieveUlterioriDettagli";
import getAtecoDesc from "@salesforce/apex/AQP_PC_UlterioriDettagli_Utility.getAtecoDesc";
import getComuneCod from "@salesforce/apex/AQP_PC_UlterioriDettagli_Utility.getComuneCod";
import getFieldDependencies from "@salesforce/apex/AQP_PC_UlterioriDettagli_Utility.getFieldDependencies";
import USO_SERVIZIO from "@salesforce/schema/AQP_Ulteriori_Dettagli__c.AQP_Uso_Servizio_Dipendente__c";
import USO_DOM from "@salesforce/schema/AQP_Ulteriori_Dettagli__c.AQP_Dettaglio_Uso_Domestico__c";
import CAUSALE_DIS from "@salesforce/schema/AQP_Ulteriori_Dettagli__c.AQP_Causale_Non_disalimentabilita__c";
import TIPO_SOMMIN from "@salesforce/schema/AQP_Ulteriori_Dettagli__c.AQP_Tipo_Somministrazione__c";
import NON_DIS from "@salesforce/schema/AQP_Ulteriori_Dettagli__c.AQP_Non_Disalimentabile__c";
import TIPO_SCARICO from "@salesforce/schema/AQP_Ulteriori_Dettagli__c.AQP_Tipo_di_scarico__c";
import REALIZZ from "@salesforce/schema/AQP_Ulteriori_Dettagli__c.AQP_Immobile__c";
import TIPO_EDIFICIO from "@salesforce/schema/AQP_Ulteriori_Dettagli__c.AQP_Tipo_Edificio__c";
import PROP_MURO from "@salesforce/schema/AQP_Ulteriori_Dettagli__c.AQP_Dichiarazione_muro_del_contatore__c";
import DI_ESSERE from "@salesforce/schema/AQP_Ulteriori_Dettagli__c.AQP_Di_essere__c";
import updateUlterioriDettagli from "@salesforce/apex/AQP_PC_UlterioriDettagli_Utility.updateUlterioriDettagliVolt";
import getContactInfo from "@salesforce/apex/AQP_PC_ProcessiController.getUserMainContact";
import { showLwrToast as showCentralizedToast } from "c/aQP_lwrToastService";

import LABEL_SPINNER_TITLE from "@salesforce/label/c.AQP_PC_Spinner_Title";
import LABEL_SPINNER_MESSAGE from "@salesforce/label/c.AQP_PC_Spinner_Message";
import LABEL_TOAST_ERROR_TITLE from "@salesforce/label/c.AQP_PC_Toast_Title_Error";
import LABEL_UL_DETT_REQUIRED_FIELDS_TITLE from "@salesforce/label/c.AQP_PC_UltDett_Toast_RequiredFields_Title";
import LABEL_UL_DETT_UPDATE_STATUS_TITLE from "@salesforce/label/c.AQP_PC_UltDett_Toast_UpdateStatus_Title";
import LABEL_UL_DETT_ATECO_CONSISTENCY_TITLE from "@salesforce/label/c.AQP_PC_UltDett_Toast_AtecoConsistency_Title";
import LABEL_UL_DETT_SYSTEM_ERROR from "@salesforce/label/c.AQP_PC_UltDett_Toast_SystemError";
import LABEL_NEW_CONNECTION from "@salesforce/label/c.AQP_PC_NEW_CONNECTION";
import LABEL_RECAP_IBAN from "@salesforce/label/c.AQP_PC_RecapIBAN";
import LABEL_ULTDETT_OPTION_NONE from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Option_None";
import LABEL_ULTDETT_OPTION_DOMESTIC from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Option_Domestic";
import LABEL_ULTDETT_OPTION_DOMESTIC_CONDOMINIUM from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Option_DomesticCondominium";
import LABEL_ULTDETT_OPTION_DOMESTIC_NON_RESIDENT from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Option_DomesticNonResident";
import LABEL_ULTDETT_SECTION_TIPOLOGIA from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Section_Typology";
import LABEL_ULTDETT_SECTION_REALIZZAZIONE from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Section_Realization";
import LABEL_ULTDETT_SECTION_DATI_CATASTALI from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Section_CadastralData";
import LABEL_ULTDETT_SECTION_TITOLARITA from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Section_Ownership";
import LABEL_ULTDETT_SECTION_DOMICILIAZIONE from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Section_DirectDebit";
import LABEL_ULTDETT_FIELD_USO_SERVIZIO from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_ServiceUse";
import LABEL_ULTDETT_FIELD_DETTAGLIO_USO_DOMESTICO from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_DomesticUseDetail";
import LABEL_ULTDETT_FIELD_TIPO_SOMMINISTRAZIONE from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_SupplyType";
import LABEL_ULTDETT_FIELD_MODULI_NR from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_ModulesNumber";
import LABEL_ULTDETT_FIELD_TIPO_SCARICO from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_DischargeType";
import LABEL_ULTDETT_FIELD_NON_DISALIMENTABILE from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_NonDisconnectable";
import LABEL_ULTDETT_FIELD_CAUSALE_NON_DISALIMENTABILITA from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_NonDisconnectabilityReason";
import LABEL_ULTDETT_FIELD_CODICE_ATECO from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_AtecoCode";
import LABEL_ULTDETT_FIELD_CERCA_CODICE_ATECO from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_SearchAtecoPlaceholder";
import LABEL_ULTDETT_FIELD_REALIZZAZIONE from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_Realization";
import LABEL_ULTDETT_FIELD_NR_CONCESSIONE_EDILIZIA from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_BuildingPermitNumber";
import LABEL_ULTDETT_FIELD_DATA_RILASCIO_CONCESSIONE from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_BuildingPermitReleaseDate";
import LABEL_ULTDETT_FIELD_COMUNE_CONCESSIONE from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_MunicipalityPermit";
import LABEL_ULTDETT_FIELD_CERCA_COMUNE from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_SearchMunicipalityPlaceholder";
import LABEL_ULTDETT_FIELD_COMUNE from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_Municipality";
import LABEL_ULTDETT_FIELD_CODICE_COMUNE from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_MunicipalityCode";
import LABEL_ULTDETT_FIELD_SEZIONE_URBANA from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_UrbanSection";
import LABEL_ULTDETT_FIELD_FOGLIO_MAPPA from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_MapSheet";
import LABEL_ULTDETT_FIELD_PARTICELLA from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_Parcel";
import LABEL_ULTDETT_FIELD_SUBALTERNO_PARTICELLA from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_ParcelSubunit";
import LABEL_ULTDETT_FIELD_TIPO_EDIFICIO from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_BuildingType";
import LABEL_ULTDETT_FIELD_DICHIARA_DI_ESSERE from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_DeclareToBe";
import LABEL_ULTDETT_FIELD_ALTRO_TITOLO from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_OtherTitle";
import LABEL_ULTDETT_FIELD_ESSERE_DAL from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_SinceDate";
import LABEL_ULTDETT_FIELD_BIC_SWIFT from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Field_BicSwift";
import LABEL_ULTDETT_VALIDATION_REQUIRED_TIPO_SOMMINISTRAZIONE from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Validation_Required_SupplyType";
import LABEL_ULTDETT_VALIDATION_REQUIRED_DATI_SENSIBILI from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Validation_Required_SensitiveData";
import LABEL_ULTDETT_VALIDATION_REQUIRED_PROMO from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Validation_Required_Promo";
import LABEL_ULTDETT_VALIDATION_REQUIRED_USO_SERVIZIO from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Validation_Required_ServiceUse";
import LABEL_ULTDETT_VALIDATION_REQUIRED_REALIZZAZIONE from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Validation_Required_Realization";
import LABEL_ULTDETT_VALIDATION_REQUIRED_ALTRO_TITOLO from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Validation_Required_OtherTitle";
import LABEL_ULTDETT_VALIDATION_REQUIRED_ESSERE_DAL from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Validation_Required_SinceDate";
import LABEL_ULTDETT_VALIDATION_REQUIRED_DICHIARA_ESSERE from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Validation_Required_DeclareToBe";
import LABEL_ULTDETT_VALIDATION_REQUIRED_MODULI from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Validation_Required_Modules";
import LABEL_ULTDETT_VALIDATION_CATASTAL_REASON_REQUIRED from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Validation_CadastralReasonRequired";
import LABEL_ULTDETT_VALIDATION_REQUIRED_ATECO from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Validation_Required_Ateco";
import LABEL_ULTDETT_VALIDATION_REQUIRED_NR_DOMANDA_SANATORIA from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Validation_Required_SanatoriaRequestNumber";
import LABEL_ULTDETT_VALIDATION_REQUIRED_DOMANDA_SANATORIA_PRESENTATA_A from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Validation_Required_SanatoriaPresentedAt";
import LABEL_ULTDETT_VALIDATION_REQUIRED_DATA_DOMANDA_SANATORIA from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Validation_Required_SanatoriaDate";
import LABEL_ULTDETT_VALIDATION_SEZIONE_URBANA_FORMAT from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Validation_UrbanSectionFormat";
import LABEL_ULTDETT_VALIDATION_PARTICELLA_NUMERIC from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Validation_ParcelNumeric";
import LABEL_ULTDETT_VALIDATION_FOGLIO_MAPPA_NUMERIC from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Validation_MapSheetNumeric";
import LABEL_ULTDETT_UPDATE_SUCCESS_PREFIX from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Update_SuccessPrefix";
import LABEL_ULTDETT_UPDATE_DOC_IMHOFF_REQUIRED from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Update_ImhoffDocRequired";
import LABEL_ULTDETT_UPDATE_DOC_AUA_REQUIRED from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Update_AuaDocRequired";
import LABEL_ULTDETT_ERROR_ATECO_NOT_COHERENT from "@salesforce/label/c.AQP_PC_Voltura_UltDett_Error_AtecoNotCoherent";
import LABEL_FIELD_FAMILY_MEMBERS_COUNT from "@salesforce/label/c.AQP_PC_NuovoAllaccio_UltDett_Field_FamilyMembersCount";
import LABEL_FIELD_REQUIRED from "@salesforce/label/c.AQP_PC_Field_Required";
import LABEL_VALIDATION_MODULES_NUMBER_INVALID from "@salesforce/label/c.AQP_PC_NuovoAllaccio_UltDett_Validation_ModulesNumber_Invalid";
import LABEL_VALIDATION_MISSING_MOTIVAZIONE_DATI_CATASTALI from "@salesforce/label/c.AQP_PC_NuovoAllaccio_UltDett_Validation_MotivazioneCheckbox_Required";
import LABEL_FIELD_NOT_CADASTRAL_REGISTERED from "@salesforce/label/c.AQP_PC_NuovoAllaccio_UltDett_Field_NotCadastralRegistered";
import LABEL_FIELD_NOT_CADASTRABLE from "@salesforce/label/c.AQP_PC_NuovoAllaccio_UltDett_Field_NotCadastrable";
import LABEL_FIELD_SANATORIA_REQUEST_NUMBER from "@salesforce/label/c.AQP_PC_NuovoAllaccio_UltDett_Field_SanatoriaRequestNumber";
import LABEL_FIELD_SANATORIA_DATE from "@salesforce/label/c.AQP_PC_NuovoAllaccio_UltDett_Field_SanatoriaDate";
import LABEL_FIELD_WALL_OWNERSHIP from "@salesforce/label/c.AQP_PC_NuovoAllaccio_UltDett_Field_WallOwnership";
import LABEL_FIELD_SANATORIA_PRESENTED_AT from "@salesforce/label/c.AQP_PC_NuovoAllaccio_UltDett_Field_SanatoriaPresentedAt";
import LABEL_CONTRATTUALISTICA_DOMICILIAZIONE_MSG from "@salesforce/label/c.AQP_PC_Contrattualistica_Domiciliazione_msg"; // Data Richiesta: 20260409 - 20260409_Revisione Testi MyAQP_09042026.md - Item 24
import LABEL_SECTION_IMHOFF_AUTHORIZATION from "@salesforce/label/c.AQP_PC_NuovoAllaccio_UltDett_Section_ImhoffAuthorization";
import LABEL_FIELD_FROM_MUNICIPALITY from "@salesforce/label/c.AQP_PC_NuovoAllaccio_UltDett_Field_FromMunicipality";
import LABEL_FIELD_AUTHORIZATION_RELEASE_DATE from "@salesforce/label/c.AQP_PC_NuovoAllaccio_UltDett_Field_AuthorizationReleaseDate";
import LABEL_FIELD_AUTHORIZATION_NUMBER from "@salesforce/label/c.AQP_PC_NuovoAllaccio_UltDett_Field_AuthorizationNumber";
import LABEL_SECTION_INDUSTRIAL_DISCHARGE_AUTHORIZATION_AUA from "@salesforce/label/c.AQP_PC_NuovoAllaccio_UltDett_Section_IndustrialDischargeAuthorizationAua";
import LABEL_FIELD_AUA_AUTHORIZATION_NUMBER from "@salesforce/label/c.AQP_PC_NuovoAllaccio_UltDett_Field_AuaAuthorizationNumber";
import LABEL_FIELD_AUA_RELEASE_DATE from "@salesforce/label/c.AQP_PC_NuovoAllaccio_UltDett_Field_AuaReleaseDate";
import LABEL_VALIDATION_ISSUE_DATE_NOT_FUTURE from "@salesforce/label/c.AQP_PC_Documenti_Validation_DataRilascio_NotFuture";

export default class AQP_PC_Voltura_UltDett extends LightningElement {
    labels = {
        fieldFamilyMembersCount: LABEL_FIELD_FAMILY_MEMBERS_COUNT,
        validationModulesNumberInvalid: LABEL_VALIDATION_MODULES_NUMBER_INVALID,
        spinnerTitle: LABEL_SPINNER_TITLE,
        spinnerMessage: LABEL_SPINNER_MESSAGE,
        toastErrorTitle: LABEL_TOAST_ERROR_TITLE,
        requiredFieldsTitle: LABEL_UL_DETT_REQUIRED_FIELDS_TITLE,
        validationMissingMotivazioneDatiCatastali: LABEL_VALIDATION_MISSING_MOTIVAZIONE_DATI_CATASTALI,
        updateStatusTitle: LABEL_UL_DETT_UPDATE_STATUS_TITLE,
        atecoConsistencyTitle: LABEL_UL_DETT_ATECO_CONSISTENCY_TITLE,
        systemError: LABEL_UL_DETT_SYSTEM_ERROR,
        newConnection: LABEL_NEW_CONNECTION,
        fieldRequired: LABEL_FIELD_REQUIRED,
        fieldWallOwnership: LABEL_FIELD_WALL_OWNERSHIP,
        ibanLabel: LABEL_RECAP_IBAN,
        optionNone: LABEL_ULTDETT_OPTION_NONE,
        optionDomestic: LABEL_ULTDETT_OPTION_DOMESTIC,
        optionDomesticCondominium: LABEL_ULTDETT_OPTION_DOMESTIC_CONDOMINIUM,
        optionDomesticNonResident: LABEL_ULTDETT_OPTION_DOMESTIC_NON_RESIDENT,
        sectionTypology: LABEL_ULTDETT_SECTION_TIPOLOGIA,
        sectionRealization: LABEL_ULTDETT_SECTION_REALIZZAZIONE,
        sectionCadastralData: LABEL_ULTDETT_SECTION_DATI_CATASTALI,
        sectionOwnership: LABEL_ULTDETT_SECTION_TITOLARITA,
        sectionDirectDebit: LABEL_ULTDETT_SECTION_DOMICILIAZIONE,
        serviceUseLabel: LABEL_ULTDETT_FIELD_USO_SERVIZIO,
        domesticUseDetailLabel: LABEL_ULTDETT_FIELD_DETTAGLIO_USO_DOMESTICO,
        supplyTypeLabel: LABEL_ULTDETT_FIELD_TIPO_SOMMINISTRAZIONE,
        modulesLabel: LABEL_ULTDETT_FIELD_MODULI_NR,
        dischargeTypeLabel: LABEL_ULTDETT_FIELD_TIPO_SCARICO,
        nonDisconnectableLabel: LABEL_ULTDETT_FIELD_NON_DISALIMENTABILE,
        nonDisconnectabilityReasonLabel: LABEL_ULTDETT_FIELD_CAUSALE_NON_DISALIMENTABILITA,
        atecoCodeLabel: LABEL_ULTDETT_FIELD_CODICE_ATECO,
        atecoSearchPlaceholder: LABEL_ULTDETT_FIELD_CERCA_CODICE_ATECO,
        realizationLabel: LABEL_ULTDETT_FIELD_REALIZZAZIONE,
        buildingPermitNumberLabel: LABEL_ULTDETT_FIELD_NR_CONCESSIONE_EDILIZIA,
        buildingPermitReleaseDateLabel: LABEL_ULTDETT_FIELD_DATA_RILASCIO_CONCESSIONE,
        permitMunicipalityLabel: LABEL_ULTDETT_FIELD_COMUNE_CONCESSIONE,
        municipalitySearchPlaceholder: LABEL_ULTDETT_FIELD_CERCA_COMUNE,
        municipalityLabel: LABEL_ULTDETT_FIELD_COMUNE,
        municipalityCodeLabel: LABEL_ULTDETT_FIELD_CODICE_COMUNE,
        urbanSectionLabel: LABEL_ULTDETT_FIELD_SEZIONE_URBANA,
        mapSheetLabel: LABEL_ULTDETT_FIELD_FOGLIO_MAPPA,
        parcelLabel: LABEL_ULTDETT_FIELD_PARTICELLA,
        parcelSubunitLabel: LABEL_ULTDETT_FIELD_SUBALTERNO_PARTICELLA,
        buildingTypeLabel: LABEL_ULTDETT_FIELD_TIPO_EDIFICIO,
        declareToBeLabel: LABEL_ULTDETT_FIELD_DICHIARA_DI_ESSERE,
        otherTitleLabel: LABEL_ULTDETT_FIELD_ALTRO_TITOLO,
        sinceDateLabel: LABEL_ULTDETT_FIELD_ESSERE_DAL,
        bicSwiftLabel: LABEL_ULTDETT_FIELD_BIC_SWIFT,
        validationRequiredSupplyType: LABEL_ULTDETT_VALIDATION_REQUIRED_TIPO_SOMMINISTRAZIONE,
        validationRequiredSensitiveData: LABEL_ULTDETT_VALIDATION_REQUIRED_DATI_SENSIBILI,
        validationRequiredPromo: LABEL_ULTDETT_VALIDATION_REQUIRED_PROMO,
        validationRequiredServiceUse: LABEL_ULTDETT_VALIDATION_REQUIRED_USO_SERVIZIO,
        validationRequiredRealization: LABEL_ULTDETT_VALIDATION_REQUIRED_REALIZZAZIONE,
        validationRequiredOtherTitle: LABEL_ULTDETT_VALIDATION_REQUIRED_ALTRO_TITOLO,
        validationRequiredSinceDate: LABEL_ULTDETT_VALIDATION_REQUIRED_ESSERE_DAL,
        validationRequiredDeclareToBe: LABEL_ULTDETT_VALIDATION_REQUIRED_DICHIARA_ESSERE,
        validationRequiredModules: LABEL_ULTDETT_VALIDATION_REQUIRED_MODULI,
        validationCadastralReasonRequired: LABEL_ULTDETT_VALIDATION_CATASTAL_REASON_REQUIRED,
        validationRequiredAteco: LABEL_ULTDETT_VALIDATION_REQUIRED_ATECO,
        validationRequiredSanatoriaRequestNumber: LABEL_ULTDETT_VALIDATION_REQUIRED_NR_DOMANDA_SANATORIA,
        validationRequiredSanatoriaPresentedAt: LABEL_ULTDETT_VALIDATION_REQUIRED_DOMANDA_SANATORIA_PRESENTATA_A,
        validationRequiredSanatoriaDate: LABEL_ULTDETT_VALIDATION_REQUIRED_DATA_DOMANDA_SANATORIA,
        validationUrbanSectionFormat: LABEL_ULTDETT_VALIDATION_SEZIONE_URBANA_FORMAT,
        validationParcelNumeric: LABEL_ULTDETT_VALIDATION_PARTICELLA_NUMERIC,
        validationMapSheetNumeric: LABEL_ULTDETT_VALIDATION_FOGLIO_MAPPA_NUMERIC,
        updateSuccessPrefix: LABEL_ULTDETT_UPDATE_SUCCESS_PREFIX,
        updateImhoffDocRequired: LABEL_ULTDETT_UPDATE_DOC_IMHOFF_REQUIRED,
        updateAuaDocRequired: LABEL_ULTDETT_UPDATE_DOC_AUA_REQUIRED,
        errorAtecoNotCoherent: LABEL_ULTDETT_ERROR_ATECO_NOT_COHERENT,
        fieldNotCadastralRegistered: LABEL_FIELD_NOT_CADASTRAL_REGISTERED,
        fieldNotCadastrable: LABEL_FIELD_NOT_CADASTRABLE,
        fieldSanatoriaRequestNumber: LABEL_FIELD_SANATORIA_REQUEST_NUMBER,
        fieldSanatoriaDate: LABEL_FIELD_SANATORIA_DATE,
        fieldSanatoriaPresentedAt: LABEL_FIELD_SANATORIA_PRESENTED_AT,
        domiciliazioneMsg: LABEL_CONTRATTUALISTICA_DOMICILIAZIONE_MSG, // Data Richiesta: 20260409 - 20260409_Revisione Testi MyAQP_09042026.md - Item 24
        sectionImhoffAuthorization: LABEL_SECTION_IMHOFF_AUTHORIZATION,
        fieldFromMunicipality: LABEL_FIELD_FROM_MUNICIPALITY,
        fieldAuthorizationReleaseDate: LABEL_FIELD_AUTHORIZATION_RELEASE_DATE,
        fieldAuthorizationNumber: LABEL_FIELD_AUTHORIZATION_NUMBER,
        sectionIndustrialDischargeAuthorizationAua: LABEL_SECTION_INDUSTRIAL_DISCHARGE_AUTHORIZATION_AUA,
        fieldAuaAuthorizationNumber: LABEL_FIELD_AUA_AUTHORIZATION_NUMBER,
        fieldAuaReleaseDate: LABEL_FIELD_AUA_RELEASE_DATE,
        validationIssueDateNotFuture: LABEL_VALIDATION_ISSUE_DATE_NOT_FUTURE
    };

    @api recordId;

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
    @wire(getPicklistValues, { recordTypeId: "012000000000000AAA", fieldApiName: TIPO_SOMMIN })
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
    tipoEdificioPicklistTemp = [];
    uso_servizioPicklist = [];
    uso_domPicklist = [];
    non_disPicklist = [];
    causale_disPicklist = [];
    tipo_scaricoPicklist = [];
    tipo_somm = [];
    showSpinner = false;

    uso_servizioPicklistTemp = [];
    uso_domPicklistTemp = [];
    non_disPicklistTemp = [];
    causale_disPicklistTemp = [];
    propMuroPicklistTemp = [];
    tipo_scaricoPicklistTemp = [];
    realizzazionePicklistTemp = [];
    diEsserePicklistTemp = [];
    tipoImpiantoAllow = ["IDSE", "IISE", "IDMP", "IDMA", "IIMA", "IIMP", "FOAL"];

    listaValoriCausaliCommerciale = [];
    configDisalim = {};

    @api autorizzazioneAuaObbligatoria = false;
    // Data Richiesta: 20260409 - 20260409_Revisione Testi MyAQP_09042026.md - Item 24
    isDomiciliazione = false;

    get showIbanBic() {
        return this.isDomiciliazione;
    }

    handleDomiciliazioneChange(event) {
        this.isDomiciliazione = event.target.checked;
    }
    // end Item 24
    @api getDataForVoltura() {
        // Data Richiesta: 20260402 - 20260402_Dettaglio_ISSUE_02042026.md - Item 31
        this.setDefaultUrbanSection();
        this.sanitizeHiddenPropertyFields();
        return {
            ultDett: this.ulterioriDettagliRecord,
            autorizzazioneAuaObbligatoria: this.autorizzazioneAuaObbligatoria
        };
    }

    // Data Richiesta: 20260402 - 20260402_Dettaglio_ISSUE_02042026.md - Item 29
    get todayDate() {
        return new Date().toISOString().split("T")[0];
    }

    sanitizeHiddenPropertyFields() {
        if (!this.ulterioriDettagliRecord) {
            return;
        }
        this.ulterioriDettagliRecord.AQP_Dichiarazione_muro_del_contatore__c = null;
        this.ulterioriDettagliRecord.AQP_Tipo_Edificio__c = null;
    }

    // Data Richiesta: 20260402 - 20260402_Dettaglio_ISSUE_02042026.md - Item 31
    setDefaultUrbanSection() {
        if (!this.ulterioriDettagliRecord.AQP_Sezione_urbana__c) {
            this.ulterioriDettagliRecord.AQP_Sezione_urbana__c = "U";
        }
    }

    // Data Richiesta: 20260402 - 20260402_Dettaglio_ISSUE_02042026.md - Item 30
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

        // Data Richiesta: 20260421 - Gestione visibilita dati catastali
        const nonAccatastatoEl = this.template.querySelector('[data-id="AQP_Non_Accatastato__c"]');
        const nonAccatastabileEl = this.template.querySelector('[data-id="AQP_Non_Accatastabile__c"]');
        if (nonAccatastatoEl?.checked || nonAccatastabileEl?.checked) {
            this.ulterioriDettagliRecord.AQP_Comune__c = "";
            this.getShowDatiCatastali = false;
        } else {
            this.getShowDatiCatastali = true;
            setTimeout(() => {
                this.template.querySelector("[data-id='codComune']")?.callSearch(this.ulterioriDettagliRecord.AQP_Comune__c);
            }, 200);
        }
        if (this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c == "010_DOMESTICO" || this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c == "012_DOMESTICO_COND") {
            this.showNumComp = true;
        } else {
            this.showNumComp = false;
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
        // Data Richiesta: 20260402 - 20260402_Dettaglio_ISSUE_02042026.md - Item 31
        this.setDefaultUrbanSection();
        this.sanitizeHiddenPropertyFields();
        this.scaricoTemp = this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c;
        if (this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c == "010_DOMESTICO") {
            this.ulterioriDettagliRecord.AQP_Dettaglio_Uso_Domestico__c = this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c;
        }

        this.initDisalimentabilita();
        this.initTipoScarico();
        this.initUsoServizio();
        this.evaluateUsoServizioState();
        this.setVisibilita();
        getAtecoDesc({ recordId: this.ulterioriDettagliRecord.AQP_Codice_Ateco__c })
            .then((res) => {
                if (res) {
                    this.ulterioriDettagliRecord.AQP_Descrizione__c = res.AQP_Descrizione__c;
                    this.ulterioriDettagliRecord.AQP_Documenti_Aggiuntivi__c = res.AQP_Documenti_Aggiuntivi__c;
                    this.listaValoriCausaliCommerciale = res.AQP_Valori_Causali_non_Disalimentabilita__c != undefined ? res.AQP_Valori_Causali_non_Disalimentabilita__c.split(";") : [];
                    this.flagletteraAT = res.AQP_Lettera_Categoria_Attivita_AT__c != undefined;
                    this.flagletteraAB = res.AQP_Lettera_Categoria_Attivit_AB__c != undefined;
                    this.flagScarico = res.AQP_Scarico_da_Autorizzare__c;
                    this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c = res.AQP_Uso_del_servizio__c;
                    this.ulterioriDettagliRecord.AQP_Uso_Servizio__c = res.AQP_Uso_del_servizio__c;
                }
                this.initTipoScarico();
                this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c = this.scaricoTemp;
                this.initConfigDisalimentabilita();
                setTimeout(() => {
                    this.template.querySelector("[data-id='codAteco']").callSearch(this.ulterioriDettagliRecord.AQP_Codice_Ateco__c);
                }, 200);
            })
            .catch((error) => {
                console.error("Errore: ", error);
                this.showSpinner = false;
            });
        getComuneCod({ recordId: this.ulterioriDettagliRecord.AQP_Comune__c })
            .then((res) => {
                this.ulterioriDettagliRecord.AQP_Codice__c = res?.AQP_CODICE_COMUNE__c;

                setTimeout(() => {
                    this.template.querySelector("[data-id='codComune']")?.callSearch(this.ulterioriDettagliRecord.AQP_Comune__c);
                    this.template.querySelector("[data-id='codComuneConc']")?.callSearch(this.ulterioriDettagliRecord.AQP_ComuneConcessione__c);
                    this.template.querySelector("[data-id='codComuneAutorizzazione']")?.callSearch(this.ulterioriDettagliRecord.AQP_Dal_Comune__c);
                }, 200);
            })
            .catch((error) => {
                console.error("Errore: ", error);
                this.showSpinner = false;
            });
        this.uso_domPicklist = this.uso_domPicklistTemp;
        this.non_disPicklist = this.non_disPicklistTemp;
        this.causale_disPicklist = this.causale_disPicklistTemp;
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
            picklistTemp = this.template.querySelector('[data-id="AQP_Tipo_Somministrazione__c"]');
            if (picklistTemp) {
                picklistTemp.value = "";
                if (this.ulterioriDettagliRecord.AQP_Tipo_Somministrazione__c) picklistTemp.value = this.ulterioriDettagliRecord.AQP_Tipo_Somministrazione__c;
            }
            this.showSpinner = false;
        }, 1000);

        setTimeout(() => {
            this.setVisibilita();
        }, 200);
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
            setTimeout(() => {
                if (this.template.querySelector('[data-id="AQP_Tipo_di_scarico__c"]')) {
                    this.template.querySelector('[data-id="AQP_Tipo_di_scarico__c"]').options = this.tipo_scaricoPicklist;
                }
            }, 200);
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
        if (this.ulterioriDettagliRecord.AQP_Uso_Servizio__c == "030_INDUSTRIALE" || this.ulterioriDettagliRecord.AQP_Uso_Servizio__c == "020_COMMERCIALE") {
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
                    if (codInp) codInp.value = res.AQP_CODICE_COMUNE__c;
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
                var found = false;
                for (var uso of this.uso_servizioPicklist) {
                    if (uso.value == this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c) {
                        found = true;
                    }
                }

                if (!found) {
                    this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c = "";
                    var picklistTemp1 = this.template.querySelector('[data-id="AQP_Uso_Servizio_Dipendente__c"]');
                    if (picklistTemp1) {
                        picklistTemp1.value = "";
                        if (this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c) picklistTemp1.value = this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c;
                    }
                }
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
        } else if (fieldName == "AQP_Tipo_Somministrazione__c") {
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
            if (this.ulterioriDettagliRecord.AQP_Uso_Servizio__c == "030_INDUSTRIALE" || this.ulterioriDettagliRecord.AQP_Uso_Servizio__c == "020_COMMERCIALE") {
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
            setTimeout(() => {
                if (this.template.querySelector('[data-id="AQP_Tipo_di_scarico__c"]')) {
                    this.template.querySelector('[data-id="AQP_Tipo_di_scarico__c"]').options = this.tipo_scaricoPicklist;
                }
            }, 200);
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

                    this.initConfigDisalimentabilita();
                    //[END MOD A.A. 04/12/2023] @Author:a.alberini@almaviva.it @Description:
                    this.configCausali();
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
        /* VECCHIO METODO SENZA LABEL TRADOTTE
        if (event.detail.labelObj == "Codice Ateco") {
            this.changeAteco(event.detail.selectedId);
        } else if (event.detail.labelObj == "Comune") {
            this.changeComune(event.detail.selectedId);
        } else if (event.detail.labelObj == "Dal Comune") {
            this.ulterioriDettagliRecord.AQP_Dal_Comune__c = event.detail.selectedId;
        } else {
            this.ulterioriDettagliRecord.AQP_ComuneConcessione__c = event.detail.selectedId;
        }
        */
        if (event.detail.labelObj == this.labels.atecoCodeLabel) {
            this.changeAteco(event.detail.selectedId);
        } else if (event.detail.labelObj == this.labels.municipalityLabel) {
            this.changeComune(event.detail.selectedId);
        } else if (event.detail.labelObj == this.labels.fieldFromMunicipality) {
            this.ulterioriDettagliRecord.AQP_Dal_Comune__c = event.detail.selectedId;
        } else if (event.detail.labelObj == this.labels.permitMunicipalityLabel) {
            this.ulterioriDettagliRecord.AQP_ComuneConcessione__c = event.detail.selectedId;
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
        /*if (!this.showAteco) {
                    this.ulterioriDettagliRecord.AQP_Descrizione__c = "";
                    this.ulterioriDettagliRecord.AQP_Codice_Ateco__c = "";
                }*/
        if (!this.getShowConcessioni) {
            this.ulterioriDettagliRecord.AQP_Nr_Concessione_edilizia__c = "";
            this.ulterioriDettagliRecord.AQP_Data_rilascio_concessione__c = undefined;
            this.ulterioriDettagliRecord.AQP_ComuneConcessione__c = "";
        }
        if (!this.showCausaliDis) {
            this.ulterioriDettagliRecord.AQP_Causale_Non_disalimentabilita__c = "";
        }
        if (!this.showNumComp) {
            this.ulterioriDettagliRecord.AQP_Nr_Componenti_familiari__c = "";
        }
        // Data Richiesta: 20260402 - 20260402_Dettaglio_ISSUE_02042026.md - Item 31
        this.setDefaultUrbanSection();
        var isValid = true;

        var tempCmpHtml = this.template.querySelector('[data-id="AQP_Tipo_Somministrazione_Dipendente__c"]');
        if (this.isEmpty(this.template.querySelector('[data-id="AQP_Tipo_Somministrazione_Dipendente__c"]').value)) {
            //this.showLwrToast("", "Il campo 'Uso Servizio' è obbligatorio", "error");
            tempCmpHtml.setCustomValidity(this.labels.fieldRequired);
            tempCmpHtml.reportValidity();
            isValid = false;
            /* this.showLwrToast(this.labels.requiredFieldsTitle, this.labels.validationRequiredSupplyType, "error");
            return; */
        }

        tempCmpHtml = this.template.querySelector('[data-id="AQP_Uso_Servizio_Dipendente__c"]');
        if (this.isEmpty(tempCmpHtml.value)) {
            //this.showLwrToast("", "Il campo 'Uso Servizio' è obbligatorio", "error");
            tempCmpHtml.setCustomValidity(this.labels.fieldRequired);
            tempCmpHtml.reportValidity();
            isValid = false;
        } else {
            this.ulterioriDettagliRecord.AQP_Uso_Servizio__c = this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c;
        }

        // Data Richiesta: 20260421 - Validazione condizionale dati catastali
        this.setDefaultUrbanSection();
        const isCadastralRequiredVolt = this.template.querySelector('[data-id="AQP_Non_Accatastato__c"]')?.checked === false && this.template.querySelector('[data-id="AQP_Non_Accatastabile__c"]')?.checked === false;

        if (isCadastralRequiredVolt) {
            tempCmpHtml = this.template.querySelector('[data-id="AQP_Immobile__c"]');
            if (this.isEmpty(this.template.querySelector('[data-id="AQP_Immobile__c"]').value)) {
                tempCmpHtml.setCustomValidity(this.labels.fieldRequired);
                tempCmpHtml.reportValidity();
                isValid = false;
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
                isValid = false;
                tempCmpHtml.setCustomValidity(this.labels.fieldRequired);
                tempCmpHtml.reportValidity();
            }
            if (this.isEmpty(this.ulterioriDettagliRecord.AQP_Domanda_in_Sanatoria_presentata_a__c)) {
                tempCmpHtml = this.template.querySelector('[data-id="AQP_Domanda_in_Sanatoria_presentata_a__c"]');
                isValid = false;
                tempCmpHtml.setCustomValidity(this.labels.fieldRequired);
                tempCmpHtml.reportValidity();
            }
            if (this.isEmpty(this.ulterioriDettagliRecord.AQP_In_Data__c)) {
                tempCmpHtml = this.template.querySelector('[data-id="AQP_In_Data__c"]');
                isValid = false;
                tempCmpHtml.setCustomValidity(this.labels.fieldRequired);
                tempCmpHtml.reportValidity();
            }
        }

        /*if (this.isEmpty(this.template.querySelector('[data-id="AQP_Desc_Tipo_Impianto__c"]').value)) {
            this.showLwrToast(this.labels.requiredFieldsTitle, "Il campo 'Desc. Tipo Impianto' è obbligatorio", "error");
            return;
        }

        if (this.isDisableInnSenzaPrev == false && this.isEmpty(this.template.querySelector('[data-id="AQP_Tipo_allaccio_da_realizzare_Dipend__c"]').value)) {
            this.showLwrToast(this.labels.requiredFieldsTitle, "Il campo 'Tipo allaccio da realizzare' è obbligatorio", "error");
            return;
        }*/
        tempCmpHtml = this.template.querySelector('[data-id="AQP_Titolare__c"]');
        if (this.template.querySelector('[data-id="AQP_Di_essere__c"]').value === "3" && (this.template.querySelector('[data-id="AQP_Titolare__c"]').value === null || this.template.querySelector('[data-id="AQP_Titolare__c"]').value === "" || this.template.querySelector('[data-id="AQP_Titolare__c"]').value === undefined)) {
            isValid = false;
            tempCmpHtml.setCustomValidity(this.labels.fieldRequired);
            tempCmpHtml.reportValidity();
        }

        if (isCadastralRequiredVolt) {
            tempCmpHtml = this.template.querySelector('[data-id="AQP_Essere_dal__c"]');
            if (this.isEmpty(tempCmpHtml.value)) {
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
                isValid = false;
                tempCmpHtml.setCustomValidity(this.labels.fieldRequired);
                tempCmpHtml.reportValidity();
            }
        }

        /*tempCmpHtml = this.template.querySelector('[data-id="AQP_Nr_Componenti_familiari__c"]');
        if (this.showNumComp && this.isEmpty(tempCmpHtml.value)) {
            isValid = false;
            tempCmpHtml.setCustomValidity(this.labels.fieldRequired);
            tempCmpHtml.reportValidity();
        }*/
        /*if (this.showNumComp && this.ulterioriDettagliRecord.AQP_Nr_Componenti_familiari__c <= 0) {
            isValid = false;
            tempCmpHtml.setCustomValidity(this.labels.validationModulesNumberInvalid);
            tempCmpHtml.reportValidity();
        }*/
        tempCmpHtml = this.template.querySelector('[data-id="AQP_Moduli_Impegnativi_Contr_Nr__c"]');
        if (this.isEmpty(this.template.querySelector('[data-id="AQP_Moduli_Impegnativi_Contr_Nr__c"]').value) && this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c != "080_OCCASIONALE" && this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c != "090_ANTINCENDIO_CM" && this.ulterioriDettagliRecord.AQP_Uso_Servizio_Dipendente__c != "140_FONTE_ALTER") {
            isValid = false;
            tempCmpHtml.setCustomValidity(this.labels.fieldRequired);
            tempCmpHtml.reportValidity();
        }
        if (this.ulterioriDettagliRecord.AQP_Moduli_Impegnativi_Contr_Nr__c <= 0) {
            isValid = false;
            tempCmpHtml.setCustomValidity(this.labels.validationModulesNumberInvalid);
            tempCmpHtml.reportValidity();
        }

        if (isCadastralRequiredVolt) {
            if (this.isEmpty(this.ulterioriDettagliRecord.AQP_Comune__c)) {
                this.template.querySelector("[data-id='codComune']")?.setCustomValidity(this.labels.fieldRequired);
                isValid = false;
            }

            if (this.isEmpty(this.template.querySelector('[data-id="AQP_Foglio_di_mappa__c"]')?.value)) {
                tempCmpHtml = this.template.querySelector('[data-id="AQP_Foglio_di_mappa__c"]');
                if (tempCmpHtml) {
                    tempCmpHtml.setCustomValidity(this.labels.fieldRequired);
                    tempCmpHtml.reportValidity();
                }
                isValid = false;
            }

            if (this.isEmpty(this.template.querySelector('[data-id="AQP_Particella__c"]')?.value)) {
                tempCmpHtml = this.template.querySelector('[data-id="AQP_Particella__c"]');
                if (tempCmpHtml) {
                    tempCmpHtml.setCustomValidity(this.labels.fieldRequired);
                    tempCmpHtml.reportValidity();
                }
                isValid = false;
            }
        }

        if (this.isEmpty(this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c)) {
            tempCmpHtml = this.template.querySelector('[data-id="AQP_Tipo_di_scarico__c"]');
            tempCmpHtml.setCustomValidity(this.labels.fieldRequired);
            tempCmpHtml.reportValidity();
            isValid = false;
        }
        if (this.shouldRequireImhoff()) {
            if (this.isEmpty(this.template.querySelector('[data-id="AQP_Il__c"]').value) || this.isEmpty(this.ulterioriDettagliRecord.AQP_Dal_Comune__c) || this.isEmpty(this.template.querySelector('[data-id="AQP_Nr_Autorizzazione__c"]').value)) {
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

            if (this.isEmpty(auaNumberCmp?.value) || this.isEmpty(auaDateValue) || isAuaDateInFuture) {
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

        if (!isValid) {
            return;
        }
        var res;
        try {
            // Data Richiesta: 20260402 - 20260402_Dettaglio_ISSUE_02042026.md - Item 31
            this.setDefaultUrbanSection();
            this.sanitizeHiddenPropertyFields();
            res = await updateUlterioriDettagli({ jsonUpdateDettagli: JSON.stringify(this.ulterioriDettagliRecord) });
        } catch (e) {
            this.showLwrToast(this.labels.toastErrorTitle, e.body.message, "error");
            return false;
        }

        console.log(this.ulterioriDettagliRecord);
        if (res == "OK") {
            var messaggio = "";
            if (this.shouldRequireImhoff() && this.ulterioriDettagliRecord.AQP_Case__r.AQP_Processo__c !== "Nuovo Contratto") {
                messaggio = "\n" + this.labels.updateImhoffDocRequired;
            } // MOD 12/01/2024 Author:d.basso@almaviva.it
            if (this.flagScarico && this.ulterioriDettagliRecord.AQP_Tipo_di_scarico__c == "AT_RFIND") {
                messaggio = messaggio + "\n" + this.labels.updateAuaDocRequired;
                this.autorizzazioneAuaObbligatoria = true;
            }

            //this.showLwrToast(this.labels.updateStatusTitle, this.labels.updateSuccessPrefix + messaggio, "success");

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

    //RM FIX AGGIUNTA SPINNER
    isLoading = false;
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
}