import { LightningElement } from "lwc";
import scriptIrri from "@salesforce/apex/AQP_ReadCsvMotoreController.goBackOperation";
import scriptMigrato from "@salesforce/apex/AQP_ReadCsvMotoreController.createMigrationCase";
import scriptForward from "@salesforce/apex/AQP_ReadCsvMotoreController.goForwardOperation";
import getPicklistValue from "@salesforce/apex/AQP_ReadCsvMotoreController.getProcessiPicklist";
import creaTech from "@salesforce/apex/AQP_ReadCsvMotoreController.createTechChain";
import getActiveMatrix from "@salesforce/apex/AQP_ReadCsvMotoreController.getActiveMatrix";
import getMatrixRows from "@salesforce/apex/AQP_ReadCsvMotoreController.getProcessoMatrixRows";
import invokeValidations from "@salesforce/apex/AQP_ReadCsvMotoreController.invokeValidation";
import { NavigationMixin } from "lightning/navigation";

import { ShowToastEvent } from "lightning/platformShowToastEvent";

export default class AQP_ReadCsvMotore extends NavigationMixin(LightningElement) {
    //columns = [];

    columns = [
        { label: "Processo", fieldName: "Processo" },
        { label: "CanaleIngresso", fieldName: "CanaleIngresso" },
        { label: "Fase", fieldName: "Fase" },
        { label: "OrdineOperazione", fieldName: "OrdineOperazione" },
        { label: "LabelAzione", fieldName: "LabelAzione" },
        { label: "Azione", fieldName: "Azione" },
        { label: "Parametri", fieldName: "Parametri" },
        { label: "TipoAzione", fieldName: "TipoAzione" },
        { label: "FaseSuccessiva", fieldName: "FaseSuccessiva" },
        { label: "OperazioneSuccessiva", fieldName: "OperazioneSuccessiva" },
        { label: "Step", fieldName: "Step" }
    ];
    data = [];
    csvMatrix;
    fullTable;
    processList = [];
    messaggioStatoMatrice;
    statoMatrice;
    showSpinner = false;
    isShowModal = false;
    isShowCreateCaseModal = false;
    singleRowTable = [];
    rowToEdit;

    connectedCallback() {
        this.showSpinner = true;
        var picklistArray = [];
        getPicklistValue({})
            .then((response) => {
                //console.log("Valori Processi: " + response);
                response.forEach((element) => {
                    var singleValue = { label: element, value: element };
                    picklistArray.push(singleValue);
                });
                //console.log("ProcessList: ", JSON.stringify(picklistArray));
                this.processList = picklistArray;
                this.showSpinner = false;
            })
            .catch((error) => {
                console.log("Sto nel catch: ", error.message);
                this.showSpinner = false;
            });

        getActiveMatrix({})
            .then((response) => {
                //console.log("Valori Processi: " + response);
                this.statoMatrice = response;
                if (response === true) {
                    this.messaggioStatoMatrice = "Il motore è attivo e funzionante";
                } else {
                    this.messaggioStatoMatrice = "Attenzione il motore è fermo ai box";
                }
                this.showSpinner = false;
            })
            .catch((error) => {
                console.log("Sto nel catch: ", error.message);
                this.showSpinner = false;
            });
    }
    /* processList = [
        { label: "NuovoAllaccioMigrato", value: "NuovoAllaccioMigrato" },
        { label: "Verifica Contatore Sostituito", value: "Verifica Contatore Sostituito" },
        { label: "NuovoAllaccio", value: "NuovoAllaccio" }
    ];*/
    selectedRowArray = [];
    processo;

    handleCSVUpload(event) {
        const files = event.detail.files;
        //console.log("#### files = "+JSON.stringify(files));
        if (files.length > 0) {
            const file = files[0];

            // start reading the uploaded csv file
            this.read(file);
        }
    }

    async read(file) {
        try {
            const result = await this.load(file);
            //console.log("#### result = "+JSON.stringify(result));
            // execute the logic for parsing the uploaded csv file
            this.parseCSV(result);
        } catch (e) {
            this.error = e;
        }
    }

    async load(file) {
        return new Promise((resolve, reject) => {
            const reader = new FileReader();

            reader.onload = () => {
                //console.log("#### reader.result = "+JSON.stringify(reader.result));
                resolve(reader.result);
            };
            reader.onerror = () => {
                //console.log("#### reader.error = "+JSON.stringify(reader.error));
                reject(reader.error);
            };
            //console.log("#### file = "+JSON.stringify(file));
            reader.readAsText(file);
        });
    }

