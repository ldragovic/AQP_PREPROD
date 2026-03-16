import { LightningElement } from 'lwc';

export default class AQP_SC_Link_Utili extends LightningElement {
    links = [
        { label: 'Sito Istituzionale AQP', url: 'https://www.aqp.it/' },
        { label: 'Autolettura', url: 'https://aqpfacile.aqp.it/autolettura' },
        { label: 'Bonus Sociale Idrico', url: 'https://aqpfacile.aqp.it/web/aqp/bonus-idrico' },
        { label: 'Alert Forti Consumi', url: 'https://www.aqp.it/clienti/tuo-contatore/alert-forti-consumi' },
        { label: 'Simulazione Consumi', url: 'https://aqpfacile.aqp.it/simulazione-fornitura-e-consumi' },
        { label: 'Download modulistica', url: 'https://www.aqp.it/clienti/modulistica' }
    ];
}