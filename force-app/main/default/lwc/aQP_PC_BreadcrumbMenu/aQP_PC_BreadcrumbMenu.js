import { LightningElement, track } from "lwc";
import { NavigationMixin } from "lightning/navigation";

export default class AQP_PC_BreadcrumbMenu extends NavigationMixin(
  LightningElement
) {
  @track
  myBreadcrumbs = [
    { label: "Home", name: "Home", pageType: "comm__namedPage" },
    {
      label: "Le mie pratiche",
      name: "Le_Mie_Pratiche",
      pageType: "comm__namedPage"
    },
    {
      label: "Le mie forniture",
      name: "leMieForniture__c",
      pageType: "comm__namedPage"
    },
    { label: "Dettagli Caso", name: "Case_Detail__c", pageType: "recordPage" },
    { label: "Documenti", name: "documenti__c", pageType: "comm__namedPage" }
  ];

  handleNavigateTo(event) {
    //get the name of the breadcrumb that's clicked
    try {
      const pageName = event.target.name;
      console.log("navigo a : ", event.target.name);
      event.preventDefault();
      this.handleNavigationToPage(pageName);
    } catch (error) {
      console.error(error.message);
    }
  }

  handleNavigationToPage(communityPageName) {
    console.log("Navigo verso: ", communityPageName);
    this[NavigationMixin.Navigate]({
      type: "comm__namedPage",
      attributes: {
        name: communityPageName
      }
    });
  }
}