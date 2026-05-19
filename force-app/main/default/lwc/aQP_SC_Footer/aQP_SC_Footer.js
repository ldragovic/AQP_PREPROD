import { LightningElement } from 'lwc';
import imgSportelloAQP from '@salesforce/resourceUrl/imgSportelloAQP';
import isGuest from '@salesforce/user/isGuest';
import getMaintenanceInfo from '@salesforce/apex/AQP_PC_MaintenanceService.getMaintenanceInfo';
import basePath from '@salesforce/community/basePath';

export default class AQP_SC_Footer extends LightningElement {
    bicIcon = imgSportelloAQP + '/BIC-2023.png';
    saIcon = imgSportelloAQP + '/sa_white_x2.png';
    ncIcon = imgSportelloAQP + '/nc_white_x2.png';
    attributionIcon = imgSportelloAQP + '/attribution_icon_white_x2.png';
    ccIcon = imgSportelloAQP + '/cc_icon_white_x2.png';
    maintenanceTimerId;
    static MAINTENANCE_POLL_MS = 120000;
    static NEW_TAB_ANNOUNCEMENT = " (si apre in una nuova scheda)";

    connectedCallback() {
        console.log('[AQP_SC_Footer] connectedCallback');
        this.checkMaintenance();
        this.startMaintenancePoll();
    }

    renderedCallback() {
        this.enhanceExternalLinksA11y();
    }

    disconnectedCallback() {
        this.stopMaintenancePoll();
    }

    startMaintenancePoll() {
        this.stopMaintenancePoll();
        this.maintenanceTimerId = window.setInterval(() => {
            console.log('[AQP_SC_Footer] maintenance poll tick');
            this.checkMaintenance();
        }, AQP_SC_Footer.MAINTENANCE_POLL_MS);
    }

    stopMaintenancePoll() {
        if (this.maintenanceTimerId) {
            window.clearInterval(this.maintenanceTimerId);
            this.maintenanceTimerId = null;
        }
    }

    async checkMaintenance() {
        try {
            console.log('[AQP_SC_Footer] checkMaintenance start');
            const info = await getMaintenanceInfo();
            console.log('[AQP_SC_Footer] maintenance info', JSON.stringify(info));
            if (!info || !info.maintenanceEnabled || info.bypass) {
                console.log('[AQP_SC_Footer] maintenance disabled or bypassed', {
                    maintenanceEnabled: info?.maintenanceEnabled,
                    bypass: info?.bypass
                });
                return;
            }

            const baseUrl = `${window.location.origin}${basePath}`;
            const maintenanceUrl = this.normalizeUrl(info.maintenancePath, baseUrl);
            console.log('[AQP_SC_Footer] baseUrl', baseUrl);
            console.log('[AQP_SC_Footer] maintenanceUrl', maintenanceUrl);

            if (isGuest) {
                console.log('[AQP_SC_Footer] user is GUEST');
                if (maintenanceUrl) {
                    const current = window.location.pathname + window.location.search + window.location.hash;
                    console.log('[AQP_SC_Footer] current location', current);
                    if (current !== info.maintenancePath && current !== maintenanceUrl) {
                        console.log('[AQP_SC_Footer] redirecting to maintenanceUrl');
                        window.location.assign(maintenanceUrl);
                    }
                }
                return;
            }

            const retUrl = maintenanceUrl || baseUrl;
            console.log('[AQP_SC_Footer] user is AUTH, logging out', { retUrl });
            window.location.assign(`${baseUrl}/secur/logout.jsp?retUrl=${encodeURIComponent(retUrl)}`);
        } catch (e) {
            console.error('[AQP_SC_Footer] checkMaintenance error', e);
        }
    }

    normalizeUrl(path, baseUrl) {
        console.log('[AQP_SC_Footer] normalizeUrl', { path, baseUrl });
        if (!path) return null;
        if (/^https?:\/\//i.test(path)) return path;
        if (path.startsWith('/')) return `${window.location.origin}${path}`;
        return `${baseUrl}/${path}`;
    }

    enhanceExternalLinksA11y() {
        const links = this.template.querySelectorAll("a[href]");
        links.forEach((link) => {
            const href = (link.getAttribute("href") || "").trim();
            if (!href || href === "#" || href.startsWith("javascript:")) {
                return;
            }

            link.setAttribute("target", "_blank");
            link.setAttribute("rel", "noopener noreferrer");

            if (link.dataset.newTabA11yApplied === "true") {
                return;
            }

            const baseLabel = (link.getAttribute("aria-label") || link.textContent || "").trim();
            const normalizedLabel = baseLabel.endsWith(AQP_SC_Footer.NEW_TAB_ANNOUNCEMENT)
                ? baseLabel
                : `${baseLabel}${AQP_SC_Footer.NEW_TAB_ANNOUNCEMENT}`;
            link.setAttribute("aria-label", normalizedLabel);
            link.dataset.newTabA11yApplied = "true";
        });
    }
}