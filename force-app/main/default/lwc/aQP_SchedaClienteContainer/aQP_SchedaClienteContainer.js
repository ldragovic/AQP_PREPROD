import { LightningElement, api } from "lwc";
import AQP_SchedaClienteWrapper from "c/aQP_SchedaClienteWrapper";
import aQP_TL_getLetture from "c/aQP_TL_getLetture";
import getConfig from "@salesforce/apex/AQP_schedaClienteContainerController.getConfig";
import getContesto from "@salesforce/apex/AQP_schedaClienteContainerController.getContesto";
import { ShowToastEvent } from "lightning/platformShowToastEvent";


export default class AQP_SchedaClienteContainer extends LightningElement {
    @api recordId;
    @api contesto;
    contestoFound;
    fraseContestoNonTrovato;
    configs = [];
    isCommunity = false;
    connectedCallback() {
        console.log("recordId: " + this.recordId);
        this.recordId = this.recordId != null ? this.recordId : "5007a00000QiKvBAAV";
        getContesto({ recordId: this.recordId }).then((risposta) => {
            console.log("risposta: " + risposta);
            if (risposta != null) {
                this.contestoFound = true;
                this.contesto = risposta;
                getConfig({ contesto: this.contesto }).then((res) => {
                    if (res != null) {
                        for (var conf of res) {
                            if (conf.nomeScheda == "Letture Contatori" || conf.nomeScheda == "Allarmi") {
                                conf.isLettura = conf.nomeScheda == "Letture Contatori";
                                conf.isAllarme = conf.nomeScheda == "Allarmi";
                            } else {
                                conf.isCustom = true;
                            }
                        }
                        res = res.filter(
                            conf =>
                                !(conf.isCommunityUser &&
                                    (conf.nomeScheda === 'Ticket ACS' || conf.nomeScheda === 'Allarmi'))
                        );
                        this.configs = res;
                        console.log("res: " + JSON.stringify(res));
                        console.log("configs: " + JSON.stringify(this.configs));
                    } else {
                        console.log("ERRORE CREAZIONE SCHEDA");
                        this.showToast("Errore", "C'è stato un errore nella configurazione della scheda", "error");
                        console.log("DOPO SHOW TOAST");
                    }
                    //da rimuovere a sviluppi finiti

                    this.contesto = this.contesto != null ? this.contesto : "Fatture Da Rateizzare Fatturazione";
                });
            } else {
                this.contestoFound = false;
                this.fraseContestoNonTrovato = "Non è stata trovata alcuna scheda da mostrare in questo contesto";
            }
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
}