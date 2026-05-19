import { LightningElement, wire, track } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import getCAComboboxList from '@salesforce/apex/AQP_SchedaClienteWrapperController.getCAComboboxList';
import getAnalisiPdr from '@salesforce/apex/AQP_FattureDaRateizzare.getAnalisiPdr';
import createAndSaveIdCallout from '@salesforce/apex/AQP_FattureDaRateizzare.createAndSaveIdCallout';
import deleteOnChangeCA from '@salesforce/apex/AQP_FattureDaRateizzare.deleteOnChangeCA';
import getPianoPDR from '@salesforce/apex/AQP_FattureDaRateizzare.getPianoPDR';
//import getCaseAccountEmail from '@salesforce/apex/AQP_FattureDaRateizzare.getCaseAccountEmail';
import annullaPianoRateizzazione from '@salesforce/apex/AQP_FattureDaRateizzare.annullaPianoRateizzazione';
//import getAllMaxRateModelli from '@salesforce/apex/AQP_FattureDaRateizzare.getAllMaxRateModelli';
//import getPdrConfiguration from '@salesforce/apex/AQP_FattureDaRateizzare.getPdrConfiguration';
import initPdrData from '@salesforce/apex/AQP_FattureDaRateizzare.initPdrData';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
// import { subscribe, MessageContext, unsubscribe } from 'lightning/messageService';
// import ESITO_EVENT_CHANNEL from '@salesforce/messageChannel/AQP_EsitoAnalisiPdr_Event__c';
//import { subscribe, unsubscribe, onError } from 'lightning/empApi';
import getFattureData from '@salesforce/apex/AQP_FattureDaRateizzare.getFattureData';
import aggiornaFattureSelezionate from '@salesforce/apex/AQP_FattureDaRateizzare.aggiornaFattureSelezionate';
import { NavigationMixin } from 'lightning/navigation';
//import { openSubtab, getEnclosingTabId } from 'lightning/platformWorkspaceApi';
import { getRecord, getFieldValue,updateRecord } from 'lightning/uiRecordApi';
import CASE_BA_FIELD from '@salesforce/schema/Case.AQP_BillingAccount__c';
import CASE_BA_CA_FIELD from '@salesforce/schema/Case.AQP_BillingAccount__r.AQP_Conto_Contrattuale__c';
import FATT_IN_MORA_FIELD from '@salesforce/schema/Case.AQP_Fatture_in_mora__c';

export default class AQP_FattureDaRateizzare extends NavigationMixin(LightningElement) {
    nomeScheda = 'Fatture da Rateizzare';
    recordId;
    @track showSpinner = false;
    @track isDataFound = false;
    noResultsMessage = 'Premere cerca per sincronizzare le fatture da SAP o premere aggiorna per recuperare i dati presenti a sistema';
    showUpdateButton = true;
    searchDisabledButton = false;
    @track selectedRowIds = [];
    hasShownNonRateizzabileToast = false;


    @track showModal = false;
    @track modelloPdROptions = [];
    @track selectedModelloPdR;
    modelloToTipoMap = {};
    selectedTipoPdR = null;
    @track numeroRate;
    @track maxRate = 10;
    @track maxRateInfo = null;
    @track maxRateMetadataMap = {};

    // ====== FILTRO CA ======
    CAOptions = [];
    @track selectedCA;
    lastBAId = null; // nuovo - per delete on change CA
    disableCACombobox = false;
    CAfilterClass = '';
    messCANonCompilato;

    // ====== FILTRO EMAIL ======
    /*
    EmailOptions = [];
    EmailfilterClass = '';
    messEmailNonCompilato;
    */
   contactEMail;

    // ====== DATA TABLE ======
    columns = [];
    columnsPiano = [];
    @track data = [];
    dataToDisplay = [];
    preselectedRows = [];
    numeroRecord = 0;
    sortBy;
    sortDirection;

    // ====== PAGINAZIONE ======
    numberOfResultPerPage = [
        { label: '5', value: '5' },
        { label: '10', value: '10' },
        { label: '15', value: '15' },
        { label: '20', value: '20' },
        { label: '100', value: '100' }
    ];
    rowPerPageRender = '20';
    numberOfRows = 20;
    page = 1;
    totalPages = 1;
    disablePrevious = true;
    disableNext = true;

    @track errorMessageFromSrv = [];
    @track alertMessageFromSrv = [];
    @track schedaSintesiFromSrv;
    @track showSchedaSintesi = true;
    @track esitoGetFattureData;
    @track errorMessages = [];
    @track fatturePianoAttivo = []; // Fatture con AQP_CheckedPDR__c == true
    @track hasPianoRateizzazione = false;
    alertFatturePrioritarieEnabled = true; //imposto alert attivo di default

    //subscription = null;
    currentIdCallout;

    // @wire(MessageContext)
    // messageContext;

    //alert di conferma - start
    @track showConfirmModal = false;
    @track confirmMessage = '';
    confirmOkCallback; // funzione in caso di OK

    wiredCaseResult;

    @wire(getRecord, { 
        recordId: '$recordId', 
        fields: [CASE_BA_FIELD, CASE_BA_CA_FIELD] 
    })
    wiredCase(value) {
        this.wiredCaseResult = value;
        const { data, error } = value;
        if (data) {
            //const newCA = getFieldValue(data, CASE_BA_CA_FIELD);
            const rawNewCA = getFieldValue(data, CASE_BA_CA_FIELD);
            const baId = getFieldValue(data, CASE_BA_FIELD); // per on change CA
            const newCA = rawNewCA ? String(rawNewCA).trim() : null;
            //const oldCA = this.selectedCA ? String(this.selectedCA).trim() : null;
            console.log('wiredCase - newCA:', newCA, 'selectedCA:', this.selectedCA, 'baId:', baId);
            if (!baId) {
                this.showToast(
                    'Attenzione', 
                    'Non è stato trovato un CA legato al Case!', 
                    'warning'
                );
            }

            if (this.lastBAId && baId !== this.lastBAId) {
                console.log('Cambio CA rilevato (Id diverso), cancello fatture');
                this.handleChangeCA(); 
            }

            this.lastBAId = baId;

            const oldSelectedCA = this.selectedCA;
            if (!oldSelectedCA || baId !== oldSelectedCA) {
                console.log('TO DO - loadCAOptions - selectedCA: ' + oldSelectedCA + ' ' + baId);
                this.selectedCA = baId;
                this.CAfilterClass = '';
                this.messCANonCompilato = null;
                this.loadCAOptions();
            }
            /*
            if (oldCA && (newCA !== oldCA)) {
                console.log('TO DO - handleChangeCA');
                this.handleChangeCA();
            }

            if (!oldCA || newCA !== oldCA) {
                this.selectedCA = newCA;
                console.log('TO DO - loadCAOptions - selectedCA: ' + this.selectedCA);
                this.CAfilterClass = '';
                this.messCANonCompilato = null;
                this.loadCAOptions();
            }

            
            if (this.selectedCA && (newCA !== this.selectedCA)) {
                this.handleChangeCA();
            }
            
            
            if (newCA && newCA !== this.selectedCA) {
                this.selectedCA = newCA;
                this.CAfilterClass = '';
                this.messCANonCompilato = null;
                this.loadCAOptions();
            }
            */
        } else if (error) {
            console.error(error);
        }
    }

