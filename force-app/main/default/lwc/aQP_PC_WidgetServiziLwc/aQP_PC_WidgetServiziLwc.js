import { LightningElement, api } from "lwc";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import { NavigationMixin } from "lightning/navigation";
import getMenuFromFile from "@salesforce/apex/AQP_PC_WidgetController.getMenuData";
import currentLanguage from "@salesforce/i18n/lang";
import { withBasePath, isAbsoluteUrl } from "c/aQP_urlUtils";

import LABEL_BACK_BUTTON from "@salesforce/label/c.AQP_PC_Button_Indietro";
import LABEL_SERVIZI_WIDGET from "@salesforce/label/c.AQP_PC_Widget_Servizi_Title";

export default class AQP_PC_WidgetServiziLwc extends NavigationMixin(LightningElement) {
    labels = {
        titoloWidgetLabel: LABEL_SERVIZI_WIDGET, //Servizi con sottoscrizione
        backButtonLabel: LABEL_BACK_BUTTON
    };

    widgetTitle = this.labels.titoloWidgetLabel;
    dynamicVoices = [];
    showBack = false;
    a11yStatusMessage = "";

    widgetMenuIta = "AQP_ServiziCommercialiWidget";
    widgetMenuEng = "AQP_ServiziCommercialiWidgetEnglish";

    get staticResourceByLanguage() {
        if (currentLanguage === "en-US") {
            return this.widgetMenuEng;
        } else return this.widgetMenuIta;
    }

    combinedMenu = [];
    connectedCallback() {
        getMenuFromFile({ staticResourceName: this.staticResourceByLanguage })
            .then((result) => {
                let menuObject = JSON.parse(result);
                //console.log("PARSED :", menuObject);
                this.combinedMenu = menuObject; //MENU DI APPOGGIO
                this.dynamicVoices = menuObject;
                this.showBack = false;
                // WCAG 2.1 4.1.3 (Home): stato iniziale widget annunciato ai lettori di schermo
                this.a11yStatusMessage = "Menu principale servizi caricato.";
            })
            .catch((error) => {
                console.error("Error fetching menu data:", error.message);
            });
    }

    handleWidgetSelect(event) {
        const selected = event.detail;
        console.log("Hai selezionato:", selected);

        const tempMenu = this.findMenuItem(this.combinedMenu, selected);

        if (tempMenu) {
            //console.log("Trovato:", tempMenu);
            this.showBack = true;

            if (tempMenu.isClickable === true) {
                if (tempMenu.sottoMenu) {
                    this.dynamicVoices = tempMenu.sottoMenu;
                    // WCAG 2.1 4.1.3 (Home): annuncio cambio contenuto dinamico del sottomenu
                    this.a11yStatusMessage = `Sottomenu ${selected} caricato.`;
                } else if (tempMenu.redirectUrl) {
                    this.navigateToUrl(tempMenu);
                } else {
                    //console.log("Nessuna azione trovata");
                }
            } else if (tempMenu.isClickable === false) {
                //console.log("Hai selezionato il sottomenu: " + tempMenu.nomeMenu);
                if (tempMenu.redirectUrl) {
                    this.navigateToUrl(tempMenu);
                }
            }
        } else {
            //console.warn("Nessun menu trovato");
        }
    }

    findMenuItem(menuArray, selectedName) {
        for (const item of menuArray) {
            if (item.nomeMenu === selectedName) {
                return item;
            }

            if (item.sottoMenu && Array.isArray(item.sottoMenu)) {
                const result = this.findMenuItem(item.sottoMenu, selectedName);
                if (result) return result;
            }
        }
        return null;
    }

    handleGoBack(event) {
        this.dynamicVoices = this.combinedMenu;
        this.showBack = false;
        // WCAG 2.1 4.1.3 (Home): annuncio ritorno al menu principale
        this.a11yStatusMessage = "Tornato al menu principale servizi.";
    }

    /*showToast() {
        const evt = new ShowToastEvent({
            title: "Operazione completata",
            message: "Il menu è stato aggiornato correttamente",
            variant: "success", // 'success', 'info', 'warning', 'error'
            mode: "dismissable" // 'dismissable', 'pester', 'sticky'
        });
        this.dispatchEvent(evt);
    }*/

    handleNavigation(communityPageName) {
        //console.log("Navigo verso: ", communityPageName);
        this[NavigationMixin.Navigate]({
            type: "comm__namedPage",
            attributes: {
                name: communityPageName
            }
        });
    }

    // Data Richiesta: 20260401 - 20260401_Teresa_Segnalazioni.md - Item 3
    // Data Richiesta: 20260415 - Fix apertura nuova tab senza redirect pagina corrente
    navigateToExternalUrl(externalUrl) {
        window.open(externalUrl, "_blank", "noopener,noreferrer");
    }

    navigateToUrl(menuItem) {
        if (menuItem.isExternal === true) {
            const externalUrl = isAbsoluteUrl(menuItem.redirectUrl) ? menuItem.redirectUrl : withBasePath(menuItem.redirectUrl);
            this.navigateToExternalUrl(externalUrl);
        } else {
            this.handleNavigation(menuItem.redirectUrl);
        }
    }
}