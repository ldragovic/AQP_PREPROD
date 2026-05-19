import { LightningElement, track } from 'lwc';
import { withBasePath } from "c/aQP_urlUtils";
import getContactRequiredInfo from '@salesforce/apex/AQP_RegistrationWizardController.getContactRequiredInfo';
import isUserLoggedIn from '@salesforce/apex/AQP_RegistrationWizardController.isUserLoggedIn';


export default class AQP_PC_RedirectVerificaDati extends LightningElement {
  //@track isLoadingInfo = false;

  connectedCallback() {
    //this.isLoadingInfo = true;
    isUserLoggedIn()
        .then(loggedIn => {
            if (loggedIn) {
                this.loadContactDataToVerify();
            }
        })
        .catch(error => {
            //this.isLoadingInfo = false;
            console.error('Errore verifica login utente:', error);
        });
  }

  loadContactDataToVerify() {
    getContactRequiredInfo()
      .then(contact => {
        if (contact) {
          const missingFields = !contact.AQP_Iscr_Registro_Imprese__c 
            || !contact.AQP_Numero_REA__c 
            || !contact.AQP_Data_Visura__c
            || !contact.AQP_Forma_Giuridica__c
            || !contact.AQP_Camera_Commercio__c;

          const accountRecordType = contact.Account?.RecordType?.DeveloperName;
          const redirectByRecordType = accountRecordType === 'AQP_Impresa_WEB' || accountRecordType === 'AQP_Impresa';

          if (redirectByRecordType && missingFields) {
            //this.isLoadingInfo = false;
            window.location.href = withBasePath("/verifica-dati-impresa");
            return;
          }
        }
        //this.isLoadingInfo = false;
      })
      .catch(error => {
        console.error('Errore caricamento dati contatto:', error);
        //this.isLoadingInfo = false;
      });
  }
}