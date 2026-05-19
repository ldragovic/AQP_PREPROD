import { LightningElement, api } from "lwc";

export default class AQP_PC_Contract_Selector extends LightningElement {
    _contracts = [];
    @api noRecordFound = false;
    @api noRecordMessage = "Nessun record trovato";

    @api
    get contracts() {
        return this._contracts;
    }

    set contracts(value) {
        this._contracts = Array.isArray(value) ? value : [];
        const debugRows = this._contracts.map(
            (contract) =>
                `[AQP_PC_Contract_Selector] input | id=${contract?.Id} | contractNumber=${contract?.AQP_Numero_Contratto__c} | assetPremises=${
                    contract?.AQP_Asset__r?.vlocity_cmt__ServicePointId__r?.vlocity_cmt__PremisesId__r?.Name
                } | accountPremises=${contract?.Account?.vlocity_cmt__PremisesId__r?.Name}`
        );
        debugRows.forEach((row) => console.log(row));
    }

    get contractCards() {
        return (this.contracts || []).map((contract) => {
            const premises = contract?.AQP_Asset__r?.vlocity_cmt__ServicePointId__r?.vlocity_cmt__PremisesId__r?.Name;
            const fallbackPremisesName = contract?.Account?.vlocity_cmt__PremisesId__r?.Name;

            console.log(
                `[AQP_PC_Contract_Selector] mapped | id=${contract?.Id} | contractNumber=${contract?.AQP_Numero_Contratto__c} | assetPremises=${premises} | fallbackPremises=${fallbackPremisesName} | rendered=${premises || fallbackPremisesName}`
            );

            return {
                id: contract.Id,
                catTariffa: contract.AQP_Categoria_tariffa__c,
                code: contract.Account?.AQP_Conto_Contrattuale__c,
                numeroContratto: contract.AQP_Numero_Contratto__c,
                recordTitle: {
                    label: "Contratto",
                    value: contract?.AQP_Numero_Contratto__c
                },
                recordSubTitle: {
                    label: "Indirizzo",
                    value: premises || fallbackPremisesName
                },
                recordFields: [],
                showFooter: true,
                footer: {
                    label: "Seleziona Contratto",
                    value: contract?.Id
                }
            };
        });
    }

    handleFooterClicked(event) {
        this.dispatchEvent(
            new CustomEvent("contractselected", {
                detail: event.detail
            })
        );
    }
}