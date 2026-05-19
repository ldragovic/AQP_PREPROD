/**
 * Created by fabriziocitro on 04/02/25.
 */

import {LightningElement, api} from 'lwc';
import getRecordDetails from "@salesforce/apex/AQP_HeaderCommunityController.getUlterioriDettagli";

export default class AQP_HeaderCommunityUlterioriDettagli extends LightningElement {

    @api recordId;
    @api recordName;
    @api recordLabel;

    recordTypeDeveloperName;
    recordStatus;
    isClosed = false;
    isOpenAndNuovoAllaccio = false;
    isOpenAndInnovazione = false;
    isOpenAndNuovoContratto = false;
    isOpenAndVoltura = false;
    isModalOpen = false;
    modalType = '';
    activeComponentUpdateUlterioriDettagli = false;

    connectedCallback() {
        console.log('this.recordId: ', this.recordId);
        window.addEventListener('closemodal', this.closeModal.bind(this));
        this.fetchRecordDetails();
    }

    async fetchRecordDetails() {
        try {
            const data = await getRecordDetails({ recordId: this.recordId });

            this.recordName = data.Name;
            this.recordLabel = 'Ulteriori Dettagli';
            this.recordTypeDeveloperName = data.RecordType.DeveloperName;
            this.recordStatus = data.AQP_Stato__c;

            // Logica per mostrare i componenti
            this.isClosed = this.recordStatus === "Chiuso";
            this.isOpenAndNuovoAllaccio = this.recordStatus === "Aperto" && this.recordTypeDeveloperName === "Ulteriori_Dettagli_Nuovo_Allaccio";
            this.isOpenAndInnovazione = this.recordStatus === "Aperto" && (this.recordTypeDeveloperName === "AQP_Ulteriori_Dettagli_Innovazione_Preventivo" ||this.recordTypeDeveloperName === "AQP_Ulteriori_Dettagli_Rec_Type") ;
            this.isOpenAndNuovoContratto = this.recordStatus === "Aperto" && this.recordTypeDeveloperName === "Ulteriori_Dettagli_Nuovo_Contratto";
            this.isOpenAndVoltura = this.recordStatus === "Aperto" && this.recordTypeDeveloperName === "Ulteriori_Dettagli_Voltura";

            console.log('this.isClosed: ', this.isClosed);
            console.log('this.isOpenAndNuovoAllaccio: ', this.isOpenAndNuovoAllaccio);
            console.log('this.isOpenAndInnovazione: ', this.isOpenAndInnovazione);
            console.log('this.isOpenAndNuovoContratto: ', this.isOpenAndNuovoContratto);
            console.log('this.isOpenAndVoltura: ', this.isOpenAndVoltura);

        } catch (error) {
            console.error("Errore nel recuperare i dettagli del record:", error);
        }
    }


    get modalTitle() {
        switch (this.modalType) {
            case 'nuovoAllaccio':
                return 'Nuovo Allaccio';
            case 'innovazione':
                return 'Innovazione';
            case 'nuovoContratto':
                return 'Nuovo Contratto';
            case 'voltura':
                return 'Voltura';
            /*case 'riapertura':
                return 'Riapertura Ulteriori Dettagli';*/
            default:
                return '';
        }
    }

    get isNuovoAllaccio() {
        return this.modalType === 'nuovoAllaccio';
    }

    get isInnovazione() {
        return this.modalType === 'innovazione';
    }

    get isNuovoContratto() {
        return this.modalType === 'nuovoContratto';
    }

    get isVoltura() {
        return this.modalType === 'voltura';
    }

   /* get isRiapertura() {
        return this.modalType === 'riapertura';
    }*/

    openModal(event) {
        this.modalType = event.target.dataset.type;
        this.isModalOpen = true;
    }

    closeModal() {
        this.isModalOpen = false;
        this.modalType = '';
    }

    // Calcola il valore del title
    get recordTitle() {
        return `${this.recordName} - ${this.recordLabel}`;
    }

    runUpdateUlterioriDettagli (){
        this.activeComponentUpdateUlterioriDettagli = true;
        window.location.reload();
    }

}