import { LightningElement, wire, track } from 'lwc';
import getMioProfilo from '@salesforce/apex/AQP_Sportello_Comnuale_Controller.getMioProfilo';
import updateContact from '@salesforce/apex/AQP_Sportello_Comnuale_Controller.updateContact';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';
import { loadStyle } from 'lightning/platformResourceLoader';
import AqpScStyleCss from '@salesforce/resourceUrl/AqpScStyleCss';

export default class AQP_SC_Il_Mio_Profilo extends LightningElement {
    @track contactId;
    @track nome;
    @track cognome;
    @track email;
    @track codiceFiscale;
    @track cellulare;
    @track telefonoUfficio;
    @track comune;
    @track dataInizioConvenzione;
    @track dataFineConvenzione;
    @track referenteComunale;
    @track note;
    @track isLoading = false;
    @track profileLoaded = false;
    @track error;

    wiredProfileResult;

    connectedCallback() {
        loadStyle(this, AqpScStyleCss)
            .then(() => {
                console.log('CSS caricato con successo');
            })
            .catch(error => {
                console.error('Errore nel caricamento del CSS', error);
            });
    }

    @wire(getMioProfilo)
    wiredProfile(result) {
        this.wiredProfileResult = result;
        if(result.data) {
            console.log('esult.data***: '+ JSON.stringify(result.data));
            this.contactId = result.data.contactId != null ? result.data.contactId : '' ;
            this.nome = result.data.nome != null ? result.data.nome : '' ;
            this.cognome = result.data.cognome != null ? result.data.cognome : '' ;
            this.email = result.data.email != null ? result.data.email : '' ;
            this.codiceFiscale = result.data.codiceFiscale != null ? result.data.codiceFiscale : '' ;
            this.cellulare = result.data.cellulare != null ? result.data.cellulare : '' ;
            this.telefonoUfficio = result.data.telefonoUfficio != null ? result.data.telefonoUfficio : '' ;
            this.comune = result.data.comune != null ? result.data.comune : '' ;
            this.dataInizioConvenzione = result.data.dataInizioConvenzione != null ? result.data.dataInizioConvenzione : '' ;
            this.dataFineConvenzione = result.data.dataFineConvenzione != null ? result.data.dataFineConvenzione : '' ;
            this.referenteComunale = result.data.referenteComunale != null ? result.data.referenteComunale : '' ;
            this.note = result.data.note != null ? result.data.note : '' ;
            this.profileLoaded = true;
            console.log('contactID: ', this.contactId);
        } else if(result.error) {
            this.error = result.error;
            this.profileLoaded = false;
        }
    }

    handleInputChange(event) {
        const field = event.target.dataset.field;
        this[field] = event.target.value;
    }

    updateProfile() {
        this.isLoading = true;
        updateContact({
            contactId: this.contactId,
            nome: this.nome,
            cognome: this.cognome,
            cellulare: this.cellulare,
            telefonoUfficio: this.telefonoUfficio
        })
        .then(() => {
            this.dispatchEvent(new ShowToastEvent({
                title: 'Successo',
                message: 'Dati aggiornati correttamente.',
                variant: 'success'
            }));
            return refreshApex(this.wiredProfileResult);
        })
        .then(() => {
            // Ferma lo spinner quando refreshApex completa
            this.isLoading = false;
        })
        .catch(error => {
            this.dispatchEvent(new ShowToastEvent({
                title: 'Errore',
                message: 'Aggiornamento non riuscito: ' + error.body.message,
                variant: 'error'
            }));
            this.isLoading = false;
        });
    }

    goBack() {
        window.history.back();
    }
}