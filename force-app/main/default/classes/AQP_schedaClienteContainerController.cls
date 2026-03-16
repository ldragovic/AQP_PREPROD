public class AQP_schedaClienteContainerController {
    //SIMONE PICCINELLI
    public class configurazioneSchedeWrapper {
        @AuraEnabled
        public String contesto { get; set; }
        @AuraEnabled
        public String nomeScheda { get; set; }
        @AuraEnabled
        public String dropDownCode { get; set; }
        @AuraEnabled
        public Boolean isCommunityUser { get; set; }
    }

    @AuraEnabled
    public static string getContesto(Id recordId) {
        //METODO CHE A PARTIRE DAL RECORD ID QUERA UN METADATO CONFIGURABILE PER RICAVARE IL CONTESTO
        try {
            System.debug('START GET CONTESTO');
            String objectTypeName = recordId.getSObjectType().getDescribe().getName();
            System.debug('objectTypeName: ' + objectTypeName);
            String query = 'Select RecordType.DeveloperName from ' + objectTypeName + ' where Id = \'' + recordId + '\'';
            System.debug('DEBUG query: ' + query);
            List<SObject> recordList = Database.query(query);
            System.debug('recordList: ' + recordList);
            List<AQP_Configurazione_Tabs_Scheda_Clienti__mdt> mtdList = [SELECT AQP_Contesto__c, RTdevNames__c FROM AQP_Configurazione_Tabs_Scheda_Clienti__mdt WHERE AQP_ObjectName__c = :objectTypeName];
            System.debug('GET CONTESTO mtdList: ' + mtdList);

            Map<String, String> rtContestoMap = new Map<String, String>();
            for (AQP_Configurazione_Tabs_Scheda_Clienti__mdt mtd : mtdList) {
                List<String> rtNames = new List<String>();
                if (mtd.RTdevNames__c.contains('#')) {
                    rtNames = mtd.RTdevNames__c.split('#');
                } else {
                    rtNames.add(mtd.RTdevNames__c);
                }
                for (String rtName : rtNames) {
                    if (objectTypeName == 'Account') {
                        if (((Account) (recordList[0])).RecordType.DeveloperName == rtName) {
                            return mtd.AQP_Contesto__c;
                        }
                    }
                    if (objectTypeName == 'Case') {
                        if (((Case) (recordList[0])).RecordType.DeveloperName == rtName) {
                            return mtd.AQP_Contesto__c;
                        }
                    }
                }
            }
            return null;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static List<configurazioneSchedeWrapper> getConfig(String contesto) {
        try {
            List<AQP_Configurazione_Tabs_Scheda_Clienti__mdt> mtdList = [SELECT AQP_Contesto__c, AQP_Nome_Scheda__c, AQP_dropdownCode__c FROM AQP_Configurazione_Tabs_Scheda_Clienti__mdt WHERE AQP_Contesto__c = :contesto];
            System.debug('mtdList: ' + mtdList);
            List<configurazioneSchedeWrapper> configReturn = new List<configurazioneSchedeWrapper>();
            Boolean isCommunityUs = isCommunityUser();
            for (AQP_Configurazione_Tabs_Scheda_Clienti__mdt mtd : mtdList) {
                List<String> schede = new List<String>();
                if (mtd.AQP_Nome_Scheda__c.contains('#')) {
                    schede = mtd.AQP_Nome_Scheda__c.split('#');
                } else {
                    schede.add(mtd.AQP_Nome_Scheda__c);
                }

                List<String> codiciDropdown = new List<String>();
                if (mtd.AQP_dropdownCode__c.contains('#')) {
                    codiciDropdown = mtd.AQP_dropdownCode__c.split('#');
                } else {
                    if (mtd.AQP_dropdownCode__c != null) {
                        codiciDropdown.add(mtd.AQP_dropdownCode__c);
                    }
                }

                if (!codiciDropdown.isEmpty() && schede.size() != codiciDropdown.size()) {
                    AQP_ErrorLogUtility.createErrorLog('AQP_schedaClienteContainerController', 'getConfig', contesto, 'I codici dropdown e i nomi scheda non sono nella stessa quantià', '0', 'AQP_Log_RT');
                    return null;
                }
                for (String scheda : schede) {
                    Integer index = schede.indexOf(scheda);
                    configurazioneSchedeWrapper config = new configurazioneSchedeWrapper();
                    config.contesto = mtd.AQP_Contesto__c;
                    config.nomeScheda = scheda;
                    config.dropDownCode = codiciDropdown[index];
                    config.isCommunityUser = isCommunityUs;
                    configReturn.add(config);
                }
            }
            if (configReturn.isEmpty()) {
                return null;
            }
            System.debug('configReturn: ' + configReturn);
            return configReturn;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    public static Boolean isCommunityUser() {
        if (UserInfo.getUserType() == 'PowerPartner') {
            return true;
        }
        return false;
    }
}