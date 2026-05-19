import { LightningElement } from "lwc";
import webImageList from "@salesforce/resourceUrl/AQP_PC_PhotoWeb";
import getFaqArticles from "@salesforce/apex/AQP_PC_EventCarouselController.getKnowledgeArticles";
import searchFaqArticles from "@salesforce/apex/AQP_PC_EventCarouselController.searchKnowledgeFaq";
import { NavigationMixin } from "lightning/navigation";
import LABEL_FAQ_TITLE from "@salesforce/label/c.AQP_PC_EventCarouselLwc_FAQ";
import LABEL_CERCA_INPUT_LABEL from "@salesforce/label/c.AQP_PC_EventCarouselLwc_CercaInputLabel";
import LABEL_CERCA_BUTTON_LABEL from "@salesforce/label/c.AQP_PC_AFCons_ButtonSearch";
import LABEL_NO_RESULT_LABEL from "@salesforce/label/c.AQP_PC_EventCarouselLwc_NoResultLabel";

import currentLanguage from "@salesforce/i18n/lang";

export default class AQP_PC_EventCarouselLwc extends NavigationMixin(LightningElement) {
    imageCrisi = webImageList + "/crisi-idrica-aqp.jpg";
    imageFlexa = webImageList + "/Flexa la Goccia_ evento_premiazione (1).jpg";
    imageAccarezzaGrano = webImageList + "/mano che accarezza grano al tramonto_0.jpg";
    imageDissalatore = webImageList + "/Dissalatore In primo Piano.png";

    get userCurrentLanguage() {
        if (currentLanguage === "en-US") {
            return "en_US";
        } else return currentLanguage;
    }

    isLoading = true;
    events = [];
    get hasResults() {
        return this.events.length > 0;
    }

    //faqTitle = "FAQ";
    //cercaInputLabel = "Cerca gli articoli che ti interessano";
    //cercaButtonLabel = "Cerca";
    //noResultLabel = "Nessun risultato trovato per la ricerca effettuata";

    labels = {
        faqTitle: LABEL_FAQ_TITLE,
        cercaInputLabel: LABEL_CERCA_INPUT_LABEL,
        cercaButtonLabel: LABEL_CERCA_BUTTON_LABEL,
        noResultLabel: LABEL_NO_RESULT_LABEL
    };

    async connectedCallback() {
        console.log("Risorse: ", JSON.stringify(webImageList));
        console.log("USER CURRENT LANGUAGE : ", this.userCurrentLanguage);

        await this.withLoading(async () => {
            const returnFaq = await this.getFaqList();
            var faqList = JSON.parse(JSON.stringify(returnFaq));
            let tempEvent = [];
            try {
                faqList.forEach((faq) => {
                    let formatCreateDate = this.formatDate(faq.CreatedDate);
                    let faqImage = faq?.AQP_Faq_Image_Url__c ? faq.AQP_Faq_Image_Url__c : this.imageAccarezzaGrano;

                    tempEvent.push({
                        id: faq.Id,
                        urlName: faq.UrlName,
                        title: faq.Title,
                        date: formatCreateDate,
                        description: faq.Summary,
                        type: "FAQ",
                        image: faqImage
                    });
                });

                this.events = tempEvent;
            } catch (error) {
                console.log("ERRORE : ", error);
            }
        });
    }

    async getFaqList() {
        const faqList = await getFaqArticles({ faqLanguage: this.userCurrentLanguage });
        return faqList;
    }

    handleTileClick(event) {
        const faqId = event.currentTarget.dataset.id;
        const faqUrlName = event.currentTarget.dataset.urlName;
        this.goToFaq(faqId, faqUrlName);
    }

    goToFaq(faqId, faqUrlName) {
        if (faqUrlName) {
            this[NavigationMixin.Navigate]({
                type: "standard__knowledgeArticlePage",
                attributes: {
                    articleType: "Knowledge__kav",
                    urlName: faqUrlName
                }
            });
            return;
        }

        this[NavigationMixin.Navigate]({
            type: "standard__recordPage",
            attributes: {
                recordId: faqId,
                objectApiName: "Knowledge__kav",
                actionName: "view"
            }
        });
    }

    async searchFaq() {
        await this.withLoading(async () => {
            const inputFaq = this.template.querySelector("[data-id='cercaFaqInput']");
            const returnFaq = await this.searchKnowledgeFaq(inputFaq?.value);

            var faqList = JSON.parse(JSON.stringify(returnFaq));
            let tempEvent = [];
            faqList.forEach((faq) => {
                let formatCreateDate = this.formatDate(faq.CreatedDate);
                let faqImage = faq?.AQP_Faq_Image_Url__c ? faq.AQP_Faq_Image_Url__c : this.imageDissalatore;

                tempEvent.push({
                    id: faq.Id,
                    urlName: faq.UrlName,
                    title: faq.Title,
                    date: formatCreateDate,
                    description: faq.Summary,
                    type: "FAQ",
                    image: faqImage
                });
            });

            this.events = tempEvent;
        });
    }

    async searchKnowledgeFaq(searchInput) {
        const faqList = await searchFaqArticles({ searchKey: searchInput, faqLanguage: this.userCurrentLanguage });
        return faqList;
    }

    formatDate(dateToFormat) {
        const date = new Date(dateToFormat);
        return date.toLocaleString("it-IT", {
            day: "2-digit",
            month: "2-digit",
            year: "numeric",
            hour: "2-digit",
            minute: "2-digit"
        });
    }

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

    handleTileKeyDown(event) {
        if (event.key === "Enter" || event.key === " ") {
            event.preventDefault();
            const faqId = event.currentTarget.dataset.id;
            const faqUrlName = event.currentTarget.dataset.urlName;
            this.goToFaq(faqId, faqUrlName);
        }
    }
}