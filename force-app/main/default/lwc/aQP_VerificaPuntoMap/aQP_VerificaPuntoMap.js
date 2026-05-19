/**
 * Created by fabriziocitro on 02/07/25.
 */

import { api, LightningElement } from "lwc";
import saveUbiImp from "@salesforce/apex/AQP_PC_UlterioriDettagli_Utility.saveUbicazioneImpianto";
import LABEL_PLANT_LOCATION_TITLE from "@salesforce/label/c.AQP_PC_Plant_Location_Title";
import LABEL_ADDRESS from "@salesforce/label/c.AQP_PC_Label_Indirizzo";
import LABEL_STREET_NUMBER from "@salesforce/label/c.AQP_PC_StreetNumber";
import LABEL_CITY from "@salesforce/label/c.AQP_PC_Label_Citta";
import LABEL_MAP_INSTRUCTION from "@salesforce/label/c.AQP_PC_VerificaPuntoMap_Map_Instruction";
import LABEL_MAP_AVAILABILITY_INFO from "@salesforce/label/c.AQP_PC_VerificaPuntoMap_Map_Availability_Info";
import LABEL_SELECTED_ADDRESS_TITLE from "@salesforce/label/c.AQP_PC_VerificaPuntoMap_Selected_Address";
import LABEL_CONTINUE_REQUEST from "@salesforce/label/c.AQP_PC_VerificaPuntoMap_Continue_Request";
import LABEL_COORDINATE_ESRI_NON_COMPLETE from "@salesforce/label/c.AQP_PC_CoordinateESRI_non_complete";

export default class AQP_VerificaPuntoMap extends LightningElement {
    labels = {
        plantLocationTitle: LABEL_PLANT_LOCATION_TITLE,
        address: LABEL_ADDRESS,
        streetNumber: LABEL_STREET_NUMBER,
        city: LABEL_CITY,
        mapInstruction: LABEL_MAP_INSTRUCTION,
        mapAvailabilityInfo: LABEL_MAP_AVAILABILITY_INFO,
        selectedAddressTitle: LABEL_SELECTED_ADDRESS_TITLE,
        continueRequest: LABEL_CONTINUE_REQUEST,
        coordinateEsriNonComplete: LABEL_COORDINATE_ESRI_NON_COMPLETE
    };

    @api
    caseId;

    @api ubiObject;

    address = "Via Cognetti";
    addNum = "36";
    city = "Bari";
    postal = "70121";

    rAddress = "";
    rAddNum = "";
    rCity = "";
    rPostal = "";
    rPoint = "";
    rLat = "";
    rLong = "";

    mapIframe = null;
    allowedMapOrigin = "https://portalsit.aqp.it";
    debugMapPayload = true;

    showDetails = false;
    disabledInput = true;
    showCoordinateIncompleteMessage = false;

    handleAddressChange(event) {
        this.rAddress = event.detail.value;
    }

    handleAddNumChange(event) {
        this.rAddNum = event.detail.value;
    }

    handleCityChange(event) {
        this.city = event.detail.value;
    }

    handlePostalChange(event) {
        this.postal = event.detail.value;
    }

    clearPage() {
        this.address = "";
        this.addNum = "";
        this.city = "";
        this.postal = "";
        this.clearResults();
    }

    clearResults() {
        this.rAddress = "";
        this.rAddNum = "";
        this.rCity = "";
        this.rPostal = "";
        this.rPoint = "";
        this.showCoordinateIncompleteMessage = false;
    }

    @api
    getData() {
        var obj = {};
        obj.city = this.rCity;
        obj.address = this.rAddress;
        obj.num = this.rAddNum;
        obj.coord = this.rPoint;
        obj.postal = this.rPostal;
        obj.rLat = this.rLat;
        obj.rLong = this.rLong;
        return obj;
    }

    @api
    async saveData() {
        const result = await saveUbiImp({ caseId: this.caseId, via: this.rAddress, civico: this.rAddNum, comune: this.rCity, codicePostale: this.rPostal, lat: this.rLat, longi: this.rLong });
        return result;
    }

    sendAddress() {
        const message = {
            Address: this.address,
            AddNum: this.addNum,
            City: this.city,
            Postal: this.postal
        };

        if (this.mapIframe && this.mapIframe.contentWindow) {
            this.mapIframe.contentWindow.postMessage(message, "https://portalsit.aqp.it");
        }
    }

    initListener() {
        window.addEventListener("message", this.receiveMessage.bind(this), false);
        this.mapIframe = this.template.querySelector("iframe");
    }

    isFirstRender = true;
    receiveMessage(event) {
        if (event.origin !== this.allowedMapOrigin) {
            return;
        }

        if (this.debugMapPayload) {
            console.log("AQP map raw data:", event.data);
            console.log("AQP map keys:", Object.keys(event.data || {}));
            console.table(event.data);
        }

        const data = event.data;
        if (data.x != undefined && data.y != undefined) {
            this.rAddress = data.Address || "";
            this.rAddNum = data.AddNum || "";
            this.rCity = data.City || "";
            this.rPostal = data.Postal || "";
            this.rPoint = data.y && data.x && data.spatialReference?.wkid ? `Y: ${data.y} X: ${data.x} WKID: ${data.spatialReference.wkid}` : "";
            this.rLat = data.y;
            this.rLong = data.x;
            if (this.rAddress.trim().endsWith(" " + this.rAddNum)) {
                this.rAddress = this.rAddress.trim().slice(0, -(" " + this.rAddNum).length);
            }
            this.showCoordinateIncompleteMessage = this.rAddress.trim() === "" || this.rAddNum.trim() === "";
            this.showDetails = true;
            this.disabledInput = false;
        }
    }

    connectedCallback() {
        console.log("OGGETTO DRAFT IMPIANTO: ", JSON.stringify(this.ubiObject));
        if (this.ubiObject) {
            this.rAddress = this.ubiObject?.address;
            this.rAddNum = this.ubiObject?.num;
            this.rCity = this.ubiObject?.city;
            this.rPoint = this.ubiObject?.coord;
            this.rPostal = this.ubiObject?.postal;
            this.rLat = this.ubiObject?.rLat;
            this.rLong = this.ubiObject?.rLong;
            this.showDetails = true;
        }
    }
}