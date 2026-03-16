public with sharing class AQP_ServiceResourceSkillTriggerHandler {
    public static void beforeUpdate(List<ServiceResourceSkill> triggerNew) {
        gestioneSkill(triggerNew, 'aggiornare');
    }
    public static void beforeInsert(List<ServiceResourceSkill> triggerNew) {
        gestioneSkill(triggerNew, 'inserire');
    }
    public static void beforeDelete(List<ServiceResourceSkill> triggerOld) {
        gestioneSkill(triggerOld, 'eliminare');
    }

    public static void gestioneSkill(List<ServiceResourceSkill> triggerList, String op) {
        if (triggerList.size() == 1) {
            if (String.isNotEmpty(triggerList[0].ServiceResourceId)) {
                List<ServiceResource> serviceResList = [SELECT Id, RelatedRecordId, RelatedRecord.Name FROM ServiceResource WHERE Id = :triggerList[0].ServiceResourceId];
                if (!serviceResList.isEmpty()) {
                    Map<Id, AQP_CaseTriggerHandler.RoleInfo> roleInfoHierarchy = AQP_CaseTriggerHandler.getRoleHierarchyWithSuperiorsAndLeafInfo();
                    Map<Id, User> mapUserId = new Map<Id, User>([SELECT id, ManagerId, AQP_Allow_MassChangeOwner__c, UserRoleId FROM User WHERE id = :UserInfo.getUserId() OR id = :serviceResList[0].RelatedRecordId]);
                    User u1 = mapUserId.get(UserInfo.getUserId());
                    User u2 = mapUserId.get(serviceResList[0].RelatedRecordId);
                    Boolean result = AQP_CaseTriggerHandler.checkUserRoles(u1, u2, roleInfoHierarchy);
                    if (result) {
                        triggerList[0].addError('Non è possibile ' + op + ' la skill, legata alla risorsa ' + serviceResList[0].RelatedRecord.Name + ' per motivi di gerarchia');
                    }
                }
            }
        }
    }
}