/**
 * Created by do.migliaccio on 30/11/2023.
 */
import { LightningElement, api, track, wire } from 'lwc';
import getPicklistValueACRelQualitaDi from '@salesforce/apex/AQP_WizardAnagraficaController.getPicklistValueACRelQualitaDi';
import {FlowNavigationNextEvent, FlowAttributeChangeEvent, FlowNavigationBackEvent} from "lightning/flowSupport";
import updateContact from '@salesforce/apex/AQP_WizardAnagraficaController.updateContactWrapper';
import {ShowToastEvent} from "lightning/platformShowToastEvent";
import LightningConfirm from 'lightning/confirm';


export default class Aqp_wizardModifyContact extends LightningElement {

    //Variabili input - Start
    @api contactWrapperJsonFromFlow
    //Varibalili input - End

    //Variabili per prepopolare i campi del form - Start
    @track nome
    @track cognome
    @track codiceFiscale
    @track luogoDiNascita;
    @track dataDiNascita;
    @track inQualitaDi; //DefValue
    @track optionsQualitaDi=[]  //Options
    @track note;
    @track cellulare;
    @track checkboxCellulare;
    @track email;
    @track checkboxEmail;
    //Variabili per prepopolare i campi del form - End

    //Variabili di output - Start
    @api updatedContactWrapperJson;
    //Variabili di output - Start

    //Variabili from Parent To child - Start
    @api contactId
    @api isModificaAnagrafica       //modifica anagrafica referente
    //Variabili from Parent To child - End

    //Variabili di sistema - start
    @track childFieldsAreCorrect            //da child to parent
    @track defaultChildValues               //da child to parent
    @api availableActions = [];             //per navigazione Flow
    @track disableProcediButton = false     //Per bloccare il tutto nel caso di dml update fail
    //Variabili di sistema - end

    connectedCallback() {
        //console.log('record da aggiornare: '+this.contactWrapperJsonFromFlow);
        //Parse del Wrapper in input
        //this.contactWrapper = JSON.parse(this.contactWrapperJsonFromFlow);
        var parsedContactJson =JSON.parse(this.contactWrapperJsonFromFlow);

        this.nome = parsedContactJson.FirstName;
        this.cognome = parsedContactJson.LastName;
        this.codiceFiscale = parsedContactJson.CodiceFiscale;
        this.luogoDiNascita = parsedContactJson.LuogoDiNascita;
        this.dataDiNascita = parsedContactJson.DataDiNascita;
        //Parse del Wrapper in input

        //Popoliamo le variabili per il child
        this.contactId = parsedContactJson.ContactId;
        this.isModificaAnagrafica = true;

        //Poi ci sono Email e Cellulare che vanno con il componente OTP
        getPicklistValueACRelQualitaDi()
            .then(res =>{
                if(res){
                    for(let i =0 ; i<res.length;i++){
                        this.optionsQualitaDi = [...this.optionsQualitaDi ,{value: res[i] , label: res[i]}];
                    }
                }
            }).catch(err=>{
                console.log('## connectedCallback - Aqp_wizardModifyContact - Error => ',err);
                console.log('## connectedCallback - Aqp_wizardModifyContact - Error => ',JSON.stringify(err));
        });
        this.inQualitaDi = parsedContactJson.QualitaDi;
    }

    handleChangeInputValue(event){
        //Aggiorniamo il wrapper
        //const formElementId = event.target.id.toString();
        const formElementName = event.target.name.toString();
        console.log('ElementName: ',formElementName);
        if(formElementName === 'qualitaDiElem') {
            this.inQualitaDi = event.detail.value;
        }
    }

    //Prendo i valori dal child - OTP - START
    handleGetNumber(event){
        //console.log('number from child: ', event.detail);
        this.cellulare = event.detail;
    }
    handleGetNumberCBX(event){
        //console.log('nCBX from child: ', event.detail);
        this.checkboxCellulare = event.detail;
    }

    handleGetEmail(event){
        //console.log('email from child: ', event.detail);
        this.email = event.detail;
    }

    handleGetEmailCBX(event){
        //console.log('eCBX from child: ', event.detail);
        this.checkboxEmail = event.detail;
    }

    handleCheckChildFields(event){
        //console.log('childFieldsAreCorrect from child: ', event.detail);
        this.childFieldsAreCorrect = event.detail;
    }

    handleGetDefaultValues(event){
        this.defaultChildValues = event.detail;
    }
    //Prendo i valori dal child - OTP - END



