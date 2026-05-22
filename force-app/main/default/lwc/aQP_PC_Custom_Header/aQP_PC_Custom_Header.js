/**
 * Created by fabriziocitro on 23/07/25.
 */

import { LightningElement, wire } from "lwc";
import { getRecord } from "lightning/uiRecordApi";
import USER_ID from "@salesforce/user/Id";
import NAME_FIELD from "@salesforce/schema/User.Name";
import LANGUAGE_FIELD from "@salesforce/schema/User.LanguageLocaleKey";
import logoAQPResource from "@salesforce/resourceUrl/AQPLogoWhite";
import smallLogoResource from "@salesforce/resourceUrl/AQPSmallLogoWhite";
import userId from "@salesforce/user/Id";
import { NavigationMixin } from "lightning/navigation";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { withBasePath } from "c/aQP_urlUtils";
// Data Richiesta: 20260414 - 20260414_Revisione_Testi_MyAqp_14042026.md - Item 7
import getDocumentoRiconoscimento from "@salesforce/apex/AQP_PC_ProcessiController.getDocumentoRiconoscimento";
import Toast from "lightning/toast";
import isGuest from "@salesforce/user/isGuest";
import LABEL_CARICA_DOC_INVITO from "@salesforce/label/c.AQP_PC_CaricaDocID_Invito";
import LABEL_CARICA_DOC_LINK from "@salesforce/label/c.AQP_PC_CaricaDocID_LinkText";

import LABEL_MYAQP from "@salesforce/label/c.AQP_PC_CustomHeader_Menu_MyAQP";
import LABEL_PROFILE_MNG from "@salesforce/label/c.AQP_PC_CustomHeader_Menu_ProfileManagement";
import LABEL_PRIVACY_CONSENT from "@salesforce/label/c.AQP_PC_CustomHeader_Menu_PrivacyConsents";
import LABEL_EXIT from "@salesforce/label/c.AQP_PC_CustomHeader_Menu_Logout";
import LABEL_LOGIN from "@salesforce/label/c.AQP_PC_CustomHeader_Menu_Login";
import LABEL_DESTINATION_PAGE from "@salesforce/label/c.AQP_PC_CustomHeader_Toast_Navigation_DestPageMissing_Message";
import LABEL_NAVIGATION_ERROR_TITLE from "@salesforce/label/c.AQP_PC_CustomHeader_Toast_Navigation_Error_Title";
import LABEL_LOGO_ALT from "@salesforce/label/c.AQP_PC_CustomHeader_Alt_LogoAQP";
import LABEL_SMALL_LOGO_ALT from "@salesforce/label/c.AQP_PC_CustomHeader_Alt_SmallLogo";
import LABEL_USER_MENU_TITLE from "@salesforce/label/c.AQP_PC_CustomHeader_Menu_User_Title";
import LABEL_HOME_ARIA from "@salesforce/label/c.AQP_PC_CustomHeader_Aria_Home";
import LABEL_HOME from "@salesforce/label/c.AQP_PC_CustomHeader_Home";
import LABEL_LANGUAGE_SELECTION_ARIA from "@salesforce/label/c.AQP_PC_CustomHeader_Aria_LanguageSelection";
import LABEL_SET_LANGUAGE_IT_ARIA from "@salesforce/label/c.AQP_PC_CustomHeader_Aria_SetLanguageItalian";
import LABEL_SET_LANGUAGE_EN_ARIA from "@salesforce/label/c.AQP_PC_CustomHeader_Aria_SetLanguageEnglish";
import LABEL_LANGUAGE_TITLE from "@salesforce/label/c.AQP_PC_CustomHeader_Title_Language";
import LABEL_FALLBACK_USER from "@salesforce/label/c.AQP_PC_CustomHeader_Fallback_User";
import LABEL_MAIN_CONTENT_JUMP from "@salesforce/label/c.AQP_PC_MainContentJump";

