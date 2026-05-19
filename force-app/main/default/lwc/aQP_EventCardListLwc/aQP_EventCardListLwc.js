import { LightningElement, api } from "lwc";

export default class AQP_EventCardListLwc extends LightningElement {
  @api maintitle;
  @api recordlist = [
    {
      id: 1,
      title: "Lorem ipsum",
      date: "15 ottobre 2020",
      description:
        "Lorem ipsum dolor sit amet, consectetur adipiscing elit lorem ipsum..."
    },
    {
      id: 2,
      title: "Lorem ipsum",
      date: "15 ottobre 2020",
      description:
        "Lorem ipsum dolor sit amet, consectetur adipiscing elit lorem ipsum..."
    }
  ];

  goToFornitureDetail(event) {
    console.log(
      "FORNITURA CLICCATA :",
      JSON.stringify(event.currentTarget.dataset.id)
    );
    this.dispatchEvent(
      new CustomEvent("recordclicked", {
        detail: event.currentTarget.dataset.id
      })
    );
  }
}