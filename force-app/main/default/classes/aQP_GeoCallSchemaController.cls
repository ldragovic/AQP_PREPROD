public with sharing class aQP_GeoCallSchemaController {
    /*INIZIO SCHEMA GETSLOT*/
    public class requestGetSlot {
        public string codiceSocieta { get; set; } //FISSO 'AQP'
        public string codiceCA { get; set; }
        public string codiceBP { get; set; }
        public string idTicket { get; set; }
        public string dataTicket { get; set; }
        public string ticketMultiploPadre { get; set; }
        public string tipoServizio { get; set; }
        public string tipoLavoro { get; set; }
        public string tipoAllaccio { get; set; }
        public string longitudine { get; set; }
        public string latitudine { get; set; }
        public string dataUtile { get; set; }
        public string fasciaOrariaUtile { get; set; }
        public string cognomeIntestatario { get; set; }
        public string nomeIntestatario { get; set; }
        public string ragSocialeIntestatario { get; set; }
    }

    public class requestGetCalendarioDate {
        public string CodiceSocieta { get; set; } //FISSO 'AQP'
        public string codiceCA { get; set; }
        public string CodiceBP { get; set; }
        public string IdTicket { get; set; }
        public string DataTicket { get; set; }
        public Integer IdAppuntamentoAgenda { get; set; }
        public string DataAppuntamento { get; set; }
        public string FasciaDaAppuntamento { get; set; }
        public string FasciaAAppuntamento { get; set; }
        public string ticketMultiploPadre { get; set; }
        public string TipoServizio { get; set; }
        public string TipoLavoro { get; set; }
        public string TipoAllaccio { get; set; }
        public string Latitudine { get; set; }
        public string Longitudine { get; set; }
        public string dataUtile { get; set; }
        public string fasciaOrariaUtile { get; set; }
        public string cognomeIntestatario { get; set; }
        public string nomeIntestatario { get; set; }
        public string ragSocialeIntestatario { get; set; }
    }

    public class resposeGetSlot {
        @AuraEnabled
        public Esito result { get; set; }
        @AuraEnabled
        public list<FasciaOraria> elencoFasce { get; set; }
        @AuraEnabled
        public FasciaOraria fasciaPrimaData { get; set; }
        @AuraEnabled
        public string CodiceErrore { get; set; }
        @AuraEnabled
        public string DescrizioneErrore { get; set; }
    }

    public class Esito {
        @AuraEnabled
        public string code { get; set; }
        @AuraEnabled
        public string message { get; set; }
        @AuraEnabled
        public string severita { get; set; }
    }
    public class FasciaOraria {
        @AuraEnabled
        public string idApp { get; set; }
        @AuraEnabled
        public string idFascia { get; set; }
        @AuraEnabled
        public string flagMultiplo { get; set; }
        @AuraEnabled
        public string dataAppuntamento { get; set; }
        @AuraEnabled
        public string fasciaDaApp { get; set; }
        @AuraEnabled
        public string fasciaAApp { get; set; }
    }
    /*FINE SCHEMA GETSLOT*/

    /*INIZIO SCHEMA CONFERMA APPUNTMENTO*/
    public class requestConfermaAppuntamento {
        public string IdTicketSOL { get; set; } //LDRAGO per OpCreate
        public string DataTicketSOL { get; set; } //LDRAGO per OpCreate
        public Boolean appuntamentoAutomatico { get; set; }
        public string CodiceSocieta { get; set; }
        public string idDocumentiConsegnati { get; set; }
        public string CodiceCA { get; set; }
        public string CodiceBP { get; set; }
        public string IdTicket { get; set; }
        public string IdTicketACS { get; set; }
        public string DataTicket { get; set; }
        public string DataTicketACS { get; set; }
        public Integer IdAppuntamentoAgenda { get; set; }
        //public string IdFasciaGeocall { get; set; }
        public Integer IdFasciaGeocall { get; set; } //LDRAGO
        public string DataAppuntamento { get; set; }
        public string FasciaDaAppuntamento { get; set; }
        public string FasciaAAppuntamento { get; set; }
        public string TipoServizio { get; set; }
        public string TipoLavoro { get; set; }
        public string TipoAllaccio { get; set; }
        public string ConSopralluogo { get; set; }
        public string ConPresenzaCliente { get; set; }
        public string DataOraRicezioneRichiesta { get; set; }
        public string LongitudineBooking { get; set; }
        public string LatitudineBooking { get; set; }
        public string ProvinciaDomicilioIntestatario { get; set; }
        public string ComuneDomicilioIntestatario { get; set; }
        public string FrazioneLocalitaDomicilioIntestatario { get; set; }
        public string IndirizzoDomicilioIntestatario { get; set; }
        public string NazioneDomicilioIntestatario { get; set; }
        public string TelDomicilioIntestatario { get; set; }
        public string Tel2DomicilioIntestatario { get; set; }
        public string CAPDomicilioIntestatario { get; set; }
        public string CivicoDomicilioIntestatario { get; set; }
        public string SottocivicoDomicilioIntestatario { get; set; }
        public string FaxDomicilioIntestatario { get; set; }
        public string EMail { get; set; }
        public string PEC { get; set; }
        public string ProvinciaRecapitoIntestatario { get; set; }
        public string ComuneRecapitoIntestatario { get; set; }
        public string FrazioneLocalitaRecapitoIntestatario { get; set; }
        public string IndirizzoRecapitoIntestatario { get; set; }
        public string NazioneRecapitoIntestatario { get; set; }
        public string CAPRecapitoIntestatario { get; set; }
        public string CivicoRecapitoIntestatario { get; set; }
        public string SottocivicoRecapitoIntestatario { get; set; }
        public string DenominazioneRecapitoBollettaCA { get; set; }
        public string PressoRecapitoIntestatario { get; set; }
        public string Via2RecapitoIntestatario { get; set; }
        public string CasellaPostaleRecapitoIntestatario { get; set; }
        public string IdUnivocoTrattoEdificio { get; set; }
        public string DescrizioneVIa4Edificio { get; set; }
        public string CivicoEdificio { get; set; }
        public string SottocivicoEdificio { get; set; }
        public string NoteIndirizzoEdificio { get; set; }
        public List<reqUbicazioneFogna> UbicazioneFogna { get; set; }
        public string IdtrattoUnviocoUbicazioneAcqua { get; set; }
        public string DescrizioneVia4UbicazioneAcqua { get; set; }
        public string CivicoUbicazioneAcqua { get; set; }
        public string SottocivicoUbicazioneAcqua { get; set; }
        public string CodiceUbicazioneApparecchiaturaAcqua { get; set; }
        public string LatitugineUbicazione { get; set; }
        public string LongitudineUbicazione { get; set; }
        public string CollocazioneContatore { get; set; }
        public string DaubicareUbicato { get; set; }
        public string CognomeIntestatario { get; set; }
        public string NomeIntestatario { get; set; }
        public string RagioneSocialeIntestatario { get; set; }
        public string SessoIntestatario { get; set; }
        //public string PrivatoOrganizzazioneIntestatario { get; set; }
        public Integer PrivatoOrganizzazioneIntestatario { get; set; } //LDRAGO
        //public string PersonaFisicaGiuridicaIntestatario { get; set; }
        public Integer PersonaFisicaGiuridicaIntestatario { get; set; } //LDRAGO
        public string LuogoNascitaInstestatario { get; set; }
        public string DatadinascitaPersonaFisicaIntestatario { get; set; }
        public string luogoRegistrazioneImpresaIntestatario { get; set; }
        public string NumeroRegistroImpresaIntestatario { get; set; }
        public string CodiceFiscaleInstestatario { get; set; }
        public string PIVAIntestatario { get; set; }
        public string ClassificazioneFiscaleCliente { get; set; }
        public string CognomeRichiedente { get; set; }
        public string NomeRichiedente { get; set; }
        public string telefonoRichiedente { get; set; }
        public string CFRichiedente { get; set; }
        public string TipoImpianto { get; set; }
        public string TicketMultiploPadre { get; set; }
        public string CodiceImpiantoPadre { get; set; }
        public string ContrattoDaSubentrareIinnovare { get; set; }
        public string ContatoreDaSubentrareInnovare { get; set; }
        public string ContatoreDaSostituire { get; set; }
        public string LivelloGestioneScaricoAbitato { get; set; }
        public string ManomissioneSedeStradale { get; set; }
        public string DettaglioRichiestaACS { get; set; }
        public string CodZCOC { get; set; }
        public string NModuliContrattuali { get; set; }
        public string Tiposcarico { get; set; }
        public string UsoDelServizio { get; set; }
        public string CodiceImpianto { get; set; }
        public string ComuneAmministrativo { get; set; }
        public string ComuneCatastale { get; set; }
        public string CodiceComuneCatastale { get; set; }
        public string SezioneUrbana { get; set; }
        public string Foglio { get; set; }
        public string Particella { get; set; }
        public string Sub { get; set; }
        public string NonAccatastato { get; set; }
        public string NonAccatastabile { get; set; }
        public string ClienteStagionale { get; set; }
        public string Divisione { get; set; }
        public string Magazzino { get; set; }
        public string TipoConcessioneEdilizia { get; set; }
        public string NumeroConcessioneEdilizia { get; set; }
        public string DataConcessioneEdilizia { get; set; }
        public string ComuneConcessioneEdilizia { get; set; }
        public string NumeroAutorizzazioneScarico { get; set; }
        public string DataAutorizzazioneScarico { get; set; }
        public string ComuneAutorizzazioneScarico { get; set; }
        public string SettoreIndustriale { get; set; }
        public Integer NComponentiNucleo { get; set; }
        public string idTicketNuovoAllaccio { get; set; } //LDRAGO 23/01/2024 Aggiunto per caso d'uso NuovoContratto
    }

    //[START MOD DB 09/01/2024]  @Author:d.basso@almaviva.it @Description:Gestione appuntamentoAutomatico
    /*INIZIO SCHEMA CONFERMA APPUNTMENTO*/
    /*public class requestConfermaAppuntamentoAutomatico {
        public string IdTicketSOL { get; set; }
        public string DataTicketSOL { get; set; }
        public Boolean appuntamentoAutomatico { get; set; }
        public string CodiceSocieta { get; set; }
        public string idDocumentiConsegnati { get; set; }
        public string CodiceCA { get; set; }
        public string CodiceBP { get; set; }
        public string IdTicket { get; set; }
        public string IdTicketACS { get; set; }
        public string DataTicket { get; set; }
        public string DataTicketACS { get; set; }
        public Integer IdAppuntamentoAgenda { get; set; }
        public Integer IdFasciaGeocall { get; set; }
        public string DataAppuntamento { get; set; }
        public string FasciaDaAppuntamento { get; set; }
        public string FasciaAAppuntamento { get; set; }
        public string TipoServizio { get; set; }
        public string TipoLavoro { get; set; }
        public string TipoAllaccio { get; set; }
        public string ConSopralluogo { get; set; }
        public string ConPresenzaCliente { get; set; }
        public string DataOraRicezioneRichiesta { get; set; }
        public string LongitudineBooking { get; set; }
        public string LatitudineBooking { get; set; }
        public string ProvinciaDomicilioIntestatario { get; set; }
        public string ComuneDomicilioIntestatario { get; set; }
        public string FrazioneLocalitaDomicilioIntestatario { get; set; }
        public string IndirizzoDomicilioIntestatario { get; set; }
        public string NazioneDomicilioIntestatario { get; set; }
        public string TelDomicilioIntestatario { get; set; }
        public string Tel2DomicilioIntestatario { get; set; }
        public string CAPDomicilioIntestatario { get; set; }
        public string CivicoDomicilioIntestatario { get; set; }
        public string SottocivicoDomicilioIntestatario { get; set; }
        public string FaxDomicilioIntestatario { get; set; }
        public string EMail { get; set; }
        public string PEC { get; set; }
        public string ProvinciaRecapitoIntestatario { get; set; }
        public string ComuneRecapitoIntestatario { get; set; }
        public string FrazioneLocalitaRecapitoIntestatario { get; set; }
        public string IndirizzoRecapitoIntestatario { get; set; }
        public string NazioneRecapitoIntestatario { get; set; }
        public string CAPRecapitoIntestatario { get; set; }
        public string CivicoRecapitoIntestatario { get; set; }
        public string SottocivicoRecapitoIntestatario { get; set; }
        public string DenominazioneRecapitoBollettaCA { get; set; }
        public string PressoRecapitoIntestatario { get; set; }
        public string Via2RecapitoIntestatario { get; set; }
        public string CasellaPostaleRecapitoIntestatario { get; set; }
        public string IdUnivocoTrattoEdificio { get; set; }
        public string DescrizioneVIa4Edificio { get; set; }
        public string CivicoEdificio { get; set; }
        public string SottocivicoEdificio { get; set; }
        public string NoteIndirizzoEdificio { get; set; }
        public List<reqUbicazioneFogna> UbicazioneFogna { get; set; }
        public string IdtrattoUnviocoUbicazioneAcqua { get; set; }
        public string DescrizioneVia4UbicazioneAcqua { get; set; }
        public string CivicoUbicazioneAcqua { get; set; }
        public string SottocivicoUbicazioneAcqua { get; set; }
        public string CodiceUbicazioneApparecchiaturaAcqua { get; set; }
        public string LatitugineUbicazione { get; set; }
        public string LongitudineUbicazione { get; set; }
        public string CollocazioneContatore { get; set; }
        public string DaubicareUbicato { get; set; }
        public string CognomeIntestatario { get; set; }
        public string NomeIntestatario { get; set; }
        public string RagioneSocialeIntestatario { get; set; }
        public string SessoIntestatario { get; set; }
        public string PrivatoOrganizzazioneIntestatario { get; set; }
        //public Integer PrivatoOrganizzazioneIntestatario { get; set; }
        public string PersonaFisicaGiuridicaIntestatario { get; set; }
        //public Integer PersonaFisicaGiuridicaIntestatario { get; set; }
        public string LuogoNascitaInstestatario { get; set; }
        public string DatadinascitaPersonaFisicaIntestatario { get; set; }
        public string luogoRegistrazioneImpresaIntestatario { get; set; }
        public string NumeroRegistroImpresaIntestatario { get; set; }
        public string CodiceFiscaleInstestatario { get; set; }
        public string PIVAIntestatario { get; set; }
        public string ClassificazioneFiscaleCliente { get; set; }
        public string CognomeRichiedente { get; set; }
        public string NomeRichiedente { get; set; }
        public string telefonoRichiedente { get; set; }
        public string CFRichiedente { get; set; }
        public string TipoImpianto { get; set; }
        public string TicketMultiploPadre { get; set; }
        public string CodiceImpiantoPadre { get; set; }
        public string ContrattoDaSubentrareIinnovare { get; set; }
        public string ContatoreDaSubentrareInnovare { get; set; }
        public string ContatoreDaSostituire { get; set; }
        public string LivelloGestioneScaricoAbitato { get; set; }
        public string ManomissioneSedeStradale { get; set; }
        public string DettaglioRichiestaACS { get; set; }
        public string CodZCOC { get; set; }
        public string NModuliContrattuali { get; set; }
        public string Tiposcarico { get; set; }
        public string UsoDelServizio { get; set; }
        public string CodiceImpianto { get; set; }
        public string ComuneAmministrativo { get; set; }
        public string ComuneCatastale { get; set; }
        public string CodiceComuneCatastale { get; set; }
        public string SezioneUrbana { get; set; }
        public string Foglio { get; set; }
        public string Particella { get; set; }
        public string Sub { get; set; }
        public string NonAccatastato { get; set; }
        public string NonAccatastabile { get; set; }
        public string ClienteStagionale { get; set; }
        public string Divisione { get; set; }
        public string Magazzino { get; set; }
        public string TipoConcessioneEdilizia { get; set; }
        public string NumeroConcessioneEdilizia { get; set; }
        public string DataConcessioneEdilizia { get; set; }
        public string ComuneConcessioneEdilizia { get; set; }
        public string NumeroAutorizzazioneScarico { get; set; }
        public string DataAutorizzazioneScarico { get; set; }
        public string ComuneAutorizzazioneScarico { get; set; }
        public string SettoreIndustriale { get; set; }
        public string NComponentiNucleo { get; set; }
        public string idTicketNuovoAllaccio { get; set; } //LDRAGO 23/01/2024 Aggiunto per caso d'uso NuovoContratto
    }*/
    //[END MOD DB 09/01/2024]  @Author:d.basso@almaviva.it @Description:Gestione appuntamentoAutomatico

    public class reqUbicazioneFogna {
        public string IdtrattoUnviocoUbicazioneFogna { get; set; }
        public string Descrizionevia4UbicazioneFogna { get; set; }
        public string CivicoUbicazioneFogna { get; set; }
        public string SottocivicoUbicazioneFogna { get; set; }
        public string CodiceUbicazioneApparecchiaturaFogna { get; set; }
        public string FognaConsortileUbicazione { get; set; }
        public string LatitudineUbicazioneFogna { get; set; }
        public string LongitudineUbicazioneFogna { get; set; }
        public string CollocazionePozzetto { get; set; }
        public string DaubicareUbicatoFogna { get; set; }
    }

    public class responseConfermaAppuntamentoAuto {
        @AuraEnabled
        public string idTicket { get; set; }
        @AuraEnabled
        public string idAppuntamento { get; set; }
        @AuraEnabled
        public Esito result { get; set; }
        @AuraEnabled
        public string ACK { get; set; }
    }

    /*public class responseConfermaAppuntamento {
        @AuraEnabled
        public string idTicket { get; set; }
        @AuraEnabled
        public string idAppuntamento { get; set; }
        @AuraEnabled
        public Esito result { get; set; }
    }*/

    public class responseConfermaAppuntamento {
        @AuraEnabled
        public string IdticketACS { get; set; }
        @AuraEnabled
        public string IdTicketSOL { get; set; }
        @AuraEnabled
        public string IdAppuntamento { get; set; }
        @AuraEnabled
        public string CodiceErrore { get; set; }
        @AuraEnabled
        public string DescrizioneErrore { get; set; }
        @AuraEnabled
        public string Severita { get; set; }
    }
    /*FINE SCHEMA CONFERMA APPUNTMENTO*/

    /*INIZIO SCHEMA ANNULLA APPUNTMENTO*/
    public class requestAnnullaAppuntamento {
        @AuraEnabled
        public string codiceSocieta { get; set; }
        @AuraEnabled
        public string codiceCA { get; set; }
        @AuraEnabled
        public string codiceBP { get; set; }
        @AuraEnabled
        public string idAppuntamento { get; set; }
        @AuraEnabled
        public string dataRicezioneDisdetta { get; set; }
        @AuraEnabled
        public string causale { get; set; }
    }

    public class responseAnnullaAppuntamento {
        @AuraEnabled
        public string esito { get; set; }
        @AuraEnabled
        public string descrizioneEsito { get; set; }
        @AuraEnabled
        public string descrizione { get; set; }
    }
    /*FINE SCHEMA ANNULLA APPUNTMENTO*/

    public class respMotoreAppAutomatico {
        @AuraEnabled
        public String ESITO { get; set; }
        @AuraEnabled
        public aQP_GeoCallSchemaController.responseConfermaAppuntamento respConfermaAppuntamento { get; set; }
        @AuraEnabled
        public aQP_GeoCallSchemaController.responsePrimaData respPrimaData { get; set; }
        @AuraEnabled
        public String MSG { get; set; }
    }
    public class requestGetPrimaData {
        public string CodiceSocieta { get; set; } //FISSO 'AQP'
        public string CodiceCA { get; set; }
        public string CodiceBP { get; set; }
        public string IdTicket { get; set; }
        public string DataTicket { get; set; }
        public string TicketMultiploPadre { get; set; }
        public string TipoServizio { get; set; }
        public string TipoLavoro { get; set; }
        public string TipoAllaccio { get; set; }
        public string Longitudine { get; set; }
        public string Latitudine { get; set; }
        public string DataUtile { get; set; }
        public string FasciaOrariaUtile { get; set; }
        public string CognomeIntestatario { get; set; }
        public string NomeIntestatario { get; set; }
        public string RagioneSocialeIntestatario { get; set; }
    }

    public class responsePrimaData {
        @AuraEnabled
        public String IdticketACS { get; set; }
        @AuraEnabled
        public String IdTicketSOL { get; set; }
        @AuraEnabled
        public String IdAppuntamentoAgenda { get; set; }
        @AuraEnabled
        public String FasciaDaAppuntamento { get; set; }
        @AuraEnabled
        public String FasciaAAppuntamento { get; set; }
        @AuraEnabled
        public String DataAppuntamento { get; set; }
        @AuraEnabled
        public String CodiceErrore { get; set; }
        @AuraEnabled
        public String DescrizioneErrore { get; set; }
        @AuraEnabled
        public String Severita { get; set; }
        @AuraEnabled
        public String IntegrationStatus { get; set; }
        @AuraEnabled
        public String IntegrationMessage { get; set; }
    }
}