//LANGUAGE PICKER
import activeLanguages from "@salesforce/site/activeLanguages";
import currentLanguage from "@salesforce/i18n/lang";
import basePath from "@salesforce/community/basePath";

export default class AQP_PC_CustomHeader extends NavigationMixin(LightningElement) {
    labels = {
        myAqp: LABEL_MYAQP,
        profileManagement: LABEL_PROFILE_MNG,
        privacyConsents: LABEL_PRIVACY_CONSENT,
        exit: LABEL_EXIT,
        login: LABEL_LOGIN,
        destinationPage: LABEL_DESTINATION_PAGE,
        navigationErrorTitle: LABEL_NAVIGATION_ERROR_TITLE,
        logoAlt: LABEL_LOGO_ALT,
        smallLogoAlt: LABEL_SMALL_LOGO_ALT,
        userMenuTitle: LABEL_USER_MENU_TITLE,
        homeAria: LABEL_HOME_ARIA,
        home: LABEL_HOME,
        languageSelectionAria: LABEL_LANGUAGE_SELECTION_ARIA,
        setLanguageItalianAria: LABEL_SET_LANGUAGE_IT_ARIA,
        setLanguageEnglishAria: LABEL_SET_LANGUAGE_EN_ARIA,
        languageTitle: LABEL_LANGUAGE_TITLE,
        fallbackUser: LABEL_FALLBACK_USER,
        mainContentJump: LABEL_MAIN_CONTENT_JUMP,
        caricaDocInvito: LABEL_CARICA_DOC_INVITO,
        caricaDocLink: LABEL_CARICA_DOC_LINK
    };

    // URL di navigazione
    communityHomeUrl = "/";

    // Risorse statiche (importa logo correttamente nel file JS se necessario)
    logoAQP = logoAQPResource; // Logo per desktop/tablet
    smallLogo = smallLogoResource; // Logo per mobile

    // Dati utente
    userFullName = this.labels.fallbackUser;
    userLanguage = "IT";

    // Stato dei menu e del campo di ricerca
    isSearchOpen = false;
    searchQuery = "";

    isAndroid = false;
    isPhone = false;
    isTablet = false;
    isDesktop = false;
    formFactor = "Desktop";
    isMobileView = false; // nuova proprietà per usare in HTML
    isUserMenuOpen = false; // Solo desktop/tablet
    isUserMenuMobileOpen = false;
    lastMenuTrigger = null;
    menuStatusMessage = "";
    pendingMenuFocusSelector = null;
    menuCloseAnnouncementDelayMs = 120;

    @wire(getRecord, { recordId: USER_ID, fields: [NAME_FIELD, LANGUAGE_FIELD] })
    wiredUser({ error, data }) {
        if (data) {
            this.userFullName = data.fields.Name.value;
            /* let userLanguageData = data.fields.LanguageLocaleKey.value;
            if (userLanguageData === "it") {
                this.userLanguage = "IT";
            } else if (userLanguageData === "en_US") {
                this.userLanguage = "EN";
            }*/
        } else if (error) {
            this.userFullName = this.labels.fallbackUser;
        }
    }

    connectedCallback() {
        // VAPT FIX-01B - Defense-in-depth: previeni clickjacking se la pagina è in un iframe cross-origin
        try {
            if (window.top !== window.self) {
                const topOrigin = window.top.location.origin;
                const selfOrigin = window.self.location.origin;
                if (topOrigin !== selfOrigin) {
                    window.top.location = window.self.location;
                    return;
                }
            }
        } catch (e) {
            // SecurityError = iframe cross-origin → redirect forzato
            window.top.location = window.self.location;
            return;
        }
        console.log("connectedCallback");
        this.detectDevice();
        this._updateIsLoginPage();
        this._boundUpdateIsLoginPage = () => this._updateIsLoginPage();
        window.addEventListener('popstate', this._boundUpdateIsLoginPage);
        this.boundCloseOnOutsideClick = (event) => this.closeMenusIfOutside(event);
        this.boundCloseOnOutsideFocus = (event) => this.closeMenusIfOutside(event);
        document.addEventListener("click", this.boundCloseOnOutsideClick);
        document.addEventListener("focusin", this.boundCloseOnOutsideFocus);
        // Data Richiesta: 20260414 - 20260414_Revisione_Testi_MyAqp_14042026.md - Item 7
        if (!isGuest) {
            this.checkDocumentoRiconoscimento();
        }
    }

