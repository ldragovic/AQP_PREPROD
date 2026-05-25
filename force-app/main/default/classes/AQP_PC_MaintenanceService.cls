public with sharing class AQP_PC_MaintenanceService {
    public AQP_PC_MaintenanceService() {
    }

    @AuraEnabled
    public static String getMaintenanceEndLabel() {
        return System.Label.AQP_PC_Maintenance_Datetime_End;
    }

    public class MaintenanceDTO {
        @AuraEnabled
        public Boolean maintenanceEnabled;
        @AuraEnabled
        public String maintenancePath;
        @AuraEnabled
        public Boolean bypass;
    }

    @AuraEnabled
    public static MaintenanceDTO getMaintenanceInfo() {
        MaintenanceDTO dto = new MaintenanceDTO();
        dto.maintenanceEnabled = false;
        dto.maintenancePath = null;
        dto.bypass = false;

        AQP_PC_Killswitch__c cfg = AQP_PC_Killswitch__c.getInstance();
        System.debug(LoggingLevel.DEBUG, 'Killswitch config: ' + cfg);
        if (cfg == null) {
            return dto;
        }

        dto.maintenanceEnabled = cfg.MaintenanceEnabled__c;
        dto.maintenancePath = cfg.Maintenance_Path__c;
        System.debug(LoggingLevel.DEBUG, 'maintenanceEnabled=' + dto.maintenanceEnabled + ' maintenancePath=' + dto.maintenancePath);

        String bypassName = cfg.Bypass_Name__c;
        if (String.isBlank(bypassName)) {
            dto.bypass = false;
            return dto;
        }

        User u = [
            SELECT Id, AQP_Iniziali_Operatore__c, Profile.Name
            FROM User
            WHERE Id = :UserInfo.getUserId()
            LIMIT 1
        ];

        Boolean isMyAqpProfile = isMyAqpProfileName(u.Profile.Name);

        if (!isMyAqpProfile) {
            dto.bypass = true;
            return dto;
        }

        dto.bypass = (u.AQP_Iniziali_Operatore__c == bypassName);
        return dto;
    }

    private static Boolean isMyAqpProfileName(String profileName) {
        if (String.isBlank(profileName)) {
            return false;
        }

        Set<String> allowed = new Set<String>();
        String raw = System.Label.AQP_PC_Maintenance_Profiles;
        if (!String.isBlank(raw)) {
            for (String p : raw.split('[,;]')) {
                String t = p != null ? p.trim() : '';
                if (!String.isBlank(t)) {
                    allowed.add(t);
                }
            }
        }

        if (allowed.isEmpty()) {
            // fallback di sicurezza
            allowed.add('AQP Portale Cliente Profile');
            allowed.add('PortaleCliente Profile');
        }

        return allowed.contains(profileName);
    }
}
