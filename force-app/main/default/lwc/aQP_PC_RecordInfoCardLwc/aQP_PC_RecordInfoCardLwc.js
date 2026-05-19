import { LightningElement, api } from "lwc";
import LABEL_VIEWALL from "@salesforce/label/c.AQP_PC_SelectableCard_ViewAll";

export default class AQP_PC_RecordInfoCardLwc extends LightningElement {
    labels = {
        viewAll: LABEL_VIEWALL
    };
    @api noRecordFound = false;
    @api noRecordMessage = "Nessun record trovato";

    _recordinfo = [];
    @api
    get recordinfo() {
        return this._recordinfo;
    }
    set recordinfo(value) {
        this._recordinfo = Array.isArray(value)
            ? value.map((record, recordIndex) => ({
                  ...record,
                  recordFields: Array.isArray(record?.recordFields)
                      ? record.recordFields.map((field, fieldIndex) => ({
                            ...field,
                            __key: field?.__key || `${record?.id || recordIndex}-field-${fieldIndex}`
                        }))
                      : []
              }))
            : [];
        this.initializeVisibleRecords();
    }

    //RM FIX GESTIONE PAGINAZIONE DEI RECORD INFO
    showMoreResults = true;
    recordListDiffList = [];
    recordinfoListFiltered = [];
    filteredSize = 4; //MOSTRO 4 Record IN PIU ALLA VOLTA E SIZE INIZIALE
    connectedCallback() {
        this.initializeVisibleRecords();
    }

    initializeVisibleRecords() {
        try {
            if (this.recordinfo) {
                console.log("RecordInfo Lenght: ", this.recordinfo.length);
                if (this.recordinfo.length <= this.filteredSize) {
                    this.showMoreResults = false;
                    this.recordinfoListFiltered = this.recordinfo;
                } else {
                    this.showMoreResults = true;
                    let tempFilteredList = [];

                    for (let i = 0; i < this.filteredSize; i++) {
                        tempFilteredList.push(this.recordinfo[i]);
                    }

                    this.recordinfoListFiltered = tempFilteredList;
                }
            }
        } catch (error) {
            console.log("ERRORE RECORDINFOCARD: ", JSON.stringify(error));
            this.noRecordFound = true;
        }
    }

    handleMoreResult() {
        try {
            const startIndex = this.recordinfoListFiltered.length;
            const maxIndexExclusive = this.recordinfo.length;
            const endIndexExclusive = Math.min(startIndex + this.filteredSize, maxIndexExclusive);

            let tempFilteredList = [];

            for (let i = startIndex; i < endIndexExclusive; i++) {
                tempFilteredList.push(this.recordinfo[i]);
            }
            this.recordinfoListFiltered = [...this.recordinfoListFiltered, ...tempFilteredList];

            this.showMoreResults = endIndexExclusive < this.recordinfo.length;
        } catch (error) {
            console.log("ERRORE RECORDINFOCARD: ", JSON.stringify(error));
            this.noRecordFound = true;
        }
    }

    /*ESEMPIO RECORD INFO  {
            id: "12540120 - Antonio Alberetti",
            recordTitle: { label: "Codice BP", value: "12540120" },
            recordSubTitle: { label: "Nome", value: "Antonio Alberetti" },
            recordFields: [
                { label: "In qualità di", value: "Amministratore" },
                {
                    label: "Indirizzo di Residenza/Sede Legale",
                    value: "Via Milano 10, Bari"
                },
                { label: "Ragione Sociale", value: "Azienda S.r.l." },
                { label: "Codice Fiscale", value: "RSSMRA80A01H501U" },
                { label: "Partita IVA", value: "01234567890" }
            ],
            showFooter: true,
            footer: { label: "Seleziona BP", value: "BPID" }
        }*/

    inferSelectionType(record) {
        const explicitType = record?.selectionType || record?.selectedType || record?.footer?.selectionType || record?.footer?.selectedType || record?.footer?.type;
        if (explicitType === "BP" || explicitType === "Contract") {
            return explicitType;
        }

        if (
            record?.numeroContratto ||
            record?.catTariffa ||
            record?.AccountId ||
            record?.contractObj ||
            record?.codiceCA
        ) {
            return "Contract";
        }

        const footerLabel = String(record?.footer?.label || "").toLowerCase();
        const titleLabel = String(record?.recordTitle?.label || "").toLowerCase();

        if (
            footerLabel.includes("contratto") ||
            footerLabel.includes("contract") ||
            titleLabel.includes("contratto") ||
            titleLabel.includes("contract")
        ) {
            return "Contract";
        }

        if (
            footerLabel.includes("bp") ||
            footerLabel.includes("codice cliente") ||
            footerLabel.includes("business partner") ||
            titleLabel.includes("bp") ||
            titleLabel.includes("cliente") ||
            titleLabel.includes("business partner")
        ) {
            return "BP";
        }

        return "BP";
    }

    handleLinkClick(event) {
        var record = this.recordinfo.filter((record) => record.id === event.currentTarget.dataset.id)[0];
        const selectedType = this.inferSelectionType(record);

        console.log("Clicked", event.currentTarget.dataset.id);
        console.log("Clicked full data", JSON.stringify(event.currentTarget.dataset));
        var obj = {};
        obj.id = event.currentTarget.dataset.id;
        obj.selectedType = selectedType;
        obj.code = record?.code ? record.code : null;

        if (selectedType === "Contract") {
            obj.catTariffa = record?.catTariffa;
            obj.AccountId = record?.AccountId;
            obj.caId = record?.code ? record.code : null;
            obj.numeroContratto = record?.numeroContratto ? record.numeroContratto : null;
        }

        this.dispatchEvent(
            new CustomEvent("footerclicked", {
                detail: obj
            })
        );
    }

    searchKey;
    searchRecord(event) {
        this.searchKey = event.target.value;
        if (this.searchKey.length > 3) {
            const q = (this.searchKey ?? "").trim().toLowerCase();
            const baseList = Array.isArray(this.recordinfo) ? this.recordinfo : [];

            const filtered = !q
                ? baseList
                : baseList.filter((r) => {
                      const values = [];

                      const pushVal = (v) => {
                          if (v === null || v === undefined) return;
                          values.push(String(v).toLowerCase());
                      };

                      pushVal(r?.id);
                      pushVal(r?.recordTitle?.value);
                      pushVal(r?.recordSubTitle?.value);

                      if (Array.isArray(r?.recordFields)) {
                          for (const f of r.recordFields) {
                              pushVal(f?.value);
                          }
                      }

                      pushVal(r?.footer?.value);

                      for (const v of values) {
                          if (v.includes(q)) return true;
                      }
                      return false;
                  });

            // reset paginazione sui risultati filtrati
            const size = Math.min(this.filteredSize, filtered.length);
            this.recordinfoListFiltered = filtered.slice(0, size);
            this.recordListDiffList = filtered.slice(size);

            const hasMore = filtered.length > size;
            this.showMoreResults = hasMore;
        } else if (this.searchKey.length === 0) {
            this.initializeVisibleRecords();
        }
    }
}