    disconnectedCallback() {
        document.removeEventListener("click", this.boundCloseOnOutsideClick);
        document.removeEventListener("focusin", this.boundCloseOnOutsideFocus);
        window.removeEventListener('popstate', this._boundUpdateIsLoginPage);
        window.clearTimeout(this._menuStatusTimer);
    }

    // Data Richiesta: 20260414 - 20260414_Revisione_Testi_MyAqp_14042026.md - Item 7
    async checkDocumentoRiconoscimento() {
        try {
            const documentLink = await getDocumentoRiconoscimento();
            if (!documentLink) {
                this.showDocumentUploadToast();
            }
        } catch (error) {
            console.error("checkDocumentoRiconoscimento error:", error);
        }
    }

    showDocumentUploadToast() {
        const docUrl = withBasePath("/myaqp?tab=documenti");
        Toast.show(
            {
                label: this.labels.caricaDocInvito,
                labelLinks: [
                    {
                        url: docUrl,
                        label: this.labels.caricaDocLink
                    }
                ],
                variant: "warning",
                mode: "sticky"
            },
            this
        );
    }

    handleSkipToMain(event) {
        event.preventDefault();
        window.dispatchEvent(new CustomEvent("aqp_skip_to_main"));
    }

    detectDevice() {
        const userAgent = navigator.userAgent || navigator.vendor || window.opera;
        this.isAndroid = /android/i.test(userAgent);
        const isIOS = /iPad|iPhone|iPod/.test(userAgent) && !window.MSStream;
        const isTablet = /Tablet|iPad/.test(userAgent);
        const isPhone = /Mobile|iPhone|Android/.test(userAgent) && !isTablet;

        this.isPhone = isPhone;
        this.isTablet = isTablet || isIOS;
        this.formFactor = isPhone ? "Phone" : this.isTablet ? "Tablet" : "Desktop";

        this.isDesktop = this.formFactor === "Desktop";
        this.isMobileView = this.formFactor === "Phone";
        console.log("this.formFactor: ", this.formFactor);
    }

    closeAllMenus(announce = true) {
        const hadOpenMenu = this.isUserMenuOpen || this.isUserMenuMobileOpen || this.isLanguageMenuOpen || this.isLanguageMenuMobileOpen;
        this.isUserMenuOpen = false;
        this.isUserMenuMobileOpen = false;
        this.isLanguageMenuOpen = false;
        this.isLanguageMenuMobileOpen = false;
        this.pendingMenuFocusSelector = null;
        if (announce && hadOpenMenu) {
            this.announceMenuState("Menu chiuso.");
        }
    }

    closeMenusIfOutside(event) {
        const path = event.composedPath ? event.composedPath() : [];
        const target = event.target;
        const isInsideHeader =
            path.includes(this.template.host) ||
            target === this.template.host ||
            (target instanceof Node &&
                (this.template.contains(target) ||
                    this.template.host.contains(target)));

        if (!isInsideHeader) {
            this.closeAllMenus();
        }
    }

    handleHeaderInteraction(event) {
        event.stopPropagation();
    }

