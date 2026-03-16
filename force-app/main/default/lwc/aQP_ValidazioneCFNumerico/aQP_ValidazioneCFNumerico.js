/**
 * Created by A.Musto on 19/12/2023.
 */

import {api, LightningElement, wire} from 'lwc';
import { getRecord,getFieldValue } from 'lightning/uiRecordApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

const FIELDS = [
    'AQP_Variazioni_Clienti__c.AQP_Codice_Fiscale_Numerico__c'
];

export default class AQPValidazione extends LightningElement {
    @api recordId;

    check = false;
    //5009V0000097G4TQAU

    @wire(getRecord, { recordId: '$recordId', fields: FIELDS})
    variazioni(result,error){
        if(result){
            console.log('Result');
            console.log(result);
            console.log(result?.data?.fields?.AQP_Codice_Fiscale_Numerico__c?.value);
            let codiceFiscale = result?.data?.fields?.AQP_Codice_Fiscale_Numerico__c?.value;
            console.log('Codice Fiscale Num'+codiceFiscale);
            if(codiceFiscale!= null){
                console.log('Codice Fiscale Num'+codiceFiscale);
                this.check = this.controllaCFNumIVA(codiceFiscale.toString());
            }
        }
        else{
            if (error) {
                console.log('An error has occurred:');
                console.log(error);

            }
        }
    }

    controllaCFNumIVA(pi)
    {
        const match = /^\d{11}$/;
        return match.test(pi);
        /*if( pi == '' )  return false;
        if( pi.length != 11 )
            console.log('Lunghezza 11 cifre');
            return false;
        let validi = "0123456789";
        for( let i = 0; i < 11; i++ ){
            if( validi.indexOf( pi.charAt(i) ) == -1 )
                return false;
        }
        let s = 0;
        for( let i = 0; i <= 9; i += 2 )
            s += pi.charCodeAt(i) - '0'.charCodeAt(0);
        for( let i = 1; i <= 9; i += 2 ){
            let c = 2*( pi.charCodeAt(i) - '0'.charCodeAt(0) );
            if( c > 9 )  c = c - 9;
            s += c;
        }
        if( ( 10 - s%10 )%10 != pi.charCodeAt(10) - '0'.charCodeAt(0) )
            return false;
        return true;*/
    }

}