    parseCSV(csv) {
        // parse the csv file and treat each line as one item of an array

        this.csvMatrix = csv;
        const lines = csv.split(/\r\n|\n/);
        //console.log("#### lines = "+JSON.stringify(lines));
        // parse the first line containing the csv column headers
        const headers = lines[0].split(",");
        // console.log("#### headers = " + JSON.stringify(headers));
        // iterate through csv headers and transform them to column format supported by the datatable
        this.columns = headers.map((header) => {
            return { label: header, fieldName: header };
        });
        //console.log("#### this.columns = "+JSON.stringify(this.columns));
        const data = [];

        // iterate through csv file rows and transform them to format supported by the datatable
        lines.forEach((line, i) => {
            //console.log("Linea Corrente: ", line);
            if (i === 0) return;

            const obj = {};
            const currentline = line.split(",");

            for (let j = 0; j < headers.length; j++) {
                //console.log("Operazione: ", (obj[headers[j]] = currentline[j]));
                obj[headers[j]] = currentline[j];
            }

            data.push(obj);
        });
        //console.log("#### data = "+JSON.stringify(data));
        // assign the converted csv data for the lightning datatable
        //console.log("dataTable: ", JSON.stringify(data));
        this.fullTable = data;
        this.showSuccessToast("Matrice caricata con successo");
        // this.data = data;
    }

    handleChangeProcesso(event) {
        this.showSpinner = true;
        this.processo = event.detail.value;
        //[START MOD RM 25/01/2024]  @Author:r.mauriello@almaviva.it @Description: Filtro le righe per processo
        var subTable = [];
        this.fullTable.forEach((singleRow) => {
            //console.log("Singola Riga: ", JSON.stringify(singleRow));
            //console.log("Processo: ", singleRow.Processo);
            /*if (singleRow.Processo !== "NuovoAllaccioMigrato") {
                var index = data.indexOf(singleRow);
                console.log("Idnex :", data.indexOf(singleRow));
                data.splice(index, 1);
            }*/

            if (singleRow.Processo === this.processo) {
                subTable.push(singleRow);
            }
        });

        this.data = subTable;
        this.showSpinner = false;
    }

    handleProcessoVersionTwo(event) {
        console.log("Nuovo handler");
        this.showSpinner = true;
        this.processo = event.detail.value;
        //[START MOD RM 25/01/2024]  @Author:r.mauriello@almaviva.it @Description: Filtro le righe per processo
        var subTable = [];
        getMatrixRows({ processoName: this.processo })
            .then((response) => {
                let tableData = [];
                response.map((row) => {
                    let singleRow = {
                        //*Input Data
                        Id: row.rowId,
                        Processo: row.inputData.Processo,
                        CanaleIngresso: row.inputData.CanaleIngresso,
                        Fase: row.inputData.Fase,
                        OrdineOperazione: row.inputData.OrdineOperazione,
                        //*OUTPUT DATA
                        Azione: row.outputData.Azione,
                        FaseSuccessiva: row.outputData.FaseSuccessiva,
                        LabelAzione: row.outputData.LabelAzione,
                        OperazioneSuccessiva: row.outputData.OperazioneSuccessiva,
                        Parametri: row.outputData.Parametri,
                        Step: row.outputData.Step,
                        TipoAzione: row.outputData.TipoAzione
                        //IndicatoreArera: row.outputData.IndicatoreArera
                    };
                    tableData.push(singleRow);
                });

                tableData.sort((a, b) => {
                    // Ordina per fase
                    if (a.Fase !== b.Fase) {
                        return parseInt(a.Fase) - parseInt(b.Fase);
                    }
                    // Se le fasi sono uguali, ordina per operazione
                    return parseInt(a.OrdineOperazione) - parseInt(b.OrdineOperazione);
                });

                this.data = tableData;
                this.showSpinner = false;
            })
            .catch((error) => {
                console.log("Sto nel catch: ", error.message);
                this.showSpinner = false;
            });

        //  this.showSpinner = false;
    }

    handleRowSelection(event) {
        //console.log("Riga scelta");
        this.selectedRowArray = event.detail.selectedRows;

        //console.log("Riga Selezionata: ", JSON.stringify(this.selectedRowArray));
    }

    goBackMotore() {
        //console.log("Riga Selezionata: ", JSON.stringify(this.selectedRowArray[0]));
        //console.log("Stai per eseguire operazione indietro");
        this.showSpinner = true;
        var caseNumber = this.template.querySelector(`[data-id="caseNumberInput"]`).value;

        //console.log("caseNumber: ", caseNumber);
        scriptIrri({ engineRow: JSON.stringify(this.selectedRowArray[0]), caseNumberInput: caseNumber })
            .then((response) => {
                console.log("Metodo risponde: ", response);
                this.showSpinner = false;
                if (response) {
                    this.showSuccessToast("Operazione eseguita con successo");
                } else {
                    this.showErrorToast("Non è stata trovata la riga selezionata per il ticket ", caseNumber);
                }
            })
            .catch((error) => {
                console.log("Sto nel catch: ", error.message);
                this.showSpinner = false;
            });
    }

    goForwardMotore() {
        this.showSpinner = true;
        var caseNumber = this.template.querySelector(`[data-id="caseNumberInput"]`).value;

        //console.log("caseNumber: ", caseNumber);
        scriptForward({ engineRow: JSON.stringify(this.selectedRowArray[0]), caseNumberInput: caseNumber })
            .then((response) => {
                console.log("Metodo risponde: ", response);
                this.showSuccessToast("Operazione eseguita con successo");
                this.showSpinner = false;
            })
            .catch((error) => {
                console.log("Sto nel catch: ", error.message);
                this.showSpinner = false;
            });
    }

