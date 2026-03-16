public without sharing class AQPCommunityHeaderController {
    public class UserData {
        @AuraEnabled
        public String userFirstName;
        @AuraEnabled
        public String userLastName;
        @AuraEnabled
        public String username;
    }

    @AuraEnabled
    public static UserData getCurrentUserInfo() {
        try {
            UserData cUser = new UserData();
            List<User> currentUserInfo = [SELECT id, FirstName, LastName, AccountId, Username FROM User WHERE Id = :UserInfo.getUserId()];
            if (!currentUserInfo.isEmpty()) {
                cUser.userFirstName = currentUserInfo[0].FirstName;
                cUser.userLastName = currentUserInfo[0].LastName;
                cUser.username = currentUserInfo[0].Username;
            }
            return cUser;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
}