import { LightningElement } from 'lwc';
import bannerImg from '@salesforce/resourceUrl/AQPHeroImg';

export default class AQP_SC_Hero extends LightningElement {
    // Restituisce la stringa di stile per impostare l'immagine di sfondo.
    get bannerStyle() {
        return `background-image: url(${bannerImg});`;
    }
}