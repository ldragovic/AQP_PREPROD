/**************
 *
 *
 *    *Authors: Raffaele Mauriello
 *    *Description: Trigger Handler per la gestione dell'oggetto ubicazione impianto
 *    *Data: 08/08/2023
 *    *TestClass
 *
 *
 *************/

public with sharing class AQP_UbicazioneImpiantoTriggerHandler {
    public static void beforeInsert(List<AQP_Ubicazione_Impianto__c> triggerNew) {
        List<AQP_Ubicazione_Impianto__c> ubImpiantoIdriciList = new List<AQP_Ubicazione_Impianto__c>();
        for (AQP_Ubicazione_Impianto__c ub : triggerNew) {
            if (ub.AQP_Tipo_Impianto__c != null && (ub.AQP_Tipo_Impianto__c.equalsIgnoreCase('Idrico') || ub.AQP_Tipo_Impianto__c.equalsIgnoreCase('Integrato'))) {
                ubImpiantoIdriciList.add(ub);
            }
        }

        if (!ubImpiantoIdriciList.isEmpty()) {
            checkEsistenzaImpiantiIdrici(ubImpiantoIdriciList);
        }
    }

    public static void afterUpdate(Map<id, AQP_Ubicazione_Impianto__c> triggerNew) {
        setAbitato(triggerNew);
    }

    public static void afterInsert(Map<id, AQP_Ubicazione_Impianto__c> triggerNew) {
        setAbitato(triggerNew);
    }

    public static void beforeUpdate(map<id, AQP_Ubicazione_Impianto__c> mapTriggerNew) {
        gestioneUbicazioniImpianto(mapTriggerNew, 'aggiornare');
    }

    public static void beforeDelete(map<id, AQP_Ubicazione_Impianto__c> mapTriggerOld) {
        gestioneUbicazioniImpianto(mapTriggerOld, 'eliminare');
    }

    public static void gestioneUbicazioniImpianto(Map<id, AQP_Ubicazione_Impianto__c> mapTrigger, String m) {
        List<AQP_Ubicazione_Impianto__c> ubiList = [
            SELECT id, AQP_Ulteriori_Dettagli__r.AQP_Case__c, AQP_Ulteriori_Dettagli__r.AQP_Case__r.OwnerId, AQP_Ulteriori_Dettagli__r.AQP_Case__r.AQP_Step__c
            FROM AQP_Ubicazione_Impianto__c
            WHERE id = :mapTrigger.keySet() AND RecordTypeId = :AQP_Constants.UBICAZIONE_IMPIANTO_RECORDTYPEID
        ];
        Map<Id, Id> idCaseIdOwnerCaseMap = new Map<Id, Id>();
        Boolean userAccess = false;
        if (!ubiList.isEmpty()) {
            for (AQP_Ubicazione_Impianto__c ubi : ubiList) {
                if (!idCaseIdOwnerCaseMap.containsKey(ubi.AQP_Ulteriori_Dettagli__r.AQP_Case__c)) {
                    idCaseIdOwnerCaseMap.put(ubi.AQP_Ulteriori_Dettagli__r.AQP_Case__c, ubi.AQP_Ulteriori_Dettagli__r.AQP_Case__r.OwnerId);
                }
            }
            List<User> userList = [SELECT Id, Profile.Name FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
            if (!userList.isEmpty()) {
                if (userList[0].Profile.Name.equalsIgnoreCase('System Administrator') || userList[0].Profile.Name.equalsIgnoreCase('Amministratore del sistema') || userList[0].Profile.Name.equalsIgnoreCase('AQP_Mulesoft_Profile'))
                    userAccess = true;
                for (AQP_Ubicazione_Impianto__c ub : ubiList) {
                    if (userList[0].Id != idCaseIdOwnerCaseMap.get(ub.AQP_Ulteriori_Dettagli__r.AQP_Case__c) && !userAccess) {
                        mapTrigger.get(ub.Id).addError('Attenzione,non è possibile ' + m + ' l\'ubicazione del record se non hai in carico il Case');
                    } else if (ub.AQP_Ulteriori_Dettagli__r.AQP_Case__r.AQP_Step__c != 1 && !userAccess) {
                        mapTrigger.get(ub.Id).addError('Attenzione,non è possibile ' + m + ' l\'ubicazione del record, il case è allo step ' + ub.AQP_Ulteriori_Dettagli__r.AQP_Case__r.AQP_Step__c);
                    }
                }
            }
        }
    }

    public static void checkEsistenzaImpiantiIdrici(List<AQP_Ubicazione_Impianto__c> ubIdriciList) {
        Map<Id, AQP_Ubicazione_Impianto__c> ulterioriDettagliMap = new Map<Id, AQP_Ubicazione_Impianto__c>();
        for (AQP_Ubicazione_Impianto__c ubIdrico : ubIdriciList) {
            if (!ulterioriDettagliMap.containsKey(ubIdrico.AQP_Ulteriori_Dettagli__c)) {
                ulterioriDettagliMap.put(ubIdrico.AQP_Ulteriori_Dettagli__c, ubIdrico);
            }
        }

        List<AQP_Ubicazione_Impianto__c> otherUbicazioneIdriciList = [
            SELECT id, AQP_Ulteriori_Dettagli__c
            FROM AQP_Ubicazione_Impianto__c
            WHERE AQP_Ulteriori_Dettagli__c IN :ulterioriDettagliMap.keyset() AND (AQP_Tipo_Impianto__c = :'Idrico' OR AQP_Tipo_Impianto__c = :'Integrato' OR AQP_Tipo_Impianto__c = 'Tronco')
        ];

        Map<Id, AQP_Ubicazione_Impianto__c> otherUlterioriDettagliMap = new Map<Id, AQP_Ubicazione_Impianto__c>();
        for (AQP_Ubicazione_Impianto__c otherUb : otherUbicazioneIdriciList) {
            if (otherUlterioriDettagliMap.get(otherUb.AQP_Ulteriori_Dettagli__c) != null) {
                ubIdriciList[0].addError('Errore: non è possibile inserire una nuova ubicazione di tipo Idrico/Integrato in quanto esiste già un record di tale tipologia legato agli Ulteriori Dettagli');
            }
            otherUlterioriDettagliMap.put(otherUb.AQP_Ulteriori_Dettagli__c, otherUb);
        }
    }

    public static void setAbitato(Map<id, AQP_Ubicazione_Impianto__c> triggerNew) {
        list<String> idUd = new List<String>();
        list<String> listComuni = new List<String>();
        for (String key : triggerNew.keySet()) {
            AQP_Ubicazione_Impianto__c ub = triggerNew.get(key);
            if (ub.AQP_Tipo_Impianto__c == 'Idrico' || ub.AQP_Tipo_Impianto__c == 'Integrato' || ub.AQP_Tipo_Impianto__c == 'Tronco') {
                idUd.add(ub.AQP_Ulteriori_Dettagli__c);
                listComuni.add(ub.AQP_Localita_Abitato__c);
            }
        }
        List<AQP_Ulteriori_Dettagli__c> ud = [SELECT id, AQP_Case__c, AQP_Case__r.AQP_Contract__c, AQP_Case__r.Origin FROM AQP_Ulteriori_Dettagli__c WHERE id = :idUd];
        List<AQP_Reparti__c> reparti = [SELECT id, AQP_Comune__c FROM AQP_Reparti__c WHERE AQP_Comune__c = :listComuni];
        map<id, string> caseId = new Map<Id, string>();
        map<string, string> comuni = new Map<string, string>();
        map<id, AQP_Ulteriori_Dettagli__c> ultDett = new Map<id, AQP_Ulteriori_Dettagli__c>();
        for (AQP_Ulteriori_Dettagli__c u : ud) {
            caseId.put(u.Id, u.AQP_Case__c);
            ultDett.put(u.Id, u);
        }
        for (AQP_Reparti__c r : reparti) {
            comuni.put(r.AQP_Comune__c, r.Id);
        }
        List<Case> cases = new List<Case>();
        Set<Id> addedCaseIds = new Set<Id>(); //12/02/2024 LDRAGO Per tracciare l'id del case da aggiungere ed evitare di alluppare l'update
        for (String key : triggerNew.keySet()) {
            AQP_Ubicazione_Impianto__c ub = triggerNew.get(key);
            System.debug(ultDett.get(ub.AQP_Ulteriori_Dettagli__c));
            if (ultDett.get(ub.AQP_Ulteriori_Dettagli__c)?.AQP_Case__r?.AQP_Contract__c == null) {
                System.debug('COMUNE_IN 1: ' + ub.AQP_Localita_Abitato__c);
                string comune = comuni.get(ub.AQP_Localita_Abitato__c);
                System.debug('COMUNE_IN 2: ' + comune);
                if (ub != null && comune != null) {
                    Case c = new Case();
                    c.Id = caseId.get(ub.AQP_Ulteriori_Dettagli__c);
                    c.AQP_Abitato__c = comune;
                    if (!addedCaseIds.contains(c.Id)) {
                        //12/02/2024 LDRAGO  Per tracciare l'id del case da aggiungere ed evitare di alluppare l'update
                        cases.add(c);
                        addedCaseIds.add(c.Id);
                    }
                }
            }
        }
        if (
            ud.size() > 0 &&
            cases.size() > 0 &&
            //ud[0].AQP_Case__r.Origin != 'WEB' && //RM RIMOSSO PER PORTALE CLIENTE
            ud[0].AQP_Case__r.Origin != 'APP' //LDRAGO 20231202 per evitare il conflitto con WS OPCreate
        )
            update cases;
    }

    //[START MOD RM 18/09/2023]  @Author:r.mauriello@almaviva.it @Description: TBD Prepopolamento dati premise ed indirizzi per case con contratto e service point associati
    /* public static void getServicePointInfo(List<AQP_Ubicazione_Impianto__c> triggerNew) {
        Map<Id, AQP_Ubicazione_Impianto__c> ubImpiantoPremiseMap = new Map<Id, AQP_Ubicazione_Impianto__c>(
            [
                SELECT AQP_Ulteriori_Dettagli__r.AQP_Case__r.AQP_Contract__r.AQP_Asset__r.vlocity_cmt__ServicePointId__r.vlocity_cmt__PremisesId__c
                FROM AQP_Ubicazione_Impianto__c
            ]
        );

        for (AQP_Ubicazione_Impianto__c ub : triggerNew) {
            ub.AQP_Premise__c = ubImpiantoPremiseMap.get(ub.Id)?.AQP_Ulteriori_Dettagli__r?.AQP_Case__r?.AQP_Contract__r?.AQP_Asset__r?.vlocity_cmt__ServicePointId__r?.vlocity_cmt__PremisesId__c;
        }
    }*/
}