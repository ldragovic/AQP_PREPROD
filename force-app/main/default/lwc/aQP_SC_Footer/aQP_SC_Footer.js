import { LightningElement } from 'lwc';
import imgSportelloAQP from '@salesforce/resourceUrl/imgSportelloAQP';

export default class AQP_SC_Footer extends LightningElement {
    bicIcon = imgSportelloAQP + '/BIC-2023.png';
    saIcon = imgSportelloAQP + '/sa_white_x2.png';
    ncIcon = imgSportelloAQP + '/nc_white_x2.png';
    attributionIcon = imgSportelloAQP + '/attribution_icon_white_x2.png';
    ccIcon = imgSportelloAQP + '/cc_icon_white_x2.png';
}