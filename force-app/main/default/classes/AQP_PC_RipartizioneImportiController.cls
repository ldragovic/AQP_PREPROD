public with sharing class AQP_PC_RipartizioneImportiController {
    public class inputRipartizione {
        @AuraEnabled
        public String startingDate { get; set; }
        @AuraEnabled
        public String endDate { get; set; }
        @AuraEnabled
        public String regione { get; set; }
        @AuraEnabled
        public String tipologiaUso { get; set; }
        @AuraEnabled
        public String servizioFognatura { get; set; }
        @AuraEnabled
        public String numeroModuloContrattuale { get; set; }
    }
    public class moduloContrattuale {
        @AuraEnabled
        public String Id { get; set; }
        @AuraEnabled
        public String nomeCognome { get; set; }
        @AuraEnabled
        public String numeroComponentiNucleo { get; set; }
        @AuraEnabled
        public String consumoMetriCubi { get; set; }
        @AuraEnabled
        public String tipoLettura { get; set; }
    }

    public class ripartizioneImportoModulo {
        @AuraEnabled
        public String idModulo { get; set; }
        @AuraEnabled
        public Decimal imponibileTariffaAgevolata { get; set; }
        @AuraEnabled
        public Decimal imponibileTariffaBase { get; set; }
        @AuraEnabled
        public Decimal imponibilePrimaEccedenza { get; set; }
        @AuraEnabled
        public Decimal imponibileSecondaEccedenza { get; set; }
        @AuraEnabled
        public Decimal imponibileTerzaEccedenza { get; set; }
        @AuraEnabled
        public Decimal totaleImponibileAcqua { get; set; }

        @AuraEnabled
        public Decimal imponibileFogna { get; set; }
        @AuraEnabled
        public Decimal imponibileDepurazione { get; set; }
        @AuraEnabled
        public Decimal imponibileUI { get; set; }
        @AuraEnabled
        public Decimal imponibileQuoteFisse { get; set; }

        @AuraEnabled
        public Decimal imponibileTotaleModulo { get; set; }
        @AuraEnabled
        public Decimal importoTotaleConIvaModulo { get; set; }
    }

    public class ripartizioneTotale {
        @AuraEnabled
        public Decimal imponibileTotale { get; set; }
        @AuraEnabled
        public Decimal importoTotaleConIva { get; set; }
        @AuraEnabled
        public List<ripartizioneImportoModulo> ripartizioneModuliList { get; set; }
    }

    @AuraEnabled
    public static ripartizioneTotale calcolaRipartizioneImporti(String inputDati, String payloadModuliContrattuali) {
        List<moduloContrattuale> moduloContrattualiList = (AQP_PC_RipartizioneImportiController.moduloContrattuale[]) JSON.deserialize(payloadModuliContrattuali, List<AQP_PC_RipartizioneImportiController.moduloContrattuale>.class);

        inputRipartizione input = (AQP_PC_RipartizioneImportiController.inputRipartizione) JSON.deserialize(inputDati, AQP_PC_RipartizioneImportiController.inputRipartizione.class);
        System.debug('MODULO LISTA: ' + JSON.serializePretty(moduloContrattualiList));
        System.debug('INPUT: ' + JSON.serializePretty(input));

        List<ripartizioneImportoModulo> ripartizioneList = new List<ripartizioneImportoModulo>();
        for (moduloContrattuale mc : moduloContrattualiList) {
            System.debug('MODULO: ' + mc);
            ripartizioneImportoModulo r = new ripartizioneImportoModulo();
            r.idModulo = mc.Id;
            r.imponibileTariffaAgevolata = Math.roundToLong(Math.random() * 10000);
            r.imponibileTariffaBase = Math.roundToLong(Math.random() * 10000);
            r.imponibilePrimaEccedenza = Math.roundToLong(Math.random() * 10000);
            r.imponibileSecondaEccedenza = Math.roundToLong(Math.random() * 10000);
            r.imponibileTerzaEccedenza = Math.roundToLong(Math.random() * 10000);
            r.totaleImponibileAcqua = Math.roundToLong(Math.random() * 10000);
            r.imponibileFogna = Math.roundToLong(Math.random() * 10000);
            r.imponibileDepurazione = Math.roundToLong(Math.random() * 10000);
            r.imponibileUI = Math.roundToLong(Math.random() * 10000);
            r.imponibileQuoteFisse = Math.roundToLong(Math.random() * 10000);
            r.imponibileTotaleModulo = Math.roundToLong(Math.random() * 10000);
            r.importoTotaleConIvaModulo = Math.roundToLong(Math.random() * 10000);
            ripartizioneList.add(r);
        }

        ripartizioneTotale rt = new ripartizioneTotale();
        rt.imponibileTotale = Math.roundToLong(Math.random() * 10000);
        rt.importoTotaleConIva = Math.roundToLong(Math.random() * 10000);
        rt.ripartizioneModuliList = ripartizioneList;
        return rt;
    }
}