    handleChangeCA() {
        this.showSpinner = true;
        deleteOnChangeCA({ caseId: this.recordId })
            .then(() => {
                this.data = [];
                this.dataToDisplay = [];
                this.preselectedRows = [];
                this.numeroRecord = 0;
                this.isDataFound = false;
                this.hasPianoRateizzazione = false;
                this.fatturePianoAttivo = [];
                this.showUpdateButton = false;
                this.searchDisabledButton = false;
                this.errorMessageFromSrv = [];
                this.alertMessageFromSrv = [];
                this.schedaSintesiFromSrv = null;
                this.esitoGetFattureData = null;
                this.errorMessages = [];
                this.updateFattureInMora(false);
                this.noResultsMessage = 'Premere cerca per sincronizzare le fatture da SAP';
                this.resetSelections();
                this.showToast(
                    'Info',
                    'Il Conto Contrattuale è stato modificato. Le fatture legate al precedente CA sono state eliminate.',
                    'info'
                );
            })
            .catch(error => {
                this.showToast('Errore', error.body ? error.body.message : error.message, 'error');
            })
            .finally(() => {
                this.showSpinner = false;
            });
    }

    
    openConfirmModal(message, okCallback) {
        this.confirmMessage = message;
        this.confirmOkCallback = okCallback;
        this.showConfirmModal = true;
    }

    handleConfirmOk() {
        this.showConfirmModal = false;
        if (this.confirmOkCallback) {
            this.confirmOkCallback();
        }
    }

    handleConfirmCancel() {
        this.showConfirmModal = false;
        this.resetNumeroRate();
    }
    //alert di conferma - end

    connectedCallback() {
        //this.loadCAOptions();
        // Ascolto EMP API direttamente
        //this.registerErrorListener();
        // All'avvio carico eventuali fatture con piano di rateizzazione
        //this.retrievePianoPDR();
        //this.loadMaxRateMetadata();
        //this.loadPdrConfigurations();
        this.initPdr();
    }

    initPdr() {
        this.showSpinner = true;
        initPdrData({ caseId: this.recordId })
            .then(result => {
                // fattura eventuale piano PDR
                this.fatturePianoAttivo = result.fatturePianoPdr || [];
                if (this.fatturePianoAttivo.length > 0) {
                    this.showPianoPDR();
                    this.showSchedaSintesi = result.fatturePianoPdr[0].AQP_Show_Scheda_Sintesi__c;
                }

                // metadata max rate
                this.maxRateMetadataMap = {};
                (result.maxRateModelli || []).forEach(item => {
                    this.maxRateMetadataMap[item.DeveloperName] = {
                        maxRate: item.AQP_Numero_Rate__c,
                        tipoRate: item.AQP_Tipo_Rate__c,
                        calcInt: item.AQP_Cal_Int__c ? 'Con Calc. Int.' : 'Senza Calc. Int.'
                    };
                });

                // configurazione PDR
                const config = result.pdrConfig;
                this.alertFatturePrioritarieEnabled = config && config.AQP_AlertFatturePrioritarie__c !== undefined ? config.AQP_AlertFatturePrioritarie__c : true;

                // check su contactEmail
                this.contactEmail = result.emailContact;
                if (!this.contactEmail || this.contactEmail.trim() === '') {
                    this.showToast('Attenzione', 'Per proseguire il case deve avere un indirizzo email associato', 'warning');
                }
                this.showSpinner = false;
            })
            .catch(error => {
                console.error('Errore init PDR:', error);
                this.showSpinner = false;
                this.showToast('Errore', 'Impossibile inizializzare i dati PDR.', 'error');
            });
    }

    showPianoPDR() {
        this.hasPianoRateizzazione = true;

        const columnPianoMap = {
            AQP_Data_Inizio_PDR__c: 'Data Inizio PDR',
            AQP_Modello_PDR__c: 'Modello Pdr scelto',
            AQP_Numero_Rate__c: 'Numero Rate'
        };

        const orderedPianoFields = [
            'AQP_Data_Inizio_PDR__c',
            'AQP_Modello_PDR__c',
            'AQP_Numero_Rate__c'
        ];

        this.columnsPiano = orderedPianoFields.map(key => ({
            label: columnPianoMap[key] || key,
            fieldName: key,
            type: key === 'AQP_Data_Inizio_PDR__c' ? 'date' : 'text'
        }));

        this.loadFatture(true);
    }

    /*
    loadPdrConfigurations() {
        getPdrConfiguration()
            .then(config => {
                this.alertFatturePrioritarieEnabled = config.AQP_AlertFatturePrioritarie__c;
            })
            .catch(error => {
                console.error('Errore caricamento configurazione:', error);
                this.alertFatturePrioritarieEnabled = true; //imposto alert attivo di default
            });
    }

    loadMaxRateMetadata() {
        getAllMaxRateModelli()
            .then(result => {
                this.maxRateMetadataMap = {};
                result.forEach(item => {
                    this.maxRateMetadataMap[item.DeveloperName] = {
                        maxRate: item.AQP_Numero_Rate__c,
                        tipoRate: item.AQP_Tipo_Rate__c,
                        calcInt: item.AQP_Cal_Int__c ? 'Con Calc. Int.' : 'Senza Calc. Int.'
                    };
                });
            })
            .catch(error => {
                this.showToast('Errore', 'Impossibile caricare configurazioni modello PdR.', 'error');
            });
    }
    */

    retrievePianoPDR() {
        this.showSpinner = true;
        getPianoPDR({ caseId: this.recordId })
            .then(result => {
                this.fatturePianoAttivo = result;
                if (this.fatturePianoAttivo.length > 0) {
                    this.showPianoPDR();
                }
                this.showSpinner = false;
            });
    }

    handleAnnullaPiano() {
        /*
        const conferma = window.confirm('Sei sicuro di voler annullare il piano di rateizzazione?');

        if (!conferma) {
            return;
        }
        */
        this.openConfirmModal(
            'Sei sicuro di voler annullare il piano di rateizzazione?',
            () => this.annullaPiano()
        );
        return;
    }

