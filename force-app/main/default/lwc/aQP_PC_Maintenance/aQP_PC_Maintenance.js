import { LightningElement } from 'lwc';
import LOGO_IMG from '@salesforce/resourceUrl/AQP_LogoAQP';
import MAINT_END from '@salesforce/label/c.AQP_PC_Maintenance_Datetime_End';
import getMaintenanceEndLabel from '@salesforce/apex/AQP_PC_MaintenanceService.getMaintenanceEndLabel';

const TICK_MS = 1000;

export default class AQP_PC_Maintenance extends LightningElement {
    targetDate = null; // Date
    humanDate = '';

    timerId = null;

    cdDays = '0';
    cdHours = '00';
    cdMinutes = '00';
    cdSeconds = '00';

    connectedCallback() {
        this.initFromServer();
        this.startTimer();
    }

    disconnectedCallback() {
        this.stopTimer();
    }

    get bgStyle() {
        // background gradiente blu
        return `
            background: radial-gradient(1200px 600px at 20% 10%, rgba(38, 132, 255, 0.35), transparent 60%),
                        linear-gradient(160deg, #0b2e4a 0%, #0e4a7a 45%, #0a3a63 100%);
        `;
    }

    get logoUrl() {
        return LOGO_IMG;
    }

    get hasTargetDate() {
        return this.targetDate instanceof Date && !isNaN(this.targetDate.getTime());
    }

    get isFuture() {
        if (!this.hasTargetDate) return false;
        return this.targetDate.getTime() > Date.now();
    }

    async initFromServer() {
        let maintenanceEnd = MAINT_END;

        try {
            const serverValue = await getMaintenanceEndLabel();
            if (typeof serverValue === 'string' && serverValue.trim()) {
                maintenanceEnd = serverValue;
            }
        } catch (error) {
            // fallback al valore statico importato se la lettura server fallisce
            // eslint-disable-next-line no-console
            console.warn('Unable to refresh maintenance end label from Apex.', error);
        }

        this.initFromValue(maintenanceEnd);
    }

    initFromValue(value) {
        const parsed = this.parseYYYYMMDDHHMMSS(value);

        if (!parsed) {
            this.targetDate = null;
            this.humanDate = '';
            this.setCountdownZeros();
            return;
        }

        this.targetDate = parsed;
        this.humanDate = this.formatHumanItalian(this.targetDate);
        this.updateCountdown(); // update immediato
    }

    startTimer() {
        this.stopTimer();
        this.timerId = setInterval(() => this.updateCountdown(), TICK_MS);
    }

    stopTimer() {
        if (this.timerId) {
            clearInterval(this.timerId);
            this.timerId = null;
        }
    }

    updateCountdown() {
        if (!this.hasTargetDate) {
            this.setCountdownZeros();
            return;
        }

        const diffMs = this.targetDate.getTime() - Date.now();

        if (diffMs <= 0) {
            // countdown finito
            this.cdDays = '0';
            this.cdHours = '00';
            this.cdMinutes = '00';
            this.cdSeconds = '00';
            return;
        }

        const totalSeconds = Math.floor(diffMs / 1000);

        const days = Math.floor(totalSeconds / 86400);
        const hours = Math.floor((totalSeconds % 86400) / 3600);
        const minutes = Math.floor((totalSeconds % 3600) / 60);
        const seconds = totalSeconds % 60;

        this.cdDays = String(days);
        this.cdHours = this.pad2(hours);
        this.cdMinutes = this.pad2(minutes);
        this.cdSeconds = this.pad2(seconds);
    }

    setCountdownZeros() {
        this.cdDays = '0';
        this.cdHours = '00';
        this.cdMinutes = '00';
        this.cdSeconds = '00';
    }

    pad2(n) {
        return String(n).padStart(2, '0');
    }

    /**
     * Parse di stringa YYYYMMDDHHMMSS -> Date (ora locale del browser)
     * Esempio: 20260330080000 -> 30/03/2026 08:00:00
     */
    parseYYYYMMDDHHMMSS(value) {
        if (!value || typeof value !== 'string') return null;

        const s = value.trim();
        if (!/^\d{14}$/.test(s)) return null;

        const year = Number(s.slice(0, 4));
        const month = Number(s.slice(4, 6));  // 1-12
        const day = Number(s.slice(6, 8));
        const hour = Number(s.slice(8, 10));
        const minute = Number(s.slice(10, 12));
        const second = Number(s.slice(12, 14));

        const d = new Date(year, month - 1, day, hour, minute, second);

        // Validazione: evita normalizzazioni silenziose (es. 20260230080000 -> marzo)
        if (
            d.getFullYear() !== year ||
            d.getMonth() !== (month - 1) ||
            d.getDate() !== day ||
            d.getHours() !== hour ||
            d.getMinutes() !== minute ||
            d.getSeconds() !== second
        ) {
            return null;
        }

        return d;
    }

    /**
     * “Lunedì 30 marzo 2026 alle 08:00”
     */
    formatHumanItalian(dateObj) {
        const weekday = new Intl.DateTimeFormat('it-IT', { weekday: 'long' }).format(dateObj);
        const day = new Intl.DateTimeFormat('it-IT', { day: '2-digit' }).format(dateObj);
        const month = new Intl.DateTimeFormat('it-IT', { month: 'long' }).format(dateObj);
        const year = new Intl.DateTimeFormat('it-IT', { year: 'numeric' }).format(dateObj);
        const time = new Intl.DateTimeFormat('it-IT', { hour: '2-digit', minute: '2-digit' }).format(dateObj);

        // capitalizza weekday
        const weekdayCap = weekday.charAt(0).toUpperCase() + weekday.slice(1);

        return `${weekdayCap} ${day} ${month} ${year} alle ${time}`;
    }
}
