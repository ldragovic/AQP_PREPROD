import { LightningElement, wire, track } from "lwc";
//START BELL NOTIFICATION
import { subscribe, unsubscribe, onError } from 'lightning/empApi';
//END BELL NOTIFICATION
import { getRecord } from "lightning/uiRecordApi";
import USER_ID from "@salesforce/user/Id";
import NAME_FIELD from "@salesforce/schema/User.Name";
import logoAQPResource from "@salesforce/resourceUrl/AQPLogoWhite";
import smallLogoResource from "@salesforce/resourceUrl/AQPSmallLogoWhite";

export default class AQP_SC_Custom_Header extends LightningElement {
    
     /** notifiche */
     @track isNotificationsOpen = false;
     @track hasNotifications = false;
     @track notifications = [];
    subscription = null;

    // URL di navigazione
    communityHomeUrl = "/";
    casePageUrl = "/s/case/Case/Default";
    reportPageUrl = "/s/report/Report/Recent";
    profilePageUrl = "/s/il-mio-profilo";
    logoutUrl = "/servlet/networks/switch?startURL=%2Fsecur%2Flogout.jsp";

    // Risorse statiche
    logoAQP = logoAQPResource; // Logo per desktop/tablet
    smallLogo = smallLogoResource; // Logo per mobile

    // Dati utente
    userFullName = "Utente";
    @wire(getRecord, { recordId: USER_ID, fields: [NAME_FIELD] })
    wiredUser({ error, data }) {
        if (data) {
            this.userFullName = data.fields.Name.value;
        } else if (error) {
            this.userFullName = "Utente";
        }
    }

    //BELL NOTIFICATION START
    
     connectedCallback() {
         // EMP API: gestisco notifica chiusura case
         onError(error => console.error('EMP API error:', error));
         subscribe('/data/CaseChangeEvent', -1, this.handleCaseChange)
            .then(res => {
            this.subscription = res;
            console.log('Subscribed to', res.channel);
            });
     }
 
     handleCaseChange = (event) => {
        console.log('CDC event ricevuto:', event);
        const payload = event.data.payload;
        const header  = payload.ChangeEventHeader;
        const changed = header.changedFields;

        // se Status è cambiato in Closed e il creator è l’utente corrente
        if ( changed.includes('Status')
            && payload.Status     === 'Chiuso'
            && payload.CreatedById === USER_ID
        ) {
            this.notifications = [
            ...this.notifications,
            {
                id:      header.recordIds[0],
                message: `Case ${payload.CaseNumber} chiuso.`
            }
            ];
            this.hasNotifications = true;
        }
    };
 
    toggleNotifications() {
    this.isNotificationsOpen = !this.isNotificationsOpen;
        if (this.isNotificationsOpen) {
            this.hasNotifications = false;  // segna lette
        }
    }

    disconnectedCallback() {
    if (this.subscription) {
        unsubscribe(this.subscription, () => {
        console.log('Unsubscribed from', this.subscription.channel);
        });
    }
    }

    //BELL NOTIFICATION END

    // Stato dei menu e del campo di ricerca
    isUserMenuOpen = false;
    isSearchOpen = false;
    isBurgerMenuOpen = false;
    searchQuery = "";

    toggleUserMenu() {
        this.isUserMenuOpen = !this.isUserMenuOpen;
    }

    toggleSearch() {
        this.isSearchOpen = !this.isSearchOpen;
        if (this.isSearchOpen) {
            setTimeout(() => {
                const input = this.template.querySelector(".search-input");
                if (input) {
                    input.focus();
                }
            }, 300);
        }
    }

    toggleBurgerMenu() {
        this.isBurgerMenuOpen = !this.isBurgerMenuOpen;
    }

    handleSearchChange(event) {
        this.searchQuery = event.target.value;
    }

    handleSearchKeydown(event) {
        if (event.key === "Enter") {
            window.location.href = "https://newcrm-aqp--devb.sandbox.my.site.com/SCPartner/s/global-search/" + encodeURIComponent(this.searchQuery);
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
}