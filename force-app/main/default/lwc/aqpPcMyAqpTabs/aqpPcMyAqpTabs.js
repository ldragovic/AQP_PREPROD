/**
 * Created by fabriziocitro on 31/07/25.
 */

import { LightningElement, track, wire } from "lwc";
import { CurrentPageReference } from "lightning/navigation";
import LABEL_MYPROFILE from "@salesforce/label/c.AQP_PC_MYPROFILE";
import LABEL_PRIVACY from "@salesforce/label/c.AQP_PC_PRIVACYANDCONSENTS";
import LABEL_FORNITURE from "@salesforce/label/c.AQP_PC_TABS_MYSUPPLIES";
import LABEL_MYREQUESTS from "@salesforce/label/c.AQP_PC_TABS_MYREQUESTS";
import LABEL_DOCUMENTS from "@salesforce/label/c.AQP_PC_CustomHeader_Burger_Documenti";
import LABEL_EMAIL from "@salesforce/label/c.AQP_PC_RecordDetail_Label_Email";
import LABEL_UPDATE_EMAIL from "@salesforce/label/c.AQP_PC_Update_your_email";
import LABEL_CHANGE_PASSWORD from "@salesforce/label/c.AQP_PC_Change_Password";
import LABEL_CHANGE_PASSWORD_DESC from "@salesforce/label/c.AQP_PC_Change_Pwd_Desc";
import LABEL_EDIT_ACTION from "@salesforce/label/c.AQP_PC_MyAqp_Action_Edit";
import LABEL_CLOSE_ACTION from "@salesforce/label/c.AQP_PC_MyAqp_Action_Close";

export default class AQP_PC_MyAqpTabs extends LightningElement {
  validTabValues = new Set([
    "myProfile",
    "editPrivacy",
    "forniture",
    "pratiche",
    "documenti"
  ]);
  labels = {
    myProfile: LABEL_MYPROFILE,
    privacy: LABEL_PRIVACY,
    forniture: LABEL_FORNITURE,
    myRequests: LABEL_MYREQUESTS,
    documents: LABEL_DOCUMENTS,
    email: LABEL_EMAIL,
    updateEmail: LABEL_UPDATE_EMAIL,
    changePassword: LABEL_CHANGE_PASSWORD,
    changePasswordDesc: LABEL_CHANGE_PASSWORD_DESC,
    editAction: LABEL_EDIT_ACTION,
    closeAction: LABEL_CLOSE_ACTION
  };

  @track activeTabValue = "myProfile";
  @track privacyData = {};
  @track emailData = {};
  @track personalData = {};
  @track docData = {};
  @track pickData = {};
  @track isMobileView = false;
  @track isMobileMenuOpen = false;
  @track isEmailEditorOpen = false;
  @track isPasswordEditorOpen = false;
  documentTitle = "";
  onSkipToMainHandler;
  onResizeHandler;
  isTabEntryRedirectInProgress = false;

  handlePrivacyUpdated(event) {
    this.privacyData = event.detail;
  }

  handleEmailUpdated(event) {
    this.emailData = event.detail;
  }

  handlePersonalDataUpdated(event) {
    this.personalData = event.detail;
  }

  handleDocumentUpdated(event) {
    this.docData = event.detail;
  }

  handlePicklistUpdated(event) {
    this.pickData = event.detail;
  }

  // Data Richiesta: 20260401 - 20260401_Revisione Testi MyAqp_01042026.md - Item 17
  toggleEmailEditor() {
    this.isEmailEditorOpen = !this.isEmailEditorOpen;
  }

  togglePasswordEditor() {
    this.isPasswordEditorOpen = !this.isPasswordEditorOpen;
  }

  connectedCallback(event) {
    this.onSkipToMainHandler = () => this.focusMainContent();
    window.addEventListener("aqp_skip_to_main", this.onSkipToMainHandler);
    this.onResizeHandler = () => this.updateViewportMode();
    window.addEventListener("resize", this.onResizeHandler);
    this.updateViewportMode();

    setTimeout(() => {
      const urlParams = new URLSearchParams(window.location.search);
      const tab = urlParams.get("tab");
      if (tab) {
        this.activeTabValue = tab;
      }
      this.isMobileMenuOpen = false;
      this.updateDocumentTitle();
      this.updateTabsBoldClass();
    }, 100);
  }

  disconnectedCallback() {
    if (this.onSkipToMainHandler) {
      window.removeEventListener("aqp_skip_to_main", this.onSkipToMainHandler);
    }
    if (this.onResizeHandler) {
      window.removeEventListener("resize", this.onResizeHandler);
    }
  }

