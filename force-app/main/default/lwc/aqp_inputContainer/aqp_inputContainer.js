import { LightningElement, track } from 'lwc';

export default class Aqp_inputContainer extends LightningElement {
    @track paramList = [
        { id: 1, label: 'BIC/SWIFT', value: '', required: true },
        { id: 2, label: 'IBAN', value: '', required: true },
        { id: 3, label: 'Nome Banca', value: '', required: false }
    ];

    handleValueChange(event) {
        const { id, value } = event.detail;
        this.paramList = this.paramList.map(param =>
            param.id === id ? { ...param, value } : param
        );
        console.log('Lista aggiornata: ', JSON.stringify(this.paramList));
    }
}