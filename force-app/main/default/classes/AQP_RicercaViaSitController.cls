public with sharing class AQP_RicercaViaSitController {
    public class ubicazioneImpianto {
    }
    /** [START MOD FI 17/10/2023-14:04]  @Author:f.irrissuto@almaviva.it @Description: Nuova gestione indirizzo SIT **/
    public class indirizzoSAPTableWr {
        public String Id;
        public String citta;
        public String via;
        public String tratto;
        public String codiceTratto;
    }
    /**
     [END MOD FI]  @Author:f.irrissuto@almaviva.it @Descrition: Nuova gestione indirizzo SIT
     **/

    @AuraEnabled
    public static AQP_Ubicazione_Impianto__c getUbicazioneDettagliInfo(String recordId) {
        try {
            List<AQP_Ubicazione_Impianto__c> ubImpiantoList = [
                SELECT id, AQP_Stradario__c, AQP_Reparto__r.AQP_Comune__c, AQP_Reparto__r.AQP_CAP__c, AQP_Ulteriori_Dettagli__c, AQP_Tipo_Impianto__c, Impianto__c, AQP_Latitudine__c, AQP_Longitutine__c, AQP_Impianto_multiplo__c, AQP_Provincia__c, AQP_Localita__c, AQP_CAP__c, AQP_Via__c, Civico__c, Sotto_Civico__c, AQP_Via4__c, AQP_Premise__c
                FROM AQP_Ubicazione_Impianto__c
                WHERE Id = :recordId
            ];

            if (!ubImpiantoList.isEmpty()) {
                return ubImpiantoList[0];
            } else {
                return null;
            }
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_RicercaViaSitController', 'getUbicazioneDettagliInfo', recordId, e.getMessage(), String.valueOf(e.getLineNumber()), AQP_Constants.AQP_LOG_EXCEPTION_RT);
            throw new AuraHandledException(e.getMessage());
        }
    }

    /* @AuraEnabled
    public static String getGPSIndirizzi(String citta, String indirizzo, String provincia) {
        try {
            return JSON.serialize(AQP_SITRestIntegrationWS.GetGPSCoordinate(citta, indirizzo, provincia));
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_RicercaViaSitController', 'getGPSIndirizzi', '', e.getMessage(), String.valueOf(e.getLineNumber()), AQP_Constants.AQP_LOG_EXCEPTION_RT);
            throw new AuraHandledException(e.getMessage());
        }
    }*/
    /**
     * [START MOD FI 17/10/2023-14:05]  @Author:f.irrissuto@almaviva.it @Descrition: Nuova gestione indirizzo SIT
     *
     * @param indirizzo
     * @param comune
     * @param civico
     *
     * @return
     **/
    @AuraEnabled
    public static String getIndirizziSap(String indirizzo, String comune, String civico) {
        try {
            List<indirizzoSAPTableWr> indirizzoSAPTableList = new List<indirizzoSAPTableWr>();
            //[START MOD RM 19/02/2024]  @Author:r.mauriello@almaviva.it @Description:   //*Tolto il like per il comune ed aggiungere il % sugli spazi in indirizzo
            indirizzo = indirizzo.replace(' ', '%');
            List<AQP_Stradario__c> stradarioList = [SELECT Id, AQP_CITYP_PART__c, AQP_CITY_CODE__c, AQP_POST_CODE__c, AQP_REGIOGROUP__c, AQP_STREET__c, AQP_HOUSENUM_L__c, AQP_HOUSENUM_H__c, AQP_ID_Codice_Tratto_Via__c FROM AQP_Stradario__c WHERE AQP_STREET__c LIKE :'%' + indirizzo + '%' AND AQP_CITYP_PART__c = :comune.toUpperCase()];
            if (!stradarioList.isEmpty()) {
                for (AQP_Stradario__c str : stradarioList) {
                    if (civico.isNumeric() && Integer.valueOf(civico) >= Integer.valueOf(str.AQP_HOUSENUM_L__c) && Integer.valueOf(civico) <= Integer.valueOf(str.AQP_HOUSENUM_H__c)) {
                        //TODO da verificare il mapping
                        indirizzoSAPTableWr indirizzoWr = new indirizzoSAPTableWr();
                        indirizzoWr.Id = str.Id;
                        indirizzoWr.citta = str.AQP_CITYP_PART__c;
                        indirizzoWr.via = str.AQP_STREET__c;
                        indirizzoWr.tratto = ' da ' + str.AQP_HOUSENUM_L__c + ' a ' + str.AQP_HOUSENUM_H__c;
                        indirizzoWr.codiceTratto = str.AQP_ID_Codice_Tratto_Via__c;
                        indirizzoSAPTableList.add(indirizzoWr);
                    }
                }
            }
            if (!indirizzoSAPTableList.isEmpty()) {
                return JSON.serialize(indirizzoSAPTableList);
            } else {
                return 'KO';
            }
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_RicercaViaSitController', 'getIndirizziSap', '', e.getMessage(), String.valueOf(e.getLineNumber()), AQP_Constants.AQP_LOG_EXCEPTION_RT);
            throw new AuraHandledException(e.getMessage());
        }
    }
    /**[END MOD FI]  @Author:f.irrissuto@almaviva.it @Descrition: Nuova gestione indirizzo SIT**/
    @AuraEnabled
    public static boolean updateAddressInfo(String recordId, String latitudine, String longitudine, String indirizzoSit) {
        try {
            List<AQP_Ubicazione_Impianto__c> ubImpiantoToUpdateList = [
                SELECT id, AQP_Localita_Abitato__c, AQP_Indirizzo_Sit_Ricercato__c, AQP_Premise__c, AQP_Latitudine__c, AQP_Longitutine__c, AQP_Localita__c, AQP_Numero_Canne_Disponibili__c, AQP_Rastrelliera__c, AQP_Quantita_Canne__c
                FROM AQP_Ubicazione_Impianto__c
                WHERE Id = :recordId
            ];

            if (!ubImpiantoToUpdateList.isEmpty()) {
                ubImpiantoToUpdateList[0].AQP_Latitudine__c = latitudine;
                ubImpiantoToUpdateList[0].AQP_Longitutine__c = longitudine;
                ubImpiantoToUpdateList[0].AQP_Indirizzo_Sit_Ricercato__c = indirizzoSit;

                //*Gestione del manto stradale - il match viene fatto attraverso il comune. Solo per i processi in cui è richiesta dalla BPP
                if (String.isNotBlank(ubImpiantoToUpdateList[0].AQP_Localita_Abitato__c)) {
                    List<AQP_Info_Manto_Stradale__c> mantoStradaleList = [SELECT id FROM AQP_Info_Manto_Stradale__c WHERE AQP_Comune__c = :ubImpiantoToUpdateList[0].AQP_Localita_Abitato__c];
                    if (!mantoStradaleList.isEmpty()) {
                        ubImpiantoToUpdateList[0].AQP_Info_Manto_Stradale__c = mantoStradaleList[0].Id;
                    }
                }

                update ubImpiantoToUpdateList;
                return true;
            }
            return false;
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_RicercaViaSitController', 'updateAddressInfo', '', e.getMessage(), String.valueOf(e.getLineNumber()), AQP_Constants.AQP_LOG_EXCEPTION_RT);
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static boolean updateStradarioInfo(String recordId, String idStradario, String indirizzoStradario) {
        try {
            List<AQP_Ubicazione_Impianto__c> ubImpiantoToUpdateList = [
                SELECT id, AQP_Indirizzo_Stradario_Ricercato__c, AQP_Premise__c, AQP_Latitudine__c, AQP_Longitutine__c, AQP_Localita__c, AQP_Numero_Canne_Disponibili__c, AQP_Rastrelliera__c, AQP_Quantita_Canne__c
                FROM AQP_Ubicazione_Impianto__c
                WHERE Id = :recordId
            ];

            if (!ubImpiantoToUpdateList.isEmpty()) {
                ubImpiantoToUpdateList[0].AQP_Stradario__c = idStradario;
                ubImpiantoToUpdateList[0].AQP_Indirizzo_Stradario_Ricercato__c = indirizzoStradario;
                update ubImpiantoToUpdateList;
                return true;
            }

            return false;
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_RicercaViaSitController', 'updateStradarioInfo', '', e.getMessage(), String.valueOf(e.getLineNumber()), AQP_Constants.AQP_LOG_EXCEPTION_RT);
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static Boolean resetUbicazioniImpianto(String recordId) {
        try {
            Boolean clearFields = false;
            List<AQP_Ubicazione_Impianto__c> ubImpiantoList = [
                SELECT id, AQP_Stradario__c, AQP_Latitudine__c, AQP_Longitutine__c
                FROM AQP_Ubicazione_Impianto__c
                WHERE Id = :recordId
            ];

            if (!ubImpiantoList.isEmpty()) {
                if (ubImpiantoList[0].AQP_Stradario__c != null) {
                    ubImpiantoList[0].AQP_Stradario__c = null;
                    ubImpiantoList[0].AQP_Indirizzo_Stradario_Ricercato__c = null;
                    clearFields = true;
                }

                if (ubImpiantoList[0].AQP_Latitudine__c != null && ubImpiantoList[0].AQP_Longitutine__c != null) {
                    ubImpiantoList[0].AQP_Latitudine__c = null;
                    ubImpiantoList[0].AQP_Longitutine__c = null;
                    ubImpiantoList[0].AQP_Indirizzo_Sit_Ricercato__c = null;
                    clearFields = true;
                }

                if (clearFields == true) {
                    update ubImpiantoList;
                    return true;
                }
            }

            return false;
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_RicercaViaSitController', 'getUbicazioneDettagliInfo', recordId, e.getMessage(), String.valueOf(e.getLineNumber()), AQP_Constants.AQP_LOG_EXCEPTION_RT);
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static Boolean associaCoordinateCentroide(String recordId) {
        Boolean success = false;
        try {
            List<AQP_Ubicazione_Impianto__c> ubImpiantoList = [
                SELECT id, AQP_Localita_Abitato__c, AQP_Reparto__r.AQP_Longitudine_Centroide__c, AQP_Reparto__r.AQP_Latitudine_Centroide__c, AQP_Longitutine__c, AQP_Latitudine__c
                FROM AQP_Ubicazione_Impianto__c
                WHERE Id = :recordId
                LIMIT 1
            ];

            if (!ubImpiantoList.isEmpty()) {
                if (ubImpiantoList[0].AQP_Reparto__c != null && String.isNotBlank(ubImpiantoList[0].AQP_Reparto__r.AQP_Longitudine_Centroide__c) && String.isNotBlank(ubImpiantoList[0].AQP_Reparto__r.AQP_Latitudine_Centroide__c)) {
                    ubImpiantoList[0].AQP_Longitutine__c = ubImpiantoList[0].AQP_Reparto__r.AQP_Longitudine_Centroide__c;
                    ubImpiantoList[0].AQP_Latitudine__c = ubImpiantoList[0].AQP_Reparto__r.AQP_Latitudine_Centroide__c;

                    //*Gestione del manto stradale - il match viene fatto attraverso il comune. Solo per i processi in cui è richiesta dalla BPP
                    if (String.isNotBlank(ubImpiantoList[0].AQP_Localita_Abitato__c)) {
                        List<AQP_Info_Manto_Stradale__c> mantoStradaleList = [SELECT id FROM AQP_Info_Manto_Stradale__c WHERE AQP_Comune__c = :ubImpiantoList[0].AQP_Localita_Abitato__c];
                        if (!mantoStradaleList.isEmpty()) {
                            ubImpiantoList[0].AQP_Info_Manto_Stradale__c = mantoStradaleList[0].Id;
                        }
                    }

                    update ubImpiantoList;
                    success = true;
                } else {
                    throw new AuraHandledException('Nessun reparto associato all\'ubicazione impianto');
                }
            }

            return success;
        } catch (Exception e) {
            AQP_ErrorLogUtility.createErrorLog('AQP_RicercaViaSitController', 'associaCoordinateCentroide', recordId, e.getMessage(), String.valueOf(e.getLineNumber()), AQP_Constants.AQP_LOG_EXCEPTION_RT);
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static String associaStradaDenominarsi(String recordId, String comuneReparto) {
        String success = 'KO';
        try {
            List<AQP_Stradario__c> stradarioList = [
                SELECT Id, AQP_CITYP_PART__c, AQP_CITY_CODE__c, AQP_POST_CODE__c, AQP_REGIOGROUP__c, AQP_STREET__c, AQP_HOUSENUM_L__c, AQP_HOUSENUM_H__c, AQP_ID_Codice_Tratto_Via__c
                FROM AQP_Stradario__c
                WHERE AQP_STREET__c = :AQP_Constants.STRADARIO_STRADA_DA_DENOMINARSI AND AQP_CITYP_PART__c = :comuneReparto
                LIMIT 1
            ];
            if (!stradarioList.isEmpty()) {
                List<AQP_Ubicazione_Impianto__c> ubImpiantoList = [
                    SELECT id, AQP_Stradario__c, AQP_Via4__c
                    FROM AQP_Ubicazione_Impianto__c
                    WHERE Id = :recordId
                    LIMIT 1
                ];

                if (!ubImpiantoList.isEmpty()) {
                    //[START MOD RM 02/05/2024]  @Author:r.mauriello@almaviva.it @Description:BG-001206 CROSS - Obbligatorietà campo "Via4"
                    if (String.isBlank(ubImpiantoList[0].AQP_Via4__c)) {
                        success = 'Via4';
                    } else {
                        ubImpiantoList[0].AQP_Stradario__c = stradarioList[0].Id;
                        update ubImpiantoList;
                        success = 'OK';
                    }
                    //[END MOD RM 02/05/2024]  @Author:r.mauriello@almaviva.it @Description:BG-001206 CROSS - Obbligatorietà campo "Via4"
                }
            } else {
                success = 'NO_STRADA';
            }
            return success;
        } catch (Exception ex) {
            return success;
        }
    }
}