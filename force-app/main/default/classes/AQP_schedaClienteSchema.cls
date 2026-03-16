public class AQP_schedaClienteSchema {
    public class Colonna {
        public String Nome;
        public String devName;
        public String dataType;
        public Decimal order;
    }

    /*public class Dato{
        //COLONNE FATTURE
        public String O_ANNO_FATTURA;
        public String O_BOLLORIGIN_A_FRONTE_DI_STORNO;
        public String O_CAP_RECAPITO;
        public String O_CIVICO_RECAPITO;
        public String O_DATACREAZIONEBOLLETTA;
        public String O_DATADISTORNO;
        public String O_DATAEMISSIONE;
        public String O_DATAFINECONTRATTO;
        public String O_DATAINIZIOCONTRATTO;
        public String O_DATASCADENZA;
        public String O_DATA_CALCOLO_BOLLETTA;
        public String O_DESC_FORNITURAIMPIANTO;
        public String O_DOC_RIFERIMENTO_STORNO;
        public String O_FATTURA_DI_ACCONTO;
        public String O_FATTURA_DI_SALDO;
        public String O_FATTURA_SALDO_FINALE;
        public String O_FORNITURAIMPIANTO;
        public String O_IMPIANTO;
        public String O_IMPORTO_BOLLETTA;
        public String O_IMPORTO_MORA;
        public String O_IMPORTO_TOTALE_A_PAGARE;
        public String O_INDIRIZZO_RECAPITO;
        public String O_INFO_BOLLETTA;
        public String O_INTESTATARIO_RECAPITO;
        public String O_LOCALITA_RECAPITO;
        public String O_NUMERODOCUMENTODISTAMPA_DI_SAP;
        public String O_NUMEROMODULODIPAGAMENTO;
        public String O_NUMERO_RACCOMANDATA;
        public String O_PROVINCIA_RECAPITO;
        public String O_RAGIONE_SOCIALE;
        public String O_SALDO_FINALE;
        public String O_SOTTOCIVICO_RECAPITO;
        public String O_STORNATO;
        public String O_TIPO_BOLLETTA;
        public String O_TRIMESTRE_FATTURAZIONE;
        public String O_PORTION_SU_CUI_HO_FATTURATO;
        public String O_MRU_SU_CUI_HO_FATTURATO;
        public String O_RECAPITO_FISCALE;
    }

    public class genericResponseWrapper{
        public String nomeScheda;
        public List<Colonna> Colonne;
        public List<Dato> Dati;
    }*/

    public class fattureResponse {
        public String OPBEL;
        public String GJAHR;
        public String PARTNER;
        public String VKONT;
        public String EXBEL;
        public String PORTION;
        public Date ERDAT; //mod
        public String FAEDN;
        public String BILLING_PERIOD;
        public Double ZZIBOLL; //mod
        public Double ZZIMORO; //mod
        public Double TOTAL_AMNT; //mod
        public Date STO_BUDAT; //mod
        public String STOKZ;
        public String INTOPBEL;
        public String STO_OPBEL;
        public String ZZNRZAS;
        public String ZZRACC;
        public String VERTRAG;
        public String REC_INDIRIZZO;
        public String REC_INTESTATARIO;
        public String REC_LOCALITA;
        public String REC_SOTTOCIVICO;
        public String REC_PROVINCIA;
        public String ANLAGE;
        public Date EINZDAT; //mod
        public Date AUSZDAT; //mod
        public String ANLART;
        public String DESC_ANLART;
        public String ABLEINH;
        public String FIS_INDIRIZZO;
        public String RAGIONE_SOCIALE;
        public String FATTURA_DI_ACCONTO;
        public String FATTURA_DI_SALDO;
        public String FATTURA_SALDO_FINALE;
        public String SALDO_FINALE;
        public String TIPO_BOLLETTA;
        public String INFO_TIPO_BOLLETTA;
        public String TRIMESTRE_FATTURAZIONE;
    }

    public class fattureRequest {
        public String I_PARTNER;
        public String I_CONTRACTACCOUNT;
        public String I_CONTRACT;
        public String I_EXBEL;
    }

    public class lettureContatoriRequest {
        public String NUMERO_CONTRATTO;
        public Date DATA_FINE_VALIDITA;
        public String OPERATORE;
    }

    public class lettureContatoriResponse {
        public String ditta_cnt;
        public String tipo_cnt;
        public String matricola_cnt;
        public Date erdat;
        public String ablestyp;
        public Date adat;
        public String v_zwstand;
        public String text40_tipo;
        public String aktiv;
        public String stanzvor;
        public String info_fermo_contatore;
        public Date vertrag;
        public String anlage;
    }

    public class rimborsiRequest {
        public String OPERATORE;
        public String Codice_Cliente_CHR;
    }

    public class rimborsiRepsonse {
        public String vtref;
        public String xblnr;
        public String intest;
        public Decimal betrh;
        public String E;
        public String gpart;
        public String doc1r;
    }

    public class numeratoriRequest {
        public String NUMERO_CONTRATTO;
        public Date DATA_FINE_VALIDITA_APP;
        public String OPERATORE;
    }

    public class numeratoriResponse {
        public String BAUFORM;
        public String MATNR;
        public String SERNR;
        public String HERST;
        public String BAUTXT;
        public Date EINBDAT;
        public Date BIS_NUM;
    }

    public class domiciliazionePagamentiRequest {
        public String OPERATORE;
        public String CODICE_CLIENTE;
    }

    public class domiciliazionePagamentiResponse {
        public String AQP;
        public String gpart;
        public String vertrag;
        public String ragione_sociale;
        public String partitaiva;
        public String codicefiscale;
        public String banka;
        public String brnch;
        public Date einzdat;
        public Date auszdat;
        public String zzcodrid;
        public String zahlkond_text;
        public String C;
        public String bkont;
        public String bankl;
        public String bankn;
    }

    public class estrattoContoRequest {
        public String I_GPART;
        public String I_VKONT;
        public String I_VERTRAG;
        public String I_XBLNR;
        public Date I_FAEDN;
        public String I_PARTITE;
        public String I_TIPOPART;
        public String I_SOLL;
        public String I_RATE;
        public Decimal I_ZSOGLIAMIN;
        public Decimal I_ZSOGLIAMAX;
    }

    public class estrattoContoResponse {
        public String E_ESITO;
        public String E_MSG;
        public estrattoContoHeader E_EC_HEADER;
        public estrattoContoItem T_EC_ITEMS;
    }

    public class estrattoContoHeader {
        public Decimal BETRH;
        public Date DATUM;
    }

    public class estrattoContoItem {
        public String GPART;
        public String VKONT;
        public String VERTRAG;
        public String OPBEL;
        public String XBLNR;
        public Decimal BETRH;
        public Decimal ZBETRH;
        public Date BUDAT;
        public Date FAEDN;
        public String FL_RATA;
        public String BLART;
        public String FL_SOLL;
    }

    public class preventivoRequest {
        public String I_TICKET_ACS;
        public String PREVENTIVO;
        public String STATO_PREVENTIVO;
        public String BP;
        public String CA;
    }

    public class PreventivoResponse {
        public String ESITO;
        public List<PreventivoAddress> T_PREVENTIVO_ADDRESS;
    }

    public class PreventivoAddress {
        public String VBELN;
        public String TICKET_ACS;
        public String ZCOC;
        public String GPART;
        public String VKONT;
        public String ZZ_CONTRATTO;
        public Decimal MOD_CONTRATTUALI;
        public Date ERDAT;
        public String AUART;
        public String TXT_AUART;
        public Decimal NETWR;
        public Decimal WAERK;
        public String VKORG;
        public String TXT_VKORG;
        public String VTWEG;
        public String TXT_VTWEG;
        public String SPART;
        public String TXT_SPART;
        public Date BSTDK;
        public Integer POSNR;
        public String OBJNR;
        public String STAT;
        public String STAT_INV;
        public String TXT04;
        public String TXT30;
        public String ANLAGE;
        public String VSTELLE;
        public String HAUS;
        public String ADDRNUMBER;
        public Date DATE_FROM;
        public String NATION;
        public String NAME_CO;
        public String CITY1;
        public String CITY2;
        public String CITY_CODE;
        public String CITYP_CODE;
        public String POST_CODE1;
        public String STREET;
        public String HOUSE_NUM1;
        public String HOUSE_NUM2;
        public String STR_SUPPL1;
        public String STR_SUPPL2;
        public String COUNTRY;
        public String REGION;
    }
}