    toggleUserMenu(event) {
        event?.stopPropagation?.();
        // WCAG 2.1 2.1.2 (Home): memorizzo il trigger per ripristinare il focus in uscita da tastiera
        this.lastMenuTrigger = event?.currentTarget || this.lastMenuTrigger;
        const wasOpen = this.isMobileView ? this.isUserMenuMobileOpen : this.isUserMenuOpen;
        this.closeAllMenus(false);
        if (this.isMobileView) {
            this.isUserMenuMobileOpen = !wasOpen;
            this.pendingMenuFocusSelector = this.isUserMenuMobileOpen ? "#user-menu-mobile" : null;
        } else {
            this.isUserMenuOpen = !wasOpen;
            this.pendingMenuFocusSelector = this.isUserMenuOpen ? "#user-menu-desktop" : null;
        }
        this.announceMenuState((this.isMobileView ? this.isUserMenuMobileOpen : this.isUserMenuOpen) ? "Menu anagrafica aperto." : "Menu anagrafica chiuso.");
    }

    // Gestione tastiera per chiusura menu
    handleKeydown(event) {
        if (event.key === "Escape" || event.key === "Esc") {
            event.preventDefault();
            this.closeAllMenus();
            event.currentTarget?.focus?.();
            return;
        }
    }

    toggleSearch() {
        this.isSearchOpen = !this.isSearchOpen;
        if (this.isSearchOpen) {
            // Delay focus per permettere il rendering
            setTimeout(() => {
                const input = this.template.querySelector(".search-input");
                if (input) {
                    input.focus();
                }
            }, 300);
        }
    }

    handleMenuKeydown(event) {
        if (event.key === "Escape" || event.key === "Esc") {
            event.preventDefault();
            this.closeAllMenus();
            // WCAG 2.1 2.1.2 (Home): uscita chiara dal menu con ritorno al relativo pulsante trigger
            window.requestAnimationFrame(() => this.lastMenuTrigger?.focus?.());
            return;
        }
        if (event.key !== "Tab") {
            return;
        }

        const menuContainer = event.currentTarget;
        const focusableItems = Array.from(
            menuContainer.querySelectorAll('[role="menuitem"], a, button, [tabindex]:not([tabindex="-1"])')
        );
        const currentIndex = focusableItems.indexOf(event.target);
        if (currentIndex === -1) {
            return;
        }

        const isTabbingForwardOut = !event.shiftKey && currentIndex === focusableItems.length - 1;
        const isTabbingBackwardOut = event.shiftKey && currentIndex === 0;
        if (isTabbingForwardOut || isTabbingBackwardOut) {
            event.preventDefault();
            const direction = event.shiftKey ? -1 : 1;
            const nextFocusable = this.getAdjacentFocusableElement(event.target, direction);
            this.closeAllMenus();
            window.setTimeout(() => {
                if (nextFocusable && nextFocusable.isConnected) {
                    nextFocusable.focus();
                    return;
                }
                this.focusAfterMenuCloseFallback(direction);
            }, this.menuCloseAnnouncementDelayMs);
        }
    }

    getAdjacentFocusableElement(currentElement, direction) {
        const tabbables = this.getDocumentTabbableElements();
        const currentIndex = tabbables.indexOf(currentElement);
        if (currentIndex === -1) {
            return null;
        }
        return tabbables[currentIndex + direction] || null;
    }

    focusAfterMenuCloseFallback(direction) {
        if (!this.lastMenuTrigger?.focus) {
            return;
        }
        this.lastMenuTrigger.focus();
        const adjacentToTrigger = this.getAdjacentFocusableElement(this.lastMenuTrigger, direction);
        if (adjacentToTrigger && adjacentToTrigger !== this.lastMenuTrigger) {
            adjacentToTrigger.focus();
        }
    }

    getDocumentTabbableElements() {
        const selector = 'a[href], button, input, select, textarea, [tabindex]';
        return Array.from(document.querySelectorAll(selector)).filter((element) => this.isElementTabbable(element));
    }

    isElementTabbable(element) {
        if (!element || element.disabled) {
            return false;
        }
        const tabIndexAttr = element.getAttribute("tabindex");
        if (tabIndexAttr !== null && Number(tabIndexAttr) < 0) {
            return false;
        }
        if (element.getAttribute("aria-hidden") === "true") {
            return false;
        }
        const style = window.getComputedStyle(element);
        if (style.display === "none" || style.visibility === "hidden") {
            return false;
        }
        return element.getClientRects().length > 0;
    }

