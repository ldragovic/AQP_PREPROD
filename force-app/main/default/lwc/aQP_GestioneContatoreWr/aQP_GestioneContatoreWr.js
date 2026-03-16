/**
 * Created by F.Irrissuto on 24/07/2023.
 */

import {LightningElement,api} from 'lwc';
import { OmniscriptBaseMixin } from "vlocity_cmt/omniscriptBaseMixin";

export default class AQpGestioneContatoreWr extends OmniscriptBaseMixin(
    LightningElement
) {
    @api recordId;
    nomeFlow = 'AQP_GestioneContatore';
    get inputVariables() {
        console.log('testWrCont',this.recordId)
            return [
                {
                    name: 'recordId',
                    type: 'String',
                    value: this.recordId
                }
            ];
    }
}