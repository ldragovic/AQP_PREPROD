import { LightningElement, api } from "lwc";

export default class AQP_PC_BP_Selector extends LightningElement {
    _bps = [];
    autoSelectedBpId;
    @api noRecordFound = false;
    @api noRecordMessage = "Nessun record trovato";

    @api
    get bps() {
        return this._bps;
    }

    set bps(value) {
        this._bps = Array.isArray(value) ? value : [];
        this.tryAutoSelectSingleBp();
    }

    handleFooterClicked(event) {
        const selectedId = event?.detail?.id;
        this.dispatchBpSelected(event?.detail, selectedId);
    }

    tryAutoSelectSingleBp() {
        if (this._bps.length !== 1) {
            this.autoSelectedBpId = null;
            return;
        }

        const [singleBp] = this._bps;
        if (!singleBp?.id || this.autoSelectedBpId === singleBp.id) {
            return;
        }

        this.autoSelectedBpId = singleBp.id;

        Promise.resolve().then(() => {
            this.dispatchBpSelected(
                {
                    id: singleBp.id,
                    selectedType: "BP",
                    code: singleBp?.code ? singleBp.code : null
                },
                singleBp.id
            );
        });
    }

    dispatchBpSelected(detail, selectedId) {
        if (!detail || !selectedId || !this.isConnected) {
            return;
        }

        this.dispatchEvent(
            new CustomEvent("bpselected", {
                detail
            })
        );
    }
}