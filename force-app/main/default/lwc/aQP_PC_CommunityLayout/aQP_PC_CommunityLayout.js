import { LightningElement } from "lwc";

/**
 * @slot themeHeaderRegion
 * @slot themeFooterRegion
 */
export default class AQP_PC_CommunityLayout extends LightningElement {
    onSkipToMainHandler;

    connectedCallback() {
        this.onSkipToMainHandler = () => this.focusMainContent();
        window.addEventListener("aqp_skip_to_main", this.onSkipToMainHandler);
    }

    disconnectedCallback() {
        if (this.onSkipToMainHandler) {
            window.removeEventListener("aqp_skip_to_main", this.onSkipToMainHandler);
        }
    }

    focusMainContent() {
        const mainContent = this.template.querySelector('[data-main-content="community"]');
        if (!mainContent) return;

        // Keep browser scroll and keyboard focus aligned on the primary region.
        mainContent.focus();
        mainContent.scrollIntoView({ behavior: "auto", block: "start" });
    }
}