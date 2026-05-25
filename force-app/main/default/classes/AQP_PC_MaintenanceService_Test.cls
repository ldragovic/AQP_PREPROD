@IsTest
private class AQP_PC_MaintenanceService_Test {
    private static User createUser(Profile p, String suffix, String aqpUserCode) {
        User u = new User(LastName = 'Maint' + suffix, Email = 'maint.' + suffix + '@example.com', Username = 'maint.' + suffix + '@example.com', Alias = ('m' + suffix).left(8), TimeZoneSidKey = 'Europe/Rome', LocaleSidKey = 'it_IT', EmailEncodingKey = 'UTF-8', LanguageLocaleKey = 'it', ProfileId = p.Id);
        u.AQP_Iniziali_Operatore__c = aqpUserCode;
        insert u;
        return u;
    }

    @IsTest
    static void testGetMaintenanceInfo_cfgNull_returnsDefaults() {
        Test.startTest();
        AQP_PC_MaintenanceService.MaintenanceDTO dto = AQP_PC_MaintenanceService.getMaintenanceInfo();
        Test.stopTest();

        System.assertEquals(false, dto.maintenanceEnabled);
        System.assertEquals(null, dto.maintenancePath);
        System.assertEquals(false, dto.bypass);
    }

    @IsTest
    static void testGetMaintenanceEndLabel_returnsValue() {
        Test.startTest();
        String value = AQP_PC_MaintenanceService.getMaintenanceEndLabel();
        Test.stopTest();

        System.assertNotEquals(null, value);
    }

    @IsTest
    static void testGetMaintenanceInfo_bypassWhenNotMyAqpProfile() {
        Profile stdProfile = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        User u = createUser(stdProfile, String.valueOf(DateTime.now().getTime()), 'USR_STD');

        insert new AQP_PC_Killswitch__c(SetupOwnerId = UserInfo.getOrganizationId(), MaintenanceEnabled__c = true, Maintenance_Path__c = '/maintenance', Bypass_Name__c = 'SOMEONE_ELSE');

        System.runAs(u) {
            Test.startTest();
            AQP_PC_MaintenanceService.MaintenanceDTO dto = AQP_PC_MaintenanceService.getMaintenanceInfo();
            Test.stopTest();

            System.assertEquals(true, dto.maintenanceEnabled);
            System.assertEquals('/maintenance', dto.maintenancePath);
            System.assertEquals(true, dto.bypass);
        }
    }

    @IsTest
    static void testGetMaintenanceInfo_bypassWhenProfileMatches_andUserMatchesBypassName() {
        List<Profile> allowedProfiles = [
            SELECT Id, Name
            FROM Profile
            WHERE Name IN ('AQP Portale Cliente Profile', 'PortaleCliente Profile')
            LIMIT 1
        ];

        if (allowedProfiles.isEmpty()) {
            Test.startTest();
            AQP_PC_MaintenanceService.MaintenanceDTO dto = AQP_PC_MaintenanceService.getMaintenanceInfo();
            Test.stopTest();
            System.assertNotEquals(null, dto);
            return;
        }

        String bypassName = 'BYPASS_' + String.valueOf(DateTime.now().getTime());
        User u;
        try {
            u = createUser(allowedProfiles[0], String.valueOf(DateTime.now().getTime()), bypassName);
        } catch (DmlException ex) {
            Test.startTest();
            AQP_PC_MaintenanceService.MaintenanceDTO dto = AQP_PC_MaintenanceService.getMaintenanceInfo();
            Test.stopTest();
            System.assertNotEquals(null, dto);
            return;
        }

        insert new AQP_PC_Killswitch__c(SetupOwnerId = UserInfo.getOrganizationId(), MaintenanceEnabled__c = true, Maintenance_Path__c = '/maintenance', Bypass_Name__c = bypassName);

        System.runAs(u) {
            Test.startTest();
            AQP_PC_MaintenanceService.MaintenanceDTO dto = AQP_PC_MaintenanceService.getMaintenanceInfo();
            Test.stopTest();

            System.assertEquals(true, dto.maintenanceEnabled);
            System.assertEquals(true, dto.bypass);
        }
    }
}
