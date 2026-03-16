public with sharing class aQP_Changes_Apex {
    @AuraEnabled
    public static AQP_Appuntamento__c getEsitoGeoCall(String caseId) {
        try {
            List<AQP_Appuntamento__c> tasks = [
                SELECT Id, AQP_Request__c, AQP_Changes__c, AQP_Via_Acqua_Descrizione__c, AQP_Via_Edificio_Descrizione__c,AQP_Ubicazione_Fogna_JSON__c
                FROM AQP_Appuntamento__c
                WHERE AQP_Case__c = :caseId
                ORDER BY CreatedDate DESC
            ];
            if (tasks.size() > 0) {
                return tasks[0];
            } else {
                return new AQP_Appuntamento__c();
            }
        } catch (Exception e) {
            return new AQP_Appuntamento__c();
        }
    }
    @AuraEnabled
    public static Map<String,String> getIndirizzi(List<String> codiciTrattoViaList){
        Map<String,String> indirizziMap= new Map<String,String>(); // struttura di ritorno
        Set<String> keySetStradario = new Set<String>(); // Set per gestione stradario
        System.debug('Lista in ingresso: ' + codiciTrattoViaList);
        if(!codiciTrattoViaList.isEmpty()){
            for(String cod : codiciTrattoViaList) {
                List<String> codTrattoViaListSplit = cod.split(' ');
                if(!codTrattoViaListSplit.isEmpty()){
                    List<String> codiceTrattoViaKeyList = new List<String>();
                    for (String s : codTrattoViaListSplit) {
                        if (String.isNotEmpty(s)) {
                            codiceTrattoViaKeyList.add(s);
                        }
                    }
                    if (!codiceTrattoViaKeyList.isEmpty()) {
                        String keyCodiceTrattoVia;
                        if(codiceTrattoViaKeyList.size() == 3){
                            keyCodiceTrattoVia = codiceTrattoViaKeyList[0] + codiceTrattoViaKeyList[1];
                        }else if(codiceTrattoViaKeyList.size() ==2 && codiceTrattoViaKeyList[1].containsIgnoreCase('ZZZZ')){
                            keyCodiceTrattoVia = codiceTrattoViaKeyList[0] + codiceTrattoViaKeyList[1].left(10);
                        }
                        if(!keySetStradario.contains(keyCodiceTrattoVia)){
                            keySetStradario.add(keyCodiceTrattoVia);
                        }
                    }
                }
            }
            if(!keySetStradario.isEmpty()){
                List<AQP_Stradario__c> stradarioList = [SELECT Id,AQP_ID_Codice_Tratto_Via__c,AQP_key_MS__c, Name FROM AQP_Stradario__c WHERE AQP_key_MS__c IN:keySetStradario];
                if(!stradarioList.isEmpty()){
                    for(AQP_Stradario__c stdr: stradarioList){
                        indirizziMap.put(stdr.AQP_ID_Codice_Tratto_Via__c,stdr.Name);
                    }
                }
            }
        }
        return indirizziMap;
    }
}