    closeMenusAndNavigate(event) {
        this.closeAllMenus();
        this.handleNavigation(event);
    }

    closeMenusAndLogout(event) {
        this.closeAllMenus();
        this.handleLogout(event);
    }

    closeMenusAndLanguageSelect(event) {
        this.closeAllMenus();
        this.handleLanguageSelect(event);
    }

    toggleLanguageMenu(event) {
        event?.stopPropagation?.();
        // WCAG 2.1 2.1.2 (Home): memorizzo il trigger lingua per ripristino focus su ESC
        this.lastMenuTrigger = event?.currentTarget || this.lastMenuTrigger;
        const wasOpen = this.isMobileView ? this.isLanguageMenuMobileOpen : this.isLanguageMenuOpen;
        this.closeAllMenus(false);
        if (this.isMobileView) {
            this.isLanguageMenuMobileOpen = !wasOpen;
            this.pendingMenuFocusSelector = this.isLanguageMenuMobileOpen ? "#language-menu-mobile" : null;
        } else {
            this.isLanguageMenuOpen = !wasOpen;
            this.pendingMenuFocusSelector = this.isLanguageMenuOpen ? "#language-menu-desktop, #language-menu-desktop-guest" : null;
        }
        this.announceMenuState((this.isMobileView ? this.isLanguageMenuMobileOpen : this.isLanguageMenuOpen) ? "Menu lingua aperto." : "Menu lingua chiuso.");
    }

    handleLanguageNavigation(event) {
        console.log("EVENT : " + JSON.stringify(event));
        const language = event.currentTarget.dataset.language;
        console.log("LANGUAGE : " + language);
    }

    //LANGUAGE PICKER DOCUMENTAZIONE
    get options() {
        return activeLanguages.map((x) => ({ value: x.code, ...x }));
    }

    get currentValue() {
        return currentLanguage;
    }

    get currentValueLabel() {
        if (this.currentValue === "it") {
            return "IT";
        } else if (this.currentValue === "en-US") {
            return "EN";
        } else return "IT";
    }

    handleLanguageSelect(evt) {
        const selectedLanguageCode = evt.currentTarget.dataset.language;
        console.log("LANGUAGE CODE: ", selectedLanguageCode);
        // locale is in base path and needs to be replaced with new locale
        const newBasePath = this.updateLocaleInBasePath(basePath, currentLanguage, selectedLanguageCode);

        const currentUrl = window.location.pathname;
        if (currentUrl) {
            const restOfUrl = currentUrl.substring(basePath.length);
            window.location.href = window.location.origin + newBasePath + restOfUrl;
        } else {
            // WARNING: this is a current limitation of Lightning Locker in LWR sites
            // Locker must be disabled to reference the global window object
            console.warn("Lightning Locker must be disabled for this language picker component to redirect");
        }
    }

    updateLocaleInBasePath(path, oldLocale, newLocale) {
        if (path.endsWith("/" + oldLocale)) {
            // replace with new locale
            return path.replace(new RegExp("/" + oldLocale + "$"), "/" + newLocale);
        } else {
            // since the default locale is not present in the base path,
            // append the new locale
            return path + "/" + newLocale;
        }
    }

    handleLanguageKeydown(event) {
        if (event.key === "Escape" || event.key === "Esc") {
            event.preventDefault();
            this.closeAllMenus();
            event.currentTarget?.focus?.();
            return;
        }
    }

    handleSearchChange(event) {
        this.searchQuery = event.target.value;
    }

    handleSearchKeydown(event) {
        if (event.key === "Enter") {
            window.location.href = "/s/global-search/" + encodeURIComponent(this.searchQuery);
        }
    }

    // Classe dinamica per il campo di ricerca
    get searchInputClass() {
        return this.isSearchOpen ? "search-input open" : "search-input";
    }