    annullaPiano() {
        
        this.showSpinner = true; 
        annullaPianoRateizzazione({ caseId: this.recordId })
            .then(() => {
                this.hasPianoRateizzazione = false;
                this.fatturePianoAttivo = [];
                this.loadFatture(false);
                this.showSpinner = false; 
                this.resetNumeroRate();
                this.updateFattureInMora(false);
                this.preselectedRowsAct();
                this.showToast('Successo', 'Piano di rateizzazione annullato correttamente.', 'success');
            })
            .catch(error => {
                this.showSpinner = false; 
                this.showToast('Errore', error.body ? error.body.message : error.message, 'error');
            });
    }

    get isDataEmpty() {
        return this.data.length === 0 && this.showUpdateButton; // da aggiungere  && this.showUpdateButton - tolto per test
    }

    get formattedSchedaSintesi() {
        if (!this.schedaSintesiFromSrv) {
            return '';
        }
        return this.schedaSintesiFromSrv.replace(/\n/g, '<br>');
    }

    /*
    disconnectedCallback() {
        console.log('in disconnectedCallback');
        this.handleUnsubscribe();
    }

    // commento - passo a platform event
    
    subscribeToEvent() {
        console.log('in subscribeToEvent: ', this.subscription);
        if (!this.subscription) {
            this.subscription = subscribe(
                this.messageContext,
                ESITO_EVENT_CHANNEL,
                (message) => this.handleEvent(message)
            );
            console.log('this subscription: ', this.subscription);
        }
    }

    unsubscribeToEvent() {
        console.log('in unsubscribeToEvent');
        if (this.subscription) {
            unsubscribe(this.subscription);
            this.subscription = null;
        }
    }

    // EMP API subscription
    handleSubscribe() {
        if (this.subscription) {
            return;
        }
        const channelName = '/event/AQP_EsitoAnalisiPdr_Event__e';
        const replayId = -1; // -1 per ottenere solo nuovi eventi
        subscribe(channelName, replayId, this.handleEvent.bind(this)).then(response => {
            this.subscription = response;
            console.log('EMP API subscription: ', this.subscription);
        });
    }

    handleUnsubscribe() {
        if (this.subscription) {
            unsubscribe(this.subscription, response => {
                console.log('EMP API unsubscribe response: ', response);
                this.subscription = null;
            });
        }
    }

    registerErrorListener() {
        onError(error => {
            console.error('EMP API error: ', error);
        });
    }

    handleEvent(message) {
        console.log('Evento Platform Event ricevuto:', message);
        const payload = message.data.payload;
        if (payload?.AQP_IdCallout__c && payload.AQP_IdCallout__c === this.currentIdCallout) {
            this.showSpinner = true;
            getFattureData({ caseId: this.recordId })
                .then(result => {
                    this.data = result;
                    this.page = 1;
                    this.paginationHelper();
                    this.showSpinner = false;
                    this.isDataFound = this.data.length > 0;
                    if (!this.isDataFound) {
                        this.noResultsMessage = 'Nessun dato trovato';
                    }
                })
                .catch(() => {
                    this.showSpinner = false;
                });
        }
    }
    */

    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.recordId = currentPageReference.attributes.recordId;
            console.log('RecordId Case: ', this.recordId);
        }
    }

    /*
    @wire(getCAComboboxList, {
        recordId: '$recordId',
        nomeScheda: '$nomeScheda',
        contesto: null,
        tipoOggetto: 'Case'
    })
    wiredCAOptions({ data, error }) {
        if (data) {
            if (data.esito === 'KO') {
                this.disableCACombobox = true;
                this.showToast('Attenzione', data.messaggio, 'warning');
            } else {
                this.CAOptions = data.combobox;
                if (this.CAOptions.length === 1) {
                    this.selectedCA = this.CAOptions[0].value;
                    this.disableCACombobox = true;
                }
            }
        } else if (error) {
            this.showToast('Errore', error.body ? error.body.message : error.message, 'error');
        }
    }
    */
    
    loadCAOptions() {
        getCAComboboxList({
            recordId: this.recordId,
            nomeScheda: this.nomeScheda,
            contesto: null,
            tipoOggetto: 'Case'
        })
            .then((res) => {
                if (res.esito === 'KO') {
                    this.disableCACombobox = true;
                    this.showToast('Attenzione', res.messaggio, 'warning');
                } else {
                    this.CAOptions = res.combobox;
                    if (this.CAOptions.length === 1) {
                        this.selectedCA = this.CAOptions[0].value;
                        this.disableCACombobox = true;
                    }
                }
            })
            .catch((error) => {
                this.showToast('Errore', error.message, 'error');
            });
    }

    handleCAFilterChange(event) {
        this.selectedCA = event.detail.value;
        this.CAfilterClass = '';
        this.messCANonCompilato = null;
    }

    /*
    handleEmailFilterChange(event) {
        this.selectedEmail = event.detail.value;
        this.EmailfilterClass = '';
        this.messEmailNonCompilato = null;
    }
    */

    searchData() {
        if (!this.selectedCA) {
            this.CAfilterClass = 'slds-has-error';
            this.messCANonCompilato = 'Per proseguire il case deve avere un Conto Contrattuale associato';
            return;
        }

        //const caIdUsatoPerRicerca = this.selectedCA;

        /*
        if (!this.contactEmail) {
            getCaseAccountEmail({ caseId: this.recordId })
                .then(email => {
                    if (email && email.trim() !== '') {
                        this.contactEmail = email;
                    }
                })
        }

        if (!this.contactEmail) {
            //this.EmailfilterClass = 'slds-has-error';
            //this.messEmailNonCompilato = 'Per proseguire il case deve avere un indirizzo email associato';
            this.errorMessages = ['Per proseguire il case deve avere un indirizzo email associato'];
            return;
        }
        */

        this.showSpinner = true;
        this.noResultsMessage = '';
        this.errorMessages = [];
        this.showUpdateButton = false;
        this.searchDisabledButton = true;
        this.esitoGetFattureData = null;

        createAndSaveIdCallout({ recordId: this.recordId })
            .then((idCallout) => {
                if (!idCallout) {
                    this.errorMessages = ['Errore in fase di cancellazione delle fatture'];
                    this.searchDisabledButton = false;
                    this.isDataFound = false;
                    this.showSpinner = false;
                    return Promise.reject('idCallout null');
                }
                this.currentIdCallout = idCallout;
                return getAnalisiPdr({
                    recordId: this.recordId,
                    selectedCA: this.selectedCA,
                    idCallout: idCallout
                });
            })
            .then((resp) => {
                let result = JSON.parse(resp);

                if (result.ESITO === 'KO' && result.ShowMessage) {
                    this.errorMessages = result.ShowMessage.split(';').map(msg => msg.trim());
                    //this.showToast('Attenzione', 'Errore da SAP', 'warning');
                    this.searchDisabledButton = false;
                    this.isDataFound = false;
                    this.showSpinner = false;
                    return;
                } else {
                    this.errorMessages = [];
                }

                if (result.ESITO === 'OK') {
                    this.showToast('Info', 'Ricerca eseguita con successo. Attendere caricamento dati...', 'info');
                    // Aspetto un po' e poi chiamo getFatture
                    setTimeout(() => {
                        this.loadFatture(false);
                    }, 8000); // 8 secondi di attesa
                    // SECONDO TENTATIVO dopo 10 secondi totali (se primo non ha dato risultati) - in caso regolare lo spinner
                    /*
                    setTimeout(() => {
                        if (!this.isDataFound || this.data.length === 0) {
                            this.showSpinner = true;
                            this.showToast('Info', 'Secondo tentativo di caricamento dati...', 'info');
                            this.loadFatture(false);
                        }
                    }, 10000); // 10 secondi
                    */
                } else {
                    this.isDataFound = false;
                    this.showToast('Attenzione', 'Nessun dato trovato o errore', 'warning');
                    this.showSpinner = false;
                }
            })
            .catch((error) => {
                this.showToast('Errore', error.body ? error.body.message : error.message, 'error');
                this.showSpinner = false;
            });
    }

    //commento per rifarlo con modifiche errori non bloccanti recuperati da chiamata esitoAnalisiPdr
    /*
    loadFatture(isPianoR) {
        this.showSpinner = true;
        getFattureData({ caseId: this.recordId, isPDR: isPianoR })
            .then(result => {
                this.data = result;
                this.numeroRecord = this.data.length;
                this.isDataFound = this.data.length > 0;
                console.log('isDataFound: ', this.isDataFound);

                const columnLabelMap = {
                    'Name': 'Fattura',
                    'AQP_Numero_Contratto_Sap__c': 'Numero Contratto',
                    'AQP_RaccCost__c': 'Numero Raccomandata',
                    'AQP_Tipo_PDR__c': 'Tipo PdR',
                    'AQP_Modello_PDR__c': 'Modello PdR',
                    'AQP_Modello_PDR_Unico__c': 'Modello PdR Unico',
                    'AQP_Data_Scadenza__c': 'Data Scadenza',
                    'AQP_Importo__c': 'Importo'
                };

                if (this.isDataFound) {
                    // Aggiungo campo URL per il link della fattura basato su Id
                    this.data = this.data.map(row => ({
                        ...row,
                        fatturaUrl: `/lightning/r/Fattura__c/${row.Id}/view`
                    }));

                    const orderedFields = [
                        'Name',
                        'AQP_Numero_Contratto_Sap__c',
                        'AQP_RaccCost__c',
                        'AQP_Tipo_PDR__c',
                        'AQP_Modello_PDR__c',
                        'AQP_Modello_PDR_Unico__c',
                        'AQP_Data_Scadenza__c',
                        'AQP_Importo__c'
                    ];

                    this.columns = [
                        {
                            label: 'Fattura',
                            type: 'button',
                            initialWidth: 180,
                            typeAttributes: {
                                label: { fieldName: 'Name' },
                                name: 'open_record',
                                title: 'Apri Fattura',
                                variant: 'base'
                            }
                        },
                        ...orderedFields
                            .filter(key => key !== 'Name')
                            .map(key => ({
                                label: columnLabelMap[key] || key,
                                fieldName: key,
                                type: (key === 'AQP_Data_Scadenza__c') ? 'date' :
                                    (key === 'AQP_Importo__c') ? 'currency' : 'text'
                            }))
                    ];

                    this.page = 1;
                    this.paginationHelper();
                    this.noResultsMessage = '';
                } else {
                    this.data = [];
                    this.dataToDisplay = [];
                    this.noResultsMessage = 'Dati non ancora disponibili. Premi "Aggiorna" per ritentare.';
                    this.showUpdateButton = true;
                    this.paginationHelper();
                }
                this.showSpinner = false;
            })
            .catch(() => {
                this.showSpinner = false;
                this.noResultsMessage = 'Errore nel caricamento dati.';
            });
    }
    */

    loadFatture(isPianoR) {
        this.showSpinner = true;
        getFattureData({ caseId: this.recordId, isPDR: isPianoR })
            .then(result => {
                this.data = result.fatture || [];
                this.numeroRecord = this.data.length;
                this.isDataFound = this.data.length > 0;
                //this.errorMessageFromSrv = result.errorMessage || null;
                if (result.errorMessage) {
                    this.errorMessageFromSrv = result.errorMessage
                        ? result.errorMessage.split(';').map(msg => msg.trim())
                        : [];
                }
                if (result.alertMessage) {
                    this.alertMessageFromSrv = result.alertMessage
                                            ? result.alertMessage.split(';').map(msg => msg.trim())
                                            : [];
                }
                this.schedaSintesiFromSrv = result.schedaSintesi || null;
                this.esitoGetFattureData = result.esito || null //da utilizzare per casistica di KO
                console.log('isDataFound: ', this.isDataFound);

                if (this.isDataFound && this.esitoGetFattureData === 'OK') {
                    // Aggiungo campo URL per il link della fattura basato su Id
                    this.data = this.data.map(row => {
                        let importoConEuro = '';
                        let importoConEuroRes = '';
                        const importo = row.AQP_Importo_Rateizzabile__c;
                        const importoRes = row.AQP_Importo_Residuo__c;
                        if (importo !== null && importo !== undefined && !isNaN(importo)) {
                            const formatter = new Intl.NumberFormat('it-IT', {
                                style: 'decimal',
                                minimumFractionDigits: 2,
                                maximumFractionDigits: 2
                            });
                            importoConEuro = `${formatter.format(row.AQP_Importo_Rateizzabile__c)} €`;
                        }
                        if (importoRes !== null && importoRes !== undefined && !isNaN(importoRes)) {
                                                    const formatter = new Intl.NumberFormat('it-IT', {
                                                        style: 'decimal',
                                                        minimumFractionDigits: 2,
                                                        maximumFractionDigits: 2
                                                    });
                                                    importoConEuroRes = `${formatter.format(row.AQP_Importo_Residuo__c)} €`;
                                                }

                        const fatturaDisplay = row.AQP_Numero_Fattura__c ? row.AQP_Numero_Fattura__c : row.AQP_IncNonRic__c;
                        
                        return {
                            ...row,
                            fatturaUrl: `/lightning/r/Fattura__c/${row.Id}/view`,
                            importoConEuro: importoConEuro,
                            importoConEuroRes: importoConEuroRes,
                            fatturaDisplay: fatturaDisplay
                        };
                    });

                    const columnLabelMap = {
                        'AQP_Numero_Fattura__c': 'Fattura/Incasso',
                        'AQP_Numero_Contratto_Sap__c': 'Numero Contratto',
                        'AQP_RaccCost__c': 'Numero Raccomandata',
                        'AQP_Tipo_PDR__c': 'Tipo PdR',
                        'AQP_Modello_PDR__c': 'Modello PdR',
                        'AQP_Modello_PDR_Unico__c': 'Modello PdR Unico',
                        'AQP_Data_Scadenza__c': 'Data Scadenza',
                        'AQP_Condizione__c': 'Condizione',
                        'importoConEuro': 'Importo Rateizzabile',
                        'importoConEuroRes': 'Importo Residuo'
                    };

                    const orderedFields = [
                        'AQP_Numero_Fattura__c',
                        'AQP_Numero_Contratto_Sap__c',
                        'AQP_RaccCost__c',
                        'AQP_Tipo_PDR__c',
                        'AQP_Modello_PDR__c',
                        'AQP_Modello_PDR_Unico__c',
                        'AQP_Data_Scadenza__c',
                        'AQP_Condizione__c',
                        'importoConEuro',
                        'importoConEuroRes',
                    ];

                    this.columns = [
                        {
                            label: 'Fattura/Incasso',
                            type: 'button',
                            initialWidth: 180,
                            typeAttributes: {
                                label: { fieldName: 'fatturaDisplay' },
                                name: 'open_record',
                                title: 'Apri Fattura',
                                variant: 'base'
                            }
                        },
                        ...orderedFields
                        .filter(key => key !== 'AQP_Numero_Fattura__c')
                        .map(key => ({
                            label: columnLabelMap[key] || key,
                            fieldName: key,
                            type: key === 'AQP_Data_Scadenza__c' ? 'date' : 'text'
                        }))
                    ];

                    /*
                    if (this.errorMessageFromSrv) {
                        this.showToast('Avviso', this.errorMessageFromSrv, 'warning');
                    }
                    */

                    this.searchDisabledButton = true;
                    this.page = 1;
                    this.paginationHelper();
                    if(!isPianoR){
                    this.preselectedRowsAct();
                    }
                    this.noResultsMessage = '';
                } else if (this.esitoGetFattureData === 'KO') {
                    this.data = [];
                    this.dataToDisplay = [];
                    this.preselectedRows = [];
                    this.noResultsMessage = '';
                    this.showUpdateButton = false;
                    this.searchDisabledButton = false;
                    this.paginationHelper();
                    this.resetSelections();
                } else {
                    this.data = [];
                    this.dataToDisplay = [];
                    this.preselectedRows = [];
                    this.noResultsMessage = 'Dati non ancora disponibili. Premi "Aggiorna" per ritentare.';
                    this.showUpdateButton = true;
                    //this.searchDisabledButton = true;
                    this.paginationHelper();
                    this.resetSelections();
                }
                this.showSpinner = false;
            })
            .catch(() => {
                this.showSpinner = false;
                this.noResultsMessage = 'Errore nel caricamento dati.';
            });
    }

    invokeWorkspaceAPI(methodName, methodArgs) {
        return new Promise((resolve, reject) => {
            const apiEvent = new CustomEvent("internalapievent", {
                bubbles: true,
                composed: true,
                cancelable: false,
                detail: {
                    category: "workspaceAPI",
                    methodName: methodName,
                    methodArgs: methodArgs,
                    callback: (err, response) => {
                        if (err) {
                            return reject(err);
                        } else {
                            return resolve(response);
                        }
                    }
                }
            });
            window.dispatchEvent(apiEvent);
        });
    }
    isCommunity() {
        return window.location.pathname.includes('/s/');
    }

    openRecordInNewTab(recordId) {
        if (this.isCommunity()) {
            const indexS = window.location.pathname.indexOf('/s/');
            const base = `${window.location.origin}${window.location.pathname.substring(0, indexS + 2)}`;
            const url = `${base}/detail/${recordId}`;
            console.log('Apro in community: ', url);
            window.open(url, '_blank');
            return;
        }
        this.invokeWorkspaceAPI('isConsoleNavigation').then(isConsole => {
            if (isConsole) {
                this.invokeWorkspaceAPI('getFocusedTabInfo').then(focusedTab => {
                    this.invokeWorkspaceAPI('openSubtab', {
                        parentTabId: focusedTab.tabId,
                        recordId: recordId,
                        focus: true
                    }).then(tabId => {
                        console.log('Subtab aperto, id:', tabId);
                    });
                });
            } else {
                window.open(`/lightning/r/Fattura__c/${recordId}/view`, '_blank');
            }
        }).catch(error => {
            this.showToast('Errore', 'Impossibile aprire il tab: ' + (error.body ? error.body.message : error.message), 'error');
            console.error(error);
        });
    }


    handleRowAction(event) {
        const actionName = event.detail.action.name;
        const row = event.detail.row;
        if (actionName === 'open_record') {
            this.openRecordInNewTab(row.Id);
        }
    }


    /*
    handleRowAction(event) {
        const actionName = event.detail.action.name;
        const row = event.detail.row;
        if (actionName === 'open_record') {
            this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: row.Id,
                actionName: 'view'
            }
            },
            true // apre in nuovo tab
            );
        }
    }
    */


    handleRefresh() {
        this.loadFatture(false);
    }

    paginationHelper() {
        const totalPages = Math.ceil(this.numeroRecord / this.numberOfRows) || 1;
        this.totalPages = totalPages;
        this.disablePrevious = this.page === 1;
        this.disableNext = this.page === totalPages;
        const start = (this.page - 1) * this.numberOfRows;
        const end = start + this.numberOfRows;
        this.dataToDisplay = this.data.slice(start, end);

        const selectedOnPage = this.dataToDisplay
            .filter(row => this.selectedRowIds.includes(row.Id) && (row.AQP_Tipo_PDR__c || '').toLowerCase() !== 'non rateizzabile')
            .map(r => r.Id);
        if(this.template.querySelector('lightning-datatable')) {
            this.template.querySelector('lightning-datatable').selectedRows = selectedOnPage;
        }
    }

    preselectedRowsAct(){
       this.preselectedRows = this.dataToDisplay
                  .filter(row => (row.AQP_Tipo_PDR__c || '').toLowerCase() !== 'non rateizzabile')
                  .map(row => row.Id);
       const filteredSelected = this.data.filter(row =>
                      (row.AQP_Tipo_PDR__c || '').toLowerCase() !== 'non rateizzabile'
                  );
      this.selectedFatture = filteredSelected;
      this.selectedRowIds = filteredSelected.map(r => r.Id);
      this.showSchedaSintesi=true;
    }

    handleRowPerPage(event) {
        this.numberOfRows = Number(event.detail.value);
        this.rowPerPageRender = event.detail.value;
        this.page = 1;
        this.paginationHelper();
    }

    handleNext() {
        if (this.page < this.totalPages) {
            this.page++;
            this.paginationHelper();
        }
    }

    handlePrevious() {
        if (this.page > 1) {
            this.page--;
            this.paginationHelper();
        }
    }

    doSorting(event) {
        const { fieldName: sortBy, sortDirection } = event.detail;
        this.sortBy = sortBy;
        this.sortDirection = sortDirection;
        this.sortData(sortBy, sortDirection);
        this.paginationHelper();
    }

    sortData(fieldname, direction) {
        let parseData = [...this.data];
        let keyValue = (a) => a[fieldname];
        let isReverse = direction === 'asc' ? 1 : -1;
        parseData.sort((x, y) => {
            x = keyValue(x) || '';
            y = keyValue(y) || '';
            return isReverse * ((x > y) - (y > x));
        });
        this.data = parseData;
    }
    
    /*handleRowSelection(event) {
        const currentlySelectedIds = event.detail.selectedRows.map(row => row.Id);
        const visibleRowIds = this.dataToDisplay.map(row => row.Id);
        this.selectedRowIds = this.selectedRowIds.filter(id => !visibleRowIds.includes(id));
        this.selectedRowIds = [...this.selectedRowIds, ...currentlySelectedIds];

        const filteredSelected = this.data.filter(row => 
            this.selectedRowIds.includes(row.Id) && 
            (row.AQP_Tipo_PDR__c || '').toLowerCase() !== 'non rateizzabile'
        );

        this.template.querySelector('lightning-datatable').selectedRows = filteredSelected.map(r => r.Id);
        this.selectedFatture = filteredSelected;
        console.log('Righe selezionate totali filtrate:', this.selectedFatture);

        if(filteredSelected.length < this.selectedRowIds.length) {
            this.showToast('Attenzione', 'Le fatture non rateizzabili non possono essere selezionate', 'warning');
        }
    }*/
    /*handleRowSelection(event) {
        const currentlySelectedIds = event.detail.selectedRows.map(row => row.Id);
        const visibleRowIds = this.dataToDisplay.map(row => row.Id);
        this.selectedRowIds = this.selectedRowIds.filter(id => !visibleRowIds.includes(id));
        this.selectedRowIds = [...this.selectedRowIds, ...currentlySelectedIds];
        const filteredSelected = this.data.filter(row =>
            this.selectedRowIds.includes(row.Id) &&
            (row.AQP_Tipo_PDR__c || '').toLowerCase() !== 'non rateizzabile'
        );
        if(this.template.querySelector('lightning-datatable')) {
            this.template.querySelector('lightning-datatable').selectedRows = filteredSelected.map(r => r.Id);
        }
        const nonRateizzabiliSelezionate = this.selectedRowIds.length - filteredSelected.length;
        if (nonRateizzabiliSelezionate > 0 && !this.hasShownNonRateizzabileToast) {
            this.showToast('Attenzione', 'Le fatture non rateizzabili non possono essere selezionate', 'warning');
            this.hasShownNonRateizzabileToast = true;
        }
        if (nonRateizzabiliSelezionate === 0) {
            this.hasShownNonRateizzabileToast = false;
        }
        this.selectedFatture = filteredSelected;
        const totalRateizzabili = this.data
                                              .filter(row => (row.AQP_Tipo_PDR__c || '').toLowerCase() !== 'non rateizzabile')
                                              .map(row => row.Id);
        this.showSchedaSintesi = this.selectedFatture.length === totalRateizzabili.length;
    }*/
    handleRowSelection(event) {
        const currentlySelectedIds = event.detail.selectedRows.map(r => r.Id);
        const visibleRowIds = this.dataToDisplay.map(r => r.Id);

        // Rimuove tutte le righe visibili dall'elenco globale
        this.selectedRowIds = this.selectedRowIds.filter(id => !visibleRowIds.includes(id));

        // Aggiunge quelle selezionate ora, solo se rateizzabili
        const selectableVisibleIds = this.dataToDisplay
            .filter(row => (row.AQP_Tipo_PDR__c || '').toLowerCase() !== 'non rateizzabile')
            .map(row => row.Id);

        this.selectedRowIds = [
            ...this.selectedRowIds,
            ...currentlySelectedIds.filter(id => selectableVisibleIds.includes(id))
        ];

        this.syncDerivedState();
    }


    syncDerivedState() {
        const rateizzabili = this.data.filter(row =>
            (row.AQP_Tipo_PDR__c || '').toLowerCase() !== 'non rateizzabile'
        );
        this.selectedFatture = rateizzabili.filter(row =>
            this.selectedRowIds.includes(row.Id)
        );
        const nonRateizzabiliSelezionate =
            this.selectedRowIds.length - this.selectedFatture.length;
        if (nonRateizzabiliSelezionate > 0 && !this.hasShownNonRateizzabileToast) {
            this.showToast(
                'Attenzione',
                'Le fatture non rateizzabili non possono essere selezionate',
                'warning'
            );
            this.hasShownNonRateizzabileToast = true;
        }
        if (nonRateizzabiliSelezionate === 0) {
            this.hasShownNonRateizzabileToast = false;
        }
        this.showSchedaSintesi =
            this.selectedFatture.length === rateizzabili.length;
    }

    get nonRateizzabiliIds() {
        return this.data
            .filter(row =>
                (row.AQP_Tipo_PDR__c || '').toLowerCase() === 'non rateizzabile'
            )
            .map(row => row.Id);
    }
    get visibleSelectedIds() {
        const visibleIds = this.dataToDisplay.map(r => r.Id);
        return this.selectedRowIds.filter(id => visibleIds.includes(id));
    }
    // Seleziona tutte le righe rateizzabili su tutte le pagine
    selectAllRateizzabili() {
        this.selectedRowIds = this.data
            .filter(row => (row.AQP_Tipo_PDR__c || '').toLowerCase() !== 'non rateizzabile')
            .map(row => row.Id);

        this.syncDerivedState();
    }

    // Deseleziona tutte le righe
    deselectAll() {
        this.selectedRowIds = [];
        this.syncDerivedState();
    }

    
    /*
    handleRowSelection(event) {
        const currentlySelectedIds = event.detail.selectedRows.map(row => row.Id);
        const visibleRowIds = this.dataToDisplay.map(row => row.Id);

        this.selectedRowIds = this.selectedRowIds.filter(id => !visibleRowIds.includes(id));
        this.selectedRowIds = [...this.selectedRowIds, ...currentlySelectedIds];

        const filteredSelected = this.data.filter(row => 
            this.selectedRowIds.includes(row.Id) && 
            row.AQP_Tipo_PDR__c !== 'Non rateizzabile'
        );

        if(this.template.querySelector('lightning-datatable')) {
            this.template.querySelector('lightning-datatable').selectedRows = filteredSelected.map(r => r.Id);
        }

        const nonRateizzabiliSelezionate = this.selectedRowIds.length - filteredSelected.length;

        if (nonRateizzabiliSelezionate > 0 && !this.hasShownNonRateizzabileToast) {
            this.showToast('Attenzione', 'Le fatture non rateizzabili non possono essere selezionate', 'warning');
            this.hasShownNonRateizzabileToast = true;
        }

        if (nonRateizzabiliSelezionate === 0) {
            this.hasShownNonRateizzabileToast = false;
        }

        this.selectedFatture = filteredSelected;
        console.log('Righe selezionate totali filtrate:', this.selectedFatture.length);
    }
    */


    handleScegliPDR() {
        if (!this.selectedFatture || this.selectedFatture.length === 0) {
            this.showToast('Attenzione', 'Seleziona almeno una fattura per procedere.', 'warning');
            return;
        }
        this.populateModelloPdROptions();
        this.calcolaMaxRate();
        this.showModal = true;
    }

    calcolaMaxRate() {
        this.maxRate = 10; // esempio statico, da capire il parametro da utilizzare per valorizzare il max rate
        this.numeroRate = Math.min(this.numeroRate, this.maxRate);
    }

    /*
    handleModelloChange(event) {
        this.selectedModelloPdR = event.detail.value;
        this.selectedTipoPdR = this.modelloToTipoMap[this.selectedModelloPdR] || null;
    }
    */

    handleModelloChange(event) {
        this.selectedModelloPdR = event.detail.value;
        this.selectedTipoPdR = this.modelloToTipoMap[this.selectedModelloPdR] || null;

        if (this.selectedModelloPdR && this.maxRateMetadataMap[this.selectedModelloPdR]) {
            const meta = this.maxRateMetadataMap[this.selectedModelloPdR];
            this.maxRate = meta.maxRate;
            this.maxRateInfo = meta;
            if (this.numeroRate > this.maxRate) {
                this.numeroRate = this.maxRate;
            }
        } else {
            this.maxRate = 10;
            this.maxRateInfo = null;
        }
    }



    /*
    handleNumeroRateChange(event) {
        const val = parseInt(event.detail.value, 10);
        if (val <= this.maxRate && val > 0) {
            this.numeroRate = val;
        } else {
            this.showToast('Errore', `Numero Rate deve essere positivo e non superare ${this.maxRate}`, 'error');
            event.target.value = this.numeroRate;
        }
    }
    */

    handleNumeroRateChange(event) {
        this.numeroRate = event.detail.value;
    }


    handleProcedi() {

        if (!this.selectedModelloPdR) {
            this.showToast('Attenzione', 'Seleziona un Modello PDR prima di procedere.', 'warning');
            return;
        }

        const rateInput = this.template.querySelector('.numero-rate-input');
        const rawValue = this.numeroRate;

        let numero = parseInt(rawValue, 10);

        if (!rawValue || isNaN(numero) || numero <= 1 || numero > this.maxRate) {
            const msg = `Inserire un numero di rate compreso tra 2 e ${this.maxRate}.`;
            rateInput.setCustomValidity(msg);
            rateInput.reportValidity();
            return;
        } else {
            rateInput.setCustomValidity('');
            rateInput.reportValidity();
        }

        this.numeroRate = numero;

        const pianosenzaAcconto = (this.selectedTipoPdR === 'Senza Acconto'); //da capire in caso di modello unico come procedere(per adesso non controllo il tipo - modelloUnico non lo metto in mappa)
        console.log('pianosenzaAcconto: ', pianosenzaAcconto);
        const fattureSenzaAccontoDisponibili = this.data.filter(f => (f.AQP_Tipo_PDR__c === 'Senza Acconto' || f.AQP_Tipo_PDR__c === 'Acconto')); //capire se il check va fatto comunque solo su quelle senza acconto o possono avere il campo raccomandata valorizzato anche quelle con acconto
        //const fattureSenzaAccontoDisponibili = this.data.filter(f => (f.AQP_Tipo_PDR__c !== 'Non rateizzabile')); //se richiesto abilitare questa in sostituzione
        console.log('fattureSenzaAccontoDisponibili: ', fattureSenzaAccontoDisponibili.length);
        const nonSelezionatePrioritarie = fattureSenzaAccontoDisponibili.filter(f =>
            f.AQP_RaccCost__c && !this.selectedFatture.some(sel => sel.Id === f.Id)
        );
        console.log('nonSelezionatePrioritarie: ', nonSelezionatePrioritarie.length);
        console.log('selectedFatture:', this.selectedFatture.length);

        if (nonSelezionatePrioritarie.length > 0 && this.alertFatturePrioritarieEnabled) { // aggiungere pianosenzaAcconto && se deve tornare il check anche sul tipo di piano per avere l'alert
            //this.showToast('Attenzione', 'Ci sono fatture prioritarie non selezionate per il piano senza acconto.', 'warning');
            //return;

            /*
            const conferma = window.confirm('Ci sono fatture prioritarie non selezionate per il piano senza acconto, procedere comunque?');
            if (!conferma) {
                return;
            }
            this.aggiornaFatture();
            */
            this.showModal = false;
            this.openConfirmModal(
                'Non hai selezionato fatture oggetto di costituzione in mora. Se prosegui, sarà necessario effettuare la rateizzazione manualmente. Procedere comunque?',
                () => {this.aggiornaFatture();
                      this.updateFattureInMora(true);
            });
            //this.showModal = true;
            return;
        }
        this.aggiornaFatture();
    }

    aggiornaFatture() {
        this.showModal = false;

        if (!this.selectedFatture || this.selectedFatture.length === 0) {
            this.showToast('Attenzione', 'Nessuna fattura selezionata per l\'aggiornamento.', 'warning');
            return;
        }

        const fattureIds = this.selectedFatture.map(f => f.Id);
        const modelloPDR = this.selectedModelloPdR;
        const numeroRate = this.numeroRate;

        aggiornaFattureSelezionate({ fattureIds, modelloPDR, numeroRate, caseId: this.recordId, showScSintesi: this.showSchedaSintesi})
            .then(() => {
                this.showToast('Successo', 'Fatture aggiornate con il piano di rateizzazione.', 'success');
                this.retrievePianoPDR();
                //this.initPdr();
            })
            .catch(error => {
                this.showToast('Errore', error.body ? error.body.message : error.message, 'error');
            });
    }

    /*
    populateModelloPdROptions() {
        if (!this.selectedFatture || this.selectedFatture.length === 0) {
            this.modelloPdROptions = [];
            return;
        }

        const uniqueTipi = new Set(this.selectedFatture.map(f => f.AQP_Tipo_PDR__c));
        let uniqueValues = [];

        if (uniqueTipi.size === 1) {
            // Se i tipi PdR sono uguali uso AQP_Modello_PDR__c
            uniqueValues = [...new Set(this.selectedFatture.map(f => f.AQP_Modello_PDR__c))]
                .filter(val => val != null && val !== '');
        } else {
            // Se i tipi sono misti uso AQP_Modello_PdR_Unico__c
            uniqueValues = [...new Set(this.selectedFatture.map(f => f.AQP_Modello_PdR_Unico__c))]
                .filter(val => val != null && val !== '');
        }

        this.modelloPdROptions = uniqueValues.map(val => ({
            label: val,
            value: val
        }));

        this.selectedModelloPdR = this.modelloPdROptions.length > 0 ? this.modelloPdROptions[0].value : null;
    }

    populateModelloPdROptions() {
        if (!this.selectedFatture || this.selectedFatture.length === 0) {
            this.modelloPdROptions = [];
            this.modelloToTipoMap = {};
            this.selectedTipoPdR = null;
            this.selectedModelloPdR = null;
            return;
        }

        const uniqueTipi = new Set(this.selectedFatture.map(f => f.AQP_Tipo_PDR__c));
        let filteredFatture = [];

        if (uniqueTipi.size === 1) {
            filteredFatture = this.selectedFatture.filter(f => f.AQP_Modello_PDR__c);
            this.modelloPdROptions = [...new Set(filteredFatture.map(f => f.AQP_Modello_PDR__c))]
                .filter(val => val != null && val !== '')
                .map(val => ({ label: val, value: val }));
            // creo mappa modello->tipo
            this.modelloToTipoMap = {};
            filteredFatture.forEach(f => {
                if(f.AQP_Modello_PDR__c) this.modelloToTipoMap[f.AQP_Modello_PDR__c] = f.AQP_Tipo_PDR__c;
            });
        } else {
            filteredFatture = this.selectedFatture.filter(f => f.AQP_Modello_PDR_Unico__c);
            this.modelloPdROptions = [...new Set(filteredFatture.map(f => f.AQP_Modello_PDR_Unico__c))]
                .filter(val => val != null && val !== '')
                .map(val => ({ label: val, value: val }));
            // creo mappa modello->tipo anche per PDR Unico
            this.modelloToTipoMap = {};
            filteredFatture.forEach(f => {
                if(f.AQP_Modello_PDR_Unico__c) this.modelloToTipoMap[f.AQP_Modello_PDR_Unico__c] = f.AQP_Tipo_PDR__c;
            });
        }

        if (this.modelloPdROptions.length > 0) {
            this.selectedModelloPdR = this.modelloPdROptions[0].value;
            this.selectedTipoPdR = this.modelloToTipoMap[this.selectedModelloPdR] || null;
        } else {
            this.selectedModelloPdR = null;
            this.selectedTipoPdR = null;
        }
    }
    */

    populateModelloPdROptions() {
        this.modelloPdROptions = [];
        this.modelloToTipoMap = {};
        this.selectedModelloPdR = '';
        this.selectedTipoPdR = null;
        this.maxRateInfo = null;
        const uniqueTipi = new Set(this.selectedFatture.map(f => f.AQP_Tipo_PDR__c));
        let useModelloUnico = false;
        let commonModelli = [];

        // Prendo valorizzazioni del modello in comune se tutti dello stesso tipo
        if (uniqueTipi.size === 1) {
            const allModelliPerRiga = this.selectedFatture.map(f => {
                const raw = f.AQP_Modello_PDR__c || '';
                return raw
                    .split(',')
                    .map(s => s.trim())
                    .filter(s => s);
            });

            commonModelli = allModelliPerRiga[0] || [];
            for (let i = 1; i < allModelliPerRiga.length; i++) {
                const setCorrente = new Set(allModelliPerRiga[i]);
                commonModelli = commonModelli.filter(m => setCorrente.has(m));
            }
            commonModelli = [...new Set(commonModelli)];

            // Se non trovo modelli in comune utilizzo il modello unico (da chiarire questa casistica ma mi sembra la soluzione più logica)
            if (commonModelli.length === 0) {
                useModelloUnico = true;
            }
        } else {
            useModelloUnico = true;
        }

        if (useModelloUnico) {
            const uniqueModelliUnici = [...new Set(this.selectedFatture
                .map(f => f.AQP_Modello_PDR_Unico__c)
                .filter(val => val != null && val !== '')
            )];

            this.modelloPdROptions = uniqueModelliUnici.map(val => ({
                label: val,
                value: val
            }));

            this.modelloToTipoMap = {};
            this.selectedFatture.forEach(f => {
                const tipo = f.AQP_Tipo_PDR__c;
                const modUnico = f.AQP_Modello_PDR_Unico__c;
                if(modUnico && !this.modelloToTipoMap[modUnico]) {
                    this.modelloToTipoMap[modUnico] = tipo;
                }
            });

        } else {
            this.modelloPdROptions = commonModelli.map(val => ({
                label: val,
                value: val
            }));

            this.modelloToTipoMap = {};
            this.selectedFatture.forEach(f => {
                const tipo = f.AQP_Tipo_PDR__c;
                const raw = f.AQP_Modello_PDR__c || '';
                raw
                    .split(',')
                    .map(s => s.trim())
                    .filter(s => s)
                    .forEach(mod => {
                        if (commonModelli.includes(mod) && !this.modelloToTipoMap[mod]) {
                            this.modelloToTipoMap[mod] = tipo;
                        }
                    });
            });
        }

        /*
        if (this.modelloPdROptions.length > 0) {
            //this.selectedModelloPdR = this.modelloPdROptions[0].value;
            //this.selectedTipoPdR = this.modelloToTipoMap[this.selectedModelloPdR] || null;
            //const defaultOption = { label: '-- Scegli Il Modello PDR --', value: '' };
            //this.modelloPdROptions = [defaultOption, ...this.modelloPdROptions];
        } else {
            this.selectedModelloPdR = null;
            this.selectedTipoPdR = null;
        }
        */
       if (this.modelloPdROptions.length === 0) {
            this.selectedModelloPdR = null;
            this.selectedTipoPdR = null;
       }    
    }


    handleCloseModal() {
        this.showModal = false;
        this.resetNumeroRate();
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }

    resetNumeroRate() {
        this.numeroRate = null;

        /*
        const input = this.template.querySelector('.numero-rate-input');
        if (input) {
            input.value = '';
        }
        */
    }
    resetSelections() {
        this.selectedRowIds = [];
        this.selectedFatture = [];
        this.hasShownNonRateizzabileToast = false;

        const datatable = this.template.querySelector('lightning-datatable');
        if (datatable) {
            datatable.selectedRows = [];
        }
    }

    updateFattureInMora(value) {
            const fields = {};
            fields['Id'] = this.recordId;
            fields[FATT_IN_MORA_FIELD.fieldApiName] = value;
            const recordInput = { fields };
            updateRecord(recordInput)
                .then(() => {
                    console.log('Campo AQP_Fatture_in_mora__c aggiornato con successo.');
                })
                .catch(error => {
                    console.error('Errore durante l\'aggiornamento di AQP_Fatture_in_mora__c:', error);
                });
        }

}