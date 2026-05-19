/**
 * Created by fabriziocitro on 28/07/25.
 */

import {LightningElement} from 'lwc';
import { loadStyle } from 'lightning/platformResourceLoader';
import SHARED_STYLES from '@salesforce/resourceUrl/AQP_PC_Style';

export default class AQP_PC_IlMioProfilo extends LightningElement {

    connectedCallback() {
        loadStyle(this, SHARED_STYLES);
    }
}