    // Calcola le iniziali per la versione mobile
    get userInitials() {
        if (!this.userFullName) return "";
        const names = this.userFullName.split(" ");
        let initials = "";
        for (let i = 0; i < names.length && i < 2; i++) {
            initials += names[i].charAt(0).toUpperCase();
        }
        return initials;
    }

    get isUserLoggedIn() {
        return userId !== undefined && userId !== null && userId !== "";
    }

    redirectToLogin(event) {
        event?.stopPropagation?.();

        const baseUrl = window.location.origin;
        const currentPath = window.location.pathname + window.location.search;
        const loginPath = withBasePath("/login");

        console.log("currentPath: ", currentPath);
        // Evita redirect ricorsivi se siamo gia' sulla login page
        if (!window.location.pathname.endsWith("/login")) {
            const loginUrl = `${baseUrl}${loginPath}?startURL=${encodeURIComponent(currentPath)}`;
            window.location.href = loginUrl;
        }
    }

    //NAVIGATIONS
    /*handleNavigation(event) {
        event.preventDefault();
        // Recupera il valore dell'attributo data-page dal link cliccato
        const pageName = event.currentTarget.dataset.page;
        console.log(`Navigazione verso la pagina: ${pageName}`);

        if (!pageName) {
            console.error('Pagina di destinazione non specificata');
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Navigation Error',
                    message: 'Pagina di destinazione non specificata',
                    variant: 'error'
                })
            );
            return;
        }

        try {
            this[NavigationMixin.Navigate]({
                type: 'comm__namedPage',
                attributes: {
                    name: pageName
                }
            });
        } catch (error) {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Navigation Error',
                    message: error.body ? error.body.message : error.message,
                    variant: 'error'
                })
            );
            console.error('Navigation error:', error);
        }
    }*/

    handleNavigation(event) {
        event.preventDefault();
        const pageName = event.currentTarget.dataset.page;
        const tab = event.currentTarget.dataset.tab; // possibile valore tab

        if (!pageName) {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: this.labels.navigationErrorTitle,
                    message: this.labels.destinationPage,
                    variant: "error"
                })
            );
            return;
        }

        const state = {};
        if (tab) {
            state.tab = tab; // passa tab come parametro nel state
        }

        try {
            this[NavigationMixin.Navigate]({
                type: "comm__namedPage",
                attributes: {
                    name: pageName
                },
                state: state
            });
            this.isUserMenuMobileOpen = false;
            this.isUserMenuOpen = false;
        } catch (error) {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: this.labels.navigationErrorTitle,
                    message: error.body ? error.body.message : error.message,
                    variant: "error"
                })
            );
            console.error("Navigation error:", error);
        }
    }

    handleLogout(event) {
        try {
            this[NavigationMixin.Navigate]({
                type: "comm__loginPage",
                attributes: {
                    actionName: "logout"
                }
            });
        } catch (error) {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: this.labels.navigationErrorTitle,
                    message: error.body ? error.body.message : error.message,
                    variant: "error"
                })
            );
            console.error("Navigation error:", error);
        }
    }

    renderedCallback() {
        if (!this.pendingMenuFocusSelector) {
            return;
        }
        const menu = this.template.querySelector(this.pendingMenuFocusSelector);
        if (!menu) {
            return;
        }
        const firstFocusable = menu.querySelector('[role="menuitem"], a, button, [tabindex]:not([tabindex="-1"])');
        if (firstFocusable) {
            firstFocusable.focus();
        }
        this.pendingMenuFocusSelector = null;
    }

    announceMenuState(message) {
        this.menuStatusMessage = "";
        window.clearTimeout(this._menuStatusTimer);
        this._menuStatusTimer = window.setTimeout(() => {
            this.menuStatusMessage = message;
        }, 0);
    }

    isLanguageMenuOpen = false;
    isLanguageMenuMobileOpen = false;

    isLoginPage = false;

    _updateIsLoginPage() {
        this.isLoginPage = window.location.pathname.endsWith('/login');
    }
}