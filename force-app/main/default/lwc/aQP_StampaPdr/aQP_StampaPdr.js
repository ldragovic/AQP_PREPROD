import { LightningElement, wire, track } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import getCAComboboxList from '@salesforce/apex/AQP_SchedaClienteWrapperController.getCAComboboxList';
import getAnalisiPdr from '@salesforce/apex/AQP_FattureDaRateizzare.getAnalisiPdr';
import createAndSaveIdCallout from '@salesforce/apex/AQP_FattureDaRateizzare.createAndSaveIdCallout';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getFattureAttiveData from '@salesforce/apex/AQP_FattureDaRateizzare.getFattureAttiveData';
import { NavigationMixin } from 'lightning/navigation';
import CASE_BA_FIELD from '@salesforce/schema/Case.AQP_BillingAccount__c';
import CASE_BA_CA_FIELD from '@salesforce/schema/Case.AQP_BillingAccount__r.AQP_Conto_Contrattuale__c';
import { getRecord, getFieldValue,updateRecord } from 'lightning/uiRecordApi';
import deleteOnChangeCA from '@salesforce/apex/AQP_FattureDaRateizzare.deleteOnChangeCA';

export default class AQP_StampaPdr extends NavigationMixin(LightningElement) {
    nomeScheda = 'Piani di rateizzazione attivi';
    recordId;
    @track showSpinner = false;
    @track isDataFound = false;
    noResultsMessage = 'Premere cerca per sincronizzare le fatture da SAP o premere aggiorna per recuperare i dati presenti a sistema';
    showUpdateButton = true;
    searchDisabledButton = false;

    // ====== FILTRO CA ======
        CAOptions = [];
        @track selectedCA;
        lastBAId = null; // nuovo - per delete on change CA
        disableCACombobox = false;
        CAfilterClass = '';
        messCANonCompilato;

    // ====== FILTRO EMAIL ======
    
   contactEMail;

    // ====== DATA TABLE ======
    columns = [];
    @track data = [];
    dataToDisplay = [];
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
    @track schedaSintesiFromSrv;
    @track esitoGetFattureData;
    @track errorMessages = [];

    //subscription = null;
    currentIdCallout;
    wiredCaseResult;
    get isDataEmpty() {
        return this.data.length === 0 && this.showUpdateButton; // da aggiungere  && this.showUpdateButton - tolto per test
    }

    get formattedSchedaSintesi() {
        if (!this.schedaSintesiFromSrv) {
            return '';
        }
        return this.schedaSintesiFromSrv.replace(/\n/g, '<br>');
    }

    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.recordId = currentPageReference.attributes.recordId;
            console.log('RecordId Case: ', this.recordId);
        }
    }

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
                    this.numeroRecord = 0;
                    this.isDataFound = false;
                    this.hasPianoRateizzazione = false;
                    this.fatturePianoAttivo = [];
                    this.showUpdateButton = false;
                    this.searchDisabledButton = false;
                    this.errorMessageFromSrv = [];
                    this.schedaSintesiFromSrv = null;
                    this.esitoGetFattureData = null;
                    this.errorMessages = [];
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

    connectedCallback() {
        this.loadCAOptions();
    }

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

    searchData() {
        if (!this.selectedCA) {
            this.CAfilterClass = 'slds-has-error';
            this.messCANonCompilato = 'Per proseguire il case deve avere un Conto Contrattuale associato';
            return;
        }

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
                        this.loadFatture();
                    }, 8000); // 8 secondi di attesa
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

    loadFatture() {
        this.showSpinner = true;
        getFattureAttiveData({ caseId: this.recordId })
            .then(result => {
                this.data = result.fatture || [];
                this.numeroRecord = this.data.length;
                this.isDataFound = this.data.length > 0;
                //this.errorMessageFromSrv = result.errorMessage || null;
                if (result.errorMessage) {
                    this.errorMessageFromSrv = result.errorMessage.split(';').map(msg => msg.trim());
                }
                this.schedaSintesiFromSrv = result.schedaSintesi || null;
                this.esitoGetFattureData = result.esito || null //da utilizzare per casistica di KO
                console.log('isDataFound: ', this.isDataFound);

                if (this.isDataFound && this.esitoGetFattureData === 'OK') {
                    // Aggiungo campo URL per il link della fattura basato su Id
                    this.data = this.data.map(row => {
                        //const fatturaDisplay = row.AQP_Numero_Fattura__c ? row.AQP_Numero_Fattura__c : row.AQP_IncNonRic__c;
                        const fatturaDisplay = row.AQP_Numero_Fattura__c;
                        
                        return {
                            ...row,
                            fatturaUrl: `/lightning/r/Fattura__c/${row.Id}/view`,
                            fatturaDisplay: fatturaDisplay
                        };
                    });

                    const columnLabelMap = {
                        'AQP_Numero_Fattura__c': 'Fattura',
                        'AQP_Data_Scadenza__c': 'Data Scadenza',
                        'AQP_PdrAttivo__c': 'PDR attivo'
                    };

                    const orderedFields = [
                        'AQP_Numero_Fattura__c',
                        'AQP_Data_Scadenza__c',
                        'AQP_PdrAttivo__c'
                    ];

                    this.columns = [
                        {
                            label: 'Fattura',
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
                            })),
                        {
                            label: '',
                            type: 'button-icon',
                            initialWidth: 50,
                            typeAttributes: {
                                iconName: 'utility:save',
                                name: 'copy_to_case',
                                title: 'Salva numero PdR sul Case',
                                variant: 'bare'
                            }
                        }
                    ];


                    this.searchDisabledButton = true;
                    this.page = 1;
                    this.paginationHelper();
                    this.noResultsMessage = '';
                } else if (this.esitoGetFattureData === 'KO') {
                    this.data = [];
                    this.dataToDisplay = [];
                    this.noResultsMessage = '';
                    this.showUpdateButton = false;
                    this.searchDisabledButton = false;
                    this.paginationHelper();
                } else {
                    this.data = [];
                    this.dataToDisplay = [];
                    this.noResultsMessage = 'Dati non ancora disponibili. Premi "Aggiorna" per ritentare.';
                    this.showUpdateButton = true;
                    //this.searchDisabledButton = true;
                    this.paginationHelper();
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

    openRecordInNewTab(recordId) {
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

    handleRefresh() {
        this.loadFatture();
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


    copyPdRValueToCase(row) {
        const valoreDaCopiare = row.AQP_PdrAttivo__c;
        if (!valoreDaCopiare) {
            this.showToast(
                'Attenzione',
                'Valore non disponibile',
                'warning'
            );
            return;
        }

        const fields = {
            Id: this.recordId,
            AQP_Numero_Piano_Rata_Testo__c: valoreDaCopiare
        };

        updateRecord({ fields })
            .then(() => {
                this.showToast(
                    'Successo',
                    'Numero PdR salvato correttamente sul ticket',
                    'success'
                );
            })
            .catch(error => {
                this.showToast(
                    'Errore',
                    error.body?.message || 'Errore nel salvataggio',
                    'error'
                );
            });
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

    openRecordInNewTab(recordId) {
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
        if (actionName === 'copy_to_case') {
                    this.copyPdRValueToCase(row);
                }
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

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
}