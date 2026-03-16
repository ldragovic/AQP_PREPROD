/**************
 *
 *
 *    *Authors: Raffaele Mauriello
 *    *Description: Classe Apex per raccogliere i metodo di calcolo indicatori arera con business hours
 *    *Data: 03/07/2023
 *    *TestClass
 *
 *
 *************/

public with sharing class AQP_AreraMilestoneBusinessUtility {
    @AuraEnabled
    public static String calcolaTempoRimanente(AQP_AreraMilestoneItem__c amil, Id busHourId, Datetime dataScadenza, String unitaTempo) {
        if (busHourId != null && dataScadenza != null) {
            Long remainingTime = BusinessHours.diff(busHourId, System.now(), dataScadenza);
            if (remainingTime <= 0) {
                return 'Scaduto';
            } else {
                if (unitaTempo != null) {
                    AQP_Gestione_Milestone__mdt mileSetting = AQP_Gestione_Milestone__mdt.getInstance('Gestione_Indicatori');
                    Decimal conversioneDurata;
                    if (unitaTempo.equalsIgnoreCase('Giorni')) {
                        conversioneDurata = mileSetting.Durata_giornata_lavorativa__c;
                    } else if (unitaTempo.equalsIgnoreCase('Ore')) {
                        conversioneDurata = 1;
                    } else if (unitaTempo.equalsIgnoreCase('Giorni solari')) {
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

                    return tempoRimanente;
                } else
                    return 'Unita di tempo non settata sull\'indicatore arera.Correggere per ottenere i dati corretti';
            }
        }
        return 'Business Hours non configurate sull\'indicatore arera.Correggere per ottenere i dati corretti';
    }

    public static DateTime calcolaDataScadenza(AQP_AreraMilestoneItem__c amil, Id busHourId, Decimal dayToAdd, String unitaTempo) {
        AQP_Gestione_Milestone__mdt mileSetting = AQP_Gestione_Milestone__mdt.getInstance('Gestione_Indicatori');
        Decimal conversioneDurata;
        if (unitaTempo.equalsIgnoreCase('Giorni')) {
            conversioneDurata = mileSetting.Durata_giornata_lavorativa__c;
        } else if (unitaTempo.equalsIgnoreCase('Ore')) {
            conversioneDurata = 1;
        } else if (unitaTempo.equalsIgnoreCase('Giorni solari')) {
            conversioneDurata = mileSetting.Durata_giorno_solare__c;
        }
        Long dayInMilliseconds = ((Long) dayToAdd) * (Long) conversioneDurata * 60 * 60 * 1000;
        DateTime endDateTime = BusinessHours.add(busHourId, amil.Data_Partenza__c, dayInMilliseconds);
        return endDateTime;
    }

    public static DateTime calcolaTempoSospensione(AQP_AreraMilestoneItem__c amil, Id busHourId) {
        Long newEndDateMilliseconds = BusinessHours.diff(busHourId, amil.AQP_Data_Sospensione__c, System.now());
        Datetime newEndDateTime = BusinessHours.add(busHourId, amil.Data_Scadenza__c, newEndDateMilliseconds);
        return newEndDateTime;
    }
}