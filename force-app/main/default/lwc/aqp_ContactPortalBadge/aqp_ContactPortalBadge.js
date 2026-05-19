// Data Richiesta: 20260410 - 20260410_Dettaglio_ISSUE_10042026.md - Item ID72
import { LightningElement, api, wire } from 'lwc';
import getPortalUser from '@salesforce/apex/AQP_ContactPortalBadgeController.getPortalUser';

export default class Aqp_ContactPortalBadge extends LightningElement {
    @api recordId;

    hasPortalUser = false;
    portalUsername;

    @wire(getPortalUser, { contactId: '$recordId' })
    wiredPortalUser({ error, data }) {
        if (data) {
            this.hasPortalUser = true;
            this.portalUsername = data.Username;
        } else {
            this.hasPortalUser = false;
            this.portalUsername = null;
        }
    }
}