    validateBeforeNext(){
        //Check generale dal componente figlio
        this.template.querySelector("c-a-q-p_-contact-o-t-p").checkValitidyFieldsChildComponent();
        console.log('input ok  otp: ', this.childFieldsAreCorrect);

        this.checkUndefinedChildValue();

        //check generale componente padre
        const isInputsPicklistCorrect = [...this.template.querySelectorAll('lightning-combobox')]
            .reduce((validSoFar, inputField) => {
                inputField.reportValidity();
                return validSoFar && inputField.checkValidity();
            }, true);

        //check se mi sono arrivate le variabili dal child (che mi arrivano solo dopo validate)
        if(isInputsPicklistCorrect == true && this.childFieldsAreCorrect){
            console.log('Abbiamo tutto ');
            //this.componiJsonOutput();
            if(!this.email){
                this.handleConfirmClick();
            }else{
                this.componiJsonOutput();
            }
        }else{
            console.log('NO ');
        }
        //console.log('procedure to go Next - validateBeforeNext - 1 - End');
    }

    checkUndefinedChildValue(){
        //Se al momento del procedi non ho apportato modifiche ai valori del child, i valori @track (nel parent) restano undefined.
        //Dato che io all'apex mando tutti i campi a partire dal parent incorrerei in un fieldintegrity error
        this.template.querySelector("c-a-q-p_-contact-o-t-p").passDefaultValues();          //questo metodo ti popola la variabole this.defaultChildValues
        console.log('defaultChildValues: ',this.defaultChildValues);
        var defVal = JSON.parse(this.defaultChildValues);
        if(this.cellulare == undefined){
            this.cellulare = defVal.mobileDB;
        }
        if(this.checkboxCellulare == undefined){
            this.checkboxCellulare = defVal.mobileCheckboxDB;
        }
        if(this.email == undefined){
           this.email = defVal.emailDB;
        }
        if(this.checkboxEmail == undefined){
            this.checkboxEmail = defVal.emailCheckboxDB;
        }

    }


    componiJsonOutput(){
        var updateValues = JSON.parse(this.contactWrapperJsonFromFlow);
        updateValues.MobilePhone = this.cellulare;
        updateValues.Email = this.email;
        updateValues.IsEmailVerified = this.checkboxEmail;
        updateValues.IsMobilePhoneVerified = this.checkboxCellulare;
        updateValues.QualitaDi = this.inQualitaDi;
        updateValues.ContactId = this.contactId;
        this.updatedContactWrapperJson = JSON.stringify(updateValues);
        console.log('JsonOutput: ', this.updatedContactWrapperJson);

        this.callUpdateContact();
    }

    handlePrevious(event){
        if (this.availableActions.find((action) => action === 'BACK')) {
            // navigate to the next screen
            const navigateBackEvent = new FlowNavigationBackEvent();
            this.dispatchEvent(navigateBackEvent);
        }
    }

    handleNext(){
        if (this.availableActions.find((action) => action === 'NEXT')) {
            // navigate to the next screen
            const navigateNextEvent = new FlowNavigationNextEvent();
            this.dispatchEvent(navigateNextEvent);
        }
    }


    callUpdateContact(){
        updateContact({jsonWrapper: this.updatedContactWrapperJson})
            .then(res =>{
                console.log('callUpdateContactRes: ',res);
                if(res !=='True'){
                    //Qualcosa è andato storto
                    /* START MOD 18/03/2024 Author:a.musto@almaviva.it BG-001047*/
                    //this.showToast('Errore', 'Errore in durante l\'aggiornamento del contatto.','error');
                    let errMsg = '';
                    if(res==='DUPLICATE_VALUE_ERROR'){
                        errMsg = 'Questo referente ha già una relazione con il BP selezionato, si prega di selezionare il referente nella pagina precedente alla ricerca.';
                    }else{
                        errMsg = 'Errore in durante l\'aggiornamento del contatto.';
                    }
                    this.showToast('Errore', errMsg,'error');
                    /* END MOD 18/03/2024 Author:a.musto@almaviva.it BG-001047*/
                    this.disableProcediButton = true;
                }else{
                    const faceIdContact = new FlowAttributeChangeEvent('contactId', this.contactId);
                    this.dispatchEvent(faceIdContact);
                    this.handleNext();
                }
            }).catch(err => {
            console.error("Error callUpdateContact => ", err?.message);
            //this.showToast('Errore', 'Errore in creazione Account BP o CA.', 'error');
            //this.disableProcediButton = true;
        });
    }


    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({
                title: title,
                message: message,
                variant: variant,
                sticky: "sticky"
            })
        );
    }

    async handleConfirmClick(event) {
        console.log('handleConfirmClick');
        const result = await LightningConfirm.open({
            message: 'Il campo email è vuoto, cliccare \'Ok\' per proseguire.',
            variant: 'headerless',
            label: 'Attenzione',
            // setting theme would have no effect
        });
        //Confirm has been closed
        //result is true if OK was clicked
        //and false if cancel was clicked
        console.log('result: ', result);
        if(result){
            this.componiJsonOutput();
        }
    }

}