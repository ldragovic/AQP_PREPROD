import { LightningElement, wire } from "lwc";
import { CurrentPageReference } from "lightning/navigation";
import currentLanguage from "@salesforce/i18n/lang";
import getArticleDetail from "@salesforce/apex/AQP_PC_KnowledgeDetailController.getArticleDetail";

export default class AQP_PC_KnowledgeDetailLwc extends LightningElement {
    article;
    error;
    isLoading = true;
    currentUrlName;

    @wire(CurrentPageReference)
    async handlePageReference(pageRef) {
        const nextUrlName = this.resolveUrlName(pageRef);
        if (!nextUrlName || nextUrlName === this.currentUrlName) {
            if (!nextUrlName) {
                this.isLoading = false;
            }
            return;
        }

        this.currentUrlName = nextUrlName;
        await this.loadArticle();
    }

    get pageTitle() {
        return this.article?.title || "";
    }

    get hasArticle() {
        return Boolean(this.article);
    }

    get hasSummary() {
        return Boolean(this.article?.summary);
    }

    get hasImage() {
        return Boolean(this.article?.imageUrl);
    }

    get formattedDate() {
        if (!this.article?.lastPublishedDate) {
            return "";
        }

        return new Intl.DateTimeFormat("it-IT", {
            day: "2-digit",
            month: "long",
            year: "numeric"
        }).format(new Date(this.article.lastPublishedDate));
    }

    async loadArticle() {
        this.isLoading = true;
        this.error = undefined;

        try {
            this.article = await getArticleDetail({
                urlName: this.currentUrlName,
                articleLanguage: this.normalizeLanguage(currentLanguage)
            });
        } catch (err) {
            this.article = undefined;
            this.error = err;
        } finally {
            this.isLoading = false;
        }
    }

    resolveUrlName(pageRef) {
        const refUrlName = pageRef?.attributes?.urlName;
        if (refUrlName) {
            return refUrlName;
        }

        const path = window.location.pathname || "";
        const segments = path.split("/").filter(Boolean);
        return segments.length ? segments[segments.length - 1] : null;
    }

    normalizeLanguage(language) {
        if (language === "en-US") {
            return "en_US";
        }
        return language || "it";
    }
}