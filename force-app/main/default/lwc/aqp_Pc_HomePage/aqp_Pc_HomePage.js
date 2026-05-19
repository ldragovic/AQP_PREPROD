import { LightningElement, wire } from "lwc";
import { getRecord } from "lightning/uiRecordApi";
import USER_ID from "@salesforce/user/Id";
import USER_FIRST_NAME_FIELD from "@salesforce/schema/User.FirstName";
import USER_NAME_FIELD from "@salesforce/schema/User.Name";

import waterDrop from "@salesforce/resourceUrl/AQP_PC_PHOTO_1";
import pipesImage from "@salesforce/resourceUrl/AQP_PC_PHOTO_2";
import newsImage from "@salesforce/resourceUrl/AQP_PC_PHOTO_3";
import LABEL_WELCOME from "@salesforce/label/c.AQP_PC_HomepageWelc";
import LABEL_SUBTITLE from "@salesforce/label/c.AQP_PC_HomepageSubtitle";

export default class Aqp_Pc_HomePage extends LightningElement {
  waterDropUrl = waterDrop;
  pipesImageUrl = pipesImage;
  newsImageUrl = newsImage;
  userFirstName = "";

  labels = {
    welcome: LABEL_WELCOME,
    subtitle: LABEL_SUBTITLE
  };

  // Data Richiesta: 20260401 - 20260401_Revisione Testi MyAqp_01042026.md - Item 9
  @wire(getRecord, {
    recordId: USER_ID,
    fields: [USER_FIRST_NAME_FIELD, USER_NAME_FIELD]
  })
  wiredUser({ data }) {
    if (!data) {
      return;
    }
    const firstName = data.fields.FirstName?.value;
    const fullName = data.fields.Name?.value || "";
    this.userFirstName = (
      firstName ||
      fullName.split(" ")[0] ||
      ""
    ).toUpperCase();
  }

  get formattedWelcome() {
    return this.labels.welcome.replace("{0}", this.userFirstName);
  }
}