  @wire(CurrentPageReference)
  wiredPageRef(currentPageReference) {
    if (
      currentPageReference &&
      currentPageReference.state &&
      currentPageReference.state.tab
    ) {
      this.activeTabValue = currentPageReference.state.tab;
    } else {
      const urlParams = new URLSearchParams(window.location.search);
      const tab = urlParams.get("tab");
      if (tab) {
        this.activeTabValue = tab;
      }
    }
    this.isMobileMenuOpen = false;
    this.updateDocumentTitle();
    this.updateTabsBoldClass();
  }

  handleTabChange(event) {
    const nextTab = event.currentTarget?.dataset?.value;
    this.changeActiveTab(nextTab);
  }

  // WCAG 2.1 2.4.3 (Le Mie Forniture): aggiorna stato tab in un unico punto, mantenendo ordine focus coerente tra desktop e menu mobile.
  changeActiveTab(tabValue) {
    if (
      !this.validTabValues.has(tabValue) ||
      tabValue === this.activeTabValue
    ) {
      return;
    }

    this.activeTabValue = tabValue;
    this.isMobileMenuOpen = false;
    // aggiorna la query string senza ricaricare la pagina
    const url = new URL(window.location.href);
    url.searchParams.set("tab", this.activeTabValue);
    window.history.replaceState({}, "", url.toString());

    this.updateDocumentTitle();
    this.updateTabsBoldClass();
    //START 02/12/2025 AM - U122
    setTimeout(() => {
      this.scrollToTabSelected(this.activeTabValue);
    }, 500);
    //END 02/12/2025 AM - U122
  }

  // WCAG 2.1 1.4.10 (Le Mie Forniture): menu compatto solo su device mobile reali, evitando attivazione su desktop zoomato.
  updateViewportMode() {
    const isSmallViewport = window.innerWidth <= 768;
    const hasCoarsePointer = window.matchMedia(
      "(hover: none) and (pointer: coarse)"
    ).matches;
    const isMobileUserAgent =
      /android|webos|iphone|ipad|ipod|blackberry|iemobile|opera mini|mobile/i.test(
        navigator.userAgent || ""
      );

    this.isMobileView =
      isSmallViewport && (hasCoarsePointer || isMobileUserAgent);
    if (!this.isMobileView) {
      this.isMobileMenuOpen = false;
    }
  }

  toggleMobileMenu() {
    this.isMobileMenuOpen = !this.isMobileMenuOpen;
  }

  handleMobileTabSelect(event) {
    const nextTab = event.currentTarget?.dataset?.value;
    this.changeActiveTab(nextTab);
  }

  handleMobileMenuFocusOut(event) {
    if (!this.isMobileMenuOpen) {
      return;
    }
    if (!this.template.contains(event.relatedTarget)) {
      this.isMobileMenuOpen = false;
    }
  }

  handleMobileMenuKeyDown(event) {
    if (event.key === "Escape" || event.key === "Esc") {
      event.preventDefault();
      this.isMobileMenuOpen = false;
      this.template.querySelector(".mobile-tab-trigger")?.focus();
    }
  }

  // WCAG 2.1 2.4.3 (Le Mie Forniture): all'ingresso nel tablist da TAB porta il focus sulla tab attiva, senza bloccare la sequenza sulle altre tab.
  handleTabListFocusIn(event) {
    const target = event.target;
    if (!target || target.getAttribute("role") !== "tab") {
      return;
    }

    if (this.isTabEntryRedirectInProgress) {
      this.isTabEntryRedirectInProgress = false;
      return;
    }

    const cameFromOutside =
      !event.relatedTarget || !this.template.contains(event.relatedTarget);
    if (!cameFromOutside) {
      return;
    }

    const activeTab = this.template.querySelector(
      `.tab-button[data-value="${this.activeTabValue}"]`
    );
    if (!activeTab || activeTab === target) {
      return;
    }

    this.isTabEntryRedirectInProgress = true;
    activeTab.focus();
  }

  handleSkipToMain(event) {
    event.preventDefault();
    this.focusMainContent();
  }

  focusMainContent() {
    this.template.querySelector("#main-content")?.focus();
  }

  updateDocumentTitle() {
    // WCAG 2.1 2.4.2 (Le Mie Forniture): il titolo pagina segue la tab attiva per mantenere orientamento chiaro anche con navigazione tastiera.
    this.documentTitle = this.getDocumentTitleByTab();
    document.title = this.documentTitle;
  }

  getDocumentTitleByTab() {
    switch (this.activeTabValue) {
      case "myProfile":
        return this.labels.myProfile + " | Portale MyAQP";
      case "editPrivacy":
        return this.labels.privacy + " | Portale MyAQP";
      case "forniture":
        return this.labels.forniture + " | Portale MyAQP";
      case "pratiche":
        return this.labels.myRequests + " | Portale MyAQP";
      case "documenti":
        return this.labels.documents + " | Portale MyAQP";
      default:
        return this.labels.myProfile + " | Portale MyAQP";
    }
  }

