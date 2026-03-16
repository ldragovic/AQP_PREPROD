import { LightningElement, api } from "lwc";
import { updateRecord } from "lightning/uiRecordApi";
import { ShowToastEvent } from "lightning/platformShowToastEvent";
import checkEngineInfo from "@salesforce/apex/AQP_FlexCardController.getEngineInfo";
import getMatrixOutput from "@salesforce/apex/AQP_FlexCardController.getMatrixInfo";

import { publish, subscribe, unsubscribe, createMessageContext } from "lightning/messageService";
import customAlertsChannel from "@salesforce/messageChannel/AQP_RefreshChannel__c";



//import omniCustomCSS from "@salesforce/resourceUrl/ABPM_CustomOmniCSS";
import { loadStyle } from "lightning/platformResourceLoader";

export default class Abpm_flexCardUI extends LightningElement {
    @api recordId;
    processo;
    stepAttuale;
    stepTotali;
    message;
    fineProcesso = false;
    loadSpinner = false;
    visFlex = false;

    //Lettura Matrice
    azioneEngine;
    tipoAzione;
    engineOutputObject;

    //AZIONI
    isSceltaAzione = false;
    isRiattivaCase = false;
    isWizardAppuntamento = false;
    isGestioneContatore = false;
    isAssegnaGruppo = false;
    isApprovazioneLettera = false;
    isChiamaIntegrazione = false;
    steps = [];

    subscription = null;
    context = createMessageContext();

    subscribeToMC() {
        //console.log("****subscription",this.subscription);
        if (this.subscription != null) {
            return;
        }
        this.subscription = subscribe(this.context, customAlertsChannel, (message) => {
            this.handleMessageToRef(message);
        });
    }

    handleMessageToRef(message) {
        if (message.actionToDo === "refreshTab" && message.recordId === this.recordId) {
            this.connectedCallback();
        }
    }

    connectedCallback() {
        this.subscribeToMC();
        this.loadSpinner = true;
        this.isSceltaAzione = false;
        this.isGestioneContatore = false;
        this.isRiattivaCase = false;
        this.isAssegnaGruppo = false;
        this.isWizardAppuntamento = false;
        this.isApprovazioneLettera = false;
        this.isChiamaIntegrazione = false;
        this.steps = [];
        this.fineProcesso = false;
        this.visFlex = false;
        checkEngineInfo({ recordId: this.recordId })
            .then((response) => {
                console.log(response);
                try {
                    if ((response.isCurrentUserOwner__c === "True" && response.Status !== "Assegnato" && response.Status !== "In Attesa Migrato") || response.AQP_Azione_corrente__c == "RiattivaCase") {
                        this.visFlex = true;
                    }
                    console.log("****visFlex:" + this.visFlex);
                    this.stepAttuale = response.AQP_Step__c;
                    if (response.AQP_Fase__c === "0" && response.AQP_OrdineOperazione__c === "0") {
                        this.message = "Fine Processo";
                        this.fineProcesso = true;
                    }

                    for (let index = 0; index < this.stepTotali; index++) {
                        let currentStep = false;
                        let completedStep = false;
                        let incompleteStep = false;
                        let currentStepNumber = Number(index) + Number(1);
                        if (currentStepNumber === this.stepAttuale) {
                            currentStep = true;
                        } else if (currentStepNumber < this.stepAttuale) {
                            completedStep = true;
                        } else {
                            incompleteStep = true;
                        }

                        let singleStep = {
                            id: "path" + currentStepNumber,
                            title: "Step" + currentStepNumber,
                            current: currentStep,
                            completedStep: completedStep,
                            incompleteStep: incompleteStep
                        };

                        this.steps.push(singleStep);
                    }

                    this.loadSpinner = false;
                } catch (error) {
                    this.loadSpinner = false;
                    console.error(error.message);
                }
            })
            .catch((error) => {
                this.loadSpinner = false;
                console.log(error);
            });

        getMatrixOutput({ recordId: this.recordId }).then((result) => {
            try {
                let resultEngine = JSON.parse(JSON.stringify(result.OperationMatrixResponse));

                this.engineOutputObject = resultEngine[0];
                console.log("EngineObject: ", JSON.stringify(this.engineOutputObject));
                this.tipoAzione = this.engineOutputObject.TipoAzione;
                this.azioneEngine = this.engineOutputObject.LabelAzione;

                if (this.engineOutputObject.Azione === "SceltaAzione") {
                    this.isSceltaAzione = true;
                } else if (this.engineOutputObject.Azione === "RiattivaCase") {
                    this.isRiattivaCase = true;
                } else if (this.engineOutputObject.Azione === "Appuntamento") {
                    this.isWizardAppuntamento = true;
                } else if (this.engineOutputObject.Azione === "GestioneContatore") {
                    this.isGestioneContatore = true;
                } else if (this.engineOutputObject.Azione === "AssegnaCoda") {
                    this.isAssegnaGruppo = true;
                } else if (this.engineOutputObject.Azione === "chiamaIntegrazione") {
                    this.isChiamaIntegrazione = true;
                } else if (this.engineOutputObject.Azione === "ApprovazioneLettera") {
                    this.isApprovazioneLettera = true;
                }
                this.loadSpinner = false;
            } catch (error) {
                console.error(error.message);
                this.loadSpinner = false;
            }
        });
    }

    refreshPage() {
        this.showToast("AlmaBPM", "Operazione Refresh riuscita", "success", "pester");
        updateRecord({ fields: { Id: this.recordId } });
        this.connectedCallback();
    }

    hideOmni() {
        this.isSceltaAzione = false;
    }

    showToast(toastTitle, toastMessage, toastType, toastMode) {
        const event = new ShowToastEvent({
            title: toastTitle,
            message: toastMessage,
            variant: toastType,
            mode: toastMode
        });
        this.dispatchEvent(event);
    }
}