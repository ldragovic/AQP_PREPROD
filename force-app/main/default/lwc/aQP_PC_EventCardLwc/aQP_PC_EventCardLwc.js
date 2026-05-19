import { LightningElement, api } from "lwc";

export default class AQP_PC_EventCardLwc extends LightningElement {
  @api title;
  @api date;
  @api description;
  @api type;
  @api image;

  get typeLabel() {
    return this.type?.toUpperCase() || "";
  }

  get badgeStyle() {
    const colorMap = {
      video: "background-color: #dce3f4; color: #444;",
      evento: "background-color: #d7efe1; color: #345;",
      infografica: "background-color: #f7f2d5; color: #665;",
      "comunicato stampa": "background-color: #d2e6f5; color: #345;"
    };
    return (
      colorMap[this.type?.toLowerCase()] ||
      "background-color: #eee; color: #000;"
    );
  }
}