    creaCatenaTecnica() {
        this.showSpinner = true;
        var caseNumber = this.template.querySelector(`[data-id="caseNumberInput"]`).value;

        //console.log("caseNumber: ", caseNumber);
        creaTech({ caseNumberInput: caseNumber })
            .then((response) => {
                console.log("Metodo risponde: ", response);
                this.showSuccessToast("Ulteriori Dettagli e Ubicazione Impianto creati con successo");
                this.showSpinner = false;
            })
            .catch((error) => {
                console.log("Sto nel catch: ", error.message);
                this.showSpinner = false;
            });
    }

    editMatrixRow() {
        let singleRow = {
            //*Input Data
            Id: this.selectedRowArray[0].rowId,
            Processo: this.selectedRowArray[0].Processo,
            CanaleIngresso: this.selectedRowArray[0].CanaleIngresso,
            Fase: this.selectedRowArray[0].Fase,
            OrdineOperazione: this.selectedRowArray[0].OrdineOperazione,
            //*OUTPUT DATA
            Azione: this.selectedRowArray[0].Azione,
            FaseSuccessiva: this.selectedRowArray[0].FaseSuccessiva,
            LabelAzione: this.selectedRowArray[0].LabelAzione,
            OperazioneSuccessiva: this.selectedRowArray[0].OperazioneSuccessiva,
            Parametri: this.selectedRowArray[0].Parametri,
            Step: this.selectedRowArray[0].Step,
            TipoAzione: this.selectedRowArray[0].TipoAzione
            //IndicatoreArera: row.outputData.IndicatoreArera
        };
        this.rowToEdit = singleRow;
        this.isShowModal = true;
    }

    saveEdit() {
        console.log("Modified Processo: ", this.template.querySelector(`[data-id="processoInput"]`).value);
    }

    hideModalBox() {
        this.isShowModal = false;
    }

    hideCreateModalBox() {
        this.isShowCreateCaseModal = false;
    }

    showCreateModalBox() {
        this.isShowCreateCaseModal = true;
    }

    creaCaseMigrato() {
        this.showSpinner = true;
        try {
            let migrato = this.template.querySelector('[data-id="migratoInput"]').checked;
            let accountInput = this.template.querySelector('[data-id="accountInput"]').checked;
            let ulterioriDettagliInput = this.template.querySelector('[data-id="ulterioriDettagliInput"]').checked;
            this.hideCreateModalBox();

            scriptMigrato({ engineRow: JSON.stringify(this.selectedRowArray[0]), creaMigrato: migrato, associaAccount: accountInput, creaUlterioriDettagli: ulterioriDettagliInput })
                .then((response) => {
                    console.log("Metodo risponde: ", response);

                    if (response === "KO") {
                        this.showErrorToast("Non è stato possibile creare il ticket");
                    } else {
                        this.showSuccessToast("Operazione eseguita con successo");

                        this[NavigationMixin.Navigate]({
                            type: "standard__recordPage",
                            attributes: {
                                recordId: response,
                                objectApiName: "Case", // Nome API dell'oggetto del caso
                                actionName: "view" // Azione da eseguire (in questo caso, visualizzazione)
                            }
                        });
                    }

                    this.showSpinner = false;
                })
                .catch((error) => {
                    console.log("Sto nel catch: ", error.message);
                    this.showSpinner = false;
                });
        } catch (error) {
            this.showSpinner = false;
            this.showErrorToast("Non è stato possibile creare il ticket");
        }
    }

    checkValidation() {
        this.showSpinner = true;
        try {
            var caseNumber = this.template.querySelector(`[data-id="caseNumberInput"]`).value;
            //console.log("caseNumber: ", caseNumber);
            invokeValidations({ caseNumberInput: caseNumber })
                .then((response) => {
                    console.log("Metodo risponde: ", response);
                    this.showSpinner = false;
                    if (response) {
                        this.showSuccessToast("Validazioni verificate con successo");
                    } else {
                        this.showErrorToast("Non è stato possibile eseguire le validazioni");
                    }
                })
                .catch((error) => {
                    console.log("Sto nel catch: ", error.message);
                    this.showErrorToast(error.message);
                    this.showSpinner = false;
                });
        } catch (error) {
            this.showSpinner = false;
            this.showErrorToast("Non è stato possibile eseguire le validazioni");
        }
    }

    showSuccessToast(message) {
        const evt = new ShowToastEvent({
            title: "Operazione terminato",
            message: message,
            variant: "success",
            mode: "dismissable"
        });
        this.dispatchEvent(evt);
    }
    showErrorToast(message) {
        const evtErr = new ShowToastEvent({
            title: "Operazione errata",
            message: message,
            variant: "error",
            mode: "dismissable"
        });
        this.dispatchEvent(evtErr);
    }
}