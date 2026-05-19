import { LightningElement } from "lwc";

export default class AQP_PC_SelectBP extends LightningElement {
  dynamicVoices = [];

  modalTitle = "Scelta BP";
  isBpSelected = false;
  isContractSelected = false;

  recordList = [];
  bpList = [
    {
      id: "3562120 - Marco Magnanenti",
      recordTitle: { label: "Codice BP", value: "3562120" },
      recordSubTitle: { label: "Nome", value: "Marco Magnanenti" },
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
    },
    {
      id: "1245201 - Lucia Severetti ",
      recordTitle: { label: "Codice BP", value: "1245201" },
      recordSubTitle: { label: "Nome", value: "Lucia Severetti" },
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
    },
    {
      id: "1245201 - Raffaele Maurelli",
      recordTitle: { label: "Codice BP", value: "1245201" },
      recordSubTitle: { label: "Nome", value: "Raffaele Maurelli" },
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
    },
    {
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
    }
  ];

  contractList = [
    {
      id: "Contratto 00012 - Marco Magnanenti - CA 000123210 ",
      recordTitle: { label: "Contratto", value: "0012" },
      recordSubTitle: { label: "Nome", value: "Marco Magnanenti" },
      recordFields: [
        { label: "CA", value: "000123210" },
        {
          label: "Data partenza",
          value: "22/05/2024"
        }
      ],
      showFooter: true,
      footer: { label: "Seleziona il Contratto", value: "BPID" }
    },
    {
      id: "Contratto 00015 - Marco Magnanenti - CA 0523222 ",
      recordTitle: { label: "Contratto", value: "00015" },
      recordSubTitle: { label: "Nome", value: "Marco Magnanenti" },
      recordFields: [
        { label: "CA", value: "0523222" },
        {
          label: "Data partenza",
          value: "15/01/2024"
        }
      ],
      showFooter: true,
      footer: { label: "Seleziona il Contratto", value: "BPID" }
    }
  ];

  /*Bp1 = {
    dataId: "bp1",
    nomeMenu: "Antonio Alberini",
    descrizioneMenu: "1002825094 - Persona Fisica - LBRNTN95T28AWWW",
    iconaMenu: "standard:account",
    isClickable: false
  };

  bp2 = {
    dataId: "bp1",
    nomeMenu: "CONDOMINIO C.DA LAPILLO SC.C",
    descrizioneMenu: "1001516550 - Condominio - 984738211",
    iconaMenu: "standard:account",
    isClickable: false
  };

  bp3 = {
    dataId: "bp1",
    nomeMenu: "FDMV IMMOBILIARE SRL",
    descrizioneMenu: "1002754303 - Impresa - 112231231",
    iconaMenu: "standard:account",
    isClickable: false
  };

  /*combinedMenu = [];
  connectedCallback() {
    //PUSHO I 4 MENU
    this.combinedMenu.push(this.Bp1);
    this.combinedMenu.push(this.bp2);
    this.combinedMenu.push(this.bp3);
    this.dynamicVoices = this.combinedMenu;
  }*/

  closeModal() {
    const event = new CustomEvent("closemodal", {});
    this.dispatchEvent(event);
  }

  handleFooterSelect(event) {
    console.log("Ricevuto Evento: ", event.detail);

    if (this.isBpSelected === false) {
      this.isBpSelected = true;
      this.recordList = this.contractList;
      this.modalTitle = "Scegli il contratto";
    } else {
      this.dispatchEvent(
        new CustomEvent("sceltobp", {
          detail: event.detail
        })
      );

      const newCloseModal = new CustomEvent("closemodal", {});
      this.dispatchEvent(newCloseModal);
    }
  }

  connectedCallback() {
    this.recordList = this.bpList;
  }
}