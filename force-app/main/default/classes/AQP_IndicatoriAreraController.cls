public with sharing class AQP_IndicatoriAreraController {
    @AuraEnabled
    public static List<AQP_AreraMilestoneItem__c> getIndicatoriAreraFromCase(String caseId) {
        try {
            List<AQP_AreraMilestoneItem__c> areraItemList = [
                SELECT
                    id,
                    Name,
                    Data_Scadenza__c,
                    Indicatore_Arera__r.Unita_di_tempo__c,
                    Indicatore_Arera__r.Name,
                    Active__c,
                    Indicatore_Arera__r.AQP_Business_Hours__c,
                    CreatedDate,
                    Case__r.AQP_Data_richiesta__c,
                    AQP_Tempo_rimanente__c,
                    AQP_Suspended__c,
                    AQP_Is_Completed__c,
                    AQP_Expired__c,
                    AQP_Data_Sospensione__c,
                    AQP_Data_Completamento__c
                FROM AQP_AreraMilestoneItem__c
                WHERE Case__c = :caseId
                ORDER BY CreatedDate ASC
            ];
            return areraItemList;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static void closeIndicatoreArera(List<AQP_AreraMilestoneItem__c> listaIndicatoriArera) {
        try {
            for (AQP_AreraMilestoneItem__c a : listaIndicatoriArera) {
                a.Active__c = false;
            }
            update listaIndicatoriArera;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    public class TimerCountdown {
        @AuraEnabled
        public Long epochTime;
        @AuraEnabled
        public String tempoRimanente;
        @AuraEnabled
        public String timeMessage;
        @AuraEnabled
        public Long deltaTot;
        @AuraEnabled
        public Decimal oreLavorate;
    }

    @AuraEnabled
    public static TimerCountdown calcolaTempoRimanente(AQP_AreraMilestoneItem__c amil) {
        TimerCountdown tCount = new TimerCountdown();
        if (amil.Indicatore_Arera__r.AQP_Business_Hours__c != null && amil.Data_Scadenza__c != null) {
            Long remainingTime = BusinessHours.diff(amil.Indicatore_Arera__r.AQP_Business_Hours__c, System.now(), amil.Data_Scadenza__c);
            if (remainingTime <= 0) {
                tCount.timeMessage = 'Scaduto';
                return tCount;
            } else {
                if (amil.Indicatore_Arera__r.Unita_di_tempo__c != null) {
                    AQP_Gestione_Milestone__mdt mileSetting = AQP_Gestione_Milestone__mdt.getInstance('Gestione_Indicatori');
                    Decimal conversioneDurata;
                    if (amil.Indicatore_Arera__r.Unita_di_tempo__c.equalsIgnoreCase('Giorni')) {
                        conversioneDurata = mileSetting.Durata_giornata_lavorativa__c;
                    } else if (amil.Indicatore_Arera__r.Unita_di_tempo__c.equalsIgnoreCase('Ore')) {
                        conversioneDurata = 1;
                    } else if (amil.Indicatore_Arera__r.Unita_di_tempo__c.equalsIgnoreCase('Giorni solari')) {
                        conversioneDurata = mileSetting.Durata_giorno_solare__c;
                    }
                    Integer days = Integer.valueOf(Math.floor(remainingTime / (1000 * 60 * 60 * (Long) conversioneDurata)));
                    Integer hours = Integer.valueOf(Math.floor((Math.mod(remainingTime, (1000 * 60 * 60 * (Long) conversioneDurata))) / (1000 * 60 * 60)));
                    Integer minutes = Integer.valueOf(Math.floor(Math.mod(remainingTime, (1000 * 60 * 60)) / (1000 * 60)));
                    Integer seconds = Integer.valueOf(Math.floor(Math.mod(remainingTime, (1000 * 60)) / 1000));

                    String giorniRimanenti = days != 1 ? ' Giorni ' : ' Giorno ';
                    String oreRimanenti = hours != 1 ? ' ore ' : ' ora ';
                    String minutiRimanenti = minutes != 1 ? ' minuti ' : ' minuto ';
                    String secondiRimanenti = seconds != 1 ? ' secondi ' : ' secondo ';
                    String tempoRimanente = days + giorniRimanenti + hours + oreRimanenti + minutes + minutiRimanenti + seconds + secondiRimanenti;
                    tCount.tempoRimanente = tempoRimanente;
                    tCount.epochTime = remainingTime;
                    tCount.deltaTot = BusinessHours.diff(amil.Indicatore_Arera__r.AQP_Business_Hours__c, amil.CreatedDate, amil.Data_Scadenza__c);
                    tCount.oreLavorate = conversioneDurata;
                    return tCount;
                } else
                    tCount.timeMessage = 'Unita di tempo non settata sull\'indicatore arera.Correggere per ottenere i dati corretti';
                return tCount;
            }
        }
        tCount.timeMessage = 'Business Hours non configurate sull\'indicatore arera.Correggere per ottenere i dati corretti';
        return tCount;
    }
}