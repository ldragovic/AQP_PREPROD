import { LightningElement, api } from "lwc";
import REGISTRATION_REQ_LABEL from '@salesforce/label/c.AQP_PC_RegistrationReq';
import NATURAL_PERSON_LABEL from '@salesforce/label/c.AQP_PC_Persona_Fisica';
import PERSONAL_DATA_LABEL from '@salesforce/label/c.AQP_PC_Personal_Data';
import NAME_LABEL from '@salesforce/label/c.AQP_PC_Name';
import LASTNAME_LABEL from '@salesforce/label/c.AQP_PC_Lastname';
import NATIONALITY_LABEL from '@salesforce/label/c.AQP_PC_Nationality';;
import TAX_ID_LABEL from '@salesforce/label/c.AQP_PC_TaxIdCode';
import GENDER_LABEL from '@salesforce/label/c.AQP_PC_Gender';
import BIRTHDATE_LABEL from '@salesforce/label/c.AQP_PC_Birthdate';
import BIRTH_PROVINCE_LABEL from '@salesforce/label/c.AQP_PC_Birth_Province';
import BIRTH_PLACE_LABEL from '@salesforce/label/c.AQP_PC_birthplace';
import VERIFY_CONTACTS_LABEL from '@salesforce/label/c.AQP_PC_VerifyContacts';;
import EMAIL_LABEL from '@salesforce/label/c.AQP_PC_Email';
import EMAIL_CONFIRM_LABEL from '@salesforce/label/c.AQP_PC_EmailConfirm';
import MOBILE_PHONE_LABEL from '@salesforce/label/c.AQP_PC_MobilePhone';
import PRIVATE_AREA_LABEL from '@salesforce/label/c.AQP_PC_PrivateAreaAccess';
import PASSWORD_LABEL from '@salesforce/label/c.AQP_PC_Password';
import PASS_CONFIRM_LABEL from '@salesforce/label/c.AQP_PC_PasswordConfirm';
import EMAIL_VERIFY_LABEL from '@salesforce/label/c.AQP_PC_EmailVerify';
import PHONE_VERIFY_LABEL from '@salesforce/label/c.AQP_PC_PhoneVerify';
import PW_SECURITY_LABEL from '@salesforce/label/c.AQP_PC_PasswordSecurityBlock';
import EMAIL_CONF_HELP_LABEL from '@salesforce/label/c.AQP_PC_EmailConfirmHelp';
import TAX_ID_HELP_LABEL from '@salesforce/label/c.AQP_PC_TaxIdHelp';
import REG_COMPLETE_LABEL from '@salesforce/label/c.AQP_PC_RegComplete';
import BACK_LABEL from '@salesforce/label/c.AQP_PC_Back';
import INFO_PRIVACY_LABEL from '@salesforce/label/c.AQP_PC_Info_Privacy';
import PROFILE_SELECTION_LABEL from '@salesforce/label/c.AQP_PC_ProfileSelection';

export default class AQP_MobileLwcTemplate extends LightningElement {
  @api maxHeight;

  registrationReqLabel =  REGISTRATION_REQ_LABEL;
  naturalPersonLabel =  NATURAL_PERSON_LABEL;
  personalDataLabel =  PERSONAL_DATA_LABEL;
  nameLabel =  NAME_LABEL;
  lastNameLabel =  LASTNAME_LABEL;
  nationalityLabel =  NATIONALITY_LABEL;
  taxIdLabel =  TAX_ID_LABEL;
  genderLabel =  GENDER_LABEL;
  birthDateLabel =  BIRTHDATE_LABEL;
  birthProvinceLabel =  BIRTH_PROVINCE_LABEL;
  birthPlaceLabel =  BIRTH_PLACE_LABEL;
  verifyContactsLabel =  VERIFY_CONTACTS_LABEL;
  emailLabel =  EMAIL_LABEL;
  emailConfirmLabel =  EMAIL_CONFIRM_LABEL;
  mobilePhoneLabel =  MOBILE_PHONE_LABEL;
  privateAreaLabel =  PRIVATE_AREA_LABEL;
  passwordLabel =  PASSWORD_LABEL;
  passConfirmLabel =  PASS_CONFIRM_LABEL;
  emailVerifyLabel =  EMAIL_VERIFY_LABEL;
  phoneVerifyLabel =  PHONE_VERIFY_LABEL;
  pwSecurityLabel =  PW_SECURITY_LABEL;
  emailConfHelpLabel =  EMAIL_CONF_HELP_LABEL;
  taxIdHelpLabel =  TAX_ID_HELP_LABEL;
  regCompleteLabel =  REG_COMPLETE_LABEL;
  backLabel =  BACK_LABEL;
  infoPrivacyLabel =  INFO_PRIVACY_LABEL;
  profileSelectionLabel =  PROFILE_SELECTION_LABEL;

  options = [
    { label: "Italiana", value: "Italiana" },
    { label: "German", value: "German" },
    { label: "Spanish", value: "Spanish" }
  ];

  handleChange(event) {
    console.log(event.target.value);
  }

  handleClick(event) {
    console.log("CLICK");
  }
}