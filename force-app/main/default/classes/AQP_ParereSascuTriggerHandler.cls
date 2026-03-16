public with sharing class AQP_ParereSascuTriggerHandler {
    public static void beforeUpdate(map<id, AQP_Parere_SASCU__c> mapTriggerNew){
        gestioneModificaParereSASCU(mapTriggerNew,'aggiornare');
    }

    public static void beforeDelete(map<id, AQP_Parere_SASCU__c> mapTriggerOld){
        gestioneModificaParereSASCU(mapTriggerOld,'eliminare');
    }

    public static void gestioneModificaParereSASCU(Map<Id,AQP_Parere_SASCU__c> triggerMap,String m){
        Set<Id> pareriDaBloccareSet = new Set<Id>();
        Boolean userAccess = false;
        List<User> userList = [SELECT Id,Profile.Name FROM User WHERE Id =:UserInfo.getUserId() LIMIT 1];
        List<AQP_Parere_SASCU__c> parereSASCUList = [SELECT Id,AQP_Case__r.OwnerId FROM AQP_Parere_SASCU__c WHERE Id IN: triggerMap.keySet()];
        if(!parereSASCUList.isEmpty() && !userList.isEmpty()){
            if(userList[0].Profile.Name.equalsIgnoreCase('System Administrator') || userList[0].Profile.Name.equalsIgnoreCase('Amministratore del sistema') || userList[0].Profile.Name.equalsIgnoreCase('AQP_Mulesoft_Profile')){
                userAccess=true;
            }
            for(AQP_Parere_SASCU__c p: parereSASCUList){
                if(p.AQP_Case__r.OwnerId!=userList[0].Id && !userAccess){
                    pareriDaBloccareSet.add(p.Id);
                }
            }
            if(!pareriDaBloccareSet.isEmpty()){
                for(Id idParereSascu: triggerMap.keySet()){
                    if(pareriDaBloccareSet.contains(idParereSascu)){
                        triggerMap.get(idParereSascu).addError('Attenzione,non è possibile '+m+' il parere SASCU se non hai in carico il Case');
                    }
                }
            }
        }
    }
}