  get currentTabLabel() {
    switch (this.activeTabValue) {
      case "myProfile":
        return this.labels.myProfile;
      case "editPrivacy":
        return this.labels.privacy;
      case "forniture":
        return this.labels.forniture;
      case "pratiche":
        return this.labels.myRequests;
      case "documenti":
        return this.labels.documents;
      default:
        return this.labels.myProfile;
    }
  }

  get tabOptions() {
    return [
      {
        value: "myProfile",
        label: this.labels.myProfile,
        isActive: this.isMyProfileActive,
        cssClass: this.isMyProfileActive
          ? "mobile-tab-option is-active"
          : "mobile-tab-option"
      },
      {
        value: "editPrivacy",
        label: this.labels.privacy,
        isActive: this.isEditPrivacyActive,
        cssClass: this.isEditPrivacyActive
          ? "mobile-tab-option is-active"
          : "mobile-tab-option"
      },
      {
        value: "forniture",
        label: this.labels.forniture,
        isActive: this.isFornitureActive,
        cssClass: this.isFornitureActive
          ? "mobile-tab-option is-active"
          : "mobile-tab-option"
      },
      {
        value: "pratiche",
        label: this.labels.myRequests,
        isActive: this.isPraticheActive,
        cssClass: this.isPraticheActive
          ? "mobile-tab-option is-active"
          : "mobile-tab-option"
      },
      {
        value: "documenti",
        label: this.labels.documents,
        isActive: this.isDocumentiActive,
        cssClass: this.isDocumentiActive
          ? "mobile-tab-option is-active"
          : "mobile-tab-option"
      }
    ];
  }

  get mobileMenuExpanded() {
    return this.isMobileMenuOpen ? "true" : "false";
  }

  get mobileMenuIcon() {
    return this.isMobileMenuOpen ? "utility:chevronup" : "utility:chevrondown";
  }

  get emailActionLabel() {
    return this.isEmailEditorOpen
      ? this.labels.closeAction
      : this.labels.editAction;
  }

  get passwordActionLabel() {
    return this.isPasswordEditorOpen
      ? this.labels.closeAction
      : this.labels.editAction;
  }

  // WCAG 2.1 2.4.3 (Le Mie Forniture): gestione tastiera del tablist mantenuta con frecce/Home/End e attivazione su Enter/Space.
  handleKeyDown(event) {
    const tabs = Array.from(this.template.querySelectorAll('[role="tab"]'));

    const currentIndex = tabs.indexOf(event.target);
    if (currentIndex < 0) {
      return;
    }

    let newIndex = currentIndex;

    switch (event.key) {
      case "ArrowRight":
        newIndex = Math.min(currentIndex + 1, tabs.length - 1);
        break;

      case "ArrowLeft":
        newIndex = Math.max(currentIndex - 1, 0);
        break;

      case "Home":
        newIndex = 0;
        break;

      case "End":
        newIndex = tabs.length - 1;
        break;

      case "Enter":
      case " ":
        event.preventDefault();
        event.target.click();
        return;

      default:
        return;
    }

    event.preventDefault();
    tabs[newIndex].focus();
  }

  // Getter per la visibilita tab
  get isMyProfileActive() {
    return this.activeTabValue === "myProfile";
  }
  get isEditPrivacyActive() {
    return this.activeTabValue === "editPrivacy";
  }
  get isFornitureActive() {
    return this.activeTabValue === "forniture";
  }
  get isPraticheActive() {
    return this.activeTabValue === "pratiche";
  }
  get isDocumentiActive() {
    return this.activeTabValue === "documenti";
  }

  updateTabsBoldClass() {
    // Prendi tutte le tab
    const tabs = this.template.querySelectorAll(".tab-button");
    if (!tabs) return;

    tabs.forEach((tab) => {
      if (tab.dataset.value === this.activeTabValue) {
        tab.classList.add("slds-text-heading_medium");
        tab.classList.remove("slds-text-heading_small");
      } else {
        tab.classList.add("slds-text-heading_small");
        tab.classList.remove("slds-text-heading_medium");
      }
    });
  }

  //START 02/12/2025 AM - U122
  scrollToTabSelected(selectedTabClass) {
    const selectedTab = this.template.querySelector(`.${selectedTabClass}`);
    if (selectedTab) {
      selectedTab.scrollIntoView({
        behavior: "smooth",
        block: "start"
      });
    }
  }
  //END 02/12/2025 AM - U122
}